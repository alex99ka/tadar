import 'dart:math';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../study/dsp.dart';
import '../../study/model.dart';
import '../theme.dart';
import 'notebook.dart';
import 'plots.dart';
import 'rich.dart';

String _label(Ruler a, double v) => a.pi
    ? piLabel(v)
    : a.frac
    ? fracLabel(v)
    : short(v, 3);

/// Curves and samples on the page's squares, and the sliders that move them.
class GraphView extends StatefulWidget {
  const GraphView(this.block, {super.key});
  final Graph block;

  @override
  State<GraphView> createState() => _GraphViewState();
}

class _GraphViewState extends State<GraphView> {
  late final _k = [for (final b in widget.block.knobs) b.at];

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final g = widget.block;
    final named = g.traces.where((t) => t.name.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: noteSide,
          child: Wrap(
            spacing: 18,
            children: [for (final t in named) PlotKey(_ink(pens, t), t.name)],
          ),
        ),
        LayoutBuilder(
          builder: (context, box) {
            final line = box.maxWidth - margin;
            final ticks = (g.x.to - g.x.from) / g.x.step;
            final room = (line - 60) / ticks;
            final w = const [
              84.0,
              56.0,
              42.0,
              28.0,
              14.0,
            ].firstWhere((w) => w <= room, orElse: () => room);
            // Whole squares between the drawing and the margin line.
            final gap = max(1, ((line - 16 - w * ticks) / 2 / square).floor()) * square;
            return Semantics(
              label: 'גרף',
              child: CustomPaint(
                size: Size(box.maxWidth, (g.y.to - g.y.from) / g.y.step * square + 2 * square),
                painter: _GraphPainter(g, [..._k], line - gap - w * ticks, w, line, pens),
              ),
            );
          },
        ),
        _Say(g.say?.call(_k)),
        for (final (i, b) in g.knobs.indexed) _KnobRow(b, _k[i], (v) => setState(() => _k[i] = v)),
      ],
    );
  }
}

Color _ink(Pens pens, Trace t) {
  final c = inkColor(pens, t.role);
  return t.faint ? c.withValues(alpha: 0.4) : c;
}

/// A line that keeps its place while the numbers in it change.
class _Say extends StatelessWidget {
  const _Say(this.text);
  final String? text;

  @override
  Widget build(BuildContext context) => text == null
      ? const SizedBox()
      : Padding(
          padding: noteSide,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 2 * square),
            child: Rich(text!, links: false),
          ),
        );
}

class _KnobRow extends StatelessWidget {
  const _KnobRow(this.knob, this.value, this.onChanged);
  final Knob knob;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final shown = knob.pi ? piTex(value) : short(value).replaceAll('\u2212', '-');
    return Padding(
      padding: noteSide.copyWith(end: 4),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Expanded(
              child: Slider(
                min: knob.from,
                max: knob.to,
                divisions: ((knob.to - knob.from) / knob.step).round(),
                value: value,
                semanticFormatterCallback: (_) => shown,
                // Back onto the steps: 0.1 + 0.2 is not 0.3.
                onChanged: (v) =>
                    onChanged(knob.from + ((v - knob.from) / knob.step).round() * knob.step),
              ),
            ),
            SizedBox(
              width: 92,
              height: 2 * square,
              child: Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: inlineMath('${knob.name}=$shown', noteText(Pens.of(context))),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _write(Canvas canvas, String text, Offset center, TextStyle style) {
  final t = TextPainter(
    text: TextSpan(
      text: text,
      // Rubik has no π.
      style: style.copyWith(
        fontFamily: 'Rubik',
        fontFamilyFallback: const ['packages/flutter_math_fork/KaTeX_Math'],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  t.paint(canvas, center - Offset(t.width / 2, t.height / 2));
  t.dispose();
}

void _arrow(Canvas canvas, Offset from, Offset to, Paint pen) {
  final d = (to - from) / (to - from).distance;
  final side = Offset(-d.dy, d.dx) * 4.5;
  canvas
    ..drawLine(from, to, pen)
    ..drawLine(to - d * 6 + side, to, pen)
    ..drawLine(to - d * 6 - side, to, pen);
}

class _GraphPainter extends CustomPainter {
  _GraphPainter(this.g, this.k, this.x0, this.w, this.line, this.pens);
  final Graph g;
  final List<double> k;

  /// Left end, width of one tick, and where the page's margin line runs.
  final double x0, w, line;
  final Pens pens;

  @override
  void paint(Canvas canvas, Size size) {
    final ax = g.x, ay = g.y;
    final ux = ax.pi ? pi : 1.0, uy = ay.pi ? pi : 1.0;
    final floor = size.height - square;
    double px(double x) => x0 + (x / ux - ax.from) / ax.step * w;
    double py(double y) => floor - (y / uy - ay.from) / ay.step * square;
    final x1 = px(ax.to * ux);
    final zero = py(0).clamp(square, floor);

    final axis = Paint()
      ..color = pens.ink
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final end = min(x1 + square * 0.85, line - 4);
    _arrow(canvas, Offset(x0 - square * 0.4, zero), Offset(end, zero), axis);
    if (ax.name.isNotEmpty) {
      _write(
        canvas,
        ax.name,
        Offset(end - 3, zero - 14),
        TextStyle(fontSize: 14, color: pens.ink, backgroundColor: pens.paper),
      );
    }
    if (ax.from <= 0 && ax.to >= 0) {
      canvas.drawLine(Offset(px(0), square * 0.4), Offset(px(0), floor), axis..strokeWidth = 1.1);
    }

    final small = TextStyle(fontSize: 12, color: pens.muted, backgroundColor: pens.paper);
    for (var i = 0; ay.from + i * ay.step <= ay.to + 1e-9; i++) {
      final v = ay.from + i * ay.step;
      if (v.abs() < 1e-9) continue;
      _write(canvas, _label(ay, v), Offset(max(15, x0 - 24), py(v * uy)), small);
    }
    // Labels as close as they fit.
    final wide = [for (var v = ax.from; v <= ax.to + 1e-9; v += ax.step) _label(ax, v).length]
        .reduce(max);
    final every = ((wide * 7 + 9) / w).ceil();
    final first = (ax.from / ax.step).round();
    for (var i = first; i * ax.step <= ax.to + 1e-9; i++) {
      if (i % every != 0) continue;
      _write(
        canvas,
        _label(ax, i * ax.step),
        Offset(px(i * ax.step * ux), floor + square / 2 + 1),
        i == 0
            ? small.copyWith(fontSize: 13, color: pens.ink, fontWeight: FontWeight.w700)
            : small.copyWith(fontSize: 13),
      );
    }

    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(x0 - 8, square * 0.3, x1 + 8, floor + square * 0.3));
    for (final t in g.traces.where((t) => t.every == null)) {
      final path = Path();
      double? last;
      for (var x = x0; x <= x1 + 0.01; x += 0.5) {
        final y = t.at(((x - x0) / w * ax.step + ax.from) * ux, k);
        final at = y.isFinite ? py(y) : null;
        // A jump is a jump: no line down the middle of it.
        final joined = last != null && at != null && (at - last).abs() < 0.45 * (floor - square);
        if (at != null) joined ? path.lineTo(x, at) : path.moveTo(x, at);
        last = at;
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = _ink(pens, t)
          ..style = PaintingStyle.stroke
          ..strokeWidth = t.faint ? 2 : 2.6
          ..strokeJoin = StrokeJoin.round,
      );
      for (final (x, y) in t.holes) {
        canvas
          ..drawCircle(Offset(px(x), py(y)), 4.5, Paint()..color = pens.paper)
          ..drawCircle(
            Offset(px(x), py(y)),
            4.5,
            Paint()
              ..color = _ink(pens, t)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
      }
    }
    for (final t in g.traces.where((t) => t.every != null)) {
      final gap = t.every!(k);
      final apart = gap / (ax.step * ux) * w;
      final r = apart < 5
          ? 2.0
          : apart < 9
          ? 3.0
          : 5.0;
      final from = (ax.from * ux / gap - 1e-9).ceil(), to = (ax.to * ux / gap + 1e-9).floor();
      for (var n = from; n <= to; n++) {
        final v = t.at(n * gap, k);
        if (!v.isFinite) continue;
        final at = Offset(px(n * gap), py(v));
        final pen = Paint()..color = _ink(pens, t);
        // Closer than that, the ring would eat the sample next to it.
        if (r == 5) canvas.drawCircle(at, r + 2, Paint()..color = pens.paper);
        canvas
          ..drawLine(
            Offset(at.dx, zero),
            at,
            pen
              ..strokeWidth = r * 0.6
              ..strokeCap = StrokeCap.round,
          )
          ..drawCircle(at, r, pen);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GraphPainter old) => true;
}

/// Points in the complex plane. Unlike the page around it, it never scrolls
/// from under a finger that holds the point.
class PlaneView extends StatefulWidget {
  const PlaneView(this.block, {super.key});
  final Plane block;

  @override
  State<PlaneView> createState() => _PlaneViewState();
}

class _PlaneViewState extends State<PlaneView> {
  late final _k = [for (final b in widget.block.knobs) b.at];

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final p = widget.block;
    final dots = p.moving?.call(_k) ?? p.dots;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, box) {
            final line = box.maxWidth - margin;
            // A unit is a whole number of half squares where it can be.
            final fit = 5 * square / p.size;
            final u = fit < 14 ? fit : (fit / 14).floor() * 14.0;
            final zero = Offset(
              line - (line / 2 / square).round() * square,
              ((p.size * u + 14) / square).ceil() * square,
            );
            Offset at(Dot d) => zero + Offset(d.re, -d.im) * u;
            void move(Offset to) => setState(() {
              for (final (i, v) in [(to.dx - zero.dx) / u, (zero.dy - to.dy) / u].indexed) {
                final b = p.knobs[i];
                _k[i] = ((v / b.step).round() * b.step).clamp(b.from, b.to);
              }
            });
            final drawing = Stack(
              clipBehavior: Clip.none,
              children: [
                CustomPaint(
                  size: Size(box.maxWidth, 2 * zero.dy),
                  painter: _PlanePainter(p, dots, zero, u, pens),
                ),
                for (final d in dots.where((d) => d.name.isNotEmpty))
                  Positioned(
                    left: at(d).dx,
                    top: at(d).dy,
                    child: IgnorePointer(
                      child: FractionalTranslation(
                        // On the far side of the point from 0.
                        translation: Offset(
                          d.re < -0.12 * p.size ? -1 : 0,
                          d.im < -0.06 * p.size ? 0 : -1,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                          child: ColoredBox(
                            color: pens.paper.withValues(alpha: 0.75),
                            child: inlineMath(d.name, noteText(pens, size: 16)),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
            return Directionality(
              textDirection: TextDirection.ltr,
              child: Semantics(
                label: p.axes == null ? 'המישור המרוכב' : 'חצים במישור',
                child: !p.drag
                    ? drawing
                    : RawGestureDetector(
                        gestures: {
                          _Grab: GestureRecognizerFactoryWithHandlers<_Grab>(
                            _Grab.new,
                            (g) => g
                              ..near = ((o) => (o - at(dots.first)).distance < 44)
                              ..onUpdate = (d) => move(d.localPosition),
                          ),
                          TapGestureRecognizer:
                              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
                                TapGestureRecognizer.new,
                                (g) => g.onTapUp = (d) => move(d.localPosition),
                              ),
                        },
                        child: drawing,
                      ),
              ),
            );
          },
        ),
        _Say(p.say?.call(_k)),
        for (final (i, b) in p.knobs.indexed)
          if (!p.drag || i > 1) _KnobRow(b, _k[i], (v) => setState(() => _k[i] = v)),
      ],
    );
  }
}

/// Takes the finger at once when it lands on the point, before the page does.
class _Grab extends PanGestureRecognizer {
  bool Function(Offset local) near = (_) => false;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    if (!near(event.localPosition)) return;
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

class _PlanePainter extends CustomPainter {
  _PlanePainter(this.p, this.dots, this.zero, this.u, this.pens);
  final Plane p;
  final List<Dot> dots;
  final Offset zero;
  final double u;
  final Pens pens;

  @override
  void paint(Canvas canvas, Size size) {
    final reach = p.size * u + 8;
    final axis = Paint()
      ..color = pens.ink
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    _arrow(canvas, zero - Offset(reach, 0), zero + Offset(reach, 0), axis);
    _arrow(canvas, zero + Offset(0, reach), zero - Offset(0, reach), axis);
    final small = TextStyle(fontSize: 12, color: pens.muted, backgroundColor: pens.paper);
    final (across, up) = p.axes ?? ('Re', 'Im');
    _write(canvas, across, zero + Offset(reach + 2, 13), small);
    _write(canvas, up, zero + Offset(-8.0 - 4 * up.length, -reach + 4), small);
    final step = u < 20 ? (40 / u).ceil() : 1;
    for (var i = step; i <= p.size; i += step) {
      for (final s in [-1, 1]) {
        final v = i * s;
        canvas
          ..drawLine(zero + Offset(v * u, -3), zero + Offset(v * u, 3), axis)
          ..drawLine(zero + Offset(-3, v * u), zero + Offset(3, v * u), axis);
        // The arrow's end belongs to the axis name.
        if (v * u > reach - 20) continue;
        _write(canvas, signed(v), zero + Offset(v * u, 13), small);
        _write(canvas, signed(v), zero + Offset(-14, v * u * -1), small);
      }
    }
    final dotted = Paint()
      ..color = pens.muted
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    if (p.circle case final r?) {
      final n = (2 * pi * r * u / 7).round();
      for (var i = 0; i < n; i++) {
        canvas.drawCircle(zero + Offset.fromDirection(2 * pi * i / n, r * u), 1, dotted);
      }
    }
    Offset at(Dot d) => zero + Offset(d.re, -d.im) * u;
    if (p.closed && dots.length > 1) {
      canvas.drawPath(
        Path()..addPolygon([for (final d in dots) at(d)], true),
        Paint()
          ..color = pens.plum.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }
    for (final (i, d) in dots.indexed) {
      final c = inkColor(pens, d.role), o = at(d);
      if (d.drop) {
        for (final to in [Offset(o.dx, zero.dy), Offset(zero.dx, o.dy)]) {
          final n = ((o - to).distance / 6).floor();
          for (var j = 0; j < n; j++) {
            canvas.drawCircle(Offset.lerp(o, to, j / n)!, 1, dotted);
          }
        }
      }
      if (d.arm) {
        canvas.drawLine(
          zero,
          o,
          Paint()
            ..color = c
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round,
        );
      }
      if (d.angle && (d.re != 0 || d.im != 0)) {
        final a = arg(d.re, d.im), r = 22.0 + 9 * i;
        canvas.drawArc(
          Rect.fromCircle(center: zero, radius: r),
          0,
          -a,
          false,
          Paint()
            ..color = c
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
      canvas
        ..drawCircle(o, 7.5, Paint()..color = pens.paper)
        ..drawCircle(o, 5.5, Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(_PlanePainter old) => true;
}

/// A table ruled on the page: the head over an ink line, rows on the squares.
class GridBlockView extends StatelessWidget {
  const GridBlockView(this.block, {super.key});
  final Grid block;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    return Padding(
      padding: noteSide.add(const EdgeInsets.only(bottom: 8)),
      child: Snap(
        child: Table(
          columnWidths: {for (final (i, f) in block.flex.indexed) i: FlexColumnWidth(f)},
          children: [
            for (final (i, row) in block.rows.indexed)
              TableRow(
                decoration: i == 0
                    ? BoxDecoration(
                        border: Border(bottom: BorderSide(color: pens.ink, width: 1.6)),
                      )
                    : null,
                children: [
                  for (final cell in row)
                    Padding(
                      // Fractions of two rows would touch.
                      padding: EdgeInsetsDirectional.only(
                        end: 8,
                        top: _tall(row) ? 5 : 0,
                        bottom: _tall(row) ? 5 : 0,
                      ),
                      child: Snap(
                        child: Rich(
                          cell,
                          links: i > 0,
                          style: noteText(
                            pens,
                            size: 16,
                            weight: i == 0 ? FontWeight.w500 : null,
                            color: i == 0 ? pens.muted : null,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  static bool _tall(List<String> row) => row.any((cell) => cell.contains(r'\frac'));
}
