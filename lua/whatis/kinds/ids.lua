local time = require('whatis.time')
local util = require('whatis.util')

local floor, hex = math.floor, util.hex

local claims = {
  exp = 'expires', iat = 'issued', nbf = 'valid from', auth_time = 'signed in',
  iss = 'issuer', sub = 'subject', aud = 'audience', jti = 'token id',
}
local claim_order = { 'exp', 'iat', 'nbf', 'auth_time', 'iss', 'sub', 'aud' }

local function decode(part)
  local ok, value = pcall(vim.json.decode, util.from_base64(part) or '')
  return ok and type(value) == 'table' and value or nil
end

local function claim(key, v, ctx)
  local label = claims[key] or key
  if type(v) == 'number' and claims[key] and v > 1e8 and v < 1e11 then
    if key == 'exp' and v <= ctx.now then
      label = 'expired'
    end
    return label, time.format(v, { utc = true, weekday = false }) .. ', ' .. time.relative(v, ctx.now)
  elseif type(v) == 'number' then
    return label, v == floor(v) and ('%.0f'):format(v) or tostring(v)
  end
  return label, util.clip(type(v) == 'string' and v or vim.json.encode(v), 100)
end

local jwt = {
  name = 'jwt',
  rank = 0,
  find = util.patterns('%f[%w_-]eyJ[%w_-]+%.[%w_-]+%.[%w_-]*'),
  explain = function(text, ctx)
    local first, second = text:match('^([^.]+)%.([^.]+)')
    local head, body = decode(first), decode(second)
    if not head or not head.alg then
      return
    end
    local answer = { title = 'json web token', rows = { { 'signed with', tostring(head.alg) .. ' (not checked here)' } } }
    if not body then
      return answer
    end
    local rest = vim.tbl_filter(function(key)
      return not vim.list_contains(claim_order, key)
    end, vim.tbl_keys(body))
    table.sort(rest)
    for _, key in ipairs(vim.list_extend(vim.deepcopy(claim_order), rest)) do
      if body[key] ~= nil then
        local label, value = claim(key, body[key], ctx)
        answer.rows[#answer.rows + 1] = { label, value }
        if key == 'exp' and type(body.exp) == 'number' then
          answer.short = label .. ' ' .. time.relative(body.exp, ctx.now)
        end
      end
    end
    return answer
  end,
}

local versions = {
  ['1'] = '1, made from the time and the machine',
  ['2'] = '2, dce security',
  ['3'] = '3, md5 of a name',
  ['4'] = '4, random',
  ['5'] = '5, sha-1 of a name',
  ['6'] = '6, made from the time, sorts by age',
  ['7'] = '7, starts with the time, sorts by age',
  ['8'] = '8, custom layout',
}

-- the rest of the line after an id in one of the lists, and which column the id is in
local function look_up(text, id)
  local at = text:find(id, 1, true)
  if at then
    return text:match('^[^\n]*', at + #id + 1), text:sub(at - 1, at - 1) == '\n'
  end
end

local lists = {
  { 'other', '%s' },
  { 'partitions', 'a type of partition: %s' },
  { 'visual_studio', 'a type of project in visual studio: %s' },
  { 'devices', 'a class of devices in windows: %s' },
  { 'asr', 'a rule of microsoft defender: %s' },
  { 'apps', '%s' },
  { 'azure_roles', 'a role in azure: %s' },
  { 'entra_roles', 'a role in entra (azure ad): %s' },
}

-- what an id stands for that always means the same
local function known_as(id)
  local uuids = require('whatis.uuids')
  for _, list in ipairs(lists) do
    local words = look_up(uuids[list[1]], id)
    if words then
      return list[2]:format(words)
    end
  end
  local short = id:match('^0000(%x%x%x%x)%-0000%-1000%-8000%-00805f9b34fb$')
  local words = short and look_up(uuids.bluetooth, '\n' .. short)
  if words then
    return 'bluetooth: ' .. words
  end
  local found, graph = pcall(require, 'whatis.graph') -- the web page leaves it out
  local rest, alone = look_up(found and graph or '', id)
  if rest then
    return ('the permission %s in microsoft graph, for an app %s'):format(rest:match('%S+$'), alone and 'on its own' or 'that acts for a user')
  end
end

local uuid = {
  name = 'uuid',
  rank = 0,
  find = util.patterns('%f[%w]' .. table.concat({ hex(8), hex(4), hex(4), hex(4), hex(12) }, '%-') .. '%f[%W]'),
  explain = function(text, ctx)
    local h = text:gsub('%-', ''):lower()
    if h:find('^0+$') then
      return { title = 'uuid', short = 'nil', rows = { { 'value', 'nil, all zeros' } } }
    elseif h:find('^f+$') then
      return { title = 'uuid', short = 'max', rows = { { 'value', 'max, all ones' } } }
    end
    local known = known_as(text:lower())
    if known then
      return { title = 'uuid', short = known, rows = { { 'known as', known } } }
    elseif not h:find('^[89ab]', 17) then
      return { title = 'uuid', rows = { { 'version', 'none, this is an older layout' } } }
    end
    local version = h:sub(13, 13)
    local rows = { { 'version', versions[version] or version .. ', not a known one' } }
    local t, frac
    if version == '7' then
      local ms = tonumber(h:sub(1, 12), 16)
      t, frac = floor(ms / 1000), ('%03d'):format(ms % 1000)
    elseif version == '1' or version == '6' then
      -- 100 nanosecond steps since 1582-10-15, stored in a different order in each version
      local high, mid, low = h:sub(14, 16), h:sub(9, 12), h:sub(1, 8)
      if version == '6' then
        high, mid, low = h:sub(1, 3), h:sub(4, 7), h:sub(8, 12) .. h:sub(14, 16)
      end
      local ticks = tonumber(high, 16) * 2 ^ 48 + tonumber(mid, 16) * 2 ^ 32 + tonumber(low, 16)
      t = floor(ticks / 1e7) - 12219292800
    end
    if t then
      vim.list_extend(rows, util.moment(t, ctx, frac))
    end
    return { title = 'uuid', short = t and util.short_time(t, ctx), rows = rows }
  end,
}

local ulid = {
  name = 'ulid',
  rank = 0,
  find = util.patterns('%f[%w][0-7]' .. ('[0-9A-HJKMNP-TV-Z]'):rep(25) .. '%f[%W]'),
  explain = function(text, ctx)
    local ms = 0
    for c in text:sub(1, 10):gmatch('.') do
      ms = ms * 32 + ('0123456789ABCDEFGHJKMNPQRSTVWXYZ'):find(c, 1, true) - 1
    end
    local t = floor(ms / 1000)
    -- any 26 letters and digits would fit, so the time has to make sense
    if not ctx.asked and (t < 946684800 or t > ctx.now + 366 * 86400) then
      return
    end
    return { title = 'ulid', short = util.short_time(t, ctx), rows = util.moment(t, ctx, ('%03d'):format(ms % 1000)) }
  end,
}

local objectid = {
  name = 'objectid',
  find = util.patterns('%f[%w]' .. hex(24) .. '%f[%W]'),
  explain = function(text, ctx)
    local t = tonumber(text:sub(1, 8), 16)
    if t < 1230768000 or t > ctx.now + 86400 then -- mongodb is from 2009
      return
    end
    return { title = 'mongodb objectid', short = util.short_time(t, ctx), rows = util.moment(t, ctx) }
  end,
}

-- discord and x put the time in the top bits of their ids, counted from a day they each picked
local sites = { { 'discord', 1420070400000 }, { 'x (twitter)', 1288834974657 } }
local site_words = { 'snowflake', 'discord', 'guild', 'channel', 'twitter', 'tweet', 'x%.com', 'status/' }

local snowflake = {
  name = 'snowflake',
  find = util.patterns('%f[%w]%d+%f[%W]'),
  explain = function(text, ctx)
    if #text < 17 or #text > 19 then
      return
    end
    -- too big for a lua number, so divide by 2^22 digit by digit
    local ms, rest = 0, 0
    for c in text:gmatch('%d') do
      rest = rest * 10 + tonumber(c)
      ms = ms * 10 + floor(rest / 4194304)
      rest = rest % 4194304
    end
    local rows = {}
    for _, site in ipairs(sites) do
      local t = floor((ms + site[2]) / 1000)
      if t <= ctx.now + 86400 then
        rows[#rows + 1] = { site[1], time.format(t, { utc = true, weekday = false }) .. ', ' .. time.relative(t, ctx.now) }
      end
    end
    if #rows == 0 then
      return
    end
    local sure = not ctx.asked and util.mentions(ctx, site_words)
    return { title = 'made at, if this id is from', rows = rows, rank = sure and 1 or 3 }
  end,
}

---@type whatis.Kind[]
return { jwt, uuid, ulid, objectid, snowflake }
