-- which clock each place has, from tzdata 2026f: the rule the way posix writes it, then the places. old names have the new one behind =, or behind ! if debian and ubuntu only have the old one in the package tzdata-legacy
return [=[
<-03>3 America/Araguaina America/Argentina/Buenos_Aires America/Argentina/Catamarca America/Argentina/ComodRivadavia!America/Argentina/Catamarca America/Argentina/Cordoba America/Argentina/Jujuy America/Argentina/La_Rioja America/Argentina/Mendoza America/Argentina/Rio_Gallegos America/Argentina/Salta America/Argentina/San_Juan America/Argentina/San_Luis America/Argentina/Tucuman America/Argentina/Ushuaia America/Asuncion America/Bahia America/Belem America/Buenos_Aires!America/Argentina/Buenos_Aires America/Catamarca!America/Argentina/Catamarca America/Cayenne America/Cordoba!America/Argentina/Cordoba America/Coyhaique America/Fortaleza America/Jujuy!America/Argentina/Jujuy America/Maceio America/Mendoza!America/Argentina/Mendoza America/Montevideo America/Paramaribo America/Punta_Arenas America/Recife America/Rosario!America/Argentina/Cordoba America/Santarem America/Sao_Paulo Antarctica/Palmer Antarctica/Rothera Atlantic/Stanley Brazil/East!America/Sao_Paulo Etc/GMT+3
CET-1CEST,M3.5.0,M10.5.0/3 Africa/Ceuta Arctic/Longyearbyen Atlantic/Jan_Mayen=Europe/Oslo Europe/Amsterdam Europe/Andorra Europe/Belgrade Europe/Berlin Europe/Bratislava Europe/Brussels Europe/Budapest Europe/Busingen Europe/Copenhagen Europe/Gibraltar Europe/Ljubljana Europe/Luxembourg Europe/Madrid Europe/Malta Europe/Monaco Europe/Oslo Europe/Paris Europe/Podgorica Europe/Prague Europe/Rome Europe/San_Marino Europe/Sarajevo Europe/Skopje Europe/Stockholm Europe/Tirane Europe/Vaduz Europe/Vatican Europe/Vienna Europe/Warsaw Europe/Zagreb Europe/Zurich
EST5EDT,M3.2.0,M11.1.0 America/Detroit America/Fort_Wayne!America/Indiana/Indianapolis America/Grand_Turk America/Indiana/Indianapolis America/Indiana/Marengo America/Indiana/Petersburg America/Indiana/Vevay America/Indiana/Vincennes America/Indiana/Winamac America/Indianapolis!America/Indiana/Indianapolis America/Iqaluit America/Kentucky/Louisville America/Kentucky/Monticello America/Louisville!America/Kentucky/Louisville America/Montreal=America/Toronto America/Nassau America/New_York America/Nipigon=America/Toronto America/Pangnirtung=America/Iqaluit America/Port-au-Prince America/Thunder_Bay=America/Toronto America/Toronto Canada/Eastern!America/Toronto US/East-Indiana!America/Indiana/Indianapolis US/Eastern!America/New_York US/Michigan!America/Detroit
AST4 America/Anguilla America/Antigua America/Aruba America/Barbados America/Blanc-Sablon America/Curacao America/Dominica America/Grenada America/Guadeloupe America/Kralendijk America/Lower_Princes America/Marigot America/Martinique America/Montserrat America/Port_of_Spain America/Puerto_Rico America/Santo_Domingo America/St_Barthelemy America/St_Kitts America/St_Lucia America/St_Thomas America/St_Vincent America/Tortola America/Virgin=America/St_Thomas
GMT0 Africa/Abidjan Africa/Accra Africa/Bamako Africa/Banjul Africa/Bissau Africa/Conakry Africa/Dakar Africa/Freetown Africa/Lome Africa/Monrovia Africa/Nouakchott Africa/Ouagadougou Africa/Sao_Tome Africa/Timbuktu=Africa/Bamako America/Danmarkshavn Atlantic/Reykjavik Atlantic/St_Helena Etc/GMT Etc/GMT+0 Etc/GMT-0 Etc/GMT0 Etc/Greenwich
CST6 America/Bahia_Banderas America/Belize America/Chihuahua America/Costa_Rica America/Edmonton America/El_Salvador America/Guatemala America/Inuvik America/Managua America/Merida America/Mexico_City America/Monterrey America/Regina America/Swift_Current America/Tegucigalpa America/Yellowknife=America/Edmonton Canada/Mountain!America/Edmonton Canada/Saskatchewan!America/Regina Mexico/General!America/Mexico_City
<+05>-5 Antarctica/Mawson Antarctica/Vostok Asia/Almaty Asia/Aqtau Asia/Aqtobe Asia/Ashgabat Asia/Ashkhabad!Asia/Ashgabat Asia/Atyrau Asia/Dushanbe Asia/Oral Asia/Qostanay Asia/Qyzylorda Asia/Samarkand Asia/Tashkent Asia/Yekaterinburg Etc/GMT-5 Indian/Kerguelen Indian/Maldives
EET-2EEST,M3.5.0/3,M10.5.0/4 Asia/Famagusta Asia/Nicosia Europe/Athens Europe/Bucharest Europe/Chisinau Europe/Helsinki Europe/Kiev!Europe/Kyiv Europe/Kyiv Europe/Mariehamn Europe/Nicosia=Asia/Nicosia Europe/Riga Europe/Sofia Europe/Tallinn Europe/Tiraspol=Europe/Chisinau Europe/Uzhgorod!Europe/Kyiv Europe/Vilnius Europe/Zaporozhye!Europe/Kyiv
<+07>-7 Antarctica/Davis Asia/Bangkok Asia/Barnaul Asia/Ho_Chi_Minh Asia/Hovd Asia/Krasnoyarsk Asia/Novokuznetsk Asia/Novosibirsk Asia/Phnom_Penh Asia/Saigon!Asia/Ho_Chi_Minh Asia/Tomsk Asia/Vientiane Etc/GMT-7 Indian/Christmas
CST6CDT,M3.2.0,M11.1.0 America/Chicago America/Indiana/Knox America/Indiana/Tell_City America/Knox_IN!America/Indiana/Knox America/Matamoros America/Menominee America/North_Dakota/Beulah America/North_Dakota/Center America/North_Dakota/New_Salem America/Ojinaga America/Rankin_Inlet America/Resolute US/Central!America/Chicago US/Indiana-Starke!America/Indiana/Knox
<+03>-3 Antarctica/Syowa Asia/Aden Asia/Amman Asia/Baghdad Asia/Bahrain Asia/Damascus Asia/Istanbul=Europe/Istanbul Asia/Kuwait Asia/Qatar Asia/Riyadh Etc/GMT-3 Europe/Istanbul Europe/Minsk
<+04>-4 Asia/Baku Asia/Dubai Asia/Muscat Asia/Tbilisi Asia/Yerevan Etc/GMT-4 Europe/Astrakhan Europe/Samara Europe/Saratov Europe/Ulyanovsk Indian/Mahe Indian/Mauritius Indian/Reunion
MST7 America/Creston America/Dawson America/Dawson_Creek America/Fort_Nelson America/Hermosillo America/Mazatlan America/Phoenix America/Vancouver America/Whitehorse Canada/Pacific!America/Vancouver Canada/Yukon!America/Whitehorse Mexico/BajaSur!America/Mazatlan US/Arizona!America/Phoenix
<+11>-11 Asia/Magadan Asia/Sakhalin Asia/Srednekolymsk Etc/GMT-11 Pacific/Bougainville Pacific/Efate Pacific/Guadalcanal Pacific/Kosrae Pacific/Noumea Pacific/Pohnpei Pacific/Ponape!Pacific/Pohnpei
<+12>-12 Asia/Anadyr Asia/Kamchatka Etc/GMT-12 Pacific/Fiji Pacific/Funafuti Pacific/Kwajalein Pacific/Majuro Pacific/Nauru Pacific/Tarawa Pacific/Wake Pacific/Wallis
CAT-2 Africa/Blantyre Africa/Bujumbura Africa/Gaborone Africa/Harare Africa/Juba Africa/Khartoum Africa/Kigali Africa/Lubumbashi Africa/Lusaka Africa/Maputo Africa/Windhoek
EAT-3 Africa/Addis_Ababa Africa/Asmara Africa/Asmera!Africa/Asmara Africa/Dar_es_Salaam Africa/Djibouti Africa/Kampala Africa/Mogadishu Africa/Nairobi Indian/Antananarivo Indian/Comoro Indian/Mayotte
WAT-1 Africa/Bangui Africa/Brazzaville Africa/Douala Africa/Kinshasa Africa/Lagos Africa/Libreville Africa/Luanda Africa/Malabo Africa/Ndjamena Africa/Niamey Africa/Porto-Novo
<+06>-6 Asia/Bishkek Asia/Dacca!Asia/Dhaka Asia/Dhaka Asia/Kashgar=Asia/Urumqi Asia/Omsk Asia/Thimbu!Asia/Thimphu Asia/Thimphu Asia/Urumqi Etc/GMT-6 Indian/Chagos
<+08>-8 Antarctica/Casey Asia/Brunei Asia/Choibalsan!Asia/Ulaanbaatar Asia/Irkutsk Asia/Kuala_Lumpur Asia/Kuching Asia/Singapore Asia/Ulaanbaatar Asia/Ulan_Bator!Asia/Ulaanbaatar Etc/GMT-8
<-04>4 America/Boa_Vista America/Campo_Grande America/Caracas America/Cuiaba America/Guyana America/La_Paz America/Manaus America/Porto_Velho Brazil/West!America/Manaus Etc/GMT+4
AEST-10AEDT,M10.1.0,M4.1.0/3 Antarctica/Macquarie Australia/ACT!Australia/Sydney Australia/Canberra=Australia/Sydney Australia/Currie=Australia/Hobart Australia/Hobart Australia/Melbourne Australia/NSW!Australia/Sydney Australia/Sydney Australia/Tasmania!Australia/Hobart Australia/Victoria!Australia/Melbourne
EST5 America/Atikokan America/Cancun America/Cayman America/Coral_Harbour=America/Panama America/Jamaica America/Panama America/Rainy_River=America/Winnipeg America/Winnipeg Canada/Central!America/Winnipeg
<+10>-10 Antarctica/DumontDUrville Asia/Ust-Nera Asia/Vladivostok Etc/GMT-10 Pacific/Chuuk Pacific/Port_Moresby Pacific/Truk!Pacific/Chuuk Pacific/Yap=Pacific/Chuuk
<-05>5 America/Bogota America/Eirunepe America/Guayaquil America/Lima America/Porto_Acre=America/Rio_Branco America/Rio_Branco Brazil/Acre!America/Rio_Branco Etc/GMT+5
AKST9AKDT,M3.2.0,M11.1.0 America/Anchorage America/Juneau America/Metlakatla America/Nome America/Sitka America/Yakutat US/Alaska!America/Anchorage
AST4ADT,M3.2.0,M11.1.0 America/Glace_Bay America/Goose_Bay America/Halifax America/Moncton America/Thule Atlantic/Bermuda Canada/Atlantic!America/Halifax
CST-8 Asia/Chongqing=Asia/Shanghai Asia/Chungking!Asia/Shanghai Asia/Harbin=Asia/Shanghai Asia/Macao!Asia/Macau Asia/Macau Asia/Shanghai Asia/Taipei
<+09>-9 Asia/Chita Asia/Dili Asia/Khandyga Asia/Yakutsk Etc/GMT-9 Pacific/Palau
<+13>-13 Etc/GMT-13 Pacific/Apia Pacific/Enderbury!Pacific/Kanton Pacific/Fakaofo Pacific/Kanton Pacific/Tongatapu
MST7MDT,M3.2.0,M11.1.0 America/Boise America/Cambridge_Bay America/Ciudad_Juarez America/Denver America/Shiprock=America/Denver US/Mountain!America/Denver
PST8PDT,M3.2.0,M11.1.0 America/Ensenada=America/Tijuana America/Los_Angeles America/Santa_Isabel=America/Tijuana America/Tijuana Mexico/BajaNorte!America/Tijuana US/Pacific!America/Los_Angeles
GMT0BST,M3.5.0/1,M10.5.0 Europe/Belfast=Europe/London Europe/Guernsey Europe/Isle_of_Man Europe/Jersey Europe/London
WET0WEST,M3.5.0/1,M10.5.0 Atlantic/Canary Atlantic/Faeroe!Atlantic/Faroe Atlantic/Faroe Atlantic/Madeira Europe/Lisbon
<-02>2 America/Noronha Atlantic/South_Georgia Brazil/DeNoronha!America/Noronha Etc/GMT+2
ACST-9:30ACDT,M10.1.0,M4.1.0/3 Australia/Adelaide Australia/Broken_Hill Australia/South!Australia/Adelaide Australia/Yancowinna=Australia/Broken_Hill
MSK-3 Europe/Kirov Europe/Moscow Europe/Simferopol Europe/Volgograd
SST11 Pacific/Midway Pacific/Pago_Pago Pacific/Samoa=Pacific/Pago_Pago US/Samoa!Pacific/Pago_Pago
UTC0 Etc/UCT Etc/UTC Etc/Universal Etc/Zulu
<+0630>-6:30 Asia/Rangoon!Asia/Yangon Asia/Yangon Indian/Cocos
<-02>2<-01>,M3.5.0/-1,M10.5.0/0 America/Godthab!America/Nuuk America/Nuuk America/Scoresbysund
<-10>10 Etc/GMT+10 Pacific/Rarotonga Pacific/Tahiti
AEST-10 Australia/Brisbane Australia/Lindeman Australia/Queensland!Australia/Brisbane
HST10 Pacific/Honolulu Pacific/Johnston=Pacific/Honolulu US/Hawaii!Pacific/Honolulu
HST10HDT,M3.2.0,M11.1.0 America/Adak America/Atka=America/Adak US/Aleutian!America/Adak
NZST-12NZDT,M9.5.0,M4.1.0/3 Antarctica/McMurdo Antarctica/South_Pole!Pacific/Auckland Pacific/Auckland
SAST-2 Africa/Johannesburg Africa/Maseru Africa/Mbabane
<+00>0 Africa/Casablanca Africa/El_Aaiun
<+0545>-5:45 Asia/Kathmandu Asia/Katmandu!Asia/Kathmandu
<+1030>-10:30<+11>-11,M10.1.0,M4.1.0 Australia/LHI!Australia/Lord_Howe Australia/Lord_Howe
<+14>-14 Etc/GMT-14 Pacific/Kiritimati
<-01>1 Atlantic/Cape_Verde Etc/GMT+1
<-04>4<-03>,M9.1.6/24,M4.1.6/24 America/Santiago Chile/Continental!America/Santiago
<-06>6 Etc/GMT+6 Pacific/Galapagos
<-06>6<-05>,M9.1.6/22,M4.1.6/22 Chile/EasterIsland!Pacific/Easter Pacific/Easter
<-08>8 Etc/GMT+8 Pacific/Pitcairn
<-09>9 Etc/GMT+9 Pacific/Gambier
<-11>11 Etc/GMT+11 Pacific/Niue
ACST-9:30 Australia/Darwin Australia/North!Australia/Darwin
AWST-8 Australia/Perth Australia/West!Australia/Perth
CET-1 Africa/Algiers Africa/Tunis
ChST-10 Pacific/Guam Pacific/Saipan
EET-2 Africa/Tripoli Europe/Kaliningrad
EET-2EEST,M3.4.4/50,M10.4.4/50 Asia/Gaza Asia/Hebron
IST-2IDT,M3.4.4/26,M10.5.0 Asia/Jerusalem Asia/Tel_Aviv=Asia/Jerusalem
IST-5:30 Asia/Calcutta!Asia/Kolkata Asia/Kolkata
KST-9 Asia/Pyongyang Asia/Seoul
NST3:30NDT,M3.2.0,M11.1.0 America/St_Johns Canada/Newfoundland!America/St_Johns
WIB-7 Asia/Jakarta Asia/Pontianak
WITA-8 Asia/Makassar Asia/Ujung_Pandang!Asia/Makassar
<+00>0<+02>-2,M3.5.0/1,M10.5.0/3 Antarctica/Troll
<+01>-1 Etc/GMT-1
<+02>-2 Etc/GMT-2
<+0330>-3:30 Asia/Tehran
<+0430>-4:30 Asia/Kabul
<+0530>-5:30 Asia/Colombo
<+0845>-8:45 Australia/Eucla
<+11>-11<+12>,M10.1.0,M4.1.0/3 Pacific/Norfolk
<+1245>-12:45<+1345>,M9.5.0/2:45,M4.1.0/3:45 Pacific/Chatham
<-01>1<+00>,M3.5.0/0,M10.5.0/1 Atlantic/Azores
<-03>3<-02>,M3.2.0,M11.1.0 America/Miquelon
<-07>7 Etc/GMT+7
<-0930>9:30 Pacific/Marquesas
<-12>12 Etc/GMT+12
EET-2EEST,M3.5.0/0,M10.5.0/0 Asia/Beirut
EET-2EEST,M4.5.5/0,M10.5.4/24 Africa/Cairo
GMT0IST,M3.5.0/1,M10.5.0 Europe/Dublin
HKT-8 Asia/Hong_Kong
JST-9 Asia/Tokyo
PKT-5 Asia/Karachi
PST-8 Asia/Manila
WIT-9 Asia/Jayapura
]=]
