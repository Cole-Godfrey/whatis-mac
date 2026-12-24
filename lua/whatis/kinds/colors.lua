local util = require('whatis.util')

local floor, abs, max, min = math.floor, math.abs, math.max, math.min

-- screens store light with a curve, but math on colors needs it without
local function to_light(c)
  return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
end

local function from_light(c)
  return c <= 0.0031308 and c * 12.92 or 1.055 * c ^ (1 / 2.4) - 0.055
end

-- oklch says how light a color is, how strong and which hue, close to how people see it
local function to_oklch(r, g, b)
  r, g, b = to_light(r), to_light(g), to_light(b)
  local l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
  local m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
  local s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
  local x = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s
  local y = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
  return 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s, math.sqrt(x * x + y * y), math.deg(math.atan2(y, x)) % 360
end

local function from_oklab(light, x, y)
  local l = (light + 0.3963377774 * x + 0.2158037573 * y) ^ 3
  local m = (light - 0.1055613458 * x - 0.0638541728 * y) ^ 3
  local s = (light - 0.0894841775 * x - 1.2914855480 * y) ^ 3
  return from_light(4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s),
    from_light(-1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s),
    from_light(-0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s)
end

local function to_hsl(r, g, b)
  local top, low = max(r, g, b), min(r, g, b)
  local range, light = top - low, (top + low) / 2
  if range == 0 then
    return 0, 0, light
  end
  local hue = top == r and (g - b) / range or top == g and (b - r) / range + 2 or (r - g) / range + 4
  return hue * 60 % 360, range / (1 - abs(2 * light - 1)), light
end

local function from_hsl(hue, strength, light)
  local function channel(n)
    local k = (n + hue / 30) % 12
    return light - strength * min(light, 1 - light) * max(-1, min(k - 3, 9 - k, 1))
  end
  return channel(0), channel(8), channel(4)
end

-- up to how many degrees something has a name
local hues = {
  { 12, 'pink' }, { 36, 'red' }, { 80, 'orange' }, { 113, 'yellow' }, { 134, 'yellow-green' }, { 164, 'green' }, { 217, 'cyan' },
  { 282, 'blue' }, { 330, 'purple' }, { 360, 'pink' },
}
local tints = {
  { 25, 'pinkish ' }, { 50, 'reddish ' }, { 110, 'yellowish ' }, { 190, 'greenish ' }, { 285, 'bluish ' }, { 330, 'purplish ' }, { 360, 'pinkish ' },
}

local function pick(list, hue)
  for _, item in ipairs(list) do
    if hue <= item[1] then
      return item[2]
    end
  end
end

-- "dark blue". the limits come from comparing it with the names people gave colors in xkcd's survey
local function words(r, g, b)
  local light, strength, hue = to_oklch(r, g, b)
  local shade = light < (strength < 0.1 and 0.3 or 0.22) and 'very dark ' or light < 0.45 and 'dark ' or light > 0.9 and 'very light '
    or light > 0.75 and 'light ' or ''
  if strength < (light > 0.45 and light < 0.85 and 0.042 or 0.035) then
    local tint = strength > 0.012 and pick(tints, hue) or ''
    if light > (tint == '' and 0.965 or 0.92) then
      return tint ~= '' and tint .. 'white' or light > 0.995 and 'white' or 'almost white'
    elseif light < 0.13 then
      return light < 0.05 and 'black' or 'almost black'
    end
    return shade .. tint .. 'gray'
  end

  local name = pick(hues, hue)
  if strength > 0.25 and light > 0.6 and hue > 315 and hue < 345 then
    name = 'magenta'
  elseif (name == 'orange' or hue > 80 and hue < 98) and light < 0.86 and strength < (light > 0.72 and 0.1 or 0.135) then
    name = 'brown'
  elseif name == 'orange' and light < 0.55 then
    name = hue < 42 and 'red' or 'brown'
  elseif name == 'yellow' and light < 0.68 then
    name = 'olive'
  elseif name == 'yellow' and light < 0.77 then
    return 'dark yellow'
  elseif name == 'red' and light > 0.74 then
    name = 'pink'
  elseif name == 'red' and light > 0.7 and strength < 0.2 then
    return 'light red'
  elseif name == 'pink' and light < 0.55 then
    name = hue <= 12 and 'red' or hue > 340 and strength > 0.15 and 'magenta' or 'purple'
  elseif name == 'cyan' and light < 0.71 then
    name = 'teal'
  end
  local top = max(r, g, b)
  if light > 0.6 and (top - min(r, g, b)) / top > 0.6 then -- yellow and cyan are light by nature
    shade = ''
  elseif shade == '' and strength < 0.085 then
    shade = 'grayish '
  end
  return shade .. name
end

-- how the parts of rgb(), hsl(), oklch() and oklab() turn into red, green and blue, and what 100% of each part is
local functions = {
  rgb = {
    whole = { 255, 255, 255 },
    read = function(r, g, b, args)
      -- lots of code counts from 0 to 1 instead
      local small = max(r, g, b) <= 1 and args:find('%.')
      local top = small and 1 or 255
      return r / top, g / top, b / top
    end,
  },
  hsl = {
    whole = { 360, 100, 100 },
    read = function(h, s, l)
      return from_hsl(h % 360, s / 100, l / 100)
    end,
  },
  oklch = {
    whole = { 1, 0.4, 360 },
    read = function(l, c, h)
      return from_oklab(l, c * math.cos(math.rad(h)), c * math.sin(math.rad(h)))
    end,
  },
  oklab = {
    whole = { 1, 0.4, 0.4 },
    read = from_oklab,
  },
}

---@return number? r
---@return number? g
---@return number? b
---@return number? alpha
local function from_function(name, args)
  local kind = functions[name]
  args = args:gsub('deg', '')
  if not kind or args:find('[%a$@{]') then -- var(--x) and other things to work out first
    return
  end
  local n = {}
  for number, percent in args:gmatch('([+-]?[%d.]+)(%%?)') do
    local value = tonumber(number)
    n[#n + 1] = value and percent == '%' and value / 100 * (kind.whole[#n + 1] or 1) or value
  end
  if #n ~= 3 and #n ~= 4 then
    return
  end
  local r, g, b = kind.read(n[1], n[2], n[3], args)
  return r, g, b, n[4]
end

---@return number? r
---@return number? g
---@return number? b
---@return number? alpha
local function from_hex(digits, alpha_first)
  if #digits < 5 then
    digits = digits:gsub('.', '%0%0')
  end
  local n = {}
  for pair in digits:gmatch('..') do
    n[#n + 1] = tonumber(pair, 16) / 255
  end
  if alpha_first and n[4] then
    return n[2], n[3], n[4], n[1]
  end
  return n[1], n[2], n[3], n[4]
end

local color_words = {
  'colou?r', 'background', 'border', 'fill', 'stroke', '%f[%a]fg%f[%A]', '%f[%a]bg%f[%A]', '%f[%a]gui[fbs][gp]%f[%A]', 'palette', 'theme',
  'shadow', 'gradient', 'tint', '%f[%a]hex%f[%A]',
}

local names = {}
for name, digits in ([[
  aliceblue f0f8ff antiquewhite faebd7 aqua 00ffff aquamarine 7fffd4 azure f0ffff beige f5f5dc bisque ffe4c4 black 000000 blanchedalmond ffebcd
  blue 0000ff blueviolet 8a2be2 brown a52a2a burlywood deb887 cadetblue 5f9ea0 chartreuse 7fff00 chocolate d2691e coral ff7f50 cornflowerblue 6495ed
  cornsilk fff8dc crimson dc143c cyan 00ffff darkblue 00008b darkcyan 008b8b darkgoldenrod b8860b darkgray a9a9a9 darkgreen 006400 darkgrey a9a9a9
  darkkhaki bdb76b darkmagenta 8b008b darkolivegreen 556b2f darkorange ff8c00 darkorchid 9932cc darkred 8b0000 darksalmon e9967a darkseagreen 8fbc8f
  darkslateblue 483d8b darkslategray 2f4f4f darkslategrey 2f4f4f darkturquoise 00ced1 darkviolet 9400d3 deeppink ff1493 deepskyblue 00bfff
  dimgray 696969 dimgrey 696969 dodgerblue 1e90ff firebrick b22222 floralwhite fffaf0 forestgreen 228b22 fuchsia ff00ff gainsboro dcdcdc
  ghostwhite f8f8ff gold ffd700 goldenrod daa520 gray 808080 green 008000 greenyellow adff2f grey 808080 honeydew f0fff0 hotpink ff69b4 indianred cd5c5c
  indigo 4b0082 ivory fffff0 khaki f0e68c lavender e6e6fa lavenderblush fff0f5 lawngreen 7cfc00 lemonchiffon fffacd lightblue add8e6 lightcoral f08080
  lightcyan e0ffff lightgoldenrodyellow fafad2 lightgray d3d3d3 lightgreen 90ee90 lightgrey d3d3d3 lightpink ffb6c1 lightsalmon ffa07a
  lightseagreen 20b2aa lightskyblue 87cefa lightslategray 778899 lightslategrey 778899 lightsteelblue b0c4de lightyellow ffffe0 lime 00ff00
  limegreen 32cd32 linen faf0e6 magenta ff00ff maroon 800000 mediumaquamarine 66cdaa mediumblue 0000cd mediumorchid ba55d3 mediumpurple 9370db
  mediumseagreen 3cb371 mediumslateblue 7b68ee mediumspringgreen 00fa9a mediumturquoise 48d1cc mediumvioletred c71585 midnightblue 191970
  mintcream f5fffa mistyrose ffe4e1 moccasin ffe4b5 navajowhite ffdead navy 000080 oldlace fdf5e6 olive 808000 olivedrab 6b8e23 orange ffa500
  orangered ff4500 orchid da70d6 palegoldenrod eee8aa palegreen 98fb98 paleturquoise afeeee palevioletred db7093 papayawhip ffefd5 peachpuff ffdab9
  peru cd853f pink ffc0cb plum dda0dd powderblue b0e0e6 purple 800080 rebeccapurple 663399 red ff0000 rosybrown bc8f8f royalblue 4169e1
  saddlebrown 8b4513 salmon fa8072 sandybrown f4a460 seagreen 2e8b57 seashell fff5ee sienna a0522d silver c0c0c0 skyblue 87ceeb slateblue 6a5acd
  slategray 708090 slategrey 708090 snow fffafa springgreen 00ff7f steelblue 4682b4 tan d2b48c teal 008080 thistle d8bfd8 tomato ff6347 turquoise 40e0d0
  violet ee82ee wheat f5deb3 white ffffff whitesmoke f5f5f5 yellow ffff00 yellowgreen 9acd32
]]):gmatch('(%l+) (%x+)') do
  names[name] = digits
end
-- everybody knows how these look
local plain = {}
for name in ('black white red green blue yellow orange purple pink brown gray grey'):gmatch('%l+') do
  plain[name] = true
end

local n = util.hex
local find_color = util.patterns(
  '#' .. n(3) .. '%f[^%w_-]', '#' .. n(4) .. '%f[^%w_-]', '#' .. n(6) .. '%f[^%w_-]', '#' .. n(8) .. '%f[^%w_-]',
  '%f[%w]0x' .. n(6) .. '%f[^%w_]', '%f[%w]0x' .. n(8) .. '%f[^%w_]',
  '%f[%w]rgba?%b()', '%f[%w]hsla?%b()', '%f[%w]oklch%b()', '%f[%w]oklab%b()',
  '%f[%w.]%d%d?%d?%.?%d* %d%d?%d?%.?%d*%% %d%d?%d?%.?%d*%%' -- shadcn keeps hsl colors in css without the hsl()
)

-- #123456 can also be an issue, #facade a heading and #bad the length of a lua table
local function sure(digits, ctx, s, e)
  local letters = digits:find('%a')
  if ctx.asked or (letters and digits:find('%d') and #digits > 4) then
    return true
  end
  local before = ctx.line:sub(1, s - 1)
  local said = util.mentions(ctx, color_words) or ctx.line:find('^;', e + 1)
  if letters then
    return said or before:find('["\'`]$')
  end
  local assigned = before:find('[%w-]%s*[:=][^:]*$') and not before:find('%s%($')
  return (said and assigned) or (#digits ~= 4 and before:find('["\']$'))
end

---@param shown? string how it's written, unless that's hex
---@param rank? integer
local function answer(r, g, b, alpha, shown, rank)
  local outside = max(r, g, b) > 1.01 or min(r, g, b) < -0.01
  if outside and shown == 'rgb' then
    return
  end
  r, g, b = max(0, min(1, r)), max(0, min(1, g)), max(0, min(1, b))
  local function byte(c)
    return floor(c * 255 + 0.5)
  end
  local hex = ('#%02x%02x%02x'):format(byte(r), byte(g), byte(b))
  local looks = words(r, g, b)
  local rows = { { 'shows', '██████', { fg = hex } }, { 'looks', looks } }
  if shown then
    rows[#rows + 1] = { 'hex', hex .. (outside and ', as close as most screens get' or '') }
  end
  if shown ~= 'rgb' then
    rows[#rows + 1] = { 'rgb', ('%d, %d, %d'):format(byte(r), byte(g), byte(b)) }
  end
  if shown ~= 'hsl' then
    local h, strength, light = to_hsl(r, g, b)
    rows[#rows + 1] = { 'hsl', ('%d, %.0f%%, %.0f%%'):format(floor(h + 0.5) % 360, strength * 100, light * 100) }
  end
  if alpha and alpha < 1 then
    rows[#rows + 1] = { 'opacity', ('%.0f%%'):format(alpha * 100) }
  end
  return { title = 'color', short = looks, rows = rows, rank = rank or 1 }
end

-- color: papayawhip
local find_name, explain_name = util.after({
  { { 'color', 'background', 'fill', 'stroke', 'border' }, '%f[%w][%w-]*color["\']?%s*[:=]%s*["\']?()%l+()%f[^%w_(.%-]', function(text)
    return names[text] and not plain[text] and answer(from_hex(names[text])) or nil
  end },
  { { 'background', 'fill', 'stroke' }, '%f[%w][%w-]*%f[%w][bfs][ait][clr][klo][%l]*["\']?%s*[:=]%s*["\']?()%l+()%f[^%w_(.%-]', function(text)
    return names[text] and not plain[text] and answer(from_hex(names[text])) or nil
  end },
})

local color = {
  name = 'color',
  find = function(_, init, ctx)
    return find_color(ctx.lower, init)
  end,
  explain = function(text, ctx, s, e)
    text = text:lower()
    local r, g, b, alpha
    local name, args = text:match('^(%a+)(%b())$')
    if name then
      name = name:gsub('a$', '')
      r, g, b, alpha = from_function(name, args)
    elseif text:find('^#') then
      local digits = text:sub(2)
      if ctx.line:sub(1, s - 1):find('[%w_&/]$') or not sure(digits, ctx, s, e) then -- not in &#123456; or page#abc123
        return
      end
      r, g, b, alpha = from_hex(digits, ctx.path:find('%.a?xa?ml$'))
    elseif text:find('^0x') then
      if ctx.asked or not util.mentions(ctx, color_words) then
        return
      end
      r, g, b, alpha = from_hex(text:sub(3), true)
    elseif ctx.line:sub(1, s - 1):find('%-%-[%w-]+:%s*$') then
      name = 'hsl'
      r, g, b, alpha = from_function(name, text)
    end
    if not r then
      return
    end

    return answer(r, g, b, alpha, name, text:find('^0x') and 2 or 1)
  end,
}

local by_name = {
  name = 'color',
  find = function(line, init, ctx)
    if ctx.asked and init == 1 and names[ctx.lower] then
      return 1, #line
    end
    return find_name(line, init, ctx)
  end,
  explain = function(text, ctx, s)
    return ctx.asked and names[text:lower()] and answer(from_hex(names[text:lower()])) or explain_name(text, ctx, s)
  end,
}

---@type whatis.Kind[]
return { color, by_name }
