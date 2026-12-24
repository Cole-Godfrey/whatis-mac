-- the short names that git has for commits, like HEAD~3, main@{1} and a...b, and what it puts into files and diffs
local util = require('whatis.util')

local heads = {
  HEAD = 'the commit that you are on',
  ORIG_HEAD = 'where HEAD was before the last merge, rebase or reset. git reset --hard ORIG_HEAD goes back there',
  FETCH_HEAD = 'what git fetch got the last time',
  MERGE_HEAD = 'the commit that is being merged right now',
  CHERRY_PICK_HEAD = 'the commit that is being picked right now',
  REVERT_HEAD = 'the commit that is being undone right now',
  REBASE_HEAD = 'the commit that the rebase has stopped at',
  AUTO_MERGE = 'what git made of the files in a merge with conflicts',
}

local nth = { 'first', 'second', 'third' }

local function commits(n, words)
  return ('%d commit%s %s'):format(n, n == 1 and '' or 's', words)
end

-- the part after the name, like ~3^2
---@return string? words
local function steps(text)
  local out, i = {}, 1
  while i <= #text do
    local sign, n, e = text:match('^([~^])(%d*)()', i)
    if not sign then
      return
    end
    n = tonumber(n) or 1
    if sign == '~' or n == 1 then
      local back = sign == '~' and n or 1
      while text:find('^%^[^%d{]', e) or text:find('^%^$', e) do -- HEAD^^
        back, e = back + 1, e + 1
      end
      out[#out + 1] = back == 0 and 'the commit itself' or commits(back, 'back')
    else
      out[#out + 1] = n == 0 and 'the commit itself' or (nth[n] and ('the %s parent'):format(nth[n]) or 'parent number ' .. n) .. ', so what the merge brought in'
    end
    i = e
  end
  return table.concat(out, ', and from there ')
end

local function when(name, inside)
  local branch = name == '' and 'the branch that you are on' or name == 'stash' and 'stash' or name
  if inside == 'u' or inside == 'upstream' then
    return ('the branch that %s follows, like origin/main'):format(name == '' and 'this one' or name)
  elseif inside == 'push' then
    return 'where git push would send it'
  elseif inside:find('^%-%d+$') then
    local n = tonumber(inside:sub(2))
    return n == 1 and 'the branch that you were on before. git switch - goes there, too' or ('the branch that you were on %d switches ago'):format(n)
  elseif inside:find('^%d+$') then
    local n = tonumber(inside)
    if name == 'stash' then
      return n == 0 and 'the newest stash' or ('the newest stash but %d'):format(n)
    end
    return n == 0 and 'where ' .. branch .. ' is now' or ('where %s was %d move%s ago, on this machine. git reflog lists them'):format(branch, n, n == 1 and '' or 's')
  end
  return ('where %s was then (%s), on this machine'):format(branch, (inside:gsub('[._]', ' ')))
end

-- one commit, without the dots of a range
local function one(text)
  local name, rest = text:match('^([%w_./-]*)(.*)$')
  if text == '@' or name == '' and rest:find('^@[~^]') then
    name, rest = 'HEAD', rest:sub(2)
  end
  local inside = rest:match('^@{([%w%s.:_-]+)}$')
  if inside then
    return when(name, inside)
  elseif rest == '^{}' or rest == '^{commit}' or rest == '^{tree}' then
    return ('the %s that %s points to'):format(rest == '^{tree}' and 'folder' or 'commit', name == '' and 'it' or name)
  elseif rest == '' then
    return heads[name]
  elseif name ~= '' then
    local words = steps(rest)
    return words and (name == 'HEAD' and words or ('%s from %s'):format(words, name))
  end
end

local function answer(words, more)
  return words and { title = 'git', short = words, rows = { { 'means', words }, more } } or nil
end

local range_words = { 'git ', 'log', 'diff', 'compare', 'commits' }

-- a..b and a...b
local function range(text, ctx)
  local a, dots, b = text:match('^(.-)(%.%.%.?)([^.].*)$')
  if not a then
    a, dots = text:match('^([^.].-)(%.%.%.?)$')
    b = ''
  end
  if not a or a == '' and b == '' then
    return
  end
  a, b = a == '' and 'HEAD' or a, b == '' and 'HEAD' or b
  if dots == '..' then
    return answer(("the commits that %s has and %s doesn't"):format(b, a), { 'in git diff', ('everything that changed from %s to %s'):format(a, b) })
  end
  return answer(("the commits that only one of %s and %s has"):format(a, b), { 'in git diff', ('only what changed in %s since the two split'):format(b) })
end

local special = util.patterns('%f[%w_]HEAD[~^@][%w~^@{}._-]*', '%f[%w_]%u[%u_]*_HEAD%f[^%w_]', '[%w_./-]*@{[%w%s.:_-]+}', '%f[%w_]AUTO_MERGE%f[^%w_]')

local revision = {
  name = 'git',
  find = function(line, init, ctx)
    if ctx.asked and init == 1 and #line < 100 and not line:find('%s') then
      return 1, #line
    elseif not line:find('HEAD', init, true) and not line:find('@{', init, true) and not line:find('AUTO_MERGE', init, true) then
      return
    end
    return special(line, init)
  end,
  explain = function(text, ctx)
    if text:find('@{') and not text:find('^@{[u%d-]') and not text:find('%w@{') and not text:find('^@{push}') then
      return -- @{username} in templates
    elseif text:find('@{') and not ctx.asked and not util.has(ctx, { 'git', 'stash@', 'head@', '@{u}', '@{upstream}' }) then
      return
    elseif text:find('%.%.') then
      return ctx.asked and text:find('^[%w_./~^@{}-]+$') and text:find('%a') and not text:find('/%.%.') and not text:find('^%.%./') and range(text, ctx) or nil
    elseif not text:find('[~^@]') and not heads[text] or text:find('^@%w') or text:find('^[%w.]+@[%w.]+$') or #text < 8 and text:find('^%d+%^%d+$') then
      return
    end
    return answer(one(text))
  end,
}

local function lines(from, count)
  count = tonumber(count) or 1
  return count == 0 and 'nothing' or count == 1 and 'line ' .. from or ('the %d lines from line %s'):format(count, from)
end

-- what it writes into files with conflicts and into diffs
local marks = {
  name = 'git',
  rank = 0,
  find = function(line, init)
    if init > 1 or not line:find('^[<=>|@]') then
      return
    end
    local _, e = line:find('^@@ %-%d+,?%d* %+%d+,?%d* @@')
    if e then
      return 1, e
    end
    for _, sign in ipairs({ '<', '>', '|' }) do
      if line:find('^' .. sign:rep(7) .. '%f[^' .. sign .. '] ?.*$') then
        return 1, #line
      end
    end
    if line == '=======' then
      return 1, 7
    end
  end,
  explain = function(text, ctx)
    local a, b, c, d = text:match('^@@ %-(%d+),?(%d*) %+(%d+),?(%d*) @@')
    if a then
      return answer(('%s of the old file %s %s of the new one'):format(lines(a, b), (b == '' or b == '1') and 'is now' or 'are now', lines(c, d)))
    end
    local name = vim.trim(text:sub(8))
    if name == 'SEARCH' or name == 'REPLACE' then
      return -- the way some programs want their edits
    end
    if text:find('^=') then
      return ctx.asked and answer('in a conflict, one side ends here and the other one starts') or nil
    elseif text:find('^|') then
      return answer('in a conflict, what both sides had before they changed it starts here')
    end
    local yours = text:find('^<')
    return answer(yours and 'a conflict. one side goes from here to =======' .. (name ~= '' and ', it comes from ' .. name or '')
      or 'the conflict ends here' .. (name ~= '' and '. the side above comes from ' .. name or ''),
      yours and name:find('^HEAD') and { 'HEAD is', 'what you have. in a rebase it is what you put your commits on' } or nil)
  end,
}

-- +refs/heads/*:refs/remotes/origin/*
local refs = {
  name = 'git',
  find = util.patterns('%+?refs/[%w_/*.-]+:refs/[%w_/*.-]+'),
  explain = function(text)
    local plus, from, to = text:match('^(%+?)refs/([^:]+):refs/(.+)$')
    local function words(ref)
      local kind, name = ref:match('^(%a+)/(.+)$')
      kind = ({ heads = 'branch', tags = 'tag', pull = 'pull request', ['merge-requests'] = 'merge request' })[kind or ''] or kind == 'remotes' and '' or nil
      if not kind then
        return ref
      elseif name == '*' then
        return 'every ' .. kind
      elseif kind == '' then
        return (name:gsub('%*', 'the same name'))
      end
      return ('the %s %s'):format(kind, name)
    end
    return answer(('%s, kept as %s'):format(words(from), words(to)), plus ~= '' and { '+', 'even if its history was rewritten' } or nil)
  end,
}

---@type whatis.Kind[]
return { revision, marks, refs }
