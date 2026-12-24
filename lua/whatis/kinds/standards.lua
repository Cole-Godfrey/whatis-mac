-- rfcs, peps, numbers of security holes and other standards
local util = require('whatis.util')

local lists ---@type table<string, string> 80 kb, so it's only loaded when a line needs it

---@return string? words, string extra
local function look_up(list, number)
  lists = lists or require('whatis.standards')
  local text = '\n' .. lists[list]
  local _, e = text:find('\n' .. number .. '|', 1, true)
  if not e then
    return nil, ''
  end
  local row = text:match('^[^\n]*', e + 1)
  if list == 'rfc' or list == 'pep' then
    local extra, words = row:match('^([^|]*)|(.*)$')
    return words, extra
  end
  return row, ''
end

local function join(numbers, name)
  local list = vim.split(numbers, ',', { plain = true })
  local last = table.remove(list)
  return name .. ' ' .. (list[1] and table.concat(list, ', ') .. ' and ' or '') .. last
end

---@param title string
---@param words? string
---@param more? string a page about it
---@param rows? { [1]: string, [2]: string }[]
---@return whatis.Answer?
local function answer(title, words, more, rows)
  local all = { words and { 'means', words } or nil }
  vim.list_extend(all, rows or {})
  all[#all + 1] = more and { 'more', more } or nil
  if all[1] then
    return { title = title, short = words, rows = all, rank = words and 1 or 2 }
  end
end

local function rfc(number, line, s, e)
  number = tostring(tonumber(number))
  local words, extra = look_up('rfc', number)
  local newer = extra:match('>(.+)')
  -- RFC 7231, section 6.5.1 and section 6.5.1 of RFC 7231
  local behind, before = line:sub(e + 1), line:sub(1, s - 1)
  local length, section = 0, nil
  for _, pattern in ipairs({ '^%]?[,:]?%s*%(?[Ss]ect?i?o?n?%.?%s*(%d[%d.]*)()', '^%]?,?%s*§+%s*(%d[%d.]*)()', '^#section%-(%d[%d.]*)()' }) do
    local found, stop = behind:match(pattern)
    if found then
      section, length = found:gsub('%.+$', ''), stop - 1 - #found:match('%.*$')
      break
    end
  end
  section = section or before:match('[Ss]ect?i?o?n?%.?%s*(%d[%d.]*%d)%s+o[fn]%s+%[?$') or before:match('[Ss]ection%s+(%d)%s+o[fn]%s+%[?$') or before:match('§%s*(%d[%d.]*%d)%s+o[fn]%s+%[?$')
  local link = 'https://www.rfc-editor.org/rfc/rfc' .. number .. (section and '#section-' .. section or '')
  return answer('rfc', words, tonumber(number) > 0 and link or nil, newer and { { 'replaced by', join(newer, 'rfc') } }), e + length
end

local function pep(number)
  number = tostring(tonumber(number))
  local words, extra = look_up('pep', number)
  if not words then
    return
  end
  local since, status, newer = extra:match('^[%d.,]+'), extra:match('^%l[%l ]*%l'), extra:match('>(.+)')
  local rows = {
    since and { 'since', 'python ' .. since:gsub(',', ', ') } or nil,
  }
  rows[#rows + 1] = status and { 'status', status } or nil
  rows[#rows + 1] = newer and { 'replaced by', join(newer, 'pep') } or nil
  return answer('pep', words, ('https://peps.python.org/pep-%04d/'):format(number), rows)
end

local function cve(year, number)
  local id = year .. '-' .. number
  local words = look_up('cve', id)
  local link = 'https://www.cve.org/CVERecord?id=CVE-' .. id
  return words and answer('security hole', words, link) or { title = 'security hole', short = 'from ' .. year, rows = { { 'from', year }, { 'more', link } }, rank = 2 }
end

-- the lists of github, rust, go and python have their own numbers
local function advisory(text)
  local kind = text:match('^%a+'):upper()
  local id = kind == 'GHSA' and 'GHSA' .. text:sub(5):lower() or text:upper()
  local whose, link = 'github', 'https://github.com/advisories/' .. id
  if kind == 'RUSTSEC' then
    whose, link = 'rust', 'https://rustsec.org/advisories/' .. id .. '.html'
  elseif kind == 'PYSEC' then
    whose, link = 'python', 'https://osv.dev/vulnerability/' .. id
  elseif kind == 'GO' then
    whose, link = 'go', 'https://pkg.go.dev/vuln/' .. id
  end
  return { title = 'security hole', short = "from " .. whose .. "'s list", rows = { { 'from', whose .. "'s list" }, { 'more', link } }, rank = 1 }
end

local function cwe(number)
  number = tostring(tonumber(number))
  local words = look_up('cwe', number)
  return answer('kind of mistake that opens a security hole', words, words and 'https://cwe.mitre.org/data/definitions/' .. number .. '.html')
end

local editions = {
  ['9899'] = { ['1990'] = 'c90', ['1999'] = 'c99', ['2011'] = 'c11', ['2018'] = 'c17', ['2024'] = 'c23' },
  ['14882'] = { ['1998'] = 'c++98', ['2003'] = 'c++03', ['2011'] = 'c++11', ['2014'] = 'c++14', ['2017'] = 'c++17', ['2020'] = 'c++20', ['2024'] = 'c++23' },
}

local function iso(number, line, _, e)
  local part = line:match('^[-_]%d%d?%f[%D]', e + 1)
  local words = part and look_up('iso', number .. '-' .. part:sub(2))
  if words then
    e = e + #part
  else
    words = look_up('iso', number)
  end
  local year = words and line:match('^:([12]%d%d%d)%f[%D]', e + 1)
  local edition = year and editions[number] and editions[number][year]
  return answer('iso standard', words, nil, edition and { { 'version', edition } }), year and e + 5 or e
end

local function ieee(number, line, _, e)
  local more = line:match('^%.%d+%a*%f[^%w]', e + 1) or line:match('^%.%d+', e + 1)
  while more do
    local words = look_up('ieee', number .. more) or look_up('ieee', number .. more:gsub('%a+$', function(letters)
      return letters:upper()
    end)) or look_up('ieee', number .. more:lower())
    if words then
      return answer('ieee standard', words), e + #more
    end
    more = more:find('%a$') and more:match('^%.%d+') or nil
  end
  return answer('ieee standard', look_up('ieee', number)), e
end

local function fips(number, line, _, e)
  local part = line:match('^%-%d%f[%D]', e + 1)
  local words = part and look_up('fips', number .. part)
  return answer('standard of the us government', words or look_up('fips', number)), words and e + #part or e
end

local function nist(number, line, _, e)
  local letter = line:match('^%u', e + 1)
  local words = letter and look_up('sp', '800-' .. number .. letter)
  return answer("advice of the us government's nist", words or look_up('sp', '800-' .. number)), words and e + 1 or e
end

---@param list string
---@param title string
---@param link? string with %s for the number
local function plain(list, title, link)
  return function(number)
    number = tostring(tonumber(number))
    local words = look_up(list, number)
    return answer(title, words, words and link and link:format(number))
  end
end

-- a word that has to be in the line, what comes before the number, and what explains it. all in lowercase
local rules = {
  { 'rfc', '%f[%w]rfc[ _-]?()%d%d?%d?%d?%d?()%f[%D]', rfc },
  { 'rfc', '%f[%w]rfcs? ?#()%d%d?%d?%d?%d?()%f[%D]', rfc },
  { 'pep', '%f[%w]peps?[ -]?()%d%d?%d?%d?()%f[%D]', pep },
  { 'cve-', '%f[%w]cve%-()[12]%d%d%d%-%d%d%d%d+()%f[%D]', function(text)
    return cve(text:match('^(%d+)%-(%d+)$'))
  end },
  { 'ghsa-', '%f[%w]()ghsa%-%w%w%w%w%-%w%w%w%w%-%w%w%w%w()%f[%W]', advisory },
  { 'rustsec-', '%f[%w]()rustsec%-%d%d%d%d%-%d%d%d%d()%f[%W]', advisory },
  { 'pysec-', '%f[%w]()pysec%-%d%d%d%d%-%d+()%f[%W]', advisory },
  { 'go-20', '%f[%w]()go%-20%d%d%-%d%d%d%d()%f[%W]', advisory },
  { 'cwe', '%f[%w]cwe[ :_-]?()%d+()%f[%D]', cwe },
  { 'iso', '%f[%w]iso[ _-]?()%d%d%d%d?%d?()%f[%D]', iso },
  { 'iso/', '%f[%w]iso/iec[ -]?()%d%d%d%d?%d?()%f[%D]', iso },
  { 'ieee', '%f[%w]ieee[ _-]?()%d%d%d%d?()%f[%D]', ieee },
  { 'ieee std', '%f[%w]ieee std%.? ()%d%d%d%d?()%f[%D]', ieee },
  { '802.', '%f[%w.]()802()%.1%d?%l%l?%f[%W]', ieee },
  { '802.3', '%f[%w.]()802()%.3[abu][dftz]%f[%W]', ieee },
  { 'ecma', '%f[%w]ecma[ _-]?()%d%d%d?()%f[%D]', plain('ecma', 'ecma standard') },
  { 'fips', '%f[%w]fips[ _-]?()%d%d%d?()%f[%D]', fips },
  { 'fips pub', '%f[%w]fips pub ()%d%d%d?()%f[%D]', fips },
  { 'sp', '%f[%w]sp[ -]?800%-()%d%d%d?()%f[%D]', nist },
  { 'nist', '%f[%w]nist[ -]800%-()%d%d%d?()%f[%D]', nist },
  { 'bcp', '%f[%w]bcp[ -]?()%d%d%d?()%f[%D]', plain('bcp', 'rfcs with advice', 'https://www.rfc-editor.org/info/bcp%s') },
  { 'jep', '%f[%w]jep[ -]?()%d%d%d?()%f[%D]', plain('jep', 'change to java', 'https://openjdk.org/jeps/%s') },
  { 'jsr', '%f[%w]jsr[ -]?()%d%d%d()%f[%D]', plain('jsr', 'java standard', 'https://jcp.org/en/jsr/detail?id=%s') },
  { 'eip', '%f[%w]eip[ -]?()%d%d%d?%d?()%f[%D]', plain('eip', 'ethereum standard', 'https://eips.ethereum.org/EIPS/eip-%s') },
  { 'erc', '%f[%w]erc[ -]?()%d%d%d?%d?()%f[%D]', plain('eip', 'ethereum standard', 'https://eips.ethereum.org/EIPS/eip-%s') },
  { 'bip', '%f[%w]bip[ -]?()%d%d%d?%d?()%f[%D]', plain('bip', 'bitcoin standard', 'https://bips.dev/%s/') },
}

local find, explain = util.all_at_once(function(ctx)
  local found = {}
  for _, rule in ipairs(rules) do
    local init = ctx.lower:find(rule[1], 1, true)
    while init do
      local first, last, s, e = ctx.lower:find(rule[2], init)
      if first then
        local answer, stop = rule[3](ctx.line:sub(s, e - 1), ctx.line, first, e - 1)
        if answer then
          found[#found + 1] = { s = first, e = math.max(stop or e - 1, e - 1), answer = answer }
        end
      end
      init = last and math.max(last, init) + 1
    end
  end
  return found
end)

---@type whatis.Kind[]
return { { name = 'standard', find = find, explain = explain } }
