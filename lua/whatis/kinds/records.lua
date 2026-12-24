-- the lines that say who may send mail for a domain, bank account numbers, aws names and hashes in base64
local util = require('whatis.util')

local function join(list, word)
  return #list < 2 and (list[1] or '') or table.concat(list, ', ', 1, #list - 1) .. (' %s '):format(word or 'and') .. list[#list]
end

-- who is behind the names that most records include
local senders = {
  ['_spf.google.com'] = 'google workspace', ['spf.protection.outlook.com'] = 'microsoft 365', ['sendgrid.net'] = 'sendgrid', ['amazonses.com'] = 'amazon ses', ['mailgun.org'] = 'mailgun', ['servers.mcsv.net'] = 'mailchimp',
  ['spf.mandrillapp.com'] = 'mandrill', ['_spf.mx.cloudflare.net'] = 'cloudflare', ['mail.zendesk.com'] = 'zendesk', ['_spf.salesforce.com'] = 'salesforce', ['spf.messagingengine.com'] = 'fastmail', ['_spf.protonmail.ch'] = 'proton mail',
  ['spf.mtasv.net'] = 'postmark', ['icloud.com'] = 'icloud mail', ['zoho.com'] = 'zoho', ['zoho.eu'] = 'zoho',
}

local others = {
  ['-'] = { 'get refused (-all, a hard fail)', 'everybody else gets refused' },
  ['~'] = { 'look suspicious, but still get through (~all, a soft fail)', 'everybody else looks suspicious' },
  ['?'] = { "nothing is said about them (?all), which doesn't stop anybody", 'nothing is said about everybody else' },
  ['+'] = { 'may send too (+all), so this lets the whole internet send mail in its name', 'everybody may send' },
}

local mechanisms = {
  include = function(v)
    return senders[v] and ('%s (%s)'):format(senders[v], v) or 'whoever ' .. v .. ' allows'
  end,
  a = function(v)
    local name, bits = v:match('^([^/]*)(.*)$')
    return (name == '' and 'the address of the domain itself (a)' or 'the address of ' .. name) .. (bits ~= '' and (' and its neighbors, a %s'):format(bits) or '')
  end,
  mx = function(v)
    local name, bits = v:match('^([^/]*)(.*)$')
    return (name == '' and 'the servers that get its mail (mx)' or 'the servers that get the mail of ' .. name) .. (bits ~= '' and (' and their neighbors, a %s'):format(bits) or '')
  end,
  ptr = function()
    return 'servers whose name ends with the domain (ptr)'
  end,
  exists = function(v)
    return 'whoever has an entry at ' .. v
  end,
  ip4 = function(v)
    return v
  end,
}
mechanisms.ip6 = mechanisms.ip4

-- v=spf1 include:_spf.google.com ip4:192.0.2.0/24 ~all
local function spf(text)
  local yes, no, lookups, last, after = {}, {}, 0, nil, false
  local redirect
  for sign, name, sep, value in text:sub(7):gmatch('([+~?-]?)(%a%w*)([:=/]?)(%S*)') do
    name, value = name:lower(), (sep == '/' and '/' or '') .. value
    if name == 'all' then
      last = sign == '' and '+' or sign
    elseif name == 'redirect' then
      redirect, lookups = value, lookups + 1
    elseif mechanisms[name] then
      after = after or last ~= nil
      lookups = lookups + ((name == 'ip4' or name == 'ip6') and 0 or 1)
      local list = (sign == '-' or sign == '~') and no or yes
      list[#list + 1] = mechanisms[name](value)
    end
  end
  local rows = {}
  for i, words in ipairs(yes) do
    rows[#rows + 1] = { i == 1 and 'may send' or '', words }
  end
  for i, words in ipairs(no) do
    rows[#rows + 1] = { i == 1 and 'may not' or '', words }
  end
  local rest = last and others[last]
  rows[#rows + 1] = { 'others', rest and rest[1] or redirect and 'the record of ' .. redirect .. ' decides' or "nothing is said about them, because there's no all at the end" }
  if #yes == 0 and last == '-' then
    rows = { { 'means', 'nobody may send mail for this domain' } }
  end
  if after then
    rows[#rows + 1] = { 'careful', 'what comes after all gets ignored' }
  end
  if lookups > 10 then
    rows[#rows + 1] = { 'careful', ('it needs %d dns lookups and only 10 are allowed, so the whole record counts as broken'):format(lookups) }
  end
  return { title = 'mail record (spf)', short = #rows == 1 and rows[1][2] or rest and rest[2] or 'who may send mail for this domain', rows = rows }
end

local function tags(text)
  local out = {}
  for key, value in text:gsub('\\;', ';'):gmatch('(%a+)%s*=%s*([^;]*)') do
    out[key:lower()] = vim.trim(value)
  end
  return out
end

local policies = {
  none = { 'nothing happens to it, it only gets counted', 'only watches, nothing gets refused' },
  quarantine = { 'it goes to spam', 'mail that only pretends to be from here goes to spam' },
  reject = { 'it gets refused', 'mail that only pretends to be from here gets refused' },
}

local function addresses(value)
  local list = {}
  for address in value:gmatch('[^,%s]+') do
    list[#list + 1] = (address:gsub('^mailto:', ''))
  end
  return join(list)
end

-- v=DMARC1; p=reject; rua=mailto:reports@example.com
local function dmarc(text)
  local t = tags(text)
  local policy = policies[(t.p or ''):lower()]
  if not policy then
    return
  end
  local rows = { { 'pretenders', 'when a mail only pretends to be from this domain, ' .. policy[1] } }
  if t.sp and policies[t.sp:lower()] then
    rows[#rows + 1] = { 'subdomains', 'when it pretends to be from one of them, ' .. policies[t.sp:lower()][1] }
  end
  if tonumber(t.pct) and tonumber(t.pct) < 100 then
    rows[#rows + 1] = { 'only for', t.pct .. '% of those mails' }
  end
  if (t.adkim or ''):lower() == 's' or (t.aspf or ''):lower() == 's' then
    rows[#rows + 1] = { 'strict', ("%s must be for exactly this domain, a subdomain isn't enough"):format(join({ (t.aspf or ''):lower() == 's' and 'spf' or nil, (t.adkim or ''):lower() == 's' and 'dkim' or nil })) }
  end
  if t.rua and t.rua ~= '' then
    rows[#rows + 1] = { 'reports', 'once a day to ' .. addresses(t.rua) }
  elseif policy == policies.none then
    rows[#rows + 1] = { 'careful', "without rua= nobody gets a report either, so this doesn't do anything" }
  end
  return { title = 'mail record (dmarc)', short = policy[2], rows = rows }
end

-- v=DKIM1; k=rsa; p=MIGfMA0...
local function dkim(text)
  local t = tags(text)
  if not t.p then
    return
  elseif t.p == '' then
    return { title = 'mail record (dkim)', short = 'the key was taken back', rows = { { 'means', 'the key was taken back, so mail that is signed with it fails' } } }
  end
  local rows = { { 'means', 'the public key that shows whether a mail is really from this domain' } }
  if (t.k or 'rsa'):lower() == 'ed25519' then
    rows[2] = { 'key', 'ed25519' }
  else
    local bytes = math.floor(#t.p:gsub('[%s"=]', '') * 3 / 4)
    local bits = bytes < 130 and 768 or bytes < 200 and 1024 or bytes < 330 and 2048 or bytes < 460 and 3072 or 4096
    if #t.p > 90 and not t.p:find('%.%.') then
      rows[2] = { 'key', ('rsa with %s bits%s'):format(util.commas(bits), bits < 2048 and ', which is short by now. 2,048 are normal' or '') }
    end
  end
  if (t.t or ''):find('y') then
    rows[#rows + 1] = { 'careful', 't=y says that it is only a test' }
  end
  return { title = 'mail record (dkim)', short = rows[2] and rows[2][2] or 'the key for mail of this domain', rows = rows }
end

local function one_line(title, words)
  return { title = title, short = words, rows = { { 'means', words } } }
end

local starts = {
  { 'v=spf1', spf, '^%s+[+~?-]?%a[%w]*[:=/]?[^%s"\'`]*' },
  { 'v=dmarc1', dmarc, '^%s*\\?;%s*%a+%s*=%s*[^;%s"\'`\\]*' },
  { 'v=dkim1', dkim, '^%s*\\?;%s*%a+%s*=%s*[^;"\'`\\]*' },
  { 'v=stsv1', function()
    return one_line('mail record (mta-sts)', 'other servers have to send mail for this domain encrypted. the id changes with each new policy')
  end, '^%s*\\?;%s*%a+%s*=%s*[^;%s"\'`\\]*' },
  { 'v=tlsrptv1', function(text)
    local t = tags(text)
    return one_line('mail record (tls-rpt)', 'where reports go when mail could not be sent encrypted' .. (t.rua and ', ' .. addresses(t.rua) or ''))
  end, '^%s*\\?;%s*%a+%s*=%s*[^;%s"\'`\\]*' },
  { 'v=bimi1', function()
    return one_line('mail record (bimi)', 'the logo that mail programs show next to mail from this domain')
  end, '^%s*\\?;%s*%a+%s*=%s*[^;%s"\'`\\]*' },
}

local find_mail, explain_mail = util.all_at_once(function(ctx)
  local found, line = {}, ctx.line
  if not ctx.lower:find('v=', 1, true) then
    -- 0 issue "letsencrypt.org"
    local s, kind, who, e = line:match('%f[%w]()%d+%s+(i[so][sd][ue][ef]%a*)%s+"([^"]*)"()')
    if s and (kind == 'issue' or kind == 'issuewild' or kind == 'iodef') then
      local name = vim.trim(who:match('^[^;]*'))
      local words = kind == 'iodef' and 'reports about wrong requests go to ' .. addresses(who)
        or ('%s may make certificates for this domain%s'):format(name == '' and 'nobody' or 'only ' .. name, kind == 'issuewild' and ' with a * in them' or '')
      found[1] = { s = s, e = e - 1, answer = one_line('dns record (caa)', words) }
    end
    return found
  end
  for _, start in ipairs(starts) do
    local s, e = ctx.lower:find(start[1], 1, true)
    if s and not line:find('^[%w]', e + 1) then
      while true do
        local _, more = line:find(start[3], e + 1)
        if not more or start[1] == 'v=spf1' and not mechanisms[line:sub(e + 1, more):match('%a%w*'):lower()] and not line:sub(e + 1, more):lower():find('^%s+[+~?-]?all$')
          and not line:sub(e + 1, more):lower():find('^%s+[re][ex][dp]%a*=') then
          break
        end
        e = more
      end
      local answer = start[2](line:sub(s, e))
      if answer then
        found[#found + 1] = { s = s, e = e, answer = answer }
      end
    end
  end
  return found
end)

local names = { b = 'bank', s = 'branch', c = 'account' }

-- DE89 3704 0044 0532 0130 00
local find_iban, explain_iban = util.all_at_once(function(ctx)
  local found, line, init = {}, ctx.line, 1
  while true do
    local s = line:find('%f[%w]%u%u%d%d ?%w%w%w%w', init)
    if not s then
      return found
    end
    init = s + 4
    local ibans = require('whatis.ibans')
    local country = ibans.countries[line:sub(s, s + 1)]
    local text, at = '', s
    while country and #text < country.length do
      local c = line:sub(at, at)
      if c:find('%w') then
        text = text .. c
      elseif c ~= ' ' or #text % 4 ~= 0 then
        break
      end
      at = at + 1
    end
    if country and #text == country.length and not line:find('^%w', at) and text:sub(5):find(country.pattern) then
      local fits = ibans.fits(text)
      if fits or ctx.asked or ctx.lower:find('iban', 1, true) then
        local rows, from = { { 'country', country.name } }, 5
        for _, part in ipairs(country.parts) do
          if names[part[1]] then
            rows[#rows + 1] = { names[part[1]], text:sub(from, from + part[2] - 1) }
          end
          from = from + part[2]
        end
        rows[#rows + 1] = { 'check digits', fits and 'are right' or "don't fit, so there's a typo in it" }
        rows[#rows + 1] = ibans.examples[text] and { 'known from', "docs and tests, it isn't a real account" } or nil
        found[#found + 1] = { s = s, e = at - 1, answer = { title = 'bank account (iban)', short = fits and 'in ' .. country.name or rows[#rows][2], rows = rows } }
        init = at
      end
    end
  end
end)

local services = {
  s3 = 'files', iam = 'users, roles and policies', lambda = 'functions', sns = 'messages to many', sqs = 'queues', ec2 = 'servers and networks', dynamodb = 'tables', rds = 'databases', kms = 'keys', logs = 'logs', events = 'events and schedules',
  ecs = 'containers', eks = 'kubernetes', ecr = 'images of containers', secretsmanager = 'secrets', ssm = 'settings and remote commands', states = 'step functions', ['execute-api'] = 'an api', apigateway = 'apis', cloudfront = 'copies of a site near its visitors',
  route53 = 'dns', acm = 'certificates', elasticloadbalancing = 'load balancers', autoscaling = 'groups of servers that grow and shrink', ['cognito-idp'] = 'users of an app', cloudwatch = 'metrics and alarms', kinesis = 'streams of data',
  firehose = 'streams of data', glue = 'tables made out of files', athena = 'sql over files', sts = 'somebody who took on a role for a while', codebuild = 'builds', cloudformation = 'stacks', elasticache = 'redis and memcached', es = 'opensearch',
  redshift = 'a data warehouse', bedrock = 'ai models', wafv2 = 'a firewall for websites', cloudtrail = 'who did what', elasticfilesystem = 'shared folders', ses = 'mail', scheduler = 'schedules', backup = 'backups',
}

---@return string?
local function resource(service, what)
  if service == 's3' then
    local bucket, path = what:match('^([^/]+)/(.*)$')
    if what == '*' then
      return 'every bucket and every file'
    elseif not bucket then
      return ('the bucket %s, but not the files in it. those need %s/*'):format(what, what)
    elseif path == '*' then
      return ('every file in the bucket %s, but not the bucket itself'):format(bucket)
    end
    return path:find('%*$') and ('the files in %s that start with %s'):format(bucket, path:sub(1, -2)) or ('the file %s in %s'):format(path, bucket)
  elseif service == 'iam' and what == 'root' then
    return "the whole account, so everybody in it who is allowed to. it's not only the root user"
  elseif what == '*' then
    return 'all of them'
  end
  local kind, name = what:match('^([%w-]+)[/:](.+)$')
  return kind and ('%s %s'):format(kind, name) or what
end

-- cloudformation writes ${AWS::Region}, and those colons don't count
local function hide(text)
  return (text:gsub('%${[^}]*}', function(name)
    return (name:gsub(':', '\1'))
  end))
end

local arn = {
  name = 'aws name',
  rank = 1,
  find = function(line, init)
    if not line:find('arn:aws', init, true) then
      return
    end
    line = hide(line)
    local s, e = line:find('%f[%w]arn:aws[%w-]*:[%w-]+:[^:%s"\'`]*:[^:%s"\'`]*:[^%s"\'`,<>%])]+', init)
    while s and line:sub(e, e):find('[.;:]') do
      e = e - 1
    end
    return s, e
  end,
  explain = function(text)
    local part, service, region, account, what = hide(text):match('^arn:(aws[%w-]*):([%w-]+):([^:]*):([^:]*):(.+)$')
    if not part then
      return
    end
    region, account, what = region:gsub('\1', ':'), account:gsub('\1', ':'), what:gsub('\1', ':')
    local words = resource(service, what)
    local rows = { { 'service', service .. (services[service] and ', for ' .. services[service] or '') }, { 'names', words } }
    if region ~= '' and region ~= '*' then
      rows[#rows + 1] = { 'region', region }
    end
    if account:find('^%d+$') or account:find('^[%$*]') or account == 'aws' then
      rows[#rows + 1] = { 'account', account == 'aws' and 'aws itself, so everybody has this one' or account == '*' and 'any' or account }
    end
    if part ~= 'aws' then
      rows[#rows + 1] = { 'where', part == 'aws-cn' and 'aws in china, which is separate from the rest' or part == 'aws-us-gov' and 'aws for the us government, which is separate from the rest' or part }
    end
    return { title = 'aws name (arn)', short = words, rows = rows, loose = true }
  end,
}

-- what the code hosts say about their own keys, from their docs
local hosts = {
  ['+DiY3wvvV6TuJJhbpZisF/zLDA0zPMSvHdkr4UvCOqU'] = 'github.com', ['p2QAMXNIC1TJYWeIOttrVc98/R1BUFWu3/LiyKgUfQM'] = 'github.com', ['uNiVztksCsDhcc0u9e8BujQXVUpKZIDTMczCvj3tD2s'] = 'github.com',
  ['eUXGGm1YGsMAS7vkcx6JOJdOGHPem5gQp4taiCfCLB8'] = 'gitlab.com', ['HbW3g8zUjNSksFbqTiUWPWg2Bq1x8xdGUrliXFzSnUw'] = 'gitlab.com', ['ROQFvPThGrW4RuWLoL9tq9I9zJ42fK4XywyRtbOz/EQ'] = 'gitlab.com', ['GPQejtZppT30ZIAkUg/zDhPJ8CDF7Zrn7bBE0EJO+co'] = 'gitlab.com',
  ['ybgmFkzwOSotHTHLJgHO0QN8L0xErw6vd0VhFA9m3SM'] = 'bitbucket.org', ['FC73VB6C4OQLSCrjEayhMp9UMxS97caD/Yyi2bhW/J0'] = 'bitbucket.org', ['46OSHA1Rmj8E8ERTC6xkNcmGOw9oFxYr0WF6zWW8l1E'] = 'bitbucket.org',
  ['mIlxA9k46MmM6qdJOdMnAQpzGxF4WIVVL+fj+wZbw0g'] = 'codeberg.org', ['T9FYDEHELhVkulEKKwge5aVhVTbqCW0MIRwAfpARs/E'] = 'codeberg.org', ['6QQmYi4ppFS4/+zSZ5S4IU+4sa6rwvQ4PbhCtPEBekQ'] = 'codeberg.org', ['3PFfeqF2HP1uaeJWdpcWMMRLsNy4TtcU0sdOZuJVgVo'] = 'codeberg.org',
  ['ohD8VZEXGWo6Ez8GSEJQ9WpafgLFsOfLOtGGQCQo6Og'] = 'ssh.dev.azure.com', ['RFzBCUItH9LZS0cKB5UE6ceAYhBD5C8GeOBip8Z11+4'] = 'aur.archlinux.org', ['uTa/0PndEgPZTf76e1DFqXKJEXKsn7m9ivhLQtzGOCI'] = 'aur.archlinux.org', ['5s5cIyReIfNNVGRFdDbe3hdYiI5OelHGpw2rOUud3Q8'] = 'aur.archlinux.org',
  ['dbt2eFXulrxTk9MqjCF0R7u389eHU31jtukZ0H0S9XA'] = 'hf.co (hugging face)', ['OLPPfgCLE0YHfCAibysvBRBrrHuY41Rn5ioaaYxpu2Q'] = 'hf.co (hugging face)', ['Lr8HviRpbPoK+9BBl617fr3g8ZwBAEqgyFvVM3IxzkM'] = 'hf.co (hugging face)', ['aFj2Bc9LTzUCvve365QR4mhIuEwJ+hN0SFirsgvPPAw'] = 'hf.co (hugging face)',
}

local fingerprint = {
  name = 'ssh key',
  rank = 0,
  find = util.patterns('%f[%w]SHA256:' .. ('[%w+/]'):rep(43) .. '%f[^%w+/]'),
  explain = function(text)
    local host = hosts[text:sub(8)]
    local words = host and ('the key that %s has, so this is really %s'):format(host, host:match('^%S+')) or 'the fingerprint of an ssh key'
    return { title = 'ssh key', short = words, rows = { { 'means', words }, not host and { 'check it', 'compare it with what the owner of the server says. ssh-keygen -lf file shows the one of a key' } or nil } }
  end,
}

local sizes = { ['256'] = 43, ['384'] = 64, ['512'] = 86 }

-- sha384-oqVuAfXRKap7fdgcCY5uykM6... in html, lock files and nix
local integrity = {
  name = 'hash',
  rank = 0,
  find = util.patterns('%f[%w]sha[235][581][642]%-[%w+/]+=?=?'),
  explain = function(text, ctx, s)
    local size, value = text:match('^sha(%d+)%-([%w+/]+)=*$')
    if #value ~= sizes[size] then
      return
    end
    local before = ctx.lower:sub(1, s - 1)
    local page = before:find('script%-src') or before:find('style%-src') or before:find('content%-security')
    local use = page and 'a script or style in the page itself that may run, because the policy names its hash'
      or before:find('integrity%s*=') and 'the browser only uses the file if this is its hash'
      or (ctx.path:find('lock') or before:find('integrity')) and 'a package only gets installed if this is its hash'
      or ctx.path:find('%.nix$') and 'the download only gets used if this is its hash'
      or ('a sha-%s hash, written in base64'):format(size)
    local bytes = util.from_base64(value .. ('='):rep(-#value % 4))
    return {
      title = 'hash',
      short = use,
      rows = { { 'means', use }, bytes and { 'in hex', (bytes:gsub('.', function(c)
        return ('%02x'):format(c:byte())
      end)) } or nil },
    }
  end,
}

---@type whatis.Kind[]
return {
  { name = 'mail record', rank = 0, find = find_mail, explain = explain_mail },
  { name = 'bank account', rank = 0, find = find_iban, explain = explain_iban },
  arn, fingerprint, integrity,
}
