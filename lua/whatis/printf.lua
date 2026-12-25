-- what %05.2f, {:>10,.2f}, {:#?}, {0:N2} and #,##0.00 write
local util = require('whatis.util')

local M = {}

local whole, point, hex, exact = 'a whole number', 'a number', ' in hex', 'a number in hex, with all of its bits'
-- what the letter at the end stands for
local general = {
  d = whole, i = whole, u = whole .. ' that is never negative', x = whole .. hex, X = whole .. hex .. ', in capitals', o = whole .. ' in base 8', b = whole .. ' in base 2',
  f = point, F = point, e = point, E = point, g = point, G = point, a = exact, A = exact, c = 'one letter', s = 'a text', p = 'an address in memory',
}
local any = 'anything, as text'
-- where that's different. a letter that isn't in `has` means nothing there
local families = {
  c = { has = 'diuoxXfFeEgGaAcspnCSm', n = 'nothing. it saves how many letters there were so far', C = 'one wide letter', S = 'a wide text', m = 'the last error, as text' },
  swift = { has = 'diuoxXfFeEgGaAcsp@CS', ['@'] = 'an object, as text', S = 'a text in utf-16', C = 'one letter in utf-16' },
  go = {
    has = 'vTtbcdoOqxXUeEfFgGspw', v = 'anything, the way go writes it', T = 'the type of a value', t = 'true or false', O = whole .. ' in base 8, with 0o in front', q = 'a text in quotes',
    U = 'a letter as U+0041', w = 'an error. errors.Is and errors.As still find it', x = whole .. ' or a text' .. hex, X = whole .. ' or a text' .. hex .. ', in capitals',
  },
  python = { has = 'diouxXeEfFgGcrsa', s = any, r = 'anything, the way repr() shows it', a = 'anything, the way ascii() shows it' },
  lua = { has = 'diucxXoeEfgGaAqsp', q = 'a text in quotes that lua can read again', s = any },
  java = {
    has = 'bBhHsScCdoxXeEfgGaAn', s = any, S = any .. ', in capitals', b = 'true or false', B = 'TRUE or FALSE', h = 'a hash in hex', H = 'a hash in hex, in capitals', C = 'one letter, in capitals',
    n = 'the end of the line',
  },
  javascript = { has = 'sdifjoOc', s = any, j = 'anything, as json', o = 'an object with everything in it', O = 'an object', c = 'nothing. it takes css for the text after it' },
  php = { has = 'bcdeEfFgGhHosuxX', s = any, h = point, H = point },
  ruby = { has = 'diufeEgGaAbBcopsxX', s = any, p = 'anything, the way inspect shows it', B = whole .. ' in base 2' },
  perl = { has = 'diufFeEgGaAbBcosxXp', s = any, B = whole .. ' in base 2' },
  shell = { has = 'diouxXfFeEgGaAcbqs', b = 'a text where \\n and the like count', q = 'a text with quotes, so the shell can read it again' },
  any = { has = 'diuoxXfFeEgGaAcspbqn', q = 'a text in quotes', n = 'nothing in c, the end of the line in java' },
}
-- these mean something else in some languages, so there's no example
local special = 'aAbBcChHjmnoOpqrStTUvw@' -- only if a language says what they are

local sizes = {
  hh = 'char, one byte', h = 'short', l = 'long', ll = 'long long, 64 bits', q = 'long long, 64 bits', j = 'intmax_t, the largest there is', z = 'size_t', t = 'ptrdiff_t', L = 'long double',
  I64 = '64 bits, on windows', I32 = '32 bits, on windows',
}

-- what python's argparse and logging fill in. the last ones only next to others of logging
local fields = {
  default = 'what it is without the flag', prog = 'the name of the program',
  asctime = 'the time', funcName = 'the function', levelname = 'the level, like INFO', levelno = 'the level as a number, like 20', lineno = 'the line in the code', msecs = 'the milliseconds of the time',
  pathname = 'the path of the file', processName = 'the name of the process', relativeCreated = 'milliseconds since logging started', threadName = 'the name of the thread', taskName = 'the name of the asyncio task',
}
local with_others = {
  name = 'the name of the logger', message = 'the message', module = 'the module', process = 'the number of the process', thread = 'the number of the thread', created = 'the time, in seconds since 1970',
  filename = 'the name of the file',
}

---@class whatis.Spec
---@field letter string the letter at the end, like the f of %.2f
---@field noun? string
---@field fill? string what goes around it
---@field align? '<'|'>'|'^'|'='
---@field left? boolean texts go to the left without an align
---@field sign? string
---@field prefix? string like 0x
---@field width? integer|string
---@field digits? integer|string
---@field usual? integer|false how many digits there are if it doesn't say so
---@field between? string what's between the thousands
---@field exponent? integer how many digits the exponent has
---@field rows? table more to say
---@field gives? string
---@field value? string
---@field cut? string what a text gets with as many digits
---@field quiet? boolean no example
---@field zeros? boolean %g keeps the zeros at the end

local function base2(n)
  local out = ''
  while n > 0 do
    out, n = n % 2 .. out, math.floor(n / 2)
  end
  return out
end

-- 1.2e+03 with as many digits after the e as a language writes
local function with_exponent(text, least)
  return (text:gsub('([eE])%+0*(%d+)$', function(e, number)
    return e .. (least == 0 and '' or '+') .. ('0'):rep((least or 2) - #number) .. number
  end))
end

-- an example for a spec, and the value it was made of
---@param spec whatis.Spec
---@return string? text
---@return string? value
local function example(spec)
  local letter, width = spec.letter, type(spec.width) == 'number' and spec.width --[[@as integer]] or 0
  local digits = type(spec.digits) == 'number' and spec.digits --[[@as integer]] or nil
  if spec.gives then
    return spec.gives, spec.value
  elseif spec.quiet or type(spec.digits) == 'string' or type(spec.width) == 'string' or width > 40 or (digits or 0) > 15 or spec.usual == false and not digits and letter:find('[fF%%]') then
    return
  end
  local least = math.max(width, digits or 0)
  local small = least > 0 and least < 3 -- 07 says more than 42 there
  local value, text
  if letter:find('^[diu]$') then
    value = spec.between and '1234567' or small and '7' or '42'
    text = ('0'):rep((digits or 0) - #value) .. value
  elseif letter:find('^[xX]$') then
    value, text = small and '10' or '255', ('%' .. letter):format(small and 10 or 255)
    text = ('0'):rep((digits or 0) - #text) .. text
  elseif letter == 'o' then
    value, text = '8', ('0'):rep((digits or 0) - 2) .. '10'
  elseif letter:find('^[bB]$') then
    value, text = '5', ('0'):rep((digits or 0) - 3) .. base2(5)
  elseif letter:find('^[fF]$') then
    digits = digits or spec.usual or 6
    value = spec.between and '1234567.891' or digits > 5 and '3.14159265' or '3.14159'
    text = ('%.' .. digits .. 'f'):format(value)
  elseif letter == '%' then
    value, text = '0.1234', ('%.' .. (digits or spec.usual or 6) .. 'f%%'):format(12.34)
  elseif letter:find('^[eE]$') then
    if not digits and spec.usual == false then
      return
    end
    value = '1234.5678'
    text = with_exponent(('%.' .. (digits or spec.usual or 6) .. letter):format(value), spec.exponent)
  elseif letter:find('^[gG]$') then
    if spec.usual == false and not digits then
      return
    end
    value = '1234.5678'
    text = ('%' .. (spec.zeros and '#.' or '.') .. (digits or 6) .. letter):format(value):gsub('%.$', ''):gsub('%.([eE])', '%1')
    text = with_exponent(text, spec.exponent)
  elseif letter == 's' then
    value = digits and ('abcdefghijklmnopqrstuvwxyz'):sub(1, digits + 3) or 'abc'
    text = digits and value:sub(1, digits) or value
  else
    return
  end
  if spec.between then
    local number, rest = text:match('^(%d+)(.*)$')
    text = util.commas(number):gsub(',', spec.between) .. rest
  end
  local sign = spec.sign and letter ~= 's' and spec.sign or ''
  local front, fill = sign .. (spec.prefix or ''), spec.fill or ' '
  local room = math.max(0, width - #front - #text)
  local align = spec.align or fill == '0' and '=' or spec.left and letter == 's' and '<' or '>'
  if align == '=' then
    if fill == '0' and spec.between and room > 0 then
      return -- they get separators too
    end
    return front .. fill:rep(room) .. text, value
  end
  local left = align == '>' and room or align == '^' and math.floor(room / 2) or 0
  return fill:rep(left) .. front .. text .. fill:rep(room - left), value
end

local function count(n, one)
  return ('%d %s%s'):format(n, one, n == 1 and '' or 's')
end

-- everything about it, as rows
---@param spec whatis.Spec
---@return table rows
---@return string? gives
function M.rows(spec)
  local letter, digits = spec.letter, spec.digits
  local words = { spec.noun or general[letter] }
  local told = type(digits) == 'string' and 'as many digits as ' .. digits .. ' says'
  if letter:find('^[fFeE%%]$') then
    local n = digits or spec.usual ~= false and (spec.usual or 6) or nil
    words[1] = words[1] .. (told and ' with ' .. told .. ' after the point' or n == 0 and ' without digits after the point' or n and (' with %s after the point'):format(count(n, 'digit')) or '')
    words[1] = words[1] .. (letter:find('^[eE]$') and (n and ' and an exponent' or ' with an exponent') or '')
  elseif letter:find('^[gG]$') then
    words[1] = words[1] .. (told and ' with ' .. told or digits and ' with ' .. count(math.max(digits --[[@as integer]], 1), 'digit') or '') .. (spec.zeros and '' or ', as short as it gets')
  elseif digits and letter:find('^[sqv@Tr]$') then
    words[1] = ('the first %s of %s'):format(told and 'letters' or count(digits --[[@as integer]], 'letter'), (words[1]:gsub(', as text$', ' as text')))
    words[2] = told and digits .. ' says how many' or nil
  elseif digits then
    words[2] = told and 'with ' .. told or 'at least ' .. count(digits --[[@as integer]], 'digit')
  end
  if spec.cut then
    words[1] = words[1] .. ', or ' .. spec.cut
  end
  if spec.between then
    words[#words + 1] = ('with %s %s'):format(spec.between == ',' and 'commas' or spec.between, letter:find('^[xXob]$') and 'after every four digits' or 'between the thousands')
  end
  if spec.sign == '+' then
    words[#words + 1] = 'always with + or -'
  elseif spec.sign == ' ' then
    words[#words + 1] = "with a space in front if it isn't negative"
  end
  if spec.prefix then
    words[#words + 1] = ('with %s in front'):format(spec.prefix)
  end
  if spec.width then
    words[#words + 1] = type(spec.width) == 'string' and ('as wide as %s says'):format(spec.width) or ('at least %.0f wide'):format(spec.width)
    local fill = spec.fill == '0' and 'zeros' or (spec.fill or ' ') == ' ' and 'spaces' or spec.fill
    local align = spec.align or spec.left and fill ~= 'zeros' and letter:find('^[sv?]$') and '<' or '>'
    words[#words + 1] = align == '^' and 'in the middle, ' .. fill .. ' around it' or fill .. (align == '<' and ' after it' or ' in front')
  end
  local rows = { { 'means', table.concat(words, ', ') } }
  local text, value = example(spec)
  local gives = text and (text:find('^ ') or text:find(' $')) and '"' .. text .. '"' or text
  if gives and text ~= value then
    rows[2] = { 'gives', value and ('%s for %s'):format(gives, value) or gives }
  end
  vim.list_extend(rows, spec.rows or {})
  return rows, text ~= value and gives or nil
end

-- goes through a text from a place on. it gives the first () of a pattern if that's what comes next
local function reader(line, at)
  local self = {}
  function self.take(pattern)
    local s, e, found = line:find('^' .. pattern, at)
    at = s and e + 1 or at
    return s and found
  end
  function self.at()
    return at
  end
  return self
end

local in_front = 'the value in front of it'

-- java doesn't take everything that others do
local function java_takes(letter, flags, width, digits)
  local dash, zero = flags:find('-', 1, true), flags:find('0')
  if (dash or zero) and (not width or dash and zero) or digits and (digits == '' or letter:find('[dxXocCn]')) or flags:find('%+') and flags:find(' ') or flags:find('(.).*%1') then
    return false
  elseif letter:find('[sSbBhHcCn]') then
    return not flags:find('[^%-]')
  end
  return not (letter:find('[xXo]') and flags:find('[+ (]') or letter:find('[dgG]') and flags:find('#') or letter:find('[eE]') and flags:find('%('))
end

-- the % at i, for one language
---@return whatis.Spec?
---@return integer? e
function M.percent(line, i, family)
  local rules, rows = families[family] or families.any, {}
  local from = reader(line, i + 1)
  local take = from.take
  if take('(%%)') then
    return { letter = '-', noun = 'one %', rows = rows }, i + 1
  end
  local field ---@type string?
  local number = take('(%d+)%$') or family == 'go' and take('%[(%d+)%]')
  local name = (family == 'python' or family == 'ruby' or family == 'any') and (take('%(([%w_.]+)%)') or take('<([%w_]+)>'))
  if number then
    rows[1] = { 'value', 'number ' .. number }
  elseif name then
    local logging = line:find('(asctime)', 1, true) or line:find('(levelname)', 1, true) or line:find('[lL]ogging') or line:find('Formatter')
    field = family ~= 'ruby' and (fields[name] or logging and with_others[name]) or nil
    rows[1] = not field and { 'value', 'the one called ' .. name } or nil
  end
  local flags, fill, flag = '', nil, nil
  repeat
    flag = take("([-+ #0'])") or family == 'java' and take('([,(])')
    if flag == "'" and family == 'php' then
      fill = take('(.)')
    end
    flags = flags .. (flag or '')
  until not flag
  local width = take('(%d+)') or take('(%*)')
  local digits = take('%.(%*)') or take('%.(%d*)')
  local size = (family == 'c' or family == 'swift' or family == 'any' or family == 'perl') and (take('(hh)') or take('(ll)') or take('(I64)') or take('(I32)') or take('([hlqjztL])'))
  local letter, e = take('([%a@])'), from.at() - 1
  if not letter or not rules.has:find(letter, 1, true) or flags:find(',') and not letter:find('[dfgG]') or family ~= 'php' and flags:find("'") and not (letter:find('[diufFgG]') and (family == 'c' or family == 'swift' or family == 'any' or family == 'shell')) then
    return
  elseif flags:find(' ') and (not letter:find('[diufeg]') or line:find('^%a', e + 1) or line:find('^[%d%w]', i - 1)) then -- 100% sure
    return
  elseif line:find('^%%%d%u', i) and letter:find('[A-F]') or line:find('^%w*%%', e + 1) and line:find('^%%%u[%w_]+%%', i) then -- %2F in an url and %PATH%
    return
  end
  if family == 'java' and not java_takes(letter, flags, width, digits) or family == 'php' and (flags:find('#') or digits and letter:find('[bcdouxX]')) then
    return
  end
  local left, sharp, own = flags:find('-', 1, true), flags:find('#', 1, true), rules[letter]
  ---@type whatis.Spec
  local spec = {
    letter = letter, noun = field or own, rows = rows, align = left and '<' or nil, fill = fill or not left and flags:find('0') and not letter:find('[scq]') and '0' or nil,
    sign = flags:find('+', 1, true) and '+' or flags:find(' ') and ' ' or nil, between = (flags:find(',') or family ~= 'php' and flags:find("'")) and ',' or nil,
    width = width == '*' and in_front or tonumber(width), digits = digits == '*' and in_front or digits == '' and 0 or tonumber(digits),
    prefix = sharp and (letter:find('[xX]') and '0' .. letter or letter == 'o' and (family == 'python' and '0o' or '0') or letter:find('[bB]') and '0' .. letter) or nil,
  }
  spec.quiet = field ~= nil or own and own ~= any and special:find(letter, 1, true) ~= nil and not own:find('in base')
  if sharp and letter:find('[fFeEgG]') then
    spec.quiet = letter:find('[gG]') or spec.digits == 0
    rows[#rows + 1] = { '#', letter:find('[gG]') and 'zeros at the end stay' or 'the point stays, even without digits after it' }
  elseif letter:find('[diuxXobB]') and spec.digits then
    spec.quiet = spec.quiet or sharp and letter == 'o'
    spec.fill = (family == 'python' or fill) and spec.fill or nil -- the 0 doesn't count then
  end
  if letter:find('s') then
    spec.sign = nil
    spec.quiet = spec.quiet or flags:find('0') ~= nil and not left -- some write zeros then, others spaces
  elseif spec.sign and family ~= 'python' and family ~= 'ruby' and family ~= 'go' and letter:find('[uxXobB]') then
    spec.sign = nil -- counts only for d there
  end
  if family == 'java' and letter:find('[gG]') then
    spec.digits, spec.zeros = spec.digits or 6, true
  end
  if family == 'go' then
    if letter == 'v' then
      spec.gives, spec.sign = '{1 2}', nil
      if sharp then
        spec.noun, spec.gives = 'anything, as go code', 'main.Point{X:1, Y:2}'
      elseif flags:find('+', 1, true) then
        spec.noun, spec.gives = 'anything, with the names of the fields', '{X:1 Y:2}'
      end
    elseif letter == 'q' then
      spec.gives, spec.value = '"abc"', 'abc'
    elseif letter:find('[gG]') then
      spec.usual = false
    elseif sharp and spec.fill == '0' and spec.width and letter:find('[xXob]') then
      spec.quiet = true -- 0x doesn't count for the width there
    end
    spec.gives = not spec.width and not spec.digits and spec.gives or nil
  elseif letter == 'r' and family == 'python' and not spec.width and not spec.digits then
    spec.gives, spec.value = "'abc'", 'abc'
  elseif letter == 'f' and family == 'javascript' then
    spec.usual = false
  elseif letter == 'n' and family == 'c' then
    rows[#rows + 1] = { 'careful', 'whoever can choose the format can write into memory with this' }
  elseif family == 'php' then
    spec.exponent, spec.sign = 1, flags:find('+', 1, true) and letter:find('[deEfFgGhH]') and '+' or nil -- a space only fills
    spec.digits = digits ~= '' and spec.digits or nil
    spec.quiet = spec.quiet or letter:find('[gGhH]') ~= nil and digits ~= nil or left and flags:find('0') ~= nil or fill and flags:find('[0 ]') ~= nil
  end
  if fill then
    spec.align = left and '<' or '>'
  end
  if flags:find('%(') then
    rows[#rows + 1] = { '(', 'negative numbers get ( ) around them' }
  end
  if size then
    local known = size == 'l' and (letter:find('[fFeEgGaA]') and 'changes nothing here, only scanf needs it' or letter:find('[sc]') and 'with wide letters')
    rows[#rows + 1] = { size, known or sizes[size] }
  end
  return spec, e
end

-- the same % in scanf, which reads
---@return whatis.Spec?
---@return integer? e
function M.scan(line, i)
  local take = reader(line, i + 1)
  local rows = {}
  local skip, width = take.take('(%*)'), take.take('(%d+)')
  local size = take.take('(hh)') or take.take('(ll)') or take.take('([hlqjztLm])')
  local set = take.take('(%[%^?%]?[^%]]*%])')
  local letter = set or take.take('([diuoxXfFeEgGaAcspn%%])')
  if not letter then
    return
  end
  local what = general[letter]
  if set then
    local signs = set:match('^%[%^?(.*)%]$')
    what = not set:find('^%[%^') and ('letters as long as they are in %s'):format(signs) or ('everything up to %s%s'):format(signs:find('^\\?.$') and '' or 'one of ', signs)
  elseif letter == 's' then
    what = 'one word, up to a space or the end of the line'
  elseif letter == 'c' then
    what = width and width .. ' letters, spaces too' or 'one letter, spaces too'
  elseif letter == 'i' then
    what = 'a whole number. 0x10 counts as hex and 010 as base 8'
  elseif letter == 'n' then
    what = 'nothing. it saves how many letters were read so far'
  elseif letter == '%' then
    what = 'one %'
  elseif letter:find('[fFeEgGaA]') then
    what = 'a number, into a ' .. (size == 'l' and 'double' or size == 'L' and 'long double' or 'float')
    size = nil
  end
  if letter ~= 'n' and letter ~= '%' then
    what = 'reads ' .. what
  end
  if width and letter ~= 'c' then
    what = what .. (', at most %s'):format(count(tonumber(width) --[[@as integer]], 'letter'))
  end
  rows[1] = { 'means', what }
  if skip then
    rows[2] = { '*', 'throws it away' }
  elseif (letter == 's' or set) and not width and size ~= 'm' then
    rows[2] = { 'careful', 'without a width like %63s it can write past the end of the variable' }
  end
  if size then
    rows[#rows + 1] = { size, size == 'm' and 'takes the memory for it on its own' or sizes[size] }
  end
  return { letter = letter, rows = rows }, take.at() - 1
end

local display, debug = 'anything, the way people read it (Display)', 'anything, the way programmers read it (Debug)'

-- what's after the : in {x:>10.2f}
---@param family 'python'|'rust'|'cpp'
---@return whatis.Spec?
function M.colon(text, family)
  local rust, python = family == 'rust', family == 'python'
  local fill, align = text:match('^([^{}][\128-\191]*)([<>^=])')
  if not fill then
    fill, align = nil, text:match('^[<>^=]')
  end
  local from = reader(text, 1 + #(fill or '') + #(align or ''))
  local take = from.take
  local sign, _, sharp, zero = take('([-+ ])'), python and take('(z)'), take('(#)'), take('(0)')
  if zero and not fill and (python or not align) then
    fill = '0'
  elseif zero and rust then
    fill, align = '0', nil
  end
  local named = rust and '([%a_][%w_]*)%$' or '{([%w_.]*)}'
  local function number()
    local name = take(named)
    return name and (name == '' and in_front or name) or tonumber(take(rust and '(%d+)%f[^%d$]' or '(%d+)')) or rust and take('(%d+)%$') and 'another value' or nil
  end
  local width = number()
  local between = python and take('([,_])') or nil
  local digits
  if take('(%.)') then
    digits = rust and take('(%*)') and in_front or number()
    if not digits then
      return
    end
  end
  between = python and not between and digits and take('([,_])') or between
  local thousands = family == 'cpp' and take('(L)')
  local letter = rust and (take('([xX]?%?)') or take('([oxXpbeE])')) or python and take('([bcdeEfFgGnosxX%%])') or family == 'cpp' and take('([aAbBcdeEfFgGopsxX?])') or ''
  if from.at() <= #text or align == '=' and not python or text == '' or between == ',' and not letter:find('^[deEfFgG%%]?$') or between and letter:find('[ncs]') then
    return
  elseif letter:find('^[sc]?$') and family == 'cpp' and zero or letter:find('[sc]') and (sign or sharp or align == '=') or digits and letter:find('[dbBoxXcp]') and not (rust and letter:find('?')) then
    return
  end
  local rows = {}
  if align == '=' and fill ~= '0' then
    rows[1] = { '=', 'the ' .. ((fill or ' ') == ' ' and 'spaces' or fill) .. ' go between the sign and the number' }
  end
  ---@type whatis.Spec
  local spec = {
    letter = letter, noun = general[letter], rows = rows, fill = fill, align = align or python and letter == 's' and '<' or nil, left = true, width = width, digits = digits, between = between,
    sign = sign ~= '-' and sign or nil, prefix = sharp and (letter:find('^[xX]$') and (rust and '0x' or '0' .. letter) or letter == 'o' and (family == 'cpp' and '0' or '0o') or letter:find('^[bB]$') and '0' .. letter) or nil,
  }
  if rust and letter:find('?') then
    spec.noun = debug .. (sharp and ', over several lines' or '')
    if letter ~= '?' then
      spec.noun = spec.noun .. ', numbers in hex'
    end
    spec.letter, spec.usual = '?', false
    if digits then
      spec.letter, spec.noun = 'f', 'a number'
    end
  elseif rust and letter:find('[eE]') then
    spec.usual, spec.exponent = false, 0
  elseif letter == '?' then
    spec.noun, spec.usual = 'a text in quotes, with \\n for the end of a line', false
  elseif letter == '%' then
    spec.noun = 'a percentage'
  elseif letter == 'n' then
    spec.letter, spec.noun = 'd', 'a number, with the separators of the language of the computer'
  elseif letter == 'c' then
    spec.noun = 'the letter with this number'
  elseif letter == 's' then
    spec.noun = 'a text'
  elseif letter == '' then
    if digits then
      -- a text gets cut
      spec.letter, spec.noun = rust and 'f' or 'g', nil
      spec.cut = ('the first %s of a text'):format(type(digits) == 'string' and 'letters' or count(digits, 'letter'))
    elseif between or sign or sharp or spec.fill == '0' or align == '=' then
      spec.letter, spec.noun = 'd', 'a number'
    elseif width then
      spec.letter, spec.noun = 's', rust and display or any
      if not align then
        rows[#rows + 1] = { 'numbers', 'get them in front' }
      end
    else
      return
    end
  end
  spec.quiet = between and letter:find('[bBoxX]') ~= nil
  if sharp and spec.letter:find('^[fFeEgG%%]$') then
    spec.quiet = spec.letter:find('^[gG]$') ~= nil or digits == 0
    rows[#rows + 1] = { '#', spec.letter:find('^[gG]$') and 'zeros at the end stay' or 'the point stays, even without digits after it' }
  end
  if thousands then
    rows[#rows + 1] = { 'L', 'the way the language of the computer writes numbers' }
  end
  return spec
end

-- patterns made of # and 0, like #,##0.00
---@return whatis.Spec?
function M.pattern(text)
  local before, zeros, after, percent = text:match('^([#,]*)(0+)([.0#]*)(%%?)$')
  if not before then
    before, after, percent = text:match('^(#[#,]*)(%.[0#]+)(%%?)$')
    zeros = ''
  end
  local most, more = (after or ''):match('^%.(0*)(#*)$')
  if not before or after ~= '' and (not most or #after == 1) or #text < 2 then
    return
  end
  most, more = most or '', more or ''
  ---@type whatis.Spec
  local spec = { letter = percent == '%' and '%' or 'f', noun = percent == '%' and 'a percentage' or 'a number', digits = #most, between = before:find(',') and ',' or nil, rows = {} }
  if #zeros > 1 then
    spec.width, spec.fill = #zeros + (#most > 0 and #most + 1 or 0), '0'
    spec.rows[1] = { zeros, ('at least %d digits in front of the point'):format(#zeros) }
  end
  if #more > 0 then
    spec.usual, spec.digits, spec.gives = false, nil, nil
    spec.noun = ('%s with at most %s after the point'):format(spec.noun, count(#most + #more, 'digit'))
  end
  return spec
end

local net = { N = point, F = point, C = 'an amount of money', P = 'a percentage', D = whole, X = whole .. hex .. ', in capitals', x = whole .. hex, E = point, e = point, B = whole .. ' in base 2', b = whole .. ' in base 2', G = point, R = 'a number with all of its digits' }

-- the ones for dates and for guids have the same letters
local net_dates = {
  d = 'the short date, like 1/31/2026', D = 'the long date, like Saturday, January 31, 2026', f = 'the long date with the time', F = 'the long date with the time and seconds', g = 'the short date with the time',
  G = 'the short date with the time and seconds', M = 'the month and day, like January 31', m = 'the month and day, like January 31', O = 'like 2026-01-31T09:30:00.0000000Z', o = 'like 2026-01-31T09:30:00.0000000Z',
  R = 'like Sat, 31 Jan 2026 09:30:00 GMT', r = 'like Sat, 31 Jan 2026 09:30:00 GMT', s = 'like 2026-01-31T09:30:00', t = 'the time, like 9:30 AM', T = 'the time with seconds, like 9:30:00 AM',
  u = 'like 2026-01-31 09:30:00Z', U = 'the long date with the time, in utc', Y = 'the month and year, like January 2026', y = 'the month and year, like January 2026',
}
local net_guids = { N = 'the 32 digits without the dashes', D = 'with dashes, the usual way', B = 'with dashes, in { }', P = 'with dashes, in ( )', X = 'as numbers in hex, in { }' }

-- what's after the : in {0:N2}
---@param before? string what's in front of the :
---@return whatis.Spec?
function M.net(text, before)
  local what = (before or ''):lower()
  if what:find('guid') and net_guids[text:upper()] then
    return { letter = 'G', noun = 'a guid ' .. net_guids[text:upper()], zeros = true, quiet = true, rows = {} }
  elseif net_dates[text] and (what:find('%f[%a]now') or what:find('utcnow') or what:find('date') or what:find('time') or what:find('today')) and not what:find('elapsed') and not what:find('milli') and not what:find('seconds') then
    return { letter = 'G', noun = net_dates[text]:gsub('^like', 'a date and time like'), zeros = true, quiet = true, rows = {} }
  end
  local letter, digits = text:match('^([NFCPDXxEeBbGRnfcpdg])(%d?%d?)$')
  if not letter then
    return M.pattern(text)
  end
  local kind = net[letter] and letter or letter:upper()
  local n = tonumber(digits)
  local shown = ({ N = 'f', F = 'f', C = 'f', P = '%', D = 'd', B = 'b', b = 'b', G = 'g', R = 'R' })[kind] or kind
  ---@type whatis.Spec
  local spec = { letter = shown, noun = net[kind], quiet = kind == 'R', digits = n, between = kind:find('[NCP]') and ',' or nil, exponent = 3, rows = {} }
  if shown == 'f' or shown == '%' or shown == 'g' then
    spec.usual = false
  end
  if kind == 'C' then
    spec.gives, spec.value = n and n < 9 and '$' .. util.commas(('%.0f'):format(math.floor(1234567.891 * 10 ^ n + 0.5) / 10 ^ n - (n > 0 and 0.5 or 0))) .. (n > 0 and ('%.' .. n .. 'f'):format(0.891):sub(2) or '') or nil, '1234567.891'
    spec.rows[1] = { 'careful', 'the sign comes from the language of the computer' }
  end
  if net_dates[letter] and not n then
    spec.rows[#spec.rows + 1] = { 'dates', net_dates[letter] }
  end
  return spec
end

return M
