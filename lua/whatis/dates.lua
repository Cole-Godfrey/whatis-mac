-- reads the formats that programs write dates in, and says what each part gives
local time = require('whatis.time')

local M = {}

local floor = math.floor

local months = { 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December' }
local weekdays = { [0] = 'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday' }

---@param t number unix seconds
---@param utc? boolean
local function moment(t, utc)
  local offset = utc and 0 or time.offset(t)
  local here = floor(t) + offset
  local days, s = floor(here / 86400), here % 86400
  local year, month, day = time.date(days)
  local hour, weekday, first = floor(s / 3600), time.weekday(days), time.days(year, 1, 1)
  local thursday = days - (weekday + 6) % 7 + 3
  local week_year = time.date(thursday)
  local week = floor((thursday - time.days(week_year, 1, 1)) / 7) + 1
  local sunday_year = time.date(days - weekday)
  return {
    t = floor(t), utc = utc, offset = offset, zone = utc and 'UTC' or os.date('%Z', floor(t)), year = year, month = month, day = day,
    hour = hour, hour12 = (hour + 11) % 12 + 1, hour24 = hour == 0 and 24 or hour, hour11 = hour % 12, minute = floor(s % 3600 / 60), second = s % 60,
    quarter = floor((month - 1) / 3) + 1, year_day = days - first + 1, year_day0 = days - first, weekday = weekday == 0 and 7 or weekday, weekday0 = weekday,
    weekday1 = weekday + 1, week = week, week_of_month = floor((day - 1) / 7) + 1,
    week_sunday = floor((days - first + 7 - weekday) / 7), week_monday = floor((days - first + 7 - (weekday + 6) % 7) / 7),
    -- iso weeks belong to the year of their thursday, and the ones in the us to the year of their saturday
    week_year = week_year, week_year_us = (time.date(days + 6 - weekday)),
    -- mysql has two more ways to count
    week_year_sunday = sunday_year, week_from_sunday = floor((days - weekday - time.days(sunday_year, 1, 1)) / 7) + 1,
    week_in_year = week_year < year and 0 or week_year > year and 53 or week,
  }
end

-- a number with this many digits, or _2 for a space in front of the ones below 10
local function pad(n, how)
  return (how:find('_') and '%' .. (how:match('%d') or '') .. 'd' or '%0' .. (how:match('%d') or '1') .. 'd'):format(n)
end

local function cased(text, how)
  return how:find('u') and text:upper() or how:find('l') and text:lower() or text
end

local function zone(offset, colon, short)
  local a = math.abs(offset)
  local minutes = floor(a % 3600 / 60)
  return ('%s%02d'):format(offset < 0 and '-' or '+', floor(a / 3600)) .. ((not short or minutes > 0) and ('%s%02d'):format(colon, minutes) or '')
end

local function nth(n)
  local last = n % 100 > 10 and n % 100 < 14 and 0 or n % 10
  return ({ 'st', 'nd', 'rd' })[last] or 'th'
end

-- what each part gives, and what it is. how says how many digits or letters
---@type table<string, fun(t: table, how: string): string, string>
local parts = {
  year = function(t, how)
    return pad(how == '2' and t.year % 100 or t.year, how), how == '2' and 'last two digits of the year' or 'year'
  end,
  week_year = function(t, how)
    return pad(how == '2' and t.week_year % 100 or t.week_year, how), 'year that the week belongs to'
  end,
  week_year_us = function(t, how)
    return pad(how == '2' and t.week_year_us % 100 or t.week_year_us, how), 'year that the week belongs to'
  end,
  week_year_sunday = function(t, how)
    return pad(t.week_year_sunday, how), 'year that the week belongs to'
  end,
  century = function(t)
    return pad(floor(t.year / 100), '2'), 'first two digits of the year'
  end,
  month_name = function(t, how)
    local n = tonumber(how:match('%d')) or -1
    return cased(months[t.month]:sub(1, n), how),
      n == 1 and 'first letter of the month' or ('month, %s to %s'):format(cased(months[1]:sub(1, n), how), cased(months[12]:sub(1, n), how))
  end,
  weekday_name = function(t, how)
    local n = tonumber(how:match('%d')) or -1
    return cased(weekdays[t.weekday0]:sub(1, n), how),
      n == 1 and 'first letter of the day' or ('day of the week, %s to %s'):format(cased(weekdays[1]:sub(1, n), how), cased(weekdays[0]:sub(1, n), how))
  end,
  day_th = function(t)
    return t.day .. nth(t.day), 'day, 1st to 31st'
  end,
  nth = function(t)
    return nth(t.day), 'the st, nd, rd or th after the day'
  end,
  month_th = function(t)
    return t.month .. nth(t.month), 'month, 1st to 12th'
  end,
  half = function(t, how)
    local text = t.hour < 12 and 'AM' or 'PM'
    return cased(how == '1' and text:sub(1, 1) or text, how), cased(how == '1' and 'A or P' or 'AM or PM', how)
  end,
  fraction = function(_, how)
    local n = tonumber(how:match('%d')) or 3
    local names = { [3] = 'thousandths of a second', [6] = 'millionths of a second', [9] = 'billionths of a second' }
    return ('123456789'):sub(1, n), names[n] or ('part of a second, %d digit%s'):format(n, n == 1 and '' or 's')
  end,
  day_ms = function(t)
    return tostring((t.hour * 3600 + t.minute * 60 + t.second) * 1000 + 123), 'milliseconds since midnight'
  end,
  -- how has a colon if there is one, Z if utc is written like that, and h if the minutes are only there when they aren't 0
  offset = function(t, how)
    if how:find('Z') and t.offset == 0 then
      return 'Z', 'offset from utc, or Z'
    end
    return zone(t.offset, how:find(':') and ':' or '', how:find('h') ~= nil), how:find('Z') and 'offset from utc, or Z' or 'offset from utc'
  end,
  offset_gmt = function(t)
    return t.offset == 0 and 'GMT' or 'GMT' .. zone(t.offset, ':'), 'offset from utc'
  end,
  offset_seconds = function(t)
    return tostring(t.offset), 'offset from utc in seconds'
  end,
  zone = function(t)
    return t.zone, 'name of the time zone'
  end,
  summer = function()
    return '0', '1 in summer time, or 0'
  end,
  leap = function(t)
    return time.month_length(t.year, 2) == 29 and '1' or '0', '1 in a leap year, or 0'
  end,
  month_days = function(t)
    return tostring(time.month_length(t.year, t.month)), 'number of days in the month'
  end,
  unix = function(t)
    return tostring(t.t), 'seconds since 1970'
  end,
  unix_ms = function(t)
    return t.t .. '123', 'milliseconds since 1970'
  end,
  quarter_name = function(t)
    return 'Q' .. t.quarter, 'quarter, Q1 to Q4'
  end,
  era = function()
    return 'AD', 'AD or BC'
  end,
  fill = function()
    return '', 'no zeros and spaces in front'
  end,
  newline = function()
    return '\n', 'a line break'
  end,
  tab = function()
    return '\t', 'a tab'
  end,
  percent = function()
    return '%', 'a % sign'
  end,
}
for name, rule in pairs({
  month = { 'month', 1, 12 }, day = { 'day', 1, 31 }, hour = { 'hour', 0, 23 }, hour12 = { 'hour', 1, 12 }, hour24 = { 'hour', 1, 24 },
  hour11 = { 'hour', 0, 11 }, minute = { 'minute', 0, 59 }, second = { 'second', 0, 59 }, quarter = { 'quarter', 1, 4 },
  year_day = { 'day of the year', 1, 366 }, year_day0 = { 'day of the year', 0, 365 }, week = { 'week of the year', 1, 53 },
  week_sunday = { 'week of the year, starting on sundays', 0, 53 }, week_monday = { 'week of the year, starting on mondays', 0, 53 },
  week_from_sunday = { 'week of the year, starting on sundays', 1, 53 }, week_in_year = { 'week of the year, starting on mondays', 0, 53 },
  week_of_month = { 'week of the month', 1, 5 }, weekday = { 'day of the week from monday', 1, 7 }, weekday0 = { 'day of the week from sunday', 0, 6 },
  weekday1 = { 'day of the week from sunday', 1, 7 },
}) do
  parts[name] = function(t, how)
    return pad(t[name], how), ('%s, %s to %s'):format(rule[1], pad(rule[2], how), pad(rule[3], how))
  end
end

---@class whatis.Dates
---@field tokens table<string, string> what each piece is, as "part" or "part:how". a value with a % is made of others
---@field right table<string, string> how the parts that get mixed up are really written
---@field quotes? string what's between two of these letters is only text
---@field escape? boolean whether the letter after a \ is only text
---@field percent? boolean whether its parts start with a %
---@field longest? integer

---@param text string
---@return table<string, string>
local function list(text)
  local tokens = {}
  for token, part in text:gmatch('(%S-[^=])=(%S+)') do
    tokens[token] = part
  end
  return tokens
end

-- java, kotlin and swift all follow the same list from unicode
local java = list([[
  y=year u=year yy=year:2 uu=year:2 yyy=year yyyy=year:4 uuuu=year:4 Y=week_year_us YY=week_year_us:2 YYYY=week_year_us:4
  M=month MM=month:2 MMM=month_name:3 MMMM=month_name MMMMM=month_name:1 L=month LL=month:2 LLL=month_name:3 LLLL=month_name
  d=day dd=day:2 D=year_day DD=year_day:2 DDD=year_day:3 E=weekday_name:3 EE=weekday_name:3 EEE=weekday_name:3 EEEE=weekday_name EEEEE=weekday_name:1
  e=weekday1 ee=weekday1:2 eee=weekday_name:3 eeee=weekday_name c=weekday1 ccc=weekday_name:3 cccc=weekday_name F=week_of_month W=week_of_month
  w=week ww=week:2 Q=quarter QQ=quarter:2 QQQ=quarter_name q=quarter qqq=quarter_name G=era GG=era GGG=era a=half aa=half aaa=half b=half
  H=hour HH=hour:2 h=hour12 hh=hour12:2 K=hour11 KK=hour11:2 k=hour24 kk=hour24:2 m=minute mm=minute:2 s=second ss=second:2 sss=second:3 A=day_ms
  z=zone zz=zone zzz=zone zzzz=zone V=zone VV=zone v=zone vvvv=zone O=offset_gmt OOOO=offset_gmt Z=offset ZZ=offset ZZZ=offset ZZZZ=offset_gmt
  ZZZZZ=offset::Z X=offset:Zh XX=offset:Z XXX=offset::Z x=offset:h xx=offset xxx=offset::
]])
local moments = list([[
  YYYY=year:4 YY=year:2 Y=year M=month MM=month:2 MMM=month_name:3 MMMM=month_name Mo=month_th D=day DD=day:2 Do=day_th DDD=year_day DDDD=year_day:3
  d=weekday0 dd=weekday_name:2 ddd=weekday_name:3 dddd=weekday_name e=weekday0 E=weekday w=week ww=week:2 W=week WW=week:2 gg=week_year_us:2
  gggg=week_year_us:4 GG=week_year:2 GGGG=week_year:4 Q=quarter A=half a=half:l H=hour HH=hour:2 h=hour12 hh=hour12:2 k=hour24 kk=hour24:2
  m=minute mm=minute:2 s=second ss=second:2 sss=second:3 z=zone zz=zone Z=offset:: ZZ=offset X=unix x=unix_ms
]])
for n = 1, 9 do
  java[('S'):rep(n)], moments[('S'):rep(n)] = 'fraction:' .. n, 'fraction:' .. n
end
java.n, java.nnnnnnnnn = 'fraction:9', 'fraction:9'

-- joda-time took other letters for the year of the week, so YYYY is right there. logstash and druid use it
local joda = {}
for token, part in pairs(java) do
  joda[token] = part:gsub('^week_year_us', 'year')
end
for token, part in pairs(list('x=week_year xx=week_year:2 xxxx=week_year:4 ZZ=offset:: ZZZ=zone e=weekday')) do
  joda[token] = part
end

-- weeks always start on mondays there
local angular = {}
for token, part in pairs(java) do
  angular[token] = part:gsub('^week_year_us', 'week_year')
end

local dotnet = list([[
  y=year:2 yy=year:2 yyy=year:4 yyyy=year:4 M=month MM=month:2 MMM=month_name:3 MMMM=month_name d=day dd=day:2 ddd=weekday_name:3 dddd=weekday_name
  H=hour HH=hour:2 h=hour12 hh=hour12:2 m=minute mm=minute:2 s=second ss=second:2 sss=second:3 t=half:1 tt=half K=offset::Z z=offset:h zz=offset:h zzz=offset:: g=era gg=era
]])
for n = 1, 7 do
  dotnet[('f'):rep(n)], dotnet[('F'):rep(n)] = 'fraction:' .. n, 'fraction:' .. n
end

local strftime = list([[
  a=weekday_name:3 A=weekday_name b=month_name:3 h=month_name:3 B=month_name C=century d=day:2 e=day:_2 g=week_year:2 G=week_year:4 H=hour:2 I=hour12:2
  j=year_day:3 k=hour:_2 l=hour12:_2 m=month:2 M=minute:2 N=fraction:9 L=fraction:3 f=fraction:6 p=half P=half:l q=quarter s=unix Q=unix_ms S=second:2
  u=weekday w=weekday0 U=week_sunday:2 V=week:2 W=week_monday:2 y=year:2 Y=year:4 z=offset Z=zone n=newline t=tab %=percent
  D=%m/%d/%y F=%Y-%m-%d R=%H:%M T=%H:%M:%S X=%H:%M:%S r=%I:%M:%S_%p x=%m/%d/%y c=%a_%b_%e_%H:%M:%S_%Y v=%e-%b-%Y
]])
local chrono = vim.tbl_extend('force', strftime, { f = 'fraction:9' }) -- for rust
local mysql = list([[
  a=weekday_name:3 b=month_name:3 c=month D=day_th d=day:2 e=day f=fraction:6 H=hour:2 h=hour12:2 I=hour12:2 i=minute:2 j=year_day:3 k=hour l=hour12
  M=month_name m=month:2 p=half S=second:2 s=second:2 U=week_sunday:2 u=week_in_year:2 V=week_from_sunday:2 v=week:2 W=weekday_name w=weekday0 X=week_year_sunday:4 x=week_year:4
  Y=year:4 y=year:2 %=percent r=%h:%i:%s_%p T=%H:%i:%s
]])

local in_java = { year = 'yyyy', month = 'MM', day = 'dd', hour = 'HH', minute = 'mm', second = 'ss', fraction = 'SSS' }

---@type table<string, whatis.Dates>
M.families = {
  java = { tokens = java, quotes = "'", right = in_java },
  joda = { tokens = joda, quotes = "'", right = in_java },
  angular = { tokens = angular, quotes = "'", right = in_java },
  moment = {
    tokens = moments, quotes = '[]', escape = true,
    right = { year = 'YYYY', month = 'MM', day = 'DD', hour = 'HH', minute = 'mm', second = 'ss', fraction = 'SSS' },
  },
  dotnet = {
    tokens = dotnet, quotes = '\'"', escape = true,
    right = { year = 'yyyy', month = 'MM', day = 'dd', hour = 'HH', minute = 'mm', second = 'ss', fraction = 'fff' },
  },
  strftime = { tokens = strftime, percent = true, right = { year = '%Y', month = '%m', day = '%d', hour = '%H', minute = '%M', second = '%S' } },
  chrono = { tokens = chrono, percent = true, right = { year = '%Y', month = '%m', day = '%d', hour = '%H', minute = '%M', second = '%S' } },
  mysql = { tokens = mysql, percent = true, right = { year = '%Y', month = '%m', day = '%d', hour = '%H', minute = '%i', second = '%s' } },
  php = {
    tokens = list([[
      d=day:2 D=weekday_name:3 j=day l=weekday_name N=weekday S=nth w=weekday0 z=year_day0 W=week:2 F=month_name m=month:2 M=month_name:3 n=month
      t=month_days L=leap o=week_year:4 Y=year:4 y=year:2 a=half:l A=half g=hour12 G=hour h=hour12:2 H=hour:2 i=minute:2 s=second:2 u=fraction:6 v=fraction:3
      e=zone I=summer O=offset P=offset:: p=offset::Z T=zone Z=offset_seconds U=unix
    ]]),
    escape = true, right = { year = 'Y', month = 'm', day = 'd', hour = 'H', minute = 'i', second = 's', offset = 'P' },
  },
  -- postgres and oracle
  sql = {
    tokens = list([[
      YYYY=year:4 YYY=year YY=year:2 Y=year IYYY=week_year:4 IY=week_year:2 RR=year:2 RRRR=year:4 MM=month:2 MON=month_name:3u Mon=month_name:3 mon=month_name:3l
      MONTH=month_name:u Month=month_name month=month_name:l DD=day:2 DDD=year_day:3 D=weekday1 ID=weekday DY=weekday_name:3u Dy=weekday_name:3 dy=weekday_name:3l
      DAY=weekday_name:u Day=weekday_name day=weekday_name:l HH24=hour:2 HH12=hour12:2 HH=hour12:2 MI=minute:2 SS=second:2 SSSS=day_ms MS=fraction:3 US=fraction:6
      FF=fraction:6 FF3=fraction:3 FF6=fraction:6 FF9=fraction:9 AM=half PM=half am=half:l pm=half:l TZ=zone tz=zone:l OF=offset:h IW=week:2 WW=week:2 Q=quarter
      yyyy=year:4 yy=year:2 mm=month:2 dd=day:2 hh24=hour:2 hh12=hour12:2 hh=hour12:2 mi=minute:2 ss=second:2 ms=fraction:3 us=fraction:6
      FM=fill fm=fill TH=nth th=nth
    ]]),
    quotes = '"', right = { year = 'YYYY', month = 'MM', day = 'DD', hour = 'HH24', minute = 'MI', second = 'SS' },
  },
  go = {
    tokens = list([[
      2006=year:4 06=year:2 01=month:2 1=month Jan=month_name:3 January=month_name 02=day:2 _2=day:_2 2=day 002=year_day:3 Mon=weekday_name:3 Monday=weekday_name
      15=hour:2 03=hour12:2 3=hour12 04=minute:2 4=minute 05=second:2 5=second PM=half pm=half:l MST=zone -0700=offset -07:00=offset:: -07=offset:h
      Z0700=offset:Z Z07:00=offset::Z Z07=offset:Zh
    ]]),
    right = { year = '2006', month = '01', day = '02', hour = '15', minute = '04', second = '05' },
  },
}
for n = 1, 9 do
  for _, sign in ipairs({ '.', ',' }) do
    M.families.go.tokens[sign .. ('0'):rep(n)], M.families.go.tokens[sign .. ('9'):rep(n)] = 'point:' .. n, 'point:' .. n
  end
end
function parts.point(t, how)
  local digits, words = parts.fraction(t, how)
  return '.' .. digits, words
end
for _, family in pairs(M.families) do
  family.longest = 0
  for token in pairs(family.tokens) do
    family.longest = math.max(family.longest, #token)
  end
end

---@class whatis.DatePart
---@field source string
---@field name? string nothing if it's only text
---@field how? string
---@field text? string what the text is without its quotes
---@field made_of? string for %F and others that are short for more than one part

---@param text string
---@param family string
---@return whatis.DatePart[]
function M.read(text, family)
  local rules, out, i = M.families[family], {}, 1
  local function add(e, part, plain)
    local source = text:sub(i, e)
    i = e + 1
    if not part then
      local last = out[#out]
      if last and last.text and last.source == last.text and plain == source then
        last.source, last.text = last.source .. source, last.text .. source
      else
        out[#out + 1] = { source = source, text = plain or source }
      end
    elseif part:find('%', 1, true) and part ~= 'percent' then
      out[#out + 1] = { source = source, made_of = (part:gsub('_', ' ')) }
    else
      local name, how = part:match('^([^:]+):?(.*)$')
      out[#out + 1] = { source = source, name = name, how = how }
    end
  end
  while i <= #text do
    local c = text:sub(i, i)
    local quote = rules.quotes and rules.quotes:find(c, 1, true) and (rules.quotes == '[]' and ']' or c)
    local close = quote and c ~= ']' and text:find(quote, i + 1, true)
    if rules.percent and text:find('^\\ ', i) then
      add(i + 1, nil, ' ') -- in a shell script without quotes
    elseif rules.percent then
      local _, e, flags, digits, letter = text:find('^\\?%%([-_0^#:.EO]*)(%d*)([%a%%])', i)
      local part = e and rules.tokens[letter]
      if part and flags:find('[-#]') and not part:find('%%') then
        part = part:gsub(':_?%d$', '')
      elseif part and flags:find('_') then
        part = part:gsub(':(%d)$', ':_%1')
      elseif part and flags:find('%^') and part:find('name') then
        part = part .. (part:find(':') and 'u' or ':u')
      elseif part and flags:find(':') and letter == 'z' then
        part = 'offset::'
      elseif part and part:find('^fraction') and (digits ~= '' or flags:find('.', 1, true)) then
        part = (flags:find('.', 1, true) and 'point:' or 'fraction:') .. (digits ~= '' and digits:sub(1, 1) or part:match('%d'))
      end
      if part then
        add(e, part)
      else
        add(i, nil, c)
      end
    elseif close then
      local inside = text:sub(i + 1, close - 1)
      add(close, nil, inside == '' and c or inside)
    elseif rules.escape and c == '\\' then
      add(math.min(i + 1, #text), nil, text:sub(i + 1, i + 1))
    else
      local found
      for n = math.min(rules.longest, #text - i + 1), 1, -1 do
        local part = rules.tokens[text:sub(i, i + n - 1)]
        if part and not (part:find('^point') and text:find('^%d', i + n)) then
          found = true
          add(i + n - 1, part)
          break
        end
      end
      if not found then
        add(i, nil, c)
      end
    end
  end
  return out
end

-- what a program would write at time t
---@param text string
---@param family string
---@param t number unix seconds
---@param utc? boolean
---@return string
function M.write(text, family, t, utc)
  local now, out = moment(t, utc), {}
  for n, part in ipairs(M.read(text, family)) do
    out[n] = part.text or part.made_of and M.write(part.made_of, family, t, utc) or (parts[part.name](now, part.how))
  end
  return table.concat(out)
end

-- each part and what it is
---@param text string
---@param family string
---@param t number
---@param utc? boolean
---@return { [1]: string, [2]: string }[]
function M.rows(text, family, t, utc)
  local now, rows, seen = moment(t, utc), {}, {}
  for _, part in ipairs(M.read(text, family)) do
    local words
    if part.made_of then
      words = 'the same as ' .. part.made_of
    elseif part.name then
      words = select(2, parts[part.name](now, part.how))
    elseif part.source ~= part.text and part.text:find('%a') then
      words = part.text == 'Z' and 'only the letter Z, so the time has to be in utc' or 'only the text ' .. part.text
    end
    if words and not seen[part.source] then
      seen[part.source] = true
      rows[#rows + 1] = { part.source, words }
    end
  end
  return rows
end

---@class whatis.DateMistake
---@field text string
---@field s integer where the wrong piece is
---@field e integer
---@field instead? string what it should be
---@field certain? boolean whether nobody can want it like that

-- the first thing that's very likely wrong with a format
---@param text string
---@param family string
---@return whatis.DateMistake?
function M.mistake(text, family)
  local right, has, all, at = M.families[family].right, {}, {}, 1
  local dated -- whether there's a month next to a day or a year
  for _, part in ipairs(M.read(text, family)) do
    for _, piece in ipairs(part.made_of and M.read(part.made_of, family) or { part }) do
      if piece.name then
        all[#all + 1] = { name = piece.name, how = piece.how, source = piece.source, s = at, e = at + #part.source - 1, inside = part.made_of ~= nil }
        has[piece.name] = (has[piece.name] or 0) + 1
      end
    end
    at = at + #part.source
  end
  local month, day, clock = has.month or has.month_name, has.day or has.day_th, has.minute or has.second
  for n, part in ipairs(all) do
    for _, near in ipairs({ all[n - 1] or {}, all[n + 1] or {} }) do
      dated = dated or part.name == 'month' and not part.inside and (near.name == 'day' or near.name == 'year')
    end
  end

  ---@param part table
  ---@param words string with a %s for the piece, and one for the right one
  ---@param instead? string
  ---@param certain? boolean
  local function wrong(part, words, instead, certain)
    if instead and #part.source < #instead and part.source == part.source:sub(1, 1):rep(#part.source) then
      instead = instead:sub(1, #part.source) -- YY is yy, and D is d
    end
    return {
      text = words:format(part.source, instead), s = part.s, e = part.e, instead = not part.inside and instead or nil, certain = certain and not part.inside,
    }
  end

  for n, part in ipairs(all) do
    local before, after = all[n - 1] or {}, all[n + 1] or {}
    local name = part.name
    if name == 'month' and (before.name or ''):find('^hour') and after.name ~= 'day' and after.name ~= 'year' then
      return wrong(part, '%s is the month. the minute is %s', right.minute, true)
    elseif name == 'minute' and (before.name == 'year' or before.name == 'day' or after.name == 'year' or after.name == 'day')
      and not (before.name or ''):find('^hour') and before.name ~= 'second' and not dated then
      return wrong(part, '%s is the minute. the month is %s', right.month, true)
    elseif name == 'minute' and before.name == 'minute' and not has.second then
      return wrong(part, '%s is there twice. the second is %s', right.second, true)
    elseif name == 'second' and part.how == '3' then
      return wrong(part, '%s is the second again. the thousandths are %s', right.fraction, true)
    elseif name:find('^week_year') and month and not has.week then
      -- weeks start on sundays or mondays in java, depending on where you are
      local off = name == 'week_year_us' and '2026-12-28 can turn into 2027-12-28' or '2027-01-01 turns into 2026-01-01'
      return wrong(part, '%s is the year that the week belongs to, so ' .. off .. '. the year is %s', right.year, true)
    elseif name == 'year_day' and month and not day then
      return wrong(part, '%s is the day of the year. the day of the month is %s', right.day, true)
    elseif (name == 'weekday0' or name == 'weekday_name' and part.how == '2') and has.month and not day then
      return wrong(part, '%s is the day of the week. the day of the month is %s', right.day, has.year ~= nil)
    elseif name == 'offset_seconds' and clock then
      return wrong(part, '%s is in seconds, like -28800. %s is like -08:00', right.offset)
    elseif name == 'day' and before.name == 'year' and after.name == 'month' then
      return wrong(part, 'this writes the day before the month, right after the year')
    end
  end
  if (has.hour12 or has.hour11) and clock and not has.half then
    for _, part in ipairs(all) do
      if part.name == 'hour12' or part.name == 'hour11' then
        return wrong(part, '%s starts again at noon, so nobody can tell morning from evening. %s goes to 23', right.hour)
      end
    end
  end
end

---@param text string
---@param family string
---@return string?
function M.careful(text, family)
  local found = M.mistake(text, family)
  return found and found.text
end

return M
