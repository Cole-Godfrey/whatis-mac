-- iPhone17,1 is what apple calls a phone in crash reports and logs
local util = require('whatis.util')

local names ---@type table<string, string>?
local function name_of(code)
  if not names then
    names = {}
    for name, codes in pairs(require('whatis.devices')) do
      for one in codes:gmatch('%S+') do
        names[one], names[one:lower()] = name, name
      end
    end
  end
  return names[code]
end

local look = util.patterns('%f[%w]%a+%d%d?,%d%d?%f[^%w]')

---@type whatis.Kind[]
return {
  {
    name = 'device',
    rank = 0,
    find = function(line, init)
      if line:find('%d,%d', init) then
        return look(line, init)
      end
    end,
    explain = function(text, ctx)
      -- watch1,2 in code is a variable and a number
      local name = (ctx.asked or text:find('%u')) and name_of(ctx.asked and text:lower() or text)
      return name and { title = 'device', short = name, rows = { { 'name', name } } } or nil
    end,
  },
}
