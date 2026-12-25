-- de-CH, zh-Hant-TW, es-419, pt_BR.UTF-8, LC_ALL=C and the country codes in json
local util = require('whatis.util')

local data
local function load()
  if data then
    return data
  end
  data = { formats = {} }
  local all = require('whatis.locales')
  for _, part in ipairs({ 'languages', 'scripts', 'regions' }) do
    data[part] = {}
    for code, name in all[part]:gmatch('(%w+) ([^\n]+)') do
      data[part][code] = name
    end
  end
  for number, date, clock, day, locales in all.formats:gmatch('([^\t\n]+)\t([^\t]+)\t(%w+)\t(%d)\t([^\n]+)') do
    local format = { number = number, date = date, clock = clock, day = tonumber(day) }
    for id in locales:gmatch('%S+') do
      data.formats[id] = format
    end
  end
  return data
end

local narrow, wide = '\226\128\175', '\194\160'
local week = { 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday' }

local function encoding(line, at)
  local dot = line:match('^%.[uU][tT][fF]%-?8%f[^%w]', at) or line:match('^%.[iI][sS][oO]%-?8859%-?%d*%f[^%w]', at) or line:match('^%.[eE][uU][cC]%-?%a%a%f[^%w]', at)
  return (dot or '') .. (line:match('^@%l+', at + #(dot or '')) or '')
end

local small_scripts = { hans = true, hant = true, latn = true, cyrl = true, arab = true }

-- the parts of the locale that starts at s, and where it ends
local function read(line, s)
  local language, sep = line:match('^(%a%a%a?)([-_])', s)
  if not language then
    return
  end
  local at = s + #language
  local script = line:match('^[-_](%a%a%a%a)%f[^%w]', at)
  -- java is a script too, but only as Java
  script = script and (script:find('^%u') or small_scripts[script]) and script:sub(1, 1):upper() .. script:sub(2):lower()
  script = load().scripts[script] and script or nil
  at = at + (script and 5 or 0)
  local region = line:match('^[-_](%a%a)%f[^%w]', at) or line:match('^[-_](%d%d%d)%f[^%w]', at)
  local small = region and region:find('%l') ~= nil
  region = region and load().regions[region:upper()] and region:upper() or nil
  if not load().languages[language:lower()] or not region and not script then
    return
  end
  at = at + (region and #region + 1 or 0)
  local id = table.concat(vim.list_extend({ language:lower() }, { script or region, script and region or nil }), '-')
  local format = load().formats[id] or script and region and load().formats[language:lower() .. '-' .. region]
  local extra = region and encoding(line, at) or ''
  return {
    language = language:lower(), script = script, region = region, format = format, extra = extra, e = at + #extra - 1,
    exact = not small and language == language:lower() and (sep == '-' or region ~= nil),
    known = format ~= nil or script ~= nil and not region,
  }
end

local wanted = { 'locale', 'lang', 'language' }
-- these are words too
local words = { ['so-so'] = true, ['to-to'] = true, ['no-no'] = true, ['as-in'] = true, ['or-in'] = true, ['is-is'] = true, ['it-it'] = true }

local function find(line, init, ctx)
  while true do
    local s = line:find('%f[%w]%a%a%a?[-_]%w', init)
    if not s then
      return
    end
    local found = read(line, s)
    if found then
      -- is-it-worth-it isn't italian
      local alone = not line:find('^[-_%w]', found.e + 1) and not line:find('^[-_]', s - 1)
      local word = words[line:sub(s, found.e)] and not util.mentions(ctx, wanted)
      if found.known and (found.exact or alone and not word) or ctx.asked and alone then
        return s, found.e
      end
    end
    init = line:find('[-_]', s) + 1
  end
end

local function explain(text, ctx)
  local found = read(text, 1)
  if not found then
    return
  end
  local all = load()
  local language, region = all.languages[found.language], all.regions[found.region]
  local script = found.script or found.language == 'zh' and ((found.region == 'TW' or found.region == 'HK' or found.region == 'MO') and 'Hant' or found.region and 'Hans') or nil
  local letters = script and all.scripts[script]
  local rows = { { 'language', language } }
  if script and letters then
    rows[#rows + 1] = { 'written in', letters .. (script:find('^Han[st]') and ' chinese' or '') .. (script == 'Zyyy' and '' or script:find('^Han[st]') and '' or ' letters') }
  end
  rows[#rows + 1] = region and { #found.region == 3 and 'region' or 'country', region } or nil
  local format = found.format
  if format then
    local number = format.number:gsub(narrow, ' '):gsub(wide, ' ')
    rows[#rows + 1] = { 'numbers', number }
    rows[#rows + 1] = { 'dates', format.date }
    rows[#rows + 1] = { 'clock', (format.clock:find('12') or format.clock:find('11')) and '12 hours' or '24 hours' }
    rows[#rows + 1] = { 'weeks start', 'on ' .. week[format.day] }
    if format.number:find(narrow, 1, true) or format.number:find(wide, 1, true) then
      rows[#rows + 1] = { 'careful', ("the spaces in its numbers are %s, so they aren't equal to normal ones"):format(format.number:find(narrow, 1, true) and 'narrow (U+202F)' or 'no-break spaces (U+00A0)') }
    end
    if format.date:find('2569') or format.date:find('۱۴۰۵') or format.date:find('١٤٠٥') then
      rows[#rows + 1] = { 'careful', 'the date above is december 24, 2026. dates get the year of the calendar used there' }
    end
  end
  local short = language .. (found.script and ', ' .. rows[2][2] or '') .. (region and ', ' .. region or '')
  local sure = found.exact or util.mentions(ctx, wanted) or text:find('-', 1, true)
  local rank = found.known and (sure and 1 or 2) or 3
  return { title = 'locale', short = short, rows = rows, rank = rank }
end

local bare = {
  name = 'locale',
  rank = 1,
  find = util.patterns('%f[%w_]LC_%u+=["\']?C%f[^%w._-]["\']?', '%f[%w_]LC_%u+=["\']?POSIX%f[^%w]["\']?', '%f[%w_]LANG=["\']?C%f[^%w._-]["\']?', '%f[%w_]C%.[uU][tT][fF]%-?8%f[^%w]'),
  explain = function(text)
    if text:find('^C%.') then
      return { title = 'locale', short = 'no language, but utf-8 letters', rows = { { 'means', 'no language: english messages, sorted by byte, but letters can be utf-8' } } }
    end
    local part = ({ LC_ALL = 'everything', LANG = 'everything without a setting of its own', LC_COLLATE = 'sorting', LC_CTYPE = 'letters', LC_NUMERIC = 'numbers', LC_TIME = 'dates', LC_MESSAGES = 'messages', LC_MONETARY = 'money' })[text:match('^[%u_]+')]
    if not part then
      return
    end
    local words = part == 'sorting' and 'sorts by byte, so B comes before a' or 'no language: english messages, B sorted before a, and 1234.5 without other signs'
    return { title = 'locale', short = words, rows = { { 'means', words }, { 'for', part } } }
  end,
}

-- a country where people meant its language. some of them are other languages
local meant = {}
for wrong, name, right in ([[jp japanese ja,cn chinese zh,kr korean ko,gr greek el,cz czech cs,dk danish da,se swedish sv,ua ukrainian uk,vn vietnamese vi,rs serbian sr,
  al albanian sq,am armenian hy,ge georgian ka,by belarusian be,kz kazakh kk,ir persian fa,il hebrew he,in hindi hi,bd bengali bn,np nepali ne,kh khmer km,lk sinhala si,
  us english en,gb english en,br brazilian portuguese pt-BR,tw taiwanese chinese zh-TW]]):gmatch('(%l%l) ([%l ]+) ([%a-]+)') do
  meant[wrong] = ('%s is %s'):format(name, right)
end

-- <script lang="ts"> isn't tsonga. the second kind is only likely behind lang and not behind language
local programs = { ts = 1, cs = 1, sh = 1, ps = 1, rs = 1, pl = 2, ml = 2, el = 2, as = 2, vi = 2 }

-- "country": "CH" and lang="pt"
local code = {
  name = 'locale',
  rank = 1,
  find = util.patterns('%f[%w]%a%a%f[^%w]'),
  explain = function(text, ctx, s)
    local all = load()
    local before, up, low = ctx.lower:sub(math.max(s - 24, 1), s - 1), text:upper(), text:lower()
    local country, language, other = all.regions[up], all.languages[low], meant[low]
    local quote = before:match('["\'%s=]$')
    local closed = quote and (quote == '=' and ctx.line:find('^[%s>&]', s + 2) or s + 1 == #ctx.line or quote ~= ' ' and quote ~= '=' and ctx.line:sub(s + 2, s + 2) == quote)
    if closed and country and before:find('country[%w_-]*["\']?%s*[:=]+%s*["\']?$') and (text == up or quote ~= ' ' and quote ~= '=') then
      return { title = 'country code', short = country, rows = { { 'country', country } } }
    elseif closed and text == low and (language or other) and (before:find('%f[%a]lang["\']?%s*[:=]+%s*["\']?$') or before:find('hreflang=["\']?$') or before:find('language["\']?%s*[:=]+%s*["\']?$') or before:find('locale["\']?%s*[:=]+%s*["\']?$')) then
      if programs[text] and not (ctx.lower:find('<html') or before:find('hreflang') or before:find('locale') or before:find('xml:lang') or programs[text] == 2 and before:find('language')) then
        return
      end
      return {
        title = 'language code', short = (language or 'no language') .. (other and ', ' .. other or ''),
        rows = { { 'language', language or 'none has this code' }, other and { 'careful', other } or nil },
      }
    elseif ctx.asked and ctx.line == text and (country or language) then
      local rows = {}
      rows[#rows + 1] = country and { 'as a country', country } or nil
      rows[#rows + 1] = (language or other) and { 'as a language', (language or 'none') .. (other and ', ' .. other or '') } or nil
      return { title = 'two letter code', short = (country or '') .. (country and language and ' or ' or '') .. (language or ''), rows = rows, rank = 3 }
    end
  end,
}

---@type whatis.Kind[]
return { { name = 'locale', find = find, explain = explain }, bare, code }
