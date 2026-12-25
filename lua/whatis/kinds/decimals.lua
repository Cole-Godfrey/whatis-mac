local util = require('whatis.util')

local abs, floor, max = math.abs, math.floor, math.max

local find_number = util.patterns('%f[%w_.]%d[%d_]*%.%d[%d_]*', '%f[%w_.]%.%d[%d_]*')

-- 0.2126, .5f, 3.141_592 and 6.02e23, but no versions or ip addresses
local function find(line, init)
  while true do
    local s, e = find_number(line, init)
    if not s then
      return
    end
    e = e + #(line:match('^[eE][+-]?%d+', e + 1) or '')
    local rest = line:match('^[%w_.]*', e + 1)
    local type = rest:match('^_?[fFdD]%d*$') or rest:match('^[lLhHmM]$')
    if rest == '' or type or rest == '.' or rest:find('^%.%a') then
      return s, e + #(type or '')
    end
    init = e + #rest + 1
  end
end

---@class whatis.Decimal
---@field value number
---@field digits integer how many there are, without a 0 in front of the point
---@field exact integer how many there are, without any 0 in front of them
---@field step number what one more in the last digit is worth
---@field power integer
---@field row? table where it's from in decimals.lua

---@return whatis.Decimal
local function parse(text)
  local whole, fraction, power = text:gsub('_', ''):match('^(%d*)%.(%d*)[eE]?([+-]?%d*)')
  power = tonumber(power) or 0
  local digits = (whole:gsub('^0+', '') .. fraction):gsub('0+$', '')
  return {
    value = tonumber(('%s.%se%d'):format(whole, fraction, power)) or math.huge,
    digits = #digits,
    exact = #digits:gsub('^0+', ''),
    step = 10 ^ (power - #fraction),
    power = power,
  }
end

local known = {} ---@type whatis.Decimal[]
for _, row in ipairs(require('whatis.decimals')) do
  row.values = {}
  for text in row[1]:gmatch('%S+') do
    local n = parse(text)
    n.row = row
    known[#known + 1] = n
    row.values[#row.values + 1] = n.value
  end
end
table.sort(known, function(a, b)
  return a.value < b.value
end)

-- how much smaller or bigger a number can be when it's a known one with fewer digits
---@param n whatis.Decimal
---@return number smaller, number bigger
local function slack(n)
  if n.exact < 6 then
    return 0, 0
  end
  -- 32-bit floats stop being exact after 7 digits, 64-bit ones after 16
  local float = n.value * 2 ^ (n.exact < 10 and n.exact > 7 and -24 or -52)
  return max(n.step * 0.9999, float), max(n.step * 0.5001, float)
end

-- the decimals on the line, to see which ones are next to each other
local function neighbors(ctx)
  if not ctx.decimals then
    ctx.decimals = {}
    local s, e = find(ctx.line, 1)
    while s do
      ctx.decimals[parse(ctx.line:sub(s, e)).value] = true
      s, e = find(ctx.line, e + 1)
    end
  end
  return ctx.decimals
end

---@param n whatis.Decimal
local function sure(n, row, ctx)
  if ctx.asked or (row.near and util.mentions(ctx, row.near)) then
    return true
  end
  local others = neighbors(ctx)
  for _, value in ipairs(row.values) do
    if value ~= n.value and others[value] then
      return true
    end
  end
  return not row.near and n.digits + (abs(n.power) > 7 and 2 or 0) >= 5
end

-- 0x1.8p3, the way c writes floats without rounding them
local hex_float = {
  name = 'number',
  find = util.patterns('%f[%w_]0[xX]%x+%.?%x*[pP][+-]?%d+'),
  explain = function(text)
    local whole, fraction, power = text:match('^0[xX](%x+)%.?(%x*)[pP]%+?(-?%d+)$')
    local value = 0.0 -- not a 64-bit integer in lua 5.4
    for digit in (whole .. fraction):gmatch('%x') do
      value = value * 16 + tonumber(digit, 16)
    end
    value = value * 2 ^ (tonumber(power) - 4 * #fraction)
    local short
    for digits = 6, 17 do
      short = ('%.' .. digits .. 'g'):format(value)
      if tonumber(short) == value then
        break
      end
    end
    local rows = { { 'is', short } }
    for _, n in ipairs(known) do
      if n.value == value then
        table.insert(rows, 1, { 'means', n.row[2] })
        break
      end
    end
    return { title = 'number', short = rows[1][2], rows = rows }
  end,
}

---@type whatis.Kind[]
return {
  hex_float,
  {
    name = 'constant',
    find = find,
    explain = function(text, ctx)
      local n = parse(text)
      if n.value == math.huge then
        return
      end
      local smaller, bigger = slack(n)
      -- the first known one that isn't too small
      local low, high = 1, #known + 1
      while low < high do
        local middle = floor((low + high) / 2)
        if known[middle].value < n.value - bigger then
          low = middle + 1
        else
          high = middle
        end
      end
      local best
      for i = low, #known do
        local other = known[i]
        if other.value > n.value + smaller then
          break
        end
        local off = abs(other.value - n.value)
        if (off == 0 or other.exact > 7) and (not best or off < best.off) and sure(n, other.row, ctx) then
          best = { off = off, words = other.row[2] }
        end
      end
      if best then
        return { title = 'well-known number', short = best.words, rows = { { 'means', best.words } } }
      end
    end,
  },
}
