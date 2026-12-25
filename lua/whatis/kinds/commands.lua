-- commands and their flags, like tar -xzvf and git commit -am
local util = require('whatis.util')
local values = require('whatis.values')

local data ---@type { commands: table<string, whatis.Command>, same: table<string, string>, variables: table<string, string> }
local function load()
  data = data or require('whatis.commands')
end

---@class whatis.Word
---@field s integer
---@field e integer
---@field text string without its quotes
---@field quoted? { s: integer, e: integer } what's between the quotes, if all of it is in some

---@class whatis.Flag
---@field means string
---@field takes string the signs after its name in commands.lua

---@class whatis.Part a command, a flag or its value
---@field s integer
---@field e integer
---@field is 'command'|'flag'|'value'
---@field title string
---@field rows { [1]: string, [2]: string }[] only the flags
---@field name? string which one it is in commands.lua
---@field names? { s: integer, e: integer }[] where git and commit are in git -C dir commit
---@field known? boolean whether one of its flags or subcommands is known
---@field alone? boolean from a variable with flags in it

-- nearly every command has these
local common = {
  ['--help'] = { means = 'explains how to use it', takes = '' }, ['--version'] = { means = 'which version it is', takes = '' },
}

-- the flags of a command by their names, like -x and --color, and the names that have their value right after them
local tables, stems = {}, {}
---@return table<string, whatis.Flag>
---@return string[]
local function flags_of(name)
  local flags = tables[name]
  if flags then
    return flags, stems[name]
  end
  flags = {}
  tables[name], stems[name] = flags, {}
  local command = data.commands[name]
  if command.also then
    for key, flag in pairs(flags_of(command.also)) do
      flags[key] = flag
    end
    vim.list_extend(stems[name], stems[command.also])
  end
  for names, means in (command[2] or ''):gmatch('([^|\n]+)|([^\n]+)') do
    for word in names:gmatch('%S+') do
      local key, takes = word:match('^(.-)([=?%%&*!]*)$')
      if key:find('^%.%a') then
        key = key:sub(2)
      elseif #key == 1 and key ~= '#' or not key:find('^[-+/#]') then
        key = ((#key == 1 or command.one) and '-' or '--') .. key
      end
      flags[key] = { means = means, takes = takes }
      if takes == '*' then
        table.insert(stems[name], key)
      end
    end
  end
  return flags, stems[name]
end

-- the flags in one word, and where in it the value of the last one starts
---@return { [1]: string, [2]: whatis.Flag }[]?
---@return integer? value
local function read(name, word)
  local flags, attached = flags_of(name)
  if flags[word] then
    return { { word, flags[word] } }
  elseif word:find('^%-%d+$') and flags['#'] then
    return { { word, flags['#'] } }
  end
  local at = not word:find('^%-[^-]=') and word:find('=', 2, true)
  if at then
    local flag = flags[word:sub(1, at - 1)]
    if flag and (flag.takes ~= '' or word:find('=[01]$', at) or word:find('=%l+$', at)) then
      return { { word, flag } }, at + 1
    end
  end
  local start = '' -- like -Xmx4g and -Wl,-rpath,/lib
  for _, key in ipairs(attached) do
    start = #key > #start and vim.startswith(word, key) and key or start
  end
  if start ~= '' then
    return { { word, flags[start] } }, #start + 1
  end
  if not word:find('^%-[^-]') then
    return
  end
  local list, i = {}, 2
  while i <= #word do
    local letter = word:sub(i, i)
    local flag = flags['-' .. letter]
    if not flag then
      return
    end
    -- what's right after it is its value, or the same letter again like in -vvv
    local more = flag.takes == '%' and word:match('^%d*', i + 1) or flag.takes ~= '' and word:sub(i + 1) or word:match('^' .. vim.pesc(letter) .. '*', i + 1)
    list[#list + 1] = { '-' .. letter .. more, flag }
    i = i + 1 + #more
    if data.commands[name].one and i <= #word then
      return
    elseif more ~= '' and flag.takes ~= '' and flag.takes ~= '%' then
      return list, i - #more
    end
  end
  return list
end

-- the same for the old way of tar and ps, like tar xzf
local function without_dash(name, word)
  local flags, list = flags_of(name), {}
  for letters in word:gmatch('.') do
    local flag, last = flags['-' .. letters], list[#list]
    if not flag then
      return
    elseif last and last[2] == flag then -- ps auxww
      last[1] = last[1] .. letters
    else
      list[#list + 1] = { letters, flag }
    end
  end
  return list
end

-- where a quote ends
local function closing(line, i, last)
  local quote, e = line:sub(i, i), i + 1
  while e < last and line:sub(e, e) ~= quote do
    e = e + (quote == '"' and line:sub(e, e) == '\\' and 2 or 1)
  end
  return math.min(e, last)
end

local split

-- the commands in "$(...)"
local function inside(line, i, last, list)
  while i <= last do
    local s = line:find('[$`\\]', i) or last + 1
    local e = line:sub(s, s) == '`' and line:find('`', s + 1, true) or line:find('^%$%([^(]', s) and select(2, line:find('^%b()', s + 1))
    if e and e <= last then
      split(line, line:sub(s, s) == '`' and s + 1 or s + 2, e - 1, list)
    end
    i = (e or s + (line:sub(s, s) == '\\' and 1 or 0)) + 1
  end
end

-- splits a part of a line into commands, and those into words
---@param list whatis.Word[][] gets the commands
function split(line, i, last, list)
  local words, word = {}, nil ---@type whatis.Word[], whatis.Word?
  local function add(text, from, to)
    word = word or { s = from, text = '' }
    word.text, word.e = word.text .. text, to
  end
  local function close()
    if word and word.quoted and (word.quoted.s ~= word.s + 1 or word.quoted.e ~= word.e - 1) then
      word.quoted = nil
    end
    words[#words + 1], word = word, nil
  end
  local function finish()
    close()
    list[#list + 1] = #words > 0 and words or nil
    words = {}
  end
  while i <= last do
    local c, e = line:sub(i, i), i
    local variable = c == '$' and (line:match('^%$%(%u[%u%d_]*%)()', i) or line:match('^%$%$?%b{}()', i) or line:match('^%$%(%b()%)()', i))
    if variable then
      e = variable - 1
      add(line:sub(i, e), i, e)
    elseif c:find('%s') then
      close()
    elseif c == '#' and not word then
      break
    elseif c == '\\' then
      e = i + 1
      add(line:sub(e, e), i, e)
    elseif c == "'" or c == '"' then
      e = closing(line, i, last)
      add(line:sub(i + 1, e - 1), i, e)
      word.quoted = { s = i + 1, e = e - 1 }
      if c == '"' then
        inside(line, i + 1, e - 1, list)
      end
    elseif c == '`' or line:find('^[$<>]%(', i) then
      if c == '`' then
        e = line:find('`', i + 1, true) or last + 1
      else
        e = select(2, line:find('^%b()', i + 1)) or last + 1
      end
      split(line, c == '`' and i + 1 or i + 2, math.min(e - 1, last), list)
      e = math.min(e, last)
      add(line:sub(i, e), i, e)
    elseif c:find('[<>]') or line:find('^&>', i) then
      word = word and not word.text:find('^%d+$') and word or nil -- the 2 in 2>&1
      close()
      _, e = line:find('^&?[<>]+[&|-]?%s*', i)
      if line:find('^["\']', e + 1) then
        e = closing(line, e + 1, last)
      else
        e = e + #line:match('^[^%s|;&()<>]*', e + 1)
      end
    elseif c:find('[|;&()\n]') then
      finish()
    else
      local run = line:match('^[^%s\'"\\$`<>&|;()#]+', i) or c
      e = i + #run - 1
      add(run, i, e)
    end
    i = e + 1
  end
  finish()
end

-- what can be in front of a command
local before = {}
for word in ('if then else elif do while until ! { $ % > @ - + RUN'):gmatch('%S+') do
  before[word] = true
end

-- which command a word is, like tar for /usr/bin/tar and gcc for $(CC)
---@return string?
local function named(text)
  local variable = text:match('^%$[({]?([%u_]+)[)}]?$')
  if variable then
    local name = data.variables[variable] or variable:lower()
    return data.commands[name] and name or data.same[name]
  end
  local name = text:gsub('^.*[/\\]', ''):gsub('%.exe$', '')
  local short = name:match('^(%a[%a+-]-)%-?[%d.]+$') -- python3.12 and gcc-14
  for _, try in ipairs({ name, short }) do
    if data.commands[try] or data.same[try] then
      return data.same[try] or try
    end
  end
end

local function clip(text)
  return util.clip((text:gsub('%s+', ' ')), 40)
end

-- the last flag of a word without its value, like -d for -sd,
local function last_name(list, text, value)
  local name = list[#list][1]
  return name:sub(1, #name - (#text - value + 1))
end

-- goes through a command from words[i] on and adds what it knows
---@param line string
---@param words whatis.Word[]
---@param i integer
---@param parts whatis.Part[]
local function walk(line, words, i, parts)
  while words[i] and (words[i].text:find('^[%a_][%w_]*%+?=') or before[words[i].text]) do
    i = i + 1
  end
  local signs = words[i] and i == 1 and words[i].text:match('^[@+-]*') or '' -- in makefiles
  local text = words[i] and words[i].text:sub(#signs + 1)
  local name = text and named(text)
  if not name then
    return
  end
  local label, s = text:gsub('^.*[/\\]', ''), words[i].s + #signs
  local whole = { is = 'command', s = s, e = words[i].e, title = label, rows = {}, name = name, names = { { s = s, e = words[i].e } } }
  parts[#parts + 1] = whole
  local names, args = { name }, 0 -- the last name is the one whose flags count
  i = i + 1

  local function add(is, s, e, rows)
    whole.known = true
    parts[#parts + 1] = { is = is, s = s, e = e, title = label, rows = rows }
  end

  while words[i] do
    local word, command = words[i], data.commands[names[#names]]
    local text = word.text
    if command.wrap == args and args > 0 and not (command.late and text:find('^%-')) then
      return walk(line, words, i, parts)
    end
    local list, value
    if text == '--version' and not words[i + 1] then -- others want a version after it
      list = { { text, common[text] } }
    elseif text ~= '-' and text ~= '--' then
      for n = #names, 1, -1 do
        list, value = read(names[n], text)
        if list or not (names[n - 1] and data.commands[names[n - 1]].shared) then
          break
        end
      end
      if not list and common[text] then
        list = { { text, common[text] } }
      elseif not list and command.bare and args == 0 and #whole.rows == 0 and text:find('^' .. command.bare .. '+$') then
        list = without_dash(names[#names], text)
      end
    end
    if list then
      local last = list[#list][2]
      local rows, e = {}, word.e
      for _, flag in ipairs(list) do
        rows[#rows + 1] = { clip(flag[1]), flag[2].means }
      end
      local apart = value and line:sub(word.s, word.s + value - 2) == text:sub(1, value - 1) -- only the value is in quotes, like -d' '
      if apart then
        rows[#rows][1] = clip(last_name(list, text, value) .. line:sub(word.s + value - 1, word.e))
      end
      local behind = {}
      for n, flag in ipairs(list) do -- the values are the next words
        for _ = 1, not value and (n == #list or not text:find('^%-')) and flag[2].takes:find('^[=!]') and #flag[2].takes or 0 do
          local next = words[i + #behind + 1]
          if next then
            behind[#behind + 1], e = next, next.e
            rows[n][1] = clip(rows[n][1] .. ' ' .. line:sub(next.s, next.e))
          end
        end
      end
      local flag = value and last_name(list, text, value):gsub('=$', '') or list[#list][1]
      rows[#rows][2] = values.exactly(names[#names], flag, value and text:sub(value) or behind[1] and behind[1].text) or rows[#rows][2]
      vim.list_extend(whole.rows, rows)
      whole.e = e
      if apart then
        add('flag', word.s, word.s + value - 2, rows)
        if word.s + value - 1 <= word.e then
          add('value', word.s + value - 1, word.e, { rows[#rows] })
        end
      else
        add('flag', word.s, word.e, rows)
        if #behind > 0 then
          add('value', behind[1].s, e, { rows[#rows] })
        end
      end
      i = i + #behind
      if last.takes == '&' then -- another command up to ; or +
        local inner = {}
        while words[i + 1] and words[i + 1].text ~= ';' and words[i + 1].text ~= '+' do
          i = i + 1
          inner[#inner + 1] = words[i]
        end
        i = i + 1
        walk(line, inner, 1, parts)
      elseif names[1] == 'python' and list[#list][1]:sub(-1) == 'm' and behind[1] then -- python -m pytest
        local module = behind[1].text
        local own = data.commands['python -m ' .. module] and 'python -m ' .. module or data.commands[module] and module
        if not own then
          return
        end
        names, label = { own }, label .. ' -m ' .. module
        whole.title, whole.name, whole.rows[#whole.rows] = label, own, nil
        whole.names[2] = { s = behind[1].s, e = behind[1].e }
        parts[#parts], parts[#parts - 1] = nil, nil
      elseif last.takes == '!' then
        return
      end
    elseif text == '--' then
      local next = words[i + 1]
      if next and named(next.text) then
        return walk(line, words, i + 1, parts)
      elseif not command.behind then
        whole.rows[#whole.rows + 1] = { '--', command.rest or 'only names from here on, no flags' }
        whole.e = word.e
        return
      end
      names = { command.behind }
    elseif text:find('^[-+].') then -- one that isn't in the list
      whole.missing = true
    elseif command.stop then
      return
    else
      local sub = command.subs and args == 0 and names[#names] .. ' ' .. text
      sub = sub and (data.commands[sub] and sub or data.same[sub])
      if sub then
        names[#names + 1] = sub
        label = label .. ' ' .. text
        whole.title, whole.name, whole.known = label, sub, true
        whole.names[#whole.names + 1] = { s = word.s, e = word.e }
        whole.e = math.max(whole.e, word.e)
      elseif command.wrap == args or command.runs and args == 0 and named(text) then
        return walk(line, words, i, parts)
      else
        args = args + 1
        if command.args and command.args[line:sub(word.s, word.e)] then
          whole.rows[#whole.rows + 1] = { text, command.args[text] }
        end
        if command.subs and not command.shared and args == 1 then
          return -- a subcommand that isn't in the list has flags of its own
        end
      end
    end
    i = i + 1
  end
end

---@param from integer
---@param to integer
---@return whatis.Part[]
local function commands_in(line, from, to)
  local list, parts = {}, {}
  split(line, from, to, list)
  for _, words in ipairs(list) do
    walk(line, words, 1, parts)
    for _, word in ipairs(words) do -- sh -c 'cd /tmp && tar -xzf x.tgz'
      if word.quoted and word.text:find('%s') then
        for _, part in ipairs(commands_in(line, word.quoted.s, word.quoted.e)) do
          parts[#parts + 1] = part
        end
      end
    end
  end
  return parts
end

-- where a command can start in a file that isn't a script: after a bullet, a comment sign, a prompt, a quote or run:
local function can_start(line, s)
  local front, n = line:sub(1, s - 1), nil
  repeat -- NODE_ENV=test jest --ci
    front, n = front:gsub('%f[%w_][%a_][%w_]*=[^%s"\'`]*%s+$', '')
  until n == 0
  return front:find('go:generate%s+$') or front:find('^%s*Exec%w+=[@%-:+!]*$') or front:find('^[%s%-*+>#/;%%$@|!.:)%d]*$') or front:find('["\'`]$') or front:find('[:$%%#>|;&\128-\255]%s+$') or front:lower():find('%f[%w]run%s+$')
end

local function any_known(parts)
  for _, part in ipairs(parts) do
    if part.known or part.alone then
      return true
    end
  end
  return false
end

-- commands in the middle of something else. they need a flag that's known
---@param parts whatis.Part[]
---@param code? boolean only in strings and comments
local function look_for(line, parts, code)
  local i = code and #line:match('^%s*') + 1 or 1
  if code and not line:find('^[#/*;%-%%"\'`]', i) then
    i = line:find('["\'`#/]', i) or #line + 1
  end
  while true do
    local s, word, e = line:match('()([%w_./~$({][%w_./~+)}-]*)()', i)
    if not s then
      return
    end
    i = e
    if #word > 1 and named(word) and can_start(line, s) then
      local last = #line
      for _, text in ipairs(util.strings(line)) do
        last = s >= text.s and s <= text.e and text.e or last
      end
      local found = commands_in(line, s, last)
      if any_known(found) then
        vim.list_extend(parts, found)
        i = last + 1
      end
    end
  end
end

-- the ones that programs start, like ["tar", "-xzf", file] and exec.Command("git", "log", "-n1")
---@param parts whatis.Part[]
local function in_lists(line, parts)
  local strings, i = util.strings(line), 1
  while strings[i + 1] do
    local words, first = {}, i
    local command = named(line:sub(strings[i].s, strings[i].e))
    if i > 1 and line:sub(strings[i - 1].e + 2, strings[i].s - 2):find('^%s*,%s*$') then -- it's an argument of something else
      command = nil
    end
    while command and strings[i] do
      local text = strings[i]
      words[#words + 1] = { s = text.s, e = text.e, text = line:sub(text.s, text.e) }
      local gap = strings[i + 1] and line:sub(text.e + 2, strings[i + 1].s - 2) or ''
      local from, between = gap:match('^%s*,%s*()([^%s,][^,]-)%s*,%s*[%[{(]?%s*$')
      if between then
        words[#words + 1] = { s = text.e + 1 + from, e = text.e + from + #between, text = between }
      elseif not gap:find('^%s*,%s*[%[{(&]*%s*$') and not gap:find('^%s*%]?%)%.args?%([%[&]*$') then
        break
      end
      i = i + 1
    end
    if #words > 1 then
      local found = {}
      walk(line, words, 1, found)
      for _, word in ipairs(words) do
        vim.list_extend(found, word.text:find('%s') and commands_in(line, word.s, word.e) or {})
      end
      vim.list_extend(parts, any_known(found) and found or {})
    end
    i = math.max(i, first + 1)
  end
end

-- variables with flags in them, like CFLAGS = -O2 -Wall and NODE_OPTIONS: --max-old-space-size=4096
---@param parts whatis.Part[]
local function in_variables(line, parts)
  for from, name, s in line:gmatch('()([%a_][%w_.]*)()') do
    local short = name:match('[%w_]*$')
    local command = data.variables[name] or data.variables[short] or short:find('C[XP]?[XP]?_?FLAGS') and 'gcc' or (short:find('LDFLAGS') or short:find('LINKER_FLAGS')) and 'gcc'
    if command and not line:find('^%$[({]?', from - 2) and line:sub(from - 1, from - 1) ~= '$' then
      s = line:match('^["\']?%]?%s*[:+?!]*=?%s*()', s)
      local last = #line
      if line:find('^["\']', s) then
        last, s = closing(line, s, last), s + 1
        last = line:sub(last, last) == line:sub(s - 1, s - 1) and last - 1 or last
      end
      local list, words, found = {}, { { s = s, e = s, text = command } }, {}
      split(line, s, last, list)
      for _, more in ipairs(list) do
        vim.list_extend(words, more)
      end
      walk(line, words, 1, found)
      for _, part in ipairs(found) do
        if part.is ~= 'command' then
          part.title, part.alone = short, true
          parts[#parts + 1] = part
        end
      end
      return
    end
  end
end

-- the lines in front that go on in this one, with \ at their ends
---@param ctx whatis.Context
local function front(ctx)
  local lines = ctx.lines()
  local row
  for i = 2, #lines do
    if lines[i] == ctx.line and lines[i - 1]:find('\\%s*$') then
      row = i
      break
    end
  end
  local list, i = {}, (row or 0) - 1
  while i > 0 and #list < 60 and (lines[i]:find('\\%s*$') or #list > 0 and lines[i]:find('^%s*#')) do
    if not lines[i]:find('^%s*#') then
      table.insert(list, 1, (lines[i]:gsub('\\%s*$', '')))
    end
    i = i - 1
  end
  return #list > 0 and table.concat(list, ' ') .. ' ' or ''
end

local texts = { txt = true, text = true, rst = true, adoc = true, asciidoc = true, org = true, help = true, man = true, gitcommit = true, html = true, tmpl = true }

---@param ctx whatis.Context
---@return whatis.Part[]
local function parts_of(ctx)
  local what, line, parts = util.shell(ctx), ctx.line, {}
  local typed = ctx.typed
  if not (typed or what == 'sh' or what == 'zsh' or line:find('%-%w') or line:find('%f[%w]tar %l') or line:find('%f[%w]ps [aux]') or line:find('%f[%w]dd ')) then
    return parts
  end
  load()
  local skip = 0
  if not typed and what and what ~= 'fish' then
    local before_it = front(ctx)
    line, skip = before_it .. line, #before_it
  end
  in_lists(line, parts)
  in_variables(line, parts)
  if typed or what == 'sh' or what == 'zsh' or what == 'fish' or what == 'make' and line:find('^\t') then
    vim.list_extend(parts, commands_in(line, 1, #line))
    if typed and not any_known(parts) then
      local first = parts[1]
      parts = {}
      look_for(line, parts)
      parts[#parts + 1] = #parts == 0 and first or nil
    end
  else
    look_for(line, parts, not what and not texts[util.language(ctx)])
  end
  if skip > 0 then
    parts = vim.tbl_filter(function(part)
      part.s, part.e = part.s - skip, part.e - skip
      for _, name in ipairs(part.names or {}) do
        name.s, name.e = name.s - skip, name.e - skip
      end
      return part.s > 0 or part.names ~= nil
    end, parts)
  end
  return parts
end

local function meanings(rows)
  return table.concat(vim.tbl_map(function(row)
    return row[2]
  end, rows), ', ')
end

local find, explain = util.all_at_once(function(ctx)
  local parts, found = parts_of(ctx), {}
  if ctx.typed then -- everything in one answer
    table.sort(parts, function(a, b)
      return a.s < b.s
    end)
    local rows, known, s, e = {}, nil, nil, nil ---@type table, boolean?, integer?, integer?
    for _, part in ipairs(parts) do
      if part.is == 'command' then
        rows[#rows + 1] = { part.title, data.commands[part.name][1] }
        vim.list_extend(rows, part.rows)
        known = known or part.known
        s, e = s or part.s, math.max(e or 0, part.e)
      elseif part.is == 'flag' and part.alone then
        vim.list_extend(rows, part.rows)
        s, e, known = s or part.s, math.max(e or 0, part.e), true
      end
    end
    if s and not ctx.line:sub(1, s - 1):find('[^%s$%%>]') then
      s, e = 1, #ctx.line
    end
    return s and { { s = s, e = e, answer = { title = 'command', rows = rows, rank = (known or ctx.asked and ctx.line:find('^%S%S%S+$')) and 1 or 3, loose = true } } } or found
  end
  local line, known = ctx.line, any_known(parts)
  for _, part in ipairs(parts) do
    local inner = false
    for _, other in ipairs(part.is == 'value' and parts or {}) do
      inner = inner or other ~= part and other.s >= part.s and other.e <= part.e
    end
    if part.is == 'command' then
      local rows = vim.list_extend({ { part.title, data.commands[part.name][1] } }, part.rows)
      for _, name in ipairs(known and part.names or {}) do
        found[#found + 1] = { s = name.s, e = name.e, answer = { title = 'command', rows = rows, rank = 2 } }
      end
    elseif not inner then
      local signal = part.title:find('kill') and line:find('^%-%d', part.s) -- 9 has an answer of its own
      found[#found + 1] = { s = part.s, e = part.e, answer = { title = part.title, short = meanings(part.rows), rows = part.rows, rank = part.is == 'flag' and not signal and 1 or 2, part = not part.alone } }
    end
  end
  return found
end)

return { { name = 'command', find = find, explain = explain } }
