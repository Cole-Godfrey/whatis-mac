-- formats that fill values into a text, like %05.2f, {x:>10.2f}, {:#?} and {0:N2}
local util = require('whatis.util')

local loaded
local function formats()
  loaded = loaded or require('whatis.printf')
  return loaded
end

-- which meanings a % has in a language, and the words one of which a line needs. without them it's a guess, or
-- nothing if `only` is set
local percent = {
  cpp = { 'c' }, go = { 'go' }, po = { 'any' }, pot = { 'any' }, strings = { 'swift' }, xcstrings = { 'swift' },
  swift = { 'swift', { 'format', 'nslog', 'os_log', '@"' }, only = true },
  java = { 'java', { 'format', 'printf' } },
  python = { 'python', { 'log', 'warn', '%(' } },
  ruby = { 'ruby', { 'format', 'printf', "' % ", '" % ' }, only = true },
  perl = { 'perl', { 'printf' }, only = true },
  php = { 'php', { 'printf', '__(', '_e(', '_n(', '_x(', 'prepare(' }, only = true },
  lua = { 'lua', { 'format', 'printf' }, only = true },
  javascript = { 'javascript', { 'console.', 'format(', 'printf' }, only = true },
  shell = { 'shell', { 'printf' }, only = true },
}
for _, name in ipairs({ 'rust', 'csharp', 'powershell', 'sql', 'css', 'scss', 'less' }) do
  percent[name] = { 'any', {}, only = true }
end
local others = { 'any', { 'printf' }, only = true }

local names = {
  c = 'printf format', go = 'printf format (go)', swift = 'format (swift, objective-c)', java = 'format (java, kotlin)', python = 'format (python)', ruby = 'format (ruby)', perl = 'printf format (perl)',
  php = 'printf format (php)', lua = 'format (lua)', javascript = 'format (javascript)', shell = 'printf format', any = 'printf format', rust = 'format (rust)', cpp = 'format (c++)', net = 'format (.net)',
  number = 'number format',
}

---@param spec whatis.Spec
---@param family string
---@param rank? integer
---@return whatis.Answer
local function answer(spec, family, rank)
  local rows, gives = formats().rows(spec)
  return { title = names[family], short = gives and 'like ' .. gives or rows[1][2], rows = rows, rank = rank }
end

local about_time = { 'strftime', 'strptime', 'put_time', 'datefmt' }

-- the % between two places of a line
---@param found whatis.Found[]
---@param rank? integer
local function percents(ctx, s, e, family, rank, found)
  local line = ctx.line
  local scan = family == 'c' and ctx.lower:find('scanf', 1, true) or family == 'any' and ctx.typed and ctx.lower:find('scanf', 1, true)
  local web = line:find('://', 1, true)
  while true do
    s = line:find('%', s, true)
    if not s or s > e then
      return
    end
    local spec, last = formats().percent(line, s, family)
    if scan then
      spec, last = formats().scan(line, s)
    end
    if spec and last <= e and not (web and line:find('^%%%x%x', s)) then
      local new = scan and { title = 'scanf format', short = spec.rows[1][2], rows = spec.rows, rank = rank } or answer(spec, family, rank)
      found[#found + 1] = { s = s, e = last --[[@as integer]], answer = new }
    end
    s = (spec and last or s) + 1
  end
end

-- what family a text without a file is in
local function typed_percent(line)
  return line:find('%%[+#]*[vTw]') and 'go' or line:find('%%@') and 'swift' or line:find('^%%r$') and 'python' or (line:find('fmt%.') or line:find('%f[%w]%u%l*f%(') or line:find('%f[%w]t%.%u%l*f%(')) and 'go' or (line:find('String%.format') or line:find('%.formatted%(') or line:find('System%.out')) and 'java'
    or (line:find('NSLog') or line:find('@"') or line:find('String%(format')) and 'swift' or line:find('console%.') and 'javascript'
    or (line:find('%%%([%a_]') or line:find('["\'] %% [%w(]') or line:find('log[%w]*%.%l+%(')) and 'python' or line:find('string%.format%(') and 'lua' or line:find('%f[%w]printf%s+[%-%w%%"\'$]') and 'shell' or 'any'
end

-- the { } between two places, without {{ and }}
---@return { [1]: integer, [2]: integer, [3]: integer? }[] where they start and end, and where the : in them is
local function braces(line, s, e)
  local list = {}
  while true do
    s = line:find('{', s, true)
    if not s or s > e then
      return list
    elseif line:sub(s + 1, s + 1) == '{' then
      s = s + 2
    else
      local last = select(2, line:find('^%b{}', s))
      if not last or last > e then
        return list
      end
      -- the first : that isn't in brackets or quotes
      local depth, colon, i = 0, nil, s + 1
      while i < last and not colon do
        local c = line:sub(i, i)
        if c:find('[%[({]') then
          depth = depth + 1
        elseif c:find('[%])}]') then
          depth = depth - 1
        elseif c == '"' or c == "'" then
          i = line:find(c, i + 1, true) or last
        elseif line:find('^::', i) then
          i = i + 1
        elseif c == ':' and depth == 0 then
          colon = i
        end
        i = i + 1
      end
      list[#list + 1] = { s, last, colon }
      s = last + 1
    end
  end
end

-- whether a % in a text that was typed can be for printf. date and git log --format have others
local function typed_printf(line)
  local first = line:match('^[$%s]*([%l][%w_-]*)%s') or line:match('|%s*(%l+)%s[^|]*$')
  if first and not line:find('^[$%s]*%l+%s*[%%=(]') and not line:find('%f[%w]awk') then
    return first == 'printf' or first == 'print' or line:find('[^%w-]printf[%s(]') or line:find('%a%(')
  end
  return line:find('^%%') or line:find('["\'`]') or line:find('printf')
end

local convert = { r = 'the way repr() shows it', s = 'as text', a = 'the way ascii() shows it' }

-- python and rust and c++
---@param found whatis.Found[]
local function colons(ctx, s, e, family, rank, found)
  local line = ctx.line
  for _, place in ipairs(braces(line, s, e)) do
    local from, last, colon = place[1], place[2], place[3]
    local inside = line:sub(from + 1, (colon or last) - 1)
    local spec = colon and formats().colon(line:sub(colon + 1, last - 1), family)
    local how = family == 'python' and inside:match('![rsa]$') or nil ---@type string?
    if family == 'rust' and not inside:find('^[%w_]*%s*$') or inside:find('\\', 1, true) or inside:find('^%s*"[^"]*"%s*$') then -- {"a": 2} is json
      spec, how = nil, nil
    end
    if spec then
      -- what's in front of the : is a variable, and that has more to say about itself
      local at = (inside == '' or ctx.typed) and from or how and colon - 2 or colon --[[@as integer]]
      local new = answer(spec, family, rank)
      if how then
        table.insert(new.rows, { how, convert[how:sub(2)] })
      end
      found[#found + 1] = { s = at, e = last, answer = new }
    elseif family == 'python' and not colon and inside:find('^[%w_.]+%s*=%s*$') and (ctx.typed or rank) then
      local name = inside:match('^[%w_.]+')
      found[#found + 1] = { s = ctx.typed and from or last - 1, e = last, answer = { title = names.python, short = 'like ' .. name .. '=42', rows = { { 'means', 'the name and the value' }, { 'gives', ('%s=42 for %s = 42'):format(name, name) } }, rank = rank } }
    elseif how and not colon then
      found[#found + 1] = { s = (#inside == 2 or ctx.typed) and from or last - 2, e = last, answer = { title = names.python, short = convert[how:sub(2)], rows = { { 'means', 'anything, ' .. convert[how:sub(2)] } }, rank = rank } }
    end
  end
end

-- {0,-10:N2}
---@param found whatis.Found[]
local function dotnet(ctx, s, e, rank, found)
  local line = ctx.line
  for _, place in ipairs(braces(line, s, e)) do
    local from, last, colon = place[1], place[2], place[3]
    local inside, format = line:sub(from + 1, (colon or last) - 1), colon and line:sub(colon + 1, last - 1)
    local width = inside:match(',%s*(%-?%d+)%s*$')
    local spec = format and formats().net(format, inside) or not format and width and { letter = 's', noun = 'anything, as text', rows = {} } or nil
    if spec then
      if width and not spec.width then
        spec.width, spec.align = math.abs(tonumber(width) --[[@as integer]]), width:find('^%-') and '<' or '>'
      end
      local at = (inside:find('^%d*[,%-%d%s]*$') or ctx.typed) and from or width and from + 1 + #inside - #inside:match(',%s*%-?%d+%s*$') or colon --[[@as integer]]
      found[#found + 1] = { s = at, e = last, answer = answer(spec, 'net', rank) }
    end
  end
end

-- one text with { }, which could be python, rust, c++ or .net
---@param found whatis.Found[]
local function any_braces(ctx, found)
  local line = ctx.line
  if line:find('%a!%s*[%[({]') then
    return colons(ctx, 1, #line, 'rust', nil, found)
  elseif line:find('Console%.') or line:find('%$"') or line:find('String%.Format') or line:find('["\'] %-f ') or line:find('{%w+,%-?%d') or line:find('{%d+:%u%d*}') or line:find('{[%w_.]+:[NCPDXEFGR]%d+}') or line:find('{%d*:[#,]*0[.0]*}') then
    return dotnet(ctx, 1, #line, nil, found)
  elseif line:find('%f[%w]f["\']') or line:find('["\']%.format%(') then
    return colons(ctx, 1, #line, 'python', nil, found)
  elseif line:find('%f[%w]format%(["\']') or line:find('fmt::') or line:find('println?%("') and line:find('std::') then
    return colons(ctx, 1, #line, 'cpp', nil, found)
  end
  local first = braces(line, 1, #line)[1]
  if not first then
    return
  end
  local from, last, colon = first[1], first[2], first[3]
  if not colon or not line:sub(from + 1, colon - 1):find('^[%w_]*$') or from ~= 1 or last ~= #line then
    return colons(ctx, 1, #line, 'python', nil, found)
  end
  local text = line:sub(colon + 1, last - 1)
  local python, rust = formats().colon(text, 'python'), formats().colon(text, 'rust')
  if not python or not rust then
    local spec = python or rust or formats().colon(text, 'cpp')
    found[#found + 1] = spec and { s = from, e = last, answer = answer(spec, python and 'python' or rust and 'rust' or 'cpp') } or nil
    return
  end
  local one, other = answer(python, 'python'), answer(rust, 'rust')
  if vim.deep_equal(one.rows, other.rows) then
    one.title = 'format (python, rust)'
  else
    one.title, one.rows[1][1] = 'format', 'python'
    other.rows[1][1] = 'rust'
    vim.list_extend(one.rows, other.rows)
  end
  found[#found + 1] = { s = from, e = last, answer = one }
end

-- a pattern like #,##0.00 in new DecimalFormat("#,##0.00") and x.ToString("0.00")
---@param found whatis.Found[]
local function patterns(ctx, found)
  local line = ctx.line
  if ctx.asked and line:find('^[<>^=+,_%d]*%.%d+[fFeEgGs%%]$') then
    local spec = formats().colon(line, 'python')
    found[#found + 1] = spec and { s = 1, e = #line, answer = answer(spec, 'python') } or nil
    return
  elseif ctx.asked and line:find('^[#0]') and line:find('#') then
    local spec = formats().pattern(line)
    found[#found + 1] = spec and { s = 1, e = #line, answer = answer(spec, 'number') } or nil
    return
  end
  for _, before in ipairs({ 'decimalformat%(%s*"()', 'numberformat%(%s*"()', 'applypattern%(%s*"()', '%.tostring%(%s*"()', 'positiveformat%s*=%s*@?"()' }) do
    local s = ctx.lower:match(before)
    local e = s and line:find('"', s, true)
    if e then
      local text = line:sub(s, e - 1)
      local net = before:find('tostring', 1, true) ~= nil
      local spec = net and not text:find('^[dDfFgG]$') and formats().net(text, ctx.lower:sub(1, s)) or not net and formats().pattern(text) or nil
      found[#found + 1] = spec and { s = s, e = e - 1, answer = answer(spec, net and 'net' or 'number') } or nil
    end
  end
end

-- format(x, ".2f") in python
---@param found whatis.Found[]
local function in_format(ctx, found)
  local s, e = ctx.line:match('%f[%w]format%([^"\']+,%s*["\']()[^"\']+()["\']%s*%)')
  local spec = s and formats().colon(ctx.line:sub(s, e - 1), 'python')
  found[#found + 1] = spec and { s = s, e = e - 1, answer = answer(spec, 'python') } or nil
end

local cpp_words = { 'format', 'print(', 'println(', 'fmt::', 'spdlog', 'log' }
local net_words = { 'format', 'write', 'log', ' -f ', 'append' }
local sql = { 'select ', 'insert ', 'update ', 'delete ', 'where ', 'values' }

local find, explain = util.all_at_once(function(ctx)
  local line, found = ctx.line, {}
  local has_percent, has_brace = line:find('%', 1, true), line:find('{', 1, true)
  if ctx.typed then
    if line:find('^%%%*?%d*%[%^?%]?[^%]]+%]$') then
      ctx.lower = 'scanf'
    end
    if has_percent and typed_printf(line) and not util.has(ctx, about_time) and not (line:find('://', 1, true) and not line:find('printf', 1, true)) then
      percents(ctx, 1, #line, typed_percent(line), nil, found)
    end
    if has_brace and #found == 0 then
      any_braces(ctx, found)
    elseif #found == 0 then
      patterns(ctx, found)
      in_format(ctx, found)
    end
    return found
  end
  local language = util.language(ctx)
  local lower = ctx.lower
  if has_percent and not util.has(ctx, about_time) then
    local rule = percent[language] or others
    local family, words = rule[1], rule[2]
    local sure = not words or util.has(ctx, words)
    if family == 'any' and line:find('%f[%w]%u%l*f%(') then
      family = 'go'
    end
    if language == 'xml' then
      sure = line:find('%%%d%$') ~= nil
      percents(ctx, sure and 1 or 2, sure and #line or 1, 'java', 1, found)
    elseif sure or not rule.only then
      local list = util.strings(line)
      if family == 'shell' or language == '' then
        local s, e = line:match('%f[%w-]printf%s+()%%[^%s"\']+()')
        list[#list + 1] = s and { s = s, e = e - 1 } or nil
      end
      for _, text in ipairs(list) do
        local fits, rank = true, sure and 1 or 2
        if family == 'python' then
          fits = not util.has(ctx, sql)
          rank = (sure or line:find('^["\']+%s*%%', text.e + 1)) and 1 or 2
        elseif family == 'shell' then
          fits = (' ' .. lower:sub(1, text.s)):find('[^%w-]printf%s[^|;&]*$') ~= nil or lower:sub(1, text.s):find('awk', 1, true) ~= nil
        elseif family == 'lua' then
          fits = lower:find('^["\']+%)?:format', text.e + 1) ~= nil or lower:sub(1, text.s):find('format%([^"\']*["\']$') ~= nil or lower:sub(1, text.s):find('printf%([^"\']*["\']$') ~= nil
        end
        if fits then
          percents(ctx, text.s, text.e, family, rank, found)
        end
      end
    end
  end
  if has_brace and (language == 'python' or language == 'rust' or language == 'cpp' and util.has(ctx, cpp_words)) then
    for _, text in ipairs(util.strings(line)) do
      local before = line:sub(1, text.s - 1)
      if language ~= 'python' or text.filled and before:find('[fF][rR]?["\']+$') or before:find('[rR][fF]["\']+$') or line:find('^["\']+%.format', text.e + 1) then
        colons(ctx, text.s, text.e, language, 1, found)
      end
    end
  elseif has_brace and (language == 'csharp' or language == 'powershell') then
    for _, text in ipairs(util.strings(line)) do
      if text.filled and line:sub(1, text.s - 1):find('%$@?"$') or util.has(ctx, net_words) then
        dotnet(ctx, text.s, text.e, 1, found)
      end
    end
  end
  if language == 'csharp' or language == 'java' or language == 'dart' or language == 'swift' then
    patterns(ctx, found)
  elseif language == 'python' then
    in_format(ctx, found)
  end
  return found
end)

return { { name = 'format', rank = 1, find = find, explain = explain } }
