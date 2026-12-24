local util = require('whatis.util')

local lints ---@type table<string, table<string, string>> a big list, so it's only loaded when a line needs it
local function list(name)
  lints = lints or require('whatis.lints')
  return lints[name]
end

---@param more? string a page about it, with %s for the code
---@return whatis.Answer?
local function answer(title, words, code, more)
  if words then
    return { title = title, short = words, rows = { { 'means', words }, more and { 'more', more:format(code) } or nil } }
  end
end

local microsoft = 'https://learn.microsoft.com/dotnet/fundamentals/code-analysis/%s-rules/%%s'

-- these letters are hardly ever anything else, or the line has to say so
local tools = {
  SC = { 'shellcheck', 'shellcheck', 'https://www.shellcheck.net/wiki/%s' },
  DL = { 'hadolint', 'hadolint', 'https://github.com/hadolint/hadolint/wiki/%s' },
  TS = { 'typescript error', 'typescript' },
  LNK = { 'visual c++ linker', 'msvc' },
  CS = { 'c# compiler', 'csharp' },
  CA = { '.net code analysis', 'csharp', microsoft:format('quality') },
  IDE = { '.net code style', 'style', microsoft:format('style') },
  SA = { 'staticcheck', 'staticcheck', 'https://staticcheck.dev/docs/checks/#%s' },
  QF = { 'staticcheck', 'staticcheck', 'https://staticcheck.dev/docs/checks/#%s' },
  MD = { 'markdownlint', 'markdownlint', 'https://github.com/DavidAnson/markdownlint/blob/main/doc/%s.md', { 'markdownlint', 'mdlint' } },
  ST = { 'staticcheck', 'staticcheck', 'https://staticcheck.dev/docs/checks/#%s', { 'nolint', 'lint:ignore', 'staticcheck', 'stylecheck', '.go:' } },
  S = { 'staticcheck', 'staticcheck', 'https://staticcheck.dev/docs/checks/#%s', { 'nolint', 'lint:ignore', 'staticcheck', 'gosimple', '.go:' } },
  C = { 'visual c++', 'msvc', nil, { 'warning', 'error', 'pragma' } },
  E = { 'rust error', 'rust', 'https://doc.rust-lang.org/error_codes/%s.html', { 'error[', 'compile_fail', 'rustc' } },
}

local python_words = { 'noqa', 'ruff', 'flake8', 'pycodestyle', 'pep8', 'nosec', 'bandit', '.py:' }
local python_files = { ['pyproject.toml'] = true, ['ruff.toml'] = true, ['.ruff.toml'] = true, ['.flake8'] = true, ['setup.cfg'] = true, ['tox.ini'] = true }

local function in_config(ctx)
  return python_files[ctx.path:match('[^/\\]*$')] or false
end

local only_flake8 = { E704 = true, E901 = true, W601 = true, W606 = true }

local function python(text, ctx)
  local words = list('python')[text]
  local more ---@type string?
  more = 'https://docs.astral.sh/ruff/rules/%s'
  if not words and text:find('^B%d') then -- bandit's own name for it
    text = text:gsub('B', 'S')
    words = list('python')[text]
  end
  if words and (words:find('gone from ruff', 1, true) or text:find('^E1[23]') or text:find('^W50[34]') or only_flake8[text]) then
    more = nil
  end
  return answer('python linter', words, text, more)
end

local function pylint(text)
  return answer('pylint', list('pylint')[text] or list('python')['PL' .. text])
end

local function explain(text, ctx, s)
  local letters, digits = text:match('^(%u+)(%d+)$')
  if ctx.line:sub(s - 1, s - 1) == '{' then -- a character like \u{E0063}
    return
  end
  local four = #digits == 4
  if four and (ctx.asked or util.has(ctx, { 'pylint' })) then
    local found = pylint(text)
    if found then
      return found
    end
  end
  local tool = tools[letters]
  local sure = tool and (not tool[4] or ctx.asked or util.has(ctx, tool[4]) or letters == 'E' and ctx.ft == 'rust' or letters == 'MD' and ctx.path:find('markdownlint', 1, true))
  if sure and (four or letters == 'TS' or letters == 'MD') then
    local code = (letters == 'MD' or letters == 'CA' or letters == 'IDE') and text:lower() or text
    return answer(tool[1], list(tool[2])[text], code, tool[3])
  end
  if ctx.asked or util.has(ctx, python_words) or in_config(ctx) then
    return python(text, ctx)
  end
end

local code = {
  name = 'linter code',
  find = util.patterns('%f[%w]%u%u?%u?%u?%u?%d%d%d%d?%d?%f[^%w]'),
  explain = explain,
}

-- select = ["E", "UP"] turns on every rule that starts like this
local group = {
  name = 'linter code',
  find = function(line, init, ctx)
    if line:find('["\']%u', init) and in_config(ctx) then
      local _, _, s, e = line:find('["\']()%u%u*%d?%d?()["\']', init)
      return s, s and e - 1
    end
  end,
  explain = function(text, ctx)
    local words = list('groups')[text] or list('groups')[text:match('^%u+')]
    if words and (ctx.lower:find('select', 1, true) or ctx.lower:find('ignore', 1, true) or ctx.line:find('^%s*["\']%u+%d*["\'],?')) then
      return answer("a group of ruff's rules", words)
    end
  end,
}

-- #pragma warning(disable: 4996 4244) and /wd4996
local find, bare = util.after({
  { { '#pragma warning' }, '%f[%w]()%d%d%d%d()%f[^%w]', function(text)
    return answer('visual c++', list('msvc')['C' .. text])
  end },
  { { 'wd4', 'wd5', 'we4', 'we5' }, '[/%-]w[de]()%d%d%d%d()%f[^%w]', function(text)
    return answer('visual c++', list('msvc')['C' .. text])
  end },
  { { 'disablespecificwarnings' }, '%f[%w]()%d%d%d%d()%f[^%w]', function(text)
    return answer('visual c++', list('msvc')['C' .. text])
  end },
})

---@type whatis.Kind[]
return { code, group, { name = 'linter code', find = find, explain = bare } }
