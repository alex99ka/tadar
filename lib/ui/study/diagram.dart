import 'dart:math';

import 'package:flutter/material.dart' hide Step;

import '../../study/model.dart';
import '../theme.dart';
import 'notebook.dart';
import 'rich.dart';

const _boxW = 46.0, _boxH = square, _gainW = 32.0, _wire = 22.0, _fork = 18.0, _node = 7.0;

/// How far a piece reaches: along the wire, above it and below it.
(double, double, double) _size(Wire w) {
  switch (w) {
    case Box():
      return (_boxW, _boxH / 2, _boxH / 2);
    case Gain():
      return (_gainW, 17, 17);
    case Chain(:final parts):
      final all = [for (final p in parts) _size(p)];
      return (
        all.fold(_wire * (all.length - 1), (s, p) => s + p.$1),
        all.map((p) => p.$2).reduce(max),
        all.map((p) => p.$3).reduce(max),
      );
    case Parallel(:final paths):
      final all = [for (final p in paths) _size(p)];
      final h = all.fold(square / 2 * (all.length - 1), (s, p) => s + p.$2 + p.$3);
      return (all.map((p) => p.$1).reduce(max) + 2 * _fork + _wire + _node, h / 2, h / 2);
  }
}

/// A block diagram, drawn by ruler. It shrinks when it is wider than the page.
class DiagramView extends StatelessWidget {
  const DiagramView(this.block, {super.key});
  final Diagram block;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final (w, up, down) = _size(block.body);
    final framed = block.frame.isNotEmpty;
    final pad = framed ? 12.0 : 4.0;
    Widget end(String tex) =>
        tex.isEmpty ? const SizedBox(width: 4) : inlineMath(tex, noteText(pens));
    return Padding(
      padding: noteSide.add(const EdgeInsets.symmetric(vertical: 10)),
      child: Semantics(
        label: 'דיאגרמת בלוקים: ${block.body.tex}',
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            heightFactor: 1,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      end(block.input),
                      const SizedBox(width: 6),
                      CustomPaint(
                        size: Size(w + 2 * (_wire + pad), up + down + 2 * pad),
                        painter: _DiagramPainter(
                          block.body,
                          Offset(0, up + pad),
                          pad,
                          framed,
                          pens,
                        ),
                      ),
                      const SizedBox(width: 6),
                      end(block.output),
                    ],
                  ),
                  if (framed) inlineMath(block.frame, noteText(pens)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DiagramPainter extends CustomPainter {
  _DiagramPainter(this.body, this.start, this.pad, this.framed, this.pens);
  final Wire body;
  final Offset start;
  final double pad;
  final bool framed;
  final Pens pens;

  late final _pen = Paint()
    ..color = pens.ink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round;
  late final _edge = Paint()
    ..color = pens.system
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2;

  @override
  void paint(Canvas canvas, Size size) {
    if (framed) {
      final r = Rect.fromLTRB(_wire / 2, 1, size.width - _wire / 2, size.height - 1);
      final corners = [r.topLeft, r.topRight, r.bottomRight, r.bottomLeft, r.topLeft];
      final dash = Paint()
        ..color = pens.muted
        ..strokeWidth = 1.4;
      for (var i = 0; i < 4; i++) {
        final d = corners[i + 1] - corners[i];
        for (var s = 0.0; s < d.distance; s += 9) {
          final u = d / d.distance;
          canvas.drawLine(corners[i] + u * s, corners[i] + u * min(s + 5, d.distance), dash);
        }
      }
    }
    final from = start + Offset(_wire + pad, 0);
    _into(canvas, body, start, from);
    final to = _draw(canvas, body, from);
    _arrow(canvas, to, to + Offset(_wire + pad, 0));
  }

  /// Draws [w] with its wire entering at [at]; returns where the wire leaves.
  Offset _draw(Canvas canvas, Wire w, Offset at) {
    final (width, up, _) = _size(w);
    final out = at + Offset(width, 0);
    switch (w) {
      case Box(:final name):
        final r = Rect.fromLTWH(at.dx, at.dy - _boxH / 2, _boxW, _boxH);
        canvas
          ..drawRect(r, Paint()..color = pens.paper)
          ..drawRect(r, _edge);
        _name(canvas, name, r.center, italic: true);
      case Gain(:final by):
        final triangle = Path()
          ..addPolygon([at - const Offset(0, 17), at + const Offset(0, 17), out], true);
        canvas
          ..drawPath(triangle, Paint()..color = pens.paper)
          ..drawPath(triangle, _edge);
        _name(canvas, '$by'.replaceAll('-', '\u2212'), at + const Offset(11, 0));
      case Chain(:final parts):
        var here = at;
        for (final (i, p) in parts.indexed) {
          if (i > 0) {
            _into(canvas, p, here, here + const Offset(_wire, 0));
            here += const Offset(_wire, 0);
          }
          here = _draw(canvas, p, here);
        }
      case Parallel(:final paths):
        final node = out - const Offset(_node, 0);
        final fork = at + const Offset(_fork, 0);
        canvas.drawLine(at, fork, _pen);
        var top = at.dy - up;
        for (final p in paths) {
          final (w1, u1, d1) = _size(p);
          final y = top + u1;
          final longest = width - 2 * _fork - _wire - _node;
          final into = Offset(fork.dx + _wire + (longest - w1) / 2, y);
          canvas.drawLine(fork, Offset(fork.dx, y), _pen);
          _into(canvas, p, Offset(fork.dx, y), into);
          final end = _draw(canvas, p, into);
          canvas.drawLine(end, Offset(node.dx, y), _pen);
          // Straight through the middle, or down and up into the sum.
          final side = (at.dy - y).sign;
          _arrow(
            canvas,
            side == 0 ? end : Offset(node.dx, y),
            node - Offset(side == 0 ? _node : 0, side * _node),
          );
          top += u1 + d1 + square / 2;
        }
        canvas
          ..drawCircle(node, _node, Paint()..color = pens.paper)
          ..drawCircle(node, _node, _pen)
          ..drawLine(node - const Offset(4, 0), node + const Offset(4, 0), _pen)
          ..drawLine(node - const Offset(0, 4), node + const Offset(0, 4), _pen);
    }
    return out;
  }

  /// An arrow into a box; a plain line where the wire only forks.
  void _into(Canvas canvas, Wire w, Offset from, Offset to) =>
      (w is Chain ? w.parts.first : w) is Parallel
      ? canvas.drawLine(from, to, _pen)
      : _arrow(canvas, from, to);

  void _arrow(Canvas canvas, Offset from, Offset to) {
    final d = (to - from) / (to - from).distance;
    final side = Offset(-d.dy, d.dx) * 4;
    canvas
      ..drawLine(from, to, _pen)
      ..drawLine(to - d * 6 + side, to, _pen)
      ..drawLine(to - d * 6 - side, to, _pen);
  }

  void _name(Canvas canvas, String text, Offset center, {bool italic = false}) {
    final t = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: italic ? 19 : 15,
          color: pens.ink,
          fontFamily: 'packages/flutter_math_fork/KaTeX_${italic ? 'Math' : 'Main'}',
          fontStyle: italic ? FontStyle.italic : null,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    t.paint(canvas, center - Offset(t.width / 2, t.height / 2));
    t.dispose();
  }

  @override
  bool shouldRepaint(_DiagramPainter old) => true;
}
