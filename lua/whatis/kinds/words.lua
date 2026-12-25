-- NXDOMAIN, GPL-3.0-only, RS256, aes256-gcm@openssh.com, utf8mb4_0900_ai_ci, xterm-256color and k8s
local util = require('whatis.util')

local lists
local function list(name)
  if not lists then
    lists = {}
    for topic, text in pairs(require('whatis.words')) do
      lists[topic] = {}
      for word, meaning in text:gmatch('(%S+) ([^\n]+)') do
        lists[topic][word] = meaning
      end
    end
  end
  return lists[name]
end

local function answer(title, short, rank, ...)
  return { title = title, short = short, rows = { { 'means', short }, ... }, rank = rank }
end

-- dns

local dns_words = { 'dns', '%f[%w]dig%f[%W]', 'rcode', 'status:', '%f[%w]query', 'resolv', 'nameserver', '%f[%w]named%f[%W]', 'unbound', 'zone' }
local clear = { SERVFAIL = true, NXDOMAIN = true, FORMERR = true, YXDOMAIN = true, YXRRSET = true, NXRRSET = true, NOTZONE = true, BADVERS = true, BADTRUNC = true, BADCOOKIE = true }
local numbers = {
  [0] = 'NOERROR', 'FORMERR', 'SERVFAIL', 'NXDOMAIN', 'NOTIMP', 'REFUSED', 'YXDOMAIN', 'YXRRSET', 'NXRRSET', 'NOTAUTH', 'NOTZONE',
  [16] = 'BADVERS', [17] = 'BADKEY', [18] = 'BADTIME', [22] = 'BADTRUNC', [23] = 'BADCOOKIE',
}

local function dns(word, ctx)
  local name, probe = word:upper(), list('probe')[word]
  local text = list('dns')[name]
  if probe then
    return answer('dns problem in chrome', probe)
  elseif not text or not (word == name and clear[word] or util.mentions(ctx, dns_words)) then
    return
  end
  local number
  for n, other in pairs(numbers) do
    number = (other == name or name == 'BADSIG' and n == 16) and n or number
  end
  return answer('dns answer', text, nil, { 'number', tostring(number) })
end

-- licenses

local license_words = { 'licen[sc]', 'spdx' }
-- these are other things too when nothing says license
local other = { MIT = true, ISC = true, JSON = true, X11 = true, NCSA = true, FTL = true, HPND = true, PostgreSQL = true, OpenSSL = true, Ruby = true, Vim = true, curl = true, Zlib = true, Beerware = true, NOASSERTION = true, Unlicense = true }
-- and these only count right behind license:
local strict = { JSON = true, Ruby = true, Vim = true, curl = true, OpenSSL = true, PostgreSQL = true, X11 = true, FTL = true }
local small

---@return string? id the way spdx writes it
---@return string? text what it means
---@return string? now the newer names, for GPL-3.0
local function license(word)
  local all, old = list('licenses'), list('old_licenses')
  if not small then
    small = {}
    for _, names in ipairs({ all, old }) do
      for id in pairs(names) do
        small[id:lower()] = id
      end
    end
  end
  local id = small[word:lower()]
  return id, id and (all[id] or all[old[id]]), id and old[id]
end

local short_names = { GPLv2 = 'GPL-2.0', GPLv3 = 'GPL-3.0', AGPLv3 = 'AGPL-3.0', LGPLv2 = 'LGPL-2.0', LGPLv3 = 'LGPL-3.0', MPLv2 = 'MPL-2.0', CC0 = 'CC0-1.0', EUPLv1 = 'EUPL-1.2' }

-- MIT OR Apache-2.0 starting at s
local function licenses(line, s, word, ctx)
  local nobody = word == 'UNLICENSED' and util.mentions(ctx, license_words)
  if nobody then
    return s + #word - 1, answer('license', 'nobody else may use it', 1, { 'careful', 'that is what npm calls it. Unlicense means the opposite, everybody can do what they want' })
  end
  local id = license(word)
  if not id and short_names[word] then
    id = short_names[word]
  end
  local second = line:match('^%s+[AO][NR]D?%s+([%w][%w.+-]*)', s + #word)
  if not id or not (word == id and (not other[id] or license(second or '')) or short_names[word] or util.mentions(ctx, license_words)) then
    return
  end
  local before = line:sub(math.max(s - 24, 1), s - 1):lower()
  if (word ~= id and not short_names[word] or strict[id]) and not (before:find('licen[sc]es?["\']?%s*[:=]+%s*["\'%[]*%s*$') or before:find('identifier:%s*$') or ctx.line == word) then
    return
  end
  local rows, parts, e, joined = {}, {}, s + #word - 1, {}
  local text, now
  local function add(name)
    id, text, now = license(name)
    parts[#parts + 1] = id
    rows[#rows + 1] = { id, text }
  end
  add(short_names[word] or word)
  while true do
    local from, how, to, next_word = line:match('^%s+()(%u+)()%s+%(?([%w][%w.+-]*)', e + 1)
    local after = how == 'WITH' and list('exceptions')[next_word]
    if after then
      rows[#rows + 1] = { 'with', after }
    elseif (how == 'OR' or how == 'AND') and license(next_word) then
      joined[how] = true
      add(next_word)
    else
      break
    end
    e = select(2, line:find('^%s+%(?[%w][%w.+-]*', to))
    e = from and e
  end
  if #parts > 1 then
    local both = joined.OR and joined.AND
    local short = both and 'several licenses' or joined.OR and 'you can pick one: ' .. table.concat(parts, ' or ') or 'all of them count: ' .. table.concat(parts, ' and ')
    return e, { title = 'licenses', short = short, rows = rows, rank = 1 }
  end
  rows[1][1] = 'means'
  if short_names[word] then
    rows[#rows + 1] = { 'in files', now and ('%s or %s'):format(now, (now:gsub('%-only$', '-or-later'))) or id }
  elseif now and now:find('%-only$') then
    rows[#rows + 1] = { 'careful', ("an old name. it doesn't say if newer versions are fine too, so there's %s and %s now"):format(now, (now:gsub('%-only$', '-or-later'))) }
  elseif now then
    rows[#rows + 1] = { 'newer name', now }
  end
  return e, { title = 'license', short = rows[1][2] .. (rows[2] and rows[2][1] == 'with' and ', but ' .. rows[2][2] or ''), rows = rows, rank = 1 }
end

-- algorithms for tokens

local token_words = { '%f[%a]alg', 'jwt', 'jw[aeks]%f[%A]', 'jose', 'token', 'sign', 'verif', 'oidc', 'oauth', 'cose', 'webauthn', 'passkey', 'crypto', 'hmac', '%f[%a]rsa%f[%A]', 'ecdsa' }
local curves = { ES256 = 'p-256', ES384 = 'p-384', ES512 = 'p-521', ES256K = 'secp256k1, the one of bitcoin' }
local ways = {
  dir = 'the key of both sides encrypts the token directly', RSA1_5 = 'rsa encrypts the key of the token, with old padding that had several holes', ['RSA-OAEP'] = 'rsa encrypts the key of the token, with sha-1 inside, which is still fine here',
  ['RSA-OAEP-256'] = 'rsa encrypts the key of the token, with sha-256 inside', ['ECDH-ES'] = 'both sides agree on the key of the token with elliptic curves',
  ['ECDH-ES+A128KW'] = 'both sides agree on a key with elliptic curves, and that one encrypts the key of the token', ['ECDH-ES+A256KW'] = 'both sides agree on a key with elliptic curves, and that one encrypts the key of the token',
  A128KW = 'a secret of both sides encrypts the key of the token (aes, 128 bits)', A256KW = 'a secret of both sides encrypts the key of the token (aes, 256 bits)', A128GCM = 'encrypts with aes and 128 bits and also notices changes',
  A192GCM = 'encrypts with aes and 192 bits and also notices changes', A256GCM = 'encrypts with aes and 256 bits and also notices changes', ['A128CBC-HS256'] = 'encrypts with aes and 128 bits, and sha-256 notices changes', ['A256CBC-HS512'] = 'encrypts with aes and 256 bits, and sha-512 notices changes',
  EdDSA = 'the private key signs and the public one checks, with ed25519 or ed448', ['ML-DSA-44'] = "the private key signs and the public one checks. quantum computers shouldn't break it (128 bits)",
  ['ML-DSA-65'] = "the private key signs and the public one checks. quantum computers shouldn't break it (192 bits)", ['ML-DSA-87'] = "the private key signs and the public one checks. quantum computers shouldn't break it (256 bits)",
}

local function algorithm(name)
  local kind, bits = name:match('^([HREP]S)(%d%d%d)$')
  local text = ways[name]
  if curves[name] then
    text = ('the private key signs and the public one checks, with ecdsa on the curve %s'):format(curves[name])
  elseif kind and (bits == '256' or bits == '384' or bits == '512') then
    text = kind == 'HS' and ('the same secret signs and checks (hmac with sha-%s), so whoever can check a token can also make one'):format(bits)
      or ('the private key signs and the public one checks, with rsa%s and sha-%s'):format(kind == 'PS' and ' and the newer padding (pss)' or '', bits)
  end
  return text
end

-- the numbers webauthn uses for them, from https://www.iana.org/assignments/cose
local cose = { ['-7'] = 'ES256', ['-8'] = 'EdDSA', ['-35'] = 'ES384', ['-36'] = 'ES512', ['-37'] = 'PS256', ['-38'] = 'PS384', ['-39'] = 'PS512', ['-47'] = 'ES256K', ['-257'] = 'RS256', ['-258'] = 'RS384', ['-259'] = 'RS512', ['-48'] = 'ML-DSA-44', ['-49'] = 'ML-DSA-65', ['-50'] = 'ML-DSA-87' }

-- ssh

local function ssh(word)
  local all = list('ssh')
  local base, extra, text = word, '', all[word]
  if not text then
    for _, tail in ipairs({ { '%-cert%-v01@openssh%.com$', ', signed by somebody the server trusts (a certificate)' }, { '%-etm@openssh%.com$', '. it checks the encrypted data, which is safer' }, { '@openssh%.com$', '' }, { '@libssh%.org$', '' } }) do
      local cut, n = word:gsub(tail[1], '')
      if n > 0 then
        base, extra = cut, tail[2]
        break
      end
    end
    text = all[base] or all[base .. '@openssh.com']
  end
  return text and text .. extra or nil
end

-- encodings

local encoding_words = { 'charset', 'encod', 'codepage', 'code page', 'collat', 'iconv', 'decod', 'coding', 'character set', '%f[%w]chcp', 'locale', 'lc_', '%f[%a]lang', 'character_set' }
local function encoding(word)
  local all, same = list('encodings'), list('same_encodings')
  local name = word:lower():gsub('^iso8859', 'iso-8859'):gsub('^iso_8859', 'iso-8859'):gsub('^windows(%d)', 'windows-%1')
  local real = same[name] or name
  return all[real], real ~= name and real or nil
end
local vague = { ['utf-8'] = true, utf8 = true, ascii = true, latin1 = true, l1 = true, big5 = true, macintosh = true, utf16 = true, utf32 = true, latin2 = true, gbk = true, ['latin-1'] = true, sjis = true, macroman = true, latin5 = true, latin9 = true }

local orders = {
  general = 'rough and fast rules', unicode = 'the rules of unicode 4.0, from 2003', ['unicode_520'] = 'the rules of unicode 5.2', ['0900'] = 'the rules of unicode 9.0', uca1400 = 'the rules of unicode 14.0', bin = 'the number of each letter', nopad = nil,
}
local tongues = { swedish = 'swedish rules', german1 = 'german rules for words (dictionary)', german2 = 'german rules for names (phone book)', danish = 'danish rules', spanish = 'spanish rules', spanish2 = 'old spanish rules', japanese = 'japanese rules', chinese = 'chinese rules', korean = 'korean rules', turkish = 'turkish rules', polish = 'polish rules', czech = 'czech rules', croatian = 'croatian rules', hungarian = 'hungarian rules', vietnamese = 'vietnamese rules', persian = 'persian rules', lithuanian = 'lithuanian rules', romanian = 'romanian rules', icelandic = 'icelandic rules', estonian = 'estonian rules', latvian = 'latvian rules', slovenian = 'slovenian rules', slovak = 'slovak rules', sinhala = 'sinhala rules', roman = 'the rules of old latin', esperanto = 'rules for esperanto' }

-- utf8mb4_0900_ai_ci in mysql and SQL_Latin1_General_CP1_CI_AS in sql server
local function collation(word)
  local lower = word:lower()
  local set, rest = lower:match('^(%w+)_(.+)$')
  if not set then
    return
  end
  local server = word:match('_C[IS]_A[IS]') or word:match('_BIN2?$') or word:match('_BIN2?_UTF8$')
  local rows = {}
  if server and (word:find('^%u%l') or word:find('^SQL_')) then
    local bin = word:find('_BIN')
    if bin then
      rows[1] = { 'compares', 'the number of each letter, so a and A are different' }
    else
      rows[1] = { 'case', word:find('_CI') and 'a and A are the same (CI)' or 'a and A are different (CS)' }
      rows[2] = { 'accents', word:find('_AI') and 'e and é are the same (AI)' or 'e and é are different (AS)' }
    end
    if word:find('_KS') then
      rows[#rows + 1] = { 'japanese', 'hiragana and katakana are different (KS)' }
    end
    if word:find('_WS') then
      rows[#rows + 1] = { 'width', 'half and full width letters are different (WS)' }
    end
    if word:find('_UTF8') then
      rows[#rows + 1] = { 'keeps', 'varchar as utf-8' }
    end
    local short = bin and 'compares the number of each letter' or (word:find('_CI') and 'a = A' or 'a ≠ A') .. (word:find('_AI') and ', e = é' or ', e ≠ é')
    return { title = 'collation of sql server', short = short, rows = rows, rank = 0 }
  end
  local base = list('encodings')[set] or list('same_encodings')[set] or set == 'utf8mb3'
  if not base or not (rest:find('_c[is]$') or rest:find('bin$') or rest:find('_c[is]_ks$')) then
    return
  end
  if rest == 'bin' or rest:find('_bin$') then
    rows[1] = { 'sorts by', 'the number of each letter, so a and A are different' }
    return { title = 'collation of mysql', short = 'compares the number of each letter', rows = rows, rank = 0 }
  end
  local old = not rest:find('0900') and not rest:find('uca1400')
  local same_case, same_accents = rest:find('_ci') ~= nil, rest:find('_ai_') ~= nil or old and not rest:find('_as_') and (rest:find('^general') or rest:find('^unicode')) ~= nil
  local rules = orders[rest:match('^unicode_520')] or orders[rest:match('^%w+')] or tongues[rest:match('^%w+')]
  local version = rest:match('0900') or rest:match('uca1400')
  local language = version and rest:match('^(%a%a)_') or nil
  if not rules and version then
    local name = language and require('whatis.locales').languages:match('%f[%w]' .. language .. ' ([^\n]+)')
    rules = orders[version] .. (name and ' with changes for ' .. name or '')
  end
  if rules then
    rows[1] = { 'sorts by', rules }
  end
  rows[#rows + 1] = { 'case', same_case and 'a and A are the same (ci)' or 'a and A are different (cs)' }
  if same_accents or version then
    rows[#rows + 1] = { 'accents', same_accents and 'e and é are the same' .. (old and '' or ' (ai)') or 'e and é are different (as)' }
  end
  if version == '0900' then
    rows[#rows + 1] = { 'spaces', "count at the end of a value, in mysql's older ones they don't" }
  end
  local short = (same_case and 'a = A' or 'a ≠ A') .. ((same_accents or version) and (same_accents and ', e = é' or ', e ≠ é') or '')
  return { title = 'collation of mysql', short = short, rows = rows, rank = 0 }
end

-- terminals, processors and short forms

local terminal_words = { '%f[%w_]term%f[^%w_]', 'terminfo', 'infocmp', '%f[%w]tic%f[%W]', 'default%-terminal', 'tput', '%f[%w]ncurses', 'terminal' }
local forms = {
  k8s = 'kubernetes', i18n = 'internationalization, so a program works in other languages', l10n = 'localization, making it fit for one language and country', a11y = 'accessibility, so people with disabilities can use it too',
  o11y = 'observability, so logs, metrics and traces', g11n = 'globalization', m17n = 'multilingualization, several languages at once', t9n = 'translation', p13n = 'personalization', c14n = 'canonicalization, one single way to write the same thing',
  s11n = 'serialization, turning data into text or bytes', i14y = 'interoperability, so programs work together', n11n = 'normalization', v12n = 'virtualization', d11n = 'documentation',
}

local find, explain = util.all_at_once(function(ctx)
  local found, line, last = {}, ctx.line, 0
  for at, word in line:gmatch('%f[%w]()(%w[%w._@+-]*)') do
    local s = at --[[@as integer]]
    while word:find('[._@-]$') or word:find('[^%d]%+$') do
      word = word:sub(1, -2)
    end
    if s > last and #word > 1 and #word < 64 then
      local e, hit = s + #word - 1, nil
      local to, found_license = licenses(line, s, word, ctx)
      e, hit = to or e, found_license
      if not hit and word:find('[%d]') or word == 'EdDSA' or word == 'RSA-OAEP' or word == 'ECDH-ES' then
        local text = not hit and algorithm(word)
        if text then
          hit = answer('algorithm', text, util.mentions(ctx, token_words) and 1 or 2)
        end
      end
      if not hit and word:find('%-') then
        local text = ssh(word)
        hit = text and answer('algorithm of ssh', text, 1) or nil
      end
      if not hit and (word:find('_c[is]$') or word:find('_bin$') or word:find('_C[IS]_A[IS]') or word:find('_BIN2?')or word:find('_ks$')) then
        hit = collation(word)
      end
      if not hit then
        local text, real = encoding(word)
        local told = text and util.mentions(ctx, encoding_words)
        if text and (told or not vague[word:lower()]) and (told or word:find('%d')) then
          hit = answer('encoding', text, 1, real and { 'same as', real } or nil)
        end
      end
      if not hit then
        local text = list('terminals')[word]
        if text and (word:find('256color$') or word:find('^xterm%-') or util.mentions(ctx, terminal_words)) and (word:find('%-') or line:find('TERM', 1, true) or line:find('terminal', 1, true) or ctx.line == word) then
          hit = answer('terminal type', text, 1)
        end
      end
      if not hit and forms[word] then
        hit = answer('short form', forms[word], 1, { 'why', ('the %s is how many letters are left out'):format(word:match('%d+')) })
      end
      if hit then
        found[#found + 1], last = { s = s, e = e, answer = hit }, e
      end
    end
  end
  return found
end)

local find_rcode, explain_rcode = util.after({
  { { 'rcode' }, '%f[%w]rcode["\']?%s*[:=]+%s*["\']?()%d+()%f[%D]', function(text)
    local name = numbers[tonumber(text)]
    return name and answer('dns answer', list('dns')[name], 1, { 'name', name }) or nil
  end },
})

local find_number, explain_number = util.after({
  { { 'chcp', 'codepage', 'code_page', 'code page' }, '%f[%w]c[ho][cd]e?[_ ]?pa?g?e?["\']?%s*[:=]?%s*["\']?()%d+()%f[^%w.]', function(text)
    local meaning, same = encoding('cp' .. text)
    return meaning and answer('encoding', meaning, 1, { 'name', same or ('cp' .. text) }) or nil
  end },
  { { 'alg' }, '%f[%w]alg%w*["\']?%s*[:=]+%s*["\']?()%-%d+()%f[%D]', function(text)
    local name = cose[text]
    return name and answer('algorithm', algorithm(name), 1, { 'name', name }) or nil
  end },
})

---@type whatis.Kind[]
return {
  { name = 'dns answer', rank = 1, find = util.patterns('%f[%w_]%u[%u_]+%f[^%w_]', '%f[%w_][ns][xe]%l+%f[^%w_]'), explain = dns }, { name = 'dns answer', rank = 1, find = find_rcode, explain = explain_rcode },
  { name = 'word', rank = 1, find = find, explain = explain }, { name = 'word', rank = 1, find = find_number, explain = explain_number },
}
