-- the parts of css that are hard to read: :nth-child(2n+1), cubic-bezier() and clamp()
local util = require('whatis.util')

local function join(list, word)
  return #list < 2 and (list[1] or '') or table.concat(list, ', ', 1, #list - 1) .. (' %s '):format(word or 'and') .. list[#list]
end

local ordinals = { 'first', 'second', 'third' }
local function nth(n)
  local tens = n % 100
  return ordinals[n] or n .. ((tens < 11 or tens > 13) and ({ 'st', 'nd', 'rd' })[n % 10] or 'th')
end

-- 2n+1 as { 2, 1 }
local function formula(text)
  text = text:lower():gsub('%s', '')
  if text == 'odd' then
    return 2, 1
  elseif text == 'even' then
    return 2, 0
  elseif text:find('^[+-]?%d+$') then
    return 0, tonumber((text:gsub('^%+', '')))
  end
  local a, b = text:match('^([+-]?%d*)n([+-]?%d*)$')
  if not a or b ~= '' and not b:find('^[+-]%d+$') then
    return
  end
  a = (a == '' or a == '+') and 1 or a == '-' and -1 or tonumber((a:gsub('^%+', '')))
  return a, b == '' and 0 or tonumber((b:gsub('^%+', '')))
end

---@param text string
---@return whatis.Answer?
local function which(text)
  local name, inside = text:match('^:(nth%-[%a-]+)%((.*)%)$')
  local part, of = inside:match('^(.-)%s+of%s+(.+)$')
  local a, b = formula(part or inside)
  if not a then
    return
  end
  local last = name:find('last') ~= nil
  local back = last and ', counted from the end' or ''
  local list, words = {}, nil
  for n = 0, 400 do
    local i = a * n + b
    if i >= 1 then
      list[#list + 1] = i
    end
    if a == 0 or a < 0 and i < 1 or a > 0 and #list == 4 then
      break
    end
  end
  table.sort(list)
  if #list == 0 then
    words = 'none, it counts from 1'
  elseif a == 0 then
    words = 'only the ' .. (last and (list[1] == 1 and 'last' or nth(list[1]) .. ' from the end') or nth(list[1]))
  elseif a == 1 then
    words = list[1] == 1 and 'all of them' or last and ('all but the last %d'):format(list[1] - 1) or ('all from the %s on'):format(nth(list[1]))
  elseif a < 0 then
    words = a == -1 and ('the %s %d'):format(last and 'last' or 'first', #list) or ('number %s%s'):format(join(vim.tbl_map(tostring, list)), back)
  else
    words = ('every %s one: %s and so on%s'):format(a == 2 and (b % 2 == 1 and 'odd' or 'even') or nth(a), table.concat(list, ', '), back)
  end
  local rows = { { 'takes', words } }
  if of then
    rows[#rows + 1] = { 'counts', 'only the ones that fit ' .. of }
  elseif name:find('child') then
    rows[#rows + 1] = { 'counts', 'all elements next to each other, not only the ones that fit the rest of the selector' }
  end
  return { title = 'css', short = words, rows = rows }
end

local curves = {
  ['0.25,0.1,0.25,1'] = 'the same as ease, the normal one', ['0.42,0,1,1'] = 'the same as ease-in', ['0,0,0.58,1'] = 'the same as ease-out', ['0.42,0,0.58,1'] = 'the same as ease-in-out', ['0,0,1,1'] = 'the same as linear',
  ['0.4,0,0.2,1'] = "the standard curve of material design, and tailwind's ease-in-out", ['0,0,0.2,1'] = "for things that come in, from material design. also tailwind's ease-out", ['0.4,0,1,1'] = "for things that go away, from material design. also tailwind's ease-in",
}

-- where the curve is after a part of the time
local function curve(x1, y1, x2, y2, x)
  local function at(p1, p2, t)
    return 3 * p1 * t * (1 - t) ^ 2 + 3 * p2 * t ^ 2 * (1 - t) + t ^ 3
  end
  local lo, hi = 0, 1
  for _ = 1, 40 do
    local t = (lo + hi) / 2
    if at(x1, x2, t) < x then
      lo = t
    else
      hi = t
    end
  end
  return at(y1, y2, (lo + hi) / 2)
end

---@param text string
---@return whatis.Answer?
local function bezier(text)
  local n = {}
  for part in text:match('%((.*)%)'):gmatch('[^,]+') do
    n[#n + 1] = tonumber(vim.trim(part))
  end
  if #n ~= 4 then
    return
  elseif n[1] < 0 or n[1] > 1 or n[3] < 0 or n[3] > 1 then
    return { title = 'css', short = "doesn't work", rows = { { 'careful', 'the first and the third number have to be from 0 to 1, or else browsers ignore it' } } }
  end
  local known = curves[('%g,%g,%g,%g'):format(n[1], n[2], n[3], n[4])]
  local early, half, late = curve(n[1], n[2], n[3], n[4], 0.1) / 0.1, curve(n[1], n[2], n[3], n[4], 0.5), (1 - curve(n[1], n[2], n[3], n[4], 0.9)) / 0.1
  local lowest, highest = 0, 1
  for i = 1, 99 do
    local y = curve(n[1], n[2], n[3], n[4], i / 100)
    lowest, highest = math.min(lowest, y), math.max(highest, y)
  end
  local speed = (early < 0.6 and 'starts slowly' or early > 1.6 and 'starts fast' or 'starts evenly') .. (late < 0.6 and ' and slows down at the end' or late > 1.6 and ' and ends fast' or ' and ends evenly')
  if math.abs(half - 0.5) < 0.01 and early > 0.95 and early < 1.05 and late > 0.95 and late < 1.05 then
    speed = 'the same speed all the time'
  end
  local rows = { { 'moves', speed }, { 'after half the time', ('%.0f%% done'):format(half * 100) } }
  if known then
    table.insert(rows, 1, { 'is', known })
  end
  if highest > 1.005 then
    rows[#rows + 1] = { 'bounces', ('it goes %.0f%% too far and comes back'):format((highest - 1) * 100) }
  end
  if lowest < -0.005 then
    rows[#rows + 1] = { 'swings back', ('it first goes %.0f%% the wrong way'):format(-lowest * 100) }
  end
  return { title = 'css', short = known or speed, rows = rows }
end

local function pixels(text)
  local n, unit = text:match('^%s*([%d.]+)(%a+)%s*$')
  n = tonumber(n)
  return n and (unit == 'px' and n or unit == 'rem' and n * 16) or nil
end

-- clamp(1rem, 2.5vw + 0.5rem, 2rem) stops growing at some width
---@param text string
---@return whatis.Answer?
local function clamp(text)
  local low, middle, high = text:match('^clamp%(([^,()]+),([^,()]+),([^,()]+)%)$')
  local min, max = pixels(low or ''), pixels(high or '')
  if not min or not max then
    return
  end
  local grow, rest = 0, 0
  for sign, part in ('+' .. middle:gsub('%s', '')):gmatch('([+-])([%d.]+%a+)') do
    local n = tonumber(part:match('^[%d.]+')) or 0
    local value = part:find('vw$') and 0 or pixels(part)
    if not value then
      return
    elseif part:find('vw$') then
      grow = grow + (sign == '-' and -n or n) / 100
    else
      rest = rest + (sign == '-' and -value or value)
    end
  end
  if grow <= 0 or max <= min or middle:gsub('%s', ''):gsub('[+-]?[%d.]+%a+', '') ~= '' then
    return
  end
  local from, to = (min - rest) / grow, (max - rest) / grow
  local words = ('%gpx on screens up to %.0fpx wide, %gpx from %.0fpx on, and it grows in between'):format(min, from, max, to)
  if from <= 0 then
    words = ('grows with the screen and stops at %gpx, when that is %.0fpx wide'):format(max, to)
  end
  return { title = 'css', short = words, rows = { { 'is', words }, (low .. high .. middle):find('rem') and { 'counts with', '1rem as 16px, which is normal' } or nil } }
end

---@type whatis.Kind[]
return {
  { name = 'css', rank = 0, find = util.patterns(':nth%-[%a-]+%([^()]*%)'), explain = which },
  { name = 'css', rank = 0, find = util.patterns('%f[%w]cubic%-bezier%([%d%s.,-]+%)'), explain = bezier },
  { name = 'css', rank = 0, find = util.patterns('%f[%w]clamp%([%d.]+%a+,[^(),]+,%s*[%d.]+%a+%s*%)'), explain = clamp },
}
