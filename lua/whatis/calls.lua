-- finds what neovim ignores or does anyway in the arguments of vim.keymap.set and vim.diagnostic.config
local M = {}

-- the code with spaces for what's in strings and comments, so everything else stays where it is
---@param text string
---@return string
function M.code(text)
  local out, i = {}, 1
  while true do
    local s = text:find('[%-"\'%[]', i)
    if not s then
      out[#out + 1] = text:sub(i)
      return table.concat(out)
    end
    local char, e = text:sub(s, s), nil
    local open = text:match('^%-%-(%[=*%[)', s) or text:match('^%[=*%[', s)
    if open then
      e = select(2, text:find(open:gsub('%[', ']'), s, true)) or #text
    elseif text:find('^%-%-', s) then
      e = (text:find('\n', s, true) or #text + 1) - 1
    elseif char == '"' or char == "'" then
      e = s
      repeat
        e = text:find('[\\\n' .. char .. ']', e + 1) or #text
        local escaped = text:sub(e, e) == '\\'
        e = escaped and e + 1 or e
      until not escaped
    end
    out[#out + 1] = text:sub(i, s - 1) .. (e and text:sub(s, e):gsub('[^\n]', ' ') or char)
    i = (e or s) + 1
  end
end

-- where the last argument of a call starts and ends
---@param code string
---@param open integer where the ( is
---@return integer? s
---@return integer? e
---@return integer count
local function last_argument(code, open)
  local depth, comma, count = 0, open, 1
  local i = open ---@type integer?
  while i do
    local char = code:sub(i, i)
    if char == ',' and depth == 1 then
      comma, count = i, count + 1
    elseif char:find('[({%[]') then
      depth = depth + 1
    elseif char:find('[)}%]]') then
      depth = depth - 1
      if depth == 0 then
        return comma + 1, i - 1, count
      end
    end
    i = code:find('[(){}%[%],]', i + 1)
  end
  return nil, nil, 0
end

---@class whatis.Argument
---@field s integer
---@field e integer
---@field name string
---@field value string
---@field remap? boolean the same options say remap = … too

-- noremap in the options of vim.keymap.set, which ignores it: a mapping is only recursive with remap = true
---@param code string a lua file without what's in strings and comments
---@return whatis.Argument[]
function M.noremap(code)
  if not code:find('noremap', 1, true) or not code:find('keymap', 1, true) then
    return {}
  end
  local sets = { ['[%w_.]*%f[%w_]keymap%.set'] = true }
  for name, what in code:gmatch('%f[%w_]([%a_][%w_]*)%s*=%s*vim%.(keymap[%w_.]*)') do
    if what == 'keymap.set' then
      sets['%f[%w_.:]' .. name] = true
    elseif what == 'keymap' then
      sets['%f[%w_.:]' .. name .. '%.set'] = true
    end
  end

  local options = {} ---@type { s: integer, e: integer }[] the last arguments of all calls
  local function calls(pattern, from, to)
    local list = {}
    local at = from
    while true do
      local s, open = code:match('()' .. pattern .. '%s*()%(', at)
      if not s or s > to then
        return list
      end
      local first, last, count = last_argument(code, open)
      if first and count > 3 and not code:sub(first, last):find('%f[%w_]function%f[^%w_]') then
        list[#list + 1] = { s = first, e = last }
      end
      at = open + 1
    end
  end
  local function uses(name, from, to)
    local list = {}
    local at = from
    while true do
      local s, e = code:find('%f[%w_]' .. name .. '%f[^%w_]', at)
      if not s or e > to then
        return list
      end
      if not code:sub(1, s - 1):find('[%w_%)%]]%s*[.:]$', math.max(s - 40, 1)) then
        list[#list + 1] = { s = s, e = e }
      end
      at = e + 1
    end
  end
  local function inside(use, list)
    for _, range in ipairs(list) do
      if use.s >= range.s and use.e <= range.e then
        return true
      end
    end
    return false
  end
  -- whether a table with this name only ever goes to vim.keymap.set
  local function only_for_keymaps(name, from, to, sinks)
    local used = false
    for _, use in ipairs(uses(name, from, to)) do
      if inside(use, sinks) then
        used = true
      else
        local after = code:sub(use.e + 1, use.e + 60)
        local before = code:sub(math.max(use.s - 200, 1), use.s - 1):match('[^\n]*$')
        local set = after:find('^%s*=[^=]') or after:find('^%.[%w_.]+%s*=[^=]') or after:find('^%s*or%f[^%w_]') or after:find('^%s*then%f[^%w_]')
        local again = before:find('%f[%w_]' .. name .. '%s*=[^=]') or before:find('%f[%w_]function%f[^%w_][^%)]*$')
        if not set and not again then
          return false
        end
      end
    end
    return used
  end

  -- local function map(mode, keys, what, opts) that gives its opts to vim.keymap.set
  local at = 1
  while true do
    local s, name, params, body = code:match('()%f[%w_]function%s+([%w_.:]+)%s*(%b())()', at)
    local s2, name2, params2, body2 = code:match('()%f[%w_]([%w_.]+)%s*=%s*function%s*(%b())()', at)
    if s2 and (not s or s2 < s) then
      s, name, params, body = s2, name2, params2, body2
    end
    if not s then
      break
    end
    at = body
    local last = params:match('([%a_][%w_]*)%s*%)$')
    local indent = code:sub(1, s):match('\n([ \t]*)[^\n]*$') or ''
    local to = code:find('\n' .. indent .. 'end%f[^%w_]', body) or code:find('%f[%w_]end%f[^%w_]', body)
    if last and to and select(2, params:gsub(',', '')) >= 2 then
      local sinks = {}
      for pattern in pairs(sets) do
        vim.list_extend(sinks, calls(pattern, body, to))
      end
      if #sinks > 0 and only_for_keymaps(last, body, to, sinks) then
        sets['%f[%w_.:]' .. vim.pesc(name)] = true
      end
    end
  end

  for pattern in pairs(sets) do
    vim.list_extend(options, calls(pattern, 1, #code))
  end
  local found, known = {}, {} ---@type whatis.Argument[], table<integer, true>
  local function add(from, to)
    local text = code:sub(from, to)
    local remap = text:find('%f[%w_]remap%s*=') ~= nil
    for s, value, e in text:gmatch('()%f[%w_]noremap%s*=%s*(%a+)()') do
      if not known[from + s] and (value == 'true' or value == 'false') then
        known[from + s] = true
        found[#found + 1] = { s = from + s - 1, e = from + e - 2, name = 'noremap', value = value, remap = remap }
      end
    end
  end
  for _, range in ipairs(options) do
    add(range.s, range.e)
  end
  local done = {}
  for name, open in code:gmatch('%f[%w_]([%a_][%w_]*)%s*=%s*(){') do
    local all = code:match('^%b{}', open)
    if all and all:find('%f[%w_]noremap%s*=') and not all:find('%f[%w_]function%f[^%w_]') then
      if done[name] == nil then
        done[name] = only_for_keymaps(name, 1, #code, options)
      end
      if done[name] then
        add(open, open + #all - 1)
      end
    end
  end
  table.sort(found, function(a, b)
    return a.s < b.s
  end)
  return found
end

-- everything in vim.diagnostic.config({ ... }), without what's in tables inside of it
---@param code string
---@return whatis.Argument[]
function M.diagnostics(code)
  local found = {}
  for open, all, next in code:gmatch('vim%.diagnostic%.config%s*%(%s*()(%b{})%s*()') do
    if code:find('^%)', next) then -- or else it's only for some of them
      local flat = all:sub(2, -2):gsub('%b{}', function(inner)
        return (' '):rep(#inner)
      end)
      for s, name, value, e in flat:gmatch('()%f[%w_]([%a_]+)%s*=%s*(%a+)()%f[^%w_.(]') do
        found[#found + 1] = { s = open + s, e = open + e - 1, name = name, value = value }
      end
    end
  end
  return found
end

return M
