-- reads the places where vim's options get set, like set fo-=cro and vim.opt.completeopt = { 'menu' }
local util = require('whatis.util')

local M = {}

---@param name string
---@return whatis.Option?
function M.get(name)
  return require('whatis.options').get(name)
end

---@class whatis.Setting
---@field option whatis.Option
---@field op string
---@field value? string
---@field parts? whatis.Parts from a lua table
---@field name { s: integer, e: integer }
---@field at? { s: integer, e: integer } where the value is, with its quotes
---@field chain? boolean one of several + and - after each other
---@field e? integer where all of it ends, after :set

-- one option in the arguments of :set, like fo-=cro, nowrap and nu!
---@param line string
---@param i integer
---@param last integer
---@return whatis.Setting?
---@return integer next
function M.one(line, i, last)
  local word = line:match('^t_%w%w', i) or line:match('^%l+', i)
  local option = word and M.get(word)
  local op = ''
  if word and not option then
    local start, rest = word:match('^(no)(%l+)$')
    if not start then
      start, rest = word:match('^(inv)(%l+)$')
    end
    option = rest and M.get(rest)
    op = start == 'no' and 'no' or '!'
    option = option and option.sort == 'on' and option or nil
  end
  local e = word and i + #word - 1 or i
  local sign, s = line:match('^%s*([-+^]?=)()', e + 1)
  if not sign then
    sign, s = line:match('^(:)()', e + 1)
  end
  local value, at
  if word and sign and s - 1 <= last then
    local j = s
    while j <= last and not line:find('^[%s|]', j) and not line:find('^<%u?%l?[rRa]%l?>', j) do
      j = j + (line:sub(j, j) == '\\' and 2 or 1)
    end
    j = math.min(j, last + 1)
    value = line:sub(s, j - 1):gsub('\\+([%s|"])', '%1'):gsub('\\\\', '\\')
    at = j > s and { s = s, e = j - 1 } or nil
    op = sign == ':' and '=' or sign
    if not option then
      return nil, j
    end
    return { option = option, op = op, value = value, name = { s = i, e = e }, at = at, e = j - 1 }, j
  end
  local after = line:match('^[!?<]', e + 1) or line:match('^&%l*', e + 1) or ''
  if after ~= '' then
    op = after
  end
  local next = e + 1 + #after
  if not option or next <= last and not line:find('^[%s|"\'%)%]<]', next) then
    return nil, line:find('[%s|]', next) or #line + 1
  end
  return { option = option, op = op, name = { s = i, e = e }, e = next - 1 }, next
end

-- everything after :set, up to a | or a comment
---@return whatis.Setting[] list
---@return boolean all whether vim knows all of them
---@return integer last where the last one ends
function M.arguments(line, i, last)
  local list, all, e = {}, true, i
  while true do
    i = line:match('^%s*()', i)
    if i > last or line:find('^[|"]', i) or line:find('^<%u?%l?[rRa]%l?>', i) then
      return list, all, e
    end
    local setting, next = M.one(line, i, last)
    if setting then
      list[#list + 1] = setting
      e = setting.e
    else
      all = false
    end
    i = math.max(next, i + 1)
  end
end

-- a string in lua, or in vim with quotes
---@return string? text
---@return integer? e
function M.quoted(line, i, vim_file)
  local quote = line:sub(i, i)
  if quote == '"' or quote == "'" then
    local e = i + 1
    while e <= #line and line:sub(e, e) ~= quote do
      e = e + (line:sub(e, e) == '\\' and not (vim_file and quote == "'") and 2 or 1)
    end
    if e > #line then
      return
    end
    local text = line:sub(i + 1, e - 1)
    if not (vim_file and quote == "'") then
      text = text:gsub('\\([\\"\'])', '%1'):gsub('\\t', '\t')
    end
    return text, e
  end
  local open = line:match('^%[=*%[', i)
  local close = open and not vim_file and open:gsub('%[', ']')
  local s, e = line:find(close or '\0', i, true)
  if close and s then
    return line:sub(i + #open, s - 1), e
  end
end

-- { 'c', 'r', o = true, tab = '» ' }
---@return whatis.Parts? parts
---@return integer? e
local function items(line, i)
  local parts, list = {}, {}
  i = i + 1
  while true do
    i = line:match('^[%s,;]*()', i)
    if line:sub(i, i) == '}' then
      parts.pairs = #list > 0 and list or nil
      return parts, i
    end
    local key, after = line:match('^([%a_][%w_]*)%s*=%s*()', i)
    if not key then
      key, after = line:match('^%[%s*["\']([^"\']+)["\']%s*%]%s*=%s*()', i)
    end
    i = after or i
    local text, e = M.quoted(line, i)
    if not text then
      text = line:match('^%-?[%d.]+', i) or line:match('^true%f[^%w]', i) or line:match('^false%f[^%w]', i)
      e = text and i + #text - 1
    end
    if not text then
      return
    end
    if key and text == 'true' then
      parts[#parts + 1], parts.keyed = key, true
    elseif key then
      list[#list + 1] = { key, text }
    else
      parts[#parts + 1] = text
    end
    i = e + 1
  end
end

-- the value in front of which an = or a ( is
---@return whatis.Setting? with only value, parts and at
local function value_at(line, i, option, vim_file)
  i = line:match('^%s*()', i)
  local text, e = M.quoted(line, i, vim_file)
  if text then
    return { value = text, at = { s = i, e = e } }
  elseif line:sub(i, i) == '{' and not vim_file then
    local parts, last = items(line, i)
    if parts then
      return { value = table.concat(parts, option.sort == 'flags' and '' or ','), parts = parts, at = { s = i, e = last } }
    end
    return
  end
  local word = line:match('^%-?%d+%f[^%w.]', i) or line:match('^true%f[^%w]', i) or line:match('^false%f[^%w]', i)
  if word then
    return { value = word, at = { s = i, e = i + #word - 1 } }
  end
end

-- the values after an = in lua and vim: one, a chain like vim.opt.fo - 'o' + 'j', or strings with something else around them
---@return whatis.Setting[]
function M.values(line, i, name, option, op, vim_file)
  local list = {}
  local function add(setting, how)
    if setting then
      setting.option, setting.op, setting.name = option, how, name
      list[#list + 1] = setting
      return setting.at.e + 1
    end
  end
  local after = line:match('^%s*[%w_.]*%.' .. line:sub(name.s, name.e) .. '%s*()[-+^.]', i) or vim_file and line:match('^%s*&' .. line:sub(name.s, name.e) .. '%s*()%.', i)
  while after do
    local sign, next = line:match('^%s*([-+^])%s*()', after)
    if not sign then
      sign, next = line:match('^%s*(%.%.?)%s*()', after)
    end
    after = next and add(value_at(line, next, option, vim_file), sign:find('%.') and '+=' or sign)
  end
  for _, setting in ipairs(list) do
    setting.chain = #list > 1 and not vim_file
  end
  if #list == 0 then
    local e = add(value_at(line, i, option, vim_file), op)
    if e and line:find('^%s*%.%.?%s*%S', e) then -- only the start of a longer text
      list[1].value, list[1].parts = option.sort == 'bar' and list[1].value or nil, nil
    end
  end
  if #list == 0 and option.sort ~= 'on' then
    local comment = line:find(vim_file and '%s"%s' or '%s%-%-', i) or #line + 1
    for _, string in ipairs(util.strings(line)) do
      local text = line:sub(string.s, string.e)
      if string.s > i and string.e < comment and option.words[text] then
        list[#list + 1] = { option = option, op = op, value = text, name = name, at = { s = string.s - 1, e = string.e + 1 } }
      end
    end
  end
  if #list == 0 then
    list[1] = { option = option, op = '', name = name }
  end
  return list
end

return M
