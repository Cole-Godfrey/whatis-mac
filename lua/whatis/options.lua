-- vim's options, and what their letters and words mean, like formatoptions=jcroql and completeopt=menuone,noselect
local util = require('whatis.util')

local M = {}

-- a line has the long name, the short name, how to read the value (: is only on or off) and what the option does.
-- its letters or words are in the lines below it, two spaces further in.
-- # is the value, or what's in #{ } if that isn't known, and ## is only a #
local data = [=[
aleph al = the number of the first hebrew letter
allowrevins ari : ctrl-_ in insert mode turns the direction of the text around
ambiwidth ambw = how wide letters are that some fonts draw wide, like ☆
  single one column
  double two columns
antialias anti : draws smooth letters on a mac
arabic arab : sets up everything for arabic
arabicshape arshape : joins arabic letters the way they get written
autochdir acd : goes to the folder of each file you open
autocomplete ac : shows completions while you type
autocompletedelay acl = completions show up after # ms
autocompletetimeout act = gives the first source of completions # ms, and slower ones less
autoindent ai : a new line starts as far in as the one above
autoread ar : loads a file again when another program has changed it
autoshelldir asd : goes to the folder that the shell in a terminal window is in
autowrite aw : saves the file before commands like :make and :next
autowriteall awa : saves the file before :edit and :quit too
background bg = colors for a #{light or dark} background
backspace bs =list what backspace can delete in insert mode
  indent the indent that vim added
  eol the end of the line above, so the lines get joined
  start what was there before insert mode started
  nostop like start, and ctrl-w and ctrl-u don't stop there either
  0 only what you typed since insert mode started
  1 the same as indent,eol
  2 the same as indent,eol,start
  3 the same as indent,eol,nostop
  "" only what you typed since insert mode started
backup bk : keeps the old version of a file when you save it
backupcopy bkc =list how vim makes the backup when it saves a file
  yes copies the file and writes into the old one, so links and owners stay
  no renames the old file and writes a new one
  auto one of the two, whatever works better
  breaksymlink a symlink turns into a file of its own
  breakhardlink a hard link turns into a file of its own
backupdir bdir =dirs where backups go
backupext bex = the ending of backups
backupskip bsk =globs files that get no backup
balloondelay bdlay = tooltips show up after # ms
ballooneval beval : shows tooltips in gvim
balloonevalterm bevalterm : shows tooltips in a terminal
balloonexpr bexpr = what the tooltip says
belloff bo =list when vim doesn't beep
  all never beeps
  backspace backspace has nothing to delete
  cursor the cursor can't go further in insert mode
  complete completion finds nothing in the dictionary or thesaurus
  copy ctrl-y or ctrl-e has nothing to copy
  ctrlg a wrong key comes after ctrl-g in insert mode
  error any other error
  esc esc in normal mode
  ex Q in visual mode
  hangul does nothing
  insertmode esc with insertmode on
  lang a script in lua, tcl or scheme asks for a beep
  mess g< has nothing to show
  showmatch a bracket has no other one
  operator an operator gets no text
  register the register after ctrl-r doesn't exist
  shell a shell command beeps
  spell z= fails
  term a terminal window beeps
  wildmode there are more matches on the command line
  "" always beeps
binary bin : opens and saves the file byte by byte, without touching line ends
bomb : the file starts with a byte order mark
breakat brk =plain linebreak can wrap a line at these letters
breakindent bri : a wrapped line goes on as far in as it started
breakindentopt briopt =list how breakindent works
  min:# leaves # columns for the text at least
  shift:# the wrapped part goes # columns further in
  sbr shows showbreak in front of the indent
  list:# goes # columns further in for list items
  list:-1 lines up with the text of a list item
  column:# goes on at column #
browsedir bsdir = the folder that the file dialog of gvim starts in
  last the last one used
  buffer the one of the file
  current the one vim is in
bufhidden bh = what happens to the buffer when no window shows it anymore
  hide it stays loaded
  unload its text gets unloaded, with the changes in it
  delete it gets unloaded and leaves the list, like with :bdelete
  wipe it's gone completely, like with :bwipeout
buflisted bl : the buffer is on the list that :ls shows
buftype bt = what sort of buffer this is
  acwrite a plugin saves it instead of vim
  help a help page
  nofile it doesn't belong to a file and never gets saved
  nowrite it doesn't get saved
  prompt a prompt with a line to type into, for plugins
  popup a popup window
  quickfix a list of errors or places
  terminal a terminal
busy = above 0 the status line shows that the buffer is busy
casemap cmp =list how letters turn into upper and lower case
  internal the way vim does it, no matter what the system says
  keepascii a to z always work like in english, which matters in turkish
cdhome cdh : :cd without a folder goes home
cdpath cd =dirs where :cd looks for a folder
cedit = the key that opens the window with old commands, while you type one
channel = the job or terminal that belongs to this buffer
charconvert ccv = turns a file from one encoding into another
chistory chi = keeps the last # quickfix lists
cindent cin : indents like c code
cinkeys cink =cinkeys what indents the line again while you type, with cindent
  "" nothing
cinoptions cino =cino how cindent indents
  > one step goes #in
  e if { is at the end of a line, the block goes #in
  n without {, the line after an if or while goes #in
  f the { of a function goes #in from the left side
  { other { go #in
  } a } goes #in from its {
  ^ code in a function goes #in, if the { is in the first column
  L goto labels go #out
  : case labels go #in from the switch
  = code after a case label goes #in from the label
  l lines up with the case label instead of the code after it
  b lines up break with its case
  g public: and private: in c++ go #in from the block
  h code after public: and private: goes #in from them
  N code in a namespace goes #in, compared to other blocks
  E code in extern "C" goes #in, compared to other blocks
  p parameters of old functions, below the name, go #in
  t the type of a function on its own line goes #in
  i base classes and initializers in c++ go #in, on a line of their own
  + a line that continues the one above goes #in
  c comment lines go #in from the start of the comment
  C uses c even if there's text after the start of the comment
  / comment lines go #in, compared to the code
  ( after an open ( the next line goes #in
  (0 after an open ( the next line lines up with the text after it
  u after a second open ( the next line goes #in
  u0 after a second open ( the next line lines up with the text after it
  U uses ( and u even if the ( is the first thing in its line
  w lines up right after the (, not with the first letter after it
  W after a ( at the end of a line, the next line goes #in from the start of that line
  k after the ( of an if, for or while the next line goes #in from its start
  m lines up a ) at the start of a line with the line that has the (
  M lines up a ) at the start of a line with the line above
  j indents java classes without a name right
  J indents objects in javascript right
  ) looks for an open ( in the # lines above at most
  * looks for the start of a comment in the # lines above at most
  # lines with ## are comments, not #include or #define
  P indents #pragma like other code
cinscopedecls cinsd =plain the words that count as public: and private: in cinoptions
cinwords cinw =plain the line after one of these words goes further in
clipboard cb =list which clipboard copying and pasting use
  unnamed the text you selected last, "*. on macos and windows that's the clipboard
  unnamedplus the clipboard, "+
  autoselect selected text gets copied to "* right away
  autoselectplus selected text gets copied to "+ right away
  autoselectml the same for text selected with the mouse outside of visual mode
  exclude:# doesn't connect to x11 or wayland if the name of the terminal fits #{this pattern}
  html pastes and copies html as it is
  "" y, d and p only use registers inside vim
clipmethod cpm =list ways to reach the clipboard, the first one that works counts
  wayland wayland's
  x11 the one of x11
  gui the one of gvim
  other any other
cmdheight ch = the command line is # lines high
  0 there's only a command line while you type one
cmdwinheight cwh = the window with old commands is # lines high
colorcolumn cc =columns marks these columns, so you can see where a line gets too long
  "" no column
columns co = vim is # columns wide
comments com =comments how comments look, so vim can continue and wrap them
commentstring cms = turns a line into a comment. %s is the line
compatible cp : works like vi, without most of what vim added
complete cpt =complete where ctrl-n and ctrl-p look for words
  . this buffer
  w other windows
  b other loaded buffers
  u unloaded buffers
  U buffers that aren't on the list
  k the files in dictionary
  kspell words of the spell checker
  s the files in thesaurus
  i this file and the ones it includes
  d names defined in this file and the ones it includes
  ] tags
  t tags
  f names of buffers
  F the function in completefunc
  o the function in omnifunc
completefunc cfu = the function that ctrl-x ctrl-u asks for completions
completefuzzycollect cfc =list fuzzy completion finds all sorts of matches from the start, for these
  keyword words
  files names of files
  whole_line whole lines
completeitemalign cia =list the order of the columns in the completion menu
  abbr the word
  kind what it is, like a function
  menu more about it
completeopt cot =list how completion works in insert mode
  menu shows a menu if there's more than one match
  menuone shows the menu for a single match too
  popup shows more about the chosen match in a small window
  preview shows more about the chosen match in the preview window
  popuphidden like popup, but hidden until a script shows it
  noinsert only fills something in once you choose it
  noselect doesn't choose the first match for you
  longest only fills in what all matches start with
  fuzzy matches can have other letters in between
  nosort keeps the order, even if a match further down fits better
  nearest starts with the matches closest to the cursor
  preinsert shows the rest of the first match after the cursor
  preselect starts with the match that the language server prefers
  pathopt looks in the folders of path too, for names of files
  "" no menu
completepopup cpp =plain how the window of completeopt=popup looks
completeslash csl = the slash that completion puts into paths on windows
  slash /
  backslash \
completetimeout cto = ctrl-n looks for words for # ms at most
  0 ctrl-n looks for as long as it takes
concealcursor cocu =flags hidden text stays hidden in the line of the cursor, in these modes
  n normal
  v visual
  i insert
  c command line
  "" shows all of the text in the line of the cursor
conceallevel cole = what happens to text that can be hidden, like ** in markdown
  0 it gets shown
  1 it becomes a single character
  2 it's hidden, or another character shows up instead
  3 it's hidden, always
confirm cf : asks what to do with changes instead of saying no
copyindent ci : copies the tabs and spaces of the indent above exactly
cpoptions cpo =flags things that work the way they did in vi
  a :read with a name makes that file the alternate file
  A :write with a name makes that file the alternate file
  b \| ends a mapping
  B a backslash means nothing in a mapping
  c the next search starts after the match, so matches don't overlap
  C a line that starts with \ doesn't continue the one above
  d ./ in tags is the folder vim is in, not the one of the file
  D ctrl-k doesn't work after r, f and t
  e :@r always presses enter at the end
  E y, d and c without any text are an error
  f :read with a name gives it to a buffer that has none
  F :write with a name gives it to a buffer that has none
  g :edit without a name goes to the first line
  H I on a line with only spaces goes in front of the last one
  i a file counts as changed if you stop it while it loads
  I the indent of an empty line stays when you move up or down
  j with joinspaces, J only puts two spaces after a dot
  J a sentence ends with two spaces
  k mappings don't know what a key sends to the terminal
  K a mapping doesn't wait for the rest of a key
  l a backslash in [] is only a backslash in a search
  L with list on, a tab counts as two columns
  m showmatch always waits half a second
  M % ignores backslashes
  n wrapped lines start below the line numbers
  o the offset of a search, like the e in /x/e, gets forgotten
  O doesn't warn if someone else created the file in the meantime
  p indents lisp like vi
  P :write >> with a name gives it to a buffer that has none, with F
  q J leaves the cursor where the first two lines got joined
  r . after a search uses the newest search, not the old one
  R a filter like ! removes marks
  s a buffer gets its options when you go there for the first time
  S a buffer gets its options each time you go there
  t n goes on with the search of a tag
  u u undoes the undo too, like in vi
  v deleted letters stay visible until insert mode ends
  w cw on a space only changes that space
  W :w! doesn't write over a readonly file
  x esc runs the command you're typing
  X R with a count deletes the old text only once
  y . repeats y too
  Z :w! doesn't turn readonly off
  z cw and d have their exceptions, like cw leaving the space alone
  _ cw leaves the space after the word alone
  ! . runs the last shell command again, whatever it was
  $ c puts a $ at the end of what you change, and doesn't delete it at once
  % % doesn't know about #if and quotes
  - k fails if there aren't enough lines above, instead of going to the first
  + :write with a name counts as saving the file
  * :* runs a register, like :@
  < mappings don't know names like <Tab>
  > what gets added to a register starts on a new line
  ; ; after t stays in front of the same letter
  ~ :cd doesn't follow symlinks
  # a count in front of D, o and O does nothing
  & the swap file stays after :preserve
  \ a backslash in [] is always only a backslash
  / % in :s is the text it was replaced with last time
  { { and } stop at a { at the start of a line too
  . :cd fails if there are changes
  | $LINES and $COLUMNS decide how big vim is
cryptmethod cm = how :X encrypts the file
  zip like old zip files, easy to break
  blowfish blowfish with a mistake in it, don't use it
  blowfish2 blowfish, without a check for changes
  xchacha20 xchacha20 from libsodium, replaced by xchacha20v2
  xchacha20v2 xchacha20 from libsodium, the strongest one
cscopepathcomp cspc = shows the last # parts of a path from cscope
cscopeprg csprg = the program for cscope
cscopequickfix csqf =plain what goes to the quickfix list from cscope
cscoperelative csre : paths from cscope start at the folder of its file
cscopetag cst : tags come from cscope too
cscopetagorder csto = where :cstag looks first
  0 in cscope, then in tags
  1 in tags, then in cscope
cscopeverbose csverb : says whether a cscope file could be added
cursorbind crb : the cursor moves along with other windows that have this on
cursorcolumn cuc : marks the column of the cursor
cursorline cul : marks the line of the cursor
cursorlineopt culopt =list what cursorline marks
  line the whole line
  screenline only the row of a wrapped line the cursor is in
  number the line number
  both the line and its number
debug =list shows errors that vim hides otherwise
  msg as a message
  throw as an error that stops the script
  beep says something instead of only beeping
define def =plain a line that defines something, like #define, for [d and others
delcombine deco : backspace and x delete an accent without its letter
dictionary dict =plain files with words, for ctrl-x ctrl-k
diff : compares this window with the others that have this on
diffanchors dia =plain lines that belong together in a diff
diffexpr dex = what makes the diff, instead of vim
diffopt dip =list how diffs work
  internal uses vim's own diff instead of a program
  filler adds empty lines so both sides stay next to each other
  context:# shows # lines around a change, the rest is folded
  iblank ignores blank lines
  icase ignores upper and lower case
  iwhite ignores how many spaces there are
  iwhiteall ignores all spaces
  iwhiteeol ignores spaces at the end of a line
  horizontal opens diffs above each other
  vertical opens diffs side by side
  closeoff turns the diff off when only one window is left
  hiddenoff turns the diff off for a buffer that no window shows
  foldcolumn:# the column for folds is # wide
  followwrap doesn't touch wrap
  indent-heuristic moves changes so that they fit the indent, like git does
  algorithm:myers compares the usual way
  algorithm:minimal takes longer to find the smallest diff
  algorithm:patience starts with lines that are there only once, often easier to read
  algorithm:histogram like patience, but takes rare lines too
  linematch:# lines up similar lines in changes of up to # lines
  inline:none doesn't mark what changed within a line
  inline:simple marks everything from the first to the last change in a line
  inline:char marks each letter that changed
  inline:word marks each word that changed
  anchor lines up the lines in diffanchors
digraph dg : e, backspace and : make ë
directory dir =dirs where swap files go
display dy =list how vim shows what doesn't fit
  lastline as much of a long last line as there's room for, with @@@ at the end
  truncate as much of a long last line as there's room for, with @@@ in the last row
  uhex unprintable characters look like <1b>
  msgsep does nothing anymore
eadirection ead = what equalalways makes equal
  ver the height
  hor the width
  both height and width
edcompatible ed : the g and c of :s stay on until the next one
emoji emo : emoji are two columns wide
encoding enc = vim uses #{this encoding} inside
endoffile eof : the file ends with ctrl-z
endofline eol : the last line of the file has a line end
equalalways ea : all windows get the same size when one opens or closes
equalprg ep = the program that = runs to indent
errorbells eb : beeps for error messages
errorfile ef = the file that :cfile reads errors from
errorformat efm =errors how vim finds the place in an error
esckeys ek : arrow keys work in insert mode
eventignore ei =plain autocommands that don't run
eventignorewin eiw =plain autocommands that don't run for this window
expandtab et : the tab key writes spaces
exrc ex : reads settings from the folder you start vim in, like .nvim.lua and .exrc
fileencoding fenc = the file gets saved as #{this encoding}
fileencodings fencs =plain which encodings vim tries when it opens a file, in this order
fileformat ff = how the lines of the file end
  unix \n
  dos \r\n
  mac \r
fileformats ffs =list which line ends vim looks for when it opens a file, new files get the first
  unix \n
  dos \r\n
  mac \r
fileignorecase fic : upper and lower case don't matter in names of files
filetype ft = the file is #{this}, for colors, indenting and plugins
fillchars fcs =chars what vim draws things with
  stl the empty part of the status line
  stlnc the empty part of the status line of other windows
  wbr the empty part of the bar on top of a window
  horiz the line between windows above each other
  horizup where a line goes up from there
  horizdown where a line goes down from there
  vert the line between windows side by side
  vertleft where a line goes left from there
  vertright where a line goes right from there
  verthoriz where both lines cross
  fold the rest of the line of a closed fold
  foldopen the start of an open fold
  foldclose a closed fold
  foldsep the lines of an open fold
  foldinner the level of a fold, when the column is too narrow
  diff lines that are missing in a diff
  msgsep the line above long messages
  eob the lines after the end of the file
  lastline the rest of a long last line
  trunc the end of a match that's too long for the completion menu
  truncrl the same in text from right to left
  tpl_vert the line next to the panel of tabs
  "" the usual things
findfunc ffu = the function that finds files for :find
fixendofline fixeol : adds a missing line end to the last line when you save
foldclose fcl =list whether folds close again on their own
  all when the cursor leaves them
foldcolumn fdc =width the column that shows folds
  0 not there
  # # columns wide
  auto as wide as the folds need
  auto:# as wide as the folds need, up to # columns
foldenable fen : closed folds are closed. zi turns that on and off
foldexpr fde = says how deep the fold of each line is, for foldmethod=expr
foldignore fdi =plain lines that start with this go into the fold around them, for foldmethod=indent
foldlevel fdl = folds deeper than # are closed
foldlevelstart fdls = folds deeper than # are closed when you open a file
  -1 a file opens with the foldlevel there is
foldmarker fmr =plain the marks around a fold, for foldmethod=marker
foldmethod fdm = what makes folds
  manual you do, with zf
  indent how far in the lines are
  expr the function in foldexpr
  marker marks in the text, like {{{ and }}}
  syntax the rules for syntax colors
  diff text that is the same in a diff
foldminlines fml = folds with up to # lines don't close
foldnestmax fdn = folds go up to # levels deep, for foldmethod=indent and syntax
foldopen fdo =list what opens a closed fold when the cursor gets there
  all everything
  block ( { [[ and others
  hor moving sideways, like l, w and fx
  insert commands in insert mode
  jump far jumps, like G and gg
  mark jumps to a mark, and ctrl-o
  percent %
  quickfix :cnext, :make and others
  search a search, like / and n
  tag a jump to a tag
  undo u and ctrl-r
foldtext fdt = the text of a closed fold
  "" neovim shows the first line as it is, with its colors
follow : other cursors move along with the first one
formatexpr fex = what gq uses to format text
formatlistpat flp =plain how a list item starts, for the n in formatoptions
formatoptions fo =flags how vim wraps and formats text
  t wraps text at textwidth while you type
  c wraps comments at textwidth while you type
  r enter in a comment starts the next line as a comment too
  o o and O in a comment start the new line as a comment too
  / with o, only comments that begin at the start of the line count
  q gq formats comments too
  w a space at the end of a line means that the paragraph goes on
  a formats the paragraph again with every change
  n knows lists like 1. and lines up their text
  2 the second line decides how far in a paragraph goes
  v only wraps at a space you just typed
  b like v, and only if it was typed before textwidth
  l leaves lines alone that were too long before
  m can break between letters like 漢, without a space
  M J adds no space next to letters like 漢
  B J adds no space between two letters like 漢
  1 doesn't leave a word of one letter at the end of a line
  ] never goes over textwidth, for chinese and japanese
  j J takes out the comment sign of the second line
  p doesn't break after a dot with a single space, like in Mr. Smith
  "" none of it
formatprg fp = the program that gq runs
fsync fs : makes sure the file is on the disk after saving
gdefault gd : :s replaces every match in a line, and the g turns that off
grepformat gfm =errors how vim reads what grepprg finds
grepprg gp = the program that :grep runs
guicursor gcr =cursor how the cursor looks in each mode
  "" neovim leaves the shape of the cursor alone
guifont gfn = the font, in a window of its own
guifontset gfs = fonts for other alphabets, in gvim
guifontwide gfw = the font for wide letters, in a window of its own
guiheadroom ghr = leaves # pixels of the screen free above and below the window
guiligatures gli = letters that the font may join, in gvim
guioptions go =flags what gvim shows
  a selected text gets copied right away
  A the same for text selected with the mouse outside of visual mode
  P selected text goes to the clipboard, "+
  c asks questions in the command line instead of a window
  d dark window
  e tabs of the system instead of a line of text
  f gvim keeps the terminal busy until it's closed
  F a footer
  g menu items that don't work now are grey instead of gone
  i an icon
  m the menu
  M doesn't load the menu at all
  T the toolbar
  t menus can be torn off
  r a scrollbar on the right
  R a scrollbar on the right if there are windows side by side
  l a scrollbar on the left
  L a scrollbar on the left if there are windows side by side
  b a scrollbar at the bottom
  h the scrollbar at the bottom is only as wide as the line of the cursor needs
  v buttons in dialogs are below each other
  p for some window managers of x11 where the cursor looks wrong
  k the window keeps its size when a scrollbar or the toolbar comes and goes
  ! shell commands run in a terminal window inside of vim
  "" only the text
guitablabel gtl =bar what a tab says, in gvim
guitabtooltip gtt =bar the tooltip of a tab, in gvim
helpfile hf = the first help page
helpheight hh = the help window is # lines high at least
helplang hlg =plain languages for help pages
hidden hid : you can leave a file without saving it
highlight hl =plain which colors the parts of vim get
history hi = remembers the last # commands and searches
hkmap hk : hebrew keyboard
hkmapp hkp : hebrew keyboard where letters are where they sound the same
hlsearch hls : marks all matches of a search
icon : the icon of the window gets a name
iconstring =bar the name of the icon of the window
ignorecase ic : upper and lower case don't matter in a search
imactivatefunc imaf = the function that switches the input method
imactivatekey imak = the key that switches the input method
imcmdline imc : the input method is on when you start typing a command
imdisable imd : never uses the input method
iminsert imi = what types other languages in insert mode
  0 nothing
  1 the keymap of vim
  2 the input method of the system
imsearch ims = what types other languages in a search
  -1 the same as in insert mode
  0 nothing
  1 the keymap of vim
  2 the input method of the system
imstatusfunc imsf = the function that says whether the input method is on
imstyle imst = where the input method shows what you type
  0 in the text itself
  1 on top of the text
inccommand icm = shows what :s will do while you type it
  nosplit right in the text
  split in the text, and all changes in a window below
  "" nothing until you press enter
include inc =plain a line that includes a file, like #include
includeexpr inex = turns the name after an include into a path, for gf
incsearch is : shows the match while you type a search
indentexpr inde = says how far in a line goes
  "" nothing, so cindent, smartindent or autoindent decide
indentkeys indk =cinkeys what indents the line again while you type, with indentexpr
  "" nothing
infercase inf : a completion takes over the case of what you typed
insertmode im : always starts in insert mode and goes back to it
isexpand ise =plain text in front of the cursor that starts a completion
isfname isf =letters what counts as part of a file name, for gf
isident isi =letters what counts as part of a name
iskeyword isk =letters what counts as part of a word, for w, * and ctrl-n
isprint isp =letters which characters can be shown as they are
joinspaces js : J puts two spaces after a sentence
jumpoptions jop =list how ctrl-o and ctrl-i work
  stack a new jump drops the ones you went back over, like in a browser
  view scrolls to where the window was too
  clean leaves out buffers that aren't loaded anymore
key = the password for an encrypted file
keymap kmp = types with the keyboard of another language, #{this one}
keymodel km =list what shift does with the arrow keys
  startsel shift and an arrow key start a selection
  stopsel an arrow key without shift ends it
keyprotocol kpc =plain how terminals report keys. kitty and mok2 can tell more keys apart
keywordprg kp = what K runs for the word under the cursor
langmap lmap =plain which key stands for which command, for other keyboards
langmenu lm = the language of the menu
langnoremap lnr : langmap doesn't touch the keys that a mapping gives
langremap lrm : langmap also changes the keys that a mapping gives
laststatus ls = when the last window has a status line
  0 never
  1 if there's more than one window
  2 always
  3 always, and it's the only one, for all windows
lazyredraw lz : doesn't draw anything while a macro runs
lhistory lhi = keeps the last # location lists of a window
linebreak lbr : wraps long lines between words instead of within them
lines = vim is # lines high
linespace lsp = # pixels between lines
lisp : indents lisp, and - is part of a word
lispoptions lop =list how lisp gets indented
  expr:0 the way vi does it
  expr:1 with indentexpr
lispwords lw =plain words that change how lisp gets indented
list : shows tabs, spaces at the end and so on, with listchars
listchars lcs =chars what list shows
  eol the end of each line
  tab tabs
  space spaces
  multispace several spaces in a row
  lead spaces at the start of a line
  leadmultispace several spaces at the start of a line
  leadtab tabs at the start of a line
  trail spaces at the end of a line
  extends the last column, if the line goes on there
  precedes the first column, if the line starts further left
  conceal hidden text, with conceallevel=1
  nbsp spaces that a line can't break at
loadplugins lpl : loads plugins when vim starts
macligatures : draws ligatures, in macvim
macmeta mmta : alt is a key for mappings, in macvim
magic : . and * have a meaning in a search without a backslash
makeef mef = the file that :make writes errors to
makeencoding menc = the encoding of what :make says
makeprg mp = the program that :make runs
matchpairs mps =pairs brackets that % jumps between
matchtime mat = showmatch shows the other bracket for # tenths of a second
maxcombine mco = shows up to # accents on a letter
maxfuncdepth mfd = functions can call each other # levels deep
maxmapdepth mmd = a mapping can lead to another one # times
maxmem mm = a buffer gets # kb of memory at most
maxmempattern mmp = a search gets # kb of memory at most
maxmemtot mmt = all buffers get # kb of memory at most
maxsearchcount msc = counts up to # matches of a search
menuitems mis = a menu has # items at most
messagesopt mopt =list how messages show up
  hit-enter waits for enter after a long message
  history:# :messages remembers the last #
  maxheight:# a long message takes up # percent of the screen at most
  wait:# waits # ms after a long message
  pager:# #{this key} opens a long message in full
  timeout:# a message stays for # ms
  progress:c shows progress in the command line
mkspellmem msm =plain how much memory :mkspell uses
modeline ml : settings can be in the file itself, like in "vim: ts=2 et"
modelineexpr mle : settings in a file may run code
modelines mls = looks for settings in the first and last # lines of a file
modifiable ma : the text can be changed
modified mod : there are changes that aren't saved
more : stops when a list fills the screen
mouse =flags the mouse works in these modes
  a all of them
  n normal
  v visual
  i insert
  c command line
  h all of them, but only in help pages
  r when vim waits for enter or space
  "" the terminal handles the mouse, so selecting works like in other programs
mousefocus mousef : the window under the mouse becomes the current one
mousehide mh : the mouse disappears while you type
mousemodel mousem = what the right mouse button does
  extend makes the selection bigger
  popup opens a menu
  popup_setpos puts the cursor there and opens a menu
mousemoveevent mousemev : moving the mouse can be mapped, as <MouseMove>
mousescroll =list how far the mouse wheel goes
  ver:# # lines up or down
  hor:# # columns to the side
mouseshape mouses =plain how the mouse looks in each mode, in gvim
mousetime mouset = two clicks within # ms are a double click
nrformats nf =list which numbers ctrl-a and ctrl-x know, next to plain ones
  bin 0b101
  octal 007, which turns into 010
  hex 0xff
  alpha single letters, so a turns into b
  unsigned takes a - in front of a number for a dash
  blank only takes a - for a minus if there's a space in front of it
  "" only plain numbers
number nu : shows line numbers
numberwidth nuw = line numbers take up # columns at least
omnifunc ofu = the function that ctrl-x ctrl-o asks for completions
opendevice odev : can open devices like com1: on windows
operatorfunc opfunc = the function that g@ runs
osctimeoutlen ost = waits # ms for an answer of the terminal
packlockfile plf = the file that vim.pack writes the versions of plugins to
packpath pp =dirs where vim looks for packages
paragraphs para =plain macros that start a paragraph in nroff, for { and }
paste : takes pasted text as it is, without indenting or mappings
pastetoggle pt = the key that turns paste on and off
patchexpr pex = what applies a patch
patchmode pm = keeps the very first version of a file, with this ending
path pa =dirs where gf and :find look for files
preserveindent pi : keeps the tabs and spaces of an indent when it changes
previewheight pvh = the preview window is # lines high
previewpopup pvp =plain the preview is a popup of this size
previewwindow pvw : this is the preview window
printdevice pdev = the printer that :hardcopy uses
printencoding penc = the encoding for :hardcopy
printexpr pexpr = what sends the page to the printer
printfont pfn = the font for :hardcopy
printheader pheader =bar the first line of each printed page
printmbcharset pmbcs = asian letters for :hardcopy
printmbfont pmbfn =plain fonts for asian letters in :hardcopy
printoptions popt =plain how :hardcopy prints
prompt : shows a : in ex mode
pumblend pb = the completion menu is # percent see-through
pumborder = the frame around the completion menu
  bold thick lines
  double double lines
  none no frame
  rounded thin lines with round corners
  shadow a shadow
  single thin lines
  solid a space around it
pumheight ph = the completion menu shows up to # matches
  0 the completion menu is as high as there's room for
pummaxwidth pmw = the completion menu is up to # columns wide
  0 the completion menu is as wide as it needs to be
pumwidth pw = the completion menu is # columns wide at least
pyxversion pyx = :pyx runs python #
quickfixtextfunc qftf = the function that writes the lines of the quickfix window
quoteescape qe =plain what escapes a quote in a string, for i" and others
readonly ro : warns when you change the file, and :w needs a !
redrawdebug rdb =plain shows how vim draws, to find mistakes in it
redrawtime rdt = colors and marks turn off when they take longer than # ms
regexpengine re = what runs a search
  0 vim chooses
  1 the old engine, which can go back and try again
  2 the newer engine, which tries everything at the same time
relativenumber rnu : line numbers count from the cursor
remap : a mapping can use another mapping
renderoptions rop =plain how gvim draws text on windows
report = says how many lines a command changed if it's more than #
  0 always says how many lines a command changed
restorescreen rs : shows what was in the terminal before when vim ends
revins ri : writes backwards in insert mode
rightleft rl : text goes from right to left
rightleftcmd rlc = commands that go from right to left too
ruler ru : shows the line and column of the cursor
rulerformat ruf =bar what ruler shows
runtimepath rtp =dirs where vim looks for plugins, colors and its own files
scroll scr = ctrl-d and ctrl-u scroll # lines
  0 ctrl-d and ctrl-u scroll half a window
scrollback scbk = a terminal remembers # lines
scrollbind scb : scrolls along with other windows that have this on
scrollfocus scf : the wheel scrolls the window under the mouse
scrolljump sj = scrolls # lines at once when the cursor leaves the window
scrolloff so = keeps # lines above and below the cursor visible
  999 keeps the cursor in the middle of the window
scrolloffpad sop = keeps the lines below the cursor at the end of the file too
  0 scrolloff stops at the end of the file
scrollopt sbo =list how scrollbind works
  ver scrolls up and down together
  hor scrolls to the side together
  jump keeps the distance between the windows when you switch
sections sect =plain macros that start a section in nroff, for [[ and ]]
secure : settings in the current folder can't run shell commands, save files or add autocommands
selection sel = where a selection ends
  inclusive the last letter belongs to it, and it can go past the line
  exclusive the last letter doesn't belong to it
  old the last letter belongs to it, and it can't go past the line
selectmode slm =list what starts select mode, where typing replaces the text, instead of visual mode
  mouse the mouse
  key shift and an arrow key
  cmd v, V and ctrl-v
sessionoptions ssop =list what :mksession saves
  blank empty windows
  buffers buffers without a window too
  curdir the folder vim is in
  folds folds, and whether they're open
  globals global variables like My_var, with text or numbers
  help help windows
  localoptions options and mappings of single windows and buffers
  options all options and mappings
  skiprtp not runtimepath and packpath
  resize how big vim is
  sesdir goes to the folder with the session file
  tabpages all tabs, not only the current one
  terminal terminals, by starting their command again
  winpos where vim is on the screen
  winsize how big the windows are
  slash / in paths, always on in neovim
  unix \n as line end, always on in neovim
shada sd =shada what neovim remembers after it's closed
  ! global variables in capitals
  % the list of buffers
  ' marks in the last # files
  / the last # searches
  : the last # commands
  < up to # lines of each register
  " up to # lines of each register
  @ the last # lines typed for input()
  c does nothing
  f marks like 'A and '0
  h doesn't mark the last search again
  n writes it to #{this file}
  r no marks for files in #{this folder}
  s nothing that's bigger than # kb
  "" nothing
shadafile sdf = the file for what neovim remembers after it's closed
  NONE neovim remembers nothing
shell sh = the shell for :! and others
shellcmdflag shcf = what comes between the shell and the command
shellpipe sp = how the output of :make gets into a file
shellquote shq =plain the quote around a shell command, without the > at its end
shellredir srr = how the output of a shell command gets into a file
shellslash ssl : paths have / on windows
shelltemp stmp : shell commands use files instead of pipes
shellxescape sxe =plain what gets a ^ in front in a shell command on windows
shellxquote sxq =plain the quote around a whole shell command
shiftround sr : > and < go to the next full step
shiftwidth sw = one step of indenting is # columns
  0 one step of indenting is as wide as a tab
shortmess shm =flags makes messages shorter or leaves them out
  a all of the short forms, like l, m, r and w
  l 999L, 888B instead of 999 lines, 888 bytes
  m [+] instead of [Modified]
  r [RO] instead of [readonly]
  w [w] instead of written
  f (3 of 5) instead of (file 3 of 5)
  i [noeol] instead of [Incomplete last line]
  n [New] instead of [New File]
  x [dos] instead of [dos format]
  o the message about reading a file replaces the one about saving
  O the message about reading a file replaces any other
  s nothing when a search starts over at the other end of the file
  t cuts off the start of a file name that's too long
  T cuts the middle out of other messages that are too long
  W nothing when a file gets saved
  A no warning about swap files
  I no start screen
  c nothing from the completion menu, like "match 1 of 2"
  C nothing while completion looks for matches, like "scanning tags"
  q no "recording @a"
  F nothing about a file when it opens
  S no [1/5] in a search
  u nothing about undo and redo
shortname sn : names of files are 8.3 letters long
showbreak sbr =plain what comes in front of the wrapped part of a line
  "" nothing
showcmd sc : shows the keys of a command while you type it
showcmdloc sloc = where showcmd shows the keys
  last in the last line
  statusline in the status line
  tabline in the line with the tabs
showfulltag sft : completes a tag with its arguments
showmatch sm : jumps to the other bracket for a moment when you type one
showmode smd : says -- INSERT -- and so on
showtabline stal = when the line with the tabs shows up
  0 never
  1 if there's more than one tab
  2 always
sidescroll ss = scrolls # columns to the side at once
  0 puts the cursor in the middle when it leaves the window to the side
sidescrolloff siso = keeps # columns next to the cursor visible
  999 keeps the cursor in the middle of the window
signcolumn scl =width the column for signs, like the ones for errors and git
  yes always there
  yes:# always there, with room for # signs
  no never there
  auto only there if there are signs
  auto:# only there if there are signs, with room for up to # signs in a line
  auto:#-# always has room for # signs
  number signs take the place of the line number
smartcase scs : with ignorecase, a search with a capital letter does look at the case
smartindent si : goes further in after a line with {
smarttab sta : tab at the start of a line goes one step of shiftwidth
smoothscroll sms : scrolls long lines row by row
softtabstop sts = tab and backspace move # columns
  0 tab and backspace move a whole tabstop
  -1 tab and backspace move as far as shiftwidth
spell : marks misspelled words
spellcapcheck spc =plain where a sentence ends, so the next word needs a capital letter
  "" doesn't look for capital letters
spellfile spf = where zg adds words
spelllang spl =plain languages for the spell checker
spelloptions spo =list how the spell checker works
  camel checks MyWord as two words
  noplainbuffer only checks files with syntax colors
spellsuggest sps =list how z= finds suggestions
  best looks for small mistakes and words that sound alike, best for english
  fast only looks for small mistakes
  double adds up small mistakes and the sound
  file:# takes them from #{this file}
  expr:# takes them from #{this expression}
  timeout:# stops after # ms
  # shows # at most
splitbelow sb : a new window opens below
splitkeep spk = what stays in place when a window opens or closes
  cursor the cursor
  screen the text on the screen
  topline the first line
splitright spr : a new window opens on the right
startofline sol : commands like G, gg and ctrl-d go to the start of the line
statuscolumn stc =bar what's left of each line
  "" the usual signs, folds and numbers
statusline stl =bar the status line
  "" the usual one
suffixes su =plain files with these endings come last in completion
suffixesadd sua =plain endings that gf tries
swapfile swf : keeps a swap file, so changes survive a crash
swapsync sws = how the swap file gets to the disk
  fsync with fsync()
  sync with sync()
switchbuf swb =list where vim goes for a buffer from the quickfix list and :sbuffer
  useopen to a window that shows it already
  usetab to a window or tab that shows it already
  split opens a new window
  vsplit opens a new window on the side
  newtab opens a new tab
  uselast to the window you were in last
synmaxcol smc = a line has no syntax colors after column #
  0 lines have syntax colors no matter how long they are
syntax syn = syntax colors for #{this language}
tabclose tcl =list where you go when a tab closes
  left to the tab on the left
  uselast to the tab you were in last
tabline tal =bar the line with the tabs
  "" the usual one
tabpagemax tpm = vim -p opens # tabs at most
tabpanel tpl =bar the panel with the tabs
tabpanelopt tplo =list how the panel with the tabs looks
  align:left on the left side
  align:right on the right side
  columns:# # columns wide
  vert with a line next to it
tabstop ts = a tab is # columns wide
tagbsearch tbs : tags files are sorted, so looking something up is fast
tagcase tc = whether upper and lower case matter in tags
  followic like in ignorecase
  followscs like in ignorecase and smartcase
  ignore no
  match yes
  smart only if there's a capital letter
tagfunc tfu = the function that finds tags
taglength tl = only the first # letters of a tag matter
  0 all letters of a tag matter
tagrelative tr : paths in a tags file start at its folder
tags tag =dirs where vim looks for tags
tagstack tgst : ctrl-t goes back from a tag
term = the name of the terminal
termbidi tbidi : the terminal turns text around that goes from right to left
termencoding tenc = the encoding of the terminal
termguicolors tgc : uses all 16 million colors in the terminal
termpastefilter tpf =list what gets removed from text pasted into a terminal
  BS backspace
  HT tab
  FF form feed
  ESC escape
  DEL delete
  C0 other control characters
  C1 control characters from 0x80 to 0x9f
termsync : the terminal shows each change of the screen at once
termwinkey twk = the key in front of a vim command in a terminal window
termwinscroll twsl = a terminal window remembers # lines
termwinsize tws =plain how big a terminal window is
termwintype twt = what runs a terminal window on windows
terse : does nothing in neovim, adds s to shortmess in vim
textauto ta : old name for fileformats
textmode tx : old name for fileformat=dos
textwidth tw = wraps text at # columns while you type
  0 doesn't wrap text while you type
thesaurus tsr =plain files with synonyms, for ctrl-x ctrl-t
thesaurusfunc tsrfu = the function that finds synonyms
tildeop top : ~ waits for a motion, like in ~w
timeout to : a mapping that isn't finished only waits for timeoutlen
timeoutlen tm = waits # ms for the rest of a mapping
title : the title of the terminal says which file is open
titlelen = the title takes up # percent of the width
titleold = the title after vim ends
titlestring =bar the title of the window
  "" the usual one
toolbar tb =plain how the toolbar looks, in gvim
toolbariconsize tbis = how big the icons in the toolbar are
transparency transp = the window is # percent see-through, in macvim
ttimeout : waits for ttimeoutlen for the rest of a key
ttimeoutlen ttm = waits # ms for the rest of a key, so for the letters after esc
ttybuiltin tbi : what vim knows about a terminal counts more than termcap
ttyfast tf : the terminal is fast
ttymouse ttym = how the terminal reports the mouse
  xterm the old way, up to column 223
  xterm2 the old way, and dragging works too
  sgr the new way, in terminals of any width
  urxvt the way of rxvt-unicode
  dec the way of dec terminals
  netterm the way of netterm
  jsbterm the way of jsbterm
  pterm the way of qnx
ttyscroll tsl = draws again instead of scrolling more than # lines
ttytype tty = the name of the terminal
undodir udir =dirs where files for undo go
undofile udf : you can still undo after closing a file
undolevels ul = you can undo # changes
  -1 no undo
  0 you can undo one change, and another u brings it back
undoreload ur = keeps undo when a file with up to # lines loads again
  0 a file that loads again starts without undo
  -1 keeps undo when a file loads again, no matter how long it is
updatecount uc = saves the swap file after # letters
  0 no swap file
updatetime ut = CursorHold runs after # ms without a key, and the swap file gets saved
varsofttabstop vsts =plain how far tab goes from each stop to the next, the last one repeats
vartabstop vts =plain how wide each tab in a line is, the last one repeats
verbose vbs = says more about what vim does, the higher the more
verbosefile vfile = the file that messages go to
viewdir vdir =dirs where :mkview saves views
viewoptions vop =list what :mkview saves
  cursor where the cursor is
  curdir the folder of the window
  folds folds, and whether they're open
  options options and mappings of the window and buffer
  localoptions the same as options
  slash / in paths, always on in neovim
  unix \n as line end, always on in neovim
viminfo vi =shada what vim remembers after it's closed
  "" nothing
viminfofile vif = the file for what vim remembers after it's closed
  NONE vim remembers nothing
virtualedit ve =list lets the cursor go where there's no text
  block with ctrl-v
  insert in insert mode
  all always
  onemore one letter past the end of a line
  none nowhere
  NONE nowhere
  "" the cursor only goes where there's text
visualbell vb : flashes instead of beeping
warn : warns if there are changes when you run a shell command
whichwrap ww =flags keys that go on in the next line at the end of one
  b backspace, in normal and visual mode
  s space, in normal and visual mode
  h h, in normal and visual mode
  l l, in normal and visual mode
  < the left arrow, in normal and visual mode
  > the right arrow, in normal and visual mode
  ~ ~, in normal mode
  [ the left arrow, in insert mode
  ] the right arrow, in insert mode
  "" none
wildchar wc = the key that completes commands
wildcharm wcm = the key that completes commands within a mapping
wildignore wig =globs files that completion leaves out
wildignorecase wic : completion of file names ignores the case
wildmenu wmnu : shows the matches for a command in a menu
wildmode wim =wildmode what tab does on the command line
  full fills in the next match
  longest fills in what all matches start with
  list lists all matches
  lastused puts the buffers you used last first
  noselect opens the menu without choosing a match
  noinsert opens the menu and marks a match without filling it in
wildoptions wop =list how completion works on the command line
  pum shows the matches in a menu like in insert mode
  tagfile ctrl-d shows the kind and file of a tag
  fuzzy matches can have other letters in between
  exacttext completes a search with the text as it is in the file
winaltkeys wak = who gets alt with a letter, in gvim
  no mappings
  yes the menu
  menu the menu if it has that letter, mappings otherwise
winbar wbr =bar the bar on top of a window
  "" no line
winblend winbl = a floating window is # percent see-through
winborder = the frame around floating windows
  bold thick lines
  double double lines
  none no frame
  rounded thin lines with round corners
  shadow a shadow
  single thin lines
  solid a space around it
  "" no frame
wincolor wcr = the colors of this window
window wi = ctrl-f and ctrl-b scroll # lines, minus two
winfixbuf wfb : this window keeps its buffer
winfixheight wfh : this window keeps its height when others open or close
winfixwidth wfw : this window keeps its width when others open or close
winheight wh = the current window is # lines high at least
winhighlight winhl =colors other colors for this window
winminheight wmh = every window is # lines high at least
  0 windows can shrink to their status line
winminwidth wmw = every window is # columns wide at least
winpinned wp : :only doesn't close this window
winwidth wiw = the current window is # columns wide at least
wrap : lines that are too long go on in the next row
wrapmargin wm = wraps text # columns before the edge of the window while you type
  0 doesn't wrap text at the edge of the window while you type
wrapscan ws : a search goes on at the other end of the file
write : files can be saved
writeany wa : saves without asking for a !
writebackup wb : keeps the old version while a file gets saved
writedelay wd = waits # ms after each letter vim draws
xtermcodes : asks xterm what its keys send
t_Co = the terminal has # colors
t_ut =plain how a line gets cleared with the background color. empty fixes wrong backgrounds in tmux and kitty
t_vb =plain what makes the screen flash for visualbell. empty turns that off
t_8f =plain gives text a color made of red, green and blue
t_8b =plain gives the background a color made of red, green and blue
t_8u =plain gives underlines a color made of red, green and blue
t_SI =plain what vim sends to the terminal when insert mode starts, to change the cursor
t_SR =plain what vim sends to the terminal when replace mode starts, to change the cursor
t_EI =plain what vim sends to the terminal when insert or replace mode ends, to change the cursor
t_ti =plain what vim sends when it starts, to switch to the second screen of the terminal
  "" doesn't switch
t_te =plain what vim sends when it ends, to switch back to the first screen of the terminal
  "" doesn't switch, so the text stays there after vim is closed
t_TI =plain what vim sends when it starts, so the terminal tells more keys apart
t_TE =plain ends what t_TI started
t_ks =plain what vim sends when it starts, so arrow keys and the number pad send codes of their own
t_ke =plain ends what t_ks started
t_Cs =plain starts a wavy line below text
t_Ce =plain ends a wavy line below text
t_us =plain starts underlined text
t_ue =plain ends underlined text
t_Us =plain starts text with two lines below it
t_ds =plain starts text with a dotted line below it
t_Ds =plain starts text with a dashed line below it
t_Ts =plain starts text with a line through it
t_Te =plain ends text with a line through it
t_ZH =plain starts italic text
t_ZR =plain ends italic text
t_md =plain starts bold text
t_mr =plain swaps the colors of text and background
t_mb =plain starts blinking text
t_me =plain ends bold, blinking and swapped colors
t_so =plain starts text that stands out
t_se =plain ends text that stands out
t_AF =plain gives text a color by its number
t_AB =plain gives the background a color by its number
t_AU =plain gives underlines a color by its number
t_op =plain goes back to the usual colors
t_BE =plain makes the terminal mark what gets pasted, so vim doesn't indent it
  "" pasted text looks like typed text
t_BD =plain ends what t_BE started
t_PS =plain what the terminal sends in front of pasted text
t_PE =plain what the terminal sends after pasted text
t_fe =plain makes the terminal say when it gets or loses the focus
t_fd =plain ends what t_fe started
t_RV =plain asks the terminal which one it is
t_RB =plain asks the terminal for its background color
t_RF =plain asks the terminal for its text color
t_RC =plain asks the terminal whether the cursor blinks
t_RS =plain asks the terminal for the shape of the cursor
t_RK =plain asks the terminal which keys it tells apart
t_u7 =plain asks where the cursor is, to find out how wide some letters are
t_ts =plain comes in front of the title of the window
t_fs =plain comes after the title of the window
t_IS =plain comes in front of the name of the icon
t_IE =plain comes after the name of the icon
t_ST =plain makes the terminal remember its title
t_RT =plain brings back the title from before
t_SC =plain comes in front of the color of the cursor
t_EC =plain comes after the color of the cursor
t_SH =plain sets the shape of the cursor
t_VS =plain shows the cursor without blinking
t_vs =plain shows the cursor so that it's easy to see
t_ve =plain shows the cursor
t_vi =plain hides the cursor
t_cl =plain clears the screen
t_cd =plain clears the rest of the screen
t_ce =plain clears the rest of the line
t_cm =plain moves the cursor
t_cs =plain sets which lines scroll
t_al =plain adds an empty line
t_dl =plain deletes a line
t_sr =plain scrolls back by a line
t_ku =plain what the up arrow sends
t_kd =plain what the down arrow sends
t_kl =plain what the left arrow sends
t_kr =plain what the right arrow sends
t_kb =plain what backspace sends
t_kD =plain what delete sends
]=]

local function set(words)
  local list = {}
  for word in words:gmatch('%S+') do
    list[word] = true
  end
  return list
end

-- what only one of the two has, and what neovim knows but ignores
local only_vim = set('antialias autoshelldir balloondelay ballooneval balloonevalterm balloonexpr clipmethod completefuzzycollect completepopup cryptmethod cscopepathcomp cscopeprg cscopequickfix cscoperelative cscopetag cscopetagorder cscopeverbose esckeys guifontset guiheadroom guiligatures imactivatefunc imactivatekey imstatusfunc imstyle isexpand key keyprotocol macligatures macmeta maxmem maxmemtot osctimeoutlen printdevice printencoding printexpr printfont printheader printmbcharset printmbfont printoptions renderoptions restorescreen scrollfocus shortname swapsync tabpanel tabpanelopt term termwinkey termwinscroll termwinsize termwintype textauto textmode toolbar toolbariconsize transparency ttybuiltin ttymouse ttyscroll ttytype wincolor xtermcodes')
local only_neovim = set('busy channel follow inccommand mousescroll packlockfile pumblend pumborder redrawdebug scrollback scrolloffpad shada shadafile statuscolumn termpastefilter termsync winbar winblend winborder winhighlight winpinned')
local ignored = set('compatible edcompatible hkmap hkmapp highlight imcmdline imdisable insertmode maxcombine opendevice pastetoggle prompt remap secure terse ttyfast')

---@class whatis.Option
---@field name string
---@field short string
---@field sort string 'on' if it's only on or off, or else how to read the value
---@field text string
---@field words table<string, string>

local options ---@type table<string, whatis.Option>?

local function all()
  if options then
    return options
  end
  options = {}
  local option
  for line in data:gmatch('[^\n]+') do
    local word, text = line:match('^  (%S+) (.*)$')
    if word then
      option.words[word] = text
    else
      local name, short, sign, sort, what = line:match('^([%w_]+) ?(%w*) ([:=])(%w*) ?(.*)$')
      option = { name = name, short = short, sort = sign == ':' and 'on' or sort, text = what, words = {} }
      options[name] = option
      if short ~= '' then
        options[short] = option
      end
    end
  end
  return options
end

---@param name string long or short
---@return whatis.Option?
function M.get(name)
  return all()[name]
end

-- puts the value into a text
---@param text string
---@param value? string
local function fill(text, value)
  text = text:gsub('##', '\1'):gsub('#(%b{})', function(other)
    return value or other:sub(2, -2)
  end)
  text = text:gsub('#(%a?)', function(letter)
    return letter == '' and (value or 'this many') or nil
  end)
  if value == '1' then
    text = text:gsub('%f[%w]1 (%l+)', function(word)
      return '1 ' .. (word:find('[tr]ches$') and word:sub(1, -3) or #word > 2 and word:gsub('s$', '') or word)
    end)
  end
  return (text:gsub('\1', '#'))
end

-- the parts between commas, except for commas with a backslash
---@return string[]
local function split(text)
  local list, part, i = {}, '', 1
  while i <= #text do
    local c = text:sub(i, i)
    if c == '\\' then
      part, i = part .. (text:sub(i + 1, i + 1) == ',' and ',' or text:sub(i, i + 1)), i + 2
    elseif c == ',' then
      list[#list + 1], part, i = part, '', i + 1
    else
      part, i = part .. c, i + 1
    end
  end
  list[#list + 1] = part
  return list
end

---@class whatis.Parts the parts of a value
---@field [integer] string
---@field pairs? string[][] from a lua table like { tab = '» ' }
---@field keyed? boolean from a lua table like { c = true }

-- what a value has in it, as rows. they get the value as text and its parts
---@type table<string, fun(option: whatis.Option, text: string, parts: whatis.Parts): table[]>
local readers = {}

function readers.flags(option, text)
  local rows, seen = {}, {}
  for letter in text:gmatch('[^,%s]') do
    local what = option.words[letter]
    if what and not seen[letter] then
      rows[#rows + 1], seen[letter] = { letter, what }, true
    end
  end
  return rows
end

function readers.list(option, _, parts)
  local rows = {}
  for _, part in ipairs(parts) do
    local name, value = part:match('^([%w_]+):(.*)$')
    local what = option.words[part] or name and option.words[name .. ':#']
    if not what and part:find('^%d+$') then
      what, value = option.words['#'], part
    end
    if what then
      rows[#rows + 1] = { part, fill(what, value) }
    end
  end
  return rows
end

function readers.width(option, text, parts)
  local from, to = text:match('^auto:(%d)%-(%d)$')
  if from then
    return { { text, ('has room for %s sign%s at least, and for up to %s'):format(from, from == '1' and '' or 's', to) } }
  end
  return readers.list(option, text, parts)
end

function readers.columns(_, _, parts)
  local rows = {}
  for _, part in ipairs(parts) do
    local sign, n = part:match('^([+-])(%d+)$')
    if sign == '+' then
      rows[#rows + 1] = { part, n == '1' and 'the first column after textwidth' or n .. ' columns after textwidth' }
    elseif sign then
      rows[#rows + 1] = { part, n == '0' and 'the column of textwidth' or ('%s column%s before textwidth'):format(n, n == '1' and '' or 's') }
    end
  end
  return rows
end

local twice = 'the name has the whole path in it, so files with the same name don\'t clash'

function readers.dirs(option, text, parts)
  local rows, name = {}, option.name
  local files = name == 'directory' or name == 'backupdir' or name == 'undodir'
  if text:find(',,') and (name == 'path' or name == 'cdpath') then
    rows[1] = { ',,', 'the folder vim is in' }
  end
  for _, part in ipairs(parts) do
    local dir, up = part:match('^(.-);(.*)$')
    dir = dir or part
    local what
    if name == 'tags' then
      what = dir:find('^%./') and 'next to the file' or not dir:find('^[~/$]') and dir ~= '' and 'in the folder vim is in' or nil
    elseif dir == '.' and (files or name == 'path') then
      what = 'the folder of the file'
    elseif dir:find('^%./') and (files or name == 'path') then
      what = 'starting at the folder of the file'
    end
    if dir:find('%*%*') then
      local below = dir:match('^(.-)/?%*%*')
      what = 'all folders below ' .. (below == '' and 'the one vim is in' or below == '.' and 'the one of the file' or below)
    end
    if files and dir:find('//$') then
      what = (what and what .. '. ' or '') .. twice
    end
    if up and name ~= 'runtimepath' then
      local above = up == '' and 'every folder above it' or 'every folder above it, up to ' .. up
      what = what and what .. ', and in ' .. above or 'and ' .. above
    end
    if what then
      rows[#rows + 1] = { part, what }
    end
  end
  return rows
end

function readers.complete(option, _, parts)
  local rows = {}
  for _, part in ipairs(parts) do
    local where, most = part:match('^(.-)%^(%d+)$')
    where = where or part
    local letter, more = where:match('^([ksF])(.+)$')
    local what = option.words[where] or letter and (letter == 'F' and 'the function ' or 'the file ') .. more
    if what then
      rows[#rows + 1] = { part, what .. (most and ', up to ' .. most or '') }
    end
  end
  return rows
end

function readers.wildmode(option, _, parts)
  local rows = {}
  for i, part in ipairs(parts) do
    local list = {}
    for word in part:gmatch('[^:]+') do
      list[#list + 1] = option.words[word]
    end
    if part == 'longest:full' or part == 'full:longest' then
      list = { option.words.longest, 'opens the menu' }
    end
    if #list > 0 then
      rows[#rows + 1] = { ('tab nr. %d'):format(i), table.concat(list, ', and ') }
    end
  end
  if #rows == 1 then
    rows[1][1] = 'tab'
  elseif #rows > 0 then
    rows[#rows][1] = rows[#rows][1] .. ' on'
  end
  return rows
end

-- @,48-57,_,192-255
local function characters(text)
  local list, i = {}, 1
  local function letter(at)
    local n = text:match('^%d+', at)
    if n then
      return n, at + #n
    end
    return text:match('^[%z\1-\127\194-\244][\128-\191]*', at), at + #(text:match('^[%z\1-\127\194-\244][\128-\191]*', at) or ' ')
  end
  local function name(c)
    local n = tonumber(c)
    if not n then
      return c == ' ' and 'space' or c == '\t' and 'tab' or c
    elseif n >= 48 and n <= 57 then
      return tostring(n - 48)
    elseif n == 32 or n == 9 then
      return n == 9 and 'tab' or 'space'
    elseif n > 32 and n < 127 then
      return string.char(n)
    elseif n > 160 and n < 256 then
      return string.char(n < 192 and 194 or 195, n < 192 and n or n - 64)
    end
    return 'character ' .. c
  end
  while i <= #text do
    local without = text:find('^%^[^,]', i) or text:find('^%^,,', i) or text:find('^%^,$', i)
    i = without and i + 1 or i
    local from, to
    from, i = letter(i)
    if not from then
      return
    end
    if text:find('^%-[^,]', i) or text:find('^%-,,', i) then
      to, i = letter(i + 1)
    end
    local what
    if from == '@' and not to then
      what = 'letters'
    elseif from == '@' then
      what = '@'
    elseif to then
      what = name(from) .. ' to ' .. name(to)
    else
      what = name(from) == ',' and 'the comma' or name(from)
    end
    list[#list + 1] = (without and 'not ' or '') .. what
    if i <= #text and text:sub(i, i) ~= ',' then
      return
    end
    i = i + 1
  end
  return table.concat(list, ', ')
end

function readers.letters(_, text)
  local list = characters(text)
  return list and list ~= '' and { { 'here', list } } or {}
end

function readers.comments(_, text)
  local rows = {}
  for flags, sign in (text .. ','):gmatch('([%a%d-]*):([^,]*),') do
    if sign == '' or flags:find('[^nbfsmelrOx%d-]') then
      return {}
    end
    local what
    if flags:find('s') then
      what = 'starts a comment that goes over several lines'
    elseif flags:find('m') then
      what = 'starts the lines in the middle of it'
    elseif flags:find('e') then
      what = 'ends it'
    else
      what = flags:find('f') and 'starts a comment or a list, and only its first line has it' or 'starts each line of a comment'
    end
    if flags:find('b') then
      what = what .. ', with a space after it'
    end
    if flags:find('n') then
      what = what .. (', and can come several times, like %s%s'):format(sign, sign)
    end
    if flags:find('x') then
      what = what .. (', and typing %s at the start of a line is enough'):format(sign:sub(-1))
    end
    if flags:find('O') then
      what = what .. ', but not for O'
    end
    local less, n = flags:match('(%-?)(%d+)')
    if n and tonumber(n) > 0 then
      what = what .. (flags:find('s') and ', the next ones go %s column%s %s' or ', and goes %s column%s %s'):format(n, n == '1' and '' or 's', less == '-' and 'back' or 'further in')
    end
    rows[#rows + 1] = { flags .. ':' .. sign, sign .. ' ' .. what }
  end
  return rows
end

function readers.cinkeys(_, text)
  local rows = {}
  -- a comma can be a key itself, like in 0,
  for part in (text .. ','):gmatch('([^,]*[^,]),') do
    local hidden, before, first, key = part:match('^(!?)(%*?)(0?)(.+)$')
    if hidden == '' and before == '' then
      before, hidden, first, key = part:match('^(%*?)(!?)(0?)(.+)$')
    end
    if key then
      local word = key:match('^=~?(.+)$')
      local what
      if word then
        what = ('the word %s%s'):format(word, key:find('^=~') and ', in upper or lower case' or '')
      elseif key == 'o' and first == '' then
        what = 'a new line below, with enter or o'
      elseif key == 'O' and first == '' then
        what = 'a new line above, with O'
      elseif key == 'e' and first == '' then
        what = 'the last letter of else'
      elseif key == ':' and first == '' then
        what = 'a : after case or a label'
      else
        what = key:gsub('^%^(%u)$', 'ctrl-%1'):gsub('^<(.+)>$', '%1'):gsub('ctrl%-%u', string.lower)
      end
      if first ~= '' then
        what = what .. ' as the first thing in a line'
      end
      if hidden ~= '' then
        what = what .. ', without typing it'
      elseif before ~= '' then
        what = what .. ', before it does what it does'
      end
      rows[#rows + 1] = { part, what }
    end
  end
  return rows
end

function readers.colors(_, text)
  local rows = {}
  for part in text:gmatch('[^,]+') do
    local from, to = part:match('^%s*([%w_.@]+):([%w_.@]+)%s*$')
    if not from then
      return {}
    end
    rows[#rows + 1] = { from, to:upper() == 'NONE' and 'no color of its own' or 'looks like ' .. to }
  end
  return rows
end

local modes = {
  n = 'normal', v = 'visual', ve = 'visual with selection=exclusive', o = 'after d, y and others', i = 'insert', r = 'replace', c = 'command line', ci = 'inserting in the command line', cr = 'replacing in the command line',
  sm = 'showmatch', t = 'terminal', a = 'all modes',
}

function readers.cursor(_, text)
  local rows = {}
  for part in text:gmatch('[^,]+') do
    local list, how = part:match('^%s*([%a-]+):(.+)$')
    local where, what = {}, {}
    for mode in (list or ''):gmatch('[^-]+') do
      if not modes[mode] then
        return {}
      end
      where[#where + 1] = modes[mode]
    end
    if not how then
      return {}
    end
    local blink = {}
    for word in how:gmatch('[^-]+') do
      local sort, n = word:match('^(%a+)(%d+)$')
      if word == 'block' then
        what[#what + 1] = 'a block'
      elseif sort == 'ver' then
        what[#what + 1] = ('a line on the left, %s%% of a letter wide'):format(n)
      elseif sort == 'hor' then
        what[#what + 1] = ('a line at the bottom, %s%% of a letter high'):format(n)
      elseif sort == 'blinkwait' or sort == 'blinkon' or sort == 'blinkoff' then
        blink[sort] = n
      else
        what[#what + 1] = 'the colors of ' .. word:gsub('^(.-)/(.+)$', '%1, or %2 with another keyboard language')
      end
    end
    if blink.blinkon == '0' or blink.blinkoff == '0' or blink.blinkwait == '0' then
      what[#what + 1] = "doesn't blink"
    elseif next(blink) then
      local times = {}
      times[1] = blink.blinkon and blink.blinkon .. ' ms on' or nil
      times[#times + 1] = blink.blinkoff and blink.blinkoff .. ' ms off' or nil
      times[#times + 1] = blink.blinkwait and ('starting after %s ms'):format(blink.blinkwait) or nil
      what[#what + 1] = 'blinks, ' .. table.concat(times, ', ')
    end
    rows[#rows + 1] = { list, table.concat(where, ', ') .. ': ' .. table.concat(what, ', ') }
  end
  return rows
end

function readers.shada(option, _, parts)
  local rows = {}
  for _, part in ipairs(parts) do
    local sign, value = part:match('^([!%%\'/:<"@cfhnrs])(.*)$')
    local what = sign and option.words[sign] or sign and M.get('shada').words[sign]
    if not what then
      return {}
    end
    if sign == '%' and value ~= '' then
      what = ('the list of buffers, up to %s'):format(value)
    elseif sign == 'f' then
      what = (value == '0' and 'no ' or '') .. what
    elseif value == '0' and sign:find("['/:<\"@s]") then
      what = ({ ["'"] = 'no marks', ['/'] = 'no searches', [':'] = 'no commands', ['<'] = 'no registers', ['"'] = 'no registers', ['@'] = 'nothing typed for input()', s = 'nothing at all' })[sign]
    end
    rows[#rows + 1] = { part, fill(what, value) }
  end
  return rows
end

-- 4, s, 2s and -0.5s
local function amount(text)
  local sign, n, step = text:match('^(%-?)([%d.]*)(s?)$')
  if not sign then
    return
  end
  local way = sign == '-' and 'back' or 'in'
  n = n == '' and (step == 's' and 1 or 0) or tonumber(n)
  if not n then
    return
  end
  if step == 's' then
    return (n == 1 and 'one step' or n == 0.5 and 'half a step' or n .. ' steps') .. ' ' .. way, sign == '-' and -n or n
  end
  return ('%s space%s %s'):format(n, n == 1 and '' or 's', way), sign == '-' and -n or n
end

function readers.cino(option, _, parts)
  local rows = {}
  for _, part in ipairs(parts) do
    local sign, value = part:match('^%s*(%S)(.*)$')
    local what = sign and option.words[sign]
    local far, n = amount(value or '')
    if not what or not far then
      return {}
    end
    if option.words[sign .. value] then
      what = option.words[sign .. value]
    elseif sign == 'L' then
      what = n < 0 and 'goto labels go to the first column' or 'goto labels go ' .. far:gsub('in$', 'back')
    elseif what:find('#in') then
      what = what:gsub('#in', far)
    elseif what:find('# lines') then
      what = fill(what, value)
    else
      what = (n == 0 and 'off: ' or '') .. fill(what)
    end
    rows[#rows + 1] = { part, what }
  end
  return rows
end

-- the names and characters in tab:» ,trail:·
---@return string[][]?
local function pairs_of(text)
  local list, i = {}, 1
  while i <= #text do
    local name, s = text:match('^%s*(%l[%l_]*):()', i)
    if not name then
      return
    end
    local e = text:find(',%s*%l[%l_]*:', s) or text:find(',?$', s)
    list[#list + 1] = { name, text:sub(s, e - 1) }
    i = e + 1
  end
  return list
end

-- how the characters for one thing in fillchars and listchars look
local function drawn(name, value)
  value = value:gsub('^\\\\?[xuU](%x+)$', function(hex)
    return vim.fn.nr2char(tonumber(hex, 16))
  end)
  if value == '' then
    return ', as usual'
  elseif not value:find('[^ \194\160]') then
    return ', left blank'
  elseif name == 'tab' or name == 'leadtab' then
    local list = {}
    for c in value:gmatch('[%z\1-\127\194-\244][\128-\191]*') do
      list[#list + 1] = c
    end
    if #list == 2 then
      return ', as ' .. (list[1] .. list[2]:rep(3)):gsub('%s+$', '') .. (list[2] == ' ' and ' and then blank' or '')
    end
    return ', as ' .. ((list[1] or '') .. (list[2] or ''):rep(2) .. (list[3] or '')):gsub('%s+$', '')
  end
  return ', as ' .. value
end

function readers.chars(option, text, parts)
  local rows = {}
  local list = parts.pairs or pairs_of(text)
  for _, pair in ipairs(list or {}) do
    local what = option.words[pair[1]]
    if what then
      rows[#rows + 1] = { pair[1], what .. drawn(pair[1], pair[2]) }
    end
  end
  return rows
end

-- what's in a status line, a title and the like
local items = {
  f = 'the path of the file, the way you opened it', F = 'the full path of the file', t = 'the name of the file', m = '[+] if there are changes, [-] if it can\'t be changed', M = ',+ if there are changes, ,- if it can\'t be changed',
  r = '[RO] if it\'s readonly', R = ',RO if it\'s readonly', h = '[help] in a help page', H = ',HLP in a help page', w = '[Preview] in the preview window', W = ',PRV in the preview window', y = 'the type of the file, like [lua]', Y = 'the type of the file, like ,LUA',
  q = '[Quickfix List] or [Location List] in one of those', k = 'the keyboard language, like <gr>', n = 'the number of the buffer', b = 'the letter under the cursor as a number', B = 'the letter under the cursor in hex', o = 'which byte of the file the cursor is on', O = 'which byte of the file the cursor is on, in hex',
  l = 'the line', L = 'how many lines the file has', c = 'the column, counted in bytes', v = 'the column on the screen', V = 'the column on the screen like -9, only if it differs from the one in bytes', p = 'how far down the cursor is, in percent', P = 'how far down the window is, like 50%, Top, Bot or All',
  N = 'the number of the printed page', S = 'the keys you\'re typing, like showcmd', a = '(3 of 5) if vim was started with several files', ['%'] = 'a %',
}
local column_items = { l = 'the line number', s = 'the signs, like the ones of git', C = 'the folds' }

-- %{&ff}
local function result(text)
  local name = text:match('^%s*&([%a]+)%s*$')
  local option = name and M.get(name)
  if option then
    return ('the option %s'):format(option.name)
  end
  return 'what ' .. util.clip(vim.trim(text), 60) .. ' gives'
end

function readers.bar(option, text)
  local rows, seen, i = {}, {}, 1
  local own = option.name == 'statuscolumn'
  if text:find('^%%!') then
    return { { '%!', 'the whole text is ' .. result(text:sub(3)) } }
  end
  local function add(sign, what)
    if not seen[sign] then
      rows[#rows + 1], seen[sign] = { sign, what }, true
    end
  end
  while true do
    local s, _, left, least, most = text:find('%%(%-?0?)(%d*)%.?(%d*)', i)
    if not s then
      return rows
    end
    local dot = text:match('^%%%-?%d*%.', s) and 1 or 0
    local at = s + 1 + #left + #least + dot + #most
    local c = text:sub(at, at)
    local size = {}
    size[1] = least ~= '' and ('at least %s wide%s'):format(least, left:find('-', 1, true) and ', on the left' or '') or nil
    size[#size + 1] = most ~= '' and ('at most %s wide'):format(most) or nil
    local wide = size[1] and ', ' .. table.concat(size, ', ') or ''
    i = at + 1
    if c == '{' then
      local again = text:sub(at + 1, at + 1) == '%'
      local e = text:find(again and '%}' or '}', at + 1, true)
      if not e then
        return rows
      end
      add(text:sub(s, at + (again and 1 or 0)) .. '…' .. (again and '%}' or '}'), result(text:sub(at + (again and 2 or 1), e - 1)) .. (again and ', with % signs of its own' or '') .. wide)
      i = e + (again and 2 or 1)
    elseif c == '(' then
      if wide ~= '' then
        add(text:sub(s, at), 'everything up to %) together' .. wide)
      elseif not text:find('^%%.', i) then
        add('%(', 'everything up to %) together, or nothing if its % signs are empty')
      end
    elseif c == '#' or c == '$' then
      local group, e = text:match('^([%w_.@]+)[#$]()', at + 1)
      if group then
        add('%' .. c .. group .. c, 'the colors of ' .. group)
        i = e
      end
    elseif c == '*' then
      add(text:sub(s, at), (least == '' or least == '0') and 'the usual colors again' or 'the colors of User' .. least)
    elseif c == '=' then
      add('%=', select(2, text:gsub('%%=', '')) > 1 and 'space, so the text in between goes to the middle and the rest to the right' or 'space, so the rest goes to the right')
    elseif c == '<' then
      add('%<', "the text gets cut here if there's no room")
    elseif c == '@' then
      local func, e = text:match('^([^@]*)@()', at + 1)
      if func then
        add(text:sub(s, e - 1), ('a click on this runs %s'):format(func))
        i = e
      end
    elseif c == 'T' or c == 'X' then
      if least == '' then
        add('%' .. c, 'the part you can click ends here')
      else
        add(text:sub(s, at), c == 'T' and ('a click on this goes to tab %s'):format(least) or least == '999' and 'a click on this closes the tab you are in' or ('a click on this closes tab %s'):format(least))
      end
    elseif own and column_items[c] or items[c] then
      add(text:sub(s, at), (own and column_items[c] or items[c]) .. wide)
    end
  end
end

-- what's in errorformat and grepformat
function readers.pairs(_, _, parts)
  local rows = {}
  for _, part in ipairs(parts) do
    local open, close = part:match('^([^:]+):([^:]+)$')
    if open then
      rows[#rows + 1] = { part, ('%s and %s'):format(open, close) }
    end
  end
  return rows
end

local errors = {
  f = 'the file', l = 'the line', c = 'the column', m = 'the message', n = 'the number of the error', t = 'e for an error, w for a warning, i for info, n for a note', v = 'the column on the screen', k = 'the column where it ends', e = 'the line where it ends', b = 'the number of the buffer', o = 'the name of the module',
  p = 'a line like ----^ that points to the column', r = 'the rest of the line', s = 'text to look for in the file',
  ['.'] = 'any letter', ['#'] = 'as often as possible, so %.%# is any text', ['\\'] = 'a backslash for a regex, so %\\s is a space', ['['] = 'one of the letters up to ]', ['~'] = 'a ~', ['%'] = 'a %', ['^'] = 'the start of the line', ['$'] = 'the end of the line',
}
local starts = {
  E = 'an error starts here', W = 'a warning starts here', I = 'info starts here', N = 'a note starts here', A = 'a message starts here', C = 'the message goes on', Z = 'the message ends', G = 'any other line', D = 'make goes into a folder', X = 'make leaves a folder',
  O = 'a file that starts and ends in this line', P = 'the messages after this are about this file', Q = 'the file ends here', ['>'] = 'the next line starts with this one again',
}

function readers.errors(_, text)
  local rows, seen, i = {}, {}, 1
  while true do
    local s = text:find('%', i, true)
    if not s then
      return rows
    end
    local sign, e, what = text:match('^%%[%a%p]()', s) and text:sub(s, s + 1), s + 2, nil
    if text:find('^%%[+-]%u', s) then
      local how, letter = text:match('^%%([+-])(%u)', s)
      sign, e = '%' .. how .. letter, s + 3
      if letter == 'G' then
        what = how == '-' and 'leaves this line out' or 'shows this line as a message'
      else
        what = starts[letter] and starts[letter] .. (how == '-' and ", but doesn't show up" or ', with the whole line as text')
      end
    elseif text:find('^%%%*', s) then
      local set_of = text:match('^%%%*%[%^?%]?[^%]]*%]', s)
      sign = set_of or text:match('^%%%*\\*%%?\\*%a', s) or '%*'
      e, what = s + #sign, 'skips ' .. (set_of and (set_of:find('^%%%*%[%^') and 'everything up to ' .. util.clip(set_of:sub(5, -2), 20) or 'any of ' .. util.clip(set_of:sub(4, -2), 20)) or sign:find('d$') and 'digits' or sign:find('D$') and 'everything up to a digit' or sign:find('s$') and 'spaces' or 'as much as fits')
    elseif sign then
      local letter = sign:sub(2)
      local list = letter == '[' and text:match('^%%(%[%%?%^?[^%]]+%])', s)
      if list then
        sign, e = '%' .. list, s + 1 + #list
        what = (list:find('^%[%%?%^') and 'anything but ' or 'one of ') .. util.clip(list:sub(2, -2):gsub('^%%?%^', ''):gsub(' ', 'space'):gsub('\t', 'tab'), 20)
      else
        what = letter:find('[%u>]') and starts[letter] or errors[letter]
      end
    end
    if what and not seen[sign] then
      rows[#rows + 1], seen[sign] = { sign, what }, true
    end
    i = e
  end
end

-- "the last window has a status line" for a number or word that an option knows, or the value filled in
---@return string? what
local function plain(option, value)
  local n = tonumber(value)
  if n and n >= 99 and option.words['999'] then
    return option.words['999']
  end
  return option.words[value]
end

-- what comes in front of the values
-- what comes after the name in :set x?
local asks = { ['?'] = 'shows its value', ['&'] = 'sets it back to the default', ['&vim'] = 'sets it back to the default of vim', ['&vi'] = 'sets it to the default of vi', ['<'] = 'goes back to the global value' }
local ways = { ['+='] = 'adds this', ['-='] = 'takes this out', ['^='] = 'puts this in front', [':append'] = 'adds this', [':remove'] = 'takes this out', [':prepend'] = 'puts this in front', ['+'] = 'adds this', ['-'] = 'takes this out', ['^'] = 'puts this in front' }

---@class whatis.Where what's known about the line
---@field lua? boolean it's in a lua file
---@field chain? boolean it's one of several + and -
---@field again? boolean a file type could set it again later

-- what goes wrong when an option gets shorter
---@param where whatis.Where
---@return string[]? row
local function careful(option, op, value, parts, where)
  local lua = op == ':remove' or op == '-'
  if where.chain then
    return { 'careful', 'neovim 0.13 stops with an error here, only one + or - works now. :append and :remove always work' }
  elseif option.sort == 'flags' and parts and not parts.keyed and not lua then
    return { 'careful', ("a list of letters only works since neovim 0.13. '%s' works in every version"):format((value:gsub(',', ''))) }
  elseif op ~= '-=' and not lua then
    return
  end
  local list = {}
  if option.sort == 'flags' and not value:find(',') then
    for letter in value:gmatch('[^%s]') do
      list[#list + 1] = letter
    end
  else
    list = split(value)
  end
  if lua and (option.name == 'diffopt' or option.name == 'wildmode') and not value:find(':') then
    return { 'careful', ("a bug in neovim 0.13.0 leaves this in. vim.cmd('set %s-=%s') works"):format(option.name, value) }
  elseif #list < 2 or parts then
    return
  elseif lua then
    return { 'careful', ("takes nothing out before neovim 0.13, and since then only if they come right after each other. { '%s' } always works"):format(table.concat(list, "', '")) }
  end
  -- newer versions look at each item if some of them have a value
  for word in pairs(option.words) do
    if word:find('^%l+:') then
      return
    end
  end
  return { 'careful', ('only takes them out if they come right after each other, like %s. one -= for each always works'):format(value) }
end

---@param option whatis.Option
---@param op string like =, += or :remove, 'no' if it's turned off and '' if there's only the name
---@param value? string
---@param parts? whatis.Parts if it isn't written with commas
---@param where whatis.Where
---@return whatis.Answer
---@return boolean told whether it says something about the value
function M.explain(option, op, value, parts, where)
  local rows, told = {}, false
  local text = option.text
  if value == '' and not (parts and parts.pairs) and option.words['""'] then
    rows, told = { { option.name, fill(text) }, { 'empty', option.words['""'] } }, true
  elseif asks[op] then
    rows = { { option.name, fill(text) }, { op, asks[op] } }
  elseif option.sort == 'on' then
    local off = op == 'no' or value == 'false' or value == '0'
    rows[1] = { (op == 'no' and 'no' or '') .. option.name, (off and 'turns this off: ' or op == '!' and 'switches this on or off: ' or '') .. text }
    told = value ~= nil and not parts
  elseif option.sort == '' then
    local what = value and value ~= '' and plain(option, value)
    local placed = text:find('#[^%a]') or text:find('#$')
    if value and (placed or text == '') then
      rows[1] = { option.name, what or fill(text, value ~= '' and value or nil) }
    else
      rows[1] = { option.name, fill(text) }
      rows[2] = what and { value, what } or nil
    end
    told = value ~= nil and (what or placed) ~= nil and value:find('^%S+$') ~= nil
    if (op == '+=' or op == '-=') and tonumber(value) then
      rows[2] = { op, ('%s %s'):format(op == '+=' and 'more than before by' or 'less than before by', value) }
    end
  else
    rows[1] = { option.name, text }
    local list = value and readers[option.sort] and readers[option.sort](option, value, parts or split(value)) or {}
    if option.sort == 'columns' and value and value:find('^[%d,]+$') then
      local columns = value:gsub(',$', ''):gsub(',(%d+)$', ' and %1'):gsub(',(%d)', ', %1')
      rows[1][2], told = ('marks column%s %s, so you can see where a line gets too long'):format(columns:find(' ') and 's' or '', columns), true
    end
    told = told or #list > 0
    if ways[op] and #list > 0 then
      rows[2] = { op, #list > 1 and ways[op]:gsub('this', 'these') or ways[op] }
    end
    for _, row in ipairs(list) do
      rows[#rows + 1] = row
    end
    rows[#rows + 1] = value and careful(option, op, value, parts, where)
    if option.name == 'formatoptions' and value and where.again then
      rows[#rows + 1] = { rows[#rows][1] == 'careful' and 'also' or 'careful', 'many file types set this again when a file opens, so it only stays if an autocommand for FileType does it' }
    end
  end
  if only_vim[option.name] then
    rows[#rows + 1] = { 'neovim', "doesn't have it" }
  elseif ignored[option.name] or option.name:find('^t_') then
    rows[#rows + 1] = { 'neovim', 'ignores it' }
  elseif option.name == 'encoding' then
    rows[#rows + 1] = { 'neovim', 'always uses utf-8' }
  elseif only_neovim[option.name] and not where.lua then
    rows[#rows + 1] = { 'vim', "doesn't have it" }
  end
  return { title = 'vim option', short = rows[#rows == 2 and rows[2][1] ~= 'neovim' and rows[2][1] ~= 'vim' and 2 or 1][2], rows = rows }, told
end

-- one row for one of several options, like ts=2 in a modeline
---@return string[] row
function M.row(option, op, value)
  local name = (op == 'no' and 'no' or '') .. option.name .. (op ~= 'no' and value and op .. util.clip(value, 24) or (op == '!' or asks[op]) and op or '')
  if asks[op] then
    return { name, asks[op] }
  elseif value == '' and option.words['""'] then
    return { name, ('%s: %s'):format(fill(option.text), option.words['""']) }
  elseif option.sort == 'on' then
    return { name, (op == 'no' and 'turns this off: ' or op == '!' and 'switches this on or off: ' or '') .. option.text }
  elseif option.sort == '' then
    local what = value and plain(option, value)
    local placed = option.text:find('#[^%a]') or option.text:find('#$')
    return { name, what and not placed and option.text ~= '' and ('%s: %s'):format(option.text, what) or what or fill(option.text, value ~= '' and value or nil) }
  end
  local list = value and readers[option.sort] and readers[option.sort](option, value, split(value)) or {}
  return { name, #list == 1 and (op == '-=' and 'not anymore: ' or '') .. list[1][2] or option.text }
end

-- which option a value could be for, when nobody says it. only for things that can't be anything else
---@return whatis.Option?
function M.guess(text)
  -- how many parts one option knows
  local function knows(name)
    local option = assert(M.get(name))
    return #readers[option.sort](option, text, split(text))
  end
  if text:find('^%%<') or text:find('%%=') and text:find('%%%-?%d*%a') or text:find('%%#[%w_]+#') or text:find('%%%-?%d*%.?%d*%(.*%%%)') or text:find('%%{%%.*%%}') then
    return M.get('statusline')
  elseif text:find('%%f') and text:find('%%l') and text:find('%%m') or text:find('%%f:%%l') then
    return M.get('errorformat')
  elseif text:find('^[%a-]+:[bhv][%l]+%d*[-,]?') and knows('guicursor') > 0 and (text:find('block') or text:find('ver%d') or text:find('hor%d')) then
    return M.get('guicursor')
  elseif text:find("'%d+,") and knows('shada') > 1 then
    return M.get('shada')
  elseif text:find('^@,%d+%-%d+') and characters(text) then
    return M.get('iskeyword')
  elseif text:find('^s[%w-]*:[^,]+,mb?[%w-]*:') and knows('comments') > 1 then
    return M.get('comments')
  elseif text:find('^0{,0}') then
    return M.get('indentkeys')
  end
  local list = pairs_of(text)
  if list and #list > 0 then
    for _, name in ipairs({ 'listchars', 'fillchars' }) do
      local fits = true
      for _, pair in ipairs(list) do
        fits = fits and M.get(name).words[pair[1]] ~= nil and pair[2] ~= '' and #pair[2] < 24
      end
      if fits then
        return M.get(name)
      end
    end
  end
  -- several words that only one option has
  if text:find('^%l[%w_:-]+,%l[%w_:,-]+$') then
    local parts, found = split(text), nil
    for _, name in ipairs({ 'completeopt', 'backspace', 'wildmode', 'sessionoptions', 'viewoptions', 'diffopt', 'foldopen', 'virtualedit', 'jumpoptions', 'wildoptions', 'switchbuf', 'nrformats' }) do
      local option = assert(M.get(name))
      local fits = true
      for _, part in ipairs(parts) do
        for word in part:gmatch(name == 'wildmode' and '[^:]+' or '.+') do
          fits = fits and (option.words[word] or option.words[word:gsub(':%d+$', ':#')]) ~= nil
        end
      end
      if fits then
        if found then
          return
        end
        found = option
      end
    end
    return found
  end
end

return M
