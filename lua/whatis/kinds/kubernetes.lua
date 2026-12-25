-- CrashLoopBackOff, Init:0/2, 0/3 nodes are available, imagePullPolicy: Always and node.kubernetes.io/disk-pressure
local util = require('whatis.util')

---@class whatis.Term
---@field text string
---@field hint? string
---@field noted? boolean whether something is wrong, so it gets a note
---@field vague? boolean whether the name means other things elsewhere

local data, terms

-- each list by its names
local function load()
  data = require('whatis.kubernetes')
  terms = { names = {}, status = {}, volumes = {}, labels = {}, settings = {}, gone = {}, moved = {} }
  local function add(to, list, noted)
    for vague, name, text in list:gmatch('(%??)(%S+) ([^\n]+)') do
      local first, hint = text:match('^(.-) | (.+)$')
      to[name] = { text = first or text, hint = hint, noted = noted, vague = vague ~= '' }
    end
  end
  add(terms.names, data.trouble, true)
  add(terms.names, data.fine)
  add(terms.status, data.status, true)
  add(terms.status, data.calm)
  add(terms.volumes, data.volumes)
  add(terms.labels, data.labels)
  add(terms.gone, data.gone)
  add(terms.moved, data.moved)
  for key, word, text in data.settings:gmatch('(%S+) (%S+) ([^\n]+)') do
    key = key:lower()
    terms.settings[key] = terms.settings[key] or {}
    terms.settings[key][word] = { text = text }
  end
end

---@param term whatis.Term
---@param rank? integer
---@return whatis.Answer
local function answer(term, rank)
  return { title = 'kubernetes', short = term.noted and term.text or nil, rows = { { 'means', term.text }, term.hint and { 'more', term.hint } or nil }, rank = rank }
end

local around = { 'kube', 'k8s', '%f[%w]pods?%f[%W]', 'karpenter', 'openshift', 'containerd', '%f[%w]helm', '%f[%w]argo', '%f[%w]eks%f[%W]', '%f[%w]gke%f[%W]', '%f[%w]aks%f[%W]' }

-- whether the line, the name of the file or the top of it has to do with kubernetes
local function here(ctx)
  if ctx.ft == 'kubectl' or util.mentions(ctx, around) or ctx.path:lower():find('kube') or ctx.path:find('k8s') then
    return true
  end
  for i, line in ipairs(ctx.lines()) do
    if line:find('^%s*"?apiVersion"?:') then
      return true
    elseif i > 300 then
      break
    end
  end
  return false
end

-- 1 insufficient cpu, 2 node(s) had untolerated taint {node.kubernetes.io/disk-pressure: }
local function nodes(text, all)
  local rows, first, busy = {}, {}, false
  local reasons = ', ' .. text:gsub('%s*%.?%s*$', ''):gsub("''", "'") -- yaml writes didn''t
  local function add(count, reason)
    local said = reason
    for _, one in ipairs(data.nodes) do
      local from, _, what = reason:find(one[1])
      if from then
        local label = terms.labels[what and what:gsub('/$', '') or '']
        said = one[2]:format(what == 'ephemeral-storage' and 'disk' or label and label.text or what)
        busy = busy or what == 'cpu' or what == 'memory'
        local taint = one[1] == 'taint' and reason:match('{([^:}]+)')
        said = taint and said .. ': ' .. (terms.labels[taint] and terms.labels[taint].text or taint) or said
        break
      end
    end
    rows[#rows + 1] = { count and count .. (count == '1' and ' node' or ' nodes') or 'why', said }
    first[#first + 1] = said .. (count and count ~= all and (' (%s)'):format(count) or '')
  end
  local init = 1
  while true do
    local from, to, count = reasons:find('^,%s+(%d+)%s+', init)
    local e = reasons:find(',%s+%d+%s', init + 1) or #reasons + 1
    if from then
      add(count, reasons:sub(to + 1, e - 1))
    elseif init == 1 and #reasons > 2 then -- this one is about all of them
      local reason = reasons:sub(3, e - 1)
      add(nil, reason:find('unbound immediate') and 'a claim of the pod has no volume yet. kubectl describe pvc says why' or reason)
    end
    if e > #reasons then
      break
    end
    init = e
  end
  return rows, #first > 0 and 'no node fits: ' .. table.concat(first, ', ') or 'no node fits', busy
end

local ready = '%f[%w](%d+)/(%d+)%s+()(%u[%w:/.-]*)()%s+%d+%f[%s%z]'

---@param ctx whatis.Context
---@return whatis.Found[]
local function search(ctx)
  local line, lower, found, taken, told = ctx.line, ctx.lower, {}, {}, nil
  if not terms then
    load()
  end
  local function add(s, e, it)
    if not taken[s] then
      taken[s] = true
      found[#found + 1] = { s = s, e = e, answer = it }
    end
  end

  if ctx.asked and data.modes[line] then
    add(1, #line, { title = 'kubernetes', rows = { { 'means', terms.names[data.modes[line]].text }, { 'name', data.modes[line] } } })
  end

  -- why the scheduler has no node for a pod
  local init = lower:find('nodes are available', 1, true) and 1 or nil
  while init do
    local s, e, all = line:find('%f[%d]%d+/(%d+) nodes are available:?%s*', init)
    if not s then
      break
    end
    local stop = math.min(line:find('%.?%s*preemption:', e) or #line + 1, line:find('%.?%s+No preemption victims', e) or #line + 1, line:find('%.?%s+Preemption is not', e) or #line + 1, line:find('%.%s+no new claims', e) or #line + 1, line:find('["`\\]', e) or #line + 1, line:find("'[^%a']", e) or #line + 1, line:find("%.?'?%s*$", e) or #line + 1)
    local rows, short, busy = nodes(line:sub(e + 1, stop - 1), all)
    if busy then
      rows[#rows + 1] = { 'more', "what counts is what the pods there ask for (requests), and not what they use" }
    end
    if line:find('No preemption victims found', stop, true) then
      rows[#rows + 1] = { 'also', "no less important pod could go to make room" }
    end
    if stop > e + 1 then
      told = { title = 'kubernetes', short = short, rows = rows, rank = 0 }
      add(s, stop - 1, told)
    end
    local again = line:find('nodes are available', stop, true) -- the same thing about preemption
    init = again and line:find('%f[%d]%d+/%d+ nodes are available', again + 19) and again + 19 or nil
  end

  -- versions of the api that are gone
  local from, version = line:match('apiVersion["\']?%s*[:=]%s*["\']?()([%w.]+/v%d%l*%d*)')
  if not from then
    from, version = line:match('no matches for kind .- in version \\?"()([%w.]+/v%d%l*%d*)')
  end
  local gone = terms.gone[version]
  local old = gone or terms.moved[version]
  if old then
    local since, text = old.text:match('^(%S+) (.+)$')
    if gone then
      text = ('gone since kubernetes %s. %s'):format(since, text)
    else
      text = ('%s %s in %s since kubernetes %s. only newer things are still in here'):format(text, text:find(' and ') and 'are' or 'is', version:gsub('v1beta1$', 'v1'), since)
    end
    add(from, from + #version - 1, answer({ text = text, noted = gone and true or nil }))
  end

  -- messages, which also say what the word in front of them is about
  if #line > 20 and util.has(ctx, {
    'fail', 'back-off', 'probe ', 'oom encountered', 'multi-attach', 'unable to attach', 'error creating', 'unbound immediate', 'the node ', 'runasnonroot and', 'no endpoints', 'timed out waiting', 'localhost:8080',
    'to the server', 'storageclass.storage', 'no matches for kind', 'another operation', 'client.authentication', 'resource type', 'from server', 'no resources found', 'waiting to start', 'previous terminated', 'metrics', 'immutable', 'object has been modified',
  }) then
    for _, one in ipairs(data.messages) do
      local s, e = line:find(one[1])
      if s and not (one.vague and (told or not here(ctx))) and not (one.unless and gone and line:find(one.unless)) then
        local it = answer(terms.names[one[2]] or terms.status[one[2]] or { text = one[2], hint = one[4], noted = true })
        for _, why in ipairs(one[3] and data.why[one[3]] or {}) do
          if line:find(why[1], s) then
            table.insert(it.rows, 2, { 'why', why[2] })
            it.short = one[3] == 'probe' and why[2] .. '. ' .. it.short or it.rows[1][2] .. ': ' .. why[2]
            it.rows[3] = one[3] == 'probe' and it.rows[3] or nil -- the reason says more than the hint
            break
          end
        end
        add(s, e, it)
        told = told or it
        local code, stop = line:match('rpc error: code = ()%a+()', e)
        if not code then
          code, stop = line:match('statuscode: ()%d+()', e)
        end
        if code then -- which only says the same in one word
          add(code, stop - 1, vim.tbl_extend('force', it, { rank = 0 }))
        end
        if one[3] then
          break
        end
      end
    end
  end

  if ctx.ft == 'kubectl' and not told then -- a line of a log
    for _, one in ipairs(data.last) do
      local s, e = line:find(one[1])
      if s then
        add(s, e, answer({ text = one[2], noted = true }, 0))
        break
      end
    end
  end

  -- the status of a pod, behind how many of its containers are ready
  local s, e, up, all, from, word, to = line:find(ready)
  if s and line:sub(1, s - 1):gsub('%f[%w]pod/', ''):find('^[^%w]*[%l%d][%l%d.-]*%s+[%l%d.-]*%s*[^%w]*$') then
    local inner = word:match('^Init:(.+)$')
    local done, of = (inner or ''):match('^(%d+)/(%d+)$')
    local name = inner or word
    local kind, number = name:match('^(%a+):(%d+)$')
    local term = terms.names[name] or terms.status[name] or name:find('^OutOf%l') and { text = ('the node had no room for the %s it asks for when it got there'):format(line:match('^OutOf([%w./-]+)', from)), noted = true, hint = terms.names.OutOfcpu.hint }
    if done then
      term = { text = ('%s of %s init containers %s done'):format(done, of, done == '1' and 'is' or 'are'), noted = true, hint = 'if this takes long, kubectl logs -c with the name of the init container shows what it does' }
    elseif kind == 'ExitCode' or kind == 'Signal' then
      local why = kind == 'Signal' and 'it was stopped by signal ' .. number or 'it ended with exit code ' .. number
      term = { text = why, noted = true, hint = 'kubectl logs shows what it wrote' }
    elseif name == 'Running' and tonumber(up) < tonumber(all) then
      term = { text = ("it runs, but only %s of %s containers %s ready, so services send nothing to it"):format(up, all, up == '1' and 'is' or 'are'), noted = true, hint = 'kubectl describe pod says if its readiness probe fails' }
    end
    if term then
      local it = answer(term)
      if inner and not done then
        it.rows[#it.rows + 1] = { 'where', 'in an init container, which has to end well before the others start' }
        it.short = it.short and 'init container: ' .. it.short
      end
      add(from, to - 1, it)
    end
  end

  -- names of pods. their letters and digits come from a list without vowels, and without digits that look like letters
  for s, name, number, tail in line:gmatch('%f[%w]()(%l[%l%d.-]-)%-([23]%d%d%d%d%d%d%d)%f[%D]([%w-]*)') do ---@cast s any
    local minutes, random = tonumber(number), tail:match('^%-([bcdfghjklmnpqrstvwxz2456789]+)$')
    if minutes > 26000000 and minutes < 34000000 and (random and #random == 5 or tail == '' and (line:find('%s%d+/%d+%s') or lower:find('job', 1, true))) then
      local rows = { { 'cronjob', name } }
      vim.list_extend(rows, util.moment(minutes * 60, ctx))
      rows[#rows + 1] = { 'number', 'when this run was due, in minutes since 1970' }
      add(s, s + #name + #number + #tail, { title = 'job of a cronjob', rows = rows })
    end
  end
  for s, name, version, random in line:gmatch('%f[%w]()(%l[%l%d.-]-)%-([456789bcdf]+)%-([bcdfghjklmnpqrstvwxz2456789]+)%f[^%w-]') do ---@cast s any
    if #random == 5 and #version > 6 and #version < 11 then
      add(s, s + #name + #version + 6, { title = 'pod of a deployment', rows = { { 'deployment', name }, { 'version', version .. ', a new one each time its pod template changes' }, { 'pod', random .. ', which is random' } } })
    end
  end

  -- volumes and claims, which have their size and who may use them in the same line
  local size, mode = line:match('%s()%d+%.?%d*[KMGTP]i%s+()R[WO][OXP]+')
  if size then
    local short = line:match('^R[WO][OXP]+', mode)
    for part in short:gmatch('R[WO][OX]P?') do
      local name = data.modes[part]
      if name then
        add(mode, mode + #part - 1, { title = 'kubernetes', rows = { { 'means', terms.names[name].text }, { 'name', name } } })
      end
    end
    local at, state = line:match('^%S+%s+()(%u%l+)%s')
    if not terms.volumes[state] then
      at, state = line:match('^%S+%s+%S+%s+()(%u%l+)%s')
    end
    if not terms.volumes[state] then
      at, state = line:match('^R[WO][OXP]+%s+%u%l+%s+()(%u%l+)%s', mode)
    end
    local term = terms.volumes[state]
    if term then
      add(at, at + #state - 1, answer({ text = term.text, hint = term.hint, noted = state ~= 'Bound' and state ~= 'Available' }))
    end
    local policy, how = line:match('^R[WO][OXP]+%s+()(%u%l+)%s', mode)
    local setting = terms.settings.reclaimpolicy[how]
    if setting then
      add(policy, policy + #how - 1, answer(setting))
    end
  elseif line:find('%sPending%s') then
    local at = line:match('^[%l%d][%l%d./-]*%s+[%l%d./-]*%s*()Pending%s%s%s%s%s%s%s%s%s%s+[%w<]')
    if at then
      add(at, at + 6, answer({ text = terms.volumes.Pending.text, hint = terms.volumes.Pending.hint, noted = true }))
    end
  end

  -- kubectl get ns, nodes, jobs, svc and hpa
  local at, state = line:match('^[%l%d][%l%d./-]*%s+()(%u%l+)%s+%d+%l%w*%s*$')
  if state == 'Terminating' then
    add(at, at + #state - 1, answer({ text = 'everything in it gets deleted first', noted = true, hint = "if it stays like this, something in it has a finalizer, or a part of the api doesn't answer. kubectl describe namespace says which" }))
  end
  at = line:match('^[%l%d][%l%d./-]*%s+()NotReady[%s,].*%sv1%.%d+%.%d+')
  if at then
    add(at, at + 7, answer({ text = "the node isn't healthy, or it stopped reporting. most pods leave it after 5 minutes", noted = true, hint = 'kubectl describe node says why' }))
  end
  at = line:match('^[%l%d][%l%d./-]*%s+[%l%d./-]*%s*()Failed%s+%d+/%d+%s+%d')
  if at then
    add(at, at + 5, answer({ text = 'the job gave up, because its pods failed too often or took too long', noted = true, hint = 'kubectl describe job says which of them' }))
  end
  at = line:match('LoadBalancer%s+%S+%s+()<pending>')
  if at then
    add(at, at + 8, answer({ text = 'nothing has given it an address yet', noted = true, hint = 'the cloud does that. clusters without one need something like metallb for it' }))
  end
  at = line:match('^%s*Endpoints:%s+()<none>')
  if at then
    add(at, at + 5, answer({ text = 'no pod that is ready has the labels the service looks for', noted = true, hint = 'kubectl get pods -l with the selector of the service shows which ones it finds' }))
  end
  at, state = line:match('^%s+Exit Code:%s%s%s%s+()(%d+)%s*$')
  if state == '128' or state == '255' then
    local text = state == '128' and "it couldn't be started, the message above says why" or 'nobody saw how it ended, often because the node was restarted. or the program itself ended with -1'
    add(at, at + 2, { title = 'exit code', short = text, rows = { { 'means', text } }, rank = 0 })
  end
  local usage
  usage, at = line:match('()<unknown>/%d+[%d.]*[%%mKMG]?i?()')
  if usage then
    local term = terms.names.FailedGetResourceMetric
    add(usage, at - 1, answer(term))
  end
  for from, port, node, last in line:gmatch('%f[%w]()(%d+):(3[012]%d%d%d)/%u+()') do
    add(from, last - 1, { title = 'kubernetes', rows = { { 'means', ('port %s of the service, and port %s on every node'):format(port, node) } } })
  end

  -- names, and the ones that only count at the right place
  local event = line:match('%f[%w]Normal["\']?%s+()%u') or line:match('%f[%w]Warning["\']?%s+()%u')
  local reason = lower:match('%f[%w]reason["\']?%s*[:=]%s*["\'\\]*()%a')
  for s, word in line:gmatch('%f[%w_]()(%u%w%w%w+)%f[^%w_]') do ---@cast s any
    local term, rank = terms.names[word], nil
    local ends = s + #word
    local place = s == event or s == reason and (line:find('^["\'\\`,;}%]]', ends) or line:find('^%s%s', ends) or line:find('^%s*$', ends))
    if word == 'OutOfephemeral' and line:find('^%-storage', ends) then
      word, term = 'OutOfephemeral-storage', terms.names['OutOfephemeral-storage']
    elseif term then
      rank = term.vague and not place and not here(ctx) and 2 or nil
    elseif place or ctx.asked and line == word then
      term = data.events[word] and (s == event or not terms.status[word]) and { text = data.events[word] } or terms.status[word]
      rank = not (s == event and line:find('^%s%s', ends) or line:find('^%s*Reason:%s%s%s') or place and (term and not term.vague or here(ctx))) and 2 or nil
    end
    if term and word == 'Error' and s ~= event then -- kubectl describe has the exit code right below it
      term = { text = term.text, hint = term.hint }
    end
    if term then
      add(s, s + #word - 1, s == event and told or answer(term, rank))
    end
  end
  if lower:find('duringscheduling', 1, true) then
    for s, word in line:gmatch('()(%l+DuringSchedulingIgnoredDuringExecution)') do ---@cast s any
      if terms.names[word] then
        add(s, s + #word - 1, answer(terms.names[word]))
      end
    end
  end

  -- settings with their value
  for key, s, word in line:gmatch('(%a[%a ]*)["\']?%s*:%s*["\']?()(%u%a+)%f[^%w_]') do ---@cast s any
    key = key:gsub(' ', ''):lower()
    local setting = terms.settings[data.same[key] or key]
    if setting and setting[word] then
      local short = key == 'type' or key == 'action' or key == 'operator' or key == 'effect' or key == 'medium'
      add(s, s + #word - 1, answer(setting[word], short and not here(ctx) and 2 or nil))
    end
  end

  -- labels, annotations and taints. only the ones that a node has now get a note
  if line:find('/', 1, true) then
    local on_node = line:find('^Taints:') or line:find('^%s+[%w.-]+/[%w-]+:No%u%l+$')
    for s, word in line:gmatch('%f[%w]()(%w[%w.-]*%.%l+/%w[%w._-]*)') do ---@cast s any
      local term = terms.labels[word]
      local role = not term and word:match('^node%-role%.kubernetes%.io/(.+)$')
      if term then
        local bad = on_node and word:find('^node%.') and not word:find('type$') and not word:find('build$')
        add(s, s + #word - 1, answer({ text = term.text, noted = bad and true or nil }))
      elseif role then
        add(s, s + #word - 1, answer({ text = 'the node has the role ' .. role }))
      end
    end
  end
  for _, word in ipairs({ 'foregroundDeletion', 'CriticalAddonsOnly' }) do
    local s, e = line:find(word, 1, true)
    if s then
      add(s, e, answer(terms.labels[word]))
    end
  end

  return found
end

local find, explain = util.all_at_once(search)

---@type whatis.Kind[]
return { { name = 'kubernetes', rank = 1, find = find, explain = explain } }
