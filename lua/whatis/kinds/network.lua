local util = require('whatis.util')

local floor = math.floor

-- the first range an address falls in decides what it's for
local networks = {
  { '169.254.169.254', 32, 'link-local, where cloud machines ask for their metadata' },
  { '169.254.170.2', 32, 'link-local, where containers in aws ecs ask for their credentials' },
  { '169.254.170.23', 32, 'link-local, where pods in aws eks ask for their credentials' },
  { '169.254.169.253', 32, "link-local, aws' dns" },
  { '169.254.169.123', 32, "link-local, aws' clock (ntp)" },
  { '169.254.20.10', 32, "link-local, where kubernetes' dns cache on a node usually listens" },
  { '168.63.129.16', 32, "public, but means azure's dns and health checks in every azure network" },
  { '100.100.100.100', 32, "shared, tailscale's dns" },
  { '100.100.100.200', 32, 'shared, where machines in alibaba cloud ask for their metadata' },
  { '0.0.0.0', 32, 'every address of this machine, when listening' },
  { '255.255.255.255', 32, 'everyone on the local network (broadcast)' },
  { '1.1.1.1', 32, "public, cloudflare's dns" },
  { '1.0.0.1', 32, "public, cloudflare's dns" },
  { '8.8.8.8', 32, "public, google's dns" },
  { '8.8.4.4', 32, "public, google's dns" },
  { '9.9.9.9', 32, "public, quad9's dns" },
  { '208.67.222.222', 32, 'public, opendns' },
  { '208.67.220.220', 32, 'public, opendns' },
  { '4.2.2.2', 32, 'public, an old dns of level 3' },
  { '10.0.2.2', 32, 'private, often the host as seen from an android emulator, qemu or virtualbox' },
  { '10.0.2.3', 32, 'private, often the dns as seen from an android emulator, qemu or virtualbox' },
  { '10.0.2.15', 32, 'private, often an android emulator or a machine in qemu or virtualbox' },
  { '10.96.0.1', 32, 'private, usually the api of a kubernetes cluster' },
  { '10.96.0.10', 32, 'private, usually the dns of a kubernetes cluster' },
  { '10.43.0.1', 32, 'private, usually the api of a k3s cluster' },
  { '10.43.0.10', 32, 'private, usually the dns of a k3s cluster' },
  { '172.17.0.1', 32, 'private, usually the host as seen from a docker container' },
  { '172.17.0.0', 16, "private, docker's default network" },
  { '192.168.65.254', 32, 'private, often the host as seen from a container in docker desktop' },
  { '192.168.122.1', 32, 'private, usually the host as seen from a virtual machine in libvirt' },
  { '192.168.122.0', 24, "private, libvirt's default network" },
  { '192.168.49.2', 32, 'private, usually a minikube cluster' },
  { '192.168.4.1', 32, 'private, often an esp32 or esp8266 with its own wi-fi' },
  { '127.0.0.53', 32, "loopback, systemd's dns" },
  { '127.0.0.11', 32, "loopback, docker's dns inside of a container" },
  { '127.0.1.1', 32, 'loopback, debian and ubuntu give it to the name of this machine' },
  { '224.0.0.1', 32, 'multicast, every device' },
  { '224.0.0.2', 32, 'multicast, every router' },
  { '224.0.0.5', 32, 'multicast, routers with ospf' },
  { '224.0.0.18', 32, 'multicast, spare routers (vrrp)' },
  { '224.0.0.22', 32, 'multicast, who joins which group (igmp)' },
  { '224.0.0.251', 32, 'multicast, finding devices like name.local (mdns)' },
  { '224.0.0.252', 32, 'multicast, finding windows machines by name (llmnr)' },
  { '239.255.255.250', 32, 'multicast, finding devices (ssdp, upnp)' },
  { '10.0.0.0', 8, 'private' },
  { '172.16.0.0', 12, 'private' },
  { '192.168.0.0', 16, 'private' },
  { '127.0.0.0', 8, 'loopback, this machine' },
  { '169.254.0.0', 16, 'link-local, used when there is no dhcp' },
  { '100.64.0.0', 10, 'shared by isps for carrier-grade nat, also used by tailscale' },
  { '192.0.2.0', 24, 'reserved for documentation' },
  { '198.51.100.0', 24, 'reserved for documentation' },
  { '203.0.113.0', 24, 'reserved for documentation' },
  { '198.18.0.0', 15, 'reserved for benchmarks' },
  { '224.0.0.0', 4, 'multicast' },
  { '240.0.0.0', 4, 'reserved' },
  { '0.0.0.0', 8, 'reserved' },
}

local function to_ip(n)
  return ('%d.%d.%d.%d'):format(floor(n / 2 ^ 24), floor(n / 2 ^ 16) % 256, floor(n / 256) % 256, n % 256)
end

local function from_ip(text)
  local n = 0
  for part in text:gmatch('%d+') do
    if #part > 3 or tonumber(part) > 255 then
      return
    end
    n = n * 256 + tonumber(part)
  end
  return n
end

for _, net in ipairs(networks) do
  net.first = from_ip(net[1])
end

-- a note that says "public" after every line of a log doesn't help anyone
local function worth_a_note(what)
  return what ~= 'public' and what ~= 'private' and what or nil
end

local function purpose(n, prefix)
  if prefix == 0 then
    return 'every ipv4 address there is'
  end
  for _, net in ipairs(networks) do
    local size = 2 ^ (32 - net[2])
    if (prefix or 32) >= net[2] and floor(n / size) == net.first / size then
      return net[3]
    end
  end
  return 'public'
end

local ipv4 = {
  name = 'ip',
  find = function(line, init)
    local s, e = line:find('%f[%w.]%d+%.%d+%.%d+%.%d+%f[^%d]', init)
    if not s then
      return
    end
    if line:find('^%.%d', e + 1) then -- a fifth part means it's a version number
      return s, line:match('^[%d.]*()', e + 1) - 1
    end
    local prefix = line:match('^/%d%d?%f[%W]', e + 1)
    return s, e + (prefix and #prefix or 0)
  end,
  explain = function(text)
    local address, prefix = text:match('^(%d+%.%d+%.%d+%.%d+)/?(%d*)$')
    local n = address and from_ip(address)
    prefix = tonumber(prefix)
    if not n or (prefix and prefix > 32) then
      return
    end
    local what = purpose(n, prefix)
    if not prefix then
      for bits = 8, 31 do
        if n == 2 ^ 32 - 2 ^ (32 - bits) then
          return {
            title = 'netmask',
            short = '/' .. bits,
            rows = { { 'same as', '/' .. bits }, { 'addresses', util.commas(2 ^ (32 - bits)) } },
          }
        end
      end
      return { title = 'ip address', short = worth_a_note(what), rows = { { 'kind', what } } }
    end
    local size = 2 ^ (32 - prefix)
    local first = n - n % size
    local range = size == 1 and to_ip(first) or to_ip(first) .. ' to ' .. to_ip(first + size - 1)
    local rows = {
      { 'range', range },
      { 'addresses', util.commas(size) },
      { 'netmask', to_ip(2 ^ 32 - size) },
      { 'kind', what },
    }
    if first ~= n then
      table.insert(rows, 1, { 'network', to_ip(first) .. '/' .. prefix })
    end
    return { title = 'ip range', short = range, rows = rows }
  end,
}

-- the eight groups of an ipv6 address as numbers
local function from_ipv6(text)
  local head, tail = text:match('^(.*:)(%d+%.%d+%.%d+%.%d+)$')
  if head then -- ::ffff:10.0.0.1
    local n = from_ip(tail)
    if not n then
      return
    end
    text = head .. ('%x:%x'):format(floor(n / 65536), n % 65536)
  end
  local function groups(part)
    local out = {}
    for g in (part == '' and '' or part .. ':'):gmatch('([^:]*):') do
      if not g:find('^%x%x?%x?%x?$') then
        return
      end
      out[#out + 1] = tonumber(g, 16)
    end
    return out
  end
  local left, right = text:match('^(.-)::(.*)$')
  local a, b = groups(left or text), groups(right or '')
  if not a or not b or (left and #a + #b > 7) or (not left and #a ~= 8) then
    return
  end
  for _ = 1, 8 - #a - #b do
    a[#a + 1] = 0
  end
  return vim.list_extend(a, b)
end

local function to_ipv6(g)
  local text = ':' .. table.concat(vim.tbl_map(function(n)
    return ('%x'):format(n)
  end, g), ':') .. ':'
  for n = 8, 2, -1 do -- the longest run of zeros gets left out
    local s, e = text:find((':0'):rep(n) .. ':', 1, true)
    if s then
      text = text:sub(1, s) .. ':' .. text:sub(e + 1)
      break
    end
  end
  text = text:find('^::') and text or text:sub(2)
  return text:find('::$') and text or text:sub(1, -2)
end

-- the first or last address of a range
local function edge(g, prefix, last)
  local out = {}
  for i, n in ipairs(g) do
    local size = 2 ^ (16 - math.min(math.max(prefix - (i - 1) * 16, 0), 16))
    out[i] = n - n % size + (last and size - 1 or 0)
  end
  return out
end

local networks6 = {
  { '::1', 128, 'loopback, this machine' },
  { '::', 128, 'every address of this machine, when listening' },
  { '::ffff:0:0', 96, 'an ipv4 address written as ipv6' },
  { '64:ff9b::', 96, 'an ipv4 address reached from ipv6 (nat64)' },
  { '2001:db8::', 32, 'reserved for documentation' },
  { '3fff::', 20, 'reserved for documentation' },
  { '2002::', 16, 'an old way to reach ipv6 over ipv4 (6to4)' },
  { '2000::', 3, 'public' },
  { 'fc00::', 7, 'private (unique local)' },
  { 'fe80::', 10, 'link-local, only works inside one network' },
  { 'ff00::', 8, 'multicast' },
}

local function purpose6(g, prefix)
  if prefix == 0 then
    return 'every ipv6 address there is'
  end
  for _, net in ipairs(networks6) do
    if prefix >= net[2] and vim.deep_equal(edge(g, net[2]), from_ipv6(net[1])) then
      return net[3]
    end
  end
  return 'reserved'
end

-- x[::2] and image[:, ::1] are slices in python
local function in_slice(line, s)
  return line:sub(1, s - 1):find('[%w_%)%]]%[[^%[%]]*$') ~= nil
end

local host_words = { 'host', 'listen', 'bind', 'addr', 'inet', 'loopback', 'ipv?6?%f[%A]', 'server' }

-- a::b is more likely c++ than an address, and eight groups of two are more likely bytes
local function likely(text, line, s, e, ctx)
  if ctx.asked or line:find('^/%d', e + 1) then
    return true
  elseif in_slice(line, s) then
    return false
  elseif text == '::' or text == '::1' then
    local quoted = line:find('^["\']', s - 1) and line:find('^["\']', e + 1)
    local boxed = line:find('^%[', s - 1) and line:find('^%]', e + 1)
    -- int [::1] is a type in cython
    boxed = boxed and (line:find('^%]:%d', e + 1) or not line:find('^%w ', s - 3))
    return quoted or boxed or (text == '::1' or line:find('^%[', s - 1)) and util.mentions(ctx, host_words)
  end
  return text:find('%x%x%x') ~= nil and (not text:find('::', 1, true) or text:find('%d') ~= nil)
end

local ipv6 = {
  name = 'ip',
  find = function(line, init, ctx)
    while true do
      local s, e = line:find('%f[%w:][%x:]*:[%x:.]*', init)
      if not s then
        return
      end
      local text = line:sub(s, e):gsub('%.+$', ''):gsub('([^:]):$', '%1')
      e = s + #text - 1
      if text:find(':[%x.]*:') and not line:find('^[%w_]', e + 1) and likely(text, line, s, e, ctx) and from_ipv6(text) then
        local prefix = line:match('^/%d%d?%d?%f[%W]', e + 1)
        return s, e + (prefix and #prefix or 0)
      end
      init = e + 1
    end
  end,
  explain = function(text)
    local address, prefix = text:match('^([^/]+)/?(%d*)$')
    local g = from_ipv6(address)
    prefix = tonumber(prefix)
    if not g or (prefix and prefix > 128) then
      return
    end
    local what = purpose6(g, prefix or 128)
    local rows = { { 'kind', what } }
    if what:find('^an ipv4') then
      local n = g[7] * 65536 + g[8]
      rows[2] = { 'ipv4', to_ip(n) .. ', ' .. purpose(n) }
    end
    if not prefix or prefix == 128 then
      return { title = 'ip address', short = worth_a_note(what), rows = rows }
    end
    local first = edge(g, prefix)
    local range = to_ipv6(first) .. ' to ' .. to_ipv6(edge(g, prefix, true))
    table.insert(rows, 1, { 'range', range })
    table.insert(rows, 2, { 'addresses', '2^' .. 128 - prefix })
    if prefix < 64 then
      table.insert(rows, 3, { 'networks', util.commas(2 ^ (64 - prefix)) .. ' of size /64' })
    end
    if not vim.deep_equal(first, g) then
      table.insert(rows, 1, { 'network', to_ipv6(first) .. '/' .. prefix })
    end
    return { title = 'ip range', short = range, rows = rows }
  end,
}

local ports = require('whatis.ports')

local port_words = { '%f[%a]ports?%f[%A]', 'listen', 'expose' }
local code_files = { 'py', 'js', 'ts', 'jsx', 'tsx', 'c', 'h', 'cc', 'cpp', 'go', 'rs', 'rb', 'lua', 'java', 'kt', 'cs', 'php', 'vim', 'sh' }

-- localhost:5432 and 5432:5432, but not 22:15:30 or main.py:80
local function after_host(line, s, e)
  local host = line:find('^:', math.max(s - 1, 1)) and line:sub(math.max(s - 60, 1), s - 1):match('([%w._-]*%]?):$')
  if host and host ~= '' and not host:find('^%d%d?$') then
    return not vim.list_contains(code_files, host:match('%.(%a+)$'))
  end
  return line:find('^:%d%d%d', e + 1) ~= nil
end

-- right before the number, port=5432 or ssh -p 2222 leaves no doubt
local surely_port = {
  '%f[%a]port["\']?%]?%s*[:=|]+%s*["\']?$', 'expose%s+$', 'listen%s+$', 'listen%($', 'ssh%s.*%-p%s*$', '%f[%w]nc%s.*%s$',
  'telnet%s.*%s$', '%f[%a]port%s+$',
}

local names_with_port = { 'Ports?%f[%A]' }
local programs = { '%f[%w]ssh%s', '%f[%w]nc%s', 'telnet%s' }

local port = {
  name = 'port',
  rank = 2,
  find = util.patterns('%f[%w]%d+%f[%W]'),
  explain = function(text, ctx, s, e)
    local words = not text:find('^0') and ports[tonumber(text)]
    if not words then
      return
    end
    local said = util.mentions(ctx, port_words) or util.mentions(ctx, names_with_port, true)
    local before = (said or util.mentions(ctx, programs)) and ctx.lower:sub(math.max(s - 40, 1), s - 1)
    local sure = before and vim.iter(surely_port):any(function(p)
      return before:find(p) ~= nil
    end)
    if sure or said or after_host(ctx.line, s, e) then
      return { title = 'port', short = words, rows = { { 'usually', words } }, rank = sure and not ctx.asked and 1 or 2 }
    end
  end,
}

local macs = {
  ['000000000000'] = 'nobody, like the loopback interface',
  ['ffffffffffff'] = 'everyone on the local network (broadcast)',
  ['020000000000'] = 'what android and ios tell an app instead of the real one',
  ['0180c2000000'] = 'switches, so they find loops (spanning tree)',
  ['0180c2000002'] = 'switches, for using several cables as one (lacp)',
  ['0180c2000003'] = 'switches, for signing in to the network (802.1x)',
  ['0180c200000e'] = 'neighbors, for telling them who they are (lldp)',
  ['01000ccccccc'] = "neighbors, for telling them who they are (cisco's cdp)",
  ['01000ccccccd'] = "switches, so they find loops (cisco's spanning tree)",
  ['01005e000001'] = 'every device with ipv4',
  ['01005e000016'] = 'routers, for who joins which group (igmp)',
  ['01005e0000fb'] = 'every device that can be found like name.local (mdns)',
  ['01005e0000fc'] = 'windows machines that can be found by name (llmnr)',
  ['01005e7ffffa'] = 'every device that can be found with ssdp (upnp)',
  ['333300000001'] = 'every device with ipv6',
  ['333300000002'] = 'every router with ipv6',
  ['333300000016'] = 'routers, for who joins which group (mld)',
  ['3333000000fb'] = 'every device that can be found like name.local (mdns)',
  ['333300010002'] = 'servers that give out ipv6 addresses (dhcpv6)',
}

-- software often puts an ip address into the mac address
local with_ip = {
  ['0242'] = 'a container in docker', ['0a58'] = 'a pod in kubernetes', ['4201'] = 'a machine in google cloud',
}

---@return string words
---@return string? ip
---@return boolean? plain an address that doesn't say anything special
local function device(h)
  if macs[h] then
    return macs[h]
  end
  local last = {}
  for part in h:sub(5):gmatch('%x%x') do
    last[#last + 1] = tonumber(part, 16)
  end
  local ip = table.concat(last, '.')
  if with_ip[h:sub(1, 4)] and purpose(from_ip(ip)):find('^private') then
    return with_ip[h:sub(1, 4)], ip
  elseif h:find('^01005e') then
    return 'a group of devices (multicast for ipv4)'
  elseif h:find('^3333ff') then
    return 'devices whose ipv6 address ends in ' .. h:sub(7, 8) .. ':' .. h:sub(9)
  elseif h:find('^3333') then
    return 'a group of devices (multicast for ipv6)'
  elseif h:find('^00005e0001') then
    return 'a router with a spare one (vrrp), number ' .. last[4]
  elseif h:find('^00000c07ac') then
    return "a router with a spare one (cisco's hsrp), number " .. last[4]
  end
  local known = require('whatis.codes').devices[h:sub(1, 6)]
  local first = tonumber(h:sub(1, 2), 16)
  if known then
    return known
  elseif first % 2 == 1 then
    return 'a group of devices (multicast)'
  elseif first % 4 == 2 then
    return 'a device or virtual machine that made its address up, like phones do'
  end
  local maker = h:gsub('^(%x%x)(%x%x)(%x%x).*', '%1:%2:%3')
  return ('a device, %s stands for who made it'):format(maker), nil, true
end

local two = '%x%x'
local mac = {
  name = 'mac address',
  find = function(line, init)
    -- a longer one is a fingerprint or something else
    for _, sep in ipairs({ ':', '%-' }) do
      local at = init
      while true do
        local s, e = line:find('%f[%w]' .. table.concat({ two, two, two, two, two, two }, sep) .. '%f[^%w]', at)
        if not s then
          break
        end
        local before, after = line:sub(math.max(s - 1, 0), s - 1), line:sub(e + 1, e + 2)
        if not before:find('^' .. sep) and not after:find('^' .. sep .. '%x') then
          return s, e
        end
        at = line:match('^[%x:-]*()', e + 1)
      end
    end
    return line:find('%f[%w]%x%x%x%x%.%x%x%x%x%.%x%x%x%x%f[^%w.]', init)
  end,
  explain = function(text, ctx)
    local h = text:gsub('[:.-]', ''):lower()
    if text:find('^%d+%.%d+%.%d+$') and not ctx.asked and not ctx.lower:find('mac', 1, true) then
      return
    end
    local words, ip, plain = device(h)
    return {
      title = 'mac address',
      short = not plain and words or nil,
      rows = { { 'belongs to', words }, ip and { 'ip', ip } or nil },
      rank = plain and 2 or 1,
    }
  end,
}

-- MAC= in the logs of iptables has the receiver, the sender and the ethernet type after each other
local packet = {
  name = 'mac address',
  find = function(line, init)
    local _, _, s, e = line:find('MAC=()%x%x[%x:]+()', init)
    return s, s and e - 1
  end,
  explain = function(text)
    local h = text:gsub(':', ''):lower()
    if #h ~= 28 then
      return
    end
    local function show(part)
      return part:gsub('(%x%x)', '%1:'):sub(1, -2)
    end
    local to, from, sort = h:sub(1, 12), h:sub(13, 24), h:sub(25)
    return {
      title = 'mac addresses',
      rows = {
        { 'to', show(to) .. ', ' .. device(to) }, { 'from', show(from) .. ', ' .. device(from) },
        { 'type', require('whatis.codes').ethernet[sort] or ('0x' .. sort) },
      },
    }
  end,
}

local statuses = {
  [100] = 'continue', [101] = 'switching protocols', [102] = 'processing', [103] = 'early hints',
  [200] = 'ok', [201] = 'created', [202] = 'accepted', [203] = 'non-authoritative information', [204] = 'no content',
  [205] = 'reset content', [206] = 'partial content', [207] = 'multi-status', [208] = 'already reported',
  [300] = 'multiple choices', [301] = 'moved permanently', [302] = 'found', [303] = 'see other', [304] = 'not modified',
  [307] = 'temporary redirect, keeps the method', [308] = 'permanent redirect, keeps the method',
  [400] = 'bad request', [401] = 'unauthorized, not signed in', [402] = 'payment required',
  [403] = 'forbidden, signed in or not', [404] = 'not found', [405] = 'method not allowed', [406] = 'not acceptable',
  [407] = 'proxy authentication required', [408] = 'request timeout', [409] = 'conflict', [410] = 'gone for good',
  [411] = 'length required', [412] = 'precondition failed', [413] = 'content too large', [414] = 'uri too long',
  [415] = 'unsupported media type', [416] = 'range not satisfiable', [417] = 'expectation failed', [418] = "i'm a teapot",
  [419] = 'page expired, the csrf token is too old (laravel)', [420] = 'too many requests (old twitter)',
  [421] = 'misdirected request', [422] = 'unprocessable content', [423] = 'locked', [424] = 'failed dependency',
  [425] = 'too early', [426] = 'upgrade required', [428] = 'precondition required', [429] = 'too many requests',
  [431] = 'request header fields too large', [451] = 'unavailable for legal reasons',
  [444] = 'hung up without an answer (nginx)', [460] = 'the client hung up before the answer (aws load balancer)',
  [463] = 'more than 30 addresses in x-forwarded-for (aws load balancer)', [464] = 'the wrong http version (aws load balancer)',
  [494] = 'the headers are too big (nginx)', [495] = "the client's certificate is not valid (nginx)",
  [496] = 'the client sent no certificate (nginx)', [497] = 'plain http on a port for https (nginx)',
  [499] = 'the client hung up before the answer (nginx)',
  [500] = 'internal server error', [501] = 'not implemented', [502] = 'bad gateway', [503] = 'service unavailable',
  [504] = 'gateway timeout', [505] = 'http version not supported', [507] = 'insufficient storage', [508] = 'loop detected',
  [511] = 'network authentication required',
  [520] = 'unknown error from the origin (cloudflare)', [521] = 'the origin is down (cloudflare)',
  [522] = 'connecting to the origin timed out (cloudflare)', [523] = "the origin can't be reached (cloudflare)",
  [524] = 'the origin took too long to answer (cloudflare)', [525] = 'tls handshake with the origin failed (cloudflare)',
  [526] = "the origin's certificate is not valid (cloudflare)",
  [529] = 'overloaded, try again later', [530] = 'cloudflare has its own error, 1xxx in the page says which',
  [561] = 'signing in failed (aws load balancer)', [598] = 'reading took too long, said by some proxies',
  [599] = 'connecting took too long, said by some proxies',
}
local http_words = {
  'http', 'status', 'response', 'request', '%f[%w]code', 'abort%(', 'writeheader', 'c%.json%(', '%f[%w]statu?s?s?%f[%W]',
  '%f[%w]get%f[%W]', '%f[%w]post%f[%W]', '%f[%w]put%f[%W]', '%f[%w]delete%f[%W]',
}
-- the same for res.status === 404 and sendStatus(404)
local surely_status = {
  'status_?c?o?d?e?["\']?%s*[:=!]+%s*$', 'status_?c?o?d?e?%(%s*$', 'http%s$', 'http/[%d.]+"?%s$', 'writeheader%($', '%f[%w]abort%($', 'c%.json%($',
}

local status = {
  name = 'http status',
  rank = 2,
  find = util.patterns('%f[%w][1-5]%d%d%f[%W]'),
  explain = function(text, ctx, s)
    local words = statuses[tonumber(text)]
    if words and util.mentions(ctx, http_words) then
      local before = ctx.lower:sub(math.max(s - 24, 1), s - 1)
      if before:find('domain%W+%a+%W*$') or before:find('exit') then -- apple's errors, "PKInstallErrorDomain Code=100"
        return
      end
      local sure = not ctx.asked and vim.iter(surely_status):any(function(p)
        return before:find(p) ~= nil
      end)
      return { title = 'http status', short = words, rows = { { 'means', words } }, rank = sure and 1 or 2 }
    end
  end,
}

---@type whatis.Kind[]
return { packet, mac, ipv4, ipv6, port, status }
