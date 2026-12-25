local util = require('whatis.util')

local errors ---@type table<string, table> it's a big list, so it gets loaded when a line needs it
local function list(name)
  errors = errors or require('whatis.errors')
  return errors[name]
end

-- "ER_DUP_ENTRY there's already a row with this value" to its two parts
local function split(entry)
  local name, words = entry:match('^(%S+) (.+)$')
  if not name then
    return entry, (entry:gsub('_', ' '))
  end
  return name ~= '-' and name or nil, words
end

---@return whatis.Answer
local function answer(title, words, ...)
  return { title = title, short = words, rows = vim.list_extend({ { 'means', words } }, { ... }) }
end

-- explains a number with a list. named lists have the name in front of the words
local function code(title, name, named)
  return function(text)
    local entry = list(name)[tonumber(text) or text] or list(name)[text:upper()]
    if entry and named then
      local label, words = split(entry)
      return answer(title, words, label and { 'name', label } or nil)
    end
    return entry and answer(title, entry) or nil
  end
end

local sql = code('database error', 'sqlstate', true)
local mysql = code('mysql error', 'mysql', true)

local sql_words = { 'sql', 'postgres', 'pg', 'database', 'psycopg', 'duplicate', 'constraint', 'violat', 'supabase', 'err', '.code' }

-- 23505 is also a zip code in norfolk
local function sqlstate(text, ctx)
  if util.has(ctx, { 'zip', 'postal', 'postcode' }) then
    return
  end
  local found = sql(text)
  if found and not text:find('%a') and not util.has(ctx, sql_words) then
    found.rank = 2
  end
  return found
end

local mysql_words = { 'mysql', 'mariadb', 'sql', 'table', 'column', 'database', 'access denied', 'duplicate entry', 'deadlock', 'lock wait', 'foreign key' }

local function maybe_mysql(text, ctx)
  local found = mysql(text)
  if found and not util.has(ctx, mysql_words) then
    found.rank = 2
  end
  return found
end

-- the numbers of the system's own errors. some differ between linux and macs
local numbers ---@type { linux: table<integer, string>, mac: table<integer, string> }
local function named(number)
  if not numbers then
    numbers = { linux = {}, mac = {} }
    for name, e in pairs(list('errno')) do
      -- eagain and ewouldblock are the same number, so are enotsup and eopnotsupp on linux
      if e[1] and name ~= 'EWOULDBLOCK' and name ~= 'ENOTSUP' then
        numbers.linux[e[1]] = name
      end
      if e[2] and name ~= 'EWOULDBLOCK' then
        numbers.mac[e[2]] = name
      end
    end
  end
  return numbers.linux[number], numbers.mac[number]
end

local function errno(text, ctx)
  if ctx and ctx.lower:find('^npm err') and not text:find('^%-') then -- what the script ended with
    return
  end
  local linux, mac = named(math.abs(tonumber(text) or 0))
  local words = linux and list('errno')[linux][3]
  if not linux and not mac then
    return
  elseif linux == mac then
    return answer('system error', words, { 'name', linux })
  end
  local rows = {}
  rows[1] = linux and { 'on linux', linux .. ', ' .. words } or nil
  rows[#rows + 1] = mac and { 'on macs', mac .. ', ' .. list('errno')[mac][3] } or nil
  return { title = 'system error', short = words, rows = rows }
end

-- the kernel writes them with a minus
local function kernel(text, ctx)
  local linux = named(-(tonumber(text) or 0))
  if not linux or text == '-1' then
    return
  end
  local found = answer('system error', list('kernel')[-tonumber(text)] or list('errno')[linux][3], { 'name', linux })
  local sure = ctx.lower:find('^%S* *%[ *%d+%.%d+%]') or util.has(ctx, { 'kernel', 'errno' })
  found.rank = sure and 1 or 2
  return found
end

local windows_says = { 'the system cannot', 'access is denied', 'another process', 'actively refused', 'forcibly closed', 'not a valid win32' }
local windows = code('windows error', 'windows', true)

-- rust writes "(os error 5)" on every system
local function os_error(text, ctx)
  local win = windows(text)
  if win and (tonumber(text) > 150 or util.has(ctx, windows_says)) then
    return win
  end
  local found = errno(text)
  if found and win then
    found.rows[#found.rows + 1] = { 'on windows', win.rows[2][2] .. ', ' .. win.short }
  end
  return found
end

-- 0x80070005 is the windows error 5, and so is -2147024891
local function hresult(text)
  local number = text:find('^%-') and tonumber(text) + 2147024896 or tonumber(text:sub(-4), 16)
  return windows(tostring(number))
end

local macos = code('macos error', 'macos', true)
local network = code('network error on macs and iphones', 'nsurl', true)

-- not the second line number in keychain.go:57-58
local function macos_after(text, ctx, s)
  return not ctx.line:sub(1, s - 1):find('%w$') and macos(text) or nil
end

local function cocoa(text)
  local n = tonumber(text)
  return code(n >= 1550 and n < 1700 and 'core data error' or n > 100000 and 'core data error' or 'cocoa error', 'cocoa', true)(text)
end

-- NSPOSIXErrorDomain has the numbers of macs
local function posix(text)
  local _, mac = named(tonumber(text))
  return mac and answer('system error', list('errno')[mac][3], { 'name', mac }) or nil
end

-- "Error Domain=CKErrorDomain Code=9" and "(CKErrorDomain error 9.)" have the domain right before the number
local domains = {
  nscocoaerrordomain = cocoa, nsposixerrordomain = posix, nsurlerrordomain = network, kcferrordomaincfnetwork = network,
  nsosstatuserrordomain = macos, kcfstreamerrordomainssl = macos, avfoundationerrordomain = macos,
}
local domain_titles = {
  skerrordomain = 'app store error', kclerrordomain = 'location error', ckerrordomain = 'icloud error', webkiterrordomain = 'web view error',
  ['com.apple.localauthentication'] = 'face id or touch id error', ['com.apple.authenticationservices.authorizationerror'] = 'error from sign in with apple or passkeys',
}
local function by_domain(text, ctx, s)
  local before = ctx.lower:sub(math.max(s - 120, 1), s - 1)
  for _, shape in ipairs({ '([%w.]+)[^%w.]+%a+[^%w.]*$', '([%w.]+)[^%w.]+$' }) do
    local domain = before:match(shape) or ''
    if domains[domain] then
      return domains[domain](text)
    elseif domain_titles[domain] then
      local entry = list('domains')[domain][tonumber(text)]
      local label, words = split(entry or '')
      return entry and answer(domain_titles[domain], words, { 'name', label }) or nil
    end
  end
end

-- 0xe00002c2 is also written as -536870206
local function device(title, name, with_names)
  return function(text)
    local n = tonumber(text)
    n = n < 0 and n + 4294967296 or n
    local found = code(title, name, with_names)(tostring(n))
    if found then
      found.rows[#found.rows + 1] = text:find('^0x') and { 'signed', ('%.0f'):format(n - 4294967296) } or { 'hex', ('0x%08x'):format(n) }
    end
    return found
  end
end
local iokit = device('macos device error', 'iokit', true)
local install = device('error from installing an app on an iphone', 'install')

local oracle = code('oracle error', 'oracle')
local function ora(text)
  local n = tonumber(text:match('%d+'))
  if n >= 20000 and n < 21000 then
    return answer('oracle error', 'raised by the application itself, the text says why')
  end
  return oracle(tostring(n))
end

local grpc_names ---@type table<string, integer>
local function grpc_name(text)
  if not grpc_names then
    grpc_names = {}
    for n, entry in pairs(list('grpc')) do
      grpc_names[entry:match('^%S+'):gsub('_', ''):lower()] = n
    end
    grpc_names.canceled = 1
  end
  local n = grpc_names[text:gsub('_', ''):lower()]
  local _, words = split(n and list('grpc')[n] or '')
  return n and answer('grpc status', words, { 'number', tostring(n) }) or nil
end

local function websocket(text, ctx)
  return util.has(ctx, { 'websocket', 'close', 'disconnect', 'socket' }) and code('websocket close code', 'websocket')(text) or nil
end

local function tls(text)
  return code('tls alert', 'tls', true)(text)
end

local gap = '["\'%s:=(]+'
local is = '%s*[!=]==?%s*'
local state = '()%w%w%w%w%w()'
local sql_code = '%f[%a][%a_.]*code["\']?%s*[:=!]+%s*["\']' .. state .. '["\']'

local find, explain = util.after({
  { { 'sqlstate' }, 'sqlstate["\'%s:=%[(]*' .. state .. '%f[^%w]', sql },
  { { 'error:' }, 'error:%s+' .. state .. ':', sql },
  { { 'code' }, sql_code, sqlstate },
  { { 'case' }, '^%s*case%s+["\']' .. state .. '["\']', sqlstate },
  { { 'postgres' }, '%): ' .. state .. ':', sql },
  { { 'getsqlstate' }, 'getsqlstate%(%)[^"\']*["\']' .. state .. '["\']', sql },
  { { 'getsqlstate' }, '["\']' .. state .. '["\']%.equals', sql },
  { { 'getcode()' }, 'getcode%(%)' .. is .. '["\']?()[02-9]%w%d%d[%dp]()%f[^%w.]', sql },
  { { 'error' }, 'error %d+ %(' .. state .. '%)', sql },
  { { 'sqlstate[' }, 'sqlstate%[%w+%]:? ?[^:%d]*:? ?%[?()%d%d%d%d()%f[^%w]', mysql },
  { { 'error' }, 'error ()%d%d%d%d() %(%w%w%w%w%w%)', mysql },
  { { 'error' }, 'error:? ()%d%d%d%d():', maybe_mysql },
  { { 'errno' }, '%f[%w_]errno["\']?' .. gap .. '()%d%d%d%d()%f[^%w]', maybe_mysql },
  { { 'error' }, 'error: %(()%d%d%d%d(), ["\']', maybe_mysql },
  { { 'mysql', 'mariadb' }, '%f[%[]%[()1%d%d%d()%] ', mysql },
  { { 'mysql' }, 'mysql.-' .. is .. '()%d%d%d%d()%f[^%w.]', mysql },
  { { 'errorinfo[1]' }, 'errorinfo%[1%]' .. is .. '()%d%d%d%d()%f[^%w.]', mysql },
  { { 'args[0]' }, 'args%[0%]' .. is .. '()[12]%d%d%d()%f[^%w.]', maybe_mysql },
  { { 'geterrorcode()' }, 'geterrorcode%(%)' .. is .. '()[12]%d%d%d()%f[^%w.]', maybe_mysql },
  { { 'os error' }, 'os error ()%d+()%f[^%w]', os_error },
  { { 'os { code' }, 'os { code: ()%d+(), kind', os_error },
  { { 'raw_os_error' }, 'raw_os_error%(%)?[^%d%a]*s?o?m?e?%(?()%d+()%f[^%w]', os_error },
  { { 'winerror' }, 'winerror' .. gap .. '()%d+()%f[^%w]', windows },
  { { 'hresult_from_win32' }, 'hresult_from_win32%(()%d+()%)', windows },
  { { 'win32exception' }, 'win32exception %(()%d+()%)', windows },
  { { 'win32' }, 'win32 error[%a%s]*' .. gap .. '()%d+()%f[^%w]', windows },
  { { 'system error' }, 'system error ()%d+()%f[^%w]', windows },
  { { 'getlasterror' }, 'getlasterror[^%w]*()%d+()%f[^%w]', windows },
  { { 'socket error', 'wsa' }, '[et][ar]%a*' .. gap .. '#?()1[0-2]%d%d%d()%f[^%w]', windows },
  { { '0x8007' }, '%f[%w]()0x8007%x%x%x%x()%f[^%w]', hresult },
  { { '-2147' }, '()%-21470[12]%d%d%d%d()%f[^%w]', hresult },
  { { 'errordomain', 'authorizationerror', 'com.apple.localauth' }, '[%w.]+[^%w-]+%a*[^%w-]*()%-?%d+()%.?%f[^%w.]', by_domain },
  { { 'cocoa error' }, 'cocoa error ()%d+()', cocoa },
  { { '.code' }, '%.code' .. is .. '()%-[123]%d%d%d()%f[^%w.]', network },
  { { 'kcfstream' }, '[^%w]()%-9%d%d%d()%f[^%w.]', macos },
  { { 'finder', 'unexpected error occurred' }, 'error code ()%-%d+()%f[^%w]', macos },
  { { 'osstatus', 'execution error', 'applescript', 'osascript', 'keychain', 'errsec', 'launchservices', 'codesign' }, '()%-%d+()%.?%f[^%w.]', macos_after },
  { { 'osstatus', 'avaudiosession' }, '%f[%w]()%d%d%d%d%d%d%d%d%d%d?()%.?%f[^%w.]', macos },
  { { '0xe0000' }, '%f[%w]()0xe0000[02]%x%x()%f[^%w]', iokit },
  { { '-5368' }, '()%-53687%d%d%d%d()%f[^%w]', iokit },
  { { '0xe800' }, '%f[%w]()0xe800%x%x%x%x()%f[^%w]', install },
  { { '-4026' }, '()%-4026[25]%d%d%d%d()%f[^%w]', install },
  { { 'errno' }, '%f[%w_]errno["\']?' .. gap .. '()%-?%d+()%f[^%w]', errno },
  { { 'error -', 'err=-', 'err -', 'ret=-', 'ret -', 'rc=-', 'rc -', 'returned -', 'failed: -', 'failed (-', 'failed with -' }, '[%a:][%s=(]+()%-%d+()%f[^%w.]', kernel },
  { { 'sqlite' }, 'sqlite[^%d]-code[%s:=]+()%d+()%f[^%w]', code('sqlite error', 'sqlite', true) },
  { { 'sqlite' }, 'sqlite[^%d]-[%[(]()%d+()[%])]', code('sqlite error', 'sqlite', true) },
  { { 'mongo', 'bulkwrite' }, 'code["\']?[%s:=]+()%d+()%f[^%w]', code('mongodb error', 'mongodb', true) },
  { { 'msg ' }, 'msg ()%d+(), level', code('sql server error', 'sql_server') },
  { { 'severity' }, 'error: ()%d+(), severity', code('sql server error', 'sql_server') },
  { { '18456' }, '18456, severity: %d+, state: ()%d+()', code('state of a failed login', 'login') },
  { { 'ex.number', 'err.number', 'error.number', 'exception.number' }, '%.number' .. is .. '()%d+()%f[^%w.]', code('sql server error', 'sql_server') },
  { { 'e.number' }, '%f[%w]e%.number' .. is .. '()%d+()%f[^%w.]', code('sql server error', 'sql_server') },
  { { 'number' }, 'error number:()%d+(),', code('sql server error', 'sql_server') },
  { { 'number' }, 'number: ()%d+(), state: ', code('sql server error', 'sql_server') },
  { { 'ora-' }, '%f[%w]()ora%-%d%d%d%d%d()%f[^%w]', ora },
  { { 'websocket', 'closeevent', 'close code', 'onclose', 'ws.close', 'close frame' }, '%f[%w]()10[01]%d()%f[^%w.]', websocket },
  { { '.code' }, '%f[%w]ev?e?n?t?%.code' .. is .. '()10[01]%d()%f[^%w.]', code('websocket close code', 'websocket') },
  { { 'close' }, '%f[%w_]code' .. is .. '()10[01]%d()%f[^%w.]', code('websocket close code', 'websocket') },
  { { '.close(' }, '%.close%(()10[01]%d()%f[^%w.]', code('websocket close code', 'websocket') },
  { { 'grpc-status' }, 'grpc%-status["\']?' .. gap .. '()%d+()', code('grpc status', 'grpc', true) },
  { { 'rpc error' }, 'code = ()%a+() desc', grpc_name },
  { { 'grpc', 'statuscode.', 'codes.' }, 'c?[os][dt]?[ea]?[t]?[u]?s?c?o?d?e?s?%.()[%a_]+()%f[^%w_]', grpc_name },
  { { 'grpc' }, 'code[%s:=]+()%d%d?()%f[^%w.]', code('grpc status', 'grpc', true) },
  { { 'error: ' }, 'error: ()%d%d? [%a_]+(): ', function(text)
    return grpc_name(text:match('%a.*'))
  end },
  { { 'status=2' }, 'status=()2%d%d/%a[%a_]*()', function(text)
    return code('systemd exit code', 'systemd')(text:match('%d+'))
  end },
  { { 'alert' }, 'ssl alert number ()%d+()', tls },
  { { 'tls' }, 'tls[^%w]+alert' .. gap .. '()%d+()', tls },
  { { 'net_error', 'net::', 'errorcode' }, '()%-%d%d?%d?()%f[^%w.]', code('chrome network error', 'chrome', true) },
  { { 'err_' }, '%f[%w_]err_[%a%d_]+ %(()%-%d+()%)', code('chrome network error', 'chrome', true) },
  { { 'curl' }, 'curl: %(()%d+()%)', code('curl error', 'curl') },
  { { 'curl' }, 'curl error' .. gap .. '()%d+()%f[^%w.]', code('curl error', 'curl') },
  { { 'smtp', 'dsn=', 'postfix', 'sendmail', 'recipient', 'mailer', 'rcpt', 'said:', 'mailbox' }, '%f[%w.]()[245]%.%d%.%d%d?()%f[^%w.]', code('mail server answer', 'mail') },
  { { 'smtp', 'dsn=', 'postfix', 'sendmail', 'recipient', 'mailer', 'rcpt', 'said:', 'mailbox' }, '%f[%w]()[45][235]%d()[%s%-]', code('mail server answer', 'mail') },
  { { 'xid' }, 'xid %([^)]*%): ()%d+()', code('nvidia error', 'xid') },
})

local windows_titles = {
  status = 'windows error', hresult = 'windows error', update = 'error of windows update', task = 'scheduled task in windows', bugs = 'blue screen of windows', kerberos = 'kerberos error',
}
-- names that other programs use too
local shared = {}
for name in ([[
  STATUS_TIMEOUT STATUS_PENDING STATUS_BREAKPOINT STATUS_NOT_IMPLEMENTED STATUS_INVALID_PARAMETER STATUS_NO_MEMORY STATUS_NOT_SUPPORTED STATUS_CANCELLED STATUS_NOT_FOUND
  STATUS_CONNECTION_RESET STATUS_CONNECTION_REFUSED STATUS_END_OF_FILE STATUS_BUFFER_OVERFLOW STATUS_DISK_FULL STATUS_IO_TIMEOUT STATUS_DELETE_PENDING STATUS_ACCOUNT_DISABLED STATUS_ACCOUNT_EXPIRED
  E_PENDING E_BOUNDS E_ABORT E_POINTER E_HANDLE MEMORY_MANAGEMENT REGISTRY_ERROR HYPERVISOR_ERROR FAT_FILE_SYSTEM NTFS_FILE_SYSTEM
]]):gmatch('%S+') do
  shared[name] = true
end
local about_windows = { 'windows', 'ntstatus', 'nt_', 'hresult', '%f[%w]hr%f[%W]', '0x%x%x%x%x%x%x%x%x', 'stop code', 'bug ?check', 'blue ?screen', 'bsod', 'win32' }

local function add_windows(names)
  for topic, title in pairs(windows_titles) do
    for number, name, words in require('whatis.windows')[topic]:gmatch('(%S+) (%S+) ([^\n]+)') do
      if name ~= '-' and not names[name] then
        names[name] = answer(title, words, { 'number', '0x' .. (topic == 'bugs' and ('0'):rep(8 - #number) or '') .. number })
        if topic == 'status' then
          names['NT_' .. name] = names[name] -- how samba writes it
        end
      end
    end
  end
end

-- names like EADDRINUSE and SQLITE_BUSY, wherever they are
local known ---@type table<string, whatis.Answer>
local function all_names()
  if known then
    return known
  end
  local names = {}
  for name, words in pairs(list('node')) do
    names[name] = answer(name:find('^EAI') and 'dns error' or words:find('^npm') and 'npm error' or 'node error', (words:gsub('^npm: ', '')))
  end
  local titles = {
    mysql = 'mysql error', sqlite = 'sqlite error', windows = 'windows error', chrome = 'chrome network error',
    nsurl = 'network error on macs and iphones', macos = 'macos error', cocoa = 'cocoa error',
  }
  for domain, title in pairs(domain_titles) do
    for n, entry in pairs(list('domains')[domain]) do
      local name, words = split(entry)
      names[name or n] = answer(title, words, { 'number', tostring(n) })
    end
  end
  for which, title in pairs(titles) do
    for n, entry in pairs(list(which)) do
      local name, words = split(entry)
      names[name or n] = answer(title, words, { 'number', tostring(n) })
    end
  end
  for name, e in pairs(list('errno')) do
    local n = e[1] == e[2] and tostring(e[1])
      or (e[1] and e[1] .. ' on linux' or '') .. (e[1] and e[2] and ', ' or '') .. (e[2] and e[2] .. ' on macs' or '')
    names[name] = answer('system error', e[3], { 'number', n })
  end
  for text, words in pairs(list('prisma')) do
    names[text] = answer('prisma error', words)
  end
  for text, entry in pairs(list('sqlstate')) do
    if text:find('^%d.*%a') or text:find('^HV') then
      names[text] = sql(text)
    end
  end
  names.E11000 = code('mongodb error', 'mongodb', true)('11000')
  for n, entry in pairs(list('iokit')) do
    local name, words = split(entry)
    names[name or n] = answer('macos device error', words, { 'number', ('0x%08x'):format(n) })
  end
  for name, words in pairs(list('crash')) do
    names[name] = answer('crash report', words)
  end
  add_windows(names)
  names.KDC_ERR_ETYPE_NOTSUPP, names.CBS_E_CANNOT_REMOVE = names.KDC_ERR_ETYPE_NOSUPP, names.CBS_E_CANNOT_UNINSTALL
  names.errSecSuccess = answer('macos error', 'it worked', { 'number', '0' })
  names.errSecUserCanceled, names.errSecParam = names.userCanceledErr, names.paramErr
  names.errSecInternalComponent = answer('macos error', "codesign can't use its key, often because the keychain is locked, like over ssh")
  known = names
  return names
end

-- swift writes NSURLErrorTimedOut as URLError.timedOut
local swift ---@type table<string, whatis.Answer>?
local swift_types = { URLError = 'NSURLError', CLError = 'kCLError', CKError = 'CKError', SKError = 'SKError', LAError = 'LAError', AVError = 'AVError', ASAuthorizationError = 'ASAuthorizationError' }
local function swift_name(text)
  local class, name = text:match('^(%w+)%.(%w+)$')
  if not swift_types[class] then
    return
  elseif not swift then
    swift = {}
    for long, found in pairs(all_names()) do
      swift[tostring(long):lower()] = found
    end
  end
  return swift[(swift_types[class] .. name):lower()]
end

-- "EXC_BAD_ACCESS (SIGSEGV)" says the same twice, and in "EXC_CRASH (SIGABRT)" only the signal says something
local function exception(text)
  local name, signal, rest = text:match('^(EXC_[%u_]+) %((SIG%u+)(.*)$')
  if not list('crash')[name] then
    return
  elseif name ~= 'EXC_CRASH' then
    return answer('crash report', list('crash')[name])
  elseif rest:find('Code Signature Invalid') then
    return answer('crash report', "macos or ios ended the program, because its signature isn't valid")
  elseif signal == 'SIGKILL' then
    return answer('crash report', 'the system ended the program, and the termination reason below says why')
  end
  for _, entry in pairs(require('whatis.codes').signals) do
    if entry[1] == signal:lower() then
      return answer('crash report', entry[2])
    end
  end
end

local prisma_words = { 'prisma', 'err', '["\']p%d%d%d%d["\']' }

local name = {
  name = 'error name',
  find = util.patterns('%f[%w_]%u[%u%d_]+%f[^%w_]', '%f[%w_]%d%d%u%d%d%f[^%w_]', '%f[%w_]%d%u%d%d%d%f[^%w_]', '%f[%w_]err%u%w+%f[^%w_]', '%f[%w_]kIOReturn%u%w+%f[^%w_]',
    '%f[%w_]%l*%u%w*Err%w*%f[^%w_]', '%f[%w_]%l+Err%f[^%w_]', '%f[%w_]%u%a+Error%.%l%w+%f[^%w_]', '%f[%w_]EXC_[%u_]+ %(SIG%u+[^)]*%)'),
  explain = function(text, ctx)
    if #text < 4 then
      return
    end
    local found = all_names()[text] or text:find('.', 1, true) and swift_name(text) or text:find('^EXC_') and exception(text)
    if found and found.title == 'prisma error' and not util.mentions(ctx, prisma_words) or shared[text] and not util.mentions(ctx, about_windows) then
      return -- cars have codes like that too
    elseif text == 'KERN_INVALID_ADDRESS' or text == 'EXC_BAD_ACCESS' then
      local address = ctx.line:match('KERN_INVALID_ADDRESS at 0x(%x+)') or ctx.line:match('EXC_BAD_ACCESS %(code=1, address=0x(%x+)')
      if address and tonumber(address, 16) < 4096 then
        return answer('crash report', 'the program used a pointer that is nil or null, so close to zero there is never any memory')
      end
    end
    return found
  end,
}

-- just the code, without words around it. short numbers could be anything
local function alone(explain)
  return {
    name = 'error code',
    rank = 2,
    find = function(line, _, ctx)
      if ctx.asked and (#line > 3 and line:find('^%-?[%d.]+$') or line:find('^%-%d%d$')) then
        return 1, #line
      end
    end,
    explain = explain,
  }
end

-- the small and the round ones mean too many other things
local function alone_cocoa(text)
  local n = tonumber(text)
  return n and (n == 3840 or n > 4096 and n ~= 5120) and cocoa(text) or nil
end

local function alone_network(text)
  return text ~= '-1' and network(text) or nil
end

---@type whatis.Kind[]
return {
  { name = 'error code', find = find, explain = explain }, name, alone(sql), alone(mysql), alone(code('sql server error', 'sql_server')), alone(code('websocket close code', 'websocket')), alone(windows),
  alone(alone_network), alone(macos), alone(kernel), alone(code('chrome network error', 'chrome', true)), alone(code('mail server answer', 'mail')), alone(alone_cocoa),
}
