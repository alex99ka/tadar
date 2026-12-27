import 'dart:math';

import 'package:flutter/material.dart';

import '../../study/dsp.dart';
import '../../study/model.dart';
import '../theme.dart';
import 'notebook.dart';
import 'rich.dart';

Color inkColor(Pens p, Role ink) => switch (ink) {
  Role.input => p.input,
  Role.system => p.system,
  Role.output => p.plum,
};

String signed(num v) => v < 0 ? '\u2212${-v}' : '$v';

class Series {
  const Series(this.sig, this.color, {this.dx = 0, this.faded = false, this.period});
  final Sig sig;
  final Color color;

  /// Sideways nudge, so two signals on one axis don't hide each other.
  final double dx;

  /// All but the picked sample step back.
  final bool faded;

  /// Copies of the first [period] samples step back.
  final int? period;

  bool behind(int n, int? picked) =>
      faded && n != picked || period != null && (n < 0 || n >= period!);
}

/// Samples drawn on the page's own squares: each n on a vertical line, each
/// [step] on a horizontal one. A long signal takes half squares.
class StemPlot extends StatelessWidget {
  const StemPlot({
    super.key,
    required this.series,
    required this.from,
    required this.to,
    required this.top,
    required this.bottom,
    this.step = 1,
    this.row = square,
    this.picked,
    this.onPick,
    this.onSet,
    this.axisLabel,
    this.valueLabel,
    required this.label,
  });

  /// Room for every sample of [sigs], on the smallest step that keeps the
  /// plot at most seven squares high.
  factory StemPlot.fit(
    List<Series> series, {
    Key? key,
    required int from,
    required int to,
    int? picked,
    ValueChanged<int>? onPick,
    double row = square,
    String Function(double v)? valueLabel,
    required String label,
  }) {
    final all = [for (final s in series) ...s.sig.v, 0];
    final hi = all.reduce(max), lo = all.reduce(min);
    final step = [
      1,
      2,
      5,
      10,
      20,
      50,
    ].firstWhere((s) => (hi / s).ceil() + (-lo / s).ceil() <= 6, orElse: () => 100);
    return StemPlot(
      key: key,
      series: series,
      from: from,
      to: to,
      top: max(1, (hi / step).ceil()),
      bottom: (-lo / step).ceil(),
      step: step,
      row: row,
      picked: picked,
      onPick: onPick,
      valueLabel: valueLabel,
      label: label,
    );
  }

  final List<Series> series;
  final int from, to;

  /// Squares above and below the axis.
  final int top, bottom;
  final int step;

  /// Height of one [step].
  final double row;
  final int? picked;
  final ValueChanged<int>? onPick;

  /// Dragging a sample to a new value (hands-on plots).
  final void Function(int n, int value)? onSet;

  /// How a height on the axis reads, when it isn't the number itself.
  final String Function(int v)? axisLabel;

  /// Writes the value over every sample that has the room.
  final String Function(double v)? valueLabel;
  final String label;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final line = box.maxWidth - margin, n = to - from;
      final w = [
        square,
        square / 2,
      ].firstWhere((w) => w * (n + 1) <= line - 34, orElse: () => (line - 34) / (n + 1));
      // Whole squares between the last sample and the margin line, so the
      // drawing sits in the middle of the page and on its lines.
      final gap = max(1, ((line - 16 - w * n) / 2 / square).floor()) * (square / w).round();
      final x0 = line - w * (n + gap);
      int nAt(double x) => ((x - x0) / w).round().clamp(0, n) + from;
      int valueAt(double y) =>
          ((top - (y - square) / row) * step).round().clamp(-bottom * step, top * step);
      return Semantics(
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: onPick == null ? null : (d) => onPick!(nAt(d.localPosition.dx)),
          onHorizontalDragUpdate: onPick == null ? null : (d) => onPick!(nAt(d.localPosition.dx)),
          onVerticalDragStart: onSet == null
              ? null
              : (d) => onSet!(nAt(d.localPosition.dx), valueAt(d.localPosition.dy)),
          onVerticalDragUpdate: onSet == null
              ? null
              : (d) => onSet!(nAt(d.localPosition.dx), valueAt(d.localPosition.dy)),
          child: CustomPaint(
            // A free square above for what is written over the samples, one
            // below for the numbers.
            size: Size(box.maxWidth, (top + bottom) * row + 2 * square),
            painter: _StemPainter(this, x0, w, line, Pens.of(context)),
          ),
        ),
      );
    },
  );
}

class _StemPainter extends CustomPainter {
  _StemPainter(this.plot, this.x0, this.w, this.line, this.pens);
  final StemPlot plot;
  final double x0, w, line;
  final Pens pens;

  @override
  void paint(Canvas canvas, Size size) {
    final h = plot.row;
    final zero = square + plot.top * h;
    final floor = size.height - square;
    double x(num n) => x0 + (n - plot.from) * w;
    double y(num v) => zero - v / plot.step * h;

    final picked = plot.picked;
    if (picked != null) {
      canvas.drawRect(
        Rect.fromLTRB(x(picked) - 11, 4, x(picked) + 11, size.height - 2),
        Paint()..color = pens.marker.withValues(alpha: 0.6),
      );
    }

    // The axes, by ruler.
    final axis = Paint()
      ..color = pens.ink
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final end = min(x(plot.to) + square * 0.85, line - 4);
    canvas
      ..drawLine(Offset(x0 - square * 0.8, zero), Offset(end, zero), axis)
      ..drawLine(Offset(end - 6, zero - 4.5), Offset(end, zero), axis)
      ..drawLine(Offset(end - 6, zero + 4.5), Offset(end, zero), axis);
    if (plot.from <= 0 && plot.to >= 0) {
      canvas.drawLine(Offset(x(0), square * 0.4), Offset(x(0), floor), axis..strokeWidth = 1.1);
    }

    final label = max(12.0, x0 - max(w, 24));
    final skip = h < 20 ? 2 : 1;
    for (var r = -plot.bottom; r <= plot.top; r++) {
      if (r == 0 || r % skip != 0) continue;
      _text(
        canvas,
        (plot.axisLabel ?? signed)(r * plot.step),
        Offset(label, zero - r * h),
        TextStyle(fontSize: 12, color: pens.muted, backgroundColor: pens.paper),
      );
    }
    final every = (22 / w).ceil();
    for (var n = plot.from; n <= plot.to; n++) {
      if (n % every != 0 && n != picked) continue;
      final here = n == 0 || n == picked;
      _text(
        canvas,
        signed(n),
        Offset(x(n), floor + square / 2 + 1),
        TextStyle(
          fontSize: 13,
          color: here ? pens.ink : pens.muted,
          backgroundColor: n == picked ? null : pens.paper,
          fontWeight: here ? FontWeight.w700 : FontWeight.w400,
        ),
      );
    }

    final dot = min(5.0, w * 0.36);
    for (final s in plot.series) {
      for (var n = max(s.sig.start, plot.from); n <= min(s.sig.end, plot.to); n++) {
        final color = s.behind(n, picked) ? s.color.withValues(alpha: 0.32) : s.color;
        final at = Offset(x(n) + s.dx, y(s.sig[n]));
        canvas.drawCircle(at, dot + 2, Paint()..color = pens.paper);
        canvas.drawLine(
          Offset(at.dx, zero),
          at,
          Paint()
            ..color = color
            ..strokeWidth = dot * 0.6
            ..strokeCap = StrokeCap.round,
        );

        canvas.drawCircle(at, dot, Paint()..color = color);
        if (plot.valueLabel case final write? when w >= square && picked == null) {
          if (s.behind(n, null) || s.sig[n] == 0) continue;
          _text(
            canvas,
            write(s.sig[n].toDouble()),
            // No room under a long negative stem: over the axis instead.
            s.sig[n] < 0 && at.dy + 15 > floor - 8
                ? Offset(at.dx, y(0) - 13)
                : at + Offset(0, s.sig[n] < 0 ? 15 : -15),
            TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: pens.ink,
              backgroundColor: pens.paper,
            ),
          );
        }
      }
    }

    // The picked sample says its value; elsewhere the squares are enough.
    if (picked != null && plot.series.length == 1) {
      final s = plot.series.single;
      final v = s.sig[picked];
      final up = v >= 0;
      var ty = y(v) + (up ? -18 : 18);
      ty = ty.clamp(12, floor - 8);
      _text(
        canvas,
        plot.valueLabel?.call(v.toDouble()) ?? signed(v),
        Offset(x(picked) + (ty == y(v) + (up ? -18 : 18) ? 0 : 16), ty),
        TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: pens.ink),
      );
    }
  }

  void _text(Canvas canvas, String text, Offset center, TextStyle style) {
    final t = TextPainter(
      text: TextSpan(
        text: text,
        // Rubik has no π and no √.
        style: style.copyWith(
          fontFamily: 'Rubik',
          fontFamilyFallback: const [
            'packages/flutter_math_fork/KaTeX_Math',
            'packages/flutter_math_fork/KaTeX_Main',
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(canvas, center - Offset(t.width / 2, t.height / 2));
    t.dispose();
  }

  @override
  bool shouldRepaint(_StemPainter old) => true;
}

/// Long multiplication, one row per tap. Every number is computed.
class LongMulView extends StatefulWidget {
  const LongMulView(this.block, {super.key, this.shown = 0});
  final LongMul block;
  final int shown;

  @override
  State<LongMulView> createState() => _LongMulViewState();
}

class _LongMulViewState extends State<LongMulView> {
  late int _shown = widget.shown;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: _table);

  Widget _table(BuildContext context, BoxConstraints box) {
    final pens = Pens.of(context);
    final a = widget.block.a, b = widget.block.b;
    final out = conv(a, b);
    final rows = b.v.length, cols = out.v.length;
    final done = _shown >= rows;
    final room = box.maxWidth - margin - 12;
    final cell = min(square, room / cols);
    final gap = max(0, ((room - cell * cols) / 2 / square).round());

    Widget line(List<Widget?> cells, {bool under = false}) => DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: under ? Border(bottom: BorderSide(color: pens.ink, width: 1.8)) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final c in cells)
            SizedBox(
              width: cell,
              height: square,
              child: Center(child: c),
            ),
        ],
      ),
    );
    Widget digit(num v, Color color, {bool bold = false, bool ring = false}) => Container(
      alignment: Alignment.center,
      color: ring ? pens.marker : null,
      child: Text(
        signed(v),
        style: TextStyle(
          fontSize: 17,
          height: 1.1,
          color: color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
    List<Widget?> placed(Sig s, int shift, Widget Function(int i) make) => [
      for (var c = 0; c < cols; c++) c >= shift && c < shift + s.v.length ? make(c - shift) : null,
    ];

    final now = _shown - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          alignment: Alignment.topRight,
          padding: EdgeInsets.only(right: margin + gap * square),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Semantics(
              label: 'כפל ארוך, $_shown מתוך $rows שורות',
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  line(placed(a, 0, (i) => digit(a.v[i], pens.input, bold: true))),
                  line(
                    placed(
                      b,
                      0,
                      (i) => digit(b.v[i], pens.system, bold: true, ring: i == now && !done),
                    ),
                    under: true,
                  ),
                  for (var r = 0; r < rows; r++)
                    AnimatedOpacity(
                      opacity: r < _shown ? 1 : 0,
                      duration: MediaQuery.disableAnimationsOf(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 200),
                      child: line(
                        placed(
                          a,
                          r,
                          (i) => digit(a.v[i] * b.v[r], r == now && !done ? pens.ink : pens.muted),
                        ),
                        under: r == rows - 1,
                      ),
                    ),
                  Opacity(
                    opacity: done ? 1 : 0,
                    child: line([
                      for (var c = 0; c < cols; c++) digit(out.v[c], pens.plum, bold: true),
                    ]),
                  ),
                  Opacity(
                    opacity: done ? 1 : 0,
                    child: line([
                      for (var c = 0; c < cols; c++)
                        out.start + c == 0
                            ? Icon(Icons.arrow_upward, size: 18, color: pens.plum)
                            : Text(
                                signed(out.start + c),
                                style: TextStyle(fontSize: 13, color: pens.muted),
                              ),
                    ]),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: noteSide.add(const EdgeInsets.only(top: square / 2)),
          child: SizedBox(
            height: 2 * square,
            child: Text(
              _shown == 0
                  ? 'השורה הראשונה: הכחול כפול המספר הכתום הראשון.'
                  : done
                  ? 'סוכמים כל עמודה. ההתחלות מתחברות: '
                        '${ltr('${signed(a.start)} + (${signed(b.start)}) = ${signed(out.start)}')}, ומשם סופרים עד 0.'
                  : 'כפול ${ltr(signed(b.v[now]))}, מוזז ${now == 0
                        ? 'אפס מקומות'
                        : now == 1
                        ? 'מקום אחד'
                        : '$now מקומות'}.',
              style: noteText(pens, size: 16, color: pens.muted),
            ),
          ),
        ),
        Padding(
          padding: noteSide.add(const EdgeInsets.symmetric(vertical: 4)),
          child: OutlinedButton(
            onPressed: () => setState(() => _shown = done ? 0 : _shown + 1),
            child: Text(
              done
                  ? 'מההתחלה'
                  : now == rows - 2
                  ? 'שורה אחרונה וסכום'
                  : 'עוד שורה',
            ),
          ),
        ),
      ],
    );
  }
}

/// Keeps a formula left to right inside plain Hebrew text.
String ltr(String s) => '\u2066${s.replaceAll(' ', '\u00A0')}\u2069';

/// Drag the input's samples and the output index; the sum follows.
class ConvLabView extends StatefulWidget {
  const ConvLabView(this.block, {super.key});
  final ConvLab block;

  @override
  State<ConvLabView> createState() => _ConvLabViewState();
}

class _ConvLabViewState extends State<ConvLabView> {
  static const _limit = 3;
  late final List<num> _a = [...widget.block.a.v];
  late int _n = (widget.block.corr ? xcorr : conv)(widget.block.a, widget.block.b).start + 2;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final b = widget.block.b;
    final a = Sig(_a, widget.block.a.start);
    final corr = widget.block.corr;
    final out = (corr ? xcorr : conv)(a, b);
    final lo = out.start - 1, hi = out.end + 1;
    final from = corr ? min(lo, lo + b.start) : lo - b.end + 1;
    final to = corr ? max(hi, hi + b.end) : hi;
    // x₂[n−k], or x₂[k−n], as a signal in k.
    final moved = corr ? Sig(b.v, _n + b.start) : Sig([...b.v.reversed], _n - b.end);
    final terms = [
      for (var k = a.start; k <= a.end; k++)
        if (k >= moved.start && k <= moved.end) (a[k], moved[k]),
    ];
    final sum = terms.isEmpty
        ? 'אין חפיפה, ולכן 0'
        : '${terms.map((t) => '${_paren(t.$1)}·${_paren(t.$2)}').join(' + ')} = ${signed(out[_n])}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: noteSide,
          child: Wrap(
            spacing: 18,
            children: [
              PlotKey(pens.input, r'x_1[k]'),
              PlotKey(pens.system, corr ? r'x_2[k-n]' : r'x_2[n-k]'),
            ],
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: StemPlot(
            series: [Series(moved, pens.system, dx: 5), Series(a, pens.input, dx: -5)],
            from: from,
            to: to,
            top: _limit,
            bottom: _limit,

            label: 'x1 הוא ${_a.join(', ')}, גרירה משנה דגימה',
            onSet: (n, v) {
              if (n < a.start || n > a.end) return;
              setState(() => _a[n - a.start] = v);
            },
          ),
        ),
        Padding(
          padding: noteSide,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(ltr('n = ${signed(_n)}'), style: noteText(pens, weight: FontWeight.w700)),
              const SizedBox(width: 16),
              Expanded(
                child: Text(terms.isEmpty ? sum : ltr(sum), style: noteText(pens, size: 16)),
              ),
            ],
          ),
        ),
        Padding(
          padding: noteSide,
          child: PlotKey(pens.plum, corr ? r'(x_1\bar{*}x_2)[n]' : r'(x_1*x_2)[n]'),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: StemPlot.fit(
            [Series(out, pens.plum, faded: true)],
            from: from,
            to: to,
            row: square / 2,
            picked: _n,
            label: 'הפלט, n הוא $_n',
            onPick: (n) => setState(() => _n = n.clamp(lo, hi)),
          ),
        ),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Padding(
            padding: const EdgeInsets.only(right: margin),
            child: Slider(
              min: lo.toDouble(),
              max: hi.toDouble(),
              divisions: hi - lo,
              value: _n.toDouble(),
              label: 'n = $_n',
              onChanged: (v) => setState(() => _n = v.round()),
            ),
          ),
        ),
      ],
    );
  }

  static String _paren(num v) => v < 0 ? '(${signed(v)})' : '$v';
}

/// The colour and name of a signal, on one line of the page.
class PlotKey extends StatelessWidget {
  const PlotKey(this.color, this.name, {super.key});
  final Color color;
  final String name;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: square,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(radius: 5.5, backgroundColor: color),
        const SizedBox(width: 8),
        inlineMath(name, TextStyle(fontSize: 17, color: Pens.of(context).ink)),
      ],
    ),
  );
}
