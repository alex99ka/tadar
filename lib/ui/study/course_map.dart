import 'package:flutter/material.dart';

import '../../study/content/course.dart';
import '../../study/model.dart';
import '../../study/progress.dart';
import '../theme.dart';
import 'notebook.dart';

/// The course as a signal: one sample per lesson, as tall as it matters in
/// the exam. It slides sideways like a fold-out strip. Tapping a sample picks
/// its lesson. A line stands where the plan wants to be tonight.
class CourseMap extends StatefulWidget {
  const CourseMap({super.key, required this.picked, required this.onPick, this.goal});
  final Lesson picked;

  /// Lessons the plan wants done by tonight.
  final int? goal;
  final ValueChanged<Lesson> onPick;

  @override
  State<CourseMap> createState() => _CourseMapState();
}

class _CourseMapState extends State<CourseMap> with SingleTickerProviderStateMixin {
  static const _w = square, _pad = square * 0.5, _zero = square * 5;
  late final _grow = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
  ScrollController? _scroll;

  @override
  void dispose() {
    _grow.dispose();
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = _pad * 2 + lessons.length * _w;
      _scroll ??= ScrollController(
        initialScrollOffset: (_pad + widget.picked.n * _w - box.maxWidth / 2).clamp(
          0,
          (width - box.maxWidth).clamp(0, double.infinity),
        ),
      );
      if (MediaQuery.disableAnimationsOf(context)) {
        _grow.value = 1;
      } else if (_grow.isDismissed) {
        _grow.forward();
      }
      return Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          child: Semantics(
            label:
                'מפת הקורס: ${Progress.instance.done.length} מתוך '
                '${lessons.length} שיעורים הושלמו. הרשימה המלאה למטה.',
            child: GestureDetector(
              onTapDown: (d) => widget.onPick(
                lessonAt(
                  ((d.localPosition.dx - _pad) / _w).floor().clamp(0, lessons.length - 1) + 1,
                ),
              ),
              child: CustomPaint(
                size: Size(width < box.maxWidth ? box.maxWidth : width, _zero + 2 * square),
                painter: _MapPainter(widget.picked, widget.goal, Pens.of(context), _grow, {
                  ...Progress.instance.done,
                }),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.picked, this.goal, this.pens, this.grow, this.done) : super(repaint: grow);
  final Lesson picked;
  final int? goal;
  final Pens pens;
  final Animation<double> grow;
  final Set<int> done;

  static const _w = square, _pad = _CourseMapState._pad, zero = _CourseMapState._zero;

  /// In squares: background, useful, must.
  static const _tall = [0, 1, 2.5, 4];

  @override
  void paint(Canvas canvas, Size size) {
    double x(int n) => _pad + (n - 0.5) * _w;
    canvas.drawRect(Offset.zero & size, Paint()..color = pens.paper);
    final grid = Paint()..color = pens.grid;
    for (var gx = 0.0; gx < size.width; gx += _w) {
      canvas.drawLine(Offset(gx, 0), Offset(gx, size.height), grid);
    }
    for (var gy = 0.0; gy <= size.height; gy += _w) {
      canvas.drawLine(Offset(0, gy), Offset(size.width, gy), grid);
    }
    canvas.drawRect(
      Rect.fromLTRB(x(picked.n) - _w / 2, 0, x(picked.n) + _w / 2, zero),
      Paint()..color = pens.marker.withValues(alpha: 0.75),
    );
    canvas.drawLine(
      const Offset(8, zero),
      Offset(size.width - 8, zero),
      Paint()
        ..color = pens.ink
        ..strokeWidth = 1.6,
    );

    for (final c in course) {
      final first = c.lessons.first.n;
      canvas.drawLine(
        Offset(x(first) - _w / 2, zero),
        Offset(x(first) - _w / 2, zero + 1.4 * square),
        Paint()
          ..color = pens.ink
          ..strokeWidth = 1.2,
      );
      final t = TextPainter(
        text: TextSpan(
          text: c.title,
          style: TextStyle(
            fontFamily: 'Rubik',
            fontSize: 15,
            color: pens.ink,
            backgroundColor: pens.paper,
          ),
        ),
        textDirection: TextDirection.rtl,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: c.lessons.length * _w - 10);
      t.paint(canvas, Offset(x(first) - _w / 2 + 8, zero + square * 0.5));
      t.dispose();
    }

    for (final l in lessons) {
      // Each sample starts a little after the one before it.
      final p = Curves.easeOutCubic.transform(
        ((grow.value * 1.6) - 0.6 * l.n / lessons.length).clamp(0.0, 1.0),
      );
      final at = Offset(x(l.n), zero - _tall[l.weight.height] * _w * p);
      final on = done.contains(l.n);
      final color = on
          ? pens.plum
          : l.ready
          ? pens.ink
          : pens.muted.withValues(alpha: 0.55);
      canvas.drawLine(
        Offset(at.dx, zero),
        at,
        Paint()
          ..color = color
          ..strokeWidth = on || l.n == picked.n ? 3 : 2,
      );
      canvas.drawCircle(at, 6.5, Paint()..color = pens.paper);
      if (on || l.ready) {
        canvas.drawCircle(at, 5, Paint()..color = color);
      } else {
        canvas.drawCircle(
          at,
          4,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.8,
        );
      }
    }

    if (goal case final n?) {
      final at = x(n) + _w / 2;
      canvas.drawLine(
        Offset(at, 0),
        Offset(at, zero),
        Paint()
          ..color = pens.system
          ..strokeWidth = 2.4,
      );
      final t = TextPainter(
        text: TextSpan(
          text: 'היום',
          style: TextStyle(
            fontFamily: 'Rubik',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: pens.ink,
            backgroundColor: pens.paper,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      t.paint(canvas, Offset(n > 1 ? at - t.width - 6 : at + 6, 3));
      t.dispose();
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.picked != picked ||
      old.goal != goal ||
      old.pens != pens ||
      old.done.length != done.length;
}
