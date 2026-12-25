-- what only gets an answer when somebody asks for exactly this text, because in code it would be a wrong guess or obvious
local time = require('whatis.time')
local util = require('whatis.util')

local floor = math.floor

local known = {
  ['42'] = 'the answer to life, the universe and everything',
  ['1337'] = 'leet, the way elite hackers spell it',
  ['8675309'] = "jenny's phone number, from the song",
  ['4 8 15 16 23 42'] = 'the numbers from lost',
  ['0118 999 881 999 119 725 3'] = 'the new number of the emergency services, from the it crowd',
  ['09 f9 11 02 9d 74 e3 5b d8 41 56 c5 63 56 88 c0'] = 'a key that hd dvds were locked with. when lawyers wanted it off the web in 2007, everybody posted it',
  ['hunter2'] = 'all i see is *******',
  ['correct horse battery staple'] = 'the password from xkcd 936. easy to remember, and by now also easy to guess',
  ['dqw4w9wgxcq'] = 'you know which video this is',
  ['xyzzy'] = 'the magic word from colossal cave, one of the first adventure games',
  ['lorem ipsum'] = 'text that only fills space, cut out of a book that cicero wrote in 45 bc',
  [':(){ :|:& };:'] = 'a fork bomb. it starts a function that starts itself twice, until the machine is full. don\'t run it',
  ['nan'] = "not a number, like 0 / 0 in floats. it's not even equal to itself",
  ['ncc-1701'] = 'the uss enterprise',
  ['utf-8'] = 'the usual way to store text, with 1 to 4 bytes for each character',
  ['16:9'] = 'the shape of most screens and videos, like 1920x1080',
  ['9:16'] = 'the shape of videos on phones, like 1080x1920',
  ['16:10'] = 'the shape of many laptop screens, like 2560x1600',
  ['21:9'] = 'the shape of wide screens and many movies',
  ['4:3'] = 'the shape of old tvs, and of the pictures from most phones',
  ['3:2'] = 'the shape of the pictures from most cameras',
}
known['09f911029d74e35bd84156c5635688c0'] = known['09 f9 11 02 9d 74 e3 5b d8 41 56 c5 63 56 88 c0']
known['01189998819991197253'] = known['0118 999 881 999 119 725 3']
known['4815162342'] = known['4 8 15 16 23 42']
known[':(){:|:&};:'] = known[':(){ :|:& };:']

-- signs are hard to search for
local signs = {
  ['!='] = 'not equal',
  ['=='] = 'equal. in javascript and php it changes the types first, so "1" == 1',
  ['==='] = 'equal, and of the same type (javascript, php). in ruby it asks whether the right side fits the left one',
  ['!=='] = 'not equal, or not of the same type (javascript, php)',
  ['~='] = 'not equal in lua and matlab. in css it finds one word in an attribute, and in python versions it means about this one',
  ['<>'] = 'not equal in sql and basic. in java and typescript the types get filled in, in haskell it joins two things',
  ['=~'] = 'fits a regex (bash, perl, ruby)',
  ['!~'] = "doesn't fit a regex (perl, ruby, awk)",
  ['<=>'] = 'compares and gives -1, 0 or 1. people call it the spaceship (ruby, php, c++, perl). in mysql it is an = that also works for null',
  ['=>'] = 'what comes after it belongs to what is in front: a function in javascript, c# and scala, a value in php, ruby and rust',
  ['->'] = 'a field of what a pointer points to in c, a method in php, what a function returns in rust, python and swift, a function in java and kotlin',
  ['::'] = 'something inside of a type or module (c++, rust, php, ruby). postgres changes the type with it, and haskell says which type something has',
  [':='] = 'makes a variable and sets it (go). in python it sets one in the middle of an expression, in makefiles it is worked out right away',
  ['?.'] = "goes on only if there is something, or else the result is undefined, null or nil. it's called optional chaining (javascript, c#, kotlin, swift)",
  ['?->'] = 'goes on only if there is something, or else the result is null (php)',
  ['&.'] = 'calls the method only if there is something, or else the result is nil (ruby)',
  ['??'] = 'the left side, or the right one if the left is null (javascript, c#, php, swift)',
  ['??='] = "sets it only if it's null (javascript, c#, php)",
  ['?:'] = 'the left side, or the right one if the left is null or false. people call it elvis (kotlin, php, groovy, c with gnu extensions)',
  ['||'] = 'or. in a shell the right side runs only if the left one failed, and in sql it joins texts',
  ['&&'] = 'and. in a shell the right side runs only if the left one worked',
  ['||='] = "sets it only if it's false or null (ruby, javascript)",
  ['|>'] = 'gives the left side to the function on the right (elixir, f#, ocaml, r, gleam)',
  ['<|'] = 'gives the right side to the function on the left (f#, elm)',
  ['>>='] = 'moves the bits to the right and keeps the result. in haskell it gives the result of one step to the next (bind)',
  ['>>>'] = 'moves the bits to the right and fills up with zeros (java, javascript). in python it is the prompt',
  ['<<<'] = 'gives a text to a command as its input (bash). in php a longer text starts there',
  ['<-'] = 'sends to a channel or receives from one (go), sets a variable (r), gets the result of a step (haskell, scala)',
  ['...'] = 'the rest, or all of them one by one (javascript, go, c++). in python it stands for something left out',
  ['..'] = 'from here to there (rust, kotlin, ruby, haskell), or joins texts (lua). as a folder it is the one above',
  ['..='] = 'from here to there, with the last one (rust)',
  ['..<'] = 'from here to there, without the last one (swift, kotlin)',
  ['**'] = 'to the power of (python, javascript, ruby), or takes a dict apart (python). in a path it stands for any folders',
  ['//'] = 'a comment in most languages. in python and lua it divides and rounds down, and in perl it is the right side if the left one is not set',
  ['%'] = 'what is left over from dividing. in python it also fills values into a text',
  ['^'] = 'each bit that only one side has (xor). in lua, r, julia and haskell it is to the power of',
  ['~'] = 'turns every bit around. as a folder it is your home folder',
  ['&^'] = "the bits of the left side that the right one doesn't have (go)",
  ['!!'] = 'turns anything into true or false (javascript). in kotlin it is an error if there is null, and in a shell it is the last command',
  ['!$'] = 'the last word of the command before, in bash and zsh',
  ['!'] = 'not. after a value it says that it is never null (typescript, swift)',
  ['@@'] = 'a variable of the whole class (ruby), or one of the server (mysql, sql server)',
  ['<*>'] = 'puts a function and a value together that are both wrapped in something (haskell)',
  ['<$>'] = 'uses a function on what is inside, like map (haskell)',
  ['$$'] = "the number of the shell's process. in makefiles it is a single $, and in postgres it surrounds text",
  ['<<'] = 'moves the bits to the left, so 1 << 3 is 8. in a shell text for a command follows, up to a word',
  ['>>'] = 'moves the bits to the right, so 8 >> 3 is 1. in a shell it adds to a file',
  ['&'] = 'the bits that both sides have. in a shell the command runs in the background, and in c and rust it is the address of something',
  ['|'] = 'the bits that one of the sides has. in a shell the output goes to the next command, and in types it means or',
  [';;'] = 'the end of a case (bash)',
}

local function means(title, words)
  return { title = title, short = words, rows = { { 'means', words } } }
end

-- the first bytes of files, for the ones that are letters
local starts = {
  { '^mz$', "a windows program (.exe or .dll). it's named after mark zbikowski, who worked on ms-dos" },
  { '^pk$', "a zip file, and with it also .docx, .jar and .apk. it's named after phil katz, who made pkzip" }, { '^pk\\x03\\x04$', 'a zip file, and with it also .docx, .jar and .apk' },
  { '^%%pdf', 'a pdf file' }, { '^gif8[79]a$', 'a gif picture' }, { '^riff$', 'a wav, webp or avi file' }, { '^oggs$', 'an ogg file, like .ogg or .opus' }, { '^flac$', 'a flac file' },
  { '^id3$', 'an mp3 file with a title, an artist and so on' }, { '^bm$', 'a bmp picture' }, { '^\\x7felf$', 'a program for linux (elf)' }, { '^\\177elf$', 'a program for linux (elf)' },
  { '^\\x89png', 'a png picture' }, { '^\\211png', 'a png picture' }, { '^!<arch>$', 'a library for linking (.a), or a .deb package' }, { '^sqlite format 3$', 'a sqlite database' },
  { '^rar!$', 'a rar file' }, { '^bzh$', 'a file packed with bzip2' }, { '^wof2$', 'a font for websites (woff2)' }, { '^woff$', 'a font for websites (woff)' }, { '^otto$', 'an opentype font (.otf)' },
  { '^ustar$', 'a tar archive. this is at byte 257, not at the start' }, { '^#!$', 'a script. the program that runs it comes after it' }, { '^\\0asm$', 'a webassembly file' }, { '^{\\rtf$', 'a rich text document (.rtf)' },
}

local short_escapes = {
  n = { 10, 'a new line' }, t = { 9, 'a tab' }, r = { 13, 'goes back to the start of the line. windows ends its lines with \\r\\n' }, a = { 7, 'the terminal makes a sound' },
  b = { 8, 'goes one character back. in a regex it is the edge of a word' }, f = { 12, 'a new page, for printers' }, v = { 11, 'a vertical tab, hardly used' }, e = { 27, 'escape, which starts codes for the terminal' },
  ['0'] = { 0, 'a zero byte, which ends a text in c' }, ['\\'] = { 92, 'a single backslash' },
}

local screens = {
  ['640x480'] = 'vga', ['800x600'] = 'svga', ['1024x768'] = 'xga', ['1280x720'] = 'hd (720p)', ['1280x800'] = 'wxga', ['1366x768'] = 'the screen of many cheap laptops', ['1440x900'] = 'wxga+', ['1600x900'] = 'hd+',
  ['1920x1080'] = 'full hd (1080p)', ['1920x1200'] = 'wuxga', ['2048x1080'] = '2k in cinemas', ['2560x1080'] = 'ultrawide full hd', ['2560x1440'] = 'qhd (1440p)', ['2560x1600'] = 'wqxga', ['3440x1440'] = 'ultrawide qhd',
  ['3840x2160'] = '4k (2160p, uhd)', ['4096x2160'] = '4k in cinemas', ['5120x2880'] = '5k', ['6016x3384'] = '6k', ['7680x4320'] = '8k', ['720x576'] = 'tv in europe (pal)', ['720x480'] = 'tv in the us and japan (ntsc)',
  ['320x200'] = 'cga, and old dos games', ['320x240'] = 'qvga', ['160x144'] = 'the game boy', ['256x240'] = 'the nes', ['1080x1920'] = 'full hd, upright', ['1080x1080'] = 'square posts', ['1200x630'] = 'previews of links (og:image)',
}

local function divisor(a, b)
  return b == 0 and a or divisor(b, a % b)
end

local function screen(text)
  local w, h = text:match('^(%d+) ?[x×] ?(%d+)$')
  w, h = tonumber(w), tonumber(h)
  if not w or w < 16 or h < 16 or w > 1e5 or h > 1e5 then
    return
  end
  local d = divisor(w, h)
  local rows = { { 'pixels', util.commas(w * h) } }
  if screens[w .. 'x' .. h] then
    table.insert(rows, 1, { 'called', screens[w .. 'x' .. h] })
  end
  if w / d < 100 and h / d < 100 then
    local shape = ('%d:%d'):format(w / d, h / d)
    rows[#rows + 1] = { 'shape', ({ ['8:5'] = '16:10', ['7:3'] = '21:9' })[shape] or shape }
  else
    rows[#rows + 1] = { 'shape', ('%.2f:1'):format(w / h) }
  end
  return { title = 'screen or picture', short = rows[1][2], rows = rows }
end

local spans = {
  ns = 1e-9, us = 1e-6, ['µs'] = 1e-6, ms = 1e-3, msec = 1e-3, millisecond = 1e-3, s = 1, sec = 1, second = 1, m = 60, min = 60, minute = 60, h = 3600, hr = 3600, hour = 3600,
  d = 86400, day = 86400, w = 604800, week = 604800, fortnight = 1209600,
}

-- 1h30m, 500ms and 2 weeks
local function span(text)
  local seconds, count, left = 0, 0, text:gsub('%s*,?%s+and%s+', ' ')
  while left ~= '' do
    local n, unit, rest = left:match('^(%d+%.?%d*)%s?([%aµ]+)[%s,]*(.*)$')
    if not n then
      return
    end
    local one = spans[unit] or spans[unit:gsub('s$', '')]
    if not one or #unit == 1 and count == 0 and rest == '' and unit == 'm' then
      return
    end
    seconds, count, left = seconds + tonumber(n) * one, count + 1, rest
  end
  if count == 0 then
    return
  end
  local rows = {}
  if seconds >= 1 and seconds == floor(seconds) then
    local words = time.exact(seconds)
    rows[#rows + 1] = words ~= text and { 'means', words } or nil
    rows[#rows + 1] = seconds >= 60 and { 'seconds', util.commas(seconds) } or nil
  elseif seconds < 1 then
    rows[#rows + 1] = { 'seconds', ('%.10g'):format(seconds) }
  end
  if seconds < 1e10 and seconds * 1000 == floor(seconds * 1000) then
    rows[#rows + 1] = { 'milliseconds', util.commas(seconds * 1000) }
  end
  if seconds < 1 and seconds >= 1e-3 then
    rows[#rows + 1] = { 'in a second', ('it fits %.4g times'):format(1 / seconds) }
  end
  return #rows > 0 and { title = 'duration', short = rows[1][2], rows = rows } or nil
end

local numerals = { { 'M', 1000 }, { 'CM', 900 }, { 'D', 500 }, { 'CD', 400 }, { 'C', 100 }, { 'XC', 90 }, { 'L', 50 }, { 'XL', 40 }, { 'X', 10 }, { 'IX', 9 }, { 'V', 5 }, { 'IV', 4 }, { 'I', 1 } }

local function roman(text)
  if not text:find('^[MDCLXVI]+$') or #text < 2 then
    return
  end
  local n, left, again = 0, text, ''
  for _, row in ipairs(numerals) do
    while vim.startswith(left, row[1]) do
      n, left = n + row[2], left:sub(#row[1] + 1)
    end
  end
  local rest = n
  for _, row in ipairs(numerals) do
    while rest >= row[2] do
      rest, again = rest - row[2], again .. row[1]
    end
  end
  if left == '' and again == text and n < 4000 then
    return { title = 'roman number', short = tostring(n), rows = { { 'is', util.commas(n) } } }
  end
end

-- + - * / and brackets, for numbers that are small enough to be exact
local function calculate(text)
  local at = 1
  local sum
  local function next_is(signs_here)
    local sign, e = text:match('^%s*([' .. signs_here .. '])()', at)
    if sign then
      at = e
    end
    return sign
  end
  local function value()
    if next_is('%(') then
      local n = sum()
      return next_is('%)') and n or nil
    elseif next_is('%-') then
      local n = value()
      return n and -n
    end
    local digits, e = text:match('^%s*(0[xX]%x+)()', at)
    if not digits then
      digits, e = text:match('^%s*(%d+%.?%d*)()', at)
    end
    at = e or at
    return digits and tonumber(digits)
  end
  local function power()
    local n = value()
    local e = text:match('^%s*%^()', at) or text:match('^%s*%*%*()', at)
    if not n or not e then
      return n
    end
    at = e
    local other = power()
    return other and n ^ other
  end
  local function product()
    local n = power()
    while n do
      local sign = next_is('*/%%')
      if not sign then
        break
      end
      local other = power()
      n = other and (sign == '*' and n * other or other ~= 0 and (sign == '/' and n / other or n % other)) or nil
    end
    return n
  end
  function sum()
    local n = product()
    while n do
      local sign = next_is('+%-')
      if not sign then
        break
      end
      local other = product()
      n = other and (sign == '+' and n + other or n - other) or nil
    end
    return n
  end
  local n = sum()
  return n and text:find('^%s*$', at) and n or nil
end

-- the shortest digits that are this float, like javascript and python write it
local function float(n)
  for digits = 15, 17 do
    local short = ('%.' .. digits .. 'g'):format(n)
    if tonumber(short) == n then
      return short
    end
  end
end

---@param text string
---@return whatis.Answer?
local function result(text)
  local plain = text:find('^%d+%s*%*%*%s*%d+$')
  if #text >= 60 or not text:find('%d%s*[-+*/%%^]%s*[%d(-]') and not plain or not text:find('^[%d%s.()+*/%%^xXa-fA-F-]+$') or text:find('^%d+[-/]%d+[-/][%d-]+$')
    or text:find('^[%d%s_*]+$') and not plain or text:find('%a%a') then
    return
  end
  local n = calculate(text)
  if not n or n ~= n or math.abs(n) >= 1e300 then
    return
  end
  local base, power = text:match('^(%d+)%s*[*^]%*?%s*(%d+)$')
  local exact = math.abs(n) < 2 ^ 53 or base == '2' or base == '10' and tonumber(power) <= 22
  local words = not exact and ('about %.6g'):format(n) or n == floor(n) and (n < 0 and '-' or '') .. util.commas(math.abs(n)) or ('%.15g'):format(n)
  local rows = { { 'equals', words } }
  if n ~= floor(n) and float(n) ~= ('%.15g'):format(n) then
    rows[2] = { 'in code', float(n) .. ', because floats only come close to most numbers' }
  elseif base == '2' and tonumber(power) >= 4 then
    rows[2] = { 'so many', ('values fit into %s bits'):format(power) }
  end
  return { title = 'number', short = words, rows = rows }
end

local zones = {
  utc = { 0, 'the time that all others are counted from' }, gmt = { 0, 'the time in the uk in winter' }, pst = { -8, 'the us and canada, pacific coast in winter' }, pdt = { -7, 'the us and canada, pacific coast in summer' },
  mst = { -7, 'the us and canada, mountains in winter' }, mdt = { -6, 'the us and canada, mountains in summer' }, cst = { -6, 'the us and canada, middle in winter. china also calls its time cst, and that is +08:00' },
  cdt = { -5, 'the us and canada, middle in summer' }, est = { -5, 'the us and canada, east coast in winter' }, edt = { -4, 'the us and canada, east coast in summer' }, akst = { -9, 'alaska in winter' }, akdt = { -8, 'alaska in summer' },
  hst = { -10, 'hawaii' }, brt = { -3, 'most of brazil' }, wet = { 0, 'portugal in winter' }, west = { 1, 'portugal in summer' }, bst = { 1, 'the uk in summer. bangladesh also calls its time bst, and that is +06:00' }, cet = { 1, 'most of europe in winter' },
  cest = { 2, 'most of europe in summer' }, eet = { 2, 'eastern europe in winter' }, eest = { 3, 'eastern europe in summer' }, msk = { 3, 'moscow' }, eat = { 3, 'east africa' }, wat = { 1, 'west africa' }, cat = { 2, 'southern africa' },
  sast = { 2, 'south africa' }, pkt = { 5, 'pakistan' }, ist = { 5.5, 'india. israel and ireland also call their time ist' }, npt = { 5.75, 'nepal' }, ict = { 7, 'thailand, vietnam, laos and cambodia' }, wib = { 7, 'western indonesia' },
  sgt = { 8, 'singapore' }, hkt = { 8, 'hong kong' }, awst = { 8, 'western australia' }, jst = { 9, 'japan' }, kst = { 9, 'korea' }, acst = { 9.5, 'the middle of australia' }, aest = { 10, 'eastern australia in winter' },
  aedt = { 11, 'eastern australia in summer' }, nzst = { 12, 'new zealand in winter' }, nzdt = { 13, 'new zealand in summer' },
}

-- utc+5:30, and etc/gmt+5 where the sign is the other way around
---@param text string
---@return number?
---@return string
local function offset_from(text)
  local name, sign, hours, minutes = text:match('^(.-)%s*([+-])(%d%d?):?(%d?%d?)$')
  local around = name == 'etc/gmt'
  if name ~= 'utc' and name ~= 'gmt' and not around or tonumber(hours) > 14 or #minutes == 1 or tonumber(minutes ~= '' and minutes or 0) > 59 then
    return nil, ''
  end
  local n = tonumber(hours) + (tonumber(minutes) or 0) / 60
  return (sign == '-') ~= around and -n or n, around and 'the sign is the other way around in names with etc/' or 'all year, without summer time'
end

local function zone(text, ctx)
  local row = text:find('^%u+$') and zones[text:lower()] or { offset_from(text:lower()) } ---@type { [1]: number, [2]: string }
  if not row[1] then
    -- EST5EDT and <-03>3, but not UTF-8
    local name = text:match('^(%u+)[+-]?%d')
    return (name and zones[name:lower()] or text:find('^<[%w+-]+>')) and require('whatis.calendar').about_zone(text, ctx.now) or nil
  end
  local shift = row[1] * 3600
  local offset = ('%s%02d:%02d'):format(shift < 0 and '-' or '+', floor(math.abs(row[1])), (math.abs(row[1]) % 1) * 60)
  local rows = { { zones[text:lower()] and 'for' or row[2]:find('^the') and 'careful' or 'is', row[2] }, { 'offset', offset .. ' from utc' }, { 'now', time.format(ctx.now + shift, { utc = true }):gsub(' UTC$', '') .. ' there' } }
  if text:find('^%u%u%u[+-]%d') and shift ~= 0 then
    rows[#rows + 1] = { 'careful', ('in TZ=%s the sign is the other way around'):format(text) }
  end
  return { title = 'time zone', short = offset .. ', ' .. row[2], rows = rows }
end

-- the last digit of an isbn makes the sum come out even
local function book(text)
  local digits = text:gsub('^[iI][sS][bB][nN][%s:]*', ''):gsub('[- ]', '')
  if not digits:find('^97[89]%d%d%d%d%d%d%d%d%d%d$') or not text:find('[- ]') then
    return
  end
  local sum = 0
  for i = 1, 13 do
    sum = sum + tonumber(digits:sub(i, i)) * (i % 2 == 0 and 3 or 1)
  end
  local fits = sum % 10 == 0
  return { title = 'isbn', short = 'the number of a book', rows = { { 'is', 'the number of a book' }, { 'last digit', fits and 'is right' or 'is wrong, so there is a typo in it' } } }
end

-- 1.2.3-beta.1+build5
local function release(text)
  local main, rest = text:match('^v?(%d+%.%d+%.%d+)([-+][%w.+-]+)$')
  if not main then
    return
  end
  local test, note = rest:match('^%-([^+]+)') or '', rest:match('%+(.+)$') or ''
  local rows = {}
  rows[#rows + 1] = test ~= '' and { test, 'it comes before ' .. main .. ' is done, so it counts as older' } or nil
  rows[#rows + 1] = note ~= '' and { note, 'only a note about the build. it makes no difference to which one is newer' } or nil
  return { title = 'version', short = rows[1][2], rows = rows }
end

local how_often = { g = 'every one in the line, not only the first', i = "upper or lower case doesn't matter", I = "upper or lower case doesn't matter", p = 'prints the line', e = 'runs the result (perl: the right side is code)' }

-- s/foo/bar/g
local function replace(text)
  local sign, rest = text:match('^s([/|#,@!:])(.+)$')
  local from, to, flags
  if sign then
    from, to, flags = rest:match('^(.-[^\\])%' .. sign .. '(.-)%' .. sign .. '(%w*)$')
    if not from then
      from, flags = rest:match('^(.-[^\\])%' .. sign .. '%' .. sign .. '(%w*)$')
      to = from and ''
    end
  end
  if not from then
    return
  end
  local rows = { { 'looks for', from }, { 'writes', to == '' and 'nothing, so it gets deleted' or to } }
  for flag in flags:gmatch('.') do
    rows[#rows + 1] = { flag, how_often[flag] or tonumber(flag) and ('only number %s in each line'):format(flag) or 'something that i don\'t know' }
  end
  return { title = 'replaces text (sed, perl, vim)', short = ('%s with %s'):format(from, to == '' and 'nothing' or to), rows = rows, rank = 3 }
end

local function letters(text)
  local n, unit = text:match('^(%d+) ?([kKmMgGtT])$')
  local power = n and ('kmgt'):find(unit:lower(), 1, true)
  if not power then
    return
  end
  local rows = { { 'as a size', ('%s bytes, or %s where it counts in 1000s'):format(util.commas(tonumber(n) * 1024 ^ power), util.commas(tonumber(n) * 1000 ^ power)) } }
  local pixels = unit:lower() == 'k' and ({ ['2'] = '2048x1080', ['4'] = '3840x2160', ['5'] = '5120x2880', ['6'] = '6016x3384', ['8'] = '7680x4320' })[n]
  rows[2] = pixels and { 'as a screen', pixels } or nil
  return { title = 'size', short = rows[1][2], rows = rows }
end

---@param text string
---@param ctx whatis.Context
---@return whatis.Answer?
local function explain(text, ctx)
  local lower = text:lower()
  if known[lower] then
    local answer = means(lower:find('^[%d ]+$') and 'well-known number' or 'well-known text', known[lower])
    answer.rank = lower:find('^%d+$') and 3 or nil
    return answer
  elseif signs[text] then
    return means('sign', signs[text])
  end
  for _, row in ipairs(#text < 16 and starts or {}) do
    if lower:find(row[1]) then
      return { title = 'file type', short = row[2], rows = { { 'starts', row[2] } } }
    end
  end
  local letter = short_escapes[text:match('^\\(.)$')]
  if letter then
    return { title = 'character', short = letter[2], rows = { { 'means', letter[2] }, { 'code', ('U+%04X, %d'):format(letter[1], letter[1]) } } }
  elseif text == '\\r\\n' then
    return means('characters', 'a new line, the way windows and http write it')
  end
  local prefix = tonumber(text:match('^/(%d%d?)$'))
  if prefix and prefix <= 32 then
    local size, mask = 2 ^ (32 - prefix), 2 ^ 32 - 2 ^ (32 - prefix)
    local parts = {}
    for i = 4, 1, -1 do
      parts[i], mask = ('%d'):format(mask % 256), floor(mask / 256)
    end
    return { title = 'ip range', short = util.commas(size) .. ' addresses', rows = { { 'addresses', util.commas(size) }, { 'netmask', table.concat(parts, '.') } } }
  end
  local equals = result(text)
  if equals then
    return equals
  end
  local program = text:match('^#!%s*(%S.*)$')
  if program then
    local name = program:match('^/usr/bin/env %-S%s+(.+)$') or program:match('^/usr/bin/env%s+(.+)$')
    return means('first line of a script', name and ('it gets run by %s, wherever that is installed'):format(name) or 'it gets run by ' .. program)
  end
  return screen(text) or letters(text) or roman(text) or zone(text, ctx) or span(lower) or book(text) or release(text) or replace(text)
end

---@type whatis.Kind[]
return {
  {
    name = 'typed',
    rank = 1,
    find = function(line, init, ctx)
      if ctx.asked and init == 1 then
        return 1, #line
      end
    end,
    explain = explain,
  },
}
