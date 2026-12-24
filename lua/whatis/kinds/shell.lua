-- the symbols in shell scripts and makefiles, like ${file##*/}, 2>&1, set -euo pipefail and $@
local util = require('whatis.util')

local loaded
local function shell()
  loaded = loaded or require('whatis.shell')
  return loaded
end

---@param ctx whatis.Context
---@return whatis.Found[]
local function read(ctx)
  local line, what = ctx.line, util.shell(ctx)
  if not line:find('[$<>&{%-+#:=|]') then
    return {}
  end
  local list ---@type whatis.Symbol[]
  if ctx.asked and (not what or what == 'any') then
    list = shell().read(line, { sort = 'sh', sure = true, asked = true })
  elseif what == 'make' then
    list = line:find('^\t') and shell().read(line, { sort = 'sh', sure = true, prefix = '$$' }) or {}
  elseif what == 'sh' or what == 'zsh' then
    list = shell().read(line, { sort = what == 'zsh' and 'zsh' or 'sh', sure = true })
  elseif what == 'part' or what == 'any' then
    list = shell().read(line, { sort = 'part' })
  else
    list = shell().streams(line)
  end
  return vim.tbl_map(function(hit)
    -- the ones inside of others come first
    return { s = hit.s, e = hit.e, answer = { title = hit.title or 'shell', short = hit.short, rows = hit.rows, rank = 1 - hit.depth } }
  end, list)
end

local find_make, explain_make = util.all_at_once(function(ctx)
  local what = util.shell(ctx)
  if what ~= 'make' and not (ctx.asked and (not what or what == 'any')) then
    return {}
  end
  return vim.tbl_map(function(hit)
    return { s = hit.s, e = hit.e, answer = { title = 'make', short = hit.short, rows = hit.rows } }
  end, shell().make(ctx.line, ctx.asked, function()
    local before
    for _, line in ipairs(ctx.lines()) do
      if line == ctx.line then
        return before ~= nil and before:find('\\$') ~= nil
      end
      before = line
    end
    return false
  end))
end)

-- a value can only be found once by each kind, so there's one for each level: ${a:-${b##*/}} has two
local kinds, seen = {}, {} ---@type whatis.Kind[], { ctx?: whatis.Context, list?: whatis.Found[] }
for depth = 0, 3 do
  local find, explain = util.all_at_once(function(ctx)
    if seen.ctx ~= ctx then
      seen = { ctx = ctx, list = read(ctx) }
    end
    return vim.tbl_filter(function(hit)
      return hit.answer.rank == 1 - depth
    end, seen.list)
  end)
  kinds[#kinds + 1] = { name = 'shell', find = find, explain = explain }
end
kinds[#kinds + 1] = { name = 'make', find = find_make, explain = explain_make }
return kinds
