-- long ids for things that have a name too
local util = require('whatis.util')

local function sid_words(text)
  local codes = require('whatis.codes')
  local rest = text:match('^S%-1%-5%-32%-(%d+)$')
  if codes.sids[text] or rest then
    local group = codes.windows_groups[tonumber(rest)]
    return codes.sids[text] or group and 'the group ' .. group
  end
  rest = text:match('^S%-1%-5%-21%-%d+%-%d+%-%d+%-(%d+)$')
  if rest then
    local n = tonumber(rest)
    return codes.windows_users[n] or n >= 1000 and 'a user, group or computer that somebody made' or nil
  end
  local shapes = {
    { '^S%-1%-5%-5%-%d+%-%d+$', 'one time somebody signed in (logon session)' },
    { '^S%-1%-5%-80%-%d+%-', 'one service' },
    { '^S%-1%-5%-82%-%d+%-', 'an application pool in iis' },
    { '^S%-1%-5%-83%-1%-', 'a virtual machine in hyper-v' },
    { '^S%-1%-5%-90%-', 'the window manager of windows (dwm)' },
    { '^S%-1%-5%-96%-', 'what loads fonts in windows' },
    { '^S%-1%-15%-2%-%d+%-', 'an app from the store' },
    { '^S%-1%-15%-3%-', 'something an app from the store may do (capability)' },
    { '^S%-1%-12%-1%-', 'a user, group or device in entra (azure ad)' },
  }
  for _, shape in ipairs(shapes) do
    if text:find(shape[1]) then
      return shape[2]
    end
  end
end

-- S-1-12-1-1943430372-1249052806-2496021943-3034400218 has the object id of the user in it
local function object_id(text)
  local a, b, c, d = text:match('^S%-1%-12%-1%-(%d+)%-(%d+)%-(%d+)%-(%d+)$')
  if not a then
    return
  end
  local function little(n)
    local out = ''
    for _ = 1, 4 do
      out, n = out .. ('%02x'):format(n % 256), math.floor(n / 256)
    end
    return out
  end
  b = tonumber(b)
  local last = little(tonumber(c)) .. little(tonumber(d))
  return ('%08x-%04x-%04x-%s-%s'):format(tonumber(a), b % 65536, math.floor(b / 65536), last:sub(1, 4), last:sub(5))
end

local sid = {
  name = 'sid',
  rank = 0,
  find = util.patterns('%f[%w]S%-1%-%d+[%d-]*%d%f[^%w-]'),
  explain = function(text)
    local words = sid_words(text)
    if not words then
      return
    end
    local rows, id = { { 'stands for', words } }, object_id(text)
    if id then
      rows[2] = { 'object id', id }
    end
    return { title = 'windows sid', short = words, rows = rows }
  end,
}

local names
local function oid_name(text)
  local oids = require('whatis.oids')
  if not names then
    names = {}
    for number, name in oids.names:gmatch('(%S+) ([^\n]+)') do
      names[number] = name
    end
  end
  local at, behind = text, ''
  while at do
    if names[at] then
      return names[at], oids.words[names[at]], behind
    end
    local company = oids.companies[tonumber(at:match('^1%.3%.6%.1%.4%.1%.(%d+)$'))]
    if company then
      return company, nil, behind, true
    end
    local shorter, last = at:match('^(.*)(%.%d+)$')
    at, behind = shorter, (last or '') .. behind
  end
end

local oid_words = { '%f[%a]oid', 'asn1', 'asn%.1', 'x%.?509', 'objectidentifier', 'snmp', 'extension', 'certificate' }

local oid = {
  name = 'oid',
  rank = 0,
  find = util.patterns('%f[%w.]%.?[0-2]%.%d+%.%d+[%d.]*%d%f[^%w.]'),
  explain = function(text, ctx)
    local plain = text:gsub('^%.', '')
    local _, dots = plain:gsub('%.', '')
    -- 2.5.4.3 could also be a version or an ip address
    if dots < 4 and not util.mentions(ctx, oid_words) then
      return
    end
    local name, words, behind, company = oid_name(plain)
    if not name or (dots < 4 and behind ~= '') then
      return
    end
    local rows = { { company and 'belongs to' or 'name', name } }
    rows[#rows + 1] = words and { 'means', words } or nil
    rows[#rows + 1] = behind ~= '' and { 'and then', behind } or nil
    return { title = 'object id (oid)', short = name .. (words and ', ' .. words or ''), rows = rows, rank = dots < 4 and 1 or 0 }
  end,
}

---@type whatis.Kind[]
return { sid, oid }
