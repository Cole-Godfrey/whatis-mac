local characters = require('whatis.characters')
local util = require('whatis.util')

local floor = math.floor

-- %5d and %20s in printf look like escapes too, but have no letter or digit in front
local function is_format(text)
  for at in text:gmatch('()%%%x%x') do
    local width = text:find('^%%%d[acdef]%f[%A]', at) or text:find('^%%%d%d[cdefgiopqstuvx]%f[%A]', at)
    local before = text:sub(math.max(at - 6, 1), at - 1)
    if not width or (before:find('%w$') and not before:find('%%%d*%a$')) then
      return false
    end
  end
  return true
end

-- i%20 in code is a remainder
local function is_remainder(text)
  return text:find('^[%w_.]*%%%d%d[,;]?$') ~= nil
end

local url = {
  name = 'url encoded',
  find = function(line, init, ctx)
    local at = line:find('%%%x%x', init)
    if not at or util.is_batch(ctx) then
      return
    end
    local stop = [=[[%s"'`<>()%[%]{}|]]=]
    local s, e = at, (line:find(stop, at) or #line + 1) - 1
    while s > init and not line:find('^' .. stop, s - 1) do
      s = s - 1
    end
    return s, e
  end,
  explain = function(text, ctx)
    local out = text:gsub('%%(%x%x)', function(h)
      return string.char(tonumber(h, 16))
    end)
    if #text == 3 and characters[out:byte()] then
      out = characters[out:byte()]
    end
    if util.readable(out) and (ctx.asked or text:find('://', 1, true) or not (is_format(text) or is_remainder(text))) then
      return { title = 'url encoded', short = util.clip(out, 80), rows = { { 'text', util.clip(out, 400) } } }
    end
  end,
}

-- what the first bytes give away
local files = {
  { '\137PNG', 'a png image' },
  { '\255\216\255', 'a jpeg image' },
  { 'GIF8', 'a gif image' },
  { 'RIFF....WEBP', 'a webp image' },
  { '%%PDF', 'a pdf' },
  { 'PK\3\4', 'a zip file' },
  { '\31\139', 'gzip data' },
  { '%zasm', 'a webassembly file' },
  { 'wOF2', 'a woff2 font' },
  { '%z%z%z.ssh%-', 'a public ssh key' },
  { '%z%z%z.ecdsa%-', 'a public ssh key' },
  { '\48\130', 'a certificate or key (der)' },
}

local base64 = {
  name = 'base64',
  find = util.patterns('%f[%w+/_-][%w+/_-]+=?=?'),
  explain = function(text, ctx)
    local long = #text >= 16 or (#text >= 8 and (ctx.asked or text:find('=$')))
    if not long or text:find('^%d+$') or (#text % 4 ~= 0 and not text:find('[_-]') and #text < 64) then
      return
    end
    local out = util.from_base64(text)
    if not out then
      return
    end
    -- a few odd characters come out by chance, so short text has to be plain. for one long word that's
    -- not enough, because someLongFunctionName is valid base64 too
    local plain = #text >= 16 or not out:find('[\128-\255]')
    if plain and text:find('^%a+$') then
      plain = select(2, out:gsub('[%w%s]', '')) > #out * 0.8
    end
    if plain and util.readable(out) then
      return { title = 'base64', short = util.clip(vim.fn.strtrans(out), 80), rows = { { 'text', util.clip(out, 600) } } }
    end
    for _, file in ipairs(#text >= 40 and files or {}) do
      if out:find('^' .. file[1]) then
        return { title = 'base64', short = file[2], rows = { { 'holds', file[2] } } }
      end
    end
  end,
}

local colors = { [0] = 'black', 'red', 'green', 'yellow', 'blue', 'magenta', 'cyan', 'white' }
local styles = {
  [0] = 'back to normal', [1] = 'bold', [2] = 'dim', [3] = 'italic', [4] = 'underlined', [5] = 'blinking', [7] = 'reversed',
  [8] = 'hidden', [9] = 'crossed out', [21] = 'double underline', [22] = 'not bold or dim', [23] = 'not italic',
  [24] = 'not underlined', [25] = 'not blinking', [27] = 'not reversed', [28] = 'not hidden', [29] = 'not crossed out',
  [39] = 'normal text color', [49] = 'normal background', [53] = 'line above', [55] = 'no line above', [59] = 'normal underline color',
}
local looks = { [1] = 'bold', [3] = 'italic', [4] = 'underline', [7] = 'reverse', [9] = 'strikethrough', [21] = 'underdouble' }
local underlines = {
  ['4:0'] = { 'not underlined' },
  ['4:1'] = { 'underlined', 'underline' },
  ['4:2'] = { 'double underline', 'underdouble' },
  ['4:3'] = { 'curly underline', 'undercurl' },
  ['4:4'] = { 'dotted underline', 'underdotted' },
  ['4:5'] = { 'dashed underline', 'underdashed' },
}
local xterm = {
  [0] = '#000000', '#cd0000', '#00cd00', '#cdcd00', '#0000ee', '#cd00cd', '#00cdcd', '#e5e5e5',
  '#7f7f7f', '#ff0000', '#00ff00', '#ffff00', '#5c5cff', '#ff00ff', '#00ffff', '#ffffff',
}

-- the 256 colors are 16 named ones, a 6x6x6 cube and 24 grays
local function rgb(n)
  if n < 16 then
    return vim.g['terminal_color_' .. n] or xterm[n]
  elseif n > 231 then
    local gray = 8 + (n - 232) * 10
    return ('#%02x%02x%02x'):format(gray, gray, gray)
  end
  local function level(i)
    return i == 0 and 0 or 55 + i * 40
  end
  n = n - 16
  return ('#%02x%02x%02x'):format(level(floor(n / 36)), level(floor(n / 6) % 6), level(n % 6))
end

local parts = {
  [38] = { 'text', 'fg' },
  [48] = { 'background', 'bg' },
  [58] = { 'underline', 'sp' },
}

---@return string? words
---@return vim.api.keyset.highlight? look
local function style(args)
  local words, look, codes = {}, {}, {}
  for _, arg in ipairs(vim.split(args, ';')) do
    local line = underlines[arg]
    if line then
      words[#words + 1] = line[1]
      if line[2] then
        look[line[2]] = true
      end
    else -- 38:2::255:135:0 is the same as 38;2;255;135;0
      vim.list_extend(codes, vim.split(arg:gsub(':+', ':'), ':'))
    end
  end
  if #codes == 1 and codes[1] == '' and #words > 0 then
    codes = {}
  end
  local i = 1
  while i <= #codes do
    local n = tonumber(codes[i]) or 0
    local tone = n % 10
    if parts[n] then
      local where, key = unpack(parts[n])
      local a, b, c = tonumber(codes[i + 2]), tonumber(codes[i + 3]), tonumber(codes[i + 4])
      if codes[i + 1] == '5' and a and a < 256 then
        look[key], i = rgb(a), i + 2
        if key ~= 'sp' then
          look['cterm' .. key] = a
        end
        words[#words + 1] = ('%s in color %d (%s)'):format(where, a, rgb(a))
      elseif codes[i + 1] == '2' and a and b and c then
        look[key], i = ('#%02x%02x%02x'):format(a, b, c), i + 4
        words[#words + 1] = ('%s in %s'):format(where, look[key])
      else
        return
      end
    elseif styles[n] then
      words[#words + 1] = styles[n]
      if looks[n] then
        look[looks[n]] = true
      end
    elseif colors[tone] and ((n >= 30 and n < 50) or (n >= 90 and n < 110)) then
      local back = n >= 100 or (n >= 40 and n < 50)
      local color = tone + (n >= 90 and 8 or 0)
      look[back and 'bg' or 'fg'], look[back and 'ctermbg' or 'ctermfg'] = rgb(color), color
      words[#words + 1] = (n >= 90 and 'bright ' or '') .. colors[tone] .. (back and ' background' or ' text')
    else
      return
    end
    i = i + 1
  end
  return table.concat(words, ', '), next(look) and look or nil
end

-- keyed by the letter a code ends in. %d is the number in front of it, or 1 without one
local moves = {
  A = 'move up %d',
  B = 'move down %d',
  C = 'move right %d',
  D = 'move left %d',
  E = 'go to the start of the line, %d down',
  F = 'go to the start of the line, %d up',
  G = 'go to column %d',
  d = 'go to row %d',
  L = 'insert %d lines',
  M = 'delete %d lines',
  P = 'delete %d characters',
  S = 'scroll up %d lines',
  T = 'scroll down %d lines',
  X = 'blank %d characters',
  J = {
    ['0'] = 'clear from the cursor to the end of the screen',
    ['1'] = 'clear from the start of the screen to the cursor',
    ['2'] = 'clear the screen',
    ['3'] = 'clear what scrolled off the screen',
  },
  K = {
    ['0'] = 'clear from the cursor to the end of the line',
    ['1'] = 'clear from the start of the line to the cursor',
    ['2'] = 'clear the line',
  },
  s = { ['0'] = 'remember where the cursor is' },
  u = { ['0'] = 'go back to where the cursor was saved' },
  n = { ['6'] = 'ask where the cursor is' },
}
local switches = {
  ['7'] = 'wrapping long lines',
  ['25'] = 'the cursor',
  ['1000'] = 'mouse clicks',
  ['1002'] = 'mouse clicks and drags',
  ['1003'] = 'every mouse move',
  ['1004'] = 'telling when the window gets or loses focus',
  ['1006'] = 'the newer format for mouse positions',
  ['1049'] = 'the second screen, which full screen programs use',
  ['2004'] = 'marking pasted text (bracketed paste)',
  ['2026'] = 'waiting with drawing until an update is done',
}

local terminal = {
  name = 'terminal code',
  rank = 0,
  find = util.patterns(unpack(vim.tbl_map(function(start)
    return start .. '%[%??[%d;:]*%a'
  end, util.escapes))),
  explain = function(text, ctx, _, e)
    if ctx.line:find('^%-', e + 1) then
      return -- ^[[A-Z] in a regular expression
    end
    local private, args, final = text:match('%[(%??)([%d;:]*)(%a)$')
    local words, look
    if private == '?' then
      words = switches[args] and (final == 'h' or final == 'l') and (final == 'h' and 'turn on ' or 'turn off ') .. switches[args]
      if args == '25' and words then
        words = final == 'h' and 'show the cursor' or 'hide the cursor'
      end
    elseif final == 'm' then
      words, look = style(args)
    else
      local move = moves[final]
      local row, col = args:match('^(%d*);?(%d*)$')
      if type(move) == 'table' then
        words = move[args == '' and '0' or args]
      elseif move and not args:find(';') then
        words = move:format(tonumber(args) or 1):gsub('( 1 %a+)s$', '%1')
      elseif row and (final == 'H' or final == 'f') then
        row, col = tonumber(row) or 1, tonumber(col) or 1
        words = row == 1 and col == 1 and 'go to the top left' or ('go to row %d, column %d'):format(row, col)
      end
    end
    if words then
      return { title = 'terminal code', short = words, rows = { { 'means', words, look } } }
    end
  end,
}

local hidden = {}
for n in pairs(characters) do
  if n > 0x7F then
    hidden[#hidden + 1] = vim.fn.nr2char(n, true)
  end
end

local entities = {
  amp = 38, lt = 60, gt = 62, quot = 34, apos = 39, nbsp = 0xA0, shy = 0xAD, ensp = 0x2002, emsp = 0x2003, thinsp = 0x2009,
  zwnj = 0x200C, zwj = 0x200D, lrm = 0x200E, rlm = 0x200F, copy = 0xA9, reg = 0xAE, trade = 0x2122, deg = 0xB0, plusmn = 0xB1,
  micro = 0xB5, para = 0xB6, sect = 0xA7, middot = 0xB7, bull = 0x2022, hellip = 0x2026, ndash = 0x2013, mdash = 0x2014, minus = 0x2212,
  times = 0xD7, divide = 0xF7, frac12 = 0xBD, frac14 = 0xBC, frac34 = 0xBE, ne = 0x2260, le = 0x2264, ge = 0x2265, asymp = 0x2248,
  infin = 0x221E, laquo = 0xAB, raquo = 0xBB, lsaquo = 0x2039, rsaquo = 0x203A, lsquo = 0x2018, rsquo = 0x2019, sbquo = 0x201A,
  ldquo = 0x201C, rdquo = 0x201D, bdquo = 0x201E, larr = 0x2190, uarr = 0x2191, rarr = 0x2192, darr = 0x2193, harr = 0x2194,
  check = 0x2713, cent = 0xA2, pound = 0xA3, yen = 0xA5, euro = 0x20AC, iexcl = 0xA1, iquest = 0xBF, szlig = 0xDF,
}

local find_escape = util.patterns(
  '\\u[dD][89abAB]%x%x\\u[dD][c-fC-F]%x%x', '\\u%x%x%x%x', '\\u{%x+}', '\\U%x%x%x%x%x%x%x%x', '%f[%w][uU]%+%x%x%x%x+%f[%W]',
  '&#%d+;', '&#[xX]%x+;', '&%l+%d*;', '\\x%x%x', unpack(hidden)
)

-- the number of a character written as an escape, or as itself
local function code(text)
  local high, low = text:match('^\\u(%x%x%x%x)\\u(%x%x%x%x)$')
  if high then
    return 0x10000 + (tonumber(high, 16) - 0xD800) * 1024 + tonumber(low, 16) - 0xDC00
  end
  local decimal = text:match('^&#(%d+);$')
  return tonumber(decimal) or tonumber(text:match('^[\\&Uu].-(%x+)[};]?$') or '', 16) or vim.fn.char2nr(text, true)
end

local character = {
  name = 'character',
  find = function(line, init, ctx)
    if ctx.asked and line:find('^[\194-\244][\128-\191]+$') then -- just one, like é
      return init, #line
    end
    local s, e = find_escape(line, init)
    while s and line:find('^\\x%x%x\\x%x%x', e - 3) do
      e = e + 4
    end
    return s, e
  end,
  explain = function(text)
    if text:find('^\\x%x%x') then
      text = text:gsub('\\x(%x%x)', function(h)
        return string.char(tonumber(h, 16))
      end)
      if #text > 1 and not util.readable(text) then
        return
      elseif #text > 1 and vim.fn.strchars(text) > 1 then
        return { title = 'escaped text', short = text, rows = { { 'text', text } } }
      end
    end
    local entity = text:match('^&(%l+%d*);$')
    if entity and not entities[entity] then
      return
    end
    local n = entities[entity] or (#text == 1 and text:byte()) or code(text)
    if n > 0x10FFFF or (n >= 0xD800 and n < 0xE000) then
      return
    end
    local char = n > 0 and vim.fn.nr2char(n, true) or ''
    local rows = { { 'code', ('U+%04X, %d'):format(n, n) } }
    if characters[n] then
      table.insert(rows, 1, { 'name', characters[n] })
    elseif vim.fn.strtrans(char) == char then
      table.insert(rows, 1, { 'shows', char })
    end
    if n > 0x7F then
      local bytes = char:gsub('.', function(c)
        return ('%02x '):format(c:byte())
      end)
      rows[#rows + 1] = { 'utf-8', vim.trim(bytes) }
    end
    return { title = 'character', short = characters[n] or char, rows = rows }
  end,
}

local signal = {
  name = 'signal',
  rank = 1,
  find = util.patterns('%f[%w_]SIG%u+%d?%f[^%w_]'),
  explain = function(text)
    local codes = require('whatis.codes')
    for n, entry in pairs(codes.signals) do
      if entry[1] == text:lower() then
        local rows = { { 'means', entry[2] }, tonumber(n) and { 'number', ('%d, or %d as an exit code'):format(n, n + 128) } or nil }
        for mac, name in ipairs(codes.mac_signals) do
          if name == entry[1] and mac ~= n then
            rows[#rows + 1] = { 'on macs', ('%d, or %d'):format(mac, mac + 128) }
          end
        end
        return { title = 'signal', short = entry[2], rows = rows }
      end
    end
  end,
}

---@type whatis.Kind[]
return { url, base64, terminal, character, signal }
