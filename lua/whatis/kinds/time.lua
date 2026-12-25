local cron = require('whatis.cron')
local time = require('whatis.time')
local util = require('whatis.util')

local floor = math.floor

local month_numbers = {}
for i, name in ipairs(cron.months) do
  month_numbers[name:sub(1, 3)] = i
end

-- 2026-12-22, maybe with a time and a zone after it
local function find_iso(line, init)
  local s, e = line:find('%f[%w]%d%d%d%d%-%d%d%-%d%d%f[%D]', init)
  local s2, e2 = line:find('%f[%w][12]%d%d%d/[01]%d/[0-3]%d%f[%D]', init) -- nginx, go and robocopy
  if s2 and (not s or s2 < s) then
    s, e = s2, e2
  end
  if not s then
    return
  end
  local rest = line:sub(e + 1)
  local clock = rest:match('^[Tt ]%d%d:%d%d:%d%d[.,]%d+') or rest:match('^[Tt ]%d%d:%d%d:%d%d') or rest:match('^[Tt ]%d%d:%d%d')
  if clock then
    rest = rest:sub(#clock + 1)
    local zone = rest:match('^ ?[Zz]%f[%W]') or rest:match('^ UTC%f[%W]') or rest:match('^ ?[+-]%d%d:?%d%d%f[%D]')
      or rest:match('^[+-]%d%d%f[%D]')
    e = e + #clock + (zone and #zone or 0)
  end
  return s, e
end

local basic = '(%d%d%d%d)(%d%d)(%d%d)T(%d%d)(%d%d)(%d%d)(Z?)' -- calendars and aws
local http = '(%d%d?) (%a%a%a) (%d%d%d%d) (%d%d):(%d%d):(%d%d) ([+-]?%w+)' -- http headers and mail
local ldap = '(%d%d%d%d)(%d%d)(%d%d)(%d%d)(%d%d)(%d%d)%.?%d*(Z)' -- active directory and certificates
local log = '(%d%d)/(%a%a%a)/(%d%d%d%d):(%d%d):(%d%d):(%d%d) ([+-]%d%d%d%d)' -- nginx and apache

---@return { y: integer, m: integer, d: integer, h?: integer, min?: integer, s?: integer, frac?: string, zone?: string }?
local function read(text)
  local y, m, d, h, min, s, zone = text:match('^' .. basic .. '$')
  if not y then
    y, m, d, h, min, s, zone = text:match('^' .. ldap .. '$')
  end
  if not y then
    d, m, y, h, min, s, zone = text:match(http .. '$')
    if not y then
      d, m, y, h, min, s, zone = text:match('^' .. log .. '$')
    end
    m = m and month_numbers[m:lower()]
  end
  local frac
  if not y then
    local rest
    y, m, d, rest = text:match('^(%d+)[-/](%d+)[-/](%d+)(.*)$')
    h, min, s, frac, zone = rest:match('^.(%d%d):(%d%d):?(%d?%d?)[.,]?(%d*)%s*(.*)$')
  end
  return m and {
    y = tonumber(y), m = tonumber(m), d = tonumber(d),
    h = tonumber(h), min = tonumber(min), s = tonumber(s) or 0,
    frac = frac, zone = zone,
  }
end

local function explain_day(days, ctx)
  local diff = days - floor((ctx.now + time.offset(ctx.now)) / 86400)
  local when = ({ [-1] = 'yesterday', [0] = 'today', [1] = 'tomorrow' })[diff] or time.relative(diff * 86400, 0)
  -- iso weeks run from monday and belong to the year their thursday is in
  local thursday = days - (time.weekday(days) + 6) % 7 + 3
  local week = floor((thursday - time.days(time.date(thursday), 1, 1)) / 7) + 1
  return {
    title = 'date',
    short = when,
    rows = { { 'day', ('%s, week %d'):format(time.weekdays[time.weekday(days)], week) }, { 'when', when } },
  }
end

local date = {
  name = 'date',
  rank = 0,
  find = function(line, init)
    local s, e = find_iso(line, init)
    local s2, e2 = util.patterns('%f[%w]' .. basic .. '%f[%W]', '%f[%w]' .. ldap .. '%f[%W]', '%f[%w]' .. http .. '%f[%W]', '%f[%w]' .. log .. '%f[%W]')(line, init)
    if s2 and (not s or s2 < s) then
      -- take the weekday in "Tue, 22 Dec 2026" along
      local from = line:sub(init, s2 - 1):match('()%f[%w]%a%a%a,? $')
      return from and init + from - 1 or s2, e2
    end
    return s, e
  end,
  explain = function(text, ctx)
    local at = read(text)
    if not at or at.m < 1 or at.m > 12 or at.d < 1 or at.d > 31 then
      return
    elseif not time.valid(at.y, at.m, at.d) then
      local why = ("doesn't exist, %s %d has %d days"):format(cron.months[at.m], at.y, time.month_length(at.y, at.m))
      return { title = 'date', short = why, rows = { { 'day', why } } }
    end
    local days = time.days(at.y, at.m, at.d)
    if not at.h then
      return explain_day(days, ctx)
    elseif at.h > 24 or at.min > 59 or at.s > 60 then
      return
    end
    if at.zone == '' then
      local t = time.from_local(at.y, at.m, at.d, at.h, at.min, at.s)
      return {
        title = 'date and time',
        short = time.relative(t, ctx.now),
        rows = {
          { 'day', time.weekdays[time.weekday(days)] },
          { 'when', time.relative(t, ctx.now) .. ", if that's this machine's time" },
          { 'unix', ("%d if it's utc"):format(time.utc(at.y, at.m, at.d, at.h, at.min, at.s)) },
        },
      }
    end
    local sign, zh, zm = at.zone:match('^([+-])(%d%d):?(%d*)$')
    if not sign and not vim.list_contains({ 'z', 'utc', 'gmt' }, at.zone:lower()) then
      return -- names like est mean different things in different places
    end
    local shift = sign and (tonumber(zh) * 3600 + (tonumber(zm) or 0) * 60) * (sign == '-' and -1 or 1) or 0
    local t = time.utc(at.y, at.m, at.d, at.h, at.min, at.s) - shift
    local rows = util.moment(t, ctx, at.frac)
    rows[#rows + 1] = { 'unix', ('%d'):format(t) }
    return { title = 'date and time', short = util.short_time(t, ctx), rows = rows }
  end,
}

local iso_units = {
  { Y = { 'year' }, M = { 'month' }, W = { 'week', 604800 }, D = { 'day', 86400 } },
  { H = { 'hour', 3600 }, M = { 'minute', 60 }, S = { 'second', 1 } },
}

-- P1DT12H, used by youtube, calendars and java
local function iso_duration(text)
  local day_part, t, clock_part = text:match('^P([^T]*)(T?)(.*)$')
  if not day_part or (t == 'T' and clock_part == '') then
    return
  end
  local out, seconds, fixed = {}, 0, true
  for i, part in ipairs({ day_part, clock_part }) do
    local left = part:gsub('(%d+[.,]?%d*)(%a)', function(n, u)
      local unit = iso_units[i][u]
      n = tonumber((n:gsub(',', '.')))
      if not unit or not n then
        return
      end
      out[#out + 1] = ('%.14g %s%s'):format(n, unit[1], n == 1 and '' or 's')
      seconds, fixed = seconds + n * (unit[2] or 0), fixed and unit[2] ~= nil
      return ''
    end)
    if left ~= '' then
      return
    end
  end
  if #out == 0 then
    return
  end
  local words = table.concat(out, ' ')
  local rows = { { 'means', words } }
  if fixed and seconds >= 60 then
    rows[2] = { 'seconds', util.commas(seconds == floor(seconds) and seconds or ('%.14g'):format(seconds)) }
  end
  return { title = 'duration', short = words, rows = rows }
end

local span_words = { 'duration', 'period', 'interval', 'retention', 'ttl', 'expir', 'every', 'max_?age', 'lifecycle', 'delay', 'timeout' }

local duration = {
  name = 'duration',
  find = util.patterns('%f[%w]P[%d.,YMWDTHS]+%f[%W]', '%f[%w]%d+[hs]%f[%W]', '%f[%w]%d+ms%f[%W]'),
  explain = function(text, ctx, s, e)
    if text:find('^P') then
      -- P2D is also a drawing mode in processing
      local short = text:find('^P%d+%u$') and not ctx.line:find('^["\']', s - 1)
      return not (short and not util.mentions(ctx, span_words)) and iso_duration(text) or nil
    end
    -- 720h, the way go and kubernetes write it
    local n, unit = text:match('^(%d+)(%a+)$')
    local seconds = tonumber(n) * ({ h = 3600, s = 1, ms = 0.001 })[unit]
    if (unit == 'h' and seconds < 86400) or seconds < 60 or seconds >= 1e10 or (s > 1 and ctx.line:find('^[%[?;.%%/]', s - 1)) or ctx.line:find('^%-%a', e + 1) then
      return
    end
    local words = time.exact(seconds)
    local days = unit == 'h' and seconds % 86400 == 0
    return { title = 'duration', short = words, rows = { { 'means', words } }, rank = days and 1 or 2 }
  end,
}

-- unique_id=1615142350 is not a time
local function is_id(line, s)
  local key = line:sub(math.max(s - 40, 1), s - 1):match('([%w_]+)["\']?%s*[=:]%s*["\']?$')
  return key ~= nil
    and (key:find('^%a?[iI][dD]$') or key:find('_[iI][dD]$') or key:find('%lI[dD]$') or key:lower():find('hash$') or key:lower():find('seed$')) ~= nil
end

local units = { [10] = 'seconds', [13] = 'milliseconds', [16] = 'microseconds', [19] = 'nanoseconds' }
local stamp_words = { 'time', 'stamp', 'nano', '_ns%f[%W]', '%f[%w]ns%f[%W]', '%f[%w]ts%f[%W]', '_at%f[%W]', 'date', 'epoch', 'expir', '%f[%a]exp%f[%A]' }

local unix = {
  name = 'unix time',
  find = function(line, init)
    local s, e = line:find('%f[%w]%d+%f[%W]', init)
    local fraction = s and line:match('^%.%d+%f[%W]', e + 1)
    return s, fraction and e + #fraction or e
  end,
  explain = function(text, ctx, s)
    local int, frac = text:match('^(%d+)%.?(%d*)$')
    local unit = units[#int]
    if not unit or (frac ~= '' and #int ~= 10) or is_id(ctx.line, s) then
      return
    elseif s > 1 and ctx.line:find('^%-', s - 1) and (s == 2 or ctx.line:find('^[^%w_)%]]', s - 2)) then
      return -- negative
    end
    local t = tonumber(int:sub(1, 10))
    if t < 1e9 or t >= 4102444800 then -- 2001 to 2100
      return
    end
    local years = (t - ctx.now) / 31556952
    if years > 20 and not util.mentions(ctx, stamp_words) then
      return
    end
    -- 1000000000 and 1073741824 (1 gib) are more likely to be themselves
    local n = tonumber(int)
    if not ctx.asked and (int:find('^%d0+$') or n % 2 ^ 20 == 0 or (n + 1) % 2 ^ 20 == 0) then
      return
    end
    frac = int:sub(11) .. frac
    return {
      title = 'unix time in ' .. unit,
      short = util.short_time(t, ctx),
      rows = util.moment(t, ctx, not frac:find('^0*$') and frac or nil),
      -- ids from discord and x have 19 digits too, and big numbers in lists of processes look like the years after 2030
      rank = #int == 19 and (ctx.asked or not util.mentions(ctx, stamp_words)) and 3 or years > 5 and not util.mentions(ctx, stamp_words) and 2 or 1,
    }
  end,
}

-- names of settings and functions, in lowercase
local in_seconds = {
  'secs?$', 'seconds?$', '[_-]s$', 'max%-age$', 's%-maxage$', '^stale%-', 'expires_?in$', '^ex$', 'cookie_?age$', '^revalidate$',
  'retry%-after$', '%.expire$', 'setex$', 'time%.sleep$', 'asyncio%.sleep$',
}
local in_ms = {
  'millis$', 'milliseconds?$', 'msecs?$', '[_-]ms$', '^px$', 'settimeout$', 'setinterval$', 'thread%.sleep$', '^updatetime$',
  '^statement_timeout$', '^lock_timeout$', '^idle_in_transaction_session_timeout$',
}
local in_either = {
  'time_?out', 'interval', 'delay', 'expir', 'ttl', 'max_?age', '%f[%a]age$', 'life_?time', 'retention', 'period', 'duration',
  'cache', 'poll', 'sleep', 'wait', 'refresh', 'cooldown', 'grace', 'idle', 'keep_?alive', 'heartbeat', 'lease', 'elapsed', 'uptime',
  'stale', 'gc_?time$',
}
-- one of these is in every line with such a name. looking for them first is a lot faster
local hints = {
  'sec', 'milli', 'ms', '_s', '-s', 'ex', 'px', 'age', 'revalidate', 'after', 'time', 'interval', 'delay', 'ttl', 'retention', 'period',
  'duration', 'cache', 'poll', 'sleep', 'wait', 'refresh', 'cooldown', 'grace', 'idle', 'keep', 'heartbeat', 'lease', 'stale', '}',
}
local caching = { 'expir', 'ttl', 'max_?age', 'life_?time', 'retention', 'uptime' }
local in_neither = {
  'min', 'hour', 'day', 'week', 'month', 'size', 'count', 'limit', 'frames', 'price', 'release',
}
local other_units = { 'micro', 'nano', 'usec', '[_-]us$', '[_-]ns$', 'bit', 'byte', 'per_', 'sample', 'civil', 'stamp' }
local usual = {
  [86400] = true, [604800] = true, [1209600] = true, [2592000] = true, [31536000] = true, [31557600] = true,
  [86400000] = true, [604800000] = true, [2592000000] = true, [31536000000] = true,
}

local function one_of(name, patterns)
  for _, p in ipairs(patterns) do
    if name:find(p) then
      return true
    end
  end
  return false
end

-- whether a setting is in seconds or milliseconds. without a hint in its name the rounder one wins,
-- so 31536000 is 365 days and not 8 hours 45 minutes 36 seconds
local function unit_of(n, name)
  if one_of(name, other_units) or name == 'second' or (n >= 1e9 and n % 60000 ~= 0) then
    return
  elseif one_of(name, in_ms) then
    return n >= 10000 and 'milliseconds' or nil
  elseif one_of(name, in_seconds) then
    return n < 3650 * 86400 and 'seconds' or nil
  elseif not usual[n] and (not one_of(name, in_either) or one_of(name, in_neither)) then
    return
  end
  local parts = function(s)
    return select(2, time.exact(s):gsub('%d+', ''))
  end
  local long = one_of(name, caching)
  local s = n % 60 == 0 and n < 3650 * 86400 and parts(n)
  local ms = n % 1000 == 0 and n >= 10000 and parts(n / 1000)
  if ms and (not s or ms < s or (ms == s and (n % (long and 3600 or 86400) ~= 0 or n > 400 * 86400))) then
    return 'milliseconds'
  elseif s and (long or n % 1800 == 0) then
    return 'seconds'
  end
end

-- 604800 in ttl = 604800, and 300000 in setTimeout(poll, 300000)
-- what the number is called, from the text in front of it
local function name_before(before, n, line, e)
  local last = before:sub(-12):match('([^%s"\'])["\'%s]*$')
  if not last then
    return
  elseif last:find('[:=<>|?!]') then
    return before:match('([%a_][%w_-]*)["\'%]]*%s*[:=<>|?!]+%s*["\']?$')
  elseif last:find('[%w_]') then
    local word = before:match('([%w_-]+)%s+$') or ''
    if word:find('sleep$') then
      return 'sleep_s' -- in a shell
    elseif word:find('_timeout$') and line:find('^;', e) then
      return 'timeout_s' -- in nginx
    end
    return word:find('^[%a_]') and not word:lower():find('seconds?$') and word or nil
  end
  local lower = before:lower()
  return lower:match('settimeout%(') or lower:match('setinterval%(') or before:match('([%w_.]+)%([^()]*$')
    or before:find('^%s*}%s*,%s*$') and n % 60000 == 0 and 'setTimeout' or nil -- }, 300000)
end

---@return whatis.Answer?
local function span(n, line, s, e)
  if line:find('^%.%d', e) or line:find('^%s*[*/]%s*[%w(]', e) then
    return -- only a part of something longer
  end
  local name = name_before(line:sub(math.max(s - 80, 1), s - 1), n, line, e)
  if not name and not usual[n] then
    return
  end
  name = (name or ''):gsub('%($', ''):gsub('(%l)Ms$', '%1_ms'):lower()
  local unit = not is_id(line, s) and unit_of(n, name)
  if unit then
    local words = time.exact(unit == 'seconds' and n or n / 1000)
    return { title = 'duration', short = words, rows = { { 'means', words }, { 'unit', unit } } }
  end
end

local find_spans, explain_span = util.all_at_once(function(ctx)
  local found = {}
  local hinted = not ctx.asked and util.has(ctx, hints)
  for s, text, e in ctx.line:gmatch('()%f[%w](%d[%d_]+)%f[%W]()') do
    local n = not ctx.asked and tonumber((text:gsub('_', ''))) or 0
    local answer = n >= 60 and n <= 1e12 and (hinted or usual[n]) and span(n, ctx.line, s, e)
    if answer then
      found[#found + 1] = { s = s, e = e - 1, answer = answer }
    end
  end
  return found
end)

-- 5 * 60 * 1000
local product = {
  name = 'duration',
  find = function(line, init)
    if line:find('*', init, true) then
      return line:find('%f[%w.]%d[%d_]*%s?%*%s?[%d_%s*]*%d%f[^%w.]', init)
    end
  end,
  explain = function(text, ctx, s, e)
    if ctx.line:find('^[%w_)][ */]*%*%s?%d', s - 4) or ctx.line:find('^%s*[*/]', e + 1) then
      return -- the 60 * 1000 in minutes * 60 * 1000
    end
    local n, sixty, ms = 1, 0, false
    for factor in text:gmatch('[%d_]+') do
      local number = tonumber((factor:gsub('_', ''))) or 0
      n, ms = n * number, ms or number == 1000
      sixty = sixty + (number == 60 and 1 or (number == 3600 or number == 86400) and 2 or 0)
    end
    local name = ctx.line:sub(math.max(s - 60, 1), s - 1):match('([%w_-]+)["\'%]]*%s*[:=(<>|?]+%s*$') or ''
    if sixty == 0 or n < 60 or n >= 1e12 or text:find('%*%s*%*') then
      return
    elseif sixty == 1 and not ms and not (one_of(name:lower(), in_seconds) or one_of(name:lower(), in_either)) then
      return -- 24 * 60 could be minutes, and 1920 * 60 something else
    end
    local words = time.exact(ms and n / 1000 or n)
    local rows = { { 'means', words }, { ms and 'milliseconds' or 'seconds', util.commas(n) } }
    return { title = 'duration', short = words, rows = rows }
  end,
}

-- 2026-W52 and 2026-W52-4
local week = {
  name = 'date',
  rank = 1,
  find = util.patterns('%f[%w]%d%d%d%d%-W%d%d%-[1-7]%f[^%w-]', '%f[%w]%d%d%d%d%-?W%d%d%f[^%w-]'),
  explain = function(text, ctx)
    local y, n, d = text:match('^(%d%d%d%d)%-?W(%d%d)%-?(%d?)$')
    y, n = tonumber(y), tonumber(n)
    local fourth = time.days(y, 1, 4) -- always in the first week
    local monday = fourth - (time.weekday(fourth) + 6) % 7 + (n - 1) * 7
    if n < 1 or n > 53 or time.date(monday + 3) ~= y then
      return
    elseif d ~= '' then
      local answer = explain_day(monday + tonumber(d) - 1, ctx)
      table.insert(answer.rows, 1, { 'is', ('%04d-%02d-%02d'):format(time.date(monday + tonumber(d) - 1)) })
      answer.short = answer.rows[1][2]
      return answer
    end
    local words = ('%04d-%02d-%02d'):format(time.date(monday)) .. (' to %04d-%02d-%02d'):format(time.date(monday + 6))
    local away = floor((floor((ctx.now + time.offset(ctx.now)) / 86400) - monday) / 7)
    local when = away == 0 and 'this week' or away == 1 and 'last week' or away == -1 and 'next week' or time.relative(monday * 86400, ctx.now)
    return { title = 'week', short = words, rows = { { 'is', 'monday to sunday, ' .. words }, { 'when', when } } }
  end,
}

---@type whatis.Kind[]
return { date, week, duration, product, { name = 'duration', find = find_spans, explain = explain_span }, unix }
