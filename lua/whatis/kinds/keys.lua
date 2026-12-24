-- keys, tokens and hashes of passwords. nothing here checks whether one works, it only reads what is written in it
local util = require('whatis.util')

local floor = math.floor

local data
local function list(name)
  data = data or require('whatis.codes')
  return data[name]
end

-- how a key starts, how long the rest is at least, and what it's for
local keys = {
  { 'ghp_', 30, 'github, a personal access token (classic)' },
  { 'github_pat_', 40, 'github, a personal access token (fine-grained)' },
  { 'gho_', 30, 'github, somebody signed in to an app with it' },
  { 'ghu_', 30, "github, a user's token for a github app" },
  { 'ghs_', 30, "github, an app's own token, like the one in github actions" },
  { 'ghr_', 30, 'github, gets a new token for a github app' },
  { 'glpat-', 20, 'gitlab, a personal, project or group access token' },
  { 'gldt-', 20, 'gitlab, a deploy token' },
  { 'glrt-', 20, 'gitlab, a runner signs in with it' },
  { 'glcbt-', 20, 'gitlab, the token of one ci job' },
  { 'glptt-', 20, 'gitlab, starts a pipeline' },
  { 'gloas-', 20, 'gitlab, the secret of an oauth app' },
  { 'npm_', 36, 'npm, an access token' },
  { 'pypi-AgEIcHlwaS5vcmc', 30, 'pypi, uploads packages' },
  { 'pypi-AgENdGVzdC5weXBpLm9yZ', 30, 'test.pypi.org, uploads packages' },
  { 'rubygems_', 40, 'rubygems, an api key' },
  { 'dckr_pat_', 20, 'docker hub, a personal access token' },
  { 'dckr_oat_', 20, "docker hub, an organization's access token" },
  { 'AIza', 35, 'google, an api key for something like maps or firebase' },
  { 'ya29.', 20, 'google, an access token that runs out after an hour' },
  { 'GOCSPX-', 20, 'google, the secret of an oauth app' },
  { 'xoxb-', 20, "slack, a bot's token" },
  { 'xoxp-', 20, "slack, a user's token" },
  { 'xapp-', 20, 'slack, a token for the whole app' },
  { 'xoxe-', 20, 'slack, gets a new token' },
  { 'xoxc-', 20, 'slack, from a browser that is signed in' },
  { 'xoxd-', 20, 'slack, a cookie from a browser that is signed in' },
  { 'sk_live_', 20, 'stripe, a secret key for real money' },
  { 'sk_test_', 20, 'stripe, a secret key for tests' },
  { 'rk_live_', 20, 'stripe, a key with only some rights, for real money' },
  { 'rk_test_', 20, 'stripe, a key with only some rights, for tests' },
  { 'pk_live_', 20, 'stripe, the public key for real money. it may be in a web page' },
  { 'pk_test_', 20, 'stripe, the public key for tests. it may be in a web page' },
  { 'whsec_', 20, 'checks that a webhook is from stripe, or another service that uses svix' },
  { 'sk-ant-api', 20, 'anthropic, an api key' },
  { 'sk-ant-admin', 20, 'anthropic, an admin key' },
  { 'sk-proj-', 20, 'openai, an api key for one project' },
  { 'sk-svcacct-', 20, "openai, a service account's api key" },
  { 'sk-admin-', 20, 'openai, an admin key' },
  { 'sk-or-v1-', 20, 'openrouter, an api key' },
  { 'hf_', 34, 'hugging face, an access token' },
  { 'gsk_', 40, 'groq, an api key' },
  { 'xai-', 40, 'xai, an api key' },
  { 'r8_', 37, 'replicate, an api token' },
  { 'pplx-', 40, 'perplexity, an api key' },
  { 'nvapi-', 40, 'nvidia, an api key' },
  { 'SG.', 60, 'sendgrid, an api key' },
  { 'xkeysib-', 60, 'brevo, an api key' },
  { 'dop_v1_', 40, 'digitalocean, a personal access token' },
  { 'dapi', 32, 'databricks, a personal access token' },
  { 'hvs.', 20, 'vault, a token' },
  { 'hvb.', 40, 'vault, a batch token, which vault does not store' },
  { 'tskey-auth-', 10, 'tailscale, adds a machine to the network' },
  { 'tskey-api-', 10, 'tailscale, an api key' },
  { 'tskey-client-', 10, 'tailscale, the secret of an oauth client' },
  { 'shpat_', 32, 'shopify, an access token for the admin api' },
  { 'shpss_', 32, "shopify, an app's shared secret" },
  { 'lin_api_', 30, 'linear, a personal api key' },
  { 'ntn_', 40, 'notion, an integration uses it' },
  { 'figd_', 30, 'figma, a personal access token' },
  { 'PMAK-', 40, 'postman, an api key' },
  { 'glsa_', 40, "grafana, a service account's token" },
  { 'glc_', 32, 'grafana cloud, an access policy token' },
  { 'sntrys_', 40, "sentry, an organization's token" },
  { 'sntryu_', 40, "sentry, a user's token" },
  { 'phc_', 40, 'posthog, the key of a project. it may be in a web page' },
  { 'phx_', 40, 'posthog, a personal api key' },
  { 'sbp_', 40, 'supabase, a personal access token' },
  { 'sb_secret_', 20, 'supabase, a secret key' },
  { 'sb_publishable_', 20, 'supabase, the public key. it may be in a web page' },
  { 'pul-', 40, 'pulumi, an access token' },
  { 'dp.pt.', 40, 'doppler, a personal token' },
  { 'AGE-SECRET-KEY-1', 58, 'age, decrypts files' },
  { 'age1', 58, 'age, the public key that files get encrypted for' },
}

-- clerk, paystack and some others made keys that start like stripe's
local function like_stripe(text, ctx)
  local kind, mode, rest = text:match('^([ps])k_(%a+)_(.+)$')
  if not kind then
    return
  end
  local key, after = 'a secret key', ''
  if kind == 'p' then
    key, after = 'the public key', '. it may be in a web page'
  end
  local site = kind == 'p' and (util.from_base64(rest) or ''):match('^([%w.-]+%.%w+)%$$')
  if site or util.has(ctx, { 'clerk' }) then
    return ('clerk, %s for %s%s'):format(key, mode == 'live' and 'production' or 'development', after), site
  end
  local who = 'probably stripe'
  if #rest == 40 and not rest:find('%X') or util.has(ctx, { 'paystack' }) then
    who = 'paystack'
  elseif #rest == 24 or rest:find('^51') or util.has(ctx, { 'stripe' }) then
    who = 'stripe'
  end
  return ('%s, %s for %s%s'):format(who, key, mode == 'live' and 'real money' or 'tests', after)
end

local api_key = {
  name = 'api key',
  find = function(line, init)
    local s, e
    for _, key in ipairs(keys) do
      local at = line:find(key[1], init, true)
      while at and (not s or at < s) do
        local last = line:match('^[%w_.=-]+()', at + #key[1])
        if last and last - at - #key[1] >= key[2] and (at == 1 or not line:find('^[%w_-]', at - 1)) then
          s, e = at, last - 1 - #line:sub(at, last - 1):match('[.=]*$')
        end
        at = line:find(key[1], at + 1, true)
      end
    end
    return s, e
  end,
  explain = function(text, ctx)
    local best
    for _, key in ipairs(keys) do
      if vim.startswith(text, key[1]) and (not best or #key[1] > #best[1]) then
        best = key
      end
    end
    local words, site = like_stripe(text, ctx)
    words = words or best[3]
    local rows = { { 'for', words } }
    if site then
      rows[2] = { 'server', site }
    end
    return { title = 'api key', short = words, rows = rows }
  end,
}

-- a key made since 2019 has the number of its account in it, after the letters
local function account(id)
  local n = 0
  for c in id:sub(5, 14):gmatch('.') do
    n = n * 32 + ('ABCDEFGHIJKLMNOPQRSTUVWXYZ234567'):find(c, 1, true) - 1
  end
  return ('%012.0f'):format(floor(n / 512) % 2 ^ 40)
end

local aws = {
  name = 'aws id',
  find = util.patterns('%f[%w]A[A-Z][A-Z]A[A-Z2-7]+%f[^%w]', '%f[%w]%d%d%d%d%d%d%d%d%d%d%d%d%f[^%w]'),
  explain = function(text, ctx)
    if text:find('^%d') then
      if text == '123456789012' and not ctx.asked and not util.has(ctx, { 'aws', 'arn:', 'amazon', 'account' }) then
        return -- others use it as an example too
      end
      local owner, region = list('aws_accounts')[text], list('aws_balancers')[text]
      local words = owner or region and 'amazon, load balancers in ' .. region .. ' write their logs with it'
      return words and { title = 'aws account', short = words, rows = { { 'belongs to', words } } }
    end
    local words = #text >= 16 and list('aws_ids')[text:sub(1, 4)]
    if not words or #text > 32 then
      return
    end
    local rows = { { 'for', words } }
    if #text == 20 and text:find('^A[KS]IA[^IJ]') then
      rows[2] = { 'account', account(text) }
    end
    return { title = 'aws id', short = words, rows = rows }
  end,
}

local function rounds(power)
  return ('2^%d, so %s'):format(power, util.commas(2 ^ power))
end

local function kib(n)
  return n % 1024 == 0 and ('%d MiB'):format(n / 1024) or util.commas(n) .. ' KiB'
end

-- how a hash of a password starts, what made it, and what the numbers in it say
local hashes = {
  { '^%$2[abxy]?%$(%d%d)%$[%w./]+$', 'bcrypt', function(cost)
    return { { 'rounds', rounds(tonumber(cost)) } }
  end },
  { '^%$wp%$2y%$(%d%d)%$[%w./]+$', 'bcrypt, the way wordpress does it since 6.8', function(cost)
    return { { 'rounds', rounds(tonumber(cost)) } }
  end },
  { '^%$argon2(i?d?)%$v=%d+%$m=(%d+),t=(%d+),p=(%d+)%$[%w+/]+%$?[%w+/]*$', 'argon2', function(sort, m, t, p)
    return { { 'sort', 'argon2' .. sort }, { 'memory', kib(tonumber(m)) }, { 'passes', t }, { 'threads', p } }
  end },
  { '^%$y%$[%w./]+%$[%w./]+%$?[%w./]*$', 'yescrypt, what most linux systems use now' },
  { '^%$gy%$[%w./]+%$[%w./]+%$?[%w./]*$', 'gost-yescrypt' },
  { '^%$7%$[%w./]+%$?[%w./]*$', 'scrypt' },
  { '^%$6%$rounds=(%d+)%$[%w./]+%$[%w./]+$', 'sha-512, many times', function(n)
    return { { 'rounds', util.commas(n) } }
  end },
  { '^%$6%$[%w./]+%$[%w./]+$', 'sha-512, many times', function()
    return { { 'rounds', '5,000' } }
  end },
  { '^%$5%$rounds=(%d+)%$[%w./]+%$[%w./]+$', 'sha-256, many times', function(n)
    return { { 'rounds', util.commas(n) } }
  end },
  { '^%$5%$[%w./]+%$[%w./]+$', 'sha-256, many times', function()
    return { { 'rounds', '5,000' } }
  end },
  { '^%$1%$[%w./]+%$[%w./]+$', 'md5, 1,000 times. easy to break today' },
  { '^%$apr1%$[%w./]+%$[%w./]+$', "md5, the way apache's htpasswd does it. easy to break today" },
  { '^%$[PH]%$[%w./]+$', 'md5, the way wordpress and phpbb did it' },
  { '^%$S%$[%w./]+$', 'sha-512, the way drupal 7 does it' },
  { '^%$pbkdf2%-?(%w*)%$(%d+)%$[%w./]+%$[%w./]+$', 'pbkdf2', function(with, n)
    return { { 'with', with == '' and 'sha1' or with }, { 'rounds', util.commas(n) } }
  end },
  { '^pbkdf2_(sha%d+)%$(%d+)%$%w+%$[%w+/=]+$', 'pbkdf2, the way django does it', function(with, n)
    return { { 'with', with }, { 'rounds', util.commas(n) } }
  end },
  { '^pbkdf2:(sha%d+):(%d+)%$%w+%$%x+$', 'pbkdf2, the way flask does it', function(with, n)
    return { { 'with', with }, { 'rounds', util.commas(n) } }
  end },
  { '^scrypt:(%d+):(%d+):(%d+)%$%w+%$%x+$', 'scrypt, the way flask does it', function(n, r)
    return { { 'memory', kib(tonumber(n) * tonumber(r) * 128 / 1024) } }
  end },
  { '^SCRAM%-SHA%-256%$(%d+):[%w+/=]+%$[%w+/=:]+$', 'scram, how postgres keeps passwords', function(n)
    return { { 'rounds', util.commas(n) } }
  end },
  { '^{SSHA}[%w+/=]+$', 'sha-1 with a salt, for ldap. easy to break today' },
  { '^{SHA}[%w+/=]+$', 'sha-1 without a salt. easy to break today' },
}

local password = {
  name = 'password hash',
  rank = 0,
  find = util.patterns(
    '%$2[abxy]?%$%d%d%$[%w./]+', '%$wp%$2y%$%d%d%$[%w./]+', '%$argon2i?d?%$[%w+/=,$]+', '%$g?y%$[%w./$]+', '%$[1567]%$[%w./$=]+',
    '%$apr1%$[%w./$]+', '%$[PHS]%$[%w./]+', '%$pbkdf2%-?%w*%$[%w./$]+', 'pbkdf2[_:]sha%d+[$:]%d+%$[%w+/=$]+',
    'scrypt:%d+:%d+:%d+%$[%w$]+', 'SCRAM%-SHA%-256%$%d+:[%w+/=$:]+', '{SS?HA}[%w+/=]+'
  ),
  explain = function(text)
    if #text < 24 then
      return
    end
    for _, shape in ipairs(hashes) do
      local found = { text:match(shape[1]) }
      if found[1] then
        local rows = { { 'made with', shape[2] } }
        vim.list_extend(rows, shape[3] and shape[3](unpack(found)) or {})
        return { title = 'hash of a password', short = shape[2], rows = rows }
      end
    end
  end,
}

local function long(bytes, at)
  local a, b, c, d = bytes:byte(at, at + 3)
  return d and ((a * 256 + b) * 256 + c) * 256 + d
end

local sorts = {
  ['ssh-ed25519'] = 'ed25519',
  ['ssh-rsa'] = 'rsa',
  ['ssh-dss'] = 'dsa, which openssh does not take anymore',
  ['ecdsa-sha2-nistp256'] = 'ecdsa on the curve p-256',
  ['ecdsa-sha2-nistp384'] = 'ecdsa on the curve p-384',
  ['ecdsa-sha2-nistp521'] = 'ecdsa on the curve p-521',
  ['sk-ssh-ed25519@openssh.com'] = 'ed25519 on a security key',
  ['sk-ecdsa-sha2-nistp256@openssh.com'] = 'ecdsa on a security key',
}

local ssh = {
  name = 'ssh key',
  rank = 0,
  find = function(line, init)
    local at = line:find(' AAAA', init, true)
    for sort in pairs(at and sorts or {}) do
      local s, e = line:find(sort .. ' AAAA', init, true)
      if s then
        return s, select(2, line:find('^[%w+/]+=?=?', e + 1)) or e
      end
    end
  end,
  explain = function(text)
    local sort, code = text:match('^(%S+) (%S+)$')
    local bytes = sorts[sort] and util.from_base64(code)
    if not bytes or #bytes < 40 then
      return
    end
    local words = sorts[sort]
    if sort == 'ssh-rsa' then -- its name, a small number and a big one, each with its length in front
      local at = 5 + long(bytes, 1)
      at = at + 4 + (long(bytes, at) or 0)
      local size, first = long(bytes, at), bytes:byte(at + 4)
      if size and first then
        words = ('rsa with %d bits'):format((first == 0 and size - 1 or size) * 8)
      end
    end
    local rows = { { 'sort', words }, { 'secret', 'no, this is the half that can be shared' } }
    return { title = 'public ssh key', short = words, rows = rows }
  end,
}

local files = {
  ['PRIVATE KEY'] = 'a private key of any sort (pkcs #8)',
  ['ENCRYPTED PRIVATE KEY'] = 'a private key with a password (pkcs #8)',
  ['RSA PRIVATE KEY'] = 'a private rsa key, the older way (pkcs #1)',
  ['EC PRIVATE KEY'] = 'a private key on a curve, the older way (sec1)',
  ['DSA PRIVATE KEY'] = 'a private dsa key, an old sort',
  ['OPENSSH PRIVATE KEY'] = "a private key in openssh's own format",
  ['PUBLIC KEY'] = 'a public key of any sort (spki)',
  ['RSA PUBLIC KEY'] = 'a public rsa key, the older way (pkcs #1)',
  ['CERTIFICATE'] = 'a certificate. it can be shared',
  ['TRUSTED CERTIFICATE'] = "a certificate with openssl's own notes on what to trust it for",
  ['CERTIFICATE REQUEST'] = 'asks a certificate authority for a certificate (csr)',
  ['NEW CERTIFICATE REQUEST'] = 'asks a certificate authority for a certificate (csr)',
  ['X509 CRL'] = 'a list of certificates that got taken back',
  ['PKCS7'] = 'one or more certificates (pkcs #7)',
  ['DH PARAMETERS'] = 'numbers for a key exchange. they can be shared',
  ['EC PARAMETERS'] = 'which curve the key after it uses',
  ['PGP PUBLIC KEY BLOCK'] = 'a public pgp key',
  ['PGP PRIVATE KEY BLOCK'] = 'a private pgp key',
  ['PGP MESSAGE'] = 'something encrypted with pgp',
  ['PGP SIGNATURE'] = 'a signature made with pgp',
  ['PGP SIGNED MESSAGE'] = 'text with a pgp signature at the end',
  ['SSH SIGNATURE'] = 'a signature made with ssh-keygen',
  ['OPENVPN STATIC KEY V1'] = 'a key that both sides of an openvpn need',
  ['SSH2 PUBLIC KEY'] = 'a public ssh key the way putty writes it', -- has four dashes and spaces
}

local pem = {
  name = 'key file',
  find = util.patterns('%-%-%-%-%-?%s?BEGIN [%u%d ]+%-%-%-%-%-?', '%-%-%-%-%-?%s?BEGIN OpenVPN Static key V1%-%-%-%-%-'),
  explain = function(text)
    local words = files[vim.trim(text:match('BEGIN ([%w ]+)')):upper()]
    return words and { title = 'key file', short = words, rows = { { 'holds', words } } }
  end,
}

---@type whatis.Kind[]
return { api_key, aws, password, ssh, pem }
