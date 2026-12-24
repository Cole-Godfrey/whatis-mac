-- the formats that dates get written in, like %Y-%m-%d, yyyy-MM-dd, YYYY-MM-DD and 2006-01-02
local util = require('whatis.util')

local loaded = {}
local function dates()
  loaded.dates = loaded.dates or require('whatis.dates')
  return loaded.dates
end
local function formats()
  loaded.formats = loaded.formats or require('whatis.formats')
  return loaded.formats
end

local names = {
  java = 'java, kotlin, swift', joda = 'joda-time', angular = 'angular', moment = 'moment, day.js', dotnet = '.net', strftime = 'strftime', mysql = 'mysql', php = 'php',
  sql = 'postgres, oracle', go = 'go', chrono = 'chrono',
}

---@param family string
---@param sure? boolean whether the program really reads it like that
---@return whatis.Answer?
local function explain(text, family, ctx, sure)
  local utc = ctx.utc
  if family == 'strftime' and util.language(ctx) == 'rust' then
    family = 'chrono'
  end
  local bang = family == 'strftime' and text:find('^!') and util.language(ctx) == 'lua'
  if bang then
    text, utc = text:sub(2), true
  end
  local careful = #text <= 200 and dates().careful(text, family)
  if careful and family == 'dotnet' and (text:find('\\') or text:find("'[:.]'")) then
    careful = nil -- a TimeSpan, hh goes to 23 there
  end
  if #text > 200 or careful and not sure then
    return
  end
  local gives = dates().write(text, family, ctx.now, utc)
  local rows = { { 'gives', (gives:gsub('\n', '\\n'):gsub('\t', '\\t')) } }
  if careful then
    rows[2] = { 'careful', careful }
  end
  if bang then
    rows[#rows + 1] = { '!', 'in utc' }
  end
  vim.list_extend(rows, dates().rows(text, family, ctx.now, utc))
  local name = family == 'java' and formats().by_language[util.language(ctx)] == 'moment' and 'date-fns, luxon' or names[family]
  return { title = 'date format (' .. name .. ')', short = 'like ' .. rows[1][2], rows = rows }
end

local find, words = util.all_at_once(function(ctx)
  return vim.tbl_map(function(hit)
    return { s = hit.s, e = hit.e, answer = explain(hit.text, hit.family, ctx, hit.sure) }
  end, formats().find(ctx))
end)

-- go writes them as a certain moment, so they look like a date
local layout = {
  name = 'date format',
  rank = 0,
  find = function(line, init, ctx)
    if not line:find('2006') and not line:find(':04') then
      return
    elseif ctx.asked and init == 1 and #line < 60 and formats().only_format(line, 'go') and not dates().careful(line, 'go') then
      return 1, #line
    elseif util.language(ctx) ~= 'go' and not util.has(ctx, { 'format', 'layout' }) then
      return
    end
    for _, string in ipairs(util.strings(line)) do
      local text = line:sub(string.s, string.e)
      if string.s >= init and (text:find('2006') or text:find('%d:04')) and formats().only_format(text, 'go') then
        return string.s, string.e
      end
    end
  end,
  explain = function(text, ctx)
    return explain(text, 'go', ctx, true)
  end,
}

---@type whatis.Kind[]
return { layout, { name = 'date format', find = find, explain = words } }
