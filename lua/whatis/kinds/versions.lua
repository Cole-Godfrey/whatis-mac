local util = require('whatis.util')
local versions = require('whatis.versions')

local floor = math.floor

---@param words string|false|nil
---@param short? string
---@return whatis.Answer?
local function answer(title, words, short)
  return words and { title = title, short = short or words, rows = { { 'is', words } } } or nil
end

-- explains a number with a list
local function listed(title, list)
  return function(text)
    return answer(title, list[text:match('%d+')] or list[tonumber(text:match('%d+'))])
  end
end

local function android(text)
  local v = versions.android[versions.android_names[text:lower()] or tonumber(text:match('%d+$'))]
  return v and answer('android api level', ('android %s%s, from %d'):format(v[1], v[2] and ' (' .. v[2] .. ')' or '', v[3]), 'android ' .. v[1])
end

-- other things have an api level too
local function maybe_android(text, ctx)
  local found = android(text)
  if found and not util.has(ctx, { 'android', 'avd', 'emulator', 'ndk' }) then
    found.rank = 2
  end
  return found
end

local function java(text)
  local n = floor(tonumber(text) or 0)
  return answer('java class version', n >= 45 and n < 99 and 'java ' .. (n > 48 and '' or '1.') .. n - 44)
end

local function msvc(text)
  local n = tonumber(text) or 0
  local words = versions.msvc[n]
  if not words and n > 1920 and n < 1945 then
    words = n < 1930 and 'visual studio 2019, 16.' .. n - 1920 or 'visual studio 2022, 17.' .. n - 1930
  elseif not words and n >= 1950 and n < 2000 then
    words = 'visual studio 2026, with version 14.' .. n - 1900 .. ' of the compiler'
  end
  return answer('visual c++ version', words, words and words:match('^[^,]+'))
end

local msvc_files = { mfc = true, msvcp = true, msvcr = true, vccorlib = true, vcomp = true, vcruntime = true, concrt = true }

local function msvc_file(text)
  local name, n = text:lower():match('^(%a+)(%d+)')
  local studio = msvc_files[name] and versions.msvc_tools[tonumber(n)]
  studio = studio and studio:gsub('2015', '2015 and later')
  return answer('visual c++ library', studio and 'comes with the "visual c++ redistributable" for ' .. studio)
end

local function windows(text, ctx)
  local words = versions.windows[text] or versions.windows['10.0.' .. text]
  local found = answer('windows version', words, words and words:gsub(',.*', ''))
  if found and #text == 5 and not util.has(ctx, { 'win', 'os build' }) then
    found.rank = 2
  end
  return found
end

local function winnt(text)
  return answer('windows version', versions.winnt[tonumber((text:gsub('0000$', '')))])
end

local function darwin(text, ctx)
  local v = versions.darwin[tonumber(text:match('^%d+'))]
  if not v then
    return
  end
  local mac, ios = 'macos ' .. v[1]:match('^%S+'), v[2] and 'ios ' .. v[2]
  local app = ios and ctx.lower:find('cfnetwork', 1, true)
  return answer('darwin version', 'macos ' .. v[1] .. (ios and ', or ' .. ios or ''), app and ios .. ' or ' .. mac or mac)
end

-- "ubuntu 22.04, debian 12, rhel 9 and later"
local function first_with(title, list, n)
  local out = {}
  for _, system in ipairs(list) do
    for i = 2, #system do
      if system[i][1] >= n then
        out[#out + 1] = system[1] .. ' ' .. system[i][2]
        break
      end
    end
  end
  local words = #out > 0 and table.concat(out, ', ') .. (#out > 1 and ' and later' or ' or later')
  return words and { title = title, short = words, rows = { { 'in', words } } } or nil
end

local function glibc(text)
  return first_with('glibc version', versions.glibc, tonumber(text:match('%d+$')))
end

-- the oldest glibc a python package for linux works with
local many = { ['1'] = '2.5', ['2010'] = '2.12', ['2014'] = '2.17' }
local function manylinux(text)
  local version = many[text:match('%d+$')] or text:match('2_%d+$')
  return answer('built for linux', version and 'every linux with glibc ' .. version:gsub('_', '.') .. ' or later')
end

local function gcc(title, list)
  return function(text)
    return first_with(title, list, tonumber(text:match('%d+$')))
  end
end

-- versions as one number, like 80100 for 8.1.0. every group of digits is a part of it
local function groups(name, ...)
  local sizes = { ... }
  return function(text)
    local n = tonumber((text:lower():gsub('l$', ''))) or 0
    local version = ''
    for i = #sizes, 1, -1 do
      version = ('.%d'):format(n % sizes[i]) .. version
      n = floor(n / sizes[i])
    end
    return answer(name .. ' version', ('%s %d%s'):format(name, n, version))
  end
end

local function postgres(text)
  local n = tonumber(text) or 0
  return groups('postgres', n < 100000 and 100 or 10000, n < 100000 and 100 or nil)(text)
end

local function python(text)
  local major, minor, micro = text:match('^0[xX]0?(%x)(%x%x)(%x%x)')
  return answer('python version', major and ('python %d.%d.%d'):format(major, tonumber(minor, 16), tonumber(micro, 16)))
end

local function openssl(text)
  local major, minor, fix, patch = text:match('^0[xX]0?(%x)(%x%x)(%x%x)(%x%x)%x')
  if not major then
    return
  end
  minor, fix, patch = tonumber(minor, 16), tonumber(fix, 16), tonumber(patch, 16)
  local new = tonumber(major) >= 3 -- openssl 1 had letters, like 1.1.1w
  return answer('openssl version', ('openssl %s.%d.%d%s'):format(major, minor, new and patch or fix, not new and patch > 0 and patch < 27 and string.char(96 + patch) or ''))
end

local function cuda(text)
  local major, minor = text:match('cu(%d+)(%d)$')
  if major then
    return answer('cuda version', ('built for cuda %s.%s'):format(major, minor))
  end
  local n = tonumber(text) or 0
  return answer('cuda version', n >= 1000 and ('cuda %d.%d'):format(n / 1000, n / 10 % 100))
end

local function ecmascript(text)
  local n = tonumber(text) or 0
  return answer('javascript version', n > 5 and n < 30 and 'es' .. 2009 + n)
end

local function dotnet(text)
  for version, numbers in pairs(versions.dotnet) do
    if numbers:find(text, 1, true) then
      return answer('.net framework version', '.net framework ' .. version)
    end
  end
end

-- what's between a name and its number, as in >= 31, = 34, ("21") and : 33
local gap = '["\'%s:=<>!(]+'
local month = '%f[%w]()%d%d%d%d%d%dl?()%f[^%w_]'
local number, hex, stop = '()%d+()%f[^%w]', '()0x%x+l?()%f[^%w]', '%f[^%w]'

local sdk_words = { 'minsdk', 'min_sdk', 'targetsdk', 'target_sdk', 'compilesdk', 'compile_sdk', 'maxsdk' }

local find, explain = util.after({
  { sdk_words, 'sdk_?%a*' .. gap .. number, android },
  { { 'sdk_int' }, 'sdk_int' .. gap .. number, android },
  { { 'build.version.sdk' }, 'build%.version%.sdk' .. gap .. number, android },
  { { 'requiresapi', 'targetapi' }, '[st]api%(%a*[%s=]*' .. number, android },
  { { 'android-' }, '%f[%w]()android%-%d%d()' .. stop, android },
  { { 'linux-android' }, 'linux%-android[eabi]*()%d+()', android },
  { { 'version_codes.' }, 'version_codes%.()[%w_]+()', android },
  { { 'level' }, 'api[%s_-]?level' .. gap .. number, maybe_android },
  { { 'class file' }, 'class file version ()[%d.]*%d()', java },
  { { 'class file' }, 'class file versions up to ()[%d.]*%d()', java },
  { { 'wrong version' }, 'wrong version ()%d+%.0()', java },
  { { 'should be' }, 'should be ()%d%d%.0()', java },
  { { 'major' }, 'major version:?%s+()%d+()', java },
  { { 'major.minor' }, 'major%.minor version ()%d+%.0()', java },
  { { 'node_module_version' }, 'node_module_version' .. gap .. number, listed('node module version', versions.node) },
  { { 'node-v' }, '%f[%w]()node%-v%d+()%-', listed('node module version', versions.node) },
  { { 'electron-v' }, '%f[%w]()electron%-v%d+()%-', listed('node module version', versions.node) },
  { { 'modules' }, 'modules["\']?: ["\']()%d+()["\']', listed('node module version', versions.node) },
  { { '__cplusplus', '_msvc_lang' }, month, listed('c++ standard', versions.cpp) },
  { { '__stdc_version__' }, month, listed('c standard', versions.c) },
  { { '_posix_c_source' }, month, listed('posix version', versions.posix) },
  { { '_xopen_source' }, '_xopen_source' .. gap .. number, listed('posix version', versions.xopen) },
  { { '_openmp' }, month, listed('openmp version', versions.openmp) },
  { { '_msc_ver' }, '_msc_ver' .. gap .. number, msvc },
  { { 'toolset', 'msvc', 'visual studio' }, '%f[%w]()v1[014]%d()' .. stop, listed('visual c++ version', versions.msvc_tools) },
  { { '.dll' }, '%f[%w]()%a+1?[01246789][01]%w?_?%w*%.dll()', msvc_file },
  { { '10.0.', '6.1.7', '6.2.9', '6.3.9', '6.0.6', '5.' }, '%f[%w.]()%d+%.%d%.%d%d%d%d%d?()' .. stop, windows },
  { { 'build' }, 'build%a*' .. gap .. '()%d%d%d%d%d()' .. stop, windows },
  { { '_win32_winnt' }, '_win32_winnt' .. gap .. hex, winnt },
  { { 'winver' }, 'winver' .. gap .. hex, winnt },
  { { 'ntddi_version' }, 'ntddi_version' .. gap .. hex, winnt },
  { { 'darwin' }, 'darwin kernel version ()[%d.]*%d()', darwin },
  { { 'darwin' }, 'darwin[/%s_-]*()[%d.]*%d()', darwin },
  { { 'glibc_' }, '%f[%w]()glibc_2%.%d+()', glibc },
  { { 'glibc', 'libc6' }, 'g?libc6?' .. gap .. '()2%.%d+()', glibc },
  { { 'glibcxx_' }, '%f[%w]()glibcxx_3%.4%.%d+()', gcc("version of gcc's c++ library", versions.glibcxx) },
  { { 'cxxabi_' }, '%f[%w]()cxxabi_1%.3%.%d+()', gcc("version of gcc's c++ library", versions.cxxabi) },
  { { 'manylinux' }, '%f[%w]()manylinux_?%d+_?%d*()', manylinux },
  { { '+cu', '/cu' }, '[+/]()cu%d%d%d()' .. stop, cuda },
  { { 'cuda_version' }, 'cuda_version' .. gap .. number, cuda },
  { { 'php_version_id' }, 'php_version_id' .. gap .. number, groups('php', 100, 100) },
  { { 'mysql_version_id' }, 'mysql_version_id' .. gap .. number, groups('mysql', 100, 100) },
  { { 'pg_version_num' }, 'pg_version_num' .. gap .. number, postgres },
  { { 'server_version_num' }, 'server_version_num' .. gap .. number, postgres },
  { { 'lua_version_num' }, 'lua_version_num' .. gap .. number, groups('lua', 100) },
  { { 'boost_version' }, 'boost_version' .. gap .. number, groups('boost', 1000, 100) },
  { { 'sqlite_version_number' }, 'sqlite_version_number' .. gap .. number, groups('sqlite', 1000, 1000) },
  { { 'nginx_version' }, 'nginx_version' .. gap .. number, groups('nginx', 1000, 1000) },
  { { 'linux_version_code' }, 'linux_version_code' .. gap .. number, groups('linux', 256, 256) },
  { { 'linux_version_code' }, 'linux_version_code' .. gap .. hex, groups('linux', 256, 256) },
  { { 'libcurl_version_num' }, 'libcurl_version_num' .. gap .. hex, groups('curl', 256, 256) },
  { { 'qt_version' }, 'qt_version' .. gap .. hex, groups('qt', 256, 256) },
  { { 'py_version_hex' }, 'py_version_hex' .. gap .. hex, python },
  { { 'openssl_version_number' }, 'openssl_version_number' .. gap .. hex, openssl },
  { { 'ecmaversion' }, 'ecmaversion["\']?' .. gap .. number, ecmascript },
  { { 'compatibility' }, 'compatibility[_ ]level' .. gap .. number, listed('sql server version', versions.sql_server) },
  { { 'release', 'framework', 'ndp' }, '%f[%w]()[345]%d%d%d%d%d()' .. stop, dotnet },
  { { '#version' }, '#version%s+()%d%d%d()' .. stop, listed('shader version', versions.glsl) },
})

local version = { name = 'version', find = find, explain = explain }

local chips = {
  x86_64 = '64-bit intel and amd', amd64 = '64-bit intel and amd', arm64 = '64-bit arm', aarch64 = '64-bit arm', i686 = '32-bit intel and amd',
  universal2 = 'intel and apple chips', armv7l = '32-bit arm', ppc64le = 'power', riscv64 = 'risc-v',
}

-- the last part of a wheel's name, like manylinux_2_28_x86_64
local function platform(tag)
  if tag == 'any' then
    return 'every system'
  elseif tag == 'win32' then
    return 'windows, 32-bit'
  end
  local name, a, b, chip = tag:match('^(%a+)_(%d+)_(%d+)_(.+)$')
  if not name then
    name, chip = tag:match('^(%a+%d*)_(.+)$')
    a, b = (many[(name or ''):match('^manylinux(%d+)$')] or ''):match('^(%d+)%.(%d+)$')
    name = a and 'manylinux' or name
  end
  local system = ({
    manylinux = a and ('linux with glibc %s.%s or later'):format(a, b),
    musllinux = a and ('linux with musl %s.%s or later, like alpine'):format(a, b),
    macosx = a and ('macos %s or later'):format(tonumber(a) > 10 and a or a .. '.' .. b),
    linux = 'linux',
    win = 'windows',
  })[name]
  return system and ('%s, %s'):format(system, name == 'macosx' and chip == 'arm64' and 'apple chips' or name == 'macosx' and chip == 'x86_64' and 'intel' or chips[chip] or chip)
end

local pythons = { cp = '', pp = 'pypy ' }

-- numpy-2.1.0-cp312-cp312-manylinux_2_17_x86_64.manylinux2014_x86_64.whl
local wheel = {
  name = 'python package',
  find = function(line, init)
    if line:find('.whl', init, true) then
      return line:find('%f[%w][%w_.]+%-[%w_.!+]+%-[%w_.-]+%-[%w_.]+%-[%w_.]+%.whl%f[%W]', init)
    end
  end,
  explain = function(text)
    local python, abi, tags = text:match('%-([%w.]+)%-([%w_.]+)%-([%w_.]+)%.whl$')
    if not python then
      return
    end
    local system = platform(tags:match('^[^.]+')) or tags
    local kind, major, minor = python:match('^(%a%a)(%d)(%d+)')
    local words = python:find('py3', 1, true) and (python:find('py2', 1, true) and 'any python' or 'any python 3') or python == 'py2' and 'any python 2'
    if pythons[kind] then
      words = ('%s%s.%s%s'):format(pythons[kind], major, minor, abi == 'abi3' and ' or later' or abi:find('%dt$') and ' without the gil' or ' only')
    end
    words = words or python
    return {
      title = 'python package',
      short = (words:find('^any') and words or 'python ' .. words) .. ', on ' .. system,
      rows = { { 'python', words }, { 'system', system } },
    }
  end,
}

local browsers = {
  { 'Edg%a*/', 'edge' }, { 'OPR/', 'opera' }, { 'Vivaldi/', 'vivaldi' }, { 'SamsungBrowser/', "samsung's browser" },
  { 'YaBrowser/', "yandex' browser" }, { 'Electron/', 'a program made with electron' }, { 'HeadlessChrome/', 'chrome without a window, so likely a script,' },
  { 'FxiOS/', 'firefox' }, { 'Firefox/', 'firefox' }, { 'CriOS/', 'chrome' }, { 'Chrome/', 'chrome' }, { 'Trident/.*rv:', 'internet explorer' },
  { 'MSIE ', 'internet explorer' }, { 'Version/', 'safari' },
}

local function system_of(text)
  local nt = text:match('Windows NT ([%d.]+)')
  if nt then
    local major, minor = nt:match('(%d+)%.(%d+)')
    return nt == '10.0' and 'windows 10 or 11' or versions.winnt[(tonumber(major) or 0) * 256 + (tonumber(minor) or 0)] or 'windows'
  elseif text:find('iPhone', 1, true) or text:find('iPad', 1, true) then
    local safari = tonumber(text:match('Version/(%d+)'))
    local major, minor = text:match('OS (%d+)_(%d+)')
    -- safari stopped saying the version of ios in ios 26
    local ios = safari and safari >= 26 and tostring(safari) or major and major .. '.' .. minor
    return (text:find('iPad', 1, true) and 'an ipad' or 'an iphone') .. (ios and ' with ios ' .. ios or '')
  elseif text:find('Mac OS X', 1, true) then
    return 'a mac'
  elseif text:find('Android', 1, true) then
    local v = text:match('Android (%d+)')
    return 'android' .. (v and not text:find('Android 10; K', 1, true) and ' ' .. v or '')
  end
  return text:find('CrOS', 1, true) and 'a chromebook' or text:find('Linux', 1, true) and 'linux' or nil
end

local agent = {
  name = 'user agent',
  find = util.patterns('Mozilla/%d%.0 [^"\']*[^"\'%s]'),
  explain = function(text)
    local bot = text:match('(%a[%w._-]*[bB]ot[%w-]*)') or text:match('compatible; ([%w._-]+)') or text:match('(%a[%w._-]*[sS]pider[%w-]*)')
    if bot and bot ~= 'MSIE' then
      return { title = 'user agent', short = 'a program, ' .. bot:lower(), rows = { { 'program', bot:lower() .. ', going by the name it gives itself' } } }
    end
    for _, browser in ipairs(browsers) do
      local v = text:match(browser[1] .. '(%d+)')
      if v then
        local words = browser[2] .. ' ' .. v
        local system = system_of(text)
        return { title = 'user agent', short = words .. (system and ' on ' .. system or ''), rows = { { 'browser', words }, system and { 'system', system } or nil } }
      end
    end
  end,
}

---@type whatis.Kind[]
return { version, wheel, agent }
