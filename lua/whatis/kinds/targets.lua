-- what a program gets built for, like x86_64-unknown-linux-musl and linux/arm64
local util = require('whatis.util')

local processors = {
  x86_64 = '64-bit intel and amd', amd64 = '64-bit intel and amd', x86_64h = '64-bit intel from 2013 on (haswell)', i386 = '32-bit intel and amd', i486 = '32-bit intel and amd', i586 = '32-bit intel and amd, back to the pentium',
  i686 = '32-bit intel and amd', ['386'] = '32-bit intel and amd', x86 = '32-bit intel and amd', x64 = '64-bit intel and amd',
  aarch64 = '64-bit arm', arm64 = '64-bit arm', arm64e = '64-bit arm with signed pointers, in newer iphones and macs', arm64ec = '64-bit arm that can be mixed with programs for intel', aarch64_be = '64-bit arm, big end first',
  arm = '32-bit arm', armv5te = '32-bit arm, version 5', armv6 = '32-bit arm, version 6', armv7 = '32-bit arm, version 7', armv7a = '32-bit arm, version 7', armv7l = '32-bit arm, version 7', armv7s = '32-bit arm in the iphone 5', armv7k = 'the first apple watches', armeb = '32-bit arm, big end first',
  thumbv6m = 'small arm chips like the cortex-m0 (rp2040, nrf51)', thumbv7m = 'small arm chips like the cortex-m3 (stm32f1)', thumbv7em = 'small arm chips like the cortex-m4 and m7 (stm32f4, nrf52)',
  ['thumbv8m.base'] = 'small arm chips like the cortex-m23', ['thumbv8m.main'] = 'small arm chips like the cortex-m33 (rp2350, nrf91)',
  riscv64gc = '64-bit risc-v', riscv64 = '64-bit risc-v', riscv32 = '32-bit risc-v', riscv32i = 'small risc-v chips', riscv32im = 'small risc-v chips', riscv32imc = 'small risc-v chips like the esp32-c3', riscv32imac = 'small risc-v chips like the esp32-c6', riscv32gc = '32-bit risc-v',
  powerpc64le = '64-bit power', ppc64le = '64-bit power', powerpc64 = '64-bit power, big end first', ppc64 = '64-bit power, big end first', powerpc = '32-bit power', ppc = '32-bit power', s390x = 'ibm mainframes',
  mips = '32-bit mips, big end first, as in old routers', mipsel = '32-bit mips, as in many routers', mips64 = '64-bit mips, big end first', mips64el = '64-bit mips', mipsle = '32-bit mips, as in many routers', mips64le = '64-bit mips',
  loongarch64 = 'loongson from china', loong64 = 'loongson from china', sparc64 = 'sparc', sparcv9 = 'sparc', wasm32 = 'webassembly', wasm64 = 'webassembly with 64-bit addresses', wasm = 'webassembly', avr = 'avr chips, as in many arduinos', xtensa = 'the esp32 and esp8266',
  bpfel = 'ebpf, small programs inside of the linux kernel', nvptx64 = 'nvidia graphics cards', msp430 = 'msp430 chips', hexagon = 'the signal processor in qualcomm chips',
}

local systems = {
  linux = 'linux', darwin = 'macos', macos = 'macos', macosx = 'macos', windows = 'windows', win32 = 'windows', mingw32 = 'windows', ios = 'ios', tvos = 'apple tv', watchos = 'apple watch', visionos = 'apple vision', xros = 'apple vision', freebsd = 'freebsd', netbsd = 'netbsd', openbsd = 'openbsd',
  dragonfly = 'dragonfly bsd', solaris = 'solaris', illumos = 'illumos', fuchsia = 'fuchsia', redox = 'redox', haiku = 'haiku', android = 'android', cygwin = 'cygwin on windows', uefi = 'uefi, so before a system starts,', emscripten = 'browsers, with emscripten',
  wasi = 'programs like wasmtime, outside of browsers (wasi)', wasip1 = 'programs like wasmtime, outside of browsers (wasi)', wasip2 = 'programs like wasmtime, outside of browsers (wasi)', none = 'no system at all', hermit = 'hermit', aix = 'aix', js = 'browsers and node',
}

local libraries = {
  gnu = 'glibc. the program needs one that is at least as new as where it was built', gnueabi = 'glibc, floats are done in software', gnueabihf = 'glibc, floats are done in hardware', gnuabi64 = 'glibc', gnuspe = 'glibc', gnux32 = 'glibc, with 32-bit pointers',
  musl = 'musl. rust builds it into the program, which then runs on any linux', musleabi = 'musl, floats are done in software', musleabihf = 'musl, floats are done in hardware', uclibc = 'uclibc, for small devices', uclibceabihf = 'uclibc, floats are done in hardware', ohos = 'the one of openharmony',
  msvc = "microsoft's, so it needs the build tools of visual studio", gnullvm = 'mingw, built with llvm', android = 'the one of android (bionic)', androideabi = 'the one of android (bionic)',
  eabi = 'none, floats are done in software', eabihf = 'none, floats are done in hardware', elf = 'none',
}

local makers = { unknown = true, pc = true, apple = true, linux = true, nvidia = true, w64 = true, uwp = true, win7 = true, alpine = true, redhat = true, suse = true, esp = true, none = true, fortanix = true, sun = true, wrs = true, ibm = true, espressif = true }

local macs = { ['64-bit arm'] = 'macs with apple chips', ['64-bit intel and amd'] = 'macs with intel chips' }
local two = { linux = true, macos = true, windows = true, freebsd = true } -- x86_64-linux, the way nix writes it
local tools = { gcc = true, g = true, cc = true, clang = true, ld = true, ar = true, as = true, nm = true, strip = true, objcopy = true, objdump = true, gdb = true, ranlib = true, readelf = true, size = true, cpp = true, gfortran = true }

local function first_letters(text)
  return text:match('^[%a]+[%a_]*') or ''
end

---@param text string
---@return whatis.Answer?
local function triple(text)
  local parts = vim.split(text, '-', { plain = true })
  local cpu = processors[parts[1]]
  if not cpu or #parts < 2 or #parts > 5 then
    return
  end
  local system, library, unknown, named, extra
  for i = 2, #parts do
    local part = parts[i]
    local base = first_letters(part) -- darwin23.1.0 and android21
    if base == 'wasip' then
      base = part:match('^wasip%d') or base
    end
    if base:find('^android') and i > 1 then
      system, library = 'android', libraries.android
    elseif part == 'unknown' then
      unknown = true
    elseif part == 'sim' or part == 'simulator' then
      extra = ' in the simulator'
    elseif part == 'macabi' then
      extra = ' apps on macs (catalyst)'
    elseif i > 2 and libraries[part] or i > 2 and system and libraries[base] then
      library = libraries[part] or libraries[base]
      named = part
    elseif (systems[part] or systems[base]) and not (system and base == 'none') then
      system = system and system ~= systems.linux and system or systems[part] or systems[base]
    elseif not makers[part] and not (i == 2 and #parts > 3) then
      return
    end
  end
  local web = parts[1]:find('^wasm') ~= nil
  if not system and web and unknown then
    system = 'no system at all, like in browsers'
  end
  if not system or #parts == 2 and not web and not two[system] then
    return
  end
  local on = system == 'macos' and macs[cpu] or nil
  local short = on or web and (system:find('^no system') and 'webassembly without a system, like in browsers' or 'webassembly for ' .. system)
    or (system == 'no system at all' and ('%s, without a system'):format(cpu) or ('%s%s on %s'):format(system, extra or '', cpu))
  if named == 'musl' then
    short = short .. ', with musl'
  elseif named == 'gnu' and system == 'linux' then
    short = short .. ', with glibc'
  elseif system == 'windows' and named then
    short = short .. (named == 'msvc' and ", with microsoft's tools" or ', with mingw')
  end
  local rows = { { 'runs on', short }, on and { 'processor', cpu } or nil }
  if library and not (system == 'windows' and named == 'gnu') then
    rows[#rows + 1] = { 'c library', library }
  elseif system == 'windows' and named == 'gnu' then
    rows[#rows + 1] = { 'c library', "mingw. it doesn't need visual studio" }
  end
  if unknown and parts[2] == 'unknown' then
    rows[#rows + 1] = { 'unknown', 'only says that it is not from one certain company' }
  end
  return { title = 'target', short = short, rows = rows }
end

local go = { linux = 'linux', darwin = 'macos', macos = 'macos', win32 = 'windows', windows = 'windows', freebsd = 'freebsd', openbsd = 'openbsd', netbsd = 'netbsd', android = 'android', js = 'browsers and node', wasip1 = 'wasi' }
local versions = { v5 = 'version 5', v6 = 'version 6, like the first raspberry pi', v7 = 'version 7', v8 = 'version 8', v9 = 'version 9' }

-- linux/arm64/v8 in docker and go, darwin-arm64 in node
---@param text string
---@return whatis.Answer?
local function pair(text)
  local system, cpu, version = text:match('^(%w+)[/-]([%w_]+)[/-]?(%w*)$')
  local words = ('%s on %s'):format(go[system], processors[cpu]) .. (versions[version] and cpu:find('^arm') and ', ' .. versions[version] or '')
  words = go[system] == 'macos' and macs[processors[cpu]] or words .. (version == 'musl' and ', with musl' or version == 'gnu' and ', with glibc' or '')
  return { title = 'target', short = words, rows = { { 'runs on', words } } }
end

---@param line string
---@param s integer where the name of the processor starts
---@return integer? e
local function end_of(line, s)
  local text = line:match('^[%w_.]+%-%a[%w_.]*%-?[%w_.]*%-?[%w_.]*%-?[%w_.]*', s)
  if not text then
    return
  end
  for dot, word in text:gmatch('()%.(%a*)') do
    if not text:find('^%d', dot + 1) and word ~= 'main' and word ~= 'base' then
      text = text:sub(1, dot - 1) -- .tar.gz
      break
    end
  end
  text = text:gsub('%-+$', '')
  local front, tool = text:match('^(.*)%-(%w+)$') -- arm-none-eabi-gcc
  text = tools[tool] and front or text
  return not line:find('^[%w-]', s + #text) and s + #text - 1 or tools[tool] and s + #text - 1 or nil
end

local find, explain = util.all_at_once(function(ctx)
  local found, line, last = {}, ctx.line, 0
  if not line:find('%w[/-]%l') and not line:find('%l[/-]386') then
    return found
  end
  for at, word, sign in line:gmatch('%f[%w_]()([%w_]+)%.?%l*([/-])') do
    local s = at --[[@as integer]]
    if s > last then
      local e, answer
      if sign == '-' and (processors[word] or processors[line:match('^[%w_]+%.%l+', s)]) then
        e = end_of(line, s)
        answer = e and triple(line:sub(s, e))
      elseif go[word] and line:sub(s + #word, s + #word) == sign and not line:sub(s - 1, s - 1):find(sign == '/' and '[/.]' or '[.]') then
        local cpu = line:match('^[%w_]+', s + #word + 1)
        if processors[cpu] then
          e = s + #word + #cpu
          local more = line:match(sign == '/' and '^/v%d%f[^%w/.]' or '^%-%l+%f[^%w]', e + 1)
          answer = (more or not line:find(sign == '/' and '^[%w/.]' or '^%w', e + 1)) and pair(line:sub(s, e + #(more or '')))
          e = e + #(more or '')
        end
      end
      if answer and e then
        found[#found + 1], last = { s = s, e = e, answer = answer }, e
      end
    end
  end
  return found
end)

---@type whatis.Kind[]
return { { name = 'target', rank = 1, find = find, explain = explain } }
