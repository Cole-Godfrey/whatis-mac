-- what windows writes into its logs: crash codes, blue screens, logons, events, account flags and who may do what
local codes = require('whatis.codes')
local time = require('whatis.time')
local util = require('whatis.util')

local lists = {} ---@type table<string, table<number|string, { [1]: string, [2]: string? }>>
local decimal = { logon = true, reasons = true, events = true, system = true, sysmon = true, account = true, audit = true, kinds = true, device = true, start = true }
local unnamed = { events = true, system = true, sysmon = true, encryption = true, audit = true, kinds = true, device = true, options = true, files = true, processes = true, phases = true, steps = true, start = true }

-- a list by its numbers. each entry has what it means and the name windows has for it
local function list(topic)
  if not lists[topic] then
    local all = {}
    for line in require('whatis.windows')[topic]:gmatch('[^\n]+') do
      local key, text = line:match('^(%S+) (.+)$')
      local name
      if not unnamed[topic] then
        name, text = text:match('^(%S+) (.+)$')
      end
      all[tonumber(key, decimal[topic] and 10 or 16) or key] = { text, name ~= '-' and name or nil }
    end
    lists[topic] = all
  end
  return lists[topic]
end

-- lists whose keys are letters
local function letters(topic)
  if not lists[topic] then
    local all = {}
    for key, text in require('whatis.windows')[topic]:gmatch('(%S+) ([^\n]+)') do
      all[key] = { text }
    end
    lists[topic] = all
  end
  return lists[topic]
end

---@return whatis.Answer
local function answer(title, short, ...)
  return { title = title, short = short, rows = vim.list_extend({ { 'means', short } }, { ... }) }
end

local function entry(title, topic, number)
  local found = list(topic)[number]
  return found and answer(title, found[1], found[2] and { 'name', found[2] } or nil)
end

-- the names of all bits that are set, and what's left over
local function bits(topic, number)
  local names, all = {}, {}
  for bit in pairs(list(topic)) do
    all[#all + 1] = bit
  end
  table.sort(all)
  for _, bit in ipairs(all) do
    if number % (bit * 2) >= bit then
      names[#names + 1] = list(topic)[bit][1]
      number = number - bit
    end
  end
  return names, number
end

-- 0xc0000005, 0xffffffffc0000005, -1073741819 and 3221225477 are the same number

local parts = {
  { 0x80240000, 0x8024ffff, 'windows update' }, { 0x800f0800, 0x800f0fff, 'windows update or dism' }, { 0xc1900000, 0xc190ffff, 'the upgrade to a new windows' },
  { 0xc0040000, 0xc004ffff, 'activating windows or office' }, { 0x80130000, 0x8013ffff, '.net' }, { 0x8a150000, 0x8a15ffff, 'winget' }, { 0x80090000, 0x8009ffff, 'encryption or certificates' },
  { 0x800b0000, 0x800b0fff, 'checking a signature or certificate' }, { 0x80100000, 0x801000ff, 'smart cards' }, { 0x80310000, 0x8031ffff, 'bitlocker' }, { 0x80370000, 0x8037ffff, 'hyper-v or wsl' },
  { 0x887a0000, 0x887affff, 'the graphics card (dxgi)' }, { 0x88760000, 0x8876ffff, 'the graphics card (direct3d 9)' }, { 0x80320000, 0x8032ffff, 'the firewall' },
}

local crashed = { 'stop code', 'stop: 0x', 'bug ?check', 'blue ?screen', 'bsod', 'whocrashed', 'minidump' }

local exits = { 'exit', 'crash', 'exception', 'hresult', 'ntstatus' }

local function code(text, ctx, _, e)
  local n = tonumber(text)
  if ctx.line:find('^%.%d', e + 1) then
    return
  end
  if text:find('^0[xX][fF][fF][fF][fF][fF][fF][fF][fF]%x%x%x%x%x%x%x%x$') then
    n = tonumber(text:sub(11), 16)
  elseif text:find('^c%x+$') then
    n = tonumber(text, 16)
  elseif n and n < 0 then
    n = n + 4294967296
  end
  if not n or n < 0x40000000 or n > 4294967295 or text:find('^%-21474836') and not util.mentions(ctx, exits) then
    return -- the smallest numbers of 32 bits are mostly just that
  end
  local blue = n > 0x10000000 and util.mentions(ctx, crashed) and entry('blue screen of windows', 'bugs', n)
  local found = blue or entry('windows error', 'status', n) or entry('windows error', 'hresult', n) or entry('error of windows update', 'update', n)
    or entry('error from activating windows', 'activation', n) or n >= 0x80000000 and entry('scheduled task in windows', 'task', n)
  if not found and n > 0x80190064 and n < 0x80190258 then
    found = answer('windows error', 'a server answered with the http status ' .. n - 0x80190000)
  elseif not found then
    for _, part in ipairs(parts) do
      if n >= part[1] and n <= part[2] and text:find('^[-0]') then
        found = answer('windows error', 'an error of ' .. part[3])
        found.rank = 2
      end
    end
  end
  if found then
    found.rows[#found.rows + 1] = text:find('^0') and { 'also written as', ('%.0f'):format(n - 4294967296) } or text:find('^c') and nil or { 'hex', ('0x%08x'):format(n) }
  end
  return found
end

local numbers = {
  name = 'windows',
  find = util.patterns('%f[%w]0[xX]%x%x%x%x%x%x%x%x%f[^%w]', '%f[%w]0[xX][fF][fF][fF][fF][fF][fF][fF][fF]%x%x%x%x%x%x%x%x%f[^%w]', '%f[%w]c0000%x%x%x%f[^%w]',
    '%f[%w-]%-%d%d%d%d%d%d%d%d%d%d?%f[^%w]', '%f[%w.]3[23]%d%d%d%d%d%d%d%d%f[^%w]'),
  explain = code,
}

-- 0x0000007E only is a blue screen next to words that say so
local function blue(text)
  local n = tonumber(text, text:find('^0[xX]') and 16 or 10)
  return n and entry('blue screen of windows', 'bugs', n)
end

-- events

local logs = { 'eventid', 'event id', 'eventcode', 'event%.code', 'winlog', 'sysmon', 'get%-winevent', 'logname', 'windows', 'security' }
local system_words = { 'windows', 'kernel%-power', 'application error', 'service control manager', 'bugcheck', 'user32', 'event ?viewer', 'eventlog', 'event log', 'powershell', 'schannel', 'distributedcom', 'dcom', 'defender', 'msiinstaller', 'get%-winevent', 'logname', 'wevtutil', '<event' }

local function event(text, ctx)
  local n = tonumber(text)
  if util.has(ctx, { 'sysmon' }) or ctx.path:lower():find('sysmon') then
    return entry('event of sysmon', 'sysmon', n)
  end
  local found = entry('event in the security log of windows', 'events', n)
  if found then
    found.rank = not util.mentions(ctx, logs) and 2 or nil
    return found
  end
  found = entry('event in the logs of windows', 'system', n) or n < 30 and entry('event of sysmon', 'sysmon', n) or nil
  -- the event viewer copies "Event ID:      1000" as a line of its own
  if found and (n < 30 or not util.mentions(ctx, system_words) and not ctx.line:find('^[%s>*#-]*[Ee]vent ID:?%s*%d+[%s:*]*$')) then
    found.rank = 2
  end
  return found
end

-- EventCode IN (4624, 4625)
local several = {
  name = 'windows',
  find = function(line, init, ctx)
    if util.has(ctx, { 'event', 'filterhashtable' }) then
      while true do
        local s, e = line:find('%f[%w]%d%d%d%d%f[^%w.]', init)
        if not s then
          return
        end
        local back = ctx.lower:sub(1, s - 1)
        if back:find('event[%s_.]?[ci][od]d?e?["\']?%s*!?%a*[%s:~=]*[%(%[{][%d%s,"\']*$') or back:find('[{;%s]id%s*=%s*[@(]*[%d%s]+,[%d%s,]*$') then
          return s, e
        end
        init = e + 1
      end
    end
  end,
  explain = event,
}

local function logged(text)
  local n = tonumber(text:match('%d+'))
  if n >= 2048 and n < 2112 then
    local flag, on = list('audit')[2 ^ ((n - 2048) % 32)], n >= 2080
    if n == 2048 or n == 2080 then
      return answer('from the security log of windows', on and 'the account was turned off' or 'the account was turned on')
    end
    return flag and answer('from the security log of windows', (on and 'now set: ' or 'no longer set: ') .. flag[1])
  end
  return entry('from the security log of windows', 'reasons', n)
end

local function reason(text)
  local found = logged(text)
  if found then
    found.rank = 0 -- %%23 is also how urls write a #
  end
  return found
end

local function logon(text)
  return entry('logon type of windows', 'logon', tonumber(text))
end

-- kerberos

local function kerberos(text)
  return entry('kerberos error', 'kerberos', tonumber(text))
end

local function encryption(text)
  return entry('encryption of a kerberos ticket', 'encryption', tonumber(text))
end

local function flags(title, topic, nothing)
  return function(text)
    local n = tonumber(text)
    local names = bits(topic, n < 0 and n + 4294967296 or n)
    local found = { title = title, short = #names > 0 and table.concat(names, ', ') or nothing, rows = {} }
    if not found.short then
      return
    end
    for i, name in ipairs(names) do
      found.rows[i] = { i == 1 and 'means' or 'and', name }
    end
    if #names == 0 then
      found.rows[1] = { 'means', nothing }
    end
    return found
  end
end

local supported = {
  [1] = 'des-cbc-crc, long broken', [2] = 'des-cbc-md5, long broken', [4] = 'rc4, weak', [8] = 'aes-128', [16] = 'aes-256', [32] = 'aes keys for the session, even when the ticket uses rc4',
}
local function etypes(text)
  local n, names = tonumber(text), {}
  if n == 0 then
    return answer('encryption that an account supports', "nothing is set, so the domain controller uses its default")
  end
  for _, bit in ipairs({ 1, 2, 4, 8, 16, 32 }) do
    names[#names + 1] = n % (bit * 2) >= bit and supported[bit] or nil
  end
  return #names > 0 and answer('encryption that an account supports', table.concat(names, ', ')) or nil
end

-- what a program may do with a file or another program

local all_rights = { files = { [0x1f01ff] = 'everything', [0x1301bf] = 'change, but not its permissions', [0x1200a9] = 'read and run', [0x120089] = 'read', [0x120116] = 'write' },
  processes = { [0x1fffff] = 'everything', [0x1f0fff] = 'everything', [0x1f3fff] = 'everything' } }

local function rights(topic, number)
  local names, rest = bits(topic, number)
  return all_rights[topic][number] or (#names > 0 and rest == 0) and table.concat(names, ', ') or nil
end

local function mask(text, ctx)
  local n = tonumber(text)
  local words = rights('files', n)
  if not words then
    return
  end
  local found = answer('access rights in windows', words)
  if n == 0x100 or n == 0x20 or n == 0x10 or util.has(ctx, { 'directory' }) then
    local other = ({ [0x100] = 'use a special right, like copying all passwords (dcsync)', [0x20] = 'write values', [0x10] = 'read values' })[n]
    found.rows[2] = other and { 'in active directory', other } or nil
  end
  return found
end

local function granted(text)
  local words = rights('processes', tonumber(text))
  return words and answer('what a program may do with another one', words)
end

-- active directory. its times count steps of 100 nanoseconds since 1601

local never = {
  pwdlastset = 'the user has to pick a new password at the next logon', accountexpires = 'the account is valid forever', lockouttime = "the account isn't locked",
  badpasswordtime = 'nobody typed a wrong password yet, at least on this domain controller', lastlogon = 'nobody logged on yet, at least on this domain controller', lastlogoff = 'nobody wrote it down, windows never does',
}
local stamps = {
  pwdlastset = 'the password was set', lastlogon = 'the last logon, on the domain controller that was asked', lastlogontimestamp = 'the last logon, up to 14 days old',
  accountexpires = 'the account is valid until then', lockouttime = 'the account was locked', badpasswordtime = 'the last wrong password, on the domain controller that was asked',
}

local function filetime(text, name)
  if text == '9223372036854775807' or text == '0' then
    local found = answer('time in windows', (text == '0' or name == 'accountexpires') and never[name] or 'never')
    found.rank = 0 -- it's also the largest 64-bit number, but that says less
    return found
  end
  local t = tonumber(text:sub(1, -8)) - 11644473600
  local rows = util.moment(t, { now = os.time() })
  if stamps[name] then
    table.insert(rows, 1, { 'means', stamps[name] })
  end
  return { title = 'time in windows', short = time.format(t, { utc = true, weekday = false }), rows = rows }
end

-- .net counts the same steps since the year 1
local function ticks(text)
  local t = tonumber(text:sub(1, -8)) - 62135596800
  return { title = 'time in .net (ticks)', short = time.format(t, { utc = true, weekday = false }), rows = util.moment(t, { now = os.time() }) }
end

local function stamp(text, ctx, s)
  local name = (ctx.lower:sub(1, s - 1):match('([%a-]+)[^%a]*$') or ''):gsub('^.*%-', '')
  if #text < 17 and not (text == '0' and never[name]) then
    return
  end
  local found = filetime(text, name)
  if text ~= '0' and text ~= '9223372036854775807' then
    found.rows = util.moment(tonumber(text:sub(1, -8)) - 11644473600, ctx)
    if stamps[name] then
      table.insert(found.rows, 1, { 'means', stamps[name] })
    end
  end
  return found
end

local function span(text)
  if text == '-9223372036854775808' then
    local found = answer('duration in windows', 'forever')
    found.rank = 0
    return found
  end
  local minutes = -tonumber(text) / 600000000
  local words = minutes % 1440 == 0 and ('%.0f day'):format(minutes / 1440) or minutes % 60 == 0 and ('%d hour'):format(minutes / 60)
    or ('%.4g minute'):format(minutes)
  return answer('duration in windows', words .. (words:find('^1 ') and '' or 's'), { 'counts', 'steps of 100 nanoseconds, with a minus' })
end

local function group(text)
  local n = tonumber(text)
  n = n < 0 and n + 4294967296 or n
  local scope = n % 16
  local where = scope >= 8 and 'universal, for the whole forest' or scope >= 4 and 'local, for permissions in this domain' or scope >= 2 and 'global, for users of this domain' or nil
  return where and answer('group in active directory', where, { 'used for', n >= 2147483648 and 'permissions (security group)' or 'emails (distribution group)' }) or nil
end

local function main_group(text)
  local words = codes.windows_users[tonumber(text)]
  return words and answer('group in active directory', words)
end

-- the numbers of userAccountControl, also in a search like (userAccountControl:1.2.840.113556.1.4.803:=2)
local function account(title)
  local all = flags(title, 'account')
  return function(text)
    local found, n = all(text), tonumber(text)
    if found then
      for i, row in ipairs(found.rows) do
        row[1] = i == 1 and 'flags' or ''
      end
      if n % 4 < 2 and n % 1024 >= 512 then
        found.short = n == 512 and 'a normal user, turned on' or found.short
      end
    end
    return found
  end
end

-- registry

local function dword(text, ctx, s)
  local n = tonumber(text, 16)
  if ctx.lower:sub(1, s - 1):find('^%s*"start"=') and list('start')[n] then
    return entry('service in windows', 'start', n)
  end
  return { title = 'number in the registry', short = ('%.0f'):format(n), rows = { { 'decimal', ('%.0f'):format(n) } } }
end

local roots
local function registry(text)
  if not roots then
    roots = {}
    for short, long, words in require('whatis.windows').roots:gmatch('(%S+) (%S+) ([^\n]+)') do
      roots[short] = answer('registry of windows', words, { 'short for', long })
      roots[long] = answer('registry of windows', words, { 'short', short })
    end
  end
  local value = letters('values')[text]
  return roots[text] or value and answer('type in the registry', value[1]) or nil
end

-- installers and robocopy. exit codes above 255 only exist on windows

local before = {}
for word in ('code status rc exitcode errorlevel lastexitcode exit eq ne ge gt le lt geq leq equ neq gtr lss'):gmatch('%S+') do
  before[word] = true
end

local installs = { 'msi', 'install', 'setup', 'mainenginethread', 'choco', 'winget' }
local after_these = { returned = true, returning = true, returns = true, error = true, result = true, failed = true, with = true }

local function installer(text, ctx, s)
  local n, word = tonumber(text), ctx.lower:sub(1, s - 1):match('(%a+)[^%w]*$') or ''
  if n < 1601 or n > 1654 and n ~= 3010 and n ~= 3011 or not (before[word] or after_these[word] and util.mentions(ctx, installs)) or ctx.line:find('^%.%d', s + 4) then
    return
  end
  local found = require('whatis.errors').windows[n]
  local name, words = (found or ''):match('^(%S+) (.+)$')
  return name and answer('exit code of an installer', words, { 'name', name }) or nil
end

-- "Error 1722. There is a problem with this Windows Installer package." and "Note: 1: 2203 2: " in the log
local tells = { 'install', 'msi', 'setup', 'product:', 'package', 'could not', 'sufficient privileges', 'administrator', 'ing to file:', 'ing from file:' }
local function message(text, ctx, s)
  local found = letters('messages')[text]
  return found and util.mentions(ctx, tells) and (ctx.line:find('^[.:] ', s + 4) or util.has(ctx, { 'msi', '1: ' .. text })) and answer('message of an installer', found[1]) or nil
end

-- robocopy writes ERROR 32 (0x00000020)
local function with_hex(text)
  local n, hex = text:match('^(%d+) %(0[xX](%x+)%)$')
  local name, words = (tonumber(n) == tonumber(hex, 16) and require('whatis.errors').windows[tonumber(n)] or ''):match('^(%S+) (.+)$')
  return name and answer('windows error', words, { 'name', name }) or nil
end

local copied = {
  { 16, 'nothing was copied, because of something like a wrong path or a missing permission' }, { 8, "some files couldn't be copied" }, { 1, 'files were copied' },
  { 2, "the target has files that the source doesn't have" }, { 4, 'a file in one place is a folder in the other' },
}
local function robocopy(text, ctx, s)
  local n, words = tonumber(text), {}
  local typed = ctx.typed and ctx.lower:find('^robocopy %d+$')
  if n > 31 or ctx.lower:find('robocopy', 1, true) > s or not typed and not before[ctx.lower:sub(1, s - 1):match('(%a+)[^%w]*$') or ''] then
    return
  end
  for _, bit in ipairs(copied) do
    if n % (bit[1] * 2) >= bit[1] then
      words[#words + 1] = bit[2]
    end
  end
  return answer('exit code of robocopy', n == 0 and 'there was nothing to copy' or table.concat(words, ', '), { 'in short', n < 8 and 'it worked, everything below 8 is fine' or 'it failed, that starts at 8' })
end

local function device(text, ctx)
  if util.has(ctx, { 'device', 'driver', 'hardware', 'windows' }) or ctx.line:find('^%(Code %d+%)$') or ctx.asked then
    return entry('device in windows', 'device', tonumber(text))
  end
end

local iis_words = { 'http error', 'iis', 'ancm', 'internet information', 'sub ?status', 'web%.config', 'asp%.net' }
local function iis(text, ctx)
  local found = letters('iis')[text]
  if found then
    found = answer('error of iis', found[1])
    found.rank = not util.mentions(ctx, iis_words) and 2 or nil
    return found
  end
end

local function start(text)
  return entry('service in windows', 'start', tonumber(text))
end

-- "Path"=hex(2):25,00,53,00 is text in utf-16, and hex(b) a number with 64 bits
local function bytes(text)
  local sort, all = text:match('^hex%(?(%w?)%)?:'), {}
  for two in text:match(':(.*)'):gmatch('%x%x?') do
    all[#all + 1] = tonumber(two, 16)
  end
  if sort == 'b' and #all == 8 then
    local hex = ''
    for i = 8, 1, -1 do
      hex = hex .. ('%02x'):format(all[i])
    end
    return { title = 'number in the registry', short = '0x' .. hex, rows = { { 'hex', '0x' .. hex }, { 'decimal', util.commas(util.to_decimal(hex, 16)) } } }
  end
  local out = {}
  for i = 1, #all - 1, sort ~= '' and 2 or 1 do
    if sort ~= '' and all[i + 1] ~= 0 or all[i] > 126 then
      return
    end
    out[#out + 1] = all[i] == 0 and '\n' or string.char(all[i])
  end
  local words = table.concat(out):gsub('\n+$', ''):gsub('\n', ', ')
  return #words > 2 and not words:find('[%z\1-\31]') and { title = 'text in the registry', short = words, rows = { { 'text', words } } } or nil
end

-- of a program that crashed. newer builds have a hash there
local function built(text)
  local t = assert(tonumber(text))
  if t < 800000000 or t > os.time() + 86400 then
    return answer('from a crash report of windows', "a number made from the program itself, it isn't a time")
  end
  return { title = 'from a crash report of windows', short = time.format(t, { utc = true, weekday = false }), rows = { { 'means', 'when the program was built' }, { 'utc', time.format(t, { utc = true }) } } }
end

local function task(text)
  return entry('scheduled task in windows', 'task', tonumber(text))
end

-- 0xC1900101 - 0x20017
local function phase(text)
  local first, last = text:match('^0[xX](%x)%x*(%x%x)$')
  local where, what = list('phases')[tonumber(first, 16)], list('steps')[tonumber(last, 16)]
  if where then
    return answer('when the upgrade of windows failed', where[1] .. (what and ', while ' .. what[1] or ''))
  end
end

local gap = '["\'`%*%s:=>(~]+'
local times = { 'pwdlastset', 'lastlogon', 'lastlogoff', 'accountexpires', 'lockouttime', 'badpasswordtime', 'filetime', 'pwdexpirationtime', 'passwordexpirationtime', 'passwordexpirytime' }
local spans = { 'pwdage', 'lockoutduration', 'lockoutobservationwindow', 'lockoutthreshold' }

local find, explain = util.after({
  { { 'event' }, 'event[%s_.-]?id' .. gap .. '()%d+()%.?%f[^%w.]', event },
  { { 'eventid ' }, '<eventid [^>]*>()%d+()<', event },
  { { 'eventcode', 'event.code' }, 'event%.?code' .. gap .. '()%d+()%.?%f[^%w.]', event },
  { { 'get-winevent', 'filterhashtable', 'logname' }, '%f[%w]id' .. gap .. '()%d+()%.?%f[^%w.]', event },
  { { 'event' }, '%f[%w]events? ()[1457]%d%d%d()%.?%f[^%w.]', event },
  { { 'kernel-power' }, 'kernel%-power[^%w]+()41()%.?%f[^%w.]', event },
  { { '%%' }, '%f[%%]()%%%%%d%d%d%d()%f[^%w]', reason },
  { { 'logon' }, 'logon[%s_-]?type' .. gap .. '()%d%d?()%.?%f[^%w.]', logon },
  { { 'failure code', 'failurecode', 'failure_code', 'result code', 'resultcode' }, '[fr][ae][is]%a+[%s_]?code' .. gap .. '()0x%x%x?()%f[^%w]', kerberos },
  { { 'encryption' }, 'encryption[%s_]?type' .. gap .. '()0x%x+()%f[^%w]', encryption },
  { { 'ticket' }, 'ticket[%s_]?options' .. gap .. '()0x%x+()%f[^%w]', flags('options of a kerberos ticket', 'options') },
  { { 'uac value' }, 'uac value' .. gap .. '()0x%x+()%f[^%w]', flags('account flags in the security log of windows', 'audit', 'nothing is set') },
  { { 'accountcontrol' }, 'accountcontrol' .. gap .. '()%d+()%.?%f[^%w.]', account('account flags in active directory') },
  { { 'accountcontrol' }, 'accountcontrol' .. gap .. '()0x%x+()%f[^%w]', account('account flags in active directory') },
  { { 'accountcontrol:' }, 'accountcontrol:1%.2%.840%.113556%.1%.4%.80[34]:=()%d+()', account('looks for accounts with') },
  { { 'supportedencryptiontypes' }, 'supportedencryptiontypes' .. gap .. '()%d+()%.?%f[^%w.]', etypes },
  { { 'supportedencryptiontypes' }, 'supportedencryptiontypes' .. gap .. '()0x%x+()%.?%f[^%w.]', etypes },
  { { 'accounttype' }, 'samaccounttype' .. gap .. '()%d+()%.?%f[^%w.]', function(text)
    return entry('account in active directory', 'kinds', tonumber(text))
  end },
  { { 'grouptype' }, 'grouptype' .. gap .. '()%-?%d+()%.?%f[^%w.]', group },
  { { 'primarygroup' }, 'primarygroup[_]?id' .. gap .. '()%d+()%.?%f[^%w.]', main_group },
  { { 'admincount' }, 'admincount' .. gap .. '()1()%.?%f[^%w.]', function()
    return answer('account in active directory', 'it is or was in a protected group like domain admins, so windows resets its permissions every hour')
  end },
  { times, '%f[%d]()%d+()%.?%f[^%w.]', stamp },
  { { 'ticks' }, '%f[%d]()6[34]%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d()%.?%f[^%w.]', ticks },
  { spans, '[eny]' .. gap .. '()%-%d+()%.?%f[^%w.]', span },
  { { 'access mask', 'accessmask', 'access_mask' }, 'access[%s_]?mask' .. gap .. '()0x%x+()%f[^%w]', mask },
  { { 'grantedaccess' }, 'grantedaccess' .. gap .. '()0x%x+()%f[^%w]', granted },
  { { 'dword' }, 'dword:()%x%x?%x?%x?%x?%x?%x?%x?()%f[^%w]', dword },
  { { 'result' }, 'last[%s_]?[rt]?[ua]?[ns]?k?[%s_]?result' .. gap .. '()0x%x+()%f[^%w]', task },
  { { 'result' }, 'last[%s_]?[rt]?[ua]?[ns]?k?[%s_]?result' .. gap .. '()%d+()%.?%f[^%w.]', task },
  { { '0x4130' }, '%f[%w]()0x4130[0-6]()%f[^%w]', task },
  { { '(code' }, '%(code ()%d%d?()%)', device },
  { { 'return value 3' }, 'return value ()3()%.?%s*$', function()
    return answer('log of a windows installer', 'this step failed. the lines above say why')
  end },
  { { '16', '301' }, '%f[%w-]()[13][60][0-6]%d()%f[^%w]', installer },
  { { 'error ' }, '%f[%w]error ()[12]%d%d%d()%.?%f[^%w.]', message },
  { { 'note: 1: ' }, 'note: 1: ()[12]%d%d%d()%f[%D]', message },
  { { 'error ' }, '%f[%w]error ()%d+ %(0x%x+%)()', with_hex },
  { { 'http', 'error', 'iis', 'ancm' }, '%f[%w.]()[45]0%d%.%d%d?()%.?%f[^%w.]', iis },
  { { '/v start', '-name start', '-name "start"', "-name 'start'" }, '/v start .-/d "?()[0-4]()%f[^%w]', start },
  { { '-name' }, '%-name ["\']?start["\']? .-%-value ()[0-4]()%f[^%w]', start },
  { { 'hex(', 'hex:' }, '"%s*=%s*()hex%(?%w?%)?:[%x,]+()', bytes },
  { { 'robocopy' }, '%f[%w-]()%d%d?()%.?%f[^%w.]', robocopy },
  { { '0xc1900' }, '0xc1900%x%x%x%s*%-%s*()0x[1-5]%x%x%x%x()%f[^%w]', phase },
  { { 'stop' }, 'stop[%s%a]*[`%*%s:=(]+()0x%x+()%f[^%w]', blue },
  { { '0x' }, '%f[%w]()0x%x+()%f[^%w]', function(text, ctx) -- 0x0000003b (SYSTEM_SERVICE_EXCEPTION)
    local found = #text < 11 and blue(text)
    return found and found.rows[2] and ctx.line:find(found.rows[2][2], 1, true) and found or nil
  end },
  { { 'bugcheck', 'bug check', 'bug_check' }, 'bug[%s_]?check[%s_]?c?o?d?e?[%a%s]*' .. gap .. '()0x%x+()%f[^%w]', blue },
  { { ', 0x' }, '%f[%w]()0x0?0?0?0?0?%x?%x%x() ?%(0x%x+, ?0x%x+, ?0x%x+, ?0x%x+', blue }, -- 0x00000139 (0x3, 0x0, 0x0, 0x0)
  { { 'time stamp: 0x' }, 'time stamp: ()0x%x+()%f[^%w]', built },
  { { 'bugcheckcode' }, 'bugcheckcode' .. gap .. '()%d+()%.?%f[^%w.]', blue },
  { { '_' }, '^()[%l_%d]+ %(%x+%)()%s*$', function(text)
    local name, number = text:match('^(%S+) %((%x+)%)')
    local found = entry('blue screen of windows', 'bugs', tonumber(number, 16))
    return found and found.rows[2] and found.rows[2][2] == name and found or nil
  end },
})

-- access rules like D:(A;OICI;FA;;;BA) and BUILTIN\Users:(OI)(CI)(RX)

-- CCLCSW to what each of the pairs means
local function pairs_of(text, topic, other)
  local names = {}
  for two in text:gmatch('%u%u') do
    local found = letters(topic)[two] or letters(other)[two]
    if not found then
      return
    end
    names[#names + 1] = found[1]
  end
  return names
end

-- OICI and (OI)(CI) say what a rule of a folder does to the things inside of it
---@return string? nil when there's something else in it
local function inherit(text)
  local has = {}
  for flag in text:gmatch('%u%u?') do
    has[flag] = true
    if not ({ OI = true, CI = true, IO = true, NP = true, ID = true, I = true, SA = true, FA = true })[flag] then
      return
    end
  end
  local what = has.OI and has.CI and 'files and folders' or has.OI and 'files' or has.CI and 'folders'
  local words = {}
  words[1] = what and (has.IO and 'only for ' or 'also for ') .. what .. ' inside' .. (has.NP and ', one level deep' or '') or nil
  words[#words + 1] = (has.ID or has.I) and 'comes from the folder above' or nil
  return table.concat(words, ', ')
end

-- what the id of a right, a property or a kind of object stands for
local function known(id)
  local ids = require('whatis.uuids').other
  local _, e = ids:find(#id == 36 and '\n' .. id:lower() .. ' ' or '\0', 1, true)
  return e and ids:match('^[^\n]*', e + 1)
end

local function rule(text, line)
  local sort, flag, right, guid, guid2, who, rest = text:match('^%((%u%u?);(%u*);([%w]*);([%x%-]*);([%x%-]*);([%w%-]+)(.*)%)$')
  local verb = sort and letters('sddl_types')[sort]
  local where = verb and inherit(flag)
  if not where then
    return
  end
  local topic = (guid ~= '' or guid2 ~= '' or sort == 'OA' or line:find(';[%x]+%-[%x%-]+;')) and 'sddl_directory' or 'sddl_service'
  local names = right:find('^0x') and { rights('files', tonumber(right)) or right } or pairs_of(right, 'sddl_rights', topic)
  local listed = letters('sddl_users')[who]
  local user = listed and listed[1] or util.sid(who) or who
  if not names then
    return
  end
  local special, only = known(guid), known(guid2)
  local everything = right:find('CC') and right:find('DC') and right:find('RP') and right:find('WP') and right:find('SD') and right:find('WD') and right:find('WO')
  local words = everything and 'everything' or table.concat(names, ', ')
  words = words .. (special and ': ' .. special or '') .. (only and ', only for ' .. only or '')
  if verb[1] == 'is logged' then
    words = 'logged' .. (flag:find('SA') and flag:find('FA') and '' or flag:find('SA') and ' when it works' or flag:find('FA') and ' when it fails' or '') .. ': ' .. words
  elseif verb[1] ~= 'may' and sort ~= 'ML' then
    words = verb[1] .. ': ' .. words
  end
  return sort == 'ML' and 'integrity' or user, (sort == 'ML' and user:gsub(' integrity level', '') .. ', ' or '') .. words .. (where ~= '' and ' (' .. where .. ')' or '') .. (rest:find('^;%(') and ', only if ' .. rest:sub(2) or '')
end

local sddl = {
  name = 'windows',
  find = function(line, init)
    local s = line:find('%(%u%u?;%u*;%w*;[%x%-]*;[%x%-]*;[%w%-]+', init)
    if not s then
      return
    end
    -- O:BAG:SYD:PAI in front of it
    local head = line:sub(init, s - 1):match('%f[%w]([OGDS]:[%w:%-]*)$') or ''
    local e = s - 1
    while true do
      local _, last = line:find('^%b()', e + 1)
      if not last then
        local _, sacl = line:find('^S:%u*%f[(]', e + 1)
        if not sacl then
          return s - #head, e
        end
        e = sacl
      else
        e = last
      end
    end
  end,
  explain = function(text)
    local rows, first = {}, nil
    local owner, main = text:match('O:([%w%-]-)[GDS]:'), text:match('G:([%w%-]-)[DS]:')
    for _, pair in ipairs({ { 'owner', owner }, { 'group', main } }) do
      local user = pair[2] and letters('sddl_users')[pair[2]]
      if pair[2] and pair[2] ~= '' then
        rows[#rows + 1] = { pair[1], user and user[1] or util.sid(pair[2]) or pair[2] }
      end
    end
    if text:find('D:%u*P') then
      rows[#rows + 1] = { 'from above', "doesn't take over the rules of the folder above" }
    end
    for part in text:gmatch('%b()') do
      local label, words = rule(part, text)
      if label then
        rows[#rows + 1] = { label, words }
        first = first or label .. ': ' .. words
      end
    end
    return first and { title = 'access rules in windows (sddl)', short = first, rows = rows } or nil
  end,
}

local function icacls_words(text)
  local flags, may, no = '', {}, false
  for part in text:gmatch('[^()]+') do
    for word in part:gmatch('[^,]+') do
      local right = letters('icacls')[word:upper()]
      if part == word and ({ OI = true, CI = true, IO = true, NP = true, I = true })[word] then
        flags = flags .. word .. ' '
      elseif word:upper() == 'DENY' then
        no = true
      elseif right then
        may[#may + 1] = right[1]
      else
        return
      end
    end
  end
  local where = inherit(flags)
  return #may > 0 and (no and 'may not: ' or '') .. table.concat(may, ', ') .. (where ~= '' and ' (' .. where .. ')' or '') or nil
end

local icacls = {
  name = 'windows',
  find = util.patterns('%f[(]%(%u%u?%)[%(%)%u,]*%f[^%(%)%u,]', '%f[(]%(DENY%)[%(%)%u,]+%f[^%(%)%u,]', '%f[^:]%u%u?%f[^%w]'),
  explain = function(text, ctx, s)
    local back = ctx.line:sub(1, s - 1)
    if not back:find('[%w"\'%*$]:$') or not text:find('^%(') and not util.has(ctx, { 'icacls', 'cacls' }) then
      return
    end
    local words = icacls_words(text)
    return words and answer('access rule in windows (icacls)', words)
  end,
}

local privilege = {
  name = 'windows',
  find = util.patterns('%f[%w]Se%u%a+Privilege%f[^%w]', '%f[%w]Se%u%a+LogonRight%f[^%w]'),
  explain = function(text)
    local found = letters('rights')[text]
    return found and answer('right in windows', found[1])
  end,
}

local in_registry = {
  name = 'registry',
  find = util.patterns('%f[%w]HK%u%u?%u?%f[^%w]', '%f[%w]HKEY_%u+_?%u*%f[^%w_]', '%f[%w_]REG_%u+_?%u*%f[^%w_]'),
  explain = registry,
}

-- a number of the security log, or a time, without words around it
local alone = {
  name = 'windows',
  rank = 2,
  find = function(line, _, ctx)
    if ctx.asked and (line:find('^%d%d%d%d$') or line:find('^1[23]%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d$') or line:find('^0[xX]00000%x%x%x$') or line:find('^0[xX]1%x%x%x%x%x$') or line:find('^6[34]%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d$')) then
      return 1, #line
    end
  end,
  explain = function(text)
    if text:find('^6') and #text == 18 then
      return ticks(text)
    elseif #text == 18 then
      return filetime(text)
    elseif text:find('^0[xX]0') then
      return blue(text)
    elseif text:find('^0') then
      local words = all_rights.files[tonumber(text)]
      return words and answer('access rights in windows', words)
    end
    return entry('event in the security log of windows', 'events', tonumber(text))
  end,
}

---@type whatis.Kind[]
return { { name = 'windows', find = find, explain = explain }, numbers, several, sddl, icacls, privilege, in_registry, alone }
