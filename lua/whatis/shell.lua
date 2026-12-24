-- what the symbols in a shell script mean, like ${file##*/}, 2>&1 and set -euo pipefail
local M = {}

---@class whatis.Symbol
---@field s integer
---@field e integer
---@field depth integer how many other symbols it's inside of
---@field title? string
---@field short string
---@field rows { [1]: string, [2]: string }[]

local nth = { 'first', 'second', 'third', 'fourth', 'fifth', 'sixth', 'seventh', 'eighth', 'ninth' }

local function count(n, one, more)
  return n == 1 and '1 ' .. one or ('%s %s'):format(n, more or one .. 's')
end

-- names for characters that can't be seen
local unseen = { [' '] = 'space', ['\t'] = 'tab', ['\n'] = 'line break', ['\r'] = 'carriage return', ['\\n'] = 'line break', ['\\t'] = 'tab', ['\\r'] = 'carriage return' }

local classes = {
  space = 'whitespace', blank = 'a space or a tab', digit = 'a digit', alpha = 'a letter', alnum = 'a letter or a digit', upper = 'an uppercase letter',
  lower = 'a lowercase letter', punct = 'punctuation', cntrl = "a character that can't be seen", xdigit = 'a hex digit', print = 'a character that can be seen',
}
local ranges = {
  ['a-zA-Z0-9'] = 'a letter or a digit', ['A-Za-z0-9'] = 'a letter or a digit', ['0-9a-zA-Z'] = 'a letter or a digit', ['a-zA-Z'] = 'a letter', ['A-Za-z'] = 'a letter',
  ['0-9'] = 'a digit', ['a-z'] = 'a lowercase letter', ['A-Z'] = 'an uppercase letter', ['a-z0-9'] = 'a lowercase letter or a digit',
  ['A-Z0-9'] = 'an uppercase letter or a digit', ['a-zA-Z0-9_'] = 'a letter, a digit or _', ['A-Za-z0-9_'] = 'a letter, a digit or _', ['0-9.'] = 'a digit or a dot',
  ['a-fA-F0-9'] = 'a hex digit', ['0-9a-fA-F'] = 'a hex digit', ['a-f0-9'] = 'a hex digit', ['0-9a-f'] = 'a hex digit',
}

-- one pattern of a shell, split into text, * ? and [sets]
---@return { is: 'text'|'any'|'one'|'set'|'other', text: string }[]
local function pieces(pattern)
  local list, i = {}, 1
  local function add(is, text)
    local last = list[#list]
    if is == 'text' and last and last.is == 'text' then
      last.text = last.text .. text
    else
      list[#list + 1] = { is = is, text = text }
    end
  end
  while i <= #pattern do
    local c = pattern:sub(i, i)
    local quoted = pattern:match('^%$?\'([^\']*)\'', i)
    local e
    if quoted then
      add('text', quoted)
      _, e = pattern:find('^%$?\'[^\']*\'', i)
    elseif c == '"' then
      e = pattern:find('"', i + 1, true) or #pattern
      add('text', pattern:sub(i + 1, e - 1))
    elseif c == '\\' then
      e = i + 1
      add('text', pattern:sub(e, e))
    elseif c == '[' then
      _, e = pattern:find('^%[[!^]?%]?[^%]]*%]', i)
      local class = e and pattern:sub(i, e):find('%[:%l+:%]$')
      e = class and pattern:find(']', e + 1, true) or e
      while class and e and pattern:sub(i, e):find('%[:%l+:%]$') do -- [[:alpha:][:digit:]]
        e = pattern:find(']', e + 1, true)
      end
      add(e and 'set' or 'text', pattern:sub(i, e or i))
      e = e or i
    elseif c:find('[?*+@!]') and pattern:sub(i + 1, i + 1) == '(' then
      _, e = pattern:find('^%b()', i + 1)
      e = e or #pattern
      add('other', pattern:sub(i, e))
    elseif c == '*' then
      _, e = pattern:find('^%*+', i)
      add('any', '*')
    else
      e = i
      add(c == '?' and 'one' or 'text', c)
    end
    i = e + 1
  end
  return list
end

-- the text of a pattern that has nothing but text in it
local function plain(list)
  return #list == 0 and '' or #list == 1 and list[1].is == 'text' and list[1].text or nil
end

---@param a? boolean says "a space" instead of "space"
local function visible(text, a)
  if unseen[text] then
    return (a and 'a ' or '') .. unseen[text]
  end
  text = text:gsub('\n', '\\n'):gsub('\t', '\\t')
  return (text:find('^%s') or text:find('%s$')) and '"' .. text .. '"' or text
end

-- what a set like [^a-z] is about
local function set_words(set)
  local no, inside = set:match('^%[([!^]?)(.*)%]$')
  local class = inside:match('^%[:(%l+):%]$')
  local words = class and classes[class] or ranges[inside] or inside == '[:space:]' and 'whitespace'
  if not words then
    words = 'one of ' .. inside
  end
  return no ~= '' and "a character that isn't " .. words:gsub('^one of', 'one of') or words
end

-- a pattern in words that fit after "every" and "the first", and whether it's about text
local function pattern_words(list)
  local text = plain(list)
  if text then
    return visible(text), true
  elseif #list == 1 and list[1].is == 'set' then
    local words = set_words(list[1].text)
    return words:gsub('^an? ', ''):gsub('^one of', 'character out of'), false
  end
end

-- whether a value fits a pattern as a whole. extended patterns like @(a|b) aren't in here
---@param list { is: string, text: string }[]
local function lua_pattern(list, lazy)
  local out = {}
  for _, piece in ipairs(list) do
    if piece.is == 'other' or piece.text:find('%$') then
      return
    elseif piece.is == 'set' then
      out[#out + 1] = piece.text:gsub('^%[!', '[^'):gsub('%[:(%l+):%]', { space = '%%s', blank = ' \t', digit = '%%d', alpha = '%%a', alnum = '%%w', upper = '%%u', lower = '%%l', punct = '%%p' })
    else
      out[#out + 1] = piece.is == 'any' and (lazy and '.-' or '.*') or piece.is == 'one' and '.' or vim.pesc(piece.text)
    end
  end
  return table.concat(out)
end

-- does what ${value##pattern} and the others do
local function cut(value, op, list)
  local pattern = lua_pattern(list)
  if not pattern then
    return
  end
  local from, to, step = 0, #value, 1
  if #op == 2 then
    from, to, step = to, from, -1
  end
  for n = from, to, step do
    if op:sub(1, 1) == '#' then
      if value:sub(1, n):find('^' .. pattern .. '$') then
        return value:sub(n + 1)
      end
    elseif value:sub(#value - n + 1):find('^' .. pattern .. '$') then
      return value:sub(1, #value - n)
    end
  end
  return value
end

-- a value to show what a pattern does
local function sample(list, op)
  local text, first, last = nil, list[1] or {}, list[#list] or {}
  for _, piece in ipairs(list) do
    text = text or piece.is == 'text' and piece.text or nil
  end
  if not text then
    return first.is and 'one two-3'
  elseif #list == 1 and op:find('#', 1, true) then
    return text .. (text:find('/$') and 'main' or text:find('^v$') and '1.2.3' or text:find('%w$') and '-one' or 'one')
  elseif #list == 1 and op:find('%', 1, true) then
    return (text:find('^%.') and 'cat' or text:find('^/') and '/home/ada' or text:find('^%w') and 'one-' or 'one') .. text
  elseif text == '/' and (first.is == 'any' or last.is == 'any' or #list == 1) then
    return '/home/ada/cat.jpg'
  elseif text == '.' then
    return 'cat.tar.gz'
  elseif text == '=' then
    return 'color=red'
  elseif text == '@' then
    return 'ada@example.com'
  elseif text == '://' then
    return 'https://example.com'
  end
  return ('one%stwo%sthree'):format(text, text)
end

-- the name of what's in front of the symbols, how to talk about it, and whether it has several things in it
---@class whatis.ShellName
---@field words string
---@field missing string
---@field many? 'arguments'|'list'

---@return whatis.ShellName
local function name_words(name, index, sort)
  if name == '@' or name == '*' then
    return { words = 'the arguments', missing = 'there are none', many = 'arguments' }
  elseif index == '@' or index == '*' then
    return { words = 'everything in ' .. name, missing = "it's empty", many = 'list', name = name }
  elseif name:find('^%d+$') and name ~= '0' then
    local n = tonumber(name)
    return { words = 'the ' .. (nth[n] or n .. 'th') .. ' argument', missing = "it's missing" }
  elseif index then
    return { words = ('$%s[%s]'):format(name, index), missing = "it was never set" }
  end
  return { words = '$' .. name, missing = 'it was never set' }
end

-- quotes around a whole word aren't part of the value
local function bare(text)
  return text:match('^"([^"]*)"$') or text:match("^'([^']*)'$") or text:match('^"(%$%(.*%))"$') or text
end

local trims = {
  ['#'] = 'removes as little as possible from the start', ['##'] = 'removes as much as possible from the start',
  ['%'] = 'removes as little as possible from the end', ['%%'] = 'removes as much as possible from the end',
}

local function with_example(rows, value, becomes)
  if value and becomes and becomes ~= value then
    rows[#rows + 1] = { 'like', ('%s turns into %s'):format(value, becomes == '' and 'nothing' or becomes) }
  end
end

local function trim(who, name, op, pattern)
  local v, each = who.words, who.many and ', each' or ''
  local start = op:sub(1, 1) == '#'
  local rows, short = {}, nil
  -- ${x%"${x#?}"} and ${x#"${x%?}"}
  if pattern:find('^"?%${' .. vim.pesc(name) .. '#%?}"?$') and not start or pattern:find('^"?%${' .. vim.pesc(name) .. '%%%?}"?$') and start then
    short = ('the %s character of %s'):format(start and 'last' or 'first', v)
    return short, { { 'means', short }, { 'how', 'the inner part gives everything else, and the outer part removes that' } }
  elseif pattern == '[![:space:]]*' and op == '%%' or pattern == '*[![:space:]]' and op == '##' then
    short = ('only the spaces at the %s of %s'):format(start and 'end' or 'start', v)
    return short, { { 'means', short }, { op, trims[op] } }
  end
  -- ${x#"${x%%[![:space:]]*}"} and the same for the end
  if pattern:find('^"?%${' .. vim.pesc(name) .. '%%%%%[[!^]%[:space:%]%]%*}"?$') and start then
    short = ('%s without the spaces at the start'):format(v)
    return short, { { 'means', short }, { 'how', 'the inner part gives the spaces, and the outer part removes them' } }
  elseif pattern:find('^"?%${' .. vim.pesc(name) .. '##%*%[[!^]%[:space:%]%]}"?$') and not start then
    short = ('%s without the spaces at the end'):format(v)
    return short, { { 'means', short }, { 'how', 'the inner part gives the spaces, and the outer part removes them' } }
  end
  local list = pieces(pattern)
  local text, first, last = plain(list), list[1] or {}, list[#list] or {}
  local ones = #list > 0
  for _, piece in ipairs(list) do
    ones = ones and piece.is == 'one'
  end
  local mark = #list == 2 and (start and first.is == 'any' and last.is == 'text' and last.text or not start and last.is == 'any' and first.is == 'text' and first.text)
  if text == '' then
    return
  elseif text then
    short = ('%s%s without %s at the %s'):format(v, each, visible(text, true), start and 'start' or 'end')
  elseif mark == '/' and op == '##' then
    short = ('the name at the end of the path in %s, without the folders'):format(v)
  elseif mark == '/' and op == '%' then
    short = ('the folder of the path in %s'):format(v)
  elseif mark == '.' and op == '%' then
    short = ('%s%s without its ending, like .gz'):format(v, each)
  elseif mark == '.' and op == '##' then
    short = ('the ending of %s, like gz'):format(v)
  elseif mark then
    local which = (op == '#' or op == '%%') and 'first' or 'last'
    short = ('what comes %s the %s %s in %s'):format(start and 'after' or 'before', which, visible(mark), v)
  elseif ones then
    short = ('%s%s without its %s %s'):format(v, each, start and 'first' or 'last', #list == 1 and 'character' or #list .. ' characters')
  else
    short = ('%s%s without the %s %s that fits %s'):format(v, each, #op == 2 and 'longest' or 'shortest', start and 'start' or 'end', pattern)
  end
  rows[1] = { 'means', short }
  local value = sample(list, op)
  with_example(rows, value, value and cut(value, op, list))
  rows[#rows + 1] = { op, trims[op] }
  if mark then
    rows[#rows + 1] = { pattern, start and 'anything, up to ' .. visible(mark) or 'anything, from ' .. visible(mark) .. ' on' }
  end
  return short, rows
end

-- the pattern and the new text of ${x/pattern/new}
local function halves(text)
  local i = 1
  while i <= #text do
    local c = text:sub(i, i)
    if c == '\\' then
      i = i + 2
    elseif c == '"' or c == "'" then
      i = (text:find(c, i + 1, true) or #text) + 1
    elseif c == '$' and text:sub(i + 1, i + 1) == '{' then
      i = (select(2, text:find('^%b{}', i + 1)) or #text) + 1
    elseif c == '/' then
      return text:sub(1, i - 1), text:sub(i + 1)
    else
      i = i + 1
    end
  end
  return text, ''
end

local function replace(who, op, rest)
  local pattern, new = halves(rest)
  local v, each = who.words, who.many and ', each' or ''
  local list = pieces(pattern)
  local what, is_text = pattern_words(list)
  new = bare(new):gsub("^%$'(.*)'$", '%1'):gsub('\\(.)', function(c)
    return c:find('[ntr]') and '\\' .. c or c
  end)
  local shown = unseen[new] and 'a ' .. unseen[new] or new
  local short
  if pattern == '' and (op == '/#' or op == '/%') then
    short = ('%s%s with %s %s'):format(v, each, shown, op == '/#' and 'in front' or 'at the end')
  elseif pattern == '' then
    return
  else
    what = what or ('part that fits ' .. pattern)
    if op == '//' then
      if unseen[plain(list) or ''] and new == '' then
        what = what .. 's'
      end
      short = new == '' and ('%s%s without any %s'):format(v, each, what) or ('%s%s with every %s turned into %s'):format(v, each, what, shown)
      if new == '' and not is_text then
        short = ('%s%s without every %s'):format(v, each, what)
      end
    elseif op == '/' then
      short = new == '' and ('%s%s without the first %s'):format(v, each, what) or ('%s%s with the first %s turned into %s'):format(v, each, what, shown)
    else
      local place = op == '/#' and 'start' or 'end'
      short = new == '' and ('%s%s without %s at the %s'):format(v, each, what, place) or ('%s%s with %s at the %s turned into %s'):format(v, each, what, place, shown)
    end
  end
  local rows = { { 'means', short } }
  local lua = pattern ~= '' and not new:find('[$&]') and lua_pattern(list)
  if lua and (op == '//' or op == '/') then
    local value = sample(list, '')
    local becomes = value and value:gsub(lua, (new:gsub('%%', '%%%%')), op == '/' and 1 or nil)
    with_example(rows, value, becomes)
  end
  rows[#rows + 1] = { op, ({ ['//'] = 'every one', ['/'] = 'only the first one, // is for all of them', ['/#'] = 'only at the start', ['/%'] = 'only at the end' })[op] }
  return short, rows
end

local defaults = {
  ['-'] = '%s, or %s if %s', ['='] = '%s. if %s, it becomes %s first', ['?'] = '%s, but if %s, the script stops', ['+'] = '%s if %s has a value, and nothing if it has none',
}

local function default(who, op, word)
  local sign, strict = op:sub(-1), #op == 1
  local v, is = who.words, who.missing
  if sign == '+' and who.many and word:find('^"?%${[^}]+%[@%]}"?$') then
    -- ${list[@]+"${list[@]}"}
    local short = v .. ", and nothing if it's empty"
    return short, { { 'means', short }, { 'why', "bash before 4.4 stops at an empty list with set -u, and this doesn't" } }
  elseif not strict and not is:find('empty') and who.many ~= 'arguments' then
    is = "it's empty or " .. is:gsub("^it's ", ''):gsub('^it ', '')
  end
  word = bare(word)
  local shown = unseen[word] and 'a ' .. unseen[word] or word
  local short
  if sign == '-' then
    short = word == '' and ("%s, and nothing if %s, so set -u doesn't stop the script"):format(v, who.missing) or defaults['-']:format(v, shown, is)
  elseif sign == '=' then
    short = defaults['=']:format(v, is, word == '' and 'empty' or shown)
  elseif sign == '?' then
    short = defaults['?']:format(v, is) .. (word ~= '' and ' and says: ' .. word or ' with an error')
  else
    short = strict and ('%s if %s is set, even if it is empty. otherwise nothing'):format(shown == '' and 'nothing' or shown, v) or defaults['+']:format(shown == '' and 'nothing' or shown, v)
  end
  local rows = { { 'means', short } }
  if sign ~= '-' or word ~= '' then
    rows[2] = strict and { 'with a :', 'an empty value would count as missing too' } or { 'without the :', 'an empty value would be fine' }
  end
  return short, rows
end

local function substring(who, from, length, sort)
  local a, n = tonumber((from:gsub('[%s()]', ''))), length and tonumber((length:gsub('[%s()]', '')))
  local v, short = who.words, nil
  if who.many then
    local things = who.many == 'arguments' and 'arguments' or 'things in ' .. who.name
    if who.many == 'arguments' then
      a = a and a > 0 and a - 1 or a
    end
    if a == -1 and not length then
      short = 'the last ' .. (who.many == 'arguments' and 'argument' or 'thing in ' .. who.name)
    elseif a == 0 and n and n > 0 then
      short = ('the first %s %s'):format(n == 1 and '' or n, things):gsub('  ', ' '):gsub('^the first things', 'the first thing'):gsub('^the first arguments', 'the first argument')
    elseif a and a > 0 and not length then
      short = ('%s but the first%s'):format(who.many == 'arguments' and 'all arguments' or v, a == 1 and '' or ' ' .. a)
    elseif a and a > 0 and n and n > 0 then
      short = ('%s %s, after the first%s'):format(n, things, a == 1 and '' or ' ' .. a)
    end
  elseif a == 0 and n then
    short = n < 0 and ('%s without its last %s'):format(v, n == -1 and 'character' or -n .. ' characters')
      or n > 0 and ('the first %s of %s'):format(n == 1 and 'character' or n .. ' characters', v) or nil
  elseif a and not length then
    short = a < 0 and ('the last %s of %s'):format(a == -1 and 'character' or -a .. ' characters', v)
      or a > 0 and ('%s without its first %s'):format(v, a == 1 and 'character' or a .. ' characters') or nil
  elseif a and a > 0 and n then
    short = n < 0 and ('%s without its first %s and its last %s'):format(v, a == 1 and 'character' or a .. ' characters', n == -1 and 'one' or -n)
      or n > 0 and ('%s of %s, after the first%s'):format(count(n, 'character'), v, a == 1 and '' or ' ' .. a) or nil
  end
  if not short then
    from, length = vim.trim(from), length and vim.trim(length)
    if who.many or from == '' or length == '' or not from:find('^[%w_$({#-][%w_$({#})%s+*%[%]-]*$') or sort == 'part' and not from:find('%$') then
      return
    end
    short = length == '1' and ('the character of %s at %s, counted from 0'):format(v, from)
      or length and ('%s characters of %s, from %s on, counted from 0'):format(length, v, from) or ('%s from %s on, counted from 0'):format(v, from)
  end
  local rows = { { 'means', short } }
  if a and not who.many and (not length or n) then
    local value = 'abcdefghijkl'
    local s = a < 0 and #value + a + 1 or a + 1
    with_example(rows, value, value:sub(math.max(s, 1), n and (n < 0 and n - 1 or s + n - 1) or -1))
  end
  return short, rows
end

local cases = {
  ['^^'] = { '%s in uppercase', 'ada turns into ADA' }, ['^'] = { '%s with an uppercase letter at the start', 'ada turns into Ada' },
  [',,'] = { '%s in lowercase', 'ADA turns into ada' }, [','] = { '%s with a lowercase letter at the start', 'ADA turns into aDA' },
  ['~~'] = { '%s with upper and lowercase swapped', 'Ada turns into aDA' }, ['~'] = { '%s with the first letter swapped between upper and lowercase', 'Ada turns into ada' },
}

local at = {
  Q = '%s in quotes, so it can be used in a command again', E = '%s, with escapes like \\n turned into what they stand for', P = '%s, read like a prompt, so \\w turns into the folder',
  A = 'a command that sets %s again', a = 'the attributes of %s, like x for exported', U = '%s in uppercase', u = '%s with an uppercase letter at the start', L = '%s in lowercase',
  K = '%s in quotes, with its keys', k = '%s with its keys, each as its own word',
}

-- zsh has its own
local modifiers = {
  t = 'the name at the end of the path in %s, without the folders', h = 'the folder of the path in %s', r = '%s without its ending, like .gz', e = 'the ending of %s, like gz',
  a = 'the full path of %s', A = 'the full path of %s, with links followed', l = '%s in lowercase', u = '%s in uppercase', q = '%s with quotes where a command needs them',
  Q = '%s without its quotes', P = 'the full path of %s, with links followed',
}
local zsh_flags = {
  f = 'split at line breaks', F = 'joined with line breaks', U = 'in uppercase', L = 'in lowercase', C = 'with an uppercase letter at the start of each word', k = 'the keys', v = 'the values',
  o = 'sorted', O = 'sorted backwards', n = 'with numbers sorted by their value', i = 'without looking at upper and lowercase', u = 'each thing only once', q = 'in quotes', Q = 'without quotes',
  P = 'the value of the variable that it names', z = 'split into words like a command', ['%'] = 'read like a prompt', e = 'with $ and commands in it filled in', ['@'] = 'each thing as its own word',
  ['0'] = 'split at null bytes', M = 'only the part that fits', S = 'the part can be in the middle', t = 'its type', a = 'in the order of the list', w = 'counts words',
}

-- lists that bash fills in
local lists = {
  BASH_SOURCE = function(n)
    return n == 0 and "the path of this file, even when another script reads it with source" or n and 'the path of the file that called this one'
  end,
  PIPESTATUS = function(n)
    return n and ('how the %s command of the last pipe ended. 0 is fine'):format(nth[n + 1] or n + 1 .. 'th')
  end,
  BASH_REMATCH = function(n)
    return n == 0 and 'what the last =~ found' or n and ('what group %d of the last =~ found'):format(n)
  end,
  FUNCNAME = function(n)
    return n == 0 and 'the name of the function that runs right now' or n == 1 and 'the name of the function that called this one' or nil
  end,
  BASH_LINENO = function(n)
    return n == 0 and 'the line where this function got called' or nil
  end,
}

local function zsh_answer(flags, rest)
  local name = rest:match('^([%a_][%w_]*)') or rest:match('^%$?[%d@*]') or rest
  local rows, words, i = {}, {}, 1
  while i <= #flags do
    local c = flags:sub(i, i)
    local mark, text = flags:match('^[sjlrIZ](%p)(.-)%1', i)
    local meaning = zsh_flags[c]
    if mark then
      text = visible(text)
      meaning = c == 's' and 'split at ' .. text or c == 'j' and 'joined with ' .. text or (c == 'l' or c == 'r') and ('filled up to %s characters on the %s'):format(text, c == 'l' and 'left' or 'right')
      i = i + select(2, flags:find('^[sjlrIZ](%p).-%1', i)) - i
    end
    if meaning then
      rows[#rows + 1] = { mark and c .. mark .. text .. mark or c, meaning }
      words[#words + 1] = meaning
    end
    i = i + 1
  end
  if #words == 0 then
    return
  end
  local short = ('$%s, %s'):format(name, table.concat(words, ', '))
  table.insert(rows, 1, { 'means', short })
  return short, rows
end

-- what's between ${ and }
---@param text string
---@param sort string which shell, or make
---@return string? short
---@return { [1]: string, [2]: string }[]? rows
local function braces(text, sort)
  local function one(short, ...)
    return short, { { 'means', short }, ... }
  end
  local flags, behind = text:match('^%(([^)]+)%)(.+)$')
  if flags then
    if sort ~= 'part' and (flags:find('^[%a@%%0]+$') or flags:find('^%a*[sjlrIZ](%p).-%1%a*$')) then
      return zsh_answer(flags, behind)
    end
    return
  end
  local counted, index = text:match('^#([%w_]+)(%b[])$')
  if counted and (index == '[@]' or index == '[*]') then
    return one('how many things are in ' .. counted)
  elseif text == '#' or text == '#@' or text == '#*' then
    return one('how many arguments there are')
  elseif text:find('^#[%w_]+$') or counted then
    return one(('how many characters %s has'):format(name_words(counted or text:sub(2), index and index:sub(2, -2)).words))
  end
  local arrow = text:sub(1, 1) == '!' and #text > 1
  local start, name = arrow and 2 or 1, nil
  name = text:match('^[%a_][%w_]*', start) or text:match('^%d+', start) or text:match('^[@*?$!_-]', start)
  if not name then
    return
  end
  local rest = text:sub(start + #name)
  index = rest:match('^%b[]')
  if index then
    rest, index = rest:sub(#index + 1), index:sub(2, -2)
  end
  local who = name_words(name, index)
  if arrow then
    if rest == '' and (index == '@' or index == '*') then
      return one(('the keys of %s, which are 0, 1, 2 … for a normal list'):format(name))
    elseif rest == '*' or rest == '@' then
      return one('the names of all variables that start with ' .. name)
    end
    who = { words = 'the value of the variable that ' .. who.words .. ' names', missing = 'there is none' }
    if rest == '' then
      return one(who.words, { 'like', ('if %s is HOME, this is what $HOME is'):format(name_words(name, index).words) })
    end
  end
  local whole = arrow and '!' .. name or name
  if rest == '' then
    if who.many then
      local star = index == '*' or name == '*'
      return one(who.many == 'arguments' and 'all arguments' or who.words, { 'in quotes', star and 'all of it is one text' or 'each one stays in one piece, even with spaces in it' })
    elseif index then
      local n = tonumber(index)
      local known = lists[name] and lists[name](n)
      if known then
        return one(known)
      end
      local what = sort ~= 'zsh' and (n == 0 and 'the first thing in %s' or n == -1 and 'the last thing in %s' or n and n > 0 and nth[n + 1] and 'the ' .. nth[n + 1] .. ' thing in %s')
        or n == -1 and 'the last thing in %s' or n and n > 0 and nth[n] and 'the ' .. nth[n] .. ' thing in %s' or 'what %s has at ' .. index
      return one(what:format(name))
    elseif name:find('^%d+$') then
      return one(name == '0' and 'the name of the script, the way it was started' or who.words)
    end
    return
  end
  local op = rest:match('^:?[-=?+]')
  if op then
    return default(who, op, rest:sub(#op + 1))
  end
  op = rest:match('^##?') or rest:match('^%%%%?')
  if op then
    return trim(who, whole .. (index and '[' .. index .. ']' or ''), op, rest:sub(#op + 1))
  end
  op = rest:match('^/[/#%%]?')
  if op then
    return replace(who, op, rest:sub(#op + 1))
  end
  op = rest:match('^%^%^?') or rest:match('^,,?') or rest:match('^~~?')
  if op then
    if #rest > #op then
      return
    end
    local v = who.many and who.words .. ', each' or who.words
    return one(cases[op][1]:format(v), { 'like', cases[op][2] }, { 'needs', 'bash 4, and macs come with 3.2' })
  end
  op = rest:match('^@(%a)$')
  if op and at[op] then
    return one(at[op]:format(who.words), { 'needs', op:find('[UuLKk]') and 'bash 5.1' or 'bash 4.4' })
  end
  if rest:sub(1, 1) == ':' then
    local letter = rest:match('^:(%a)$')
    if letter and modifiers[letter] and sort == 'zsh' then
      return one(modifiers[letter]:format(who.words))
    elseif not rest:find('^:%a$') or sort ~= 'zsh' then
      local from, length = rest:match('^:([^:]+):([^:]*)$')
      return substring(who, from or rest:sub(2), length, sort)
    end
  end
end

local special = {
  ['#'] = 'how many arguments there are', ['?'] = 'how the last command ended. 0 is fine, everything else is an error', ['$'] = 'the process id of this shell',
  ['!'] = 'the process id of the last command that was started in the background', ['@'] = 'all arguments', ['*'] = 'all arguments as one text',
  ['-'] = 'the options that are on in this shell, like himBH', ['_'] = 'the last argument of the command before',
  ['0'] = 'the name of the script, the way it was started',
}

-- $? and the others. quoted says whether it's in double quotes
local function dollar(char, quoted)
  local words = special[char] or nth[tonumber(char) or 0] and 'the ' .. nth[tonumber(char)] .. ' argument'
  if not words then
    return
  end
  local rows = { { 'means', words } }
  if char == '@' then
    rows[2] = quoted and { 'in quotes', 'each one stays in one piece, even with spaces in it' } or { 'careful', 'without quotes around it, an argument with spaces falls apart' }
  elseif char == '*' then
    rows[2] = quoted and { 'in quotes', 'with a space between them. "$@" keeps them apart' } or { 'careful', 'an argument with spaces falls apart. "$@" keeps it in one piece' }
  end
  return words, rows
end

-- options of set, bash and sh
local options = {
  e = 'stops at the first command that fails', u = "stops when it uses a variable that was never set", x = 'prints each command before it runs', v = 'prints each line as it gets read',
  n = 'only looks for mistakes, nothing runs', f = '* and ? stay as they are, instead of turning into file names', a = 'gives every variable to the programs it starts',
  C = "> can't overwrite a file", E = 'a trap for ERR also works in functions', T = 'traps for DEBUG and RETURN also work in functions', b = 'says right away when something in the background is done',
  h = 'remembers where programs are', m = 'what runs in the background gets its own process group', p = 'for scripts that run as somebody else', P = 'cd shows the real folder, not the link to it',
  B = '{a,b} turns into a b', H = '!! and the like bring back old commands', k = 'name=value works anywhere in a command', t = 'stops after one command',
}
local long = {
  allexport = 'a', braceexpand = 'B', errexit = 'e', errtrace = 'E', functrace = 'T', hashall = 'h', histexpand = 'H', keyword = 'k', monitor = 'm', noclobber = 'C', noexec = 'n', noglob = 'f',
  notify = 'b', nounset = 'u', onecmd = 't', physical = 'P', privileged = 'p', verbose = 'v', xtrace = 'x', pipefail = 'a pipe fails when any part of it fails, not only the last one',
  posix = 'does everything the way posix says', vi = 'the keys of vi for editing the line', emacs = 'the keys of emacs for editing the line', ignoreeof = "ctrl+d doesn't close the shell",
  history = 'remembers commands', ['interactive-comments'] = '# starts a comment when you type a command',
}
local shopts = {
  nullglob = 'a pattern like *.txt that fits no file turns into nothing', failglob = 'a pattern like *.txt that fits no file is an error', dotglob = '* also finds files that start with a dot',
  globstar = '** also goes through all folders below', extglob = 'patterns like !(a|b) and +(0) work', nocaseglob = '*.txt also finds a.TXT', nocasematch = "case and [[ don't care about upper and lowercase",
  lastpipe = "the last part of a pipe runs in this shell, so its variables stay", inherit_errexit = 'set -e also counts inside $( )', expand_aliases = 'aliases work in a script too',
  histappend = 'adds to the history file instead of overwriting it', checkwinsize = 'knows the size of the window after each command', cdspell = 'cd forgives small typos', autocd = 'the name of a folder is enough to go there',
  cmdhist = 'keeps a command with several lines as one', globasciiranges = '[a-z] means only a to z', localvar_inherit = 'a local variable starts with the value from outside', sourcepath = 'source looks through $PATH',
  dirspell = 'tab forgives typos in names of folders', huponexit = 'ends its background jobs when it closes', direxpand = 'tab fills in variables in a path', progcomp = 'tab knows more than file names',
  complete_fullquote = 'tab puts a backslash in front of every special character', promptvars = 'the prompt can have variables in it', login_shell = 'whether this is a login shell',
}

-- -euo pipefail, as rows. returns what's left when something in there isn't an option
---@return { [1]: string, [2]: string }[]? rows
local function option_rows(text)
  local rows, wants = {}, 0
  for word in text:gmatch('%S+') do
    local sign, letters = word:match('^([-+])(%a+)$')
    if letters then
      for letter in letters:gmatch('.') do
        if letter == 'o' then
          wants = wants + 1
          rows.sign = sign
        elseif not options[letter] then
          return
        else
          rows[#rows + 1] = { sign .. letter, (sign == '+' and 'not any more: ' or '') .. options[letter] }
        end
      end
    elseif wants > 0 and long[word] then
      wants = wants - 1
      local meaning = options[long[word]] or long[word]
      rows[#rows + 1] = { word, (rows.sign == '+' and 'not any more: ' or '') .. meaning }
    else
      return
    end
  end
  rows.sign = nil
  return #rows > 0 and wants == 0 and rows or nil
end

local function set_answer(text)
  local rows = option_rows(text)
  if not rows then
    return
  end
  local words = {}
  for _, row in ipairs(rows) do
    words[#words + 1] = row[2]
  end
  local all = ' ' .. text .. ' '
  local short = table.concat(words, ', and ')
  if #rows > 1 then
    local e, u, pipe = all:find('%-%a*e') or all:find('errexit'), all:find('%-%a*u') or all:find('nounset'), all:find('pipefail')
    local x = all:find('%-%a*x') or all:find('xtrace')
    short = e and not all:find('%+') and ('stops at the first error%s%s%s'):format(pipe and ', also inside a pipe' or '', u and (pipe and ',' or '') .. ' and at variables that were never set' or '',
      x and ', and prints each command' or '') or short
  end
  if all:find('%-%a*e') or all:find('%-o errexit') then
    rows[#rows + 1] = { 'careful', 'a command in an if, or in front of && and ||, may still fail' }
  end
  return short, rows
end

-- [ -f file ]. %s is what comes after it
local tests = {
  e = '%s exists', f = '%s is a file, and not a folder', d = '%s is a folder', r = '%s can be read', w = '%s can be written to', x = '%s can be run, or opened if it is a folder', s = "%s exists and isn't empty",
  L = '%s is a link', h = '%s is a link', p = '%s is a named pipe', S = '%s is a socket', b = '%s is a block device, like a disk', c = '%s is a character device, like a terminal', z = '%s is empty', n = "%s isn't empty",
  v = 'there is a variable called %s', u = '%s runs as its owner (setuid)', g = '%s runs as its group (setgid)', k = 'only the owner of a file in %s can delete it (sticky)', O = '%s belongs to you', G = '%s belongs to your group',
  N = '%s changed since it was last read', o = 'the option %s of the shell is on', R = '%s is a name for another variable', a = '%s exists',
}
local compares = {
  eq = '%s and %s are the same number', ne = '%s and %s are different numbers', lt = '%s is less than %s', le = '%s is %s or less', gt = '%s is more than %s', ge = '%s is %s or more',
  nt = '%s is newer than %s', ot = '%s is older than %s', ef = '%s and %s are the same file',
}
local streams = { ['0'] = 'the input comes from a terminal, and not from a file or a pipe', ['1'] = 'the output goes to a terminal, and not into a file or a pipe', ['2'] = 'errors go to a terminal, and not into a file or a pipe' }

-- where output can go
local OUT, ERR, IN, NULL = { is = 'out' }, { is = 'err' }, { is = 'in' }, { is = 'null' }

local function place(target)
  return target == '/dev/null' and NULL or { is = 'file', name = target }
end

-- the last letter of the word at i, with quotes and $( ) in it
---@param inside? boolean the command is in a string, so a quote can end it
local function word_end(line, i, inside)
  local start = i
  while i <= #line do
    local c = line:sub(i, i)
    if c == '\\' then
      i = i + 2
    elseif c == '"' or c == "'" then
      local close = (i == start or not inside) and line:find(c, i + 1, true)
      if not close then
        break
      end
      i = close + 1
    elseif c == '$' and line:find('^[({]', i + 1) then
      local _, close = line:find(line:sub(i + 1, i + 1) == '(' and '^%b()' or '^%b{}', i + 1)
      i = (close or i) + 1
    elseif c:find('[%s;|&()<>`]') then
      break
    else
      i = i + 1
    end
  end
  return math.min(i - 1, #line)
end

-- one > or < at i, with the file or number it's about
---@param inside? boolean
---@return { from: string, op: string, to: string, e: integer }?
local function redirect(line, i, inside)
  local from, op, to, e = line:match('^(%d?)([<>]&)(%d)()%f[^%w]', i)
  if not from then
    from, op, to, e = line:match('^(%d?)([<>]&)(%-)()', i)
  end
  if not from then
    local at_word
    from, op, at_word = line:match('^(&?)(>>?)%s*()', i)
    if from == '' or not from then
      from, op, at_word = line:match('^(%d?)([<>][>|]?)%s*()', i)
    end
    local last = from and word_end(line, at_word, inside)
    if not last or last < at_word then
      return
    end
    to, e = line:sub(at_word, last), last + 1
    op = from == '&' and '&' .. op or op
  end
  return { from = from ~= '' and from or op:sub(1, 1) == '<' and '0' or '1', op = op, to = to, e = e - 1 }
end

local function goes(where, what)
  if where == NULL then
    return what .. ' thrown away'
  elseif where.is == 'file' then
    return (where.add and 'get added to %s' or 'go into %s'):format(where.name)
  end
end

-- files that github's workflows read after each step
local github = {
  GITHUB_OUTPUT = 'name=value in there becomes an output of this step', GITHUB_ENV = 'name=value in there becomes a variable for the next steps',
  GITHUB_PATH = 'a folder in there gets added to PATH for the next steps', GITHUB_STEP_SUMMARY = "markdown in there shows up on the page of this run", GITHUB_STATE = 'for the part of an action that cleans up',
}

local streams_short = { ['0'] = 'the input', ['1'] = 'the output', ['2'] = 'errors' }

-- all the > and < of one command, in the order the shell does them
---@return string? short
---@return { [1]: string, [2]: string }[]? rows
---@return integer? e
---@return integer? files how many files are in there
local function redirects(line, i, inside)
  local now = { ['0'] = IN, ['1'] = OUT, ['2'] = ERR }
  local rows, last, files, odd = {}, nil, 0, false
  local at_i = i
  while true do
    local one = redirect(line, at_i, inside)
    if not one then
      break
    end
    local from, op, to = one.from, one.op, bare(one.to)
    local source = vim.trim(line:sub(at_i, one.e))
    local name = streams_short[from] or from
    if from == '&' then
      now['1'] = place(to)
      now['1'].add = now['1'] ~= NULL and op == '&>>' or nil
      now['2'] = now['1']
      rows[#rows + 1] = { source, to == '/dev/null' and 'throws the output and the errors away' or ('the output and the errors %s %s'):format(op == '&>>' and 'get added to' or 'go into', to) }
    elseif to == '-' and op:find('&') then
      now[from] = nil
      rows[#rows + 1] = { source, 'closes ' .. name }
      odd = true
    elseif op:find('&') then
      local target = now[to]
      now[from] = target or { is = 'other', name = to }
      rows[#rows + 1] = { source, ('%s %s to where %s %s right now'):format(name, from == '2' and 'go' or 'goes', streams_short[to] or to, to == '2' and 'go' or 'goes') }
      odd = odd or tonumber(from) > 2 or tonumber(to) > 2
    elseif op == '<' then
      now['0'] = place(to)
      rows[#rows + 1] = { source, to == '/dev/null' and 'the input is empty' or 'the input comes from ' .. to }
    elseif op == '<>' then
      odd = true
      rows[#rows + 1] = { source, ('%s is for reading and writing %s'):format(name, to) }
    else
      local target = place(to)
      if target ~= NULL then
        target.add = op == '>>' or nil
      end
      now[from] = target
      rows[#rows + 1] = {
        source, target == NULL and ('throws %s away'):format(name == 'errors' and 'errors' or name)
          or ('%s %s'):format(name, (goes(target, ''):gsub('^go', from == '2' and 'go' or 'goes'):gsub('^get', from == '2' and 'get' or 'gets'))) .. (op == '>|' and ', even with set -C' or ''),
      }
    end
    files = files + 1
    last = one.e
    local next = line:match('^%s*()', last + 1)
    if not line:find('^[%d&]?[<>]', next) or line:find('^&[^>]', next) or line:find('^[<>]%(', next) or line:find('^<<', next) then
      break
    end
    at_i = next
  end
  if not last then
    return
  end
  local out, err = now['1'], now['2']
  local piped = line:find('^%s*|[^|]', last + 1)
  local short, careful
  if odd and not (out == ERR and err == OUT) then
    short = #rows == 1 and rows[1][2] or nil
  elseif out == ERR and err == OUT then
    short = 'the output and the errors trade places'
  elseif out == ERR then
    short = 'the output goes to where errors go, so it stays out of pipes and files'
  elseif err == OUT and out == OUT then
    short = piped and 'errors go to the next command too, not only the output' or 'errors go to the same place as the output'
  elseif err == OUT and out ~= OUT then
    short = piped and 'only the errors go to the next command' or ('errors go to where the output went before, %s'):format(out == NULL and 'and the output gets thrown away' or 'and only the output goes into ' .. out.name)
    careful = not piped and ('for the errors to %s too, 2>&1 has to come last'):format(out == NULL and 'disappear' or 'go into ' .. (out.name or 'it')) or nil
  elseif out == err and out == NULL then
    short = 'throws the output and the errors away'
  elseif out == err and out.is == 'file' then
    short = ('the output and the errors %s'):format(goes(out, ''))
  elseif #rows == 1 then
    short = rows[1][2]
    if out == NULL then
      short = 'throws the output away, only errors are left'
    end
  end
  if not short then
    local words = {}
    for n, where in ipairs({ now['0'], out, err }) do
      local name = streams_short[tostring(n - 1)]
      if n == 1 and where and where ~= IN then
        words[1] = where == NULL and 'the input is empty' or where.name and 'the input comes from ' .. where.name or nil
      elseif where == NULL then
        words[#words + 1] = name .. (n == 3 and ' get' or ' gets') .. ' thrown away'
      elseif where and where.is == 'file' then
        words[#words + 1] = ('%s %s %s'):format(name, (where.add and 'get added to' or 'go into'):gsub('^%l+', n == 3 and '%0' or where.add and 'gets' or 'goes'), where.name)
      end
    end
    if #words == 0 then
      for n, row in ipairs(rows) do
        words[n] = row[2]
      end
    end
    short = #words == 2 and table.concat(words, ', and ') or table.concat(words, ', ')
  end
  if #rows == 1 then
    rows = { { 'means', short } }
  else
    table.insert(rows, 1, { 'means', short })
  end
  if careful then
    rows[#rows + 1] = { 'careful', careful }
  end
  local file = line:match('>>?%s*"?%${?(GITHUB_[%u_]+)', i)
  if file and github[file] then
    rows[#rows + 1] = { '$' .. file, github[file] }
  end
  local used = line:sub(i, last)
  local first, second = used:find('%f[%d]1%f[%D]'), used:find('%f[%d]2%f[%D]')
  if first or second then
    rows[#rows + 1] = first and second and { '1, 2', '1 is the output (stdout), 2 is for errors (stderr)' }
      or first and { '1', 'the output (stdout). 2 is for errors (stderr)' } or { '2', 'errors (stderr). 1 is the output (stdout)' }
  end
  return short, rows, last, files
end

-- {1..5} and a{b,c}, as the words they turn into. nil when there are too many or none
local function expand(word)
  local s, e = nil, nil
  local depth, start = 0, nil
  for i = 1, #word do
    local c = word:sub(i, i)
    if c == '{' and word:sub(i - 1, i - 1) ~= '$' then
      depth = depth + 1
      start = depth == 1 and i or start
    elseif c == '}' and depth > 0 then
      depth = depth - 1
      if depth == 0 then
        local inside = word:sub(start + 1, i - 1)
        if inside:find(',', 1, true) or inside:find('^%-?%w+%.%.%-?%w+') then
          s, e = start, i
          break
        end
      end
    end
  end
  if not s then
    return { word }
  end
  local before, inside, rests = word:sub(1, s - 1), word:sub(s + 1, e - 1), expand(word:sub(e + 1))
  local list = {}
  local from, to, step = inside:match('^(%-?%w+)%.%.(%-?%w+)%.%.(%-?%d+)$')
  if not from then
    from, to = inside:match('^(%-?%w+)%.%.(%-?%w+)$')
  end
  if from then
    local a, b = tonumber(from), tonumber(to)
    local letters = not a and #from == 1 and #to == 1 and from:find('%a') and to:find('%a')
    if letters then
      a, b = from:byte(), to:byte()
    elseif not a or not b or from:find('%a') or to:find('%a') then
      return { word }
    end
    step = math.max(math.abs(tonumber(step) or 1), 1)
    if math.abs(b - a) / step > 5000 then
      return
    end
    local width = (from:find('^%-?0%d') or to:find('^%-?0%d')) and math.max(#from, #to) or 0
    for n = a, b, a <= b and step or -step do
      list[#list + 1] = letters and string.char(n) or ('%0' .. width .. 'd'):format(n):gsub('^%%0d', '')
    end
  else
    local part, level = '', 0
    for c in inside:gmatch('.') do
      level = level + (c == '{' and 1 or c == '}' and -1 or 0)
      if c == ',' and level == 0 then
        list[#list + 1], part = part, ''
      else
        part = part .. c
      end
    end
    list[#list + 1] = part
  end
  local out = {}
  for _, middle in ipairs(list) do
    for _, piece in ipairs(from and { middle } or expand(middle) or {}) do
      for _, rest in ipairs(rests or {}) do
        out[#out + 1] = before .. piece .. rest
        if #out > 20000 then
          return
        end
      end
    end
  end
  return out
end

local function brace_answer(word)
  local list = expand(word)
  if not list or #list < 2 then
    return
  end
  local shown = {}
  for n, item in ipairs(list) do
    if #list <= 12 or n <= 5 or n == #list then
      shown[#shown + 1] = item == '' and '""' or item
    elseif n == 6 then
      shown[#shown + 1] = '…'
    end
  end
  local text = table.concat(shown, ' ')
  return 'turns into ' .. text, { { 'gives', text }, #list > 12 and { 'words', tostring(#list) } or nil }
end

local columns = {
  ['$0'] = 'the whole line', ['$NF'] = 'the last column of the line', NR = 'the number of the line', FNR = 'the number of the line in this file', NF = 'how many columns the line has',
  FS = 'what separates the columns of the input', OFS = 'what goes between columns that get printed', RS = 'what separates lines in the input', ORS = 'what goes after each line that gets printed',
  FILENAME = 'the name of the file it reads', SUBSEP = 'what goes between the keys of a[i, j]', RSTART = 'where match() found something', RLENGTH = 'how long the text is that match() found',
  FPAT = 'what a column looks like, as a regex', ENVIRON = 'the variables from outside',
}

-- the program of an awk command
local function awk(line, from, to, depth, hits)
  local text = line:sub(1, to)
  local function add(s, e, short, ...)
    hits[#hits + 1] = { s = s, e = e, depth = depth, title = 'awk', short = short, rows = { { 'means', short }, ... } }
  end
  local i = from
  while i <= to do
    local s, e, name = text:find('^!([%a_]%w*)%[%$0%]%+%+', i)
    if not s then
      s, e, name = text:find('^!([%a_]%w*)%[([^%]]+)%]%+%+', i)
    end
    if s then
      local key = text:sub(s, e):match('%[(.+)%]')
      add(s, e, key == '$0' and 'only the first of lines that are the same' or 'only the first line for each ' .. key,
        { 'how', ('%s counts how often each one came up. at the first time that is 0, and ! turns it into yes'):format(name) })
    else
      s, e = text:find('^F?NR%s*==%s*F?NR', i)
      if s then
        add(s, e, 'only true while it reads the first file')
      else
        s, e = text:find('^%$%(NF%s*%-%s*%d+%)', i)
        if s then
          local n = tonumber(text:sub(s, e):match('%d+'))
          add(s, e, ('the %s to last column of the line'):format(nth[n + 1] or n + 1 .. 'th'))
        else
          s, e = text:find('^%$%d+', i)
          if not s then
            s, e = text:find('^%$NF%f[^%w_]', i)
          end
          if not s and not text:sub(i - 1, i - 1):find('[%w_$]') then
            s, e = text:find('^%u+%f[^%w_]', i)
          end
          local word = s and text:sub(s, e)
          local n = word and tonumber(word:match('^%$(%d+)$'))
          local words = word and (columns[word] or n and ('the %s column of the line'):format(nth[n] or n .. 'th'))
          if words then
            add(s, e, words)
          end
        end
      end
    end
    i = (e or i) + 1
  end
end

local function looks_like_awk(line)
  return line:find('%f[%w]printf?%s*[%$"(]?%s*%$[%dN]') or line:find('%$NF%f[^%w]') or line:find('%$%d+%s*!?~%s*/') or line:find('%f[%w]g?sub%(/') or line:find('%f[%w]split%(%$%d')
    or line:find('^%s*NR%s*[=<>!]=?') or line:find('%f[%w]printf?%s+[%w_]+%[%$?%d')
end

-- whether a command can start at i
local function starts_command(line, i)
  local before = line:sub(1, i - 1)
  return before:find('^%s*$') or before:find('[;&|({!`"\']%s*$') or before:find('%f[%w]then%s+$') or before:find('%f[%w]do%s+$') or before:find('%f[%w]else%s+$') or before:find('%f[%w]sudo%s+$')
    or before:find('%f[%w]exec%s+$') or before:find('%f[%w]command%s+$') or before:find('%f[%w]builtin%s+$') or before:find('^%s*RUN%s') or before:find('%f[%w]%l+:%s+$') or before:find('^%s*%-%s+$') or before:find('^%s*[$>%%#]%s+$')
end

---@class whatis.ShellState
---@field hits whatis.Symbol[]
---@field sort string
---@field asked? boolean
---@field prefix string what's in front of a name, $ or $$ in a makefile

local read

-- the variable at i, where the $ is
---@return integer next
local function variable(state, line, i, quoted, depth, last)
  local hits, d = state.hits, #state.prefix
  local open = i + d
  local function add(e, short, rows)
    if short then
      hits[#hits + 1] = { s = i, e = e, depth = depth, short = short, rows = rows }
    end
  end
  local c = line:sub(open, open)
  if line:find('^%(%(', open) then
    local e = read(state, line, open + 2, ')', depth, last, 'sum')
    return line:sub(e + 1, e + 1) == ')' and e + 2 or e + 1
  elseif c == '(' then
    return read(state, line, open + 1, ')', depth, last) + 1
  elseif c == '{' then
    if line:find('^{{', open) or line:find('^{%s', open) then
      return open + 1
    end
    local n = #hits
    local e = read(state, line, open + 1, '}', depth + 1, last, quoted and 'quoted word' or 'word')
    if e > last then
      for k = #hits, n + 1, -1 do
        hits[k].depth = depth
      end
      return open + 1
    end
    local short, rows = braces(line:sub(open + 1, e - 1), state.sort)
    if short then
      add(e, short, rows)
    else
      for k = #hits, n + 1, -1 do
        hits[k].depth = hits[k].depth - 1
      end
    end
    return e + 1
  elseif c:find('[#?$!@*_0-9-]') and not (c == '_' and line:find('^[%w_]', open + 1)) then
    if (c == '#' or c == '$' or c == '!' or c == '-' or c == '*' or c == '?') and line:find('^[%w_{(]', open + 1) then
      return open + 1
    end
    if (c == '-' or c == '*') and not state.sure or c == '$' and state.sort == 'part' then
      return open + 1
    end
    if state.sure or c:find('[?#@!]') then
      add(open, dollar(c, quoted))
    end
    return open + 1
  end
  return open + 1
end

-- reads a line until it finds `stop`, and returns where that is
---@param how? 'sum'|'word'|'quoted word'|'quoted' sum is for $(( ))
---@return integer
function read(state, line, i, stop, depth, last, how)
  local hits = state.hits
  local quoted, sum, word = how == 'quoted' or how == 'quoted word', how == 'sum', how == 'word' or how == 'quoted word'
  local free = not quoted and not sum and not word -- where commands can be
  local test, from, operand = nil, i, i ---@type 'single'|'double'?, integer, integer
  local foreign = (line:find('%f[%w]if%s*%(') or line:find('%f[%w]for%s*%([^(]') or line:find('%f[%w]while%s*%([^(]')) and not line:find('%f[%w]then%f[%W]')
  while i <= last do
    local c = line:sub(i, i)
    if c == stop then
      return i
    elseif c == '\\' then
      i = i + 2
    elseif c == '$' and line:sub(i, i + #state.prefix - 1) == state.prefix then
      if not quoted and #state.prefix == 1 and line:sub(i + 1, i + 1) == "'" then
        local e = i + 2
        while e <= last and line:sub(e, e) ~= "'" do
          e = e + (line:sub(e, e) == '\\' and 2 or 1)
        end
        if e <= last and not word then
          local inside = line:sub(i + 2, e - 1)
          local names = {}
          for escape in inside:gmatch('\\.') do
            names[#names + 1] = unseen[escape] and escape .. ' is a ' .. unseen[escape] or nil
          end
          hits[#hits + 1] = {
            s = i, e = e, depth = depth, short = unseen[inside] and 'a ' .. unseen[inside] or 'text where escapes like \\n are turned into what they stand for',
            rows = { { 'means', unseen[inside] and 'a ' .. unseen[inside] or 'text where escapes like \\n are turned into what they stand for' }, #names > 1 and { 'here', table.concat(names, ', ') } or nil },
          }
        end
        i = e + 1
      else
        i = variable(state, line, i, quoted, depth, last)
      end
    elseif c == '"' and how ~= 'quoted word' then
      i = read(state, line, i + 1, '"', depth, last, 'quoted') + 1
    elseif c == '`' and stop ~= '`' then
      i = read(state, line, i + 1, '`', depth, last) + 1
    elseif quoted then
      i = i + 1
    elseif c == "'" then
      local e = line:find("'", i + 1, true) or last + 1
      e = math.min(e, last + 1)
      local before = line:sub(from, i - 1)
      if before:find('%f[%w][gmn]?awk%s[^|;]*$') then
        awk(line, i + 1, e - 1, depth, hits)
      elseif before:find('%f[%w]z?b?a?sh%s[^|;]*%-%a*c%s+$') or before:find('%f[%w]trap%s+$') or before:find('%f[%w]eval%s+$') or before:find('%f[%w]ssh%s[^|;]*$') or before:find('%f[%w]su%s[^|;]*%-c%s+$') then
        read(state, line, i + 1, "'", depth, e)
      end
      i = e + 1
    elseif c == '(' then
      i = read(state, line, i + 1, ')', depth, last, (sum or line:sub(i + 1, i + 1) == '(' and free) and 'sum' or nil) + 1
    elseif sum then
      local s, e, base, digits = line:find('^(%d+)#(%$%b{})', i)
      if not s then
        s, e, base, digits = line:find('^(%d+)#(%$?[%w_]+)', i)
      end
      if s and not line:sub(i - 1, i - 1):find('%w') then
        local n = tonumber(base) or 10
        local value = digits:find('^%w+$') and n <= 36 and tonumber(digits, n) or nil
        local short = digits:find('^%$') and base == '10' and ('%s as a normal number, even with zeros in front'):format(digits) or value and ('%s in base %s, which is %d'):format(digits, base, value) or ('%s in base %s'):format(digits, base)
        hits[#hits + 1] = {
          s = s, e = e, depth = depth, short = short,
          rows = { { 'means', short }, base == '10' and { 'without it', '08 and 09 are errors, because a 0 in front means base 8' } or nil },
        }
        i = e + 1
      else
        i = i + 1
      end
    elseif not free then
      i = i + 1
    elseif c == '#' and (i == 1 or line:find('^[%s;]', i - 1)) and not state.asked then
      return last + 1
    else
      local s, e, short, rows
      local before = i == from and ' ' or line:sub(i - 1, i - 1)
      local tag = c == '<' and (select(2, line:find('^<[^%s<>&($"][^%s<>&(]*>', i)) or select(2, line:find('^<[%a!?/][%w:_.-]*%s+[%w:_.-]+=["\'].->', i)) or select(2, line:find('^<%a[%w:_.-]*%s*/>', i)))
      if tag or c == '/' and line:find('^/>', i) then
        e = tag or i + 1
      elseif c == '[' and before:find('[%s;(&|!]') and line:find('^%[%[?%s', i) then
        test = line:find('^%[%[', i) and 'double' or 'single'
        e = test == 'double' and i + 1 or i
        operand = e + 1
      elseif c == ']' and before:find('%s') then
        test = nil
      elseif c == 't' and line:find('^test%s', i) and starts_command(line, i) then
        test = 'single'
        e = i + 3
        operand = e + 1
      elseif test and (line:find('^&&', i) or line:find('^||', i) or c == '!' and line:find('^!%s', i)) then
        e = c == '!' and i or i + 1
        operand = e + 1
      elseif test and c == '-' and before:find('%s') and line:find('^%-%a+%f[^%w=]', i) then
        local name = line:match('^%-(%a+)', i)
        local left = vim.trim(line:sub(operand, i - 1))
        local at_right = line:match('^%-%a+%s+()', i)
        local right = at_right and bare(line:sub(at_right, word_end(line, at_right)))
        right = right ~= '' and right or nil
        local binary = left ~= ''
        if binary and compares[name] and right then
          short = compares[name]:format(bare(left), right)
        elseif binary and (name == 'a' or name == 'o') then
          short = name == 'a' and 'and' or 'or'
          operand = i + 2
        elseif not binary and name == 't' and right then
          short = streams[right] or ('%s is a terminal'):format(right)
        elseif not binary and tests[name] and right and right ~= ']' and right ~= ']]' then
          short = tests[name]:format(right)
        end
        s, e = i, i + #name
        rows = short and { { 'true if', short } }
        if short == 'and' or short == 'or' then
          rows = { { 'means', short } }
        end
      elseif test and test == 'double' and c == '=' and line:find('^=~%s', i) then
        s, e = i, i + 1
        short = 'the text in front fits this regex'
        rows = { { 'true if', short }, { 'then', 'what it found is in ${BASH_REMATCH[0]}, and its groups are in [1], [2] …' } }
      elseif c == 's' and before:find('[^%w_/.-]') and line:find('^set%s+[-+]', i) and starts_command(line, i) then
        local text = line:match('^set%s+(%-%-)%f[%s%z;&|]', i)
        if text then
          _, e = line:find('^set%s+%-%-', i)
          s = i
          local behind = vim.trim(line:sub(e + 1))
          short = (behind == '' or behind:find('^[;&|#]')) and 'removes all arguments' or 'replaces the arguments $1, $2 … with what comes after it'
          rows = { { 'means', short } }
        else
          e = select(2, line:find('^set', i))
          while true do
            local next = select(2, line:find('^%s+[-+]?[%a-]+', e + 1))
            if not next or not option_rows(line:sub(i + 4, next)) and not option_rows(line:sub(i + 4, next) .. ' pipefail') then
              break
            end
            e = next
          end
          short, rows = set_answer(line:sub(i + 4, e))
          s = i
        end
        if not short then
          e = i + 2
        end
      elseif c == 's' and line:find('^shopt%s+%-%a', i) and starts_command(line, i) then
        local _, to, flag = line:find('^shopt%s+%-(%a+)', i)
        rows, e, s = {}, to, i
        while true do
          local _, next, name = line:find('^%s+([%l_]+)', e + 1)
          if not next or not shopts[name] then
            break
          end
          rows[#rows + 1] = { name, (flag:find('u') and 'not any more: ' or '') .. shopts[name] }
          e = next
        end
        short = rows[1] and rows[1][2]
      elseif c == '<' and line:find(state.sure and '^<<<[^<]' or '^<<<%s*["\'$]', i) and before ~= '<' then
        s, e, short = i, i + 2, 'the text after it is the input of the command'
        rows = { { 'means', short } }
      elseif c == '<' and line:find('^<<%-?%s*["\'\\]?[%a_][%w_]*["\']?%f[%s%z;|)&>]', i) and not before:find('[%w)<]')
        and not line:find('^<<%-?%s*[%w_]+>>', i) then
        local dash, quote, name
        s, e, dash, quote, name = line:find('^<<(%-?)%s*(["\'\\]?)([%a_][%w_]*)["\']?', i)
        short = ('the lines up to %s are the input'):format(name)
        rows = { { 'means', short }, { quote == '' and '$' or quote .. name .. quote:gsub('\\', ''), quote == '' and 'variables and commands in these lines get filled in' or 'because of the quotes, $ in these lines stays as it is' } }
        if dash ~= '' then
          rows[#rows + 1] = { '-', 'tabs at the start of the lines get removed' }
        end
      elseif (c == '<' or c == '>') and line:sub(i + 1, i + 1) == '(' and before:find('%s') then
        local close = select(2, line:find('^%b()', i + 1))
        s, e = i, i
        short = c == '<' and 'a file name, and in that file is what this command prints' or 'a file name, and what gets written to it goes into this command'
        rows = { { 'means', short }, close and { 'here', line:sub(i + 2, close - 1) } or nil }
      elseif c == '|' and line:find('^|&', i) then
        s, e, short = i, i + 1, 'the output and the errors go to the next command'
        rows = { { 'means', short }, { 'the same as', '2>&1 |' } }
      elseif state.sure and test ~= 'double' and not foreign and not (c == '>' and before:find('[=-]')) and not (c == '<' and before == '$') and (c:find('[<>&]') or c:find('%d') and not before:find('[%w_./:=-]') and line:find('^%d[<>]', i)) and (c ~= '&' or line:find('^&>', i)) then
        local to, n
        short, rows, to, n = redirects(line, i)
        if short then
          s, e = i, to
          if n == 1 and not line:sub(i, e):find('/dev/null') and not line:sub(i, e):find('&') then
            e = i + #line:match('^[%d&]?[<>][>|]?', i) - 1 -- the file can be anything, and isn't part of it
          end
        end
      elseif c == '{' and test ~= 'double' and (state.sure or line:find('^{,', i) or line:find('^{%w+%.%.%w', i)) then
        local start = line:sub(1, i - 1):match('()[^%s;|&()=`]*$')
        local _, to = line:find('^[^%s;|&()`]*', start)
        local text = line:sub(start, to)
        local _, quotes = text:gsub('["\']', '')
        local json = state.asked and (text:find('[{,]["\']?[%w_-]+["\']?:') or text:find('^{:') or text:find('^{%d+,%-?%d+}$')) -- or a format like {:,}
        if start >= from and quotes % 2 == 0 and text:find('{[^{}]*[,.][^{}]*}') and not json then
          short, rows = brace_answer(text)
          s, e = start, to
        end
      elseif c == ':' and state.sure and line:find('^:%s*$', i) and before:find('%s') and starts_command(line, i) then
        s, e, short = i, i, 'does nothing, and always works'
        rows = { { 'means', short } }
      end
      if short then
        hits[#hits + 1] = { s = s, e = e, depth = depth, short = short, rows = rows }
      end
      i = (e or i) + 1
    end
  end
  return last + 1
end

-- everything a line of a shell script has in it
---@param line string
---@param opts { sort: 'sh'|'zsh'|'part', sure?: boolean, asked?: boolean, prefix?: string }
---@return whatis.Symbol[]
function M.read(line, opts)
  local state = { hits = {}, sort = opts.sort, sure = opts.sure, asked = opts.asked, prefix = opts.prefix or '$' }
  if opts.sure and not opts.asked and looks_like_awk(line) and not line:find('%f[%w]awk%s') then
    awk(line, 1, #line, 0, state.hits)
    return state.hits
  end
  local from = line:match('^#!%s*/%S+()') -- #!/bin/bash -e
  if from then
    local text = vim.trim(line:sub(from)):gsub('^%-S%s+', ''):gsub('^[%w/.-]*sh%s*', '')
    local short, rows = set_answer(text)
    if short then
      state.hits[1] = { s = 1, e = #line, depth = 0, short = short, rows = rows }
    end
    return state.hits
  end
  read(state, line, 1, nil, 0, #line)
  return opts.sure and state.hits or vim.list_extend(state.hits, M.streams(line, true))
end

-- only 2>&1, > /dev/null and &>, which nothing else looks like
---@param line string
---@param more? boolean also >> with a path or a variable after it
---@return whatis.Symbol[]
function M.streams(line, more)
  local hits, i = {}, 1
  while true do
    local s = line:find('[%d&]?>', i)
    if not s then
      return hits
    end
    local before = s == 1 and ' ' or line:sub(s - 1, s - 1)
    local e
    if before:find('[%s"\'`)]') then
      local short, rows, to = redirects(line, s, true)
      local text = short and line:sub(s, to)
      if text and (text:find('/dev/null') or text:find('[12]>&[12]') or text:find('^&>>?%s*["\']?[/$]') or text:find('^&>>?%s*[%w_-]+%.%l+$') or text:find('^>&2')
        or more and text:find('^>>%s*["\']?[$~/.][%w_/{$]') and line:find('%S%s*>>', 1)) then
        hits[#hits + 1] = { s = s, e = to, depth = 0, short = short, rows = rows }
        e = to
      end
    end
    i = (e or s) + 1
    if not e and line:sub(s, s) ~= '>' then
      i = s + 2
    end
  end
end

-- what $@ and the others are in a makefile
local automatic = {
  ['@'] = 'the name of what gets made, from the left side of the rule', ['<'] = 'the first thing on the right side of the rule', ['^'] = 'everything on the right side of the rule, each only once',
  ['?'] = 'everything on the right side that is newer than what gets made', ['*'] = 'the part that % stands for in the name', ['+'] = 'everything on the right side of the rule, also when it is there twice',
  ['|'] = 'what comes after the | on the right side of the rule', ['%'] = 'the name of the file inside an archive, like foo.o in lib.a(foo.o)',
}
local assigns = {
  [':='] = 'works out the value once, right here', ['::='] = 'works out the value once, right here', [':::='] = 'works out the value once, right here', ['?='] = 'only sets it if it has no value yet, not even from outside',
  ['+='] = 'adds to what it has', ['!='] = 'runs the command after it, and takes what it prints', ['='] = 'works out the value each time it gets used',
}
local targets = {
  PHONY = "these aren't files, so make runs them every time", DEFAULT_GOAL = 'what make does when nobody says what', SUFFIXES = 'the endings for old rules like .c.o', SECONDARY = "make doesn't delete these when it's done",
  PRECIOUS = "make doesn't delete these when it gets stopped", INTERMEDIATE = "make deletes these when it's done", ONESHELL = 'all lines of a rule run in the same shell', DELETE_ON_ERROR = "a file gets deleted when the command that makes it fails",
  SILENT = "make doesn't print these commands", IGNORE = 'make goes on when one of these fails', NOTPARALLEL = 'runs one rule at a time, even with -j', EXPORT_ALL_VARIABLES = 'gives every variable to the commands', DEFAULT = 'for everything without a rule',
  LOW_RESOLUTION_TIME = 'these files only know their time in seconds', POSIX = 'does everything the way posix says',
}

---@param line string
---@param asked? boolean
---@param continued? fun(): boolean whether the line belongs to the one before it
---@return whatis.Symbol[]
function M.make(line, asked, continued)
  local hits = {}
  local function add(s, e, short, ...)
    hits[#hits + 1] = { s = s, e = e, depth = 0, title = 'make', short = short, rows = { { 'means', short }, ... } }
  end
  local recipe = line:find('^\t') ~= nil
  local i = 1
  while true do
    local s = line:find('$', i, true)
    if not s then
      break
    end
    local c = line:sub(s + 1, s + 1)
    if c == '$' then
      i = s + 2
    else
      local char, part = line:match('^%(([@<^?*+|%%])([DF])%)', s + 1)
      local name, from, to = line:match('^[({]([%w_.-]+):([^=(){}$]*)=([^=(){}$]*)[)}]', s + 1)
      if char then
        add(s, s + 4, ('only the %s of $%s: %s'):format(part == 'D' and 'folder' or 'file name', char, automatic[char]))
      elseif name then
        local e = line:find('[)}]', s + 1)
        if from:find('%', 1, true) then
          add(s, e, ('%s, with each name turned from %s into %s'):format(name, from, to), { '%', 'the part that stays the same' })
        else
          add(s, e, to == '' and ('%s without %s at the end of each name'):format(name, from) or from == '' and ('%s, with %s at the end of each name'):format(name, to)
            or ('%s, with %s at the end of each name turned into %s'):format(name, from, to))
        end
      elseif automatic[c] and c ~= '' then
        add(s, s + 1, automatic[c])
      end
      i = s + 2
    end
  end
  if asked and #hits > 0 then
    return hits
  end
  local signs = line:match('^\t%s*([@+-]+)')
  local e = signs and select(2, line:find('^\t%s*[@+-]+'))
  local flag = signs and signs:find('[+-]') and (signs:find('%-.*%-') or line:find('^%a%f[^%w]', e + 1) or continued and continued())
  if signs and not flag then
    local words = {}
    for c in signs:gmatch('.') do
      words[#words + 1] = c == '@' and "make doesn't print this command" or c == '-' and 'make goes on if it fails' or 'it also runs with make -n'
    end
    add(e - #signs + 1, e, table.concat(words, ', and '))
  end
  if not recipe then
    local from, sign, to = line:match('^%s*[%w_.-]+%s*()([:?+!]*=)()')
    if not sign then
      from, sign, to = line:match('^%s*%l+%s+[%w_.-]+%s*()([:?+!]*=)()') -- export A := b
    end
    if sign and assigns[sign] then
      add(from, to - 1, assigns[sign])
    end
    local dot = line:match('^%.([%u_]+)%f[%s:=]')
    if dot and targets[dot] then
      add(1, #dot + 1, targets[dot])
    end
    local left, right = line:match('^([^:=#]*%%[^:=#]*):%s*([^:=#;]*%%[^#;]*)')
    if left and not line:find('^[^#]*:=') then
      local at_i = line:find('%', 1, true)
      add(at_i, at_i, 'any name, and the same one on both sides', { 'here', ('%s gets made from %s'):format(vim.trim(left), vim.trim(right)) })
    end
    local bar = line:match('^[^:=#|]+:[^=|#]*()|%s*[^%s|]')
    if bar then
      add(bar, bar, "what's after it only has to be there. it doesn't matter when it changed")
    end
  end
  return hits
end

M.options = options

return M
