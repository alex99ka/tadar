import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../../study/dsp.dart';
import '../../study/model.dart';
import '../theme.dart';
import 'notebook.dart';
import 'plots.dart';
import 'rich.dart';

/// One piece of a card. Drawings and scraps use the whole page, text keeps to
/// its side of the margin. Each piece starts on a line of the paper.
class BlockView extends StatelessWidget {
  const BlockView(this.block, {super.key, this.skip});
  final Block block;
  final Term? skip;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    return Snap(
      child: switch (block) {
        P(:final text) => Padding(
          padding: noteSide.add(const EdgeInsets.only(bottom: 10)),
          child: Rich(text, skip: skip),
        ),
        M(:final tex, :final note) => Padding(
          padding: noteSide,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MathLine(tex),
              if (note != null) Text(note, style: noteText(pens, size: 15, color: pens.muted)),
            ],
          ),
        ),
        Stems b => StemsView(b),
        Shot b => ShotView(b),
        LongMul b => LongMulView(b),
        ConvLab b => ConvLabView(b),
        Steps b => StepsView(b),
      },
    );
  }
}

/// A display formula; a wide one shrinks to the screen.
class MathLine extends StatelessWidget {
  const MathLine(this.tex, {super.key});
  final String tex;

  @override
  Widget build(BuildContext context) {
    final ink = Pens.of(context).ink;
    Widget math = Math.tex(
      tex,
      textStyle: TextStyle(fontSize: 20, color: ink),
      onErrorFallback: (e) => Text('⚠ $tex'),
    );
    // The package paints a table's rules black, whatever the text colour.
    if (tex.contains(r'\begin{array}')) {
      math = ColorFiltered(colorFilter: ColorFilter.mode(ink, BlendMode.srcIn), child: math);
    }
    return Snap(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 2 * square),
          child: Center(
            heightFactor: 1,
            child: FittedBox(fit: BoxFit.scaleDown, child: math),
          ),
        ),
      ),
    );
  }
}

class StemsView extends StatefulWidget {
  const StemsView(this.block, {super.key});
  final Stems block;

  @override
  State<StemsView> createState() => _StemsViewState();
}

class _StemsViewState extends State<StemsView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final rows = widget.block.rows;
    var from = [for (final r in rows) r.sig.start, 0].reduce((a, b) => a < b ? a : b);
    var to = [for (final r in rows) r.sig.end, 0].reduce((a, b) => a > b ? a : b);
    while (to - from < 7) {
      to++;
      if (to - from < 7) from--;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final r in rows) _row(pens, r, from, to),
        if (widget.block.caption != null)
          Padding(
            padding: noteSide,
            child: Text(widget.block.caption!, style: noteText(pens, size: 15, color: pens.muted)),
          ),
      ],
    );
  }

  Widget _row(Pens pens, StemRow r, int from, int to) {
    final plot = StemPlot.fit(
      [Series(r.sig, inkColor(pens, r.ink))],
      from: from,
      to: to,
      picked: _picked,
      label: 'גרף דגימות: ${seqTex(r.sig)}',
      onPick: (n) => setState(() => _picked = n == _picked ? null : n),
    );
    // The name goes over the side whose samples leave room for it.
    bool full(int a, int b) =>
        [for (var n = a; n <= b; n++) r.sig[n]].any((v) => v > (plot.top - 0.4) * plot.step);
    final right = !full(to - 3, to), left = !full(from, from + 3);
    final key = PlotKey(inkColor(pens, r.ink), '${r.name}[n]');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!right && !left) Padding(padding: noteSide, child: key),
        Stack(
          children: [
            Directionality(textDirection: TextDirection.ltr, child: plot),
            if (right || left)
              PositionedDirectional(
                top: 0,
                start: right ? noteSide.start : null,
                end: right ? null : noteSide.end,
                child: key,
              ),
          ],
        ),
      ],
    );
  }
}

/// The notebook at night: lightness inverted and hue kept (CSS invert +
/// hue-rotate 180), squeezed so white lands on [Pens.dark]'s paper.
const _night = ColorFilter.matrix([
  0.484, -1.206, -0.121, 0, 242, //
  -0.359, -0.363, -0.121, 0, 240, //
  -0.359, -1.206, 0.722, 0, 245, //
  0, 0, 0, 1, 0,
]);

class ShotView extends StatelessWidget {
  const ShotView(this.shot, {super.key});
  final Shot shot;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    Widget image = Image.asset(
      'assets/notebook/${shot.name}.webp',
      semanticLabel: 'צילום מהמחברת, ${shot.source}',
      fit: BoxFit.fitWidth,
    );
    if (Theme.of(context).brightness == Brightness.dark) {
      image = ColorFiltered(colorFilter: _night, child: image);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 18, 10, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Taped(
            child: Padding(
              padding: const EdgeInsets.all(5),
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => Scaffold(
                      appBar: AppBar(title: Text(shot.source)),
                      body: InteractiveViewer(maxScale: 6, child: Center(child: image)),
                    ),
                  ),
                ),
                child: image,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: margin, end: 8, top: 10),
            child: Text(
              [?shot.caption, shot.source].join('. '),
              style: noteText(pens, size: 15, color: pens.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class StepsView extends StatefulWidget {
  const StepsView(this.block, {super.key});
  final Steps block;

  @override
  State<StepsView> createState() => _StepsViewState();
}

class _StepsViewState extends State<StepsView> {
  int _shown = 0;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final steps = widget.block.steps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: noteSide,
          child: Snap(child: MarkLabel(Mark.solution)),
        ),
        for (final (i, s) in steps.take(_shown).indexed)
          MarginRow(
            mark: Text(
              '${i + 1}',
              style: noteText(pens, color: pens.plum, weight: FontWeight.w700),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Snap(child: Rich(s.text)),
                if (s.tex != null) MathLine(s.tex!),
              ],
            ),
          ),
        if (_shown < steps.length)
          Padding(
            padding: noteSide.add(const EdgeInsets.symmetric(vertical: 4)),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => setState(() => _shown++),
                child: Text(_shown == 0 ? 'נסה לבד, ואז הצג צעד ראשון' : 'הצעד הבא'),
              ),
            ),
          ),
      ],
    );
  }
}

/// The notebook's own words, marked the way the notebook marks them:
/// theorems under the highlighter, solutions underlined, the rest in plum.
class MarkLabel extends StatelessWidget {
  const MarkLabel(this.mark, {super.key});
  final Mark mark;

  @override
  Widget build(BuildContext context) {
    final p = Pens.of(context);
    final style = noteText(p, weight: FontWeight.w500);
    return switch (mark) {
      Mark.theorem || Mark.definition => Highlight(child: Text(mark.label, style: style)),
      Mark.solution => PenUnderline(child: Text(mark.label, style: style)),
      _ => Text(mark.label, style: style.copyWith(color: p.plum)),
    };
  }
}
