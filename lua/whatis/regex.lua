-- reads a regular expression or a lua pattern and says in words what it matches
local M = {}

-- on arm64 macs luajit compiles the loops over sets of characters wrong, some even never end
if jit then
  jit.off(true, true)
end

local inf = math.huge
local BROKEN = {} -- thrown for a pattern that can't be read

---@class whatis.Regex
---@field is 'options'|'row'|'group'|'set'|'text'|'any'|'edge'|'back'|'flags'|'pair'
---@field source string the piece of the pattern it was read from
---@field min integer how often it's there
---@field max number
---@field lazy? boolean
---@field greedy? boolean gives nothing back
---@field text? string
---@field has? table<integer, boolean> the ascii characters of a set
---@field more? table[] and the others
---@field inverted? boolean
---@field lines? boolean whether any character can be a line break
---@field at? string
---@field set? whatis.Regex
---@field body? whatis.Regex
---@field head? string what a group starts with
---@field look? string
---@field number? integer
---@field name? string
---@field place? boolean
---@field to? integer|string
---@field open? string
---@field close? string
---@field flags? any
---@field [integer] whatis.Regex

-- which of the first 128 characters are in these ranges
local function members(...)
  local has = {}
  for _, range in ipairs({ ... }) do
    for b = range:byte(1), range:byte(-1) do
      has[b] = true
    end
  end
  return has
end

local posix = {
  alpha = members('az', 'AZ'), digit = members('09'), alnum = members('az', 'AZ', '09'), upper = members('AZ'), lower = members('az'),
  space = members('\t\r', ' '), blank = members('\t', ' '), punct = members('!/', ':@', '[`', '{~'), xdigit = members('09', 'af', 'AF'),
  cntrl = members('\1\31', '\127'), print = members(' ~'), graph = members('!~'), word = members('az', 'AZ', '09', '_'),
}
local classes = { d = posix.digit, s = posix.space, w = posix.word, h = posix.blank }
local lua_classes = {
  a = posix.alpha, c = posix.cntrl, d = posix.digit, g = posix.graph, l = posix.lower, p = posix.punct, s = posix.space, u = posix.upper,
  w = posix.alnum, x = posix.xdigit,
}

-- the kinds of characters unicode has names for. has is what they are in ascii
local properties = {
  L = { 'letter of any language', 'letters of any language', has = posix.alpha }, N = { 'digit of any script', 'digits of any script', has = posix.digit },
  Lu = { 'uppercase letter of any language', 'uppercase letters of any language', has = posix.upper },
  Ll = { 'lowercase letter of any language', 'lowercase letters of any language', has = posix.lower },
  P = { 'punctuation character', 'punctuation characters', has = members('!#', '%*', ',/', ':;', '?@', '[]', '_', '{', '}') },
  S = { 'symbol', 'symbols', has = members('$', '+', '<>', '^', '`', '|', '~') }, Z = { 'space', 'spaces', has = members(' ') },
  M = { 'accent', 'accents', from = 0x301 }, Emoji = { 'emoji', 'emoji', from = 0x1f642 }, Han = { 'chinese character', 'chinese characters', from = 0x4e2d },
}
for name, same in pairs({
  Letter = 'L', Alphabetic = 'L', Alpha = 'L', IsAlphabetic = 'L', Uppercase = 'Lu', Lowercase = 'Ll', Nd = 'N', Number = 'N', Punctuation = 'P',
  Punct = 'P', Symbol = 'S', Zs = 'Z', Separator = 'Z', Mn = 'M', Mark = 'M', Emoji_Presentation = 'Emoji', Extended_Pictographic = 'Emoji',
  ['Script=Han'] = 'Han', ['sc=Han'] = 'Han', IsHan = 'Han',
}) do
  properties[name] = properties[same]
end

-- parts of unicode that people write as a range
local blocks = {
  { 0x4e00, 0x9fa5, 0x9fff, 'chinese characters' }, { 0x3400, 0x4db5, 0x4dbf, 'rare chinese characters' }, { 0x3040, 0x309f, 0x309f, 'hiragana' },
  { 0x30a0, 0x30ff, 0x30ff, 'katakana' }, { 0xac00, 0xd7a3, 0xd7af, 'korean syllables' }, { 0x400, 0x4ff, 0x4ff, 'cyrillic letters' },
  { 0x410, 0x44f, 0x44f, 'cyrillic letters' }, { 0xc0, 0xff, 0x24f, 'letters with accents' }, { 0xd800, 0xdfff, 0xdfff, 'halves of emoji' },
  { 0x80, 0xffff, 0x10ffff, 'anything outside of ascii' }, { 0x100, 0xffff, 0x10ffff, 'most letters of other languages' },
  { 0x300, 0x36f, 0x36f, 'accents' }, { 0x600, 0x6ff, 0x6ff, 'arabic letters' }, { 0x1f600, 0x1f64f, 0x1f64f, 'emoji' },
}

local escaped = { n = 10, r = 13, t = 9, f = 12, v = 11, a = 7, e = 27, ['0'] = 0 }

---@param text string
---@param sort? 'lua'|'basic' basic is what grep and sed read without -E
---@param flags? string
---@return whatis.Regex?
function M.read(text, sort, flags)
  local i, groups = 1, 0
  local seen = { i = false, m = false, s = false, x = false }
  for flag in (flags or ''):gmatch('.') do
    seen[flag] = true
  end

  -- goes on after the pattern if that's what comes next
  local function take(pattern)
    local _, e, a, b = text:find('^' .. pattern, i)
    if e then
      local from = i
      i = e + 1
      return a or text:sub(from, e), b
    end
  end
  local function need(found)
    return found or error(BROKEN, 0)
  end

  local function character()
    return vim.fn.char2nr(take('[\194-\244][\128-\191]+') or need(take('.')), true)
  end

  -- what's after a backslash if that's one character, as its number
  local function code()
    local hex = take('x(%x%x)') or take('x{(%x+)}') or take('u(%x%x%x%x)') or take('u{(%x+)}') or take('U(%x%x%x%x%x%x%x%x)')
    if hex then
      return tonumber(hex, 16)
    end
    local octal = take('(0[0-7]?[0-7]?)') or take('([1-3][0-7][0-7])')
    if octal then
      return tonumber(octal, 8)
    end
    local control = take('c(%a)')
    if control then
      return control:upper():byte() - 64
    end
    local letter = take('[nrtfvae]')
    return letter and escaped[letter] or character()
  end

  -- \d, \W and \p{L} for a set or on their own
  local function class(set)
    local letter = take(sort == 'lua' and '[acdglpsuwxACDGLPSUWX]' or '[dswhDSWH]')
    if letter then
      local has = (sort == 'lua' and lua_classes or classes)[letter:lower()]
      local negated = letter:find('%u') ~= nil
      set.rest = set.rest or negated
      for b = 0, 127 do
        if (has[b] or false) ~= negated then
          set.has[b] = true
        end
      end
      return true
    end
    local kind, name = nil, nil
    if sort ~= 'lua' then
      kind, name = take('([pP]){%^?([%w_=]+)}')
      if not kind then
        kind, name = take('([pP])(%u)')
      end
    end
    if kind then
      set.more[#set.more + 1] = properties[name] or { 'character that is ' .. name, 'characters that are ' .. name }
      set.odd = set.odd or kind == 'P'
      return true
    end
  end

  local function range(set, from, to)
    need(from <= to)
    for b = from, math.min(to, 127) do
      set.has[b] = true
    end
    if to > 127 then
      local words
      for _, block in ipairs(blocks) do
        words = words or from >= block[1] - 1 and from <= block[1] + 1 and to >= block[2] - 1 and to <= block[3] and block[4]
      end
      from = math.max(from, 128)
      words = words or from == to and vim.fn.nr2char(from, true) or ('U+%04X to U+%04X'):format(from, to)
      set.more[#set.more + 1] = { words, words, from = from, to = to }
    end
  end

  -- one thing in [...]. gives back its number if it can start a range
  local function member(set)
    local name = take('%[:%^?(%a+):%]')
    if name then
      for b in pairs(need(posix[name])) do
        set.has[b] = true
      end
      return
    end
    if sort == 'basic' or not take(sort == 'lua' and '%%' or '\\') then
      return character()
    elseif class(set) then
      need(not set.odd)
      return
    end
    return sort == 'lua' and character() or take('b') and 8 or code()
  end

  local function set()
    local node = { is = 'set', has = {}, more = {}, inverted = take('%^') ~= nil }
    if text:find('^%]', i) and not text:find('%]', i + 1) then -- [^] is anything in javascript
      i = i + 1
      return need(node.inverted) and { is = 'any', lines = true }
    end
    local first = true
    while first or not take('%]') do
      first = false
      need(i <= #text and not text:find('^&&', i))
      local from = member(node)
      if from and text:find('^%-[^%]]', i) then
        i = i + 1
        local to = member(node)
        if to then
          range(node, from, to)
        else -- the - in [a-\d] is only a -
          range(node, from, from)
          range(node, 45, 45)
        end
      elseif from then
        range(node, from, from)
      end
    end
    if seen.i then
      for b = 65, 90 do
        local either = node.has[b] or node.has[b + 32]
        node.has[b], node.has[b + 32] = either, either
      end
    end
    -- [^\W_] is a double no, and [\s\S] is anything
    if node.rest then
      local has, full = {}, true
      for b = 0, 127 do
        has[b] = not node.has[b] or nil
        full = full and node.has[b]
      end
      if full and not node.inverted then
        return { is = 'any', lines = true }
      end
      node.has, node.inverted, node.rest = has, not node.inverted, nil
    end
    return node
  end

  local options

  local function group()
    local start = i
    local node = { is = 'group' }
    if sort == 'lua' then
      groups = groups + 1
      node.number, node.head = groups, '('
      if take('%)') then
        node.place = true
        return node
      end
      node.body = options()
      need(take('%)'))
      return node
    end
    local same = sort ~= 'basic' and take('%?P=([%w_]+)%)')
    if same then
      return { is = 'back', to = same }
    end
    local name = sort ~= 'basic' and (take("%?P?<([%a_][%w_]*)>") or take("%?'([%a_][%w_]*)'"))
    if name then
      groups = groups + 1
      node.number, node.name = groups, name
    elseif sort ~= 'basic' and take('%?') then
      local on = take('([%^%a]*%-?%a*)%)')
      if on then
        need(on ~= '' and on ~= 'R')
        for flag in on:match('^%^?(%a*)'):gmatch('.') do
          seen[flag] = true
        end
        return { is = 'flags', flags = on }
      end
      local kind = take('[:=!>|]') or take('<[=!]')
      if not kind then
        for flag in need(take('([%^%a]*%-?%a*):')):match('^%^?(%a*)'):gmatch('.') do
          seen[flag] = true
        end
      end
      node.look = kind and kind:find('[=!]') and kind or nil
    else
      groups = groups + 1
      node.number = groups
    end
    node.head = (sort == 'basic' and '\\(' or '(') .. text:sub(start, i - 1)
    node.body = options()
    need(take(sort == 'basic' and '\\%)' or '%)'))
    return node
  end

  local edges = { A = 'start', z = 'end', Z = 'end', b = 'word', B = 'no word', G = 'last', ['<'] = 'word start', ['>'] = 'word end' }

  local function escape()
    local found = { is = 'set', has = {}, more = {} }
    if class(found) then
      if found.rest then
        for b = 0, 127 do
          found.has[b] = not found.has[b] or nil
        end
        found.inverted, found.rest = true, nil
      end
      found.inverted = found.inverted or found.odd
      return found
    end
    if sort == 'lua' then
      local open, close = take('b(.)(.)')
      if open then
        return { is = 'pair', open = open, close = close }
      elseif take('f%[') then
        return { is = 'edge', at = 'frontier', set = set() }
      end
      local number = take('%d')
      return number and { is = 'back', to = tonumber(number) } or { is = 'text', text = vim.fn.nr2char(character(), true) }
    end
    local edge = take(sort == 'basic' and '[b<>]' or '[AzZbBG]')
    if edge then
      return { is = 'edge', at = edges[edge] }
    elseif take('K') then
      return { is = 'edge', at = 'keep' }
    elseif take('R') then
      return { is = 'text', text = '\n' }
    end
    local plain = take('Q(.-)\\E') or take('Q(.*)')
    if plain then
      return { is = 'text', text = plain }
    end
    local name = take('k<([%w_]+)>') or take('k{([%w_]+)}') or take("k'([%w_]+)'") or take('g{?(%d+)}?') or take('([1-9])')
    if name then
      return { is = 'back', to = tonumber(name) or name }
    end
    return { is = 'text', text = vim.fn.nr2char(code(), true) }
  end

  local function atom()
    if sort == 'lua' then
      if take('%%') then
        return escape()
      elseif take('%(') then
        return group()
      elseif text:find('^%$$', i) then
        i = i + 1
        return { is = 'edge', at = 'end' }
      end
    elseif sort == 'basic' and take('\\%(') or sort ~= 'basic' and take('%(') then
      return group()
    elseif take('\\') then
      need(i <= #text)
      return escape()
    elseif take('%^') then
      return { is = 'edge', at = seen.m and 'line start' or 'start' }
    elseif take('%$') then
      return { is = 'edge', at = seen.m and 'line end' or 'end' }
    end
    if take('%[') then
      return set()
    elseif take('%.') then
      return { is = 'any', lines = seen.s }
    end
    need(sort or not text:find('^[*+?]', i)) -- nothing in front of it to repeat
    return { is = 'text', text = vim.fn.nr2char(character(), true) }
  end

  -- how often the thing in front is there
  local function amount(node)
    node.min, node.max = 1, 1
    if sort == 'lua' and (node.is == 'group' or node.is == 'edge' or node.is == 'back' or node.is == 'pair') then
      return
    end
    local sign = take('%*') or sort ~= 'basic' and take('[+?]') or sort == 'basic' and take('\\[+?]') or sort == 'lua' and take('%-')
    if sign then
      sign = sign:sub(-1)
      node.min, node.max, node.lazy = sign == '+' and 1 or 0, sign == '?' and 1 or inf, sign == '-' or nil
    elseif sort ~= 'lua' then
      local min, max = take(sort == 'basic' and '\\{(%d*)(,?%d*)\\}' or '{(%d*)(,?%d*)}')
      if not min then
        return
      elseif min == '' and #max < 2 then -- {} and {,} are only text
        i = i - #min - #max - (sort and 4 or 2)
        return
      end
      node.min = tonumber(min) or 0
      node.max = max == '' and node.min or tonumber((max or ''):sub(2), 10) or inf
      need(node.min <= node.max)
    end
    if sort then
      return
    elseif node.max > node.min or sign then
      node.lazy = take('%?') and true or nil
      node.greedy = not node.lazy and take('%+') and true or nil
    end
    need(not text:find('^[*+?]', i))
  end

  local function row()
    local node = { is = 'row', min = 1, max = 1 }
    local from = i
    if sort == 'lua' and i == 1 and take('%^') then
      node[1] = { is = 'edge', at = 'start', source = '^', min = 1, max = 1 }
    end
    while i <= #text do
      if sort == 'basic' and text:find('^\\[|)]', i) or not sort and text:find('^[|)]', i) or sort == 'lua' and text:find('^%)', i) then
        break
      elseif seen.x and (take('%s+') or take('#.*')) then
        node.spaced = true
      else
        local start = i
        local part = atom()
        amount(part)
        part.source = text:sub(start, i - 1)
        node[#node + 1] = part
      end
    end
    node.source = text:sub(from, i - 1)
    return node
  end

  function options()
    local from, list = i, { is = 'options', min = 1, max = 1, row() }
    while sort ~= 'lua' and take(sort == 'basic' and '\\|' or '|') do
      list[#list + 1] = row()
    end
    list.source = text:sub(from, i - 1)
    return #list == 1 and list[1] or list
  end

  local ok, tree = pcall(function()
    local all = options()
    need(i > #text)
    return all
  end)
  if ok then
    tree.flags = seen
    return tree
  elseif tree ~= BROKEN then
    error(tree, 0)
  end
end

local names = {
  [' '] = { 'a space', 'spaces' }, ['\n'] = { 'a line break', 'line breaks' }, ['\t'] = { 'a tab', 'tabs' }, ['\r'] = { 'a carriage return', 'carriage returns' },
  ['\0'] = { 'a null byte', 'null bytes' }, ['\27'] = { 'escape', 'escapes' }, ['\b'] = { 'a backspace', 'backspaces' }, ['\f'] = { 'a form feed', 'form feeds' },
}

local function quoted(text)
  return names[text] and names[text][1] or text:find('"', 1, true) and "'" .. text .. "'" or '"' .. text .. '"'
end

local function either(list)
  if #list == 0 then
    return 'nothing'
  end
  if #list > 8 then
    return ('%s or %d others'):format(table.concat(list, ', ', 1, 6), #list - 6)
  end
  return #list == 1 and list[1] or table.concat(list, ', ', 1, #list - 1) .. ' or ' .. list[#list]
end

local function a(word)
  return (word:find('^[aeiou]') and 'an ' or 'a ') .. word
end

-- what's in a set: whole kinds of characters, with singular and plural, and what's left
---@return { [1]: string, [2]: string }[] kinds
---@return string[] single
local function parts(set)
  local left, kinds, single = {}, {}, {}
  for b, has in pairs(set.has) do
    left[b] = has or nil
  end
  -- how many of the characters in a range are there, and how many there could be
  local function count(range)
    local n, from, to = 0, range:byte(1), range:byte(-1)
    for b = from, to do
      n = n + (left[b] and 1 or 0)
    end
    return n, to - from + 1
  end
  local function kind(one, many, ...)
    local ranges = { ... }
    for _, range in ipairs(ranges) do
      local n, all = count(range)
      if n < all then
        return false
      end
    end
    for _, range in ipairs(ranges) do
      for b = range:byte(1), range:byte(-1) do
        left[b] = nil
      end
    end
    kinds[#kinds + 1] = { one, many }
    return true
  end
  local _ = kind('ascii character', 'ascii characters', '\0\127') or kind('ascii character', 'ascii characters', '\1\127')
    or kind('printable ascii character', 'printable ascii characters', ' ~') or kind('visible ascii character', 'visible ascii characters', '!~')
  _ = kind('control character', 'control characters', '\1\31')
  local low, high = count('af'), count('AF')
  if low + high >= 6 and low % 6 == 0 and high % 6 == 0 and count('gz') + count('GZ') == 0 then
    _ = kind('hex digit', 'hex digits', '09', low == 6 and 'af' or 'AF', high == 6 and 'AF' or 'af')
  end
  _ = kind('letter', 'letters', 'az', 'AZ') or kind('lowercase letter', 'lowercase letters', 'az') or kind('uppercase letter', 'uppercase letters', 'AZ')
  _ = kind('digit', 'digits', '09')
  if kind('whitespace character', 'whitespace characters', '\t\n', '\r', ' ') then
    left[11], left[12] = nil, nil
  end
  local b = 0
  while b < 128 do
    local to = b
    while left[b] and left[to + 1] do
      to = to + 1
    end
    if to - b >= 3 then
      local first, last = string.char(b), string.char(to)
      local what = first:find('%d') and last:find('%d') and 'digit' or first:find('%a') and last:find('%a') and 'letter' or 'character'
      first, last = names[first] and names[first][1] or first, names[last] and names[last][1] or last
      kinds[#kinds + 1] = { ('%s from %s to %s'):format(what, first, last), ('%ss from %s to %s'):format(what, first, last) }
      b = to
    elseif left[b] then
      single[#single + 1] = string.char(b)
    end
    b = b + 1
  end
  for _, more in ipairs(set.more) do
    kinds[#kinds + 1] = more
  end
  return kinds, single
end

-- "a digit", "digits", "one of: letters, digits, _ . -" and "of: letters, digits, _ . -"
local function described(set, plural)
  local kinds, single = parts(set)
  local list = vim.tbl_map(function(kind)
    return kind[plural and 2 or 1]
  end, kinds)
  if #single <= (#kinds == 0 and 3 or 1) and #kinds < 4 then
    if #list > 0 and not plural then
      list[1] = a(list[1])
    end
    for _, char in ipairs(single) do
      list[#list + 1] = plural and names[char] and names[char][2] or quoted(char)
    end
    if not plural or #kinds > 0 or #single == 1 then
      return either(list)
    end
    return 'of: ' .. table.concat(single, ' ')
  end
  list = vim.tbl_map(function(kind)
    return kind[2]
  end, kinds)
  list[#list + 1] = #single > 0 and table.concat(vim.tbl_map(function(char)
    return names[char] and names[char][1]:gsub('^an? ', '') or char
  end, single), ' ') or nil
  return (plural and 'of: ' or 'one of: ') .. table.concat(list, ', ')
end

-- every text a piece can be, if that's only a few
---@param node whatis.Regex
---@param once? boolean
---@return string[]?
local function texts(node, once)
  local list = {}
  if node.is == 'text' then
    list[1] = not node.text:find('%c') and vim.fn.strchars(node.text) == #node.text and node.text or nil
  elseif node.is == 'set' and not node.inverted and #node.more == 0 then
    local kinds, single = parts(node)
    list = #kinds == 0 and #single <= 3 and not table.concat(single):find('[%c ]') and single or {}
  elseif node.is == 'row' then
    list[1] = #node > 0 and '' or nil
    for _, part in ipairs(node) do
      local both = {}
      for _, text in ipairs(texts(part) or {}) do
        for _, start in ipairs(list) do
          both[#both + 1] = start .. text
        end
      end
      list = #both <= 60 and both or {}
    end
  elseif node.is == 'options' then
    for _, option in ipairs(node) do
      local some = texts(option)
      if not some then
        return
      end
      vim.list_extend(list, some)
    end
  elseif node.is == 'group' and not node.look and not node.place then
    list = texts(node.body) or {}
  end
  if #list == 0 or #list > 60 then
    return
  elseif not once and node.min == 0 and node.max == 1 then
    table.insert(list, 1, '')
  elseif not once and node.max ~= 1 then
    return
  end
  local out, known = {}, {}
  for _, text in ipairs(list) do
    if not known[text] then
      known[text], out[#out + 1] = true, text
    end
  end
  return out
end

local function often(node)
  local min, max = node.min, node.max
  return min == max and tostring(min) or max == inf and min .. ' or more' or min == 0 and 'up to ' .. max
    or min .. (max == min + 1 and ' or ' or ' to ') .. max
end

local places = {
  start = 'the start', ['end'] = 'the end', ['line start'] = 'the start of a line', ['line end'] = 'the end of a line', word = 'the edge of a word',
  ['no word'] = 'not at the edge of a word', ['word start'] = 'the start of a word', ['word end'] = 'the end of a word',
  last = 'where the last match ended', keep = "what came before isn't part of the match",
}

local looks = {
  ['='] = 'only if %s comes next', ['!'] = "only if %s doesn't come next", ['<='] = 'only if %s comes before', ['<!'] = "only if %s doesn't come before",
  ['=.*'] = 'only if there is %s further on', ['!.*'] = "only if there isn't %s further on",
}

M.flags = {
  g = 'every match', i = 'upper and lower case are the same', m = '^ and $ also fit at line breaks', s = '. also fits line breaks',
  u = 'reads unicode', v = 'reads unicode', y = 'only right after the last match', x = "spaces in it don't count", d = 'tells where each group is',
}

local words

-- pieces of a row that are only text share one line
local function pieces(row)
  local list = {}
  for _, node in ipairs(row) do
    local some = not node.number and texts(node) or nil
    local last = list[#list]
    if some and last and last.some and #some * #last.some <= 6 then
      local both = {}
      for _, start in ipairs(last.some) do
        for _, text in ipairs(some) do
          both[#both + 1] = start .. text
        end
      end
      last.some, last.source, last.node = both, last.source .. node.source, nil
    else
      list[#list + 1] = { some = some, source = node.source, node = node }
    end
  end
  for _, piece in ipairs(list) do
    if piece.node then
      piece.words = words(piece.node)
    else
      local filled = vim.tbl_filter(function(text)
        return text ~= ''
      end, piece.some)
      piece.words = (#filled < #piece.some and 'maybe ' or '') .. either(vim.tbl_map(quoted, filled))
    end
  end
  return list
end

---@param node whatis.Regex
---@return string
function words(node)
  local once, maybe = node.min == 1 and node.max == 1, node.min == 0 and node.max == 1
  local out
  if node.is == 'set' and node.inverted then
    local list = described(node, not once and not maybe):gsub('^one of: ', ': '):gsub('^of: ', ': '):gsub('^([^:])', ' %1')
      :gsub('a? ?whitespace characters?', 'whitespace')
    out = (once and 'any character' or maybe and 'maybe any character' or often(node) .. ' characters') .. ' except' .. list
  elseif node.is == 'set' then
    out = once and described(node) or maybe and 'maybe ' .. described(node) or often(node) .. ' ' .. described(node, true)
  elseif node.is == 'any' then
    out = once and 'any character' or maybe and 'maybe any character' or node.min == 0 and node.max == inf and 'anything' or often(node) .. ' characters'
    out = out .. (node.lines and ', line breaks too' or '')
  elseif node.is == 'text' then
    local name = names[node.text]
    out = once and quoted(node.text) or maybe and 'maybe ' .. quoted(node.text) or often(node) .. ' ' .. (name and name[2] or quoted(node.text))
  elseif node.is == 'edge' then
    if node.at == 'frontier' then
      out = 'where ' .. described(node.set, true) .. (node.set.inverted and ' end' or ' start')
    else
      out = places[node.at]
    end
  elseif node.is == 'back' then
    out = 'the same as group ' .. (type(node.to) == 'string' and '"' .. node.to .. '"' or node.to)
    out = once and out or maybe and 'maybe ' .. out or often(node) .. ' times ' .. out
  elseif node.is == 'pair' then
    out = ('from "%s" to the "%s" that closes it'):format(node.open, node.close)
  elseif node.is == 'flags' then
    local list = {}
    for flag in node.flags:gmatch('%a') do
      list[#list + 1] = M.flags[flag]
    end
    out = node.flags:find('-', 1, true) and 'other settings from here on' or #list > 0 and table.concat(list, ', ') or 'settings'
  elseif node.is == 'row' then
    local list = vim.tbl_map(function(piece)
      return piece.words
    end, pieces(node))
    local first = #list > 1 and list[1] == places.start and table.remove(list, 1)
    local last = #list > 1 and list[#list] == places['end'] and table.remove(list)
    out = #list == 0 and 'nothing' or table.concat(list, ', then ')
    if first and last then
      out = out .. ' and nothing else'
    elseif first or last then
      out = #list == 1 and ('%s at %s'):format(out, first or last) or ('at %s: %s'):format(first or last, out)
    end
  elseif node.is == 'options' then
    local some = texts(node, true)
    local filled = some and vim.tbl_filter(function(text)
      return text ~= ''
    end, some)
    if filled and #filled > 0 then
      out = (#filled < #some and 'maybe ' or '') .. either(vim.tbl_map(quoted, filled))
    else
      local list = {}
      for n, option in ipairs(node) do
        list[n] = words(option)
      end
      out = table.concat(list, ', or ')
    end
  elseif node.place then
    out = 'the position, as a number (group ' .. node.number .. ')'
  elseif node.look then
    local body, look = node.body, node.look
    local first = body.is == 'row' and #body > 1 and looks[look .. '.*'] and body[1]
    if first and first.is == 'any' and first.min == 0 and first.max == inf then
      ---@cast body -?
      local rest = { is = 'row', min = 1, max = 1 }
      for n = 2, #body do
        rest[n - 1] = body[n]
      end
      body, look = rest, look .. '.*'
    end
    return (looks[look] or '%s'):format(words(body))
  else
    local body = words(node.body)
    out = once and body or maybe and 'maybe ' .. body or ('%s times: %s'):format(often(node), body)
    if node.number then
      out = ('%s (group %s)'):format(out, node.name and '"' .. node.name .. '"' or node.number)
    end
  end
  return out .. (node.lazy and node.max ~= node.min and (out == 'anything' and ', as little as possible' or ', as few as possible') or '')
end
M.words = words

local function clip(text, max)
  text = text:gsub('%c', function(c)
    return ('\\x%02x'):format(c:byte())
  end)
  return vim.fn.strchars(text) > max and vim.fn.strcharpart(text, 0, max - 1) .. '…' or text
end

-- one row for each piece. a group that needs a lot of words gets rows of its own
---@param tree whatis.Regex
---@return { [1]: string, [2]: string }[]
function M.rows(tree)
  local rows = {}
  local function add(depth, label, value)
    if label:find('^ ') or label:find(' $') then -- or nobody would see them
      label = label:gsub(' ', '␣')
    end
    rows[#rows + 1] = { ('  '):rep(depth) .. clip(label, 32), value }
  end
  local walk
  local function piece(depth, node, source, value)
    local body = node and node.is == 'group' and node.body
    local long = #value > 90
    for _, option in ipairs(body and body.is == 'options' and not texts(body) and body or {}) do
      long = long or #pieces(option) > 1 and #value > 60
    end
    if not long or not body or #rows > 40 then
      return add(depth, source, clip(value, 300))
    end
    local head = {}
    if node.look then
      head[1] = (looks[node.look] or '%s'):format('this')
    elseif node.min ~= 1 or node.max ~= 1 then
      head[1] = node.min == 0 and node.max == 1 and 'maybe' or often(node) .. ' times'
    end
    head[#head + 1] = body.is == 'options' and 'one of these' or nil
    head[#head + 1] = node.number and 'group ' .. (node.name and '"' .. node.name .. '"' or node.number) or nil
    add(depth, node.head, #head > 0 and table.concat(head, ', ') or 'together')
    walk(depth + 1, body)
  end
  function walk(depth, node)
    if node.is == 'options' then
      for n, option in ipairs(node) do
        local value = words(option)
        if #value <= 90 or #option < 2 then
          add(depth, (n > 1 and '|' or '') .. option.source, (n > 1 and 'or ' or '') .. clip(value, 300))
        else
          if n > 1 then
            add(depth, '|', 'or')
          end
          walk(depth + 1, option)
        end
      end
    else
      for _, p in ipairs(pieces(node)) do
        piece(depth, p.node, p.source, p.words)
      end
    end
  end
  local some = tree.is == 'options' and texts(tree)
  if some then
    add(0, tree.source, words(tree))
  else
    walk(0, tree)
  end
  return rows
end

local function belongs(set, char)
  local n = #char == 1 and char:byte() or vim.fn.char2nr(char, true)
  local inside = set.has[n] or false
  for _, more in ipairs(set.more) do
    inside = inside or more.has and more.has[n] or more.from and n >= more.from and n <= (more.to or more.from) or false
  end
  return inside ~= (set.inverted or false)
end

local function split(text)
  local chars = {}
  for char in text:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
    chars[#chars + 1] = char
  end
  return chars
end

-- whether a text fits. gives up on patterns that need too many tries
---@param tree whatis.Regex
---@param text string
---@return boolean
function M.fits(tree, text)
  local chars, tries, caps = split(text), 0, {}
  local flags = tree.flags or {}
  local run

  local function wordy(at)
    return (chars[at] or ''):find('^[%w_]') ~= nil
  end
  local function edge(node, at)
    local where = node.at
    if where == 'frontier' then
      return not belongs(node.set, chars[at - 1] or '\0') and belongs(node.set, chars[at] or '\0')
    elseif where == 'start' or where == 'line start' then
      return at == 1 or where == 'line start' and chars[at - 1] == '\n'
    elseif where == 'end' or where == 'line end' then
      return at == #chars + 1 or where == 'line end' and chars[at] == '\n'
    elseif where == 'word' or where == 'no word' then
      return (wordy(at - 1) ~= wordy(at)) == (where == 'word')
    elseif where == 'word start' or where == 'word end' then
      return wordy(at - 1) == (where == 'word end') and wordy(at) == (where == 'word start')
    end
    return true
  end
  local function same(what, at, go)
    for n, char in ipairs(split(what)) do
      local other = chars[at + n - 1]
      if other ~= char and not (flags.i and other and other:lower() == char:lower()) then
        return false
      end
    end
    return go(at + #split(what))
  end

  local function once(node, at, go)
    if node.is == 'row' then
      local function step(n, from)
        if not node[n] then
          return go(from)
        end
        return run(node[n], from, function(to)
          return step(n + 1, to)
        end)
      end
      return step(1, at)
    elseif node.is == 'options' then
      for _, option in ipairs(node) do
        if run(option, at, go) then
          return true
        end
      end
      return false
    elseif node.is == 'text' then
      return same(node.text, at, go)
    elseif node.is == 'set' or node.is == 'any' then
      local char = chars[at]
      return char and (node.is == 'any' and (node.lines or char ~= '\n') or node.is == 'set' and belongs(node, char)) and go(at + 1) or false
    elseif node.is == 'back' then
      return caps[node.to] ~= nil and same(caps[node.to], at, go)
    elseif node.is == 'pair' then
      local deep = 0
      for n = at, #chars do
        deep = deep + (chars[n] == node.close and -1 or chars[n] == node.open and 1 or 0)
        if n == at and chars[n] ~= node.open then
          return false
        elseif deep == 0 then
          return go(n + 1)
        end
      end
      return false
    elseif node.is == 'edge' then
      return edge(node, at) and go(at)
    elseif node.look and node.look:find('[=!]') then
      local found = false
      for from = at, node.look:find('<') and 1 or at, -1 do
        found = found or run(node.body, from, function(to)
          return not node.look:find('<') or to == at
        end)
      end
      return found == (node.look:find('=') ~= nil) and go(at)
    elseif node.is == 'group' and node.body then
      return run(node.body, at, function(to)
        local before = caps[node.number or 0]
        local got = table.concat(chars, '', at, to - 1)
        caps[node.number or 0], caps[node.name or 0] = got, got
        if go(to) then
          return true
        end
        caps[node.number or 0], caps[node.name or 0] = before, before
        return false
      end)
    end
    return go(at)
  end

  function run(node, at, go)
    tries = tries + 1
    if tries > 20000 then
      return false
    elseif node.min == 1 and node.max == 1 then
      return once(node, at, go)
    end
    local function more(times, from)
      return times < node.max and once(node, from, function(to)
        return (to > from or times < node.min) and more(times + 1, to)
      end) or times >= node.min and go(from)
    end
    return more(0, at)
  end

  for at = 1, #chars + 1 do
    if run(tree, at, function()
      return true
    end) then
      return true
    end
  end
  return false
end

-- a text that fits, or nil if it's hard to find one
---@param tree whatis.Regex
---@return string?
function M.example(tree)
  local function build(full, most)
    local letters, digits, hexes, caps = 0, 0, 0, {}
    local function pick(set)
      local function try(from, count, start)
        for n = 0, count - 1 do
          local char = string.char(from + (start + n) % count)
          if belongs(set, char) then
            return char, start + n + 1
          end
        end
      end
      local function has(char)
        return belongs(set, char)
      end
      local char
      if has('a') and has('f') and has('9') and not has('g') then
        hexes = hexes + 1
        return ('3f9a1c7e5b2d8046'):sub((hexes - 1) % 16 + 1, (hexes - 1) % 16 + 1)
      end
      char, letters = try(97, 26, letters)
      if not char then
        letters = letters or 0
        char, letters = try(65, 26, letters)
      end
      if not char then
        letters = letters or 0
        char, digits = try(49, 9, digits)
        digits = digits or 0
      end
      for b = 32, char and 0 or 126 do
        char = char or b ~= 32 and has(string.char(b)) and string.char(b) or nil
      end
      for _, more in ipairs(char and {} or set.inverted and { { from = 233 } } or set.more) do
        local from, to = more.from, more.to or more.from
        local nice = from and (from <= 233 and to >= 233 and 233 or from <= 0x4e2d and to >= 0x4e2d and 0x4e2d or math.min(from + 5, to))
        char = char or nice and vim.fn.nr2char(nice, true)
      end
      return char or (has(' ') and ' ') or (has('\t') and '\t') or '0'
    end
    local function get(node)
      local count = node.min
      if node.max > node.min then
        local one = node.is == 'text' or node.is == 'group' or node.is == 'back' or node.is == 'set' and not belongs(node, 'a') and not belongs(node, '1')
        local few = node.is == 'set' and not node.inverted and node.max == 1 and one
        count = math.max(node.min, math.min(node.max, one and 1 or most))
        if (node.min == 0 and not full) or few or node.min == 0 and node.is == 'set' and belongs(node, ' ') and not belongs(node, 'a') then
          count = node.min
        end
      end
      local out = {}
      if node.is == 'any' and node.max == inf and node.min < 2 and full then
        return '…'
      end
      for n = 1, count do
        if node.is == 'row' then
          for k, part in ipairs(node) do
            -- what has to come next is part of the text if nothing else follows
            out[#out + 1] = part.look and (part.look == '=' and k == #node or part.look == '<=' and k == 1) and get(part.body)
              or not part.look and get(part) or ''
          end
        elseif node.is == 'options' then
          out[n] = get(node[1])
        elseif node.is == 'group' and node.body then
          out[n] = get(node.body)
          caps[node.number or 0], caps[node.name or 0] = out[n], out[n]
        elseif node.is == 'text' then
          out[n] = node.text
        elseif node.is == 'set' then
          out[n] = pick(node)
        elseif node.is == 'any' then
          letters = letters + 1
          out[n] = string.char(97 + (letters - 1) % 26)
        elseif node.is == 'back' then
          out[n] = caps[node.to] or ''
        elseif node.is == 'pair' then
          out[n] = node.open .. '…' .. node.close
        end
        if n > 200 then
          break
        end
      end
      return table.concat(out)
    end
    return get(tree)
  end
  local full = build(true, 3)
  local tries = { full, build(false, 3), build(true, 1), (full:gsub('%p$', '')) }
  if tree.source:find('(?=', 1, true) then
    vim.list_extend(tries, { 'Abcdef1!', 'Abcdefg123!?', 'abcdef123' }) -- what passwords have to look like
  end
  for _, text in ipairs(tries) do
    if text:find('%S') and not text:find('[%z\1-\8\11\12\14-\31\127\237]') and vim.fn.strchars(text) <= 80 and M.fits(tree, text) then
      return text
    end
  end
end

local endings = {}
for ending in ('com org net io dev app js ts jsx tsx json html css scss py rb go rs txt xml yml yaml toml jpg jpeg png gif svg webp pdf php log md sh exe zip gz tar lua java c h cpp conf ini env lock csv sql'):gmatch('%a+') do
  endings[ending] = true
end

-- what often is a mistake
---@param tree whatis.Regex
---@param text string
---@param quick? boolean go and rust read a text only once, whatever the pattern is
---@return string?
function M.careful(tree, text, quick)
  local set = text:match('%[%^?([^%[%]\\]*|[^%[%]\\]*)%]')
  if text:find('[^\\]%[[^%]]*A%-z') or text:find('^%[[^%]]*A%-z') then
    return 'A-z also has [ \\ ] ^ _ and `, A-Za-z only has letters'
  elseif set and set:find('^%a%a+|%a%a+') then
    return ('[%s] is only one character. (%s) is for whole words'):format(set, set)
  end
  if tree.is == 'options' then
    local first, last, between = tree[1], tree[#tree], false
    for n = 2, #tree - 1 do
      local one, other = tree[n][1], tree[n][#tree[n]]
      between = between or #tree[n] > 0 and one.at ~= 'start' and other.at ~= 'end'
    end
    if #first > 1 and #last > 1 and first[1].at == 'start' and first[#first].at ~= 'end' and last[#last].at == 'end' and last[1].at ~= 'start' and between then
      return '^ only belongs to the first one, and $ to the last. ^(?:a|b|c)$ is for all of them'
    end
  end
  local found
  local function walk(node)
    if node.is == 'row' then
      for n, part in ipairs(node) do
        local before, after = node[n - 1], ''
        for k = n + 1, #node do
          if node[k].is ~= 'text' or not node[k].text:find('^%w$') or node[k].max ~= 1 or node[k].min ~= 1 then
            break
          end
          after = after .. node[k].text
        end
        if part.is == 'any' and part.min == 1 and part.max == 1 and before and before.is == 'text' and before.text:find('^%w$') and endings[after] then
          found = ('the . before %s fits any character, \\. is only a dot'):format(after)
        end
        -- (a+)+ can be split in so many ways that it can take forever to see that something doesn't fit
        local inner = part.body and part.body.is == 'row' and #part.body == 1 and part.body[1]
        if not quick and node[n + 1] and inner and inner.max == inf and part.max == inf and not inner.greedy and not part.greedy then
          found = found or part.source .. ' repeats something that repeats. a long text that almost fits can take forever'
        end
      end
    end
    for _, part in ipairs(node) do
      walk(part)
    end
    if node.body then
      walk(node.body)
    end
  end
  walk(tree)
  return found
end

return M
