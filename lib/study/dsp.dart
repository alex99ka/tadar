import 'dart:math';

/// The course's operations on finite signals. Plots draw from these, and the
/// tests check every worked answer against them.
class Sig {
  const Sig(this.v, [this.start = 0]);

  /// Samples from n = [start] on; zero everywhere else.
  final List<num> v;
  final int start;

  int get end => start + v.length - 1;
  num operator [](int n) => n < start || n > end ? 0 : v[n - start];
  num get sum => v.fold<num>(0, (a, b) => a + b);
}

Sig conv(Sig a, Sig b) {
  final out = List<num>.filled(a.v.length + b.v.length - 1, 0);
  for (var i = 0; i < a.v.length; i++) {
    for (var j = 0; j < b.v.length; j++) {
      out[i + j] += a.v[i] * b.v[j];
    }
  }
  return Sig(out, a.start + b.start);
}

/// Cross correlation of real signals: Σ a[k]·b[k−n].
Sig xcorr(Sig a, Sig b) => conv(a, Sig([...b.v.reversed], -b.end));

/// c₁·a + c₂·b.
Sig combine(num c1, Sig a, num c2, Sig b) {
  final from = a.start < b.start ? a.start : b.start;
  final to = a.end > b.end ? a.end : b.end;
  return Sig([for (var n = from; n <= to; n++) c1 * a[n] + c2 * b[n]], from);
}

/// The notebook's way to write a signal: {1, 2, 3} with an arrow under n = 0.
String seqTex(Sig s) {
  final from = s.start < 0 ? s.start : 0, to = s.end > 0 ? s.end : 0;
  return '\\{${[for (var n = from; n <= to; n++) n == 0 ? '\\underset{\\uparrow}{${s[n]}}' : '${s[n]}'].join(',')}\\}';
}

/// Arg in (-π, π].
double arg(num re, num im) {
  final a = atan2(im, re);
  return a == -pi ? pi : a;
}

typedef Cx = (double re, double im);

/// Σ x[n]·e^(−2πfnj): the DFT at f = k/N, and H(f) of an impulse response.
Cx fourier(Sig x, double f) {
  var re = 0.0, im = 0.0;
  for (var n = x.start; n <= x.end; n++) {
    re += x[n] * cos(2 * pi * f * n);
    im -= x[n] * sin(2 * pi * f * n);
  }
  // Rounding noise would swing the phase of a zero, and flip it at ±π.
  return (re.abs() < 1e-9 ? 0 : re, im.abs() < 1e-9 ? 0 : im);
}

double mag(Cx z) => sqrt(z.$1 * z.$1 + z.$2 * z.$2);
double phase(Cx z) => arg(z.$1, z.$2);

/// The course's 𝓕(k/L) = (2/N)·F[k] of x(t), sampled at N points of [0, L].
Cx spectrum(double Function(double t) x, double length, int count, int k) {
  final (re, im) = fourier(Sig([for (var n = 0; n < count; n++) x(n * length / count)]), k / count);
  return (2 / count * re, 2 / count * im);
}

/// √8 → 2√2, and plain numbers as they are.
String rootLabel(double v) {
  final square = (v * v).round();
  if ((v * v - square).abs() > 1e-6 || (v - v.round()).abs() < 1e-6) return short(v);
  var out = 1, rest = square;
  for (var d = 2; d * d <= rest; d++) {
    while (rest % (d * d) == 0) {
      rest ~/= d * d;
      out *= d;
    }
  }
  return '${out == 1 ? '' : out}√$rest';
}

/// 0.5 → 0.5, 2.0 → 2, with a real minus sign.
String short(num v, [int digits = 2]) {
  var s = v.abs().toStringAsFixed(digits);
  if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  return v < 0 && s != '0' ? '\u2212$s' : s;
}

/// [m]·π as a fraction: (numerator, denominator), or null when it isn't one.
(int, int)? _piPart(double m) {
  for (final d in const [1, 2, 3, 4, 5, 6, 8, 12]) {
    if ((m * d - (m * d).round()).abs() < 1e-6) return ((m * d).round(), d);
  }
  return null;
}

String piLabel(double m) {
  final part = _piPart(m);
  if (part == null) return '${short(m)}π';
  final (n, d) = part;
  if (n == 0) return '0';
  return '${n < 0 ? '\u2212' : ''}${n.abs() == 1 ? '' : n.abs()}π${d == 1 ? '' : '/$d'}';
}

/// An angle as a fraction of π, or in radians when it isn't a plain one.
String angleLabel(double rad) => _piPart(rad / pi) == null ? short(rad) : piLabel(rad / pi);

/// 0.25 → 1/4.
String fracLabel(double v) =>
    piLabel(v).replaceFirst(RegExp(r'(?<![\d.])π'), '1').replaceFirst('π', '');

String piTex(double m) {
  final part = _piPart(m);
  if (part == null) return '${short(m).replaceAll('\u2212', '-')}\\pi';
  final (n, d) = part;
  if (n == 0) return '0';
  final top = '${n.abs() == 1 ? '' : n.abs()}\\pi';
  return '${n < 0 ? '-' : ''}${d == 1 ? top : '\\frac{$top}{$d}'}';
}
