-- names that stand for something: answers of dns servers, licenses, algorithms, encodings, terminals.
-- each line is the name, then what it means
return {
  dns = [[
NOERROR the server answered. without an answer section, the name exists but has no record of this type
FORMERR the server couldn't read the question
SERVFAIL the server found no answer, often because dnssec failed or because the name servers of the domain don't respond
NXDOMAIN this name doesn't exist
NOTIMP the server can't answer this kind of question
REFUSED the server doesn't want to answer you. many only answer for their own domains or their own network
YXDOMAIN an update needed this name to be missing, but it exists
YXRRSET an update needed these records to be missing, but they exist
NXRRSET an update needed these records, but they don't exist
NOTAUTH the server isn't in charge of this zone, or you aren't allowed to change it
NOTZONE the name isn't part of the zone in the update
BADVERS the server doesn't know this version of edns
BADSIG the signature (tsig) is wrong
BADKEY the server doesn't know the key of the signature (tsig)
BADTIME the signature (tsig) is too old, or one of the two clocks is wrong
BADTRUNC the signature (tsig) was cut off too much
BADCOOKIE the server wants the question again, with the cookie it just sent
]],
  -- what chrome found out when it couldn't look up a name
  probe = [[
DNS_PROBE_POSSIBLE chrome couldn't look up the name and may check your dns servers now
DNS_PROBE_NOT_RUN chrome didn't check your dns servers
DNS_PROBE_STARTED chrome is checking your dns servers
DNS_PROBE_FINISHED_INCONCLUSIVE chrome checked your dns servers and still can't say what's wrong
DNS_PROBE_FINISHED_NO_INTERNET your dns servers don't answer, so you're probably offline
DNS_PROBE_FINISHED_BAD_CONFIG your dns servers don't work, but a public one does
DNS_PROBE_FINISHED_NXDOMAIN the dns servers work, and they say this name doesn't exist
DNS_PROBE_FINISHED_BAD_SECURE_CONFIG the encrypted dns server you picked in the settings doesn't work
]],
  licenses = [[
MIT do what you want, but keep the license text and the name of the author
MIT-0 do what you want, without even keeping the license text
ISC do what you want, but keep the license text and the name of the author
0BSD do what you want, without even keeping the license text
BSD-1-Clause do what you want, but keep the license text in the source code
BSD-2-Clause do what you want, but keep the license text and the name of the author
BSD-3-Clause do what you want, but keep the license text, and don't advertise with the names of the authors
BSD-3-Clause-Clear like BSD-3-Clause, but it says that you get no patents
BSD-4-Clause like BSD-3-Clause, but every ad has to name the authors. that's why it doesn't fit with the gpl
BSD-Source-Code do what you want, but keep the license text
Apache-2.0 do what you want, but keep the license and the notices, and mark the files you changed. you also get the patents of the authors
Apache-1.1 an old one. do what you want, but keep the license text and name the apache foundation
AGPL-3.0-only like GPL-3.0-only, but people who use the program over a network have to get its source too
AGPL-3.0-or-later like GPL-3.0-or-later, but people who use the program over a network have to get its source too
GPL-2.0-only programs with this code have to be open under the gpl 2 as well when you give them to others. it doesn't fit with code under the gpl 3 or apache 2.0
GPL-2.0-or-later programs with this code have to be open under the gpl as well when you give them to others. you can pick version 2 or a newer one
GPL-3.0-only programs with this code have to be open under the gpl 3 as well when you give them to others
GPL-3.0-or-later programs with this code have to be open under the gpl as well when you give them to others. you can pick version 3 or a newer one
LGPL-2.0-only programs with any license can link to it, but changes to this code stay open
LGPL-2.0-or-later programs with any license can link to it, but changes to this code stay open
LGPL-2.1-only programs with any license can link to it, but changes to this code stay open, and people must be able to swap in their own version of it
LGPL-2.1-or-later programs with any license can link to it, but changes to this code stay open, and people must be able to swap in their own version of it
LGPL-3.0-only programs with any license can link to it, but changes to this code stay open, and people must be able to swap in their own version of it
LGPL-3.0-or-later programs with any license can link to it, but changes to this code stay open, and people must be able to swap in their own version of it
MPL-2.0 the files with this code stay open when you change them. the rest of your program can have any license
MPL-1.1 an old one. the files with this code stay open when you change them, and it doesn't fit with the gpl
EPL-1.0 changes to this code stay open when you give them to others. it doesn't fit with the gpl
EPL-2.0 changes to this code stay open when you give them to others. it only fits with the gpl if the authors say so
CDDL-1.0 the files with this code stay open when you change them. it doesn't fit with the gpl
CDDL-1.1 the files with this code stay open when you change them. it doesn't fit with the gpl
EUPL-1.2 programs with this code stay open, even if people only use them over a network. made by the european union, and it fits with the gpl
OSL-3.0 programs with this code stay open, even if people only use them over a network. it doesn't fit with the gpl
AFL-3.0 do what you want, but keep the notices. you also get the patents of the authors
Artistic-2.0 the license of perl. use it as you like, but changed versions need another name or have to be open too
Unlicense the author gives up every right, so do what you want
CC0-1.0 the author gives up every right, so do what you want. patents aren't part of it
WTFPL do what you want
Beerware do what you want, and buy the author a beer if you meet
Zlib do what you want, but don't say you wrote it, and mark changed versions
BSL-1.0 the license of boost. do what you want, only source code has to come with the license text. the business source license is BUSL-1.1
BUSL-1.1 not open source yet. you can read and change it, but not use it for everything. on a date in the license, at most 4 years after the release, it becomes open source
SSPL-1.0 not open source. like the agpl, but whoever offers it as a service has to open everything they run it with
Elastic-2.0 not open source. use it as you like, but don't offer it to others as a service
PolyForm-Noncommercial-1.0.0 not open source. use it as you like, but not for business
PolyForm-Small-Business-1.0.0 not open source. free for small companies
BlueOak-1.0.0 do what you want, but pass on the license. like the mit license in plain words, with patents
MulanPSL-2.0 do what you want, but keep the license text. it's chinese and english, and you also get the patents of the authors
UPL-1.0 do what you want, but keep the license text or a link to it. you also get the patents of the authors
MS-PL do what you want, but the source code stays under this license
MS-RL the files with this code stay open. the rest of your program can have any license
NCSA do what you want, but keep the license text, and don't advertise with the names of the authors
X11 do what you want, but keep the license text, and don't advertise with the name of the authors
PostgreSQL do what you want, but keep the license text
Python-2.0 do what you want, but keep the license text and say what you changed
PSF-2.0 do what you want, but keep the license text and say what you changed
PHP-3.01 do what you want, but keep the license text, and don't put php into the name of your program
Ruby use it as you like, but changed versions need another name or have to be open too
Vim use it as you like. whoever changes it has to give the changes to the maintainer of vim if asked
curl do what you want, but keep the license text and the name of the author
JSON the mit license plus "the software shall be used for good, not evil". that limits what you can do, so it isn't open source
OpenSSL the old license of openssl, up to version 1.1.1. every ad has to name openssl, and it doesn't fit with the gpl
FTL the license of freetype. do what you want, but say that you use it
HPND do what you want, but keep the license text
OFL-1.1 for fonts. use them wherever you like, but don't sell them on their own, and changed versions need another name if the author wants that
GFDL-1.3-or-later for manuals. use and change them, but your version stays under this license
GFDL-1.3-only for manuals. use and change them, but your version stays under this license
ODbL-1.0 for databases, like openstreetmap. use it for anything and say where it's from, but changed databases stay open
CC-BY-3.0 for texts and pictures. use them for anything, but name the author, link to the license and say what you changed
CC-BY-4.0 for texts and pictures. use them for anything, but name the author, link to the license and say what you changed
CC-BY-SA-3.0 like CC-BY-3.0, but your version stays under this license too
CC-BY-SA-4.0 like CC-BY-4.0, but your version stays under this license too
CC-BY-NC-4.0 like CC-BY-4.0, but not for business, so it isn't open source
CC-BY-NC-SA-4.0 like CC-BY-4.0, but not for business, and your version stays under this license too
CC-BY-ND-4.0 like CC-BY-4.0, but you can't share changed versions
CC-BY-NC-ND-4.0 share it as it is and name the author. not for business, and no changed versions
CC-PDDC nobody has rights to it any more, so do what you want
Unicode-3.0 do what you want, but keep the license text
Unicode-DFS-2016 do what you want, but keep the license text
Hippocratic-2.1 not open source. do what you want, as long as it doesn't hurt human rights
NOASSERTION nobody checked, or the license wasn't recognized
]],
  exceptions = [[
Classpath-exception-2.0 programs with any license can use it as a library
LLVM-exception programs you build with it don't have to come with the license text
GCC-exception-3.1 programs you build with gcc can have any license
GCC-exception-2.0 programs you build with gcc can have any license
Linux-syscall-note programs that only call the kernel can have any license
Autoconf-exception-3.0 the configure scripts it writes can have any license
Bison-exception-2.2 the parsers it writes can have any license
Font-exception-2.0 documents with this font in them can have any license
OpenJDK-assembly-exception-1.0 it can be built together with some parts that have another license
openvpn-openssl-exception it can be linked with openssl
Swift-exception programs you build with it don't have to come with the license text
]],
  -- before spdx 3.0 they had no -only and -or-later
  old_licenses = [[
GPL-2.0 GPL-2.0-only
GPL-2.0+ GPL-2.0-or-later
GPL-3.0 GPL-3.0-only
GPL-3.0+ GPL-3.0-or-later
AGPL-3.0 AGPL-3.0-only
AGPL-3.0+ AGPL-3.0-or-later
LGPL-2.0 LGPL-2.0-only
LGPL-2.0+ LGPL-2.0-or-later
LGPL-2.1 LGPL-2.1-only
LGPL-2.1+ LGPL-2.1-or-later
LGPL-3.0 LGPL-3.0-only
LGPL-3.0+ LGPL-3.0-or-later
GFDL-1.3 GFDL-1.3-only
]],
  ssh = [[
ssh-ed25519 a key with ed25519. short, fast and safe, and what ssh-keygen makes since openssh 9.5
ssh-rsa an rsa key. as a way to sign it uses sha-1, so openssh doesn't take it since 8.8. the same key still works with rsa-sha2-256 and rsa-sha2-512
rsa-sha2-256 an rsa key that signs with sha-256
rsa-sha2-512 an rsa key that signs with sha-512
ssh-dss an old key with dsa and only 1,024 bits. openssh 10 can't use them any more
ecdsa-sha2-nistp256 a key with ecdsa on the curve p-256
ecdsa-sha2-nistp384 a key with ecdsa on the curve p-384
ecdsa-sha2-nistp521 a key with ecdsa on the curve p-521
sk-ssh-ed25519@openssh.com an ed25519 key that needs a security key, like a yubikey
sk-ecdsa-sha2-nistp256@openssh.com an ecdsa key that needs a security key, like a yubikey
ssh-mldsa44-ed25519 a key that quantum computers shouldn't break either, new in openssh 10.6
curve25519-sha256 agrees on a key with curve25519. fast and safe, but quantum computers could read recordings of it one day
mlkem768x25519-sha256 agrees on a key that quantum computers shouldn't find out either. the first choice since openssh 10
sntrup761x25519-sha512 agrees on a key that quantum computers shouldn't find out either. the first choice from openssh 9.0 to 9.9
mlkem768nistp256-sha256 agrees on a key that quantum computers shouldn't find out either
ecdh-sha2-nistp256 agrees on a key with the curve p-256
ecdh-sha2-nistp384 agrees on a key with the curve p-384
ecdh-sha2-nistp521 agrees on a key with the curve p-521
diffie-hellman-group1-sha1 agrees on a key with only 1,024 bits, which is too weak. off since openssh 7.0
diffie-hellman-group14-sha1 agrees on a key with 2,048 bits, but with sha-1. off since openssh 8.2
diffie-hellman-group14-sha256 agrees on a key with 2,048 bits
diffie-hellman-group16-sha512 agrees on a key with 4,096 bits
diffie-hellman-group18-sha512 agrees on a key with 8,192 bits, which is slow
diffie-hellman-group-exchange-sha1 agrees on a key with a prime the server picks, but with sha-1, which is too old
diffie-hellman-group-exchange-sha256 agrees on a key with a prime the server picks, from /etc/ssh/moduli
kex-strict-c-v00@openssh.com not an algorithm. it says that the client has the fix for terrapin (CVE-2023-48795)
kex-strict-s-v00@openssh.com not an algorithm. it says that the server has the fix for terrapin (CVE-2023-48795)
ext-info-c not an algorithm. it says that the client wants to know which kinds of keys the server takes
ext-info-s not an algorithm. it says that the server wants to know what else the client can do
chacha20-poly1305@openssh.com encrypts with chacha20 and also notices changes. openssh's first choice
aes128-gcm@openssh.com encrypts with aes and 128 bits and also notices changes
aes256-gcm@openssh.com encrypts with aes and 256 bits and also notices changes
aes128-ctr encrypts with aes and 128 bits
aes192-ctr encrypts with aes and 192 bits
aes256-ctr encrypts with aes and 256 bits
aes128-cbc encrypts with aes in cbc mode, which is weak in ssh. off for clients since openssh 7.6
aes192-cbc encrypts with aes in cbc mode, which is weak in ssh. off for clients since openssh 7.6
aes256-cbc encrypts with aes in cbc mode, which is weak in ssh. off for clients since openssh 7.6
rijndael-cbc@lysator.liu.se an old name for aes256-cbc
3des-cbc encrypts with 3des, which is slow and too weak for long connections. off since openssh 7.4
blowfish-cbc encrypts with blowfish, which openssh dropped in 7.6
cast128-cbc encrypts with cast, which openssh dropped in 7.6
arcfour encrypts with rc4, which can be broken. openssh dropped it in 7.6
arcfour128 encrypts with rc4, which can be broken. openssh dropped it in 7.6
arcfour256 encrypts with rc4, which can be broken. openssh dropped it in 7.6
hmac-sha2-256 notices changes, with sha-256
hmac-sha2-512 notices changes, with sha-512
hmac-sha1 notices changes, with sha-1. old, but nobody has broken it in this place
hmac-sha1-96 notices changes, with a shortened sha-1, which is outdated
hmac-md5 notices changes, with md5, which is outdated
hmac-md5-96 notices changes, with a shortened md5, which is outdated
umac-64@openssh.com notices changes with 64 bits. fast, but short
umac-128@openssh.com notices changes with 128 bits, and it's fast
zlib@openssh.com compresses the data, but only after somebody signed in
]],
  encodings = [[
utf-8 every letter there is, with 1 to 4 bytes each
utf-8-sig python's name for utf-8 with a mark (bom) in the first three bytes. it skips the mark
utf-16 every letter there is, with 2 or 4 bytes each. two bytes in front of the text (bom) say which byte of a pair comes first
utf-16le every letter there is, with 2 or 4 bytes each and the low byte of a pair first. windows uses it inside
utf-16be every letter there is, with 2 or 4 bytes each and the high byte of a pair first
utf-32 every letter there is, with 4 bytes each
utf-32le every letter there is, with 4 bytes each and the lowest one first
utf-32be every letter there is, with 4 bytes each and the highest one first
utf-7 utf-16 squeezed into plain english letters, for old mails. browsers dropped it because of security holes
ucs-2 utf-16 without the pairs, so it has no emoji
cesu-8 utf-8 with 6 bytes for emoji, in some databases
utf8mb4 mysql's name for the real utf-8, with up to 4 bytes for each letter
utf8mb3 utf-8 in mysql, but only with up to 3 bytes for each letter, so it has no emoji
ascii only english letters, digits and signs, with 7 bits
us-ascii only english letters, digits and signs, with 7 bits
iso-8859-1 latin 1, western europe with one byte for each letter, but without €. browsers read it as windows-1252
iso-8859-2 latin 2, central and eastern europe with one byte for each letter
iso-8859-5 cyrillic, with one byte for each letter
iso-8859-7 greek, with one byte for each letter
iso-8859-8 hebrew, with one byte for each letter
iso-8859-9 latin 5, turkish with one byte for each letter
iso-8859-15 latin 9, western europe with one byte for each letter and with €
windows-1250 central europe in old windows programs, with one byte for each letter
windows-1251 cyrillic in old windows programs, with one byte for each letter
windows-1252 western europe in old windows programs, with one byte for each letter. iso-8859-1 plus €, curly quotes and dashes
windows-1253 greek in old windows programs, with one byte for each letter
windows-1254 turkish in old windows programs, with one byte for each letter
windows-1255 hebrew in old windows programs, with one byte for each letter
windows-1256 arabic in old windows programs, with one byte for each letter
windows-1257 baltic languages in old windows programs, with one byte for each letter
windows-1258 vietnamese in old windows programs
cp437 the first ibm pcs. still in the console of windows in the us, and for names in old zip files
cp850 western europe in the console of windows
cp852 central europe in the console of windows
cp866 cyrillic in the console of windows
cp858 western europe in the console of windows, with €
koi8-r russian, from old unix systems
koi8-u ukrainian, from old unix systems
shift_jis japanese, with 1 or 2 bytes for each letter
euc-jp japanese, from old unix systems
iso-2022-jp japanese in mails, with 7 bits
gb2312 the first one for simplified chinese. browsers read it as gbk
gbk simplified chinese, with 1 or 2 bytes for each letter
gb18030 chinese with 1, 2 or 4 bytes for each letter. it has every letter of unicode, and programs in china have to support it
big5 traditional chinese, for taiwan and hong kong
euc-kr korean, with 1 or 2 bytes for each letter
macintosh western europe on macs before mac os x
]],
  same_encodings = [[
utf8 utf-8
utf16 utf-16
utf-16-le utf-16le
utf-16-be utf-16be
utf16le utf-16le
utf32 utf-32
ucs2 ucs-2
latin1 iso-8859-1
latin-1 iso-8859-1
l1 iso-8859-1
latin2 iso-8859-2
latin5 iso-8859-9
latin9 iso-8859-15
cp1250 windows-1250
cp1251 windows-1251
cp1252 windows-1252
cp1253 windows-1253
cp1254 windows-1254
cp1255 windows-1255
cp1256 windows-1256
cp1257 windows-1257
cp1258 windows-1258
cp65001 utf-8
ibm437 cp437
ibm850 cp850
cp932 shift_jis
windows-31j shift_jis
shift-jis shift_jis
sjis shift_jis
cp936 gbk
cp949 euc-kr
cp950 big5
euckr euc-kr
eucjp euc-jp
macroman macintosh
]],
  terminals = [[
xterm-256color like xterm with 256 colors. most terminals say this, because every program knows it
xterm-16color like xterm with 16 colors
xterm-88color like xterm with 88 colors
xterm-direct like xterm with 16.7 million colors
xterm-color like xterm with 8 colors. very old
xterm like xterm with 8 colors
screen-256color screen or tmux with 256 colors, but without italic letters
screen screen or tmux with 8 colors
tmux-256color tmux with 256 colors and italic letters. machines with old packages may not know it
tmux tmux with 8 colors
tmux-direct tmux with 16.7 million colors
xterm-kitty kitty. other machines often don't know it, so use "kitten ssh" instead of ssh
xterm-ghostty ghostty. other machines often don't know it
alacritty alacritty. other machines may not know it
alacritty-direct alacritty with 16.7 million colors
foot foot, a terminal for wayland. other machines may not know it
wezterm wezterm. other machines often don't know it
rxvt-unicode-256color urxvt with 256 colors
rxvt-unicode urxvt with 88 colors
st-256color st with 256 colors
konsole-256color konsole with 256 colors
putty-256color putty with 256 colors
linux the console of linux without a desktop, with 8 colors
dumb a terminal that can't do anything, so programs only print plain text
vt100 a terminal from 1978, without colors
vt220 a terminal from 1983, without colors
cygwin the console of windows, for cygwin
ansi any terminal that knows the usual codes, with 8 colors
nsterm the app terminal on macs
]],
}
