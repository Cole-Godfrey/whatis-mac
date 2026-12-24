local cron = require('whatis.cron')
local time = require('whatis.time')

local floor = math.floor

-- these run cron in utc. anything else most likely uses the clock of the machine
local github = '%.github[/\\]workflows[/\\]'
local utc_paths = { github, 'vercel%.json$', 'wrangler%.toml$', 'wrangler%.jsonc?$' }

-- unless the line before or after it in a github workflow says otherwise
local function named_zone(ctx)
  if ctx.path:find(github) then
    local lines = ctx.lines()
    for i, line in ipairs(lines) do
      if line == ctx.line then
        return ((lines[i - 1] or '') .. '\n' .. (lines[i + 1] or '')):match('timezone:%s*["\']?([%w/_+-]+)')
      end
    end
  end
end

local function next_runs(spec, ctx, in_utc)
  local utc = in_utc or vim.iter(utc_paths):any(function(p)
    return ctx.path:find(p) ~= nil
  end)
  local rows = {}
  local l = ctx.now + (utc and 0 or time.offset(ctx.now))
  for i, run in ipairs(cron.next(spec, floor(l / 86400), floor(l % 86400 / 60), 3)) do
    local y, m, d = time.date(run.days)
    local h, min = floor(run.minute / 60), run.minute % 60
    local t = utc and time.utc(y, m, d, h, min) or time.from_local(y, m, d, h, min)
    local day = time.weekdays[time.weekday(run.days)]:sub(1, 3)
    rows[i] = {
      i > 1 and '' or utc and 'next (utc)' or 'next',
      ('%s %04d-%02d-%02d %02d:%02d, %s'):format(day, y, m, d, h, min, time.relative(t, ctx.now)),
    }
  end
  return #rows > 0 and rows or { { 'next', 'never, that date does not exist' } }
end

---@type whatis.Kind[]
return {
  {
    name = 'cron',
    rank = 0,
    find = function(line, init, ctx)
      return cron.find(line, init, ctx.asked or ctx.ft == 'crontab' or ctx.lower:find('cron', 1, true) ~= nil)
    end,
    explain = function(text, ctx)
      local aws = text:match('^cron%((.*)%)$')
      local how, where = cron.reader(aws or text, ctx)
      if where == 'apscheduler' then -- its weekdays start with 0 for monday
        text = text:gsub('%S+$', function(days)
          return (days:gsub('(/?)(%d)', function(step, n) return step == '' and tostring(tonumber(n) + 1) or nil end))
        end)
      end
      local spec = cron.parse(aws or text, aws ~= nil, how)
      local words = spec and cron.describe(spec)
      if not spec or not words then
        return
      end
      local rows = { { 'runs', words } }
      for _, f in ipairs({ { spec.minute, 'hour' }, { spec.hour, 'day' }, { spec.dom, 'month' } }) do
        if f[1] and f[1].too_big then
          rows[#rows + 1] = { 'careful', ("%s starts over every %s, so it's the same as %d"):format(f[1].too_big, f[2], f[1].list[1]) }
        end
      end
      local meant = cron.meant(spec)
      if meant then
        rows[#rows + 1] = { 'careful', 'it runs when either the day or the weekday fits. ' .. (cron.only(text, spec, meant, how)) }
      elseif where == 'apscheduler' and text:find('%d$') then
        rows[#rows + 1] = { 'careful', "0 is monday for apscheduler, and it's sunday everywhere else" }
      end
      local zone = named_zone(ctx)
      if zone and zone:lower() ~= 'utc' then
        rows[#rows + 1] = { 'clock', 'the one of ' .. zone }
      elseif not spec.reboot then
        vim.list_extend(rows, next_runs(spec, ctx, aws ~= nil))
      end
      return { title = 'cron schedule', short = words, rows = rows }
    end,
  },
  {
    name = 'cron',
    rank = 0,
    find = function(_, init, ctx)
      for _, setting in ipairs({ 'oncalendar["\']?%s*[:=]%s*["\']?()[%w*][%w*:., /_-]*()', 'on%-calendar[= ]["\']?()[%w*][%w*:., /_-]*()' }) do
        local s, e = ctx.lower:match(setting, init)
        if s then
          return s, e - 1
        end
      end
      -- 12:30 on its own is only a time
      if ctx.asked and init == 1 and (ctx.line:find('%.%.') or ctx.line:find('%*%-%*') or ctx.line:find('^%a%a%a[%a,]* %d+:%d')) then
        return 1, #ctx.line
      end
    end,
    explain = function(text, ctx)
      local spec, zone = cron.systemd(text)
      local words = spec and cron.describe(spec)
      if not spec or not words then
        return
      end
      local rows = { { 'runs', words } }
      local utc = zone and zone:lower() == 'utc'
      if zone and not utc then
        rows[2] = { 'clock', 'the one of ' .. zone }
      else
        vim.list_extend(rows, next_runs(spec, ctx, utc))
      end
      return { title = 'systemd timer', short = words, rows = rows }
    end,
  },
}
