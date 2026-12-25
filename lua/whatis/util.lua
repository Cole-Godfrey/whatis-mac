local time = require('whatis.time')

local M = {}

-- a find function that tries several patterns. the earliest match wins, then the longest.
-- it remembers the next match of each pattern, or long lines would get searched over and over
function M.patterns(...)
  local list = { ... }
  local seen, found
  return function(line, init)
    if line ~= seen then
      seen, found = line, {}
    end
    local bs, be
    for i, p in ipairs(list) do
      local next = found[i]
      if not next or init < next.from or init > next.s then
        local s, e = line:find(p, init)
        next = { from = init, s = s or math.huge, e = e }
        found[i] = next
      end
      if next.e and (not bs or next.s < bs or (next.s == bs and next.e > be)) then
        bs, be = next.s, next.e
      end
    end
    return bs, be
  end
end

-- one name for each language, because editors have their own
local languages = {}
for name, words in pairs({
  javascript = 'js mjs cjs jsx javascriptreact ts mts cts tsx typescript typescriptreact vue svelte astro coffee', html = 'htm xhtml', csharp = 'cs razor cshtml vb fs fsharp',
  java = 'kt kts kotlin scala sbt groovy gradle jenkinsfile clj clojure', swift = 'm mm objc objective-c objective-cpp', cpp = 'c h cc cxx hpp hh', python = 'py pyi',
  ruby = 'rb erb eruby', perl = 'pl pm', rust = 'rs', shell = 'sh bash zsh fish shellscript', powershell = 'ps1 psm1', elixir = 'ex exs heex', markdown = 'md',
  yaml = 'yml', properties = 'jproperties conf cfg ini dosini env',
}) do
  languages[name] = name
  for word in words:gmatch('%S+') do
    languages[word] = name
  end
end

---@param ctx { ft?: string, path: string }
---@return string
function M.language(ctx)
  local name = ctx.path:match('[^/\\]*$'):lower()
  local ft, ext = ctx.ft or '', name:match('%.(%w+)$') or name
  return languages[ft] or languages[ext] or ft ~= '' and ft or ext
end

-- whether it's a script for windows, where a % is never about a date or a url
---@param ctx { ft?: string, path: string }
function M.is_batch(ctx)
  return ctx.ft == 'dosbatch' or ctx.ft == 'bat' or ctx.path:lower():find('%.bat$') ~= nil or ctx.path:lower():find('%.cmd$') ~= nil
end

-- files that have shell commands in them, or variables written like in a shell
local parts = { yaml = true, markdown = true, properties = true, toml = true, just = true, justfile = true, service = true }

-- what sort of shell commands a file has
---@param ctx whatis.Context
---@return 'fish'|'zsh'|'sh'|'make'|'part'|'any'|nil
function M.shell(ctx)
  local language, name = M.language(ctx), ctx.path:match('[^/\\]*$'):lower()
  if ctx.ft == 'fish' or name:find('%.fish$') then
    return 'fish'
  elseif ctx.ft == 'zsh' or name:find('^%.z') or name:find('%.zsh$') then
    return 'zsh'
  elseif language == 'shell' or name:find('^%.bash') or name == '.profile' or name:find('%.bats$') or name:find('%.ksh$') or name == 'pkgbuild' or name:find('%.ebuild$') then
    return 'sh'
  elseif language == 'make' or language == 'makefile' or name:find('^gnumakefile') or name:find('%.mk$') then
    return 'make'
  end
  if language == 'dockerfile' or name:find('dockerfile') or name:find('^containerfile') then
    local first = ctx.line:match('^%s*(%u+)%s')
    return first and not first:find('^[RCEH][UMNE][NDTA]') and 'part' or 'sh'
  end
  return (parts[language] or name:find('^%.env')) and 'part' or language == '' and 'any' or nil
end

-- whether the line has one of these words. a plain search is a lot faster than a pattern
---@param ctx whatis.Context
---@param words string[]
function M.has(ctx, words)
  for _, word in ipairs(words) do
    if ctx.lower:find(word, 1, true) then
      return true
    end
  end
  return false
end

-- find and explain for a function that goes through a line once and returns everything in it
---@param search fun(ctx: whatis.Context): whatis.Found[]
function M.all_at_once(search)
  local function find(_, init, ctx)
    ctx.found = ctx.found or {}
    ctx.found[search] = ctx.found[search] or search(ctx)
    local first
    for _, hit in ipairs(ctx.found[search]) do
      if hit.s >= init and (not first or hit.s < first.s) then
        first = hit
      end
    end
    if first then
      return first.s, first.e
    end
  end
  local function explain(_, ctx, s)
    for _, hit in ipairs(ctx.found[search]) do
      if hit.s == s then
        return hit.answer
      end
    end
  end
  return find, explain
end

-- each string in a line, and whether a backslash in it is only a backslash
---@return { s: integer, e: integer, raw: boolean, filled: boolean }[]
function M.strings(line)
  local list, i = {}, 1
  while true do
    local s = line:find('["\'`]', i)
    if not s then
      return list
    end
    local quote, prefix = line:sub(s, s), line:sub(1, s - 1):match('%f[%w]%a+$') or line:sub(s - 1, s - 1)
    local e = s + 1
    if prefix:find('^%a') and not prefix:find('^[rRbBuUfFL]+$') or line:find('^"%$%(', s) then -- don't, and "$(date)"
      i = s + 1
    else
      while e <= #line and line:sub(e, e) ~= quote do
        e = e + (line:sub(e, e) == '\\' and 2 or 1)
      end
      if e <= #line then
        list[#list + 1] = { s = s + 1, e = e - 1, raw = prefix:find('[rR@]') ~= nil or quote == '`', filled = prefix:find('[fF$]') ~= nil }
        i = e + 1
      else
        i = s + 1
      end
    end
  end
end

-- the same for values that only mean something next to the right words. each rule has the words one of which the
-- line needs, a pattern with () on both sides of the value, and what explains it. all in lowercase
---@param rules { [1]: string[], [2]: string, [3]: fun(text: string, ctx: whatis.Context, s: integer): whatis.Answer? }[]
function M.after(rules)
  return M.all_at_once(function(ctx)
    local found = {}
    for _, rule in ipairs(rules) do
      local init = M.has(ctx, rule[1]) and 1 or nil
      while init do
        local _, last, s, e = ctx.lower:find(rule[2], init)
        local answer = s and rule[3](ctx.line:sub(s, e - 1), ctx, s)
        if answer then
          found[#found + 1] = { s = s, e = e - 1, answer = answer }
        end
        init = last and math.max(last, init) + 1
      end
    end
    return found
  end)
end

-- how escape gets written, as patterns. vim has \<Esc>, cat -v and zsh show it as ^[ and less as ESC
M.escapes = { '\\033', '\\33', '\\027', '\\27', '\\x1[bB]', '\\e', '\\<[eE][sS][cC]>', '\\E', '\\u001[bB]', '\\u{1[bB]}', '\27', '%^%[', 'ESC' }

-- a pattern for n hex digits
function M.hex(n)
  return ('%x'):rep(n)
end

-- whether the line says what the value is. asking about a value directly counts too
---@param ctx whatis.Context
---@param words string[] patterns, always the same table so the answer can be remembered
---@param exact? boolean looks at the line without turning it into lowercase
function M.mentions(ctx, words, exact)
  if ctx.asked then
    return true
  end
  ctx.said = ctx.said or {}
  if ctx.said[words] == nil then
    ctx.said[words] = vim.iter(words):any(function(word)
      return ctx[exact and 'line' or 'lower']:find(word) ~= nil
    end)
  end
  return ctx.said[words]
end

-- who a windows id like S-1-5-18 stands for
---@return string?
function M.sid(text)
  local codes = require('whatis.codes')
  local rest = text:match('^S%-1%-5%-32%-(%d+)$')
  if codes.sids[text] or rest then
    local group = codes.windows_groups[tonumber(rest)]
    return codes.sids[text] or group and 'the group ' .. group
  end
  rest = text:match('^S%-1%-5%-21%-%d+%-%d+%-%d+%-(%d+)$')
  if rest then
    local n = tonumber(rest)
    return codes.windows_users[n] or n >= 1000 and 'a user, group or computer that somebody made' or nil
  end
  local shapes = {
    { '^S%-1%-5%-5%-%d+%-%d+$', 'one time somebody signed in (logon session)' },
    { '^S%-1%-5%-80%-%d+%-', 'one service' },
    { '^S%-1%-5%-82%-%d+%-', 'an application pool in iis' },
    { '^S%-1%-5%-83%-1%-', 'a virtual machine in hyper-v' },
    { '^S%-1%-5%-90%-', 'the window manager of windows (dwm)' },
    { '^S%-1%-5%-96%-', 'what loads fonts in windows' },
    { '^S%-1%-15%-2%-%d+%-', 'an app from the store' },
    { '^S%-1%-15%-3%-', 'something an app from the store may do (capability)' },
    { '^S%-1%-12%-1%-', 'a user, group or device in entra (azure ad)' },
  }
  for _, shape in ipairs(shapes) do
    if text:find(shape[1]) then
      return shape[2]
    end
  end
end

-- the rows every moment in time gets
function M.moment(t, ctx, frac)
  local rows = { { 'utc', time.format(t, { utc = true, frac = frac }) } }
  if time.offset(t) ~= 0 then
    rows[2] = { 'local', time.format(t, { frac = frac }) }
  end
  rows[#rows + 1] = { 'when', time.relative(t, ctx.now) }
  return rows
end

function M.short_time(t, ctx)
  return time.format(t, { utc = ctx.utc, weekday = false })
end

function M.clip(text, max)
  return vim.fn.strchars(text) > max and vim.fn.strcharpart(text, 0, max) .. '…' or text
end

function M.commas(n)
  local text = type(n) == 'string' and n or ('%.0f'):format(n)
  return (text:reverse():gsub('(%d%d%d)', '%1,'):reverse():gsub('^,', ''))
end

-- also takes the kind made for urls, which has - and _ and no = at the end
function M.from_base64(text)
  local b = text:gsub('%-', '+'):gsub('_', '/'):gsub('=+$', '')
  local ok, out = pcall(vim.base64.decode, b .. ('='):rep(-#b % 4))
  return ok and out or nil
end

-- valid utf-8 without control characters, so something a person could read
function M.readable(text)
  if not text or text:find('^%s*$') or text:find('[%z\1-\8\11\12\14-\31\127]') then
    return false
  end
  local i = 1
  while i <= #text do
    local b = text:byte(i)
    local more = b < 0x80 and 0 or b < 0xC2 and -1 or b < 0xE0 and 1 or b < 0xF0 and 2 or b < 0xF5 and 3 or -1
    if more < 0 or not text:find('^' .. ('[\128-\191]'):rep(more), i + 1) then
      return false
    end
    i = i + more + 1
  end
  return true
end

-- digits in any base to a decimal string, since 64-bit values don't fit in a lua number
function M.to_decimal(digits, base)
  local limbs = { 0 }
  for c in digits:gmatch('%w') do
    local carry = tonumber(c, 16)
    for i = 1, #limbs do
      local v = limbs[i] * base + carry
      limbs[i], carry = v % 1e7, math.floor(v / 1e7)
    end
    if carry > 0 then
      limbs[#limbs + 1] = carry
    end
  end
  local out = { ('%d'):format(limbs[#limbs]) }
  for i = #limbs - 1, 1, -1 do
    out[#out + 1] = ('%07d'):format(limbs[i])
  end
  return table.concat(out)
end

-- the other way around, from a decimal string to hex
function M.to_hex(decimal)
  local out = ''
  repeat
    local left, carry = '', 0
    for c in decimal:gmatch('%d') do
      carry = carry * 10 + tonumber(c)
      left, carry = left .. math.floor(carry / 16), carry % 16
    end
    decimal, out = left:gsub('^0+', ''), ('%x'):format(carry) .. out
  until decimal == ''
  return out
end

return M
