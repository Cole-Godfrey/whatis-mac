-- what a flag does with exactly this value, like -mtime +30 for find. all the others get the text of their flag
local M = {}

---@param n string|number
local function many(n, unit)
  return ('%s %s%s'):format(n, unit, tonumber(n) == 1 and '' or 's')
end

local units = { s = 'second', m = 'minute', h = 'hour', d = 'day', w = 'week' }

-- find drops the rest of a day, so +30 only starts after 31 days
local function ago(did, unit)
  return function(value)
    local sign, digits, own = value:match('^([-+]?)(%d+)(%l?)$')
    local n = tonumber(digits)
    if not n or own ~= '' and (not units[own] or sign == '') then
      return
    elseif own ~= '' or unit == 'minute' then
      local time = many(n, units[own] or unit)
      return sign == '+' and ('%s more than %s ago'):format(did, time) or sign == '-' and ('%s in the last %s'):format(did, time) or ('%s %s ago'):format(did, time)
    elseif sign == '+' then
      return ('%s at least %s ago'):format(did, many(n + 1, unit))
    elseif sign == '-' and n == 1 or sign == '' and n == 0 then
      return did .. ' in the last 24 hours'
    end
    return sign == '-' and ('%s in the last %s'):format(did, many(n, unit)) or ('%s between %d and %s ago'):format(did, n, many(n + 1, unit))
  end
end

local sizes = { c = 'byte', k = 'KiB', M = 'MiB', G = 'GiB', T = 'TiB', P = 'PiB' }
local function size(value)
  local sign, n, unit = value:match('^([-+]?)(%d+)(%a?)$')
  if not n or unit ~= '' and not sizes[unit] then
    return
  elseif sign == '-' and n == '1' and unit ~= 'c' then
    return "empty. it rounds up, so everything else isn't below 1" .. (unit == '' and '' or '. on macs smaller than 1 ' .. sizes[unit])
  end
  local text = unit == '' and many(n, 'block') .. ' of 512 bytes' or unit == 'c' and many(n, 'byte') or n .. ' ' .. sizes[unit]
  return sign == '+' and 'larger than ' .. text or sign == '-' and 'smaller than ' .. text or text .. ', rounded up'
end

local types = { f = 'files', d = 'folders', l = 'links', b = 'block devices', c = 'character devices', p = 'named pipes', s = 'sockets' }
local function kind(value)
  local list = {}
  for letter in value:gmatch('[^,]+') do
    if not types[letter] then
      return
    end
    list[#list + 1] = types[letter]
  end
  return #list > 0 and 'only ' .. table.concat(list, ' and ') or nil
end

local function depth(value)
  return value == '0' and 'only the places you name' or value == '1' and "only what's right in there, not in the folders below" or value:find('^%d+$') and ('at most %d folders deep'):format(value) or nil
end

M.find = {
  ['-mtime'] = ago('changed', 'day'), ['-mmin'] = ago('changed', 'minute'), ['-atime'] = ago('read', 'day'), ['-amin'] = ago('read', 'minute'),
  ['-ctime'] = ago('its content, mode or owner changed', 'day'), ['-cmin'] = ago('its content, mode or owner changed', 'minute'),
  ['-size'] = size, ['-type'] = kind, ['-maxdepth'] = depth,
}

local function last(unit)
  return function(value)
    local sign, n = value:match('^([-+]?)(%d+)$')
    if sign == '+' then
      return ('everything from %s %s on'):format(unit, n)
    end
    return n and (n == '1' and 'the last ' .. unit or ('the last %s'):format(many(n, unit))) or nil
  end
end

local function first(unit)
  return function(value)
    local sign, n = value:match('^(%-?)(%d+)$')
    local text = n and (n == '1' and unit or many(n, unit))
    return text and (sign == '-' and 'all but the last ' or 'the first ') .. text or nil
  end
end

M.tail = { ['#'] = last('line'), ['-n'] = last('line'), ['--lines'] = last('line'), ['-c'] = last('byte'), ['--bytes'] = last('byte') }
M.head = { ['#'] = first('line'), ['-n'] = first('line'), ['--lines'] = first('line'), ['-c'] = first('byte'), ['--bytes'] = first('byte') }

local here = { localhost = true, ['127.0.0.1'] = true, ['[::1]'] = true, ['::1'] = true }

local function port(value)
  return (value:find('^%d+%-%d+$') and 'ports ' or 'port ') .. value
end

local function publish(value)
  local rest, protocol = value:match('^([^/]+)/?(%a*)$')
  local before, outer, inner = (rest or ''):match('^(.-):?([^:]*):([^:]+)$')
  protocol = protocol and protocol ~= '' and protocol ~= 'tcp' and ' (' .. protocol .. ')' or ''
  if not inner then
    return rest and rest:find('^[%d-]+$') and ('%s in there gets a free one here%s'):format(port(rest), protocol) or nil
  elseif outer == '' then
    return ('%s in there gets a free one here%s'):format(port(inner), protocol)
  end
  return ('%s here %s to %s in there%s%s'):format(port(outer), outer:find('%d%-%d') and 'lead' or 'leads', port(inner), protocol, here[before] and ', only for this computer' or '')
end

local function mount(value)
  local from, to, how = value:match('^(.-[^:]):([/\\][^:]*):?([%w,]*)$')
  if not from then
    return value:find('^/[^:]*$') and 'a new volume at ' .. value .. ' in there' or nil
  end
  local own = from:find('^[%w][%w_.-]*$') and 'the volume ' .. from or from .. ' from here'
  return ('%s is %s in there%s'):format(own, to, (',' .. how .. ','):find(',ro,', 1, true) and ', and only for reading' or '')
end

M['docker run'] = { ['-p'] = publish, ['--publish'] = publish, ['-v'] = mount, ['--volume'] = mount }
M['docker create'] = M['docker run']

-- [address:]port:host:port
local function tunnel(text, near, far)
  return function(value)
    local from, host, to = value:match('^(%d+):(.+):(%d+)$')
    if not from then
      from, host, to = value:match(':(%d+):(.+):(%d+)$')
    end
    if not from then
      return
    end
    return here[host] and text:format(from, 'port ' .. to .. ' ' .. far) or text:format(from, ('%s:%s, as %s sees it'):format(host, to, near))
  end
end

M.ssh = {
  ['-L'] = tunnel('port %s here leads to %s', 'the other side', 'over there'),
  ['-R'] = tunnel('port %s over there leads to %s', 'this computer', 'here'),
  ['-D'] = function(value)
    local n = value:match('^(%d+)$') or value:match(':(%d+)$')
    return n and ('a socks proxy on port %s here'):format(n) or nil
  end,
}

local function seconds(text)
  return function(value)
    return value:find('^%d+%.?%d*$') and text:format(many(value, 'second')) or nil
  end
end

M.curl = {
  ['-m'] = seconds('gives up after %s'), ['--max-time'] = seconds('gives up after %s'),
  ['--connect-timeout'] = seconds('gives up if nothing answers within %s'),
  ['--retry'] = function(value)
    return value:find('^%d+$') and ('tries again up to %s if it could help'):format(many(value, 'time')) or nil
  end,
}

---@param command string
---@param flag string
---@param value? string
---@return string?
function M.exactly(command, flag, value)
  if flag:find('^%-%d+$') then -- head -20
    flag, value = '#', flag:sub(2)
  end
  local rule = value and M[command] and M[command][flag]
  return rule and rule(value) or nil
end

return M
