local characters = require('whatis.characters')
local time = require('whatis.time')
local util = require('whatis.util')

local floor = math.floor

local shapes = {
  { 16, "^0[xX](%x[%x_']*)(.*)$" },
  { 2, "^0[bB]([01][01_']*)(.*)$" },
  { 8, '^0[oO]([0-7][0-7_]*)(.*)$' },
  { 10, "^(%d[%d_']*)(.*)$" },
}
local endings = { '^$', '^[uUlLnNzZ]+$', '^[iuf]%d+$', '^[iu]size$' }

-- splits 0x9e3779b9u into its base and digits. the digits can be grouped with _ or '
-- and the end can say what type it is
---@return integer? base
---@return string? digits
local function parse(text)
  for _, shape in ipairs(shapes) do
    local digits, rest = text:match(shape[2])
    for _, ending in ipairs(digits and endings or {}) do
      if rest:find(ending) then
        return shape[1], (digits:gsub("[_']", ''))
      end
    end
  end
end

-- a whole number the way code writes it. 3.14, 100px and the 12 in x_12 don't count
---@param zeros? boolean 299792458.0 counts too
local function find_literal(line, init, zeros)
  while true do
    local s, e = line:find("%f[%w_]%d[%w_']*", init)
    if not s then
      return
    end
    local text = line:sub(s, e):gsub("[_']+$", ''):gsub("'%w%w?$", '')
    e = s + #text - 1
    local tail = zeros and line:match('^%.0+[fFdDlLmM]?%f[^%w_.]', e + 1)
    if tail and text:find('^%d+$') then
      return s, e + #tail
    elseif line:find('^%.%d', e + 1) then
      init = line:match('^[%w.]*()', e + 1)
      if line:find('^[eE][+-]%d', init - 1) then -- the 23 in 6.02e+23
        init = line:match('^%d+()', init + 1)
      end
    elseif (line:byte(s - 1) == 46 and line:byte(s - 2) ~= 46) or #text > 160 or not parse(text) then
      init = e + 1 -- .5, but not 0..5
    else
      return s, e
    end
  end
end

-- the hex digits of a negative number, stored in 32 or 64 bits
local function from_negative(hex)
  local size = #hex > 8 and 16 or 8
  local out, carry = {}, 1
  for i = 1, size do
    local v = 15 - (tonumber(hex:sub(-i, -i), 16) or 0) + carry
    out[size + 1 - i], carry = ('%x'):format(v % 16), floor(v / 16)
  end
  return table.concat(out)
end

local function without_zeros(digits)
  return (digits:gsub('^0+(.)', '%1'))
end

-- 2, 3, 5, 7 and so on
local function prime(count)
  local n = 1
  while count > 0 do
    n = n + 1
    local even = false
    for i = 2, floor(math.sqrt(n)) do
      even = even or n % i == 0
    end
    count = even and count or count - 1
  end
  return n
end

local color_words = { 'colou?r', 'argb', 'rgba', 'tint', 'background' }

-- a kind for a list of numbers and what they mean. the numbers stay in the base they are written in,
-- because it's slow to turn all of them into another one
---@param list table<string, string>
---@param tables? table[]
---@return whatis.Kind
local function known(name, list, tables)
  local hexes, decimals, negatives = {}, {}, {}
  for _, row in ipairs(tables or {}) do
    local i = 0
    for number in row[3]:gmatch('%x+') do
      i = i + 1
      hexes[without_zeros(number)] = { row = row, index = i }
    end
  end
  for numbers, words in pairs(list) do
    for number in numbers:gmatch('%S+') do
      if number:find('^0x') then
        hexes[without_zeros(number:sub(3))] = { words = words }
      elseif number:find('^%-') then
        negatives[number:sub(2)] = { words = words }
      else
        decimals[without_zeros(number)] = { words = words }
      end
    end
  end

  local function look_up(sign, base, digits)
    local decimal = base == 10 and without_zeros(digits) or util.to_decimal(digits, base)
    local hex = base == 16 and without_zeros(digits:lower()) or util.to_hex(decimal)
    if sign ~= '-' then
      -- 5368709120 is 5 gib and not the address 0x140000000
      local round = base == 10 and hex:find('[048c]00$')
      return decimals[decimal] or (not round and hexes[hex] or nil), decimal
    elseif negatives[decimal] then
      return negatives[decimal], decimal
    end
    -- java and windows show 32 and 64-bit values with the highest bit set as negative numbers
    local bits = #hex <= 16 and from_negative(hex) or ''
    return bits:find('^[89a-f]') and hexes[bits] or nil, decimal, '0x' .. bits
  end

  return {
    name = name,
    find = function(line, init)
      local s, e = find_literal(line, init, true)
      if s and s > init and line:find('^%-', s - 1) and (s == 2 or line:find('^[^%w_)%]]', s - 2)) then
        s = s - 1
      end
      return s, e
    end,
    explain = function(text, ctx)
      local sign, number = text:match('^(%-?)(.*)$')
      local base, digits = parse((number:gsub('%.0+%a?$', '')))
      local found, decimal, unsigned = look_up(sign, base, digits)
      if not found then
        return
      end
      local words, row = found.words, found.row
      if row then
        words = row[1]:format(found.index, row[2] == 'primes' and prime(found.index) or found.index)
      end
      local rows = { { 'means', words } }
      if unsigned then
        rows[2] = { 'unsigned', unsigned }
      elseif base ~= 10 then
        rows[2] = { 'decimal', sign .. util.commas(decimal) }
      elseif #decimal <= 15 and sign == '' then
        rows[2] = { 'hex', ('0x%x'):format(tonumber(decimal)) }
      end
      return {
        title = 'well-known number',
        short = not (row and found.index > 1) and words or nil, -- one note is enough for a whole table
        rows = rows,
        -- small numbers have plenty of other uses, and 0x80808080 can be gray
        rank = (#decimal <= 5 or (#digits == 8 and util.mentions(ctx, color_words) and not ctx.asked)) and 2 or 0,
      }
    end,
  }
end

local nothing = ' of nothing, so whatever got hashed was empty'
local hashes = {
  ['d41d8cd98f00b204e9800998ecf8427e'] = 'md5' .. nothing,
  ['da39a3ee5e6b4b0d3255bfef95601890afd80709'] = 'sha-1' .. nothing,
  ['e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855'] = 'sha-256' .. nothing,
  ['cf83e1357eefb8bdf1542850d66d8007d620e4050b5715dc83f4a921d36ce9ce47d0d13c5d85f2b0ff8318d2877eec2f63b931bd47417a81a538327af927da3e'] = 'sha-512'
    .. nothing,
  ['e69de29bb2d1d6434b8b29ae775ad8c2e48c5391'] = 'an empty file in git',
  ['4b825dc642cb6eb9a060e54bf8d69288fbee4904'] = 'an empty folder in git, handy to compare a commit with nothing',
}
local sizes = {
  [32] = 'md5, or a uuid without the dashes',
  [40] = 'sha-1, like a git commit',
  [56] = 'sha-224',
  [64] = 'sha-256',
  [96] = 'sha-384',
  [128] = 'sha-512',
}

local hash = {
  name = 'hash',
  find = util.patterns('%f[%w]%x+%f[%W]'),
  explain = function(text, ctx)
    if #text < 7 then
      return
    end
    local lower = text:lower()
    if lower:find('^0+$') and (#text == 40 or ctx.line:find('^index ')) then
      local words = 'no commit or file, git uses it for something that was just made or deleted'
      return { title = 'hash', short = words, rows = { { 'means', words } }, rank = 0 }
    end
    for full, words in pairs(hashes) do -- git and docker often show only the start
      if lower:find('%a') and vim.startswith(full, lower) then
        return { title = 'hash', short = words, rows = { { 'means', words } }, rank = 0 }
      end
    end
    local size = sizes[#text]
    if size and text:find('%a') and text:find('%d') then
      return { title = 'hash', short = size, rows = { { 'size of', size } }, rank = 2 }
    end
  end,
}

local function binary(n)
  local bits = ''
  repeat
    bits, n = ('%d'):format(n % 2) .. bits, floor(n / 2)
  until n == 0
  return vim.trim(((('0'):rep(-#bits % 4) .. bits):gsub('....', '%0 ')))
end

local function bytes(n)
  local units, i = { 'KiB', 'MiB', 'GiB', 'TiB', 'PiB', 'EiB' }, 0
  while n >= 1024 and i < #units do
    n, i = n / 1024, i + 1
  end
  return (n == floor(n) and '%.0f %s' or '%.2f %s'):format(n, units[i])
end

-- 0x58465342 is "XFSB". lots of magic numbers are just letters
local function as_text(digits)
  if #digits % 2 == 1 or #digits < 4 then
    return
  end
  local text = digits:gsub('..', function(h)
    return string.char(tonumber(h, 16))
  end)
  return text:find('^[ -~]+$') and text:find('%w%w') and text or nil
end

-- 0x3dcccccd is 0.1. only for floats that come out short, since any number is some float
local function as_float(digits)
  local wide = #digits == 16
  if not wide and #digits ~= 8 then
    return
  end
  local high = tonumber(digits:sub(1, 8), 16)
  local sign = high >= 2 ^ 31 and -1 or 1
  local steps = wide and 2 ^ 20 or 2 ^ 23
  local exponent = floor(high % 2 ^ 31 / steps)
  if exponent == 0 or exponent == (wide and 2047 or 255) then
    return
  end
  local fraction = (high % steps + (wide and tonumber(digits:sub(9), 16) / 2 ^ 32 or 0)) / steps
  local value = sign * (1 + fraction) * 2 ^ (exponent - (wide and 1023 or 127))
  local text = (wide and '%.15g' or '%.7g'):format(value)
  return #text <= 8 and (text:find('[.e]') and text or text .. '.0') or nil
end

-- what javascript, and with it a lot of json, makes of a number that's too big for it
local function in_javascript(value)
  for digits = 15, 17 do
    local text = ('%%.%de'):format(digits - 1):format(value)
    if tonumber(text) == value then
      local head, power = text:gsub('%.', ''):match('^(%d+)e%+(%d+)$')
      return head .. ('0'):rep(power + 1 - digits)
    end
  end
end

local time_words = {
  'timeout', 'ttl', 'expir', 'interval', 'delay', '%f[%a]age%f[%A]', 'duration', 'wait', 'poll', 'retry', 'refresh', 'second',
  'secs?%f[%W]', 'lifetime', 'period', 'sleep', 'validity',
}
local ms_words = { 'settimeout', 'setinterval', 'milli', '_ms%f[%W]', '%f[%w]ms%f[%W]', 'debounce', 'throttle' }
local size_words = { 'size', 'byte', 'limit', 'mem', 'buffer', 'length', 'capacity', 'quota', 'heap', 'storage' }

-- 60 * 60 * 24 and 1 << 20
local function calculate(text)
  local value = 1.0 -- lua 5.4 would count in 64-bit integers without the point
  for op, n in ('*' .. text:gsub('[_%s]', ''):gsub('<<', '<')):gmatch('([*<])(%d+)') do
    value = op == '*' and value * tonumber(n) or value * 2 ^ tonumber(n)
  end
  return value
end

local number = {
  name = 'number',
  rank = 3,
  find = function(line, init)
    local s, e = find_literal(line, init)
    if not s or line:find('^0%a', s) then
      return s, e
    end
    while true do -- take all of 60 * 60 * 24 and 1 << 20
      local _, more = line:find('^%s*%*%s*%d[%d_]*%f[%W]', e + 1)
      if not more then
        _, more = line:find('^%s*<<%s*%d+%f[%W]', e + 1)
      end
      if not more or line:find('^%.%d', more + 1) then
        return s, e
      end
      e = more
    end
  end,
  explain = function(text, ctx)
    local rows, base, digits, value = {}, 10, '', 1
    if text:find('[*<]') then
      value = calculate(text)
      digits = ('%.0f'):format(value)
      rows[1] = { 'equals', util.commas(digits) }
    else
      base, digits = parse(text)
      local decimal = util.to_decimal(digits, base)
      if base ~= 10 then
        rows[1] = { 'decimal', util.commas(decimal) }
      end
      value = tonumber(decimal) or 0
    end
    if base == 16 then
      local letters = as_text(digits)
      if letters then
        rows[#rows + 1] = { 'as text', ('"%s", or "%s" in the other byte order'):format(letters, letters:reverse()) }
      end
      rows[#rows + 1] = as_float(digits) and { 'as a float', as_float(digits) }
      local char = #digits == 2 and value < 128 and (characters[value] or (value > 32 and string.char(value)))
      rows[#rows + 1] = char and { 'character', char } or nil
    end
    if value >= 2 ^ 53 then -- lua can't do exact math with these
      if base == 10 then
        rows[#rows + 1] = { 'hex', '0x' .. util.to_hex(digits) }
      end
      local other = value < 1e21 and in_javascript(value)
      if other and other ~= util.to_decimal(digits, base) then
        rows[#rows + 1] = { 'javascript', 'turns it into ' .. other }
      end
      return { title = 'number', short = rows[1][2], rows = rows }
    end
    if base ~= 16 then
      rows[#rows + 1] = { 'hex', ('0x%x'):format(value) }
    end
    if base ~= 2 and value < 2 ^ 32 then
      rows[#rows + 1] = { 'binary', binary(value) }
    end
    if base == 16 and value >= 2 ^ 31 and value < 2 ^ 32 then
      rows[#rows + 1] = { 'signed', ('%.0f as a 32-bit integer'):format(value - 2 ^ 32) }
    end
    if base == 10 then
      local ms = not ctx.asked and util.mentions(ctx, ms_words)
      local a_time = ms or util.mentions(ctx, time_words) or (value % 60 == 0 and value % 1024 ~= 0)
      local a_size = util.mentions(ctx, size_words) or value % 1024 == 0
      if value >= 1024 and (a_size or not a_time) then
        rows[#rows + 1] = { 'as bytes', bytes(value) }
      end
      if value >= 60 and value < 1e9 and a_time and not ms then
        rows[#rows + 1] = { 'as seconds', time.exact(value) }
      end
      if value >= 1000 and value < 1e12 and (ms or (a_time and value % 1000 == 0)) then
        rows[#rows + 1] = { 'as ms', value < 60000 and ('%g seconds'):format(value / 1000) or time.exact(value / 1000) }
      end
    end
    return { title = 'number', short = rows[1][2], rows = rows }
  end,
}

local powers = {
  [3] = 'a thousand', [6] = 'a million', [9] = 'a billion', [12] = 'a trillion', [15] = 'a quadrillion', [18] = 'a quintillion',
  [-3] = 'a thousandth, milli', [-6] = 'a millionth, micro', [-9] = 'a billionth, nano', [-12] = 'a trillionth, pico', [-15] = 'femto',
}

-- 1e-9 and 25e6
local with_power = {
  name = 'number',
  rank = 3,
  find = util.patterns('%f[%w_.]%d%d?%d?%d?[eE][+-]?%d%d?%f[^%w_.]'),
  explain = function(text)
    local digits, behind = text:match('^(%d+)[eE]%+?(-?%d+)$')
    local power, rows = tonumber(behind) --[[@as integer]], {}
    if power >= 0 and power <= 21 then
      rows[1] = { 'is', util.commas(digits .. ('0'):rep(power)) }
    elseif power < 0 and power >= -21 then
      local all = ('0'):rep(1 - power - #digits) .. digits
      rows[1] = { 'is', all:sub(1, #all + power) .. '.' .. all:sub(#all + power + 1) }
    else
      rows[1] = { 'is', ('%s with %d zeros %s'):format(digits, math.abs(power), power > 0 and 'after it' or 'in front, counting the one before the point') }
    end
    rows[2] = digits == '1' and powers[power] and { 'called', powers[power] } or nil
    return { title = 'number', short = rows[1][2], rows = rows }
  end,
}

-- 10 * 1024 * 1024, 10 << 20, and 10485760 next to a word like size
local size_in_bytes = {
  name = 'size',
  find = number.find,
  explain = function(text, ctx, s, e)
    local value
    if text:find('%*') then
      local whole = not ctx.line:find('^%s*[*/]', e + 1) and not ctx.line:find('^[%w_)][ */]*%*%s?%d', s - 4)
      local fits = text:find('1024%s*%*%s*1024') or text:find('%*%s*1024$') -- but not 1024 * 768
      value = whole and fits and calculate(text)
    elseif text:find('<<') then
      value = (text:find('<<%s*[234]0$') and not text:find('^1%D') or util.mentions(ctx, size_words)) and calculate(text)
    elseif text:find('^%d[%d_]+$') and util.mentions(ctx, size_words) then
      value = tonumber((text:gsub('_', '')))
      value = value >= 2 ^ 20 and value % 2 ^ 20 == 0 and value
    end
    if value and value >= 1024 and value < 2 ^ 53 and not ctx.asked then
      return { title = 'size', short = bytes(value), rows = { { 'is', bytes(value) }, { 'in bytes', util.commas(value) } } }
    end
  end,
}

local size = {
  name = 'size',
  rank = 2,
  find = util.patterns('%f[%w.]%d+ ?[kKmMgGtTpP]i?[bB]?%f[%W]', '%f[%w.]%d+%.%d* ?[kKmMgGtTpP]i?[bB]?%f[%W]'),
  explain = function(text)
    local n, unit = text:match('^([%d.]+) ?(%a+)$')
    local power = ('kmgtp'):find(unit:sub(1, 1):lower(), 1, true)
    n = tonumber(n)
    if unit:find('^%ui') or unit:find('^.ib$') then -- 128Mi in kubernetes, but not 2pi
      local words = util.commas(n * 1024 ^ power) .. ' bytes'
      return { title = 'size', short = words, rows = { { 'is', words } } }
    elseif unit:find('^.B$') or unit:find('^%lb$') then -- Mb is a megabit
      local small, big = n * 1000 ^ power, n * 1024 ^ power
      local words = util.commas(small) .. ' bytes'
      return {
        title = 'size',
        short = words,
        rows = {
          { 'is', words .. (small >= 1024 and ', the same as ' .. bytes(small) or '') },
          big > 0 and { 'or', util.commas(big) .. ' bytes, for programs that count in 1024s' } or nil,
        },
      }
    end
  end,
}

-- what a decimal turns into when a computer stores it
local function exact(text)
  local value = text:find('^%-?%d*%.%d+$') and #text < 25 and tonumber(text)
  if not value then
    return
  end
  local digits = ('%.80f'):format(value):gsub('0+$', '')
  local short = text:gsub('0+$', ''):gsub('^(%-?)%.', '%10.')
  if digits == short or digits:sub(-1) == '.' then
    return
  end
  return { title = 'number', short = digits, rows = { { 'in 64 bits', 'really ' .. digits } }, rank = 3 }
end

-- how a negative number gets stored
local function negative(text)
  local n = tonumber(text:match('^%-(%d+)$'))
  if not n or n < 1 or n > 2 ^ 31 then
    return
  end
  local low = ('%08x'):format(2 ^ 32 - n)
  return { title = 'number', short = '0x' .. low, rows = { { 'in 32 bits', '0x' .. low }, { 'in 64 bits', '0xffffffff' .. low } }, rank = 3 }
end

local stored = {
  name = 'number',
  find = function(line, init, ctx)
    if ctx.asked and init == 1 then
      return 1, #line
    end
  end,
  explain = function(text)
    return negative(text) or exact(text)
  end,
}

---@type whatis.Kind[]
return {
  known('constant', require('whatis.constants'), require('whatis.tables')),
  known('limit', require('whatis.limits')),
  hash,
  size_in_bytes,
  size,
  number,
  with_power,
  stored,
}
