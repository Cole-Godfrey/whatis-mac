-- finds the lines in a neovim config that do nothing, because neovim does the same without them. it only reads the lines
local calls = require('whatis.calls')
local settings = require('whatis.settings')
local util = require('whatis.util')

local M = {}

---@class whatis.Idle
---@field row integer starts at 1
---@field s integer
---@field e integer
---@field text string why it does nothing
---@field all? whatis.Idle[] every place in the file, if this is only the first one
---@field fix? string what does what it was meant to do

---@param words string
local function set(words)
  local out = {}
  for word in words:gmatch('%S+') do
    out[word] = true
  end
  return out
end

-- neovim takes these, but nothing happens
local ignored = set('compatible maxcombine secure')
-- options made of letters, and the lists where the order means something
local flags = set('breakat concealcursor cpoptions formatoptions guioptions mouse shortmess whichwrap')
local ordered = set('cdpath cinkeys cinwords comments complete dictionary fileencodings foldmarker indentkeys isident iskeyword isprint path spellfile spelllang suffixes suffixesadd tags thesaurus wildmode')

-- what a file calls vim.opt, vim.g and so on, like in local g, opt = vim.g, vim.opt
---@param lines string[]
---@return table<string, string>
local function aliases(lines)
  local names = {}
  for _, line in ipairs(lines) do
    local new, from = line:match('^%s*local%s+([%w_,%s]-)%s*=%s*(vim%.[%w_.,%s]+)$')
    if new then
      local old = vim.split(vim.trim(from), '%s*,%s*')
      for i, name in ipairs(vim.split(new, '%s*,%s*')) do
        names[name] = old[i]
      end
    end
  end
  return names
end

-- variables that only older versions looked at
local unread = {
  python_host_prog = 'python 2 is gone, so neovim never reads this',
  loaded_python_provider = 'python 2 is gone, so neovim never reads this',
  do_filetype_lua = 'neovim never reads this, filetype.lua is always on',
}

-- things other than options that neovim does on its own, or that nothing reads anymore
---@param line string
---@param off table<string, true> what the config turns off somewhere
---@param names? table<string, string> what a lua file calls vim.g and so on
---@return string?
local function other(line, off, names)
  local lua = names ~= nil
  local scope, name = line:match('^%s*([%a_][%w_.]*)%.([%w_]+)%s*=')
  if not names then
    name = line:match('^%s*let%s+g:([%w_]+)%s*=')
  elseif (names[scope] or scope) ~= 'vim.g' then
    name = nil
  end
  if name == 'mapleader' or name == 'maplocalleader' then
    return line:find('=%s*["\']\\\\?["\']') and "it's a backslash anyway" or nil
  elseif name then
    return unread[name] or name == 'editorconfig' and line:find('=%s*true%f[^%w_]') and 'neovim does this anyway' or nil
  elseif lua and line:find('^%s*vim%.scriptencoding%s*=') then
    return 'nothing reads this'
  elseif line:find('^%s*let%s+%$NVIM_TUI_ENABLE_%u+_%u+%s*=') or line:find('^%s*vim%.env%.NVIM_TUI_ENABLE_%u+_%u+%s*=') then
    return 'neovim never reads this anymore'
  elseif line:find('^%s*nn?o?r?e?m?a?p?%s+Y%s+y%$%s*$') or lua and line:find('[%s%(]["\']n["\']%s*,%s*["\']Y["\']%s*,%s*["\']y%$["\']') then
    return 'neovim does this anyway'
  end
  local word, rest = line:match('^%s*:?(%a+)%s+(.-)%s*$')
  if lua then
    word, rest = line:match('^%s*vim%.cmd[%s%(]*["\'%[]+%s*(%a+)%s+([%a%s]-)%s*["\'%]]+%s*%)?%s*$')
  end
  if word == 'syntax' or word == 'syn' then
    return (rest == 'on' or rest == 'enable') and not off.syntax and 'neovim turns this on by itself' or nil
  elseif word == 'filetype' or word == 'filet' then
    local on = rest:gsub('plugin', ''):gsub('indent', ''):gsub('%s', '') == 'on'
    return on and not off.filetype and 'neovim turns this on by itself' or nil
  elseif word == 'scriptencoding' or word == 'scripte' then
    return rest:lower():find('^utf%-?8$') and 'neovim takes every script as utf-8 anyway' or nil
  end
end

---@param name string
---@param text string
---@return string[]
---@return table<string, true>
local function items(name, text)
  local list, has = {}, {}
  for item in text:gmatch(flags[name] and '[^,]' or '[^,]+') do
    list[#list + 1], has[item] = item, true
  end
  return list, has
end

local function same(name, a, b)
  if a == b or type(a) ~= 'string' or type(b) ~= 'string' then
    return a == b
  elseif ordered[name] or not flags[name] and not (a:find(',') and b:find(',')) then
    return false
  end
  local one, in_one = items(name, a)
  local two, in_two = items(name, b)
  for _, item in ipairs(one) do
    if not in_two[item] then
      return false
    end
  end
  for _, item in ipairs(two) do
    if not in_one[item] then
      return false
    end
  end
  return true
end

-- newer versions take these out one by one
local one_by_one = set('diffopt listchars fillchars wildmode')
-- where += isn't for one more word
local no_list = { [''] = true, plain = true, width = true, bar = true, chars = true }
local fixed = set('debug isprint mousescroll spellsuggest')
local adds = { ['+='] = true, ['^='] = true, [':append'] = true, [':prepend'] = true, ['+'] = true, ['^'] = true }
local removes = { ['-='] = true, [':remove'] = true, ['-'] = true }

-- what an option is after a line
---@param setting whatis.Setting
---@param old boolean|number|string what it was before
---@param lua boolean
---@return boolean|number|string|nil new nothing if that can't be known
---@return string? why it does nothing, if that isn't clear
local function change(setting, old, lua)
  local name, op, value, parts = setting.option.name, setting.op, setting.value, setting.parts
  if setting.chain then
    return
  elseif type(old) == 'boolean' then
    if op == 'no' then
      return false
    elseif op == '' and not lua then
      return true
    elseif op == '=' and lua and value == 'true' then
      return true
    elseif op == '=' and (lua and value == 'false' or not lua and value == '0') then
      return false
    end
    return
  elseif not value then
    return
  elseif type(old) == 'number' then
    local n = tonumber(value)
    return n and (op == '=' and n or op == '+=' and old + n or op == '-=' and old - n) or nil
  end
  if parts and parts.pairs then
    local list = {}
    for _, pair in ipairs(parts.pairs) do
      list[#list + 1] = pair[1] .. ':' .. pair[2]
    end
    value = table.concat(list, ',')
  elseif parts and flags[name] and not parts.keyed and not removes[op] then
    return -- { 'a', 'b' } means something else before 0.13
  end
  if op == '=' then
    return name == 'backspace' and value == '2' and 'indent,eol,start' or value
  end
  local list = items(name, value)
  if #list == 0 or no_list[setting.option.sort] or fixed[name] then
    return
  end
  local now, has = items(name, old)
  local between = flags[name] and '' or ','
  if adds[op] then
    for _, item in ipairs(list) do
      if not has[item] then
        now[#now + 1], has[item] = item, true
      end
    end
    return table.concat(now, between), "it's in there anyway"
  elseif removes[op] then
    local gone = {}
    for _, item in ipairs(list) do
      gone[item] = has[item]
    end
    if not next(gone) then
      return old, "it isn't in there anyway"
    elseif #list > 1 and not parts then
      if one_by_one[name] or not flags[name] and value:find(':') or flags[name] and value:find(',') then
        return
      elseif not (between .. old .. between):find(between .. value .. between, 1, true) then
        return old, "takes nothing out, because these aren't next to each other in there"
      elseif lua then
        return -- it depends on the version
      end
    end
    local left = {}
    for _, item in ipairs(now) do
      left[#left + 1] = not gone[item] and item or nil
    end
    return table.concat(left, between)
  end
end

---@class whatis.Direct a setting that runs when neovim starts
---@field row integer
---@field s integer
---@field e integer
---@field setting whatis.Setting
---@field lua boolean
---@field sure boolean it isn't in an if, and it's for all buffers and windows

local commands = { se = true, set = true, setg = true, setglobal = true }

-- :set and let &x in a line of vim script
---@param add fun(s: integer, e: integer, setting: whatis.Setting)
local function in_vim(line, start, last, add)
  local s, word, i = line:match('^%s*:?()(%l+)%s+()', start)
  while word and commands[word] and i <= last do
    local list, _, e = settings.arguments(line, i, last)
    for _, setting in ipairs(list) do
      local from = setting.op == 'no' and setting.name.s - 2 or setting.name.s
      add(#list == 1 and s or line:sub(from, from + 1) == 'no' and from or setting.name.s, setting.e, setting)
    end
    s, word, i = line:match('^%s*|%s*:?()(%l+)%s+()', e + 1)
  end
  local at, name, op, next = line:match('^%s*:?()let%s+&g?:?([%w_]+)%s*([-+.]?=)()', start)
  local option = name and settings.get(name)
  if option then
    local value = settings.values(line, next, { s = at, e = next - 1 }, option, op, true)[1]
    add(at, value.at and math.min(value.at.e, last) or last, value)
  end
end

-- the ones that set an option everywhere, and the ones that only set a part of it
local scopes = {
  ['vim.opt'] = 'all', ['vim.o'] = 'all', ['vim.wo'] = 'all', ['vim.go'] = 'part', ['vim.opt_global'] = 'part', ['vim.bo'] = 'part', ['vim.opt_local'] = 'part',
}

-- vim.opt.x = 1 and opt.x:append('a') at the start of a line
---@param names table<string, string> what the file calls vim.opt
---@param add fun(s: integer, e: integer, setting: whatis.Setting, part?: boolean)
local function in_lua(line, names, add)
  local i = 1
  while true do
    local s, scope, at, name, next = line:match('^()([%a_][%w_.]*)%.()([%l]+)()', i)
    local option = scope and names[scope] and settings.get(name)
    if not option then
      return
    end
    local range, e = { s = at, e = next - 1 }, #line
    local how, open = line:match('^%s*(:%l+)%s*%(?()', next)
    local value = how and (adds[how] or removes[how]) and open or line:match('^%s*=()[^=]', next)
    if value then
      local list = settings.values(line, value, range, option, how or '=')
      local setting = list[#list]
      e = setting.at and (line:match('^%s*%)()', setting.at.e + 1) or setting.at.e + 1) - 1 or #line
      local rest = line:match('^%s*()', e + 1)
      if #list > 1 or not setting.at or rest <= #line and not line:find('^;', rest) and not line:find('^%-%-', rest) then
        setting = { option = option, op = '', name = range } -- it depends on something else
      end
      add(s, e, setting, names[scope] == 'part')
    end
    i = line:match('^%s*;%s*()', e + 1)
    if not i then
      return
    end
  end
end

-- everything a file sets when neovim starts, and nothing from functions, mappings and autocommands
---@param lines string[]
---@param lua boolean
---@param code string[] the lines without what's in strings and comments
---@return whatis.Direct[]
---@return table<integer, true> rows of vim script in a lua file
local function direct(lines, lua, code)
  local list, vim_rows = {}, {} ---@type whatis.Direct[], table<integer, true>
  local names = vim.tbl_extend('force', {}, scopes)
  for name, what in pairs(aliases(lines)) do
    names[name] = scopes[what]
  end
  local text = table.concat(lines, '\n')
  local inside, nested = nil, 0 ---@type string?, integer
  local functions = 0
  local ifs = {} ---@type boolean[] whether each open if is only for vim
  local has_nvim = {} ---@type boolean[]
  local for_vim = false
  for row, line in ipairs(lines) do
    local function add_as(is_lua)
      return function(s, e, setting, part)
        list[#list + 1] = not for_vim and { row = row, s = s, e = e, setting = setting, lua = is_lua, sure = #ifs == 0 and not part } or nil
      end
    end
    if #line > 1000 or lua and inside ~= 'vim' and code[row]:find('^%s*$') then
      line = ''
    end
    if inside == 'vim' and lua and line:find('%]=*%]') then
      in_vim(line, 1, line:find('%]=*%]') - 1, add_as(false))
      inside, functions, ifs, for_vim = nil, 0, {}, false
    elseif inside == 'lua' and (line:find('^%s*EOF%s*$') or line:find('^%s*END%s*$') or line == '.') then
      inside = nil
    elseif inside == 'table' then
      nested = nested + select(2, line:gsub('{', '')) - select(2, line:gsub('}', ''))
      if nested <= 0 then
        inside = nil
      elseif nested == 1 then
        local s, name, next = line:match('^%s+()(%l+)%s*=%s*()')
        local option = name and settings.get(name)
        if option then
          local value = settings.values(line, next, { s = s, e = s + #name - 1 }, option, '=')[1]
          local rest = value.at and line:sub(value.at.e + 1) or 'x'
          add_as(true)(s, value.at and value.at.e or #line, (rest:find('^%s*,?%s*$') or rest:find('^%s*,?%s*%-%-')) and value or { option = option, op = '', name = value.name })
        end
      end
    elseif lua and inside ~= 'vim' or inside == 'lua' then
      local cmd = line:match('^vim%.cmd%s*%(?%s*["\'](.*)["\']%s*%)?%s*;?%s*$') or line:match('^vim%.cmd%s*%(?%s*%[=*%[(.-)%]=*%]')
      local list_name = line:match('^local%s+([%w_]+)%s*=%s*{%s*$')
      if cmd then
        local at = assert(line:find(cmd, 1, true))
        in_vim(line, at, at + #cmd - 1, add_as(false))
      elseif line:find('^vim%.cmd%s*%(?%s*%[=*%[') then
        inside = 'vim'
      elseif list_name and text:find('pairs%(' .. list_name .. '%)') and text:find('vim%.[%w_]+%[[%w_]+%]%s*=') or line:find('^for%s+[%w_]+%s*,%s*[%w_]+%s+in%s+pairs%(%s*{%s*$') and text:find('vim%.[%w_]+%[[%w_]+%]%s*=') then
        inside, nested = 'table', 1
      else
        in_lua(line, names, add_as(true))
      end
    else
      vim_rows[row] = lua and functions == 0 or nil
      local word = line:match('^%s*:?(%l+)') or ''
      if word:find('^fun?c?t?i?o?n?$') and #word > 1 or word == 'def' then
        functions = functions + 1
      elseif word:find('^endfu') or word == 'endf' or word == 'enddef' then
        functions = math.max(functions - 1, 0)
      elseif word == 'if' then
        ifs[#ifs + 1] = not line:find('|%s*endif') and line:find('!%s*has%(["\']nvim') ~= nil or nil
        has_nvim[#ifs] = line:find('^%s*if%s+has%(["\']nvim') ~= nil
      elseif word == 'else' and #ifs > 0 then
        ifs[#ifs] = has_nvim[#ifs]
      elseif word == 'endif' or word == 'en' then
        ifs[#ifs] = nil
      elseif word == 'lua' and line:find('<<') then
        inside = 'lua'
      end
      for_vim = vim.list_contains(ifs, true)
      if functions == 0 and not word:find('^end') then
        in_vim(line, 1, #line, add_as(false))
      end
    end
  end
  return list, vim_rows
end

-- what lazyvim, astronvim, nvchad, lunarvim and mini.basics change, so a line can be there to undo it
local bases = { 'LazyVim', 'lazyvim', 'AstroNvim', 'astronvim', 'NvChad', 'nvchad', 'LunarVim', 'lvim%.', 'mini%.basics' }
local theirs = set([[
  autoread autowrite backspace breakindent clipboard cmdheight completeopt conceallevel confirm copyindent cursorline
  cursorlineopt diffopt expandtab fillchars foldexpr foldlevel foldmethod foldtext formatexpr formatoptions ignorecase
  infercase jumpoptions laststatus linebreak list listchars mouse number numberwidth preserveindent pumblend pumheight
  relativenumber ruler scrolloff sessionoptions shiftround shiftwidth shortmess showcmd showmode showtabline
  sidescrolloff signcolumn smartcase smartindent smoothscroll softtabstop spelllang splitbelow splitkeep splitright
  statuscolumn swapfile tabclose tabstop timeoutlen title titlestring undofile undolevels updatetime virtualedit
  whichwrap wildmode winblend winborder winminwidth wrap writebackup
]])
local diagnostics = { underline = 'true', signs = 'true', update_in_insert = 'false', severity_sort = 'false', virtual_lines = 'false' }

local skipped = set('ftplugin syntax colors autoload pack plugged test tests spec snippets ftdetect indent queries')

---@param path string
function M.is_config(path)
  for part in path:gmatch('([^/\\]+)[/\\]') do
    if skipped[part] then
      return false
    end
  end
  return path:find('%.lua$') ~= nil or path:find('%.vim$') ~= nil or path:find('nvimrc$') ~= nil
end

-- the folder of the neovim config that a file is part of
---@param path string
---@param own? string where neovim's own config is
---@return string?
function M.root(path, own)
  if own and M.is_config(path:sub(#own + 2)) and path:sub(1, #own + 1) == own .. '/' then
    return own
  end
  local root
  local folder = path:gsub('\\', '/'):match('^(.*)/')
  while folder and folder ~= '' do
    local inside = path:sub(#folder + 2)
    if folder:find('n?vim') and not (folder .. '/'):find('/lua/') and M.is_config(inside) and (vim.uv.fs_stat(folder .. '/init.lua') or vim.uv.fs_stat(folder .. '/init.vim')) then
      root = folder
    end
    folder = folder:match('^(.*)/')
  end
  return root
end

---@param path string
---@return string[]?
function M.lines(path)
  local file = io.open(path, 'rb')
  local text = file and file:read('*a')
  if file then
    file:close()
  end
  return text and #text < 5e5 and vim.split(text, '\r?\n') or nil
end

-- all files of a config
---@param folder string
---@return { path: string, lines: string[] }[]
function M.files(folder)
  local files = {}
  local function walk(inside, depth)
    for name in vim.fs.dir(folder .. '/' .. inside) do
      local path = inside .. name
      local stat = not name:find('^%.') and vim.uv.fs_stat(folder .. '/' .. path)
      if stat and stat.type == 'directory' then
        if not skipped[name] and name ~= 'node_modules' and depth < 10 then
          walk(path .. '/', depth + 1)
        end
      elseif stat and M.is_config(path) then
        local lines = M.lines(folder .. '/' .. path)
        files[#files + 1] = lines and { path = folder .. '/' .. path, lines = lines } or nil
      end
    end
  end
  walk('', 0)
  table.sort(files, function(a, b)
    return a.path < b.path
  end)
  return files
end

-- options that change something else than what they seem to
---@param setting whatis.Setting
---@return string?
---@return string? fix
local function special(setting)
  local name, value = setting.option.name, setting.op == '=' and setting.value and setting.value:lower() or ''
  if name:find('^t_') or ignored[name] and setting.op ~= '' and value ~= 'true' then
    return 'neovim ignores this option'
  elseif name == 'fileencoding' and value:find('^utf%-?8$') then
    return 'new files are utf-8 anyway'
  elseif name == 'syntax' and (value == 'on' or value == 'enable' or value == 'true') then
    return 'this is only for one buffer. neovim turns highlighting on by itself'
  elseif name == 'syntax' and value == 'off' then
    return "this is only for one buffer. it takes vim.cmd('syntax off')", "vim.cmd('syntax off')"
  elseif name == 'filetype' and (value == 'on' or value:find('plugin') or value:find('indent')) then
    return 'this is only for one buffer. neovim turns file types on by itself'
  end
end

local known ---@type table<string, boolean|number|string>?

-- r and o of formatoptions let a comment go on in the next line. most file types add them, so nothing that runs before can take them out
---@param setting whatis.Setting
---@param lua boolean
local function remove_later(setting, lua)
  local letters = {}
  for letter in setting.value:gmatch('%l') do
    letters[#letters + 1] = lua and '"' .. letter .. '"' or 'formatoptions-=' .. letter
  end
  if not lua then
    return 'autocmd FileType * setlocal ' .. table.concat(letters, ' ')
  end
  return ('vim.api.nvim_create_autocmd("FileType", {\n  callback = function()\n    vim.opt_local.formatoptions:remove({ %s })\n  end,\n})'):format(table.concat(letters, ', '))
end

-- what neovim sets on its own. if the one that runs this disagrees about an option, it's better to say nothing about it
local function defaults()
  if not known then
    known = {}
    local info = vim.api.nvim_get_option_info2
    for name, default in pairs(require('whatis.defaults')) do
      local ok, now = pcall(info or function() end, name, {})
      if not info or ok and now.default == default then
        known[name] = default
      end
    end
  end
  return known
end

---@class whatis.Facts one file of a config, and what it says about the others
---@field path string
---@field lines string[]
---@field code string the file without what's in strings and comments
---@field direct whatis.Direct[]
---@field vim_rows table<integer, true>
---@field based boolean whether it uses one of the bases
---@field changes table<string, true> options that it sets to something else than the default
---@field shows table<string, true> what vim.diagnostic.config gets that isn't the default
---@field off table<string, true> whether it turns file types or syntax off, or formatoptions in an autocommand

---@param path string
---@param lines string[]
---@return whatis.Facts
function M.read(path, lines)
  local text, lua = table.concat(lines, '\n'), path:find('%.lua$') ~= nil
  local code = lua and calls.code(text) or text
  local list, vim_rows = direct(lines, lua, vim.split(code, '\n', { plain = true }))
  local file = { path = path, lines = lines, code = code, direct = list, vim_rows = vim_rows, based = false, changes = {}, shows = {}, off = {} }
  file.off.syntax = text:find('%f[%a]syn%a*%s+off') and true or nil
  file.off.filetype = text:find('%f[%a]filet%a*[%s%a]*%s+off') and true or nil
  file.off.formatoptions = (text:find('setl[ocal]*%s[^\n]*%f[%a]fo') or text:find('opt_local%.fo') or text:find('bo%[?[%w_.]*%]?%.fo')) and true or nil
  for _, name in ipairs(bases) do
    file.based = file.based or text:find(name) ~= nil
  end
  for _, line in ipairs(list) do
    local name = line.setting.option.name
    local default = defaults()[name]
    if default ~= nil and not same(name, change(line.setting, default, line.lua), default) then
      file.changes[name] = true
    end
  end
  for _, argument in ipairs(lua and calls.diagnostics(code) or {}) do
    if argument.value ~= diagnostics[argument.name] then
      file.shows[argument.name] = true
    end
  end
  return file
end

-- the lines of a file that do nothing
---@param file whatis.Facts
---@param files whatis.Facts[] all files of the config, or only this one
---@return whatis.Idle[]
function M.idle(file, files)
  local based, changes, shows, off = false, {}, {}, {} ---@type boolean, table<string, true>, table<string, true>, table<string, true>
  for _, other_file in ipairs(files) do
    based = based or other_file.based
    if other_file.path ~= file.path then
      changes = vim.tbl_extend('force', changes, other_file.changes)
    end
    shows, off = vim.tbl_extend('force', shows, other_file.shows), vim.tbl_extend('force', off, other_file.off)
  end

  local list = {} ---@type whatis.Idle[]
  local now, rows = {}, {} ---@type table<string, any>, table<string, integer>
  for name, default in pairs(defaults()) do
    now[name] = not changes[name] and not (based and theirs[name]) and { default } or nil
  end
  for _, line in ipairs(file.direct) do
    local name = line.setting.option.name
    local old = now[name] and now[name][1]
    local text, fix = special(line.setting)
    if not text and old ~= nil then
      local new, why = change(line.setting, old, line.lua)
      if same(name, new, old) then
        text = why or rows[name] and ('line %d does this already'):format(rows[name]) or 'neovim does this anyway'
      else
        now[name] = line.sure and new ~= nil and { new } or nil
        rows[name] = line.row
      end
      if name == 'formatoptions' and not off[name] and removes[line.setting.op] and line.setting.value:find('[ro]') and not old:find('[ro]') then
        text = 'file types add r and o later, so this takes an autocommand'
        fix = not file.lines[line.row]:find('^%s*|', line.e + 1) and remove_later(line.setting, line.lua) or nil
      end
    end
    if text then
      list[#list + 1] = { row = line.row, s = line.s, e = line.e, text = text, fix = fix }
    end
  end

  local lua = file.path:find('%.lua$') ~= nil
  local names = lua and aliases(file.lines) or nil
  local starts, at = {}, 1 ---@type table<integer, integer>, integer
  for row, line in ipairs(file.lines) do
    starts[row], at = at, at + #line + 1
    local s = line:find('%S') or 1
    local is_vim = file.vim_rows[row]
    local why = #line < 1000 and (is_vim or file.code:find('^%S', starts[row] + s - 1)) and other(line, off, not is_vim and names or nil)
    if why then
      list[#list + 1] = { row = row, s = s, e = #line, text = why }
    end
  end
  ---@return whatis.Idle
  local function place(argument, why)
    local row = 1
    while starts[row + 1] and starts[row + 1] <= argument.s do
      row = row + 1
    end
    return { row = row, s = argument.s - starts[row] + 1, e = argument.e - starts[row] + 1, text = why }
  end
  if lua then
    local all = {} ---@type whatis.Idle[]
    for _, argument in ipairs(calls.noremap(file.code)) do
      if argument.value == 'false' and not argument.remap then
        list[#list + 1] = place(argument, 'vim.keymap.set ignores noremap, only remap = true does this')
        list[#list].fix = 'remap = true'
      else
        all[#all + 1] = place(argument, 'vim.keymap.set ignores noremap')
      end
    end
    if #all > 0 then
      local text = all[1].text .. (#all > 1 and (' (%d times in this file)'):format(#all) or '')
      list[#list + 1] = vim.tbl_extend('force', all[1], { text = text, all = all })
    end
    for _, argument in ipairs(calls.diagnostics(file.code)) do
      if argument.value == diagnostics[argument.name] and not shows[argument.name] and not based then
        list[#list + 1] = place(argument, 'neovim does this anyway')
      end
    end
  end
  table.sort(list, function(a, b)
    return a.row < b.row or a.row == b.row and a.s < b.s
  end)
  return list
end

-- a line without the parts that do nothing, or nothing if there's no reason to keep it
---@param line string
---@param list whatis.Idle[] all in this line
---@return string?
local function without(line, list)
  for i = #list, 1, -1 do
    local s, e = list[i].s, list[i].e
    if list[i].fix then
      line = line:sub(1, s - 1) .. list[i].fix .. line:sub(e + 1)
    else
      local before, after = line:sub(1, s - 1), line:sub(e + 1)
      local next = after:match('^%s*[,;]%s*()') or before:find('%S') and after:match('^%s+()%S')
      if after:find('^%s*,?%s*}') then -- the last one in a table
        line = before:gsub('%s*,%s*$', '') .. after:gsub('^%s*,', '')
      else
        line = before .. after:sub(next or 1)
      end
      line = line:gsub(',%s*{%s*}%s*%)', ')'):gsub('{%s+}', '{}')
    end
  end
  local rest = line:gsub('%s*%-%-.*$', ''):gsub('^%s*"[^"]*$', ''):gsub('^%s*:?set?%s*$', ''):gsub('^%s*vim%.cmd%s*%(?%s*["\'%[]+%s*:?s?e?t?%s*["\'%]]+%s*%)?%s*$', '')
  return rest:find('[^%s|:]') and line or nil
end

-- what an editor offers to do about these
---@param finds whatis.Idle[]
---@param params table
---@param lines string[]
---@param diagnostic fun(find: whatis.Idle): table
---@param width fun(line: string): integer how many columns a line has in the editor
---@return table[]
function M.actions(finds, params, lines, diagnostic, width)
  local actions = {}
  local function add(title, list, wrong)
    local rows, edits = {}, {} ---@type table<integer, whatis.Idle[]>, table[]
    for _, find in ipairs(list) do
      for _, place in ipairs(find.all or { find }) do
        rows[place.row] = rows[place.row] or {}
        table.insert(rows[place.row], place)
      end
    end
    for row, places in pairs(rows) do
      table.sort(places, function(a, b)
        return a.s < b.s
      end)
      local text = without(lines[row], places)
      local range = { start = { line = row - 1, character = 0 }, ['end'] = { line = row - 1, character = width(lines[row]) } }
      if not text and lines[row + 1] then
        range['end'] = { line = row, character = 0 }
      end
      edits[#edits + 1] = { range = range, newText = text or '' }
    end
    table.sort(edits, function(a, b)
      return a.range.start.line < b.range.start.line
    end)
    actions[#actions + 1] = {
      title = title, kind = 'quickfix', diagnostics = wrong and { wrong } or nil, isPreferred = wrong and true or nil,
      edit = { changes = { [params.textDocument.uri] = edits } },
    }
  end
  local idle = vim.tbl_filter(function(find)
    return not find.fix
  end, finds)
  local here = false
  for _, find in ipairs(finds) do
    if find.row > params.range.start.line and find.row <= params.range['end'].line + 1 then
      local title = find.fix and 'write ' .. (#find.fix > 30 and 'an autocommand that does this' or find.fix) or 'delete ' .. util.clip(vim.trim(lines[find.row]:sub(find.s, find.e)), 40)
      add(title .. (find.all and #find.all > 1 and ' everywhere in this file' or ''), { find }, diagnostic(find))
      here = here or not find.fix
    end
  end
  if here and #idle > 1 then
    add(('delete all %d that do nothing in this file'):format(#idle), idle)
  end
  return actions
end

---@param files { path: string, lines: string[] }[] a whole config, or one file of it
---@return table<string, whatis.Idle[]> found by path
function M.check(files)
  local all = vim.tbl_map(function(file)
    return M.read(file.path, file.lines)
  end, files)
  local found = {}
  for _, file in ipairs(all) do
    found[file.path] = M.idle(file, all)
  end
  return found
end

return M
