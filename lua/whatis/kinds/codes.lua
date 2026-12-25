local util = require('whatis.util')

local floor = math.floor

local data
local function list(name)
  data = data or require('whatis.codes')
  return data[name]
end

---@return whatis.Answer?
local function answer(title, words, more, label)
  if words then
    return { title = title, short = words, rows = { { label or 'means', words }, more } }
  end
end

local function kind(name, rules, rank)
  local find, explain = util.after(rules)
  return { name = name, rank = rank, find = find, explain = explain }
end

-- what new code compares e.key with instead
local names = {
  [8] = 'Backspace', [9] = 'Tab', [13] = 'Enter', [16] = 'Shift', [17] = 'Control', [18] = 'Alt', [27] = 'Escape',
  [32] = ' ', [33] = 'PageUp', [34] = 'PageDown', [35] = 'End', [36] = 'Home', [37] = 'ArrowLeft', [38] = 'ArrowUp',
  [39] = 'ArrowRight', [40] = 'ArrowDown', [46] = 'Delete',
}

local function key(text, ctx)
  local n = tonumber(text)
  local ext = ctx.path:match('%.(%w+)$')
  if ext == 'swift' or ext == 'm' or ext == 'mm' then
    return answer('key on a mac', list('mac_keys')[n], nil, 'key')
  elseif ext == 'java' or ext == 'kt' or util.has(ctx, { 'keyevent ' }) then
    return answer('key on android', list('android_keys')[n], nil, 'key')
  end
  return answer('key code', list('keys')[n], names[n] and { 'today', ("e.key === '%s'"):format(names[n]) }, 'key')
end

local calls = {}
local function call(text, ctx)
  local arch = ctx.lower:match('arch=(%x+)')
  local on = not arch and 'x86_64' or arch == 'c000003e' and 'x86_64' or arch == 'c00000b7' and 'arm64'
  if not on then
    return
  end
  if not calls[on] then
    calls[on] = {}
    local n = 0
    for word in list('syscalls')[on]:gmatch('%S+') do
      if word:find('^=') then
        n = tonumber(word:sub(2)) or n
      else
        calls[on][n], n = word, n + 1
      end
    end
  end
  local name = calls[on][tonumber(text)]
  local words = name and list('syscall_words')[name]
  return name and {
    title = 'system call',
    short = name .. (words and ', ' .. words or ''),
    rows = { { 'name', name }, { 'on', on == 'arm64' and 'arm64' or 'x86-64' }, words and { 'does', words } or nil },
  }
end

local seccomp = {
  ['0'] = 'the thread got killed', ['80000000'] = 'the process got killed',
  ['30000'] = 'the process got the signal sigsys', ['50000'] = 'the call failed with an error',
  ['7ff00000'] = 'a debugger decided', ['7ffc0000'] = 'it was allowed and logged', ['7fff0000'] = 'it was allowed',
}

-- the numbers of the bits that are set, starting at 0
local function bits(text)
  local out = {}
  for i = #text, 1, -1 do
    local digit = tonumber(text:sub(i, i), 16)
    for bit = 0, 3 do
      if floor(digit / 2 ^ bit) % 2 == 1 then
        out[#out + 1] = (#text - i) * 4 + bit
      end
    end
  end
  return out
end

local function capabilities(text)
  if #text ~= 16 then
    return
  end
  local all, set, some, missing = list('capabilities'), {}, {}, {}
  for _, bit in ipairs(bits(text)) do
    set[bit] = true
    some[#some + 1] = all[bit + 1] or tostring(bit)
  end
  for i = 1, 38 do -- newer kernels have a few more
    if not set[i - 1] then
      missing[#missing + 1] = all[i]
    end
  end
  local words = table.concat(some, ', ')
  if #some == 0 then
    words = 'nothing that needs root'
  elseif #missing == 0 then
    words = 'everything, like root'
  elseif #missing <= 6 then
    words = 'everything but ' .. table.concat(missing, ', ')
  end
  local rows = { { 'may', words } }
  if text == '00000000a80425fb' then
    words = 'what docker gives a container, unless told otherwise'
    rows[2] = { 'known as', words }
  end
  return { title = 'capabilities', short = words, rows = rows }
end

-- signals have other numbers on macs
local function signal_name(n)
  local linux, mac = list('signals')[n], list('mac_signals')[n]
  if not linux then
    return
  end
  return linux[1], linux[2], mac and mac ~= linux[1] and mac or nil
end

-- what a shell prints when a signal ends a program: "zsh: killed", "Bus error: 10" or "Segmentation fault (core dumped)"
local endings = {
  ['segmentation fault'] = 'sigsegv', ['bus error'] = 'sigbus', abort = 'sigabrt', aborted = 'sigabrt', ['abort trap'] = 'sigabrt', killed = 'sigkill', terminated = 'sigterm', hangup = 'sighup',
  ['trace trap'] = 'sigtrap', ['trace/bpt trap'] = 'sigtrap', ['trace/breakpoint trap'] = 'sigtrap', ['floating point exception'] = 'sigfpe',
  ['illegal instruction'] = 'sigill', ['illegal hardware instruction'] = 'sigill', ['bad system call'] = 'sigsys', ['invalid system call'] = 'sigsys',
}
local ending_words = {
  sigkill = 'the system or somebody ended it at once, often because memory ran out. on macs also because its signature is broken',
  sigtrap = 'a check in the program failed, like nil behind a ! in swift, or it reached a breakpoint',
}
local function ended_by(name)
  for _, entry in pairs(name and list('signals') or {}) do
    if entry[1] == name then
      local means = ending_words[name] or entry[2]
      return { title = 'signal', short = name .. ', ' .. means, rows = { { 'name', name }, { 'means', means } } }
    end
  end
end

local function signal(text, ctx)
  local name, words, mac = signal_name(tonumber(text))
  if not name or ctx.lower:find('signal 11 software', 1, true) then -- a company
    return
  elseif ctx.lower:find('termination reason', 1, true) then -- in a crash report from a mac
    return ended_by(list('mac_signals')[tonumber(text)])
  end
  local rows = { { 'name', name }, { 'means', words }, mac and { 'on macs', mac } or nil }
  return { title = 'signal', short = name .. ', ' .. words, rows = rows }
end

local function ending(text)
  local words, number = text:lower():match('^(.-):? ?(%d*)$')
  local name = endings[(words:gsub(' ?%(core dumped%)$', ''))]
  if number == '' or list('mac_signals')[tonumber(number)] == name then
    return ended_by(name)
  end
end

-- why macos or ios ended a program, by who did it: "Namespace JETSAM, Code 7" and "Termination Reason: DYLD 1"
local reasons = {
  codesigning = {
    [1] = "the program's signature isn't valid",
    [2] = "a part of the program doesn't fit its signature, often because the file was replaced while macos still knew the old one",
    [4] = 'apple only allows other programs to start this one',
  },
  jetsam = {
    [2] = 'the program used more memory than it was allowed to',
    [4] = 'memory ran out, and this program was chosen to free some',
    [5] = 'memory ran out, and this program was chosen to free some',
    [6] = 'memory ran out, and this program was chosen to free some',
    [7] = 'the program used more memory than one program may use',
    [8] = 'the disk is almost full',
    [9] = 'nobody used the program, so it was closed to free memory',
    [100] = 'the program used too much of the processor',
  },
  dyld = {
    [1] = 'a library is missing',
    [2] = 'a library is built for another processor',
    [3] = 'a library is older than the program needs',
    [4] = "a library doesn't have a function that the program needs, often because the system is too old",
    [5] = "a library's signature isn't valid",
    [6] = 'the sandbox keeps the program away from a library',
    [7] = 'a library is damaged',
  },
  tcc = { [0] = 'the app wanted something private, like the camera or the contacts, and its info.plist has no text that says why' },
}
local function reason(text, ctx, s)
  local before = ctx.lower:sub(1, s - 1)
  local who = before:match('namespace (%a+), code $') or before:match('termination reason: +(%a+) $')
  if who == 'signal' then
    return ended_by(list('mac_signals')[tonumber(text)])
  end
  return answer('why the system ended it', reasons[who] and reasons[who][tonumber(text)])
end

local function signals(text)
  if #text ~= 16 then
    return
  end
  local some = {}
  for _, bit in ipairs(bits(text)) do
    some[#some + 1] = signal_name(bit + 1) or ('signal %d'):format(bit + 1)
  end
  local words = #some > 0 and table.concat(some, ', ') or 'none'
  return { title = 'signals', short = words, rows = { { 'which', words } } }
end

-- <34>1 2003-10-11T22:14:15.003Z, <34>Oct 11 22:14:15 and <6>[    0.000000]
local function syslog(text, ctx)
  local n, rest = tonumber(text), ctx.lower:match('^<%d+>(.*)')
  local known = rest:find('^%d %d%d%d%d%-') or rest:find('^%l%l%l [ %d]%d %d%d:') or rest:find('^%[ *%d+%.%d+%]')
  if n < 192 and (known or ctx.asked) then
    local from, level = list('facilities')[floor(n / 8)], list('levels')[n % 8]
    return { title = 'syslog', short = level .. ', from ' .. from, rows = { { 'level', level }, { 'from', from } } }
  end
end

local function level(text)
  return answer('log level', list('levels')[tonumber(text)] .. (text == '0' and '' or ', and what is worse'))
end

local pino = { [10] = 'trace', [20] = 'debug', [30] = 'info', [40] = 'warning', [50] = 'error', [60] = 'fatal' }
local python = { [10] = 'debug', [20] = 'info', [30] = 'warning', [40] = 'error', [50] = 'critical' }

local function node_level(text, ctx)
  if util.has(ctx, { '"pid":', '"msg":', '"hostname":', '"time":' }) then
    return answer('log level', pino[tonumber(text)], { 'from', 'pino or bunyan' })
  end
end

local function python_level(text)
  return answer('log level', python[tonumber(text)], { 'from', "python's logging" })
end

local function protocol(text)
  return answer('ip protocol', list('protocols')[tonumber(text)])
end

local function resource(text, ctx)
  local package, sort, entry = text:match('^0[xX](%x%x)(%x%x)(%x%x%x%x)$')
  local rows = { { 'belongs to', 'android' }, { 'type', '0x' .. sort }, { 'entry', '0x' .. entry } }
  if sort == '00' then
    return
  elseif package == '7f' and tonumber(sort, 16) < 48 then
    rows[1][2] = 'the app itself, and is only the same in this build'
    local rank = ctx.asked and 3 or 1
    return { title = 'android resource', short = "one of the app's own resources", rows = rows, rank = rank }
  elseif package == '01' and tonumber(sort, 16) < 32 and not ctx.asked then
    return { title = 'android resource', short = "one of android's own resources", rows = rows }
  end
end

local function hex_after(title, name)
  return function(text)
    return answer(title, list(name)[text:gsub('^0[xX]', ''):lower()])
  end
end

local function cipher(text)
  local name = list('ciphers')[tonumber(text)]
  return name and { title = 'tls cipher', short = name, rows = { { 'name', name } } }
end

local function user(text)
  local found = answer('user id', list('users')[tonumber(text)], nil, 'usually')
  if found and #text == 10 then
    found.rank = 0 -- more helpful here than what this number is everywhere else
  end
  return found
end

local shares = { [100] = 'a tenth', [200] = 'a fifth', [250] = 'a quarter', [500] = 'half', [750] = 'three quarters' }

-- cpu: 250m
local function cpu(text)
  local n = tonumber(text:match('^%d+'))
  local words = shares[n] and shares[n] .. ' of a processor core'
    or ('%s processor core%s'):format(('%.3f'):format(n / 1000):gsub('%.?0+$', ''), n == 1000 and '' or 's')
  return {
    title = 'cpu',
    rows = {
      { 'is', words },
      { 'as a limit', ('%d ms of work in every 100 ms%s'):format(n / 10, n > 1000 and ', on several cores' or '') },
    },
  }
end

-- only the numbers that are the same on linux and macs
local stops = {
  [1] = 'sighup, its terminal went away',
  [2] = 'sigint, ctrl+c',
  [3] = 'sigquit',
  [4] = 'sigill, a bad instruction',
  [5] = 'sigtrap',
  [6] = 'sigabrt, it stopped itself',
  [8] = 'sigfpe, bad math like dividing by zero',
  [9] = 'sigkill, often because memory ran out',
  [11] = 'sigsegv, it touched memory it should not',
  [13] = 'sigpipe, nobody was reading its output',
  [14] = 'sigalrm',
  [15] = 'sigterm, it was asked to stop',
}
local exits = {
  [124] = 'the timeout command ran out of time',
  [126] = "found, but it can't be run",
  [127] = 'command not found',
  [255] = 'exit -1, or ssh itself failed',
}

local exit_words = { 'exit', 'status', 'return', '%f[%w]code', 'errorlevel', '%$%?' }
local between = { ed = true, s = true, with = true, code = true, status = true, error = true, value = true }

-- "exited with code 137" says what it is, the other words only make it likely
local function says_exit(text, ctx)
  if not ctx.lower:find('exit', 1, true) then
    return false
  end
  local words = ctx.lower:match('.*exit(.-)%f[%w]' .. text)
  for word in (words or ''):gmatch('%w+') do
    if not between[word] then
      return false
    end
  end
  return words ~= nil
end

local exit = {
  name = 'exit code',
  rank = 2,
  find = util.patterns('%f[%w]%d%d%d%f[%W]'),
  explain = function(text, ctx)
    local n = tonumber(text)
    local signal = stops[n - 128]
    local words = exits[n] or (signal and ('stopped by signal %d: %s'):format(n - 128, signal))
    if words and util.mentions(ctx, exit_words) then
      return { title = 'exit code', short = words, rows = { { 'means', words } }, rank = says_exit(text, ctx) and 1 or 2 }
    end
  end,
}

---@type whatis.Kind[]
return {
  kind('user id', {
    { { 'runas' }, '%f[%w]runas%l+["\']?%s*[:=]%s*()%d+()%f[%W]', user },
    { { 'fsgroup' }, '%f[%w]fsgroup["\']?%s*[:=]%s*()%d+()%f[%W]', user },
    { { 'user ' }, '^%s*user%s+["\']?()%d+()[:%d"\']*%s*$', user }, -- in a dockerfile
    { { 'user:' }, '^%s*user:%s*["\']?()%d+()[:"\']', user }, -- in a compose file
    { { 'chown' }, '%f[%w]chown%s[%-%l ]*()%d+():%d', user },
    { { 'chown' }, '%f[%w]chown=()%d+()%f[%W]', user },
    { { '--user' }, '%-%-user[= ]()%d+():%d', user },
    { { ' -u ' }, '%s%-u%s()%d+():%d', user },
    { { 'uid=' }, '^[aepl]?uid=()%d+()%f[%W]', user },
    { { 'uid=' }, '[^%w?&_][aepl]?uid=()%d+()%f[%W]', user },
    { { 'uid()' }, 'uid%(%)%s*[!=]==?%s*()%d+()%f[^%w.]', user },
    { { 'uid' }, '%f[%w]e?uid}?["\']?%s*[!=-][eqn=]+%s*["\']?()%d+()%f[^%w.]', user },
    { { 'id -u' }, 'id %-u%)["\']?%s*[!=-][eqn=]*%s*["\']?()%d+()%f[%W]', user },
    { { 'useradd', 'adduser' }, '%suid?[= ]()%d+()%f[%W]', user },
    { { 'useradd', 'adduser' }, '%s%-u%s*()%d+()%f[%W]', user },
  }),
  kind('cpu', {
    { { 'cpu' }, 'cpus?["\']?%s*[:=]%s*["\']?()%d+m()%f[%W]', cpu },
  }),
  kind('key code', {
    { { 'keycode' }, '%f[%w]keycode%s*[!=]==?%s*()%w+()%f[^%w.]', key },
    { { 'keycode:' }, '%f[%w]keycode:%s*()%d+()%f[^%w.]', key },
    { { '.which' }, '%.which%s*[!=]==?%s*()%d+()%f[^%w.]', key },
    { { 'input keyevent' }, 'input keyevent [%-%l ]*()%d+()%f[%W]', key },
  }),
  kind('system call', {
    { { 'syscall=' }, '%f[%w]syscall=()%d+()%f[%W]', call },
    { { 'syscall(' }, '%f[%w]syscall%(()%d+()%s*[,)]', call },
    { { 'arch=' }, '%f[%w]arch=()[48c]0000%x%x%x()%f[%W]', function(text)
      return answer('processor', list('processors')[text:lower()])
    end },
    { { 'seccomp', 'type=1326' }, '%f[%w]code=0x()%x+()%f[%W]', function(text)
      return answer('seccomp', seccomp[text:lower()])
    end },
    { { 'audit', 'msg=audit' }, '%f[%w]type=()1%d%d%d()%f[%W]', function(text)
      return answer('audit log', list('audit')[tonumber(text)])
    end },
  }),
  kind('capabilities', {
    { { 'cap' }, '%f[%w]cap[ipeba][nrfnm][hmfdb]:%s*()%x+()%f[%W]', capabilities },
    { { 'capsh' }, '%-%-decode=()%w+()', function(text)
      local digits = text:gsub('^0[xX]', '')
      return digits:find('^%x+$') and #digits <= 16 and capabilities(('0'):rep(16 - #digits) .. digits) or nil
    end },
  }),
  kind('signal', {
    { { 'signal ', 'signal=', 'signal:' }, '%f[%w_]signal[ :=] ?()%d%d?()%f[^%w.]', signal },
    { { 'kill' }, '%f[%a]p?killa?l?l?%s+%-()%d%d?()%f[^%w.]', signal },
    { { 'sig=' }, '%f[%w]sig=()%d%d?()%f[%W]', signal },
    { { 'returncode' }, 'returncode%s*[!=]=%s*%-()%d%d?()%f[^%w.]', signal },
    { { 'wtermsig(' }, 'wtermsig%([^)]*%)%s*[!=]=%s*()%d%d?()%f[^%w.]', signal },
    { { 'fault: 11', 'trap: ', 'killed: 9', 'error: 10', 'instruction: 4', 'terminated: 15', 'exception: 8', 'hangup: 1', 'call: 12' }, '%f[%a]()%l[%l/ ]-: %d%d?()%f[^%w.]', ending },
    { { 'zsh: ' }, 'zsh: ()%l[%l ]-()%s%s', ending },
    { { 'zsh: ' }, 'zsh: ()%l[%l ]*%l()%s*$', ending },
    { { 'zsh: killed' }, 'zsh: ()killed()%s%f[^%s]', ending },
    { { 'core dumped' }, '%f[%a]()%l[%l/ ]- %(core dumped%)()', ending },
    { { 'namespace ' }, 'namespace %a+, code ()%w+()%f[^%w.]', reason },
    { { 'termination reason' }, 'termination reason: +%a+ ()%w+()%f[^%w.]', reason },
    { { 'sig', 'shdpnd' }, '%f[%w]s[ih][gd][qpbics][ngl][dktgn]:%s*()%x+()%f[%W]', signals },
  }),
  kind('log level', {
    { { '<' }, '^<()%d+()>', syslog },
    { { '"level":' }, '"level":%s*()[1-6]0()%f[%D]', node_level },
    { { 'levelno' }, '%f[%w]levelno%W+()[1-5]0()%f[%W]', python_level },
    { { 'setlevel(' }, '%f[%w]setlevel%(()[1-5]0()%)', python_level },
    { { 'journalctl' }, '%f[%w]journalctl%s.-%-p%s*()[0-7]()%f[%W]', level },
    { { 'journalctl' }, '%f[%w]journalctl%s.-%-%-priority[= ]()[0-7]()%f[%W]', level },
  }),
  kind('protocol', {
    { { 'ip_protocol', 'ipprotocol' }, '%f[%w]ip_?protocol["\']?%s*[:=]%s*["\']?()%-?%d+()%f[%W]', protocol },
    { { 'proto=' }, '%f[%w]dst=%S+.-%f[%w]proto=()%d+()%f[%W]', protocol },
    { { 'eth_p', 'ethertype', 'ether proto', 'ether type' }, '()0x%x%x%x%x()%f[%W]', hex_after('ethernet type', 'ethernet') },
    { { 'cipher' }, '%f[%w]()0x%x%x%x%x()%f[%W]', cipher },
    { { 'tls', 'ssl' }, '%f[%w]()0x030%x()%f[%W]', hex_after('tls version', 'tls') },
    { { 'dtls' }, '%f[%w]()0xfe[cdef]%x()%f[%W]', hex_after('tls version', 'tls') },
  }),
  kind('android resource', {
    { { '0x7f', '0x01' }, '%f[%w]()0x%x%x%x%x%x%x%x%x()%f[%W]', function(text, ctx)
      local said = util.has(ctx, { 'resource', 'layout', 'drawable', 'aapt', 'smali', 'findviewbyid', 'setcontentview' })
      return (said or ctx.asked) and resource(text, ctx) or nil
    end },
  }),
  exit,
  {
    name = 'signal',
    rank = 0,
    find = function(line, _, ctx)
      if ctx.asked and endings[line:lower()] then
        return 1, #line
      end
    end,
    explain = ending,
  },
}
