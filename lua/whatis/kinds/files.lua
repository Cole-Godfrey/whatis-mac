local util = require('whatis.util')

local floor = math.floor

local types = {
  d = 'folder', l = 'link', b = 'block device', c = 'character device', p = 'pipe', s = 'socket',
}
-- stat puts the type in the bits above the permissions
local type_bits = {
  [1] = 'pipe', [2] = 'character device', [4] = 'folder', [6] = 'block device', [8] = 'file', [10] = 'link', [12] = 'socket',
}
local git = {
  ['040000'] = 'a folder',
  ['100644'] = 'a normal file',
  ['100755'] = 'a file that can be run',
  ['120000'] = 'a link',
  ['160000'] = 'a submodule',
}

local function has(n, bit)
  return floor(n / bit) % 2 == 1
end

local function to_letters(digits)
  return (digits:gsub('.', function(c)
    local n = tonumber(c)
    return (has(n, 4) and 'r' or '-') .. (has(n, 2) and 'w' or '-') .. (has(n, 1) and 'x' or '-')
  end))
end

-- ls puts setuid, setgid and sticky where the x is
local function with_special(letters, special)
  for at, sign in pairs({ [3] = has(special, 4) and 's', [6] = has(special, 2) and 's', [9] = has(special, 1) and 't' }) do
    if sign then
      letters = letters:sub(1, at - 1) .. (letters:sub(at, at) == '-' and sign:upper() or sign) .. letters:sub(at + 1)
    end
  end
  return letters
end

local function to_digits(letters)
  return (letters:gsub('(.)(.)(.)', function(r, w, x)
    return tostring((r == 'r' and 4 or 0) + (w == 'w' and 2 or 0) + (x:find('[xst]') and 1 or 0))
  end))
end

-- who can do what, with groups that can do the same on one row
local function permissions(letters, run)
  local rows = {}
  for i, who in ipairs({ 'owner', 'group', 'others' }) do
    local r, w, x = letters:match('^(.)(.)(.)', i * 3 - 2)
    local can = {}
    can[#can + 1] = r == 'r' and 'read' or nil
    can[#can + 1] = w == 'w' and 'write' or nil
    can[#can + 1] = x:find('[xst]') and run or nil
    local words = #can > 0 and table.concat(can, ', ') or 'nothing'
    local last = rows[#rows]
    if last and last[2] == words then
      last[1] = last[1] .. ' and ' .. who
    else
      rows[#rows + 1] = { who, words }
    end
  end
  if #rows == 1 then
    rows[1][1] = 'everyone'
  end
  return rows
end

local function umask(digits)
  local function without(base)
    return (digits:gsub('.', function(c)
      local n, left = tonumber(c), 0
      for _, bit in ipairs({ 4, 2, 1 }) do
        left = left + (has(base, bit) and not has(n, bit) and bit or 0)
      end
      return tostring(left)
    end))
  end
  local files, folders = without(6), without(7)
  return {
    title = 'umask',
    short = 'files ' .. files .. ', folders ' .. folders,
    rows = {
      { 'new files', files .. ', ' .. to_letters(files) },
      { 'new folders', folders .. ', ' .. to_letters(folders) },
    },
  }
end

local rwx = '[r-][w-][xsS-][r-][w-][xsS-][r-][w-][xtT-]'
local sure = {
  '%f[%w]0o?[0-7][0-7][0-7]%f[%W]',
  '%f[%w]0o?[0-7][0-7][0-7][0-7]%f[%W]',
  '%f[%w-][-dlbcps]' .. rwx .. '%f[^%w-]',
  '%f[%w-]' .. rwx .. '%f[^%w-]',
}
local unsure = {
  '%f[%w]%d%d%d%f[%W]',
  '%f[%w][0-7][0-7][0-7][0-7]%f[%W]',
  '%f[%w]%d%d%d%d%d%d?%f[%W]',
}
local find_sure = util.patterns(unpack(sure))
local find_any = util.patterns(unpack(vim.list_extend(vim.deepcopy(sure), unsure)))
local words = {
  'chmod', 'umask', 'modes?%f[%A]', 'perms?%f[%A]', 'permission', 'install %-', 'mkdir %-',
  '^index %x+%.%.', '^%d%d%d%d%d%d [%l ]*%x+', -- git diff, git ls-tree and git ls-files
}

-- json and kubernetes write 0644 as 420
local decimal = {
  ['384'] = '0600', ['416'] = '0640', ['420'] = '0644', ['432'] = '0660', ['436'] = '0664', ['438'] = '0666',
  ['448'] = '0700', ['488'] = '0750', ['493'] = '0755', ['504'] = '0770', ['509'] = '0775', ['511'] = '0777',
}
local function from_decimal(text, before)
  if before:find('defaultmode["\']?%s*[:=]%s*$') then
    return text:find('^[1-5]%d%d$') and tonumber(text) < 512 and ('%04o'):format(tonumber(text)) or nil
  end
  return before:find('mode["\']?%s*[:=]%s*$') and decimal[text] or nil
end

-- one part of u+rwx,go-w
local function change(text)
  local who, sign, what = text:match('^([ugoa]*)([-+=])([rwxXst]*)$')
  if not who or what == '' and sign ~= '=' then
    return
  end
  local usual = who == '' and what:find('w') and sign == '+'
  local people = {}
  people[#people + 1] = (usual or who:find('u')) and 'the owner' or nil
  people[#people + 1] = who:find('g') and 'the group' or nil
  people[#people + 1] = who:find('o') and 'others' or nil
  local all = who == '' and not usual or who:find('a') or #people == 3
  local names = all and 'everyone' or table.concat(people, ' and ')
  local can, rows = {}, {}
  for _, right in ipairs({ { 'r', 'read' }, { 'w', 'write' }, { 'x', 'run it' }, { 'X', 'enter folders' } }) do
    can[#can + 1] = what:find(right[1]) and right[2] or nil
  end
  local list = table.concat(can, ', '):gsub(', ([^,]+)$', sign == '-' and ' or %1' or ' and %1')
  if sign == '=' then
    rows[1] = #can == 3 and what:find('x') and names .. ' can do everything' or #can == 0 and (all and 'nobody can do anything' or names .. " can't do anything") or names .. ' can only ' .. list
  elseif #can > 0 then
    rows[1] = sign == '+' and names .. ' can ' .. list .. ' too' or all and 'nobody can ' .. list .. ' anymore' or names .. " can't " .. list .. ' anymore'
  end
  local on = sign ~= '-'
  if what:find('s') and who:find('u') then
    rows[#rows + 1] = on and 'runs as its owner' or "doesn't run as its owner anymore"
  elseif what:find('s') and who:find('g') then
    rows[#rows + 1] = on and 'runs as its group. new files in a folder get that group' or "doesn't run as its group anymore. new files in a folder don't get it either"
  end
  if what:find('t') then
    rows[#rows + 1] = on and 'files inside can only be deleted by their owner' or 'others can delete files inside again'
  end
  return #rows > 0 and table.concat(rows, '. ') or nil, usual, what:find('X')
end

-- +x, u+rwx,go-w and a=rX
local function changes(text)
  local rows, careful, folders = {}, nil, nil
  for part in text:gmatch('[^,]+') do
    local means, usual, enter = change(part)
    if not means then
      return
    end
    rows[#rows + 1] = { part, means }
    careful, folders = careful or usual, folders or enter
  end
  if #rows == 0 then
    return
  end
  if #rows == 1 then
    rows[1][1] = 'means'
  end
  rows[#rows + 1] = folders and { 'X', 'only counts for folders and files that somebody can run already' } or nil
  rows[#rows + 1] = careful and { 'careful', 'without u, g, o or a it only gives what the umask allows. a+w is for everyone' } or nil
  return { title = 'file mode', rows = rows, rank = 1 }
end

-- where the first one after a chmod is
local function find_change(line, init)
  for from in line:gmatch('chmod()%f[%W]') do
    for s, e in line:match('^[^;|&]*', from):gmatch('%f[^%s"\'`=]()[ugoa]*[-+=][rwxXst,ugoa=+-]*()%f[%s"\'`,)%]}%z]') do
      s, e = from + s - 1, from + e - 2
      if s >= init and changes(line:sub(s, e)) then
        return s, e
      end
    end
  end
end

---@class whatis.Mode
---@field letters string
---@field special integer setuid, setgid and sticky
---@field type? string

-- drwxr-xr-x, 0755 or the 33188 node prints
---@return whatis.Mode?
local function read(text, ctx)
  local letters = text:match('^[-dlbcps]?(' .. rwx .. ')$')
  if letters then
    return letters:find('%a') and {
      letters = letters,
      special = (letters:find('^[sS]', 3) and 4 or 0) + (letters:find('^[sS]', 6) and 2 or 0) + (letters:find('^[tT]', 9) and 1 or 0),
      type = #text == 10 and types[text:sub(1, 1)] or nil,
    } or nil
  end
  local type
  local n = text:match('^[1-9]%d%d%d%d$')
  if n then
    type = type_bits[floor(n / 4096)]
    if not type then
      return
    end
    text = ('%04o'):format(n % 4096)
  end
  local special, o, g, a = text:match('^0?o?([0-7]?)([0-7])([0-7])([0-7])$')
  if not o then
    return
  end
  -- 755 and 600 look like modes, but 404 and 137 need a better reason
  local usual = o >= '4' and o >= g and g >= a
  local said = not ctx.asked and util.mentions(ctx, words) and (text:find('^0') or ctx.lower:find('chmod', 1, true))
  if not usual and not said then
    return
  end
  return { letters = to_letters(o .. g .. a), special = tonumber(special) or 0, type = type }
end

local mode = {
  name = 'mode',
  find = function(line, init, ctx)
    if not util.mentions(ctx, words) then
      return find_sure(line, init)
    end
    local s, e = find_any(line, init)
    local _, _, from, to = line:find('%-%a*m()[0-7][0-7][0-7][0-7]?()%f[%W]', init) -- install -Dm755
    if from and (not s or from < s) then
      s, e = from, to - 1
    end
    from, to = find_change(line, init)
    if from and (not s or from < s) then
      return from, to
    end
    return s, e
  end,
  explain = function(text, ctx, s)
    if git[text] then
      return { title = 'git file mode', short = git[text], rows = { { 'means', git[text] } }, rank = ctx.asked and 3 or 1 }
    end
    if text:find('^[ugoa]*[-+=]') and not text:find('^[-dlbcps]?' .. rwx .. '$') then
      return changes(text)
    end
    local before = ctx.lower:sub(math.max(s - 16, 1), s - 1)
    local octal_mode = from_decimal(text, before)
    local mask = text:match('^0?o?0?([0-7][0-7][0-7])$')
    if mask and (before:find('umask%W*$') or (ctx.asked and mask:find('^0'))) then
      return umask(mask)
    elseif before:find('[+#-]$') or before:find('%d:$') then
      return -- the +0200 of a time zone, an issue like #532, or a time like 20261222:0640
    end
    local m = read(octal_mode or text, ctx)
    if not m then
      return
    end
    local octal = m.special .. to_digits(m.letters)
    local other = text:find('%a') and not text:find('^0o') and octal or with_special(m.letters, m.special)
    local rows = { { 'same as', octal_mode and octal_mode .. ', ' .. other or other } }
    if m.type then
      table.insert(rows, 1, { 'type', m.type })
    end
    local folder = m.type == 'folder'
    vim.list_extend(rows, permissions(m.letters, folder and 'enter' or 'run'))
    if has(m.special, 4) and not folder then
      rows[#rows + 1] = { 'setuid', 'runs as its owner' }
    end
    if has(m.special, 2) then
      rows[#rows + 1] = { 'setgid', folder and 'new files inside get its group' or 'runs as its group' }
    end
    if has(m.special, 1) then
      rows[#rows + 1] = { 'sticky', 'files inside can only be deleted by their owner' }
    end
    -- 755 and 0o755 could be plain numbers too, so when asked show both
    return { title = 'file mode', short = other, rows = rows, rank = ctx.asked and text:find('^0?[1-9o]') and 3 or 1 }
  end,
}

local find_range = util.patterns('[%^~]v?%d+[%w.*+-]*', '~[>=]%s?v?%d+[%w.*+-]*')

local version = {
  name = 'version range',
  find = function(line, init)
    local s, e = find_range(line, init)
    while s and s > 1 and line:find('^[%w)%]]', s - 1) do -- HEAD~2 and x^2
      s, e = find_range(line, e + 1)
    end
    return s, e
  end,
  explain = function(text, ctx, s, e)
    local op, rest = text:match('^([%^~][>=]?)%s?v?(.*)$')
    local core, tag = rest:match('^([%d.xX*]+)(.*)$')
    local n = {}
    for part in (core .. '.'):gmatch('([^.]*)%.') do
      if part:find('^%d+$') then
        n[#n + 1] = tonumber(part)
      elseif part:find('^[xX*]$') and #n > 0 then
        break
      else
        return
      end
    end
    local count = #n
    if count > 3 then
      return
    end
    -- "~200 users", "~1.5 gb" and x ~= 0 in lua are more likely unless something else says it's a version
    local quoted = ctx.line:find('^["\'@]', s - 1) and ctx.line:find('^%s*["\'|,]', e + 1)
    local listed = quoted and (count > 1 or ctx.path:find('%.json$') or ctx.path:find('%.toml$') or ctx.path:find('%.ya?ml$'))
    if not ctx.asked and ((#op == 1 and count < 3 and not listed) or (op == '~=' and (count < 2 or ctx.ft == 'lua'))) then
      return
    end
    local a, b, c = n[1], n[2] or 0, n[3] or 0
    local top
    if op == '^' then
      if a > 0 or count == 1 then
        top = { a + 1, 0, 0 }
      elseif b > 0 or count == 2 then
        top = { 0, b + 1, 0 }
      else
        top = { 0, 0, c + 1 }
      end
    elseif count == 1 or (count == 2 and (op ~= '~' or ctx.path:find('composer%.json$'))) then
      -- ruby, terraform, python and composer read 1.2 as "below 2", npm and cargo as "below 1.3"
      top = { a + 1, 0, 0 }
    else
      top = { a, b + 1, 0 }
    end
    local low = ('%d.%d.%d%s'):format(a, b, c, tag:match('^%-[%w.-]+') or '')
    local high = ('%d.%d.%d'):format(unpack(top))
    return {
      title = 'version range',
      short = '>=' .. low .. ' <' .. high,
      rows = { { 'allows', low .. ' and up, below ' .. high } },
    }
  end,
}

-- how files start, for the ones that aren't in the list of numbers
local starts = {
  ['424d'] = 'a bmp image', ['00000100'] = 'an ico, the icon of a windows program or website',
  ['38425053'] = 'a photoshop file', ['0000000c6a502020'] = 'a jpeg 2000 image', ['ff0a'] = 'a jpeg xl image',
  ['255021'] = 'a postscript file', ['494433'] = 'an mp3 with its title and artist', ['fffb'] = 'an mp3',
  ['fff1'] = 'aac sound', ['fff9'] = 'aac sound', ['4d546864'] = 'a midi file', ['000001ba'] = 'an mpeg video',
  ['464c56'] = 'a flash video', ['425a68'] = 'a bzip2 file', ['4c5a4950'] = 'an lzip file', ['5d00008000'] = 'an lzma file',
  ['4d534346'] = 'a windows cab file', ['7801'] = 'zlib data', ['785e'] = 'zlib data', ['789c'] = 'zlib data',
  ['78da'] = 'zlib data', ['213c617263683e'] = 'an ar archive, like a .deb or .a file', ['edabeedb'] = 'an rpm package',
  ['78617221'] = 'a xar archive, like a mac .pkg', ['62706c697374'] = 'a binary plist from a mac or iphone',
  ['7b5c727466'] = 'an rtf document', ['3c3f786d6c'] = 'an xml file', ['2321'] = 'a script',
  ['efbbbf'] = 'utf-8 text with a byte order mark', ['fffe'] = 'utf-16 text (little endian)',
  ['feff'] = 'utf-16 text (big endian)', ['2d2d2d2d2d424547494e'] = 'a key or certificate (pem)',
  ['3082'] = 'a certificate or key (der)', ['0001000000'] = 'a ttf font', ['74746366'] = 'a collection of fonts',
  ['514649fb'] = 'a qcow2 disk image for qemu', ['4b444d56'] = 'a vmdk disk image for vmware',
  ['7668647866696c65'] = 'a vhdx disk image for hyper-v', ['4c554b53babe'] = 'an encrypted linux disk (luks)',
  ['68737173'] = 'a squashfs image, like a snap', ['53514c69746520666f726d61742033'] = 'an sqlite database',
  ['50415231'] = 'a parquet file', ['4f626a01'] = 'an avro file', ['4f5243'] = 'an orc file',
  ['894844460d0a1a0a'] = 'an hdf5 file', ['934e554d5059'] = 'a numpy array',
  ['47475546'] = 'a gguf file, a language model for llama.cpp', ['8002'] = 'a python pickle', ['8003'] = 'a python pickle',
  ['8004'] = 'a python pickle', ['8005'] = 'a python pickle', ['5041434b'] = 'a git pack', ['44495243'] = "git's index",
  ['1b4c7561'] = 'compiled lua', ['1b4c4a'] = 'compiled luajit', ['4c000000011402'] = 'a windows shortcut (.lnk)',
  ['456c6646696c65'] = 'a windows event log (.evtx)', ['72656766'] = 'a part of the windows registry',
}

local first
local function signature(bytes)
  if not first then
    first = vim.deepcopy(starts)
    for numbers, words in pairs(require('whatis.constants')) do
      local what = words:match('the first bytes of (.*)')
      for number in (what and numbers or ''):gmatch('0x(%x+)') do
        local plain, other = what:gsub(', read in the other byte order$', '')
        first[number] = first[number] or plain
        if other > 0 then
          local back = ''
          for byte in number:gmatch('%x%x') do
            back = byte .. back
          end
          first[back] = first[back] or plain
        end
      end
    end
  end
  for size = math.min(#bytes, 30), 4, -1 do
    if first[bytes:sub(1, size)] then
      return first[bytes:sub(1, size)]
    end
  end
  if bytes:find('^%x%x%x%x%x%x%x%x66747970') then
    return 'an mp4, mov, heic or avif file'
  end
end

-- the first line of xxd and hexdump -C, or just the bytes
local bytes = {
  name = 'file type',
  find = function(line, init, ctx)
    if init > 1 then
      return
    end
    local s = line:match('^0000+:?  ?()%x%x ?%x%x ?%x%x')
    if s then
      return s, (line:find('  ', s, true) or #line + 1) - 1
    elseif ctx.asked and (line:find('^%x%x[ :]%x%x[%x :]*$') or line:find('^%x+$') and line:find('%a')) then
      return 1, #line
    end
  end,
  explain = function(text)
    local digits = text:gsub('[ :]', ''):lower()
    local words = #digits >= 4 and digits:find('^%x+$') and signature(digits)
    return words and { title = 'file type', short = words, rows = { { 'starts like', words } } }
  end,
}

-- macs write down where a file came from: 0081;66b2c3d4;Google\x20Chrome;
local download = {
  name = 'downloaded file',
  rank = 0,
  find = util.patterns('%f[%w]%x%x%x%x;%x%x%x%x%x%x%x%x;[^;]*;[%x-]*'),
  explain = function(text, ctx)
    local time, app = text:match('^%x+;(%x+);([^;]*)')
    app = app:gsub('\\x(%x%x)', function(digits)
      return string.char(tonumber(digits, 16))
    end)
    local t = tonumber(time, 16)
    local rows = util.moment(t, ctx)
    if app ~= '' then
      table.insert(rows, 1, { 'with', app })
    end
    return { title = 'downloaded file', short = util.short_time(t, ctx), rows = rows }
  end,
}

-- what macs remember about a file, xattr and ls -l@ show it
local marks = {
  ['com.apple.quarantine'] = 'the file was downloaded, so macos asks before opening it for the first time',
  ['com.apple.provenance'] = 'macos remembers which app made the file. it can stay',
  ['com.apple.macl'] = 'which sandboxed apps may open the file',
  ['com.apple.FinderInfo'] = "the file's color in finder, and whether its ending is hidden",
  ['com.apple.ResourceFork'] = 'the second half of files from older macs, today mostly icons',
  ['com.apple.TextEncoding'] = 'the encoding of the text in it',
  ['com.apple.lastuseddate#PS'] = 'when the file was last opened',
  ['com.apple.rootless'] = "macos protects the file, not even root can change it (system integrity protection)",
  ['com.apple.decmpfs'] = 'the file system keeps the file compressed',
  ['com.apple.metadata:kMDItemWhereFroms'] = 'the urls the file was downloaded from',
  ['com.apple.metadata:_kMDItemUserTags'] = "the file's tags in finder",
}
local mark = {
  name = 'file attribute',
  rank = 0,
  find = util.patterns('%f[%w]com%.apple%.metadata:_?kMDItem%a+', '%f[%w]com%.apple%.[%w#]+%f[^%w._-]'),
  explain = function(text)
    local words = marks[text]
    return words and { title = 'file attribute on macs', short = words, rows = { { 'means', words } } } or nil
  end,
}

---@type whatis.Kind[]
return { mode, version, bytes, download, mark }
