local M = {}

M.weekdays = { [0] = 'sunday', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday' }

local floor = math.floor

-- days since 1970-01-01 for a gregorian date
function M.days(y, m, d)
  if m <= 2 then
    y = y - 1
  end
  local era = floor(y / 400)
  local yoe = y - era * 400
  local doy = floor((153 * (m + (m > 2 and -3 or 9)) + 2) / 5) + d - 1
  return era * 146097 + yoe * 365 + floor(yoe / 4) - floor(yoe / 100) + doy - 719468
end

-- the other way around: year, month and day for a number of days since 1970-01-01
function M.date(days)
  local z = days + 719468
  local era = floor(z / 146097)
  local doe = z - era * 146097
  local yoe = floor((doe - floor(doe / 1460) + floor(doe / 36524) - floor(doe / 146096)) / 365)
  local doy = doe - (365 * yoe + floor(yoe / 4) - floor(yoe / 100))
  local mp = floor((5 * doy + 2) / 153)
  local m = mp + (mp < 10 and 3 or -9)
  return yoe + era * 400 + (m <= 2 and 1 or 0), m, doy - floor((153 * mp + 2) / 5) + 1
end

-- 0 is sunday
function M.weekday(days)
  return (days + 4) % 7
end

function M.month_length(y, m)
  if m == 12 then
    return 31
  end
  return M.days(y, m + 1, 1) - M.days(y, m, 1)
end

function M.valid(y, m, d)
  return m >= 1 and m <= 12 and d >= 1 and d <= M.month_length(y, m)
end

function M.utc(y, m, d, h, min, s)
  return M.days(y, m, d) * 86400 + (h or 0) * 3600 + (min or 0) * 60 + (s or 0)
end

-- seconds between utc and this machine's clock at time t
function M.offset(t)
  local l = os.date('*t', math.max(floor(t), 0))
  return M.utc(l.year, l.month, l.day, l.hour, l.min, l.sec) - math.max(floor(t), 0)
end

-- a local date and time as unix seconds
function M.from_local(y, m, d, h, min, s)
  local t = M.utc(y, m, d, h, min, s)
  return t - M.offset(t - M.offset(t)) -- twice, because the offset at t itself can be from the other side of a clock change
end

local function zone(offset)
  local a = math.abs(offset)
  return ('%s%02d:%02d'):format(offset < 0 and '-' or '+', floor(a / 3600), floor(a % 3600 / 60))
end

---@param t number unix seconds
---@param opts? { utc?: boolean, frac?: string, weekday?: boolean }
function M.format(t, opts)
  opts = opts or {}
  local offset = opts.utc and 0 or M.offset(t)
  local l = floor(t) + offset
  local days = floor(l / 86400)
  local y, m, d = M.date(days)
  local s = l % 86400
  local text = ('%04d-%02d-%02d %02d:%02d:%02d%s %s'):format(
    y,
    m,
    d,
    floor(s / 3600),
    floor(s % 3600 / 60),
    s % 60,
    opts.frac and opts.frac ~= '' and ('.' .. opts.frac) or '',
    opts.utc and 'UTC' or zone(offset)
  )
  if opts.weekday == false then
    return text
  end
  return M.weekdays[M.weekday(days)]:sub(1, 3) .. ' ' .. text
end

local function plural(n, unit)
  return ('%.0f %s%s'):format(n, unit, n == 1 and '' or 's')
end
M.plural = plural

-- every unit that isn't zero: 90061 is "1 day 1 hour 1 minute 1 second"
function M.exact(s)
  local out = {}
  for _, u in ipairs({ { 86400, 'day' }, { 3600, 'hour' }, { 60, 'minute' }, { 1, 'second' } }) do
    local n = floor(s / u[1])
    if n > 0 then
      out[#out + 1] = plural(n, u[2])
      s = s - n * u[1]
    end
  end
  return #out > 0 and table.concat(out, ' ') or '0 seconds'
end

-- rough on purpose: nobody needs the minutes of something 8 months ago
function M.span(s)
  s = floor(s)
  local days = floor(s / 86400)
  if s < 60 then
    return plural(s, 'second')
  elseif s < 3600 then
    return plural(floor(s / 60), 'minute')
  elseif days < 3 then
    return (M.exact(s - s % (days > 0 and 3600 or 60)))
  elseif days < 60 then
    return plural(days, 'day')
  elseif days < 730 then
    local n = floor(days / 30.44 + 0.5)
    return n % 12 == 0 and plural(n / 12, 'year') or plural(n, 'month')
  end
  return (('%.1f'):format(days / 365.25):gsub('%.0$', '')) .. ' years'
end

function M.relative(t, now)
  local diff = floor(t) - floor(now)
  if diff == 0 then
    return 'right now'
  end
  return diff > 0 and ('in ' .. M.span(diff)) or (M.span(-diff) .. ' ago')
end

return M
