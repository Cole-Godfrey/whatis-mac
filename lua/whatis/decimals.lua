-- numbers with a decimal point and what they mean. code can have fewer digits of the long ones.
-- numbers with less than five digits only count when another one from their row is on the same line.
-- rows with `near` need that or one of those words, no matter how many digits they have

local angle = { '%f[%a]pi%f[%A]', 'radi', 'circ', 'angle' }
local golden = { 'golden', 'phi%f[%A]', 'ratio' }
local spread = { 'confid', 'sigma', '%f[%a]z%f[%A]', 'z_?score', 'std_?dev', 'std_?err', 'deviation', 'quantile', '95 ?%%' }
local light = { 'lum', 'gr[ae]y', 'bright', '%f[%a]red%f[%A]', 'green', 'blue', '%f[%a][rgb]%f[%A]' }
local srgb = { 'srgb', 'linear', 'gamma', '%.04045', '%.03928', '%.0031308', '%.055%f[%D]' }
local jpeg = { 'ycc', 'ycbcr', 'yuv', '%f[%a]c[br]%f[%A]' }
local yuv = { 'yuv', 'ycbcr', 'nv12', 'nv21', 'luma', 'chroma' }
local gravity = { 'grav', 'accel', '%f[%a]g%f[%A]' }
local inches = { 'inch', 'dpi', 'ppi', 'mm%f[%A]', 'cm%f[%A]' }
local feet = { 'feet', 'foot', '%f[%a]ft%f[%A]' }
local miles = { 'mile', 'mph', '%f[%a]mi%f[%A]' }
local kilometers = { 'km', 'kilomet' }
local pounds = { 'pound', '%f[%a]lbs?%f[%A]' }
local moon = { 'moon', 'lunar', 'synodic' }
local pressure = { 'press', 'altitude', 'sea_?level', 'hpa', 'mbar', '44330' }

local counts = 'how much red, green and blue count for brightness '
local to_xyz = 'from the matrix that turns linear srgb into xyz colors'
local from_xyz = 'from the matrix that turns xyz colors into linear srgb'
local within = ' of a normal distribution is within this many standard deviations'
local wgs84 = ' (wgs 84, what gps uses)'

return {
  -- math
  { '3.14159265358979323846 3.1416', 'pi' },
  { '3.14 3.142', 'pi', near = angle },
  { '6.28318530717958647693 6.2832', '2 * pi, a full circle in radians' },
  { '1.57079632679489661923 1.5708', 'pi / 2, a quarter circle in radians' },
  { '0.78539816339744830962', 'pi / 4, an eighth of a circle in radians' },
  { '0.31830988618379067154', '1 / pi' },
  { '0.15915494309189533577', '1 / (2 * pi)' },
  { '0.01745329251994329577', 'pi / 180, turns degrees into radians' },
  { '57.2957795130823208768', '180 / pi, turns radians into degrees' },
  { '2.71828182845904523536', 'e, the base of natural logarithms' },
  { '0.69314718055994530942', 'the natural logarithm of 2' },
  { '2.30258509299404568402', 'the natural logarithm of 10' },
  { '1.44269504088896340736', '1 / ln(2), turns natural logarithms into ones with base 2' },
  { '0.43429448190325182765', '1 / ln(10), turns natural logarithms into ones with base 10' },
  { '0.30102999566398119521', 'the logarithm of 2 with base 10' },
  { '3.32192809488736234787', 'the logarithm of 10 with base 2, so how many bits a digit takes' },
  { '1.41421356237309504880 1.4142', 'the square root of 2' },
  { '1.414', 'the square root of 2', near = { 'sqrt', 'diag', 'root', 'hyp' } },
  { '0.70710678118654752440', '1 / sqrt(2), also the sine and cosine of 45 degrees' },
  { '0.7071 0.707', '1 / sqrt(2). in games it keeps diagonal moves from being faster', near = { 'sqrt', 'diag', 'angle', 'norm', 'dir', 'speed', 'vel' } },
  { '1.73205080756887729353', 'the square root of 3' },
  { '0.57735026918962576451', '1 / sqrt(3)' },
  { '0.86602540378443864676', 'sqrt(3) / 2, also the sine of 60 degrees' },
  { '2.23606797749978969641', 'the square root of 5' },
  { '1.61803398874989484820', 'the golden ratio' },
  { '1.618', 'the golden ratio', near = golden },
  { '0.61803398874989484820', '1 / the golden ratio' },
  { '0.618', '1 / the golden ratio', near = golden },
  { '2.39996322972865332223', 'the golden angle in radians, spreads points like the seeds of a sunflower' },
  { '137.507764050037854646', 'the golden angle in degrees, spreads points like the seeds of a sunflower' },
  { '0.57721566490153286061', "euler's constant, also called gamma" },
  { '1.77245385090551602730', 'the square root of pi' },
  { '0.56418958354775628695', '1 / sqrt(pi)' },
  { '1.12837916709551257390', '2 / sqrt(pi), from the error function erf' },
  { '0.55228474983079339840', 'how far the control points of a bezier curve are from its ends to draw a quarter circle' },
  { '0.551915024494', 'how far the control points of a bezier curve are from its ends to draw a quarter circle, slightly better than 0.5523' },
  { '1.05946309435929526456', 'the twelfth root of 2, one semitone up' },
  { '0.00392156862745098039', '1 / 255, turns a color from 0 to 255 into one from 0 to 1' },
  { '0.703952253 2.38924456', "from a more accurate version of quake iii's fast inverse square root, goes with 0x5f1ffff9" },
  { '1.32471795724474602596', 'the plastic ratio, where x^3 = x + 1' },

  -- statistics
  { '2.50662827463100050242', 'sqrt(2 * pi), from the normal distribution' },
  { '0.39894228040143267794', '1 / sqrt(2 * pi), how high the normal distribution is in the middle' },
  { '1.28155156554460046697', "80% of a normal distribution is within this many standard deviations, and 90% is below it. reddit's best comments use it" },
  { '1.64485362695147271486', '90%' .. within },
  { '1.95996398454005423552', '95%' .. within },
  { '2.57582930354890076098', '99%' .. within },
  { '1.96', '95%' .. within, near = spread },
  { '1.48260221850560186054 1.4826', 'turns the median absolute deviation into a standard deviation' },
  {
    '0.3275911 0.254829592 0.284496736 1.421413741 1.453152027 1.061405429',
    'from a common shortcut for the error function erf (abramowitz and stegun 7.1.26)',
  },
  {
    '0.2316419 0.31938153 0.356563782 1.781477937 1.821255978 1.330274429',
    'from a common shortcut for the normal distribution (abramowitz and stegun 26.2.17)',
  },
  {
    '676.5203681218851 1259.1392167224028 771.32342877765313 176.61502916214059 12.507343278686905 '
      .. '0.13857109526572012 9.9843695780195716e-6 1.5056327351493116e-7',
    'from the lanczos approximation of the gamma function',
  },
  {
    '76.18009172947146 86.50532032941677 24.01409824083091 1.231739572450155 '
      .. '0.001208650973866179 5.395239384953e-6',
    'from the logarithm of the gamma function in numerical recipes',
  },
  { '0.7213 1.079', 'from hyperloglog, which estimates how many different values it has seen' },
  { '0.72134752044448170368', '1 / (2 * ln(2)), from hyperloglog, which estimates how many different values it has seen' },
  { '173.7178', 'goes between the ratings of glicko and glicko-2' },

  -- the edges of floats
  { '0.30000000000000004', 'what 0.1 + 0.2 gives with 64-bit floats, because neither of them can be stored exactly' },
  { '1.7976931348623157081e308', 'the largest 64-bit float' },
  { '2.2250738585072013831e-308', 'the smallest 64-bit float that still has all its digits' },
  { '4.9406564584124654418e-324', 'the smallest 64-bit float above 0' },
  { '2.2204460492503130808e-16', 'the gap between 1 and the next 64-bit float, also called epsilon' },
  { '1.1102230246251565404e-16', '1 / 2^53, turns a random 53-bit integer into a number from 0 to 1' },
  { '3.4028234663852885981e38', 'the largest 32-bit float' },
  { '1.1754943508222875080e-38', 'the smallest 32-bit float that still has all its digits' },
  { '1.4012984643248170709e-45', 'the smallest 32-bit float above 0' },
  { '1.1920928955078125e-7', 'the gap between 1 and the next 32-bit float, also called epsilon' },
  { '2.3283064365386962891e-10', '1 / 2^32, turns a random 32-bit integer into a number from 0 to 1' },
  { '4.6566128730773925781e-10', '1 / 2^31, turns a signed 32-bit integer into a number from -1 to 1' },
  { '3.0517578125e-5', '1 / 2^15, turns 16-bit sound into numbers from -1 to 1' },

  -- colors
  { '0.2126 0.7152 0.0722', counts .. 'in srgb and hd video (rec. 709)', near = light },
  { '0.299 0.587 0.114', counts .. 'in jpeg and old tv (rec. 601)', near = light },
  { '0.2627 0.678 0.0593', counts .. 'in hdr video (rec. 2020)', near = light },
  { '0.04045', 'up to here, srgb turns into linear light with a division by 12.92' },
  { '0.03928', "0.04045 from an older version of srgb's rules, common in contrast checks" },
  { '0.0031308', 'up to here, linear light turns into srgb with a multiplication by 12.92' },
  { '12.92 1.055', 'from the formula between srgb and linear light', near = srgb },
  { '0.4124564 0.3575761 0.1804375 0.2126729 0.7151522 0.072175 0.0193339 0.119192 0.9503041', to_xyz },
  { '0.4124 0.3576 0.1805 0.0193 0.1192 0.9505', to_xyz },
  { '0.4123908 0.3575843 0.1804808 0.212639 0.7151687 0.0721923 0.0193308 0.1191948 0.9505322', to_xyz },
  { '3.2404542 1.5371385 0.4985314 0.969266 1.8760108 0.041556 0.0556434 0.2040259 1.0572252', from_xyz },
  { '3.2406 1.5372 0.4986 0.9689 1.8758 0.0415 0.0557 0.204 1.057', from_xyz },
  { '3.2409699 1.5373832 0.4986108 0.9692436 1.8759675 0.0415551 0.0556301 0.203977 1.0569715', from_xyz },
  { '0.95047 1.08883 95.047 108.883', 'the white of daylight (d65) in xyz colors' },
  { '0.008856 903.3 7.787', 'from the formula for lab colors' },
  {
    '0.4122214708 0.5363325363 0.0514459929 0.2119034982 0.6806995451 0.1073969566 0.0883024619 0.2817188376 0.6299787005 '
      .. '0.2104542553 0.793617785 0.0040720468 1.9779984951 2.428592205 0.4505937099 0.0259040371 0.7827717662 0.808675766 '
      .. '0.3963377774 0.2158037573 0.1055613458 0.0638541728 0.0894841775 1.291485548 '
      .. '4.0767416621 3.3077115913 0.2309699292 1.2684380046 2.6097574011 0.3413193965 0.0041960863 0.7034186147 1.707614701',
    'from the oklab color space',
  },
  { '1.402 0.344136 0.34414 0.714136 0.71414 1.772', 'turns the colors in a jpeg (ycbcr) into red, green and blue', near = jpeg },
  {
    '0.168736 0.16874 0.331264 0.33126 0.418688 0.41869 0.081312 0.08131',
    'turns red, green and blue into the colors in a jpeg (ycbcr)',
  },
  { '0.1593017578125 78.84375 0.8359375 18.8515625 18.6875', 'from pq, a brightness curve for hdr video' },
  { '0.17883277 0.28466892 0.55991073', 'from hlg, a brightness curve for hdr tv' },
  {
    '0.59719 0.35458 0.04823 0.076 0.90834 0.01566 0.0284 0.13383 0.83777 1.60475 0.53108 0.07367 0.10208 1.10813 '
      .. '0.07276 1.07602 0.0245786 0.000090537 0.983729 0.432951 0.238081',
    "from the film look (aces) that games use, in stephen hill's version",
  },
  {
    '329.698727446 0.1332047592 99.4708025861 161.1195681661 288.1221695283 0.0755148492 138.5177312231 305.0447927307',
    "from tanner helland's formula for the color of light at a temperature",
  },
  { '1.16438356164383561644 1.79274107142857142857 0.21324861427372962608 0.53290932855944391179 2.11240178571428571429', 'turns video colors (yuv) into red, green and blue' },
  { '1.59602678571428571429 0.39176229009491360428 0.81296764723777077165 2.01723214285714285714', 'turns video colors (yuv) into red, green and blue' },
  { '1.164 1.596 0.391 0.392 0.813 2.017 2.018 1.793 0.213 0.533 2.112', 'turns video colors (yuv) into red, green and blue', near = yuv },
  { '1.5748 0.187324 0.1873 0.468124 0.4681 1.8556', 'turns video colors (yuv) into red, green and blue' },
  { '0.257 0.504 0.098 0.148 0.291 0.439 0.368 0.071', 'turns red, green and blue into video colors (yuv)', near = yuv },
  { '1.13983 0.39465 0.58060 2.03211', 'turns the colors of old tv (yuv) into red, green and blue' },
  { '0.14713 0.28886 0.51499 0.10001', 'turns red, green and blue into the colors of old tv (yuv)' },
  { '0.541196100 0.765366865 1.847759065 1.175875602 0.298631336 2.053119869 3.072711026 1.501321110 0.899976223 2.562915447 1.961570560 0.390180644', 'from the cosine transform inside of jpeg' },
  { '12.47393 4.026069 0.856627153315983 0.137318972929847 0.11189821299995 0.0951212405381588 0.761241990602591 0.0767994186031903 0.0482516061458583 0.101439036467562 0.811302368396859', 'from agx, a film look made for blender, in the version three.js and filament use' },

  -- shaders and motion
  { '12.9898 78.233 43758.5453123 43758.5453', 'from the one-line random function that shaders copy from each other' },
  { '1.79284291400159 0.85373472095314', 'a quick 1 / sqrt(x) for x around 0.7, from the webgl-noise shaders' },
  { '0.21132486540518711775', '(3 - sqrt(3)) / 6, from simplex noise' },
  { '0.36602540378443864676', '(sqrt(3) - 1) / 2, from simplex noise' },
  { '1.70158', "how far 'back' easing goes past its end, about 10%" },
  { '2.5949095', "1.70158 * 1.525, how far 'back' easing goes past its ends when it eases in and out" },
  { '7.5625', "from 'bounce' easing", near = { 'bounce', '2%.75', '%f[%a]n1%f[%A]' } },
  { '127.1 311.7 269.5 183.3 74.7 246.1 113.5 271.9 124.6', 'from random functions for shaders by inigo quilez' },
  { '0.1031 0.1030 0.0973 0.1099 33.33', "from 'hash without sine', random functions for shaders by dave hoskins", near = { 'fract', 'hash' } },
  { '52.9829189 0.06711056 0.00583715', 'from interleaved gradient noise, which hides banding and softens shadows in games' },
  { '0.75487766624669276005 0.56984029099805326591', 'from the r2 sequence, which spreads points evenly over a square' },
  { '0.81917251339616443970 0.67104360670378920842 0.54970047790197026695', 'from the r3 sequence, which spreads points evenly in a cube' },
  { '0.30901699437494742410 0.13819660112501051518', 'from simplex noise in four dimensions' },
  { '0.1945945946 0.1216216216 0.0540540541 0.0162162162', 'from a gaussian blur for shaders' },
  { '1.3846153846 3.2307692308 0.2270270270 0.3162162162 0.0702702703', 'from a gaussian blur for shaders that reads two pixels at once' },
  { '1.411764705882353 3.2941176470588234 5.176470588235294 0.1964825501511404 0.2969069646728344 0.09447039785044732 0.010381362401148057', 'from a gaussian blur for shaders that reads two pixels at once' },

  -- sound
  { '6.02059991327962390427', '20 * log10(2), so twice the level is about 6 decibels more' },
  { '8.68588963806503655302', '20 / ln(10), turns natural logarithms into decibels' },
  { '0.11512925464970228420', 'ln(10) / 20, turns decibels into natural logarithms' },
  { '261.625565300598634', 'middle c in hertz' },
  { '261.63', 'middle c in hertz', near = { 'freq', 'hertz', '%f[%a]hz', 'note', 'tone', 'pitch' } },
  { '8.17579891564370733368', 'the lowest note in midi in hertz' },
  { '0.54119610014619698440 1.30656296487637652786', 'the q of the two filters inside of a butterworth filter of order 4' },
  { '1.53512485958697 2.69169618940638 1.19839281085285 1.69065929318241 0.73248077421585 1.99004745483398 0.99007225036621', 'from the filter behind lufs, which measures how loud sound is to people (itu-r bs.1770)' },

  -- sensors
  { '0.0343 0.034 0.01715 0.017', 'how far sound gets in a microsecond, in centimeters, or half of that for an echo', near = { 'duration', 'dist', 'echo', 'pulse', 'sound' } },
  { '1.009249522e-3 2.378405444e-4 2.019202697e-7 0.001129148 0.000234125 8.76741e-8', 'from the steinhart-hart formula, which turns the resistance of a thermistor into its temperature' },
  { '3.9083e-3 5.775e-7 4.183e-12', 'from the callendar-van dusen formula, which turns the resistance of a pt100 or pt1000 sensor into its temperature' },
  { '298.15', '25 degrees celsius in kelvin, which sensors and tables are made for', near = { 'kelvin', 'temp', 'therm', '%f[%a]beta', '%f[%a]log%f[%A]', '%f[%a]ln%f[%A]', '%f[%a]r_?0' } },
  { '116.6020682 2.769034857', 'turns the resistance of an mq-135 gas sensor into parts per million of co2' },
  { '133.42 255.86 857.39', 'turns the voltage of a tds sensor into how much is dissolved in water', near = { '%f[%a]tds' } },
  { '131.0 65.5 32.8 16.4', 'turns the values of an mpu6050 gyroscope into degrees per second', near = { 'gyr', '%f[%a]mpu' } },
  { '36.53', 'turns the temperature of an mpu6050 into degrees celsius, after a division by 340', near = { '%f[%d]340%f[%D]' } },

  -- machine learning
  { '0.485 0.456 0.406', 'the average red, green and blue in imagenet, which many models want subtracted from a photo' },
  { '0.229 0.224 0.225', 'how much red, green and blue vary in imagenet, which many models want a photo divided by' },
  { '103.939 116.779 123.68', 'the average blue, green and red in imagenet, subtracted from a photo before vgg sees it' },
  { '0.48145466 0.4578275 0.40821073', 'the average red, green and blue in the images clip learned from' },
  { '0.26862954 0.26130258 0.27577711', 'how much red, green and blue vary in the images clip learned from' },
  { '0.4914 0.4822 0.4465', 'the average red, green and blue in cifar-10' },
  { '0.2023 0.1994 0.201', 'how much red, green and blue vary in cifar-10' },
  { '0.1307 0.3081', 'the average brightness in mnist and how much it varies' },
  { '0.044715', 'from the tanh version of the gelu activation function, which gpt-2 uses' },
  { '1.6732632423543772848 1.0507009873554804934', 'from the selu activation function' },
  { '0.18215', 'what stable diffusion multiplies its compressed images (latents) by' },
  { '0.13025', 'what stable diffusion xl multiplies its compressed images (latents) by' },
  { '0.79788456080286535588', 'sqrt(2 / pi), from the tanh version of the gelu activation function' },

  -- physics
  { '6.02214076e23 6.022e23 6.02e23', "avogadro's number, how many particles a mole has" },
  { '6.62607015e-34 6.626e-34 6.63e-34', "planck's constant" },
  { '1.054571817e-34 1.0546e-34 1.055e-34', "planck's constant / (2 * pi)" },
  { '1.380649e-23 1.381e-23 1.38e-23', "boltzmann's constant, turns temperature into energy" },
  { '1.602176634e-19 1.602e-19', 'the charge of a proton in coulombs, or an electronvolt in joules' },
  { '6.6743e-11 6.674e-11 6.67e-11', 'the gravitational constant' },
  { '8.8541878188e-12 8.8541878128e-12 8.854e-12 8.85e-12', 'the electric constant (epsilon 0)' },
  { '1.25663706127e-6 1.25663706212e-6', 'the magnetic constant (mu 0)' },
  { '9.1093837139e-31 9.1093837015e-31 9.109e-31 9.11e-31', 'the mass of an electron in kilograms' },
  { '1.67262192595e-27 1.67262192369e-27 1.6726e-27 1.673e-27', 'the mass of a proton in kilograms' },
  { '1.67492750056e-27 1.67492749804e-27 1.6749e-27 1.675e-27', 'the mass of a neutron in kilograms' },
  { '5.670374419e-8 5.67e-8', 'the stefan-boltzmann constant, how much heat a warm surface gives off' },
  { '8.31446261815324', 'the gas constant' },
  { '8.314', 'the gas constant', near = { '%f[%a]gas', 'temp', 'kelvin', '273', '298' } },
  { '96485.33212', "faraday's constant, the charge of a mole of electrons" },
  { '9.80665', "the standard value of the earth's gravity in m/s^2" },
  { '9.81', "the earth's gravity in m/s^2", near = gravity },
  { '1.989e30 1.9885e30 1.98847e30 1.9884e30', 'the mass of the sun in kilograms' },
  { '5.972e24 5.9722e24', 'the mass of the earth in kilograms' },
  { '1.495978707e11 1.496e11', 'the distance from the earth to the sun in meters' },
  { '9.4607304725808e15 9.461e15', 'a light year in meters' },
  { '3.0856775814913673e16 3.086e16', 'a parsec in meters' },

  -- the earth and the sky
  { '6356752.314245 6356752.3142', "the distance from the earth's center to a pole in meters" .. wgs84 },
  { '298.257223563', 'the earth is flattened by 1 / this at the poles' .. wgs84 },
  { '0.00335281066474748072', 'how much the earth is flattened at the poles' .. wgs84 },
  { '0.00669437999014 6.69437999014e-3', "the earth's eccentricity squared, how far it is from a perfect ball" .. wgs84 },
  { '20037508.3427892430766', 'half the width of a web map in meters (web mercator)' },
  { '85.0511287798065923778', 'the latitude where web maps end, so they come out square' },
  { '111319.490793273572648', 'one degree along the equator in meters' },
  { '156543.033928040961536', 'meters per pixel at the equator on a web map that is zoomed out all the way' },
  { '3.986004418e14 398600.4418', "the earth's mass times the gravitational constant, for working out orbits" },
  { '7.292115e-5', 'how fast the earth turns, in radians per second' },
  { '23.4397 23.4393 23.4392911', 'how far the earth is tilted, in degrees' },
  { '29.530588853 29.53059 29.530589', 'the days from one new moon to the next' },
  { '29.53 29.5', 'the days from one new moon to the next', near = moon },
  { '365.2425', 'the days in an average year of our calendar' },
  { '365.2422 365.24219', 'the days until the seasons come around again (a tropical year)' },
  { '365.25', 'the days in an average year when every fourth one is a leap year' },
  { '2440587.5', '1970-01-01 as a julian date, turns julian dates into unix time' },
  {
    '357.5291 0.98560028 280.16 360.9856235 102.9372 1.9148 218.316 13.176396 134.963 13.064993 93.272 13.22935',
    'from a formula for where the sun or the moon is',
  },
  { '6371.0088 3958.7613', "the earth's average radius, in kilometers or miles" },
  { '3958.8 3959.0 3956.0', "the earth's average radius in miles", near = { 'mile', 'earth', 'radius', 'haversine' } },
  { '6378.137', "the earth's radius at the equator in kilometers" },
  { '111.32 111.319', 'one degree along the equator in kilometers', near = { 'latitude', 'longitude', '%f[%a]lat%f[%A]', '%f[%a]lo?ng?%f[%A]', 'degree' } },
  { '0.08181919084262149', "the earth's eccentricity, how far it is from a perfect ball" .. wgs84 },
  { '0.00673949674227643', "the earth's second eccentricity squared" .. wgs84 },
  { '0.9996', 'the scale of utm maps along their middle', near = { '%f[%a]utm', 'mercator', 'easting', '%f[%a]k_?0', 'scale_?factor' } },
  { '0.00669342162296594323', 'from gcj-02, which shifts all maps of china on purpose' },
  { '280.46061837 360.98564736629', 'from the formula for which way the earth faces (sidereal time)' },
  { '1.00273790935', 'how often the earth turns in a day, measured by the stars' },
  { '86164.0905', 'the seconds the earth takes to turn once, measured by the stars' },
  { '280.46646 36000.76983 357.52911 35999.05029 0.016708634 1.914602 0.019993 0.004817 0.000289 0.00569 0.00478', "from noaa's formula for sunrise and sunset" },
  { '2400000.5', 'turns a julian date into a modified julian date, which counts from midnight on 1858-11-17' },

  -- weather
  { '273.15', 'turns celsius into kelvin' },
  { '459.67', 'turns fahrenheit into kelvin, together with 5 / 9' },
  { '1013.25', 'the usual air pressure at sea level in hectopascals' },
  { '0.1903 5.255', 'from the formula that turns air pressure into altitude', near = pressure },
  {
    '42.379 2.04901523 10.14333127 0.22475541 0.00683783 0.05481717 0.00122874 0.00085282',
    "from the us weather service's formula for how hot it feels (heat index)",
  },
  {
    '17.625 243.04 17.27 237.7 17.67 243.5 17.62 243.12 6.112 6.1121 18.678 257.14',
    'from the magnus formula for how much water air can hold, used for the dew point',
  },
  { '288.15', 'the usual temperature at sea level in kelvin, 15 degrees celsius', near = { 'kelvin', 'temp', 'press', 'altitude', '0?%.0065', '%f[%a]t_?0' } },
  { '1.225', 'how much a cubic meter of air weighs at sea level, in kilograms', near = { '%f[%a]rho%f[%A]', 'densit', '%f[%a]air%f[%A]', '%f[%a]drag%f[%A]' } },
  { '287.058 287.0528', 'the gas constant of dry air' },
  { '287.05 287.0', 'the gas constant of dry air', near = { '%f[%a]rho%f[%A]', 'densit', '%f[%a]air%f[%A]', '%f[%a]gas' } },
  { '461.495 461.5', 'the gas constant of water vapor', near = { 'vapou?r', 'humid', '287%.0' } },

  -- units
  { '0.0254', 'an inch in meters', near = inches },
  { '2.54', 'an inch in centimeters', near = inches },
  { '25.4', 'an inch in millimeters', near = inches },
  { '0.3048', 'a foot in meters', near = feet },
  { '3.2808398950131233596 3.2808', 'a meter in feet' },
  { '3.28 3.281', 'a meter in feet', near = feet },
  { '1609.344', 'a mile in meters' },
  { '1.609344 1.6093', 'a mile in kilometers' },
  { '1.609 1.61', 'a mile in kilometers', near = kilometers },
  { '0.62137119223733396962', 'a kilometer in miles' },
  { '0.6214 0.621', 'a kilometer in miles', near = miles },
  { '2.2369362920544022906', 'one meter per second in miles per hour' },
  { '0.44704', 'one mile per hour in meters per second' },
  { '1.9438444924406047516', 'one meter per second in knots' },
  { '0.51444444444444444444', 'one knot in meters per second' },
  { '0.45359237', 'a pound in kilograms' },
  { '0.4536 0.454', 'a pound in kilograms', near = { 'pound', '%f[%a]lbs?%f[%A]', 'kg', 'kilo' } },
  { '2.2046226218487758072 2.2046', 'a kilogram in pounds' },
  { '2.205 2.2', 'a kilogram in pounds', near = pounds },
  { '28.349523125', 'an ounce in grams' },
  { '29.5735295625', 'a us fluid ounce in milliliters' },
  { '3.785411784', 'a us gallon in liters' },
  { '4.54609', 'an imperial gallon in liters' },
  { '745.699871582270220', 'a horsepower in watts' },
  { '6894.75729316836133', 'one psi in pascals' },
  { '39.37007874015748031496', 'a meter in inches' },
  { '0.03937007874015748031', 'a millimeter in inches' },
  { '39.37', 'a meter in inches', near = inches },
  { '1.852', 'a nautical mile in kilometers', near = { 'naut', 'knot', '%f[%a]nmi?%f[%A]' } },
  { '4.184 4.1868', 'a calorie in joules', near = { 'calor', 'kcal', 'joule', '%f[%a]kj%f[%A]' } },
  { '1055.05585262', 'a btu in joules' },
  { '133.322387415', 'a millimeter of mercury in pascals' },
  { '101.325', 'the usual air pressure at sea level in kilopascals', near = { 'press', '%f[%a]kpa', 'sea_?level', '%f[%a]atm' } },
  { '14.6959487755', 'the usual air pressure at sea level in psi' },
  { '14.696 14.7', 'the usual air pressure at sea level in psi', near = { 'press', '%f[%a]psi', '%f[%a]atm' } },
  { '14.5037737730', 'one bar in psi' },
}
