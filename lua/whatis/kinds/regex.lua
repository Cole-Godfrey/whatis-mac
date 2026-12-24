-- regular expressions and lua patterns, in strings, between slashes and after things like grep and =~
local util = require('whatis.util')

local reader
local function regex()
  reader = reader or require('whatis.regex')
  return reader
end

-- nothing but a regular expression looks like this
local certain = {
  '%(%?[:=!>]', '%(%?<[=!%a_]', '%(%?P[<=]', '%(%?[imsx]+[:)]', '%(%.[*+]%??%)', '\\[dwsDWS][+*?{]', '\\[dws]\\[dws]',
  '%[%^?[^%[%]]*\\[dwsDWS][^%[]*%]', '%[%^?[^%[%]]*%w%-%w[^%[%]]*%][+?{]', '%[%^?[^%[%]]*%a%-%a[^%[%]]*%]%*', '%[%^[^%[%]]+%][+*]',
  '\\b[(%[]', '[)%]]\\b', '\\b%w+\\b', '^%^.*[\\%[(.].*%$$', '\\%.%(?[%w|]+%)?%$$', '^%^.*%.[*+]', '%.[*+].*%$$', '%.[*+]\\%.',
}

-- the start of a string is one if these come before it
local callers = {
  '%f[%w]re%.%l+%(%s*$', '%f[%w]regexp?[%w_.:!]*%(%s*$', '%f[%w]regexp?%s+[%w_]+%(%s*$', '%f[%w]regexp?%.%w+%([^,"\'`]+,%s*$', '%f[%w]regexp?["\']?%s*[:=]%s*$',
  '%f[%w]pattern%.%l+%(%s*$', 'preg_[%w_]+%(%s*%[?%s*$', '=~%s*$', '%f[%w]regexp_%w+%([^,]+,%s*$', '%f[%w]%l*regexp?%([^,"\'`]*$',
}

local slashed = { javascript = true, html = true, ruby = true, perl = true, awk = true, crystal = true }
local before_slash = {
  ['return'] = true, case = true, when = true, ['if'] = true, unless = true, ['elsif'] = true, ['and'] = true, ['or'] = true, ['not'] = true,
  split = true, ['typeof'] = true, ['in'] = true, ['of'] = true, ['else'] = true, puts = true, ['yield'] = true, ['while'] = true,
}

local function matches(list, text)
  for _, pattern in ipairs(list) do
    if text:find(pattern) then
      return true
    end
  end
  return false
end

---@param opts { sort?: string, flags?: string, quick?: boolean, becomes?: string }
---@return whatis.Answer?
local function explain(text, opts)
  local tree = #text <= 600 and regex().read(text, opts.sort, opts.flags)
  if not tree then
    return
  end
  local only_text = tree.is == 'row' and #tree > 0
  for _, node in ipairs(tree) do
    only_text = only_text and node.is == 'text' and node.min == 1 and node.max == 1
  end
  if only_text or #text < 2 then
    return
  end
  local rows = {}
  local function add(label, value)
    rows[#rows + 1] = value and { label, value } or nil
  end
  local example = regex().example(tree)
  add('fits', example and (example:gsub('\n', '\\n'):gsub('\t', '\\t'):gsub('\r', '\\r')))
  add('careful', opts.sort ~= 'lua' and regex().careful(tree, text, opts.quick) or nil)
  local pieces = regex().rows(tree)
  for n, row in ipairs(pieces) do
    if n > 24 and #pieces > 26 then
      add('…', ('%d more pieces'):format(#pieces - 24))
      break
    end
    rows[#rows + 1] = row
  end
  for flag in (opts.flags or ''):gmatch('%a') do
    add(flag, regex().flags[flag])
  end
  add('becomes', opts.becomes)
  return { title = opts.sort == 'lua' and 'lua pattern' or 'regex', short = example and 'like ' .. example, rows = rows }
end

-- where a pattern between two slashes ends, if at is the first one
local function closing(line, at, slash)
  local i, inside = at + 1, false
  while i <= #line do
    local c = line:sub(i, i)
    if c == '\\' then
      i = i + 1
    elseif c == '[' then
      inside = true
    elseif c == ']' then
      inside = false
    elseif c == slash and not inside then
      return i
    end
    i = i + 1
  end
end

-- like "^$name", "#{name}" and "{{ name }}". nothing can match a letter after the end
local function template(text)
  return text:find('[$#]{') or text:find('{{') or (' ' .. text):find('[^\\]%$[%w_(]')
end

local function in_lua(ctx, found)
  for _, string in ipairs(util.strings(ctx.line)) do
    local text, before = ctx.line:sub(string.s, string.e), ctx.line:sub(1, string.s - 2)
    local after = ctx.line:sub(string.e + 1)
    local called = before:find('[:.]g?match%(%s*$') or before:find('[:.]gsub%(%s*$') or before:find('[:.]find%(%s*$')
      or before:find('%f[%w]string%.[gmf]%l+%([^"\']+,%s*$') or before:find('%f[%w]vim%.g?split%([^"\']+,%s*$')
    local sure = text:find('%%[acdglpsuwxACDGLPSUWX][-+*?]') or text:find('%%f%[') or text:find('%%b%p%p') or text:find('%[[^%]]*%%%a[^%]]*%]')
      or called and text:find('[%%%[(.^$*+?]')
    local other = after:find('^["\']%)?:format%(') or before:find('format%(%s*$') or before:find('date%(%s*$')
      or after:find('^["\']%s*,%s*[%w_]+%s*,%s*true') or after:find('plain%s*=%s*true') or text:find('\\[^%p]')
      or text:find('%%[BEFHIJKMNOQRTVYZehijkmnoqrtvyz]') -- a date
    if sure and not other then
      found[#found + 1] = { s = string.s, e = string.e, answer = explain(text:gsub('\\(%p)', '%1'), { sort = 'lua' }) }
    end
  end
end

local function in_strings(ctx, found, quick)
  local language = util.language(ctx)
  for _, string in ipairs(util.strings(ctx.line)) do
    local s, text = string.s, ctx.line:sub(string.s, string.e)
    local before = ctx.lower:sub(1, s - 2):gsub('%f[%w][rbuf]+$', ''):gsub('[@$]$', '')
    local flags
    local inner, letters = text:match('^/(.+)/(%a*)$')
    if inner and before:find('preg_') then
      text, flags, s = inner, letters, s + 1
    end
    -- in most languages a backslash needs another one in front of it
    if not string.raw and text:find('\\\\') and not text:find('%f[\\]\\[dwsDWS.(%[+*?]') then
      text = text:gsub('\\\\', '\\')
    end
    text = text:gsub('\\(["\'`])', '%1')
    if language == 'cpp' and string.raw then -- R"(this)"
      local mark, body = text:match('^(%w*)%((.*)%)(%w*)$')
      text, s = body or text, body and s + #mark + 1 or s
    end
    local said, sort = matches(callers, before) and not (language == 'elixir' and before:find('=~%s*$')), nil
    local start = ctx.line:sub(1, s - 2)
    local search = (start:match('^.*%f[%w](%l?grep%s.*)$') or start:match('^.*%f[%w](rg%s.*)$') or '|'):gsub('(["\']).-%1', '')
    if not search:find('[|;]') and not search:find('%-%-[%w-]+=$') and not search:find('%s%-%a*F') and not search:find('%s%-[gt]%s*$') then
      said = true
      sort = search:find('^grep') and not search:find('%s%-%a*[EP]') and not search:find('%-%-[pe][ex][rt]') and 'basic' or nil
    end
    local path = text:find('^%a:\\') or text:find('^\\\\') or text:find('%*%*')
    if #text > 1 and not path and not string.filled and not template(text) and text:find('[\\%[(^$*+?{|.]') and (said or matches(certain, text)) then
      local e = string.e - (inner and flags and #flags + 1 or 0) - (s > string.s and not flags and s - string.s or 0)
      found[#found + 1] = { s = s, e = e, answer = explain(text, { sort = sort, flags = flags, quick = quick }), said = said }
    end
  end
end

local function in_slashes(ctx, found, quick)
  local line, language, i = ctx.line, util.language(ctx), 1
  while true do
    local at = line:find('/', i, true)
    if not at then
      return
    end
    i = at + 1
    local before = line:sub(1, at - 1)
    local char, name = before:match('(%S)%s*$'), before:match('%f[%w_]([%a_]+)%s*$')
    local possible = not char or char:find('[(,=:%[!&|?{};~+<>]') or name and before_slash[name] or before:find('~r$')
    local e = possible and not line:find('^[/*%s]', at + 1) and closing(line, at, '/')
    if e then
      local text, flags = line:sub(at + 1, e - 1), line:match('^%a*', e + 1)
      local ends = not text:find('%s%*$') and not flags:find('[^dgimsuyvxnAo]') and not line:find('^[%w/*"\'`]', e + 1 + #flags)
      if ends and not template(text) and (matches(certain, text) or slashed[language] and text:find('[\\%[(^$*+?|]')) then
        found[#found + 1] = { s = at, e = e + #flags, answer = explain(text, { flags = flags, quick = quick }) }
        i = e + 1 + #flags
      end
    end
  end
end

-- s/this/that/ in sed and perl
local function in_sed(ctx, found)
  local line, language, i = ctx.line, util.language(ctx), 1
  while true do
    local _, at, slash = line:find('%f[%w]s([/|#,@!:])', i)
    if not at then
      return
    end
    i = at + 1
    local e = closing(line, at, slash)
    local last = e and closing(line, e, slash)
    if last and not template(line:sub(at + 1, e - 1)) then
      local text, becomes = line:sub(at + 1, e - 1), line:sub(e + 1, last - 1)
      local modern = language == 'perl' or line:find('perl') or line:find('sed%s+.-%-%a*[Er]') or not line:find('sed') and ctx.asked and not text:find('\\[(|{+?]')
      local sort = not modern and 'basic' or nil
      found[#found + 1] = {
        s = at - 1, e = last + #line:match('^[%dgiI]*', last + 1), said = true,
        answer = explain(text, { sort = sort, becomes = becomes == '' and 'nothing, so it gets removed' or becomes }),
      }
      i = last + 1
    end
  end
end

-- without quotes around them, in bash, nginx and apache
local bare = {
  { '=~', '=~%s+()[^%s"\'/$]%S*()%s+%]%]' }, { 'location', '%f[%w]location%s+~%*?%s+()[^%s"\']+()' }, { 'rewrite', '^%s*rewrite%s+()[^%s"\'`]+()%s+%S+.*;' },
  { 'rewriterule', '^%s*#?%s*rewriterule%s+()[^%s"\']+()%s+%S' }, { 'rewritecond', '^%s*#?%s*rewritecond%s+%S+%s+!?()[^%s"\'!=<>-][^%s"\']+()' },
}

local find, words = util.all_at_once(function(ctx)
  local found, line = {}, ctx.line
  if not line:find('[\\%[(^$*+?{|%%]') then
    return found
  end
  local language = util.language(ctx)
  local quick = language == 'go' or language == 'rust'
  local sed = util.has(ctx, { 'sed ', 'perl' }) or language == 'perl' or language == 'sed'
  if ctx.asked then
    -- someone can ask about a whole command, or only the pattern
    if sed or line:find('^s([/|#,@!:]).+%1.*%1[%dgiI]*$') then
      in_sed(ctx, found)
    end
    in_strings(ctx, found, quick)
    found = vim.tbl_filter(function(hit)
      return hit.answer ~= nil and hit.said
    end, found)
    if #found > 0 then
      return found
    end
    local text, flags = line, nil
    if line:find('^/.+/%a*$') then
      text, flags = line:match('^/(.+)/(%a*)$')
    end
    local answer = (matches(certain, text) or text:find('%.[*+]')) and explain(text, { flags = flags })
    if not answer and line:find('%%') and (line:find('%%[adlpsuwx][-+*?]') or line:find('%%f%[') or line:find('%%b%p%p')) then
      answer = explain(line, { sort = 'lua' })
    end
    return answer and { { s = 1, e = #line, answer = answer } } or found
  elseif language == 'lua' then
    in_lua(ctx, found)
  elseif language ~= 'vim' then
    if sed then
      in_sed(ctx, found)
    end
    if #found == 0 then
      in_strings(ctx, found, quick)
      in_slashes(ctx, found, quick)
      for _, rule in ipairs(bare) do
        local s, e = nil, nil
        if ctx.lower:find(rule[1], 1, true) then
          s, e = ctx.lower:match(rule[2])
        end
        if s then
          found[#found + 1] = { s = s, e = e - 1, answer = explain(line:sub(s, e - 1), {}) }
        end
      end
    end
  end
  return vim.tbl_filter(function(hit)
    return hit.answer ~= nil
  end, found)
end)

---@type whatis.Kind[]
return { { name = 'regex', find = find, explain = words } }
