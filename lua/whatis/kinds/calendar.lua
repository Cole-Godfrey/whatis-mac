-- RRULE:FREQ=WEEKLY;BYDAY=MO, rate(5 minutes) and time zones like CET-1CEST,M3.5.0,M10.5.0/3 or Europe/Berlin
local util = require('whatis.util')

local loaded
local function calendar()
  loaded = loaded or require('whatis.calendar')
  return loaded
end

local repeats = {
  name = 'cron',
  rank = 0,
  find = function(line, init)
    if not line:find('FREQ=', init, true) and not line:find('freq=', init, true) then
      return
    end
    -- the parts can be in any order, like INTERVAL=2;FREQ=DAILY
    local at = init
    while true do
      local s, e = line:find('%f[%a]%a+=[%w,+:-]+[;%w=,+:-]*', at)
      if not s then
        return
      elseif line:sub(s, e):upper():find('%f[%a]FREQ=%u+LY%f[^%u]') then
        while line:sub(e, e):find('[;,:=]') do
          e = e - 1
        end
        return s, e
      end
      at = e + 1
    end
  end,
  explain = function(text)
    local words, rows = calendar().repeats(text)
    return words and { title = 'calendar rule', short = words, rows = rows } or nil
  end,
}

local rate = {
  name = 'cron',
  rank = 0,
  find = util.patterns('%f[%w]rate%(%s*%d+%s+%a+%s*%)'),
  explain = function(text)
    local n, unit = text:match('(%d+)%s+(%a+)')
    local one = unit:gsub('s$', '')
    n = tonumber(n)
    if n < 1 or one ~= 'minute' and one ~= 'hour' and one ~= 'day' then
      return
    end
    local words = n == 1 and 'every ' .. one or ('every %d %ss'):format(n, one)
    local wrong = n == 1 and unit ~= one or n > 1 and unit == one
    return {
      title = 'schedule (aws)',
      short = words,
      rows = { { 'runs', words }, wrong and { 'careful', ("aws doesn't take this one, it has to be rate(%d %s)"):format(n, n == 1 and one or one .. 's') } or nil },
    }
  end,
}

local find_zone, explain_zone = util.all_at_once(function(ctx)
  local found, line, init = {}, ctx.line, 1
  local function add(s, e)
    local answer = calendar().about_zone(line:sub(s, e), ctx.now)
    found[#found + 1] = answer and { s = s, e = e, answer = answer } or nil
  end
  -- first the rules, because the names in front of them could be anything
  while line:find(',[MJ]%d', init) do
    local s, e = line:find(',[MJ]%d[%d.]*/?[+-]?[%d:]*,[MJ]%d[%d.]*/?[+-]?[%d:]*', init)
    if not s then
      break
    end
    local names = line:sub(math.max(s - 40, 1), s - 1):match('[%a<][%w<>+:-]*$')
    if names then
      add(s - #names, e)
    end
    init = e + 1
  end
  -- TZ=JST-9 has none, so only the name in front of it says what it is
  if #found == 0 and line:find('TZ', 1, true) then
    local s, e = line:match('%f[%w_]TZ["\']?%s*[=:,]%s*["\']?():?[%a<][%w<>+:-]*%d()')
    if s then
      add(s, e - 1)
    end
  end
  return found
end)

local places
local function place(name)
  if not places then
    places = {}
    for rule, names in require('whatis.zones'):gmatch('(%S+) ([^\n]+)') do
      for old, sign, new in names:gmatch('([^%s=!]+)([=!]?)(%S*)') do
        places[old:lower()] = { name = old, rule = rule, old = sign, new = new }
      end
    end
  end
  return places[name:lower()]
end

local regions = {}
for name in ('africa america antarctica arctic asia atlantic australia brazil canada chile etc europe indian mexico pacific us'):gmatch('%a+') do
  regions[name] = true
end

local zone_name = {
  name = 'time zone',
  rank = 0,
  find = function(line, init, ctx)
    while true do
      local s, e = line:find('%f[%w]%a+/%a[%w_+/-]*', init)
      if not s then
        return
      end
      if regions[line:match('^%a+', s):lower()] then
        while line:sub(e, e):find('[/_+-]') do
          e = e - 1
        end
        local found = place(line:sub(s, e))
        if found and (found.name == line:sub(s, e) or ctx.asked) then
          return s, e
        end
      end
      init = line:find('/', s, true) + 1
    end
  end,
  explain = function(text, ctx)
    local found = place(text)
    local answer = found and calendar().about_zone(found.rule, ctx.now, true)
    if not answer then
      return
    end
    for i, row in ipairs(answer.rows) do
      if row[1] == 'now' then
        table.insert(answer.rows, 1, table.remove(answer.rows, i))
      end
    end
    local sign, hours = text:match('^%a+/%a+([+-])(%d+)$')
    if found.old == '!' then
      answer.rows[#answer.rows + 1] = { 'careful', ('an old name for %s. debian 13 and ubuntu 24.04 only have it in the package tzdata-legacy'):format(found.new) }
    elseif found.old == '=' then
      answer.rows[#answer.rows + 1] = { 'newer name', found.new }
    elseif sign and hours ~= '0' then
      answer.rows[#answer.rows + 1] = { 'careful', ('the sign is the wrong way around in these names, this is %s hour%s %s utc'):format(hours, hours == '1' and '' or 's', sign == '+' and 'behind' or 'ahead of') }
    end
    return answer
  end,
}

---@type whatis.Kind[]
return { repeats, rate, { name = 'time zone', rank = 0, find = find_zone, explain = explain_zone }, zone_name }
