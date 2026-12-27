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
