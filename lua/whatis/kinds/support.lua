-- whether a version of a language, a database or a system still gets fixes, like node:18
local time = require('whatis.time')
local util = require('whatis.util')

local titles = {
  dotnet = '.net', next = 'next.js', centos_stream = 'centos stream', rhel = 'red hat enterprise linux', rocky = 'rocky linux',
  alma = 'almalinux', amazon = 'amazon linux', windows_server = 'windows server', spring_boot = 'spring boot',
}

---@class whatis.Release
---@field version string
---@field from string
---@field till string
---@field paid string
---@field name string

local lists, codenames
local function load()
  lists, codenames = {}, {}
  for product, text in pairs(require('whatis.support')) do
    lists[product] = {}
    for line in text:gmatch('[^\n]+') do
      local version, from, till, paid, name = line:match('^(%S+) (%S+) (%S+) ?(%S*) ?(.*)$')
      table.insert(lists[product], { version = version, from = from, till = till, paid = paid, name = name })
      if name ~= '' and (product ~= 'macos' or not name:find(' ')) then
        codenames[name:match('^%l+')] = { product, version }
      end
    end
  end
end

local function unix(date)
  local y, m, d = date:match('^(%d+)-(%d+)-(%d+)$')
  return y and time.utc(tonumber(y), tonumber(m), tonumber(d))
end

-- the newest comes first in the lists, so 7 finds redis 7.4. a longer version than there is in the list finds
-- the one it belongs to, so 18.12.1 is node 18
---@return whatis.Release?
local function release(product, version, exact)
  for text in ('%s %s %s'):format(version, version:match('^%d+%.%d+') or '', version:match('^%d+')):gmatch('%S+') do
    for _, one in ipairs(lists[product]) do
      if one.version == text then
        return one
      end
    end
  end
  for _, one in ipairs(exact and {} or lists[product]) do
    if vim.startswith(one.version, version .. '.') then
      return one
    end
  end
end

-- what somebody could move to
---@return whatis.Release?
local function supported(product, now)
  local best
  for _, one in ipairs(lists[product]) do
    local out, till = (unix(one.from) or math.huge) <= now, unix(one.till)
    if out and (till or math.huge) > now and (not best or (till or 0) > (unix(best.till) or 0)) then
      best = one
    end
  end
  return best
end

---@param quiet? boolean without a note next to the line
---@param exact? boolean only versions that are written the same way in the list
---@return whatis.Answer?
local function explain(product, version, ctx, quiet, exact)
  if not lists then
    load()
  end
  local found = release(product, version, exact)
  if not found then
    return
  end
  local title = titles[product] or product
  local name = title .. ' ' .. found.version
  local newest = vim.startswith(found.version, version .. '.') and ', the newest ' .. version or ''
  local rows = {
    { 'is', name .. newest .. (found.name ~= '' and ' (' .. found.name .. ')' or '') },
    { 'released', found.from },
  }
  local till, paid = unix(found.till), unix(found.paid)
  local over = till and till + 86400 <= ctx.now
  quiet = quiet or ctx.ft == 'kubectl' and ctx.line:find('mage "', 1, true) ~= nil -- events have the name of the image again and again
  if till then
    rows[3] = { 'fixes', (over and 'ended on ' or 'until ') .. found.till .. ', ' .. time.relative(till, ctx.now) }
    if paid and paid > ctx.now then
      rows[4] = { 'or', 'until ' .. found.paid .. ' for those who pay or sign up' }
    end
  end
  local better = over and supported(product, ctx.now)
  if better then
    rows[#rows + 1] = { 'instead', ('%s %s%s'):format(title, better.version, unix(better.till) and ', until ' .. better.till or '') }
  end
  return { title = 'version', short = over and not quiet and name .. ', no fixes since ' .. found.till or nil, rows = rows }
end

-- names of images, of packages and of the things themselves
local names = {
  node = 'node', nodejs = 'node', python = 'python', go = 'go', golang = 'go', ruby = 'ruby', php = 'php', java = 'java',
  jdk = 'java', openjdk = 'java', temurin = 'java', ['eclipse-temurin'] = 'java', amazoncorretto = 'java', postgres = 'postgres',
  postgresql = 'postgres', postgis = 'postgres', mysql = 'mysql', mariadb = 'mariadb', mongo = 'mongodb', mongodb = 'mongodb',
  redis = 'redis', valkey = 'valkey', elasticsearch = 'elasticsearch', rabbitmq = 'rabbitmq', nginx = 'nginx', haproxy = 'haproxy',
  tomcat = 'tomcat', erlang = 'erlang', elixir = 'elixir', ubuntu = 'ubuntu', debian = 'debian', alpine = 'alpine',
  fedora = 'fedora', centos = 'centos', rhel = 'rhel', rockylinux = 'rocky', almalinux = 'alma', amazonlinux = 'amazon',
  macos = 'macos', kubernetes = 'kubernetes', k3s = 'kubernetes', ['kube-apiserver'] = 'kubernetes', ['kube-proxy'] = 'kubernetes',
  django = 'django', rails = 'rails', laravel = 'laravel', angular = 'angular', electron = 'electron', openssl = 'openssl',
  ['.net'] = 'dotnet', ['node.js'] = 'node',
}
local with_a_slash = {
  ['kindest/node'] = 'kubernetes', ['dotnet/sdk'] = 'dotnet', ['dotnet/aspnet'] = 'dotnet', ['dotnet/runtime'] = 'dotnet',
  ['@angular/core'] = 'angular', ['laravel/framework'] = 'laravel',
}

local function image(name)
  return with_a_slash[name:match('[^/]+/[^/]+$')] or names[name:match('[^/]+$')]
end

-- "next": "13.4.1", which can also be the next of something else
local function package(name, version)
  if name == 'next' or name == 'vue' then
    return version:find('%.%d+%.') and name
  end
  return with_a_slash[name] or names[name]
end

local settings = { cluster = 'kubernetes', otp = 'erlang', pg = 'postgres' }
local function setting(name)
  name = name:gsub('[_-]?version$', ''):gsub('[_-]?requires[_-]?', '')
  return names[name] or settings[name]
end

local function attached(name, version)
  if name == 'net' or name == 'netcoreapp' then
    return version:find('^%d+%.%d$') and 'dotnet'
  end
  return name == 'windows' and version:find('^20%d%d$') and 'windows_server' or names[name]
end

local managers = { nvm = 'node', fnm = 'node', nodenv = 'node', pyenv = 'python', rbenv = 'ruby', phpenv = 'php' }

local number = '()[~^>=<v]*%s*%d[%d.]*()'

-- what the line needs, a pattern for the name and the version, and what makes a product of the name
---@type { [1]: string[], [2]: string, [3]: table<string, string>|(fun(name: string, version: string): string|false?), quiet?: boolean, exact?: boolean }[]
local rules = {
  { { ':' }, '%f[%w/._-]([%w/._-]+):()v?%d[%d.]*()', image }, -- FROM node:18-alpine
  { { '@' }, '%f[%w/._-]([%w/._-]+)@()v?%d[%d.]*()', image }, -- brew install python@3.9
  { { 'version' }, '%f[%w_-]([%w_-]+version)["\']?%s*[:=]%s*["\'%[]*' .. number, setting }, -- node-version: [18, 20]
  { { 'requires' }, '%f[%w_-]([%w_-]*requires[%w_-]*)%s*=%s*["\']' .. number, setting }, -- requires-python = ">=3.9"
  { { '"', "'" }, '["\']([%w@/._-]+)["\']%s*[:,]%s*["\']' .. number, package }, -- "node": ">=18"
  { { '=' }, '^%s*([%w_-]+)()[~>=]=%s*%d[%d.]*()', package }, -- Django>=4.2
  { { 'ruby' }, '^%s*(ruby)%s+["\']' .. number, names },
  { { 'go ' }, '^(go) ()1%.%d[%d.]*()$', names }, -- go.mod
  { { 'nvm', 'fnm', 'env' }, '%f[%w](%l+)%s+%l+%s+()v?%d[%d.]*()', managers }, -- pyenv install 3.8.10
  { { '-', 'net', 'python', 'php', 'node', 'go1', 'j', 'debian', 'alpine', 'centos', 'rhel' }, '%f[%w](%a+)%-?()%d[%d.]*()x?%f[^%w_]', attached,
    quiet = true, exact = true }, -- python3.8 and runs-on: ubuntu-20.04
  { { '/' }, '%f[%w](%l+)/()v?%d[%d.]*()', names, quiet = true, exact = true }, -- server: nginx/1.18.0
}

local files = {
  ['.nvmrc'] = 'node', ['.node-version'] = 'node', ['.python-version'] = 'python', ['.ruby-version'] = 'ruby', ['.java-version'] = 'java',
}

-- every version in the line
local function search(ctx)
  local found, lower = {}, ctx.lower
  local function add(s, e, product, rule)
    local text = lower:sub(s, e - 1):gsub('%.$', '')
    local version = text:match('%d.*')
    local quiet = rule.quiet and not util.has(ctx, { 'runs-on', 'runtime', 'targetframework', ' install ' })
    local answer = explain(product, version, ctx, quiet, rule.exact)
    if answer then
      found[#found + 1] = { s = s, e = s + #text - 1, answer = answer }
    end
  end
  for _, rule in ipairs(rules) do
    local init = util.has(ctx, rule[1]) and 1 or nil
    while init do
      local _, last, name, s, e = lower:find(rule[2], init)
      local product = name and (type(rule[3]) == 'table' and rule[3][name] or type(rule[3]) == 'function' and rule[3](name, lower:sub(s, e - 1)))
      if product then
        add(s, e, product, rule)
        -- the other ones in a list
        local next_s, next_e = lower:match('^[x"\'%s]*,%s*["\']?()%d[%d.]*()', e)
        while next_s and rule[3] == setting do
          add(next_s, next_e, product, rule)
          next_s, next_e = lower:match('^[x"\'%s]*,%s*["\']?()%d[%d.]*()', next_e)
        end
      end
      init = last and math.max(e, init + 1)
    end
  end
  local file = ctx.path:match('[^/\\]*$')
  local name, s, e = lower:match('^(%l+)%s+()%d[%d.]*()')
  if files[file] then
    name, s, e = files[file], lower:match('^v?()%d[%d.]*()')
  end
  if s and (files[file] or file == '.tool-versions') and names[name] then
    add(s, e, names[name], {})
  end
  return found
end

local find, explain_found = util.all_at_once(function(ctx)
  return ctx.line:find('%d') and search(ctx) or {}
end)

-- needs python 3.8
---@type whatis.Kind
local in_text = {
  name = 'support',
  rank = 2,
  find = util.patterns('%f[%w.][%a.]*%a v?%d[%d.]*'),
  explain = function(text, ctx)
    local name, version = text:lower():match('^(%S+) v?(%d.*)$')
    return names[name] and explain(names[name], version:gsub('%.$', ''), ctx, true, true)
  end,
}

-- debian and ubuntu often only say the name, like bookworm
local function named(text, ctx, s)
  local before = ctx.lower:sub(math.max(s - 60, 1), s - 1)
  local tag = before:match('%f[%w/._-]([%w/._-]+):[%w._-]*$')
  local sure = tag and image(tag) or ctx.lower:find('^%s*deb[%s-]') or before:find('codename=') or before:find('suites:')
  if not sure and not util.has(ctx, { 'debian', 'ubuntu' }) and not ctx.asked then
    return
  elseif not lists then
    load()
  end
  local found = codenames[text:lower()]
  local answer = found and explain(found[1], found[2], ctx)
  if answer and not sure then
    answer.rank = 2
  end
  return answer
end

---@type whatis.Kind[]
return {
  { name = 'support', find = find, explain = explain_found },
  { name = 'support', find = util.patterns('%f[%a]%a%a%a%a%a+%f[%A]'), explain = named },
  in_text,
}
