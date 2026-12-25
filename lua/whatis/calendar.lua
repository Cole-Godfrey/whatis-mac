-- repeating events in calendars (RRULE:FREQ=WEEKLY;BYDAY=MO) and time zones the way posix writes them (CET-1CEST,M3.5.0,M10.5.0/3)
local time = require('whatis.time')

local M = {}
local floor = math.floor

local months = { 'january', 'february', 'march', 'april', 'may', 'june', 'july', 'august', 'september', 'october', 'november', 'december' }
local week = { MO = 1, TU = 2, WE = 3, TH = 4, FR = 5, SA = 6, SU = 7 }
local units = { SECONDLY = 'second', MINUTELY = 'minute', HOURLY = 'hour', DAILY = 'day', WEEKLY = 'week', MONTHLY = 'month', YEARLY = 'year' }
local small = { 'first', 'second', 'third', 'fourth', 'fifth' }

local function join(list, word)
  if #list < 2 then
    return list[1] or ''
  end
  return table.concat(list, ', ', 1, #list - 1) .. (' %s '):format(word or 'and') .. list[#list]
end

local function nth(n)
  if n < 0 then
    return n == -1 and 'last' or ('%s to last'):format(small[-n] or -n .. 'th')
  end
  local tens = n % 100
  return small[n] or n .. ((tens < 11 or tens > 13) and ({ 'st', 'nd', 'rd' })[n % 10] or 'th')
end

-- 1,2,3,5 with a name for each one is "one to three and five"
local function runs(list, name)
  local out, i = {}, 1
  while i <= #list do
    local j = i
    while list[j + 1] == list[j] + 1 do
      j = j + 1
    end
    if j - i >= 2 then
      out[#out + 1] = name(list[i]) .. ' to ' .. name(list[j])
    else
      for k = i, j do
        out[#out + 1] = name(list[k])
      end
    end
    i = j + 1
  end
  return join(out)
end

local function numbers(text, lo, hi)
  local list = {}
  for part in ((text or '') .. ','):gmatch('([^,]*),') do
    local n = part:find('^[+-]?%d+$') and tonumber((part:gsub('^%+', '')))
    if not n or n < lo or n > hi then
      return
    end
    list[#list + 1] = n
  end
  table.sort(list)
  return list
end

local function weekday(n)
  return time.weekdays[n % 7]
end

-- MO,WE and 1MO,-1FR
local function days_of(text)
  local plain, numbered = {}, {}
  for part in (text == '' and '' or text .. ','):gmatch('([^,]*),') do
    local n, day = part:match('^([+-]?%d*)(%u%u)$')
    if not week[day] then
      return
    elseif n == '' then
      plain[#plain + 1] = week[day]
    elseif not tonumber((n:gsub('^%+', ''))) or tonumber((n:gsub('^%+', ''))) == 0 then
      return
    else
      numbered[#numbered + 1] = ('the %s %s'):format(nth(tonumber((n:gsub('^%+', '')))), weekday(week[day]))
    end
  end
  table.sort(plain)
  return plain, numbered
end

local function until_words(text)
  local y, m, d, h, min = text:match('^(%d%d%d%d)(%d%d)(%d%d)T?(%d?%d?)(%d?%d?)')
  if not y then
    y, m, d = text:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)')
  end
  if not y or not time.valid(tonumber(y), tonumber(m), tonumber(d)) then
    return
  end
  local clock = h and h ~= '' and h .. min ~= '0000' and (' %s:%s%s'):format(h, min ~= '' and min or '00', text:find('Z$') and ' UTC' or '') or ''
  return ('%s-%s-%s%s'):format(y, m, d, clock)
end

-- which days of a month or year, "on the last friday" or "on december 25"
local function which_days(r, unit)
  local on, inside, only = {}, nil, nil
  local plain, numbered = days_of(r.BYDAY or '')
  if not plain or not numbered then
    return
  end
  local list = r.BYMONTH and numbers(r.BYMONTH, 1, 12)
  local dates = r.BYMONTHDAY and numbers(r.BYMONTHDAY, -31, 31)
  local places = r.BYSETPOS and numbers(r.BYSETPOS, -366, 366)
  if r.BYMONTH and not list or r.BYMONTHDAY and not dates or r.BYSETPOS and not places then
    return
  end
  local month = list and runs(list, function(n)
    return months[n]
  end)
  if #plain > 0 and places then
    local names = #plain == 7 and 'day' or #plain == 5 and plain[5] == 5 and 'workday' or join(vim.tbl_map(weekday, plain), 'or')
    on[1] = 'on the ' .. join(vim.tbl_map(nth, places)) .. ' ' .. names
  elseif #plain == 7 then
    on[1] = unit ~= 'day' and 'on every day' or nil
  elseif #plain > 0 then
    local names = runs(plain, weekday)
    on[1] = (unit == 'month' or unit == 'year') and not dates and not r.BYWEEKNO and 'on every ' .. names or names:find(' to ') and ', ' .. names or 'on ' .. names
  elseif #numbered > 0 then
    on[1] = 'on ' .. join(numbered)
  end
  if dates then
    local positive, other = {}, {}
    for _, n in ipairs(dates) do
      if n > 0 then
        positive[#positive + 1] = n
      elseif n < 0 then
        other[#other + 1] = ('the %s day'):format(nth(n))
      end
    end
    local words = #positive > 0 and { (#positive > 1 and 'days ' or 'day ') .. runs(positive, tostring) } or {}
    vim.list_extend(words, other)
    if #on > 0 then
      only = ', but only on ' .. join(words, 'or')
    elseif list and #list == 1 and #positive == 1 and #other == 0 then
      on[1], inside = ('on %s %d'):format(months[list[1]], positive[1]), true
    else
      on[1] = 'on ' .. join(words)
    end
  end
  if r.BYYEARDAY then
    local n = numbers(r.BYYEARDAY, -366, 366)
    if not n then
      return
    end
    on[#on + 1] = ('on day%s %s of the year'):format(#n > 1 and 's' or '', runs(n, tostring))
  end
  if r.BYWEEKNO then
    local n = numbers(r.BYWEEKNO, -53, 53)
    if not n then
      return
    end
    on[#on + 1] = ('in week %s'):format(runs(n, tostring))
  end
  if month and not inside then
    on[#on + 1] = 'in ' .. month
  end
  return table.concat(on, ' ') .. (only or ''), dates, #numbered > 0
end

local function at(r)
  local hours, minutes = r.BYHOUR and numbers(r.BYHOUR, 0, 23), r.BYMINUTE and numbers(r.BYMINUTE, 0, 59)
  if r.BYHOUR and not hours or r.BYMINUTE and not minutes then
    return
  end
  local out = {}
  for _, h in ipairs(hours or {}) do
    for _, m in ipairs(minutes or {}) do
      out[#out + 1] = ('%02d:%02d'):format(h, m)
    end
  end
  if #out > 0 and #out <= 8 then
    return ' at ' .. join(out)
  elseif hours then
    return (' in the %s that %s with %s'):format(#hours > 1 and 'hours' or 'hour', #hours > 1 and 'start' or 'starts', runs(hours, function(h)
      return ('%02d'):format(h)
    end)) .. (minutes and ', at ' .. join(vim.tbl_map(function(m)
      return (':%02d'):format(m)
    end, minutes)) or '')
  end
  return minutes and ' at ' .. join(vim.tbl_map(function(m)
    return (':%02d'):format(m)
  end, minutes)) or ''
end

-- FREQ=MONTHLY;BYDAY=-1FR is every month on the last friday
---@param text string
---@return string? words
---@return { [1]: string, [2]: string }[]? rows
function M.repeats(text)
  local r = {}
  for key, value in text:upper():gmatch('(%u+)=([^;%s]+)') do
    r[key] = value
  end
  local unit, n = units[r.FREQ], tonumber(r.INTERVAL or 1)
  if not unit or not n or n < 1 or r.COUNT and not tonumber(r.COUNT) then
    return
  end
  local words = n == 1 and 'every ' .. unit or ('every %d %ss'):format(n, unit)
  local on, dates, numbered = which_days(r, unit)
  local clock = at(r)
  if not on or not clock then
    return
  end
  if unit == 'day' and n == 1 and (on:find('^on %a+day') or on:find('^, ')) and not on:find('only') then
    words = 'every week' -- each day, but only mondays
  end
  words = words .. (on ~= '' and not on:find('^,') and ' ' or '') .. on .. clock
  local last = r.UNTIL and until_words(r.UNTIL)
  if r.UNTIL and not last then
    return
  end
  words = words .. (r.COUNT and (tonumber(r.COUNT) == 1 and ', but only once' or (', %d times'):format(r.COUNT)) or '') .. (last and ', until ' .. last or '')
  local rows = { { 'repeats', words } }
  if on == '' and not (unit == 'day' or unit == 'hour' or unit == 'minute' or unit == 'second') then
    rows[#rows + 1] = { 'which day', 'the same as the first one (DTSTART)' }
  elseif on:find('^in ') and (unit == 'month' or unit == 'year') and not r.BYWEEKNO then
    rows[#rows + 1] = { 'which day', 'the same as the first one (DTSTART)' }
  end
  if unit == 'week' and n > 1 and r.WKST and week[r.WKST] then
    rows[#rows + 1] = { 'weeks start', 'on ' .. weekday(week[r.WKST]) }
  end
  if r.COUNT and r.UNTIL then
    rows[#rows + 1] = { 'careful', 'only one of COUNT and UNTIL is allowed' }
  end
  if numbered and unit ~= 'month' and unit ~= 'year' then
    rows[#rows + 1] = { 'careful', 'a number in front of a day only works with MONTHLY and YEARLY' }
  end
  if unit == 'month' and dates and dates[#dates] > 28 and not r.BYMONTH then
    rows[#rows + 1] = { 'careful', ('months without a day %d are left out. -1 is always the last day'):format(dates[#dates]) }
  end
  return words, rows
end

local function offset_of(text)
  local sign, h, rest = text:match('^([+-]?)(%d%d?%d?)(.*)$')
  if not h then
    return nil, text
  end
  local m, after = rest:match('^:(%d%d)(.*)$')
  rest = after or rest
  local s, last = rest:match('^:(%d%d)(.*)$')
  rest = last or rest
  local n = tonumber(h) * 3600 + (tonumber(m) or 0) * 60 + (tonumber(s) or 0)
  return sign == '-' and -n or n, rest
end

local function name_of(text)
  local name, rest = text:match('^<([%w+-]+)>(.*)$')
  if not name then
    name, rest = text:match('^(%a%a%a+)(.*)$')
  end
  return name, rest or text
end

-- ,M3.5.0/2 is the last sunday in march at 02:00
local function change(text)
  local rule = { time = 7200 }
  local m, w, d, rest = text:match('^,M(%d%d?)%.(%d)%.(%d)(.*)$')
  if m then
    rule.month, rule.week, rule.day = tonumber(m), tonumber(w), tonumber(d)
    if rule.month < 1 or rule.month > 12 or rule.week < 1 or rule.week > 5 or rule.day > 6 then
      return
    end
  else
    local j
    j, d, rest = text:match('^,(J?)(%d%d?%d?)(.*)$')
    if not d or tonumber(d) > 365 or j == 'J' and d == '0' then
      return
    end
    rule.at, rule.julian = tonumber(d), j == 'J'
  end
  if rest:find('^/') then
    rule.time, rest = offset_of(rest:sub(2))
  end
  return rule.time and rule, rest
end

-- the rule as seconds since 1970, in the clock of the place
local function when(rule, y)
  if rule.at then
    local leap = time.month_length(y, 2) == 29
    return (time.days(y, 1, 1) + (rule.julian and rule.at - ((leap and rule.at >= 60) and 0 or 1) or rule.at)) * 86400 + rule.time
  end
  local first = time.days(y, rule.month, 1)
  local day = first + (rule.day - time.weekday(first)) % 7 + (rule.week - 1) * 7
  if day >= first + time.month_length(y, rule.month) then
    day = day - 7
  end
  return day * 86400 + rule.time
end

local function rule_words(rule)
  local day
  if rule.at then
    local list = time.days(rule.julian and 2027 or 2028, 1, 1) + rule.at - (rule.julian and 1 or 0)
    local _, m, d = time.date(list)
    day = ('%s %d'):format(months[m], d)
  else
    day = ('the %s %s in %s'):format(rule.week == 5 and 'last' or small[rule.week], time.weekdays[rule.day], months[rule.month])
  end
  local shift, t = floor(rule.time / 86400), rule.time % 86400
  local clock = ('%02d:%02d'):format(floor(t / 3600), floor(t % 3600 / 60))
  if shift ~= 0 then
    local n = math.abs(shift)
    return ('%s%s %s %s'):format(clock, n == 1 and ' on the day' or (', %d days'):format(n), shift > 0 and 'after' or 'before', day)
  end
  return ('%s at %s'):format(day, clock)
end

---@class whatis.Zone
---@field std { name: string, offset: integer }
---@field dst? { name: string, offset: integer }
---@field first? table the rule for when dst starts
---@field last? table
---@field guessed? boolean there were no rules

---@param text string
---@return whatis.Zone?
function M.zone(text)
  local name, rest = name_of(text)
  if not name then
    return
  end
  local offset
  offset, rest = offset_of(rest)
  if not offset or math.abs(offset) > 24 * 3600 then
    return
  end
  local zone = { std = { name = name, offset = -offset } }
  if rest == '' then
    return zone
  end
  name, rest = name_of(rest)
  if not name then
    return
  end
  zone.dst = { name = name, offset = -offset + 3600 }
  if rest:find('^[%d+-]') then
    offset, rest = offset_of(rest)
    if not offset then
      return
    end
    zone.dst.offset = -offset
  end
  if rest == '' then
    zone.guessed, rest = true, ',M3.2.0,M11.1.0'
  end
  zone.first, rest = change(rest)
  if not zone.first then
    return
  end
  zone.last, rest = change(rest)
  return zone.last and rest == '' and zone or nil
end

-- what the clock there does at time t, and when it changes next
---@param zone whatis.Zone
---@param t number unix time
---@return { name: string, offset: integer } now
---@return integer? next unix time of the next change
---@return { name: string, offset: integer }? after what it changes to
function M.clock(zone, t)
  if not zone.dst then
    return zone.std
  end
  local y = time.date(floor(t / 86400))
  local list = {}
  for year = y - 1, y + 1 do
    list[#list + 1] = { when(zone.first, year) - zone.std.offset, zone.dst }
    list[#list + 1] = { when(zone.last, year) - zone.dst.offset, zone.std }
  end
  table.sort(list, function(a, b)
    return a[1] < b[1]
  end)
  local now = zone.std
  for _, row in ipairs(list) do
    if row[1] > t then
      return now, row[1], row[2]
    end
    now = row[2]
  end
  return now
end

local function with_day(t)
  return (time.format(t, { utc = true }):gsub(' UTC$', ''):gsub(':00$', ''))
end

local function offset_words(seconds)
  local n = math.abs(seconds)
  return ('%s%02d:%02d'):format(seconds < 0 and '-' or '+', floor(n / 3600), floor(n % 3600 / 60))
end

-- places without a short name for their clock have <+07> there
local function called(clock)
  return clock.name:find('^[+-]') and '' or ', called ' .. clock.name
end

---@param text string
---@param t integer unix time
---@param place? boolean somebody asked about Europe/Berlin and not about the rule
---@return whatis.Answer?
function M.about_zone(text, t, place)
  local zone = M.zone(text)
  if not zone then
    return
  end
  local std, dst = zone.std, zone.dst
  local now, change_at, after = M.clock(zone, t)
  local short, rows = offset_words(std.offset), {}
  if dst then
    local label = dst.offset > std.offset and 'in summer' or 'in winter'
    short = ('%s, %s %s'):format(short, label, offset_words(dst.offset))
    rows[1] = { 'offset', ('%s from utc%s'):format(offset_words(std.offset), called(std)) }
    rows[2] = { label, offset_words(dst.offset) .. called(dst) }
    rows[3] = { 'from', rule_words(zone.first) }
    rows[4] = { 'to', rule_words(zone.last) }
  else
    rows[1] = { 'offset', ('%s from utc all year%s'):format(offset_words(std.offset), called(std)) }
  end
  rows[#rows + 1] = { 'now', with_day(t + now.offset) .. ' there' }
  if change_at and after then
    rows[#rows + 1] = { 'next change', ('%s, then the clock shows %s'):format(with_day(change_at + now.offset), with_day(change_at + after.offset):match('%d%d:%d%d')) }
  end
  if zone.guessed then
    rows[#rows + 1] = { 'careful', "it doesn't say when summer starts, so most systems take the dates of the us" }
  end
  if std.offset ~= 0 and not place then
    local sign = text:match('^<[^>]*>([+-]?)') or text:match('^%a+([+-]?)')
    rows[#rows + 1] = { 'careful', ('the sign is the other way around here. %s means %s utc'):format(sign == '' and 'no sign' or sign, std.offset > 0 and 'ahead of' or 'behind') }
  end
  return { title = 'time zone', short = short, rows = rows }
end

return M
