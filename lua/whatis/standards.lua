-- what standards are about, in a few words. a number after > is what replaced it
local M = {}

-- the ones that code mentions the most
M.rfc = [[
19||two ideas against full memory in the arpanet's computers
20||ascii
527||arpawocky, a poem about the arpanet after jabberwocky
742|>1288|finger, which shows who is logged in
768||udp
791||ipv4
792||icmp for ipv4, what ping uses
793|>9293|tcp
821|>5321|smtp, how mail gets sent
822|>5322|what a mail looks like
826||arp, finds the mac address for an ip address
850|>5536,5537|what a message on usenet looks like
854||telnet
862||echo, which sends everything back
863||discard, which throws everything away
864||chargen, which sends characters without end
865||quote of the day
867||daytime, which sends the time as text
868||time, in seconds since 1900
894||ip packets over ethernet
919||broadcasts in ip networks
931|>1413|asks a server who a connection belongs to
959||ftp
977|>3977|nntp, for reading usenet
1001||netbios over tcp and udp, the ideas
1002||netbios over tcp and udp, what the packets look like
1034||dns, the ideas
1035||dns, what messages and zone files look like
1036|>5536,5537|what a message on usenet looks like
1055||slip, ip over a serial line
1057||sun rpc, version 2
1058||rip, a simple routing protocol
1094||nfs, version 2
1101||names for networks in dns
1112||ip multicast
1122||what a computer has to do on the internet: ip, tcp and udp
1123||what a computer has to do on the internet: dns, mail, ftp and telnet. dates in mail got four digits for the year here
1149||ip over carrier pigeons, an april fools' joke that people really tried
1155||how the numbers in snmp are arranged
1157||snmp, version 1
1179||lpd, printing over the network
1183||dns records like RP and AFSDB
1213||mib-ii, the numbers that every device has in snmp
1282||rlogin
1288||finger, which shows who is logged in
1305|>5905|ntp, version 3
1319|>6149|md2, a hash that's not safe anymore
1320|>6150|md4, a hash that's not safe anymore
1321||md5, a hash that's not safe anymore
1323|>7323|large tcp windows and timestamps
1345||short names for characters, like a: for ä. vim's digraphs come from here
1350||tftp, a very simple way to copy files
1413||ident, tells who a connection belongs to
1421||pem for mail. the -----BEGIN lines come from here
1423||the algorithms of pem for mail
1424||certificates in pem for mail
1436||gopher, a web from before the web
1459||irc
1510|>4120,6649|kerberos 5
1521|>2045,2046,2047,2049,4289,6838|mime, attachments in mail
1522|>2045,2046,2047,2049,4289,6838|letters other than ascii in mail headers, like =?utf-8?q?
1630||urls, the first version by tim berners-lee
1700|>3232|the numbers of ports, protocols and so on, now kept by iana
1738|>3986,4248,4266|urls
1766|>3282,4647,5646|language tags like en-US
1771|>4271|bgp 4, how the networks of the internet find each other
1808|>3986|relative urls
1813||nfs, version 3
1847||signed and encrypted mail
1866|>2854|html 2.0
1867|>2854|uploading files in html forms
1869|>5321|ehlo, how a mail server says what else it can do
1870||smtp: how large a mail is
1886|>3596|AAAA records for ipv6 in dns
1894|>3464|mails that say a mail couldn't be delivered
1912||common mistakes with dns
1918||private ip addresses: 10.x.x.x, 172.16 to 172.31 and 192.168.x.x
1928||socks 5, a proxy for any connection
1929||user name and password for socks 5
1939||pop3
1945||http/1.0
1950||zlib, deflate with a small header and a checksum
1951||deflate, what's inside of gzip, zip and png
1952||gzip
1995||ixfr, dns servers only send what changed
1996||dns notify, tells other servers that a zone changed
2003||ip inside of ip, for tunnels
2004||ip inside of ip with a smaller header
2018||sack, tcp says which parts arrived
2030|>5905|sntp, a simpler ntp
2045||mime, how mail says what it contains. base64 and quoted-printable are from here
2046||mime types like text/plain and multipart/mixed
2047||letters other than ascii in mail headers, like =?utf-8?q?
2048|>4289,6838|how to register mime types
2049||mime, with examples
2068|>9110,9111,9112|http/1.1, the first version
2069|>7616,7617,9110|digest login for http
2070|>2854|html in all languages
2083||png
2087|>9208|how much space a mailbox has, for imap
2088|>7888|imap literals without waiting for the server
2104||hmac, a hash with a key
2109|>6265|cookies
2119||what MUST, SHOULD and MAY mean in these documents
2131||dhcp, how a computer gets its ip address
2132||the options of dhcp
2136||changing dns records over the network (nsupdate)
2141|>8141|urns like urn:isbn:0451450523
2145|>9110,9112|what the version number of http means
2152||utf-7, unicode in 7 bits for mail
2177||imap idle, the server says when there's new mail
2181||dns, made clearer: ttls, CNAMEs and more
2183||content-disposition, whether a file gets shown or saved
2195||cram-md5, a login without sending the password
2202||examples for hmac-md5 and hmac-sha1, for tests
2228||security for ftp
2231||long and foreign file names in mail, like filename*=utf-8''
2243||one-time passwords, more answers
2246|>9846|tls 1.0
2251|>4510,4511,4512,4513|ldap 3
2253|>4510,4514|how ldap writes names, like cn=ada,dc=example,dc=com
2254|>4510,4515|how ldap filters look, like (&(uid=ada)(mail=*))
2255|>4510,4516|ldap urls
2268||rc2, an old cipher
2279|>3629|utf-8
2295||the client picks between versions of a page
2307||unix users and groups in ldap
2308||how long dns remembers that a name doesn't exist
2315||pkcs #7, signed and encrypted data
2324||coffee pots over http, an april fools' joke. 418 i'm a teapot is from here
2326|>7826|rtsp, controls cameras and video streams
2327|>8866|sdp, describes a call or a stream
2328||ospf 2, routing inside of a network
2338|>9568|vrrp, two routers share one address
2342||where imap keeps shared and other people's folders
2347||options for tftp
2348||larger blocks for tftp
2349||timeouts and sizes for tftp
2368|>6068|mailto: links
2373|>4291|what ipv6 addresses look like
2387||multipart/related, parts of a mail that belong together
2388|>7578|multipart/form-data, how html forms send files
2396|>3986|what a url looks like
2397||data: urls
2401|>4301|ipsec
2425|>6350|what vcards are made of
2426|>6350|vcard 3.0, contacts
2440|>9580|openpgp, what pgp and gpg write
2445|>5545|icalendar, .ics files
2449||how a pop3 server says what it can do (CAPA)
2453||rip 2, a simple routing protocol
2459|>5280|certificates (x.509)
2460|>8200|ipv6
2487|>3207|starttls for smtp
2518|>4918|webdav, files over http
2526||ipv6 addresses that are kept free in every network
2544||how to test the speed of routers and switches. 198.18.x.x is kept free for it
2549||ip over carrier pigeons with quality of service, an april fools' joke
2553|>3493|the socket functions for ipv6
2554|>4954|logging in for smtp (AUTH)
2557||mhtml, a web page with its pictures in one file
2560|>6960|ocsp, asks whether a certificate was taken back
2578||how the numbers of snmp are defined
2579||common types for snmp
2580||what a device has to have for snmp
2581|>5681|how tcp slows down when the network is full
2595||starttls for imap and pop3
2606||names that nobody can register: example.com, .test, .invalid and .localhost
2616|>9110,9111,9112|http/1.1
2617|>7616,7617,9110|basic and digest login for http
2683||advice for imap servers
2718|>7595|advice for new kinds of urls
2732|>3986|ipv6 addresses in urls, in [ ]
2743||gss-api, one interface for logins like kerberos
2774||how to extend http
2781||utf-16
2782||SRV records, where a service runs in dns
2784||gre, a tunnel for any protocol
2798||inetOrgPerson, a person in ldap
2812||irc, for clients
2813||irc, for servers
2818|>9110|https
2821|>5321|smtp, how mail gets sent
2822|>5322|what a mail looks like
2831|>6331|digest-md5, a login
2849||ldif, ldap entries as text
2854||the mime type text/html
2863||the numbers of network interfaces in snmp
2865||radius, logins for wifi and networks
2866||radius, how long somebody was online
2869||more for radius
2890||keys and sequence numbers for gre
2898|>8018|pkcs #5, pbkdf2 turns a password into a key
2910|>8010|ipp, printing over the network: what gets sent
2911|>8011|ipp, printing over the network: the ideas
2920||several smtp commands at once
2965|>6265|cookies, a second try that no browser used
2971||imap: client and server say who they are
2978||how to register character sets
2986||pkcs #10, a request for a certificate (.csr)
3003||the mime type audio/mpeg
3030||smtp: large mails in pieces, and binary ones
3041|>8981|ipv6 addresses that change, for privacy
3066|>4647,5646|language tags like en-US
3161||timestamps that prove when something was signed
3164|>5424|syslog, the old way. it writes down what programs did already
3168||ecn, routers mark packets instead of dropping them
3171|>5771|who gets which multicast addresses
3174||sha-1, a hash that's not safe anymore
3207||starttls for smtp
3229||http sends only what changed
3232||there is no list of numbers in an rfc anymore, iana has them
3261||sip, phone calls over the internet
3264||how two sides of a call agree on what to send
3268|>9846|aes for tls
3279||the names of algorithms in certificates
3280|>5280|certificates (x.509)
3282||content-language
3315|>9915|dhcp for ipv6
3330|>6890|ipv4 addresses for special uses
3339||dates like 2026-12-23T12:00:00Z, a stricter iso 8601
3348||imap: which folders have others in them
3390||how much tcp sends at the start
3394||aes key wrap, encrypts a key with another key
3411||snmp 3, the ideas
3412||snmp 3, how messages get handled
3413||snmp 3, what programs do with it
3414||snmp 3, users and encryption
3415||snmp 3, who can see what
3416||snmp, what can be asked
3417||snmp over udp and others
3418||numbers about snmp itself
3447|>8017|pkcs #1, rsa
3454|>8264|stringprep, makes names in unicode comparable
3458||what a mail is about, like a voice message
3461||asks the mail server to say whether a mail arrived
3462|>6522|multipart/report, mails from mail servers
3463||mail errors like 5.1.1
3464||mails that say a mail couldn't be delivered
3489|>8489|stun, finds out your address from outside
3490|>5890,5891|names like müller.de in dns, the 2003 rules
3491|>5891|nameprep, makes names in dns comparable
3492||punycode, müller becomes xn--mller-kva
3493||the socket functions for ipv6
3501|>9051|imap 4rev1, mail that stays on the server
3513|>4291|what ipv6 addresses look like
3526||large primes for diffie-hellman, used by ipsec and ssh
3530|>7530|nfs, version 4
3533||ogg, a file for sound and video
3534|>5334|the mime type application/ogg
3542||more socket functions for ipv6
3546|>6066,9846|tls extensions like the name of the server
3548|>4648|base64, base32 and base16
3550||rtp, sound and video in real time
3551||the usual formats for calls over rtp
3596||AAAA records for ipv6 in dns
3610||ccm, a way to encrypt with aes
3629||utf-8
3659||more ftp commands: SIZE, MDTM and MLSD
3676||format=flowed, long lines in plain mail
3678||joining multicast groups by sender
3696||checking names of domains in programs
3711||srtp, encrypted calls
3720|>7143|iscsi, disks over the network
3748||eap, logins for wifi and networks
3834||how to answer mails automatically, like when you're on vacation
3849||2001:db8::/32, ipv6 addresses for examples
3852|>5652|cms, signed and encrypted data
3875||cgi, how a web server runs a program
3879||no more site-local addresses (fec0::/10) in ipv6
3920|>6120|xmpp (jabber)
3921|>6121|xmpp (jabber), chatting and who's online
3927||169.254.x.x, addresses a computer picks when there's no dhcp
3948||ipsec through nat, inside of udp
3977||nntp, for reading usenet
3986||what a url looks like
3987||iris, urls with any letters in them
4007||which network an ipv6 address is for, like fe80::1%eth0
4013|>8265|saslprep, makes user names and passwords comparable
4033||dnssec, the ideas
4034||dnssec, its records: DNSKEY, RRSIG, NSEC and DS
4035||dnssec, what servers and resolvers do
4055||more names for rsa in certificates
4120||kerberos 5
4121||kerberos 5 with gss-api
4122|>9562|uuids, versions 1 to 5
4132|>5932|camellia for tls
4155||mbox, a file with many mails
4162||seed for tls
4178||spnego, picks between kerberos and ntlm. "negotiate" in http uses it
4180||csv
4193||private ipv6 addresses, fc00::/7
4213||ipv6 over ipv4 networks
4217||ftp with tls
4231||examples for hmac with sha-2, for tests
4248||telnet: links
4251||ssh, the ideas
4252||ssh, logging in
4253||ssh, encryption and keys
4254||ssh, sessions and forwarding
4255||sshfp, the fingerprint of an ssh server in dns
4256||ssh, logging in with questions, like for a code
4266||gopher: links
4271||bgp 4, how the networks of the internet find each other
4279||tls with a shared key
4287||atom, feeds
4289||how to register mime types and more
4291||what ipv6 addresses look like
4301||ipsec
4302||ipsec, only signed (ah)
4303||ipsec, encrypted (esp)
4306|>7296|ikev2, agrees on keys for ipsec
4329|>9239|the mime types of javascript
4330|>5905|sntp, a simpler ntp
4337||the mime types of mp4
4343||upper and lower case don't matter in dns
4346|>9846|tls 1.1
4347|>9147|dtls 1.0, tls over udp
4366|>6066,9846|tls extensions like the name of the server
4408|>7208|spf, which servers can send mail for a domain
4419||ssh, diffie-hellman with other primes
4422||sasl, one way to log in for many protocols
4443||icmp for ipv6, what ping uses
4467||imap urls that give access to one mail
4468||smtp fetches a part from imap (BURL)
4469||imap puts a mail together from others (CATENATE)
4492|>9846|elliptic curves for tls
4505||logging in as nobody, for sasl
4506||xdr, how sun rpc and nfs write their data
4507|>9846|tls sessions that go on without the server storing them
4510||ldap, which rfcs belong to it
4511||ldap, the protocol
4512||ldap, what entries look like
4513||ldap, logging in
4514||how ldap writes names, like cn=ada,dc=example,dc=com
4515||how ldap filters look, like (&(uid=ada)(mail=*))
4516||ldap urls
4517||ldap, types of values and how to compare them
4519||ldap, common fields like cn and sn
4549||how mail programs keep up with imap when they were offline
4566|>8866|sdp, describes a call or a stream
4592||how * works in dns
4616||plain, user name and password for sasl
4627|>8259|json, the first version
4632||cidr, networks like 10.0.0.0/8
4634|>6234|sha-2
4646|>5646|language tags like en-US
4647||finds the best language tag, like for accept-language
4648||base64, base32 and base16
4681||which windows user it is, for tls
4716||public ssh keys in a file
4760||bgp for ipv6 and others
4785||tls with a shared key and no encryption
4791||caldav, calendars over http
4861||ipv6: finding neighbors and routers
4862||ipv6: a computer picks its own address (slaac)
4880|>9580|openpgp, what pgp and gpg write
4918||webdav, files over http
4941|>8981|ipv6 addresses that change, for privacy
4954||logging in for smtp (AUTH)
5011||how resolvers get new dnssec root keys
5023||atompub, editing feeds over http
5032||imap: search for mails from the last hours
5054||srp, tls with a password
5077|>9846|tls sessions that go on without the server storing them
5083||cms with ciphers like aes-gcm
5116||aead, one interface for ciphers like aes-gcm
5137||how to write unicode in ascii, like \u'00e9'
5155||nsec3, dnssec without showing all names of a zone
5161||imap: the client turns extensions on (ENABLE)
5176||radius: the server changes or ends a session
5180||how to test the speed of ipv6 routers
5198||unicode for sending text: utf-8 and nfc
5208|>5958|pkcs #8, private keys in a file
5216||eap-tls, wifi with a certificate instead of a password
5228||sieve, filters for mail
5234||abnf, the grammar in these documents
5245|>8445,8839|ice, finds a way for two computers to talk through nat
5246|>9846|tls 1.2
5248||where mail errors like 5.1.1 are kept
5256||imap: sorted mails and conversations
5258||more for imap's LIST
5280||certificates (x.509) and lists of those that were taken back
5288||aes-gcm for tls
5289||aes-gcm with elliptic curves for tls
5297||aes-siv, a cipher that forgives using a nonce twice
5321||smtp, how mail gets sent
5322||what a mail looks like
5334||the mime types of ogg files
5340||ospf for ipv6
5389|>8489|stun, finds out your address from outside
5397||webdav: who am i logged in as
5424||syslog
5425||syslog over tls
5426||syslog over udp
5480||keys for elliptic curves in certificates
5487||aes-gcm with a shared key for tls
5489||shared keys with elliptic curves for tls
5524||imap: fetches parts by url
5531||sun rpc, version 2
5536||what a message on usenet looks like
5537||how usenet works
5545||icalendar, .ics files
5546||invitations in calendars
5646||language tags like en-US
5647||aes-gcm for ssh
5649||aes key wrap for keys of any length
5652||cms, signed and encrypted data
5656||elliptic curves for ssh
5661|>8881|nfs, version 4.1
5681||how tcp slows down when the network is full
5705||keys for other uses out of a tls connection
5735|>6890|ipv4 addresses for special uses
5737||ipv4 addresses for examples: 192.0.2.x, 198.51.100.x and 203.0.113.x
5746||closes a hole in how tls connections got renewed
5763||encrypted calls with keys from dtls
5764||dtls-srtp, encrypted calls like in webrtc
5766|>8656|turn, a server in the middle when two computers can't reach each other
5771||who gets which multicast addresses
5785|>8615|/.well-known/ in urls
5789||http patch
5802||scram, a login that doesn't show the password to the server
5842||webdav: one file in several folders
5861||stale-while-revalidate and stale-if-error, caches can use old answers for a while
5869||hkdf, makes several keys out of one
5870||geo: links with coordinates
5878||who can do what, for tls
5890||names like müller.de in dns, the words used
5891||names like müller.de in dns
5892||which characters names in dns can have
5893||names in dns that are written from right to left
5894||names like müller.de in dns, why it's done like that
5895||how to clean up names before looking them up
5905||ntp, version 4
5915||private keys for elliptic curves, in files with BEGIN EC PRIVATE KEY
5929||ties a login to its tls connection
5932||camellia with sha-256 for tls
5952||how to write ipv6 addresses: short, in lower case, with one ::
5958||private keys in a file, the newer pkcs #8
5987|>8187|other letters in http headers, like filename*=utf-8''
5988|>8288|link headers, like for the next page
5996|>7296|ikev2, agrees on keys for ipsec
6020||yang, describes the settings of network devices
6052||ipv4 addresses inside of ipv6 ones, 64:ff9b::/96
6066||tls extensions like the name of the server (sni)
6068||mailto: links
6070||examples for pbkdf2, for tests
6091||openpgp keys for tls
6101||ssl 3.0
6120||xmpp (jabber)
6121||xmpp (jabber), chatting and who's online
6125|>9525|how to check that a certificate fits the name of a server
6145|>7915|turns ipv4 packets into ipv6 ones and back
6146||nat64, ipv6 computers reach ipv4 ones
6147||dns64, makes ipv6 addresses for names that only have ipv4
6149||md2 isn't safe anymore
6150||md4 isn't safe anymore
6154||imap: which folder is for sent, trash or drafts
6176||no more ssl 2.0
6209||aria for tls
6234||sha-2, hmac and hkdf with code in c
6241||netconf, changes the settings of network devices
6265||cookies
6266||content-disposition in http, the name of a download
6298||how long tcp waits before it sends something again
6303||names that dns servers answer themselves, like 10.in-addr.arpa
6331||digest-md5 shouldn't be used anymore
6335||who gets which port number
6347|>9147|dtls 1.2, tls over udp
6350||vcard 4.0, contacts
6352||carddav, contacts over http
6367||camellia for tls, more of it
6376||dkim, mails signed by the domain they come from
6386||vp8, a video format
6409||sending mail from a mail program, on port 587
6415||/.well-known/host-meta, facts about a site
6455||websocket
6522||multipart/report, mails from mail servers
6531||smtp for addresses with other letters than ascii
6532||mail headers in utf-8
6555|>8305|happy eyeballs, tries ipv6 and ipv4 at almost the same time
6570||url templates, like /users/{id}{?page}
6585||http 428, 429 (too many requests), 431 and 511
6587||syslog over tcp
6598||100.64.0.0/10, addresses that internet providers share between customers
6605||ecdsa for dnssec
6614||radsec, radius over tls
6637|>9580|elliptic curves for openpgp
6649||no more des and rc4 in kerberos
6655||aes-ccm for tls
6690||links between small devices
6694||about: pages, like about:blank
6698||tlsa records, the certificate of a server in dns (dane)
6716||opus, a sound format
6724||which address to use when there are several, for ipv6
6749||oauth 2.0
6750||oauth 2.0 bearer tokens, Authorization: Bearer
6761||names with a special meaning, like localhost and .test
6762||mdns, names that end in .local without a server
6763||dns-sd, finds printers and other services in the network
6797||hsts, a site can only be opened with https
6838||how to register mime types, and what vnd. in them means
6844|>8659|caa records, which authorities can make certificates for a domain
6851||imap: moves mails to another folder
6856||utf-8 for pop3
6874|>9844|fe80::1%25eth0, the network card in an ipv6 url
6890||ip addresses for special uses
6891||edns, larger dns messages with options
6896||sessions stored in signed and encrypted cookies
6901||json pointer, /users/0/name
6902||json patch, a list of changes like add and remove
6920||names for data made out of its hash
6960||ocsp, asks whether a certificate was taken back
6962|>9162|certificate transparency, public lists of all certificates
6964||isatap, ipv6 over an ipv4 network
6979||dsa and ecdsa without random numbers
7009||oauth 2.0, takes a token back
7033||webfinger, finds an account by its address. mastodon uses it
7049|>8949|cbor, a binary json
7089||old versions of web pages (memento)
7095||jcard, vcards as json
7143||iscsi, disks over the network
7158|>8259|json
7159|>8259|json
7162||imap: only the changes since the last time (CONDSTORE, QRESYNC)
7168||tea over http, an april fools' joke
7208||spf, which servers can send mail for a domain
7217||ipv6 addresses that stay the same in one network but can't be followed to others
7230|>9110,9112|http/1.1, what messages look like
7231|>9110|http/1.1, methods, status codes and headers
7232|>9110|http/1.1, etags and if-modified-since
7233|>9110|http/1.1, only a part of a file (range)
7234|>9111|http/1.1, caching
7235|>9110|http/1.1, logging in: 401 and www-authenticate
7238|>9110|http 308, permanent redirect
7239||the forwarded header, instead of x-forwarded-for
7240||the prefer header, like return=minimal
7250||plain keys instead of certificates for tls
7251||aes-ccm with elliptic curves for tls
7252||coap, http for small devices
7292||pkcs #12, certificate and private key in one file (.p12, .pfx)
7296||ikev2, agrees on keys for ipsec
7301||alpn, picks http/2 while tls starts
7323||large tcp windows and timestamps
7344||a zone tells its parent about new dnssec keys
7348||vxlan, virtual networks inside of udp
7366||tls encrypts first and signs then
7396||json merge patch, only the fields that change, and null deletes
7405||abnf: text where upper and lower case matter
7413||tcp fast open, data in the first packet
7464||json text sequences, many json texts with a character in front
7468||pem, files with -----BEGIN CERTIFICATE-----
7469||public key pinning, browsers took it out again
7489|>9989,9990,9991|dmarc, what to do with mails that fail spf and dkim
7507|>8996|stops attacks that make tls pick an old version
7515||jws, signed json. the three parts of a jwt are from here
7516||jwe, encrypted json
7517||jwk, keys as json
7518||jwa, algorithms like RS256 and ES256 for tokens
7519||json web tokens (jwt)
7523||a jwt instead of a client secret, for oauth
7530||nfs, version 4
7538|>9110|http 308, permanent redirect
7539|>8439|chacha20 and poly1305
7540|>9113|http/2
7541||hpack, how http/2 makes headers smaller
7564|>8264|precis, makes names in unicode comparable
7565||acct: links, like acct:ada@example.com
7578||multipart/form-data, how html forms send files
7591||oauth 2.0, programs register themselves
7592||oauth 2.0, programs change how they are registered
7595||how to register new kinds of urls
7616||digest login for http
7617||basic login for http, user:password in base64
7627|>9846|ties the keys of tls to the whole start of the connection
7628||oauth for imap and smtp
7633||must-staple, a certificate that needs an ocsp answer
7636||pkce, protects oauth in apps and browsers
7637||nvgre, virtual networks inside of gre
7638||the thumbprint of a jwk
7641||coap: the server says when something changes
7662||oauth 2.0, asks whether a token is still good
7671||tlsa records, more about how to use them
7672||tlsa records for mail servers
7677||scram with sha-256, for logins like in postgres
7685||makes the first tls message longer, for broken servers
7686||.onion names, for tor
7692||websocket messages packed with deflate
7725||http 451, not allowed for legal reasons
7748||curve25519 and curve448, x25519 and x448
7766||dns over tcp
7797||jws without base64 for the payload
7807|>9457|problem details, errors as json (application/problem+json)
7826||rtsp 2.0, controls cameras and video streams
7828||dns connections that stay open
7838||alt-svc, how a server says that it has http/3
7845||opus in ogg files
7858||dns over tls (dot), port 853
7862||nfs, version 4.2
7871||dns servers send a part of the client's address along
7873||cookies for dns, against fake addresses
7888||imap literals without waiting for the server
7914||scrypt, makes passwords slow to guess
7915||turns ipv4 packets into ipv6 ones and back
7919||fixed primes for diffie-hellman in tls
7932||brotli
7938||bgp inside of data centers
7946||geojson. longitude comes first
7947||bgp where many networks meet
7950||yang 1.1, describes the settings of network devices
7959||coap: large messages in blocks
8010||ipp, printing over the network: what gets sent
8011||ipp, printing over the network: the ideas
8017||pkcs #1, rsa with oaep and pss
8018||pkcs #5, pbkdf2 turns a password into a key
8032||ed25519 and ed448, signatures
8037||ed25519 and x25519 for tokens (EdDSA)
8040||restconf, netconf over http
8078||a zone tells its parent to start or stop dnssec
8080||ed25519 for dnssec
8089||file: urls
8141||urns like urn:isbn:0451450523
8152|>9052,9053|cose, signed and encrypted cbor
8174||MUST and SHOULD only count when they're in capital letters
8187||other letters in http headers, like filename*=utf-8''
8198||dns servers answer from dnssec's proof that a name doesn't exist
8200||ipv6
8215||64:ff9b:1::/48, for turning ipv4 into ipv6 in your own network
8221||which ciphers ipsec has to have
8246||cache-control: immutable, a file that never changes
8259||json
8264||precis, makes names in unicode comparable
8265||precis for user names and passwords
8288||link headers, like for the next page
8297||http 103, early hints about what a page will need
8305||happy eyeballs 2, tries ipv6 and ipv4 at almost the same time
8308||ssh: both sides say what they can do
8312|>9438|cubic, how linux slows tcp down when the network is full
8314||mail over tls from the start, instead of starttls
8332||rsa with sha-2 for ssh (rsa-sha2-256)
8375||home.arpa, a name for networks at home
8410||ed25519 and x25519 in certificates
8414||oauth 2.0, where a server lists its urls (/.well-known/oauth-authorization-server)
8415|>9915|dhcp for ipv6
8422|>9846|elliptic curves for tls 1.2
8437||imap: logs out without closing the connection
8439||chacha20 and poly1305
8441||websockets inside of http/2
8445||ice, finds a way for two computers to talk through nat
8446|>9846|tls 1.3
8447||which algorithms for tls are recommended
8448||a tls 1.3 connection, byte by byte
8452||aes-gcm-siv, forgives using a nonce twice
8470||http with tls 1.3's early data, and status 425
8474||imap: ids for mails that never change
8478|>8878|zstandard
8482||how dns servers can answer ANY with very little
8484||dns over https (doh)
8489||stun, finds out your address from outside
8499|>9499|words about dns
8514||imap: when a mail was put into a folder
8536|>9636|tzif, the files in /usr/share/zoneinfo
8555||acme, how let's encrypt gives out certificates
8594||the sunset header, when an api goes away
8610||cddl, describes what json and cbor look like
8615||/.well-known/ in urls
8617||arc, forwarded mails that still pass dmarc
8620||jmap, a json api for mail and more
8621||jmap for mail
8624|>9904|which algorithms dnssec has to have
8628||oauth 2.0 for tvs and command lines, where you type a code on your phone
8633||advice for running ntp
8656||turn, a server in the middle when two computers can't reach each other
8657||caa records for one account or one way to check
8659||caa records, which authorities can make certificates for a domain
8693||oauth 2.0, swaps one token for another
8701||grease, tls sends made-up values so that servers learn to ignore them
8707||oauth 2.0, says which api a token is for
8709||ed25519 for ssh
8767||dns servers can use old answers when the real one is down
8785||json in one fixed form, for signing
8825||webrtc, the ideas
8829|>9429|how webrtc connections get set up in javascript
8831||webrtc data channels
8832||how webrtc data channels get opened
8839||how two sides of a call agree on a way through nat
8866||sdp, describes a call or a stream
8878||zstandard
8879||smaller certificates in tls
8881||nfs, version 4.1
8927||json type definition, a small schema for json
8941|>9651|lists and dictionaries in http headers
8942||client hints, the browser tells about the device
8949||cbor, a binary json
8959||secret-token: in front of keys, so they're easy to find when they leak
8981||ipv6 addresses that change, for privacy
8996||no more tls 1.0 and 1.1
9000||quic, what http/3 runs on
9001||tls inside of quic
9002||how quic notices lost packets
9018||how to make dns cookies
9051||imap 4rev2, mail that stays on the server
9052||cose, signed and encrypted cbor
9053||the algorithms of cose
9068||oauth 2.0 access tokens as jwt
9106||argon2, makes passwords slow to guess
9110||http, methods, status codes and headers for all versions
9111||http, caching
9112||http/1.1
9113||http/2
9114||http/3
9116||security.txt, who to tell about a security hole
9126||oauth 2.0, sends the request to the server first (par)
9147||dtls 1.3, tls over udp
9150||tls 1.3 without encryption
9155||no more md5 and sha-1 in tls 1.2
9162||certificate transparency 2
9180||hpke, encrypts something for a public key
9204||qpack, how http/3 makes headers smaller
9207||oauth 2.0, the server says who it is in its answer
9208||how much space a mailbox has, for imap
9211||the cache-status header, whether a cache had the answer
9213||cache-control for one kind of cache, like cdn-cache-control
9218||which files http/2 and http/3 send first
9221||quic without sending lost packets again
9225||software bugs are harmful, an april fools' joke
9230||dns over https through a proxy, so that nobody knows who asked what
9239||the mime type of javascript is text/javascript
9250||dns over quic (doq)
9293||tcp
9309||robots.txt
9334||how a device proves what it runs
9364||dnssec, a list of everything that belongs to it
9421||signed http messages
9429||how webrtc connections get set up in javascript
9438||cubic, how tcp slows down when the network is full
9449||dpop, tokens that only work together with a key
9457||problem details, errors as json (application/problem+json)
9460||https and svcb records in dns
9499||words about dns
9500||private keys that everybody knows, for tests
9512||the mime type application/yaml
9525||how to check that a certificate fits the name of a server
9530||the content-digest header, a hash of what's sent
9535||jsonpath, $.store.book[0].title
9562||uuids, with the newer versions 6, 7 and 8
9568||vrrp, two routers share one address
9580||openpgp, with newer ciphers
9636||tzif, the files in /usr/share/zoneinfo
9651||lists and dictionaries in http headers
9700||how to use oauth 2.0 safely
9715||dns without broken up packets
9728||oauth 2.0, where an api says which server gives out its tokens. mcp uses it
9745||the deprecation header, an api that shouldn't be used anymore
9844||fe80::1%eth0, ipv6 addresses with a network card, in places where people type them
9846||tls 1.3, the newer text
9849||encrypted client hello, hides which site you open
9881||ml-dsa, signatures that quantum computers can't break, in certificates
9904||which algorithms dnssec has to have
9915||dhcp for ipv6
9989||dmarc, what to do with mails that fail spf and dkim
9990||dmarc, the reports about all mails of a day
9991||dmarc, the reports about single mails that failed
]]

-- changes to python, with the version that got them
M.pep = [[
0||the list of all peps
1||what a pep is and how one gets accepted
3|withdrawn|how bugs in python get handled
4||which old modules go away
7||how c code in python itself should look
8||how python code should look: 4 spaces, 79 characters a line, snake_case
11||which systems python supports
13||how the people behind python make decisions
20||the zen of python, what "import this" prints
205|2.1|weak references, the weakref module
227|2.1|inner functions see the variables around them
234|2.1|iterators, __iter__ and next
235|2.1|imports on systems where upper and lower case don't matter
236|2.1|from __future__ import
237|2.2|int and long become one type
238|2.2|1/2 is 0.5 and 1//2 is 0
241|>314|what a package says about itself, version 1.0
247||what hash modules look like, like hashlib's update and digest
249||what database modules look like: connect, cursor and execute
252|2.2|types and classes look the same from inside
253|2.2|classes can inherit from built-in types
255|2.2|generators, yield
257||how docstrings should look
263|2.3|# -*- coding: utf-8 -*- at the top of a file
274|2.7,3.0|dict comprehensions, {k: v for k, v in x}
279|2.3|enumerate
282|2.3|the logging module
285|2.3|True and False
289|2.4|generator expressions, (x for x in y)
302|2.3|hooks that change how import finds modules
305|2.3|the csv module
307|2.3|pickle protocol 2
308|2.5|x if a else y
309|2.5|functools.partial
314|2.5 >345|what a package says about itself, version 1.1
318|2.4|decorators, @something above a function
322|2.4|reversed
324|2.4|the subprocess module
327|2.4|the decimal module
328|2.4,2.5,2.6|from . import x, and brackets around long imports
333||wsgi, how web servers call python programs
338|2.5|python -m
341|2.5|try, except and finally together
342|2.5|generators that take values, send() and throw()
343|2.5|with
345|2.7 >566|what a package says about itself, version 1.2
352|2.5|all exceptions come from BaseException
353|2.5|lists and other things with more than 2 billion entries (Py_ssize_t)
362|3.3|inspect.signature
366|2.6,3.0|relative imports in a file started with python -m
370|2.6,3.0|packages for one user, pip install --user
371|2.6,3.0|the multiprocessing module
372|2.7,3.1|collections.OrderedDict
373||when the versions of python 2.7 came out
376|2.7,3.2|the .dist-info folders of installed packages
378|2.7,3.1|thousands separators in format, like {:,}
380|3.3|yield from
383|3.1|file names that aren't utf-8 (surrogateescape)
384|3.2|the stable abi, one compiled extension for many versions of python (abi3)
389|2.7,3.2|the argparse module
391|2.7,3.2|logging.config.dictConfig
393|3.3|strings that take 1, 2 or 4 bytes for each character
397|3.3|py, the launcher on windows
404||there will be no python 2.8
405|3.3|the venv module
409|3.3|raise ... from None
412|3.3|objects of a class share the names of their attributes, which saves memory
414|3.3|u'...' works in python 3 again
418|3.3|time.monotonic and time.perf_counter
420|3.3|packages without an __init__.py
421|3.3|sys.implementation
424|3.4|__length_hint__, how many things an iterator will probably give
425|3.4|the end of wheel names, like cp312-cp312-win_amd64
426|withdrawn >566|what a package says about itself, version 2.0
427||wheels, .whl files
428|3.4|the pathlib module
432|withdrawn|how python starts up
434||the idle editor may get new things in old versions
435|3.4|the enum module
440||how versions of packages look and compare, like 1.0rc1 and ~=2.2
441|3.5|programs in one .pyz file
442|3.4|objects with __del__ in circles get cleaned up
443|3.4|functools.singledispatch
445|3.4|programs can bring their own memory allocator
446|3.4|files aren't passed on to programs that python starts
448|3.5|more places for * and **, like [*a, *b]
450|3.4|the statistics module
451|3.4|what python knows about a module, module.__spec__
453||pip comes with python
456|3.4|a safer hash for strings, siphash
457||a way to write that arguments have no name, the / in help()
461|3.5|% works for bytes
465|3.5|@ multiplies matrices
466|2.7.9|newer tls for python 2.7
467|not accepted yet|small changes to bytes and bytearray
468|3.6|**kwargs keep their order
471|3.5|os.scandir
475|3.5|system calls get repeated when a signal interrupts them
476|2.7.9,3.4.3,3.5|https checks certificates
479|3.5|a StopIteration inside of a generator is an error
482||where the ideas for type hints came from
483||the theory behind type hints
484|3.5|type hints and the typing module
485|3.5|math.isclose
486|3.5|the launcher on windows knows virtual environments
487|3.6|__init_subclass__ and __set_name__
488|3.5|no more .pyo files
489|3.5|extensions in c that load in two steps
492|3.5|async and await
493|2.7.12|how linux systems turn on checking certificates in python 2.7
495|3.6|times that happen twice when clocks go back (fold)
498|3.6|f-strings
503||how a package index like pypi lists packages, /simple/
505|put off|?? and ?. for None
506|3.6|the secrets module
508||how a package says what it needs, like requests>=2; python_version < "3.11"
509|3.6 >699|a hidden version number in every dict
513|>600|manylinux1, wheels that work on most linux systems
515|3.6|1_000_000
516|rejected|other tools than setuptools can build a package
517||[build-system] in pyproject.toml
518||build-system.requires in pyproject.toml
519|3.6|os.PathLike, paths work where names of files do
520|3.6|classes remember the order of what's in them
523|3.6|tools can replace how python runs a function
524|3.6|os.urandom waits until linux has enough randomness
525|3.6|generators with async and yield
526|3.6|types for variables, x: int = 1
528|3.6|utf-8 in the windows console
529|3.6|utf-8 for file names on windows
530|3.6|async for in comprehensions
537||when the versions of python 3.7 came out
538|3.7|python uses utf-8 when the system says LANG=C
539|3.7|thread-local storage for extensions in c
540|3.7|utf-8 mode, python -X utf8
544|3.8|typing.Protocol, types that fit because of their methods
550|withdrawn|variables that belong to a task
552|3.7|.pyc files that come out the same every time
553|3.7|breakpoint()
554|3.13 >734|several interpreters in one process
557|3.7|dataclasses
560|3.7|classes like list[int], __class_getitem__
561|3.7|py.typed and packages with only types
562|3.7|__getattr__ for modules
563|3.7 >649,749|from __future__ import annotations
564|3.7|time.time_ns
565|3.7|warnings about old things show up in the main program
566||what a package says about itself, version 2.1
567|3.7|the contextvars module
570|3.8|arguments without a name, the / in def f(a, /)
571|>600|manylinux2010, wheels that work on most linux systems
572|3.8|the walrus, x := 1
573|3.9|methods in c can reach their module
574|3.8|pickle protocol 5, large data doesn't get copied
578|3.8|audit hooks, programs see what python does
582|rejected|packages in a folder named __pypackages__
584|3.9|| puts two dicts together
585|3.9|list[int] instead of typing.List[int]
586|3.8|Literal["a", "b"]
587|3.8|how programs in c start python (PyConfig)
588||how python moved its bugs to github
589|3.8|typing.TypedDict
590|3.8|faster calls of functions written in c
591|3.8|Final and @final
592||yanked releases, pip only takes them when asked for exactly that version
593|3.9|typing.Annotated
594|3.11|old modules like cgi and telnetlib are gone
596||when the versions of python 3.9 came out
597|3.10|a warning when a file gets opened without an encoding
599|>600|manylinux2014, wheels that work on most linux systems
600||manylinux_2_17 and so on, wheels for linux by the version of glibc
602||a new python every october
603|not accepted yet|a frozenmap type
604|3.10|int | None
609||how the people who work on packaging decide
610||where a package was installed from (direct_url.json)
612|3.10|ParamSpec, types for decorators
613|3.10|typing.TypeAlias
614|3.9|any expression can be a decorator
615|3.9|the zoneinfo module
616|3.9|removeprefix and removesuffix
617|3.9|a new parser for python
618|3.10|zip(strict=True)
619||when the versions of python 3.10 came out
621||[project] in pyproject.toml
622|3.10 >634|match and case, the first version
623|3.10|old ways to reach the text of a string in c are gone
624|3.11|old ways to encode a string in c are gone
625||names of .tar.gz files with source code
626|3.10|exact line numbers for debuggers
627||how installed packages keep a list of their files
628|3.6|math.tau, 2 * pi
631|>621|dependencies in pyproject.toml
632|3.10|distutils is gone
634|3.10|match and case, the exact rules
635|3.10|match and case, why they are like that
636|3.10|match and case, a tutorial
637|rejected|names in square brackets, a[b=1]
638|not accepted yet|macros
639||the license of a package as a short text like MIT OR Apache-2.0
642|rejected|other rules for match and case
643||what a package says about itself, version 2.2, with a list of what may change
644|3.10|python needs openssl 1.1.1
646|3.11|TypeVarTuple, any number of types, like the shape of an array
647|3.10|typing.TypeGuard
649|3.14|annotations get worked out when somebody asks for them
652|3.10|what counts as python's stable c interface
653|not accepted yet|the exact rules for match
654|3.11|exception groups and except*
655|3.11|Required and NotRequired for TypedDict
656||musllinux, wheels for alpine linux
657|3.11|errors point at the exact place in a line
658||pip can read what a package needs without downloading it
659||python makes hot code faster while it runs
660||pip install -e with pyproject.toml
661|3.15|sentinel values, for arguments that nobody gave
662|rejected|pip install -e, another way
664||when the versions of python 3.11 came out
665|rejected >751|a lock file for packages
667|3.13|locals() has clear rules
668||externally managed: pip refuses to install into the python of the system
669|3.12|sys.monitoring, for debuggers and profilers
670|3.11|macros in python's c code become functions
671|not accepted yet|default values for arguments that get worked out when the function runs
672||how unicode can hide things in python code
673|3.11|typing.Self
675|3.11|LiteralString, a type against sql injection
676||how the pages of the peps get built
677|rejected|(int) -> str as a type
678|3.11|add_note, more text for an exception
680|3.11|the tomllib module
681|3.11|dataclass_transform, for libraries like attrs and pydantic
682|3.11|z in format, no more -0.0
683|3.12|objects that never get deleted, like None
684|3.12|one gil for each interpreter
685||names of extras, like the socks in requests[socks]
686|3.15|utf-8 is the default for files, from python 3.15
687|3.12|modules of the standard library don't share state
688|3.12|the buffer protocol for classes written in python
689|3.12|parts of the c interface that may change in every version (PyUnstable_)
690|rejected|lazy imports
691||the list of a package index as json
692|3.12|types for **kwargs with a TypedDict
693||when the versions of python 3.12 came out
694|not accepted yet|uploading packages in several steps
695|3.12|def f[T](x: T) and type X = int
696|3.13|types with a default for TypeVar
697|3.12|classes in c on top of ones that python hides
698|3.12|@override
699|3.12|no more hidden version number in dicts
700||sizes and upload times in a package index
701|3.12|f-strings without limits, like the same quotes inside
702|3.13|@deprecated
703|3.13|python without the gil, free threading
705|3.13|TypedDict entries that can't be changed
706|3.12|tarfile's extractall is safe by default
707|rejected|a shorter way to write __exit__
708|rejected|one package from several indexes, against mix-ups
709|3.12|list comprehensions are faster because they don't call a function
711|not accepted yet|python itself as a wheel
712|rejected|converters for dataclasses
713|rejected|modules that can be called
714||a new name for a field in package indexes
715||no more eggs on pypi
718|not accepted yet|types in square brackets when calling, f[int](1)
719||when the versions of python 3.13 came out
722|rejected >723|dependencies in the comment of a script
723||# /// script, dependencies inside of one file
724|withdrawn|stricter TypeGuard
725|not accepted yet|dependencies that aren't python packages
726|rejected|__setattr__ for modules
727|withdrawn|docs inside of Annotated
728|3.15|TypedDict with extra entries
729||how python's types get decided
730|3.13|ios
731||who looks after python's c interface
732||who decides about python's docs
734|3.14|several interpreters in one process, concurrent.interpreters
735||[dependency-groups] in pyproject.toml
736|rejected|f(x=) for f(x=x)
737|3.13|the full name of a type, for error messages in c
738|3.13|android
739||build-details.json, a file about how python was built
740||signed proofs on pypi of where a package comes from
741|3.14|settings of python from c, by name
742|3.13|typing.TypeIs
743|rejected|a switch to hide old parts of the c interface
744|not accepted yet|a jit compiler for python
745||when the versions of python 3.14 came out
746|not accepted yet|type checkers look at what's inside of Annotated
747|3.15|TypeForm, a type for types
749|3.14|more rules for annotations that get worked out later
750|3.14|t-strings, t"hello {name}"
751||pylock.toml, a lock file for packages
752||names that only one project may use on pypi
753||names for links like homepage and changelog
756|withdrawn|strings between python and c libraries
757|3.14|numbers between python and c libraries
758|3.14|except A, B: without brackets
759|withdrawn|packages from other places on pypi
760|withdrawn|no more except: without a name
761||python drops pgp signatures for sigstore
762|3.13|the shell of python 3.13 with colors
763|withdrawn|what may be deleted from pypi
765|3.14|no return inside of finally
766|not accepted yet|packages from several indexes, in a set order
767|not accepted yet|class attributes that can't be changed
768|3.14|a debugger can attach to a running python
770||a list of parts (sbom) inside of packages
771|not accepted yet|extras that are on by default
772||the council that decides about packages
773||a new installer for python on windows
774|withdrawn|no more llvm needed for the jit
776||emscripten, python in the browser
779|3.14|when python without the gil counts as supported
780|not accepted yet|names for abis in what a package needs
781|not accepted yet|a constant that says whether a type checker runs
782|3.15|a faster way to make bytes in c
783||wheels for the browser (pyodide)
784|3.14|zstandard, compression.zstd
785|not accepted yet|easier handling of exception groups
788|3.15|threads in c and the end of python
789|not accepted yet|no yield inside of some with blocks
790||when the versions of python 3.15 came out
791|3.15|functions for whole numbers, math.integer
792||whether a project on pypi is still looked after
793|3.15|modules in c without a big table
794||which names a package lets you import
798|3.15|* and ** in comprehensions
799|3.15|a new profiler for python
800|3.15|classes that can't be a parent together
802|not accepted yet|{/} as the empty set
803|3.15|the stable abi for python without the gil (abi3t)
804|put off|names for libraries outside of pypi
806|rejected|async and normal things in one with
810|3.15|lazy import x
814|3.15|frozendict
3000||how python 3 got made
3099||what python 3 will not change
3101|3.0|str.format
3102|3.0|arguments that need a name, def f(*, a)
3103|rejected|switch
3104|3.0|nonlocal
3105|3.0|print is a function
3106|3.0|dict.keys() and others give views
3107|3.0|annotations, def f(a: int) -> str
3108|3.0|which modules python 3 dropped
3109|3.0|raise X(...) instead of raise X, ...
3110|3.0|except X as e
3111|3.0|input() instead of raw_input()
3112|3.0|b'...'
3113|3.0|no more tuples as arguments, def f((a, b))
3114|3.0|__next__ and next()
3115|3.0|class A(metaclass=B)
3116|3.0|the io module
3118|3.0|the buffer protocol, memory without copies
3119|3.0|abstract classes, abc.ABC
3120|3.0|python files are utf-8 by default
3121|3.0|modules in c with their own state
3122|rejected|python doesn't look at the main module by its name
3123|3.0|python's own c code follows the rules of c
3124|put off|functions that pick their code by the types of all arguments
3127|3.0|0o755 instead of 0755, and 0b101
3129|3.0|decorators for classes
3131|3.0|names with letters like é
3132|3.0|a, *b = x
3133|rejected|roles
3134|3.0|raise ... from, and exceptions that remember where they come from
3135|3.0|super() without arguments
3137|3.0|bytes and bytearray
3138|3.0|str can hold any unicode text and repr shows it
3140|rejected|str of a list shows its parts with str
3141|3.0|the kinds of numbers, the numbers module
3143|put off|a library for daemons
3144|3.3|the ipaddress module
3145|withdrawn|reading from other programs without waiting, in subprocess
3146|withdrawn|unladen swallow, a jit for python
3147|3.2|the __pycache__ folder
3148|3.2|the concurrent.futures module
3149|3.2|.so files with the version of python in their names
3150|put off|statements with a given: block after them
3151|3.3|errors like FileNotFoundError and TimeoutError
3152|rejected|cofunctions, another way to write asynchronous code
3153|>3156|the ideas behind asyncio
3154|3.4|pickle protocol 4
3155|3.3|__qualname__
3156|3.3|the asyncio module
3333||wsgi for python 3, how web servers call python programs
]]

-- security holes with a name, or that everybody heard of
M.cve = [[
1999-0517|snmp with a password that everybody knows, like public
2002-0649|slammer, a worm that went through microsoft sql server in minutes
2003-0352|blaster, a worm that went through windows rpc
2008-0166|debian's openssl only made 32,767 different keys
2008-1447|kaminsky's trick, fake answers in dns
2008-4250|conficker's way into windows (ms08-067)
2009-3555|connections with tls could get text put in front while they renegotiate
2010-2568|stuxnet's way in, windows ran code from the icon of a shortcut
2011-3389|beast, reads cookies from tls 1.0
2012-4929|crime, reads cookies because tls packs them
2013-0156|ruby on rails ran code from yaml in a request
2013-0169|lucky thirteen, reads tls by timing
2013-3587|breach, reads secrets out of packed https pages
2014-0160|heartbleed, openssl gave away parts of its memory
2014-1266|goto fail, a doubled line made apple's tls skip the check
2014-3153|towelroot, a futex in linux gave root
2014-3566|poodle, reads cookies from ssl 3.0
2014-3704|drupalgeddon, sql injection without logging in
2014-6271|shellshock, bash ran code out of environment variables
2015-0204|freak, makes tls use weak old rsa keys
2015-0235|ghost, gethostbyname in glibc wrote too far
2015-1538|stagefright, a video message took over android
2015-3456|venom, out of a virtual machine through its floppy drive
2015-4000|logjam, makes tls use weak diffie-hellman
2015-7547|getaddrinfo in glibc wrote too far for long dns answers
2016-0728|linux gave root through its keyrings
2016-0800|drown, reads tls with the help of ssl 2.0
2016-2107|openssl's aes in cbc mode told whether the padding fits
2016-2183|sweet32, reads cookies from long connections with 3des
2016-3714|imagetragick, imagemagick ran commands out of pictures
2016-5195|dirty cow, linux let everybody write to read-only files
2016-5385|httpoxy for php, a Proxy header sends requests elsewhere
2016-10033|phpmailer ran commands out of a sender's address
2017-0144|eternalblue, the way into windows for wannacry
2017-1000253|linux gave root through how it loads programs (pie)
2017-1000364|stack clash, the stack runs into other memory
2017-13077|krack, wifi with wpa2 uses a key again
2017-15361|roca, rsa keys from infineon chips can be worked out
2017-5638|struts ran code from a header. that's how equifax lost its data
2017-5715|spectre, a program reads the memory of others (branch targets)
2017-5753|spectre, a program reads the memory of others (bounds checks)
2017-5754|meltdown, a program reads the memory of the system
2017-7494|sambacry, samba ran a library that anybody uploaded
2017-9805|struts ran code from xml
2018-1002105|kubernetes let anybody through to its nodes
2018-10933|libssh let you in when you said that you are in
2018-12130|zombieload, reads what the processor works on
2018-3615|foreshadow, reads secrets out of intel's sgx
2018-3639|spectre variant 4, reads old values from memory
2018-7600|drupalgeddon 2, drupal ran code from a form
2019-0708|bluekeep, windows ran code over remote desktop without a login
2019-11043|php-fpm behind nginx ran code from a url
2019-14287|sudo -u#-1 gave root
2019-19781|citrix ran code from a url
2019-5736|runc, a container could take over the machine
2020-0601|curveball, windows trusted fake certificates
2020-0796|smbghost, windows ran code from packed smb messages
2020-11651|salt let anybody be its master
2020-1350|sigred, the dns server of windows ran code
2020-1472|zerologon, zeros as a password for windows domains
2020-1938|ghostcat, tomcat showed its files
2020-5902|f5's big-ip ran code from a url
2020-8597|pppd wrote too far for long names
2020-10713|boothole, grub ran code from its settings
2021-21972|vmware vcenter ran code from an upload
2021-26084|confluence ran code from a url
2021-26855|proxylogon, into exchange without a password
2021-3156|baron samedit, sudo gave root to everybody
2021-34473|proxyshell, exchange ran code without a password
2021-34527|printnightmare, the print service of windows ran code
2021-36934|hivenightmare, windows let everybody read its passwords
2021-4034|pwnkit, pkexec gave root to everybody
2021-40438|apache's proxy sent requests elsewhere
2021-41773|apache 2.4.49 showed files outside of its folder
2021-42574|trojan source, unicode that shows code in another order
2021-44228|log4shell, log4j ran code out of what it logged
2021-45046|the fix for log4shell wasn't enough
2022-0185|linux wrote too far in fsconfig, out of a container
2022-0847|dirty pipe, linux let everybody write to read-only files
2022-1292|openssl's c_rehash ran commands out of file names
2022-22965|spring4shell, spring ran code from a form
2022-26134|confluence ran code from a url
2022-30190|follina, word ran code through windows' help
2022-3602|openssl 3 wrote too far for names in certificates
2022-40684|fortinet's login let anybody in
2022-40982|downfall, reads other programs on intel's processors
2022-41040|proxynotshell, exchange sent requests elsewhere
2022-42889|text4shell, commons text ran code out of a text
2023-0386|linux gave root through overlayfs
2023-20198|cisco let anybody make an account with all rights
2023-20593|zenbleed, reads other programs on amd's zen 2
2023-20569|inception, reads other programs on amd's processors
2023-22515|confluence let anybody make an admin account
2023-23397|outlook gave away the login for a mail that nobody opened
2023-2640|gameoverlay, ubuntu gave root through overlayfs
2023-34362|moveit, sql injection that leaked the files of thousands of companies
2023-38545|curl wrote too far for long names behind a socks5 proxy
2023-44487|rapid reset, http/2 requests that get canceled right away bring servers down
2023-46604|activemq ran code from its messages
2023-48795|terrapin, removes the first messages of an ssh connection
2023-4863|a webp picture wrote too far in libwebp. every browser had it
2023-4911|looney tunables, glibc gave root through GLIBC_TUNABLES
2023-4966|citrix bleed, gave away sessions from memory
2024-1086|linux gave root through nf_tables
2024-1709|screenconnect let anybody make an admin account
2024-21626|leaky vessels, runc let containers out
2024-21762|fortinet's vpn wrote too far and ran code
2024-23897|jenkins showed its files through its command line
2024-24576|rust didn't escape arguments for .bat files right
2024-27198|teamcity let anybody be an admin
2024-3094|the backdoor in xz, for getting in over ssh
2024-3400|palo alto's vpn ran commands without a login
2024-38063|windows ran code from ipv6 packets
2024-3596|blastradius, fakes a yes from a radius server
2024-4577|php on windows took a url for its options
2024-47176|cups, printers that anybody could add from outside
2024-6387|regresshion, openssh could give root without a login
2025-29927|next.js skipped its middleware for one header
2025-30066|tj-actions/changed-files, a github action that printed secrets
2025-31324|sap netweaver let anybody upload programs
2025-32433|erlang's ssh server ran commands before the login
2025-3248|langflow ran code without a login
2025-49113|roundcube ran code from a logged in user
2025-53770|toolshell, sharepoint ran code without a login
2025-55182|react2shell, react's server components ran code from a request
2025-32463|sudo -R gave root to everybody
2025-5777|citrix bleed 2, gave away memory again
]]

-- kinds of mistakes that lead to security holes
M.cwe = [[
20|input doesn't get checked
22|path traversal, ../ gets out of a folder
23|path traversal, ../ gets out of a folder
59|follows a link to another file
73|the user picks the name or path of a file
74|injection, input ends up as code for something else
77|command injection
78|command injection, input ends up in a shell command
79|cross-site scripting (xss), input ends up as code in a web page
80|cross-site scripting (xss), html tags in input
88|input ends up as an option of a command
89|sql injection
90|ldap injection
91|xml injection
93|line breaks in input add headers or lines
94|code injection, input gets run as code
95|eval runs input
98|php includes a file that the user picks
113|line breaks in input add http headers
116|output isn't escaped right
117|input fakes lines in a log
119|reads or writes outside of a buffer
120|copies into a buffer without checking the size
121|writes past the end of a buffer on the stack
122|writes past the end of a buffer on the heap
125|reads past the end or before the start of a buffer
129|an index doesn't get checked
131|a buffer's size is worked out wrong
134|input ends up as a printf format
170|the zero byte at the end of a text is missing
183|a list of allowed things allows too much
184|a list of forbidden things forgets some
185|a wrong regular expression
190|a number gets too large and wraps around
191|a number gets too small and wraps around
193|off by one
195|a signed number turns into an unsigned one
197|a number loses digits in a smaller type
200|shows something to people who shouldn't see it
201|sends something that should stay secret
203|answers that differ give something away
208|how long it takes gives something away
209|error messages tell too much
212|secrets don't get removed before something is shared
215|debug code gives something away
242|calls a function that can't be used safely, like gets
243|chroot without chdir
248|an error that nobody catches
250|runs with more rights than it needs
252|a return value doesn't get checked
256|passwords are stored as plain text
257|passwords are stored so that they can be read again
259|a password in the code
260|a password in a settings file
261|a password is only encoded, like with base64
269|rights are handled wrong
276|wrong default rights for files
280|handles missing rights wrong
284|access isn't limited right
285|doesn't check right whether someone is allowed to
287|doesn't check right who someone is
290|pretends to be someone else to get in
294|a recorded message gets sent again
295|a certificate doesn't get checked right
297|a certificate for another host gets accepted
306|no login for something important
307|passwords can be tried without a limit
311|secrets aren't encrypted
312|secrets are stored as plain text
319|secrets get sent without encryption
321|a key in the code
325|a step of the encryption is missing
326|encryption that is too weak
327|broken or old encryption, like des or md5
328|a weak hash
329|an iv that can be guessed
330|random numbers that aren't random enough
331|too little randomness
335|a random generator with a bad seed
338|a random generator that isn't made for security
345|doesn't check where data comes from
346|doesn't check where a request comes from
347|a signature doesn't get checked right
352|cross-site request forgery (csrf), another site sends requests for the user
353|no check whether data was changed
359|shows private data of people
362|a race, two things happen at once
367|a race between checking and using something
369|divides by zero
377|a temporary file that others can guess (not used anymore)
378|a temporary file that others can read or write
379|a temporary file in a folder where others can write
384|a session from before the login stays valid
390|an error is seen but nothing happens
392|an error doesn't get reported
396|catches every kind of error
400|uses up memory, cpu time or disk space
401|memory never gets freed
404|something doesn't get closed or freed
407|a slow algorithm that input can make even slower
409|a small file that unpacks into a huge one, a zip bomb
415|memory gets freed twice
416|use after free, memory gets used after it was freed
419|the way in for admins isn't protected
425|pages that can be opened when you know their address
426|loads programs from folders others can write to
427|looks for programs in folders others can write to
434|files of any type can be uploaded
441|sends requests for others without saying so
451|what the user sees isn't what happens
457|a variable is used before it has a value
459|doesn't clean up
470|input picks which class or code runs
471|changes something that shouldn't change
476|a null pointer
477|calls an old function
489|debug code is still in there
494|downloads code without checking it
501|trusted and untrusted data get mixed
502|unpacks objects from input, like with pickle
521|weak passwords are allowed
522|passwords aren't protected enough
532|secrets in a log
538|secrets in files that others can read
539|cookies with secrets that stay on the disk
548|shows the list of files in a folder
552|files that others can reach
561|code that never runs
562|returns the address of a local variable
563|a value is assigned but never used
564|sql injection in hibernate
565|trusts cookies without checking them
570|a condition that's always false
571|a condition that's always true
598|secrets in the url of a get request
601|open redirect, a link to the site leads anywhere
605|several programs on the same port
606|input decides how often a loop runs
611|xxe, xml loads other files
613|sessions stay valid for too long (not used anymore)
614|a cookie for https without the secure flag
617|an assert that input can trigger
639|other people's data by changing an id in the request
640|a weak way to get a forgotten password back
641|names of files aren't checked
643|xpath injection
644|http headers with script in them
665|something starts with the wrong values
667|locks are used wrong
668|others can reach something they shouldn't
670|code takes a way that's always wrong
672|uses something after it was closed or freed
674|recursion without a limit
676|calls a dangerous function, like strcpy
680|a number wraps around, and then a buffer is too small
681|converts between numbers wrong
682|calculates wrong
684|does something else than it says
690|a null comes back and nobody checks it
693|a protection is missing or doesn't work
697|compares wrong
703|doesn't handle unusual situations
704|a wrong conversion between types
732|wrong rights for something important
749|a dangerous function that others can call
754|doesn't check for unusual situations
755|handles errors wrong
757|can be talked into weaker encryption
759|a password hash without salt
760|a password hash with a salt that can be guessed
770|no limit for how much gets used
772|something never gets closed or freed
775|files never get closed
776|a billion laughs, xml that grows when it's read
780|rsa without oaep
787|writes past the end or before the start of a buffer
789|allocates as much memory as the input says
798|passwords or keys in the code
805|a buffer is used with the wrong length
807|trusts input for a decision about security
822|uses an address that came from outside
823|adds something to a pointer that leads out of range
824|a pointer that was never set
825|a pointer to something that's gone
829|loads code from places that aren't trusted
833|a deadlock, two things wait for each other forever
834|a loop runs far too often
835|a loop that never ends
843|type confusion, something is used as another type
862|nobody checks whether someone is allowed to
863|checks wrong whether someone is allowed to
908|uses something that was never set
915|input sets fields it shouldn't (mass assignment)
916|a password hash that's too fast
917|input ends up in a template or expression
918|ssrf, the server sends requests to where the user wants
922|secrets are stored where others can get them
924|doesn't notice when a message was changed on the way
942|cors lets too many sites in
943|injection into a database query, like nosql
1004|a cookie without the httponly flag
1021|clickjacking, the site can be shown inside of another one
1104|uses parts that nobody looks after anymore
1188|starts with unsafe settings
1236|a cell in a csv that excel runs as a formula
1275|a cookie without samesite
1321|prototype pollution, input changes javascript's Object.prototype
1333|redos, a regular expression that takes forever
1336|template injection
1391|weak passwords or keys
1395|depends on a library with a hole
1427|prompt injection
]]

M.iso = [[
216|paper sizes like a4
639|codes for languages
639-1|codes for languages with 2 letters, like en
639-2|codes for languages with 3 letters, like eng
639-3|codes for all languages with 3 letters, like eng
646|ascii, with other letters for some countries
690|how to name sources
2022|switches between character sets with escape codes, like iso-2022-jp
2108|isbn, the numbers of books
3166|codes for countries
3166-1|codes for countries, like US, USA and 840
3166-2|codes for states and regions, like US-CA
3297|issn, the numbers of magazines
3309|how data gets sent in frames, with the crc-32 that zip and png use
4217|codes for money, like USD
6166|isin, the numbers of stocks
6346|the numbers on shipping containers
6429|the escape codes of terminals, like ESC[31m
6709|places as latitude and longitude, like +40.75-074.00/
7064|check digits
7498|the seven layers of networks (osi)
7810|the size of bank cards
7811|the magnetic stripe on cards
7812|the numbers on bank cards
7813|bank cards
7816|cards with a chip
8583|messages for paying with a card
8601|dates like 2026-12-23T12:00:00Z and durations like P1DT2H
8601-1|dates like 2026-12-23T12:00:00Z and durations like P1DT2H
8601-2|more ways to write dates, like 2026-12~ for around then
8859|character sets with 256 letters
8859-1|latin 1, letters for western europe
8859-2|letters for central and eastern europe, like polish and czech
8859-3|letters for maltese and esperanto
8859-4|letters for the baltic countries, an older set
8859-5|cyrillic letters
8859-6|arabic letters
8859-7|greek letters
8859-8|hebrew letters
8859-9|latin 5, letters for turkish
8859-10|letters for the nordic countries
8859-11|thai letters
8859-13|letters for the baltic countries
8859-14|letters for celtic languages
8859-15|latin 9, latin 1 with the euro sign
8859-16|letters for romanian and others
8879|sgml, where html and xml come from
9000|how companies keep up quality, the words
9001|how companies keep up quality
9075|sql
9126|what makes a program good, replaced by 25010
9241|how screens and programs should be to use
9362|bic, the codes of banks
9594|directories like ldap (x.500)
9660|the file system of cds
9797|checksums with a key (macs)
9899|c
9945|posix
9995|keyboards
10303|step, 3d models for engineers
10383|mic, codes for stock exchanges
10589|is-is, routing inside of a network
10646|unicode
10918|jpeg
10918-1|jpeg
11172|mpeg-1. mp3 is a part of it
11179|how to describe data
11404|types that every language has
11578|calls to other computers, with uuids
11801|cables for networks
11898|can bus, the network inside of cars
12207|the steps of making software
13250|topic maps
13346|udf, the file system of dvds
13400|talking to a car over ethernet (doip)
13616|iban, the numbers of bank accounts
13818|mpeg-2, for dvds and tv
14001|how companies treat the environment
14229|talking to the computers in a car (uds)
14443|cards that work without touching, like nfc
14496|mpeg-4
14496-2|mpeg-4 video, like divx and xvid
14496-3|aac, sound
14496-10|h.264, video
14496-12|the boxes inside of .mp4 files
14496-14|.mp4 files
14496-15|how h.264 and h.265 go into .mp4 files
14496-22|opentype, fonts
14882|c++
14977|ebnf, a way to write grammars
15408|common criteria, how safe a product is
15444|jpeg 2000
15445|html 4.01
15489|how to keep records
15504|how well software gets made (spice)
15693|cards that work from a meter away
15765|long messages on a can bus
15924|codes for scripts, like Latn
15948|png
16022|data matrix, a 2d barcode
16262|javascript (ecmascript)
17442|lei, the numbers of companies
18004|qr codes
19005|pdf/a, pdfs that last
19115|how to describe maps
19510|bpmn, drawings of how work gets done
19757|schemas for xml (relax ng, schematron)
19794|fingerprints and faces as data
20000|how it services should be run
20022|messages between banks
21320|zip files inside of documents
21481|nfc
21778|json
22301|what a company does when something goes wrong
23008|heif and h.265
23008-2|h.265, video
23008-12|heif, the pictures of iphones (.heic)
23009|dash, video in small pieces over http
23009-1|dash, video in small pieces over http
23270|c#
23271|cli, what .net runs on
23360|how linux systems should look (lsb)
24731|strcpy_s and other checked functions for c
24747|more math functions for c
25010|what makes a program good
26262|safety of electronics in cars
26300|odf, the files of libreoffice
26324|doi, the numbers of papers
27001|how companies keep data safe
27002|what companies can do to keep data safe
27005|how to handle risks with data
27017|how clouds keep data safe
27018|how clouds keep personal data safe
27037|how to collect evidence from computers
27701|how companies treat personal data
29100|words about personal data
29119|how to test software
29147|how to tell about a security hole
29500|the files of word and excel (.docx, .xlsx)
30111|what to do when someone tells about a security hole
32000|pdf
32000-1|pdf 1.7
32000-2|pdf 2.0
42001|how companies use ai
60559|floats, the same as ieee 754
80000|units like meters and kibibytes
]]

M.ieee = [[
488|gpib, a bus for lab equipment
695|a file for compiled programs
730|plans for good software
754|floats, how computers store numbers like 0.1
802|local networks
802.1Q|vlans
802.1X|logins for wifi and networks
802.1AB|lldp, network devices tell their neighbors who they are
802.1AX|several cables as one (lacp)
802.1D|spanning tree, no loops in a network
802.1p|which packets go first
802.2|the part of a frame that says which protocol is inside
802.3|ethernet
802.3ad|several cables as one (lacp)
802.3af|power over ethernet, up to 15.4 watts
802.3at|power over ethernet, up to 30 watts
802.3bt|power over ethernet, up to 90 watts
802.11|wifi
802.11a|wifi with 5 ghz and up to 54 mbit/s
802.11b|wifi with 2.4 ghz and up to 11 mbit/s
802.11g|wifi with 2.4 ghz and up to 54 mbit/s
802.11i|wpa2
802.11n|wifi 4
802.11r|changing to another access point without a break
802.11ac|wifi 5
802.11ax|wifi 6
802.11be|wifi 7
802.15.1|bluetooth, its first versions
802.15.4|small radios, what zigbee and thread run on
829|test plans
830|how to write down what a program should do
1003.1|posix
1003.2|posix, the shell and its tools
1076|vhdl
1149.1|jtag
1275|open firmware
1284|the printer port
1364|verilog
1394|firewire
1541|kib, mib and gib
1588|ptp, clocks that agree to less than a microsecond
1619|xts, encryption for disks
1666|systemc
1800|systemverilog
1801|upf, how a chip saves power
]]

M.ecma = [[
35|switches between character sets with escape codes
48|the escape codes of terminals, like ESC[31m
119|the file system of cds
182|tapes. a crc-64 comes from here
262|javascript
334|c#
335|cli, what .net runs on
340|nfc
367|eiffel
372|c++/cli
376|the files of word and excel (.docx, .xlsx)
388|xps, microsoft's answer to pdf
402|Intl, javascript for other languages and countries
404|json
408|dart
424|cyclonedx, a list of what a program is made of
426|source maps
]]

-- from the us government
M.fips = [[
46|des
46-3|des and triple des
140|when encryption is good enough for the us government
140-1|when encryption is good enough for the us government, first version
140-2|when encryption is good enough for the us government, replaced by 140-3
140-3|when encryption is good enough for the us government
180|the first sha, not safe
180-1|sha-1
180-2|sha-1 and sha-2
180-3|sha-1 and sha-2
180-4|sha-1 and sha-2
186|dsa
186-2|dsa, rsa and ecdsa signatures
186-3|dsa, rsa and ecdsa signatures
186-4|dsa, rsa and ecdsa signatures, and the curves p-256 and others
186-5|rsa, ecdsa and eddsa signatures
197|aes
198|hmac
198-1|hmac
199|how bad it would be if something leaks: low, moderate or high
200|the least that us agencies have to do for security
201|id cards of the us government (piv)
201-3|id cards of the us government (piv)
202|sha-3
203|ml-kem, keys that quantum computers can't break
204|ml-dsa, signatures that quantum computers can't break
205|slh-dsa, signatures that quantum computers can't break, out of hashes
]]

M.sp = [[
800-22|tests for random numbers
800-30|how to look for risks
800-34|plans for when it breaks down
800-37|how us agencies handle risks
800-38A|the modes of aes: ecb, cbc, cfb, ofb and ctr
800-38B|cmac
800-38C|ccm
800-38D|gcm
800-38E|xts, for disks
800-38F|aes key wrap
800-38G|ff1 and ff3, encrypts a number into a number of the same length
800-39|how to handle risks
800-52|which settings for tls
800-53|the list of security controls, like AC-2
800-56A|agreeing on keys with diffie-hellman
800-56B|agreeing on keys with rsa
800-56C|making keys out of an agreed secret
800-57|how long keys are safe
800-61|what to do after a break-in
800-63|logins and proof of who someone is
800-63A|proof of who someone is
800-63B|passwords and other ways to log in
800-63C|logins through another site
800-66|how to follow hipaa
800-67|triple des
800-82|security for factories and power plants
800-88|how to delete data for good
800-90|random numbers
800-90A|random generators: hash, hmac and ctr drbg
800-90B|how random a source is
800-90C|random generators put together from both
800-92|logs
800-107|how to use hashes
800-108|making keys out of a key
800-115|how to test security
800-122|personal data
800-128|changes to settings
800-131A|which encryption is still allowed
800-132|making keys out of passwords (pbkdf2)
800-133|how to make keys
800-135|the ways tls, ssh and others make keys
800-137|watching all the time
800-145|what cloud computing is
800-146|cloud computing, explained
800-160|building safe systems
800-161|risks from suppliers
800-162|rights by attributes (abac)
800-171|what companies that work for the us government have to do
800-172|more of it, against stronger attackers
800-181|the kinds of jobs in security
800-185|cshake, kmac and others out of sha-3
800-186|the elliptic curves, like p-256 and curve25519
800-190|security for containers
800-193|firmware that repairs itself
800-204|security for microservices
800-207|zero trust
800-208|signatures out of hashes (lms and xmss)
800-218|how to write safe programs
]]

M.bcp = [[
14|what MUST, SHOULD and MAY mean in these documents
38|networks drop packets with a fake sender
47|language tags like en-US
78|who owns the texts of the ietf
79|patents and the ietf
195|which settings for tls
]]

-- changes to java
M.jep = [[
11|modules that are still being tried out
12|features that are still being tried out (--enable-preview)
181|classes that are inside of each other can use private parts
193|VarHandle
200|the modules of the jdk
222|jshell
223|version numbers like 9.0.1
248|g1 is the default garbage collector
254|strings take one byte per letter where they can
261|modules, module-info.java
269|List.of, Set.of and Map.of
280|joining strings with invokedynamic
282|jlink
286|var
287|sha-3
318|epsilon, a garbage collector that doesn't collect
320|java ee and corba are gone from java
321|the http client
323|var for the arguments of lambdas
325|switch as an expression, first preview
328|flight recorder
330|java Main.java without compiling first
333|zgc, a garbage collector with short pauses
338|vectors, still being tried out
354|switch as an expression, second preview
358|null pointer errors that say what was null
359|records, first preview
360|sealed classes, first preview
361|switch as an expression
377|zgc, a garbage collector with short pauses
378|""" text blocks """
379|shenandoah, a garbage collector with short pauses
384|records, second preview
392|jpackage, installers for java programs
394|if (x instanceof String s)
395|records
396|the inside of the jdk is hidden, but can still be opened
400|utf-8 is the default
401|value classes
403|the inside of the jdk is hidden
408|a small web server
409|sealed classes
411|the security manager goes away
421|finalize goes away
430|string templates, taken back
431|collections with a first and a last
439|zgc with generations
440|records in patterns
441|patterns in switch
444|virtual threads
445|void main() without a class, first preview
447|code before super(), first preview
451|a warning when tools change a running program
453|structured concurrency, a preview
454|functions and memory outside of java
456|_ for things without a name
458|java Main.java with several files
461|stream gatherers, first preview
463|void main() without a class, second preview
467|comments in markdown
471|parts of sun.misc.Unsafe go away
472|a warning before java calls code outside of java
474|zgc always with generations
476|import module
477|void main() without a class, third preview
480|structured concurrency, third preview
481|scoped values, third preview
483|programs start faster because classes are loaded before
484|class files, reading and writing them
485|stream gatherers
486|the security manager is off for good
490|zgc without the old mode
491|virtual threads and synchronized get along
495|void main() without a class, fourth preview
496|ml-kem, keys that quantum computers can't break
497|ml-dsa, signatures that quantum computers can't break
498|a warning for the memory parts of sun.misc.Unsafe
500|final means final
502|stable values, set once
506|scoped values
511|import module
512|void main() without a class
513|code before super()
519|objects with smaller headers
521|shenandoah with generations
]]

M.jsr = [[
107|caching (javax.cache)
133|the rules for memory and threads
166|java.util.concurrent
168|portlets
175|annotations
181|web services with annotations
199|the compiler as a library (javax.tools)
220|ejb 3 and jpa
223|other languages in java (javax.script)
224|web services (jax-ws)
241|groovy
250|@PostConstruct, @Resource and others
269|annotation processors
292|invokedynamic
299|cdi, beans that get put together
303|@NotNull, @Size and others
305|@Nullable, @Nonnull and others. it was never finished
310|java.time
311|rest with annotations (jax-rs)
317|jpa 2
330|@Inject
335|lambdas
338|jpa 2.1
339|rest with annotations (jax-rs 2)
349|@NotNull, @Size and others, version 1.1
352|batch jobs
353|json
354|money (javax.money)
356|websockets
365|cdi 2
367|json from and to objects
376|modules
380|@NotNull, @Email and others, version 2.0
]]

-- ethereum and bitcoin
M.eip = [[
20|tokens
55|upper and lower case in an address as a checksum
137|ens, names like vitalik.eth
140|revert
150|calls keep 1/64 of the gas for the caller
155|the chain id is part of the signature
165|a contract says which interfaces it has
170|contracts can have up to 24,576 bytes
173|owner and transferOwnership
191|signed messages start with 0x19
197|a check for pairings on alt_bn128
198|powers of large numbers with a modulus
211|returndatasize and returndatacopy
214|staticcall
681|links that ask for a payment, ethereum:
712|signing structured data instead of plain bytes
721|nfts
777|tokens with hooks
1014|create2, contracts get an address that's known before
1052|extcodehash
1153|storage for one transaction, tload and tstore
1155|many kinds of tokens in one contract
1167|minimal proxies, small copies that use the code of another contract
1193|window.ethereum, how a page talks to a wallet
1271|signatures by contracts
1283|cheaper sstore
1344|chainid
1363|tokens that call the receiver
1559|a base fee that gets burned
1820|a place where contracts say which interfaces they have
1822|upgradeable proxies (uups)
1884|more gas for sload
1967|where proxies store the address of their code
2098|signatures in 64 bytes
2200|the price of sstore
2309|one event for many new nfts
2333|bls keys out of one seed
2334|paths for bls keys, m/12381/3600/0/0/0
2335|files for bls keys
2535|diamonds, one contract with the code of many
2537|calculations on the curve bls12-381
2612|permit, approves tokens with a signature
2718|transactions with a type in front
2771|someone else pays the gas (trusted forwarder)
2929|more gas for reading storage the first time
2930|transactions with a list of what they access
2981|royalties for nfts
3009|token transfers with a signature
3074|auth and authcall, replaced by 7702
3085|wallet_addEthereumChain
3156|flash loans
3198|basefee
3326|wallet_switchEthereumChain
3525|tokens with an id and a value
3529|smaller refunds of gas
3541|no new contracts that start with 0xef
3607|no transactions from addresses with code
3651|the coinbase address is cheap to read
3668|answers from outside of the chain (ccip read)
3675|the merge, proof of stake
3855|push0
3860|code that creates contracts can have up to 49,152 bytes
4337|wallets that are contracts, account abstraction
4361|sign-in with ethereum
4399|prevrandao
4626|vaults for tokens
4788|the beacon chain's roots for contracts
4844|blobs, cheap data for rollups
4895|withdrawals from staking
4906|an event for nfts whose data changed
4907|nfts that can be rented
5192|nfts that can't be moved
5267|a contract says how to sign for it (eip-712)
5528|tokens that can be paid back
5656|mcopy
5792|several calls at once from a wallet
6110|deposits come from the chain itself
6492|signatures by contracts that don't exist yet
6551|nfts that own things
6780|selfdestruct only works in the same transaction
6900|wallets out of modules
6909|many kinds of tokens in one contract, a smaller version
6963|a page finds every wallet in the browser
7002|withdrawals that a contract starts
7201|names for where contracts store things
7251|validators with up to 2048 eth
7514|fewer new validators for each epoch
7516|blobbasefee
7540|vaults that take their time
7549|a smaller attestation
7579|wallets out of modules, a smaller version
7594|peerdas, nodes only keep a part of the blobs
7623|more gas for data in transactions
7685|requests from the chain to the beacon chain
7691|more blobs in each block
7702|normal accounts can use the code of a contract
7825|a transaction can use up to 16,777,216 gas
7951|a check for signatures with p-256
8004|ai agents that find and rate each other
]]

M.bip = [[
11|addresses that need several signatures
13|addresses for scripts that start with 3
16|pay to script hash
21|links that ask for a payment, bitcoin:
32|many keys out of one seed
34|the height of a block has to be in it
37|filters for small wallets
38|private keys with a password
39|12 or 24 words as a backup
43|what the first number of a path means
44|paths like m/44'/0'/0'/0/0
49|paths for segwit addresses that start with 3
61|reject messages
65|coins that are locked until some time
66|strict rules for signatures
68|waiting times for coins, by their age
84|paths for addresses that start with bc1q
85|more seeds out of one seed
86|paths for addresses that start with bc1p
94|testnet 4
112|checksequenceverify
125|replace by fee
141|segwit
143|what gets signed with segwit
144|how nodes send segwit blocks
152|compact blocks
157|filters that a wallet checks itself
158|what the filters for small wallets look like
173|bech32, addresses that start with bc1q
174|psbt, transactions that several people sign
300|sidechains
324|encrypted connections between nodes
325|signet
327|musig2, one signature by several people
340|schnorr signatures
341|taproot
342|the scripts of taproot
350|bech32m, addresses that start with bc1p
352|silent payments
370|psbt version 2
380|descriptors, a way to write down a wallet
]]

return M
