import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// One square of the paper, about 5 mm on a phone, like the real thing.
/// Every line of text is one square high and every sample sits on a crossing.
const square = 28.0;

/// The ruled margin on the right, where numbers and marks go.
const margin = 32.0;

/// Where text runs: past the margin line, short of the page's edge.
const noteSide = EdgeInsetsDirectional.only(start: margin + 10, end: 18);

/// A page on a wide screen is no wider than this.
const widest = 620.0;

TextStyle noteTitle(Pens p, [double size = 27]) => TextStyle(
  fontSize: size,
  height: square * 1.5 / size,
  fontWeight: FontWeight.w700,
  color: p.ink,
);

TextStyle noteText(Pens p, {Color? color, double size = 17, FontWeight? weight}) =>
    TextStyle(fontSize: size, height: square / size, color: color ?? p.ink, fontWeight: weight);

/// What belongs to the page but sits outside it: over a wide window it stays as
/// wide as the page.
class PageWide extends StatelessWidget {
  const PageWide({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: widest),
      child: child,
    ),
  );
}

/// A squared page that scrolls with what is written on it.
class NotePage extends StatelessWidget {
  const NotePage({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => SingleChildScrollView(
      child: CustomPaint(
        painter: _Squares(Pens.of(context)),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: box.maxHeight, minWidth: box.maxWidth),
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: min(box.maxWidth, widest),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [for (final c in children) Snap(child: c)],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Squares extends CustomPainter {
  const _Squares(this.pens);
  final Pens pens;

  @override
  void paint(Canvas canvas, Size size) {
    final line = (size.width + min(size.width, widest)) / 2 - margin;
    final grid = Paint()..color = pens.grid;
    for (var x = line % square; x < size.width; x += square) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = square; y < size.height; y += square) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    canvas.drawLine(
      Offset(line, 0),
      Offset(line, size.height),
      Paint()
        ..color = pens.rule
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_Squares old) => old.pens != pens;
}

/// Rounds its child's height up to whole squares, so what follows is back on
/// the lines.
class Snap extends SingleChildRenderObjectWidget {
  const Snap({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSnap();
}

class _RenderSnap extends RenderShiftedBox {
  _RenderSnap() : super(null);

  static double _up(double h) => ((h - 0.5) / square).ceil() * square;

  @override
  double computeMinIntrinsicHeight(double width) => _up(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) => _up(super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final s = child?.getDryLayout(constraints) ?? Size.zero;
    return constraints.constrain(Size(s.width, _up(s.height)));
  }

  @override
  void performLayout() {
    child?.layout(constraints, parentUsesSize: true);
    final s = child?.size ?? Size.zero;
    size = constraints.constrain(Size(s.width, _up(s.height)));
  }
}

/// A line with something in the margin beside it.
class MarginRow extends StatelessWidget {
  const MarginRow({super.key, this.mark, required this.child, this.onTap, this.vertical = 0});
  final Widget? mark;
  final Widget child;
  final VoidCallback? onTap;
  final double vertical;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: EdgeInsets.symmetric(vertical: vertical),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: margin,
            height: square,
            child: Center(child: mark),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 10, end: 18),
              child: child,
            ),
          ),
        ],
      ),
    ),
  );
}

/// A box drawn by hand: the sides bow and the corners don't quite agree.
class PenShape extends OutlinedBorder {
  const PenShape({super.side});

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final r = rect;
    return Path()
      ..moveTo(r.left + 6, r.top + 1)
      ..quadraticBezierTo(r.center.dx, r.top - 1, r.right - 4, r.top + 2)
      ..quadraticBezierTo(r.right, r.top + 2, r.right - 1, r.top + 7)
      ..quadraticBezierTo(r.right + 1, r.center.dy, r.right - 2.5, r.bottom - 5)
      ..quadraticBezierTo(r.right - 3, r.bottom, r.right - 9, r.bottom - 1)
      ..quadraticBezierTo(r.center.dx, r.bottom + 1, r.left + 5, r.bottom - 2.5)
      ..quadraticBezierTo(r.left, r.bottom - 2, r.left + 1, r.bottom - 8)
      ..quadraticBezierTo(r.left - 1, r.center.dy, r.left + 2, r.top + 6)
      ..quadraticBezierTo(r.left + 2, r.top + 1, r.left + 6, r.top + 1)
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect.deflate(side.width));

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none) return;
    canvas.drawPath(getOuterPath(rect), side.toPaint());
  }

  @override
  PenShape copyWith({BorderSide? side}) => PenShape(side: side ?? this.side);

  @override
  PenShape scale(double t) => PenShape(side: side.scale(t));
}

/// A stroke of the highlighter behind [child].
class Highlight extends StatelessWidget {
  const Highlight({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Stroke(Pens.of(context).marker),
    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: child),
  );
}

class _Stroke extends CustomPainter {
  const _Stroke(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(1, h * 0.20)
        ..quadraticBezierTo(w * 0.4, h * 0.10, w + 2, h * 0.14)
        ..lineTo(w - 2, h * 0.52)
        ..lineTo(w + 1, h * 0.86)
        ..quadraticBezierTo(w * 0.5, h * 0.94, -2, h * 0.88)
        ..lineTo(2, h * 0.55)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_Stroke old) => old.color != color;
}

/// Two strokes under a page's title.
class PenUnderline extends StatelessWidget {
  const PenUnderline({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _Underline(Pens.of(context).plum),
    child: Padding(padding: const EdgeInsets.only(bottom: 10), child: child),
  );
}

class _Underline extends CustomPainter {
  const _Underline(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.6;
    canvas
      ..drawPath(
        Path()
          ..moveTo(w, h - 7)
          ..quadraticBezierTo(w * 0.5, h - 10, 0, h - 6),
        pen,
      )
      ..drawPath(
        Path()
          ..moveTo(w - 6, h - 1.5)
          ..quadraticBezierTo(w * 0.6, h - 4, w * 0.28, h - 1),
        pen..strokeWidth = 1.8,
      );
  }

  @override
  bool shouldRepaint(_Underline old) => old.color != color;
}

/// The pen's circle around the letter of an answer.
class PenRing extends StatelessWidget {
  const PenRing({super.key, required this.color, required this.child});

  /// Null: not circled.
  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: color == null ? 0 : 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 260),
    builder: (_, t, child) => CustomPaint(
      painter: color == null ? _Printed(Pens.of(context).muted) : _Ring(color!, t),
      child: child,
    ),
    child: child,
  );
}

/// The thin circle that says: this letter can be marked.
class _Printed extends CustomPainter {
  const _Printed(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawCircle(
    size.center(Offset.zero),
    12.5,
    Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke,
  );

  @override
  bool shouldRepaint(_Printed old) => old.color != color;
}

class _Ring extends CustomPainter {
  const _Ring(this.color, this.t);
  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    // A little more than a full turn that drifts outwards, as a hand does.
    final c = size.center(Offset.zero);
    final path = Path();
    const steps = 40;
    for (var i = 0; i <= steps * t; i++) {
      final a = -2.2 + i / steps * 2 * pi * 1.1;
      final r = 12.2 + i / steps * 2.2;
      final p = c + Offset(cos(a) * r * 1.04, sin(a) * r * 0.96);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 2.4,
    );
  }

  @override
  bool shouldRepaint(_Ring old) => old.t != t || old.color != color;
}

/// A scrap taped onto the page, a touch crooked.
class Taped extends StatelessWidget {
  const Taped({super.key, required this.child, this.tilt = -0.009});
  final Widget child;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    Widget tape(double angle) => Transform.rotate(
      angle: angle,
      child: Container(width: 58, height: 19, color: pens.tape),
    );
    return Transform.rotate(
      angle: tilt,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: pens.paper,
              boxShadow: [BoxShadow(color: pens.shade, blurRadius: 5, offset: const Offset(0, 2))],
            ),
            child: child,
          ),
          PositionedDirectional(top: -8, start: 14, child: tape(0.09)),
          PositionedDirectional(top: -9, end: 18, child: tape(-0.06)),
        ],
      ),
    );
  }
}

/// The yellow note stuck on the first page.
class StickyNote extends StatelessWidget {
  const StickyNote({super.key, required this.child, this.tilt = -0.045});
  final Widget child;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    return Transform.rotate(
      angle: tilt,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: pens.sticky,
          boxShadow: [BoxShadow(color: pens.shade, blurRadius: 6, offset: const Offset(-1, 4))],
        ),
        child: child,
      ),
    );
  }
}

/// The dividers at the notebook's edge: the open one is the page itself, the
/// others wait behind it in their own card colours, over the cover.
class DividerTabs extends StatelessWidget {
  const DividerTabs({super.key, required this.labels, required this.at, required this.onTap});
  final List<String> labels;
  final int at;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    return ColoredBox(
      color: pens.cover,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
          child: PageWide(
            child: SizedBox(
              height: 54,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, label) in labels.indexed)
                    Expanded(
                      child: Semantics(
                        button: true,
                        selected: i == at,
                        label: label,
                        excludeSemantics: true,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Material(
                            color: i == at ? pens.paper : pens.dividers[i % pens.dividers.length],
                            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(9)),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => onTap(i),
                              child: SizedBox(
                                height: i == at ? 54 : 48,
                                child: Center(
                                  child: Text(
                                    label,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: pens.ink,
                                      fontWeight: i == at ? FontWeight.w700 : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Name, dots, value: a line of a table of contents.
class Leader extends StatelessWidget {
  const Leader(this.name, this.end, {super.key});
  final Widget name, end;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Row(
      children: [
        // Its own width, so the dots reach all the way across.
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth - 110),
          child: name,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SizedBox(
            height: square,
            child: CustomPaint(painter: _Dots(Pens.of(context).muted)),
          ),
        ),
        const SizedBox(width: 8),
        end,
      ],
    ),
  );
}

class _Dots extends CustomPainter {
  const _Dots(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color.withValues(alpha: 0.6);
    for (var x = size.width - 2; x > 0; x -= 7) {
      canvas.drawCircle(Offset(x, size.height * 0.7), 1.1, p);
    }
  }

  @override
  bool shouldRepaint(_Dots old) => old.color != color;
}

extension Turn on PageController {
  void turn(BuildContext context, int to) {
    if (MediaQuery.disableAnimationsOf(context)) {
      jumpToPage(to);
    } else {
      animateToPage(to, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
    }
  }
}

/// The notebook held open: where you are, a page, and one button under it.
/// With a keyboard, the arrows turn the pages and move along them.
class OpenBook extends StatefulWidget {
  const OpenBook({
    super.key,
    required this.pages,
    required this.at,
    required this.count,
    required this.onPage,
    required this.page,
    required this.screen,
    this.action,
    required this.button,
  });
  final PageController pages;
  final int at, count;
  final ValueChanged<int> onPage;
  final Widget Function(int i) page;

  /// Around what gets photographed for Claude.
  final GlobalKey screen;
  final Widget? action;
  final Widget button;

  @override
  State<OpenBook> createState() => _OpenBookState();
}

class _OpenBookState extends State<OpenBook> {
  final _keys = FocusNode();
  final _scrolls = <int, ScrollController>{};

  @override
  void dispose() {
    _keys.dispose();
    for (final s in _scrolls.values) {
      s.dispose();
    }
    super.dispose();
  }

  void _turn(int by) {
    final to = widget.at + by;
    if (to >= 0 && to < widget.count) widget.pages.turn(context, to);
  }

  /// Down the page, in parts of what fits in the window.
  void _move(double by) {
    final s = _scrolls[widget.at];
    if (s == null || !s.hasClients) return;
    final p = s.position;
    final to = (p.pixels + by * p.viewportDimension).clamp(0.0, p.maxScrollExtent);
    s.animateTo(to, duration: const Duration(milliseconds: 120), curve: Curves.easeOut);
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      // The way the pages lie: a Hebrew book goes on to the left.
      const SingleActivator(LogicalKeyboardKey.arrowLeft, includeRepeats: false): () => _turn(1),
      const SingleActivator(LogicalKeyboardKey.arrowRight, includeRepeats: false): () => _turn(-1),
      const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(0.2),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-0.2),
      const SingleActivator(LogicalKeyboardKey.pageDown): () => _move(0.85),
      const SingleActivator(LogicalKeyboardKey.pageUp): () => _move(-0.85),
    },
    child: Focus(focusNode: _keys, autofocus: true, child: _book(context)),
  );

  Widget _book(BuildContext context) {
    final OpenBook(:at, :count, :action, :button) = widget;
    final pens = Pens.of(context);
    final where = 'עמוד ${at + 1} מתוך $count';
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: PageWide(
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'סגירה',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                    Text(where, style: TextStyle(fontSize: 15, color: pens.muted)),
                    const Spacer(),
                    action ?? const SizedBox(height: 48),
                  ],
                ),
              ),
            ),
            // The page's top rule, inked over as far as you have read.
            Stack(
              children: [
                Container(height: 3, color: pens.grid),
                AnimatedFractionallySizedBox(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: (at + 1) / count,
                  child: Container(height: 3, color: pens.plum),
                ),
              ],
            ),
            Expanded(
              child: RepaintBoundary(
                key: widget.screen,
                child: ColoredBox(
                  color: pens.paper,
                  child: PageView.builder(
                    controller: widget.pages,
                    itemCount: count,
                    onPageChanged: (i) {
                      // A knob on the last page may have had the keys.
                      _keys.requestFocus();
                      widget.onPage(i);
                    },
                    itemBuilder: (context, i) => PrimaryScrollController(
                      controller: _scrolls.putIfAbsent(i, ScrollController.new),
                      automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
                      child: widget.page(i),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: PageWide(
                child: SizedBox(width: double.infinity, child: button),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
