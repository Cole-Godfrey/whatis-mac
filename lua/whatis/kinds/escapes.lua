-- what programs and terminals tell each other: titles, links, the clipboard, cursor shapes and keys
local util = require('whatis.util')

local starts = util.escapes

-- ^[ also starts a lot of regular expressions, and \277 is another character
local function is_escape(line, s, e)
  if line:find('^\\[23][73][0-7]', s) then
    return false
  end
  return not line:find('^[%^E]', s) or line:find('^%[[<=>?]?[%d;]*[%a~]%f[^%w%-~]', e + 1) or line:find('^%[[<=>?]?[%d;]*m', e + 1)
    or line:find('^%[20[01]~', e + 1) or line:find('^%]%d+;', e + 1)
end

-- finds escape, however it's written, with one of these patterns after it
local function after_escape(...)
  local patterns, find_start = { ... }, util.patterns(unpack(starts))
  return function(line, init)
    while true do
      local s, e = find_start(line, init)
      if not s then
        return
      end
      local last
      for _, pattern in ipairs(is_escape(line, s, e) and patterns or {}) do
        local _, to = line:find(pattern, e + 1)
        last = to and math.max(last or 0, to) or last
      end
      if last then
        return s, last
      end
      init = e + 1
    end
  end
end

local function answer(words, more)
  return words and { title = 'terminal code', short = words, rows = { { 'means', words }, more } } or nil
end

local colors = {
  ['10'] = 'text', ['11'] = 'background', ['12'] = 'cursor', ['17'] = 'background of selected text', ['19'] = 'selected text',
}

local prompt = {
  A = 'the prompt starts here', B = 'the prompt ends here, and what gets typed starts',
  C = 'the output of the command starts here', D = 'the command is done',
}

local progress = { ['0'] = 'hide the progress bar', ['2'] = 'show a red progress bar', ['3'] = 'show a progress bar without a number' }

-- the number and the text of \033]0;title\007
local commands = {
  ['0'] = function(text)
    return 'set the title of the window', text ~= '' and { 'title', text } or nil
  end,
  ['4'] = function(text)
    local n = text:match('^(%d+);')
    return n and (text:find('?', 1, true) and 'ask what color %s is' or 'change color %s'):format(n) or 'change a color'
  end,
  ['7'] = function(text)
    return 'tell the terminal which folder the shell is in', text ~= '' and { 'folder', text } or nil
  end,
  ['8'] = function(text)
    local url = text:match('^[^;]*;(.+)$')
    if url then
      return 'a link starts here', { 'to', url }
    end
    return 'a link ends here'
  end,
  ['9'] = function(text)
    if text:find('^4;') then
      local state, n = text:match('^4;(%d);?(%d*)')
      return progress[state] or n and n ~= '' and ('show how far something is, %d%%'):format(n) or 'show how far something is'
    end
    return 'show a notification', { 'text', text }
  end,
  ['22'] = function(text)
    return 'change the shape of the mouse pointer', text ~= '' and { 'to', text } or nil
  end,
  ['52'] = function(text)
    if text:find('?', 1, true) then
      return "ask what's on the clipboard"
    end
    local copied = util.from_base64(text:match(';([%w+/=]+)$') or '')
    return 'copy something to the clipboard', copied and copied ~= '' and util.readable(copied) and { 'text', copied } or nil
  end,
  ['99'] = function()
    return "show a notification, the way kitty does it"
  end,
  ['104'] = function(text)
    return text == '' and 'put all colors back to normal' or 'put color ' .. text .. ' back to normal'
  end,
  ['133'] = function(text)
    return prompt[text:sub(1, 1)], { 'for', 'jumping between prompts, and knowing what belongs to which command' }
  end,
  ['633'] = function(text)
    return prompt[text:sub(1, 1)] or "something for vs code's terminal", { 'for', "vs code's terminal" }
  end,
  ['777'] = function(text)
    return text:find('^notify') and 'show a notification' or nil
  end,
  ['1337'] = function(text)
    return text:find('^File=') and "show an image, the way iterm2 does it" or 'something for iterm2 and terminals like it'
  end,
}
commands['1'], commands['2'] = commands['0'], commands['0']
for n, what in pairs(colors) do
  commands[n] = function(text)
    if text:find('?', 1, true) then
      return 'ask which color the ' .. what .. ' has'
    end
    return 'change the color of the ' .. what, text ~= '' and { 'to', text } or nil
  end
  commands[tostring(tonumber(n) + 100)] = function()
    return 'put the color of the ' .. what .. ' back to normal'
  end
end

local ends = { '\\007', '\\07', '\\7', '\\a', '\\x07', '\\u0007', '\7', '^G' }

local find_command = after_escape('^%]%d+')
local command = {
  name = 'terminal code',
  rank = 0,
  find = function(line, init)
    local s, e = find_command(line, init)
    if not s then
      return
    end
    local first, last
    for _, stop in ipairs(ends) do
      local from, to = line:find(stop, e + 1, true)
      if from and (not first or from < first) then
        first, last = from, to
      end
    end
    for _, start in ipairs(starts) do
      local from, to = line:find(start .. '\\\\?', e + 1)
      if from and (not first or from < first) then
        first, last = from, to
      end
    end
    return s, last or line:find('^;', e + 1) and e + 1 or e
  end,
  explain = function(text)
    local n, rest = text:match('%](%d+);?(.*)$')
    for _, stop in ipairs(ends) do
      rest = rest:sub(-#stop) == stop and rest:sub(1, -#stop - 1) or rest
    end
    for _, start in ipairs(starts) do
      rest = rest:gsub(start .. '\\\\?$', '')
    end
    if commands[n] then
      return answer(commands[n](rest))
    end
  end,
}

local shapes = {
  [''] = 'a blinking block', ['0'] = 'the usual shape', ['1'] = 'a blinking block', ['2'] = 'a block', ['3'] = 'a blinking line below',
  ['4'] = 'a line below', ['5'] = 'a blinking bar', ['6'] = 'a bar',
}

local window = {
  ['1'] = 'bring the window back', ['2'] = 'minimize the window', ['5'] = 'bring the window to the front', ['9;0'] = 'make the window small again',
  ['9;1'] = 'maximize the window', ['10;0'] = 'leave full screen', ['10;1'] = 'go full screen', ['11'] = 'ask if the window is minimized',
  ['13'] = 'ask where the window is', ['14'] = 'ask how many pixels the text area has', ['15'] = 'ask how many pixels the screen has',
  ['16'] = 'ask how many pixels a character has', ['18'] = 'ask how many rows and columns there are', ['21'] = 'ask for the title',
  ['22;0'] = 'remember the title', ['22;2'] = 'remember the title', ['23;0'] = 'bring the old title back', ['23;2'] = 'bring the old title back',
}

local modes = {
  ['?1'] = 'sending other codes for the arrow keys (application mode)', ['?3'] = '132 columns', ['?5'] = 'swapping text and background colors',
  ['?6'] = 'counting rows from the scroll region', ['?12'] = 'a blinking cursor', ['?47'] = 'the second screen', ['?9'] = 'mouse clicks, the oldest way',
  ['?1005'] = 'an old format for mouse positions', ['?1015'] = 'an old format for mouse positions', ['?1007'] = 'turning the mouse wheel into arrow keys',
  ['?1016'] = 'mouse positions in pixels', ['?1047'] = 'the second screen', ['?1048'] = 'the remembered place of the cursor',
  ['?2027'] = 'counting emoji as one character', ['?2031'] = 'telling when the system changes between light and dark', ['?2048'] = 'telling when the size changes',
  ['4'] = 'inserting instead of overwriting', ['20'] = 'starting a new line at the left',
}

local with = { 'shift', 'alt', 'shift + alt', 'ctrl', 'ctrl + shift', 'ctrl + alt', 'ctrl + shift + alt' }
local letters = {
  A = 'up', B = 'down', C = 'right', D = 'left', H = 'home', F = 'end', P = 'f1', Q = 'f2', R = 'f3', S = 'f4', M = 'enter on the number pad',
}
local numbers = {
  [1] = 'home', [2] = 'insert', [3] = 'delete', [4] = 'end', [5] = 'page up', [6] = 'page down', [7] = 'home', [8] = 'end', [11] = 'f1',
  [12] = 'f2', [13] = 'f3', [14] = 'f4', [15] = 'f5', [17] = 'f6', [18] = 'f7', [19] = 'f8', [20] = 'f9', [21] = 'f10', [23] = 'f11', [24] = 'f12',
}
local codepoints = { [9] = 'tab', [13] = 'enter', [27] = 'escape', [32] = 'space', [127] = 'backspace' }

-- the key a terminal sends \e[1;5C, \eOP or \e[3~ for
local function key(rest)
  local shape, args, final = rest:match('^([%[O])([%d;]*)([%u~u])$')
  if not shape then
    return rest:find('^%l$') and 'alt + ' .. rest or nil
  end
  local first, held = args:match('^(%d*);?(%d*)$')
  local name
  if final == '~' then
    name = numbers[tonumber(first)]
  elseif final == 'u' then
    local n = tonumber(first)
    name = codepoints[n] or (n and n > 32 and n < 127 and string.char(n)) or nil
  elseif final == 'Z' then
    name = 'shift + tab'
  elseif first == '' or first == '1' or shape == 'O' then
    name = letters[final]
  end
  local others = with[(tonumber(held) or 1) - 1]
  return name and (others and others .. ' + ' or '') .. name .. ((name == 'up' or name == 'down' or name == 'left' or name == 'right') and ' arrow' or '')
end

local about_keys = { 'bindkey', '^%s*bind ', '^%s*["\']\\e[^"\']*["\']%s*:', 'case ', '[!=]=', 'key', 'press', 'input' }

local find_code = after_escape(
  '^%[[<=>?]?[%d;:]*[ !$"]?[%a@~]', '^O%u', '^P[%d;+$=]*%a%a?%a?%a?;?', '^_G', '^[78c=>MDEHZ]', '^[()][0AB]', '^\\\\?'
)

local plain = {
  ['7'] = 'remember where the cursor is and how text looks', ['8'] = 'go back to the remembered place', c = 'start over with everything (reset)',
  ['='] = 'let the number pad send its own codes', ['>'] = 'let the number pad send numbers', M = 'go up a line, and scroll at the top',
  D = 'go down a line, and scroll at the bottom', E = 'go to the start of the next line', H = 'set a tab stop here', Z = 'ask what kind of terminal this is',
  ['(0'] = 'write letters as lines for boxes from here on', ['(B'] = 'write letters as letters again', [')0'] = 'use lines for boxes as the second set of letters',
  ['_G'] = "show an image, the way kitty does it", ['\\'] = 'the end of a longer code', ['\\\\'] = 'the end of a longer code',
}

local function control(rest)
  if plain[rest] then
    return answer(plain[rest])
  elseif rest:find('^Ptmux;') then
    return answer('tmux passes the rest on to the terminal around it')
  elseif rest:find('^P%+q') then
    return answer('ask the terminal what it can do')
  elseif rest:find('^P%$q') then
    return answer('ask the terminal how something is set')
  elseif rest:find('^P[%d;]*q') then
    return answer('an image starts here (sixel)')
  end
  local mark, args, between, final = rest:match('^%[([<=>?]?)([%d;:]*)([ !$"]?)([%a@~])$')
  if not mark then
    return
  end
  local n = tonumber(args)
  if between == ' ' and final == 'q' then
    return answer(shapes[args] and 'make the cursor ' .. shapes[args])
  elseif between == '!' and final == 'p' then
    return answer('put most settings back to normal (soft reset)')
  elseif between == '$' and final == 'p' then
    return answer('ask if something is turned on')
  elseif mark == '>' and final == 'q' then
    return answer("ask for the terminal's name and version")
  elseif final == 'c' and between == '' then
    return answer(mark == '' and 'ask what the terminal can do' or 'ask which terminal this is')
  elseif final == 'u' and mark ~= '' then
    local what = { ['>'] = 'turn on more exact keys (kitty)', ['<'] = 'back to how keys were sent before (kitty)', ['?'] = 'ask how keys are sent (kitty)' }
    return answer(what[mark] or 'change how keys are sent (kitty)')
  elseif mark == '>' and final == 'm' then
    return answer((args == '4' or args == '4;0') and 'send keys the normal way again' or args:find('^4;') and 'send more keys together with ctrl, alt and shift (xterm)' or nil)
  elseif final == 'n' and mark == '' then
    return answer(n == 5 and 'ask if everything is fine' or nil)
  elseif (final == 'h' or final == 'l') and modes[mark .. args] then
    return answer((final == 'h' and 'turn on ' or 'turn off ') .. modes[mark .. args])
  elseif (final == 'h' or final == 'l') and mark == '?' and args:find(';') then
    return answer((final == 'h' and 'turn on ' or 'turn off ') .. 'several settings at once')
  elseif between ~= '' or mark ~= '' then
    return
  elseif final == 't' then
    return answer(window[args])
  elseif final == 'r' then
    local top, bottom = args:match('^(%d+);(%d+)$')
    return answer(top and ('only scroll rows %s to %s'):format(top, bottom) or args == '' and 'scroll the whole screen again' or nil)
  elseif final == '@' then
    return answer(('make room for %d character%s'):format(n or 1, (n or 1) == 1 and '' or 's'))
  elseif final == 'b' then
    return answer(('write the last character %d more time%s'):format(n or 1, (n or 1) == 1 and '' or 's'))
  end
end

local code = {
  name = 'terminal code',
  rank = 0,
  find = find_code,
  explain = function(text, ctx, s, e)
    local rest
    for _, start in ipairs(starts) do
      rest = rest or text:match('^' .. start .. '(.*)$')
    end
    -- \Q...\E in regular expressions, folders in windows, and escape in the middle of other text and bytes
    local short = #rest == 1 or rest:find('^[()]') or rest == '\\\\'
    local inside = ctx.line:sub(s - 1, s - 1) == '\\' or (rest == 'c' and ctx.line:find('^%l', e + 1))
    if short and (inside or text:find('^\\E') or ctx.line:find('^%a:', s - 2)) then
      return
    end
    local pasted = rest == '[200~' and 'pasted text starts here' or rest == '[201~' and 'pasted text ends here'
    local pressed = key(rest)
    if pasted then
      return answer(pasted)
    elseif pressed and (rest:find('~$') or rest:find('^O') or rest:find('^%[1;') or rest:find('^%[%d+;?%d*u$') or rest == '[Z' or util.mentions(ctx, about_keys)) then
      return { title = 'terminal code', short = pressed, rows = { { 'sent for', pressed } } }
    end
    return control(rest)
  end,
}

-- zsh writes escape as ^[
local binding = {
  name = 'terminal code',
  rank = 0,
  find = function(line, init, ctx)
    if ctx.asked or ctx.lower:find('bind', 1, true) or ctx.lower:find('key', 1, true) then
      return line:find('%^%[[%[O]?[%d;]*[%a~]', init)
    end
  end,
  explain = function(text, ctx, _, e)
    if #text == 3 and not ctx.line:find('^["\'%s]', e + 1) and e < #ctx.line then
      return -- ^[a-z]
    end
    local pressed = key(text:sub(3))
    return pressed and { title = 'terminal code', short = pressed, rows = { { 'sent for', pressed } } }
  end,
}

---@type whatis.Kind[]
return { command, code, binding }
