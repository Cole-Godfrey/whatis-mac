-- what a program ended with, like "exited with code 137", "rsync error: ... (code 23)" and $? -eq 24
local util = require('whatis.util')
local exits = require('whatis.exits')

-- words that can be between "exit" and its number
local between = {}
for word in ('ed s code codes status error value with a an the of was is non zero nonzero eq ne gt lt ge le equ neq gtr lss geq leq now to'):gmatch('%S+') do
  between[word] = true
end
-- with these the number counts for itself, and after the others it needs a program that knows it
local ends = { exit = true, exited = true, exits = true, exitcode = true, exitstatus = true, errorlevel = true, lastexitcode = true, returncode = true }
local fails = { failed = true, fails = true, terminated = true, finished = true, ended = true, died = true, crashed = true, stopped = true, quit = true, completed = true, returned = true, returns = true, command = true, error = true }

-- what the words in front of a number say about it. 'here' is a line of code that ends its own program, like || exit 1
---@return 'exit'|'maybe'|'signal'|'here'|nil
---@return integer? s where they start
local function said(lower, s)
  local i, code = s - 1, false
  for _ = 1, 8 do
    local from, word, gap = lower:sub(math.max(i - 40, 1), i):match('()(%a+)([%s%p]*)$')
    if not from or gap:find('[.;!]%s') or #gap > 12 then
      return
    end
    from = i - #gap - #word + 1
    if ends[word] then
      local before = lower:sub(1, from - 1)
      local own = word == 'exit' and not code and (gap == '(' or before:find('[|&;{]%s*$') or not before:find('%S') or before:find('%f[%w]then%s+$') or before:find('%f[%w]else%s+$') or before:find('%f[%w]do%s+$'))
      return own and 'here' or 'exit', from
    elseif word == 'return' and code then
      return 'exit', from
    elseif word == 'zero' then
      local before = lower:sub(1, from - 1):match('()%f[%a]returned a non[%s-]*$')
      if before then
        return 'exit', before
      end
    elseif code and (word == 'killed' or word == 'dumped') then -- systemd: code=killed, status=9/KILL
      return 'signal', from
    elseif code and fails[word] then
      return 'maybe', from
    elseif not between[word] then
      return code and gap:find('%($') and 'maybe' or nil, i
    end
    code = code or word == 'code' or word == 'status'
    i = from - 1
  end
end

-- words that can be between a program and the words about its code
local after = {}
for word in ('failed fails failure error errors returned command process run it was has is exited terminated finished ended with an a'):gmatch('%S+') do
  after[word] = true
end

---@return boolean
local function right_in_front(text)
  if #text > 40 then
    return false
  end
  for word in text:gmatch('%w+') do
    if not after[word] then
      return false
    end
  end
  return true
end

local function answer(words, name, more)
  local rows = { { 'means', words } }
  vim.list_extend(rows, more or {})
  return { title = name and 'exit code of ' .. name or 'exit code', short = words, rows = rows }
end

-- whether a word is where a command starts, like in 'make lint', sudo mount, sh -c "make" and /usr/bin/find
local function as_command(lower, s, e)
  local front = lower:sub(math.max(s - 200, 1), s - 1)
  local path = front:match('[%w_.~:/\\-]*[/\\]$')
  front = front:sub(1, #front - #(path or ''))
  return path and (front == '' or front:find('[%s"\'`(]$')) or front:find('["\'`$(;|&]%s*$') or front:find('%f[%w]sudo $') or front:find('%-l?c $') or front:find('%f[%w]run $')
    or s == 1 and lower:find('^: ', e + 1)
end

-- the programs in a line that know a code. near ones are commands, or right in front of the words about the code
---@return { name: string, words: string, near: boolean }[]
local function programs(ctx, n, start)
  local lower, list, seen = ctx.lower, {}, {}
  for s, word, e in lower:gmatch('()([%w_][%w._+-]*)()') do
    local name = exits.bare(word)
    for _, sub in ipairs(exits.longer[name] or {}) do -- cargo nextest
      if lower:find('^%s+' .. sub:gsub('[%s-]+', '[%%s-]+'), e) then
        name = name .. ' ' .. sub
      end
    end
    local entry = exits.known(name)
    local words = not lower:find('^[/\\]', e) and not (entry and entry.typed) and exits.meaning(name, n)
    -- in apt-get install curl it's only the name of a package, and git has an fsck of its own
    if words and not seen[words] and not lower:sub(1, s - 1):find('%f[%w][ia][nd][sd]t?a?l?l? [^&;|"\']*$') and not (name == 'fsck' and lower:find('git', 1, true)) then
      local near = as_command(lower, s, e - 1)
        or e < start and right_in_front(lower:sub(e, start - 1)) and not (entry and entry.common and lower:sub(1, s - 1):find('%w%s+$'))
      if near or not (entry and entry.common and (n < 3 or not lower:find('^ %-', e))) then
        seen[words] = true
        list[#list + 1] = { name = name, words = words, near = near and true or false }
      end
    end
  end
  return list
end

-- what it means in most programs, and for a question also what the ones with other meanings say
local function in_general(n, ctx)
  local words, sure = exits.common(n)
  local rows = {}
  if ctx.asked or ctx.typed then
    for _, user in ipairs(exits.users(n)) do
      rows[#rows + 1] = #rows < 6 and { user[1], user[2] } or nil
    end
  end
  if words then
    local found = answer(words, nil, rows)
    found.rank = n > 9000 and 0 or sure and 1 or 2
    return found
  elseif #rows > 0 then
    rows[#rows + 1] = { 'others', 'each program has its own list' }
    return { title = 'exit code', rows = rows, rank = 2 }
  end
end

-- a value from -1 to 255, or a large one from windows
local function number(text)
  local n = tonumber(text)
  return n and (n >= -255 and n < 256 or n > 9000 or n < -1000) and n or nil
end

local find, explain = util.all_at_once(function(ctx)
  local lower, found = ctx.lower, {}
  local function add(s, e, what)
    if what then
      found[#found + 1] = { s = s, e = e, answer = what }
    end
  end
  if not util.has(ctx, { 'exit', 'code', 'status', 'errorlevel', '$?', ' error ', '"rc"', 'rc=', 'npm err' }) and not ctx.typed then
    return found
  end

  -- make: *** [Makefile:12: test] Error 2
  local target, s, e = lower:match('%*%*%* %[(.-)%] error ()%d+()')
  if target then
    local n = tonumber(lower:sub(s, e - 1)) or 0
    local words, sure = exits.common(n)
    local first = ctx.line:match('%*%*%* %[(.-)%]'):match('([^:%s/]*)$')
    local whole = answer(n < 3 and ('the command for %s failed, its own message is above'):format(first) or words or ('the command for %s ended with %d'):format(first, n))
    whole.rank = sure and 1 or 2
    add(s, e - 1, whole)
  end
  -- collect2: error: ld returned 1 exit status
  s = lower:match('ld returned ()1 exit status')
  add(s, s, s and answer("the linker failed, the lines above say why, like for a function or a library that it can't find"))
  -- installed php package post-installation script subprocess returned error exit status 1
  s, e = lower:match('script subprocess returned error exit status ()%d+()')
  add(s, e and e - 1, s and answer('a script of the package failed, its own message is above'))
  -- docker ps writes Exited (255) for containers that it lost, and npm ERR! errno 2 is what the script ended with
  s = lower:match('exited %(()255%) .- ago')
  add(s, s and s + 2, s and answer("docker doesn't know how it ended, often because docker or the computer was restarted"))
  s, e = lower:match('npm err[!or]+ errno ()%d+()')
  if s then
    local n = tonumber(lower:sub(s, e - 1)) or 0
    add(s, e - 1, answer(n > 2 and exits.common(n) or 'the script failed, its own message is above'))
  end
  -- $? -eq 24
  for _, sign in ipairs({ '%s+%-%a%a%s+', '%s*[=!]=?=?%s*' }) do
    for from, to in lower:gmatch('%$%??{?[?]}?["%]]*' .. sign .. '["\']?()%d+()%f[^%w.]') do
      ---@cast from +integer, -string
      ---@cast to +integer, -string
      add(from, to - 1, in_general(tonumber(lower:sub(from, to - 1)) or 0, ctx))
    end
  end

  if ctx.typed then -- wat rsync 23
    local name, middle, text = lower:match('^%s*([%w._+%[-]+)%s+([%a%s:]-)%s*%(?(%-?%d+)%)?%s*$')
    local n = name and number(text)
    local entry = n and exits.known(exits.bare(name))
    if n and entry then
      local plain, said_so = true, false
      for word in middle:gmatch('%a+') do
        plain = plain and (between[word] or ends[word])
        said_so = said_so or ends[word] or word == 'code' or word == 'error' or word == 'status'
      end
      local words = plain and exits.meaning(entry.name, n)
      if words and (said_so or n > 63 or not (exits.versioned[entry.name] or entry.common and n < 3)) then
        add(1, #ctx.line, answer(words, entry.name))
        return found
      end
    end
  end

  if ctx.asked and lower:find('^%d%d%d$') then
    add(1, 3, in_general(tonumber(lower) or 0, ctx))
    return found
  end

  for from, text, to in lower:gmatch('()(%-?%d+)()') do
    local n = from > 1 and not lower:find('^[%w_]', from - 1) and lower:find('^%.?%f[^%w._]', to) and number(text) or nil
    if text:find('^%-') and lower:find('^[%w%)]', from - 1) then -- exit-1
      n = nil
    end
    local how, start = nil, nil
    if n then
      how, start = said(lower, from)
      if not how and lower:sub(1, from - 1):find('%f[%w]rc["\']?[=:]%s*$') then
        how, start = 'maybe', from
      end
    end
    ---@cast n number
    if how == 'signal' then
      local words = exits.signals[n]
      add(from, to - 1, words and answer(('stopped by signal %d: %s'):format(n, words)))
    elseif how == 'here' then
      add(from, to - 1, in_general(n, ctx))
    elseif how then
      local list = lower:find('final app status', 1, true) and { { name = 'spark', words = exits.meaning('applicationmaster', n), near = true } } or programs(ctx, n, start)
      if list[1] and not list[1].words then
        list = {}
      end
      local near = vim.tbl_filter(function(one)
        return one.near
      end, list)
      local best = #list == 1 and list[1] or #near == 1 and near[1] or nil
      -- every program has 1 and 2, so it could be from another one in the line
      local rank = n > 2 and 1 or best and best.near and not lower:find('&&', 1, true) and not lower:find('; ', 1, true) and 1 or 2
      if best then
        local whole = answer(best.words, best.name)
        whole.rank = rank
        add(from, to - 1, whole)
      elseif #list > 1 then
        local rows = {}
        for i, one in ipairs(list) do
          rows[i] = { one.name, one.words }
        end
        add(from, to - 1, { title = 'exit code', rows = rows, rank = rank })
      elseif how == 'exit' then
        add(from, to - 1, in_general(n, ctx))
      end
    end
  end
  return found
end)

return { { name = 'exit code', find = find, explain = explain } }
