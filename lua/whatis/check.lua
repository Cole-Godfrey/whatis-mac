-- finds comments that say something else than the value in front of them, like 60 * 60 * 24 * 7 // 1 day.
-- it stays quiet unless the value is a time, a size or a schedule without a doubt.
-- it also finds date formats with a wrong letter, like YYYY-MM-dd in java, and schedules that run on more days than
-- they should, like 0 9 1-7 * 1
local cron = require('whatis.cron')
local time = require('whatis.time')

local M = {}

---@class whatis.Lie
---@field s integer where the wrong words start
---@field e integer
---@field value string the code it's about
---@field is string what that means, or what it should be in a date format or a schedule
---@field says string what the comment says
---@field text? string what's wrong with a date format or a schedule
---@field days? boolean it's a schedule that runs on too many days

local function set(words)
  local out = {}
  for word in words:gmatch('%S+') do
    out[word] = true
  end
  return out
end

-- what a unit is in seconds, or which power of 1000 or 1024 bytes
local times, sizes = {}, {}
for words, seconds in pairs({
  ['ns nanos nanosecond nanoseconds nanosec nanosecs'] = 1e-9,
  ['us µs μs usec usecs micros microsecond microseconds microsec microsecs'] = 1e-6,
  ['ms msec msecs millis millisecond milliseconds millisec millisecs'] = 1e-3,
  ['s sec secs second seconds'] = 1,
  ['m min mins minute minutes'] = 60,
  ['h hr hrs hour hours'] = 3600,
  ['d day days'] = 86400,
  ['w wk wks week weeks'] = 604800,
  ['month months'] = 30.44 * 86400,
  ['yr yrs year years'] = 365.25 * 86400,
}) do
  for word in pairs(set(words)) do
    times[word] = seconds
  end
end
for power, words in pairs({
  [0] = 'byte bytes', 'k kb ki kib kilobyte kilobytes', 'm mb mi mib meg megs megabyte megabytes',
  'g gb gi gib gig gigs gigabyte gigabytes', 't tb ti tib terabyte terabytes',
}) do
  for word in pairs(set(words)) do
    sizes[word] = power
  end
end

-- the comment ------------------------------------------------------------------------------------

-- where 5m or 10MB can be written without quotes. in java 5d is a number
---@class whatis.Signs
---@field units? boolean
---@field blocks? boolean time gets counted in blocks there

---@type whatis.Signs, whatis.Signs
local slashes, hashes = { '//', '/*' }, { '#', units = true }
local signs = {} ---@type table<string, whatis.Signs>
for words, list in pairs({
  ['c h cc cpp cxx hpp hh cs csharp java js mjs cjs jsx javascript javascriptreact ts mts cts tsx typescript typescriptreact go rs rust '
    .. 'swift kt kts kotlin scala sbt dart groovy gradle zig proto m mm objc objcpp glsl hlsl wgsl jsonc json5'] = slashes,
  ['css scss less'] = { '//', '/*', units = true },
  ['sol solidity'] = { '//', '/*', blocks = true },
  ['py python rb ruby sh bash zsh fish yaml yml toml conf cfg properties env dockerfile makefile make mk cmake pl pm perl r jl julia '
    .. 'ex exs elixir nix tcl nim cr crystal awk crontab cron'] = hashes,
  ['tf tfvars hcl terraform php'] = { '#', '//', '/*', units = true },
  ['sql'] = { '--', '/*' },
  ['lua hs haskell elm'] = { '--' },
  ['ini'] = { ';', '#', units = true },
  ['vue svelte html'] = { '<!--', '//', '/*' },
  ['xml'] = { '<!--' },
  ['tpl latte twig erb phtml jinja jinja2 j2'] = { '<!--', '{*', '{#' },
}) do
  for word in pairs(set(words)) do
    signs[word] = list
  end
end

-- how comments start in a file
---@param path string
---@param ft? string
---@return whatis.Signs?
function M.signs(path, ft)
  local name = path:match('[^/\\]*$'):lower()
  return signs[ft or ''] or signs[name:match('%.(%w+)$') or ''] or signs[name:match('^%a+') or '']
    or path:find('[/\\]cron%.d[/\\]') and hashes or nil
end

local programs = { node = 'js', deno = 'js', bun = 'js', dash = 'sh', ksh = 'sh', ash = 'sh', gawk = 'awk', luajit = 'lua', rscript = 'r', tclsh = 'tcl' }

---@param path string
local function has_ending(path)
  return path:find('[^/\\]%.%w+$') ~= nil
end

-- what a file without an ending is, by its first line
---@param first string
---@return string?
local function by_first_line(first)
  if not first:find('^#!') then
    return first:find('^#') and 'conf' or (first:find('^%s*[{[]') or first:find('^/[/*]')) and 'jsonc' or nil
  end
  for word in first:sub(3):lower():gmatch('%S+') do
    local name = word:match('(%a+)[%d.]*$')
    if name and name ~= 'env' and not word:find('^%-') then
      return programs[name] or name
    end
  end
end

-- whether a file is worth opening
---@param path string
function M.can_check(path)
  return M.signs(path) ~= nil or not has_ending(path)
end

-- where a string ends. an apostrophe without a second one isn't a string
local function close_string(line, at)
  local quote, close = line:sub(at, at), at
  repeat
    close = line:find(quote, close + 1, true)
  until not close or #line:sub(1, close - 1):match('\\*$') % 2 == 0
  return close
end

-- where the comment of a line starts, and its text
local function find_comment(line, list)
  local at = 1
  while true do
    local s = line:find('["\'`#/;%-<]', at)
    if not s then
      return
    end
    local char = line:sub(s, s)
    if char:find('["\'`]') then
      at = (close_string(line, s) or s) + 1
    else
      for _, sign in ipairs(list) do
        local free = s == 1 or line:find(char == '/' and '^[^:\\]' or '^[%s,;)%]}]', s - 1)
        if free and line:sub(s, s + #sign - 1) == sign then
          return s, line:match('^[/*#!<;-]*%s*()', s)
        end
      end
      at = s + 1
    end
  end
end

local counts = {
  a = 1, an = 1, one = 1, two = 2, three = 3, four = 4, five = 5, six = 6, seven = 7, eight = 8, nine = 9, ten = 10, twelve = 12,
  fifteen = 15, twenty = 20, thirty = 30, sixty = 60, half = 0.5,
}

---@class whatis.Amount
---@field s integer
---@field e integer
---@field n number
---@field unit number seconds, or a power of 1000 or 1024
---@field size boolean
---@field binary? boolean mib and not mb
---@field short? boolean only 64K, without a b

-- an amount like 10 minutes, 1.5h or 64KB that starts right there
---@return whatis.Amount?
local function read_amount(text, at)
  local number, gap, unit, e = text:match('^(%d[%d,_]*%.?%d*)([%s-]*)([%a\194\181\206\188]+)()', at)
  local n = number and tonumber((number:gsub('[,_]', '')))
  if not number then
    local word
    word, unit, e = text:match('^(%a+)[%s-]+(%a+)()', at)
    n, gap = word and counts[word:lower()], ' '
    if n == 0.5 and unit:find('^an?$') then
      unit, e = text:match('^%s+(%a+)()', e)
    elseif n == 0.5 and unit:lower() == 'day' then
      return -- that's also a kind of leave
    end
  end
  if not n or not unit or text:find('^[%w/^*_(]', e) or text:find('^%-%a', e) then -- 4 KiB-aligned
    return
  end
  local lower = unit:lower()
  local short = #unit == 1
  local size = sizes[lower] ~= nil and (not short or unit:find('[KMGT]') ~= nil)
  if short and (unit:find('[DHSW]') or gap ~= '' and not unit:find('[sh]')) or lower:find('^[kmgt]i$') then
    return -- 5 m could be meters
  elseif size or times[lower] then
    return {
      s = at, e = e - 1, n = n, unit = size and sizes[lower] or times[lower], size = size, binary = lower:find('^.ib') ~= nil, short = size and short,
    }
  end
end

local rough = set('approx approximately about around roughly almost nearly circa ca')
-- words that can come before an amount and right after it, when the whole comment is about it
local before = set([[
  in is are to approx approximately about around roughly almost nearly circa ca every for equals ie or max maximum up set timeout
  wait cache cached ttl expires expire after lasts runs run i e
]])
local behind = set([[
  ago from timeout ttl cache max maximum limit expiry expiration expires each per window interval delay buffer or
  cooldown lifetime when if for so to as since because while and
]])
-- with one of these the number counts something else, or the comment is about more than this value
local other_words = set([[
  frame frames sample samples rate hz tick ticks block blocks count counts counter cnt retries attempts attempt polls tries iterations steps
  step offset offsets ofs index idx id version port slot slots epoch epochs budget buckets intervals factor ratio percent multiplier level
  priority score rows items chunks width height px pos log lg exp shift order pow power ceil ceiling floor round random rand fps beats cycles
  repeat advance advances passes travel elapsed since num per digits places precision cpu total greater less than past enough least
  minimum windows addr address ptr uintptr intptr reinterpret
]])

---@class whatis.Said
---@field s integer
---@field e integer
---@field size boolean
---@field amounts whatis.Amount[] the one it starts with, and the others in it
---@field rough boolean
---@field alone boolean there's nothing else in the comment
---@field most boolean it only says how much it can be
---@field about? string what the comment calls it, like timeout

-- what a comment says, when it starts with an amount
---@return whatis.Said?
local function read_comment(line, at)
  local text = line:gsub('%s*%*/.*$', ''):gsub('%s*%-%->.*$', '')
  local is_rough, first, most, about = false, nil, false, nil
  while not first do
    at = text:match('^[%s=(:]*()', at)
    if text:find('^[~≈]', at) then
      is_rough, at = true, text:match('^[~\226\137\136]+()', at)
    else
      first = read_amount(text, at)
      local word, after = text:match('^(%a+)[%s.,:]+()', at)
      if not first and (not word or not before[word:lower()]) then
        return
      elseif not first then
        word = word:lower()
        is_rough, at = is_rough or rough[word] ~= nil, after
        most = most or word:find('^max') ~= nil or word == 'up'
        about = word == 'timeout' and word or about
      end
    end
  end

  -- 1 hour 30 minutes is one amount too
  local amounts, last, n = { first }, first, first.n
  while not first.size do
    local comma, from = text:match('^%s*(,?)[%s&+]*()', last.e + 1)
    local more = read_amount(text, text:match('^and%s+()', from) or from)
    if not more or more.size or more.unit >= last.unit then
      break
    end
    n, last = n + more.n * more.unit / first.unit, more
    amounts[#amounts + 1] = comma == ',' and more or nil
  end
  if last ~= first then
    table.insert(amounts, 1, { s = first.s, e = last.e, n = n, unit = first.unit, size = false })
    amounts[2] = #amounts > 2 and first or nil
  end
  local e = last.e
  local rest = text:sub(e + 1):lower():gsub('in the past', 'ago')
  local word, unit = rest:match('^%s*(%a+)%s*(%a*)') -- 5 minutes in ms, but not 5 minutes in the app
  if word and not behind[word] and not (word == 'in' and (times[unit] or sizes[unit] or unit == 'total')) or word == 'to' and unit == 'the'
    or rest:find('^%s*[/x*×±@%%=+]') or rest:find('^%s*[-–→.]+%s*[>%d.]') then
    return
  end
  for w in rest:gmatch('%a+') do
    if other_words[w] and w ~= 'per' then
      return
    end
  end
  for s in text:gmatch('()%f[%w.]%d') do
    amounts[#amounts + 1] = s > e and read_amount(text, s) or nil
  end
  return {
    s = first.s, e = e, size = first.size, amounts = amounts, rough = is_rough, alone = not text:find('%w', e + 1), most = most, about = about,
  }
end

-- the code ---------------------------------------------------------------------------------------

---@class whatis.Value
---@field n number
---@field s integer
---@field e integer
---@field seconds? boolean the code says that it's a time, so n is in seconds
---@field bytes? boolean the same for a size
---@field terms number[] what a sum is made of, and the sum
---@field factors table<number, boolean>
---@field simple boolean only one number
---@field divided? boolean
---@field hex? boolean
---@field name? string what stands in front of it
---@field argument? boolean the name is the one of an argument, like in timedelta(days=1)
---@field moment? boolean added to something unknown, like now
---@field bound? boolean something gets compared with it

-- time.Minute, Duration::from_secs, TimeUnit.MINUTES.toMillis and MINUTES
---@return number? seconds
---@return boolean? takes a number in brackets
local function named_unit(name, call)
  local last = name:match('[%w_]+$')
  local lower = name:lower()
  local unit = lower:match('^time%.(%a+)$')
  if unit and not call then
    return times[unit], false
  elseif not call then
    -- NANOSEC is how many of them are in a second
    return times[#last > 2 and last:find('^%u+$') and not last:find('[OI]SEC$') and last:lower() or ''], false
  end
  unit = lower:match('timeunit%.(%a+)%.to%a+$') or lower:match('from_(%a+)$') or lower:match('%f[%w]from(%a+)$') or lower:match('%f[%w]of(%a+)$')
    or last:find('%l') and lower:match('%f[%w](%a%a%a%a%a+s)$')
  return times[unit or ''], true
end

local read_sum
local with_units = false -- whether 5m can be read as a unit right now

-- a number, something in brackets or a unit
---@return whatis.Value?
---@return integer? next
local function read_atom(code, at)
  at = code:match('^%s*()', at)
  if code:find('^%(', at) then
    local value, e = read_sum(code, at + 1)
    e = value and code:match('^%s*%)()', e)
    return e and value, e
  end
  local name, e = code:match('^([%a_][%w_]*)()', at)
  while name do
    local more, after = code:match('^(%.[%a_][%w_]*)()', e)
    if not more then
      more, after = code:match('^(::[%a_][%w_]*)()', e)
    end
    if not more then
      break
    end
    name, e = name .. more, after
  end
  if name then
    local unit, takes = named_unit(name, code:find('^[({]', e) ~= nil)
    if not unit then
      return
    elseif not takes then
      return { n = unit, s = at, e = e - 1, seconds = true, terms = { unit }, factors = {}, simple = false }, e
    end
    local value, after = read_sum(code, e + 1)
    after = value and code:match('^%s*[)}]()', after)
    if not after or value.seconds or value.bytes then
      return
    end
    after = code:match('^%.[%a_]+%(%)()', after) or after
    value.n, value.seconds, value.simple, value.s, value.e = value.n * unit, true, false, at, after - 1
    for i, term in ipairs(value.terms) do
      value.terms[i] = term * unit
    end
    return value, after
  end

  local text
  text, e = code:match('^(0[xX]%x+)()', at)
  if not text then
    text, e = code:match("^(%d[%d_]*)()", at)
    while text and code:find("^'%d%d%d", e) do
      text, e = text .. code:sub(e + 1, e + 3), e + 4
    end
    if not text then
      return
    end
    local fraction = code:match('^%.%d+', e) or ''
    local power = code:match('^[eE][+-]?%d+', e + #fraction) or ''
    text, e = text:gsub('_', '') .. fraction .. power, e + #fraction + #power
  end
  local n = tonumber(text)
  local suffix = code:match('^[%a_][%w_]*', e) or ''
  local value = { n = n, s = at, terms = { n }, factors = { [n or 0] = true }, simple = true, hex = text:find('x') ~= nil }
  if not n or code:find('^%.?%d', e + #suffix) or code:find('^%%', e) or code:find('^:%d%d', e) or code:find('^%-%d%d%-%d', e) then
    return -- 1.2.3, 50%, 12:30 and 2026-12-23
  elseif suffix == '' and code:find('^ %a%a+', e) then -- 5 minutes, and 64 KB in c
    local word, after = code:match('^ (%a+)()', e)
    if (sizes[word:lower()] or times[word]) and not code:find('^%s*[(=:]', after) then
      suffix = ' ' .. word
    end
  end
  if suffix ~= '' and not suffix:find('^[uUlLnNfFdD]+$') and not suffix:find('^_?[uif]%d+$') and not suffix:find('^_?[ui]size$') or with_units and suffix == 'd' then
    local lower = suffix:lower():gsub('^ ', '')
    if not with_units and suffix:sub(1, 1) ~= ' ' then
      return
    elseif times[lower] and (#suffix > 1 or suffix:find('[smhdw]')) then
      value.n, value.seconds = n * times[lower], true
    elseif sizes[lower] then
      value.n, value.bytes = n * (suffix:find('i') and 1024 or 1000) ^ sizes[lower], true
    else
      return -- 100px
    end
    value.terms = { value.n }
  end
  e = e + #suffix
  local unit, after = code:match('^%.(%a%a%a%a%a+)()', e) -- 5.minutes
  if unit and times[unit] and suffix == '' then
    value.n, value.seconds, value.terms, value.simple = n * times[unit], true, { n * times[unit] }, false
    e = code:match('^%(%)()', after) or after
  end
  value.e = e - 1
  return value, e
end

local operators = {
  ['+'] = function(a, b) return a + b end,
  ['-'] = function(a, b) return a - b end,
  ['*'] = function(a, b) return a * b end,
  ['/'] = function(a, b) return a / b end,
  ['**'] = function(a, b) return a ^ b end,
  ['<<'] = function(a, b) return a * 2 ^ b end,
}

local function reader(next_reader, find_operator)
  return function(code, at)
    local value, e = next_reader(code, at)
    while value do
      local operator, after = find_operator(code, e)
      local other, e2
      if operator then
        other, e2 = next_reader(code, after)
      end
      if not other then
        break
      end
      local n = operators[operator](value.n, other.n)
      local terms = { n }
      if operator == '+' or operator == '-' then
        vim.list_extend(terms, #value.terms > 1 and vim.list_slice(value.terms, 2) or value.terms)
        vim.list_extend(terms, other.terms)
      elseif operator == '/' then
        terms[2] = value.n -- 1000 / 4 // 1 second, in steps of 4 ms
      end
      local factors = operator == '*' and vim.tbl_extend('force', value.factors, other.factors) or operator == '<<' and { [2 ^ other.n] = true }
        or operator == '**' and { [n] = true } or value.factors
      value = {
        n = n, s = value.s, e = other.e, terms = terms, factors = factors, simple = false, divided = operator == '/' or value.divided,
        seconds = value.seconds or other.seconds, bytes = value.bytes or other.bytes,
      }
      if operator == '/' and (other.seconds or other.bytes) then
        value.seconds, value.bytes = nil, nil -- how often one fits into the other
      end
      e = e2
    end
    return value, e
  end
end

local read_power = reader(read_atom, function(code, at)
  local after = code:match('^%s*%*%*()', at)
  return after and '**', after
end)
local read_product = reader(read_power, function(code, at)
  local operator, after = code:match('^%s*([*/])/?()', at)
  return operator, after
end)
local read_plain_sum = reader(read_product, function(code, at)
  local operator, after = code:match('^%s*([+-])()%s*[%d(]', at)
  -- 10-20 is a range
  return (operator ~= '-' or code:find('^%s+%-%s', at)) and operator, after
end)
read_sum = reader(read_plain_sum, function(code, at)
  local after = code:match('^%s*<<()', at)
  return after and '<<', after
end)

-- words in names, like single, click, thresh and us in single_click_thresh_us
local function words_in(name)
  return name:gsub('(%l)(%u)', '%1 %2'):gsub('(%u)(%u%l)', '%1 %2'):lower():gmatch('%a+')
end

local types = set([[
  number int integer long float double string str char byte bool boolean auto const constexpr static final let var val mut pub public private
  protected readonly export default return unsigned signed duration timedelta usize isize uint ulong
]])

local function has(words, wanted)
  for word in pairs(words) do
    if wanted[word] then
      return true
    end
  end
  return false
end

local changes = set('add plus sub subtract minus') -- start.Add(5 * time.Minute)

---@class whatis.Code
---@field values whatis.Value[]
---@field words table<string, boolean> every word in the names

-- every value in a piece of code, or nothing if one of them gets changed by something unknown
---@return whatis.Code?
local function read_code(code, units)
  local found, words, at, name, argument = {}, {}, 1, nil, false
  while at <= #code do
    local char = code:sub(at, at)
    local quoted = char:find('["\'`]') and close_string(code, at)
    if quoted then
      local inside = code:sub(at + 1, quoted - 1)
      with_units = true
      local value, e = read_sum(inside, 1)
      if value and e == #inside + 1 and not code:find('^%w', at - 1) then
        value.s, value.e = at + 1, quoted - 1
        value.name, value.argument = name, argument
        found[#found + 1] = value
      end
      at = quoted + 1
    elseif char:find('[%w_(.]') then
      local value, e
      if char ~= '.' then
        with_units = units
        value, e = read_sum(code, at)
      end
      local front = code:sub(1, at - 1)
      if value then
        if code:find('^%s*[*/%%^]', e) or code:find('^%s*[&|][^&|]', e) or code:find('^%s*[<>][<>]', e) or front:find('[*/%%^]%s*$')
          or front:find('[^&|][&|]%s*$') or front:find('[<>][<>]%s*$') then
          return
        elseif not front:find('[%w_%])]%[%s*$') then
          value.name, value.argument = name, argument
          value.moment = front:find('[%w_)%]]%s*[+-]%s*$') ~= nil or code:find('^%s*[+-][^+-=]', e) ~= nil or has(words, changes)
          value.bound = front:find('[<>]=?%s*$') ~= nil
          found[#found + 1] = value
        end
        if code:sub(e - 1, e - 1) == ')' then
          name, argument = nil, false -- ms(5000), 64
        end
        at = e
      else
        local word, after = code:match('^([%a_][%w_]*)()', at)
        while word and code:find('^%-[%a_]', after) do -- max-age, but not now-60
          after = code:match('^%-[%w_]+()', after)
          word = code:sub(at, after - 1)
        end
        if word then
          for w in words_in(word) do
            words[w] = true
          end
          if not types[word:lower()] then
            name, argument = word, front:find('[({,]%s*$') ~= nil
          end
        end
        at = after or code:match('^%.?%d[%w_.]*()', at) or at + 1
      end
    else
      if char == ')' then
        name, argument = nil, false
      end
      at = at + 1
    end
  end
  return { values = found, words = words }
end

-- the comparison ---------------------------------------------------------------------------------

-- a month has 28 to 31 days
local lengths = { [times.month] = { 28 / 30.44, 31 / 30.44 }, [times.year] = { 360 / 365.25, 366 / 365.25 } }

-- whether a value is the amount in the comment. 99999 seconds can be called 27 hours, but 90 minutes aren't an hour
local function same(value, amount, is_rough)
  local units = { amount.unit }
  if amount.size and amount.binary then
    units = { 1024 ^ amount.unit }
  elseif amount.size then
    units = { 1024 ^ amount.unit, 1000 ^ amount.unit }
    if amount.unit > 1 then -- 64 * 1024 * 1000 is what some call 64 MB
      vim.list_extend(units, { 1024 * 1000 ^ (amount.unit - 1), 1024 ^ (amount.unit - 1) * 1000 })
    end
  end
  for _, unit in ipairs(units) do
    local ratio, n = value / unit, amount.n
    local length = not amount.size and lengths[unit] or { 1, 1 }
    local off = is_rough and 0.1 or 0.02
    if ratio >= n * length[1] * (1 - off) and ratio <= n * length[2] * (1 + off) then
      return true
    end
    local uneven = math.abs(ratio * 4 - math.floor(ratio * 4 + 0.5)) > 1e-6
    if (is_rough or uneven) and ratio >= math.max(n - 0.5, n * 0.75) and ratio < n + 1 then
      return true
    end
  end
  return false
end

local time_scales = { 1, 1e-3, 60, 3600, 86400, 1e-6, 1e-9, 1e-7, 604800, times.month, times.year }
-- a plain number can also count parts of a second, frames, minecraft's ticks, the steps of bluetooth or samples of a sound
local steps = {
  0.5, 0.2, 0.1, 0.05, 0.02, 0.01, 1 / 60, 1 / 30, 1 / 25, 1 / 24, 1.25e-3, 0.625e-3,
  1 / 8000, 1 / 16000, 1 / 22050, 1 / 24000, 1 / 44100, 1 / 48000,
}
local size_scales = { 1, 1024, 1000, 1024 ^ 2, 1000 ^ 2, 1024 ^ 3, 1000 ^ 3, 1024 ^ 4, 1000 ^ 4, 1 / 8, 512, 4096, 2, 4, 8, 16 }

local time_words = set([[
  timeout ttl expire expires expiry expiration expiring interval delay age duration wait stale refresh retention sleep lifetime
  debounce throttle grace cooldown backoff deadline keepalive idle lease validity latency revalidate time
]])
local size_words = set('size bytes limit max maximum buffer buf mem memory cache capacity quota heap storage upload file body payload disk')

local function plain(n)
  return (('%.2f'):format(n):gsub('%.?0+$', ''))
end

local function time_text(seconds)
  if seconds >= 1 and seconds % 1 < 1e-9 then
    return time.exact(seconds)
  end
  for _, u in ipairs({ { 1, 'seconds' }, { 1e-3, 'ms' }, { 1e-6, 'µs' }, { 1e-9, 'ns' } }) do
    if seconds >= u[1] then
      return plain(seconds / u[1]) .. ' ' .. u[2]
    end
  end
  return seconds .. ' seconds'
end

local function size_text(bytes, amount)
  local base = (amount.binary or bytes % 1024 == 0) and 1024 or 1000
  local power = 0
  while bytes >= base and power < 4 do
    bytes, power = bytes / base, power + 1
  end
  local unit = power == 0 and 'bytes' or ('KMGT'):sub(power, power) .. (amount.binary and 'iB' or 'B')
  return plain(bytes) .. ' ' .. unit
end

-- units that a name can end with, so timeout_ms = 5000 is 5 seconds. minute and day can also be a part of a date
local in_names = set([[
  ns nanos nanoseconds us micros microseconds ms msec msecs millis milliseconds s sec secs seconds mins minutes hrs hours days weeks
  months years kb kib mb mib gb gib
]])

local functions = { usleep = 1e-6, udelay = 1e-6, msleep = 1e-3, mdelay = 1e-3 }

---@param value whatis.Value
---@param size boolean
---@return number? scale what the number has to be multiplied with
local function unit_in_name(value, size)
  local name = value.name or ''
  if functions[name] and not size then
    return functions[name]
  end
  local last, words = nil, 0
  for word in words_in(name) do
    if word == 'to' then
      return -- secondsToMs(5)
    end
    last, words = word, words + 1
  end
  if not last or not in_names[last] or words == 1 and (not value.argument or #last == 1) or name:lower():find('%d_?' .. last .. '$') then
    return -- in WAIT_200MS it's only a label, hours = 60 * 60 is what one of them has, and s can be anything
  end
  return size and sizes[last] and 1024 ^ sizes[last] or not size and times[last] or nil
end

-- 425 and 32768 are hardly times that someone picked
local function is_round(n)
  return n % 60 == 0 or n % (n >= 1000 and 100 or n >= 100 and 50 or 5) == 0
end

-- whether a number without a unit is a time or a size for sure
---@param value whatis.Value
---@param said whatis.Said
---@param code whatis.Code
---@param list whatis.Signs
local function is_certain(value, said, code, list)
  local f, bare = value.factors, next(code.words) == nil and said.alone
  if value.simple and (#code.values > 1 or value.hex and not said.size or list.blocks) then
    return false
  elseif not said.size then
    if value.simple then
      return has(code.words, time_words) and is_round(value.n) and not said.most or bare and value.n % 60 == 0
    elseif value.divided or value.n == 60 * said.amounts[1].n and said.amounts[1].unit == 1 then
      return false -- 5 * 60 // 5 seconds, in frames
    end
    return f[60] or f[1000] or f[3600] or f[60000] or f[86400] or f[3600000]
  elseif said.amounts[1].unit == 0 then
    return #value.terms > 3
  elseif value.simple then
    local round = value.n >= 1000 and not said.amounts[1].short and (value.n % 1000 == 0 or value.n % 1024 == 0)
    return round and (has(code.words, size_words) or bare)
  end
  return f[1024] or f[1000] or f[1000000] or f[2 ^ 20] or f[2 ^ 30] or f[2 ^ 10]
end

-- a number without a unit is in seconds or milliseconds, whatever gets closer to what the comment says
local function guess_seconds(value, amount)
  local function distance(seconds)
    return math.abs(math.log(seconds / (amount.n * amount.unit)))
  end
  local f = value.factors
  if not value.simple then
    return (f[1000] or f[60000] or f[3600000]) and value.n / 1000 or value.n
  end
  return distance(value.n) <= distance(value.n / 1000) and value.n or value.n / 1000
end

-- 35 has nothing to do with 45 minutes, but 30 ms and 30 seconds are easy to mix up
local function is_related(n, value, amount)
  local ratio = n / (amount.n * (amount.size and 1024 ^ amount.unit or amount.unit))
  local far = math.max(ratio, 1 / ratio)
  if amount.size then
    return far < (value.simple and 16 or 1100) or far > 970 and far < 1100
  end
  if #value.terms == 1 and value.terms[1] == value.n and not value.simple and next(value.factors) == nil then
    return far < 100 -- only time.Hour
  end
  return not value.simple or value.n == amount.n or far < 50 or far > 980 and far < 1020
end

local waits = set('sleep usleep msleep mdelay udelay delay')

-- the comment can be about all the times that a loop waits, unless the loop never ends
---@param before string the code before the value
---@param above? string the line above
local function is_in_loop(before, code, above)
  local function is_loop(text)
    local word, after = text:match('^%s*(%a+)[%s(]*()')
    return word == 'for' and text:sub(after, after) ~= ';' or word == 'while' and not text:lower():find('^%f[%w][1t][rue]*%f[%W]', after)
  end
  return is_loop(before) or has(code.words, waits) and above and is_loop(above)
end

-- the comments in a test can count up, like wait(5) // 5 s and then wait(10) // 15 s
---@param front string the code before the value
---@param n number the value in seconds
---@param scale number
---@param amount whatis.Amount
---@param earlier fun(back: integer): string? the lines before this one
local function is_total(front, n, scale, amount, earlier)
  for i = 1, 60 do
    local line = earlier(i)
    local value = line and vim.startswith(line, front) and read_sum(line, #front + 1)
    n = value and n + value.n * scale or n
    if not line or value and same(n, amount, false) then
      return line ~= nil
    end
  end
  return false
end

-- what the comment after a value gets wrong
---@param line string
---@param list whatis.Signs how comments start, from M.signs
---@param earlier? fun(back: integer): string? the lines before this one, the closest one is 1
---@return (whatis.Lie|false)? lie false when the comment is right, nothing if there's nothing to compare
function M.line(line, list, earlier)
  local s, at = find_comment(line, list)
  local said = s and at and read_comment(line, at)
  local code = said and read_code(line:sub(1, s - 1), list.units or false)
  local value = code and code.values[#code.values]
  if not said or not code or not value or value.n < 1 and said.size or value.n <= 0 or has(code.words, other_words) then
    return
  end

  local amount = said.amounts[1]
  local sum, plain_sum, scale = 0, 0, nil
  for _, v in ipairs(code.values) do
    local known = said.size and v.bytes or not said.size and v.seconds
    scale = known and 1 or unit_in_name(v, said.size) or nil
    sum, plain_sum = sum + v.n * (scale or 0), plain_sum + v.n
    for _, term in ipairs(v.terms) do
      for _, a in ipairs(said.amounts) do
        local million = a.unit == 60 and term >= 1e6 and term == a.n * 1e6
        if million or term == a.n and (not scale or said.size or scale == 1e-3 and a.unit == 60) then
          return false
        end
        for _, unit in ipairs(scale and { scale, said.size and 1 or nil } or a.size and size_scales or time_scales) do
          if same(math.abs(term) * unit, a, said.rough) then
            return false
          end
        end
      end
    end
  end
  if same(sum, amount, said.rough) or same(plain_sum, amount, said.rough) or not said.size and same(plain_sum / 1000, amount, said.rough) then
    return false -- timedelta(days=1, hours=12), or a list and its total
  elseif value.moment and not (code.words.now and (line:find('^%s*ago', said.e + 1) or line:find('^%s*from now', said.e + 1))) then
    return
  elseif not scale and (value.seconds or value.bytes or not is_certain(value, said, code, list)) then
    return
  elseif #said.amounts > 1 or said.about and not code.words[said.about] or value.bound and line:find('^every', at) then
    return
  elseif not scale and value.simple and not said.size then
    if amount.unit < 1e-3 then
      return
    end
    local off = said.rough and 0.1 or 0.02
    for _, step in ipairs(steps) do
      local ratio = value.n * step / (amount.n * amount.unit)
      if ratio > 1 - off and ratio < 1 + off and (step < 0.2 or value.n < 100 and not code.words.sleep) then
        return
      end
    end
  end
  local n = scale and value.n * scale or said.size and value.n or guess_seconds(value, amount)
  if not said.size and value.simple and amount.n % 1 > 0 and math.abs(n / amount.unit - amount.n) < 1 then
    return -- usleep(4) // 3.3 us
  end
  if not is_related(n, value, amount) or said.most and n < amount.n * (said.size and 1024 ^ amount.unit or amount.unit)
    or not said.size and n < amount.n * amount.unit and (is_in_loop(line:sub(1, value.s - 1), code, earlier and earlier(1))
      or earlier and is_total(line:sub(1, value.s - 1), n, n / value.n, amount, earlier)) then
    return
  end
  return {
    s = said.s, e = said.e, value = line:sub(value.s, value.e), says = line:sub(said.s, said.e),
    is = said.size and size_text(n, amount) or time_text(n),
  }
end

-- schedules --------------------------------------------------------------------------------------

local minutes = { minute = 1, min = 1, hour = 60, day = 1440, night = 1440, morning = 1440, evening = 1440, week = 10080, month = 40320 }
local often = {
  'every%s+(%d+)[%s-]*(%a+)', 'every%s+(%a+)%s+(%a+)', 'every%s+(%a+)', 'once an?%s+(%a+)', 'once per%s+(%a+)', 'each%s+(%a+)',
}
local names = { hourly = 60, daily = 1440, nightly = 1440, weekly = 10080, monthly = 40320 }
local before_names = set('run runs running executes triggered triggers scheduled to once is')
-- with one of these the comment says more than how often something runs
local unclear = set('twice not but never more less resets restarts')
-- the only words that can come before a clock, or else it's the one of something else
local before_clocks = set([[
  run runs running execute executes trigger triggers triggered schedule scheduled start starts this workflow job action at on every each once twice a
  the and of utc day days daily night nightly week weekly weekday weekdays month monthly hourly around about approx approximately
  mon tue wed thu fri sat sun monday tuesday wednesday thursday friday saturday sunday mondays tuesdays wednesdays thursdays fridays saturdays
  sundays am pm st nd rd th
]])
-- hours that these are away from utc, in winter and summer. est often means both
local zones = {
  utc = { 0 }, gmt = { 0 }, z = { 0 }, est = { -5, -4 }, edt = { -5, -4 }, et = { -5, -4 }, pst = { -8, -7 }, pdt = { -8, -7 }, pt = { -8, -7 },
  pacific = { -8, -7 }, eastern = { -5, -4 }, cet = { 1, 2 }, cest = { 1, 2 }, jst = { 9 }, kst = { 9 },
}

-- how many minutes are between two runs at least
local function shortest_gap(spec)
  if spec.second and #spec.second.list > 1 then
    return (spec.second.list[2] - spec.second.list[1]) / 60
  end
  local gap, last = math.huge, nil
  for _, run in ipairs(cron.next(spec, 20454, -1, 70)) do -- from 2026 on
    local at = run.days * 1440 + run.minute
    gap, last = math.min(gap, at - (last or -math.huge)), at
  end
  return gap
end

-- how often a comment says that something runs, going by what it says first
---@param lower string
---@return integer? s
---@return integer? e
---@return number? gap in minutes
local function read_often(lower)
  for word in lower:gmatch('%a+') do
    if unclear[word] then
      return
    end
  end
  local best, last, gap = #lower + 1, nil, nil
  for word, minutes_between in pairs(names) do
    local s, e = lower:find('%f[%w-]' .. word .. '%f[^%w-]')
    local front = s and lower:sub(1, s - 1):match('(%S*)%s*$') -- the nightly jobs are something else
    if s and s < best and (front == '' or before_names[front]) then
      best, last, gap = s, e, minutes_between
    end
  end
  for _, pattern in ipairs(often) do
    local s, e, n, unit = lower:find('%f[%w]' .. pattern)
    if s and not unit then
      n, unit = 1, n
    end
    local count = tonumber(n) or n == 'other' and 2 or counts[n]
    local found = s and count and (minutes[unit] or minutes[unit:gsub('s$', '')])
    if found and s < best and not lower:sub(1, s - 1):find('of%s+$') then -- not the 1st of every month
      best, last, gap = s, e, count * found
    end
  end
  if gap then
    return best, last, gap
  end
end

-- 1-23/5 is every 5 hours, even if the night is shorter
local function is_even(list, step)
  for i = 2, #list do
    if list[i] - list[i - 1] ~= step then
      return false
    end
  end
  return #list > 2
end

---@return boolean? wrong nothing if it can't be compared
local function is_wrong_gap(spec, gap, lower)
  local minute, hour = #spec.minute.list, #spec.hour.list
  if gap % 40320 == 0 then
    local size = 12 / (gap / 40320)
    return #spec.month.list ~= size and size % 1 == 0 or #spec.dom.list > 1 and #spec.dow.list ~= 1
  elseif gap % 1440 == 0 and spec.dom.step == gap / 1440 then
    return minute > 1 or hour > 1
  elseif gap == 1440 then
    if lower:find('except') or lower:find('week') or lower:find('%f[%a][mtwfs]%a+days?%f[%A]') then
      return nil
    elseif #spec.dow.list == 5 and not spec.dow.has[0] and not spec.dow.has[6] then
      return nil -- many say every day when they mean every workday
    end
    return shortest_gap(spec) < 60 or not (spec.dom.any and spec.dow.any and spec.month.any) -- it can still be twice a day
  elseif gap >= 60 and (spec.hour.step == gap / 60 or is_even(spec.hour.list, gap / 60)) then
    return minute > 1
  elseif gap < 60 and spec.minute.step == gap then
    return false
  end
  return shortest_gap(spec) ~= gap
end

-- what a comment gets wrong about when something runs
---@param spec table from cron.parse
---@param text string the comment
---@param zone? 'utc'|'other' that the schedule is in, if that's known
---@return boolean? wrong nothing if it doesn't say when
---@return integer? s
---@return integer? e
local function compare_schedule(spec, text, zone)
  local lower = text:lower()
  local wrong, from, to
  local function found(is_wrong, s, e)
    if is_wrong or wrong == nil then
      wrong, from, to = is_wrong, s, e
    end
  end

  -- 6 am utc, 17:30 utc and 8am et. 00:00 and 12:00 utc can be about two schedules
  local right_time, first, elsewhere
  for at, h, m, e in lower:gmatch('()%f[%w](%d%d?):?(%d?%d?):?%d?%d?%s*()') do
    local half, after = lower:match('^([ap])%.?m%f[%A]%.?()', e)
    local name, last = lower:match('^%s*%(?(%a*)()', after or e)
    local shifts, hour, minute = zones[name], tonumber(h) or 0, tonumber(m) or 0
    if hour < 25 and (m ~= '' or half) and lower:sub(at - 1, at - 1) ~= ':' and not lower:find('^%s*[+-]%s*%d', last) then
      hour = half and hour < 13 and hour % 12 + (half == 'p' and 12 or 0) or hour
      if shifts and zone ~= 'other' and (shifts[1] == 0 or zone == 'utc') then
        first = first or { at, last - 1 }
      end
      elsewhere = elsewhere or shifts and shifts[1] ~= 0
      for _, shift in ipairs(vim.list_extend(zone ~= 'utc' and { 0 } or {}, shifts or { 0 })) do
        right_time = right_time or spec.hour.has[(hour - shift) % 24] and spec.minute.has[minute]
      end
    elseif shifts and lower:find('^%s*[+-]%s*%d', last) then
      right_time = true -- 04:00 utc + 12 min
    end
  end
  for word in lower:sub(1, first and first[1] - 1 or 0):gmatch('%a+') do
    first = (before_clocks[word] or zones[word]) and first or nil
  end
  if first then
    found(not right_time, first[1], first[2])
  end

  local s, e, gap = read_often(lower)
  if gap then
    local is_wrong = is_wrong_gap(spec, gap, lower)
    if is_wrong ~= nil then
      found(is_wrong, s, e)
    end
  end
  s, e = lower:find('%f[%a]every%s+weekday%f[%A]')
  if s then
    found(#spec.dow.list ~= 5 or spec.dow.has[0] or spec.dow.has[6] or false, s, e)
  end

  -- every monday, with no other day around it
  local from_day, day, to_day = lower:match('%f[%a]every ()(%a+day)s?()%f[%A]')
  if day and not elsewhere and select(2, lower:gsub('%f[%a]%a+day%f[%A]', '')) == 1 then
    for i = 0, 6 do
      if day == time.weekdays[i] then
        found(not spec.dow.has[i] or spec.dow.any, from_day, to_day - 1)
      end
    end
  end
  return wrong, from, to
end

-- what a comment after a schedule or on the line above it gets wrong
---@param line string
---@param list whatis.Signs
---@param above? string a line with nothing but a comment
---@param zone? 'utc'|'other' github runs its schedules in utc
---@return (whatis.Lie|false)? lie
---@return boolean? in_above the wrong words are on the line above
function M.schedule(line, list, above, zone)
  local s, at = find_comment(line, list)
  local from, to = cron.find(line, 1)
  local later, last = cron.find(line, (to or 0) + 1)
  while s and later and later < s do
    from, to = later, last
    later, last = cron.find(line, to + 1)
  end
  local spec = from and cron.parse(line:sub(from, to))
  if not spec or spec.reboot or s and s < from or cron.find(line:sub(1, from - 1), 1) then
    return
  end
  local result
  for _, comment in ipairs({ { line, at }, { above, above and select(2, find_comment(above, list)) } }) do
    if comment[2] and not cron.find(comment[1]:sub(comment[2]), 1) then -- a list of examples otherwise
      local wrong, ws, we = compare_schedule(spec, comment[1]:sub(comment[2]), zone)
      if wrong then
        ws, we = ws + comment[2] - 1, we + comment[2] - 1
        local is = cron.describe(spec)
        is = zone == 'utc' and is:gsub('^(.*%d%d:%d%d)', '%1 UTC') or is
        return { s = ws, e = we, value = line:sub(from, to), is = is, says = comment[1]:sub(ws, we) }, comment[1] == above
      elseif wrong == false then
        result = false
      end
    end
  end
  return result
end

-- date formats -----------------------------------------------------------------------------------

-- one of these is in every format with a mistake. most files have none of them, and looking through all of
-- a file at once is a lot faster than line by line
local pieces = { 'yy', 'YY', ':MM', 'H:m', 'sss', 'o-m-', '/m/o', '.m.o', 'Y-i-', 'Y/i/', '%Y', '%G', '%y', '%H', '%-H' }
---@param lines string[]
---@return string[]
local function pieces_in(lines)
  local text = table.concat(lines, '\n')
  return vim.tbl_filter(function(piece) return text:find(piece, 1, true) ~= nil end, pieces)
end

-- the date formats in a line with a letter that can't be right
---@param line string
---@param list whatis.Signs
---@param ctx table with a path, ft and lines
---@return whatis.Lie[] lies
---@return integer right how many are fine
local function check_formats(line, list, ctx)
  local lies, right = {}, 0
  if not line:find('["\'`{+]') and not line:find('=%s*%%') or line:find('^%s*%*') then
    return lies, right
  end
  local comment = find_comment(line, list)
  for _, hit in ipairs(require('whatis.formats').find({ line = line, lower = line:lower(), path = ctx.path, ft = ctx.ft or '', lines = ctx.lines, now = 0 })) do
    if hit.sure and not (comment and comment < hit.s) then
      local found = require('whatis.dates').mistake(hit.text, hit.family)
      if found and found.certain and found.instead then
        lies[#lies + 1] = { s = hit.s + found.s - 1, e = hit.s + found.e - 1, value = hit.text, is = found.instead, says = '', text = found.text }
      else
        right = right + 1
      end
    end
  end
  return lies, right
end

-- schedules --------------------------------------------------------------------------------------

-- some jobs start on too many days and then look at the date themselves
---@param lines string[]
local function looks_at_date(lines)
  for _, line in ipairs(lines) do
    if line:find('date .*%+.*%%[uwaA]') or line:find('get%a*Day%(') or line:find('weekday%(') then
      return true
    end
  end
  return false
end

-- a schedule that runs on more days than it should
---@param line string
---@param list whatis.Signs
---@param ctx table with a path and lines
---@return (whatis.Lie|false)? lie nothing if there's no schedule
local function check_days(line, list, ctx)
  local s, e = cron.find(line, 1, true)
  local comment = find_comment(line, list)
  if not s or comment and comment < s then
    return
  end
  local text = line:sub(s, e)
  local how, where = cron.reader(text, { path = ctx.path, line = line, lines = ctx.lines })
  local spec = where and where ~= 'apscheduler' and cron.parse(text, false, how)
  if not spec then
    return
  end
  local meant = cron.meant(spec)
  if not meant or looks_at_date(where == 'crontab' and { line } or ctx.lines()) then
    return false
  end
  local words, instead = cron.only(text, spec, meant, how)
  return { s = s, e = e, value = text, is = instead or '', says = '', text = ('runs %s. %s'):format(cron.days(spec), words), days = true }
end

-- files ------------------------------------------------------------------------------------------

---@class whatis.Find
---@field row integer starts at 1
---@field lie whatis.Lie

-- whether a value goes on in the next line, or started in the one before
---@param list whatis.Signs
local function is_split(before, after, list)
  return before:find('[*+%%^|&/<-]%s*$') and not before:find('%*/%s*$') and not find_comment(before, list)
    or after:find('^%s*[*+%%^|&/<]') and find_comment(after, list) ~= after:match('^%s*()')
end

-- whether there's nothing else in a line
local function is_comment(line, list)
  return line:find('%S') ~= nil and find_comment(line, list) == line:match('^%s*()')
end

-- for the ones that are fine
local function is_ignored(line)
  return line:find('wat-ignore', 1, true) ~= nil
end

-- everything that the comments, date formats and schedules in a file get wrong
---@param lines string[]
---@param path string
---@param ft? string
---@return whatis.Find[] finds
---@return integer right how many are fine
---@return integer formats how many of those are date formats
---@return integer schedules and how many are schedules
function M.lines(lines, path, ft)
  ft = ft or not M.signs(path) and not has_ending(path) and by_first_line(lines[1] or '') or nil
  local list, finds, right, formats, schedules = M.signs(path, ft), {}, 0, 0, 0
  if not list then
    return finds, right, formats, schedules
  end
  local ctx = { path = path, ft = ft, lines = function() return lines end }
  local hints = pieces_in(lines)
  for row, line in ipairs(lines) do
    for i = 1, #line < 1000 and #hints or 0 do
      if line:find(hints[i], 1, true) and not is_ignored(line) then
        local lies, fine = check_formats(line, list, ctx)
        right, formats = right + fine, formats + fine
        for _, lie in ipairs(lies) do
          finds[#finds + 1] = { row = row, lie = lie }
        end
        break
      end
    end
    if #line < 1000 and line:find('%d') and not is_ignored(line) then
      local lie, in_above
      local before, after = lines[row - 1] or '', lines[row + 1] or ''
      if line:find('[%d*] +[%d*/,?-]+ +[%d*/,?-]+ +[%w*/,?-]+') then
        -- the last line of a longer comment can be about anything
        local above = is_comment(before, list) and not is_comment(lines[row - 2] or '', list) and not is_ignored(before) and before or nil
        local zone = (before .. after):lower():find('timezone') and 'other' or path:find('%.github[/\\]workflows') and 'utc' or nil
        lie, in_above = M.schedule(line, list, above, zone)
        local days = check_days(line, list, ctx)
        if days then
          finds[#finds + 1] = { row = row, lie = days }
        elseif days == false then
          right, schedules = right + 1, schedules + 1
        end
      end
      if lie == nil then
        lie = M.line(line, list, function(back) return lines[row - back] end)
        if lie and is_split(before, after, list) then
          lie = nil
        end
      end
      if lie then
        finds[#finds + 1] = { row = in_above and row - 1 or row, lie = lie }
      elseif lie == false then
        right = right + 1
      end
    end
  end
  return finds, right, formats, schedules
end

---@param lie whatis.Lie
function M.message(lie)
  return lie.text or ('%s is %s, the comment says %s'):format(lie.value, lie.is, lie.says)
end

-- other people's code
local skipped = set('node_modules vendor third_party thirdparty 3rdparty')

-- what the comment should say, if other words in the same place are enough
---@param lie whatis.Lie
---@return string?
local function fix(lie)
  if not lie.text and cron.find(lie.value, 1) and not (lie.says:lower():find('^every ') and lie.is:find('^every [%w ]+$') and not lie.is:find(' at ')) then
    return -- '9:30 utc' would become 'at 10:30 utc every sunday'
  end
  return lie.is ~= '' and lie.is or nil
end

-- the same for a language server, which can put it in for you
---@param finds whatis.Find[]
---@param params table what the editor asked
---@param diagnostic fun(find: whatis.Find): table
---@return table[]
function M.actions(finds, params, diagnostic)
  local actions = {}
  for _, find in ipairs(finds) do
    local text = fix(find.lie)
    if text and find.row > params.range.start.line and find.row <= params.range['end'].line + 1 then
      local wrong = diagnostic(find)
      actions[#actions + 1] = {
        title = 'write "' .. text .. '"', kind = 'quickfix', diagnostics = { wrong }, isPreferred = true,
        edit = { changes = { [params.textDocument.uri] = { { range = wrong.range, newText = text } } } },
      }
    end
  end
  return actions
end

---@param path string
function M.is_skipped(path)
  for part in path:gmatch('[^/\\]+') do
    if skipped[part:lower()] then
      return true
    end
  end
  return path:find('%.min%.%w+$') ~= nil
end

-- what git knows in a folder, or every file that isn't hidden
---@param folder string
---@return string[] paths
local function files_in(folder)
  local front = folder == '.' and '' or folder:gsub('([^/\\])$', '%1/')
  local paths = {} ---@type string[]
  local ok, git = pcall(vim.system, { 'git', '-C', folder, 'ls-files', '-z', '--cached', '--others', '--exclude-standard' })
  for path in (ok and git:wait().stdout or ''):gmatch('%Z+') do
    paths[#paths + 1] = not M.is_skipped(path) and front .. path or nil
  end
  -- without git, or outside of a repository
  local function walk(inside)
    local path = front .. inside
    for name, kind in vim.fs.dir(path == '' and '.' or path) do
      if (name == '.github' or not name:find('^%.')) and not M.is_skipped(name) then
        if kind == 'directory' then
          walk(inside .. name .. '/')
        elseif kind == 'file' then
          paths[#paths + 1] = front .. inside .. name
        end
      end
    end
  end
  if #paths == 0 then
    walk('')
  end
  table.sort(paths)
  return paths
end

-- checks files and whole folders
---@param paths string[]
---@param report fun(path: string, find: whatis.Find)
---@return integer? right nothing if there's no such file
---@return string|integer wrong or the path that doesn't exist
function M.files(paths, report)
  local right, wrong = 0, 0
  local function check(path)
    local file = M.can_check(path) and io.open(path, 'rb')
    local text = file and file:read('*a')
    if file then
      file:close()
    end
    if text and #text < 5e6 and not text:sub(1, 8000):find('%z') then
      local finds, fit = M.lines(vim.split(text, '\r?\n'), path)
      right, wrong = right + fit, wrong + #finds
      for _, find in ipairs(finds) do
        report(path, find)
      end
    end
  end
  for _, path in ipairs(paths) do
    local stat = vim.uv.fs_stat(path)
    if not stat then
      return nil, path
    elseif stat.type == 'directory' then
      vim.tbl_map(check, files_in(path))
    else
      check(path)
    end
  end
  return right, wrong
end

return M
