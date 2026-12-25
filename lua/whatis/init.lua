local M = {}

local scan = require('whatis.scan')
local util = require('whatis.util')

local marks = vim.api.nvim_create_namespace('whatis')
local inline_marks = vim.api.nvim_create_namespace('whatis.inline')

---@class whatis.Config
---@field border? string|string[] border of the popup, 'winborder' is used without it
---@field utc? boolean show inline times in utc instead of this machine's time
---@field check? boolean whether the language server warns about comments that say something else than their value, and about lines in a neovim config that do nothing
---@field inline? string[] kinds that `:Whatis inline` shows
---@field kinds? table<string, false|whatis.CustomKind> turn a kind off with false, or add your own

---@class whatis.CustomKind
---@field pattern string|string[] lua patterns to look for
---@field explain fun(text: string, ctx: whatis.Context): whatis.Answer|string|nil

---@type whatis.Config
local config = {
  utc = false,
  check = true,
  inline = {
    'aws id', 'capabilities', 'constant', 'cron', 'duration', 'error code', 'exit code', 'ip', 'key code', 'kubernetes',
    'linter code', 'mode', 'oid', 'protocol', 'sid', 'size', 'support', 'system call', 'time zone', 'unix time', 'uuid', 'version',
    'windows',
  },
  kinds = {},
}

local active ---@type whatis.Kind[]?

local function custom(name, kind)
  local patterns = type(kind.pattern) == 'table' and kind.pattern or { kind.pattern }
  return {
    name = name,
    rank = 0,
    find = util.patterns(unpack(patterns)),
    explain = function(text, ctx)
      local answer = kind.explain(text, ctx)
      if type(answer) == 'string' then
        answer = { title = name, short = answer, rows = { { 'means', answer } } }
      end
      return answer
    end,
  }
end

---@return whatis.Kind[]
local function kinds()
  if not active then
    active = {}
    for name, kind in vim.spairs(config.kinds) do
      active[#active + 1] = kind and custom(name, kind) or nil
    end
    for _, kind in ipairs(require('whatis.kinds')) do
      if config.kinds[kind.name] == nil then
        active[#active + 1] = kind
      end
    end
  end
  return active
end

---@param opts? whatis.Config
function M.setup(opts)
  config = vim.tbl_extend('force', config, opts or {})
  active = nil
end

---@param file integer|{ path: string, ft: string, lines?: string[] } a buffer, or what's known about a file without one
---@return whatis.Context
local function context(file, line)
  local buf = type(file) == 'number' and file or nil
  if buf then
    file = { path = vim.api.nvim_buf_get_name(buf), ft = vim.bo[buf].filetype }
  end
  return {
    line = line, lower = line:lower(), path = file.path, ft = file.ft, now = os.time(), utc = config.utc,
    lines = function()
      return file.lines or buf and vim.api.nvim_buf_get_lines(buf, 0, -1, false) or {}
    end,
  }
end

-- the most certain answer first, then the one about the least text. sorts the hits too
---@param hits whatis.Hit[]
---@return whatis.Answer[]
local function answers(hits)
  table.sort(hits, function(a, b)
    if a.rank ~= b.rank then
      return a.rank < b.rank
    elseif a.e - a.s ~= b.e - b.s then
      return a.e - a.s < b.e - b.s
    end
    return a.order < b.order
  end)
  return vim.tbl_map(function(hit)
    return hit.answer
  end, hits)
end

-- every value in a line, and the ones at a column that starts at 1
---@return whatis.Hit[] here
---@return whatis.Hit[] hits
---@return integer skipped how much of the line got left out in front
local function look(file, line, col)
  local skipped = 0
  if #line > 8000 then -- minified files
    skipped = math.max(col - 4001, 0)
    line, col = line:sub(skipped + 1, col + 4000), col - skipped
  end
  local hits = scan(kinds(), context(file, line))
  return vim.tbl_filter(function(hit)
    return hit.s <= col and hit.e >= col
  end, hits), hits, skipped
end

-- 1,000,000 and 4242 4242 4242 4242 without what's between the digits
---@param text string
---@return string?
local function without_gaps(text)
  for _, sign in ipairs({ ',', '.', ' ', "'" }) do
    local first, rest = text:match('^(%d+)%' .. sign .. '([%d%' .. sign .. ']+)$')
    local parts = rest and vim.split(rest, sign, { plain = true }) or {}
    local size = #(parts[1] or '')
    local even = true
    for _, part in ipairs(parts) do
      even = even and #part == size
    end
    if even and (size == 3 and #first <= 3 and (#parts > 1 or sign == ',') or size == 4 and #first == 4 and #parts > 1) then
      return first .. table.concat(parts)
    end
  end
end

-- the 8 in utf-8 and the 2021 in CVE-2021-44228
local function in_a_name(line, s, e)
  local before, after = line:sub(1, s - 1):match('[%w_-]*$'), line:match('^[%w_-]*', e + 1)
  return before:find('%a') ~= nil or after:find('%a') ~= nil
end

-- everything a piece of text could be, or only what's at one column of it. columns start at 0
---@param text string
---@param col? integer
---@param file? { path: string, ft: string } where the text is from
---@return whatis.Answer[]
function M.explain(text, col, file)
  if col then
    return answers((look(file or 0, text, col + 1)))
  end
  local ctx = context(file or 0, vim.trim((text:gsub('\\\r?\n%s*', ' '))))
  ctx.asked, ctx.typed = true, true
  local whole, loose = {}, false ---@type whatis.Hit[], boolean?
  for _, hit in ipairs(scan(kinds(), ctx)) do
    if hit.s == 1 and hit.e == #ctx.line then
      whole[#whole + 1] = hit
      loose = loose or hit.answer.loose
    end
  end
  if #whole > (loose and 1 or 0) then
    return answers(whole)
  end
  local joined = not loose and without_gaps(ctx.line)
  if joined then
    return M.explain(joined, nil, file)
  end
  -- like deadbeef, or de ad be ef
  local gap = ctx.line:match('^%x%x([ :])%x%x')
  local hex = gap and ctx.line:gsub(gap, '') or ctx.line
  if #whole == 0 and hex:find('^%x+$') and hex:find('%a') and not hex:find('^%d+[eE]%d+$') and hex:lower() ~= 'ed25519' and #hex > 2 and #hex <= 16 then
    return M.explain('0x' .. hex, nil, file)
  end
  ctx = context(file or 0, ctx.line)
  ctx.typed = true

  -- a longer text can have several values in it. the ones that mean the same share one answer
  local list, known = {}, {}
  local hits = scan(kinds(), ctx)
  local plain = #vim.tbl_filter(function(hit)
    return hit.rank < 3
  end, hits) == 0
  for _, hit in ipairs(hits) do
    if hit.rank < 3 or plain and not in_a_name(ctx.line, hit.s, hit.e) then
      local key = hit.answer.title
      for _, row in ipairs(hit.answer.rows) do
        key = key .. '\n' .. row[1] .. '\n' .. row[2]
      end
      if known[key] then
        known[key].text = known[key].text .. ', ' .. hit.text
      else
        known[key] = vim.tbl_extend('force', hit.answer, { text = hit.text })
        list[#list + 1] = known[key]
      end
    end
  end
  return list
end

-- where the values of a line start and end, without plain numbers unless one is at `col`. columns start at 0
---@param line string
---@param col? integer
---@return { from: integer, to: integer, rank: integer }[]
function M.values(line, col)
  local here, hits, skipped = look(0, line, (col or 0) + 1)
  local list = {}
  for _, hit in ipairs(col and answers(here) and here or hits) do
    local last = list[#list]
    if (col or hit.rank < 3 and not hit.answer.part) and (not last or hit.s + skipped > last.to) then
      list[#list + 1] = { from = hit.s + skipped, to = hit.e + skipped, rank = hit.rank }
    end
  end
  return list
end

local function certain(hits)
  return vim.tbl_filter(function(hit)
    return hit.rank < 2
  end, hits)
end

-- what's under the cursor, or else the next value on the line
---@param sure? boolean only values that are certain, and only under the cursor
---@return whatis.Answer[]
local function at_cursor(sure)
  local col = vim.api.nvim_win_get_cursor(0)[2] + 1
  local here, hits, skipped = look(0, vim.api.nvim_get_current_line(), col)
  if #here > 0 or sure then
    return answers(sure and certain(here) or here)
  end
  col = col - skipped
  local best
  for _, hit in ipairs(hits) do
    if hit.s > col and (not best or hit.rank < best.rank or (hit.rank == best.rank and hit.s < best.s)) then
      best = hit
    end
  end
  return vim.tbl_map(function(hit)
    return vim.tbl_extend('force', hit.answer, { title = hit.answer.title .. ', ' .. util.clip(hit.text, 40) })
  end, vim.tbl_filter(function(hit)
    return best ~= nil and hit.s == best.s and hit.e == best.e
  end, hits))
end

local function highlights()
  for group, link in pairs({ WhatisTitle = 'Title', WhatisLabel = 'Comment', WhatisInline = 'Comment' }) do
    vim.api.nvim_set_hl(0, group, { link = link, default = true })
  end
end

---@param list whatis.Answer[]
---@return string[] lines
---@return { row: integer, from: integer, to: integer, group: string, look?: vim.api.keyset.highlight }[] colors
function M.render(list)
  local lines, colors = {}, {}
  local function color(from, to, group, look)
    colors[#colors + 1] = { row = #lines - 1, from = from, to = to, group = group, look = look }
  end
  for i, answer in ipairs(list) do
    if i > 1 then
      lines[#lines + 1] = ''
    end
    local about = #list > 1 and answer.text and '  ' .. util.clip(answer.text:gsub('%s+', ' '), 60) or ''
    lines[#lines + 1] = answer.title .. about
    color(0, #answer.title, 'WhatisTitle')
    color(#answer.title, #lines[#lines], 'WhatisLabel')
    local width = 0
    for _, row in ipairs(answer.rows) do
      width = math.max(width, vim.api.nvim_strwidth(row[1]))
    end
    for _, row in ipairs(answer.rows) do
      local label, value, look = unpack(row)
      local pad = (' '):rep(width - vim.api.nvim_strwidth(label) + 2)
      for j, part in ipairs(vim.split(value, '\r?\n')) do
        lines[#lines + 1] = '  ' .. (j == 1 and label .. pad or (' '):rep(width + 2)) .. part
        if j == 1 then
          color(2, 2 + #label, 'WhatisLabel')
        end
        if look then
          color(#lines[#lines] - #part, #lines[#lines], 'WhatisLook' .. #lines, look)
        end
      end
    end
  end
  return lines, colors
end

---@param list whatis.Answer[]
local function show(list)
  highlights()
  local lines, colors = M.render(list)
  local buf, win = vim.lsp.util.open_floating_preview(lines, '', { border = config.border, focus_id = 'whatis', max_width = 100 })
  -- long values wrap under the value, not under the label
  vim.bo[buf].formatlistpat = [[^\s*\(\S\+ \)*\s\+]]
  vim.wo[win].breakindent = true
  vim.wo[win].breakindentopt = 'list:-1'
  vim.api.nvim_win_set_config(win, { height = vim.api.nvim_win_text_height(win, {}).all })
  vim.api.nvim_buf_clear_namespace(buf, marks, 0, -1)
  for _, c in ipairs(colors) do
    if c.look then
      vim.api.nvim_set_hl(0, c.group, c.look)
    end
    vim.api.nvim_buf_set_extmark(buf, marks, c.row, c.from, { end_col = c.to, hl_group = c.group })
  end
end

local function selection(from, to, mode)
  local ok, lines = pcall(vim.fn.getregion, vim.fn.getpos(from), vim.fn.getpos(to), { type = mode })
  return ok and vim.trim(table.concat(lines, ' ')) or ''
end

-- shows what the value under the cursor, the selection or `opts.text` is
---@param opts? { text?: string, range?: boolean }
function M.peek(opts)
  local text = opts and opts.text
  local mode = vim.fn.mode()
  if not text and opts and opts.range then
    text = selection("'<", "'>", vim.fn.visualmode())
  elseif not text and mode:find('^[vV\22]') then
    text = selection('v', '.', mode)
    vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'nx', false)
  end
  local list = text and M.explain(text) or at_cursor()
  if #list == 0 then
    vim.notify('whatis: nothing here that i know', vim.log.levels.INFO)
  else
    show(list)
  end
end

-- for K: explains the value under the cursor, and does what K did before when there isn't one
function M.hover()
  local list = at_cursor(true)
  if #list > 0 then
    show(list)
  elseif #vim.lsp.get_clients({ bufnr = 0, method = 'textDocument/hover' }) > 0 then
    vim.lsp.buf.hover()
  else
    local ok, err = pcall(vim.cmd.normal, { (vim.v.count > 0 and vim.v.count or '') .. 'K', bang = true })
    if not ok then
      vim.notify(tostring(err):gsub('^.-(E%d+:)', '%1'), vim.log.levels.ERROR)
    end
  end
end

-- the answers for a value that's certain, and where it starts and ends. columns start at 0
---@param line string
---@param col integer
---@param file integer|{ path: string, ft: string }
---@return whatis.Answer[]
---@return integer? from
---@return integer? to
function M.find(line, col, file)
  local here, _, skipped = look(file, line, col + 1)
  here = certain(here)
  local list = answers(here)
  if #list > 0 then
    return list, here[1].s + skipped - 1, here[1].e + skipped
  end
  return list
end

-- the same for a buffer, as text. rows start at 0 too
---@param buf integer
---@param row integer
---@param col integer
---@return string? text
---@return integer? from
---@return integer? to
function M.at(buf, row, col)
  local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ''
  local list, from, to = M.find(line, col, buf)
  if from then
    return table.concat((M.render(list)), '\n'), from, to
  end
end

-- the short notes for a line
---@param line string
---@param file? integer|{ path: string, ft: string }
---@return string?
function M.notes(line, file)
  if line == '' or #line > 1000 then
    return
  end
  local wanted = vim.tbl_filter(function(kind)
    return vim.list_contains(config.inline, kind.name)
  end, kinds())
  local hits = vim.tbl_filter(function(hit)
    return hit.rank < 2 and hit.answer.short ~= nil
  end, scan(wanted, context(file or 0, line)))
  local notes, lower = {}, line:lower()
  for _, hit in ipairs(hits) do
    local note = hit.answer.short
    local known = lower:find(note:lower(), 1, true) ~= nil -- there can be a comment that says the same
    for i, other in ipairs(notes) do
      if note:find(other, 1, true) or other:find(note, 1, true) then
        notes[i], known = #note > #other and note or other, true
      end
    end
    if not known then
      notes[#notes + 1] = note
    end
  end
  return #notes > 0 and table.concat(notes, ' · ') or nil
end

-- the comments in a buffer that say something else than the value in front of them
---@param buf integer
---@return whatis.Find[]
function M.wrong(buf)
  local lines = config.check and vim.api.nvim_buf_get_lines(buf, 0, -1, false) or {}
  return (require('whatis.check').lines(lines, vim.api.nvim_buf_get_name(buf), vim.bo[buf].filetype))
end

-- what bin/wat finds, as a quickfix list
---@param args string[]
---@param nothing string what to say without any
local function list(args, nothing)
  local wat = vim.api.nvim_get_runtime_file('bin/wat', false)[1]
  vim.system(vim.list_extend({ vim.v.progpath, '-l', wat }, args), { text = true }, vim.schedule_wrap(function(out)
    if out.code > 1 then
      return vim.notify('whatis: ' .. vim.trim(out.stderr), vim.log.levels.ERROR)
    end
    vim.fn.setqflist({}, ' ', { title = 'whatis ' .. args[1]:sub(3), lines = vim.split(vim.trim(out.stdout), '\n'), efm = '%f:%l:%c: %m' })
    if out.code == 0 then
      vim.notify('whatis: ' .. nothing)
    else
      vim.cmd.copen()
    end
  end))
end

-- puts those of a whole project into the quickfix list
---@param paths? string[] files and folders, the current one by default
function M.check(paths)
  list(vim.list_extend({ '--check' }, paths or {}), 'no comment says something else than its value')
end

-- puts the lines of a neovim config that do nothing into the quickfix list
---@param path? string a folder or a file, your config by default
function M.config(path)
  list({ '--config', path or vim.fn.stdpath('config') }, 'every line does something')
end

local around = {} ---@type table<string, { at: integer, files: whatis.Facts[] }>

-- the lines in a buffer that do nothing, if it's part of a neovim config
---@param buf integer
---@return whatis.Idle[]
function M.idle(buf)
  local name = vim.api.nvim_buf_get_name(buf)
  if not config.check or not name:find('%.lua$') and not name:find('vim$') then
    return {}
  end
  local function real(path)
    return vim.fs.normalize(vim.uv.fs_realpath(path) or path)
  end
  local checker = require('whatis.config')
  local path = real(name)
  local root = checker.root(path, real(vim.fn.stdpath('config') --[[@as string]]))
  if not root then
    return {}
  end
  -- the other files get read again after a while
  if not around[root] or vim.uv.now() - around[root].at > 10000 then
    around[root] = { at = vim.uv.now(), files = vim.tbl_map(function(file)
      return checker.read(file.path, file.lines)
    end, checker.files(root)) }
  end
  local file = checker.read(path, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
  local files = vim.tbl_filter(function(other)
    return other.path ~= path
  end, around[root].files)
  return checker.idle(file, vim.list_extend({ file }, files))
end

local shown = {} ---@type table<integer, true>
local drawing = false

local function draw(buf, row)
  local notes = M.notes(vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or '', buf)
  if notes then
    vim.api.nvim_buf_set_extmark(buf, inline_marks, row, 0, {
      virt_text = { { ' ' .. notes, 'WhatisInline' } },
      hl_mode = 'combine',
      ephemeral = true,
    })
  end
end

-- turns the notes at the end of each line on or off for a buffer
---@param on? boolean switches without it
---@param buf? integer
function M.inline(on, buf)
  buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
  if on == nil then
    on = not shown[buf]
  end
  shown[buf] = on and true or nil
  highlights()
  if not drawing then
    drawing = true
    vim.api.nvim_set_decoration_provider(inline_marks, {
      on_win = function(_, _, b)
        return shown[b] == true
      end,
      on_line = function(_, _, b, row)
        draw(b, row)
      end,
    })
  end
  vim.cmd.redraw({ bang = true })
end

return M
