-- what commands do and what their flags mean.
-- each line has the names of a flag and what it does. one letter is -x, more are --name, and anything else is written
-- out. a # is a number, like in head -20. what's after a name says what the flag takes:
--   =  a value. == is two of them
--   ?  only a value that's attached, like --color=auto
--   %  only digits that are attached, like -j8
--   *  the rest of the word, like -Xmx4g
--   &  a command, up to a ; or +
--   !  a value, and nothing after it belongs to the command
local M = {}

---@class whatis.Command
---@field [1] string what it does
---@field [2]? string its flags
---@field one? boolean long names have one dash too, like gcc -shared
---@field bare? string which letters also work without a dash, like tar xzf
---@field subs? boolean the first argument picks what it does, like git commit
---@field shared? boolean its flags count after that, too
---@field also? string it also has the flags of this one
---@field wrap? integer another command starts after this many arguments
---@field late? boolean flags can stand between those arguments and the command
---@field runs? boolean the first argument can be another command, like yarn jest
---@field stop? boolean flags only count in front of the first argument
---@field behind? string whose flags come after a --
---@field rest? string what a -- means
---@field args? table<string, string> what some of its arguments mean

M.same = {
  gtar = 'tar', bsdtar = 'tar', egrep = 'grep', fgrep = 'grep', zgrep = 'grep', ggrep = 'grep', gsed = 'sed', gawk = 'awk', mawk = 'awk', nawk = 'awk', python3 = 'python', pip3 = 'pip',
  nodejs = 'node', ['docker-compose'] = 'docker compose', podman = 'docker', apt = 'apt-get', bash = 'sh', zsh = 'sh', dash = 'sh', ksh = 'sh', ash = 'sh', ['g++'] = 'gcc', cc = 'gcc', ['c++'] = 'gcc',
  clang = 'gcc', ['clang++'] = 'gcc', gmake = 'make', dnf = 'yum', readarray = 'mapfile', typeset = 'declare', ['local'] = 'declare', gunzip = 'gzip', zcat = 'gzip', md5sum = 'sha256sum',
  sha1sum = 'sha256sum', sha512sum = 'sha256sum', sha224sum = 'sha256sum', sha384sum = 'sha256sum', gradlew = 'gradle', mvnw = 'mvn', tofu = 'terraform', gdate = 'date', gfind = 'find', gxargs = 'xargs',
  gcp = 'cp', gmv = 'mv', grm = 'rm', gln = 'ln', gls = 'ls', gsort = 'sort', ghead = 'head', gtail = 'tail', gstat = 'stat', gcut = 'cut', gtimeout = 'timeout', greadlink = 'readlink', grealpath = 'realpath',
  mariadb = 'mysql', ['mariadb-dump'] = 'mysqldump', vi = 'vim', view = 'vim', gvim = 'vim', ['youtube-dl'] = 'yt-dlp', convert = 'magick', bunzip2 = 'bzip2', unxz = 'xz', xzcat = 'xz', unzstd = 'zstd', zstdcat = 'zstd',
  chgrp = 'chown', b2sum = 'sha256sum', base32 = 'base64', powershell = 'pwsh', ['mkfs.fat'] = 'mkfs.vfat', e2fsck = 'fsck', ['fsck.ext4'] = 'fsck', killall5 = 'killall', doas = 'sudo', k = 'kubectl', oc = 'kubectl', ['su-exec'] = 'gosu', ['npm i'] = 'npm install', ['npm add'] = 'npm install', ['npm t'] = 'npm test', ['npm run-script'] = 'npm run',
  ['npm un'] = 'npm uninstall', ['npm rm'] = 'npm uninstall', ['npm list'] = 'npm ls', ['npm x'] = 'npm exec', ['pnpm i'] = 'pnpm install', ['bun i'] = 'bun install',
  ['docker container run'] = 'docker run', ['docker container exec'] = 'docker exec', ['docker container ls'] = 'docker ps', ['docker container rm'] = 'docker rm', ['docker container stop'] = 'docker stop',
  ['docker container logs'] = 'docker logs', ['docker image build'] = 'docker build', ['docker image ls'] = 'docker images', ['docker image rm'] = 'docker rmi', ['docker image pull'] = 'docker pull',
  ['docker image push'] = 'docker push', ['cargo b'] = 'cargo build', ['cargo r'] = 'cargo run', ['cargo t'] = 'cargo test', ['cargo c'] = 'cargo check',
  ['brew rm'] = 'brew uninstall', ['brew remove'] = 'brew uninstall', ['yum upgrade'] = 'yum update', ['apt-get full-upgrade'] = 'apt-get dist-upgrade',
}

-- variables that hold flags for a command
M.variables = {
  CFLAGS = 'gcc', CXXFLAGS = 'gcc', CPPFLAGS = 'gcc', LDFLAGS = 'gcc', LDLIBS = 'gcc', LIBS = 'gcc', CGO_CFLAGS = 'gcc', CGO_LDFLAGS = 'gcc', CCFLAGS = 'gcc', NODE_OPTIONS = 'node', RUSTFLAGS = 'rustc',
  RUSTDOCFLAGS = 'rustc', JAVA_OPTS = 'java', JAVA_TOOL_OPTIONS = 'java', _JAVA_OPTIONS = 'java', JVM_OPTS = 'java', MAVEN_OPTS = 'java', GRADLE_OPTS = 'java', ['org.gradle.jvmargs'] = 'java', CATALINA_OPTS = 'java',
  SBT_OPTS = 'java', MAKEFLAGS = 'make', GOFLAGS = 'go', PYTEST_ADDOPTS = 'pytest', LESS = 'less', CC = 'gcc', CXX = 'gcc',
}

---@type table<string, whatis.Command>
M.commands = {
  -- files
  tree = { "draws a folder and what's in it", [[
L=|this many levels deep
a|hidden files too
d|only folders
I=|leaves out names like this
P=|only names like this
f|with the whole path
s|with sizes
h|with sizes like 4.0K
p|with modes
u|with owners
g|with groups
D|with dates
F|a sign after each name: / for folders, * for programs
C|in color
n|without colors
J|as json
X|as xml
H=|as html, for this address
i|without the lines
l|follows links to folders
x|stays on this disk
r|the other way around
t|the newest at the end
o=|writes to this file
noreport|without the counts at the end
dirsfirst|folders first
prune|without empty folders
gitignore|leaves out what git ignores
du|with the size of everything in a folder
filelimit=|leaves out folders with more files than this
]] },
  chattr = { 'changes what may happen to a file, on linux', [[
+i|nobody can change or delete it, not even root
-i|it can be changed again
+a|things can only be added at its end
-a|it can be changed again
+C|written in place, without copies (btrfs)
R|the folders and everything in them
V|says what it does
f|says nothing if it goes wrong
]] },
  lsattr = { "what may happen to a file, on linux. i means it can't be changed", [[
a|hidden files too
d|the folder itself, not what's in it
R|what's in the folders too
]] },
  fallocate = { 'makes a large file right away', [[
l= length=|how large, like 1G
o= offset=|starts here
n keep-size|the size of the file stays as it is
d dig-holes|turns zeros into holes, so it takes less space
p punch-hole|makes a hole
z zero-range|fills it with zeros
c collapse-range|cuts a part out
x posix|also works where the disk can't do it, but slower
v verbose|says more
]] },
  mkfifo = { 'makes a pipe that has a name', [[
m= mode=|with this mode
]] },
  locate = { "finds files by name in a list that's made now and then", [[
i ignore-case|upper or lower case doesn't matter
l= n= limit=|at most this many
c count|only how many
b basename|only looks at the name, not at the folders
r= regexp=|a regex
e existing|only files that are still there
0 null|a zero byte after each name
]] },
  whereis = { 'where a program and its manual are', [[
b|only programs
m|only manuals
s|only sources
]] },
  mdfind = { 'finds files with spotlight, on macs', [[
name=|only by the name
onlyin=|only in this folder
live|goes on when something changes
count|only how many
0|a zero byte after each path
]], one = true },
  mdls = { 'what spotlight knows about a file, on macs', [[
name=|only this
raw|only the value
]], one = true },
  ls = { 'lists files', [[
l|one file per line, with its mode, owner, size and date
a all|hidden files too, and . and ..
A almost-all|hidden files too, but not . and ..
h human-readable|sizes like 4.0K and 2.1G
t|the newest first
r reverse|the other way around
R recursive|what's in the folders too
S|the biggest first
1|one name per line
d directory|the folder itself, not what's in it
F classify?|a sign after each name: / for folders, * for programs, @ for links
p|a / after folders
i inode|with the number of the inode
s size|with the space each one takes on the disk
n numeric-uid-gid|like -l, with numbers for owner and group
g|like -l, without the owner
o|like -l, without the group
G no-group|on macs and bsd: in color. on linux: no group in long lists
L dereference|what links point to, instead of the links
c|with -t or -l: the time it last changed, its mode and owner too
u|with -t or -l: the time it was last read
X|by what's after the dot, on linux
U|not sorted, on linux. on macs: by the time it was made
Z context|with the labels of selinux
Q quote-name|names in quotes
e|with access control lists, on macs
O|with flags like hidden, on macs
@|with extended attributes, on macs
color?|in color
time-style=|how to write the date
full-time|with the full date and time
group-directories-first|folders first
sort=|by what to sort
]] },
  cp = { 'copies files', [[
r R recursive|folders too, with everything in them
a archive|folders too, and keeps modes, owners, times and links
p|keeps the mode, owner and times
preserve?|keeps the mode, owner and times
f force|if the old file can't be written to, deletes it and tries again
i interactive|asks before it overwrites something
n no-clobber|never overwrites anything
u update?|only files that are newer than the old ones, or aren't there yet
v verbose|prints each file
L dereference|copies what links point to, instead of the links
P no-dereference|copies links as links
H|follows links on the command line, but not in folders
d|keeps links as links
l link|makes hard links instead of copies
s symbolic-link|makes symbolic links instead of copies
t= target-directory=|the folder to copy into
T no-target-directory|the last name is the copy itself, not a folder to put it into
x one-file-system|stays on this file system
b|keeps a backup of what it overwrites
backup?|keeps a backup of what it overwrites
c|on macs: a clone, which takes no space until one of them changes
X|on macs: without extended attributes
reflink?|a clone, which takes no space until one of them changes
parents|makes the folders of the path too
]] },
  mv = { 'moves files, or gives them another name', [[
f force|overwrites without asking
i interactive|asks before it overwrites something
n no-clobber|never overwrites anything
v verbose|prints each file
u update?|only files that are newer than the old ones, or aren't there yet
t= target-directory=|the folder to move into
T no-target-directory|the last name is the new name, not a folder to put it into
b|keeps a backup of what it overwrites
backup?|keeps a backup of what it overwrites
]] },
  rm = { 'deletes files', [[
r R recursive|folders too, with everything in them
f force|never asks, and doesn't complain about files that aren't there
i|asks for each file
I|asks once before it deletes folders or more than three files
v verbose|prints each file
d dir|empty folders too
interactive?|when to ask
no-preserve-root|lets it delete /
preserve-root?|refuses to delete /
one-file-system|doesn't touch other file systems that are mounted in the folder
]], args = { ['/'] = 'everything on this computer', ['/*'] = 'everything on this computer', ['~'] = 'your home folder', ['~/'] = 'your home folder', ['~/*'] = 'everything in your home folder, except hidden files', ['*'] = 'everything here, except hidden files', ['./*'] = 'everything here, except hidden files' } },
  mkdir = { 'makes folders', [[
p parents|makes the folders above it too, and doesn't mind if it's there already
m= mode=|with this mode
v verbose|prints each folder
]] },
  rmdir = { 'deletes empty folders', [[
p parents|the folders above it too, if they are empty then
v verbose|prints each folder
ignore-fail-on-non-empty|doesn't complain when there's something in it
]] },
  ln = { 'makes links', [[
s symbolic|a symbolic link, which points to a path. without it, it's a second name for the same file (hard link)
f force|replaces what's there
n no-dereference|if there's already a link to a folder, replaces it instead of putting the new link into that folder
v verbose|prints each link
r relative|points there from the folder of the link, so both can be moved together
i interactive|asks before it replaces something
t= target-directory=|the folder to put the links into
T no-target-directory|the last name is the link itself, not a folder to put it into
h|the same as -n, on macs and bsd
F|on macs and bsd: replaces an empty folder too
b|keeps a backup of what it replaces
]] },
  touch = { 'sets the time of a file to now, and makes an empty one if it isn\'t there', [[
c no-create|doesn't make a new file
a|only the time it was last read
m|only the time it was last changed
t=|this time, written like 202612312359
d= date=|this time instead of now
r= reference=|the same time as this file
h no-dereference|the link itself, not what it points to
]] },
  chmod = { 'changes who can read, write and run a file', [[
R recursive|the folder and everything in it
v verbose|prints each file
c changes|prints each file that it changes
f silent quiet|no errors
h|the link itself, not what it points to
reference=|the same mode as this file
]] },
  chown = { 'changes who a file belongs to', [[
R recursive|the folder and everything in it
h no-dereference|the link itself, not what it points to
v verbose|prints each file
c changes|prints each file that it changes
f silent quiet|no errors
L|follows every link to a folder
H|follows links to folders, but only those on the command line
P|doesn't follow links
from=|only files that belong to this owner now
reference=|the same owner as this file
]] },
  install = { 'copies files and sets their mode and owner', [[
m= mode=|with this mode
d directory|makes folders
D|makes the folders above it first, on linux
o= owner=|who it belongs to
g= group=|which group it belongs to
s strip|takes out the names of functions and variables, so programs get smaller
t= target-directory=|the folder to copy into
T no-target-directory|the last name is the file, not a folder to put it into
v verbose|prints each file
p preserve-timestamps|keeps the times of the file
C compare|leaves it alone if it's the same already
c|does nothing, old versions needed it
b|keeps a backup of what it overwrites
]] },
  stat = { 'shows the size, mode, owner and times of a file', [[
c= format=|prints only this, like %s for the size, on linux
f?|on macs and bsd: prints only this, like %z for the size. on linux: about the file system, not the file
printf=|like -c, but without a new line
L dereference|what a link points to, instead of the link
terse|everything in one line
t?|everything in one line. on macs and bsd: how times look, like %Y-%m-%d
x|on macs: written like on linux
]] },
  du = { 'shows how much space files and folders take', [[
s summarize|only a sum for each one
h human-readable|sizes like 4.0K and 2.1G
a all|files too, not only folders
c total|with a sum at the end
d= max-depth=|only this many folders deep
k|in KiB
m|in MiB
b bytes|how long the files are in bytes, not the space they take
apparent-size|how long the files are, not the space they take
x one-file-system|stays on this file system
L dereference|follows links
S separate-dirs|leaves the folders in a folder out of its sum
exclude=|leaves out what fits
0 null|a zero byte after each line instead of a new line
time|with the time something in it last changed
]] },
  df = { 'shows how much space is left on each disk', [[
h human-readable|sizes like 4.0K and 2.1G
H si|the same, but with 1000 instead of 1024
T print-type|with the type of the file system
i inodes|how many more files fit (inodes), instead of space
a all|empty ones too, like /proc
k|in KiB
m|in MiB
l local|only disks of this machine
t= type=|only this type of file system
x= exclude-type=|not this type of file system
P portability|always one line for each
output?|only these columns
total|with a sum at the end
]] },
  find = { 'looks for files in a folder and everything in it', [[
-name=|its name fits
-iname=|its name fits, and upper or lower case doesn't matter
-path= -wholename=|its whole path fits
-ipath=|its whole path fits, and upper or lower case doesn't matter
-regex=|its whole path fits this regex
-iregex=|the same as -regex, and upper or lower case doesn't matter
-regextype=|the kind of regex
-type=|f for files, d for folders, l for links
-maxdepth=|at most this many folders deep
-mindepth=|at least this many folders deep
-size=|its size. + is for more, - for less
-mtime=|changed this many days ago. + is for more, - for less
-mmin=|changed this many minutes ago. + is for more, - for less
-atime=|read this many days ago. + is for more, - for less
-amin=|read this many minutes ago. + is for more, - for less
-ctime=|its content, mode or owner changed this many days ago. + is for more, - for less
-cmin=|its content, mode or owner changed this many minutes ago. + is for more, - for less
-newer=|changed after this file
-newermt=|changed after this date
-user=|belongs to this user
-group=|belongs to this group
-nouser|belongs to a user that doesn't exist
-nogroup|belongs to a group that doesn't exist
-perm=|has this mode. with - in front all of these bits, with / one of them
-empty|empty files and folders
-executable|you can run it
-readable|you can read it
-writable|you can write to it
-samefile=|the same file under another name
-inum=|the file with this inode
-links=|has this many names (hard links)
-delete|deletes it
-exec& -execdir&|runs a command. {} is the file. \; ends the command, and + gives it many files at once
-ok& -okdir&|like -exec, but asks first
-print|prints its path
-print0|prints its path with a zero byte after it, so names with spaces are safe. goes with xargs -0
-printf=|prints it like this
-ls|prints it like ls -l
-prune|doesn't go into this folder
-quit|stops there
-not|the opposite of what's next
-o -or|or
-a -and|and
-depth|what's in a folder comes before the folder
-xdev -mount|stays on this file system
-follow|follows links
-L|follows links
-P|doesn't follow links
-H|follows links on the command line only
-E|modern regexes, on macs and bsd
-x|stays on this file system, on macs and bsd
-daystart|counts days from midnight
-true|always fits
-false|never fits
]] },
  xargs = { 'runs a command with what it reads as arguments', [[
0 null|there's a zero byte between them, like from find -print0
n= max-args=|at most this many for each command
P= max-procs=|runs this many commands at the same time. 0 is as many as it can
I=|puts each one where this stands in the command, usually {}
r no-run-if-empty|doesn't run the command when there's nothing
t verbose|prints each command
d= delimiter=|what's between them
L= max-lines=|this many lines for each command
p interactive|asks before each command
a= arg-file=|reads them from this file
E=|stops at this word
s= max-chars=|how long a command can get
x exit|stops if a command gets too long
o open-tty|the command can read from the terminal
J=|on macs and bsd: puts all of them where this stands
i|puts each one where {} stands
]], wrap = 0 },
  rsync = { 'copies only what\'s different, to other machines too', [[
a archive|folders with everything in them, and keeps links, modes, times and owners
v verbose|prints each file
z compress|packs it on the way
P|shows how far it is, and keeps files that are only half there
r recursive|folders too
h human-readable|sizes like 2.1G
n dry-run|only shows what it would do
delete|deletes what isn't in the source anymore
e= rsh=|how to connect, like ssh -p 2222
exclude=|leaves out what fits
include=|copies what fits, even if --exclude says no
exclude-from=|leaves out what's in this file
include-from=|copies what's in this file, even if --exclude says no
files-from=|copies the files in this list
progress|shows how far it is
partial|keeps files that are only half there
u update|leaves files alone that are newer over there
t times|keeps the times
l links|copies links as links
L copy-links|copies what links point to, instead of the links
p perms|keeps the modes
o owner|keeps the owner
g group|keeps the group
D|keeps devices and special files
H hard-links|keeps hard links
A acls|keeps access control lists
X xattrs|keeps extended attributes
E executability|keeps whether it can be run
c checksum|compares what's in the files, not only size and time
i itemize-changes|says what changed about each file
R relative|keeps the whole path
W whole-file|sends whole files, not only what's different in them
q quiet|only errors
S sparse|doesn't write long rows of zeros
x one-file-system|stays on this file system
O omit-dir-times|leaves out the times of folders
J omit-link-times|leaves out the times of links
b backup|keeps a backup of what it overwrites or deletes
backup-dir=|where backups go
f= filter=|a rule for what to copy
C cvs-exclude|leaves out .git, *.o and the like
stats|how much it did
bwlimit=|at most this many KiB per second
ignore-existing|leaves files alone that are there already
existing|only files that are there already
remove-source-files|deletes each file here after it's copied
delete-after|deletes after copying
delete-before|deletes before copying
delete-during|deletes while copying
delete-excluded|deletes what --exclude leaves out, too
inplace|writes into the old file instead of a new one
append|only adds to files that are shorter over there
info=|what to print
timeout=|gives up after this many seconds without data
port=|the port of the rsync server
no-owner no-o|doesn't keep the owner
no-group no-g|doesn't keep the group
no-perms no-p|doesn't keep the modes
chmod=|with this mode
chown=|with this owner
rsync-path=|where rsync is over there
size-only|only looks at the size to see if a file is different
numeric-ids|keeps the numbers of owners, not their names
max-size=|leaves out bigger files
min-size=|leaves out smaller files
mkpath|makes the folders above it
password-file=|reads the password from this file
log-file=|writes what it does into this file
4 ipv4|only ipv4
6 ipv6|only ipv6
]] },
  scp = { 'copies files over ssh', [[
r|folders too, with everything in them
P=|the port
p|keeps modes and times
i=|the key to use
C|packs it on the way
q|doesn't show how far it is
v|says what it's doing
o=|a setting like in ~/.ssh/config
3|copies between two other machines through this one
l=|at most this many kbit per second
O|the old way to copy (scp), not sftp
J=|goes through this machine
F=|the config file to use
B|never asks for a password
c=|how to encrypt
S=|the program that connects
T|doesn't check the names of the files it gets
4|only ipv4
6|only ipv6
]] },
  tar = { 'packs files into one archive and takes them out again', [[
x extract get|takes the files out
c create|makes an archive
t list|lists what's in it
r append|adds files to it
u update|adds files that are newer than those in it
f= file=|which archive. - is what comes in or goes out
z gzip|packed with gzip (.tar.gz, .tgz)
j bzip2|packed with bzip2 (.tar.bz2)
J xz|packed with xz (.tar.xz)
zstd|packed with zstd (.tar.zst)
Z compress|packed with compress (.tar.Z)
lzma|packed with lzma (.tar.lzma)
a auto-compress|the ending of the name says how to pack it
I= use-compress-program=|packs with this program
v verbose|prints each name
C= directory=|goes into this folder first
p preserve-permissions same-permissions|keeps the modes just like they are in it
k keep-old-files|doesn't overwrite files
skip-old-files|leaves files alone that are there already
keep-newer-files|leaves files alone that are newer than those in it
overwrite|overwrites files
O to-stdout|prints the files instead of writing them
h dereference|packs what links point to, instead of the links
P absolute-names|keeps the / in front of names
m touch|the files get the time of now, not the one in the archive
o|the files belong to you, not to who's in the archive
no-same-owner|the files belong to you, not to who's in the archive
same-owner|the files belong to who's in the archive
no-same-permissions|the modes follow your umask, not the archive
strip-components= strip=|leaves out this many folders at the start of each path
exclude=|leaves out what fits
X= exclude-from=|leaves out what's in this file
exclude-vcs|leaves out .git and the like
T= files-from=|packs the files in this list
null|there's a zero byte between the names in the list
wildcards|the names can have * and ?
no-recursion|doesn't go into folders
owner=|who the files belong to in the archive
group=|which group the files belong to in the archive
numeric-owner|numbers for owners, not names
mode=|the mode of the files in the archive
mtime=|the time of the files in the archive
sort=|the order of the files. name makes the same archive each time
format=|the kind of archive
transform= xform=|changes the names with s/old/new/
totals|how many bytes it was
S sparse|doesn't store long rows of zeros
g= listed-incremental=|only what changed since the last time, which is in this file
one-file-system|stays on this file system
remove-files|deletes the files after packing them
delete|takes files out of the archive for good
checkpoint?|shows that it's still working
W verify|checks the archive after writing it
w interactive|asks for each file
xattrs|with extended attributes
no-xattrs|without extended attributes
no-mac-metadata|without the ._ files of macs
acls|with access control lists
selinux|with the labels of selinux
warning=|which warnings to show
ignore-failed-read|doesn't stop at files it can't read
hard-dereference|packs hard links as files of their own
]], bare = '%a' },
  zip = { 'packs files into a .zip', [[
r recurse-paths|folders too, with everything in them
9|as small as it gets, but slower
0|only stores them, without making them smaller
q quiet|prints less
j junk-paths|only the names, without their folders
e encrypt|asks for a password
P= password=|with this password, which others on this machine can see
x= exclude=|leaves out what fits
i= include=|only what fits
u update|adds new files, and those that changed
f freshen|only files in it that changed
d delete|takes files out of it for good
m move|deletes the files after packing them
y symlinks|keeps links as links
X no-extra|without extras like the owner
T test|checks it afterwards
v verbose|says what it's doing
s= split-size=|in parts of this size
-FS filesync|makes it the same as the folder, so files that are gone get taken out
@|reads the names from its input
]] },
  unzip = { 'takes files out of a .zip', [[
o|overwrites without asking
n|never overwrites anything
d=|the folder to put them into
q|prints less
l|lists what's in it
t|checks it
p|prints the files instead of writing them
j|without the folders in it
x=|leaves these out
u|only files that are newer, or aren't there yet
P=|with this password
v|lists what's in it, with more about each file
a|changes the line endings of text files to those of this system
C|upper or lower case of names doesn't matter
X|gives the files back their owner
Z|says more about the file
]] },
  gzip = { 'packs a file, and gunzip and zcat unpack it', [[
d decompress uncompress|unpacks it
c stdout to-stdout|prints the result and leaves the file alone
k keep|keeps the original
f force|overwrites without asking
9 best|as small as it gets, but slower
1 fast|fast, but bigger
r recursive|every file in the folder
l list|how much smaller it got
n no-name|leaves out the name and time of the file
N name|with the name and time of the file
t test|checks it
v verbose|says how much smaller it got
q quiet|no warnings
#|how small. 1 is fast, 9 is smallest
]] },
  bzip2 = { 'packs a file, and bunzip2 unpacks it', [[
d decompress|unpacks it
z compress|packs it
c stdout|prints the result and leaves the file alone
k keep|keeps the original
f force|overwrites without asking
t test|checks it
v verbose|says how much smaller it got
q quiet|no warnings
#|how small. 1 is fast, 9 is smallest
]] },
  xz = { 'packs a file, and unxz unpacks it', [[
d decompress|unpacks it
z compress|packs it
c stdout to-stdout|prints the result and leaves the file alone
k keep|keeps the original
f force|overwrites without asking
e extreme|a bit smaller, but a lot slower
T= threads=|with this many threads. 0 is one for each core
t test|checks it
l list|says more about it
v verbose|shows how far it is
q quiet|no warnings
#|how small. 0 is fast, 9 is smallest
]] },
  zstd = { 'packs a file, and unzstd unpacks it', [[
d decompress|unpacks it
o=|the file to write
c stdout|prints the result
k keep|keeps the original
f force|overwrites without asking
rm|deletes the original
T= threads=|with this many threads. 0 is one for each core
ultra|allows the levels 20 to 22
long?|looks further back for repeats, for big files
q quiet|prints less
t test|checks it
l list|says more about it
v verbose|says more
#|how small. 1 is fast, 19 is small
]] },
  dd = { 'copies bytes from one place to another', [[
.if=|where to read from
.of=|where to write to. everything there gets lost
.bs=|how many bytes at once
.count=|how many blocks of bs
.skip=|leaves out this many blocks at the start of what it reads
.seek=|leaves out this many blocks at the start of what it writes
.conv=|notrunc keeps the rest of the file, fsync waits until it's on the disk
.status=|progress shows how far it is, none prints nothing
.iflag=|how to read
.oflag=|how to write. direct goes past the cache
.ibs=|how many bytes to read at once
.obs=|how many bytes to write at once
]] },
  mktemp = { 'makes an empty file with a random name', [[
d directory|a folder instead of a file
t|in the folder for temporary files
p= tmpdir?|in this folder
u dry-run|only prints a name
q quiet|no errors
suffix=|what's at the end of the name
]] },
  readlink = { 'shows where a link points', [[
f canonicalize|the full path, with every link on the way followed
e canonicalize-existing|the same, but all of it has to exist
m canonicalize-missing|the same, but nothing has to exist
n no-newline|no new line at the end
]] },
  realpath = { 'prints the full path, with every link on the way followed', [[
s strip no-symlinks|doesn't follow links
m canonicalize-missing|nothing of it has to exist
e canonicalize-existing|all of it has to exist
q quiet|no errors
relative-to=|the way there from this folder
]] },
  basename = { 'prints a path without its folders', [[
s= suffix=|without this at the end
a multiple|takes more than one path
]] },
  dirname = { 'prints the folder of a path' },
  pwd = { 'prints which folder this is', [[
P physical|with every link on the way followed
L logical|the way you went, links and all
]] },
  cd = { 'goes to another folder', [[
P|with every link on the way followed
L|keeps links in the path
]] },
  file = { 'guesses what kind of file it is', [[
b brief|without the name
i mime|as a mime type, like text/plain
I|as a mime type, on macs
mime-type|only the mime type, like text/plain
mime-encoding|only the encoding, like utf-8
L dereference|what a link points to
z uncompress|looks into packed files
s special-files|looks into disks too
k keep-going|everything it could be
]] },
  split = { 'cuts a file into pieces', [[
b= bytes=|pieces of this size
l= lines=|pieces with this many lines
n= number=|this many pieces
d|numbers at the end of the names instead of letters
a= suffix-length=|how many letters or numbers there are at the end of the names
additional-suffix=|what's at the end of each name
filter=|gives each piece to this command
]] },
  truncate = { 'makes a file shorter or longer', [[
s= size=|the new size. 0 empties it
c no-create|doesn't make new files
r= reference=|the same size as this file
]] },

  -- text
  patch = { 'changes files the way a .patch or .diff file says', [[
p= strip=|cuts this many folders from the start of the names. -p1 is for patches from git
i= input=|reads the patch from this file
R reverse|takes the changes back
N forward|leaves out what looks like it's done already
dry-run|only says what would happen
C check|only says what would happen, on macs and bsd
d= directory=|goes into this folder first
b backup|keeps the old file as .orig
E remove-empty-files|deletes files that end up empty
f force|doesn't ask
t batch|doesn't ask, and leaves out what doesn't fit
s quiet silent|only says something if it goes wrong
u unified|the patch has lines with + and -
o= output=|writes here instead of changing the file
r= reject-file=|writes what didn't fit here
F= fuzz=|how many lines around a change may be different
l ignore-whitespace|spaces and tabs may be different
no-backup-if-mismatch|no .orig files if it doesn't fit exactly
binary|leaves the ends of lines as they are
merge?|marks conflicts in the file, like git does
verbose|says more
]] },
  more = { 'shows text page by page', [[
s|only one empty line in a row
]] },
  expr = { 'calculates, or cuts a text' },
  factor = { 'which primes a number is made of' },
  numfmt = { 'turns 1.5G into a number, and back', [[
to=|writes it with letters. iec counts in 1024, si in 1000
from=|reads numbers with letters. iec counts in 1024, si in 1000
suffix=|puts this after each number
padding=|this wide
field=|only this column
d= delimiter=|what's between the columns
format=|how it looks, like %.2f
grouping|with commas
header?|leaves the first lines alone
round=|up, down or nearest
to-unit=|counts in this many, like 1024
from-unit=|the numbers count in this many
invalid=|what happens if it isn't a number
]] },
  cksum = { 'a checksum of files', [[
a= algorithm=|which hash, like sha256
c check|checks the sums in a file
]] },
  md5 = { 'hashes files, on macs and bsd', [[
q|only the hash
s=|hashes this text
r|the hash first
]] },
  codespell = { 'finds typos', [[
w write-changes|repairs them
S= skip=|leaves out these files
L= ignore-words-list=|these words are fine
I= ignore-words=|the words in this file are fine
x= exclude-file=|the lines in this file are fine
f check-filenames|names of files too
H check-hidden|hidden files too
q= quiet-level=|how little it says
i= interactive=|asks before it changes something
C= context=|with this many lines around
D= dictionary=|with this list of words. - is its own
builtin=|which of its own lists
ignore-regex=|leaves out what fits
count|how many there are
]] },
  cat = { 'prints files', [[
n number|numbers the lines
b number-nonblank|numbers the lines that aren't empty
A show-all|shows tabs, line ends and other invisible characters
v show-nonprinting|shows invisible characters
e|shows line ends as $, and invisible characters
E show-ends|shows line ends as $
t|shows tabs as ^I, and invisible characters
T show-tabs|shows tabs as ^I
s squeeze-blank|several empty lines become one
]] },
  head = { 'prints the start of a file', [[
n= lines=|this many lines. with a - in front, all but the last ones
c= bytes=|this many bytes. with a - in front, all but the last ones
q quiet silent|doesn't print the names of files
v verbose|prints the names of files
#|this many lines
]] },
  tail = { 'prints the end of a file', [[
n= lines=|this many lines. with a + in front, everything from that line on
f|waits and prints what gets added
follow?|waits and prints what gets added
F|like -f, and opens the file again when a new one takes its place, like logs do
c= bytes=|this many bytes. with a + in front, everything from that byte on
q quiet silent|doesn't print the names of files
v verbose|prints the names of files
r|the other way around, on macs and bsd
s= sleep-interval=|looks again after this many seconds
pid=|stops when this process does
retry|keeps trying if the file isn't there
#|this many lines
]] },
  grep = { 'prints the lines that fit', [[
i ignore-case|upper or lower case doesn't matter
v invert-match|the lines that don't fit
r recursive|every file in the folder
R dereference-recursive|every file in the folder, and follows links
n line-number|with the number of the line
l files-with-matches|only the names of files that have one
L files-without-match|only the names of files that have none
c count|only how many lines fit
o only-matching|only the part of the line that fits
E extended-regexp|modern regexes, where + ? | ( ) { } work without a backslash
F fixed-strings|looks for plain text, not a regex
P perl-regexp|regexes like in perl, with \d and lookaheads. the grep of macs doesn't have it
G basic-regexp|old regexes, where + ? | ( ) { } need a backslash
e= regexp=|what to look for. there can be several, and they can start with a -
f= file=|looks for each line of this file
q quiet silent|prints nothing. the exit code says if there was one
s no-messages|no errors about files that aren't there
w word-regexp|only whole words
x line-regexp|only whole lines
A= after-context=|with this many lines after it
B= before-context=|with this many lines before it
C= context=|with this many lines around it
m= max-count=|stops after this many lines
h no-filename|without the names of files
H with-filename|with the names of files
a text|treats binary files like text
I|skips binary files
z null-data|lines end with a zero byte, so it can look at more than one line
Z null|a zero byte after the names of files
b byte-offset|with how many bytes come before it
d= directories=|what to do with folders
include=|only files whose names fit
exclude=|leaves out files whose names fit
exclude-dir=|leaves out folders whose names fit
color? colour?|in color
line-buffered|prints each line right away
binary-files=|what to do with binary files
#|with this many lines around it
]] },
  rg = { 'prints the lines that fit, in all files of a folder (ripgrep)', [[
i ignore-case|upper or lower case doesn't matter
S smart-case|upper or lower case only matters if you typed something in upper case
s case-sensitive|upper or lower case matters
v invert-match|the lines that don't fit
n line-number|with the number of the line
N no-line-number|without the number of the line
l files-with-matches|only the names of files that have one
files-without-match|only the names of files that have none
c count|only how many lines fit
o only-matching|only the part of the line that fits
F fixed-strings|looks for plain text, not a regex
P pcre2|regexes like in perl, with lookaheads
e= regexp=|what to look for. there can be several, and they can start with a -
f= file=|looks for each line of this file
q quiet|prints nothing. the exit code says if there was one
w word-regexp|only whole words
x line-regexp|only whole lines
A= after-context=|with this many lines after it
B= before-context=|with this many lines before it
C= context=|with this many lines around it
m= max-count=|stops after this many lines in each file
g= glob=|only files whose names fit. with a ! in front, all others
iglob=|the same as -g, and upper or lower case doesn't matter
t= type=|only this kind of file, like js or py
T= type-not=|not this kind of file
u unrestricted|looks at files in .gitignore too. twice also at hidden ones, three times at binary ones
. hidden|hidden files too
no-ignore|files in .gitignore too
U multiline|it can go over several lines
r= replace=|prints this instead of what fits
files|only lists the files it would look at
L follow|follows links
z search-zip|looks into packed files
0 null|a zero byte after the names of files
p pretty|in color, with headings and line numbers
a text|treats binary files like text
I no-filename|without the names of files
H with-filename|with the names of files
M= max-columns=|leaves out lines that are longer than this
d= max-depth=|only this many folders deep
j= threads=|with this many threads
heading|the name of the file above its lines
no-heading|the name of the file in front of each line
vimgrep|one line for each place, with line and column, for editors
column|with the column
json|as json
sort=|in this order
stats|how much it looked at
color=|when to use color
no-messages|no errors about files
passthru|prints the other lines too
]] },
  sed = { 'edits text line by line', [[
i? in-place?|changes the file itself. macs and bsd need the ending for a backup after it, like -i ''
n quiet silent|prints only the lines that a p asks for
e= expression=|an edit. there can be several
E r regexp-extended|modern regexes, where + ? | ( ) { } work without a backslash
f= file=|reads the edits from this file
s separate|treats each file on its own
z null-data|lines end with a zero byte
u unbuffered|prints each line right away
follow-symlinks|with -i, changes what a link points to
posix|without the extras of gnu
debug|explains the edits
]] },
  awk = { 'goes through text line by line and splits it into fields', [[
F=|what's between the fields
v=|sets a variable
f=|reads the program from this file
i=|loads this file. inplace changes the file itself (gawk)
]] },
  sort = { 'sorts lines', [[
n numeric-sort|as numbers, so 10 comes after 9
r reverse|the other way around
u unique|each line only once
k= key=|by this field, counted from 1
t= field-separator=|what's between the fields
h human-numeric-sort|as sizes like 2K and 1G
V version-sort|as versions, so 1.10 comes after 1.9
g general-numeric-sort|as numbers, even ones like 1e6
f ignore-case|upper or lower case doesn't matter
o= output=|writes into this file. it can be the one it reads
M month-sort|as months, jan before feb
R random-sort|in random order, but equal lines stay together
c check?|only checks whether it's sorted
C|the same as -c, but prints nothing
m merge|merges files that are sorted already
s stable|equal lines keep their order
z zero-terminated|lines end with a zero byte
b ignore-leading-blanks|spaces at the start don't matter
d dictionary-order|only letters, digits and spaces matter
S= buffer-size=|how much memory to use
T= temporary-directory=|where to put temporary files
parallel=|with this many threads
]] },
  uniq = { 'leaves out lines that are the same as the one before', [[
c count|with how often each one is there
d repeated|only lines that are there more than once
u unique|only lines that are there once
i ignore-case|upper or lower case doesn't matter
f= skip-fields=|leaves out this many fields when it compares
s= skip-chars=|leaves out this many characters when it compares
w= check-chars=|only compares this many characters
D|every line that's there more than once
z zero-terminated|lines end with a zero byte
]] },
  cut = { 'prints a part of each line', [[
d= delimiter=|what's between the fields. it's a tab without this
f= fields=|which fields, counted from 1
c= characters=|which characters, counted from 1
b= bytes=|which bytes, counted from 1
s only-delimited|leaves out lines that don't have it
complement|everything but these
output-delimiter=|what to print between the fields
w|spaces and tabs are between the fields, on macs and bsd
z zero-terminated|lines end with a zero byte
]] },
  tr = { 'swaps or deletes characters', [[
d delete|deletes these characters
s squeeze-repeats|several of the same in a row become one
c C complement|every character but these
t truncate-set1|leaves out characters that have no partner
]] },
  wc = { 'counts lines, words and bytes', [[
l lines|only lines
w words|only words
c bytes|only bytes
m chars|only characters
L max-line-length|how long the longest line is
]] },
  tee = { 'prints its input and writes it into a file too', [[
a append|adds to the file instead of overwriting it
i ignore-interrupts|keeps going after ctrl+c
]] },
  diff = { 'shows how two files are different', [[
u|with a few lines around each change, like in a patch
U= unified=|with this many lines around each change
r recursive|every file in the folders
q brief|only says whether they are different
N new-file|treats missing files as empty ones
w ignore-all-space|spaces don't matter
b ignore-space-change|it doesn't matter how many spaces there are
B ignore-blank-lines|empty lines don't matter
Z ignore-trailing-space|spaces at the end don't matter
i ignore-case|upper or lower case doesn't matter
y side-by-side|next to each other
W= width=|how wide it can be
c|with a few lines around each change, in the old format
a text|treats binary files like text
s report-identical-files|also says when they are the same
x= exclude=|leaves out files whose names fit
I= ignore-matching-lines=|lines that fit don't matter
p show-c-function|with the function each change is in
d minimal|looks longer for a smaller difference
color?|in color
label=|a name for the file
strip-trailing-cr|windows line endings don't matter
suppress-common-lines|with -y, leaves out lines that are the same
git|the start of a file in a patch from git
]] },
  cmp = { 'says where two files start to be different', [[
s quiet silent|prints nothing. the exit code says if they are the same
l verbose|every byte that's different
b print-bytes|with the bytes
n= bytes=|only looks at this many bytes
i= ignore-initial=|leaves out this many bytes at the start
]] },
  comm = { 'compares two sorted files line by line', [[
1|leaves out lines that are only in the first file
2|leaves out lines that are only in the second file
3|leaves out lines that are in both
check-order|stops if they aren't sorted
nocheck-order|doesn't check whether they are sorted
]] },
  paste = { 'puts lines of files next to each other', [[
d= delimiters=|what to put between them. it's a tab without this
s serial|all lines of a file in one line
]] },
  column = { 'prints text in columns', [[
t table|lines up the columns
s= separator=|what's between the columns in the text
o= output-separator=|what to print between the columns
c|how wide it can be
n|on macs and bsd: several separators in a row aren't one
x|fills rows before columns
J json|as json
N= table-columns=|the names of the columns
]] },
  seq = { 'counts', [[
s= separator=|what's between the numbers
w equal-width|zeros in front, so all have the same length
f= format=|how to write the numbers
]] },
  nl = { 'numbers lines', [[
b= body-numbering=|which lines. a is for all of them
w= number-width=|how wide the numbers are
s= number-separator=|what's between the number and the line
n= number-format=|ln is left, rn right, rz right with zeros
v= starting-line-number=|the first number
]] },
  fold = { 'cuts long lines', [[
w= width=|how long lines can be
s spaces|only cuts at spaces
]] },
  base64 = { 'turns bytes into letters that are safe to send, and back', [[
d decode|turns it back
D|turns it back, on macs
w= wrap=|how long lines get. 0 puts everything into one line
i|on macs the file to read. on linux it skips characters that don't belong there
o= output=|the file to write, on macs
b= break=|how long lines get, on macs
]] },
  xxd = { 'shows the bytes of a file in hex, or turns hex back', [[
p ps plain|only the hex digits
r revert|turns hex back into bytes
l= len=|only this many bytes
s= seek=|starts at this byte
c= cols=|this many bytes on each line
g= groupsize=|this many bytes together
i include|as an array for c
u|hex digits in upper case
b bits|in binary
e|little-endian
]], one = true },
  od = { 'shows the bytes of a file', [[
A= address-radix=|how to write the position: d decimal, o octal, x hex, n not at all
t= format=|how to write the bytes, like x1 for each one in hex
N= read-bytes=|only this many bytes
j= skip-bytes=|starts at this byte
v output-duplicates|doesn't shorten lines that are the same
w? width?|this many bytes on each line
c|as characters
x|in hex, two bytes at a time
b|in octal
d|in decimal, two bytes at a time
]] },
  hexdump = { 'shows the bytes of a file in hex', [[
C canonical|in hex, with the text next to it
n= length=|only this many bytes
s= skip=|starts at this byte
v no-squeezing|doesn't shorten lines that are the same
e= format=|how to write them
x|in hex, two bytes at a time
c|as characters
]] },
  strings = { 'prints the text that\'s in a binary file', [[
n= bytes=|only text that's at least this long
a all|looks at the whole file
t= radix=|with where it is: d decimal, x hex, o octal
e= encoding=|l is utf-16, like windows programs have
]] },
  jq = { 'reads json and changes it', [[
r raw-output|prints text without quotes
c compact-output|each result on one line
n null-input|doesn't read anything
s slurp|puts everything it reads into one array
e exit-status|the exit code says whether the last result was false or null
S sort-keys|sorts the keys
R raw-input|each line is text, not json
j join-output|like -r, and no new line after each result
C color-output|in color
M monochrome-output|without color
a ascii-output|writes other characters as \u1234
f= from-file=|reads the program from this file
arg==|makes a variable with this text
argjson==|makes a variable with this json
slurpfile==|makes a variable with the json in this file
rawfile==|makes a variable with the text in this file
args|what's left goes into $ARGS.positional as text
jsonargs|what's left goes into $ARGS.positional as json
tab|indents with tabs
indent=|indents with this many spaces
stream|reads big json piece by piece
unbuffered|prints each result right away
L=|where to look for modules
]] },
  less = { 'shows text page by page', [[
N|with line numbers
S|cuts long lines off instead of wrapping them
R|keeps colors
F|quits if everything fits on the screen
X|leaves the text on the screen when it quits
i|upper or lower case doesn't matter when searching
I|upper or lower case never matters when searching
M|says more at the bottom
n|no line numbers
r|shows control characters as they are
s|several empty lines become one
E|quits at the end
e|quits when it gets to the end twice
x=|how wide tabs are
+F|starts at the end and waits for more, like tail -f
+G|starts at the end
]] },
  vim = { 'edits text', [[
c=|runs this command after opening the file
u=|uses this config. NONE is for no config
n|no swap file
N|not like the old vi
R|you can't write the file by mistake
d|shows how files are different
o|every file in its own window
O|every file in its own window, next to each other
p|every file in its own tab
b|for binary files
e|starts in ex mode
s|prints nothing, after -e
S=|runs this script after opening the file
i=|where it keeps what it remembers. NONE is for nowhere
es|ex mode without printing anything
-es -Es|runs commands without showing anything
E|starts in ex mode
clean|without your config and plugins
cmd=|runs this command before the config
noplugin|without plugins
startuptime=|writes what takes how long at the start into this file
]] },
  nvim = { 'edits text', [[
headless|without showing anything
l!|runs this lua script and quits
clean|without your config and plugins
embed|for programs that talk to it
listen=|where other programs can reach it
server=|talks to the nvim that listens here
remote|opens files in the nvim of --server
V?|writes what it's doing
]], also = 'vim' },
  envsubst = { 'fills in variables like $HOME' },
  tac = { 'prints a file from the last line to the first' },
  rev = { 'turns each line around' },
  shuf = { 'puts lines in random order', [[
n= head-count=|at most this many
e echo|the arguments are the lines
i= input-range=|the numbers from here to there, like 1-6
r repeat|the same one can come again
]] },

  -- network
  traceroute = { 'which way data takes to a computer', [[
n|doesn't look up names
m=|at most this many steps
I|with icmp, like ping
T|with tcp, on linux
p=|to this port
q=|this many tries for each step
w=|waits this many seconds for an answer
4|over ipv4
6|over ipv6
]] },
  mtr = { 'ping for every step on the way', [[
r report|counts first, then prints it once
w report-wide|the same, with whole names
c= report-cycles=|this many pings
n no-dns|doesn't look up names
b show-ips|names and addresses
i= interval=|every this many seconds
T tcp|with tcp
u udp|with udp
P= port=|to this port
m= max-ttl=|at most this many steps
j json|as json
4|over ipv4
6|over ipv6
]] },
  whois = { 'who a domain or an address belongs to', [[
h=|asks this server
p=|on this port
]] },
  arp = { 'which network card belongs to an address', [[
a|everything it knows
n|without names
d=|forgets this one
s==|remembers this one
i=|only on this network card
]] },
  route = { 'where data goes', [[
n|numbers instead of names
]] },
  ifconfig = { 'shows and changes the network, on macs and old linux', [[
a|also ones that are off
s|a short list
v|says more
]] },
  telnet = { 'talks to a port, without encryption' },
  nmcli = { 'the network settings of linux', [[
t terse|for scripts, with : between the columns
f= fields=|only these columns
g= get-values=|only these values
p pretty|easier to read
m= mode=|tabular or multiline
c= colors=|in color or not
a ask|asks for what's missing, like the password
s show-secrets|with passwords
w= wait=|waits at most this many seconds
]] },
  ['firewall-cmd'] = { 'the firewall of fedora and red hat', [[
permanent|stays after a restart, but only counts after --reload
reload|starts to use what was saved
list-all|everything about a zone
list-ports|which ports are open
list-services|which services may be used
add-port=|opens this port, like 8080/tcp
remove-port=|closes this port
add-service=|allows this service, like https
remove-service=|doesn't allow it anymore
add-rich-rule=|a rule with more details
remove-rich-rule=|takes such a rule away
add-source=|this zone is for these addresses
add-interface=|this zone is for this network card
add-masquerade|hides the network behind this computer
add-forward-port=|leads a port somewhere else
zone=|for this zone
new-zone=|makes a zone
state|whether it's on
get-active-zones|which zones are in use
get-default-zone|the zone that's used if nothing else fits
set-default-zone=|another zone for the rest
runtime-to-permanent|keeps everything that counts now
timeout=|takes it back after this long
]] },
  nft = { 'the newer firewall of linux', [[
f= file=|reads the rules from this file
a handle|with the number of each rule, to delete it
n numeric|numbers instead of names
j json|as json
c check|only checks the rules
e echo|prints what it added
s stateless|without counters
i interactive|you can type rules
]] },
  rclone = { 'copies files to and from clouds', [[
P progress|shows how far it is
v verbose|says more
q quiet|only says errors
n dry-run|only says what it would do
i interactive|asks each time
u update|leaves out files that are newer there
c checksum|compares hashes, not times
size-only|only compares sizes
ignore-existing|leaves out files that are there already
transfers=|this many files at the same time
checkers=|this many comparisons at the same time
include=|only these files
exclude=|leaves these files out
filter=|a rule. + takes them, - leaves them out
filter-from=|rules from this file
include-from=|only what's in this list
exclude-from=|leaves out what's in this list
files-from=|exactly the files in this list
max-age=|only files that aren't older than this
min-age=|only files that are older than this
max-size=|only files that aren't larger than this
min-size=|only files that are larger than this
max-depth=|this many levels deep
bwlimit=|at most this fast, like 1M
fast-list|fewer requests, more memory
delete-excluded|also deletes what's left out
create-empty-src-dirs|also makes empty folders
no-traverse|doesn't list everything there first
config=|reads this config
log-file=|writes the log here
log-level=|how much is in the log
stats=|says how far it is every this often
retries=|tries again this many times
vfs-cache-mode=|what's kept here while it's mounted. full is everything
daemon|goes on in the background
allow-other|other users can see it too
R recursive|what's in the folders too
]], subs = true, shared = true },
  ['rclone copy'] = { 'copies files, and deletes nothing' },
  ['rclone sync'] = { 'makes the second place the same as the first. also deletes files there' },
  ['rclone bisync'] = { 'keeps both places the same' },
  ['rclone move'] = { 'copies files and deletes them here' },
  ['rclone mount'] = { 'a cloud shows up as a folder' },
  ['rclone ls'] = { 'lists files with their sizes' },
  ['rclone lsd'] = { 'lists folders' },
  ['rclone lsf'] = { 'lists names, for scripts' },
  ['rclone config'] = { 'which clouds it knows' },
  ['rclone delete'] = { 'deletes the files, but not the folders' },
  ['rclone purge'] = { 'deletes a folder and everything in it' },
  ['rclone check'] = { 'compares two places' },
  ['rclone size'] = { 'how large it is, and how many files' },
  ['rclone serve'] = { 'offers files over http, webdav, sftp and others' },
  aria2c = { 'downloads files over many connections, torrents too', [[
x= max-connection-per-server=|this many connections to one server
s= split=|in this many pieces
k= min-split-size=|no piece is smaller than this
j= max-concurrent-downloads=|this many files at the same time
o= out=|the name of the file
d= dir=|into this folder
c continue?|goes on where it stopped
i= input-file=|the addresses are in this file
D daemon?|goes on in the background
q quiet?|says nothing
t= timeout=|gives up after this many seconds
m= max-tries=|tries this many times
header=|sends this header
max-download-limit=|at most this fast for each file
max-overall-download-limit=|at most this fast
seed-time=|shares a torrent for this many minutes
enable-rpc?|other programs can control it
check-certificate=|false doesn't check the certificate
allow-overwrite=|true starts over if the file is there
auto-file-renaming=|false doesn't put a number after the name
file-allocation=|none doesn't fill the disk first
summary-interval=|says how far it is every this many seconds
console-log-level=|how much it says
]] },
  mail = { 'sends a mail', [[
s=|the subject
a=|with this file, or this header. it depends on the version
c=|a copy to this address
b=|a hidden copy to this address
r=|who it comes from
]] },
  sendmail = { 'sends a mail', [[
t|the addresses are in the mail itself
i|a line with only a dot isn't the end
-oi|a line with only a dot isn't the end
f=|who it comes from
F=|the name of who it comes from
v|says more
]] },
  curl = { 'gets or sends data by url', [[
s silent|no progress and no errors
S show-error|shows errors even with -s
f fail|an error page counts as a failure (exit code 22) and doesn't get printed
fail-with-body|an error page counts as a failure, but still gets printed
L location|follows redirects
o= output=|writes to this file
O remote-name|writes to a file with the name from the url
J remote-header-name|with -O: takes the name that the server says
remote-name-all|-O for every url
output-dir=|the folder for -o and -O
create-dirs|makes the folders for -o if they're missing
C= continue-at=|goes on at this byte. - finds out where it stopped
X= request=|the method, like POST or DELETE
H= header=|sends this header. @file reads them from a file
d= data=|sends this as the body of a POST. @file reads it from a file and drops line breaks
data-raw=|like -d, but @ means nothing special
data-binary=|like -d, but keeps line breaks
data-urlencode=|like -d, but url encoded
json=|sends json in a POST, with the right headers
F= form=|a field of a form, like file=@cat.jpg for an upload
form-string=|like -F, but @ and < mean nothing special
G get|puts what's in -d into the url and sends a GET
T= upload-file=|uploads this file with a PUT
I head|only the headers
i include show-headers|prints the headers too
D= dump-header=|writes the headers to this file. - is the output
v verbose|shows the whole conversation: tls, headers and more
trace=|writes everything that gets sent and received to this file
trace-ascii=|like --trace, without hex
w= write-out=|prints this at the end, like %{http_code}
k insecure|doesn't check the certificate, so anybody could answer
cacert=|trusts the certificates in this file
capath=|trusts the certificates in this folder
E= cert=|the client certificate
key=|the private key for --cert
u= user=|user:password
n netrc|the password is in ~/.netrc
oauth2-bearer=|sends this token
A= user-agent=|what it calls itself
e= referer=|the page it says it comes from
b= cookie=|sends these cookies, or reads them from a file
c= cookie-jar=|writes the cookies to this file at the end
x= proxy=|goes through this proxy
noproxy=|no proxy for these hosts
U= proxy-user=|user:password for the proxy
socks5=|goes through this socks proxy
socks5-hostname=|goes through this socks proxy, which also looks up the names
p proxytunnel|a tunnel through the proxy, also for http
m= max-time=|gives up after this many seconds
connect-timeout=|gives up if there's no connection after this many seconds
retry=|tries again this many times if it could help
retry-delay=|seconds between the tries
retry-max-time=|no more tries after this many seconds
retry-connrefused|tries again if nothing listens there yet
retry-all-errors|tries again after any error
max-redirs=|follows at most this many redirects
r= range=|only these bytes, like 0-499
z= time-cond=|only if it's newer than this date or file
R remote-time|the file gets the time from the server
compressed|asks for a packed answer and unpacks it
limit-rate=|at most this fast, like 1M
Y= speed-limit=|gives up if it's slower than this many bytes a second
y= speed-time=|for how long it may be that slow, in seconds
resolve=|uses this address for a host, like example.com:443:127.0.0.1
connect-to=|connects to another host than the url says
interface=|goes out through this network card or address
unix-socket=|talks to a socket like /var/run/docker.sock
4 ipv4|only ipv4
6 ipv6|only ipv6
0 http1.0|http/1.0
http1.1|http/1.1
http2|http/2
http2-prior-knowledge|http/2 right away, without asking
http3|http/3, or older if that doesn't work
tlsv1.2|tls 1.2 or newer
tlsv1.3|tls 1.3
1 tlsv1|tls 1.0 or newer
tls-max=|tls up to this version
ciphers=|only these ciphers for tls
pinnedpubkey=|only accepts this public key
proto=|only these protocols, like =https
proto-redir=|only redirects to these protocols
proto-default=|the protocol if the url has none
location-trusted|sends the password to other hosts after a redirect too
Z parallel|several at the same time
parallel-max=|at most this many at the same time
K= config=|reads flags from this file
q disable|doesn't read ~/.curlrc. has to come first
N no-buffer|prints everything right away
g globoff|{ } and [ ] in the url mean nothing special
path-as-is|keeps /../ in the url
a append|adds to the file on an ftp server
Q= quote=|sends this command to an ftp server first
l list-only|only names, for ftp
-# progress-bar|a bar instead of numbers
no-progress-meter|no progress, but still errors
stderr=|writes errors to this file
url=|the url
url-query=|adds this to the url after the ?
next|other flags for the next url
aws-sigv4=|signs the request for aws
V version|which version it is and what it can do
]] },
  wget = { 'downloads files', [[
q quiet|prints nothing
-nv no-verbose|prints one line per file
v verbose|says a lot, that's how it is anyway
O= output-document=|writes to this file. - is the output
P= directory-prefix=|into this folder
c continue|goes on where a download stopped
N timestamping|only if it's newer than the file that's there
-nc no-clobber|doesn't download what's there already
r recursive|follows links
l= level=|how many links deep
p page-requisites|with the pictures and styles a page needs
k convert-links|links in the pages point to the downloaded files
E adjust-extension|puts .html at the end of names where it fits
K backup-converted|keeps what -k changes as .orig
-np no-parent|doesn't go up to the folder above
-nd no-directories|everything into one folder
-nH no-host-directories|no folder with the name of the host
x force-directories|always makes folders like in the url
cut-dirs=|leaves out this many folders
m mirror|the whole site, for copies that get updated
A= accept=|only files with these endings
R= reject=|not files with these endings
D= domains=|only these hosts
H span-hosts|goes to other hosts too
i= input-file=|reads the urls from this file
b background|goes on in the background
S server-response|shows the headers
t= tries=|tries this many times, 0 is forever
T= timeout=|gives up after this many seconds
w= wait=|waits this many seconds between two files
waitretry=|waits up to this many seconds between tries
random-wait|waits a different time every time
retry-connrefused|tries again if nothing listens there yet
Q= quota=|stops after this much
limit-rate=|at most this fast, like 1m
spider|only looks if it's there
U= user-agent=|what it calls itself
header=|sends this header
referer=|the page it says it comes from
post-data=|sends this in a POST
post-file=|sends this file in a POST
method=|the method, like PUT
body-data=|sends this as the body, with --method
user=|the name to log in with
password=|the password to log in with
load-cookies=|reads cookies from this file
save-cookies=|writes cookies to this file
no-check-certificate|doesn't check the certificate, so anybody could answer
ca-certificate=|trusts the certificates in this file
https-only|only follows https links
show-progress|a progress bar even with -q
progress=|how progress looks, like dot:giga
content-disposition|takes the name that the server says
trust-server-names|after a redirect: takes the name from the last url
e= execute=|a line like in .wgetrc, like robots=off
o= output-file=|writes what it says to this file
4 inet4-only|only ipv4
6 inet6-only|only ipv6
no-proxy|no proxy
no-cache|asks for a fresh copy
]] },
  ssh = { 'logs in on another computer', [[
p=|the port
i=|the private key
l=|the user
o=|a setting like in ssh_config, like StrictHostKeyChecking=no
F=|reads this instead of ~/.ssh/config
J=|goes through this computer first
L=|a port here leads to one over there, like 8080:localhost:80
R=|a port over there leads to one here
D=|a socks proxy on this port here
W=|connects its input and output to this host and port
N|runs nothing over there, only for ports
f|goes to the background after logging in
T|no terminal
t|a terminal, even when it runs only one command. -tt forces it
n|reads nothing from the input, for the background
q|says nothing
v|says what it's doing. more v say more
A|others there can log in with your keys while you're connected
a|nobody there can use your keys
X|windows from there show up here
Y|windows from there show up here, and they may do everything
C|packs what it sends
c=|which cipher
m=|which checksum
4|only ipv4
6|only ipv6
g|others can use the ports of -L too
K|passes kerberos on
S=|the socket for sharing one connection
M|shares this connection with later ones
O=|tells a shared connection what to do, like exit
E=|writes what it says to this file
b=|goes out from this address
B=|goes out through this network card
Q=|lists what it can do, like cipher
G|prints the settings for this host and quits
s|asks for a subsystem like sftp
e=|the key that starts commands to ssh itself, usually ~
V|which version it is
]], wrap = 1, late = true },
  ['ssh-keygen'] = { 'makes and changes ssh keys', [[
t=|what sort, like ed25519 or rsa
b=|how many bits
C=|the comment at the end of the public key
f=|the file
N=|the new password, '' for none
P=|the old password
q|says nothing
y|prints the public key for a private one
l|shows the fingerprint
v|with -l: also a little picture of it
E=|which hash for the fingerprint, like md5
p|changes the password
c|changes the comment
R=|removes a host from known_hosts
F=|looks for a host in known_hosts
H|hashes the names in known_hosts
e|prints the key in another format
i|reads a key in another format
m=|which format, like PEM or PKCS8
o|the newer format for private keys, that's how it is anyway
a=|how hard the password is to guess, in rounds
A|makes all keys that a server needs, if they're missing
s=|signs with this key
I=|the name in the certificate
n=|who the certificate is for
V=|how long the certificate is good for, like +52w
h|a certificate for a host, not for a user
O=|an option of the certificate, or of a key on a security key, like resident
Y=|signs or checks a file, like -Y sign
]] },
  ['ssh-keyscan'] = { 'gets the public keys of hosts', [[
t=|which sorts, like ed25519,rsa
p=|the port
H|hashes the names
T=|gives up after this many seconds
f=|reads the hosts from this file
4|only ipv4
6|only ipv6
]] },
  ['ssh-add'] = { 'gives keys to the ssh agent', [[
l|lists the fingerprints of the keys it has
L|lists the public keys it has
D|removes all keys
d|removes one key
t=|forgets the key after this many seconds
K|on macs before 12: puts the password into the keychain
apple-use-keychain|puts the password into the keychain
apple-load-keychain|gets the passwords from the keychain
c|asks every time the key gets used
x|locks the agent with a password
X|unlocks it
q|says nothing
]] },
  ['ssh-copy-id'] = { 'puts your public key on another computer, so you need no password', [[
i=|this key
p=|the port
o=|a setting like in ssh_config
f|doesn't check if the key is there already
n|only says what it would do
s|uses sftp
]] },
  sftp = { 'copies files over ssh', [[
P=|the port
i=|the private key
o=|a setting like in ssh_config
b=|reads the commands from this file
r|folders too
]] },
  nc = { 'sends and receives over tcp or udp', [[
l|waits for a connection
p=|the port on this side
z|only looks if something listens there
v|says what it's doing
w=|gives up after this many seconds
u|udp instead of tcp
k|waits for the next connection after one ends
n|doesn't look up names
U|a unix socket
e=|runs this program for the connection
N|closes the connection when the input ends
q=|waits this many seconds after the input ends
4|only ipv4
6|only ipv6
x=|goes through this proxy
X=|which sort of proxy, 5 is socks 5
]] },
  ping = { 'looks if a computer answers', [[
c=|only this many times
i=|seconds between two of them
W=|how long it waits for each answer. seconds on linux, milliseconds on macs
w=|stops after this many seconds
s=|how many bytes to send
t=|on linux: how many hops it may take. on macs: stops after this many seconds
I=|from this address or network card
q|only prints the end result
n|doesn't look up names
f|as fast as it can
4|only ipv4
6|only ipv6
]] },
  dig = { 'asks dns', [[
+short|only the answer
+noall|prints nothing, for picking what to print after it
+answer|prints the answer
+trace|goes from the root servers down
+tcp|tcp instead of udp
+dnssec|with the signatures
+norecurse|only what this server knows itself
+nocomments|without comments
+time=|waits this many seconds
+tries=|tries this many times
x=|which name an address has
t=|which sort, like MX
p=|the port
4|only ipv4
6|only ipv6
f=|reads the names from this file
]] },
  nslookup = { 'asks dns' },
  host = { 'asks dns', [[
t=|which sort, like MX
a|everything
v|says a lot
4|only ipv4
6|only ipv6
]] },
  ip = { 'shows and changes the network', [[
4|only ipv4
6|only ipv6
br brief|one line for each
j json|as json
p pretty|json that's easier to read
c color|in color
o oneline|one line for each
s stats|with numbers about traffic
n= netns=|in this network namespace
a all|in all network namespaces
]], stop = true, one = true },
  ss = { 'lists connections', [[
t tcp|tcp
u udp|udp
l listening|only what waits for connections
n numeric|numbers instead of names for ports
p processes|which program it is
a all|connections and what waits for them
x unix|unix sockets
4 ipv4|only ipv4
6 ipv6|only ipv6
s summary|only how many there are
e extended|more about each
m memory|how much memory they take
i info|what tcp knows about them
o options|with timers
H no-header|without the first line
K kill|closes them
r resolve|looks up the names
]] },
  netstat = { 'lists connections and routes', [[
t|tcp, on linux
u|udp, on linux
l|only what waits for connections, on linux
n|numbers instead of names
p|with the program it belongs to, on linux. on macs only the protocol after it
a|connections and what waits for them
r|the routes
i|the network cards
s|numbers for each protocol
e|more about each, on linux
v|says more
W|doesn't cut long addresses
]] },
  lsof = { 'lists open files and who has them open', [[
i?|network connections, like -i :8080
P|numbers instead of names for ports
n|doesn't look up names of computers
t|only the process ids
p=|only this process
u=|only this user
c=|only commands that start like this
s?|with sizes, or only connections in this state, like -sTCP:LISTEN
a|all the conditions have to fit, not only one
d=|only these file descriptors
U|unix sockets
F?|for programs to read
r?|again and again
+D=|everything open below this folder
+L1|files that got deleted but are still open
w|no warnings
]] },
  nmap = { 'finds computers and open ports', [[
-sS|only starts connections, needs root
-sT|makes full connections
-sU|udp
-sV|finds out which program and version it is
-sC|runs the usual scripts
-sn|only looks which computers are there
-sL|only lists the targets
-Pn|doesn't check first if a computer is there
p=|these ports, like 80,443 or 1-1000
-p-|all 65,535 ports
F|fewer ports, only the usual ones
O|guesses the system
A|system, versions, scripts and the way there
-T0 -T1 -T2 -T3 -T4 -T5|how fast, from 0 to 5
-oN=|writes normal text to this file
-oX=|writes xml to this file
-oG=|writes lines for grep to this file
-oA=|writes all three formats
v|says more
n|doesn't look up names
R|always looks up names
-iL=|reads the targets from this file
script=|runs these scripts
open|only open ports
top-ports=|this many of the usual ports
min-rate=|at least this many packets a second
max-retries=|tries again at most this often
6|ipv6
D=|hides between these other addresses
]] },
  tcpdump = { 'shows what goes over the network', [[
i=|on this network card, any is all of them
n|doesn't look up names. -nn also keeps port numbers
v|says more
A|shows the content as text
X|shows the content in hex and as text
x|shows the content in hex
w=|writes the packets to this file
r=|reads the packets from this file
c=|stops after this many
s=|only this many bytes of each, 0 is all
e|with mac addresses
t|without times. -tttt is with the date
l|prints each line right away
q|says less
D|lists the network cards
C=|a new file after this many million bytes
W=|at most this many files
G=|a new file after this many seconds
S|full sequence numbers
U|writes each packet right away
Z=|goes on as this user
]] },
  iptables = { 'rules for which packets get through', [[
A= append=|adds a rule at the end of this chain
I= insert=|adds a rule at the start of this chain
D= delete=|removes a rule
C= check=|looks if a rule is there
R= replace=|replaces a rule
L list|lists the rules
S list-rules|lists the rules as commands
F flush|removes all rules
N= new-chain=|makes a chain
X delete-chain|removes a chain
P= policy=|what happens when no rule fits
Z zero|sets the counters to 0
t= table=|which table, like nat
p= protocol=|tcp, udp or icmp
s= source=|from this address
d= destination=|to this address
i= in-interface=|comes in through this network card
o= out-interface=|goes out through this network card
j= jump=|what happens: ACCEPT, DROP, REJECT or another chain
g= goto=|goes on in another chain and doesn't come back
m= match=|loads more conditions, like conntrack
dport= destination-port=|to this port
sport= source-port=|from this port
dports=|to these ports
ctstate=|the state of the connection, like ESTABLISHED
state=|the state of the connection, like ESTABLISHED
comment=|a comment
to-destination=|sends it to this address instead
to-source=|makes it come from this address
to-ports=|sends it to this port here
reject-with=|how it says no
limit=|only this often, like 5/min
icmp-type=|which sort of icmp
syn|only the start of connections
n numeric|numbers instead of names
v verbose|with counters
line-numbers|with a number for each rule
w wait?|waits if someone else is changing the rules
mark=|marked with this number
set-mark=|marks it with this number
queue-num=|into this queue, for a program
queue-bypass|goes on if no program looks at the queue
]] },
  openssl = { 'keys, certificates and encryption', [[
in=|reads this file
out=|writes to this file
inform=|the format of the input, PEM or DER
outform=|the format of the output, PEM or DER
noout|doesn't print the thing itself
text|prints what's in it, for people
nodes noenc|the private key doesn't get a password
days=|good for this many days
newkey=|makes a new key too, like rsa:2048
new|a new request
x509|a certificate instead of a request, signed by itself
key=|the private key
keyout=|writes the private key to this file
subj=|who it's for, like /CN=localhost
addext=|adds an extension, like subjectAltName=DNS:localhost
req|the input is a request
CA=|the certificate that signs
CAkey=|the key that signs
CAcreateserial|makes the file with the serial number if it's missing
CAserial=|the file with the serial number
CAfile=|trusts the certificates in this file
CApath=|trusts the certificates in this folder
set_serial=|the serial number
extfile=|reads extensions from this file
extensions=|which part of the config has the extensions
reqexts=|which part of the config has the extensions for a request
config=|reads this config
batch|asks nothing
sha256|with sha-256
sha1|with sha-1
sha512|with sha-512
md5|with md5
pubout|prints the public key
pubin|the input is a public key
pubkey|prints the public key
modulus|prints the modulus of an rsa key
fingerprint|prints the fingerprint
subject|who it's for
issuer|who signed it
dates|from when to when it's good
enddate|until when it's good
startdate|from when it's good
checkend=|fails if it runs out within this many seconds
serial|the serial number
purpose|what it can be used for
hash|the name that trusted certificates get in a folder
connect=|connects to this host and port
servername=|the name of the host for sni
showcerts|prints all certificates that the server sends
starttls=|starts tls in another protocol, like smtp
quiet|says less
verify_return_error|stops when a certificate is bad
tls1_2|only tls 1.2
tls1_3|only tls 1.3
alpn=|asks for these protocols, like h2
cipher=|only these ciphers
export|makes a .p12 file
inkey=|the private key that goes with it
certfile=|more certificates that go with it
name=|a name for it
legacy|old algorithms too
clcerts|only the client's certificate
cacerts|only the certificates of authorities
nocerts|no certificates
nokeys|no private keys
passin=|the password of the input, like pass:secret or env:NAME
passout=|the password of the output, like pass:secret or env:NAME
pass=|the password, like pass:secret or file:name
k=|the password
K=|the key in hex
iv=|the iv in hex
e|encrypts
d|decrypts
a base64|in base64
A|base64 in one line
hex|in hex
binary|as raw bytes
r|like sha256sum prints it
salt|with a salt, that's how it is anyway
nosalt|without a salt
pbkdf2|turns the password into a key the better way
iter=|rounds of pbkdf2
md=|the hash that turns the password into a key
p|prints the key and the iv
hmac=|a hash with this key
sign=|signs with this private key
verify|checks a signature
signature=|the file with the signature
aes256 aes-256-cbc|with aes and a 256-bit key
aes-128-cbc|with aes and a 128-bit key
algorithm=|which sort of key, like ed25519
pkeyopt=|a setting for the key, like rsa_keygen_bits:2048
topk8|as pkcs #8
nocrypt|without a password
genkey|makes a key
param_enc=|how the curve is written, named_curve or explicit
check|checks if it's right
crl|a list of certificates that were taken back
status|asks if it was taken back
]], subs = true, shared = true, one = true },
  ['openssl req'] = { 'asks for a certificate or signs one itself', one = true },
  ['openssl x509'] = { 'shows and signs certificates', one = true },
  ['openssl genrsa'] = { 'makes an rsa key', one = true },
  ['openssl genpkey'] = { 'makes a private key', one = true },
  ['openssl rsa'] = { 'shows and changes rsa keys', one = true },
  ['openssl pkey'] = { 'shows and changes keys', one = true },
  ['openssl ec'] = { 'shows and changes elliptic curve keys', one = true },
  ['openssl ecparam'] = { 'makes elliptic curve keys', [[
name=|which curve, like prime256v1
genkey|makes a key
list_curves|lists all curves
]], one = true },
  ['openssl pkcs12'] = { 'makes and opens .p12 and .pfx files', one = true },
  ['openssl pkcs8'] = { 'changes private keys to pkcs #8 and back', one = true },
  ['openssl s_client'] = { 'connects with tls and shows what happens', [[
verify=|checks the certificates up to this deep
msg|shows every tls message
debug|shows every byte
crlf|sends enter as two characters, like windows
status|asks for an ocsp answer too
key=|the client's private key
cert=|the client's certificate
]], one = true },
  ['openssl s_server'] = { 'a small server for tests with tls', one = true },
  ['openssl enc'] = { 'encrypts and decrypts files', one = true },
  ['openssl dgst'] = { 'hashes, signs and checks files', [[
verify=|checks a signature with this public key
prverify=|checks a signature with this private key
]], one = true },
  ['openssl rand'] = { 'random bytes', one = true },
  ['openssl passwd'] = { 'hashes a password', [[
1|with md5, the old way of linux
5|with sha-256
6|with sha-512, like in /etc/shadow
apr1|with md5, for .htpasswd
salt=|this salt
stdin|reads the password from the input
]], one = true },
  ['openssl verify'] = { 'checks a certificate', [[
untrusted=|more certificates in between
partial_chain|a certificate in between is enough
]], one = true },
  ['openssl ca'] = { 'a small certificate authority', one = true },
  ['openssl crl'] = { 'shows lists of certificates that were taken back', one = true },
  ['openssl version'] = { 'which version it is', [[
a|everything about it
d|where its settings are
]], one = true },

  -- git
  git = { 'keeps every version of your files', [[
C=|runs in this folder
c=|a setting for this one time, like user.name=ada
p paginate|shows the output in less
P no-pager|doesn't stop after each page
git-dir=|where the .git folder is
work-tree=|where the files are
bare|there are no files, only the history
no-replace-objects|ignores replaced commits
no-optional-locks|doesn't lock anything it doesn't have to
literal-pathspecs|* in names means nothing special
version|which version it is
exec-path?|where git's programs are
namespace=|which namespace
]], subs = true },
  ['git add'] = { 'picks what goes into the next commit', [[
A all|everything: new, changed and deleted files
u update|only files that git knows already
p patch|asks for each change
i interactive|with a menu
f force|also files that .gitignore leaves out
n dry-run|only says what it would do
v verbose|says what it does
N intent-to-add|only says that the file will come later
e edit|opens the changes in the editor
chmod=|changes the mode, +x or -x
renormalize|fixes the line ends
pathspec-from-file=|reads the names from this file
]] },
  ['git am'] = { 'makes commits out of mails', [[
3 3way|merges if it doesn't fit
s signoff|adds a signed-off-by line
abort|stops and goes back
continue r resolved|goes on after a conflict
skip|leaves this one out
k keep|keeps the [ ] in front of the subject
]] },
  ['git apply'] = { 'changes files the way a patch says', [[
check|only looks if it fits
index|also picks it for the next commit
cached|only picks it for the next commit, the files stay
R reverse|undoes it
3 3way|merges if it doesn't fit
p=|leaves out this many folders at the start of names
stat|only says what would change
reject|does what fits and writes the rest to .rej files
whitespace=|what happens with spaces at the end of lines
v verbose|says what it does
unidiff-zero|for patches without lines around the changes
directory=|into this folder
exclude=|not these files
include=|only these files
]] },
  ['git archive'] = { 'packs the files of a commit', [[
format=|tar, tar.gz or zip
o= output=|writes to this file
prefix=|puts this in front of every name
remote=|from another repository
worktree-attributes|reads .gitattributes from the folder
]] },
  ['git bisect'] = { 'finds the commit that broke something' },
  ['git blame'] = { 'who changed each line last', [[
L=|only these lines, like 10,20
w|ignores spaces
M?|follows lines that moved inside of the file
C?|follows lines that came from other files
e show-email|with mail addresses
s|without names and dates
porcelain p|for programs
line-porcelain|for programs, everything for every line
ignore-rev=|not this commit
ignore-revs-file=|not the commits in this file
since=|only as far back as this
reverse|when each line was there last
]] },
  ['git branch'] = { 'lists, makes and deletes branches', [[
a all|local ones and those of the server
r remotes|only those of the server
d delete|deletes a branch if everything in it is merged
D|deletes a branch, merged or not
m move|gives a branch another name
M|gives a branch another name, even if there's one with it
c copy|copies a branch
C|copies a branch, even over another one
f force|does it even if it moves a branch
v verbose|with the last commit. -vv also says which branch of the server it follows
u= set-upstream-to=|follows this branch
unset-upstream|doesn't follow a branch anymore
t track?|follows the branch it starts from
no-track|doesn't follow a branch
show-current|only the name of this branch
list l|lists branches
merged?|only branches that are in here already
no-merged?|only branches that aren't in here yet
contains=|only branches with this commit
no-contains=|only branches without this commit
points-at=|only branches at this commit
sort=|in this order, like -committerdate
format=|how each line looks
edit-description|opens the editor for a description
create-reflog|remembers where the branch was
column?|in columns
q quiet|says less
]] },
  ['git bundle'] = { 'a repository in one file' },
  ['git cat-file'] = { 'shows what git keeps', [[
p|the content, for people
t|which sort it is
s|how large it is
e|only looks if it's there
batch?|for many, read from the input
batch-check?|sort and size of many, read from the input
batch-all-objects|for everything there is
textconv|the way git diff would show it
]] },
  ['git check-ignore'] = { 'why a file is ignored', [[
v verbose|which line in which .gitignore
q quiet|only the exit code
n non-matching|also files that aren't ignored
no-index|also files that git knows already
stdin|reads the names from the input
]] },
  ['git checkout'] = { 'changes to another branch, or gets files back', [[
b=|makes this branch and changes to it
B=|makes this branch or moves it here, and changes to it
t track?|follows the branch of the server
no-track|doesn't follow a branch
f force|throws away your changes
orphan=|a branch without any history
detach d|the commit itself, without a branch
p patch|asks for each change
m merge|takes your changes along
ours|in a conflict: your side (in a rebase, the other one)
theirs|in a conflict: the other side (in a rebase, yours)
q quiet|says less
no-overlay|also deletes files that aren't there
overlay|doesn't delete files
ignore-other-worktrees|even if another folder is on that branch
recurse-submodules|in submodules too
guess|follows a branch of the server with this name
]] },
  ['git cherry-pick'] = { 'does a commit again on this branch', [[
n no-commit|changes the files without a commit
e edit|opens the editor for the message
x|writes down where it came from
m= mainline=|which parent of a merge counts
s signoff|adds a signed-off-by line
S? gpg-sign?|signs the commit
abort|stops and goes back
continue|goes on after a conflict
skip|leaves this one out
quit|stops and leaves everything as it is
allow-empty|also commits without changes
keep-redundant-commits|also commits that change nothing anymore
X= strategy-option=|how to merge, like theirs
]] },
  ['git clean'] = { "deletes files that git doesn't know", [[
f force|really does it. git wants this
d|folders too
x|also files that .gitignore leaves out
X|only files that .gitignore leaves out
n dry-run|only says what it would delete
i interactive|asks
e= exclude=|not these
q quiet|says less
]] },
  ['git clone'] = { 'copies a repository', [[
depth=|only this many commits
b= branch=|this branch or tag
single-branch|only one branch
no-single-branch|all branches, even with --depth
recursive recurse-submodules?|with submodules
shallow-submodules|only one commit of each submodule
remote-submodules|submodules at the newest commit of their branch
j= jobs=|this many submodules at the same time
bare|only the history, without files
mirror|only the history, with everything the server has
n no-checkout|without the files
filter=|leaves things out until they're needed, like blob:none
sparse|only the files at the top
o= origin=|another name than origin
q quiet|says less
v verbose|says more
progress|shows progress in any case
no-tags|without tags
shallow-since=|only commits after this date
reference=|takes what it can from this copy
dissociate|doesn't need that copy later
l local|copies files right away
s shared|shares files with the other copy
no-hardlinks|real copies
c= config=|a setting for the new repository
template=|the folder with the templates
u= upload-pack=|the program on the other side
separate-git-dir=|the history goes here
]] },
  ['git commit'] = { 'saves the picked changes', [[
m= message=|the message
a all|everything that changed, but no new files
p patch|asks for each change
amend|changes the last commit
no-edit|keeps the message
allow-empty|even if nothing changed
allow-empty-message|without a message
F= file=|reads the message from this file
C= reuse-message=|the message, name and date of another commit
c= reedit-message=|the message of another commit, opened in the editor
fixup=|belongs to this commit, git rebase --autosquash puts them together
squash=|belongs to this commit, with a message of its own
s signoff|adds a signed-off-by line
S? gpg-sign?|signs the commit
no-gpg-sign|doesn't sign the commit
n no-verify|without the hooks
author=|who wrote it
date=|when it was written
reset-author|makes you the author
trailer=|adds a line like co-authored-by at the end
q quiet|says nothing
v verbose|shows the changes in the editor
dry-run|only says what it would do
o only|only the files named here
i include|the files named here too
t= template=|a template for the message
cleanup=|how the message gets cleaned up
e edit|opens the editor
u? untracked-files?|which new files to show
]] },
  ['git config'] = { 'reads and changes settings', [[
global|for all your repositories, in ~/.gitconfig
system|for everybody on this computer
local|only for this repository
worktree|only for this folder
f= file=|in this file
l list|lists everything
get|prints a setting
get-all|prints all values of a setting
get-regexp|prints settings whose names fit
unset|removes a setting
unset-all|removes all values of a setting
add|adds a value and keeps the old ones
replace-all|replaces all values
e edit|opens the file in the editor
show-origin|with the file it comes from
show-scope|with global, local and so on
bool|as true or false
int|as a number
type=|as this type, like bool or path
z null|a zero byte after each one
name-only|only the names
default=|what it says if there's nothing
remove-section|removes a whole section
rename-section|gives a section another name
includes|follows includes
]] },
  ['git describe'] = { 'names a commit after the last tag', [[
tags|any tag, not only ones with a message
all|branches too
abbrev=|this many digits of the hash. 0 is only the tag
always|the hash if there's no tag
dirty?|-dirty at the end if something changed
long|always with the number of commits and the hash
exact-match|fails if there's no tag right here
match=|only tags like this, like 'v*'
exclude=|no tags like this
first-parent|follows only the first parent of merges
candidates=|looks at this many tags
contains|the tag after it
]] },
  ['git diff'] = { 'what changed', [[
cached staged|what's picked for the next commit
stat?|how much changed in each file
numstat|how much changed, for programs
shortstat|only how much changed in all
name-only|only the names of the files
name-status|the names, with M for changed, A for added, D for deleted
summary|new, deleted and renamed files
w ignore-all-space|ignores spaces
b ignore-space-change|ignores how many spaces there are
ignore-space-at-eol|ignores spaces at the end of lines
ignore-blank-lines|ignores empty lines
word-diff?|words instead of lines
color-words?|words instead of lines, only in color
color?|in color
no-color|not in color
exit-code|exit code 1 if something changed
quiet|only the exit code
check|looks for spaces at the end of lines and leftover conflict marks
U= unified=|this many lines around each change
M? find-renames?|finds files with a new name
C? find-copies?|finds copies
no-renames|a new name is a deleted and a new file
R|the other way around
diff-filter=|only these, like A for added and D for deleted
z|a zero byte after each name
p patch u|the changes themselves
raw|modes and hashes, the way git keeps it
binary|with the content of binary files
text a|binary files too, as text
no-index|for files outside of git
relative?|names from this folder on
merge-base|since the branches went apart
G=|only files with changed lines that fit this regex
S=|only files where this text got added or removed
no-ext-diff|without other programs
no-prefix|without a/ and b/
src-prefix=|instead of a/
dst-prefix=|instead of b/
submodule?|how submodules look
ignore-submodules?|without submodules
diff-algorithm=|another way to compare, like histogram
patience|another way to compare
histogram|another way to compare
minimal|the smallest result, slower
function-context W|with the whole function
abbrev=|this many digits of the hash
full-index|whole hashes
output=|writes to this file
I= ignore-matching-lines=|ignores lines that fit this regex
cc|for merges: only what's in none of the parents
c|for merges: all parents at once
]] },
  ['git fetch'] = { 'gets what is new on the server', [[
all|from all servers
p prune|forgets branches that are gone there
P prune-tags|deletes tags that are gone there
t tags|all tags
n no-tags|no tags
depth=|only this many commits
deepen=|this many more commits
unshallow|the whole history, after --depth
shallow-since=|only commits after this date
f force|also if a branch over there was rewritten
q quiet|says nothing
v verbose|says more
a append|adds to FETCH_HEAD
j= jobs=|this many at the same time
recurse-submodules?|submodules too
no-recurse-submodules|no submodules
filter=|leaves things out until they're needed
dry-run|only says what it would do
multiple|from several servers
progress|shows progress in any case
atomic|all or nothing
u update-head-ok|even the branch you're on
no-write-fetch-head|doesn't write FETCH_HEAD
]] },
  ['git filter-branch'] = { 'rewrites the whole history' },
  ['git for-each-ref'] = { 'lists branches and tags, for programs', [[
format=|how each line looks
sort=|in this order
count=|at most this many
merged?|only what's in here already
no-merged?|only what isn't in here yet
contains?|only what has this commit
points-at=|only what's at this commit
shell|quoted for a shell
]] },
  ['git format-patch'] = { 'makes mails out of commits', [[
o= output-directory=|into this folder
stdout|everything to the output
cover-letter|with an empty mail to start
v= reroll-count=|version 2, 3 and so on
s signoff|adds a signed-off-by line
n numbered|with [1/3] and so on
N no-numbered|without [1/3]
subject-prefix=|instead of PATCH
root|everything from the start on
in-reply-to=|answers this mail
thread?|the mails answer each other
base?|says which commit it starts from
#|only this many commits
]] },
  ['git fsck'] = { 'looks for broken things', [[
full|everything
lost-found|puts what nobody needs into .git/lost-found
unreachable|lists what nobody needs
no-reflogs|what only the reflog knows counts as unneeded
strict|stricter
]] },
  ['git gc'] = { 'cleans up and packs', [[
aggressive|packs better and takes much longer
auto|only if there's enough to do
prune=|deletes unneeded things older than this, like now
quiet q|says nothing
force|even if another one is running
no-prune|deletes nothing
]] },
  ['git grep'] = { 'searches in the files git knows', [[
n line-number|with line numbers
i ignore-case|upper or lower case doesn't matter
l files-with-matches name-only|only the names of the files
L files-without-match|only files without it
c count|how many lines in each file
w word-regexp|only whole words
E extended-regexp|with + ? | and ( )
F fixed-strings|plain text, no regex
P perl-regexp|a regex like in perl
e=|the text to look for
h|without the names of the files
q quiet|only the exit code
A= after-context=|this many lines after it
B= before-context=|this many lines before it
C= context=|this many lines around it
v invert-match|lines without it
o only-matching|only what fits
cached|in what's picked for the next commit
untracked|new files too
no-index|also outside of git
I|no binary files
a text|binary files too
p show-function|with the function it's in
W function-context|the whole function
z null|a zero byte after each name
]] },
  ['git hash-object'] = { 'the hash git gives to a file', [[
w|also keeps it
stdin|reads from the input
t=|which sort, usually blob
]] },
  ['git init'] = { 'starts a repository', [[
b= initial-branch=|the name of the first branch
bare|only the history, without files. for servers
q quiet|says nothing
template=|the folder with the templates
shared?|for several users
object-format=|sha1 or sha256
separate-git-dir=|the history goes here
]] },
  ['git log'] = { 'lists commits', [[
oneline|one line for each
graph|draws the branches
all|all branches and tags
decorate?|with the names of branches and tags
n= max-count=|at most this many
skip=|leaves out the first ones
p patch u|with the changes
stat?|how much changed in each file
shortstat|how much changed in all
name-only|the names of the changed files
name-status|the changed files, with M for changed, A for added, D for deleted
numstat|how much changed, for programs
since= after=|after this date
until= before=|before this date
author=|only by this person
committer=|only committed by this person
grep=|only if this is in the message
i regexp-ignore-case|upper or lower case doesn't matter
E extended-regexp|with + ? | and ( )
F fixed-strings|plain text, no regex
S=|only commits that added or removed this text
G=|only commits with changed lines that fit this regex
L=|only these lines of a file, like 10,20:main.c
follow|goes on when the file had another name
format= pretty?|how each one looks
date=|how dates look, like short or iso
merges|only merges
no-merges|no merges
first-parent|follows only the first parent of merges
reverse|the oldest first
abbrev-commit|short hashes
abbrev=|this many digits of the hash
no-abbrev-commit|whole hashes
topo-order|parents always after their children
date-order|by date, but parents after their children
author-date-order|by the date they were written
simplify-by-decoration|only commits with a name
left-right|< or > for the side it's on
cherry-pick|leaves out commits that are on both sides
cherry-mark|= for commits that are on both sides
branches?|all branches
tags?|all tags
remotes?|all branches of the server
source|which branch it was found from
show-signature|checks signatures
z|a zero byte after each one
no-decorate|without names of branches and tags
diff-filter=|only with these, like A for added and D for deleted
m|merges compared with each parent
c|merges compared with all parents
cc|merges, only what's in none of the parents
no-walk?|only the ones named here
notes?|with notes
no-notes|without notes
color?|in color
no-color|not in color
M? find-renames?|finds files with a new name
w|ignores spaces
invert-grep|only if --grep doesn't fit
full-history|doesn't leave anything out
ancestry-path?|only commits between the two
#|only this many
]] },
  ['git ls-files'] = { 'lists the files git knows', [[
o others|files that git doesn't know
m modified|changed files
d deleted|deleted files
c cached|known files, that's how it is anyway
i ignored|ignored files
s stage|with mode and hash
u unmerged|files with conflicts
z|a zero byte after each name
exclude-standard|without what .gitignore leaves out
error-unmatch|fails if git doesn't know the file
full-name|names from the top
x= exclude=|not these
t|a letter in front that says what's up with it
v|like -t, lower case for files it doesn't check
eol|with their line ends
recurse-submodules|submodules too
deduplicate|every name only once
format=|how each line looks
]] },
  ['git ls-remote'] = { 'lists the branches and tags of a server', [[
heads h branches b|only branches
t tags|only tags
refs|without what tags point to
exit-code|fails if nothing fits
q quiet|doesn't say which server
symref|also where HEAD points to
sort=|in this order
get-url|only the url
]] },
  ['git ls-tree'] = { 'lists the files in a commit', [[
r|with what's in the folders
d|only folders
t|with the folders themselves
l long|with sizes
name-only name-status|only names
object-only|only hashes
full-tree|from the top
full-name|names from the top
z|a zero byte after each name
format=|how each line looks
]] },
  ['git merge'] = { 'brings another branch into this one', [[
no-ff|always makes a commit
ff-only|only if nothing else happened here
ff|no commit if nothing else happened here
squash|everything as one change, without a commit
no-commit|stops before the commit
commit|with a commit, that's how it is anyway
m= message=|the message
F= file=|reads the message from this file
e edit|opens the editor
no-edit|takes the message as it is
abort|stops and goes back
continue|goes on after a conflict
quit|stops and leaves everything as it is
s= strategy=|which way to merge, like ours
X= strategy-option=|how to handle conflicts, like theirs
allow-unrelated-histories|even if they never had anything in common
signoff|adds a signed-off-by line
S? gpg-sign?|signs the commit
no-verify|without the hooks
q quiet|says less
stat|shows how much changed
n no-stat|doesn't show how much changed
autostash|puts your changes away and gets them back
log?|the messages of the commits, in the merge
]] },
  ['git merge-base'] = { 'where two branches went apart', [[
is-ancestor|only the exit code: whether the first is in the second
a all|all of them, not only one
fork-point|looks at the reflog too
octopus|for more than two
]] },
  ['git mv'] = { 'moves a file', [[
f force|even over another file
n dry-run|only says what it would do
k|leaves out what doesn't work
v verbose|says what it does
]] },
  ['git notes'] = { 'puts notes on commits without changing them' },
  ['git pull'] = { 'gets what is new and brings it in', [[
r rebase?|puts your commits on top of the new ones
no-rebase|merges
ff-only|only if you have nothing new
no-ff|always makes a commit
autostash|puts your changes away and gets them back
no-edit|takes the message as it is
all|from all servers
p prune|forgets branches that are gone there
t tags|all tags
no-tags|no tags
depth=|only this many commits
q quiet|says less
v verbose|says more
recurse-submodules?|submodules too
X= strategy-option=|how to handle conflicts, like theirs
allow-unrelated-histories|even if they never had anything in common
squash|everything as one change, without a commit
unshallow|the whole history, after --depth
f force|also if a branch over there was rewritten
]] },
  ['git push'] = { 'sends commits to the server', [[
u set-upstream|remembers where to, so git push is enough next time
f force|overwrites what's there, also commits of others
force-with-lease?|overwrites what's there, but only if nobody else pushed
force-if-includes|with --force-with-lease: only if you had their commits here
d delete|deletes a branch or tag there
tags|all tags
follow-tags|also tags with a message that belong to the commits
all branches|all branches
mirror|makes the server the same as here
n dry-run|only says what it would do
no-verify|without the hooks
q quiet|says nothing
v verbose|says more
o= push-option=|a word for the server, like ci.skip
prune|deletes branches there that are gone here
atomic|all or nothing
porcelain|for programs
recurse-submodules=|what happens with submodules
progress|shows progress in any case
no-thin|sends more, to save the server work
signed?|signs the push
4 ipv4|only ipv4
6 ipv6|only ipv6
]] },
  ['git range-diff'] = { 'compares two versions of the same commits' },
  ['git rebase'] = { 'puts your commits on top of others', [[
i interactive|opens a list where you can change, move and drop commits
onto=|puts them on top of this one
continue|goes on after a conflict
abort|stops and goes back
skip|leaves this one out
quit|stops and leaves everything as it is
edit-todo|opens the list again
autosquash|puts fixup! commits where they belong
no-autosquash|leaves fixup! commits where they are
autostash|puts your changes away and gets them back
r rebase-merges?|keeps merges
x= exec=|runs this command after each one
root|all commits from the start on
f force-rebase no-ff|even if nothing would change
update-refs|moves other branches along
keep-base|only changes them, but starts at the same place
S? gpg-sign?|signs them
signoff|adds signed-off-by lines
X= strategy-option=|how to handle conflicts, like theirs
s= strategy=|which way to merge
empty=|what happens with commits that change nothing anymore
no-verify|without the hooks
q quiet|says less
v verbose|says more
stat|shows how much changed
committer-date-is-author-date|both dates the same
reset-author-date|the date is now
show-current-patch|the change where it stopped
merge|the way git merge does it
apply|the way git am does it
]] },
  ['git reflog'] = { 'where branches and HEAD were before', [[
expire=|with git reflog expire: forgets what's older than this
expire-unreachable=|the same for commits that aren't in a branch anymore
updateref|with git reflog delete: moves the branch back too
rewrite|with git reflog delete: repairs what's around it
]], also = 'git log' },
  ['git remote'] = { 'lists and changes servers', [[
v verbose|with their urls
]], subs = true },
  ['git remote add'] = { 'adds a server', [[
f|gets everything right away
t=|only this branch
m=|which branch is the main one
tags|all tags
no-tags|no tags
mirror?|a copy of everything
]] },
  ['git remote set-url'] = { 'changes the url of a server', [[
push|only for pushing
add|adds another url
delete|removes a url
]] },
  ['git reset'] = { 'moves the branch to another commit', [[
hard|and throws away all your changes
soft|and keeps all changes, picked for the next commit
mixed|and keeps the files, but nothing is picked
keep|and keeps your changes if they don't get in the way
merge|and throws away what's picked, but keeps other changes
p patch|asks for each change
q quiet|says less
N intent-to-add|new files stay marked
pathspec-from-file=|reads the names from this file
]] },
  ['git restore'] = { 'gets files back', [[
staged S|what's picked for the next commit
worktree W|the files in the folder
s= source=|from this commit
p patch|asks for each change
ours|in a conflict: your side
theirs|in a conflict: the other side
q quiet|says less
]] },
  ['git rev-list'] = { 'lists the hashes of commits', [[
count|only how many
all|all branches and tags
n= max-count=|at most this many
objects|files and folders too
no-merges|no merges
merges|only merges
first-parent|follows only the first parent of merges
max-parents=|with at most this many parents. 0 is the first commit
min-parents=|with at least this many parents
since= after=|after this date
until= before=|before this date
reverse|the oldest first
left-right|< or > for the side it's on
parents|with their parents
no-object-names|without the names of files
disk-usage|how much space they take
no-walk?|only the ones named here
topo-order|parents always after their children
not|without what comes after it
]] },
  ['git rev-parse'] = { 'turns names into hashes, for programs', [[
short?|a short hash
verify|exactly one, or it fails
q quiet|no message if it fails
abbrev-ref?|the name of the branch
symbolic-full-name|the whole name, like refs/heads/main
show-toplevel|the top folder of the repository
show-prefix|the folder you're in, from the top
show-cdup|the way up to the top, like ../
show-superproject-working-tree|the folder of the repository it's a submodule of
git-dir|where the .git folder is
absolute-git-dir|where the .git folder is, as a full path
git-common-dir|where the .git folder is that all worktrees share
git-path=|where a file in .git is
is-inside-work-tree|whether you're in a repository
is-inside-git-dir|whether you're in the .git folder
is-bare-repository|whether there are only the history and no files
is-shallow-repository|whether there's only a part of the history
sq-quote|quotes for a shell
parseopt|reads flags for a shell script
path-format=|absolute or relative
end-of-options|what comes after it is no flag
show-object-format?|sha1 or sha256
default=|this if nothing is given
]] },
  ['git revert'] = { 'undoes a commit with a new one', [[
n no-commit|changes the files without a commit
m= mainline=|which parent of a merge counts
no-edit|takes the message as it is
e edit|opens the editor
abort|stops and goes back
continue|goes on after a conflict
skip|leaves this one out
s signoff|adds a signed-off-by line
S? gpg-sign?|signs the commit
]] },
  ['git rm'] = { 'deletes files, also from git', [[
cached|only from git, the file stays
r|folders too
f force|even if it has changes
n dry-run|only says what it would do
q quiet|says nothing
ignore-unmatch|also fine if there is no such file
]] },
  ['git shortlog'] = { 'commits by person', [[
s summary|only how many
n numbered|the most first
e email|with mail addresses
c committer|by who committed it
group=|by something else, like author
no-merges|no merges
all|all branches and tags
]] },
  ['git show'] = { 'shows a commit', [[
s no-patch|without the changes
]], also = 'git log' },
  ['git show-ref'] = { 'lists branches and tags with their hashes', [[
verify|exactly this one
q quiet|only the exit code
tags|only tags
heads branches|only branches
hash? s?|only the hash
d dereference|also what tags point to
exists|whether it's there
]] },
  ['git sparse-checkout'] = { 'only some folders of a repository', [[
cone|whole folders, that's how it is anyway
no-cone|patterns like in .gitignore
stdin|reads them from the input
]], subs = true },
  ['git stash'] = { 'puts your changes away', [[
u include-untracked|new files too
a all|also files that .gitignore leaves out
k keep-index|keeps what's picked for the next commit
p patch|asks for each change
S staged|only what's picked for the next commit
m= message=|a name for it
q quiet|says nothing
]], subs = true, shared = true },
  ['git stash push'] = { 'puts your changes away' },
  ['git stash pop'] = { 'gets them back and forgets them', [[
index|also what was picked for the next commit
]] },
  ['git stash apply'] = { 'gets them back and keeps them in the list', [[
index|also what was picked for the next commit
]] },
  ['git stash list'] = { 'what is put away' },
  ['git stash drop'] = { 'throws one of them away' },
  ['git stash clear'] = { 'throws all of them away' },
  ['git stash show'] = { "what's in it", nil, also = 'git diff' },
  ['git status'] = { 'what changed since the last commit', [[
s short|two letters and a name for each file
porcelain?|like --short, for programs. it never changes
b branch|with the branch
u? untracked-files?|which new files to show: no, normal or all
ignored?|also what .gitignore leaves out
z|a zero byte after each name
v verbose|with the changes that are picked
long|the long way, that's how it is anyway
show-stash|how many are put away
no-renames|a new name is a deleted and a new file
ignore-submodules?|without submodules
column?|in columns
ahead-behind|how far it is from the server's branch
]] },
  ['git submodule'] = { 'repositories inside of this one', [[
q quiet|says less
]], subs = true },
  ['git submodule update'] = { 'gets the submodules at the right commit', [[
init|also ones that weren't there yet
recursive|also the submodules of submodules
remote|the newest commit of their branch
depth=|only this many commits
j= jobs=|this many at the same time
f force|throws away changes in there
merge|merges
rebase|puts your commits on top
no-fetch|gets nothing new
checkout|at exactly that commit, that's how it is anyway
progress|shows progress
recommend-shallow|follows what .gitmodules says about depth
]] },
  ['git submodule foreach'] = { 'runs a command in every submodule', [[
recursive|also in the submodules of submodules
q quiet|doesn't say which one it is
]] },
  ['git submodule add'] = { 'adds a submodule', [[
b= branch=|this branch
f force|even if .gitignore leaves it out
name=|its name
depth=|only this many commits
]] },
  ['git switch'] = { 'changes to another branch', [[
c= create=|makes this branch
C= force-create=|makes this branch or moves it here
d detach|the commit itself, without a branch
f force discard-changes|throws away your changes
m merge|takes your changes along
t track?|follows the branch of the server
no-track|doesn't follow a branch
orphan=|a branch without any history
q quiet|says less
guess|follows a branch of the server with this name
]] },
  ['git symbolic-ref'] = { 'reads or changes where HEAD points to', [[
short|only the name of the branch
q quiet|no message if it isn't on a branch
d delete|deletes it
]] },
  ['git tag'] = { 'lists, makes and deletes tags', [[
a annotate|with a message, a date and your name
m= message=|the message
F= file=|reads the message from this file
s sign|signs it
u= local-user=|signs it with this key
f force|even if there's one with this name
d delete|deletes it
l list|lists tags, only those that fit if there's a pattern
v verify|checks the signature
n?|with this many lines of the message
sort=|in this order, like -v:refname
contains=|only tags with this commit
merged?|only tags that are in here
points-at=|only tags at this commit
format=|how each line looks
cleanup=|how the message gets cleaned up
]] },
  ['git update-index'] = { 'changes what is picked, for programs', [[
chmod=|changes the mode, +x or -x
assume-unchanged|git acts as if the file never changes
no-assume-unchanged|git looks at the file again
skip-worktree|your version of the file stays, git doesn't look at it
no-skip-worktree|git looks at the file again
refresh|looks again what changed
add|new files too
remove|deleted files too
cacheinfo=|with this mode, hash and name
index-info|reads them from the input
really-refresh|like --refresh, also for files it doesn't look at
q|says nothing if something has to be picked
]] },
  ['git update-ref'] = { 'moves a branch, for programs', [[
d|deletes it
m=|what the reflog says
no-deref|the name itself, not what it points to
stdin|reads them from the input
create-reflog|remembers where it was
]] },
  ['git worktree'] = { 'several folders for one repository', nil, subs = true },
  ['git worktree add'] = { 'another folder with another branch', [[
b=|makes this branch
B=|makes this branch or moves it here
d detach|the commit itself, without a branch
f force|even if another folder is on that branch
no-checkout|without the files
lock|locked from the start
orphan|a branch without any history
track|follows the branch of the server
guess-remote|follows a branch of the server with this name
]] },
  ['git worktree remove'] = { 'removes such a folder', [[
f force|even with changes
]] },
  ['git worktree list'] = { 'lists these folders', [[
porcelain|for programs
v verbose|says more
]] },
  ['git worktree prune'] = { 'forgets folders that are gone', [[
n dry-run|only says what it would do
v verbose|says what it does
expire=|only if they're gone since then
]] },
  ['git write-tree'] = { 'keeps what is picked, for programs' },
  ['git read-tree'] = { 'picks the files of a commit, for programs' },
  ['git commit-tree'] = { 'makes a commit out of a folder, for programs', [[
p=|its parent
m=|the message
F=|reads the message from this file
]] },
  ['git lfs'] = { 'large files outside of the history', nil, subs = true },

  gh = { "github's own command", [[
version|which version it is
R= repo=|another repository
]], subs = true, shared = true },
  ['gh pr'] = { 'pull requests', [[
R= repo=|another repository
]], subs = true, shared = true },
  ['gh pr create'] = { 'opens a pull request', [[
t= title=|the title
b= body=|the text
F= body-file=|reads the text from this file
B= base=|the branch it goes into
H= head=|the branch it comes from
d draft|a draft
f fill|title and text from the commits
fill-first|title and text from the first commit
fill-verbose|title and text from the commits, with all their messages
l= label=|a label
a= assignee=|who takes care of it. @me is you
r= reviewer=|who should look at it
m= milestone=|its milestone
p= project=|puts it into this project
T= template=|starts with the text in this file
e editor|writes title and text in the editor
w web|opens it in the browser
no-maintainer-edit|the people of the repository can't change it
dry-run|only says what it would do
]] },
  ['gh pr merge'] = { 'merges a pull request', [[
s squash|as one commit
m merge|with a merge commit
r rebase|puts the commits on top
d delete-branch|deletes the branch after it
auto|as soon as everything is green
disable-auto|not by itself anymore
admin|even if rules are against it
b= body=|the text
F= body-file=|reads the text from this file
t= subject=|the first line of the commit
match-head-commit=|only if this is still the last commit
]] },
  ['gh pr view'] = { 'shows a pull request', [[
c comments|with the comments
json=|these fields as json
q= jq=|picks from the json like jq
t= template=|a go template for the output
w web|opens it in the browser
]] },
  ['gh pr list'] = { 'lists pull requests', [[
s= state=|open, closed, merged or all
a= assignee=|only what they take care of
A= author=|only by this person
l= label=|only with this label
B= base=|only into this branch
H= head=|only from this branch
d draft|only drafts
L= limit=|at most this many
S= search=|searches like on the site
json=|these fields as json
q= jq=|picks from the json like jq
t= template=|a go template for the output
w web|opens it in the browser
]] },
  ['gh pr checkout'] = { 'goes to the branch of a pull request', [[
b= branch=|another name for the branch here
f force|even if the branch here has other commits
detach|without a branch
recurse-submodules|submodules too
]] },
  ['gh pr checks'] = { 'whether the tests of a pull request pass', [[
watch|waits until all are done
fail-fast|stops waiting at the first that fails
i= interval=|looks again after this many seconds
required|only those that have to pass
json=|these fields as json
q= jq=|picks from the json like jq
t= template=|a go template for the output
w web|opens it in the browser
]] },
  ['gh pr review'] = { 'reviews a pull request', [[
a approve|approves it
r request-changes|asks for changes
c comment|only a comment
b= body=|the text
F= body-file=|reads the text from this file
]] },
  ['gh pr edit'] = { 'changes a pull request', [[
add-label=|adds a label
remove-label=|removes a label
add-assignee=|who takes care of it now
remove-assignee=|who doesn't anymore
add-project=|puts it into this project
remove-project=|takes it out of this project
m= milestone=|its milestone
remove-milestone|without a milestone
t= title=|the new title
add-reviewer=|who should look at it, too
remove-reviewer=|who doesn't have to anymore
B= base=|another branch it goes into
b= body=|the text
F= body-file=|reads the text from this file
]] },
  ['gh pr close'] = { 'closes a pull request', [[
c= comment=|says why
d delete-branch|deletes the branch too
]] },
  ['gh pr comment'] = { 'comments on a pull request', [[
b= body=|the text
F= body-file=|reads the text from this file
e editor|writes it in the editor
edit-last|changes your last comment
w web|opens it in the browser
]] },
  ['gh pr diff'] = { 'what a pull request changes', [[
name-only|only the names of the files
patch|as patches, one for each commit
color=|always, never or auto
w web|opens it in the browser
]] },
  ['gh issue'] = { 'issues', [[
R= repo=|another repository
]], subs = true, shared = true },
  ['gh issue create'] = { 'opens an issue', [[
t= title=|the title
b= body=|the text
F= body-file=|reads the text from this file
l= label=|a label
a= assignee=|who takes care of it. @me is you
m= milestone=|its milestone
p= project=|puts it into this project
T= template=|starts with this template
e editor|writes title and text in the editor
w web|opens it in the browser
]] },
  ['gh issue list'] = { 'lists issues', [[
s= state=|open, closed or all
a= assignee=|only what they take care of
A= author=|only by this person
l= label=|only with this label
m= milestone=|only of this milestone
mention=|only where this person is mentioned
L= limit=|at most this many
S= search=|searches like on the site
json=|these fields as json
q= jq=|picks from the json like jq
t= template=|a go template for the output
w web|opens it in the browser
]] },
  ['gh issue view'] = { 'shows an issue', nil, also = 'gh pr view' },
  ['gh issue comment'] = { 'comments on an issue', nil, also = 'gh pr comment' },
  ['gh issue close'] = { 'closes an issue', [[
c= comment=|says why
r= reason=|completed, not planned or duplicate
]] },
  ['gh issue edit'] = { 'changes an issue', [[
add-label=|adds a label
remove-label=|removes a label
add-assignee=|who takes care of it now
remove-assignee=|who doesn't anymore
add-project=|puts it into this project
remove-project=|takes it out of this project
m= milestone=|its milestone
remove-milestone|without a milestone
t= title=|the new title
b= body=|the text
F= body-file=|reads the text from this file
]] },
  ['gh release'] = { 'releases', [[
R= repo=|another repository
json=|these fields as json
q= jq=|picks from the json like jq
t= title=|the title
n= notes=|the text
F= notes-file=|reads the text from this file
generate-notes|github writes the text
notes-start-tag=|the tag where this text starts
d draft|a draft
p prerelease|not ready for everybody yet
latest?|the newest one
target=|makes the tag at this branch or commit
verify-tag|fails if the tag isn't there yet
clobber|overwrites files that are there
L= limit=|at most this many
D= dir=|into this folder
skip-existing|leaves files that are there
y yes|doesn't ask
cleanup-tag|deletes the tag too
]], subs = true, shared = true },
  ['gh release download'] = { 'downloads the files of a release', [[
p= pattern=|only files like this
D= dir=|into this folder
O= output=|under this name
A= archive=|the source, as zip or tar.gz
clobber|overwrites files that are there
skip-existing|leaves files that are there
]] },
  ['gh api'] = { "asks github's api", [[
X= method=|the method, like POST
f= raw-field=|a field as text
F= field=|a field, with true, numbers and @file
H= header=|sends this header
q= jq=|picks from the json like jq
t= template=|a go template for the output
paginate|all pages
slurp|all pages in one list
i include|prints the headers too
input=|reads the body from this file
silent|prints nothing
cache=|keeps the answer for this long
hostname=|another github server
p= preview=|tries a new part of the api
verbose|with the whole request and answer
]] },
  ['gh run'] = { 'runs of workflows', [[
R= repo=|another repository
w= workflow=|only of this workflow
L= limit=|at most this many
b= branch=|only on this branch
s= status=|only with this status
json=|these fields as json
q= jq=|picks from the json like jq
log|the whole log
log-failed|only the log of steps that failed
j= job=|this job
failed|only what failed
exit-status|fails if the run failed
n= name=|only this artifact
d debug|with more in the log
D= dir=|into this folder
e= event=|only started by this
v verbose|with the steps
i= interval=|looks again after this many seconds
u= user=|only started by this user
c= commit=|only for this commit
]], subs = true, shared = true },
  ['gh repo'] = { 'repositories', [[
public|everybody can see it
private|only some can see it
internal|only the company can see it
clone|gets a copy right away
s= source=|from this folder
push|sends the commits
remote=|the name for the server
h= homepage=|its site
description= d=|what it's about
y yes confirm|doesn't ask
L= limit=|at most this many
json=|these fields as json
q= jq=|picks from the json like jq
w web|opens it in the browser
add-topic=|adds a topic
visibility=|public, private or internal
]], subs = true, shared = true },
  ['gh workflow'] = { 'workflows', [[
R= repo=|another repository
r= ref=|on this branch or tag
f= raw-field=|a field of the form
F= field=|a field of the form
]], subs = true, shared = true },
  ['gh secret'] = { 'secrets for workflows', [[
R= repo=|another repository
b= body=|the secret
e= env=|for this environment
o= org=|for this organization
f= env-file=|reads them from this file
a= app=|for actions, codespaces or dependabot
v= visibility=|who can use it
r= repos=|which repositories can use it
]], subs = true, shared = true },
  ['gh auth'] = { 'logs in', [[
h= hostname=|another github server
w web|in the browser
with-token|reads the token from the input
s= scopes=|what it may do
p= git-protocol=|ssh or https
t show-token|with the token
]], subs = true },

  -- containers
  docker = { 'containers', [[
H= host=|talks to docker on another computer
c= context=|which docker to talk to
D debug|says a lot
l= log-level=|how much it says
v version|which version it is
config=|the folder with its settings
]], subs = true },
  ['docker run'] = { 'starts a container', [[
rm|deletes the container when it ends
d detach|goes on in the background
i interactive|keeps the input open, so you can type
t tty|with a terminal
name=|a name for the container
p= publish=|a port here leads to one in there, like 8080:80
P publish-all|every port that the image names gets a port here
v= volume=|a folder from here shows up in there, like ./data:/data
mount=|a folder or volume in there, the long way
e= env=|sets a variable. only a name takes the value from here
env-file=|reads variables from this file
w= workdir=|the folder it starts in
u= user=|as this user, like 1000:1000
entrypoint=|the program that starts, instead of the one from the image
network= net=|which network. host is the one of this computer, none is no network
network-alias=|another name in the network
link=|reaches another container by name, the old way
add-host=|a name with an address, like in /etc/hosts
dns=|asks this dns server
h= hostname=|the name of the computer in there
ip=|its address
restart=|when it starts again, like unless-stopped
privileged|may do nearly everything on this computer
cap-add=|gets this extra right, like NET_ADMIN
cap-drop=|loses this right
security-opt=|a setting for security, like no-new-privileges
device=|may use this device, like /dev/ttyUSB0
gpus=|may use graphics cards
platform=|for this system, like linux/amd64
pull=|when to get the image: always, missing or never
m= memory=|at most this much memory
memory-swap=|at most this much memory and swap together
cpus=|at most this much of the processors, like 1.5
cpuset-cpus=|only these processors
pids-limit=|at most this many processes
shm-size=|how large /dev/shm is, browsers need more than the usual 64m
ulimit=|a limit, like nofile=1024
tmpfs=|a folder in there that only lives in memory
read-only|it can't write to its own files
init|a small first process that cleans up after others
pid=|host shows it all processes of this computer
ipc=|which shared memory
userns=|whose user ids
cgroupns=|its own view on limits, or the one of this computer
l= label=|a label
log-driver=|where the log goes
log-opt=|a setting for the log
health-cmd=|this command says if it's fine
health-interval=|how often to ask
no-healthcheck|doesn't ask if it's fine
stop-signal=|the signal that stops it
stop-timeout=|how many seconds it gets to stop
sig-proxy|passes signals on
a= attach=|connects to its output
volumes-from=|the same volumes as another container
cidfile=|writes its id to this file
expose=|names a port
runtime=|what runs it
sysctl=|a setting of linux
group-add=|also in this group
detach-keys=|the keys to leave it running
q quiet|doesn't show how it gets the image
c= cpu-shares=|how much of the processors it gets when they are busy, 1024 is normal
]], wrap = 1 },
  ['docker create'] = { 'makes a container without starting it', nil, also = 'docker run' },
  ['docker exec'] = { 'runs a command in a running container', [[
i interactive|keeps the input open, so you can type
t tty|with a terminal
d detach|goes on in the background
e= env=|sets a variable
env-file=|reads variables from this file
u= user=|as this user
w= workdir=|in this folder
privileged|with nearly all rights
]], wrap = 1 },
  ['docker build'] = { 'makes an image out of a dockerfile', [[
t= tag=|a name for the image
f= file=|this dockerfile
build-arg=|a value for an ARG
no-cache|does every step again
pull|looks for a newer base image
target=|stops at this stage
platform=|for this system, like linux/arm64
push|sends it to the registry
load|puts it into the local images
o= output=|where the result goes
cache-from=|takes finished steps from there
cache-to=|puts finished steps there
progress=|how progress looks, plain shows everything
secret=|a secret that doesn't end up in the image
ssh=|can use your ssh keys while building
label=|a label
network=|which network the steps have
q quiet|only prints the id
rm|deletes the containers in between
force-rm|deletes the containers in between, even if it fails
squash|one layer instead of many
provenance=|says how it was made
sbom=|lists what's in it
builder=|which builder
add-host=|a name with an address
iidfile=|writes the id to this file
metadata-file=|writes what it did to this file
no-cache-filter=|does these stages again
]] },
  ['docker buildx'] = { 'builds images, also for other systems', nil, subs = true },
  ['docker buildx build'] = { 'makes an image out of a dockerfile', nil, also = 'docker build' },
  ['docker compose'] = { 'several containers that belong together', [[
f= file=|this file instead of compose.yaml
p= project-name=|the name that is in front of everything
profile=|also what has this profile
env-file=|reads variables from this file
project-directory=|the folder that names in the file start from
progress=|how progress looks, plain shows everything
ansi=|colors: never, always or auto
parallel=|at most this many at the same time
dry-run|only says what it would do
]], subs = true },
  ['docker compose up'] = { 'starts them', [[
d detach|goes on in the background
build|makes the images first
no-build|doesn't make images
force-recreate|new containers, even if nothing changed
no-recreate|keeps the containers that are there
no-deps|not the ones it needs
remove-orphans|deletes containers that aren't in the file anymore
abort-on-container-exit|stops all when one ends
exit-code-from=|the exit code of this one
wait|waits until they are running and healthy
wait-timeout=|waits at most this many seconds
scale=|this many of one, like web=3
pull=|when to get images: always, missing or never
quiet-pull|doesn't show how it gets the images
V renew-anon-volumes|empties the volumes without a name
t= timeout=|how many seconds they get to stop
no-start|makes them without starting
attach=|only shows the log of this one
no-attach=|doesn't show the log of this one
no-log-prefix|without names in front of the log
w watch|builds again when files change
y yes|doesn't ask
]] },
  ['docker compose down'] = { 'stops and deletes them', [[
v volumes|deletes the volumes too, with everything in them
rmi=|deletes the images too: all or local
remove-orphans|also containers that aren't in the file anymore
t= timeout=|how many seconds they get to stop
]] },
  ['docker compose exec'] = { 'runs a command in a running one', [[
T no-TTY|without a terminal, for scripts
d detach|goes on in the background
e= env=|sets a variable
u= user=|as this user
w= workdir=|in this folder
index=|which one, if there are several
privileged|with nearly all rights
]], wrap = 1 },
  ['docker compose run'] = { 'runs one command in a new one', [[
rm|deletes the container when it ends
T no-TTY|without a terminal, for scripts
d detach|goes on in the background
e= env=|sets a variable
u= user=|as this user
w= workdir=|in this folder
v= volume=|a folder from here shows up in there
p= publish=|a port here leads to one in there
P service-ports|with the ports from the file
entrypoint=|another program that starts
no-deps|not the ones it needs
name=|a name for the container
build|makes the image first
]], wrap = 1 },
  ['docker compose build'] = { 'makes the images', [[
no-cache|does every step again
pull|looks for newer base images
build-arg=|a value for an ARG
push|sends them to the registry
q quiet|says nothing
]] },
  ['docker compose logs'] = { 'their logs', [[
f follow|waits for more
tail= n=|only the last lines
t timestamps|with times
since=|only after this time
no-color|not in color
no-log-prefix|without names in front
]] },
  ['docker compose ps'] = { 'lists them', [[
a all|stopped ones too
q quiet|only the ids
format=|how it looks, like json
services|only the names of the services
status=|only with this status
]] },
  ['docker ps'] = { 'lists containers', [[
a all|stopped ones too
q quiet|only the ids
f= filter=|only some, like status=exited
format=|how each line looks
l latest|only the newest one
n= last=|only the last ones
s size|with sizes
no-trunc|doesn't cut anything
]] },
  ['docker images'] = { 'lists images', [[
a all|also the ones in between
q quiet|only the ids
f= filter=|only some, like dangling=true
format=|how each line looks
digests|with their hashes
no-trunc|doesn't cut anything
]] },
  ['docker logs'] = { 'the log of a container', [[
f follow|waits for more
tail= n=|only the last lines
t timestamps|with times
since=|only after this time
until=|only before this time
details|with more about it
]] },
  ['docker rm'] = { 'deletes containers', [[
f force|also running ones
v volumes|also the volumes without a name
l link|only the link
]] },
  ['docker rmi'] = { 'deletes images', [[
f force|even if something needs them
no-prune|keeps the ones it was made of
]] },
  ['docker stop'] = { 'stops containers', [[
t= time= timeout=|how many seconds they get
s= signal=|which signal
]] },
  ['docker cp'] = { 'copies files between a container and here', [[
a archive|with owners
L follow-link|follows links
q quiet|says nothing
]] },
  ['docker inspect'] = { 'everything about a container or image', [[
f= format=|picks something with a go template
s size|with sizes
type=|which sort, like container
]] },
  ['docker login'] = { 'logs in at a registry', [[
u= username=|the name
p= password=|the password, others can see it
password-stdin|reads the password from the input
]] },
  ['docker pull'] = { 'gets an image', [[
platform=|for this system, like linux/amd64
a all-tags|every tag
q quiet|says less
]] },
  ['docker push'] = { 'sends an image to a registry', [[
a all-tags|every tag
q quiet|says less
platform=|only for this system
]] },
  ['docker system'] = { 'everything together', nil, subs = true },
  ['docker system prune'] = { "deletes what isn't used", [[
a all|also images that no container uses
f force|doesn't ask
volumes|also volumes without a name
filter=|only some, like until=24h
]] },
  ['docker image'] = { 'images', [[
a all|also images that no container uses
f force|doesn't ask
filter=|only some, like until=24h
q quiet|only the ids
o= output=|writes to this file
i= input=|reads from this file
format=|how it looks
]], subs = true, shared = true },
  ['docker container'] = { 'containers', nil, subs = true },
  ['docker volume'] = { 'volumes', [[
f force|doesn't ask
filter=|only some, like label=x
q quiet|only the names
a all|also volumes with a name
name=|its name
d= driver=|what keeps it
o= opt=|a setting for the driver
format=|how it looks
label=|a label
]], subs = true, shared = true },
  ['docker network'] = { 'networks', [[
d= driver=|which sort, like bridge
subnet=|its addresses, like 172.20.0.0/16
gateway=|the address of the way out
internal|without a way out
attachable|containers can join by hand
ipv6|with ipv6
f force|does it anyway
filter=|only some, like driver=bridge
q quiet|only the ids
alias=|another name in the network
ip=|this address
o= opt=|a setting for the driver
]], subs = true, shared = true },
  ['docker save'] = { 'an image as a tar file', [[
o= output=|writes to this file
platform=|only for this system
]] },
  ['docker load'] = { 'gets an image out of a tar file', [[
i= input=|reads from this file
q quiet|says less
]] },
  ['docker stats'] = { 'how much memory and cpu containers take', [[
no-stream|only once
a all|stopped ones too
format=|how each line looks
no-trunc|doesn't cut anything
]] },
  ['docker commit'] = { 'makes an image out of a container', [[
m= message=|a message
a= author=|who made it
c= change=|a line like in a dockerfile
p pause|holds the container meanwhile
]] },
  ['docker kill'] = { 'ends containers right away', [[
s= signal=|which signal, SIGKILL if you don't say
]] },

  kubectl = { 'kubernetes', [[
n= namespace=|in this namespace
A all-namespaces|in all namespaces
f= filename=|from this file, folder or url. with logs it waits for more
follow|waits for more
R recursive|what's in the folders too
k= kustomize=|from this folder with a kustomization.yaml
o= output=|how it looks: yaml, json, wide, name, jsonpath=...
l= selector=|only with these labels, like app=web
field-selector=|only with these fields, like status.phase=Running
w watch|goes on when something changes
watch-only|only what changes
context=|which cluster
kubeconfig=|this file with the clusters
cluster=|which cluster
user=|which user from the file
as=|acts as this user
as-group=|acts as somebody in this group
token=|logs in with this token
s= server=|the address of the api
insecure-skip-tls-verify|doesn't check the certificate
c= container=|which container in the pod
all-containers|every container in the pod
i stdin|keeps the input open, so you can type
t tty|with a terminal
p previous|the log of the one that crashed before
tail=|only the last lines
since=|only from this time on, like 1h
since-time=|only after this time
timestamps|with times
prefix|with the name of the pod in front
max-log-requests=|at most this many logs at once
dry-run=|only says what it would do. server asks the cluster too
force|right away, without waiting for it to end
grace-period=|how many seconds it gets to stop
now|only one second to stop
cascade=|what happens to the things that belong to it
ignore-not-found?|also fine if it isn't there
wait|waits until it's really gone
timeout=|gives up after this long
for=|waits for this, like condition=ready
all|all of them
server-side|the cluster works out what changes
force-conflicts|takes fields that others manage
field-manager=|the name of who changes it
prune|deletes what isn't in the files anymore
validate?|checks the fields
overwrite|also if there's one already
record|writes down the command
replicas=|how many of them
image=|which image
restart=|whether it starts again: Always, OnFailure or Never
rm|deletes the pod when it ends
port=|which port
target-port=|the port of the container
type=|which sort of service, or of patch
name=|its name
address=|listens on this address
command|what comes after -- is the command, not its arguments
env=|sets a variable
labels=|its labels
overrides=|changes the json before it's sent
patch= patch-file=|what to change
subresource=|a part of it, like status
show-labels|with labels
show-managed-fields|also who manages which field
no-headers|without the first line
sort-by=|in this order
L= label-columns=|with these labels as columns
raw=|asks this address of the api
from-literal=|a value, like key=value
from-file=|the value is what's in this file
from-env-file=|the values are the lines of this file
docker-server=|the registry
docker-username=|the name for the registry
docker-password=|the password for the registry
cert=|the certificate
key=|the key
duration=|how long it's good for
to-revision=|back to this version
revision=|this version
ignore-daemonsets|leaves pods of daemonsets alone
delete-emptydir-data|also pods with data that gets lost
delete-local-data|also pods with data that gets lost, the old name
disable-eviction|deletes them without asking the rules
containers|for each container
api-group=|only of this group
namespaced|whether it's in a namespace
v=|says more, from 0 to 9
minify|only the cluster in use
flatten|with everything in one file
current|changes the one in use
client|only the version of kubectl
short|only the numbers
]], subs = true, shared = true },
  ['kubectl get'] = { 'lists things' },
  ['kubectl apply'] = { 'makes the cluster look like the files' },
  ['kubectl create'] = { 'makes something new', nil, subs = true, shared = true, also = 'kubectl' },
  ['kubectl delete'] = { 'deletes things' },
  ['kubectl describe'] = { 'everything about something, with its events' },
  ['kubectl logs'] = { 'the log of a pod', [[
f follow|waits for more
]], also = 'kubectl' },
  ['kubectl exec'] = { 'runs a command in a pod' },
  ['kubectl run'] = { 'starts a pod' },
  ['kubectl port-forward'] = { 'a port here leads to one in a pod' },
  ['kubectl rollout'] = { 'new versions of a deployment', nil, subs = true, shared = true, also = 'kubectl' },
  ['kubectl scale'] = { 'changes how many there are' },
  ['kubectl patch'] = { 'changes a part of something', [[
p= patch=|what to change
]], also = 'kubectl' },
  ['kubectl edit'] = { 'opens something in the editor' },
  ['kubectl wait'] = { 'waits for something' },
  ['kubectl drain'] = { 'moves everything away from a node' },
  ['kubectl cordon'] = { 'nothing new gets onto this node' },
  ['kubectl uncordon'] = { 'new things can get onto this node again' },
  ['kubectl taint'] = { 'keeps pods away from a node' },
  ['kubectl label'] = { 'changes labels' },
  ['kubectl annotate'] = { 'changes annotations' },
  ['kubectl expose'] = { 'makes a service for something' },
  ['kubectl config'] = { 'which cluster to talk to', nil, subs = true, shared = true, also = 'kubectl' },
  ['kubectl top'] = { 'how much memory and cpu they take', nil, subs = true, shared = true, also = 'kubectl' },
  ['kubectl cp'] = { 'copies files between a pod and here' },
  ['kubectl diff'] = { 'what kubectl apply would change' },
  ['kubectl set'] = { 'changes one thing, like the image', nil, subs = true, shared = true, also = 'kubectl' },
  ['kubectl auth'] = { 'who may do what', nil, subs = true, shared = true, also = 'kubectl' },
  helm = { 'installs programs in kubernetes', [[
n= namespace=|in this namespace
create-namespace|makes the namespace if it's missing
f= values=|settings from this file
set=|a setting, like image.tag=1.2
set-string=|a setting that stays text
set-file=|a setting with what's in this file
set-json=|a setting as json
i install|installs it if it isn't there yet
version=|this version of the chart
wait|waits until everything runs
wait-for-jobs|also waits for jobs
timeout=|gives up after this long
atomic|undoes everything if it fails
rollback-on-failure|undoes everything if it fails
cleanup-on-fail|deletes new things if it fails
dry-run?|only says what it would do
debug|says a lot
reuse-values|keeps the settings from last time
reset-values|forgets the settings from last time
reset-then-reuse-values|the chart's settings, then those from last time
history-max=|remembers at most this many versions
force|replaces things instead of changing them
no-hooks|without hooks
skip-crds|without new kinds of things
include-crds|with new kinds of things
repo=|the address of the repository
kube-context=|which cluster
kubeconfig=|this file with the clusters
A all-namespaces|in all namespaces
a all|also what didn't work
o= output=|how it looks, like json
s= show-only=|only this file of the chart
generate-name|makes up a name
devel|also versions that aren't ready
destination= d=|into this folder
untar|unpacks it
dependency-update|gets the charts it needs
keep-history|remembers that it was there
description=|a description
]], subs = true, shared = true },
  ['helm install'] = { 'installs a chart' },
  ['helm upgrade'] = { 'installs a newer version or other settings' },
  ['helm template'] = { 'prints the files without installing' },
  ['helm uninstall'] = { 'removes it' },
  ['helm list'] = { 'lists what is installed' },
  ['helm repo'] = { 'where charts come from', nil, subs = true, shared = true, also = 'helm' },

  -- packages
  flatpak = { 'apps for linux that run on their own', [[
user|only for this user
system|for everybody on this computer
y assumeyes|doesn't ask
noninteractive|doesn't ask, and says less
v verbose|says more
or-update|updates it if it's there already
reinstall|once more, even if it's there
if-not-exists|only if it isn't there yet
from|from a .flatpakref file
bundle|from a file with everything in it
app|only apps
runtime?|what apps need to run. only that, or this one
unused|what no app needs anymore
delete-data|also deletes its data
command=|starts this instead
branch=|this branch, like stable
filesystem=|the app also sees this folder
share=|the app may use this, like network
unshare=|the app may not use this
socket=|the app may use this, like wayland
device=|the app may use this device, like dri
env=|sets a variable for the app
columns=|only these columns
show-location|where it is
show-permissions|what it may do
]], subs = true, shared = true },
  ['flatpak install'] = { 'installs apps' },
  ['flatpak run'] = { 'starts an app' },
  ['flatpak update'] = { 'installs newer versions' },
  ['flatpak uninstall'] = { 'removes apps' },
  ['flatpak list'] = { "what's installed" },
  ['flatpak info'] = { 'more about an app' },
  ['flatpak remote-add'] = { 'adds a place to get apps from, like flathub' },
  ['flatpak override'] = { 'changes what an app may do' },
  ['flatpak build'] = { 'runs a command where an app gets built' },
  snap = { 'apps for ubuntu and others', [[
classic|it may use the whole system
devmode|the walls around it only warn
dangerous|a file from here, without a signature
channel=|from this channel, like latest/edge
stable|the version for everybody
candidate|the next version
beta|a version for testing
edge|the newest, might be broken
revision=|exactly this build
purge|also deletes its data
all|old versions too
basename=|the name of the files
remote|asks the store
]], subs = true, shared = true },
  ['snap install'] = { 'installs apps' },
  ['snap remove'] = { 'removes apps' },
  ['snap refresh'] = { 'installs newer versions' },
  ['snap list'] = { "what's installed" },
  ['snap connect'] = { 'allows an app to use something' },
  ['snap run'] = { 'starts an app' },
  choco = { 'packages for windows', [[
y yes confirm|doesn't ask
no-progress|without the bar
version=|this version
s= source=|from here
f force|once more, even if it's there
pre prerelease|also versions that aren't ready
params= package-parameters=|settings for the package
ia= install-arguments=|flags for the installer
x86 forcex86|for 32 bits
r limit-output|only what matters
n name=|which setting
ignore-checksums|doesn't check the files
allow-downgrade|an older version is fine
]], subs = true, shared = true },
  ['choco install'] = { 'installs packages' },
  ['choco upgrade'] = { 'installs newer versions' },
  ['choco uninstall'] = { 'removes packages' },
  ['choco list'] = { "what's installed" },
  ['choco search'] = { 'looks for packages' },
  winget = { 'packages for windows, from microsoft', [[
e exact|exactly this name
id=|the package with this id
name=|the package with this name
v= version=|this version
s= source=|from here, like winget or msstore
scope=|for one user or for the machine
h silent|without windows that ask
i interactive|with windows that ask
accept-package-agreements|agrees to the license
accept-source-agreements|agrees to the terms of the source
all r recurse|everything there's a newer version of
override=|flags for the installer
l= location=|into this folder
force|goes on anyway
disable-interactivity|never asks
a= architecture=|for this processor, like x64
]], subs = true, shared = true },
  ['winget install'] = { 'installs an app' },
  ['winget upgrade'] = { 'installs newer versions, or lists them' },
  ['winget uninstall'] = { 'removes an app' },
  ['winget list'] = { "what's installed" },
  ['winget search'] = { 'looks for apps' },
  pkg = { 'packages for freebsd and termux', [[
y yes|doesn't ask
f force|goes on anyway
q quiet|says less
n dry-run|only says what it would do
r= rootdir=|in this folder instead of /
j= jail=|in this jail
o= option=|a setting
R= repo-conf-dir=|where it reads which servers there are
]], subs = true, shared = true },
  ['pkg install'] = { 'installs packages' },
  ['pkg update'] = { 'gets the newest list of packages' },
  ['pkg upgrade'] = { 'installs newer versions' },
  ['pkg delete'] = { 'removes packages' },
  zypper = { 'packages for suse', [[
n non-interactive|doesn't ask
gpg-auto-import-keys|trusts new keys by itself
no-refresh|doesn't look for newer lists first
q quiet|says less
y no-confirm|doesn't ask
no-recommends|only what it really needs
l auto-agree-with-licenses|agrees to licenses
f force|once more, even if it's there
t= type=|what sort, like pattern
allow-vendor-change|packages may come from somebody else
]], subs = true, shared = true },
  ['zypper install'] = { 'installs packages', [[
n name|by name, not by what it offers
]] },
  ['zypper in'] = { 'installs packages', [[
n name|by name, not by what it offers
]] },
  ['zypper remove'] = { 'removes packages', [[
n name|by name, not by what it offers
u clean-deps|also what only this one needed
]] },
  ['zypper refresh'] = { 'gets the newest lists of packages' },
  ['zypper update'] = { 'installs newer versions' },
  ['zypper dup'] = { 'goes to the next version of the system' },
  ['zypper addrepo'] = { 'adds a place to get packages from' },
  ['zypper search'] = { 'looks for packages' },
  ['zypper clean'] = { 'deletes downloads' },
  ['dpkg-query'] = { 'asks which debian packages are there', [[
W show|shows packages
f= showformat=|how each line looks, like ${Version}
l list|lists packages
L listfiles|the files of a package
S search|which package a file belongs to
s status|what it knows about a package
]] },
  ['dpkg-deb'] = { 'makes and opens .deb files', [[
b build|makes one from a folder
x extract|takes the files out
X vextract|takes the files out, and lists them
R raw-extract|takes everything out
e control|takes out the infos and scripts
c contents|what's in it
I info|infos about it
f field|only these infos, like Version
Z=|how to pack it, like xz
root-owner-group|every file belongs to root
]] },
  ['nix-channel'] = { 'where nix gets packages from', [[
add==|adds a channel: its address, then a name
remove=|removes a channel
update|gets the newest
list|lists them
rollback|goes back to the one before
]] },
  ['nix-collect-garbage'] = { 'deletes what nothing needs anymore', [[
d delete-old|also all older versions of the system
delete-older-than=|also versions older than this, like 30d
dry-run|only says what it would do
]] },
  npm = { 'packages for javascript', [[
g global|for the whole computer, not for this folder
D save-dev|only needed for working on it
S save|writes it into package.json, that's how it is anyway
E save-exact|exactly this version
O save-optional|also fine if it can't be installed
save-peer|whoever uses this has to have it
no-save|doesn't write it into package.json
P save-prod|needed to run
omit=|leaves these out, like dev
include=|with these, like dev
production|without what's only needed for working on it
only=|only these, like prod
legacy-peer-deps|doesn't care if peer dependencies don't fit
strict-peer-deps|stops if peer dependencies don't fit
force f|does it anyway
no-audit|doesn't look for known security holes
no-fund|doesn't say who wants money
ignore-scripts|doesn't run the scripts of packages
package-lock-only|only writes package-lock.json
no-package-lock|doesn't write package-lock.json
prefer-offline|takes what was downloaded before
prefer-online|always looks for newer ones
offline|only takes what was downloaded before
prefix=|in this folder
w= workspace=|only in this workspace
ws workspaces|in all workspaces
include-workspace-root|also at the top
registry=|from this registry
access=|public or restricted
provenance|proves where it was built
tag=|instead of latest
otp=|the code from your authenticator
dry-run|only says what it would do
silent s|says nothing
loglevel=|how much it says
y yes|doesn't ask
json|as json
depth=|how deep in the tree
long l|says more
all a|everything, not only the top
if-present|also fine if there's no such script
audit-level=|fails only from this level on
fix|updates what has known holes
verbose|says a lot
location=|which settings, like global
userconfig=|reads this instead of ~/.npmrc
cache=|the folder for downloads
engine-strict|stops if the version of node doesn't fit
foreground-scripts|shows what scripts print
install-links|copies packages from folders instead of linking them
min-release-age=|nothing that's younger than this many days
no-git-tag-version|without a commit and a tag
m= message=|the message of the commit
preid=|like beta for 1.0.0-beta.0
v version|which version it is
]], subs = true, shared = true },
  ['npm install'] = { 'installs packages' },
  ['npm ci'] = { 'installs exactly what package-lock.json says, from scratch' },
  ['npm run'] = { 'runs a script from package.json', nil, rest = 'what comes after it goes to the script' },
  ['npm test'] = { 'runs the test script', nil, rest = 'what comes after it goes to the script' },
  ['npm publish'] = { 'puts the package on npm' },
  ['npm audit'] = { 'looks for known security holes' },
  ['npm version'] = { 'raises the version' },
  ['npm pack'] = { 'makes the .tgz file that would get published', [[
pack-destination=|into this folder
]], also = 'npm' },
  ['npm exec'] = { 'runs a command from a package', [[
c= call=|this command
package= p=|from this package
]], also = 'npm', wrap = 0 },
  ['npm view'] = { 'what npm knows about a package' },
  ['npm ls'] = { 'lists what is installed' },
  ['npm outdated'] = { 'what has a newer version' },
  ['npm update'] = { 'gets newer versions that still fit' },
  ['npm uninstall'] = { 'removes packages' },
  ['npm link'] = { 'uses a package from another folder' },
  ['npm config'] = { 'settings', nil, subs = true, shared = true, also = 'npm' },
  npx = { 'runs a command from a package', [[
y yes|installs it without asking
no|only if it's there already
p= package=|from this package
c= call=|this command in a shell
no-install|only if it's there already
ignore-existing|always gets a new one
q quiet|says less
w= workspace=|in this workspace
prefer-offline|takes what was downloaded before
]], wrap = 0 },
  pnpm = { 'packages for javascript', [[
C= dir=|in this folder
F= filter=|only these packages of the workspace
r recursive|in all packages of the workspace
w workspace-root|at the top of the workspace
g global|for the whole computer
D save-dev dev|only needed for working on it
P save-prod prod|needed to run
O save-optional|also fine if it can't be installed
E save-exact|exactly this version
frozen-lockfile|exactly what pnpm-lock.yaml says, or it fails
no-frozen-lockfile|may change pnpm-lock.yaml
lockfile-only|only writes pnpm-lock.yaml
fix-lockfile|repairs pnpm-lock.yaml
ignore-scripts|doesn't run the scripts of packages
prefer-offline|takes what was downloaded before
offline|only takes what was downloaded before
force|gets everything again
shamefully-hoist|everything at the top, like npm does it
strict-peer-dependencies|stops if peer dependencies don't fit
parallel|all at the same time
if-present|also fine if there's no such script
silent s|says nothing
reporter=|how it looks
no-bail|goes on when one fails
workspace-concurrency=|this many at the same time
latest L|also if it doesn't fit package.json
store-dir=|the folder where all packages are kept
allow-build=|this package may run its scripts
no-git-checks|also with changes that aren't committed
access=|public or restricted
tag=|instead of latest
depth=|how deep in the tree
json|as json
v version|which version it is
aggregate-output|the output of each one in one piece
stream|with the name of the package in front
no-optional|without optional packages
package=|from this package
i interactive|picks from a list
]], subs = true, shared = true, runs = true },
  ['pnpm install'] = { 'installs packages' },
  ['pnpm add'] = { 'adds a package' },
  ['pnpm run'] = { 'runs a script from package.json', nil, rest = 'what comes after it goes to the script' },
  ['pnpm exec'] = { 'runs a command from a package', nil, wrap = 0 },
  ['pnpm dlx'] = { 'runs a command from a package without installing it', nil, wrap = 0 },
  yarn = { 'packages for javascript', [[
D dev|only needed for working on it
P peer|whoever uses this has to have it
O optional|also fine if it can't be installed
E exact|exactly this version
frozen-lockfile|exactly what yarn.lock says, or it fails
immutable|exactly what yarn.lock says, or it fails
immutable-cache|the folder with downloads may not change
check-cache|looks if the downloads are still right
mode=|leaves something out, like skip-build
production prod|without what's only needed for working on it
ignore-scripts|doesn't run the scripts of packages
ignore-engines|doesn't care which version of node it is
ignore-platform|doesn't care which system it is
network-timeout=|gives up after this many milliseconds
non-interactive|asks nothing
prefer-offline|takes what was downloaded before
offline|only takes what was downloaded before
silent s|says less
cwd=|in this folder
W ignore-workspace-root-check|also at the top of the workspace
A all|in all packages of the workspace
i interactive|asks which version
json|as json
force|gets everything again
no-progress|without a progress bar
no-lockfile|without yarn.lock
latest|also if it doesn't fit package.json
]], subs = true, shared = true, runs = true },
  ['yarn install'] = { 'installs packages' },
  ['yarn add'] = { 'adds a package' },
  bun = { 'runs javascript and installs packages', [[
watch|starts again when files change
hot|loads changed files without starting again
d dev|only needed for working on it
D|only needed for working on it
g global|for the whole computer
E exact|exactly this version
frozen-lockfile|exactly what bun.lock says, or it fails
production p|without what's only needed for working on it
cwd=|in this folder
b bun|with bun, even if the script asks for node
e= eval=|runs this code
print=|runs this code and prints the result
r= preload=|loads this file first
env-file=|reads variables from this file
smol|takes less memory
no-install|doesn't install missing packages
filter= F=|only these packages of the workspace
ignore-scripts|doesn't run the scripts of packages
silent|says less
coverage|says which lines were tested
bail?|stops after this many failures
t= test-name-pattern=|only tests with this name
u update-snapshots|writes new snapshots
timeout=|gives up on a test after this many milliseconds
outdir=|writes to this folder
outfile=|writes to this file
target=|where it will run: browser, bun or node
minify|as small as possible
sourcemap?|with a source map
compile|one program with everything in it
external=|leaves this package out
splitting|shared code goes into its own files
format=|esm, cjs or iife
define=|replaces this name with a value
]], subs = true, shared = true, runs = true },
  bunx = { 'runs a command from a package', nil, wrap = 0 },
  ['bun install'] = { 'installs packages' },
  ['bun add'] = { 'adds a package' },
  ['bun run'] = { 'runs a script or file' },
  ['bun test'] = { 'runs tests' },
  ['bun build'] = { 'puts files together' },
  pip = { 'packages for python', [[
r= requirement=|what's in this file
e= editable=|from this folder, and changes there count right away
U upgrade|the newest version
user|only for you, not for the whole computer
break-system-packages|also into the python of the system, which can break it
no-deps|without what it needs
no-cache-dir|doesn't keep what it downloads
i= index-url=|from this index instead of pypi
extra-index-url=|also from this index
f= find-links=|also from this folder or page
no-index|not from pypi, only from --find-links
trusted-host=|doesn't check the certificate of this host
t= target=|into this folder
prefix=|below this folder
root=|below this folder, as if it was /
c= constraint=|with the versions from this file, if they're needed at all
pre|also versions that aren't ready
force-reinstall|again, even if it's there
I ignore-installed|as if nothing was there
only-binary=|only wheels. :all: is for everything
no-binary=|no wheels. :all: is for everything
prefer-binary|rather an older wheel than building the newest
no-build-isolation|builds with what's installed here
require-hashes|every package needs a hash
upgrade-strategy=|whether to update what it needs too
q quiet|says less
v verbose|says more
y yes|doesn't ask
dry-run|only says what it would do
report=|writes what it did to this file
platform=|for this system
python-version=|for this version of python
abi=|for this abi
implementation=|for this sort of python
d= dest=|into this folder
w= wheel-dir=|into this folder
cache-dir=|the folder for downloads
timeout=|gives up after this many seconds
retries=|tries this many times
proxy=|goes through this proxy
disable-pip-version-check|doesn't look for a newer pip
no-input|asks nothing
no-color|not in color
progress-bar=|how progress looks, off is none
root-user-action=|what it says to root, ignore is nothing
use-pep517|builds it the new way
config-settings= C=|a setting for building it
python=|for this python
isolated|ignores variables and settings
no-warn-script-location|doesn't complain about the $PATH
format=|how it looks, like json or freeze
o outdated|only what has a newer version
l local|only what's in this environment
not-required|only what nothing else needs
exclude=|not this one
all|also pip itself
V version|which version it is
no-compile|doesn't make .pyc files
no-clean|keeps the folders it built in
src=|the folder for -e
group=|this group of dependencies from pyproject.toml
uploaded-prior-to=|nothing that's newer than this
]], subs = true, shared = true },
  ['pip install'] = { 'installs packages' },
  ['pip uninstall'] = { 'removes packages', [[
r= requirement=|what's in this file
y yes|doesn't ask
break-system-packages|also from the python of the system
root-user-action=|what it says to root, ignore is nothing
]] },
  ['pip freeze'] = { 'lists what is installed, for requirements.txt' },
  ['pip list'] = { 'lists what is installed' },
  ['pip show'] = { 'what a package says about itself', [[
f files|with its files
]], also = 'pip' },
  ['pip download'] = { 'downloads packages without installing them' },
  ['pip wheel'] = { 'builds wheels' },
  ['pip check'] = { 'whether the packages fit together' },
  uv = { 'packages for python, and python itself', [[
system|into the python of the system
python= p=|with this python
r= requirement= requirements=|what's in this file
e= editable=|from this folder, and changes there count right away
U upgrade|the newest versions
P= upgrade-package=|the newest version of this one
dev|only needed for working on it
no-dev|without what's only needed for working on it
group=|with this group
all-groups|with all groups
only-group=|only this group
extra=|with this extra
all-extras|with all extras
frozen|doesn't look at uv.lock
locked|fails if uv.lock isn't up to date
no-sync|doesn't change the environment
exact|removes everything else
inexact|leaves everything else
with=|also with this package
with-editable=|also with this folder
with-requirements=|also with what's in this file
from=|from this package
no-project|doesn't look for a project
isolated|in a fresh environment
script=|for this script with its own dependencies
m module|runs a module
env-file=|reads variables from this file
no-cache|doesn't keep what it downloads
cache-dir=|the folder for downloads
offline|only takes what was downloaded before
index-url=|from this index instead of pypi
default-index=|from this index instead of pypi
index=|also from this index
extra-index-url=|also from this index
exclude-newer=|nothing that's newer than this date
prerelease=|whether versions that aren't ready are fine
resolution=|lowest takes the oldest versions that fit
compile-bytecode|makes .pyc files right away
link-mode=|copies files or links them
no-install-project|without the project itself
no-install-workspace|without the packages of the workspace
package=|only this package
all-packages|all packages of the workspace
directory=|in this folder
project=|the project in this folder
no-build|only wheels
no-binary|no wheels
no-deps|without what it needs
break-system-packages|also into the python of the system, which can break it
target=|into this folder
o= output-file= out-dir=|writes to this file or folder
universal|for all systems
generate-hashes|with hashes
seed|with pip
clear|deletes the old environment first
wheel|only the wheel
sdist|only the source
all|everything
force|does it anyway
q quiet|says less
v verbose|says more
no-progress|without a progress bar
native-tls|trusts what the system trusts
]], subs = true, shared = true },
  ['uv pip'] = { 'like pip, but faster', nil, subs = true, shared = true, also = 'uv' },
  ['uv run'] = { 'runs something in the environment of the project', nil, wrap = 0 },
  ['uv sync'] = { 'makes the environment look like uv.lock' },
  ['uv add'] = { 'adds a package to the project' },
  ['uv lock'] = { 'writes uv.lock' },
  ['uv tool'] = { 'programs written in python', nil, subs = true, shared = true, also = 'uv' },
  ['uv venv'] = { 'makes an environment' },
  uvx = { 'runs a program from a python package', nil, also = 'uv', wrap = 0 },
  poetry = { 'packages for python', [[
no-root|without the project itself
only=|only this group
without=|without this group
with=|also with this group
no-dev|without what's only needed for working on it
sync|removes everything else
E= extras=|with this extra
all-extras|with all extras
G= group=|into this group
D dev|only needed for working on it
n no-interaction|asks nothing
no-ansi|not in color
no-cache|doesn't keep what it downloads
dry-run|only says what it would do
lock|only writes poetry.lock
f= format=|which format
o= output=|writes to this file
without-hashes|without hashes
build|builds it first
u= username=|the name
p= password=|the password
C= directory=|in this folder
q quiet|says nothing
v|says more. -vvv says everything
]], subs = true, shared = true },
  ['poetry run'] = { 'runs a command in the environment of the project', nil, wrap = 0 },
  ['apt-get'] = { 'packages for debian and ubuntu', [[
y yes assume-yes|doesn't ask
q? quiet?|says less. -qq only says errors
no-install-recommends|only what it really needs
no-install-suggests|without what it suggests
install-recommends|also what it recommends
o= option=|a setting, like Dpkg::Options::=--force-confold
f fix-broken|repairs what's missing
t= target-release=|from this release, like bookworm-backports
V verbose-versions|with versions
allow-unauthenticated|doesn't check signatures
allow-downgrades|also older versions
allow-remove-essential|even if the system needs it
allow-change-held-packages|also packages that should stay
allow-releaseinfo-change|also if the release has another name now
reinstall|again, even if it's there
only-upgrade|only if it's there already
no-upgrade|not if it's there already
d download-only|only downloads
s simulate dry-run|only says what it would do
purge|also deletes its settings
auto-remove autoremove|also what nothing needs anymore
m fix-missing ignore-missing|goes on if a file is missing
a= host-architecture=|for another processor
c= config-file=|reads this file
no-download|only takes what was downloaded before
print-uris|only prints the addresses
allow-insecure-repositories|also without a signature
error-on=|any also fails when a list can't be loaded
force-yes|does everything without asking, that's dangerous
]], subs = true, shared = true },
  ['apt-get update'] = { 'gets the newest lists of packages' },
  ['apt-get install'] = { 'installs packages' },
  ['apt-get upgrade'] = { 'updates all packages, but removes nothing' },
  ['apt-get dist-upgrade'] = { 'updates all packages, and may remove some for it' },
  ['apt-get remove'] = { 'removes packages, but keeps their settings' },
  ['apt-get purge'] = { 'removes packages and their settings' },
  ['apt-get autoremove'] = { 'removes what nothing needs anymore' },
  ['apt-get clean'] = { 'deletes downloaded packages' },
  ['apt-get build-dep'] = { 'installs what is needed to build it' },
  ['apt-get source'] = { 'gets the source' },
  ['apt-key'] = { 'trusts keys for packages, the old way', [[
keyserver=|from this server
recv-keys=|this key
]], subs = true, shared = true },
  dpkg = { 'installs .deb files', [[
i install|installs these files
r= remove=|removes a package but keeps its settings
P= purge=|removes a package and its settings
l list|lists packages
L= listfiles=|the files of a package
S= search=|which package a file belongs to
s= status=|what it knows about a package
c= contents=|what's in a .deb file
x= extract=|unpacks a .deb file
configure|finishes installing
a pending|everything that isn't finished
print-architecture|the processor, like amd64
add-architecture=|also packages for this processor
force-confold|keeps your settings
force-confdef|takes the usual answer about settings
force-all|does it anyway, that's dangerous
b= build=|makes a .deb file
get-selections|lists packages, to install the same elsewhere
compare-versions|compares two versions
]] },
  apk = { 'packages for alpine linux', [[
no-cache|doesn't keep the lists of packages
U update-cache|gets the newest lists first
update|gets the newest lists first
t= virtual=|one name for all of these, to remove them together later
X= repository=|also from this repository
u upgrade|the newest version
l latest|the newest version
allow-untrusted|doesn't check signatures
q quiet|says less
f force|does it anyway
p= root=|below this folder
initdb|starts a new list of packages
arch=|for this processor
keys-dir=|the folder with the keys
purge|also deletes its settings
rdepends r|also what needs it
v verbose|says more
s simulate|only says what it would do
]], subs = true, shared = true },
  ['apk add'] = { 'installs packages' },
  ['apk del'] = { 'removes packages' },
  ['apk update'] = { 'gets the newest lists of packages' },
  ['apk upgrade'] = { 'updates all packages' },
  yum = { 'packages for fedora, red hat and others', [[
y assumeyes|doesn't ask
q quiet|says less
v verbose|says more
enablerepo=|also from this repository
disablerepo=|not from this repository
repo=|only from this repository
nogpgcheck|doesn't check signatures
setopt= setop=|a setting, like install_weak_deps=False
nodocs|without man pages and other docs
allowerasing|may remove others for it
best|the newest version or nothing
nobest|also older versions if the newest doesn't work
skip-broken|leaves out what doesn't work
installroot=|below this folder
releasever=|as if it was this version
x= exclude=|not this one
downloadonly|only downloads
security|only security updates
refresh|gets the newest lists first
advisory=|only updates for this advisory
C cacheonly|only takes what was downloaded before
forcearch=|for another processor
showduplicates|all versions, not only the newest
arch=|only for this processor
]], subs = true, shared = true },
  ['yum install'] = { 'installs packages' },
  ['yum update'] = { 'updates all packages' },
  ['yum clean'] = { 'deletes downloaded packages and lists' },
  microdnf = { 'packages for small images of fedora and red hat', nil, subs = true, shared = true, also = 'yum' },
  rpm = { 'installs .rpm files', [[
i install|installs these files
U upgrade|installs these files, also over an older version
F freshen|only if an older version is there
e erase|removes a package
v verbose|says more
h hash|shows progress
q query|asks about packages
a all|all of them
l list|with files
f file|which package a file belongs to
p package|about a file, not an installed package
c configfiles|only settings
R requires|what it needs
V verify|whether its files changed
nodeps|even if something is missing
force|does it anyway
import|trusts this key
qf= queryformat=|how each line looks
E= eval=|what a macro is
nosignature|doesn't check the signature
replacepkgs|again, even if it's there
]] },
  pacman = { 'packages for arch linux', [[
S sync|installs packages
y refresh|with S: gets the newest lists first
u sysupgrade|with S: updates everything
s search|searches
R remove|removes packages
Q query|asks about installed packages
U upgrade|installs a file
F files|which package has a file
D database|changes what it knows about packages
T deptest|what of these is missing
V version|which version it is
noconfirm|doesn't ask
needed|not again if it's there
i info|everything about it
l list|its files
o owns|which package a file belongs to
e explicit|only what you asked for yourself
m foreign|only what isn't in the repositories
d deps|only what got installed for something else
t unrequired|only what nothing needs
n nosave|also deletes its settings
c clean cascade|with S: deletes downloads. with R: also what needs it
k check|whether all files are there
q quiet|says less
asdeps|as if it got installed for something else
asexplicit|as if you asked for it yourself
overwrite=|these files may be overwritten
w downloadonly|only downloads
noprogressbar|without a progress bar
root= r=|below this folder
config=|reads this file
-Syu|gets the newest lists and updates everything
-Syyu|gets the lists again in any case and updates everything
-Sy|gets the newest lists
-Ss|searches in the repositories
-Si|everything about a package in the repositories
-Qi|everything about an installed package
-Ql|the files of a package
-Qo|which package a file belongs to
-Qs|searches in what's installed
-Qe|what you asked for yourself
-Qm|what isn't in the repositories
-Qdt|what nothing needs anymore
-Qtdq|what nothing needs anymore, only names
-Rns|removes it with its settings and what nothing else needs
-Rs|removes it with what nothing else needs
-Scc|deletes all downloads
]] },
  brew = { 'packages for macs and linux', [[
cask casks|an app, not a program for the terminal
formula formulae|a program for the terminal
HEAD|the newest from the repository
f force|does it anyway
q quiet|says less
v verbose|says more
d debug|says even more
n dry-run|only says what it would do
g greedy|also programs that update themselves
s build-from-source|builds it here
overwrite|overwrites files that are there
ignore-dependencies|even if others need it
zap|also deletes everything it has stored
prefix?|where it is
json?|as json
versions|with versions
file=|this Brewfile
prune=|also downloads older than this many days
installed|only what's installed
tree|as a tree
require-sha|only casks with a hash
no-quarantine|macs don't ask before opening it
include-test|also what tests need
only-dependencies|only what it needs
appdir=|where programs go
fetch-HEAD|looks for newer commits
1|only names, one per line
repository?|where its files are
cache?|where downloads are
]], subs = true, shared = true },
  ['brew install'] = { 'installs something' },
  ['brew uninstall'] = { 'removes something' },
  ['brew upgrade'] = { 'updates everything, or only this' },
  ['brew update'] = { 'gets the newest lists' },
  ['brew bundle'] = { 'installs what is in the Brewfile' },
  ['brew tap'] = { 'adds a repository' },
  ['brew services'] = { 'programs that run in the background', nil, subs = true, shared = true, also = 'brew' },
  gem = { 'packages for ruby', [[
v= version=|this version
N no-document|without docs
no-doc|without docs, the old name
no-ri|without docs, the old name
no-rdoc|without docs, the old name
user-install|only for you
f force|does it anyway
i= install-dir=|into this folder
n= bindir=|where programs go
a all|all versions
x executables|also its programs
I ignore-dependencies|even if others need it
pre prerelease|also versions that aren't ready
q quiet|says less
g= file=|what's in this gemfile
source= s=|from this server
clear-sources|not from the usual servers
conservative|only if it's missing
local l|only from here
remote r|from the server
]], subs = true, shared = true },
  bundle = { 'packages of a ruby project', [[
jobs= j=|this many at the same time
retry=|tries this many times
gemfile=|this gemfile
path=|into this folder
without=|without this group
with=|also with this group
deployment|exactly what Gemfile.lock says
frozen|Gemfile.lock may not change
local|only from what's here
quiet|says less
f force|does it anyway
full-index|gets the whole list
conservative|only what's needed for it
group= g=|only this group
add-platform=|also for this system
remove-platform=|not for this system
strict|only updates that fit the gemfile
binstubs?|makes small programs in bin
standalone?|works without bundler
]], subs = true, shared = true },
  ['bundle install'] = { 'installs what is in the gemfile' },
  ['bundle exec'] = { 'runs a command with the versions of the project', nil, wrap = 0 },
  composer = { 'packages for php', [[
no-dev|without what's only needed for working on it
dev|only needed for working on it
o optimize-autoloader optimize|finds classes faster
a classmap-authoritative|only classes from the list
n no-interaction|asks nothing
no-progress|without a progress bar
prefer-dist|as zip files
prefer-source|with git
no-scripts|without the scripts
no-plugins|without plugins
ignore-platform-reqs|doesn't care which version of php it is
ignore-platform-req=|doesn't care about this
W with-all-dependencies|also what it needs
w with-dependencies|also what it needs, but not what the project asks for itself
q quiet|says nothing
d= working-dir=|in this folder
prefer-stable|rather versions that are ready
prefer-lowest|the oldest versions that fit
no-update|only writes it into composer.json
no-install|only writes composer.lock
lock|only updates the hash in composer.lock
g global|for you, not for this folder
strict|also fails for warnings
no-check-publish|also fine if it can't be published
no-audit|doesn't look for known security holes
no-autoloader|without the autoloader
v|says more. -vvv says everything
stability= s=|how ready versions have to be
dry-run|only says what it would do
]], subs = true, shared = true },
  nix = { 'builds and installs things that come out the same everywhere', [[
c command|runs this command
extra-experimental-features=|also allows features that are still being tried out
experimental-features=|allows features that are still being tried out
L print-build-logs|shows what the build prints
no-link|without the link called result
o= out-link=|another name than result
impure|may read things from outside
i ignore-environment|without the variables from here
k= keep=|with this variable from here
json|as json
print-out-paths|prints where the result is
override-input=|another version of an input
update-input=|a newer version of an input
no-write-lock-file|doesn't write flake.lock
accept-flake-config|takes the settings of the flake
show-trace|shows where an error comes from
f= file=|from this file
expr=|this expression
option=|a setting
refresh|looks for newer versions
rebuild|builds it again and compares
keep-going|goes on when something fails
max-jobs= j=|this many at the same time
raw|without quotes
apply=|puts the result through this function
profile=|into this profile
]], subs = true, shared = true },

  -- building and running code
  flutter = { 'makes apps for phones, computers and the web', [[
d= device-id=|on this device
v verbose|says more
release|for users: fast, without the tools for finding mistakes
debug|with the tools for finding mistakes
profile|for measuring how fast it is
flavor=|this variant of the app
t= target=|starts with this file
dart-define=|a value for the code
dart-define-from-file=|values for the code from this file
no-pub|doesn't get packages first
split-per-abi|one apk for each processor
target-platform=|for these processors
obfuscate|hides the names in the code
split-debug-info=|keeps the hidden names in this folder
build-name=|the version people see
build-number=|the number of the build
no-codesign|doesn't sign it, for ios
coverage|counts which lines the tests run
machine|for other programs, as json
web-port=|on this port
web-hostname=|on this address
platforms=|for these systems, like ios,android
org=|whose app it is, like com.example
template=|what to make, like app or plugin
wasm|as webassembly
no-fatal-infos|hints don't make it fail
fatal-infos|hints make it fail
fatal-warnings|warnings make it fail
]], subs = true, shared = true },
  ['flutter build'] = { 'builds the app' },
  ['flutter run'] = { 'runs the app on a device' },
  ['flutter test'] = { 'runs the tests', [[
j= concurrency=|this many at the same time
name=|only tests whose names fit this regex
plain-name=|only tests with this in their names
tags=|only tests with these tags
exclude-tags=|not the tests with these tags
r= reporter=|how it looks, like expanded or json
update-goldens|saves new pictures to compare with
]] },
  ['flutter pub'] = { 'the packages of the app', [[
major-versions|also to versions that might break something
dry-run|only says what it would do
f force|doesn't ask
delete-conflicting-outputs|deletes files that are in the way, for build_runner
json|as json
]] },
  ['flutter doctor'] = { "looks for what's missing on this computer" },
  ['flutter analyze'] = { 'looks for mistakes in the code' },
  ['flutter create'] = { 'starts a new app', [[
t= template=|what to make, like app or plugin
e empty|as little as possible
s= sample=|from this example of the docs
a= android-language=|kotlin or java
project-name=|its name
offline|without the internet
overwrite|replaces files that are there
]] },
  ['flutter clean'] = { 'deletes what it built' },
  ['flutter devices'] = { 'lists phones and other devices' },
  ['flutter upgrade'] = { 'gets the newest flutter' },
  ['flutter precache'] = { 'downloads its tools ahead' },
  ['flutter config'] = { 'changes its settings' },
  dart = { 'runs dart', [[
define=|a value for the code
D=|a value for the code
enable-asserts|with assert
fix|repairs what it can
set-exit-if-changed|fails if a file isn't formatted
o= output=|where the result goes
fatal-infos|hints make it fail
fatal-warnings|warnings make it fail
]], subs = true, shared = true },
  ['dart run'] = { 'runs a program', [[
delete-conflicting-outputs|deletes files that are in the way, for build_runner
]] },
  ['dart pub'] = { 'the packages of a project', [[
major-versions|also to versions that might break something
dry-run|only says what it would do
f force|doesn't ask
delete-conflicting-outputs|deletes files that are in the way, for build_runner
json|as json
]] },
  ['dart format'] = { 'formats code' },
  ['dart analyze'] = { 'looks for mistakes in the code' },
  ['dart compile'] = { 'makes a program out of it' },
  ['dart test'] = { 'runs the tests', [[
j= concurrency=|this many at the same time
p= platform=|where they run, like vm or chrome
n= name=|only tests whose names fit this regex
N= plain-name=|only tests with this in their names
t= tags=|only tests with these tags
x= exclude-tags=|not the tests with these tags
r= reporter=|how it looks, like expanded or json
coverage=|counts which lines run, into this folder
]] },
  ['dart fix'] = { 'repairs what the analyzer finds', [[
apply|really changes the files
dry-run|only says what it would do
]] },
  pwsh = { 'runs powershell', [[
-NoProfile -noprofile -nop|without your own settings
-NonInteractive -noninteractive -noni|never asks
-NoLogo -nologo -nol|without the lines at the start
-NoExit -noexit -noe|stays open afterwards
-File! -file! -f!|runs this script
-Command! -command! -c!|runs this command
-ExecutionPolicy= -executionpolicy= -ep= -ex= -exec=|which scripts may run. Bypass is all of them
-EncodedCommand= -encodedcommand= -enc= -e=|a command in base64
-WindowStyle= -windowstyle= -w=|its window, like Hidden
-WorkingDirectory= -wd=|in this folder
]] },
  ['pkg-config'] = { 'which flags a library needs', [[
cflags|the flags for the compiler
libs|the flags for the linker
cflags-only-I|only where the headers are
libs-only-l|only the names of the libraries
libs-only-L|only where the libraries are
static|for a program that has everything in it
modversion|the version of the library
exists|says nothing, only whether it's there
atleast-version=|only fine if it's at least this version
variable=|the value of a variable, like prefix
define-variable=|another value for a variable
list-all|every library it knows
print-errors|says what's wrong
silence-errors|doesn't say what's wrong
]] },
  ['pre-commit'] = { 'runs checks in front of each commit', [[
a all-files|on every file, not only on what changed
files=|on these files
t= hook-type=|for this moment, like commit-msg or pre-push
hook-stage=|the checks for this moment
install-hooks|downloads the checks right away
f overwrite|instead of what's there
s= source= from-ref=|what changed since this commit
o= origin= to-ref=|what changed until this commit
show-diff-on-failure|shows what a check changed
c= config=|reads this file
v verbose|says more
color=|in color or not
]], subs = true, shared = true },
  ['pre-commit run'] = { 'runs the checks now' },
  ['pre-commit install'] = { 'git runs the checks from now on' },
  ['pre-commit uninstall'] = { "git doesn't run the checks anymore" },
  ['pre-commit autoupdate'] = { 'newer versions of the checks' },
  ['pre-commit clean'] = { 'deletes downloads' },
  bats = { 'tests for shell scripts', [[
r recursive|what's in the folders too
f= filter=|only tests whose names fit this regex
filter-tags=|only tests with these tags
j= jobs=|this many at the same time
F= formatter=|how it looks, like tap or junit
t tap|as tap, lines with ok and not ok
p pretty|easy to read
T timing|with how long each one takes
x trace|prints each line it runs
c count|only how many tests there are
o= output=|writes reports into this folder
report-formatter=|how the report looks
print-output-on-failure|what a command said if the test fails
show-output-of-passing-tests|what it said if it's fine, too
verbose-run|always what a command said
no-tempdir-cleanup|keeps its files
]] },
  install_name_tool = { 'changes where a program looks for its libraries, on macs', [[
change==|a library: from this name to that one
id=|the name of the library itself
rpath==|a folder to look in: from this one to that one
add_rpath=|also looks for libraries here
delete_rpath=|doesn't look here anymore
]], one = true },
  ['xcode-select'] = { "which xcode the terminal uses", [[
p print-path|where it is
s= switch=|uses this one
install|asks to install the tools for the terminal
r reset|the usual one again
v|its version
]] },
  lldb = { 'looks into a running program', [[
p= attach-pid=|the one with this number
n= attach-name=|the one with this name
w wait-for|waits until it starts
c= core=|what was left of a crash
o= one-line=|runs this command
b batch|runs the commands and ends
s= source=|runs the commands in this file
k= one-line-on-crash=|runs this command if it crashes
f= file=|looks at this program
]] },
  make = { 'builds what the makefile says', [[
j% jobs?|this many things at the same time. without a number, as many as it can
C= directory=|in this folder
f= file= makefile=|this makefile
B always-make|everything, even if nothing changed
n just-print dry-run|only prints the commands
s silent quiet|doesn't print the commands
k keep-going|goes on when something fails
i ignore-errors|acts as if nothing fails
e environment-overrides|variables from outside count more than the makefile
q question|only whether something has to be done
t touch|only acts as if everything was built
r no-builtin-rules|without the rules make knows itself
R no-builtin-variables|without the variables make knows itself
p print-data-base|prints all rules and variables
d|says why it does what
debug?|says why it does what
l= load-average=|starts nothing new while the computer is this busy
O? output-sync?|keeps the output of each thing together
I= include-dir=|also looks for makefiles here
o= old-file=|acts as if this file was old
W= what-if=|acts as if this file was new
S no-keep-going|stops when something fails
w print-directory|says which folder it's in
no-print-directory|doesn't say which folder it's in
warn-undefined-variables|complains about variables that don't exist
trace|says why each thing gets built
v version|which version it is
]] },
  gcc = { 'compiles c and c++', [[
o=|writes to this file
c|only compiles, without linking
S|only up to assembly
E|only up to the preprocessor
g|with infos for a debugger
g3|with infos for a debugger, macros too
g0|without infos for a debugger
ggdb|with infos for gdb
gdwarf-4 gdwarf-5|which format the infos for a debugger have
O0|no optimizing
O1 O|optimizes a little
O2|optimizes
O3|optimizes more, also what makes it larger
Os|as small as possible
Oz|even smaller
Og|optimizes only what doesn't get in the way of a debugger
Ofast|optimizes even where math isn't exact anymore
Wall|the usual warnings
Wextra W|more warnings
Wpedantic pedantic|warns about everything that isn't in the standard
Werror|warnings are errors
Weverything|all warnings there are (clang)
w|no warnings
Wshadow|warns if a name hides another one
Wconversion|warns if a number may lose something
Wsign-conversion|warns if a number may lose its sign
Wsign-compare|warns if signed and unsigned numbers get compared
Wformat=2|warns about more mistakes in printf
Wformat-security|warns if printf gets a text from outside as its format
Wstrict-prototypes|warns about functions without argument types
Wmissing-prototypes|warns about functions that weren't declared before
Wold-style-cast|warns about casts like in c
Wold-style-definition|warns about functions written the way of the 1970s
Wcast-align|warns if a cast needs better aligned memory
Wcast-qual|warns if a cast removes const
Wundef|warns if an #if uses a name that doesn't exist
Wnull-dereference|warns about null pointers that get used
Wdouble-promotion|warns if a float turns into a double
Wfloat-equal|warns if floats get compared with ==
Wimplicit-fallthrough|warns if a case runs into the next one
Wuninitialized|warns about variables without a value
Wunused|warns about what nobody uses
Wvla|warns about arrays whose size isn't fixed
Wwrite-strings|warns if a string literal could be changed
Wredundant-decls|warns if something is declared twice
Wpointer-arith|warns about math with void pointers
Wdeclaration-after-statement|warns about variables in the middle of code
Wnon-virtual-dtor|warns about classes without a virtual destructor
Woverloaded-virtual|warns if a function hides a virtual one
Weffc++|warns about what the book effective c++ says
Wno-unused-parameter|no warnings about arguments nobody uses
Wno-unused-variable|no warnings about variables nobody uses
Wno-unused-function|no warnings about functions nobody uses
Wno-deprecated-declarations|no warnings about old functions
Wno-missing-field-initializers|no warnings about fields without a value
Wno-sign-compare|no warnings if signed and unsigned numbers get compared
Wno-unused-result|no warnings if a result gets thrown away
fPIC|works at any address, for shared libraries
fpic|works at any address, for small shared libraries
fPIE fpie|works at any address, for programs
pie|a program that works at any address
no-pie|a program with fixed addresses
fno-pie fno-PIE fno-pic|with fixed addresses
shared|a shared library
static|with all libraries in it
static-libgcc|with gcc's own library in it
static-libstdc++|with the c++ library in it
rdynamic|a program shows its functions to libraries, also for stack traces
I=|also looks for headers here
isystem=|also looks for headers here, without warnings about them
iquote=|also looks here for headers in quotes
include=|puts this header in front
L=|also looks for libraries here
l=|links this library, like -lm for math
lm|the math library
lpthread|the library for threads
ldl|the library for loading libraries
lc|the c library
lstdc++|the c++ library
D=|defines a macro
U=|removes a macro
pthread|with threads
std=|which version of c or c++, like c11 or c++20
ansi|c from 1990
x=|which language it is
march=native|for exactly this processor, it may not run on others
march=|for processors from this one on
mtune=|fastest on this processor, but runs on others too
mcpu=|for this processor
m32|32 bits
m64|64 bits
mavx2|may use avx2
mavx|may use avx
msse4.2|may use sse 4.2
msse2|may use sse2
mfma|may use fma
mfpu=|which part does math with floats
mfloat-abi=|how floats get passed to functions
mthumb|short arm instructions
arch=|for this processor (macs)
target=|for this system (clang)
flto|optimizes across files while linking
flto=thin|optimizes across files while linking, faster
flto=auto|optimizes across files while linking, on all processors
fno-lto|doesn't optimize across files
fsanitize=address|stops at mistakes with memory
fsanitize=undefined|says when something has no defined result
fsanitize=thread|says when threads get in each other's way
fsanitize=memory|says when memory without a value gets used (clang)
fsanitize=leak|says when memory never gets freed
fsanitize=fuzzer|for fuzzing with libfuzzer (clang)
fno-omit-frame-pointer|keeps what stack traces need
fomit-frame-pointer|one more register, but worse stack traces
fstack-protector-strong|notices when the stack gets overwritten, in most functions
fstack-protector|notices when the stack gets overwritten, in some functions
fstack-protector-all|notices when the stack gets overwritten, in every function
fno-stack-protector|doesn't notice when the stack gets overwritten
fstack-clash-protection|touches every page of a large stack
fcf-protection|checks where jumps land, on intel
mbranch-protection=standard|checks where jumps land, on arm
D_FORTIFY_SOURCE=2|checks sizes in functions like memcpy
D_FORTIFY_SOURCE=3|checks sizes in functions like memcpy, more of them
D_GNU_SOURCE|everything that linux and glibc have
D_FILE_OFFSET_BITS=64|files over 2 gb, also with 32 bits
D_POSIX_C_SOURCE=|functions from this version of posix
D_DEFAULT_SOURCE|the usual functions, even with -std=c11
DNDEBUG|without assert
D_REENTRANT|for threads
fno-exceptions|without exceptions
fexceptions|with exceptions
fno-rtti|without typeid and dynamic_cast
fvisibility=hidden|functions can't be seen from outside unless they say so
fvisibility-inlines-hidden|inline functions can't be seen from outside
ffunction-sections|every function by itself, so that unused ones can go
fdata-sections|every variable by itself, so that unused ones can go
fno-strict-aliasing|memory may be read as another type
fstrict-aliasing|memory is never read as another type
fno-strict-overflow|signed numbers wrap around
fwrapv|signed numbers wrap around when they get too large
ftrapv|stops when a signed number gets too large
ffast-math|faster math that isn't exact
fno-math-errno|math functions don't set errno
funroll-loops|writes loops out
ftree-vectorize|does several numbers at once
fno-plt|calls libraries more directly
fno-semantic-interposition|nobody replaces the library's functions from outside
fno-common|the same variable in two files is an error
fcommon|the same variable in two files is one
ffreestanding|there is no system below it
fno-builtin|doesn't replace functions like memcpy
nostdlib|without the c library and startup files
nostdinc|without the usual headers
nostartfiles|without startup files
nodefaultlibs|without the usual libraries
fcoverage-mapping|for clang's coverage
fprofile-instr-generate|for clang's coverage
fprofile-arcs|counts what runs
ftest-coverage|counts what runs, for gcov
coverage|counts what runs, for gcov
fprofile-generate|measures what runs often
fprofile-use|optimizes what runs often
fdiagnostics-color=always|messages in color
fdiagnostics-color=auto|messages in color, if it's a terminal
fcolor-diagnostics|messages in color (clang)
ftemplate-depth=|how deep templates may go
fconcepts|with concepts
fmodules|with modules
fopenmp|with openmp
fno-inline|doesn't put functions into others
finline-functions|puts small functions into others
fmax-errors=|stops after this many errors
fsyntax-only|only checks, writes nothing
fms-extensions|like microsoft's compiler does it
fsigned-char|char can be negative
funsigned-char|char can't be negative
fshort-enums|enums as small as possible
fpermissive|some errors are only warnings
fblocks|with apple's blocks
fobjc-arc|objective-c frees memory by itself
fembed-bitcode|with bitcode in it
stdlib=libc++|with clang's c++ library
stdlib=libstdc++|with gcc's c++ library
isysroot=|system headers and libraries from here
sysroot=|system headers and libraries from here
mmacosx-version-min=|runs from this macos on
miphoneos-version-min=|runs from this ios on
framework=|with this framework (macs)
F=|also looks for frameworks here (macs)
dynamiclib|a shared library (macs)
bundle|a plugin (macs)
undefined=|what happens with missing names (macs)
install_name=|the name programs find the library by (macs)
MMD|writes which headers a file needs, for make
MD|writes which headers a file needs, for make, system headers too
MP|make doesn't stop when a header is gone
MF=|the file for what -MMD writes
MT=|the name of the target in what -MMD writes
M|prints which headers a file needs
MM|prints which headers a file needs, without system headers
pipe|without temporary files
s|without names in the program
v|says what it does
save-temps|keeps the files in between
P|without line numbers, with -E
dM|with -E: prints all macros
dumpversion|only its version
dumpmachine|only what system it's for
print-file-name=|where this library is
Wl,-rpath,*|programs look for libraries here
Wl,--gc-sections|leaves out what nobody uses
Wl,--as-needed|only links libraries that are used
Wl,--no-as-needed|also links libraries that nobody uses
Wl,--no-undefined|missing names are errors
Wl,--whole-archive|everything from the next libraries
Wl,--no-whole-archive|only what's needed from the next libraries
Wl,-z,relro|parts of memory can't be written after the start
Wl,-z,now|finds all functions at the start
Wl,-z,noexecstack|nothing on the stack can run
Wl,-z,defs|missing names are errors
Wl,--export-dynamic|a program shows its functions to libraries
Wl,-soname,*|the name programs find the library by
Wl,-Bsymbolic|the library uses its own functions first
Wl,-Bstatic|the next libraries go into the program
Wl,-Bdynamic|the next libraries stay outside
Wl,--build-id=none|without an id
Wl,-s|without names in the program
Wl,--strip-all|without names in the program
Wl,--start-group|the next libraries need each other
Wl,--end-group|the end of --start-group
Wl,-O1|optimizes while linking
Wl,-dead_strip|leaves out what nobody uses (macs)
Wl,-headerpad_max_install_names|space for longer names later (macs)
Wl,-Map=|writes what went where to this file
fuse-ld=lld|links with lld
fuse-ld=mold|links with mold
fuse-ld=gold|links with gold
fuse-ld=|links with this linker
T=|this linker script
g1|with a few infos for a debugger
Werror=*|this warning is an error
Wno-*|not this warning
W*|this warning too
Wl,*|something for the linker
Wa,*|something for the assembler
Wp,*|something for the preprocessor
fno-*|without this
msse3|may use sse 3
mssse3|may use ssse3
msse4.1|may use sse 4.1
mavx512f|may use avx-512
maes|may use the processor's aes
]], one = true },
  ld = { 'links programs', [[
o=|writes to this file
r|puts files together to link them later
T= script=|this linker script
L=|also looks for libraries here
l=|links this library
e= entry=|where the program starts
shared|a shared library
static|with all libraries in it
s strip-all|without names in the program
S strip-debug|without infos for a debugger
gc-sections|leaves out what nobody uses
m=|for this system, like elf_x86_64
Ttext=|the address of the code
nostdlib|only libraries from -L
rpath=|programs look for libraries here
no-undefined|missing names are errors
z=|more settings, like noexecstack
M print-map|prints what went where
Map=|writes what went where to this file
b=|the format of the input, like binary
]], one = true },
  ar = { 'puts object files into a library', [[
r|adds or replaces files
c|says nothing if the library is new
s|with an index
u|only if they're newer
t|lists the files
x|gets the files out
d|deletes files
q|adds files without looking
v|says what it does
D|the same input always gives the same library
T|only the names, the files stay where they are
]], bare = '%a' },
  strip = { 'removes names and debugging infos from programs', [[
s strip-all|everything that isn't needed
g d S strip-debug|only infos for a debugger
x|names that only count inside of a file
X|names that the compiler made up
o=|writes to this file
strip-unneeded|everything that linking doesn't need
R= remove-section=|this section
K= keep-symbol=|not this name
p preserve-dates|the date stays
u r|not names that it needs from outside (macs)
]] },
  objdump = { "shows what's in a program", [[
d disassemble|the code as assembly
D disassemble-all|everything as assembly
S source|with the source
t syms|the names
T dynamic-syms|the names for shared libraries
x all-headers|all headers
h section-headers|the sections
p private-headers|headers of this format, also which libraries it needs
f file-headers|the first header
r reloc|what linking has to fill in
s full-contents|the bytes
j= section=|only this section
M= disassembler-options=|how assembly looks, like intel
C demangle?|c++ names the way people write them
l line-numbers|with files and lines
no-show-raw-insn|without the bytes
b= target=|the format, like binary
m= architecture=|for this processor
]] },
  nm = { 'lists the names in a program', [[
g extern-only|only the ones others can see
D dynamic|the names for shared libraries
C demangle?|c++ names the way people write them
u undefined-only|only what's missing
U defined-only|only what's there
n numeric-sort|by address
S print-size|with sizes
A print-file-name|with the file in front
a debug-syms|also those for a debugger
P|the same format everywhere
j|only names (macs)
]] },
  readelf = { "shows what's in a linux program", [[
h file-header|the first header
l program-headers|what gets loaded where
S section-headers|the sections
s syms|the names
d dynamic|which libraries it needs and more
a all|everything
r relocs|what gets filled in at the start
n notes|notes, like its id
W wide|long lines
x= hex-dump=|the bytes of this section
p= string-dump=|the texts in this section
V version-info|which versions of libraries it needs
A arch-specific|more about the processor
]] },
  cmake = { 'gets c and c++ projects ready to build', [[
B=|the folder for the build
S=|the folder with CMakeLists.txt
G=|for which tool, like Ninja
D=|a setting, like CMAKE_BUILD_TYPE=Release
U=|forgets a setting
A=|for which processor, in visual studio
T=|which tools, or for ctest: what to do
C=|settings from this file first
build=|builds what's in this folder
t= target=|only builds this
config=|which sort, like Release
j% parallel?|this many things at the same time
clean-first|deletes the old build first
install=|installs what's in this folder
prefix=|installs it here
component=|only installs this part
strip|without names in the programs
v verbose|prints the commands
preset=|settings from CMakePresets.json
list-presets?|lists the presets
fresh|forgets everything from before
E=|a small command that works everywhere, like copy
P=|runs this script
L|lists the settings
-LA|lists all settings
-LAH|lists all settings with their help
N|changes nothing
-Wdev|warnings for the people who wrote the project
-Wno-dev|no warnings for the people who wrote the project
-Wno-deprecated|no warnings about old things
-Werror=dev|warnings for the people who wrote it are errors
warn-uninitialized|warns about variables without a value
debug-output|says a lot
trace|prints every line it runs
log-level=|how much it says
graphviz=|draws what needs what into this file
toolchain=|settings for another system
workflow|several steps from the presets
version|which version it is
-DCMAKE_BUILD_TYPE=Release|fast, without infos for a debugger
-DCMAKE_BUILD_TYPE=Debug|with infos for a debugger, without optimizing
-DCMAKE_BUILD_TYPE=RelWithDebInfo|fast, with infos for a debugger
-DCMAKE_BUILD_TYPE=MinSizeRel|as small as possible
-DCMAKE_INSTALL_PREFIX=|where it gets installed
-DCMAKE_PREFIX_PATH=|also looks for libraries here
-DCMAKE_C_COMPILER=|this c compiler
-DCMAKE_CXX_COMPILER=|this c++ compiler
-DCMAKE_C_FLAGS=|flags for c
-DCMAKE_CXX_FLAGS=|flags for c++
-DCMAKE_CXX_STANDARD=|which version of c++
-DCMAKE_TOOLCHAIN_FILE=|settings for another system
-DCMAKE_EXPORT_COMPILE_COMMANDS=ON|writes compile_commands.json, for editors
-DBUILD_SHARED_LIBS=ON|shared libraries
-DBUILD_SHARED_LIBS=OFF|static libraries
-DBUILD_TESTING=OFF|without tests
-DBUILD_TESTING=ON|with tests
-DCMAKE_OSX_ARCHITECTURES=|for these processors (macs)
-DCMAKE_OSX_DEPLOYMENT_TARGET=|runs from this macos on
-DCMAKE_POSITION_INDEPENDENT_CODE=ON|works at any address, like -fPIC
-DCMAKE_VERBOSE_MAKEFILE=ON|prints the commands
-DCMAKE_C_COMPILER_LAUNCHER=|runs the compiler through this, like ccache
-DCMAKE_CXX_COMPILER_LAUNCHER=|runs the compiler through this, like ccache
-DCMAKE_MAKE_PROGRAM=|this make or ninja
-DCMAKE_SYSTEM_NAME=|for this system
]] },
  ctest = { 'runs the tests of a cmake project', [[
output-on-failure|shows what a test printed if it failed
V verbose|shows what tests print
-VV extra-verbose|shows even more
R= tests-regex=|only tests with this in their name
E= exclude-regex=|not tests with this in their name
L= label-regex=|only tests with this label
-LE= label-exclude=|not tests with this label
j% parallel?|this many at the same time
test-dir=|the folder of the build
C= build-config=|which sort, like Release
timeout=|gives up on a test after this many seconds
rerun-failed|only those that failed last time
N show-only?|only lists them
repeat=|more than once, like until-pass:3
stop-on-failure|stops at the first that fails
schedule-random|in random order
no-tests=error|fails if there are no tests
S=|runs this script
D=|sends the results to a dashboard
T=|only this step
preset=|settings from CMakePresets.json
output-junit=|writes the results as junit xml
Q quiet|prints nothing
F|goes on where it stopped
I=|only these numbers
]] },
  ninja = { 'builds, faster than make', [[
C=|in this folder
j=|this many things at the same time
k=|goes on until this many things failed, 0 is always
v verbose|prints the commands
n|only says what it would do
f=|this file instead of build.ninja
t=|a small tool, like clean or compdb
d=|says more, like explain
l=|starts nothing new while the computer is this busy
w=|warnings
quiet|says less
version|which version it is
]] },
  meson = { 'gets projects ready to build', [[
buildtype=|which sort, like release
prefix=|where it gets installed
D=|a setting
reconfigure|again, with the same settings
wipe|deletes the old build first
default-library=|shared, static or both
cross-file=|settings for another system
native-file=|settings for this system
C=|in this folder
j=|this many things at the same time
v verbose|says more
print-errorlogs|shows what a test printed if it failed
suite=|only these tests
destdir=|installs it below this folder
no-rebuild|doesn't build again
b=|another base setting, like lto=true
strip|without names in the programs
wrap-mode=|whether it may download what's missing
auto-features=|features that nobody asked for
libdir=|where libraries go
warnlevel=|how many warnings
optimization=|like -O
debug|with infos for a debugger
]], subs = true, shared = true },
  configure = { 'finds out what the system has before building', [[
prefix=|where it gets installed
exec-prefix=|where programs get installed
bindir=|where commands go
sbindir=|where commands for root go
libdir=|where libraries go
includedir=|where headers go
sysconfdir=|where settings go
localstatedir=|where changing data goes
mandir=|where man pages go
datadir=|where shared data goes
host=|the system it will run on
build=|the system that builds it
target=|the system it makes code for
enable-static|with a static library
disable-static|without a static library
enable-shared|with a shared library
disable-shared|without a shared library
disable-dependency-tracking|builds faster the first time
enable-silent-rules|prints less
disable-silent-rules|prints the commands
enable-debug|with infos for a debugger
disable-debug|without infos for a debugger
disable-nls|only in english
disable-docs|without docs
disable-werror|warnings aren't errors
srcdir=|where the source is
with-sysroot?|system headers and libraries from here
q quiet silent|prints less
C config-cache|remembers what it found out
help|which settings there are
with-*|with this
without-*|without this
enable-*|turns this on
disable-*|turns this off
]] },
  python = { 'runs python', [[
c!|runs this code
m=|runs a module, like pip or venv
V version|which version it is
v|says what it imports
u|prints everything right away
O|without assert
-OO|without assert and docstrings
B|doesn't write .pyc files
I|on its own: ignores variables, your packages and this folder
E|ignores variables like PYTHONPATH
s|without the packages in your home folder
S|without site-packages
P|doesn't look for modules in this folder
i|stays open after the script
q|doesn't say hello
W=|what happens with warnings, like error or ignore
X=|a setting, like dev or utf8
b|warns if bytes and text get compared
bb|fails if bytes and text get compared
d|says what the parser does
R|text gets another hash every time, that's how it is anyway
x|skips the first line
]], stop = true },
  ['python -m venv'] = { 'makes an environment', [[
system-site-packages|with the packages of the system
without-pip|without pip
upgrade|for this version of python now
upgrade-deps|with the newest pip
clear|deletes the old one first
prompt=|the name in front of the prompt
symlinks|links python
copies|copies python
]] },
  ['python -m http.server'] = { 'a small web server for this folder', [[
b= bind=|listens on this address
d= directory=|this folder
cgi|runs programs too
p= protocol=|which version of http
]] },
  ['python -m unittest'] = { 'runs tests', [[
v verbose|the name of every test
f failfast|stops at the first that fails
k=|only tests with this in their name
b buffer|only shows what tests print if they fail
s= start-directory=|looks in this folder
p= pattern=|only files like this
t= top-level-directory=|the top of the project
locals|with the variables
]] },
  ['python -m json.tool'] = { 'makes json easy to read', [[
sort-keys|sorted by name
indent=|this many spaces
compact|without spaces
no-ensure-ascii|keeps letters like é
json-lines|one json per line
tab|with tabs
]] },
  pytest = { 'runs tests written in python', [[
v verbose|the name of every test
-vv|everything about differences
q quiet|says less
s|shows what tests print
x exitfirst|stops at the first that fails
maxfail=|stops after this many failures
k=|only tests with this in their name
m=|only tests with this mark
lf last-failed|only those that failed last time
ff failed-first|those that failed last time come first
nf new-first|new files first
sw stepwise|goes on where it failed last time
n= numprocesses=|this many at the same time (xdist)
dist=|how tests get split up (xdist)
cov?|says which lines were tested (pytest-cov)
cov-report=|how that looks, like html
cov-fail-under=|fails below this many percent
cov-branch|every way through an if counts
cov-append|adds to what was there
no-cov|doesn't count tested lines
tb=|how errors look, like short
r=|a list at the end, like -ra for everything but passed
-rs|lists skipped tests at the end
-ra|lists everything but passed tests at the end
-rA|lists all tests at the end
l showlocals|with the variables
p=|loads this plugin, or not, like -p no:warnings
W= pythonwarnings=|what happens with warnings
o= override-ini=|a setting
c= config-file=|reads this file
rootdir=|the top of the project
ignore=|not this folder or file
ignore-glob=|not files like this
deselect=|not this test
durations=|the slowest ones at the end
collect-only co|only lists the tests
fixtures|lists the fixtures
setup-show|says when fixtures start and end
pdb|opens the debugger when a test fails
trace|opens the debugger at the start of each test
junitxml= junit-xml=|writes the results as junit xml
capture=|no shows what tests print
color=|yes, no or auto
strict-markers|unknown marks are errors
strict-config|mistakes in the settings are errors
import-mode=|how tests get imported
basetemp=|the folder for temporary files
cache-clear|forgets everything from before
timeout=|gives up on a test after this many seconds (pytest-timeout)
reruns=|tries failed tests this many times again (rerunfailures)
benchmark-only|only benchmarks (pytest-benchmark)
asyncio-mode=|which async tests run (pytest-asyncio)
snapshot-update|writes new snapshots (syrupy)
no-header|without the first lines
no-summary|without the list at the end
disable-warnings disable-pytest-warnings|without the list of warnings
runslow|also slow tests, if the project has that
doctest-modules|also examples in docstrings
]] },
  ruff = { 'checks and formats python', [[
fix|repairs what it can
unsafe-fixes|also repairs what may change what the code does
fix-only|only repairs, without a list
no-fix|only looks
diff|shows what would change
check|only looks if files are formatted
select=|only these rules
ignore=|without these rules
extend-select=|also these rules
extend-ignore=|also without these rules
output-format=|how it looks, like github
exit-zero|never fails
exit-non-zero-on-fix|fails if it repaired something
watch w|again when files change
line-length=|how long lines may be
target-version=|for this version of python
config=|a setting or a file
no-cache n|forgets everything from before
preview|also what's still being tried out
statistics|how often each rule fits
show-fixes|lists what it repaired
add-noqa|writes noqa after everything it finds
exclude=|not these files
force-exclude|leaves files out even if they're named here
isolated|without settings
q quiet|says less
stdin-filename=|the name for what comes from the input
]], subs = true, shared = true },
  node = { 'runs javascript', [[
e= eval=|runs this code
p= print=|runs this code and prints the result
-pe=|runs this code and prints the result
c check|only checks if it's written right
r= require=|loads this file first
import=|loads this module first
i interactive|stays open
v version|which version it is
test|runs tests
test-only|only tests that say only
test-name-pattern=|only tests with this name
test-reporter=|how results look, like spec
test-concurrency=|this many files at the same time
test-timeout=|gives up on a test after this many milliseconds
test-coverage-lines=|fails below this many percent
experimental-test-coverage|says which lines were tested
watch|starts again when files change
watch-path=|also watches this folder
run=|runs a script from package.json
env-file=|reads variables from this file
env-file-if-exists=|reads variables from this file, if it's there
input-type=|module or commonjs, for -e
max-old-space-size=|at most this much memory, in MiB
max-semi-space-size=|space for new things in memory, in MiB
max-http-header-size=|how large http headers may be
expose-gc|code can call gc()
trace-warnings|shows where warnings come from
trace-deprecation|shows where warnings about old things come from
trace-uncaught|shows where errors get thrown
no-warnings|no warnings
no-deprecation|no warnings about old things
throw-deprecation|old things are errors
unhandled-rejections=|what happens when nobody catches an error in a promise
inspect?|a debugger can connect
inspect-brk?|waits at the first line for a debugger
prof|measures what takes how long
cpu-prof|writes what takes how long to a file
heap-prof|writes what takes memory to a file
heapsnapshot-signal=|writes what's in memory when this signal comes
experimental-strip-types|runs typescript
experimental-transform-types|runs typescript, also enums
no-experimental-strip-types|doesn't run typescript
experimental-vm-modules|import inside of the vm module, jest needs it
experimental-modules|import, in old versions
experimental-specifier-resolution=|import without file endings, in old versions
experimental-loader= loader=|changes how import finds files
experimental-sqlite|with node:sqlite
experimental-permission permission|only what's allowed
allow-fs-read=|may read here
allow-fs-write=|may write here
allow-child-process|may start programs
openssl-legacy-provider|old encryption works again, webpack 4 needs it
use-openssl-ca|trusts what openssl trusts
use-system-ca|trusts what the system trusts
tls-min-v1.0|tls 1.0 works again
dns-result-order=|ipv4first tries ipv4 first
enable-source-maps|errors point to the original files
stack-trace-limit=|how many lines errors have
stack-size=|how deep functions can call each other
preserve-symlinks|a link is its own file
conditions= C=|which exports of packages count
title=|its name in the list of processes
abort-on-uncaught-exception|leaves a core dump
jitless|without compiling
frozen-intrinsics|nobody can change things like Array
disallow-code-generation-from-strings|without eval
harmony|language features that are still being tried out
build-sea=|makes one program out of it
experimental-sea-config=|makes one program out of it
]], stop = true },
  deno = { 'runs javascript and typescript', [[
A allow-all|may do everything
allow-net? N?|may use the network
allow-read? R?|may read files
allow-write? W?|may write files
allow-env? E?|may read variables
allow-run?|may start programs
allow-ffi?|may load libraries
allow-sys? S?|may ask about the system
allow-import? I?|may load code from other sites
deny-net?|may not use the network
deny-read?|may not read files
deny-write?|may not write files
no-prompt|doesn't ask, it's simply not allowed
watch?|starts again when files change
no-check?|doesn't check types
check?|checks types
c= config=|reads this file
no-config|without settings
import-map=|which name leads where
lock=|this lock file
no-lock|without a lock file
frozen?|the lock file may not change
r reload?|downloads everything again
cached-only|only takes what was downloaded before
no-remote|nothing from other sites
unstable-kv|with the database that's still being tried out
env-file?|reads variables from this file
o= output=|writes to this file
target=|for this system
coverage?|says which lines were tested
filter=|only tests with this name
fail-fast?|stops at the first that fails
parallel|several at the same time
q quiet|says less
fix|repairs what it can
ext=|which sort of file it is
location=|the address it thinks it has
v8-flags=|settings for the engine
inspect?|a debugger can connect
g global|for the whole computer
n= name=|its name
f force|does it anyway
no-npm|without packages from npm
node-modules-dir?|with a node_modules folder
]], subs = true, shared = true },
  tsc = { 'checks typescript and turns it into javascript', [[
p= project=|this tsconfig.json
b build|also the projects it needs
w watch|again when files change
noEmit|only checks, writes nothing
emitDeclarationOnly|only writes .d.ts files
declaration d|also writes .d.ts files
declarationMap|editors find the original files
sourceMap|with source maps
outDir=|writes to this folder
outFile=|writes everything into one file
rootDir=|the top of the source
target= t=|for this version of javascript
module= m=|how modules look, like esnext
moduleResolution=|how import finds files
lib=|which functions there are, like dom
strict|as strict as possible
noImplicitAny|everything needs a type
strictNullChecks|null and undefined count as their own types
skipLibCheck|doesn't check .d.ts files
esModuleInterop|import works for older modules
allowJs|javascript files too
checkJs|checks javascript files too
jsx=|what happens with jsx
incremental i|remembers what it checked
tsBuildInfoFile=|where it remembers that
force f|builds everything again
clean|deletes what it built
verbose|says more
init|makes a tsconfig.json
pretty|in color
showConfig|prints the settings
listFiles|lists all files
listFilesOnly|only lists the files
explainFiles|says why each file is part of it
traceResolution|says how import finds files
extendedDiagnostics|how long everything took
diagnostics|how long it took
generateTrace=|writes what takes how long into this folder
noErrorTruncation|shows errors in full
preserveWatchOutput|doesn't clear the screen
removeComments|without comments
resolveJsonModule|json files can be imported
isolatedModules|every file by itself
types=|only these types from packages
]] },
  eslint = { 'finds problems in javascript', [[
fix|repairs what it can
fix-dry-run|says what it would repair
ext=|which files, like .js,.ts
c= config=|reads this file
no-eslintrc|without the settings in folders
no-config-lookup|doesn't look for settings
max-warnings=|fails if there are more warnings than this
quiet|only errors, no warnings
cache|only checks changed files
cache-location=|where it remembers that
cache-strategy=|content or metadata
f= format=|how it looks
o= output-file=|writes to this file
rule=|a rule, like 'semi: error'
ignore-path=|which files to leave out, from this file
ignore-pattern=|leaves these out
no-ignore|leaves nothing out
no-error-on-unmatched-pattern|also fine if there are no files
report-unused-disable-directives|complains about eslint-disable comments nobody needs
no-inline-config|ignores comments like eslint-disable
stdin|reads from the input
stdin-filename=|the name for what comes from the input
print-config=|the settings for this file
debug|says a lot
init|asks questions and writes the settings
plugin=|with this plugin
env=|what's there, like browser
parser=|this parser
concurrency=|this many at the same time
]] },
  prettier = { 'formats code', [[
w write|changes the files
c check|only looks if files are formatted
l list-different|only lists files that aren't formatted
u ignore-unknown|leaves out files it doesn't know
config=|reads this file
no-config|without settings
ignore-path=|which files to leave out, from this file
log-level= loglevel=|how much it says
no-error-on-unmatched-pattern|also fine if there are no files
cache|only checks changed files
plugin=|with this plugin
stdin-filepath=|the name for what comes from the input
print-width=|how long lines may be
tab-width=|how many spaces
use-tabs|tabs instead of spaces
single-quote|' instead of "
no-semi|without ; where it works
trailing-comma=|a comma after the last thing: all, es5 or none
prose-wrap=|breaks long lines in text: always, never or preserve
parser=|which language it is
end-of-line=|lf or crlf
]] },
  jest = { 'runs tests written in javascript', [[
watch|again when files change
watchAll|all tests again when files change
coverage collectCoverage|says which lines were tested
ci|doesn't write new snapshots
u updateSnapshot|writes new snapshots
t= testNamePattern=|only tests with this name
testPathPattern= testPathPatterns=|only files with this in their name
i runInBand|one after the other
w= maxWorkers=|this many at the same time
bail b|stops at the first that fails
verbose|the name of every test
silent|doesn't show what tests print
passWithNoTests|also fine if there are no tests
detectOpenHandles|looks for what keeps it from ending
forceExit|ends in any case
no-cache|forgets everything from before
clearCache|deletes what it remembers
config= c=|reads this file
o onlyChanged|only tests for changed files
changedSince=|only tests for what changed since this commit
findRelatedTests|only tests that use these files
runTestsByPath|exactly these files
testTimeout=|gives up on a test after this many milliseconds
env=|jsdom or node
logHeapUsage|with the memory it takes
json|as json
outputFile=|writes to this file
listTests|only lists the files
shard=|only a part, like 1/3
reporters=|how results look
selectProjects=|only these projects
randomize|in random order
expand e|shows the whole difference
]] },
  vitest = { 'runs tests written in javascript', [[
run|only once
w watch|again when files change
coverage?|says which lines were tested
u update|writes new snapshots
t= testNamePattern=|only tests with this name
ui?|with a page in the browser
reporter=|how results look
outputFile=|writes to this file
bail=|stops after this many failures
c= config=|reads this file
r= root=|the top of the project
environment=|jsdom, happy-dom or node
globals|without importing describe and it
passWithNoTests|also fine if there are no tests
no-file-parallelism|one file after the other
maxWorkers=|this many at the same time
testTimeout=|gives up on a test after this many milliseconds
retry=|tries failed tests this many times again
project=|only this project
changed?|only tests for changed files
shard=|only a part, like 1/3
typecheck?|checks types too
silent?|doesn't show what tests print
browser=|in this browser
no-isolate|all files share one environment
pool=|threads or forks
inspect-brk?|waits at the first line for a debugger
]], subs = true, shared = true },
  playwright = { 'tests in a browser', [[
headed|you can watch the browser
debug|step by step
ui|with a window for picking tests
project=|only this project, like chromium
g= grep=|only tests with this name
grep-invert=|not tests with this name
workers= j=|this many at the same time
retries=|tries failed tests this many times again
reporter=|how results look
trace=|records what happened: on, off or retain-on-failure
u update-snapshots?|writes new snapshots
with-deps|also what the browsers need from the system
c= config=|reads this file
max-failures=|stops after this many failures
x|stops at the first that fails
last-failed|only those that failed last time
only-changed?|only tests for changed files
repeat-each=|runs each test this many times
shard=|only a part, like 1/3
timeout=|gives up on a test after this many milliseconds
output=|the folder for results
list|only lists the tests
fully-parallel|all tests at the same time
forbid-only|fails if a test says only
pass-with-no-tests|also fine if there are no tests
quiet|doesn't show what tests print
force|installs again
only-shell|only the browser without a window
no-shell|without the browser that has no window
]], subs = true, shared = true },
  go = { 'builds go', [[
C=|in this folder
o=|writes to this file
v|prints the names of packages
x|prints the commands
n|only prints the commands
a|builds everything again
race|says when goroutines get in each other's way
trimpath|without the names of folders on this computer
ldflags=|flags for the linker, like -s -w for a smaller program
gcflags=|flags for the compiler, like all=-N -l for a debugger
asmflags=|flags for the assembler
tags=|with these build tags
mod=|vendor, readonly or mod
modfile=|this file instead of go.mod
buildmode=|which sort, like c-shared
buildvcs=|whether the commit is written into the program
p=|this many things at the same time
work|keeps the temporary folder
run=|only tests with this name
skip=|not tests with this name
bench=|also benchmarks with this name, . is all
benchmem|how much memory benchmarks take
benchtime=|how long each benchmark runs, like 5s or 100x
count=|this many times. 1 also ignores remembered results
timeout=|gives up after this long
short|only the short tests
failfast|stops at the first that fails
parallel=|this many tests at the same time
cpu=|with this many processors
cover|says how much was tested
coverprofile=|writes which lines were tested to this file
covermode=|how it counts: set, count or atomic
coverpkg=|also counts these packages
cpuprofile=|writes what takes how long to this file
memprofile=|writes what takes memory to this file
blockprofile=|writes where goroutines wait to this file
mutexprofile=|writes where locks wait to this file
trace=|writes everything that happens to this file
shuffle=|in random order: on or off
json|as json
list=|only lists the tests
fuzz=|tries random input for this test
fuzztime=|for this long
exec=|runs the program through this
vet=|which checks to run first, off is none
u|the newest versions
t|also what the tests need
d|only downloads, doesn't build
m|modules instead of packages
f=|how each line looks
e|goes on with broken packages
deps|also everything it needs
versions|which versions there are
cache|deletes finished builds
testcache|forgets results of tests
modcache|deletes downloaded modules
fuzzcache|deletes what fuzzing found
i|also installs what it needs, in old versions
w|writes a setting for good, or with gofmt: changes the files
go=|for this version of go
compat=|also works for this version
replace=|takes a module from somewhere else
require=|needs this module
dropreplace=|takes a module from its usual place again
diff|only shows what would change
pgo=|optimizes what runs often, from this file
installsuffix=|the end of the folder for finished packages
linkshared|with shared libraries
msan|says when memory without a value gets used
asan|stops at mistakes with memory
all|everything
reuse=|takes what's in this file
]], subs = true, shared = true, one = true },
  ['go build'] = { 'builds a program', one = true },
  ['go run'] = { 'builds a program and runs it', one = true, nil, stop = true },
  ['go test'] = { 'runs tests', [[
v|the name of every test
]], one = true },
  ['go install'] = { 'builds a program and puts it into ~/go/bin', one = true },
  ['go get'] = { 'adds or updates modules', one = true },
  ['go mod'] = { 'changes go.mod', nil, subs = true, shared = true, also = 'go', one = true },
  ['go mod tidy'] = { 'adds missing modules and removes unused ones', one = true },
  ['go mod download'] = { 'downloads all modules', one = true },
  ['go vet'] = { 'looks for likely mistakes', one = true },
  ['go fmt'] = { 'formats code', one = true },
  ['go generate'] = { 'runs the commands after //go:generate', one = true },
  ['go list'] = { 'lists packages', one = true },
  ['go env'] = { 'the settings of go', one = true },
  ['go tool'] = { 'tools that come with go', one = true },
  ['go clean'] = { 'deletes what was built', one = true },
  ['go work'] = { 'several modules at once', nil, subs = true, shared = true, also = 'go', one = true },
  gofmt = { 'formats go', [[
w|changes the files
l|lists files that aren't formatted
d|shows what would change
s|also makes code simpler
e|all errors, not only the first ones
r=|replaces code, like 'a[b:len(a)] -> a[b:]'
]], one = true },
  ['golangci-lint'] = { 'many checks for go at once', [[
c= config=|reads this file
timeout=|gives up after this long
fix|repairs what it can
E= enable=|also this check
D= disable=|not this check
enable-only=|only this check
disable-all|no checks but those from -E
enable-all|every check
new-from-rev=|only what's new since this commit
new-from-merge-base=|only what's new since the branches went apart
new n|only what isn't committed yet
whole-files|whole files, if something in them is new
out-format=|how it looks
v verbose|says more
max-issues-per-linter=|at most this many of each check, 0 is all
max-same-issues=|at most this many of the same, 0 is all
allow-parallel-runners|several can run at the same time
build-tags=|with these build tags
no-config|without settings
tests|also checks tests
show-stats|how many there are
]], subs = true, shared = true },
  cargo = { 'builds rust', [[
r release|optimized
locked|exactly what Cargo.lock says, or it fails
frozen|like --locked and --offline
offline|only takes what was downloaded before
p= package=|only this package
workspace all|all packages of the workspace
exclude=|not this package
F= features=|with these features
all-features|with all features
no-default-features|without the usual features
target=|for this system
target-dir=|the folder for the build
manifest-path=|this Cargo.toml
all-targets|also tests, examples and benchmarks
lib|only the library
bins|only the programs
bin=|only this program
example=|only this example
examples|only the examples
test=|only this file of tests
tests|only tests
bench=|only this benchmark
benches|only benchmarks
doc|only examples in the docs
profile=|with these settings, like release
j= jobs=|this many things at the same time
v verbose|prints the commands
q quiet|says less
color=|auto, always or never
message-format=|how messages look, like json
no-run|only builds the tests
no-fail-fast|goes on when a test fails
fix|repairs what it can
allow-dirty|also with changes that aren't committed
allow-staged|also with changes that are picked for a commit
check|only looks if files are formatted
no-deps|without what it needs
open|opens it in the browser
document-private-items|also private things
path=|from this folder
git=|from this repository
branch=|this branch
tag=|this tag
rev=|this commit
force f|also over an older version
root=|into this folder
list|lists what's installed
version= vers=|this version
V|which version it is
no-track|doesn't remember that it was installed
debug|with infos for a debugger
dry-run n|only says what it would do
token=|logs in with this token
no-verify|without building it first
precise=|exactly this version
aggressive|also what it needs, in old versions
recursive|also what it needs
breaking|also versions that break something
i= invert=|what needs this package
e= edges=|which sorts, like features
d duplicates|only what's there in several versions
depth=|how deep in the tree
prefix=|how lines start
dev D|only for tests
build|only for building
optional|not always needed
rename=|another name
timings?|writes how long everything took
config=|a setting
Z=|something that's only in nightly
ignore-rust-version|doesn't care which version of rust it needs
future-incompat-report|warns about what will break
unit-graph|what gets built, as json
edition|to the next edition
name=|its name
vcs=|git or none
C=|in this folder
]], subs = true, shared = true },
  ['cargo build'] = { 'builds it' },
  ['cargo run'] = { 'builds it and runs it', nil, rest = 'what comes after it goes to the program' },
  ['cargo test'] = { 'runs tests', nil, behind = 'cargo test --' },
  ['cargo test --'] = { 'the program with the tests', [[
nocapture no-capture|shows what tests print
show-output|shows what tests print at the end, even if they pass
test-threads=|this many at the same time. 1 is one after the other
ignored|only the tests marked with #[ignore]
include-ignored|also the tests marked with #[ignore]
exact|exactly this name
skip=|not tests with this in their name
list|only lists the tests
q quiet|one sign for each test
]] },
  ['cargo check'] = { 'checks without building' },
  ['cargo clippy'] = { 'looks for likely mistakes and better ways', [[
D=|this warning is an error
W=|this is a warning
A=|this is fine
F=|this is an error, and nobody can turn it off
]], also = 'cargo', behind = 'rustc' },
  ['cargo fmt'] = { 'formats code' },
  ['cargo install'] = { 'builds a program and puts it into ~/.cargo/bin' },
  ['cargo add'] = { 'adds a package' },
  ['cargo update'] = { 'updates Cargo.lock' },
  ['cargo publish'] = { 'puts the package on crates.io' },
  ['cargo doc'] = { 'builds the docs' },
  ['cargo bench'] = { 'runs benchmarks' },
  ['cargo tree'] = { 'what needs what' },
  rustc = { 'compiles rust', [[
o=|writes to this file
O|optimized
g|with infos for a debugger
edition=|which edition, like 2021
crate-type=|which sort, like cdylib
crate-name=|its name
emit=|what to write, like asm or llvm-ir
target=|for this system
C= codegen=|a setting for the code, like opt-level=3
L=|also looks for libraries here
l=|links this library
extern=|where a package is
cfg=|turns something on
test|builds the tests
D= deny=|this warning is an error
W= warn=|this is a warning
A= allow=|this is fine
F= forbid=|this is an error, and nobody can turn it off
Z=|something that's only in nightly
-Ctarget-cpu=native|for exactly this processor, it may not run on others
-Ctarget-cpu=|for processors from this one on
-Ctarget-feature=|with or without parts of the processor, like +avx2
-Ctarget-feature=+crt-static|with the c library in it
-Copt-level=|how much to optimize, from 0 to 3, s or z
-Clto=|optimizes across packages while linking
-Ccodegen-units=|in this many pieces, 1 is the best code
-Cdebuginfo=|how much for a debugger, from 0 to 2
-Cpanic=abort|ends right away at a panic
-Clinker=|this linker
-Clink-arg=|a flag for the linker
-Clink-args=|flags for the linker
-Clinker-plugin-lto|optimizes across languages while linking
-Cstrip=symbols|without names in the program
-Cinstrument-coverage|counts which lines run
-Cprofile-generate=|measures what runs often
-Cprofile-use=|optimizes what runs often
-Cforce-frame-pointers=yes|keeps what stack traces need
-Cprefer-dynamic|with shared libraries
-Csoft-float|without a unit for floats
-Coverflow-checks=|stops when a number gets too large
-Dwarnings|all warnings are errors
print=|prints something about it, like cfg
explain=|explains an error, like E0308
v verbose|says more
V version|which version it is
cap-lints=|no warning is worse than this
remap-path-prefix=|another name for a folder
sysroot=|system libraries from here
]] },
  rustup = { 'installs rust', [[
default-toolchain=|this version from now on
profile=|how much to install: minimal, default or complete
c= component=|with this part, like clippy
t= target=|also for this system
toolchain=|for this version
y|doesn't ask
no-self-update|doesn't update rustup itself
no-modify-path|doesn't change the $PATH
default-host=|for this system
allow-downgrade|also an older one if a part is missing
force|even if a part is missing
v verbose|says more
q quiet|says less
]], subs = true, shared = true },
  java = { 'runs java', [[
jar!|runs this .jar file
cp= classpath= --class-path=|where the classes are
D=|a setting that the program can read, like -Dfile.encoding=UTF-8
Xmx*|at most this much memory for objects, like 4g
Xms*|this much memory for objects right at the start
Xmn*|memory for new objects
Xss*|how large the stack of each thread is
version|which version it is
server|for programs that run long, that's how it is anyway
ea enableassertions?|with assert
da disableassertions?|without assert
esa|with assert in java itself
m= --module=|runs this module
p= --module-path=|where the modules are
--add-modules=|also these modules
--add-opens=|others may look into this package
--add-exports=|others may use this package
--add-reads=|a --module may use another one
--enable-preview|with features that are still being tried out
--enable-native-access=|may call code outside of java
--illegal-access=|what happens when somebody looks into java itself
--source=|which version of java a file is written in
javaagent:*|changes the program with this .jar file
agentlib:*|loads this library, like jdwp for a debugger
agentpath:*|loads this library
verbose:*|says more, like class or gc
Xlog:*|writes a log, like gc
Xbootclasspath/a:*|also these classes for java itself
Xint|without compiling
Xcomp|compiles everything first
Xverify:none|doesn't check classes
Xrs|leaves signals alone
Xshare:*|classes that several programs share
Xdebug|for a debugger, the old way
Xrunjdwp:*|a debugger can connect, the old way
XX:+UseG1GC|with the garbage collector g1
XX:+UseZGC|with the garbage collector zgc
XX:+UseShenandoahGC|with the garbage collector shenandoah
XX:+UseParallelGC|with the garbage collector for the most work
XX:+UseSerialGC|with the simplest garbage collector
XX:+UseConcMarkSweepGC|with the garbage collector cms, gone since java 14
XX:MaxRAMPercentage=|at most this much of the memory, in percent
XX:InitialRAMPercentage=|this much of the memory right at the start, in percent
XX:MinRAMPercentage=|at most this much of the memory when there's very little, in percent
XX:MaxMetaspaceSize=|at most this much memory for classes
XX:MetaspaceSize=|from here on it cleans up memory for classes
XX:MaxPermSize=|at most this much memory for classes, before java 8
XX:PermSize=|memory for classes, before java 8
XX:MaxDirectMemorySize=|at most this much memory outside of the usual place
XX:ReservedCodeCacheSize=|at most this much memory for compiled code
XX:+HeapDumpOnOutOfMemoryError|writes what's in memory to a file when it runs out
XX:HeapDumpPath=|where that file goes
XX:+ExitOnOutOfMemoryError|ends when memory runs out
XX:+CrashOnOutOfMemoryError|crashes when memory runs out
XX:OnOutOfMemoryError=|runs this when memory runs out
XX:MaxGCPauseMillis=|tries to pause at most this many milliseconds
XX:ParallelGCThreads=|this many threads for the garbage collector while everything waits
XX:ConcGCThreads=|this many threads for the garbage collector while the program runs
XX:+UseStringDeduplication|the same texts share memory
XX:+UseContainerSupport|knows the limits of its container, that's how it is anyway
XX:-UseContainerSupport|doesn't know the limits of its container
XX:+AlwaysPreTouch|takes all memory right at the start
XX:+UseCompressedOops|short pointers
XX:+UseCompactObjectHeaders|objects with smaller headers
XX:TieredStopAtLevel=1|starts faster, but the code is slower
XX:ErrorFile=|where it writes when it crashes
XX:+PrintFlagsFinal|prints all settings
XX:+PrintGCDetails|writes about the garbage collector, the old way
XX:+UnlockExperimentalVMOptions|allows settings that are still being tried out
XX:+UnlockDiagnosticVMOptions|allows settings for finding problems
XX:ActiveProcessorCount=|acts as if there were this many processors
XX:-OmitStackTraceInFastThrow|every error has a stack trace
XX:+DisableExplicitGC|System.gc() does nothing
XX:SharedArchiveFile=|classes that several programs share
XX:+FlightRecorder|with flight recorder
XX:StartFlightRecording=|records what happens
XX:NewRatio=|how much more memory old objects get than new ones
XX:SurvivorRatio=|how memory for new objects is split up
XX:+UseNUMA|for computers with several blocks of memory
XX:+UseLargePages|with large pages of memory
XX:G1HeapRegionSize=|how large the pieces of memory are
XX:InitiatingHeapOccupancyPercent=|cleans up from this many percent on
Dfile.encoding=|which character set files have
Duser.timezone=|which time zone
Duser.language=|which language
Djava.awt.headless=true|there's no screen
Djava.net.preferIPv4Stack=true|only ipv4
Djava.security.egd=|where random numbers come from
Djava.io.tmpdir=|the folder for temporary files
Djava.library.path=|where libraries are
Dspring.profiles.active=|which profile of spring
Dorg.gradle.daemon=false|gradle ends when it's done
Dcom.sun.management.jmxremote|tools can look into it
Dlog4j2.formatMsgNoLookups=true|against log4shell, but that's not enough
]], stop = true, one = true },
  javac = { 'compiles java', [[
d=|writes to this folder
cp= classpath= --class-path=|where the classes are
source=|which version of java the code is written in
target=|for this version of java
--release=|for this version of java, with what that version has
g|with infos for a debugger
Xlint?|warnings
Xlint:all|all warnings
Xlint:unchecked|warnings about types that can't be checked
Xlint:deprecation|warnings about old things
Werror|warnings are errors
encoding=|which character set the files have
processor=|which annotation processors
processorpath=|where they are
proc:*|with or without annotation processors
parameters|keeps the names of arguments
s=|the folder for generated files
nowarn|no warnings
implicit:*|whether to compile what it needs too
A=|a setting for annotation processors
--enable-preview|with features that are still being tried out
]], one = true },
  mvn = { 'builds java projects', [[
D=|a setting
-DskipTests|builds the tests, but doesn't run them
-DskipTests=true|builds the tests, but doesn't run them
-Dmaven.test.skip=true|no tests at all
-Dmaven.test.skip|no tests at all
-Dtest=|only this test
-Dmaven.repo.local=|the folder for downloads
B batch-mode|asks nothing and has no colors
-ntp no-transfer-progress|doesn't show downloads
q quiet|only errors
X debug|says everything
e errors|shows where errors come from
U update-snapshots|looks for newer versions
o offline|only takes what was downloaded before
f= file=|this pom.xml
-pl= projects=|only these projects
-am also-make|also what these need
-amd also-make-dependents|also what needs these
P= activate-profiles=|with this profile
T= threads=|this many at the same time, 1C is one for each processor
N non-recursive|without the projects inside
s= settings=|reads these settings
-gs= global-settings=|reads these settings for everybody
-rf= resume-from=|goes on at this project
-fae fail-at-end|goes on when something fails
-fn fail-never|never fails
-ff fail-fast|stops when something fails
V show-version|also prints its version
v version|which version it is
C strict-checksums|broken downloads are errors
t= toolchains=|reads this file
]] },
  gradle = { 'builds java, kotlin and android projects', [[
x= exclude-task=|without this task
tests=|only these tests
stacktrace s|shows where errors come from
S full-stacktrace|shows where errors come from, everything
no-daemon|ends when it's done
daemon|stays in the background, that's how it is anyway
stop|ends what's in the background
info i|says more
debug d|says everything
q quiet|only errors
w warn|only warnings and errors
P=|a setting of the project
D=|a setting of java
parallel|several projects at the same time
no-parallel|one project after the other
max-workers=|this many things at the same time
build-cache|takes finished parts from before
no-build-cache|doesn't take finished parts from before
configuration-cache|remembers how the project is set up
no-configuration-cache|doesn't remember how the project is set up
configure-on-demand|only sets up what's needed
continue|goes on when something fails
t continuous|again when files change
rerun-tasks|everything again
rerun|this again
refresh-dependencies|downloads everything again
offline|only takes what was downloaded before
scan|sends a report to gradle's site
profile|writes how long everything took
console=|plain is without colors
warning-mode=|which warnings about old things, like all
p= project-dir=|in this folder
b= build-file=|this file
c= settings-file=|this file
g= gradle-user-home=|the folder for downloads
I= init-script=|runs this script first
include-build=|with this project too
m dry-run|only says what it would do
F= dependency-verification=|whether to check downloads
write-verification-metadata=|writes the hashes of downloads
write-locks|writes which versions it took
update-locks=|newer versions of these
configuration=|which list
dependency=|what needs this one
v version|which version it is
]] },
  dotnet = { 'builds and runs .net', [[
c= configuration=|which sort, like Release
o= output=|into this folder
f= framework=|for this version, like net8.0
r= runtime=|for this system, like linux-x64
no-restore|doesn't look for missing packages
no-build|doesn't build first
no-dependencies|without the projects it needs
no-incremental|builds everything again
self-contained -sc|with .net in it
no-self-contained|without .net in it
property=|a setting
p= project=|this project
launch-profile=|with these settings
no-launch-profile|without launchSettings.json
v= verbosity=|how much it says, like q or normal
nologo no-logo|without the first lines
filter=|only these tests
l= logger=|how results look, like trx
collect=|also collects this, like "XPlat Code Coverage"
results-directory=|the folder for results
s= source= settings=|from here, or with dotnet test: these settings
blame|says which test crashed it
blame-hang-timeout=|gives up on a test after this long
t list-tests|only lists the tests
a= arch=|for this processor
os=|for this system
version-suffix=|the end of the version, like beta
include-symbols|with infos for a debugger
include-source|with the source
force|does it anyway
no-cache|downloads everything again
locked-mode|exactly what the lock file says
version=|this version
prerelease|also versions that aren't ready
g global|for you, not for this folder
local|for this folder
tool-path=|into this folder
add-source=|also from here
configfile=|reads this file
ignore-failed-sources|goes on when a server doesn't answer
interactive|may ask
disable-build-servers|without programs in the background
tl?|a nicer list of what happens
verify-no-changes|only looks if files are formatted
k= api-key=|the key for the server
skip-duplicate|also fine if it's there already
n= name=|its name
list-sdks|lists what can build
list-runtimes|lists what can run
info|everything about it
/p:* -p:= --property:=|a setting
-p:PublishSingleFile=true|one file with everything in it
-p:PublishTrimmed=true|leaves out what nobody uses
-p:PublishAot=true|compiled for this system
-p:PublishReadyToRun=true|starts faster
-p:Version=|its version
]], subs = true, shared = true },
  ['dotnet build'] = { 'builds it' },
  ['dotnet run'] = { 'builds it and runs it' },
  ['dotnet test'] = { 'runs tests' },
  ['dotnet publish'] = { 'everything it needs to run somewhere else' },
  ['dotnet restore'] = { 'gets packages' },
  ['dotnet tool'] = { 'programs written in .net', nil, subs = true, shared = true, also = 'dotnet' },
  ['dotnet ef'] = { 'changes databases', nil, subs = true, shared = true, also = 'dotnet' },
  ['dotnet nuget'] = { 'packages', nil, subs = true, shared = true, also = 'dotnet' },
  swift = { 'builds and runs swift', [[
c= configuration=|debug or release
show-bin-path|prints where programs end up
product=|only this product
target=|only this target
filter=|only these tests
skip=|not these tests
skip-build|doesn't build first
build-tests|also builds the tests
package-path=|in this folder
scratch-path= build-path=|the folder for the build
cache-path=|the folder for downloads
swift-sdk=|for another system
swift-sdks-path=|where the things for other systems are
static-swift-stdlib|with swift's library in it
parallel|tests at the same time
num-workers=|this many at the same time
enable-code-coverage|says which lines were tested
-Xswiftc=|a flag for the swift compiler
-Xcc=|a flag for the c compiler
-Xlinker=|a flag for the linker
arch=|for this processor
triple=|for this system
j= jobs=|this many things at the same time
v verbose|says more
q quiet|says less
disable-sandbox|plugins may do everything
allow-writing-to-package-directory|a plugin may change files
type=|which sort, like executable
name=|its name
sanitize=|looks for mistakes with memory, like address
disable-automatic-resolution|exactly what Package.resolved says
force-resolved-versions|exactly what Package.resolved says
traits=|with these traits
xunit-output=|writes the results to this file
]], subs = true, shared = true },
  xcodebuild = { 'builds apps for apple', [[
scheme=|what to build
project=|this project
workspace=|this workspace
target=|only this target
configuration=|which sort, like Release
destination=|for which device, like 'platform=iOS Simulator,name=iPhone 16'
sdk=|for which system, like iphoneos
arch=|for this processor
derivedDataPath=|the folder for the build
archivePath=|where the archive goes
exportArchive|makes an .ipa file out of an archive
exportPath=|where that file goes
exportOptionsPlist=|how to export it
resultBundlePath=|writes the results to this folder
only-testing:*|only this test
skip-testing:*|not this test
testPlan=|with this plan of tests
parallel-testing-enabled=|tests at the same time: YES or NO
enableCodeCoverage=|says which lines were tested: YES or NO
allowProvisioningUpdates|may change things at apple
quiet|only warnings and errors
list|lists schemes and targets
showBuildSettings|prints all settings
showsdks|lists the systems it can build for
showdestinations|lists the devices
json|as json
version|which version it is
license|the license
runFirstLaunch|installs what's missing
downloadPlatform=|downloads what it needs for a system
downloadComponent=|downloads a part of xcode
create-xcframework|one framework for several systems
framework=|this framework
library=|this library
headers=|its headers
output=|writes to this file or folder
xcconfig=|settings from this file
skipPackagePluginValidation|trusts plugins of packages
skipMacroValidation|trusts macros
clonedSourcePackagesDirPath=|the folder for packages
disableAutomaticPackageResolution|exactly what Package.resolved says
resolvePackageDependencies|gets the packages
retry-tests-on-failure|tries failed tests again
test-iterations=|runs tests this many times
hideShellScriptEnvironment|doesn't print the variables of scripts
jobs=|this many things at the same time
]], one = true },
  codesign = { 'signs programs for macs', [[
s= sign=|signs with this name. - is without a name
f force|replaces an old signature
verify|checks a signature
v|checks a signature. after another flag like -s or -d it says more
verbose?|says more
d display|shows the signature
deep|also what's inside of it. apple says not to sign like this
strict?|checks more
o= options=|a setting, runtime is the hardened runtime
timestamp?|with a time from apple
timestamp=none|without a time from apple
entitlements=|what the program may do. - prints it
i= identifier=|its name
remove-signature|removes the signature
preserve-metadata=|keeps these things
R= test-requirement=|whether it fits this rule
keychain=|the key is in this keychain
-dv|shows the signature with more about it
-dvv|shows the signature with even more
]] },
  ditto = { 'copies folders on macs, or packs them', [[
c|packs
x|unpacks
k|as a zip file
keepParent|with the folder itself, not only what's in it
sequesterRsrc|puts what only macs know into its own folder
rsrc|with what only macs know
norsrc|without what only macs know
arch=|only for this processor
V|says what it does
noextattr|without extra attributes
noqtn|without the mark for downloads
]] },
  xcrun = { "runs tools of xcode", [[
sdk=|for this system, like iphoneos
f= find=|only prints where a tool is
show-sdk-path|prints where the system's headers are
show-sdk-version|prints the version of the system
show-sdk-platform-path|prints where the platform is
toolchain=|with these tools
v verbose|says more
n no-cache|looks again
r run|runs it, that's how it is anyway
]], wrap = 0 },
  notarytool = { 'lets apple check a program, so that macs open it', [[
wait|waits for the answer
p= keychain-profile=|the login that was stored under this name
apple-id=|the account
team-id=|the team
password=|a password only for this program
k= key=|the key for the api
d= key-id=|the id of the key
i= issuer=|who the key belongs to
timeout=|gives up waiting after this long
webhook=|tells this address when it's done
f= output-format=|how it looks, like json
s3-acceleration|a faster upload
no-s3-acceleration|the usual upload
no-progress|doesn't show progress
v verbose|says more
]], subs = true, shared = true },
  ['notarytool submit'] = { 'sends a program to apple' },
  ['notarytool log'] = { 'what was wrong with it' },
  ['notarytool history'] = { 'what was sent before' },
  ['notarytool store-credentials'] = { 'remembers the login in the keychain' },
  stapler = { "puts apple's answer into the program, so that macs don't have to ask", [[
v|says more
q|says nothing
]] },
  adb = { 'talks to an android device', [[
s=|to this device
d|to the one on usb
e|to the emulator
r|keeps the data when it installs again
t|also apps for tests
g|gives it all rights it asks for
k|keeps the data
a|also over the network
P=|this port
H=|this computer
l|with more about each device
]], subs = true, shared = true },
  ruby = { 'runs ruby', [[
e=|runs this code
I=|also looks for files here
r=|loads this library first
n|runs the code for every line of the input
p|like -n, and prints each line
i?|changes the files
a|splits each line, with -n or -p
F=|what splits lines
l|without line ends
w|with warnings
-W0|no warnings
-W1|some warnings
-W2|all warnings
-W:no-deprecated|no warnings about old things
c|only checks if it's written right
v version|which version it is, and with warnings
C=|in this folder
S|looks for the script in the $PATH
s|reads flags as variables
x?|skips everything before the #! line
E= encoding=|which character set
yjit|with the compiler yjit
jit|with the compiler
disable=|without this, like gems
enable=|with this
]], stop = true },
  perl = { 'runs perl', [[
e=|runs this code
E=|runs this code, with newer features
n|runs the code for every line of the input
p|like -n, and prints each line
i?|changes the files. with something after it, the old ones stay with that at the end
0%|what ends a line. -0777 is the whole file at once
l%|without line ends, and puts them back when printing
a|splits each line into @F
F=|what splits lines
M=|loads this module first
m=|loads this module first, without its functions
I=|also looks for modules here
w|with warnings
W|with all warnings
c|only checks if it's written right
T|doesn't trust input
t|warns about trusting input
s|reads flags as variables
S|looks for the script in the $PATH
C%|with unicode
d?|starts the debugger
v|which version it is
V?|how it was built
x?|skips everything before the #! line
-pi|changes every line of the files
-ne|runs the code for every line
-pe|changes every line and prints it
]], stop = true },
  php = { 'runs php', [[
r=|runs this code
f=|runs this file
S=|a small web server on this address, like localhost:8000
t=|the folder for that server
l|only checks if it's written right
d=|a setting, like memory_limit=-1
c=|reads this php.ini
n|without php.ini
m|lists the extensions
i|everything about it
v version|which version it is
a|stays open
z=|loads this extension of the engine
B=|runs this code before the input
R=|runs this code for every line of the input
E=|runs this code after the input
F=|runs this file for every line of the input
w|the code without comments and spaces
s|the code as colorful html
ini|which php.ini it reads
rf=|what a function takes
rc=|what a class has
re=|what an extension has
]], stop = true },
  lua = { 'runs lua', [[
e=|runs this code
l=|loads this library first
i|stays open after the script
v|which version it is
E|ignores variables like LUA_PATH
W|with warnings
b|with luajit: writes compiled code
j=|with luajit: a setting for the compiler
O?|with luajit: how much to optimize
]], stop = true },
  terraform = { 'sets up servers and services from files', [[
chdir=|in this folder
var=|the value of a variable
var-file=|values from this file
auto-approve|doesn't ask
out=|keeps the plan in this file
target=|only this
replace=|makes this new
refresh=|whether to look at what's really there
refresh-only|only looks at what's really there
destroy|deletes everything
input=|whether it may ask
lock=|whether to lock the state
lock-timeout=|waits this long for the lock
parallelism=|this many things at the same time
no-color|not in color
compact-warnings|short warnings
detailed-exitcode|exit code 2 if something would change
state=|the file with the state
backend=|whether to set up where the state is kept
backend-config=|a setting for where the state is kept
reconfigure|forgets where the state was kept
migrate-state|takes the state along
upgrade|newer versions of providers
get=|whether to get modules
lockfile=|readonly doesn't change the lock file
json|as json
raw|only the value
check|only looks if files are formatted
diff|shows what would change
recursive|folders too
write=|whether to change the files
force|does it anyway
generate-config-out=|writes settings for what gets imported
filter=|only these tests
verbose|says more
force-copy|copies the state without asking
]], subs = true, shared = true, one = true },
  ['terraform init'] = { 'gets the folder ready', one = true },
  ['terraform plan'] = { 'shows what would change', one = true },
  ['terraform apply'] = { 'changes everything so that it looks like the files', one = true },
  ['terraform destroy'] = { 'deletes everything', one = true },
  ['terraform fmt'] = { 'formats the files', one = true },
  ['terraform validate'] = { 'checks if the files are right', one = true },
  ['terraform state'] = { 'changes what it remembers', nil, subs = true, shared = true, also = 'terraform', one = true },
  ansible = { 'sets up many computers at once', [[
i= inventory=|which computers there are
m= module-name=|which module
a= args=|what the module gets
b become|as root
K ask-become-pass|asks for root's password
become-user=|as this user
become-method=|how to become somebody else, like sudo
k ask-pass|asks for the password
u= user=|logs in as this user
e= extra-vars=|values for variables
l= limit=|only these computers
f= forks=|this many at the same time
C check|only says what it would do
D diff|shows what changes in files
v|says more. -vvv says how it connects
t= tags=|only what has these tags
skip-tags=|not what has these tags
list-tasks|only lists the steps
list-tags|only lists the tags
list-hosts|only lists the computers
start-at-task=|starts at this step
step|asks before each step
syntax-check|only checks if it's written right
private-key= key-file=|this ssh key
c= connection=|how to connect, like local
ask-vault-pass J|asks for the password of secrets
vault-password-file=|the password of secrets is in this file
vault-id=|which secrets, and their password
flush-cache|forgets what it knew
force-handlers|also runs handlers if something fails
o one-line|one line for each
T= timeout=|gives up after this many seconds
r= role-file=|what's in this file
p= roles-path=|into this folder
force|again, even if it's there
]] },

  -- the system
  uptime = { "how long the computer is on, and how busy it is", [[
p pretty|easier to read
s since|since when
]] },
  whoami = { 'which user you are' },
  who = { 'who is logged in', [[
a all|everything
b boot|when the computer started
m|only you
q count|only names, and how many
H heading|with a first line
u users|with how long they did nothing
r runlevel|what the system does, on linux
]] },
  last = { 'who logged in, and when', [[
n=|only this many lines
f=|reads this file
a hostlast|where from at the end
x system|also when it started and stopped
F fulltimes|the whole time
i ip|addresses instead of names
w|whole names
]] },
  screencapture = { 'takes a picture of the screen, on macs', [[
c|into the clipboard
i|you pick a part or a window
w|only a window
W|starts with picking a window
s|only a part you pick
x|without a sound
o|without the shadow of the window
C|with the mouse
T=|after this many seconds
t=|which sort of picture, like png
R=|this part: x,y,width,height
l=|the window with this number
D=|this screen
v|a video
V=|a video of this many seconds
g|with sound
m|only the main screen
P|opens it afterwards
]] },
  caffeinate = { 'keeps a mac awake', [[
d|the screen too
i|even if nobody does anything
m|the disks too
s|as long as it's plugged in
u|as if somebody just did something
t=|for this many seconds
w=|until this process ends
]], wrap = 0 },
  diskutil = { 'the disks of a mac', nil, subs = true },
  ['diskutil list'] = { 'lists disks and their parts' },
  ['diskutil info'] = { 'more about a disk' },
  ['diskutil eject'] = { 'throws a disk out' },
  ['diskutil unmountDisk'] = { "takes a disk out of the system, so you can write to it" },
  ['diskutil eraseDisk'] = { 'deletes everything on a disk and formats it' },
  ['diskutil apfs'] = { 'the parts of a disk with apfs' },
  softwareupdate = { 'updates of macos', [[
l list|what there is
i install|installs updates
a all|all of them
r recommended|only the important ones
R restart|starts again if it has to
install-rosetta|so programs for intel run
agree-to-license|agrees to the license
fetch-full-installer|downloads the whole macos
full-installer-version=|this version of it
]] },
  networksetup = { 'the network settings of a mac', [[
listallhardwareports|which network cards there are
listallnetworkservices|which networks there are
setdnsservers|which servers know the names
getdnsservers|which servers know the names
setairportpower|wifi on or off
getairportnetwork|which wifi it's in
setairportnetwork|goes into this wifi
setwebproxy|sends web pages through this proxy
getinfo|its address
]], one = true },
  scutil = { 'the settings of a mac', [[
dns|which servers know the names
proxy|which proxy
get=|the name of the computer
set==|another name for the computer
nc|vpns
]] },
  pmset = { 'when a mac sleeps', [[
g|what's set, or what keeps it awake
a|always
b|on battery
c|plugged in
]] },
  sips = { 'changes pictures, on macs', [[
Z= resampleHeightWidthMax=|no side is longer than this
z== resampleHeightWidth==|this high and this wide
s== setProperty==|changes this, like format png
g= getProperty=|what this is, like pixelWidth
o= out=|writes it here
r= rotate=|turns it by this many degrees
c== cropToHeightWidth==|cuts it to this height and width
]] },
  nvram = { 'what a mac remembers when it is off', [[
p|everything
d=|deletes this
c|deletes everything
x|as xml
f=|reads it from this file
]] },
  sw_vers = { 'which macos it is', [[
-productVersion --productVersion|the version, like 15.1
-buildVersion --buildVersion|the number of the build
-productName --productName|the name
]] },
  lsb_release = { 'which linux it is', [[
a all|everything
i id|who makes it
r release|the version
c codename|the name of the version, like jammy
d description|name and version
s short|only the value
]] },
  ['systemd-detect-virt'] = { 'whether this is a virtual machine or a container', [[
c container|only containers
v vm|only virtual machines
q quiet|says nothing, only the exit code
r chroot|whether it's in a chroot
]] },
  groupmod = { 'changes a group', [[
n= new-name=|a new name
g= gid=|a new number
o non-unique|others may have the same number
]] },
  deluser = { 'removes a user', [[
remove-home|also deletes the home folder
remove-all-files|also deletes all other files of that user
group|a group instead
system|only if it's one of the system
quiet|says less
]] },
  runuser = { 'runs a command as another user, only for root', [[
u= user=|as this user
l login|like a fresh login
c= command=|runs this command
s= shell=|with this shell
m p preserve-environment|with your variables
g= group=|with this group
G= supp-group=|also with this group
P pty|with a terminal of its own
]] },
  renice = { 'lets a running program go first, or last', [[
n= priority=|how much. 19 is the nicest to others, -20 the least
p= pid=|the process with this number
u= user=|everything of this user
g= pgrp=|this group of processes
]] },
  wsl = { 'linux inside of windows', [[
l list|which ones there are
v verbose|with their state and version
o online|which ones you can get
d= distribution=|in this linux
u= user=|as this user
e! exec!|runs this, without a shell
cd=|in this folder
shutdown|stops all of them
t= terminate=|stops this one
install|installs one
update|gets the newest wsl
status|which one is used
s= set-default=|uses this one from now on
set-version==|whether this one is version 1 or 2
set-default-version=|new ones are version 1 or 2
unregister=|deletes this one with everything in it
export==|writes this one into a file
import==|makes one from a file: name, then folder
]] },
  parted = { 'splits a disk into parts', [[
s script|never asks
a= align=|where parts may start. optimal is the fastest
l list|every disk
m machine|for other programs
f fix|repairs what it can without asking
]] },
  fdisk = { 'splits a disk into parts', [[
l list|lists disks and their parts
u units?|counts in sectors
]] },
  blkid = { "which disks there are, their ids and what's on them", [[
s= match-tag=|only this, like UUID
o= output=|how it looks, like value or export
t= match-token=|only disks with this, like TYPE=ext4
L= label=|the disk with this name
U= uuid=|the disk with this id
p probe|looks at the disk itself
]] },
  mkfs = { 'formats a disk. everything on it is gone', [[
t= type=|which sort, like ext4
V verbose|says more
]] },
  ['mkfs.ext4'] = { 'formats a disk with ext4. everything on it is gone', [[
L=|this name
F|also if it doesn't look like a disk
m=|keeps this many percent for root
b=|how large a block is
E=|more settings
O=|switches features on or off. ^ is off
N=|how many files fit
i=|one file for this many bytes
T=|for what sort of files
U=|with this id
d=|puts the files of this folder on it
n|only says what it would do
q|says less
]] },
  ['mkfs.vfat'] = { 'formats a disk with fat, for anything. everything on it is gone', [[
F=|12, 16 or 32 bits
n=|this name
s=|how many sectors belong together
S=|how large a sector is
i=|with this id
I|the whole disk, without parts
]] },
  fsck = { 'looks for mistakes on a disk', [[
y|repairs them without asking
n|only looks
f|also if it seems fine
a p|repairs what's safe
A|every disk from /etc/fstab
t=|only this sort, like ext4
C?|shows how far it is
]] },
  tune2fs = { 'changes settings of an ext4 disk', [[
l|lists them
L=|another name
m=|keeps this many percent for root
c=|checks it after this many starts
i=|checks it after this long
O=|switches features on or off. ^ is off
o=|how it gets mounted if nobody says it
E=|more settings
U=|another id
j|with a journal
]] },
  losetup = { 'makes a file look like a disk', [[
f find|the first number that's free
P partscan|also looks for parts in it
show|prints which one it took
d= detach=|ends it
D detach-all|ends all of them
a all|every one in use
l list|a list
o= offset=|starts here in the file
r read-only|only for reading
sizelimit=|only this many bytes
]] },
  cryptsetup = { 'locks a disk with a password', [[
type=|which sort, like luks2
c= cipher=|how it's encrypted, like aes-xts-plain64
s= key-size=|how many bits the key has
h= hash=|which hash
d= key-file=|the password is in this file
q batch-mode|doesn't ask
i= iter-time=|how many milliseconds a password takes
pbkdf=|how the password turns into a key, like argon2id
S= key-slot=|which place of the password
allow-discards|tells the disk what's free
label=|this name
v verbose|says more
y verify-passphrase|asks for the password twice
]], subs = true, shared = true },
  ['cryptsetup luksFormat'] = { 'sets a disk up. everything on it is gone' },
  ['cryptsetup open'] = { 'opens a disk with its password' },
  ['cryptsetup luksOpen'] = { 'opens a disk with its password' },
  ['cryptsetup close'] = { 'locks it again' },
  ['cryptsetup luksAddKey'] = { 'adds a password' },
  ['cryptsetup luksDump'] = { "what's known about the disk" },
  smartctl = { 'how healthy a disk is', [[
a all|everything
x xall|everything, and even more
H health|only whether it's fine
i info|which disk it is
A attributes|the numbers it keeps
t= test=|starts a test, like short or long
l= log=|what it wrote down, like error or selftest
d= device=|which sort of disk
s= smart=|on or off
scan|which disks there are
j? json?|as json
]] },
  swapon = { 'uses a disk or file when memory runs out', [[
a all|everything from /etc/fstab
s summary|what's in use
show?|what's in use
p= priority=|which one goes first
]] },
  mkswap = { 'prepares a disk or file for swap', [[
L= label=|this name
U= uuid=|with this id
f force|goes on anyway
]] },
  lsmod = { 'which parts of the kernel are loaded' },
  rmmod = { 'takes a part out of the kernel', [[
f force|even if it's in use
v verbose|says more
]] },
  insmod = { 'loads a part of the kernel from a file' },
  fuser = { 'who uses a file or port', [[
k kill|ends them
m= mount=|everything on this disk
n= namespace=|what it is, like tcp for a port
v verbose|with user and command
i interactive|asks before it ends them
s silent|says nothing
a all|also files that nobody uses
]] },
  pstree = { 'which program started which', [[
p show-pids|with their numbers
a arguments|with what they were started with
u uid-changes|with users
s show-parents|also what's above
h highlight-all|marks this one
n numeric-sort|by number
T hide-threads|without threads
l long|whole lines
A ascii|with plain signs
]] },
  htop = { 'what the computer is busy with', [[
u= user=|only this user
p= pid=|only these processes
d= delay=|every this many tenths of a second
s= sort-key=|by this column
t tree|which one started which
C no-color|without colors
]] },
  vmstat = { 'memory, disks and processor in numbers', [[
s stats|a list of counts
d disk|disks
S= unit=|in k, K, m or M
w wide|wider
a active|memory that's in use and memory that isn't
t timestamp|with the time
n one-header|the first line only once
]] },
  iostat = { 'how busy the disks are', [[
x|with more
d|only disks
c|only the processor
k|in kilobytes
m|in megabytes
h human|sizes like 4.0K
z|without disks that do nothing
y|without the average since the start
t|with the time
p=|with the parts of a disk
]] },
  chkconfig = { 'which services start with the system, on old red hat', [[
list|lists them
add=|adds one
del=|removes one
level=|only for these levels
]] },
  date = { 'prints the time', [[
u utc universal|in utc
d= date=|this time instead of now, on linux
r=|on macs: this unix time. on linux: when this file last changed
f=|on macs: how to read the date. on linux: the dates in this file
j|on macs: doesn't set the clock
v=|on macs: moves the time, like -v-1d
I? iso-8601?|like 2026-12-23
-Iseconds iso-8601=seconds|like 2026-12-23T12:00:00+00:00
-Iminutes iso-8601=minutes|like 2026-12-23T12:00+00:00
-Ins iso-8601=ns|like 2026-12-23T12:00:00,123456789+00:00
R rfc-email rfc-2822|like in mails
rfc-3339=|like 2026-12-23 12:00:00+00:00
s= set=|sets the clock
]] },
  timeout = { 'ends a command that takes too long', [[
s= signal=|with this signal, like KILL
k= kill-after=|sends KILL this long after that, if it's still there
preserve-status|the exit code of the command, even if it was ended
foreground|it can still read from the terminal
v verbose|says when it ends something
]], wrap = 1 },
  sleep = { 'waits this many seconds. m, h and d after the number are minutes, hours and days' },
  env = { 'runs a command with other variables', [[
i ignore-environment|without the variables from here
u= unset=|without this variable
S= split-string=|splits this into arguments, for #! lines
C= chdir=|in this folder
0 null|a zero byte after each one
v debug|says what it does
]], wrap = 0 },
  ['cross-env'] = { 'a command with other variables, on windows too', nil, wrap = 0 },
  xvfb = { 'a screen that nobody sees' },
  nohup = { 'goes on when the terminal closes', nil, wrap = 0 },
  nice = { 'a command that lets others go first', [[
n= adjustment=|how much, from -20 to 19. 19 waits for everybody
]], wrap = 0 },
  ionice = { 'a command that lets others use the disk first', [[
c= class=|1 is always first, 2 is normal, 3 only when nobody else needs it
n= classdata=|how much, from 0 to 7
p= pid=|this process
]], wrap = 0 },
  setsid = { 'a command without a terminal', [[
w wait|waits until it ends
f fork|always as a new process
c ctty|with this terminal
]], wrap = 0 },
  stdbuf = { 'when a command prints what it has', [[
o= output=|the output: L is line by line, 0 is right away
i= input=|the input
e= error=|the errors
]], wrap = 0 },
  time = { 'how long a command takes', [[
p portability|the same format everywhere
v verbose|with memory and more, on linux
l|with memory and more, on macs
f= format=|how it looks
o= output=|writes to this file
a append|adds to that file
h|easier to read, on macs
]], wrap = 0 },
  watch = { 'runs a command again and again', [[
n= interval=|every this many seconds
d differences?|marks what changed
t no-title|without the first line
c color|in color
e errexit|stops when the command fails
g chgexit|stops when something changes
x exec|without a shell
b beep|beeps when the command fails
p precise|exactly that often
w no-wrap|cuts long lines
]], wrap = 0 },
  nproc = { 'how many processors there are', [[
all|also those it may not use
ignore=|this many less
]] },
  sudo = { 'runs a command as root', [[
u= user=|as this user
g= group=|with this group
E preserve-env?|with your variables
H set-home|with the home folder of that user
n non-interactive|fails instead of asking for a password
S stdin|reads the password from the input
i login|like a fresh login
s shell|opens a shell
k reset-timestamp|asks for the password again next time
K remove-timestamp|forgets the password
v validate|stays logged in for longer
l list|what you may do
b background|in the background
A askpass|asks with another program
D= chdir=|in this folder
p= prompt=|what it says when it asks
e edit|edits a file
V version|which version it is
]], wrap = 0 },
  su = { 'becomes another user', [[
l login|like a fresh login
c= command=|runs this command
s= shell=|with this shell
m p preserve-environment|with your variables
g= group=|with this group
]] },
  gosu = { 'runs a command as another user, in containers', nil, wrap = 1 },
  nginx = { 'a web server', [[
t|only checks if the settings are right
T|checks the settings and prints them
s=|tells the running one: reload, stop, quit or reopen
c=|reads these settings
g=|this setting too, like "daemon off;"
p=|the folder that other names start from
e=|errors go into this file
q|only errors, with -t
v|which version it is
V|which version it is, and how it was built
]] },
  gunicorn = { 'a web server for python', [[
b= bind=|listens on this address
w= workers=|this many processes
k= worker-class=|which sort of worker
threads=|this many threads for each one
t= timeout=|ends a worker that says nothing for this many seconds
graceful-timeout=|how many seconds it gets to finish
keep-alive=|waits this many seconds for another request
max-requests=|a new worker after this many requests
max-requests-jitter=|but not all of them at once
preload|loads the code once, before the workers start
reload|starts again when files change
c= config=|reads this file
D daemon|in the background
access-logfile=|requests go into this file. - is the output
error-logfile= log-file=|errors go into this file. - is the output
log-level=|how much it says
chdir=|in this folder
e= env=|sets a variable
u= user=|as this user
g= group=|with this group
n= name=|its name in the list of processes
p= pid=|writes its number to this file
forwarded-allow-ips=|believes what these proxies say
capture-output|prints of the program go into the log too
]] },
  uvicorn = { 'a web server for async python', [[
host=|listens on this address. 0.0.0.0 is all of them
port=|on this port
reload|starts again when files change
reload-dir=|only watches this folder
workers=|this many processes
log-level=|how much it says
factory|the name is a function that makes the app
app-dir=|looks for the app in this folder
proxy-headers|believes what a proxy says about the visitor
forwarded-allow-ips=|which proxies it believes
root-path=|the address starts with this
env-file=|reads variables from this file
no-access-log|doesn't log requests
uds=|listens on this socket
fd=|listens on this descriptor
loop=|which event loop
http=|which http parser
ws=|which websocket library
ssl-keyfile=|the private key
ssl-certfile=|the certificate
timeout-keep-alive=|waits this many seconds for another request
limit-concurrency=|at most this many at the same time
]] },
  useradd = { 'makes a user', [[
m create-home|with a home folder
M no-create-home|without a home folder
r system|for a program, not for a person
u= uid=|with this number
g= gid=|with this main group
G= groups=|also in these groups
s= shell=|with this shell
d= home-dir=|with this home folder
c= comment=|the full name
p= password=|the hashed password
k= skel=|what's in the home folder at the start
N no-user-group|without a group of its own
U user-group|with a group of its own
o non-unique|even if the number is taken
b= base-dir=|home folders go here
l no-log-init|for large numbers
e= expiredate=|until this day
R= root=|below this folder
]] },
  usermod = { 'changes a user', [[
a append|with -G: keeps the groups they're in already
G= groups=|also in these groups. without -a, only in these
g= gid=|with this main group
-aG=|also in these groups
s= shell=|with this shell
d= home=|with this home folder
m move-home|with -d: moves what's in it
u= uid=|with this number
o non-unique|even if the number is taken
l= login=|with this name
L lock|can't log in with a password anymore
U unlock|can log in again
c= comment=|the full name
e= expiredate=|until this day
]] },
  adduser = { 'makes a user', [[
D|without a password (alpine)
S|for a program, not for a person (alpine)
H|without a home folder (alpine)
h=|with this home folder (alpine)
s= shell=|with this shell
u= uid=|with this number
G=|with this main group (alpine)
g=|the full name (alpine)
disabled-password|without a password (debian)
disabled-login|can't log in (debian)
gecos=|the full name, '' asks nothing (debian)
comment=|the full name (debian)
system|for a program, not for a person (debian)
group|with a group of its own (debian)
ingroup= gid=|with this main group (debian)
home=|with this home folder (debian)
no-create-home|without a home folder (debian)
quiet|says less (debian)
]] },
  groupadd = { 'makes a group', [[
g= gid=|with this number
r system|for a program
f force|also fine if it's there already
o non-unique|even if the number is taken
]] },
  addgroup = { 'makes a group', [[
S|for a program (alpine)
g= gid=|with this number
system|for a program (debian)
]] },
  userdel = { 'deletes a user', [[
r remove|with the home folder
f force|even if they're logged in
]] },
  chpasswd = { 'sets passwords', [[
e encrypted|they're hashed already
c= crypt-method=|which hash
]] },
  passwd = { 'changes a password', [[
d delete|no password at all
l lock|can't log in with a password anymore
u unlock|can log in again
e expire|has to change it next time
S status|what's up with the password
stdin|reads it from the input
]] },
  id = { 'who you are', [[
u user|the number of the user
g group|the number of the main group
G groups|the numbers of all groups
n name|the name instead of the number
r real|who really started it
-un|the name of the user
-gn|the name of the main group
-Gn -nG|the names of all groups
]] },
  uname = { 'what system it is', [[
s kernel-name|the system, like Linux or Darwin
m machine|the processor, like x86_64 or arm64
r kernel-release|the version of the kernel
n nodename|the name of the computer
v kernel-version|when the kernel was built
a all|everything
p processor|the sort of processor
i hardware-platform|the sort of computer
o operating-system|the system, like GNU/Linux
]] },
  hostname = { 'the name of the computer', [[
I all-ip-addresses|its addresses
i ip-address|its address
f fqdn long|the full name
s short|only the first part
d domain|only the end
]] },
  ps = { 'lists processes', [[
e A|all of them
f|with parents and times
F|with even more
a|also those of others, in a terminal
u|with cpu and memory. with -u a user: only theirs
x|also those without a terminal
p=|only this process
o=|only these columns, like pid,comm
U=|only from this user
C=|only with this name
l|long
w|wide. ww doesn't cut anything
j|with groups and sessions
H forest|as a tree
L|with threads
T|with threads
M|with threads, or with labels
sort=|in this order, like -%mem
no-headers no-heading|without the first line
ppid=|only children of this process
t=|only on this terminal
-ef|all of them, with parents and times
.aux -aux|all of them, with cpu and memory
-eo=|all of them, only these columns
-axo=|all of them, only these columns
m|on macs: the most memory first
r|on macs: the most cpu first
E|on macs: with variables
c|only the name of the program
]], bare = '[auxwfelj]' },
  kill = { 'sends a signal to a process', [[
9 -KILL -SIGKILL|ends it right away, it can't clean up
-15 -TERM -SIGTERM|asks it to end, that's how it is anyway
1 -HUP -SIGHUP|the terminal closed. many programs read their settings again
2 -INT -SIGINT|like ctrl+c
3 -QUIT -SIGQUIT|ends it with a core dump. java prints its threads
0|does nothing, only finds out if it's there
-USR1 -SIGUSR1|whatever the program does with it
-USR2 -SIGUSR2|whatever the program does with it
-STOP -SIGSTOP|stops it until -CONT comes
-CONT -SIGCONT|goes on after STOP
s= signal=|this signal
l list|lists the signals
L table|lists the signals
q= queue=|with a number
]] },
  pkill = { 'sends a signal to processes with this name', [[
f full|looks at the whole command, not only the name
x exact|exactly this name
u= euid=|only from this user
U= uid=|only from this user
P= parent=|only children of this process
n newest|only the newest
o oldest|only the oldest
9 -KILL -SIGKILL|ends them right away, they can't clean up
-15 -TERM -SIGTERM|asks them to end, that's how it is anyway
-HUP -SIGHUP 1|many programs read their settings again
-INT -SIGINT 2|like ctrl+c
-USR1 -SIGUSR1|whatever the program does with it
0|does nothing, only finds out if they're there
signal=|this signal
i ignore-case|upper or lower case doesn't matter
t= terminal=|only on this terminal
e echo|says what it ends
v|all others
g= pgroup=|only from this group of processes
]] },
  pgrep = { 'finds processes with this name', [[
f full|looks at the whole command, not only the name
x exact|exactly this name
l list-name|with names
a list-full|with the whole command
u= euid=|only from this user
U= uid=|only from this user
P= parent=|only children of this process
n newest|only the newest
o oldest|only the oldest
c count|only how many
d= delimiter=|what's between them
i ignore-case|upper or lower case doesn't matter
q quiet|only the exit code
v inverse|all others
t= terminal=|only on this terminal
g= pgroup=|only from this group of processes
]] },
  killall = { 'sends a signal to processes with this name', [[
9 -KILL -SIGKILL|ends them right away, they can't clean up
-15 -TERM -SIGTERM|asks them to end, that's how it is anyway
-HUP -SIGHUP 1|many programs read their settings again
-USR1 -SIGUSR1|whatever the program does with it
0|does nothing, only finds out if they're there
q quiet|says nothing if there is none
s= signal=|this signal. on macs -s only says what it would do
u= user=|only from this user
e exact|exactly this name
i interactive|asks
I ignore-case|upper or lower case doesn't matter
r regexp|the name is a regex
w wait|waits until they're gone
v verbose|says more
m|the name is a regex, on macs
]] },
  systemctl = { 'starts and stops services', [[
user|your own services, not those of the system
system|the services of the system, that's how it is anyway
now|also starts or stops it right away
q quiet|says nothing
no-pager|doesn't stop after each page
f force|does it anyway
a all|also what isn't active
t= type=|only this sort, like timer
state=|only in this state, like failed
failed|only what failed
p= property=|only this property
P=|only the value of this property
value|only the value
l full|doesn't cut lines
no-block|doesn't wait
no-legend|without the first and last line
plain|without dots and trees
n= lines=|this many lines of the log
o= output=|how the log looks
H= host=|on another computer
M= machine=|in this container
kill-who= kill-whom=|which process gets the signal
s= signal=|this signal
runtime|only until the next start
no-reload|doesn't read the files again
root=|below this folder
preset-mode=|only turns on, or only off
reverse|what needs it
wait|waits until it ends
show-types|says where it listens
no-ask-password|doesn't ask for passwords
i|even if something holds it back
r recursive|also in containers
job-mode=|what happens with others in the queue
]], subs = true, shared = true },
  ['systemctl start'] = { 'starts a service' },
  ['systemctl stop'] = { 'stops a service' },
  ['systemctl restart'] = { 'stops and starts a service' },
  ['systemctl reload'] = { 'the service reads its settings again' },
  ['systemctl enable'] = { 'starts with the computer from now on' },
  ['systemctl disable'] = { "doesn't start with the computer anymore" },
  ['systemctl status'] = { 'what a service does, with the last lines of its log' },
  ['systemctl daemon-reload'] = { 'reads the files of services again' },
  ['systemctl mask'] = { "can't be started anymore" },
  ['systemctl is-active'] = { 'whether it runs' },
  ['systemctl is-enabled'] = { 'whether it starts with the computer' },
  journalctl = { 'the log of the system', [[
u= unit=|only from this service
user|only your own services
user-unit=|only from this service of yours
f follow|waits for more
n? lines?|only the last lines
b? boot?|only since the start. -b -1 is the time before
list-boots|every time the computer was started
k dmesg|only from the kernel
p= priority=|only this bad or worse, like err
S= since=|only after this time
U= until=|only before this time
o= output=|how it looks, like json or cat
r reverse|the newest first
e pager-end|starts at the end
x catalog|with explanations
g= grep=|only lines that fit this regex
t= identifier=|only with this name
no-pager|doesn't stop after each page
no-hostname|without the name of the computer
utc|in utc
a all|everything, even if it's long
q quiet|says less
D= directory=|from this folder
file=|from this file
disk-usage|how much space it takes
vacuum-size=|deletes the oldest until it's this small
vacuum-time=|deletes everything older than this
vacuum-files=|keeps only this many files
rotate|starts new files
flush|from memory to the disk
c= cursor=|starts at this place
after-cursor=|starts after this place
show-cursor|says where it stopped
cursor-file=|remembers in this file where it stopped
-xe|with explanations, from the end
-fu=|only from this service, and waits for more
M= machine=|from this container
m merge|also from other computers
system|only from the system
header|about the files
verify|looks for broken files
N fields|which fields there are
F= field=|all values of this field
no-tail|everything, even with -f
]] },
  ['systemd-run'] = { 'runs a command as a service', [[
user|as one of your own services
scope|right here, with its own limits
p= property=|a setting, like MemoryMax=1G
unit= u=|its name
t pty|with a terminal
P pipe|with this input and output
wait|waits until it ends
r remain-after-exit|stays active when it ended
on-calendar=|at these times
on-active=|after this long
on-boot=|this long after the start
timer-property=|a setting of the timer
uid=|as this user
gid=|with this group
E= setenv=|sets a variable
slice=|in this group of services
collect G|forgets it when it's done, even if it failed
q quiet|says less
description=|what it is
working-directory=|in this folder
d same-dir|in this folder
S shell|opens a shell
]] },
  service = { 'starts and stops services', [[
status-all|how all of them are
]] },
  crontab = { 'what runs at which time', [[
l|prints yours
e|opens yours in the editor
r|deletes yours. it doesn't ask
i|asks before -r
u=|of this user
]] },
  mount = { 'puts a disk or folder into a folder', [[
t= types=|which sort, like ext4
o= options=|settings, like ro or loop
a all|everything from /etc/fstab
r read-only|only for reading
w rw|also for writing
B bind|a folder shows up in a second place
R rbind|a folder shows up in a second place, with what's mounted in it
M move|moves it to another folder
v verbose|says what it does
L= label=|the disk with this label
U= uuid=|the disk with this uuid
f fake|only acts as if
n no-mtab|doesn't write it down
make-private|changes don't show up elsewhere
make-rprivate|changes don't show up elsewhere, below it too
make-shared|changes show up elsewhere
mkdir|makes the folder
]] },
  umount = { 'takes a disk out of its folder', [[
l lazy|as soon as nobody needs it anymore
f force|even if the server doesn't answer
R recursive|also what's mounted in it
a all|everything
v verbose|says what it does
]] },
  lsblk = { 'lists disks', [[
f fs|with file systems and uuids
o= output=|only these columns
n noheadings|without the first line
b bytes|sizes in bytes
d nodeps|only disks, no partitions
p paths|with /dev/ in front
J json|as json
l list|as a list, not as a tree
P pairs|as name="value"
r raw|without tables
a all|also empty ones
O output-all|all columns
S scsi|only scsi disks
t topology|with how blocks are split
]] },
  free = { 'how much memory is free', [[
h human|sizes like 1.5Gi
m mebi|in MiB
g gibi|in GiB
b bytes|in bytes
k kibi|in KiB
s= seconds=|again every this many seconds
c= count=|this many times
t total|with a sum
w wide|buffers and cache on their own
]] },
  top = { 'what the computer is busy with', [[
b batch-mode|for files and pipes, on linux
n= iterations=|only this many times
d= delay=|every this many seconds
p= pid=|only this process
u= filter-any-user=|only from this user
H threads-show|with threads, on linux
o= sort-override=|in this order
c cmdline-toggle|the whole command
l=|on macs: only this many times
stats=|on macs: only these columns
i idle-toggle|without those that do nothing
w=|this wide
]] },
  sysctl = { 'reads and changes settings of the kernel', [[
n values|only the value
w write|changes a setting
p load|reads /etc/sysctl.conf or this file
a all|everything
system|reads all files with settings
e ignore|also fine if there's no such setting
q quiet|says less
N names|only the name
b binary|as raw bytes
]] },
  dmesg = { 'what the kernel says', [[
T ctime|with normal times
w follow|waits for more
H human|easier to read
l= level=|only this bad, like err
c read-clear|deletes it after printing
C clear|deletes it
n= console-level=|how much shows up on the screen
x decode|says how bad each line is
k kernel|only from the kernel
]] },
  modprobe = { 'loads a part of the kernel', [[
r remove|unloads it
v verbose|says what it does
n dry-run show|only says what it would do
a all|several at once
f force|even if the version doesn't fit
q quiet|says nothing if there's no such part
c showconfig|prints the settings
]] },
  chroot = { 'runs a command with another folder as /', [[
userspec=|as this user
groups=|with these groups
u=|as this user, on macs
g=|with this group, on macs
]], wrap = 1 },
  unshare = { 'runs a command apart from the rest of the system', [[
m mount|with its own mounts
n net|with its own network
p pid|with its own process ids
u uts|with its own name for the computer
i ipc|with its own shared memory
U user|with its own users
C cgroup|with its own limits
r map-root-user|you're root in there
f fork|as a new process
mount-proc?|with a new /proc
R= root=|with this folder as /
]], wrap = 0 },
  nsenter = { 'runs a command inside of a container', [[
t= target=|the container of this process
m mount?|with its files
n net?|with its network
p pid?|with its process ids
u uts?|with its name
i ipc?|with its shared memory
U user?|with its users
a all|with everything
r root?|with its folder as /
w wd?|in its folder
F no-fork|not as a new process
]] },
  strace = { 'shows what a program asks the kernel', [[
f|also its children
e=|only these, like openat or trace=network
p=|a running process
o=|writes to this file
s=|this many characters of each text
c|only counts them
C|counts them and shows them
t|with times. -tt with microseconds
T|how long each one took
r|the time since the last one
y|with the names of files
-yy|with the names of files and connections
v|doesn't leave anything out
k|with stack traces
q|says less
x|unusual texts in hex
z|only those that worked
Z|only those that failed
P=|only those with this path
E=|with this variable
u=|as this user
]], stop = true },
  gdb = { 'looks into programs', [[
batch|quits at the end
ex=|runs this command
args|what comes after it are arguments for the program
p= pid=|a running process
x= command=|runs the commands in this file
q quiet silent|doesn't say hello
tui|with the source above
nx|without the settings
iex=|runs this command before the settings
c= core=|this core dump
return-child-result|the exit code of the program
]] },
  valgrind = { 'looks for mistakes with memory', [[
leak-check=|whether to look for memory that never gets freed. full says where
show-leak-kinds=|which sorts, like all
track-origins=|says where values that were never set come from
error-exitcode=|the exit code if there are mistakes
tool=|which tool, like massif or callgrind
suppressions=|leaves out what's in this file
gen-suppressions=|writes how to leave something out
log-file=|writes to this file
xml=|as xml
xml-file=|writes xml to this file
q quiet|only mistakes
v verbose|says more
num-callers=|how many lines each trace has
trace-children=|also its children
track-fds=|also files that never get closed
]], stop = true },
  perf = { 'measures what takes how long', [[
g|with who called it
p= pid=|a running process
a all-cpus|the whole computer
F= freq=|this many times a second
e= event=|counts this, like cycles
o= output=|writes to this file
i= input=|reads this file
call-graph=|how to find out who called it, like dwarf
d detailed|more numbers
r= repeat=|this many times
stdio|as text
sort=|in this order
no-children|without what it calls
C= cpu=|only these processors
]], subs = true, shared = true },
  ldd = { 'which libraries a program needs', [[
v verbose|says more
u unused|only those it doesn't use
r function-relocs|also looks for missing names
]] },
  ldconfig = { 'finds the libraries of the system', [[
p print-cache|lists what it found
v verbose|says more
n|only in the folders named here
f=|reads this file
N|doesn't write the list
X|doesn't change links
]] },
  otool = { "shows what's in a mac program", [[
L|which libraries it needs
l|what gets loaded where
D|the name of a library
h|the first header
t|the code
v|for people
V|for people, with names
s=|this section
arch=|only for this processor
]] },
  lipo = { 'puts programs for several processors into one', [[
create|makes one out of several
output=|writes to this file
info|for which processors it is
archs|for which processors it is, only their names
thin=|only for this processor
extract=|only for this processor
remove=|not for this processor
replace=|another one for this processor
verify_arch=|whether it's for this processor
]], one = true },
  plutil = { 'reads and changes .plist files', [[
convert=|into this format, like json or xml1
extract=|gets this value
replace=|changes this value
insert=|adds this value
remove=|removes this value
lint|checks if it's right
p|prints it for people
o=|writes to this file. - is the output
r|easier to read, for json
s|says nothing
raw|only the value
string=|the value is text
bool=|the value is YES or NO
integer=|the value is a number
float=|the value is a number with a point
json=|the value is json
xml=|the value is xml
date=|the value is a date
data=|the value is base64
]], one = true },
  defaults = { 'settings of macs', [[
currentHost|only for this mac
bool boolean|true or false
int integer|a number
float|a number with a point
string|a text
array|a list
array-add|adds to a list
dict|names with values
dict-add|adds names with values
g globalDomain|for all programs
app=|of this program
data|bytes in hex
date|a date
]], subs = true, shared = true, one = true },
  launchctl = { 'starts and stops services on macs', [[
w|remembers it for the next start
k|ends it first if it runs
p|prints its number
F|even if it's turned off
]], subs = true, shared = true },
  osascript = { 'runs applescript', [[
e=|runs this line
l=|which language, like JavaScript
i|stays open
s=|how it looks
]] },
  open = { 'opens a file like a double click, on macs', [[
a=|with this program
b=|with the program with this id
e|with textedit
t|with the usual editor
n|even if it's open already
g|in the background
j|hidden
R|shows it in the finder
W|waits until the program ends
F|without the windows from last time
f|what comes from the input
args|what comes after it are arguments for the program
u|it's a url
h|looks for a header
]] },
  security = { "macs' keychain", [[
w|only the password
s=|the name of the service
a=|the account
k=|the password of the keychain, or this keychain
P=|the password of the file
T=|this program may use it
A|every program may use it
U|changes it if it's there already
S=|which programs may use it, by group
D=|which sort it is
d|only for you
r=|how much to trust it
v|says more
l=|its label
t=|after this many seconds, or which sort
u|locks it after some time
p=|what the certificate is for, like codesigning
g|with the password
f=|the format
o=|writes to this file
]], subs = true },
  spctl = { 'which programs a mac opens', [[
a assess|whether it would open this
v verbose|says more
t= type=|which sort, like exec or install
master-disable|opens everything
master-enable|only opens what's signed
global-disable|opens everything
global-enable|only opens what's signed
status|how it's set
add|always opens this
remove|forgets it
]] },
  xattr = { 'extra attributes of files', [[
d=|removes this attribute
c|removes all attributes
r|what's in the folders too
w|writes an attribute
l|with the values
p|prints a value
x|in hex
-cr|removes all attributes, also in the folders
-dr=|removes this attribute, also in the folders
-rd=|removes this attribute, also in the folders
-rc|removes all attributes, also in the folders
]] },
  hdiutil = { 'disk images of macs', [[
volname=|the name of the disk
srcfolder=|with what's in this folder
ov|overwrites the old one
format=|which sort, like UDZO
size=|how large
fs=|which file system
nobrowse|doesn't show it in the finder
readonly|only for reading
readwrite|also for writing
mountpoint=|in this folder
noverify|doesn't check it
noautoopen|doesn't open a window
o=|writes to this file
quiet|says nothing
force|even if something uses it
plist|as a .plist
imagekey|a setting
layout=|which sort of partitions
]], subs = true, shared = true, one = true },
  xhost = { 'who may open windows here' },
  ulimit = { 'how much a process may take', [[
n?|how many files it may open
u?|how many processes the user may have
c?|how large core dumps may be. 0 is none
s?|how large the stack may be, in KiB
v?|how much memory, in KiB
m?|how much real memory, in KiB
f?|how large files may be
l?|how much memory may never leave to the disk, in KiB
t?|how many seconds of cpu time
d?|how much memory for data, in KiB
a|shows everything
S|only the limit that counts now
H|only the highest limit
]] },
  umask = { 'which rights new files don\'t get', [[
S|as letters
p|as a command
]] },
  sha256sum = { 'hashes files', [[
c check|checks the hashes in a file
b binary|as bytes
t text|as text
quiet|only says what's wrong
status|says nothing, only the exit code
ignore-missing|leaves out files that aren't there
strict|fails if a line isn't right
w warn|says which lines aren't right
tag|like on bsd
z zero|a zero byte after each one
]] },
  shasum = { 'hashes files', [[
a= algorithm=|which hash, like 256
c check|checks the hashes in a file
b binary|as bytes
t text|as text
s status|says nothing, only the exit code
q quiet|only says what's wrong
ignore-missing|leaves out files that aren't there
w warn|says which lines aren't right
U UNIVERSAL|line ends don't matter
]] },
  gpg = { 'encrypts and signs', [[
d decrypt|decrypts
e encrypt|encrypts for somebody
s sign|signs
c symmetric|encrypts with a password
b detach-sign|the signature goes into its own file
a armor|as text
r= recipient=|for this person
u= local-user=|with this key of yours
o= output=|writes to this file
k list-keys list-public-keys|lists keys
K list-secret-keys|lists your own keys
import|adds keys
export|prints keys
export-secret-keys|prints your own keys, private ones
verify|checks a signature
clearsign clear-sign|signs a text that stays readable
gen-key generate-key|makes a key
full-generate-key full-gen-key|makes a key and asks more
quick-generate-key quick-gen-key|makes a key and asks little
delete-keys delete-key|deletes keys
delete-secret-keys delete-secret-key|deletes your own keys
edit-key|changes a key
keyserver=|this server for keys
recv-keys receive-keys|gets keys from the server
send-keys|sends keys to the server
search-keys|looks for keys on the server
refresh-keys|gets keys again
fingerprint|with fingerprints
dearmor|turns text into bytes
enarmor|turns bytes into text
batch|asks nothing
yes|overwrites files without asking
no|says no to everything
no-tty|doesn't use the terminal
q quiet|says less
v verbose|says more
homedir=|another folder than ~/.gnupg
passphrase=|the password, others can see it
passphrase-fd=|reads the password from this descriptor
passphrase-file=|reads the password from this file
pinentry-mode=|how to ask for the password, like loopback
status-fd=|says for programs what happens
with-colons|for programs
keyid-format=|how ids look, like long
with-fingerprint|with fingerprints
trust-model=|whom to trust, like always
always-trust|trusts every key
default-key=|this key of yours
no-default-keyring|without your usual keys
keyring=|the keys from this file
import-ownertrust|adds whom you trust
export-ownertrust|prints whom you trust
list-packets|shows what's inside
cipher-algo=|which cipher
digest-algo=|which hash
s2k-digest-algo=|which hash for the password
card-status|what's on your card
use-agent|with the agent
allow-secret-key-import|also adds private keys
show-keys|shows the keys in a file without adding them
export-ssh-key|as an ssh key
print-md=|hashes a file
]] },
  htpasswd = { 'passwords for a web server', [[
c|makes a new file, and overwrites an old one
b|the password is in the command
B|with bcrypt
n|prints it instead of writing it
i|reads the password from the input
C=|rounds of bcrypt
m|with md5
s|with sha-1
d|with crypt
p|without hashing
D|deletes a user
v|checks a password
]] },
  wg = { 'wireguard, a vpn' },
  ufw = { 'a simple firewall', [[
force|doesn't ask
dry-run|only says what it would do
]] },
  tmux = { 'several terminals in one', [[
d|in the background. with attach: closes it elsewhere
s=|a name for the session, or from this pane
t=|this session, window or pane
S=|this socket
L=|the name of the socket
f=|reads these settings
A|goes there if it's open already
n=|a name for the window
c=|in this folder
h|next to each other
v|below each other
g|for all sessions
a|adds to it, or for all others
u|with utf-8, or takes a setting back
2|with 256 colors
F=|how each line looks
p|prints it
q|says nothing if there's no such setting
r|again and again, or takes a key back
E|ends when the command ends
P|prints where it is
x=|how wide
y=|how high
e=|sets a variable
l=|how large
b=|which buffer, or in the background
C|as text for programs
V|which version it is
X|a command for the copy mode
Z|as large as the window
]], subs = true, shared = true },
  ['tmux new-session'] = { 'opens a session' },
  ['tmux attach'] = { 'goes back to a session' },
  ['tmux send-keys'] = { 'types into a pane', [[
l|exactly these letters
R|resets the terminal
N=|this many times
H|codes of letters in hex
t=|into this pane
X|a command for the copy mode
]] },
  ['tmux capture-pane'] = { "what's on the screen", [[
p|prints it
e|with colors
S=|from this line on. - is the start
E=|up to this line. - is the end
J|puts lines back together that were too long
t=|this pane
b=|into this buffer
C|other escape codes as text
]] },
  ['tmux split-window'] = { 'two panes instead of one' },
  ['tmux display-message'] = { 'says something', [[
p|prints it
t=|about this pane
d=|for this many milliseconds
]] },
  screen = { 'several terminals in one', [[
S=|a name for it
d|closes it elsewhere
r|goes back to it
R|goes back to it, or starts it
m|even if you're in one already
L|writes a log
x|goes to it, even if it's open elsewhere
X|sends a command to it
ls list|lists them
wipe|forgets those that are gone
p=|this window
t=|a title
s=|this shell
c=|reads these settings
h=|this many lines to scroll back
q|says nothing
U|with utf-8
-dm|starts in the background
-dmS=|starts in the background, with this name
]] },

  -- the shell itself
  exit = { 'ends the shell. 0 means it went well' },
  yes = { 'prints y again and again, for commands that ask' },
  clear = { 'empties the terminal' },
  getopt = { 'takes flags apart in scripts', [[
o= options=|which letters there are. a : after one takes a value
l= longoptions= long=|which long names there are
n= name=|who says what's wrong
u unquoted|without quotes
a alternative|long names may have one dash
]] },
  unalias = { 'forgets a short name', [[
a|all of them
]] },
  sh = { 'runs shell commands', [[
c!|runs this
s|reads commands from the input. what comes after it are arguments
e|stops when a command fails
u|variables that don't exist are errors
x|prints every command before it runs
n|only checks if it's written right
v|prints every line it reads
i|asks for commands
l login|like a fresh login
o=|turns an option on, like pipefail
O=|turns a shopt option on
f|* doesn't turn into file names
r|may do less
p|keeps extra rights
C|> doesn't overwrite files
noprofile|without the settings for a login
norc|without ~/.bashrc
rcfile= init-file=|reads this instead of ~/.bashrc
posix|sticks to the standard
version|which version it is
dump-strings|lists texts for translating
-ec!|runs this, and stops when a command fails
-ex|stops when a command fails, and prints every command
-lc!|runs this like after a fresh login
-ic!|runs this with your usual settings
no-rcs|without the settings, in zsh
]], stop = true, rest = 'what comes after it goes to the script' },
  read = { 'reads a line into variables', [[
r|a \ stays a \
p=|asks this first
s|doesn't show what you type
n=|only this many letters
N=|exactly this many letters
t=|gives up after this many seconds
d=|up to this letter instead of the end of the line. '' is a zero byte
a=|every word into an array
e|you can move around while typing
i=|this is there already, with -e
u=|from this file descriptor
q|zsh: y or n
k?|zsh: only this many letters
A|zsh: every word into an array
]] },
  declare = { 'makes variables', [[
a|an array
A|an array with names
i|a number
r|can't be changed anymore
x|for programs that get started from here
l|always in lower case
u|always in upper case
n|another name for a variable
g|for the whole script, not only this function
p|shows how it was made
f|functions
F|only the names of functions
t|with trap in functions
I|keeps the value from outside
]] },
  export = { 'makes variables for programs that get started from here', [[
n|not for them anymore
p|lists them
f|a function
]] },
  readonly = { "variables that can't change", [[
a|an array
A|an array with names
f|a function
p|lists them
]] },
  unset = { 'forgets variables and functions', [[
f|a function
v|a variable
n|the name itself, not what it points to
]] },
  mapfile = { 'reads lines into an array', [[
t|without line ends
d=|up to this letter instead of the end of the line. '' is a zero byte
n=|at most this many
O=|starts at this place in the array
s=|leaves out the first ones
u=|from this file descriptor
C=|runs this from time to time
c=|how often
]] },
  shopt = { 'options of bash', [[
s|turns it on
u|turns it off
q|only the exit code
p|as commands
o|the options of set
]] },
  setopt = { 'options of zsh' },
  trap = { 'runs something when a signal comes or the script ends', [[
l|lists the signals
p|shows what runs when
]] },
  echo = { 'prints text', [[
n|without a line end
e|\n and others count
E|\n and others stay as they are
-ne -en|\n and others count, and there's no line end
]] },
  printf = { 'prints text with a format', [[
v=|into this variable
]] },
  command = { 'runs a program, not a function or alias with this name', [[
v|what would run. it fails if there's nothing
V|what would run, in words
p|only looks in the usual folders
]], stop = true },
  type = { 'what a name stands for', [[
t|only one word, like function or file
p|only where the program is
P|where the program is, even if there's a function
a|all of them
f|no functions
q|only the exit code
]] },
  which = { 'where a program is', [[
a|all of them
s|only the exit code
]] },
  hash = { 'remembers where programs are', [[
r|forgets everything
d|forgets this one
t|where it is
p=|it's here
]] },
  exec = { 'the shell turns into this program', [[
a=|under this name
c|without variables
l|like a fresh login
]], stop = true },
  source = { 'runs a script in this shell' },
  eval = { 'runs text as a command' },
  wait = { 'waits for what runs in the background', [[
n|for the next one that ends
p=|writes which one it was into this variable
f|until it's really over
]] },
  jobs = { 'what runs in the background', [[
p|only the process ids
l|with process ids
r|only what runs
s|only what's stopped
n|only what changed
]] },
  disown = { "the shell forgets what runs in the background, so it goes on", [[
h|only keeps it going when the terminal closes
a|all of them
r|only what runs
]] },
  getopts = { 'reads the flags of a script' },
  history = { 'what you typed before', [[
c|forgets everything
d=|forgets this one
a|writes it to the file
r|reads it from the file
w|writes everything to the file
n|reads what's new in the file
]] },
  alias = { 'a short name for a command', [[
p|lists them
g|zsh: everywhere in a line
s|zsh: for files that end like this
]] },
  pushd = { 'goes to a folder and remembers this one', [[
n|only remembers it
]] },
  popd = { 'goes back' },
  bind = { 'keys in bash' },
  complete = { 'what tab does in bash', [[
F=|asks this function
W=|one of these words
C=|asks this command
o=|a setting, like nospace
f|files
d|folders
c|commands
A=|this sort
r|forgets it
p|lists them
G=|files like this
X=|not these
P=|in front of it
S=|after it
u|users
v|variables
]] },
  compgen = { 'lists what tab could write', [[
W=|one of these words
A=|this sort
f|files
d|folders
c|commands
v|variables
F=|asks this function
G=|files like this
o=|a setting
P=|in front of it
S=|after it
X=|not these
k|words of the shell
b|commands of the shell
a|aliases
u|users
e|variables for programs
]] },
  stty = { 'settings of the terminal', [[
g|in a form it can read again
a|everything
F= file=|of this terminal
echo|doesn't show what you type
f=|of this terminal, on macs
icanon|every key right away, not only at the end of a line
]] },
  tput = { 'moves the cursor and changes colors', [[
T=|for this sort of terminal
S|reads commands from the input
]] },
  logger = { 'writes into the log of the system', [[
t= tag=|with this name
p= priority=|this bad, like user.err
s stderr|also prints it
i id?|with the process id
f= file=|what's in this file
n= server=|on this computer
P= port=|on this port
]] },
  flock = { 'runs a command only once at a time', [[
n nonblock nb|gives up if it's locked
w= timeout= wait=|gives up after this many seconds
x exclusive e|only one at a time, that's how it is anyway
s shared|several can read
u unlock|unlocks it
c= command=|this command in a shell
E= conflict-exit-code=|the exit code if it's locked
F no-fork|without a process in between
o close|the command doesn't keep the lock
verbose|says more
]], wrap = 1 },
  parallel = { 'runs a command for many things at the same time', [[
j= jobs=|this many at the same time. 0 is as many as it can
k keep-order|the output in the order of the input
will-cite|doesn't ask for a citation
bar|a progress bar
progress|how far it is
eta|when it will be done
halt=|when to stop, like now,fail=1
joblog=|writes what ran to this file
resume|goes on where it stopped
retries=|tries this many times
timeout=|gives up on one after this long
dry-run|only prints the commands
colsep=|what splits columns
a= arg-file=|reads from this file
link|one from each list together
pipe|splits the input
block=|how large the pieces are
X|as many arguments as fit
n= max-args=|this many arguments each time
N=|this many arguments each time
0 null|zero bytes split the input
q quote|protects what the shell would change
S= sshlogin=|on these computers
tag|with the argument in front of each line
lb line-buffer|line by line
no-notice|doesn't ask for a citation
g group|one output after the other
u ungroup|mixes the output
m|as many arguments as fit
semaphore|counts how many run
v verbose|prints the commands
t|prints the commands
]], stop = true },
  bc = { 'calculates', [[
l mathlib|with sine, logarithm and others, and 20 digits after the point
q quiet|doesn't say hello
i interactive|asks for math
s standard|sticks to the standard
w warn|warns about what isn't in the standard
]] },
  man = { 'how to use a command', [[
k|searches
f|only one line about it
a|all of them, one after the other
w|only where the file is
P=|shows it with this program
S= s=|only in this part
]] },
  mysql = { 'talks to a mysql or mariadb database', [[
h= host=|on this computer
u= user=|as this user
p? password?|the password, right after it. without one it asks
P= port=|the port
D= database=|this database
e= execute=|runs this sql
N skip-column-names|without the names of columns
B batch|with tabs, for files
s silent|says less
r raw|doesn't escape anything
S= socket=|this socket
protocol=|how to connect, like tcp
f force|goes on after errors
v verbose|says more
t table|as a table
H html|as html
X xml|as xml
defaults-file=|only reads these settings
defaults-extra-file=|also reads these settings
default-character-set=|which character set
connect-timeout=|gives up after this many seconds
ssl-mode=|whether to encrypt
ssl-ca=|trusts the certificates in this file
skip-ssl|without encryption
A no-auto-rehash|starts faster
local-infile?|may load files from here
init-command=|runs this sql first
G vertical|one column per line
E|one column per line
]] },
  mysqldump = { 'a copy of a mysql or mariadb database', [[
h= host=|on this computer
u= user=|as this user
p? password?|the password, right after it. without one it asks
P= port=|the port
single-transaction|everything as it was at the start, without locking
quick|row by row, for large tables
lock-tables|locks the tables of a database
skip-lock-tables|without locking
lock-all-tables x|locks everything
routines R|with functions and procedures
triggers|with triggers
events E|with events
no-data d|only how tables look
no-create-info t|only the rows
no-create-db n|without creating the database
databases B|these databases
all-databases A|everything
add-drop-table|deletes old tables first
add-drop-database|deletes the old database first
extended-insert e|many rows in one insert
skip-extended-insert|one insert for each row
complete-insert c|with the names of columns
hex-blob|bytes in hex
ignore-table=|not this table
where= w=|only these rows
result-file= r=|writes to this file
column-statistics=|0 is for older servers
set-gtid-purged=|what happens with gtids
no-tablespaces y|without tablespaces
master-data?|with the place in the log, for copies
source-data?|with the place in the log, for copies
skip-comments|without comments
compact|without comments and more
default-character-set=|which character set
max-allowed-packet=|how large one row may be
opt|the usual settings, that's how it is anyway
skip-opt|without the usual settings
defaults-extra-file=|also reads these settings
protocol=|how to connect, like tcp
S= socket=|this socket
v verbose|says more
f force|goes on after errors
]] },
  psql = { 'talks to a postgres database', [[
h= host=|on this computer, or the folder of the socket
p= port=|the port
U= username=|as this user
d= dbname=|this database, or an address like postgres://...
c= command=|runs this sql
f= file=|runs this file
t tuples-only|only the rows
A no-align|without a table
-At -tA -qAt -tAq -qtA -Atq|only the rows, nothing else
F= field-separator=|what's between columns
R= record-separator=|what's between rows
q quiet|says less
v= set= variable=|sets a variable, like ON_ERROR_STOP=1
X no-psqlrc|without ~/.psqlrc
1 single-transaction|everything or nothing
w no-password|never asks for the password
W password|asks for the password
l list|lists databases
o= output=|writes to this file
a echo-all|prints everything it reads
e echo-queries|prints the sql it runs
b echo-errors|prints sql that failed
E echo-hidden|prints the sql after \d and others
x expanded|one column per line
H html|as html
csv|as csv
P= pset=|a setting for how it looks
0 record-separator-zero|zero bytes between rows
z field-separator-zero|zero bytes between columns
n no-readline|without history and tab
s single-step|asks before each command
S single-line|every line is a command
L= log-file=|also writes to this file
V version|which version it is
-tAc= -Atc= -qAtc= -Atqc= -tAqc=|runs this sql and prints only the rows
]] },
  pg_dump = { 'a copy of a postgres database', [[
h= host=|on this computer
p= port=|the port
U= username=|as this user
d= dbname=|this database
F= format=|c is one packed file, p is sql, d is a folder, t is tar
-Fc|one packed file, for pg_restore
-Fp|as sql
-Fd|as a folder
-Ft|as a tar file
f= file=|writes to this file
O no-owner|without who owns what
x no-privileges no-acl|without who may do what
s schema-only|only how tables look
a data-only|only the rows
c clean|deletes old things first
C create|creates the database first
if-exists|with -c: also fine if it isn't there
t= table=|only this table
T= exclude-table=|not this table
exclude-table-data=|this table without its rows
n= schema=|only this schema
N= exclude-schema=|not this schema
j= jobs=|this many tables at the same time
Z= compress=|how much to pack it
inserts|with inserts instead of copy
column-inserts|with inserts and the names of columns
on-conflict-do-nothing|rows that are there already don't matter
no-comments|without comments
no-publications|without publications
no-subscriptions|without subscriptions
no-tablespaces|without tablespaces
no-security-labels|without security labels
disable-triggers|triggers wait while the rows come back
E= encoding=|which character set
b blobs large-objects|with large objects
B no-blobs|without large objects
W password|asks for the password
w no-password|never asks for the password
v verbose|says more
serializable-deferrable|waits until everything fits together
lock-wait-timeout=|gives up after waiting this long
quote-all-identifiers|all names in quotes
section=|only this part
snapshot=|as it was at this moment
strict-names|fails if there's no such table
]] },
  pg_restore = { 'puts a copy back into postgres', [[
single-transaction 1|everything or nothing
exit-on-error e|stops at the first error
L= use-list=|only what's in this list
l list|lists what's in it
]], also = 'pg_dump' },
  sqlite3 = { 'talks to an sqlite database', [[
json|as json
csv|as csv
header|with the names of columns
noheader|without the names of columns
column|as a table
line|one column per line
list|with | between columns
separator=|what's between columns
cmd=|runs this first
batch|without asking
bail|stops at the first error
init=|runs this file first
readonly|only for reading
tabs|with tabs between columns
box|as a table with lines
markdown|as a markdown table
table|as a table
html|as html
quote|like in sql
nullvalue=|what an empty value looks like
echo|prints the commands
version|which version it is
safe|nothing that could harm
]], one = true },
  ['redis-cli'] = { 'talks to a redis server', [[
h=|on this computer
p=|the port
a= pass=|the password
u=|an address like redis://...
n=|which database
x|the last argument comes from the input
r=|this many times
i=|waits this many seconds between them
raw|without quotes
no-raw|with quotes
csv|as csv
c|follows to other servers of a cluster
s=|this socket
tls|encrypted
cacert=|trusts the certificates in this file
cert=|the client certificate
key=|its key
insecure|doesn't check the certificate
user=|as this user
eval=|runs this script
scan|lists the keys
pattern=|only keys like this
stat|numbers about the server, again and again
latency|how long the server takes
latency-history|how long the server takes, over time
bigkeys|finds the largest keys
memkeys|finds the keys that take the most memory
hotkeys|finds the keys that are used the most
pipe|many commands at once
rdb=|gets a copy
cluster|commands for a cluster
no-auth-warning|doesn't warn about the password in the command
monitor|shows every command
3|with the newer protocol
2|with the older protocol
ldb|a debugger for scripts
]] },
  mongodump = { 'a copy of a mongodb database', [[
uri=|an address like mongodb://...
host= h=|on this computer
port=|the port
u= username=|as this user
p= password=|the password
db= d=|this database
collection= c=|only this collection
o= out=|into this folder
archive?|as one file
gzip|packed
q= query=|only these documents
excludeCollection=|not this collection
authenticationDatabase=|where the user is known
oplog|with what happens meanwhile
numParallelCollections= j=|this many at the same time
]] },
  aws = { "amazon's cloud", [[
region=|in this region
profile=|with this login
output=|how it looks: json, text, table or yaml
query=|picks something, like Stacks[0].StackId
no-cli-pager|doesn't stop after each page
no-paginate|only the first page
endpoint-url=|another server, like one for tests
no-verify-ssl|doesn't check the certificate
no-sign-request|without logging in
debug|says everything
cli-input-json=|the arguments as json
cli-binary-format=|how bytes are written, like raw-in-base64-out
generate-cli-skeleton?|shows which arguments there are
recursive|what's in the folders too
delete|deletes there what's gone here
exclude=|not files like this
include=|but files like this
acl=|who can see it, like public-read
cache-control=|how long others may keep it
content-type=|which sort of file it is
quiet|says nothing
only-show-errors|only errors
dryrun|only says what it would do
sse?|encrypted over there
storage-class=|how it's kept, like GLACIER
human-readable|sizes like 1.5 MiB
summarize|with a sum
force|even if there's something in it
function-name=|which function
payload=|what it gets
invocation-type=|whether to wait, Event doesn't
log-type=|Tail also prints the log
zip-file=|the code
stack-name=|which stack
template-file= template-body=|the template
parameters=|values for the template
parameter-overrides=|values for the template
capabilities=|what the template may do, like CAPABILITY_IAM
no-fail-on-empty-changeset|also fine if nothing changes
cluster=|which cluster
service=|which service
services=|which services
task-definition=|which task
force-new-deployment|starts it again
desired-count=|this many
launch-type=|ec2 or fargate
instance-ids=|which computers
image-id=|which image
instance-type=|how large, like t3.micro
key-name=|which ssh key
security-group-ids=|which firewall rules
subnet-id=|which network
filters=|only some, like Name=...,Values=...
tag-specifications=|its tags
tags=|its tags
secret-id=|which secret
secret-string=|the secret
with-decryption|decrypted
name=|its name
value=|its value
type=|which sort
overwrite|even if it's there
role-arn=|which role
role-session-name=|a name for it
duration-seconds=|how long it's good for
policy-arn=|which policy
policy-document=|the policy
bucket=|which bucket
key=|the name of the file
body=|this file
prefix=|only names that start like this
delimiter=|/ groups by folder
max-items=|at most this many
table-name=|which table
item=|what to write
key-condition-expression=|which rows
expression-attribute-values=|values for that
log-group-name=|which log
follow|waits for more
since=|only from this time on, like 1h
filter-pattern=|only lines like this
topic-arn=|which topic
message=|the message
queue-url=|which queue
message-body=|the message
distribution-id=|which distribution
paths=|which files, like "/*"
username=|the name
password-stdin|reads the password from the input
registry-ids=|which registries
repository-name=|which repository
hosted-zone-id=|which zone
change-batch=|what to change
rest-api-id=|which api
stage-name=|which stage
]], subs = true, shared = true },
  ['aws s3'] = { 'files in s3', nil, subs = true, shared = true, also = 'aws' },
  ['aws s3 sync'] = { 'makes both sides the same', nil, also = 'aws' },
  ['aws s3 cp'] = { 'copies files', nil, also = 'aws' },
  gcloud = { "google's cloud", [[
project=|in this project
region=|in this region
zone=|in this zone
format=|how it looks, like json or value(name)
filter=|only some
quiet q|doesn't ask
account=|as this user
impersonate-service-account=|acts as this account
verbosity=|how much it says
allow-unauthenticated|everybody can use it
no-allow-unauthenticated|only for people who are logged in
image=|which image
source=|from this folder
platform=|managed is cloud run itself
memory=|at most this much memory
cpu=|this many processors
timeout=|gives up after this long
concurrency=|this many requests at the same time
min-instances=|at least this many run
max-instances=|at most this many run
set-env-vars=|sets variables
update-env-vars=|changes variables
set-secrets=|variables out of secrets
service-account=|as this account
port=|the port in the container
no-traffic|nobody gets there yet
to-latest|everybody gets the newest one
tag= t=|a name for it
config=|reads this file
substitutions=|values for the file
async|doesn't wait
limit=|at most this many
sort-by=|in this order
member=|who
role=|may do what
machine-type=|how large, like e2-medium
num-nodes=|this many
key-file=|the key of the account
location=|where
runtime=|which language, like nodejs22
trigger-http|starts by a url
entry-point=|the function in the code
gen2|the second generation
data-file=|what's in this file
version=|this version
cluster=|which cluster
tunnel-through-iap|without a public address
command=|runs this command
]], subs = true, shared = true },
  az = { "microsoft's cloud", [[
g= resource-group=|in this group
n= name=|its name
l= location=|where
o= output=|how it looks: json, tsv, table or yaml
query=|picks something, like [].id
subscription=|in this subscription
only-show-errors|no warnings
debug|says everything
verbose|says more
sku=|how large or which plan
yes y|doesn't ask
no-wait|doesn't wait
ids=|which ones, by id
tags=|its tags
service-principal|logs in as a program
u= username=|the name
p= password=|the password
tenant= t=|which company
identity|logs in as the computer itself
use-device-code|types a code in the browser
allow-no-subscriptions|also without a subscription
scope=|where it counts
role=|may do what
assignee=|who
template-file= f=|the template
parameters=|values for the template
settings=|its settings
image=|which image
account-name=|which storage account
container-name= c=|which container
file=|this file
auth-mode=|how to log in, like login
overwrite|even if it's there
vault-name=|which vault
value=|its value
admin-username=|the name of the admin
generate-ssh-keys|makes ssh keys if they're missing
overwrite-existing|even if it's there
attach-acr=|may get images from this registry
src= src-path=|from here
type=|which sort
is-linux|with linux
runtime=|which language
]], subs = true, shared = true },

  -- pictures, sound, texts
  brotli = { 'makes files smaller, mostly for websites', [[
d decompress|unpacks
k keep|keeps the file
j rm|deletes the file afterwards
f force|overwrites
q= quality=|0 to 11. 11 is the smallest and slowest
Z best|as small as it gets
#|0 is the fastest, 9 is small
o= output=|the file to write
c stdout|prints it
t test|only checks the file
w= lgwin=|how far it looks back
v verbose|says more
n no-copy-stat|with new times and modes
S= suffix=|another ending than .br
]] },
  say = { 'reads a text to you, on macs', [[
v= voice=|with this voice. ? lists them
r= rate=|this many words a minute
o= output-file=|into this file
f= input-file=|reads this file
i interactive?|marks each word
]] },
  textutil = { 'turns word, rtf and html into each other, on macs', [[
convert=|into this, like html or txt
output=|the file to write
stdout|prints it
info|what's known about the file
cat=|puts files together
inputencoding=|which letters it has
encoding=|which letters it gets
]], one = true },
  pbcopy = { 'puts what it reads into the clipboard, on macs' },
  pbpaste = { 'prints the clipboard, on macs' },
  ['xdg-open'] = { 'opens a file or address like a double click, on linux' },
  xclip = { 'the clipboard, on linux', [[
-selection= -sel=|which one. clipboard is ctrl+c, primary is what's marked
-o -out|prints it
-i -in|puts it in
-t= -target=|what sort, like image/png
-rmlastnl|without the last line end
-d= -display=|on this screen
]] },
  xsel = { 'the clipboard, on linux', [[
b clipboard|the one of ctrl+c
p primary|what's marked
i input|puts it in
o output|prints it
a append|adds to it
c clear|empties it
]] },
  ['wl-copy'] = { 'puts what it reads into the clipboard, on wayland', [[
p primary|for the middle button of the mouse
n trim-newline|without the last line end
o paste-once|only for one time
c clear|empties it
t= type=|what sort, like image/png
f foreground|waits until something else is copied
]] },
  ['wl-paste'] = { 'prints the clipboard, on wayland', [[
p primary|what's marked
n no-newline|without a line end
l list-types|which sorts it has
t= type=|this sort, like image/png
w& watch&|runs a command each time something is copied
]] },
  ffmpeg = { 'changes videos and sound', [[
i=|the input
y|overwrites files without asking
n|never overwrites files
c= codec=|how to encode everything. copy keeps it as it is
c:v= vcodec= codec:v=|how to encode the picture. copy keeps it as it is
c:a= acodec= codec:a=|how to encode the sound. copy keeps it as it is
c:s=|how to encode subtitles
b:v=|this many bits a second for the picture
b:a= ab=|this many bits a second for the sound
b=|this many bits a second
crf=|how good it looks. lower is better and larger, 18 to 28 is usual
preset=|slower makes smaller files
tune=|for what sort of picture, like film or animation
profile:v=|which features the player needs
level=|which player can play it
pix_fmt=|how colors are kept. yuv420p plays everywhere
vf= filter:v=|changes the picture, like scale=1280:-1
af= filter:a=|changes the sound, like volume=2
filter_complex= lavfi=|changes several inputs together
map=|which stream goes into the output
r=|this many pictures a second
s=|this size, like 1280x720
ss=|starts at this time
t=|this long
to=|stops at this time
sseof=|starts this long before the end
an|without sound
vn|without a picture
sn|without subtitles
dn|without data
f=|the format, like mp4 or null
ar=|how often sound gets measured, like 44100
ac=|how many channels, 2 is stereo
aspect=|the shape, like 16:9
loop=|how often it repeats, 0 is forever for gifs
stream_loop=|reads the input again this many times, -1 is forever
shortest|ends with the shortest input
movflags=|+faststart starts playing before everything is loaded
vframes= frames:v=|only this many pictures
q:v= qscale:v=|how good it looks, lower is better
q:a=|how good it sounds
g=|a full picture at least every this many
bf=|this many pictures that need the ones around them
maxrate=|at most this many bits a second
bufsize=|over how much that gets measured
threads=|this many threads
hide_banner|without the first lines
loglevel= v=|how much it says, like error
stats|shows progress
nostats|doesn't show progress
progress=|writes progress for programs
nostdin|doesn't listen to keys
re|reads the input as fast as it plays
framerate=|this many pictures a second in the input
start_number=|the first number of the pictures
pattern_type=|glob takes names with *
safe=|0 also takes any path in a list
metadata=|writes this into the file
map_metadata=|-1 leaves out what's written in the file
map_chapters=|-1 leaves out chapters
hwaccel=|decodes on the graphics card
disposition:s:0=|which subtitles show up
strict=|-2 allows what's still being tried out
max_muxing_queue_size=|how much may wait
fflags=|settings for reading
avoid_negative_ts=|what to do with times below zero
vsync= fps_mode=|what happens with pictures that come at the wrong time
x264-params=|settings for x264
x265-params=|settings for x265
tag:v=|the name of the codec in the file. hvc1 is for apple
pass=|first or second time, for an exact size
hls_time=|how long each piece is
hls_list_size=|how many pieces the list has, 0 is all
hls_segment_filename=|names of the pieces
hls_playlist_type=|vod or event
encoders|lists what it can encode
decoders|lists what it can decode
codecs|lists codecs
formats|lists formats
filters|lists filters
version|which version it is
]], one = true },
  ffprobe = { "what's in a video or sound file", [[
v= loglevel=|how much it says, like error
show_entries=|only these things, like format=duration
show_format|about the file
show_streams|about picture and sound
show_frames|about every picture
show_packets|about every packet
of= print_format= output_format=|how it looks, like json
select_streams=|only this stream, like v:0
i=|the input
count_frames|counts the pictures
count_packets|counts the packets
hide_banner|without the first lines
sexagesimal|times like 0:01:30
pretty|easier to read
]], one = true },
  magick = { 'changes pictures', [[
resize=|this size, like 800x600 or 50%
scale=|this size, simple and fast
sample=|this size, without mixing colors
thumbnail=|this size, for small pictures
quality=|how good it looks, up to 100
strip|without what's written in the picture, like the place
crop=|cuts this piece out, like 100x100+10+10
gravity=|where things go, like center
extent=|this size, with space around it
background=|the color behind it
flatten|everything in one layer
rotate=|turns it
auto-orient|turns it the way the camera was held
flip|upside down
flop|left and right change places
format=|which format, or how each line looks
density=|dots per inch, for pdfs
colorspace=|how colors are kept, like gray
colors=|at most this many colors
depth=|bits for each color
alpha=|what happens with see-through parts
transparent=|this color gets see-through
fuzz=|how much colors may differ
trim|cuts off empty edges
repage|forgets where the cut was
+repage|forgets where the cut was
border=|an edge this wide
bordercolor=|the color of the edge
blur=|blurs it
sharpen=|sharpens it
unsharp=|sharpens it
negate|turns colors around
threshold=|only black and white
monochrome|only black and white
normalize|makes better use of light and dark
level=|what counts as black and white
modulate=|light, color and tone, in percent
annotate=|writes text on it
font=|this font
pointsize=|how large text is
fill=|the color of text and shapes
stroke=|the color of lines
draw=|draws something
size=|how large a new picture is
composite|puts one picture on another
compose=|how they mix
geometry=|how large and where
tile=|how many next to each other
append|below each other
+append|next to each other
delay=|how long each picture of a gif shows, in 1/100 seconds
loop=|how often a gif repeats, 0 is forever
layers=|how a gif is put together, like optimize
coalesce|every picture of a gif in full
interlace=|loads step by step
define=|a setting for a format
set=|writes something into it
profile=|with this color profile
verbose|says more
+profile=|without this
units=|what density counts in
channel=|only this color
separate|every color on its own
]], one = true },
  pandoc = { 'turns documents into other formats', [[
f= from= read=|the format it comes from
t= to= write=|the format it turns into
o= output=|writes to this file
s standalone|a whole document, not only a piece
c= css=|with this stylesheet
toc table-of-contents|with a list of contents
toc-depth=|how deep that list goes
N number-sections|with numbers for headings
template=|with this template
V= variable=|a value for the template
M= metadata=|a value about the document
metadata-file=|values from this file
self-contained|one file with everything in it
embed-resources|one file with everything in it
pdf-engine=|what makes the pdf
filter= F=|changes it with this program
L= lua-filter=|changes it with this script
wrap=|whether long lines get broken: auto, none or preserve
columns=|how long lines are
highlight-style=|the colors of code
no-highlight|code without colors
syntax-highlighting=|the colors of code
mathjax?|math with mathjax
katex?|math with katex
citeproc C|with a list of sources
bibliography=|the sources
csl=|how sources look
resource-path=|also looks for pictures here
extract-media=|pictures go into this folder
reference-doc=|looks like this document
shift-heading-level-by=|makes headings smaller or larger
A= include-after-body=|puts this file after it
B= include-before-body=|puts this file in front
H= include-in-header=|puts this file into the head
i incremental|lists show up one by one, for slides
top-level-division=|what the first headings are, like chapter
ascii|only ascii
markdown-headings=|# or lines under headings: atx or setext
reference-links|links at the end
eol=|lf or crlf
quiet|no warnings
fail-if-warnings|warnings are errors
d= defaults=|settings from this file
number-offset=|headings start at this number
slide-level=|which headings start a new slide
]] },
  ['yt-dlp'] = { 'downloads videos', [[
f= format=|which quality, like bestvideo+bestaudio
F list-formats|lists what there is
x extract-audio|only the sound
audio-format=|the sound as this, like mp3
audio-quality=|how good it sounds, 0 is best
o= output=|the name of the file, like %(title)s.%(ext)s
P= paths=|into this folder
no-playlist|only this video
yes-playlist|the whole list
playlist-items= I=|only these from the list
playlist-start=|starts at this one
playlist-end=|stops at this one
write-subs write-sub|with subtitles
write-auto-subs write-auto-sub|with subtitles that a computer wrote
sub-langs= sub-lang=|which languages
sub-format=|which format they have
convert-subs=|turns them into this format
embed-subs|puts them into the video
embed-thumbnail|puts the picture into the file
embed-metadata add-metadata|writes title and more into the file
write-thumbnail|with the picture
write-info-json|with everything about it as json
skip-download|without the video itself
merge-output-format=|puts it together as this, like mp4
remux-video=|turns it into this without losing quality
recode-video=|turns it into this
cookies=|cookies from this file
cookies-from-browser=|cookies from this browser
download-archive=|remembers in this file what's there already
i ignore-errors|goes on after errors
j dump-json|everything about it as json, without downloading
J dump-single-json|everything about it as one json, without downloading
g get-url|only the address of the video
e get-title|only the title
print=|only prints this
s simulate|doesn't download
q quiet|says less
v verbose|says more
no-warnings|no warnings
r= limit-rate=|at most this fast, like 1M
N= concurrent-fragments=|this many pieces at the same time
proxy=|goes through this proxy
u= username=|the name
p= password=|the password
U update|updates itself
flat-playlist|only lists what's in a list
match-filter= match-filters=|only some, like "duration < 600"
dateafter=|only after this day
S= format-sort=|what matters most, like res:1080
download-sections=|only this part, like "*0:30-1:00"
restrict-filenames|only simple letters in names
no-overwrites w|doesn't overwrite files
c continue|goes on where it stopped
no-part|without .part files
R= retries=|tries this many times
no-check-certificate no-check-certificates|doesn't check the certificate
extractor-args=|settings for a site
user-agent=|what it calls itself
referer=|the page it says it comes from
a= batch-file=|reads addresses from this file
newline|every progress on a new line
progress|shows progress
no-progress|doesn't show progress
ffmpeg-location=|where ffmpeg is
postprocessor-args= ppa=|flags for ffmpeg
split-chapters|one file for each chapter
sponsorblock-remove=|cuts out ads
geo-bypass|acts as if it was in another country
]] },
  fzf = { 'picks something from a list', [[
m multi?|several with tab
q= query=|starts with this search
e exact|exactly this text
f= filter=|only prints what fits
1 select-1|doesn't ask if there's only one
0 exit-0|quits if there's nothing
preview=|shows this next to the list, {} is the line
preview-window=|where that goes
bind=|what keys do
height=|how high, like 40%
min-height=|at least this high
reverse|starts at the top
layout=|starts at the top or the bottom
border?|with lines around it
prompt=|what's in front of the search
pointer=|what's in front of the line
marker=|what marks a line
header=|a text above it
header-lines=|the first lines stay
ansi|with colors from the input
delimiter= d=|what splits columns
n= nth=|only searches these columns
with-nth=|only shows these columns
no-sort +s|in the order of the input
tac|the other way around
expect=|also ends with these keys
print-query|prints the search first
print0|a zero byte after each one
read0|zero bytes split the input
no-multi +m|only one
i ignore-case|upper or lower case doesn't matter
+i no-ignore-case|upper and lower case matter
tiebreak=|which one comes first
color=|the colors
cycle|from the end to the start
info=|where the numbers go
no-info|without numbers
history=|remembers searches in this file
phony disabled|doesn't search itself
tmux?|in a popup of tmux
sync|waits for the whole input
style=|how it looks
no-mouse|without the mouse
walker=|which files it lists
]] },
  fd = { 'finds files', [[
t= type=|only this sort: f files, d folders, l links, x programs
e= extension=|only files that end like this
H hidden|hidden files too
I no-ignore|also what .gitignore leaves out
u unrestricted|hidden and ignored files too
E= exclude=|not these
x& exec&|runs this for each file
X& exec-batch&|runs this once with all files
a absolute-path|full paths
d= max-depth=|at most this deep
min-depth=|at least this deep
exact-depth=|exactly this deep
s case-sensitive|upper and lower case matter
i ignore-case|upper or lower case doesn't matter
g glob|with * like in a shell, no regex
F fixed-strings|plain text, no regex
p full-path|looks at the whole path
0 print0|a zero byte after each name
L follow|follows links
S= size=|only this large, like +10M
changed-within= newer=|only what changed since then
changed-before= older=|only what didn't change since then
o= owner=|only from this user
1|only the first
max-results=|only this many
l list-details|with mode, size and date
j= threads=|this many at the same time
c= color=|auto, always or never
base-directory=|in this folder
path-separator=|what's between folders
strip-cwd-prefix?|without ./ in front
no-ignore-vcs|also what .gitignore leaves out
q quiet|only the exit code
one-file-system|only on this disk
format=|how each line looks
prune|doesn't go into folders that fit
]] },
  bat = { 'prints files in color', [[
l= language=|which language it is
p plain|only the text
n number|only with line numbers
A show-all|shows spaces and control characters
r= line-range=|only these lines, like 10:20
H= highlight-line=|marks this line
style=|what's around it
theme=|the colors
paging=|with less or not: auto, never or always
P|doesn't stop after each page
color=|auto, always or never
decorations=|whether to draw what's around it
f force-colorization|in color in any case
d diff|only what changed in git
file-name=|the name for what comes from the input
tabs=|how wide tabs are
wrap=|what happens with long lines
S chop-long-lines|cuts long lines
list-themes|lists the colors
list-languages L|lists the languages
-pp|only the text, without less
]] },
  eza = { 'lists files in color', [[
l long|with mode, size and date
a all|hidden files too
T tree|as a tree
L= level=|how deep
git|with what git says
icons?|with icons
1 oneline|one name per line
r reverse|the other way around
s= sort=|in this order
group-directories-first|folders first
h header|with a first line
g group|with the group
D only-dirs|only folders
f only-files|only files
R recurse|what's in the folders too
d list-dirs treat-dirs-as-files|the folder itself, not what's in it
b binary|sizes like 1.5Ki
B bytes|sizes in bytes
F classify?|a sign after each name
i inode|with the number of the inode
H links|with how many names it has
I= ignore-glob=|not these
git-ignore|not what .gitignore leaves out
no-user|without the owner
no-permissions|without the mode
no-time|without the date
no-filesize|without the size
time-style=|how dates look
color= colour=|auto, always or never
x across|sorted across
G grid|in columns
m modified|when it changed
u accessed|when it was read
U created|when it was made
hyperlink|with links
total-size|with what's in the folders
]] },
  yq = { 'reads and changes yaml', [[
i inplace|changes the file
r unwrapScalar?|without quotes
o= output-format=|as json, yaml, xml, props or csv
p= input-format=|reads json, yaml, xml, props or csv
e exit-status|fails if there's nothing
n null-input|without an input
P prettyPrint|easier to read
I= indent=|this many spaces
j tojson|as json
s= split-exp=|several files
N no-doc|without ---
C colors|in color
M no-colors|not in color
y|the one written in python: as yaml
Y|the one written in python: as yaml, with comments kept
arg=|a value for $name
from-file=|the filter is in this file
f= front-matter=|only the part in front of the text
]] },
  shellcheck = { 'finds mistakes in shell scripts', [[
s= shell=|for this shell
e= exclude=|not these codes
i= include=|only these codes
S= severity=|only this bad or worse: error, warning, info or style
f= format=|how it looks, like gcc or json
x external-sources|also looks into other files
a check-sourced|also checks other files
P= source-path=|where other files are
o= enable=|also this check
C? color?|in color
norc|without .shellcheckrc
rcfile=|reads this file
W= wiki-link-count=|how many links at the end
list-optional|lists checks that are off
V version|which version it is
]] },
  shfmt = { 'formats shell scripts', [[
w write|changes the files
d diff|shows what would change
l list|lists files that aren't formatted
i= indent=|this many spaces, 0 is tabs
-ci case-indent|moves the lines of a case in
-bn binary-next-line|&& and | start the next line
-sr space-redirects|a space after >
-kp keep-padding|keeps extra spaces
-fn func-next-line|{ of a function on its own line
s simplify|makes code simpler
-ln= language-dialect=|for this shell
f find|only lists shell scripts
-mn minify|as small as possible
]] },
  ['clang-format'] = { 'formats c, c++ and others', [[
i|changes the files
style=|which style, like Google or file
n dry-run|only says what isn't right
Werror|fails if something isn't right
fallback-style=|this if there's no .clang-format
lines=|only these lines, like 10:20
assume-filename=|the name for what comes from the input
dump-config|prints the settings
sort-includes|sorts #include lines
verbose|says more
]] },
  ['clang-tidy'] = { 'finds problems in c and c++', [[
p=|the folder with compile_commands.json
checks=|which checks, like -*,bugprone-*
fix|repairs what it can
fix-errors|repairs also if there are errors
fix-notes|repairs with what notes say
header-filter=|also in these headers
warnings-as-errors=|these warnings are errors
config=|the settings
config-file=|reads this file
quiet|says less
format-style=|formats what it repairs
extra-arg=|another flag for the compiler
list-checks|lists the checks
export-fixes=|writes repairs to this file
j=|this many at the same time
use-color|in color
]] },
  ccache = { 'compiles nothing twice', [[
s show-stats|how often it helped
C clear|deletes everything
z zero-stats|sets the numbers to 0
M= max-size=|how large it may get
c cleanup|deletes the oldest
p show-config|prints the settings
o= set-config=|a setting
F= max-files=|how many files
v verbose|says more
V version|which version it is
]] },
  protoc = { 'makes code out of .proto files', [[
I= proto_path=|also looks for .proto files here
go_out=|go code into this folder
go_opt=|a setting for that
go-grpc_out=|go code for grpc into this folder
go-grpc_opt=|a setting for that
python_out=|python code into this folder
java_out=|java code into this folder
cpp_out=|c++ code into this folder
js_out=|javascript into this folder
ts_out=|typescript into this folder
csharp_out=|c# code into this folder
grpc_out=|code for grpc into this folder
plugin=|with this program
descriptor_set_out= o=|a description into this file
include_imports|with what it imports
include_source_info|with comments
experimental_allow_proto3_optional|with optional in proto3
version|which version it is
decode=|reads this message
decode_raw|reads any message
encode=|writes this message
]] },
  claude = { 'claude code', [[
p print|answers once and quits
c continue|goes on with the last talk
r resume?|goes on with an older talk
model=|which model
output-format=|how it answers, like json
allowedTools= allowed-tools=|what it may do without asking
disallowedTools= disallowed-tools=|what it may not do
dangerously-skip-permissions|never asks before it does something
permission-mode=|when it asks
max-turns=|at most this many steps
system-prompt=|instead of its usual instructions
append-system-prompt=|more instructions
mcp-config=|servers with tools, from this file
add-dir=|also this folder
verbose|says more
v version|which version it is
d debug?|says a lot
]] },
  semgrep = { 'finds problems in code', [[
config= f=|which rules
severity=|only this bad
json|as json
sarif|as sarif, for github
error|fails if it finds something
quiet q|says less
exclude=|not these files
include=|only these files
metrics=|whether it sends numbers about its use
o= output=|writes to this file
l= lang=|which language it is
e= pattern=|looks for this
autofix a|repairs what it can
baseline-commit=|only what's new since this commit
max-target-bytes=|not files larger than this
j= jobs=|this many at the same time
timeout=|gives up on a rule after this many seconds
verbose v|says more
validate|only checks the rules
test|tests the rules
]], subs = true, shared = true },
}

return M
