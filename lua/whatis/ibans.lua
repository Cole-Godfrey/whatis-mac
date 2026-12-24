-- bank account numbers. for each country: what comes after the first four characters (n digits, a letters, c both),
-- which of it is what (b bank, s branch, c account, - something else) and its name
local countries = {}
for line in ([[
AL n8c16 b3s4-1c16 albania
AD n8c12 b4s4c12 andorra
AT n16 b5c11 austria
AZ a4c20 b4c20 azerbaijan
BH a4c14 b4c14 bahrain
BY c4n4c16 b4-4c16 belarus
BE n12 b3c7-2 belgium
BA n16 b3s3c8-2 bosnia and herzegovina
BR n23a1c1 b8s5c10-2 brazil
BG a4n6c8 b4s4-2c8 bulgaria
BI n5n5n11n2 b5s5c13 burundi
CR n18 -1b3c14 costa rica
HR n17 b7c10 croatia
CY n8c16 b3s5c16 cyprus
CZ n20 b4-6c10 czechia
DK n14 b4c9-1 denmark
DJ n5n5n11n2 b5s5c13 djibouti
DO c4n20 b4c20 the dominican republic
TL n19 b3c14-2 east timor
EG n25 b4s4c17 egypt
SV a4n20 b4c20 el salvador
EE n16 b2s2c11-1 estonia
FK a2n12 b2c12 the falkland islands
FO n14 b4c9-1 the faroe islands
FI n14 b6c7-1 finland
FR n10c11n2 b5s5c11-2 france
GE a2n16 b2c16 georgia
DE n18 b8c10 germany
GI a4c15 b4c15 gibraltar
GR n7c16 b3s4c16 greece
GL n14 b4c9-1 greenland
GT c4c20 b4-4c16 guatemala
HN a4n20 b4c20 honduras
HU n24 b3s4-1c15-1 hungary
IS n22 b2s2-2c6-10 iceland
IQ a4n15 b4s3c12 iraq
IE a4n6n8 b4s6c8 ireland
IL n19 b3s3c13 israel
IT a1n10c12 -1b5s5c12 italy
JO a4n4c18 b4s4c18 jordan
KZ n3c13 b3c13 kazakhstan
XK n4n10n2 b4c12 kosovo
KW a4c22 b4c22 kuwait
LV a4c13 b4c13 latvia
LB n4c20 b4c20 lebanon
LY n21 b3s3c15 libya
LI n5c12 b5c12 liechtenstein
LT n16 b5c11 lithuania
LU n3c13 b3c13 luxembourg
MT a4n5c18 b4s5c18 malta
MR n23 b5s5c11-2 mauritania
MU a4n19a3 b6s2c12-6 mauritius
MC n10c11n2 b5s5c11-2 monaco
MD c2c18 b2c18 moldova
MN n4n12 b4c12 mongolia
ME n18 b3c13-2 montenegro
NL a4n10 b4c9-1 the netherlands
NI a4n20 -4c20 nicaragua
MK n3c10n2 b3c10-2 north macedonia
NO n11 b4c6-1 norway
OM n3c16 b3c16 oman
PK a4c16 b4c16 pakistan
PS a4c21 b4c21 palestine
PL n24 b8c16 poland
PT n21 b4s4c11-2 portugal
QA a4c21 b4c21 qatar
RO a4c16 b4c16 romania
RU n14c15 b9s5c15 russia
LC a4c24 b4c24 saint lucia
SM a1n10c12 -1b5s5c12 san marino
ST n21 b4s4c13 são tomé and príncipe
SA n2c18 b2c18 saudi arabia
RS n18 b3c13-2 serbia
SC a4n20a3 b6s2c16-3 the seychelles
SK n20 b4-6c10 slovakia
SI n15 b2s3c8-2 slovenia
SO n4n3n12 b4s3c12 somalia
ES n20 b4s4-2c10 spain
SD n14 b2c12 sudan
SE n20 b3c16-1 sweden
CH n5c12 b5c12 switzerland
TN n20 b2s3c13-2 tunisia
TR n5n1c16 b5-1c16 turkey
UA n6c19 b6c19 ukraine
AE n3n16 b3c16 the united arab emirates
GB a4n14 b4s6c8 the uk
VA n3n15 b3c15 the vatican
VG a4n16 b4c16 the british virgin islands
YE a4n4c18 b4s4c18 yemen
]]):gmatch('[^\n]+') do
  local code, shape, parts, name = line:match('^(%u%u) (%w+) ([%w-]+) (.+)$')
  local kinds, length, pattern = {}, 4, ''
  for kind, n in shape:gmatch('(%a)(%d+)') do
    length = length + tonumber(n)
    pattern = pattern .. (({ n = '%d', a = '%u', c = '%w' })[kind]):rep(tonumber(n))
  end
  for kind, n in parts:gmatch('([bsc-])(%d+)') do
    kinds[#kinds + 1] = { kind, tonumber(n) }
  end
  countries[code] = { name = name, length = length, pattern = '^' .. pattern .. '$', parts = kinds }
end

local M = { countries = countries }

-- the first four characters go to the end, letters turn into numbers from 10 to 35, and then dividing it by 97 leaves 1
function M.fits(text)
  local rest = 0
  for c in (text:sub(5) .. text:sub(1, 4)):gmatch('.') do
    local n = tonumber(c, 36)
    rest = (rest * (n > 9 and 100 or 10) + n) % 97
  end
  return rest == 1
end

-- from docs and test accounts, so they aren't anybody's
M.examples = {
  DE89370400440532013000 = true, GB82WEST12345698765432 = true, GB29NWBK60161331926819 = true, FR1420041010050500013M02606 = true, NL91ABNA0417164300 = true, CH9300762011623852957 = true, BE68539007547034 = true,
  AT611904300234573201 = true, ES9121000418450200051332 = true, IT60X0542811101000000123456 = true, PL61109010140000071219812874 = true, SE4550000000058398257466 = true, IE29AIBK93115212345678 = true,
  DK5000400440116243 = true, FI2112345600000785 = true, NO9386011117947 = true, PT50000201231234567890154 = true, LU280019400644750000 = true, GR1601101250000000012300695 = true, CZ6508000000192000145399 = true,
}

return M
