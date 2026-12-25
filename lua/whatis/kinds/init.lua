-- the order here is the order answers show up in when a value could be several things
local kinds = {}
for _, name in ipairs({
  'typed', 'options', 'commands', 'cron', 'calendar', 'records', 'targets', 'ciphers', 'css', 'ids', 'versions', 'windows', 'exits', 'errors', 'lints', 'codes', 'devices', 'keys', 'names', 'words', 'kubernetes', 'locales', 'git', 'standards', 'printf', 'dates', 'time', 'network', 'files', 'support', 'colors', 'escapes', 'shell', 'batch', 'text', 'regex',
  'numbers', 'decimals',
}) do
  vim.list_extend(kinds, (require('whatis.kinds.' .. name))) -- without the path that lua 5.4 also returns
end
return kinds
