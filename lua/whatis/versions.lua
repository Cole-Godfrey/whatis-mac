-- numbers that stand for a version of something else
local M = {}

-- api level, version, name, year
M.android = {
  [1] = { '1.0', nil, 2008 }, [2] = { '1.1', nil, 2009 }, [3] = { '1.5', 'cupcake', 2009 }, [4] = { '1.6', 'donut', 2009 },
  [5] = { '2.0', 'eclair', 2009 }, [6] = { '2.0.1', 'eclair', 2009 }, [7] = { '2.1', 'eclair', 2010 },
  [8] = { '2.2', 'froyo', 2010 }, [9] = { '2.3', 'gingerbread', 2010 }, [10] = { '2.3.3', 'gingerbread', 2011 },
  [11] = { '3.0', 'honeycomb', 2011 }, [12] = { '3.1', 'honeycomb', 2011 }, [13] = { '3.2', 'honeycomb', 2011 },
  [14] = { '4.0', 'ice cream sandwich', 2011 }, [15] = { '4.0.3', 'ice cream sandwich', 2011 },
  [16] = { '4.1', 'jelly bean', 2012 }, [17] = { '4.2', 'jelly bean', 2012 }, [18] = { '4.3', 'jelly bean', 2013 },
  [19] = { '4.4', 'kitkat', 2013 }, [20] = { '4.4w', 'kitkat for watches', 2014 }, [21] = { '5.0', 'lollipop', 2014 },
  [22] = { '5.1', 'lollipop', 2015 }, [23] = { '6.0', 'marshmallow', 2015 }, [24] = { '7.0', 'nougat', 2016 },
  [25] = { '7.1', 'nougat', 2016 }, [26] = { '8.0', 'oreo', 2017 }, [27] = { '8.1', 'oreo', 2017 }, [28] = { '9', 'pie', 2018 },
  [29] = { '10', nil, 2019 }, [30] = { '11', 'red velvet cake', 2020 }, [31] = { '12', 'snow cone', 2021 }, [32] = { '12l', 'snow cone', 2022 },
  [33] = { '13', 'tiramisu', 2022 }, [34] = { '14', 'upside down cake', 2023 }, [35] = { '15', 'vanilla ice cream', 2024 },
  [36] = { '16', 'baklava', 2025 }, [37] = { '17', 'cinnamon bun', 2026 },
}

-- what they're called in code, as in Build.VERSION_CODES.TIRAMISU
M.android_names = {
  base = 1, base_1_1 = 2, cupcake = 3, donut = 4, eclair = 5, eclair_0_1 = 6, eclair_mr1 = 7, froyo = 8, gingerbread = 9,
  gingerbread_mr1 = 10, honeycomb = 11, honeycomb_mr1 = 12, honeycomb_mr2 = 13, ice_cream_sandwich = 14,
  ice_cream_sandwich_mr1 = 15, jelly_bean = 16, jelly_bean_mr1 = 17, jelly_bean_mr2 = 18, kitkat = 19, kitkat_watch = 20,
  l = 21, lollipop = 21, lollipop_mr1 = 22, m = 23, n = 24, n_mr1 = 25, o = 26, o_mr1 = 27, p = 28, q = 29, r = 30, s = 31,
  s_v2 = 32, tiramisu = 33, upside_down_cake = 34, vanilla_ice_cream = 35, baklava = 36, cinnamon_bun = 37,
}

-- NODE_MODULE_VERSION
M.node = {
  [11] = 'node 0.10', [14] = 'node 0.12', [46] = 'node 4', [47] = 'node 5', [48] = 'node 6', [51] = 'node 7', [57] = 'node 8',
  [59] = 'node 9', [64] = 'node 10', [67] = 'node 11', [72] = 'node 12', [79] = 'node 13', [83] = 'node 14', [88] = 'node 15',
  [93] = 'node 16', [102] = 'node 17', [108] = 'node 18', [111] = 'node 19', [115] = 'node 20', [120] = 'node 21',
  [127] = 'node 22', [131] = 'node 23', [137] = 'node 24', [141] = 'node 25', [147] = 'node 26',
  [82] = 'electron 10', [85] = 'electron 11', [87] = 'electron 12', [89] = 'electron 13', [97] = 'electron 14', [98] = 'electron 15',
  [99] = 'electron 16', [101] = 'electron 17', [103] = 'electron 18', [106] = 'electron 19', [107] = 'electron 20',
  [109] = 'electron 21', [110] = 'electron 22', [113] = 'electron 23', [114] = 'electron 24', [116] = 'electron 25',
  [117] = 'electron 26', [118] = 'electron 27', [119] = 'electron 28', [121] = 'electron 29', [123] = 'electron 30',
  [125] = 'electron 31', [128] = 'electron 32', [130] = 'electron 33', [132] = 'electron 34', [133] = 'electron 35',
  [135] = 'electron 36', [136] = 'electron 37', [139] = 'electron 38', [140] = 'electron 39', [143] = 'electron 40',
  [145] = 'electron 41', [146] = 'electron 42', [148] = 'electron 43', [149] = 'electron 44', [150] = 'electron 45', [154] = 'electron 46',
}

M.cpp = {
  ['199711'] = 'c++98', ['201103'] = 'c++11', ['201402'] = 'c++14', ['201703'] = 'c++17', ['202002'] = 'c++20', ['202302'] = 'c++23',
}
M.c = {
  ['199409'] = 'c95', ['199901'] = 'c99', ['201112'] = 'c11', ['201710'] = 'c17', ['202311'] = 'c23',
}
M.posix = {
  ['199309'] = 'posix 1993', ['199506'] = 'posix 1995', ['200112'] = 'posix 2001', ['200809'] = 'posix 2008', ['202405'] = 'posix 2024',
}
M.xopen = {
  ['500'] = 'single unix specification 2, from 1997', ['600'] = 'single unix specification 3, with posix 2001',
  ['700'] = 'single unix specification 4, with posix 2008', ['800'] = 'single unix specification 5, with posix 2024',
}
M.openmp = {
  ['200505'] = 'openmp 2.5', ['200805'] = 'openmp 3.0', ['201107'] = 'openmp 3.1', ['201307'] = 'openmp 4.0', ['201511'] = 'openmp 4.5',
  ['201811'] = 'openmp 5.0', ['202011'] = 'openmp 5.1', ['202111'] = 'openmp 5.2', ['202411'] = 'openmp 6.0',
}

-- _MSC_VER up to 1900. after that it's 1910 for 15.0, 1920 for 16.0 and 1930 for 17.0
M.msvc = {
  [1200] = 'visual studio 6', [1300] = 'visual studio 2002', [1310] = 'visual studio 2003', [1400] = 'visual studio 2005',
  [1500] = 'visual studio 2008', [1600] = 'visual studio 2010', [1700] = 'visual studio 2012', [1800] = 'visual studio 2013',
  [1900] = 'visual studio 2015', [1910] = 'visual studio 2017', [1911] = 'visual studio 2017, 15.3', [1912] = 'visual studio 2017, 15.5',
  [1913] = 'visual studio 2017, 15.6', [1914] = 'visual studio 2017, 15.7', [1915] = 'visual studio 2017, 15.8',
  [1916] = 'visual studio 2017, 15.9', [1920] = 'visual studio 2019', [1928] = 'visual studio 2019, 16.8 or 16.9',
  [1929] = 'visual studio 2019, 16.10 or 16.11', [1930] = 'visual studio 2022',
}

-- the number in msvcp140.dll, vcruntime140.dll and v143
M.msvc_tools = {
  [71] = 'visual studio 2003', [80] = 'visual studio 2005', [90] = 'visual studio 2008', [100] = 'visual studio 2010',
  [110] = 'visual studio 2012', [120] = 'visual studio 2013', [140] = 'visual studio 2015', [141] = 'visual studio 2017',
  [142] = 'visual studio 2019', [143] = 'visual studio 2022', [145] = 'visual studio 2026',
}

-- the third number of a windows version
M.windows = {
  ['5.0.2195'] = 'windows 2000', ['5.1.2600'] = 'windows xp', ['5.2.3790'] = 'windows server 2003',
  ['6.0.6000'] = 'windows vista', ['6.0.6001'] = 'windows vista sp1, or windows server 2008',
  ['6.0.6002'] = 'windows vista sp2, or windows server 2008 sp2', ['6.0.6003'] = 'windows server 2008 sp2',
  ['6.1.7600'] = 'windows 7, or windows server 2008 r2', ['6.1.7601'] = 'windows 7 sp1, or windows server 2008 r2 sp1',
  ['6.2.9200'] = 'windows 8, or windows server 2012', ['6.3.9600'] = 'windows 8.1, or windows server 2012 r2',
  ['10.0.10240'] = 'the first windows 10, from july 2015', ['10.0.10586'] = 'windows 10 1511',
  ['10.0.14393'] = 'windows 10 1607, or windows server 2016', ['10.0.15063'] = 'windows 10 1703', ['10.0.16299'] = 'windows 10 1709',
  ['10.0.17134'] = 'windows 10 1803', ['10.0.17763'] = 'windows 10 1809, or windows server 2019',
  ['10.0.18362'] = 'windows 10 1903', ['10.0.18363'] = 'windows 10 1909', ['10.0.19041'] = 'windows 10 2004',
  ['10.0.19042'] = 'windows 10 20h2', ['10.0.19043'] = 'windows 10 21h1', ['10.0.19044'] = 'windows 10 21h2',
  ['10.0.19045'] = 'windows 10 22h2, the last one', ['10.0.20348'] = 'windows server 2022',
  ['10.0.22000'] = 'windows 11 21h2, the first one', ['10.0.22621'] = 'windows 11 22h2', ['10.0.22631'] = 'windows 11 23h2',
  ['10.0.25398'] = 'windows server 23h2', ['10.0.26100'] = 'windows 11 24h2, or windows server 2025',
  ['10.0.26200'] = 'windows 11 25h2', ['10.0.26300'] = 'windows 11 26h2', ['10.0.28000'] = 'windows 11 26h1',
}

-- _WIN32_WINNT and WINVER
M.winnt = {
  [0x500] = 'windows 2000', [0x501] = 'windows xp', [0x502] = 'windows server 2003', [0x600] = 'windows vista',
  [0x601] = 'windows 7', [0x602] = 'windows 8', [0x603] = 'windows 8.1', [0xa00] = 'windows 10 and 11',
}

-- darwin is the core of macos and ios
M.darwin = {
  [8] = { '10.4 (tiger)' }, [9] = { '10.5 (leopard)' }, [10] = { '10.6 (snow leopard)' }, [11] = { '10.7 (lion)' },
  [12] = { '10.8 (mountain lion)' }, [13] = { '10.9 (mavericks)' }, [14] = { '10.10 (yosemite)' }, [15] = { '10.11 (el capitan)', 9 },
  [16] = { '10.12 (sierra)', 10 }, [17] = { '10.13 (high sierra)', 11 }, [18] = { '10.14 (mojave)', 12 },
  [19] = { '10.15 (catalina)', 13 }, [20] = { '11 (big sur)', 14 }, [21] = { '12 (monterey)', 15 }, [22] = { '13 (ventura)', 16 },
  [23] = { '14 (sonoma)', 17 }, [24] = { '15 (sequoia)', 18 }, [25] = { '26 (tahoe)', 26 }, [27] = { '27', 27 },
}

-- the first release of a system that has this version, by the second number of glibc
M.glibc = {
  { 'ubuntu', { 23, '16.04' }, { 27, '18.04' }, { 31, '20.04' }, { 35, '22.04' }, { 39, '24.04' }, { 43, '26.04' } },
  { 'debian', { 19, '8' }, { 24, '9' }, { 28, '10' }, { 31, '11' }, { 36, '12' }, { 41, '13' } },
  { 'rhel', { 17, '7' }, { 28, '8' }, { 34, '9' }, { 39, '10' } },
}

-- the same for the last number of GLIBCXX_3.4.x
M.glibcxx = {
  { 'gcc', { 10, '4.3' }, { 11, '4.4' }, { 14, '4.5' }, { 15, '4.6' }, { 17, '4.7' }, { 18, '4.8' }, { 20, '4.9' }, { 21, '5' }, { 22, '6' },
    { 23, '7' }, { 25, '8' }, { 26, '9.1' }, { 28, '9.3' }, { 29, '11' }, { 30, '12' }, { 31, '13.1' }, { 32, '13.2' }, { 33, '14' }, { 34, '15' } },
  { 'ubuntu', { 21, '16.04' }, { 25, '18.04' }, { 28, '20.04' }, { 30, '22.04' }, { 33, '24.04' }, { 34, '26.04' } },
  { 'debian', { 20, '8' }, { 22, '9' }, { 25, '10' }, { 28, '11' }, { 30, '12' }, { 33, '13' } },
  { 'rhel', { 19, '7' }, { 25, '8' }, { 29, '9' }, { 33, '10' } },
}

-- CXXABI_1.3.x
M.cxxabi = {
  { 'gcc', { 7, '4.8' }, { 8, '4.9' }, { 9, '5' }, { 10, '6' }, { 11, '7' }, { 12, '9' }, { 13, '11' }, { 14, '13' }, { 15, '14' }, { 17, '16' } },
  { 'ubuntu', { 9, '16.04' }, { 11, '18.04' }, { 12, '20.04' }, { 13, '22.04' }, { 15, '24.04' }, { 17, '26.04' } },
  { 'debian', { 8, '8' }, { 10, '9' }, { 11, '10' }, { 12, '11' }, { 13, '12' }, { 15, '13' } },
  { 'rhel', { 7, '7' }, { 11, '8' }, { 13, '9' }, { 15, '10' } },
}

M.sql_server = {
  [80] = 'sql server 2000', [90] = 'sql server 2005', [100] = 'sql server 2008', [110] = 'sql server 2012', [120] = 'sql server 2014',
  [130] = 'sql server 2016', [140] = 'sql server 2017', [150] = 'sql server 2019', [160] = 'sql server 2022', [170] = 'sql server 2025',
}

-- the release number in windows' registry. it's a different one on some windows versions
M.dotnet = {
  ['4.5'] = '378389', ['4.5.1'] = '378675 378758', ['4.5.2'] = '379893', ['4.6'] = '393295 393297', ['4.6.1'] = '394254 394271',
  ['4.6.2'] = '394802 394806', ['4.7'] = '460798 460805', ['4.7.1'] = '461308 461310', ['4.7.2'] = '461808 461814',
  ['4.8'] = '528040 528049 528372 528449', ['4.8.1'] = '533320 533325 533509',
}

-- #version in a shader
M.glsl = {
  [100] = 'opengl es 2.0 and webgl', [110] = 'opengl 2.0', [120] = 'opengl 2.1', [130] = 'opengl 3.0', [140] = 'opengl 3.1',
  [150] = 'opengl 3.2', [300] = 'opengl es 3.0 and webgl 2', [310] = 'opengl es 3.1', [320] = 'opengl es 3.2', [330] = 'opengl 3.3',
  [400] = 'opengl 4.0', [410] = 'opengl 4.1, the last one on macs', [420] = 'opengl 4.2', [430] = 'opengl 4.3', [440] = 'opengl 4.4',
  [450] = 'opengl 4.5, often used for vulkan', [460] = 'opengl 4.6, often used for vulkan',
}

return M
