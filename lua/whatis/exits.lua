-- what programs mean with the code they end with, from their own docs and sources, but in my words
local M = {}

-- a name with ~ is a normal english word too, and with ? it only counts for a typed command.
-- a + after the names means that the codes get added up
M.programs = [[
grep, egrep, fgrep, zgrep, rg, git grep
1 nothing found
2 an error, like a file that doesn't exist

rsync
1 wrong options or paths
2 the versions of the two sides don't fit together
3 the files or folders couldn't be chosen, like when a source doesn't exist
4 the other side can't do that, like an option that's too new for it
5 the connection to the rsync server couldn't be started
10 the network connection broke
11 reading or writing a file failed, often because the disk is full
12 the connection to the other side broke, often because rsync isn't installed there or ssh failed
13 it couldn't write its own messages
14 its processes couldn't talk to each other
15 another one of its processes crashed
16 another one of its processes was killed
19 it was stopped by a signal
20 it was stopped, like with ctrl+c
21 one of its processes ended in a strange way
22 out of memory
23 some files weren't copied, the errors above say which
24 some files disappeared before they were copied, mostly harmless
25 --max-delete kept it from deleting more
30 nothing came in for too long
35 the rsync server took too long to answer

git
128 it gave up, the line with fatal: says why
129 wrong options

docker, podman
125 the container wasn't started, because docker or podman itself failed, like for a wrong option or image
126 the command in the container can't be run
127 the command doesn't exist in the container
137 the container was killed, because memory ran out or it was still running 10 seconds after docker stop

kubelet, containerd
128 the container couldn't be started, the message next to it says why
137 the container was killed, because memory ran out (OOMKilled) or it didn't stop in time, which is 30 seconds if nothing is set
255 nobody saw how the container ended, often because the node was restarted. or its program ended with -1

apt-get, ~apt
100 it couldn't find, get or install something, the lines with E: say what

~make, gmake
1 with -q it means that something has to be built
2 a command failed, its own message is further up

ssh, sftp, scp
255 ssh itself failed, like no connection or a key that isn't accepted

wget
2 a wrong option, on the command line or in .wgetrc
3 a file couldn't be read or written
4 the network failed, like a host name without an address
5 the certificate of the server isn't accepted
6 the user name or the password is wrong
7 the server answered in a way that breaks the protocol
8 the server answered with an error, like 404

npm, npx
190 a folder it wants to delete isn't empty
217 a folder it wants to delete isn't empty
228 the disk is full
243 it isn't allowed to write there
254 a file doesn't exist, often package.json

~node, nodejs
1 an error that nobody caught
3 an error inside node
4 an error inside node
5 a fatal error in v8, the engine of node
7 the handler for errors that nobody caught failed itself
9 a wrong option
10 an error inside node
12 the debugger got a wrong address or port
13 an await at the top of a module never finished
134 often out of memory, the lines above say "heap out of memory" then

pytest, py.test
1 some tests failed
2 it was stopped, by ctrl+c or by errors while it looked for tests
3 an error inside pytest or a plugin
4 wrong options, or a conftest.py that can't be loaded
5 it found no tests
6 too many warnings

cargo nextest, cargo-nextest, nextest
4 no tests were run
94 the filter isn't written right
96 the config isn't right
100 some tests failed
101 the tests couldn't be built
102 cargo couldn't read the project
104 the list of tests couldn't be made
105 a setup script failed

cargo, rustc
101 it couldn't build, or a program or test panicked, the lines above say where

xcodebuild
64 wrong options
65 the build or the tests failed, the real error is further up
66 the project or a file doesn't exist
70 it couldn't do it, like when no simulator or device fits
74 reading or writing failed, like for packages that can't be loaded

eslint
1 it found problems
2 it couldn't run, like with a broken config

prettier
1 some files aren't formatted
2 prettier itself failed, like on a syntax error

stylelint
1 stylelint itself failed
2 it found problems
64 wrong options
78 the config isn't right

tsc
1 the code has errors, and no files were written
2 the code has type errors
3 the config of a project isn't right
4 projects refer to each other in a circle

terraform, tofu, terragrunt
2 with -detailed-exitcode it means that there are changes

~mount, umount +
1 wrong options, or it isn't allowed
2 the system said no, like without memory or a free loop device
4 an error inside mount
8 it was stopped
16 /etc/mtab is locked or can't be written
32 it couldn't be mounted, the message next to it or dmesg says why
64 some things were mounted and some weren't

fsck, e2fsck, fsck.ext2, fsck.ext3, fsck.ext4 +
1 it fixed errors
2 the computer has to restart
4 there are still errors
8 fsck itself failed, like when the disk is in use
16 wrong options
32 it was stopped
128 a library is missing

smartctl +
1 wrong options
2 the disk couldn't be opened
4 a command to the disk failed, or a checksum is wrong
8 the disk says that it's failing
16 a value is at the limit where disks often fail
32 a value was at the limit where disks often fail, some time ago
64 there are errors in the log of the disk
128 a self test of the disk found errors

ffmpeg, ffprobe
69 too many errors in the input
123 it was stopped by force, with ctrl+c more than three times
255 it was stopped, like with ctrl+c

restic
2 restic itself crashed
3 some files couldn't be read, or some snapshots couldn't be removed
10 there's no repository at that place
11 the repository is locked
12 the password is wrong

borg
1 it worked, but with warnings
2 it failed and didn't finish
3-99 it failed and didn't finish, borg has a code for each error
100-127 it worked, but with warnings

rclone
2 the command isn't written right
3 a folder wasn't found
4 a file wasn't found
5 a temporary error, trying again can help
6 smaller errors that trying again doesn't help with
7 a fatal error, like a blocked account
8 --max-transfer was reached
9 it worked, but there was nothing to copy
10 --max-duration was reached
11 --max-errors was reached

~timeout, gtimeout
124 the time was up
125 timeout itself failed, like for a wrong time
126 the command can't be run
127 the command doesn't exist
137 the command was killed, often because the time was up and it didn't stop

xargs
1 xargs itself failed
123 one of the commands failed
124 a command ended with 255, so it stopped
125 a command was killed
126 the command can't be run
127 the command doesn't exist

java
1 an error that nobody caught, or it couldn't start
3 out of memory, with -XX:+ExitOnOutOfMemoryError
143 it was asked to stop, which is normal for a service

javac
1 the code has errors
2 wrong options
3 out of memory, or another problem with the system
4 the compiler itself crashed

python, python3
1 an error that nobody caught
2 the script doesn't exist, or a wrong option
120 the last output couldn't be written

php
255 a fatal error in the script

phpunit
1 some tests failed
2 an error outside of the tests

mypy
1 the types don't fit
2 it couldn't check, like for a wrong option or a syntax error

ruff
1 it found problems
2 ruff itself failed, like for a broken config

~black
1 some files aren't formatted
123 black itself failed, like on a syntax error

pylint +
1 it couldn't check some code
2 it found errors
4 it found warnings
8 it found code to rewrite
16 it found code that doesn't follow the conventions
32 wrong options

~coverage
2 the coverage is below the limit

pre-commit
1 a hook failed or changed files
3 an error in pre-commit itself

rubocop
1 it found problems
2 rubocop itself failed, like for a broken config

~bundle, bundler
4 something in the gemfile is wrong
5 a gem couldn't be installed
6 no versions of the gems fit together
7 a gem is missing
10 there's no gemfile here
11 git failed for a gem
15 a wrong option
16 the lock file doesn't fit the gemfile
17 a download failed
18 the wrong version of ruby
19 the security policy doesn't allow a gem
20 something in the lock file is wrong
22 there's no gemfile.lock
23 it isn't allowed to write there
24 a gem couldn't be loaded
37 a checksum is wrong

~composer
2 no versions of the packages fit together

golangci-lint
1 it found problems
3 it couldn't check, the lines above say why
4 it took too long
5 there are no go files here
6 there's no config file
7 it logged an error

~go
2 the code doesn't compile, a wrong option, or a program that panicked

shellcheck
1 it found problems
2 a file couldn't be read
3 wrong options
4 a wrong value for an option

actionlint
1 it found problems
2 wrong options
3 actionlint itself failed

yamllint
1 it found errors
2 it found only warnings

markdownlint
1 it found problems
2 the output file couldn't be written
3 a custom rule couldn't be loaded
4 markdownlint itself failed, like for a broken config

detekt
1 detekt itself failed
2 it found problems
3 the config isn't right

swiftlint
2 it found errors

semgrep
1 it found something
2 semgrep itself failed
3 some code couldn't be read
4 a rule isn't written right
5 a file with rules isn't right yaml
7 there are no rules
8 a language it doesn't know
13 the api key is wrong

gitleaks
1 it found secrets, or it failed
126 a wrong option

trufflehog
183 it found secrets that work

snyk
1 it found known security problems
2 snyk itself failed
3 it found no project it knows

gcc, g++, cc, c++
4 the compiler itself crashed, often because memory ran out

ctest +
1 the update failed
2 configuring failed
4 building failed
8 some tests failed
16 the memory check failed
32 measuring the coverage failed
64 sending the results failed

bazel, bazelisk
1 the build failed
2 wrong options
3 it was built, but some tests failed
4 it found no tests
7 the command failed
8 it was stopped
9 another bazel is running
32 something outside of this computer failed
33 out of memory
34 the remote cache or the remote build failed
36 something on this computer is wrong
37 an error inside bazel
38 the results couldn't be sent
39 files in the remote cache are gone
45 the results couldn't be sent
48 something from outside couldn't be loaded

nix, nix-build, nix-store
100 the build failed
101 the build took too long
102 a hash is different
104 a second build gave something else

ansible, ansible-playbook
1 an error, the line above says which
2 a task failed on a host
4 a host can't be reached, or the playbook can't be read
5 wrong options
99 it was stopped with ctrl+c
250 an unexpected error

~aws
1 some files couldn't be copied to or from s3
2 the command isn't written right, or some files for s3 were skipped
252 a wrong option or value
253 the region or the credentials are missing
254 the service answered with an error, the line above says which
255 another error, the line above says which

az
2 wrong options
3 it doesn't exist

gh pr checks
8 some checks are still running

gh
2 it was canceled
4 it needs a login first, with gh auth login

dnf, yum, microdnf
100 there are updates
200 another dnf is running

zypper
1 an unexpected error, probably a bug
2 the command isn't written right
3 a wrong value
4 a problem with the packages or their sources
5 it needs root
6 there are no repositories
7 another package manager is running
8 installing or removing something failed
100 there are updates
101 there are security updates
102 the computer has to restart
103 zypper has to run again, because it updated itself
104 there's no package with that name
105 it was stopped
106 a repository was skipped, because it couldn't be loaded
107 a script of a package failed

dpkg
1 a package couldn't be set up, the lines above say why, or a check said no
2 an error

systemctl
3 the service isn't running
4 there's no service with that name, or it isn't allowed
5 there's no service with that name
6 the file of the service can't be loaded

psql
1 an error of its own, like a file that doesn't exist
2 the connection to the server broke
3 an error in the script

pg_isready
1 the server doesn't take connections yet, like while it starts
2 no answer
3 it didn't try, because of wrong options

pg_ctl
3 the server isn't running
4 there's no folder with data

curl

ping, ping6
1 no answer
2 an error like a host name without an address, or no answer on macs
68 the host name has no address

~dig
1 wrong options
8 the file with the questions can't be opened
9 the dns server didn't answer
10 an error inside dig

nmcli
2 the command isn't written right
3 it took too long
4 connecting failed
5 disconnecting failed
6 disconnecting the device failed
7 deleting the connection failed
8 networkmanager isn't running
10 there's no connection, device or network with that name

iptables, ip6tables
2 wrong options
3 iptables and the kernel don't fit together
4 another program uses it right now, or the kernel said no

~ip
1 the command isn't written right
2 the kernel said no, like for a device that doesn't exist

sshpass
1 a wrong option
2 options that don't go together
3 an error while it ran
4 ssh answered something it doesn't understand
5 the password is wrong
6 the host key is new, and nobody said yes to it

~diff, cmp
1 the files are different
2 it couldn't compare them, like when one doesn't exist

kubectl diff
1 there are differences

tar, gtar
1 some files changed while it read them. on macs: an error
2 an error, the lines above say what

~zip
2 the zip file ends too early
3 something in the zip file is wrong
4 out of memory
5 the zip file is damaged
6 a file is too big
8 the test of the new zip file failed
9 it was stopped, like with ctrl+c
10 an error with a temporary file
11 reading failed
12 there was nothing to do, no file fits
13 the zip file doesn't exist or is empty
14 writing failed, often because the disk is full
15 the zip file couldn't be made
16 wrong options
18 a file couldn't be opened

unzip
1 it worked, but with warnings
2 something in the zip file is wrong
3 the zip file is damaged
4 out of memory
5 out of memory, or it couldn't ask for the password
6 out of memory
7 out of memory
9 the zip file doesn't exist
10 wrong options
11 no file in it has that name
50 the disk is full
51 the zip file ends too early
80 it was stopped, like with ctrl+c
81 it doesn't know how a file was packed or encrypted
82 the password is wrong

7z, 7za, 7zz, 7zr
1 it worked, but with warnings, like for a file that was in use
2 a fatal error
7 wrong options
8 out of memory
255 it was stopped

unrar, rar
1 it worked, but with warnings
2 a fatal error
3 a checksum is wrong, the archive is damaged
4 the archive is locked
5 writing failed
6 a file couldn't be opened
7 wrong options
8 out of memory
9 a file couldn't be made
10 no file fits
11 the password is wrong
12 reading failed
13 the archive is damaged
255 it was stopped

gzip, gunzip, zcat
1 an error
2 only a warning

xz, unxz
1 an error
2 only a warning

bzip2, bunzip2
1 a file, an option or the disk is the problem
2 the packed file is damaged
3 an error inside bzip2

jq
1 the last result was false or null
2 wrong options, or a file that doesn't exist
3 the filter isn't written right
4 there was no result at all
5 the input isn't json, or the filter doesn't fit it

fzf
1 nothing fits
2 an error
130 it was closed without a choice

yt-dlp, youtube-dl
1 an error, the line with ERROR: says which
2 wrong options
100 it has to start again after its update
101 it stopped early, like for --max-downloads

aria2c
1 an unknown error
2 it took too long
3 the file doesn't exist on the server
4 too many files don't exist on the server
5 the download was too slow
6 the network failed
7 some downloads didn't finish
8 the server can't go on in the middle of a file
9 the disk is full
13 the file exists already
15 a file couldn't be opened
16 a file couldn't be made
17 reading or writing a file failed
18 the folder couldn't be made
19 the host name has no address
22 the server's answer is wrong or unexpected
23 too many redirects
24 the login failed
26 the torrent file is damaged
27 the magnet link is wrong
28 wrong options
29 the server is too busy right now
32 the checksum is wrong

flock
1 something else has the lock

cryptsetup
1 wrong options
2 the passphrase is wrong
3 out of memory
4 the device doesn't exist or is the wrong one
5 the device is in use or exists already

blkid
2 nothing found
4 wrong options
8 it isn't clear what's on the disk

lsblk
32 none of these disks exist
64 some of these disks don't exist

useradd
1 /etc/passwd can't be changed
2 the command isn't written right
3 a wrong value for an option
4 the user id is taken
6 the group doesn't exist
9 the name is taken
10 /etc/group can't be changed
12 the home folder can't be made
19 the name isn't allowed

userdel
1 /etc/passwd can't be changed
2 the command isn't written right
6 there's no user with that name
8 the user is logged in
10 /etc/group can't be changed
12 the home folder can't be removed

groupadd
2 the command isn't written right
3 a wrong value for an option
4 the group id is taken
9 the name is taken
10 /etc/group can't be changed

passwd
1 it isn't allowed
2 wrong options
3 it failed, and nothing was changed
4 it failed, /etc/passwd is missing
5 /etc/passwd is in use, try again
6 a wrong value for an option
10 pam said no

pgrep, pkill, pidwait
1 no process fits
2 wrong options
3 a fatal error, like no memory

inotifywait
1 an error, or something else happened to the file
2 nothing happened in that time

start-stop-daemon
1 there was nothing to do
2 the program didn't stop in time
3 another error

~find
1 something went wrong on the way, often a folder it isn't allowed to read

man?
1 wrong options
16 there's no page with that name

xdg-open
1 wrong options
2 the file doesn't exist
3 a program it needs is missing
4 it failed

~dialog, whiptail
1 the answer was no or cancel
255 it was closed with esc, or it failed

gpg, gpg2, gpgv
1 a signature is wrong
2 an error, the lines above say what

gunicorn
3 a worker couldn't start the app, the lines above say why
4 the app couldn't be loaded

dart
254 the code couldn't be compiled
255 an error that nobody caught

dotnet
131 a part of .net is missing
145 the sdk isn't there, or not in the version of global.json
147 the runtimeconfig.json isn't right
150 the version of .net that the app needs isn't installed
159 the app couldn't be unpacked
160 the app couldn't be unpacked

k6
97 a test in the cloud failed
99 a threshold wasn't reached
100 the setup took too long
101 the teardown took too long
104 the config isn't right
105 it was stopped, like with ctrl+c
107 an error in the script
108 the script stopped itself
109 k6 itself crashed

pandoc
1 a file couldn't be read or written
3 there were warnings, and --fail-if-warnings is on
5 an error in the template
6 a wrong option
21 it can't read that format
22 it can't write that format
23 the format doesn't have that extension
24 an error with the citations
43 the pdf couldn't be made
44 an error in the xml
47 the program that makes the pdf is missing
61 a download failed
64 the input couldn't be read
83 a filter failed
84 an error in a lua filter
92 the input isn't utf-8
97 a file of pandoc is missing
98 the metadata file doesn't exist
99 a picture or another file doesn't exist

applicationmaster, spark-submit
10 an error that nobody caught
11 too many executors failed
12 it couldn't ask yarn for executors
13 the app never started spark, often because the code sets another master
15 the code of the app threw an error, the reason next to it says which
16 the app stopped too early
50 an error that nobody caught
52 out of memory
56 an executor lost the driver

xcopy
1 there was nothing to copy
2 it was stopped with ctrl+c
4 the command isn't right, or there isn't enough memory or space
5 the disk couldn't be written

ls
1 a small problem, like a folder in it that can't be read
2 the file or folder doesn't exist, or a wrong option

~sort
1 the lines aren't sorted
2 an error, like a file that doesn't exist

test?, [?
1 it isn't true
2 the condition isn't written right

expr
1 the result is 0 or empty
2 it isn't written right
3 an error on the way, like a number that's too big

printenv
1 the variable isn't set

sh?, bash?, zsh?, dash?
2 a syntax error, or a builtin that's used wrong
]]

-- what a code means when nobody says which program it's from
M.general = {
  [0] = 'it worked', [1] = 'it failed, the lines above should say why',
  [2] = 'it failed. many programs use 2 for wrong options',
  [101] = 'often a program in rust that panicked',
  [124] = 'the timeout command ran out of time',
  [125] = "a program that starts commands failed itself, like docker run or timeout",
  [126] = "found, but it can't be run",
  [127] = 'command not found',
  [128] = "often git that gave up, or a container that couldn't be started",
  [146] = 'paused with ctrl+z on a mac, fg goes on with it',
  [148] = 'paused with ctrl+z on linux, fg goes on with it',
  [255] = 'exit -1, or ssh itself failed',
  [9009] = "windows doesn't know that command or program",
  [4294901760] = "windows powershell couldn't start",
  [4294967295] = 'exit -1, it failed',
  [-1] = 'it failed',
}

-- from sysexits.h of bsd. many programs use it, but not all
M.sysexits = {
  [64] = 'the command is used wrong', [65] = 'something in the input is wrong', [66] = "an input file doesn't exist or can't be read", [67] = "the user doesn't exist", [68] = "the host doesn't exist", [69] = "something it needs isn't available",
  [70] = 'an error inside the program', [71] = 'the system said no, like for a new process', [72] = 'a file of the system is missing', [73] = "the output file can't be made", [74] = 'reading or writing failed', [75] = 'only for now, trying again later can help',
  [76] = 'the other side said something that breaks the protocol', [77] = "it isn't allowed", [78] = "something in the config isn't right",
}

-- the numbers that are the same on linux and macs, and some where macs have something else. a program that's stopped by one ends with 128 more
M.signals = {
  [1] = 'sighup, its terminal went away', [2] = 'sigint, ctrl+c', [3] = 'sigquit', [4] = 'sigill, a bad instruction', [5] = 'sigtrap', [6] = 'sigabrt, it stopped itself', [7] = "sigbus, memory that isn't there, often a full /dev/shm in containers", [8] = 'sigfpe, bad math like dividing by zero',
  [9] = 'sigkill, often because memory ran out', [10] = "sigusr1. on macs it's sigbus, for memory that isn't there", [11] = 'sigsegv, it touched memory it should not', [12] = "sigusr2, which clusters can send when the time for a job is nearly up. on macs it's sigsys", [13] = 'sigpipe, nobody was reading its output', [14] = 'sigalrm', [15] = 'sigterm, it was asked to stop', [24] = 'sigxcpu, it used too much time of the processor', [25] = 'sigxfsz, a file got too big', [31] = "sigsys, it asked the kernel for something that isn't allowed, like in containers",
}

-- why hadoop's yarn stopped a container, which are negative numbers
M.yarn = {
  [-100] = 'yarn gave it up, often because its machine went away', [-101] = 'the disks of that machine are full or broken', [-102] = 'yarn needed the place for something else', [-103] = 'it used more virtual memory than allowed', [-104] = 'it used more memory than allowed',
  [-105] = 'the app itself stopped it', [-106] = 'yarn stopped it', [-107] = 'the app was done', [-108] = 'yarn needed the place for another container', [-109] = 'it wrote too many logs',
}

-- ffmpeg ends with its own errors, which are letters, or with the ones of the system
M.ffmpeg = {
  BSF = "there's no bitstream filter with that name", DEC = "this ffmpeg has no decoder for it", DEM = "this ffmpeg can't read that format", ENC = "this ffmpeg doesn't have that encoder", FIL = "there's no filter with that name", MUX = "this ffmpeg can't write that format",
  OPT = "there's no option with that name", PRO = "this ffmpeg doesn't have that protocol", STR = "there's no such stream in the input", ['400'] = 'the server answered with 400, a bad request', ['401'] = 'the server answered with 401, it wants a login', ['403'] = 'the server answered with 403, not allowed',
  ['404'] = 'the server answered with 404, not found', ['429'] = 'the server answered with 429, too many requests', ['4XX'] = 'the server answered with an error', ['5XX'] = 'the server answered with an error of its own',
  ['5'] = 'reading or writing failed, like when the input stops', ['22'] = "an option or a value doesn't work here, the lines above say which", ['38'] = "the system or the graphics card can't do that, often for codecs in hardware",
  INDA = "the input is damaged, or it isn't video or sound", ['EXT '] = 'an outside library failed', PAWE = "ffmpeg can't do that yet", ['EOF '] = 'the input ended too early', ['BUG!'] = 'an error inside ffmpeg', ['BUG '] = 'an error inside ffmpeg', UNKN = 'an unknown error',
}

-- with these, a number behind the name is a version, like in node 12
M.versioned = {}
for name in ('node nodejs java javac python python3 php gcc g++ go dart dotnet'):gmatch('%S+') do
  M.versioned[name] = true
end

-- names of two words by the first one, like cargo nextest
M.longer = {} ---@type table<string, string[]>

---@class whatis.Program
---@field name? string
---@field codes table<number, string>
---@field ranges { [1]: number, [2]: number, [3]: string }[]
---@field sum boolean

---@class whatis.Exits one of the names of a program
---@field name string
---@field program whatis.Program
---@field common boolean
---@field typed boolean

local by_name, order ---@type table<string, whatis.Exits>, whatis.Program[]

-- the checks of nagios and icinga
local checks = {}
for name in ('apt by_ssh cluster curl dhcp dig disk disk_smb dns dummy file_age ftp http icmp ide_smart ifstatus imap ldap load log mailq mysql nrpe nt ntp ntp_time oracle pgsql ping pop procs radius sensors smtp snmp ssh swap tcp time udp ups users uptime'):gmatch('%S+') do
  checks['check_' .. name] = true
end

local function load()
  if by_name then
    return
  end
  by_name, order = {}, {}
  local program ---@type whatis.Program?
  for line in M.programs:gmatch('([^\n]*)\n') do
    local from, to, words = line:match('^(%d+)%-?(%d*) (.+)')
    if line == '' then
      program = nil
    elseif not program then
      program = { codes = {}, ranges = {}, sum = line:find(' %+$') ~= nil }
      for word in line:gsub(' %+$', ''):gmatch('[^,]+') do
        local mark, name, typed = word:match('^%s*(~?)(.-)(%??)$')
        program.name = program.name or name
        by_name[name] = { program = program, name = name, common = mark == '~', typed = typed == '?' }
        local first, rest = name:match('^(%S+) (.+)$')
        if first then
          M.longer[first] = M.longer[first] or {}
          table.insert(M.longer[first], rest)
        end
      end
      order[#order + 1] = program
    elseif to ~= '' then
      program.ranges[#program.ranges + 1] = { tonumber(from), tonumber(to), words }
    else
      program.codes[tonumber(from)] = words
    end
  end
  by_name.curl.program.codes = require('whatis.errors').curl
end

-- the system's own words for its errors. ffmpeg and npm end with them, as 256 - 2 for enoent
local function errno(n)
  for _, e in pairs(require('whatis.errors').errno) do
    if e[1] == n then
      return e[3]
    end
  end
end

local function ffmpeg(n)
  local tags = M.ffmpeg
  if n > 255 or n < 0 then
    local left = n < 0 and -n or 4294967296 - n
    if left < 134 then
      return tags[tostring(left)] or errno(left)
    end
    local letters = ''
    for _ = 1, 4 do
      local byte = left % 256
      letters = letters .. (byte == 0xf8 and '' or string.char(byte))
      left = math.floor(left / 256)
    end
    return tags[letters]
  elseif n == 8 then -- all the ones with three letters
    return 'a decoder, encoder, filter, option, format or stream is missing, or the server answered with an error'
  elseif n == 183 then
    return tags.INDA
  end
  return n > 128 and (tags[tostring(256 - n)] or errno(256 - n)) or nil
end

-- what a program means with a code
---@param name string
---@param n number
---@return string?
function M.meaning(name, n)
  load()
  local entry = by_name[name]
  if not entry then
    return checks[name] and ({ 'warning', 'critical', 'unknown' })[n] or nil
  end
  local program = entry.program
  if program.codes[n] then
    return program.codes[n]
  end
  for _, range in ipairs(program.ranges) do
    if n >= range[1] and n <= range[2] then
      return range[3]
    end
  end
  if program.name == 'ffmpeg' then
    return ffmpeg(n)
  elseif program.sum and n > 0 and n < 255 then
    local words, bit = {}, 1
    while bit < 256 do
      if n % (bit * 2) >= bit then
        words[#words + 1] = program.codes[bit]
      end
      bit = bit * 2
    end
    return #words > 0 and table.concat(words, ', ') or nil
  end
end

-- what a code means in general
---@param n number
---@return string?
---@return boolean sure
function M.common(n)
  local signal = M.signals[n > 0 and n - 128 or -n]
  if signal and n ~= -1 then
    return ('stopped by signal %d: %s'):format(n > 0 and n - 128 or -n, signal), n > 0 or n == -9 or n == -11 or n == -6 or n == -15
  end
  return M.general[n] or M.sysexits[n] or M.yarn[n], (n >= 124 and n < 128) or n == 146 or n == 148 or n == 255 or n > 9000 or n <= -100
end

---@param name string
---@return whatis.Exits?
function M.known(name)
  load()
  return by_name[name]
end

-- grep in /usr/bin/grep, eslint in node_modules/eslint/bin/eslint.js and python in python3.12
---@param word string
---@return string
function M.bare(word)
  word = word:gsub('[._-]+$', ''):gsub('%.exe$', ''):gsub('%.cmd$', ''):gsub('%.js$', ''):gsub('%.phar$', '')
  local short = word:match('^(%a[%a+-]-)%-?[%d.]+$')
  return not M.known(word) and M.versioned[short] and short or word
end

-- all the programs that use a code. nearly every one has 1 and 2, so there only the ones that surprise people count
---@param n number
---@return { [1]: string, [2]: string }[]
function M.users(n)
  load()
  local list = {}
  for name in (({ 'grep diff eslint ping', 'make grep tsc terraform' })[n] or ''):gmatch('%S+') do
    list[#list + 1] = { name, by_name[name].program.codes[n] }
  end
  if #list > 0 then
    return list
  end
  for _, program in ipairs(order) do
    local words = program.codes[n]
    if words and not by_name[program.name].typed then
      list[#list + 1] = { program.name, words }
    end
  end
  return list
end

return M
