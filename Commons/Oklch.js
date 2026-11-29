.pragma library

// OKLCH <-> sRGB hex (Björn Ottosson's OKLab), and the full-saturation helper the Hue swatches use.
// L is 0..1, C is chroma (about 0..0.37 inside sRGB), H is degrees.

function _toLinear(c) {
  return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4);
}

function _toGamma(c) {
  return c <= 0.0031308 ? 12.92 * c : 1.055 * Math.pow(c, 1 / 2.4) - 0.055;
}

function _hex2(v) {
  var n = Math.max(0, Math.min(255, Math.round(v * 255)));
  return (n < 16 ? "0" : "") + n.toString(16);
}

// Linear sRGB for an OKLCH colour, unclamped.
function _rgb(L, C, H) {
  var h = H * Math.PI / 180;
  var a = C * Math.cos(h);
  var b = C * Math.sin(h);
  var l = Math.pow(L + 0.3963377774 * a + 0.2158037573 * b, 3);
  var m = Math.pow(L - 0.1055613458 * a - 0.0638541728 * b, 3);
  var s = Math.pow(L - 0.0894841775 * a - 1.2914855480 * b, 3);
  return [
    4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
    -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
    -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
  ];
}

function _inGamut(rgb) {
  var e = 0.0005;
  return rgb[0] >= -e && rgb[0] <= 1 + e && rgb[1] >= -e && rgb[1] <= 1 + e && rgb[2] >= -e && rgb[2] <= 1 + e;
}

// Hex for an OKLCH colour; out-of-gamut colours keep their lightness and hue and lose chroma until they fit.
function toHex(L, C, H) {
  L = Math.max(0, Math.min(1, L));
  var c = Math.max(0, C);
  var rgb = _rgb(L, c, H);
  if (!_inGamut(rgb)) {
    var lo = 0, hi = c;
    for (var i = 0; i < 24; i++) {
      var mid = (lo + hi) / 2;
      if (_inGamut(_rgb(L, mid, H)))
        lo = mid;
      else
        hi = mid;
    }
    rgb = _rgb(L, lo, H);
  }
  return "#" + _hex2(_toGamma(Math.max(0, Math.min(1, rgb[0])))) + _hex2(_toGamma(Math.max(0, Math.min(1, rgb[1])))) + _hex2(_toGamma(Math.max(0, Math.min(1, rgb[2]))));
}

// { L, C, H } for "#rrggbb"; H is 0 for greys.
function fromHex(hex) {
  var m = /^#?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})/i.exec(String(hex || ""));
  if (!m)
    return { "L": 0, "C": 0, "H": 0 };
  var r = _toLinear(parseInt(m[1], 16) / 255);
  var g = _toLinear(parseInt(m[2], 16) / 255);
  var b = _toLinear(parseInt(m[3], 16) / 255);
  var l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  var mm = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  var s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  var L = 0.2104542553 * l + 0.7936177850 * mm - 0.0040720468 * s;
  var A = 1.9779984951 * l - 2.4285922050 * mm + 0.4505937099 * s;
  var B = 0.0259040371 * l + 0.7827717662 * mm - 0.8086757660 * s;
  var C = Math.sqrt(A * A + B * B);
  var H = C < 1e-4 ? 0 : (Math.atan2(B, A) * 180 / Math.PI + 360) % 360;
  return { "L": L, "C": C, "H": H };
}

// The same hue at full HSV saturation and value: the purest version of a colour, as a bulb shows it.
function pure(hex) {
  var m = /^#?([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})/i.exec(String(hex || ""));
  if (!m)
    return "#ffffff";
  var r = parseInt(m[1], 16) / 255, g = parseInt(m[2], 16) / 255, b = parseInt(m[3], 16) / 255;
  var max = Math.max(r, g, b), min = Math.min(r, g, b), d = max - min;
  if (d < 1e-6)
    return "#ffffff";
  var h = max === r ? ((g - b) / d) % 6 : max === g ? (b - r) / d + 2 : (r - g) / d + 4;
  h = (h * 60 + 360) % 360;
  var x = 1 - Math.abs((h / 60) % 2 - 1);
  var rgb = h < 60 ? [1, x, 0] : h < 120 ? [x, 1, 0] : h < 180 ? [0, 1, x] : h < 240 ? [0, x, 1] : h < 300 ? [x, 0, 1] : [1, 0, x];
  return "#" + rgb.map(_hex2).join("");
}
