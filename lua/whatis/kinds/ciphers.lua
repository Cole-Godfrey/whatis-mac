-- names of tls ciphers, the way the standards write them (TLS_ECDHE_RSA_WITH_AES_128_GCM_SHA256) and the way openssl does (ECDHE-RSA-AES128-GCM-SHA256)
local util = require('whatis.util')

local exchanges = {
  { 'ECDHE', 'a new key for each connection (ecdhe), so old recordings stay secret even if the key of the server leaks', true },
  { 'EECDH', 'a new key for each connection (ecdhe), so old recordings stay secret even if the key of the server leaks', true },
  { 'DHE', 'a new key for each connection (dhe, slower than ecdhe), so old recordings stay secret even if the key of the server leaks', true },
  { 'EDH', 'a new key for each connection (dhe, slower than ecdhe), so old recordings stay secret even if the key of the server leaks', true },
  { 'ECDH', "ecdh with a fixed key, so whoever gets the server's key can read old recordings" },
  { 'DH', "dh with a fixed key, so whoever gets the server's key can read old recordings" },
  { 'SRP', 'a password that both sides know (srp)' },
  { 'PSK', 'a secret that both sides know already (psk)' },
  { 'KRB5', 'a ticket from kerberos' },
  { 'RSA', "the server's own key encrypts it, so whoever gets that key can read old recordings" },
}

---@param text string
---@return whatis.Answer?
local function cipher(text)
  local t = text:upper():gsub('^TLS_', '', 1):gsub('^SSL_', '', 1):gsub('_WITH_', '-'):gsub('_', '-')
  local new = text:find('^TLS_') and not text:find('_WITH_') -- tls 1.3 only names the cipher
  local rows, bad, old, worst, shared = {}, {}, {}, nil, nil
  local front = '-' .. t .. '-'
  local function has(word)
    return front:find('-' .. word .. '-', 1, true) ~= nil
  end

  local bits = t:match('AES%-?(%d%d%d)') or t:match('ARIA%-?(%d%d%d)') or t:match('CAMELLIA%-?(%d%d%d)')
  local name = t:find('AES') and 'aes' or t:find('CHACHA20') and 'chacha20-poly1305' or t:find('ARIA') and 'aria' or t:find('CAMELLIA') and 'camellia' or t:find('3DES') and '3des' or t:find('DES%-CBC3') and '3des' or t:find('RC4') and 'rc4'
    or t:find('DES') and 'des' or t:find('SEED') and 'seed' or t:find('IDEA') and 'idea' or t:find('RC2') and 'rc2' or t:find('NULL') and 'nothing'
  if not name then
    return
  end
  local mode = (t:find('GCM') or t:find('POLY1305') or t:find('CCM')) and 'aead' or 'cbc'
  local words = name .. (bits and (' with %s bits'):format(bits) or '')
  if mode == 'aead' then
    words = words .. (t:find('GCM') and ' in gcm' or t:find('CCM') and ' in ccm' or '') .. ', which also notices when somebody changes the data'
  elseif name == 'nothing' then
    words, worst = 'nothing at all, everybody can read it', "it doesn't encrypt anything"
  elseif name == '3des' then
    words, worst = '3des, which is slow and too weak for long connections (sweet32)', '3des is too weak'
  elseif name == 'rc4' or name == 'des' or name == 'rc2' then
    words, worst = name .. ', which can be broken', name .. ' can be broken'
  else
    words = words .. ' in cbc mode, which had several holes (beast, lucky 13)'
    old[#old + 1] = 'cbc'
  end

  if not new then
    local exchange
    for _, row in ipairs(exchanges) do
      if t:find('^' .. row[1] .. '%f[%W]') or t:find('^EXP%d*%-' .. row[1] .. '%f[%W]') then
        exchange = row
        break
      end
    end
    local anonymous = has('ADH') or has('AECDH') or t:find('ANON')
    exchange = not anonymous and (exchange or exchanges[#exchanges]) or nil
    rows[#rows + 1] = { 'key', exchange and exchange[2] or 'nobody proves who they are, so anybody can sit in between and read everything' }
    if anonymous then
      worst = 'nobody proves who they are'
    elseif exchange and not exchange[3] then
      shared = exchange[1] == 'PSK' or exchange[1] == 'SRP'
      old[#old + 1] = 'no new key for each connection'
    end
    local certificate = exchange and exchange[3] and (has('ECDSA') and 'ecdsa' or has('RSA') and 'rsa' or (has('DSS') or has('DSA')) and 'dsa')
    if certificate then
      rows[#rows + 1] = { 'certificate', certificate }
    end
  end
  rows[#rows + 1] = { 'data', words }
  if t:find('MD5$') then
    bad[1] = 'md5'
  end
  if has('EXPORT') or t:find('^EXP%d*%-') then
    worst = 'it was made weak on purpose, for exports in the 1990s'
  end
  local verdict = worst and "don't use it, " .. worst
    or #bad > 0 and ("don't use it, it checks the data with %s"):format(bad[1])
    or #old > 0 and ('only for %s (%s)'):format(shared and 'devices that know each other' or 'old clients', table.concat(old, ', '))
    or new and 'good, and only in tls 1.3'
    or 'good, in tls 1.2'
  rows[#rows + 1] = { 'today', verdict }
  return { title = 'tls cipher', short = verdict, rows = rows }
end

local groups = {
  HIGH = 'ciphers with keys of 128 bits and more', MEDIUM = 'some ciphers with 128 bits', LOW = 'ciphers with 56 or 64 bits', ALL = 'every cipher, except for the ones that encrypt nothing', DEFAULT = 'what openssl uses anyway', COMPLEMENTOFDEFAULT = "what's in ALL, but not used by default",
  ANULL = 'ciphers where nobody proves who they are', ENULL = 'ciphers that encrypt nothing', NULL = 'ciphers that encrypt nothing', EXPORT = 'ciphers that were made weak on purpose, for exports in the 1990s', EXP = 'ciphers that were made weak on purpose, for exports in the 1990s',
  MD5 = 'ciphers that check the data with md5', SHA1 = 'ciphers that check the data with sha-1', SHA = 'ciphers that check the data with sha-1', RC4 = 'rc4, which can be broken', DES = 'des, which can be broken', ['3DES'] = '3des, which is too weak for long connections',
  KRSA = "ciphers without a new key for each connection", RSA = 'ciphers that use rsa', PSK = 'ciphers with a secret that both sides know already', SRP = 'ciphers with a password that both sides know', DSS = 'certificates with dsa', CAMELLIA = 'camellia, a cipher from japan',
  EECDH = 'ciphers with a new key for each connection (ecdhe)', ECDHE = 'ciphers with a new key for each connection (ecdhe)', KEECDH = 'ciphers with a new key for each connection (ecdhe)', KECDHE = 'ciphers with a new key for each connection (ecdhe)',
  EDH = 'ciphers with a new key for each connection (dhe)', DHE = 'ciphers with a new key for each connection (dhe)', KEDH = 'ciphers with a new key for each connection (dhe)', ADH = 'ciphers where nobody proves who they are', AECDH = 'ciphers where nobody proves who they are',
  AESGCM = 'aes in gcm mode', AES128 = 'aes with 128 bits', AES256 = 'aes with 256 bits', AES = 'aes', CHACHA20 = 'chacha20-poly1305', SEED = 'seed, a cipher from korea', IDEA = 'idea, an old cipher', TLSV1 = 'the ciphers of tls 1.0', ['TLSV1.2'] = 'the ciphers of tls 1.2', SSLV3 = 'the ciphers of ssl 3',
}
local signs = { ['!'] = 'never ', ['-'] = 'without ', ['+'] = 'puts them last: ', [''] = '' }

local levels = {
  ['0'] = 'everything is allowed', ['1'] = 'rsa and dh keys with 1,024 bits are allowed, which are too short today',
  ['2'] = 'rsa and dh keys need 2,048 bits. this is the default since openssl 3.2, and before that on debian and ubuntu',
  ['3'] = 'rsa and dh keys need 3,072 bits, and there has to be a new key for each connection',
  ['4'] = 'rsa and dh keys need 7,680 bits', ['5'] = 'rsa and dh keys need 15,360 bits',
}

-- HIGH:!aNULL:!MD5 and DEFAULT@SECLEVEL=1
local find_list, explain_list = util.all_at_once(function(ctx)
  local found, line = {}, ctx.line
  local s, e = line:find('[@:]SECLEVEL=%d')
  if s and e then
    local n = line:sub(e, e)
    found[1] = { s = s + 1, e = e, answer = levels[n] and { title = 'openssl security level', short = levels[n], rows = { { 'means', levels[n] } } } or nil }
    found = found[1].answer and found or {}
  end
  -- EECDH+AESGCM takes what's in both
  for from, a, b, to in line:gmatch('%f[%w+]()(%w+)%+(%w+)()%f[^%w+]') do
    local first, second = groups[a:upper()], groups[b:upper()]
    if first and second and (a .. b):find('E?DH') then
      if second:find('^ciphers') then
        first, second = second, first
      end
      local words = first .. ', and only with ' .. second:gsub('^ciphers with ', '')
      found[#found + 1] = { s = from, e = to - 1, answer = { title = 'tls ciphers', short = words, rows = { { 'means', words } } } }
    end
  end
  if not (line:find('!aNULL', 1, true) or line:find('!eNULL', 1, true) or line:find('!MD5', 1, true) or line:find('!NULL', 1, true) or line:find('!RC4', 1, true) or line:find('!3DES', 1, true)) then
    return found
  end
  for from, sign, name, to in line:gmatch('()([!+-]?)([%a%d][%w.]*)()') do
    local words = groups[name:upper()]
    local before, after = line:sub(from - 1, from - 1), line:sub(to, to)
    if words and (before:find('[: "\']') or from == 1) and (after == '' or after:find('[: ;"\'@+]')) and (sign ~= '' or before == ':' or after == ':') then
      found[#found + 1] = { s = from, e = to - 1, answer = { title = 'tls ciphers', short = signs[sign] .. words, rows = { { 'means', signs[sign] .. words } } } }
    end
  end
  return found
end)

---@type whatis.Kind[]
return {
  {
    name = 'cipher',
    rank = 1,
    find = util.patterns('%f[%w_]TLS_[%u%d_]+_WITH_[%u%d_]+%f[^%w_]', '%f[%w_]TLS_%u+_anon_[%u%d_]+%f[^%w_]', '%f[%w_]SSL_[%u%d_]+_WITH_[%u%d_]+%f[^%w_]', '%f[%w_]TLS_AES_%d+_[GC]CM_[%u%d_]+%f[^%w_]', '%f[%w_]TLS_CHACHA20_POLY1305_SHA256%f[^%w_]',
      '%f[%w-]E?C?DHE%-%u+%-[%u%d-]*%f[^%w-]', '%f[%w-]A?EC?DH%-%u+%-?[%u%d-]*%f[^%w-]', '%f[%w-]AES%d%d%d%-[%u%d-]*SHA%d*%f[^%w-]', '%f[%w-][%u%d-]*DES%-CBC3%-SHA%f[^%w-]', '%f[%w-][%u%d-]*RC4%-[%u%d-]+%f[^%w-]', '%f[%w-]EXP%d*%-[%u%d-]+%f[^%w-]'),
    explain = function(text)
      return text:find('SHA') and cipher(text) or text:find('MD5') and cipher(text) or text:find('POLY1305') and cipher(text) or text:find('CCM') and cipher(text) or nil
    end,
  },
  { name = 'cipher', rank = 1, find = find_list, explain = explain_list },
}
