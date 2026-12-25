-- the parts of neovim that the plugin uses, so it can run without it: in the program and in the browser
vim = { g = {}, NIL = setmetatable({}, { __tostring = function() return 'null' end }) }

-- in some builds lua has 32-bit integers and neovim's never has, so big numbers get written and read by hand
local format, number = string.format, tonumber
local digits = '0123456789abcdefghijklmnopqrstuvwxyz'

local function in_base(n, base)
  local out = ''
  repeat
    local d = n % base
    out = digits:sub(d + 1, d + 1) .. out
    n = (n - d) / base
  until n == 0
  return out
end

if format('%x', 2 ^ 40) ~= '10000000000' then
  function string.format(text, ...)
    local args, i = { ... }, 0
    return (text:gsub('%%([-+ #0]*)(%d*)(%.?%d*)([%a%%])', function(flags, width, precision, kind)
      if kind == '%' then
        return '%'
      end
      i = i + 1
      local value, spec = args[i], '%' .. flags .. width .. precision
      if kind == 's' then
        return format(spec .. 's', tostring(value))
      elseif not kind:find('[dixXo]') or math.abs(value) < 2 ^ 31 then
        return format(spec .. kind, value)
      end
      local out = in_base(math.floor(math.abs(value)), kind == 'o' and 8 or kind:lower() == 'x' and 16 or 10)
      out = (value < 0 and '-' or '') .. (kind == 'X' and out:upper() or out)
      return ((flags:find('0') and '0' or ' '):rep((number(width) or 0) - #out)) .. out
    end))
  end
end

-- lua 5.4 has 64-bit integers, which it doesn't round like everything else does
local function rounded(value)
  local n = number(value)
  if type(value) == 'string' and #value > 15 and math.type and math.type(n) == 'integer' then
    local float = number(vim.trim(value) .. '.0')
    return math.abs(float) >= 2 ^ 53 and float or n
  end
  return n
end

if number('ffffffffff', 16) ~= 2 ^ 40 - 1 or math.type then
  function tonumber(value, base)
    if not base or base == 10 then
      return rounded(value)
    end
    local n = 0.0
    local text = tostring(value):lower():gsub(base == 16 and '^0x' or '^$', '')
    for c in text:gmatch('.') do
      local d = digits:find(c, 1, true)
      if not d or d > base then
        return nil
      end
      n = n * base + d - 1
    end
    return text ~= '' and (n < 2 ^ 53 and math.floor(n) or n) or nil
  end
end

function vim.trim(text)
  return text:match('^%s*(.-)%s*$')
end

function vim.pesc(text)
  return (text:gsub('[%^%$%(%)%%%.%[%]%*%+%-%?]', '%%%0'))
end

function vim.startswith(text, start)
  return text:sub(1, #start) == start
end

function vim.split(text, sep, opts)
  local out, at = {}, 1
  while true do
    local s, e = text:find(sep, at, opts and opts.plain)
    if not s then
      out[#out + 1] = text:sub(at)
      return out
    end
    out[#out + 1] = text:sub(at, s - 1)
    at = e + 1
  end
end

function vim.tbl_filter(keep, list)
  local out = {}
  for _, v in ipairs(list) do
    if keep(v) then
      out[#out + 1] = v
    end
  end
  return out
end

function vim.tbl_map(change, list)
  local out = {}
  for k, v in pairs(list) do
    out[k] = change(v)
  end
  return out
end

function vim.tbl_keys(t)
  local out = {}
  for k in pairs(t) do
    out[#out + 1] = k
  end
  return out
end

function vim.tbl_values(t)
  local out = {}
  for _, v in pairs(t) do
    out[#out + 1] = v
  end
  return out
end

function vim.spairs(t)
  local keys, i = vim.tbl_keys(t), 0
  table.sort(keys)
  return function()
    i = i + 1
    return keys[i], t[keys[i]]
  end
end

function vim.tbl_extend(_, ...)
  local out = {}
  for _, t in ipairs({ ... }) do
    for k, v in pairs(t) do
      out[k] = v
    end
  end
  return out
end

function vim.list_extend(list, more, first)
  for i = first or 1, #more do
    list[#list + 1] = more[i]
  end
  return list
end

function vim.list_contains(list, value)
  for _, v in ipairs(list) do
    if v == value then
      return true
    end
  end
  return false
end

function vim.deepcopy(value)
  return type(value) == 'table' and vim.tbl_map(vim.deepcopy, value) or value
end

function vim.deep_equal(a, b)
  if type(a) ~= 'table' or type(b) ~= 'table' then
    return a == b
  end
  for k in pairs(vim.tbl_extend('force', a, b)) do
    if not vim.deep_equal(a[k], b[k]) then
      return false
    end
  end
  return true
end

function vim.iter(list)
  return {
    any = function(_, wanted)
      return #vim.tbl_filter(wanted, list) > 0
    end,
  }
end

-- letters of more than one byte
local function chars(text)
  local out, i = {}, 1
  while i <= #text do
    local b = text:byte(i)
    local n = b < 0xc2 and 1 or b < 0xe0 and 2 or b < 0xf0 and 3 or b < 0xf5 and 4 or 1
    if n > 1 and not text:sub(i + 1, i + n - 1):find('^' .. ('[\128-\191]'):rep(n - 1) .. '$') then
      n = 1
    end
    out[#out + 1] = text:sub(i, i + n - 1)
    i = i + n
  end
  return out
end

local function code(char)
  local b = char:byte()
  if #char == 1 then
    return b
  end
  local n = b % 2 ^ (7 - #char)
  for i = 2, #char do
    n = n * 64 + char:byte(i) % 64
  end
  return n
end

local invisible = {
  { 0x70f, 0x70f }, { 0x180b, 0x180e }, { 0x200b, 0x200f }, { 0x202a, 0x202e }, { 0x2060, 0x206f },
  { 0xd800, 0xdfff }, { 0xfeff, 0xfeff }, { 0xfff9, 0xfffb }, { 0xfffe, 0xffff },
}

vim.fn = {
  strchars = function(text)
    return #chars(text)
  end,
  strcharpart = function(text, from, len)
    return table.concat(chars(text), '', from + 1, math.min(from + len, #chars(text)))
  end,
  char2nr = function(text)
    return code(chars(text)[1])
  end,
  nr2char = function(n)
    if n < 0x80 then
      return string.char(n)
    end
    local out, top = '', 0x40
    repeat
      out, n, top = string.char(0x80 + n % 64) .. out, math.floor(n / 64), top / 2
    until n < top
    return string.char(0x100 - top * 2 + n) .. out
  end,
  strtrans = function(text)
    return table.concat(vim.tbl_map(function(char)
      local n = code(char)
      if n < 32 or n == 127 then
        return '^' .. (n == 127 and '?' or string.char(n + 64))
      elseif n > 127 and (#char == 1 or n < 160) then
        return ('<%02x>'):format(n)
      end
      for _, r in ipairs(invisible) do
        if n >= r[1] and n <= r[2] then
          return ('<%04x>'):format(n)
        end
      end
      return char
    end, chars(text)))
  end,
}

vim.base64 = {}
local base64 = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'

function vim.base64.decode(text)
  assert(#text % 4 == 0 and text:find('^[%w+/]*=?=?$'), 'not base64')
  -- the bits that don't fill a byte have to be 0
  assert(not text:find('[^AQgw]==$') and not text:find('[^AEIMQUYcgkosw048=]=$'), 'not base64')
  return (text:gsub('(.)(.)(.)(.)', function(...)
    local n, pad = 0, 0
    for _, c in ipairs({ ... }) do
      n = n * 64 + (base64:find(c, 1, true) or 1) - 1
      pad = pad + (c == '=' and 1 or 0)
    end
    return string.char(math.floor(n / 65536), math.floor(n / 256) % 256, n % 256):sub(1, 3 - pad)
  end))
end

vim.json = {}
local escapes = { b = '\b', f = '\f', n = '\n', r = '\r', t = '\t' }

function vim.json.decode(text)
  local at = 1
  local function take(pattern)
    local s, e, found = text:find('^%s*' .. pattern, at)
    at = s and e + 1 or at
    return s and (found or true)
  end
  local function str()
    local out = {}
    while true do
      local plain, stop = text:match('^([^"\\%c]*)(["\\])', at)
      assert(plain, 'broken text')
      out[#out + 1], at = plain, at + #plain + 1
      if stop == '"' then
        return table.concat(out)
      end
      local hex = text:match('^u(%x%x%x%x)', at)
      local n = hex and tonumber(hex, 16)
      local low = n and n >= 0xd800 and n < 0xdc00 and text:match('^\\u(d[c-f]%x%x)', at + 5)
      if low then
        n, at = 0x10000 + (n - 0xd800) * 0x400 + tonumber(low, 16) - 0xdc00, at + 6
      end
      out[#out + 1] = n and vim.fn.nr2char(n) or escapes[text:sub(at, at)] or text:match('^["\\/]', at) or error('broken escape')
      at = at + (n and 5 or 1)
    end
  end
  local function value()
    if take('{') then
      local out = {}
      if take('}') then
        return out
      end
      repeat
        assert(take('"'), 'no key')
        local key = str()
        assert(take(':'), 'no value')
        out[key] = value()
      until not take(',')
      return assert(take('}'), 'not closed') and out
    elseif take('%[') then
      local out = {}
      if take('%]') then
        return out
      end
      repeat
        out[#out + 1] = value()
      until not take(',')
      return assert(take('%]'), 'not closed') and out
    elseif take('"') then
      return str()
    end
    for word, v in pairs({ ['true'] = true, ['false'] = false, null = vim.NIL }) do
      if take(word) then
        return v
      end
    end
    return assert(number(take('(%-?%d+%.?%d*[eE]?[-+]?%d*)') or nil), 'not json')
  end
  local out = value()
  assert(not text:find('%S', at), 'something after it')
  return out
end

function vim.json.encode(v)
  if type(v) == 'string' then
    return '"' .. v:gsub('[%c"\\]', function(c)
      return ('\\u%04x'):format(c:byte())
    end) .. '"'
  elseif type(v) ~= 'table' or v == vim.NIL then
    return tostring(v)
  elseif #v > 0 or next(v) == nil then
    return '[' .. table.concat(vim.tbl_map(vim.json.encode, v), ',') .. ']'
  end
  local out = {}
  for k, x in vim.spairs(v) do
    out[#out + 1] = vim.json.encode(tostring(k)) .. ':' .. vim.json.encode(x)
  end
  return '{' .. table.concat(out, ',') .. '}'
end

vim.uv = { constants = {}, errno = {} }
for name, words in ([[
E2BIG argument list too long
EACCES permission denied
EADDRINUSE address already in use
EADDRNOTAVAIL address not available
EAFNOSUPPORT address family not supported
EAGAIN resource temporarily unavailable
EAI_ADDRFAMILY address family not supported
EAI_AGAIN temporary failure
EAI_BADFLAGS bad ai_flags value
EAI_BADHINTS invalid value for hints
EAI_CANCELED request canceled
EAI_FAIL permanent failure
EAI_FAMILY ai_family not supported
EAI_MEMORY out of memory
EAI_NODATA no address
EAI_NONAME unknown node or service
EAI_OVERFLOW argument buffer overflow
EAI_PROTOCOL resolved protocol is unknown
EAI_SERVICE service not available for socket type
EAI_SOCKTYPE socket type not supported
EALREADY connection already in progress
EBADF bad file descriptor
EBUSY resource busy or locked
ECANCELED operation canceled
ECHARSET invalid Unicode character
ECONNABORTED software caused connection abort
ECONNREFUSED connection refused
ECONNRESET connection reset by peer
EDESTADDRREQ destination address required
EEXIST file already exists
EFAULT bad address in system call argument
EFBIG file too large
EFTYPE inappropriate file type or format
EHOSTDOWN host is down
EHOSTUNREACH host is unreachable
EILSEQ illegal byte sequence
EINTR interrupted system call
EINVAL invalid argument
EIO i/o error
EISCONN socket is already connected
EISDIR illegal operation on a directory
ELOOP too many symbolic links encountered
EMFILE too many open files
EMLINK too many links
EMSGSIZE message too long
ENAMETOOLONG name too long
ENETDOWN network is down
ENETUNREACH network is unreachable
ENFILE file table overflow
ENOBUFS no buffer space available
ENODATA no data available
ENODEV no such device
ENOENT no such file or directory
ENOEXEC exec format error
ENOMEM not enough memory
ENONET machine is not on the network
ENOPROTOOPT protocol not available
ENOSPC no space left on device
ENOSYS function not implemented
ENOTCONN socket is not connected
ENOTDIR not a directory
ENOTEMPTY directory not empty
ENOTSOCK socket operation on non-socket
ENOTSUP operation not supported on socket
ENOTTY inappropriate ioctl for device
ENXIO no such device or address
EOF end of file
EOVERFLOW value too large for defined data type
EPERM operation not permitted
EPIPE broken pipe
EPROTO protocol error
EPROTONOSUPPORT protocol not supported
EPROTOTYPE protocol wrong type for socket
ERANGE result too large
EREMOTEIO remote I/O error
EROFS read-only file system
ESHUTDOWN cannot send after transport endpoint shutdown
ESOCKTNOSUPPORT socket type not supported
ESPIPE invalid seek
ESRCH no such process
ETIMEDOUT connection timed out
ETXTBSY text file is busy
EUNATCH protocol driver not attached
EXDEV cross-device link not permitted
UNKNOWN unknown error
]]):gmatch('(%S+) ([^\n]+)') do
  vim.uv.errno[name] = words
end
function vim.uv.translate_sys_error(words)
  return words
end
vim.bo = setmetatable({}, {
  __index = function()
    return { filetype = '' }
  end,
})
vim.api = {
  nvim_create_namespace = function() end,
  nvim_buf_get_name = function()
    return ''
  end,
  nvim_buf_get_lines = function()
    return {}
  end,
}

-- the program brings the rest, and the browser doesn't need it
if outside then
  vim.api.nvim_strwidth = outside.width
  vim.fn.strdisplaywidth = function(text, column)
    return text == '\t' and 8 - column % 8 or outside.width(text)
  end
  vim.fn.split = chars
  vim.env = setmetatable({}, {
    __index = function(_, name)
      return outside.env(name)
    end,
  })
  function vim.uv.fs_stat(path)
    local kind = outside.stat(path)
    return kind and { type = kind }
  end
  vim.fs = {}
  function vim.fs.dir(path)
    local found, i = outside.list(path), 0
    return function()
      i = i + 1
      return unpack(found[i] or {})
    end
  end
  function vim.uv.guess_handle(handle)
    return outside.is_tty(handle) and 'tty' or 'pipe'
  end
  function vim.system(args)
    return {
      wait = function()
        local stdout, code, stderr = outside.run(unpack(args))
        return { stdout = stdout, code = code, stderr = stderr }
      end,
    }
  end
end
