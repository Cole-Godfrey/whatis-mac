---@class whatis.Context
---@field line string
---@field lower string the line in lowercase
---@field path string
---@field ft string
---@field lines fun(): string[] the whole file, as far as that's known
---@field now integer unix seconds
---@field utc? boolean show short times in utc
---@field asked? boolean someone typed or selected exactly this text
---@field typed? boolean the same, but there can be several values in it
---@field said? table<string[], boolean> which words the line has, filled in by util.mentions
---@field found? table<function, whatis.Found[]> what util.all_at_once found in the line

---@class whatis.Answer
---@field title string
---@field rows { [1]: string, [2]: string, [3]?: vim.api.keyset.highlight }[] label, value and how to color the value
---@field short? string what the inline notes show
---@field rank? integer replaces the rank of the kind
---@field text? string which part of a longer text it's about
---@field loose? boolean the values inside of it still get their own answers
---@field part? boolean a part of something that has its own answer, like a flag of a command

---@class whatis.Found
---@field s integer
---@field e integer
---@field answer whatis.Answer

---@class whatis.Kind
---@field name string
---@field find fun(line: string, init: integer, ctx: whatis.Context): integer?, integer?
---@field explain fun(text: string, ctx: whatis.Context, s: integer, e: integer): whatis.Answer?
---@field rank? integer 0 is certain, 1 is sure enough for K, 2 is a guess from the words around it, 3 is a plain number

---@class whatis.Hit
---@field s integer
---@field e integer
---@field text string
---@field rank integer
---@field order integer
---@field answer whatis.Answer

-- a hit loses to one that covers it and is more certain, or just as certain and longer or the same.
-- so the 2026 in a date and the hex value of a unix time don't get their own answer
local function beats(a, b)
  if a.s > b.s or a.e < b.e or a.answer.loose and b.rank < 2 then
    return false
  end
  local longer = a.e - a.s > b.e - b.s
  return a.rank < b.rank or (a.rank == b.rank and (longer or a.answer.title == b.answer.title))
end

-- the 0640 in 1.0640 and the 255 in 255.0 aren't values of their own
local function in_decimal(line, s, e)
  return line:find('^%.%d', e + 1) or (line:byte(s - 1) == 46 and line:byte(s - 2) ~= 46)
end

-- every value in a line, from left to right
---@param kinds whatis.Kind[]
---@param ctx whatis.Context
---@return whatis.Hit[]
return function(kinds, ctx)
  local hits = {}
  for order, kind in ipairs(kinds) do
    local init = 1
    while init <= #ctx.line do
      local s, e = kind.find(ctx.line, init, ctx)
      if not s or e < s then
        break
      end
      local text = ctx.line:sub(s, e)
      local answer = not (text:find('^%d+$') and in_decimal(ctx.line, s, e)) and kind.explain(text, ctx, s, e)
      if answer then
        local rank = answer.rank or kind.rank or 1
        if ctx.asked and rank == 2 then
          rank = 3 -- a guess is worth no more than a number without words around it
        end
        hits[#hits + 1] = { s = s, e = e, text = text, rank = rank, order = order, answer = answer }
      end
      init = e + 1
    end
  end

  -- sorted like this, whatever beats a hit comes before it
  table.sort(hits, function(a, b)
    if a.s ~= b.s then
      return a.s < b.s
    elseif a.e ~= b.e then
      return a.e > b.e
    elseif a.rank ~= b.rank then
      return a.rank < b.rank
    end
    return a.order < b.order
  end)
  local open = {}
  return vim.tbl_filter(function(hit)
    open = vim.tbl_filter(function(other)
      return other.e >= hit.s
    end, open)
    local beaten = vim.iter(open):any(function(other)
      return beats(other, hit)
    end)
    open[#open + 1] = hit
    return not beaten
  end, hits)
end
