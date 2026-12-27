import 'dart:math';

import 'package:tadar/study/dsp.dart';

/// The number behind a formula, so a test can check what a lesson prints.
/// shortcut: only the TeX the lessons use; anything else throws [NotMaths],
/// add a case when a new lesson needs one.
class NotMaths implements Exception {
  NotMaths(this.what);
  final String what;
  @override
  String toString() => 'NotMaths: $what';
}

class C {
  const C(this.re, [this.im = 0]);
  C.polar(double r, double a) : re = r * cos(a), im = r * sin(a);
  final double re, im;
  double get abs => sqrt(re * re + im * im);
  double get angle => arg(re, im.abs() < 1e-12 ? 0 : im);
  C get conj => C(re, -im);
  C operator +(C o) => C(re + o.re, im + o.im);
  C operator -(C o) => C(re - o.re, im - o.im);
  C operator -() => C(-re, -im);
  C operator *(C o) => C(re * o.re - im * o.im, re * o.im + im * o.re);
  C operator /(C o) {
    final d = o.re * o.re + o.im * o.im;
    if (d == 0) throw NotMaths('division by 0');
    return C((re * o.re + im * o.im) / d, (im * o.re - re * o.im) / d);
  }

  C pow(C p) {
    if (p.im == 0 && p.re == p.re.roundToDouble()) {
      var out = const C(1);
      for (var i = 0; i < p.re.abs(); i++) {
        out = out * this;
      }
      return p.re < 0 ? const C(1) / out : out;
    }
    if (abs == 0) return const C(0);
    // e^z means exp z; other bases take the principal branch.
    return C.polar(exp(p.re * log(abs) - p.im * angle), p.im * log(abs) + p.re * angle);
  }

  bool near(C o, [double rel = 1e-9]) => (this - o).abs <= max(1e-9, rel * max(abs, o.abs));
  @override
  String toString() => '${re.toStringAsFixed(4)}${im < 0 ? '' : '+'}${im.toStringAsFixed(4)}j';
}

typedef Fn = C Function(double n);

/// [vars] by name ("x", "x_1", "\\theta"); [fns] are signals, `x[n]` or bare.
/// A bare signal, and `\hat x_a`, mean its value at [vars]['n'].
C texValue(String tex, {Map<String, C> vars = const {}, Map<String, Fn> fns = const {}}) {
  final p = _Parser(_tokens(tex), vars, fns);
  final v = p.sum();
  if (p.i < p.t.length) throw NotMaths('left over: ${p.t.sublist(p.i).join()} in $tex');
  return v;
}

/// The signal in `{1,\underset{\uparrow}{2},3}`; null when it isn't one.
Sig? texSeq(String tex) {
  final m = RegExp(r'^\\\{(.*)\\\}$').firstMatch(tex.trim());
  if (m == null) return null;
  final parts = m[1]!.split(',');
  final zero = parts.indexWhere((p) => p.contains(r'\uparrow'));
  if (zero < 0) return null;
  return Sig([for (final p in parts) texValue(p).re], -zero);
}

List<String> _tokens(String tex) {
  final s = tex
      .replaceAll(r'\left|', '⟦')
      .replaceAll(r'\right|', '⟧')
      .replaceAll(RegExp(r'\\(left|right|big|Big|bigg|Bigg)(?![a-zA-Z])'), '')
      .replaceAll(RegExp(r'\\[,!;: ]'), '')
      .replaceAll(r'\underset{\uparrow}', '')
      .replaceAll('{-}', '-');
  return [
    for (final m in RegExp(r'\\[a-zA-Z]+|\\.|\d+\.\d+|\S', unicode: true).allMatches(s)) m[0]!,
  ];
}

class _Parser {
  _Parser(this.t, this.vars, this.fns);
  final List<String> t;
  final Map<String, C> vars;
  final Map<String, Fn> fns;
  int i = 0, bars = 0;

  String? get at => i < t.length ? t[i] : null;
  Never no(String why) => throw NotMaths('$why at $i in ${t.join()}');
  void eat(String s) => at == s ? i++ : no('expected $s');

  C sum() {
    var v = const C(0);
    var sign = 1.0;
    if (at == '-' || at == '+' || at == r'\pm') sign = t[i++] == '-' ? -1 : 1;
    v = C(sign) * product();
    while (at == '+' || at == '-' || at == r'\pm') {
      final minus = t[i++] == '-';
      final p = product();
      v = minus ? v - p : v + p;
    }
    return v;
  }

  static const _stop = {'+', '-', r'\pm', ')', '}', ']', ',', '⟧', r'\rceil', r'\rfloor', r'\}'};

  C product({bool inFunction = false}) {
    if (at == null) no('nothing to multiply');
    var v = const C(1);
    var any = false;
    while (at != null && !_stop.contains(at) && !(at == '|' && bars > 0 && any)) {
      if (at == '/') {
        i++;
        v = v / power();
        continue;
      }
      if (at == r'\cdot') {
        if (inFunction && !any) no('dot');
        i++;
        if (at == '-') {
          i++;
          v = -v;
        }
        continue;
      }
      if (inFunction && (_functions.contains(at) || at == '(' || at == 'j' && any)) break;
      v = v * power();
      any = true;
    }
    if (!any) no('empty product');
    return v;
  }

  C power() {
    // e^z is exp, whatever its branch.
    if (at == 'e' && i + 1 < t.length && t[i + 1] == '^') {
      i += 2;
      final p = argument();
      return C.polar(exp(p.re), p.im);
    }
    var v = atom();
    while (at == '^') {
      i++;
      if (at == r'\circ') {
        i++;
        v = v * const C(pi / 180);
        continue;
      }
      v = v.pow(argument());
    }
    return v;
  }

  /// Everything up to the next + or - at this level, once per index.
  C series() {
    final under = subscript();
    final m = RegExp(r'^_([a-z])(=|\\ge)?(.*)$').firstMatch(under) ?? no('sum over $under');
    double bound(String s) =>
        s.endsWith(r'\infty') ? (s.startsWith('-') ? -_far : _far) : texValue(s, vars: vars).re;
    // Unbounded sums inside each other would take minutes.
    if (m[2] == null && t.skip(i).contains(r'\sum')) no('nested sums');
    final from = m[2] == null ? -_far : bound(m[3]!);
    var to = _far;
    if (at == '^') {
      final start = ++i;
      if (at == '{') {
        while (at != '}') {
          i++;
        }
        i++;
        to = bound(t.sublist(start + 1, i - 1).join());
      } else {
        to = bound(t[start][0]);
        t[start].length > 1 ? t[start] = t[start].substring(1) : i++;
      }
    }
    final body = i;
    var v = const C(0);
    for (var k = from; k <= to; k++) {
      i = body;
      v += _Parser(t, {...vars, m[1]!: C(k)}, fns).termAt(body, (end) => i = end);
    }
    return v;
  }

  static const _far = 200.0;

  C termAt(int from, void Function(int) end) {
    i = from;
    final v = product();
    end(i);
    return v;
  }

  C group(String close) {
    final was = bars;
    bars = 0;
    final v = sum();
    bars = was;
    eat(close);
    return v;
  }

  C argument() {
    if (at == '{') {
      i++;
      return group('}');
    }
    if (at != null && RegExp(r'^\d').hasMatch(at!)) return C(double.parse(t[i++]));
    return atom();
  }

  static const _functions = {r'\cos', r'\sin', r'\tan', r'\arctan', r'\arcsin', r'\ln'};

  C function(String name) {
    C? p;
    if (at == '^') {
      i++;
      p = argument();
    }
    final C x;
    if (at == '(') {
      i++;
      x = group(')');
    } else {
      x = at == '-' ? no('bare minus') : product(inFunction: true);
    }
    if (x.im.abs() > 1e-9) no('complex angle');
    final v = switch (name) {
      r'\cos' => cos(x.re),
      r'\sin' => sin(x.re),
      r'\tan' => tan(x.re),
      r'\arctan' => atan(x.re),
      r'\arcsin' => asin(x.re),
      _ => log(x.re),
    };
    return p == null ? C(v) : C(v).pow(p);
  }

  /// `_1`, `_{12}` or `_a` as text.
  String subscript() {
    if (at != '_') return '';
    i++;
    if (at != '{') return '_${t[i++]}';
    final from = ++i;
    while (at != '}') {
      if (at == null) no('open subscript');
      i++;
    }
    final s = t.sublist(from, i).join();
    i++;
    return '_$s';
  }

  double get _n => vars['n']?.re ?? no('no n');

  C signal(Fn f) {
    if (at != '[') return f(_n);
    i++;
    return f(group(']').re);
  }

  C atom() {
    final s = at ?? no('ended');
    i++;
    if (RegExp(r'^\d').hasMatch(s)) {
      var n = s;
      while (at != null && RegExp(r'^\d+$').hasMatch(at!) && !n.contains('.')) {
        n += t[i++];
      }
      return C(double.parse(n));
    }
    switch (s) {
      case '(':
        return group(')');
      case '{':
        return group('}');
      case r'\pi':
        return const C(pi);
      case 'j':
        return const C(0, 1);
      case 'e' when !vars.containsKey('e'):
        return const C(e);
      case '⟦':
        return C(group('⟧').abs);
      case '|':
        bars++;
        final v = sum();
        eat('|');
        bars--;
        return C(v.abs);
      case r'\lceil':
        return C(group(r'\rceil').re.ceilToDouble());
      case r'\lfloor':
        return C(group(r'\rfloor').re.floorToDouble());
      case r'\frac' || r'\tfrac' || r'\dfrac':
        final a = argument();
        return a / argument();
      case r'\sqrt':
        return argument().pow(const C(0.5));
      case r'\gcd':
        eat('(');
        var g = sum().re;
        while (at == ',') {
          i++;
          var b = sum().re;
          while (b > 1e-9) {
            (g, b) = (b, g - b * (g / b + 1e-9).floor());
          }
        }
        eat(')');
        return C(g);
      case r'\sum':
        return series();
      case r'\overline' || r'\bar':
        return argument().conj;
      case r'\hat':
        final name = t[i++];
        final shift = subscript();
        if (shift.isEmpty) no('hat without a shift');
        final f = fns[name] ?? no('signal $name');
        final by = texValue(shift.substring(1), vars: vars).re;
        return signal((n) => f(n - by));
      case r'\mathrm':
        final from = ++i;
        while (at != '}') {
          i++;
        }
        final name = t.sublist(from, i).join();
        i++;
        if (name == 'rect') {
          final a = texValue(subscript().substring(1), vars: vars).re;
          if (at != '^') no('rect without an end');
          i++;
          final b = argument().re;
          return signal((n) => C(n >= a && n <= b ? 1 : 0));
        }
        final z = power();
        return switch (name) {
          'Arg' => C(z.angle),
          'Re' => C(z.re),
          'Im' => C(z.im),
          _ => no(name),
        };
    }
    if (_functions.contains(s)) return function(s);
    if (!RegExp(r'^(\\[a-zA-Z]+|[a-zA-Z])$').hasMatch(s)) no('token $s');
    final name = '$s${subscript()}';
    if (fns[name] case final f?) return signal(f);
    if (at == '[') no('signal $name');
    return vars[name] ?? no('symbol $name');
  }
}
