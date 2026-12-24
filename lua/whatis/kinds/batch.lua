-- the signs in batch files on windows, like %~dp0, %%~nxf, %*, %PATH:~0,3% and %ERRORLEVEL%
local util = require('whatis.util')

local numbers = { 'first', 'second', 'third', 'fourth', 'fifth', 'sixth', 'seventh', 'eighth', 'ninth' }

-- the letters in %~dp0
local others = { a = 'its attributes, like --a--------', t = 'when it was changed', z = 'its size in bytes' }

local parts = {
  dpnx = 'the full path of %s', dpn = 'the full path of %s, without the extension', dp = 'the folder that %s is in, with a \\ at the end', nx = 'the name of %s', n = 'the name of %s, without the extension',
  x = 'the extension of %s', d = 'the drive that %s is on', p = 'the folder that %s is in, without the drive',
}

-- what %~dp0, %1 and %%~nxf are about, and an example with its drive, folder, name and extension
local function whose(sign, loop)
  if sign == '0' and not loop then
    return 'this script', { d = 'C:', p = '\\tools\\', n = 'build', x = '.bat' }
  end
  local who = sign:find('%d') and not loop and ('the %s argument'):format(numbers[tonumber(sign)]) or sign
  return who, { d = 'C:', p = '\\docs\\', n = 'notes', x = '.txt' }
end

local in_loop = 'is the variable of the for loop'

---@return whatis.Answer?
local function with_tilde(text)
  local loop, set, sign = text:match('^(%%?)%%~([%a]*)(%w)$')
  local path = not loop and text:match('^%%?%%~%a*%$([%w_]+):%w$')
  if path then
    loop, set, sign = text:match('^(%%?)%%~(%a*)%$[%w_]+:(%w)$')
  end
  if not loop or set:lower():find('[^fdpnxsatz]') then
    return
  end
  local who, example = whose(sign, loop ~= '')
  local rows = {}
  if set == '' and not path then
    rows[1] = { 'means', who .. ' without the quotes around it' }
    rows[2] = who == sign and { sign, in_loop } or nil
    return { title = 'batch', short = rows[1][2], rows = rows }
  end
  set = set:lower()
  local order = set:find('f') and 'dpnx' or ('dpnx'):gsub('.', function(letter)
    return set:find(letter) and letter or ''
  end)
  local what = parts[order]
  local extra = {}
  for letter in ('atz'):gmatch('.') do
    extra[#extra + 1] = set:find(letter) and others[letter] or nil
  end
  if path then
    rows[1] = { 'means', ('looks for %s in the folders of %s, and gives %s or nothing'):format(who, path, (what or parts.dpnx):format('it')) }
  elseif what then
    rows[1] = { 'means', what:format(who) }
    if order ~= 'dpnx' then
      rows[2] = { 'gives', ('%s for %s'):format(order:gsub('.', example), ('dpnx'):gsub('.', example)) }
    end
    if set:find('s') then
      rows[#rows + 1] = { 's', 'with the short names of dos, like PROGRA~1' }
    end
  end
  if #extra > 0 then
    rows[#rows + 1] = what and { 'and', table.concat(extra, ', ') } or { 'means', (table.concat(extra, ', '):gsub('^its', who .. "'s", 1)) }
  end
  if who == sign then
    rows[#rows + 1] = { sign, in_loop }
  end
  return rows[1] and { title = 'batch', short = rows[1][2], rows = rows } or nil
end

-- variables that windows sets
local known = {
  cd = 'the folder it is in right now', date = 'today, the way the settings of windows write it', time = 'the time, the way the settings of windows write it', random = 'a random number, 0 to 32767',
  errorlevel = "the exit code of the last command, 0 if it worked", cmdcmdline = 'how this cmd was started', cmdextversion = 'the version of the extensions of cmd',
  path = 'the folders where commands get looked for, with ; between them', pathext = 'the endings that commands can have, like .EXE;.BAT', comspec = 'the path of cmd.exe', os = 'Windows_NT',
  userprofile = 'the home folder, like C:\\Users\\you', homepath = 'the home folder without the drive, like \\Users\\you', homedrive = 'the drive of the home folder, like C:', username = 'the name of the user', userdomain = 'the domain of the user, or the name of the computer',
  computername = 'the name of the computer', appdata = 'where programs keep settings, like C:\\Users\\you\\AppData\\Roaming', localappdata = 'where programs keep files for this computer only, like C:\\Users\\you\\AppData\\Local',
  temp = 'the folder for temporary files, like C:\\Users\\you\\AppData\\Local\\Temp', tmp = 'the folder for temporary files, like C:\\Users\\you\\AppData\\Local\\Temp',
  programfiles = 'where programs are, C:\\Program Files. for a 32-bit program on 64-bit windows C:\\Program Files (x86)', ['programfiles(x86)'] = 'where 32-bit programs are, C:\\Program Files (x86)', programw6432 = 'C:\\Program Files, for 32-bit programs too',
  programdata = 'settings and files for all users, C:\\ProgramData', allusersprofile = 'settings and files for all users, C:\\ProgramData', public = 'the folder that all users share, C:\\Users\\Public',
  commonprogramfiles = 'files that programs share, C:\\Program Files\\Common Files', systemroot = 'the folder of windows, C:\\Windows', windir = 'the folder of windows, C:\\Windows', systemdrive = 'the drive windows is on, like C:',
  number_of_processors = 'how many processors there are', processor_architecture = 'what the processor is, like AMD64 or ARM64. x86 for a 32-bit program', processor_architew6432 = 'what the processor really is, if this is a 32-bit program on 64-bit windows', logonserver = 'the server that signed the user in',
}

-- %name%, %name:~0,4% and %name:a=b%, and the same with ! instead of %
---@param sure boolean whether it's in a batch file
---@return whatis.Answer?
local function variable(name, change, late, sure)
  local rows
  local from, count = change:match('^:~(%-?%d+),(%-?%d+)$')
  if not from then
    from = change:match('^:~(%-?%d+)$') or change:match('^:~(%-?%d+),$')
  end
  local old, new = change:match('^:([^=~]+)=(.*)$')
  if from then
    local a, b = tonumber(from), tonumber(count) ---@type integer?, integer?
    local function some(n)
      return n == 1 and 'letter' or n .. ' letters'
    end
    local what
    if a >= 0 and b and b >= 0 then
      what = a == 0 and ('the first %s of %s'):format(some(b), name) or ('%s of %s, after the first %s'):format(b == 1 and 'one letter' or some(b), name, a == 1 and 'one' or a)
    elseif a >= 0 and b then
      what = a == 0 and ('%s without the last %s'):format(name, some(-b)) or ('%s without the first %s and the last %s'):format(name, some(a), -b == 1 and 'one' or -b)
    elseif a >= 0 then
      what = a == 0 and name or ('%s without the first %s'):format(name, some(a))
    elseif not b or b == -a then
      what = ('the last %s of %s'):format(some(-a), name)
    elseif b >= 0 then
      what = ('%s of %s, starting %d from the end'):format(b == 1 and 'one letter' or some(b), name, -a)
    else
      what = ('the last %s of %s, without the last %s of them'):format(some(-a), name, -b == 1 and 'one' or -b)
    end
    local text = 'abcdefghijklm'
    local start = a < 0 and math.max(#text + a, 0) or a
    local last = not b and #text or b < 0 and #text + b or start + b
    rows = { { 'means', what }, { 'gives', ('%s for %s'):format(text:sub(start + 1, last), text) } }
  elseif old then
    local star = old:match('^%*(.+)$')
    rows = { { 'means', star and ('%s, with everything up to the first %s %s'):format(name, star, new == '' and 'taken out' or 'replaced by ' .. new) or new == '' and ('%s without any "%s" in it'):format(name, old) or ('%s with "%s" for each "%s"'):format(name, new, old) } }
  elseif change == '' then
    local what = known[name:lower()]
    if not what and not late and not sure then
      return
    end
    rows = what and { { 'means', what } } or late and { { 'means', 'the variable ' .. name } } or nil
  end
  if rows and late then
    rows[#rows + 1] = { '! !', 'looks it up when the line runs, not when it gets read. it needs setlocal enabledelayedexpansion' }
  end
  return rows and { title = 'batch', short = rows[1][2], rows = rows } or nil
end

local find, explain = util.all_at_once(function(ctx)
  local line, found = ctx.line, {}
  local batch = util.is_batch(ctx)
  if not batch and not ((ctx.typed or ctx.asked) and line:find('[%%!]')) then
    return found
  end
  local i = 1
  while true do
    local s = line:find('[%%!^]', i)
    if not s then
      return found
    end
    local e, answer
    local rest = line:sub(s)
    local tilde = rest:match('^%%?%%~%a*%$[%w_]+:%w') or rest:match('^%%?%%~%a*%d') or rest:match('^%%%%~%a+') or not batch and rest:match('^%%~%a+$')
    if tilde and not (rest:find('^%%%%~') and batch and rest:match('^%%%%~%a*%d')) then
      e, answer = s + #tilde - 1, with_tilde(tilde)
    elseif rest:find('^%%%%~') then
      tilde = rest:match('^%%%%~%a+')
      e, answer = tilde and s + #tilde - 1 or s + 2, tilde and with_tilde(tilde)
    elseif rest:find('^%%%%%a%f[^%w_]') and (batch and ctx.lower:find('%f[%w]for%s') or ctx.asked and #line == 3) then
      e, answer = s + 2, { title = 'batch', short = 'the variable of the for loop', rows = { { 'means', 'the variable of the for loop' } } }
    elseif rest:find('^%%%%') then
      e = s + 1
    elseif rest:find('^%%%*') then
      e = s + 1
      answer = { title = 'batch', short = 'all arguments', rows = { { 'means', 'all arguments' } } }
    elseif rest:find('^%%%d') and (batch and not rest:find('^%%%d[%w_]*%%') or ctx.asked and #line == 2) then
      e = s + 1
      local who = rest:sub(2, 2) == '0' and 'the script, the way it was called' or whose(rest:sub(2, 2))
      answer = { title = 'batch', short = who, rows = { { 'means', who } } }
    elseif rest:find('^[%%!][%a_][%w_]*[%w_()]*[%%!:]') then
      local sign, var, change, last = rest:match('^([%%!])([%a_][%w_()]*)(:?[^%%!]*)([%%!])')
      if sign and sign == last and (change == '' or change:find('^:[~%*]?.')) then
        e = s + #var + #change + 1
        answer = variable(var, change, sign == '!', batch)
      end
    elseif rest == '^' and batch then
      e = s
      answer = { title = 'batch', short = 'the command goes on in the next line', rows = { { 'means', 'the command goes on in the next line' } } }
    end
    if answer and not (answer.rows[1][1] == '') then
      found[#found + 1] = { s = s, e = e, answer = answer }
    end
    i = (e or s) + 1
  end
end)

return { { name = 'batch', rank = 1, find = find, explain = explain } }
