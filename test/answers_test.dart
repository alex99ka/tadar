import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tadar/study/ask_claude.dart';
import 'package:tadar/study/content/course.dart';
import 'package:tadar/study/content/papers.dart';
import 'package:tadar/study/content/terms.dart';
import 'package:tadar/study/dsp.dart';
import 'package:tadar/study/model.dart';

import 'tex_value.dart';

final _all = {
  for (final l in lessons)
    for (final q in l.questions) q.id: q,
};
final _checked = <String>{};

const j = C(0, 1);
C c(num re, [num im = 0]) => C(re.toDouble(), im.toDouble());
C e(num angle) => C.polar(1, angle.toDouble());
C u(double n) => C(n >= 0 ? 1 : 0);
C d(double n) => C(n == 0 ? 1 : 0);
Sig rect(int a, int b) => Sig(List.filled(b - a + 1, 1), a);

/// The right option is what [check] accepts, and no other option is.
void _only(String id, bool? Function(String option) check) {
  final q = _all[id]!;
  _checked.add(id);
  for (final (i, o) in q.options.indexed) {
    expect(check(o) ?? false, i == q.answer, reason: '$id: $o');
  }
}

String _bare(String o) => o.startsWith(r'$') && o.endsWith(r'$') ? o.substring(1, o.length - 1) : o;

/// A number, computed here from scratch.
void value(String id, C want, {String unit = ''}) => _only(id, (o) {
  final s = _bare(o.replaceFirst(unit, '').trim());
  try {
    return texValue(s).near(want);
  } on NotMaths {
    return null;
  }
});

/// A signal written as a sequence.
void seq(String id, Sig want) => _only(id, (o) {
  final s = texSeq(_bare(o));
  if (s == null) return null;
  return [for (var n = -20; n <= 20; n++) s[n] == want[n]].every((same) => same);
});

/// A formula in n (or t): equal everywhere, not at one lucky point.
void formula(
  String id,
  C Function(double n) want, {
  String of = 'n',
  Map<String, Fn> fns = const {},
}) => _only(id, (o) {
  final points = of == 'n' ? [for (var n = -8; n <= 12; n++) n * 1.0] : [0.13, 0.5, 1.7, -2.2];
  try {
    return points.every(
      (p) =>
          texValue(_bare(o), vars: {of: C(p)}, fns: {'u': u, r'\delta': d, ...fns}).near(want(p)),
    );
  } on NotMaths {
    return null;
  }
});

/// Words rather than maths: the option that must be the marked one.
void words(String id, String want) => _only(id, (o) => o == want);

/// x(t) = a·cos(2πft+φ), or with sin.
bool sameWave(double Function(double) a, double Function(double) b) =>
    [for (var t = -1.0; t < 1; t += 0.07) (a(t) - b(t)).abs() < 1e-9].every((s) => s);

/// F[k] straight from the definition, apart from the app's own code.
C dft(List<num> x, int k) =>
    [for (final (n, v) in x.indexed) c(v) * e(-2 * pi * k * n / x.length)].reduce((a, b) => a + b);

C idft(List<C> f, int n) =>
    [for (final (k, v) in f.indexed) v * e(2 * pi * k * n / f.length)].reduce((a, b) => a + b) /
    c(f.length);

/// The other half of a real signal's DFT.
List<C> whole(int n, List<C> half) => [
  for (var k = 0; k < n; k++) k < half.length ? half[k] : half[n - k].conj,
];

typedef Wave = double Function(double t);

/// Everything at frequency [f] in a sum of waves with period [T], as a·e^{φj}.
C line(Wave x, double f, double T) {
  const n = 4096;
  var s = const C(0);
  for (var i = 0; i < n; i++) {
    s += c(x(i * T / n)) * e(-2 * pi * f * i * T / n);
  }
  return s * c((f == 0 ? 1 : 2) / n);
}

C mean(Wave x, double T) => line(x, 0, T);

/// The frequencies above 0 in [x].
List<double> freqs(Wave x, double T) => [
  for (var k = 1; k < 200; k++)
    if (line(x, k / T, T).abs > 1e-9) k / T,
];

typedef System = num Function(num Function(int) x, int n);

extension on Sig {
  /// Without the zeros at both ends.
  Sig get trimmed {
    final a = v.indexWhere((x) => x != 0), b = v.lastIndexWhere((x) => x != 0);
    return Sig(v.sublist(a, b + 1), start + a);
  }
}

extension on System {
  num Function(int) bind(num Function(int) x) =>
      (n) => this(x, n);
}

void main() {
  test('chapter א', () {
    value('cx-im-part', c(-7));
    value('cx-mul', c(2, 1) * c(1, 2) * c(3, -2));
    value('j-power', j.pow(c(42)));
    value('j-sum', [for (var k = 1; k <= 2023; k++) j.pow(c(k % 4))].reduce((a, b) => a + b));
    value('cx-re', c((c(3, 2) * c(5, -1)).re));
    value('j-inverse', c(1) / j);
    value('cx-conj-sum', c(3, -5) + c(3, -5).conj);
    value('cx-div', c(1, -17) / c(3, -1) - c(5, -9) / c(2, 7));
    value('cx-im-ratio', c((c(1, -2) / c(1, 2)).im));
    value('cx-abs-diff', c((c(2, 1) / c(2, -1) - c(3, -1) / c(3, 1)).abs));
    value('cx-abs-pow', c(c(1, 1).pow(c(8)).abs));
    value('arg-q4', c(c(sqrt2, -sqrt2).angle));
    value('arg-q3', c(c(-sqrt(3), -1).angle));
    value('arg-real-neg', c(c(-3).angle));
    value('arg-imag', c(c(0, 5).angle));
    value('arg-minus', c((-e(2 * pi / 3)).angle));
    value('cx-distance', c((c(1, 2) - c(4, -2)).abs));
    value('exp-cart', e(pi) * c(exp(0.5)));
    value('exp-abs', c(C.polar(exp(2), -3).abs));
    value('exp-principal', c(sqrt(3), -3));
    value('exp-pow-neg', (c(1, -1) / c(sqrt2)).pow(c(-6)));
    value('exp-arg-pow', c(c(-1, 1).pow(c(7)).angle));
    value('exp-pow-30', (c(1, sqrt(3)) / c(1, -1)).pow(c(30)));
    formula('euler-cos', (t) => e(5 * t) + e(-5 * t), of: 't');
    value('euler-sin-coef', c(1) / c(0, 2));
    value('euler-cube', c(3 / 8)); // C(3,1)/2³
    formula('euler-sin3', (t) => c(sin(3 * t)), of: r'\theta');
    formula('euler-sin2', (t) => c(pow(sin(t), 2)), of: r'\theta');
    value('euler-abs', c(e(7).abs));
    value('rot-90', c(3, 1) * j);
    _only('roots-which', (o) => texValue(_bare(o)).pow(c(8)).near(c(1)));
    value('roots-step', c(2 * pi / 12));
    value('roots-sum', [for (var k = 0; k < 5; k++) e(2 * pi * k / 5)].reduce((a, b) => a + b));
    _only('roots-power', (o) {
      final k = RegExp(r'^z_(\d)$').firstMatch(_bare(o))?[1];
      return (k == null ? texValue(_bare(o)) : e(2 * pi * int.parse(k) / 6)).near(
        e(2 * pi * 20 / 6),
      );
    });
    _only('mag-neg', (o) {
      final [r, a] = [for (final m in RegExp(r'\$([^$]+)\$').allMatches(o)) texValue(m[1]!).re];
      return r > 0 && C.polar(r, a).near(c(-2) * e(pi / 3));
    });
    words('jump-kind', 'הפונקציה עברה דרך 0 והחליפה סימן');
    value('arg-e5j', c(e(5).angle));
    words('abs-1tj', r'ב-$t=0$, וערכו 1');
    value('arg-tj', c(c(0, -2).angle));
  });

  test('chapter ב', () {
    value('fs-from-ts', c(1 / 0.0005), unit: 'הרץ');
    value('samples-count', c(48000 * 0.01));
    value('seq-read', c(const Sig([1, 3, 0, -2], -1)[1]));
    value('sampled-value', c(cos(pi * 2 * 0.5)));
    value('duration', c(rect(-2, 5).v.length));
    _only(
      'causal-which',
      (o) => [for (var n = -9; n < 0; n++) texSeq(_bare(o))![n] == 0].every((z) => z),
    );

    value('nyq-rate', c(2 * 15), unit: 'kHz');
    words('nyq-ts', r'$T_s<0.01$'); // 1/(2·50)
    bool sameSamples(double f, double g, double fs, [double sign = 1]) => [
      for (var n = 0; n < 40; n++)
        (sin(2 * pi * f * n / fs) - sign * sin(2 * pi * g * n / fs)).abs() < 1e-9,
    ].every((s) => s);
    double hertz(String o) => texValue(o.replaceFirst('הרץ', '').trim()).re;
    // The lowest frequency that gives the same samples, up to a sign.
    _only('alias-freq', (o) => hertz(o) <= 4 && sameSamples(7, hertz(o), 8, -1));
    _only('alias-same', (o) => sameSamples(2, hertz(o), 5));
    expect([for (var n = 0; n < 40; n++) sin(4 * pi * n / 4).abs() < 1e-9], everyElement(isTrue));
    words('nyq-equal', 'רק אפסים');
    value(
      'nyq-int',
      c(
        [
          for (var fs = 1; fs < 20; fs++)
            if (fs > 2 * 2) fs,
        ].first,
      ),
      unit: 'הרץ',
    );

    _only('afp-f', (o) => texValue(_bare(o.replaceFirst('הרץ', '').trim())).near(c(3)));
    value('afp-f-rad', c(5 / (2 * pi)));
    (double, double) af(String o) {
      final m = RegExp(r'a=(.+?),.*\\varphi=(.+)$').firstMatch(_bare(o))!;
      return (texValue(m[1]!).re, texValue(m[2]!).re);
    }

    _only('afp-neg', (o) {
      final (a, p) = af(o);
      return a >= 0 && sameWave((t) => -3 * cos(2 * pi * t), (t) => a * cos(2 * pi * t + p));
    });
    formula('afp-sin-to-cos', (t) => c(sin(2 * pi * t + pi / 6)), of: 't');
    _only('afp-neg-sin', (o) {
      final p = texValue(_bare(o)).re;
      return p > -pi &&
          p <= pi &&
          sameWave((t) => -sin(4 * pi * t + pi / 4), (t) => sin(4 * pi * t + p));
    });

    double at(String id, double t) =>
        (_all[id]!.given.single as Graph).traces.single.at(t, const []);
    _only('read-f', (o) {
      final f = o == 'חצי הרץ' ? 0.5 : hertz(o);
      return sameWave((t) => at('read-f', t), (t) => 1.5 * sin(2 * pi * f * t));
    });
    _only('read-phase', (o) {
      final p = texValue(_bare(o)).re;
      return sameWave((t) => at('read-phase', t), (t) => sin(2 * pi * t + p));
    });
    // −φ/(2πf) = 1/8 s, to the right.
    expect(-(-pi / 2) / (2 * pi * 2), closeTo(1 / 8, 1e-12));
    words('read-shift', 'שמינית שנייה ימינה');
    value('read-cycles', c(5 * 2));
    value('read-crossing', c(1 / (2 * 0.1)), unit: 'הרץ');

    _only(
      'period-cos',
      (o) => texValue(_bare(o.replaceAll(RegExp(' שני(ות|יה|ה)'), ''))).near(c(1 / 4)),
    );
    value('period-rad', c(2 * pi / 3));
    _only('dc-negative', (o) {
      final (a, p) = af(o);
      final f = texValue(RegExp(r'f=(\d)').firstMatch(o)![1]!).re;
      return a >= 0 && sameWave((_) => -5, (t) => a * cos(2 * pi * f * t + p));
    });
    words('dc-effect', 'רק הממוצע');
    expect(1 / 0.005, 200);
    words('hear', 'כן, התדר הוא 200 הרץ');
    words('speaker', 'סאב-וופר');
  });

  test('chapter ג', () {
    value('ops-ceil', c((6 / -4).ceil()));
    value('ops-diff', c(combine(1, const Sig([3, 1, 2]), -2, const Sig([1, 0, -1], -1))[1]));
    const a = Sig([1, 2, 3]), b = Sig([2, -1, 4], -1);
    seq('ops-prod', Sig([for (var n = 0; n < 4; n++) a[n] * b[n]]));
    words('ops-support', r'$[0,2]$');
    seq('ops-scale', const Sig([-0.5, 1, -2], -1));
    words('shift-direction', 'שתי דגימות ימינה');
    seq('shift-seq', const Sig([1, 2, 3], -1));
    const x = Sig([1, 2, 0, -1], -1);
    seq('flip-seq', Sig([for (var n = -5; n <= 5; n++) x[-n]], -5));
    words('flip-shift', r'ב-$n=3$');
    const y = Sig([1, 2, 3, 4, 5], -1);
    seq('compress', Sig([for (var n = -5; n <= 5; n++) y[2 * n]], -5));
    formula('rect-u', (n) => c(rect(2, 5)[n.round()]));
    value('rect-len', c(rect(-3, 3).v.length));
    formula('u-diff', (n) => u(n) - u(n - 1));
    value(
      'window-sum',
      c([for (var n = -9; n < 9; n++) n * rect(1, 4)[n]].reduce((p, q) => p + q)),
    );
    words('u-flip', r'$n\le2$');
    formula('impulse-sum', (n) => c(const Sig([3, 0, -2])[n.round()]));
    formula(
      'impulse-read',
      (n) => c((_all['impulse-read']!.given.single as Stems).rows.single.sig[n.round()]),
    );
    const z = Sig([4, 1, 7]);
    formula('impulse-mult', (n) => c(z[n.round()]) * d(n - 1), fns: {'x': (n) => c(z[n.round()])});
    formula('impulse-rect', (n) => c(rect(0, 2)[n.round()]));
    value('impulse-sift', c(const Sig([2, 1, 5, -3], -1)[2]));
    words('impulse-coef', r'$x[-1]$');
    num series(double q, int from) =>
        [for (var k = from; k < 200; k++) pow(q, k)].reduce((p, q) => p + q);
    value('geo-inf', c(series(1 / 3, 0)));
    value('geo-from2', c(series(1 / 2, 2)));
    value('energy-complex', c([c(1), j, c(-1), -j].fold<double>(0, (s, v) => s + v.abs * v.abs)));
    value('energy-geo', c(series(1 / 4, 0)));
    words('energy-inf', r'$(0.9)^nu[n]$');
    value('sum-shift', c(7));
  });

  test('chapter ד', () {
    value('conv-one-value', c(conv(const Sig([1, 2]), const Sig([3, 1, 4]))[1]));
    const s = Sig([2, 5, -1, 3], -1);
    formula(
      'conv-copies',
      (n) => c(conv(s, const Sig([2, -1]))[n.round()]),
      fns: {'x': (n) => c(n == n.roundToDouble() ? s[n.round()] : 0)},
    );
    seq('conv-echo', conv(const Sig([1, 0, 0, 2]), const Sig([1, 1])));
    _only('conv-index-sum', (o) {
      final [p, q] = [for (final m in RegExp(r'\[(-?\d)\]').allMatches(o)) int.parse(m[1]!)];
      return p + q != 5;
    });

    final tri = conv(rect(0, 4), rect(0, 4));
    _only('tri-peak', (o) {
      final [n, h] = [for (final m in RegExp(r'\d+').allMatches(o)) int.parse(m[0]!)];
      return h == tri.v.reduce(max) && tri[n] == h;
    });
    final trap = conv(rect(0, 5), rect(0, 2)).v;
    value('trap-shape', c(trap.where((v) => v == trap.reduce(max)).length));
    words('exp-limits', r'$k=0$ עד $n$');
    value('step-step', c(conv(rect(0, 50), rect(0, 50))[3]));
    formula('exp-pull', (n) => c(_sum((k) => pow(1 / 4, k) * pow(1 / 2, n - k), 0, 120)));

    formula('law-delta-shift', (n) => c(s[n.round() - 3]), fns: {'x': (n) => c(s[n.round()])});
    formula('law-two-delta', (n) => c(conv(const Sig([1], 4), const Sig([1], -1))[n.round()]));
    formula('law-square', (n) => c(conv(const Sig([1, -1]), const Sig([1, -1]))[n.round()]));
    seq('law-output', conv(const Sig([4, 2, 4]), const Sig([0.5, 0, -0.5])));
    seq('law-parallel', combine(1, const Sig([1, 2]), 1, const Sig([3, -2])));

    words('radar-far', r'$a$ גדל, וההד זז ימינה');
    value('radar-distance', c(0.0001 * 3e8 / 2 / 1000), unit: 'ק״מ');
    words('radar-model', r'$x*(\hat\delta_2+\hat\delta_5+\hat\delta_9)$');
    seq('radar-sum', conv(const Sig([1, 2]), const Sig([1, 1])));
    value('radar-gap', c(5));
  });

  test('chapter ה', () {
    num dot(List<num> a, List<num> b) => _sum((k) => a[k] * b[k], 0, a.length - 1);
    double cosine(List<num> a, List<num> b) => dot(a, b) / sqrt(dot(a, a) * dot(b, b));
    value('corr-inner', c(dot([1, -2, 3], [2, 1, 1])));
    value('corr-norm', c(sqrt(dot([1, 2, 2, 4], [1, 2, 2, 4]))));
    value('corr-cos', c(cosine([1, 1], [1, 0])));
    value('corr-scale', c(0.6 * cosine([-2, -4], [1, 2]) * cosine([5, 5], [1, 1])));
    _only('corr-perp', (o) => dot(texSeq(_bare(o))!.v, [1, 2, -1]) == 0);
    words('corr-far', 'הקוסינוס הוא 1, למרות המרחק ביניהם');
    expect(cosine([1, 1], [10, 10]), closeTo(1, 1e-12));

    value('rho-calc', c(cosine([1, 2, 2], [2, 1, 2])));
    value('rho-neg', c(cosine([1, 5, -2], [-3, -15, 6])));
    value('rho-complex', c(1) * j.conj + j * c(1).conj);
    words('rho-bound', 'יש טעות בחישוב');
    value('rho-overlap', c(cosine([1, 1, 1, 1, 0, 0], [0, 0, 1, 1, 1, 1])));
    value('rho-energy', c(3 / (sqrt(9) * sqrt(4))));
    expect(cosine([1, 2, -4, -6, 1, 4, 0, 2], [1, 3, -3, -4, 0, 2, 0, 1]), closeTo(.9488, 1e-4));

    // Straight from the definition, complex, apart from the app's own code.
    Map<int, C> cross(List<C> x, int xs, List<C> y, int ys) => {
      for (var n = xs - ys - y.length + 1; n < xs - ys + x.length; n++)
        n: [
          for (final (i, v) in x.indexed)
            if (xs + i - n - ys >= 0 && xs + i - n - ys < y.length) v * y[xs + i - n - ys].conj,
        ].fold(c(0), (a, b) => a + b),
    };
    Map<int, C> real(List<num> x, int xs, List<num> y, int ys) =>
        cross([for (final v in x) c(v)], xs, [for (final v in y) c(v)], ys);
    Map<int, C> read(String tex) {
      final parts = tex.substring(2, tex.length - 2).split(',');
      final zero = parts.indexWhere((p) => p.contains(r'\uparrow'));
      return {for (final (i, p) in parts.indexed) i - zero: texValue(p)};
    }

    bool same(Map<int, C> a, Map<int, C> b) =>
        [for (var n = -30; n <= 30; n++) (a[n] ?? c(0)).near(b[n] ?? c(0))].every((s) => s);
    int peak(Map<int, C> x) => x.keys.reduce((a, b) => x[a]!.re >= x[b]!.re ? a : b);

    const wave = <num>[1, 4, -2, 3];
    _only('xc-shift', (o) => _bare(o) == 'n=${peak(real(wave, 5, wave, 0))}');
    value('xc-value', real([1, 2, 3], 0, [1, 1], 0)[1]!);
    _only('xc-seq', (o) => same(read(_bare(o)), real([1, 2], 0, [3, 1], 0)));
    final span = real(List.filled(5, 1), 2, List.filled(3, 1), 1).keys;
    _only('xc-start', (o) => _bare(o) == '[${span.first},${span.last}]');
    _only('xc-conj', (o) => same(read(_bare(o)), {0: c(1), -1: j.conj, -2: c(2)}));
    final flat = real(List.filled(8, 1), -2, List.filled(5, 1), -2);
    value('xc-flat', flat[peak(flat)]!);
    expect(
      [
        for (final n in flat.keys)
          if (flat[n]!.near(c(5))) n,
      ],
      [0, 1, 2, 3],
    );
    // The sequences the cards print.
    const xr = <num>[-1, 1, 3, -2], yr = <num>[2, 0, -1, 3];
    expect(same(real(xr, -1, yr, 0), read(r'\{-3,4,8,-11,\underset{\uparrow}{4},6,-4\}')), isTrue);
    expect(same(real(yr, 0, xr, -1), read(r'\{-4,6,\underset{\uparrow}{4},-11,8,4,-3\}')), isTrue);
    expect(xcorr(const Sig(xr, -1), const Sig(yr)).v, [-3, 4, 8, -11, 4, 6, -4]);
    expect(xcorr(const Sig(xr, -1), const Sig(yr)).start, -4);
    final xj = [c(1), j, c(-1), -j], ones = [c(1), c(1), c(1)];
    expect(
      same(cross(xj, 0, ones, 0), read(r'\{1,1+j,\underset{\uparrow}{j},-1,-1-j,-j\}')),
      isTrue,
    );
    expect(
      same(cross(ones, 0, xj, 0), read(r'\{j,-1+j,-1,\underset{\uparrow}{-j},1-j,1\}')),
      isTrue,
    );
    expect(xcorr(rect(4, 6), rect(1, 3)).v.map((v) => v / 3), [1 / 3, 2 / 3, 1, 2 / 3, 1 / 3]);
    // The hands-on windows, for every setting.
    for (final l in lessons.where((l) => l.n == 25)) {
      final g = l.cards.expand((k) => k.blocks).whereType<Graph>().single;
      for (var half = 1.0; half <= 3; half++) {
        for (var more = 0.0; more <= 6; more++) {
          final out = xcorr(
            rect(-half.round(), (more + half).round()),
            rect(-half.round(), half.round()),
          );
          for (var n = -8; n < 14; n++) {
            expect(g.traces.single.at(n * 1.0, [half, more]), out[n]);
          }
        }
      }
    }

    _only('eo-which', (o) {
      final f = [
        for (final n in [-3.0, -1.0, 0.0, 1.0, 3.0]) texValue(_bare(o), vars: {'n': c(n)}).re,
      ];
      return f[0] == -f[4] && f[1] == -f[3] && f[2] == 0;
    });
    value('eo-zero', c(0 - 4));
    _only('eo-part', (o) {
      const x = Sig([2, 4]);
      return same(read(_bare(o)), {for (var n = -1; n < 2; n++) n: c((x[n] + x[-n]) / 2)});
    });
    _only('eo-bar', (o) => same(read(_bare(o)), {-1: j.conj, 0: c(2), 1: c(1)}));
    // The seven identities, on two complex signals.
    Map<int, C> star(Map<int, C> x, Map<int, C> y) {
      final out = <int, C>{};
      for (final MapEntry(:key, :value) in x.entries) {
        for (final o in y.entries) {
          out[key + o.key] = (out[key + o.key] ?? c(0)) + value * o.value;
        }
      }
      return out;
    }

    Map<int, C> bar(Map<int, C> x) => {for (final e in x.entries) -e.key: e.value.conj};
    Map<int, C> plus(Map<int, C> x, Map<int, C> y) => {
      for (final n in {...x.keys, ...y.keys}) n: (x[n] ?? c(0)) + (y[n] ?? c(0)),
    };
    Map<int, C> corr(Map<int, C> x, Map<int, C> y) => {
      for (var n = -20; n <= 20; n++)
        n: [for (final e in x.entries) e.value * (y[e.key - n] ?? c(0)).conj]
            .reduce((a, b) => a + b),
    };
    final x = {-1: c(1, 2), 0: c(-1), 2: c(0, 3)}, y = {0: c(2, -1), 1: c(1, 1)};
    final z = {-2: c(1), 1: c(0, -2)};
    _only(
      'eo-identity',
      (o) => same(corr(x, y), switch (_bare(o)) {
        r'x*\bar y' => star(x, bar(y)),
        r'\bar x*y' => star(bar(x), y),
        r'\bar x*\bar y' => star(bar(x), bar(y)),
        _ => star(x, y),
      }),
    );
    expect(same(bar(plus(x, y)), plus(bar(x), bar(y))), isTrue);
    expect(same(bar(star(x, y)), star(bar(x), bar(y))), isTrue);
    expect(same(bar(corr(x, y)), corr(y, x)), isTrue);
    expect(same(corr(x, plus(y, z)), plus(corr(x, y), corr(x, z))), isTrue);
    expect(same(corr(star(x, y), z), star(x, corr(y, z))), isTrue);
    expect(same(corr(corr(x, y), corr(x, y)), corr(corr(x, x), corr(y, y))), isTrue);
    final even = {-1: c(3), 0: c(1), 1: c(3)}, odd = {-2: c(-1), 2: c(1)};
    expect(
      same(bar(corr(even, odd)), {for (final e in corr(even, odd).entries) e.key: -e.value}),
      isTrue,
    );
    value('eo-auto', c(7));

    words('app-delay', '40 מילישניות');
    words('app-norm', 'כי קטע של מספרים גדולים מנצח גם בלי להיות דומה');
    List<double> likeness(List<num> x, List<num> y) => [
      for (var n = 0; n + y.length <= x.length; n++) cosine(x.sublist(n, n + y.length), y),
    ];
    final like = likeness([0, 2, 1, 0, 3, 6], [2, 1]);
    _only('app-local', (o) => _bare(o) == 'n=${like.indexOf(like.reduce(max))}');
    value('app-period', c(6));
    value(
      'app-zero',
      real([2, -1, 3], 0, [2, -1, 3], 0).values.reduce((a, b) => a.re > b.re ? a : b),
    );
    words('app-noise', 'חזר רק רעש, ואין מטרה');
    final found = likeness([3, 3, 2, 4, 1, 3, 8, 4, 0, 3, 8, 0, 7, 7, 7, 1, 2, 2], [3, 7, 5]);
    final best = [...found]..sort();
    expect([found.indexOf(best.last), found.indexOf(best[14])], [5, 15]);
    expect(best.last, closeTo(.989, 5e-4));
    // The drawings of the concepts.
    for (final id in ['cross-correlation', 'autocorrelation']) {
      final rows = (termById(id).example as Stems).rows;
      final out = xcorr(rows.first.sig, rows[rows.length - 2].sig);
      expect(rows.last.sig.v, out.v, reason: id);
      expect(rows.last.sig.start, out.start, reason: id);
    }
    // What the pictures of the last lesson claim.
    final graphs = lessonAt(27).cards.expand((k) => k.blocks).whereType<Graph>().toList();
    for (var r = 0.0; r <= 2; r += .25) {
      final y = [
        for (var n = 0; n < 24; n++) graphs[0].traces.single.at(n * 1.0, [r]),
      ];
      final all = [for (var n = 0; n < 20; n++) _sum((i) => n + i < 24 ? y[n + i] * i : 0, 0, 4)];
      expect(all.indexOf(all.reduce(max)), 9);
      expect(graphs[1].traces.single.at(9, [r]), closeTo(all[9], 1e-9));
    }
    final auto = [for (var n = 0; n < 100; n++) graphs[4].traces.single.at(n * 1.0, const [])];
    expect(auto.first, closeTo(1, 1e-9));
    expect(
      [
        for (var n = 1; n < 99; n++)
          if (auto[n] > auto[n - 1] && auto[n] > auto[n + 1]) n,
      ],
      [10, 22, 32, 49, 59, 70, 81, 89, 98],
    );
  });

  test('chapter ו', () {
    formula('cos2-open', (t) => c(pow(cos(3 * pi * t), 2)), of: 't');
    value('cos2-freq', c(freqs((t) => pow(cos(5 * pi * t), 2) * 1.0, 2).single), unit: 'הרץ');
    value('cos2-dc', mean((t) => 6 * pow(cos(t), 2) - 1, 2 * pi));
    value('cos2-amp', c(line((t) => 4.0 * pow(cos(1.2 * pi * t), 2), 1.2, 5).abs));
    value('sin2-phase', c(line((t) => pow(sin(pi * t), 2) * 1.0, 1, 1).angle));

    value('pow-2j-cubed', c(1) / c(0, 2).pow(c(3)));
    formula('pow-pair', (t) => c(0, .5) * e(2 * pi * t) - c(0, .5) * e(-2 * pi * t), of: 't');
    value('pow-cos3', line((t) => pow(cos(2 * pi * t), 3) * 1.0, 3, 1));
    words('pow-freqs', '1 ו-3 הרץ');
    expect(freqs((t) => pow(sin(2 * pi * t), 3) * 1.0, 1), [1, 3]);
    value('pow-wrap', c(e(7 * pi / 4).angle));
    value(
      'pow-merge',
      c(line((t) => 3 * cos(2 * pi * t) + 4 * cos(2 * pi * t - pi / 2), 1, 1).abs),
    );

    words('prod-freqs', '3 ו-7 הרץ');
    expect(freqs((t) => cos(10 * pi * t) * cos(4 * pi * t), 1), [3, 7]);
    words('prod-dc', 'רק כשהתדרים שלהם שווים');
    value('prod-sin-phase', c(line((t) => sin(2 * pi * t + 3 * pi / 4), 1, 1).angle));
    formula('prod-neg-freq', (t) => c(cos(-6 * pi * t + pi / 3)), of: 't');
    formula('prod-expand', (t) => c(2 * sin(3 * pi * t) * cos(pi * t)), of: 't');
    double exam25(double t) => sin(pi * t + pi / 4) * cos(pi * t / 4 - pi / 2);
    value('prod-top-f', c(freqs(exam25, 8).last), unit: 'הרץ');

    _only('fs-triple', (o) {
      final all = [
        for (final m in RegExp(r'\((-?\d+),(\d+),([^)]*)\)').allMatches(o))
          [for (var i = 1; i < 4; i++) texValue(m[i]!).re],
      ];
      return all.every((w) => w[0] > 0) &&
          sameWave(
            (t) => 4 - 3 * cos(6 * pi * t),
            (t) => all.fold(0, (s, w) => s + w[0] * cos(2 * pi * w[1] * t + w[2])),
          );
    });
    words('fs-unique', 'לא, הפיתוח יחיד');
    words('fs-which', r'$\tan(t)$');
    // ∫ of the square wave times cos(2πkt), over the half period where it is 1.
    double square(int k) => 4 * sin(pi * k / 2) / (2 * pi * k);
    value('fs-square-amp', c(square(3).abs()));
    value('fs-square-even', c(square(2)));

    value('series-jump', c((5 + 1) / 2));
    words('series-gibbs', 'נצמד לקפיצה, באותו גובה בערך');
    words('series-finite', 'לא, סכום סופי של קוסינוסים הוא רציף');
    words('series-infinite', 'לא, למשל המשולש רציף');
    value('series-leibniz', c(atan(1)));
    value('series-saw-zero', c((pi / 2 - pi / 2) / 2));

    value('dc-triangle', c(4 * 6 / 2 / 4));
    value('dc-duty', mean((t) => t < 0.25 ? 5 : 1, 1));
    value('dc-frac', c(1 / 2));
    value('dc-cos2', mean((t) => 3 + 2.0 * pow(cos(7 * t), 2), 2 * pi));
    words('clip-fix', 'מחסירים 1');
    words('dc-anywhere', 'לא משתנה');

    double gcdOf(List<num> all) =>
        all.map((v) => (v * 840).round()).reduce((p, q) => p.gcd(q)) / 840;
    value('gcd-frac', c(gcdOf([3 / 4, 1 / 2])));
    value('period-two', c(1 / gcdOf([0.4, 0.6])), unit: 'שניות');
    words('period-irr', r'$\cos(2\pi t)+\cos(3t)$');
    value('period-exam', c(1 / gcdOf([1.2, 3])));
    value('period-three', c(1 / gcdOf([2, 3, 4.5])), unit: 'שניות');
    words('period-phase', 'לא משתנה');

    value('coef-half', mean((t) => pow(cos(2 * pi * t), 2) * 1.0, 1));
    value('coef-ortho', mean((t) => cos(2 * pi * t) * cos(6 * pi * t), 1));
    words('coef-odd', r'$a_0$ וכל $A_k$');
    value('coef-saw', c(1 / 4));
    value('coef-saw-phase', c(line((t) => sin(2 * pi * 4 * t) / 4, 4, 1).angle));
    value('coef-pair', c(line((t) => 5 * cos(2 * pi * t) + 12 * sin(2 * pi * t), 1, 1).abs));

    // The worked examples, each against the signal it expands.
    for (final (x, y) in <(Wave, Wave)>[
      (
        (t) => pow(sin(2 * pi * t), 3) + pow(cos(3 * pi * t), 2) * 1.0,
        (t) =>
            1 / 2 + 3 / 4 * cos(2 * pi * t - pi / 2) + sqrt(5) / 4 * cos(6 * pi * t + atan(1 / 2)),
      ),
      (
        (t) => pow(cos(pi * t / 2 + pi / 3), 5) * 1.0,
        (t) =>
            0.625 * cos(pi * t / 2 + pi / 3) +
            0.3125 * cos(3 * pi * t / 2 + pi) +
            0.0625 * cos(5 * pi * t / 2 - pi / 3),
      ),
      (
        (t) => sin(pi * t) + pow(cos(pi * t / 2), 2),
        (t) => 1 / 2 + sqrt(5) / 2 * cos(pi * t - atan(2)),
      ),
      (
        (t) => sin(pi * t) * pow(cos(pi * t / 2), 2),
        (t) => cos(pi * t - pi / 2) / 2 + cos(2 * pi * t - pi / 2) / 4,
      ),
      (exam25, (t) => cos(3 * pi / 4 * t + pi / 4) / 2 + cos(5 * pi / 4 * t - 3 * pi / 4) / 2),
      (
        (t) => 4 * pow(cos(1.2 * pi * t), 2) + 2 * pow(cos(3 * pi * t), 2) - 3.0,
        (t) => 2 * cos(2.4 * pi * t) + cos(6 * pi * t),
      ),
    ]) {
      expect(sameWave(x, y), isTrue);
    }
    // Lecture 16's second signal really repeats after 12√2, and not after 6√2/π.
    double three(double t) =>
        sin(5 * pi * t / (3 * sqrt2)) -
        cos(3 * sqrt2 * pi * t / 4) +
        3 * cos(2 * pi * t / (3 * sqrt(8)) + 1);
    expect(sameWave(three, (t) => three(t + 12 * sqrt2)), isTrue);
    expect(sameWave(three, (t) => three(t + 6 * sqrt2 / pi)), isFalse);
    // The sawtooth's coefficients.
    for (var n = 1; n < 6; n++) {
      const steps = 200000;
      var b = 0.0;
      for (var i = 0; i < steps; i++) {
        final t = (i + 0.5) * 2 * pi / steps;
        b += (pi - t) / 2 * sin(n * t) * 2 / steps;
      }
      expect(b, closeTo(1 / n, 1e-6));
    }
  });

  test('chapter ז', () {
    final r3 = sqrt(3);
    value('dft-f0', dft([2, -1, 4, 3], 0));
    value('dft-root2', e(-2 * pi * 2 / 8));
    value('dft-root6', e(-2 * pi * 6 / 8));
    words('dft-fft-what', 'אותן תוצאות, פחות פעולות');
    value('dft-extend', c([1, 2, 3][7 % 3]));
    words('dft-meaning', r'אין בו רכיב בתדר של $k=5$');

    value('n4-f1', dft([2, 0, 1, -1], 1));
    value('n4-f2', dft([2, 0, 1, -1], 2));
    value('n4-f3', c(5, -2).conj);
    value('n4-arg', c(c(-2, 2).angle));
    words('n4-neg-mag', r'גודל 5 ופאזה $\pi$');
    expect([c(-5).abs, c(-5).angle], [5, pi]);
    value('n4-eight', dft([1, 2, 3, 4, 1, 2, 3, 4], 1));

    value('n3-root', e(-2 * pi / 3));
    value('n3-f1', dft([1, 1, 0], 1));
    value('n6-f3', dft([1, 2, 0, 0, 0, 1], 3));
    value('n6-mag1', c(dft([1, 1, 1, 1, 0, 0], 1).abs));
    value('n6-f5', dft([1, 1, 1, 1, 0, 0], 5));
    words('n6-pad', r'$k=2$');
    expect(dft([3, 1, 7, 0, 0, 0], 4).near(dft([3, 1, 7], 2)), isTrue);

    words('sh-mag', 'לא משתנה');
    value('sh-factor', e(-2 * pi * 2 / 8));
    value('per-wrap', dft([1, 1, 1, 1, 0, 0], 13));
    value('lin-mix', c(2) * c(1, 1) + c(3) * c(0, -2));
    List<int> four(String o) => [for (final m in _bare(o).split(',')) int.parse(m)];
    _only('sh-cyclic', (o) => '${four(o)}' == '${[for (var n = 0; n < 4; n++) (n - 1) % 4 + 1]}');
    value('sum-window', c(_sum((n) => [1, 2, 3, 4][n % 4], 5, 8)));

    value('sym-conj', c(2, -2).conj);
    value('sym-phase', c(c(1, r3).conj.angle));
    value('sym-pi', c(c(-1).conj.angle));
    value('sym-count', c(10 ~/ 2 + 1));
    value('sym-wide', whole(9, [c(3), c(r3, -1), c(2, -2), c(-1), c(1, r3)])[14 % 9]);
    _only('sym-f0', (o) => texValue(_bare(o)).im != 0);
    words('sym-even', 'כל הערכים ממשיים');
    expect(
      [
        for (var k = 0; k < 4; k++) dft([3, 1, 0, 1], k).re.round(),
      ],
      [5, 3, 1, 3],
    );

    double energy(List<num> x) =>
        [for (var k = 0; k < x.length; k++) pow(dft(x, k).abs, 2) * 1.0].reduce((a, b) => a + b);
    value('pv-energy', c(energy([1, 0, -1, 2])));
    value('pv-missing', c(sqrt(4 * 12 - 36 - 4 - 4)));
    value('const-f0', dft(List.filled(8, 5), 0));
    value('const-f3', dft(List.filled(8, 5), 3));
    value('impulse-dft', c(dft([1, 0, 0, 0, 0, 0, 0, 0], 5).abs));
    final pulse = [for (var n = 0; n < 12; n++) n < 4 ? 1 : 0];
    value(
      'pulse-zero',
      c([for (var k = 1; k < 12; k++) k].firstWhere((k) => dft(pulse, k).abs < 1e-9)),
    );

    words('idft-diff', 'בסימן שבחזקה ובחלוקה ב-N');
    value('idft-x0', idft([c(6), c(1, 2), c(0), c(1, -2)], 0));
    value('idft-x1', idft([c(4), c(-2, 2), c(4), c(-2, -2)], 1));
    _only('idft-flat', (o) {
      final x = four(o);
      return [for (var k = 0; k < 6; k++) dft(x, k).near(c(6))].every((same) => same);
    });
    value('idft-dc', c(3 / 9));
    value('idft-pair', idft([c(0), c(0, 2), c(0), c(0, -2)], 1));

    value('cs-dc', c(10 / 4));
    value('cs-amp', c(2 * c(-2, 2).abs / 4));
    formula('cs-half', (n) => idft([c(0), c(0), c(0), c(-12), c(0), c(0)], n.round()));
    value('cs-freq', c(2 / 6));
    value('cs-count', c((9 - 1) / 2));
    value('cs-back', dft([for (var n = 0; n < 5; n++) 2 + 3 * cos(2 * pi * n / 5 + pi / 4)], 1));

    // What the cards print.
    void prints(List<num> x, List<C> want) {
      for (final (k, v) in want.indexed) {
        expect(dft(x, k).near(v), isTrue, reason: 'F[$k] of $x: ${dft(x, k)}');
      }
    }

    prints([1, 2, 3, 4], [c(10), c(-2, 2), c(-2), c(-2, -2)]);
    prints([1, -1, 3, 1], [c(4), c(-2, 2), c(4), c(-2, -2)]);
    prints([1, 2, 3], [c(6), c(-3 / 2, r3 / 2), c(-3 / 2, -r3 / 2)]);
    prints([3, 1, 2], [c(6), c(3 / 2, r3 / 2)]);
    prints([1, 1, 1, 1, 0, 0], [c(4), c(0, -r3), c(1), c(0), c(1), c(0, r3)]);
    prints([1, 2, 3, 0, 0, 0], [c(6), c(1 / 2, -5 * r3 / 2), c(-3 / 2, r3 / 2), c(2)]);
    prints([1, 2, -1], [c(2), c(1 / 2, -3 * r3 / 2)]);
    prints([0, 1, 1, 1, 1, 0], [c(4), C.polar(r3, -5 * pi / 6), C.polar(1, -2 * pi / 3), c(0)]);
    for (var k = 1; k < 6; k++) {
      final closed = c(0, -1).pow(c(k)) * c(sin(2 * pi * k / 3) / sin(pi * k / 6));
      expect(dft([1, 1, 1, 1, 0, 0], k).near(closed), isTrue);
      expect(
        dft(
          pulse,
          k,
        ).near(C.polar(1, -pi * 3 * k / 12) * c(sin(pi * k * 4 / 12) / sin(pi * k / 12))),
        isTrue,
      );
    }
    final exam26 = whole(4, [c(8), c(3, 1), c(2)]);
    expect([for (var n = 0; n < 4; n++) idft(exam26, n).re.round()], [4, 1, 1, 2]);
    final sheet = whole(9, [c(3), c(r3, -1), c(2, -2), c(-1), c(1, r3)]);
    expect(idft(sheet, 0).near(c((7 + 2 * r3) / 9)), isTrue);
    expect(idft(sheet, 3).near(c((-5 - 2 * r3) / 9)), isTrue);
    final exam25 = whole(9, [c(r3, -1), c(1, r3), c(-1), c(2, -2), c(3)]);
    expect(idft(exam25, 0).near(c((10 + r3) / 9, -1 / 9)), isTrue);
    expect(idft(exam25, 3).near(c((r3 - 2) / 9, -1 / 9)), isTrue);
    for (var n = 0; n < 6; n++) {
      num at(List<num> x) => x[n % x.length];
      expect(
        2 / 3 + cos(2 * pi * n / 6 - pi / 2) / r3 + cos(2 * pi * n / 3) / 3,
        closeTo(at([1, 1, 1, 1, 0, 0]), 1e-9),
      );
      expect(
        2 / 3 + 2 * sqrt(7) / 3 * cos(2 * pi * n / 3 - atan(3 * r3)),
        closeTo(at([1, 2, -1]), 1e-9),
      );
      expect(
        1 + sqrt2 * cos(pi * n / 2 + 3 * pi / 4) + cos(pi * n),
        closeTo(at([1, -1, 3, 1]), 1e-9),
      );
    }
  });

  test('chapter ח', () {
    // The course's spectrum from the definition: (2/N)·F[k] at k/L.
    C at(Wave x, double L, int n, int k) =>
        dft([for (var i = 0; i < n; i++) x(i * L / n)], k) * c(2 / n);
    int peak(Wave x, double L, int n) {
      final a = [for (var k = 0; k <= n ~/ 2; k++) at(x, L, n, k).abs];
      return a.indexOf(a.reduce(max));
    }

    bool clean(Wave x, double L, int n) =>
        [
          for (var k = 0; k <= n ~/ 2; k++)
            if (at(x, L, n, k).abs > 1e-6) k,
        ].length ==
        1;
    Wave cosine(double f, [double a = 1, double p = 0]) =>
        (t) => a * cos(2 * pi * f * t + p);

    value('bin-k', c(peak(cosine(3), 2, 20)));
    value('bin-f', c(10 / 4), unit: 'Hz');
    expect(peak(cosine(2.5), 4, 64), 10);
    value('bin-height', c((at(cosine(2, 3), 1, 20, 2) * c(20 / 2)).abs));
    value('bin-phase', c(at(cosine(2, 1, -pi / 4), 1, 12, 2).angle));
    value('bin-minn', c([for (var n = 1; n < 40; n++) n].firstWhere((n) => n / 2 > 2 * 3)));
    value('bin-mirror', at(cosine(3, 0.5, pi / 3), 1, 10, 7) * c(5));

    value('sp-amp', c(at(cosine(5, 3, pi / 6), 1, 40, 5).abs));
    value('sp-dc', at((t) => 2 + cos(2 * pi * t), 1, 10, 0));
    value('sp-dc-back', c(3 / 2));
    _only('sp-from-f', (o) {
      final f = [
        for (var n = 0; n < 50; n++) texValue(_bare(o), vars: {'t': c(n * 2 / 50)}).re,
      ];
      return dft(f, 4).near(c(0, -25));
    });
    value('sp-end', c((50 / 2) / 2), unit: 'Hz');
    _only('sp-read', (o) {
      double x(double t) => texValue(_bare(o), vars: {'t': c(t)}).re;
      return at(x, 2, 20, 0).near(c(1)) && at(x, 2, 20, 2).near(c(0, -0.75));
    });

    // Both frequencies on the axis, and below half the rate.
    bool fits(List<double> f, num L, [num n = 1e9]) =>
        f.every((f) => (f * L - (f * L).round()).abs() < 1e-9) && 2 * f.last * L < n;
    _only('nl-l', (o) => !fits([2, 3], double.parse(o)));
    value('nl-minn', c([for (var n = 1; n < 99; n++) n].firstWhere((n) => fits([2, 3], 4, n))));
    value(
      'nl-maxl',
      c([for (var l = 1; l < 99; l++) l].lastWhere((l) => fits([0.5, 0.75], l, 40))),
    );
    words('nl-step', r'$L=10$');
    words('nl-band', r'$\cos^5(\pi t)$');
    expect(freqs((t) => pow(cos(pi * t), 5) * 1.0, 2), [0.5, 1.5, 2.5]);
    words('nl-double', 'צפוף פי 2, ונגמר בחצי מהתדר');

    _only('leak-when', (o) {
      final L = double.parse(RegExp(r',([\d.]+)\]').firstMatch(o)![1]!);
      return clean(cosine(2.5), L, 60);
    });
    value('leak-peak', c(peak(cosine(1.7), 2, 50) / 2), unit: 'Hz');
    words('leak-n', 'נשארת כמעט אותו דבר');
    for (var k = 0; k < 6; k++) {
      final few = at(cosine(1.5, 2), 1.5, 50, k).abs, many = at(cosine(1.5, 2), 1.5, 500, k).abs;
      expect(few, closeTo(many, 0.05));
    }
    words('leak-two', 'רק הגל של 3 Hz');
    expect([clean(cosine(1.2), 2.5, 60), clean(cosine(3), 2.5, 60)], [true, false]);
    _only('leak-axis', (o) => double.parse(o.split(' ').first) * 4 % 1 != 0);
    words('leak-what', 'בספקטרום מופיעים תדרים שלא נמצאים באות');

    words('why-seam', 'יש קפיצה בכל תפר');
    value('why-peak', c(peak(cosine(4.3), 1, 60)));
    C sumA(double fl, int k, int n) =>
        [for (var i = 0; i < n; i++) e(2 * pi * (fl - k) / n * i)].reduce((a, b) => a + b);
    value('why-zero', c(sumA(3, 5, 20).abs));
    value('why-half', c(sumA(0.5, 0, 3).abs));
    value('why-top', c(60 / 2 / 2), unit: 'Hz');
    double gap(double fl, int k) =>
        at(cosine(fl), 1, 400, k).angle - at(cosine(fl), 1, 400, k + 1).angle;
    _only('why-phase', (o) => (texValue(_bare(o)).re - gap(6.4, 6)).abs() < 0.3);

    double exam(double t) => 4 * pow(cos(1.2 * pi * t), 2) + 2 * pow(cos(3 * pi * t), 2) - 3.0;
    expect(sameWave(exam, (t) => 2 * cos(2.4 * pi * t) + cos(6 * pi * t)), isTrue);
    expect([clean(cosine(1.2), 5, 100), clean(cosine(3), 5, 100)], [true, true]);
    words('pick-five', 'שני קווים נקיים');
    expect([clean(cosine(1.5), 3, 100), clean(cosine(2), 3, 100)], [false, true]);
    words('pick-three', 'גבעה סביב 1.5 וקו נקי ב-2');
    words('pick-end', r'$L=10$');
    expect(100 / 2 / 10, 5);
    words('pick-height', 'קצת פחות מ-2');
    expect(peak(cosine(1.2, 2), 4, 100), 5);
    expect(at(cosine(1.2, 2), 4, 100, 5).abs, closeTo(1.87, 0.005));
    value('pick-zero', at(exam, 10, 100, 0));
    _only('pick-l', (o) {
      final L = double.parse(o);
      return clean(cosine(1), L, 60) && !clean(cosine(2.5), L, 60);
    });
    // The two pictures of the exam: (iii) for L = 4, (iv) for L = 10.
    expect([clean(cosine(1.2), 4, 100), clean(cosine(3), 4, 100)], [false, true]);
    expect([clean(cosine(1.2), 10, 100), clean(cosine(3), 10, 100)], [true, true]);

    double w(int n, int size) => 0.54 - 0.46 * cos(2 * pi * n / (size - 1));
    value('win-edge', c(w(0, 100)));
    value('win-middle', c(w(50, 101)));
    words('win-reason', 'הוא מקטין את הקפיצה בתפר של ההמשכה המחזורית');
    words('win-cost', 'הוא מתרחב לשלושה קווים והשיא יורד');
    words('win-long', r'הקפיצה בציר היא רק $\frac1{21}\ \mathrm{Hz}$');
    double seam(double L) => (cosine(1.5, 2)(L) - 2).abs();
    _only(
      'win-near',
      (o) => ['3.9', '3', '3.6', '1'].every((p) => seam(double.parse(o)) <= seam(double.parse(p))),
    );

    // The numbers in the worked examples.
    void near(num got, num want, [double by = 0.006]) => expect(got, closeTo(want, by));
    final wave = cosine(1.5, 2);
    for (final (k, a) in [(1, 0.42), (2, 1.83), (3, 0.58), (4, 0.25)]) {
      near(at(wave, 1.5, 50, k).abs, a);
    }
    near(at(wave, 1.5, 50, 2).angle, 0.71);
    near(at(wave, 1.5, 50, 3).angle, -2.16);
    near(at(wave, 3, 50, 4).abs, 1.21);
    near(at(wave, 3, 50, 5).abs, 1.33);
    near(at(wave, 3.9, 70, 6).abs, 1.92);
    near(6 / 3.9, 1.54);
    near(at(wave, 3.9, 70, 5).abs, 0.34);
    near(at(wave, 3.9, 70, 7).abs, 0.25);
    near(at(wave, 21, 200, 31).abs, 1.27, 0.015);
    near(at(wave, 21, 200, 32).abs, 1.27, 0.015);
    C hammed(int k) =>
        dft([for (var n = 0; n < 100; n++) w(n, 100) * wave(n * 2 / 100)], k) * c(2 / 100);
    near(hammed(3).abs, 1.07);
    near(hammed(2).abs, 0.46);
    near(hammed(4).abs, 0.46);
    double third(double t) => pow(sin(2 * pi * t), 3) + pow(cos(3 * pi * t), 2) * 1.0;
    expect(at(third, 2, 50, 0).near(c(1)), isTrue);
    expect(at(third, 2, 50, 2).near(c(0, -0.75)), isTrue);
    near(at(third, 2, 50, 6).abs, 0.56);
    near(at(third, 2, 50, 6).angle, 0.46);
    double exam25(double t) => sin(pi * t + pi / 4) * cos(pi * t / 4 - pi / 2);
    expect(at(exam25, 16, 24, 6).near(e(pi / 4) * c(0.5)), isTrue);
    expect(at(exam25, 16, 24, 10).near(e(-3 * pi / 4) * c(0.5)), isTrue);
    expect([for (var l = 1; l < 99; l++) l].lastWhere((l) => fits([3 / 8, 5 / 8], l, 24)), 16);
    expect(peak(exam25, 24, 24), 9);
  });

  test('chapter ט', () {
    // A system as code: the whole input goes in, one value comes out.
    num noise(int n) => sin(n * 12.9898) * 2;
    num noise2(int n) => cos(n * 7.233 + 1) * 2;
    num delta(int n) => n == 0 ? 1 : 0;
    num step(int n) => n >= 0 ? 1 : 0;
    const from = -8, to = 9;
    bool same(num Function(int) a, num Function(int) b) =>
        [for (var n = from; n < to; n++) (a(n) - b(n)).abs() < 1e-9].every((ok) => ok);
    bool linear(System s) => same(
      (n) => s((k) => 3 * noise(k) - 5 * noise2(k), n),
      (n) => 3 * s(noise, n) - 5 * s(noise2, n),
    );
    bool invariant(System s) => [
      for (final k in [-3, 1, 2]) same((n) => s((m) => noise(m - k), n), (n) => s(noise, n - k)),
    ].every((ok) => ok);
    // Changing only the future must not change the output.
    bool causal(System s) => [
      for (var n = from; n < to; n++)
        (s(noise, n) - s((k) => k > n ? noise2(k) : noise(k), n)).abs() < 1e-9,
    ].every((ok) => ok);
    bool stable(System s) => [
      for (final n in [-900, 900]) s((_) => 1, n).abs(),
    ].every((v) => v < 99);
    System sys(String tex) {
      final t = _bare(tex);
      return (x, n) => texValue(
        t.replaceAll('x^2[n]', '(x[n])^2').replaceAll('{-}', '-'),
        vars: {'n': c(n)},
        fns: {'x': (m) => c(x(m.round()))},
      ).re;
    }

    Sig response(System s) => Sig([for (var n = -5; n < 9; n++) s(delta, n)], -5).trimmed;

    value('sys-min', c(min(1, 5)));
    _only('sys-zero', (o) => sys(o)((_) => 0, 3) != 0);
    value('sys-square', c(sys(r'$x^2[n]$')((k) => 2 * noise(k), 3) / sys(r'$x^2[n]$')(noise, 3)));
    value('sys-combine', c(3 * 2 - 2 * -1));
    value('sys-past', c(_sum((k) => pow(2.0, 3 - k), 0, 60)));
    words('sys-converse', r'לא בהכרח, למשל $x^2[n]$');
    expect(linear(sys(r'$x^2[n]$')), isFalse);

    _only('ti-which', (o) => linear(sys(o)) && invariant(sys(o)));
    // Delay first: x[−n] of the input x[n−3].
    _only(
      'ti-reverse',
      (o) =>
          same(sys(o.replaceAll('k', '3')).bind(noise), sys(r'$x[-n]$').bind((m) => noise(m - 3))),
    );
    value('ti-use', c(const Sig([1, 2], 3)[4]));
    value('ti-gain', c(sys(r'$n\,x[n]$')((m) => delta(m - 2), 2)));
    final twice = sys(r'$x[2n]$'), squared = sys(r'$x^2[n]$');
    expect([linear(twice), invariant(twice)], [true, false]);
    words('ti-double', 'ליניארית, לא קבועה בזמן');
    expect([linear(squared), invariant(squared)], [false, true]);
    words('ti-square', 'קבועה בזמן, לא ליניארית');

    _only('ca-which', (o) => !causal(sys(o)));
    expect(causal(twice), isFalse);
    words('ca-double', r'לא, כי $S(x)[1]=x[2]$');
    value('st-bound', c((3 + 4) * 2));
    expect(sys(r'$3x[n]-4x[n-1]$')((k) => k.isEven ? 2 : -2, 4), 14);
    _only('st-which', (o) => !stable(sys(o)));
    words('st-refute', 'קלט חסום אחד שהפלט שלו לא חסום');
    value('st-sum', c(_sum((k) => step(9 - k), 0, 50)));

    seq('ir-read', response(sys(r'$x[n]-4x[n-2]$')));
    seq('ir-future', response(sys(r'$x[n+1]-x[n]$')));
    seq('ir-apply', conv(const Sig([1, 2]), const Sig([3, 0, 1])));
    value('ir-step', c(_sum((k) => pow(0.5, k), 0, 2)));
    num stairs(int n) => n < 0 ? 0 : (n == 0 ? 1 : 3);
    seq('ir-from-step', Sig([for (var n = 0; n < 5; n++) stairs(n) - stairs(n - 1)]).trimmed);
    words('ir-square', 'לא, כי המערכת לא ליניארית');

    _only('pr-causal', (o) => texSeq(_bare(o))!.trimmed.start >= 0);
    value('pr-sum', c(_sum((k) => pow(1 / 3, k), 0, 60)));
    value('pr-negative', c(_sum((k) => pow(-0.5, k).abs(), 0, 60)));
    words('pr-step', 'סיבתית ולא יציבה');
    words('pr-fir', 'יציבה ולא סיבתית');
    value('pr-delay', c(-const Sig([3, -2, 1, 5], -2).start));

    seq('sc-series', conv(const Sig([1, 1]), const Sig([1, -1])).trimmed);
    seq('sc-parallel', combine(1, const Sig([1, 2]), 1, const Sig([3, 0, 1])));
    seq('sc-gain', combine(2, const Sig([1, 1]), -1, const Sig([1, -1])));
    words('sc-diagram', r'$(\Delta_S+\Delta_T)*\Delta_R$');
    final wide = conv(const Sig([1, 1, 1]), const Sig([1, 1, 1, 1, 1], -1));
    words('sc-range', '\$[${wide.start},${wide.start + wide.v.length - 1}]\$');
    words('sc-order', r'$S$');

    _only('ms-length', (o) => 2 * int.parse(o) - 1 == 7);
    _only('ms-first', (o) {
      final a = texSeq(_bare(o))!;
      return a[0] < 0 && conv(a, a).v.join(',') == '4.0,-12.0,9.0';
    });
    _only('ms-divide', (o) {
      final a = conv(texSeq(_bare(o))!, const Sig([1, 1])).trimmed;
      return a.v.join(',') == '1.0,3.0,2.0' && a.start == 0;
    });
    words('ms-equation', r'$\Delta_R-\Delta_T$');
    value('ms-step', c(_sum((k) => const Sig([-1, 1, 2])[k], -9, 5)));
    _only('ms-edge', (o) => 2 * texValue(_bare(o)).re == -4);

    // y[n] = a·y[n−1] + x[n], switched on from n = 0.
    num loop(num a, num Function(int) x, int n) {
      num y = 0;
      for (var i = 0; i <= n; i++) {
        y = a * y + x(i);
      }
      return y;
    }

    value('rc-next', c(6 / 2 + 1));
    _only('rc-impulse', (o) {
      final t = _bare(o);
      return [
        for (var n = -3; n < 6; n++)
          texValue(t, vars: {'n': c(n)}, fns: {'u': u, r'\delta': d}).near(c(loop(3, delta, n))),
      ].every((ok) => ok);
    });
    value('rc-limit', c(loop(0.5, step, 60)));
    _only(
      'rc-induction',
      (o) => texValue(_bare(o), vars: {'n': c(4)}).near(c((2 - 1 / 16) / 2 + 1)),
    );
    value('rc-delayed', c(loop(0.5, (n) => delta(n - 3), 5)));
    words('rc-fir', 'כי הפלט חוזר פנימה, ותגובת ההלם לא נגמרת');

    // The worked examples. First the table of four systems.
    for (final (t, lin, inv, cau, sta) in [
      (r'2x[n]+3x[n-1]', true, true, true, true),
      (r'(n+1)\,x[n]', true, false, true, false),
      (r'5x[n]-2x[n+1]', true, true, false, true),
      (r'n\,x[n]', true, false, true, false),
      (r'x[-n]', true, false, false, true),
      (r'3x[n]+1', false, true, true, true),
    ]) {
      final s = sys('\$$t\$');
      expect([linear(s), invariant(s), causal(s), stable(s)], [lin, inv, cau, sta], reason: t);
    }
    expect([for (var n = 0; n < 5; n++) loop(0.5, step, n)], [1, 1.5, 1.75, 1.875, 1.9375]);
    for (var n = 0; n < 12; n++) {
      expect(loop(0.5, step, n), closeTo(2 - pow(2.0, -n), 1e-12));
      expect(loop(0.5, delta, n), pow(2.0, -n));
      expect(
        loop(0.5, noise, n),
        closeTo(_sum((k) => pow(2.0, -k) * (n - k < 0 ? 0 : noise(n - k)), 0, 40), 1e-9),
      );
    }
    // The 2024 exam exactly as printed, with u[n−2].
    List<num> printed(num Function(int) x) {
      final y = <num>[];
      for (var n = 0; n < 5; n++) {
        y.add((n >= 2 ? y[n - 1] / 2 : 0) + x(n));
      }
      return y;
    }

    expect(printed(step), [1, 1, 1.5, 1.75, 1.875]);
    expect(printed(delta), [1, 0, 0, 0, 0]);
    // Lecture 21.
    final sum21 = combine(1, const Sig([1, -2]), 1, const Sig([0, 0, 1]));
    expect(sum21.v, [1, -2, 1]);
    final h = conv(sum21, const Sig([1, 1, 0, -1]));
    expect(
      [h.v, h.start],
      [
        [1, -1, -1, 0, 2, -1],
        0,
      ],
    );
    final out = conv(h, rect(-2, 1));
    expect(
      [out.v, out.start],
      [
        [1, 0, -1, -1, 0, 0, 1, 1, -1],
        -2,
      ],
    );
    // 2026 א: every causal three-sample answer with whole numbers, and only one is left.
    final found = [
      for (var a = -5; a < 0; a++)
        for (var b = -5; b <= 5; b++)
          for (var k = -5; k <= 5; k++)
            if (combine(
                  1,
                  conv(Sig([a, b, k]), Sig([a, b, k])),
                  1,
                  const Sig([0, 0, 2, -1]),
                ).v.toString() ==
                '[1, -2, -1, 3, 4]')
              [a, b, k],
    ];
    expect(found, [
      [-1, 1, 2],
    ]);
    // 2025 ב: on a grid of halves, exactly the two answers.
    final two = [
      for (var a = -6; a <= 6; a++)
        for (var b = -6; b <= 6; b++)
          for (var k = -6; k <= 6; k++)
            if (conv(
                  combine(2, Sig([a / 2, b / 2, k / 2], -1), -1, const Sig([1, -1])),
                  Sig([a / 2, b / 2, k / 2], -1),
                ).v.map((v) => v.toDouble()).toList().toString() ==
                '[2.0, 3.0, -2.0, -2.0, 1.0]')
              [a / 2, b / 2, k / 2],
    ];
    expect(two, [
      [-1, -0.5, 0.5],
      [1, 1, -1],
    ]);
  });

  test('chapter י', () {
    /// From the definition, apart from the app's own code.
    C H(Sig d, double f) =>
        [for (final (i, v) in d.v.indexed) c(v) * e(-2 * pi * f * (d.start + i))]
            .reduce((a, b) => a + b);
    num run(Sig d, num Function(int) x, int n) =>
        _sum((k) => d[k] * x(n - k), d.start, d.start + d.v.length);
    num Function(int) tone(double f, [num a = 1, num p = 0]) =>
        (n) => a * cos(2 * pi * f * n + p);
    bool same(num Function(int) a, num Function(int) b) =>
        [for (var n = -9; n < 14; n++) (a(n) - b(n)).abs() < 1e-9].every((ok) => ok);
    num Function(int) says(String o) =>
        (n) => texValue(_bare(o), vars: {'n': c(n)}).re;
    C at(String tex, double f) => texValue(_bare(tex), vars: {'f': c(f)});
    const grid = [0.03, 0.11, 0.2, 0.24, 0.26, 0.31, 0.35, 0.42, 0.49];
    void spectrum(String id, Sig d) => _only(id, (o) => grid.every((f) => at(o, f).near(H(d, f))));
    double angle(Sig d, double f) => H(d, f).angle;

    const mean = Sig([0.5, 0.5]), diff = Sig([0.5, -0.5]);
    const plus = Sig([0.5, 0, 0.5]), minus = Sig([0.5, 0, -0.5]);
    const ones = Sig([1, 1, 1]), third = Sig([1 / 3, 1 / 3, 1 / 3]);
    Sig delay(int k) => Sig(const [1], k);

    // Only frequency 0.2 can come out of 0.2: the others are some a·cos(0.4πn+φ).
    _only('cr-same', (o) {
      final y = says(o);
      final s = [for (var n = 0; n < 60; n++) c(y(n)) * e(-0.4 * pi * n)].reduce((a, b) => a + b);
      return !same(y, tone(0.2, s.abs / 30, s.abs < 1e-9 ? 0 : s.angle));
    });
    value('cr-delay', c(angle(delay(1), 1 / 4)));
    value('cr-wrap', c(angle(delay(3), 1 / 4)));
    words('cr-minus', r'$2$ ו-$\pi$');
    expect(H(const Sig([-2]), 0.2).near(c(-2)), isTrue);
    expect([c(-2).abs, c(-2).angle], [2, pi]);
    value('cr-kill', c(run(const Sig([1, 1]), tone(0.5), 3)));
    words('cr-why', 'כי אותות הם סכומים של קוסינוסים, והמערכת ליניארית');

    spectrum('hf-read', const Sig([1, 0, -1]));
    value('hf-zero', H(const Sig([1, 2, -1]), 0));
    value('hf-half', H(const Sig([1, 2, -1]), 0.5));
    _only(
      'hf-out',
      (o) => !o.contains('j') && same(says(o), tone(1 / 4, c(0, 2).abs, c(0, 2).angle)),
    );
    value('hf-phase', c(pi / 2 - pi / 3));
    value('hf-abs', c(c(3, -4).abs));

    // The frequency in [0, ½] whose samples are the same.
    void folds(String id, double f) => _only(id, (o) {
      final low = texValue(_bare(o)).re;
      return low <= 0.5 && same(tone(f), tone(low));
    });
    folds('fold-first', 7 / 4);
    folds('fold-omega', 1.3);
    _only('fold-phase', (o) => same(says(o), tone(5 / 6, 1, pi / 4)));
    value('dl-phase', c(angle(delay(2), 3 / 8)));
    double jump(Sig d) => [
      for (var f = 0.0005; f < 0.5; f += 0.001)
        if ((angle(d, f + 0.001) - angle(d, f)).abs() > 1) f,
    ].first;
    _only('dl-jump', (o) => (texValue(_bare(o)).re - jump(delay(3))).abs() < 0.002);
    words('dl-new', 'המערכת לא LTI');

    value('av-c', c(H(mean, 1 / 4).abs));
    value('av-theta', c(angle(mean, 1 / 3)));
    spectrum('av-factor', const Sig([1, 0, 0, 1]));
    value('av-negative', c((c(-0.2) * e(-0.8 * pi)).angle));
    _only('av-zero', (o) => H(ones, texValue(_bare(o)).re).abs < 1e-9);
    _only('av-out', (o) => same(says(o), (n) => run(mean, (k) => 4 + cos(pi * k), n)));

    String kind(Sig d) {
      final [a, b, z] = [
        for (final f in [0.0, 0.25, 0.5]) H(d, f).abs,
      ];
      if (a < b && z < b) return 'Band-Pass';
      if (a > b && z > b) return 'Band-Stop';
      return a > z ? 'Low-Pass' : 'High-Pass';
    }

    words('ft-type', 'Band-Pass');
    _only('ft-high', (o) => kind(texSeq(_bare(o))!) == 'High-Pass');
    value('ft-theta', c(angle(diff, 1 / 4)));
    value('ft-c', c(H(diff, 1 / 6).abs));
    value('ft-ends', c(H(const Sig([1, -3, 2]), 0.5).abs));
    words('ft-noise', 'Low-Pass');

    value('ex-amp', c(H(plus, 1 / 3).abs));
    value('ex-theta', c(angle(plus, 3 / 8)));
    words('ex-plus', kind(plus));
    words('ex-minus', kind(minus));
    value('ex-minus-theta', c(angle(minus, 1 / 8)));
    _only('ex-out', (o) => same(says(o), (n) => run(plus, (k) => 3 + cos(pi * k / 2), n)));
    double firstZero(Sig d) => [
      for (var i = 1; i <= 1200; i++)
        if (H(d, i / 2400).abs < 1e-9) i / 2400,
    ].first;
    value('ex-four', c(firstZero(const Sig([0.5, 0, 0, 0, 0.5]))));

    value('ma-cut', c(firstZero(Sig(List.filled(5, 1 / 5)))));
    value('ma-half', c(H(third, 0.5).abs));
    value('ma-series', c(0, 2) * c(1, -1));
    _only('ma-delta', (o) {
      final got = texSeq(_bare(o))!;
      return grid.every((f) => H(got, f).near(at(r'2+e^{-2\pi fj}-e^{-6\pi fj}', f)));
    });
    _only('ma-cos', (o) {
      final got = texSeq(_bare(o))!;
      return grid.every((f) => H(got, f).near(c(cos(2 * pi * f))));
    });
    value('ma-inverse', c(1) / c(0, 2));
    value('ma-omega', c(H(const Sig([0.5, 1, 0.5]), 1 / 4).abs));

    // Every response printed in the lessons, against the definition.
    for (final (d, tex) in [
      (const Sig([2, 0, 0, -1]), r'2-e^{-6\pi fj}'),
      (mean, r'\cos(\pi f)\,e^{-\pi fj}'),
      (ones, r'e^{-2\pi fj}(1+2\cos(2\pi f))'),
      (diff, r'j\sin(\pi f)\,e^{-\pi fj}'),
      (diff, r'\sin(\pi f)\,e^{\pi(\frac12-f)j}'),
      (plus, r'\cos(2\pi f)\,e^{-2\pi fj}'),
      (minus, r'j\sin(2\pi f)\,e^{-2\pi fj}'),
      (minus, r'\sin(2\pi f)\,e^{(\frac\pi2-2\pi f)j}'),
      (third, r'\tfrac13\cdot\frac{1-e^{-6\pi fj}}{1-e^{-2\pi fj}}'),
      (third, r'\tfrac13\cdot\frac{\sin(3\pi f)}{\sin(\pi f)}\,e^{-2\pi fj}'),
      (const Sig([-0.5, 1, 0.5], -1), r'1-j\sin(2\pi f)'),
      (const Sig([-0.5, 1, 0.5], -1), r'1-\tfrac12e^{2\pi fj}+\tfrac12e^{-2\pi fj}'),
      (const Sig([0.5, 1, 0.5]), r'(1+\cos(2\pi f))\,e^{-2\pi fj}'),
    ]) {
      for (final f in grid) {
        expect(at(tex, f).near(H(d, f)), isTrue, reason: '$tex at $f');
      }
    }
    for (final f in grid) {
      expect(
        H(
          Sig(List.filled(6, 1 / 6)),
          f,
        ).near(c(sin(6 * pi * f) / sin(pi * f) / 6) * e(-5 * pi * f)),
        isTrue,
      );
      // Amplitude and phase, piece by piece.
      final late = f > 0.25, past = f > 1 / 3;
      for (final (d, amp, turn) in [
        (delay(2), 1, (late ? 2 * pi : 0) - 4 * pi * f),
        (mean, cos(pi * f), -pi * f),
        (diff, sin(pi * f), pi / 2 - pi * f),
        (ones, (1 + 2 * cos(2 * pi * f)).abs(), (past ? pi : 0) - 2 * pi * f),
        (plus, cos(2 * pi * f).abs(), (late ? pi : 0) - 2 * pi * f),
        (minus, sin(2 * pi * f), pi / 2 - 2 * pi * f),
      ]) {
        expect(H(d, f).abs, closeTo(amp, 1e-9));
        expect(angle(d, f), closeTo(turn, 1e-9));
        expect(fourier(d, f).$1, closeTo(H(d, f).re, 1e-9)); // what the graphs draw
        expect(fourier(d, f).$2, closeTo(H(d, f).im, 1e-9));
      }
      expect(H(mean, f).pow(c(4)).abs, closeTo(pow(cos(pi * f), 4), 1e-9));
      // The theorem itself, on a noisy filter.
      const d = Sig([0.3, -1.2, 2, 0.7], -1);
      final r = H(d, f);
      expect(
        same((n) => run(d, tone(f, 1.7, 0.4), n), tone(f, 1.7 * r.abs, 0.4 + r.angle)),
        isTrue,
      );
    }

    // The worked examples.
    final ex = H(const Sig([2, 3]), 1 / 3);
    expect(ex.near(c(1 / 2, -3 * sqrt(3) / 2)), isTrue);
    expect(ex.abs, closeTo(sqrt(7), 1e-9));
    expect(ex.angle, closeTo(-atan(3 * sqrt(3)), 1e-9));
    expect(ex.angle, closeTo(-1.38, 0.005));
    expect(same((n) => run(delay(2), tone(1 / 3), n), tone(1 / 3, 1, 2 * pi / 3)), isTrue);
    final steps = [
      for (var n = 0; n < 8; n++) run(const Sig([1, 1]), tone(1 / 4), n).round(),
    ];
    expect(steps, [1, 1, -1, -1, 1, 1, -1, -1]);
    expect(
      same((n) => run(const Sig([1, 1]), tone(1 / 4), n), tone(1 / 4, sqrt2, -pi / 4)),
      isTrue,
    );
    final exam25 = H(const Sig([-0.5, 1, 0.5], -1), 1 / 4);
    expect(exam25.near(c(1, -1)), isTrue);
    expect([exam25.abs, exam25.angle], [closeTo(sqrt2, 1e-9), closeTo(-pi / 4, 1e-9)]);
    expect((c(1) / H(const Sig([0.5, 1, 0.5]), 1 / 8)).near(c(sqrt2 - 1, sqrt2 - 1)), isTrue);
    expect(same(tone(11 / 6), tone(1 / 6)), isTrue);
    expect(same((n) => pow(tone(0.13)(n), 2), (n) => 0.5 + 0.5 * tone(0.26)(n)), isTrue);
    expect([kind(mean), kind(diff), kind(third)], ['Low-Pass', 'High-Pass', 'Low-Pass']);
  });

  test('the drawings of the concepts', () {
    List<Sig> drawn(String id) => [for (final r in (termById(id).example as Stems).rows) r.sig];
    void same(Sig a, Sig b) {
      for (var n = -12; n < 20; n++) {
        expect(a[n], closeTo(b[n], 1e-9));
      }
    }

    same(drawn('triangle').single, conv(rect(0, 3), rect(-2, 1)));
    expect(termById('triangle').tex, contains(r'\{1,2,\underset{\uparrow}{3},4,3,2,1\}'));
    final [a, b, both] = drawn('convolution');
    same(both, conv(a, b));
    final [x, h, y] = drawn('lti');
    same(y, conv(x, h));
    final [rough, smooth] = drawn('moving-average');
    for (var n = 0; n < 12; n++) {
      expect(smooth[n], (rough[n] + rough[n - 1]) / 2);
    }
    final [e1, e2] = drawn('energy');
    expect(e2.v, [for (final v in e1.v) v * v]);
    expect(_sum((k) => e2[k], 0, 3), 7);
    same(drawn('impulse-response').last, const Sig([2, 3]));
    same(drawn('fir').single, const Sig([1, -2, 1]));
    final [short, long] = drawn('periodic-extension');
    for (var n = -3; n < 6; n++) {
      expect(long[n], short[n % 3]);
    }
    expect(drawn('causal-signal').single.v.take(3), everyElement(0));
    final d = drawn('duration').single;
    expect([d.start, d.end, d.v.length], [-3, 4, 8]);
  });

  /// Lesson 19's own questions are checked in content_test.dart.
  test('chapter יא', () {
    // The code itself, and what it prints, run in tool/check_code.py.
    words('py-list-add', r'$\texttt{[1, 2, 3, 4]}$');
    words('py-j', r'$\texttt{2-1j}$');
    words('py-cdot', r'$\texttt{np.sum(u*np.conj(v))}$');
    words('py-flip', r'$\texttt{([2,1,5],-5)}$');
    words('py-negative', r'$\texttt{-1}$');
    final out = conv(const Sig([1, 1], -2), const Sig([1, 3], 5));
    words('py-conv', '\$\\texttt{([${out.v.join(',')}],${out.start})}\$');
    value('py-fft0', dft([2, -1, 4, 3], 0));
    words('py-arange', r'$0,1,2,3$');
    value('py-krange', c(30 - (-29) + 1));
    words('py-wrap', '\$\\texttt{F[${-3 % 8}]}\$');
    value('py-angle', c(c(-2).angle));
    final train = [for (var n = 0; n < 120; n++) n < 12 ? 1 : 0];
    final zero = [for (var k = 1; k < 120; k++) k].firstWhere((k) => dft(train, k).abs < 1e-9);
    words('py-train', '\$k=$zero\$');
    // The sliders draw |F[k]| and its phase against k/N.
    final [size, turn] = [
      for (final card in lessonAt(67).cards.reversed.take(2).toList().reversed)
        card.blocks.whereType<Graph>().single.traces.single,
    ];
    for (var k = -59; k <= 60; k++) {
      final f = dft(train, k);
      expect(size.at(k / 120, [12, 120]), closeTo(f.abs, 1e-6));
      if (f.abs > 1e-6) expect(turn.at(k / 120, [12, 120]), closeTo(f.angle, 1e-6));
    }
  });

  test('no question was left out', () {
    final others = lessonAt(19).questions.map((q) => q.id).toSet()
      ..addAll(lessonAt(18).questions.map((q) => q.id));
    expect(_all.keys.toSet().difference(_checked).difference(others), isEmpty);
  });

  test('worked signals in the cards', () {
    const x1 = Sig([-1, -1, 2, 1], -1), x2 = Sig([1, 0, 1, 0, -2, 3], -3);
    expect(conv(x1, x2)[0], 4);
    // Assignment 2, question 3.
    const a = Sig([1, 2, 3, 0, 0, 2, 2]), b = Sig([-2, -2, 2, 2, 0, -2], -2);
    expect(combine(1, a, 1, b).v, [-2, -2, 3, 4, 3, -2, 0, 2, 2]);
    expect(combine(1, a, -2, b).v, [4, 4, -3, -2, 3, 4, 0, 2, 2]);
    expect([for (var n = -2; n < 7; n++) a[n] * b[n]], [0, 0, 2, 4, 0, 0, 0, 0, 0]);
    expect(conv(a, b).v, [-2, -6, -8, 0, 10, 0, -12, -6, 8, 4, -4, -4]);
    expect([a.sum, b.sum, conv(a, b).sum], [10, -2, -20]);
    // 2x₁−x₂ with the ceilings of lecture 4, and the cover that shows it.
    int mix(int n) => n == 0 ? 0 : 2 * (3 / n).ceil() - (6 / n).ceil();
    expect(
      [
        for (var n = -30; n <= 30; n++)
          if (mix(n) != 0) (n, mix(n)),
      ],
      [
        for (final n in [-6, -5, -4, -2, 2, for (var k = 6; k <= 30; k++) k]) (n, 1),
      ],
    );
    expect(lessonAt(13).cover!.v, [for (var n = -6; n <= 8; n++) mix(n)]);
    // Assignment 2, question 4.
    num ramp(int n) => (n - 4).abs() - n.abs();
    for (var n = -9; n < 12; n++) {
      expect(
        ramp(n),
        n <= 0
            ? 4
            : n >= 4
            ? -4
            : 4 - 2 * n,
      );
      expect(
        ramp(n) / 2 + 2 * u(n * 1.0).re,
        n < 0
            ? 2
            : n < 4
            ? 4 - n
            : 0,
      );
    }
    expect(conv(rect(0, 3), rect(-2, 1)).v, [1, 2, 3, 4, 3, 2, 1]);
    expect(conv(rect(0, 3), rect(-2, 1)).start, -2);
    // Lecture 5's two-sided exponentials, and assignment 2, question 6.
    for (var n = -4; n < 6; n++) {
      num x(int k) => k >= 0 ? pow(2.0, k) : pow(4.0, k);
      expect(
        _sum((k) => x(k) * pow(3.0, n - k), -200, 200),
        closeTo(6 * pow(3.0, n), 1e-6 * pow(3.0, n)),
      );
      expect(
        _sum((k) => pow(1 / 3, k) * pow(1 / 2, n - k), 0, 200),
        closeTo(3 * pow(1 / 2, n), 1e-9),
      );
      if (n < 0) continue;
      expect(
        _sum((k) => pow(1 / 3, k) * pow(1 / 2, n - k), 0, n),
        closeTo(3 * pow(1 / 2, n) - 2 * pow(1 / 3, n), 1e-9),
      );
    }
    const pair = Sig([1, 0, 0, 0, 0, 0, 1], -3);
    expect(conv(pair, pair).v, [1, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 1]);
  });

  test('the past papers', () {
    Part part(String key) => {
      for (final p in papers)
        for (final q in p.problems)
          for (final a in q.parts) p.key(q, a): a,
    }[key]!;
    List<StemRow> stems(String key) =>
        part(key).solution.whereType<Stems>().expand((s) => s.rows).toList();
    Dft shownDft(String key) => part(key).solution.whereType<Dft>().single;
    Trace trace(String key, [int i = 0]) =>
        part(key).solution.whereType<Graph>().elementAt(i).traces.single;
    // The words of a solution have to contain what was worked out here.
    void says(String key, String tex) =>
        expect(part(key).solution.map(plain).join('\n'), contains(tex), reason: key);
    void same(Sig s, num Function(int n) want) {
      for (var n = s.start; n <= s.end; n++) {
        expect(s[n], closeTo(want(n), 1e-9), reason: '$n');
      }
    }

    // 24b.1: run the recursion itself, as corrected and as printed.
    num run(num Function(int) x, int n, int on) =>
        n < -9 ? 0 : (n >= on ? run(x, n - 1, on) / 2 : 0) + x(n);
    num step(int n) => n >= 0 ? 1 : 0;
    num delta(int n) => n == 0 ? 1 : 0;
    same(stems('24b.1א').single.sig, (n) => run(step, n, 1));
    expect([for (var n = 0; n < 5; n++) run(step, n, 2)], [1, 1, 3 / 2, 7 / 4, 15 / 8]);
    for (var n = 0; n < 12; n++) {
      expect(run(step, n, 1), 2 - pow(2, -n));
      expect(trace('24b.1ג').at(n * 1.0, const []), run(delta, n, 1));
      num x(int n) => n >= 0 && n < 7 ? sin(n * 2.3) : 0;
      final sum = [for (var k = 0; k < 40; k++) pow(2, -k) * x(n - k)].reduce((a, b) => a + b);
      expect(run(x, n, 1), closeTo(sum, 1e-9));
      if (n > 0) expect(run(delta, n, 2), 0); // as printed, only an impulse comes out
    }

    // 24b.2, at every angle; then the answer to its last part.
    C h(double w) => c(0.5) + e(-w) + c(0.5) * e(-2 * w);
    same(stems('24b.2א').single.sig, (n) => {0: 0.5, 1: 1, 2: 0.5}[n] ?? 0);
    for (var w = -0.95; w < 1; w += 0.1) {
      expect(trace('24b.2ג').at(w, const []), closeTo(h(w * pi).abs, 1e-9));
      expect(trace('24b.2ד').at(w, const []), closeTo(h(w * pi).angle, 1e-9));
    }
    expect((c(1) / h(pi / 4)).near(c(sqrt2 - 1, sqrt2 - 1)), isTrue);
    says('24b.2ה', r'(\sqrt2-1)+(\sqrt2-1)j');

    // 24b.3: the coefficients of the drawing, and the sum at π/2.
    double saw(double t) {
      final s = t % (2 * pi);
      return s == 0 ? 0 : (pi - s) / 2;
    }

    for (var n = 1; n < 6; n++) {
      // −j/n: a sine of height 1/n.
      expect(line(saw, n / (2 * pi), 2 * pi).near(c(0, -1 / n), 1e-3), isTrue);
    }
    final leibniz = [for (var i = 0; i < 100000; i++) (i.isEven ? 1 : -1) / (2 * i + 1)];
    expect(leibniz.reduce((a, b) => a + b), closeTo(pi / 4, 1e-4));

    // 25a.1
    double wave(double t) => sin(pi * t + pi / 4) * cos(pi * t / 4 - pi / 2);
    expect(freqs(wave, 8), [3 / 8, 5 / 8]);
    expect(line(wave, 3 / 8, 8).near(C.polar(0.5, pi / 4)), isTrue);
    expect(line(wave, 5 / 8, 8).near(C.polar(0.5, -3 * pi / 4)), isTrue);
    // How many lines a sampled signal lights up, up to half the sampling rate.
    Set<int> lit(Wave x, int samples, double length) => {
      for (var k = 0; k <= samples / 2; k++)
        if (dft([for (var n = 0; n < samples; n++) x(n * length / samples)], k).abs > 1e-6) k,
    };
    bool clean(Wave x, List<double> fs, int samples, double length) {
      final want = {for (final f in fs) f * length};
      final got = lit(x, samples, length);
      return got.length == want.length && got.every((k) => want.any((w) => (w - k).abs() < 1e-9));
    }

    final lengths = [for (var m = 1; m <= 400; m++) m / 4];
    expect(lengths.where((l) => clean(wave, [3 / 8, 5 / 8], 24, l)), [8, 16]);
    for (var k = 0; k <= 12; k++) {
      final f = dft([for (var n = 0; n < 24; n++) wave(n * 16 / 24)], k) * c(2 / 24);
      expect(trace('25a.1ד').at(k / 16, const []), closeTo(f.abs, 1e-9));
      if (f.abs > 1e-6) expect(trace('25a.1ד', 1).at(k / 16, const []), closeTo(f.angle, 1e-9));
    }

    // Every drawn DFT, and every sum of cosines, against the definition.
    void drawn(String key, List<C> want) {
      final b = shownDft(key);
      for (var k = b.from; k <= b.to; k++) {
        final (re, im) = b[k];
        expect(c(re, im).near(want[k % want.length]), isTrue, reason: '$key, $k');
      }
    }

    void cosines(String key, List<num> x) {
      final tex = RegExp(r'x\[n\]=(1\+|\\tfrac23\+)[^$]*')
          .firstMatch(
            part(key).solution.whereType<Steps>().single.steps.map((s) => s.tex).join('\$'),
          )![0]!
          .substring(5);
      for (var n = -6; n < 12; n++) {
        expect(
          texValue(tex, vars: {'n': c(n)}).near(c(x[n % x.length])),
          isTrue,
          reason: '$key $n',
        );
      }
    }

    for (final (key, x) in [
      ('25a.2', [1, -1, 3, 1]),
      ('26b.2', [1, 1, 1, 1, 0, 0]),
    ]) {
      drawn('$keyא', [for (var k = 0; k < x.length; k++) dft(x, k)]);
      cosines('$keyב', x);
    }

    // 25a.3: from its impulse response back to what was given.
    final s3 = stems('25a.3ג').single.sig;
    for (var f = -0.5; f <= 0.5; f += 0.07) {
      final back = [for (var k = s3.start; k <= s3.end; k++) c(s3[k]) * e(-2 * pi * f * k)]
          .reduce((a, b) => a + b);
      expect(back.near(c(1, -sin(2 * pi * f))), isTrue);
    }
    for (var n = -5; n < 9; n++) {
      double x(int n) => cos(pi / 2 * n);
      final out = [for (var k = -3; k <= 3; k++) s3[k] * x(n - k)].reduce((a, b) => a + b);
      expect(out, closeTo(sqrt2 * cos(pi / 2 * n - pi / 4), 1e-9));
    }

    // 25b.1: all the solutions there are, found by trying, are the two shown.
    const r25 = Sig([2, 3, -2, -2, 1], -2);
    List<num> miss(List<num> s) {
      final all = Sig([for (final v in s) v.toDouble()], -1);
      final inner = Sig([
        for (var n = -1; n <= 1; n++) 2 * all[n] - const Sig([1, -1])[n],
      ], -1);
      final got = conv(all, inner);
      return [for (var n = -2; n <= 2; n++) got[n] - r25[n]];
    }

    final found = [
      for (var a = -16; a <= 16; a++)
        for (var b = -16; b <= 16; b++)
          for (var g = -16; g <= 16; g++)
            if (miss([a / 4, b / 4, g / 4]).every((m) => m == 0)) [a / 4, b / 4, g / 4],
    ];
    expect(found, [
      [-1, -0.5, 0.5],
      [1, 1, -1],
    ]);
    expect(stems('25b.1ב').map((r) => r.sig.trimmed.v), unorderedEquals(found));

    // The filters: height, angle and kind.
    for (final (key, sign) in [('25b.2', 1), ('26a.2', 1), ('26b.3', -1)]) {
      C at(double f) => c(0.5) + c(0.5 * sign) * e(-4 * pi * f);
      for (var f = 0.0; f <= 0.5; f += 1 / 48) {
        expect(trace('$keyא').at(f, const []), closeTo(at(f).abs, 1e-9), reason: '$key $f');
        final angle = trace('$keyא', 1).at(f, const []);
        at(f).abs < 1e-9
            ? expect(angle, isNaN)
            : expect(angle, closeTo(at(f).angle, 1e-9), reason: '$key $f');
      }
      says('$keyב', sign == 1 ? '**Band-Stop**' : '**Band-Pass**');
      expect(at(0).abs, closeTo(sign == 1 ? 1 : 0, 1e-9));
      expect(at(0.25).abs, closeTo(sign == 1 ? 0 : 1, 1e-9));
      expect(at(0.5).abs, closeTo(sign == 1 ? 1 : 0, 1e-9));
    }

    // 25b.3, with the impossible F[0] as printed.
    final f9 = whole(9, [c(sqrt(3), -1), c(1, sqrt(3)), c(-1), c(2, -2), c(3)]);
    drawn('25b.3א', f9);
    expect(idft(f9, 0).near(c(10 + sqrt(3), -1) / c(9)), isTrue);
    expect(idft(f9, 3).near(c(sqrt(3) - 2, -1) / c(9)), isTrue);
    says('25b.3ב', r'\tfrac{10+\sqrt3-j}9');
    says('25b.3ב', r'\tfrac{\sqrt3-2-j}9');

    // 26a.1 and 26a.3
    const s26 = Sig([-1, 1, 2]);
    final square = conv(s26, s26);
    same(const Sig([1, -2, -1, 3, 4, 0]), (n) => square[n] + const Sig([0, 0, 2, -1])[n]);
    says('26a.1א', r'\Delta_S=\{\underset{\uparrow}{-1},1,2\}');
    final [_, stepOut] = stems('26a.1ב');
    same(
      stepOut.sig,
      (n) => [for (var k = 0; k <= 2; k++) s26[k] * step(n - k)].reduce((a, b) => a + b),
    );
    final f4 = whole(4, [c(8), c(3, 1), c(2)]);
    drawn('26a.3א', f4);
    same(stems('26a.3ב').single.sig, (n) {
      final v = idft(f4, n);
      expect(v.im, closeTo(0, 1e-9));
      return v.re;
    });

    // 26b.1: the lines each sampling lights up decide the drawing.
    double four(double t) => 4 * pow(cos(1.2 * pi * t), 2) + 2 * pow(cos(3 * pi * t), 2) - 3;
    expect(freqs(four, 5 / 3).map((f) => f.toStringAsFixed(6)), ['1.200000', '3.000000']);
    expect(line(four, 1.2, 5 / 3).near(c(2)), isTrue);
    expect(line(four, 3, 5 / 3).near(c(1)), isTrue);
    expect(mean(four, 5 / 3).near(c(0)), isTrue);
    expect(clean(four, [1.2, 3], 100, 10), isTrue);
    expect(clean(four, [1.2, 3], 100, 4), isFalse);
    says('26b.1ג', '(iii)');
    says('26b.1ד', '(iv)');
    for (final (key, length) in [('26b.1ג', 4.0), ('26b.1ד', 10.0)]) {
      final x = [for (var n = 0; n < 100; n++) four(n * length / 100)];
      for (var k = 0; k <= 5 * length; k++) {
        expect(
          trace(key).at(k / length, const []),
          closeTo(dft(x, k).abs * 2 / 100, 1e-9),
          reason: '$key $k',
        );
      }
    }
  });

  test('every printed equation holds, unless it sets a value or a condition', () {
    // Pseudo-random signals and arbitrary numbers: an identity can't pass by luck.
    double noise(double n, int s) => sin(n * 12.9898 + s * 7.3) * 2;
    final vars = {
      'x': c(0.7), 'y': c(-1.3), 'z': c(0.7, -1.3), 'w': c(1.1, 0.4), 'r': c(1.7), 'q': c(0.6), //
      'a': c(3), 'b': c(5), 'n': c(4), 'k': c(2), 'm': c(3), 'N': c(6), 'f': c(0.3), 't': c(0.37),
      'T': c(1.25), 'T_s': c(0.4), 'f_s': c(2.5), r'\theta': c(0.9), r'\varphi': c(-0.7),
    };
    final signals = <String, Fn>{
      'u': u, r'\delta': d, //
      for (final (i, name) in ['x', 'x_1', 'x_2'].indexed) name: (n) => c(noise(n, i)),
    };
    // What a left side looks like when the line gives it a value.
    final given = RegExp(
      r'^(\\theta(\(f\)|\\big\(\\frac13\\big\))?|\\varphi|[a-zA-Z](_\w)?|\|z\||\|?[fx]\(.*\)\|?|x(_\d)?\[.*\]|2\\pi f|'
      r'\\mathrm\{Arg\}\\,f\(t\)|z\^N|n-a|n-2|3-n|n-k-a|nT_s|\\bar z|2\\pi t\+\\tfrac\\pi4|x\\!.*)$',
    );
    const conditions = {
      r'\sum_{n=0}^{N-1}x[n]', r'\sin\frac{\pi k\cdot4}{12}', r'\frac{N-1}2', //
      '2x', r'3\theta', r'5\theta', r'x\big(\tfrac\pi2\big)', //
      r'2\,\mathrm{Re}(z)', r'\tan\theta', r'e^z', r'\mathrm{Arg}(e^{tj})', r'\frac{|y|}{|x|}', //
      r'x_1[0]x_2[1]+x_1[1]x_2[0]', r'-x_2[-3]', r'x_1[0]x_2[0]', //
      r'\frac{aN}2e^{\varphi j}', r'\frac{aN}2', r'\pi\big(1-\frac1N\big)', //
      'T(x)', 'a^2', '2ab', '2q', '2a^2', '4ab-a', '2m-1', 'b^2', 'a+b', 'u[n]',
      r'\cos\theta', r'\bar x[n]', r'\bar y', //
      r'\frac N2', 'u[k]', 'a(2b-1)+2ab', r'x\big(t+\frac53\big)', //
      r'-\frac12x[1]+x[0]+\frac12x[-1]', //
      r'-6\pi f', r'4\pi f', r'1+2\cos(2\pi f)', r'\cos(2\pi f)', //
    };
    var held = 0;
    final wrong = <String>[];
    void check(String where, String tex) {
      for (final part in tex.split(RegExp(r'\\qquad|\\quad|\\Rightarrow|\\ '))) {
        (String, C)? left;
        for (final side in _sides(part)) {
          C v;
          try {
            v = texValue(
              side,
              vars: vars,
              fns: {
                for (final f in signals.entries)
                  if (f.key != 'x' || side.contains('x[') || side.contains(r'\hat x'))
                    f.key: f.value,
              },
            );
          } on NotMaths {
            left = null;
            continue;
          }
          if (left case (final was, final value)
              when !given.hasMatch(was) && !conditions.contains(was)) {
            held++;
            // 200 terms of a slowly converging series are only close.
            final loose = part.contains(r'\approx') || part.contains(r'\infty');
            if (!value.near(v, loose ? 0.02 : 1e-9)) {
              wrong.add('$where: $was = $side   ($value, $v)');
            }
          }
          left = (side, v);
        }
      }
    }

    void text(String where, String s) {
      for (final m in RegExp(r'\$([^$]+)\$').allMatches(s)) {
        check(where, m[1]!);
      }
    }

    void block(String where, Block b) {
      switch (b) {
        case P(text: final s):
          text(where, s);
        case M(:final tex):
          check(where, tex);
        case Steps(:final steps):
          for (final s in steps) {
            text(where, s.text);
            check(where, s.tex ?? '');
          }
        case Grid(:final rows):
          for (final cell in rows.expand((r) => r)) {
            text(where, cell);
          }
        default:
      }
    }

    vars['w'] = e(2 * pi / 3); // what the papers call w
    for (final p in papers) {
      for (final q in p.problems) {
        for (final a in q.parts) {
          for (final b in a.solution) {
            block(p.key(q, a), b);
          }
        }
      }
    }
    vars['w'] = c(1.1, 0.4);
    for (final l in lessons) {
      for (final card in l.cards) {
        for (final b in card.blocks) {
          block('${l.n}, ${card.title}', b);
        }
      }
      for (final q in l.questions) {
        for (final s in [q.why, ...q.traps.values]) {
          text(q.id, s);
        }
      }
      for (final f in l.formulas) {
        check('${l.n}, formulas', f);
      }
    }
    for (final t in terms) {
      check(t.id, t.tex ?? '');
      text(t.id, t.short);
      for (final b in t.full) {
        block(t.id, b);
      }
    }
    expect(wrong, isEmpty);
    expect(held, greaterThan(250));
  });
}

num _sum(num Function(int k) f, int from, int to) {
  num s = 0;
  for (var k = from; k <= to; k++) {
    s += f(k);
  }
  return s;
}

/// Splits at = and ≈, but not inside braces: \sum_{k=0} is one side.
List<String> _sides(String tex) {
  final out = [''];
  var depth = 0;
  for (final m in RegExp(r'\\[a-zA-Z]+|\\.|.').allMatches(tex)) {
    final s = m[0]!;
    if (s == '{') depth++;
    if (s == '}') depth--;
    if (depth == 0 && (s == '=' || s == r'\approx')) {
      out.add('');
    } else {
      out.last += s;
    }
  }
  return [for (final s in out) s.trim()];
}
