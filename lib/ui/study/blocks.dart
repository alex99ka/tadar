import 'dart:math';

import 'package:flutter/material.dart' hide Step;
import 'package:flutter_math_fork/flutter_math.dart';

import '../../study/dsp.dart';
import '../../study/model.dart';
import '../theme.dart';
import 'diagram.dart';
import 'graph.dart';
import 'notebook.dart';
import 'plots.dart';
import 'rich.dart';

/// One piece of a card. Drawings and scraps use the whole page, text keeps to
/// its side of the margin. Each piece starts on a line of the paper.
class BlockView extends StatelessWidget {
  const BlockView(this.block, {super.key, this.skip, this.open = false});
  final Block block;
  final Term? skip;

  /// Steps all at once, under a heading of the page's own.
  final bool open;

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
              if (note != null)
                Rich(note, links: false, style: noteText(pens, size: 15, color: pens.muted)),
            ],
          ),
        ),
        Stems b => StemsView(b),
        Dft b => DftView(b),
        Diagram b => DiagramView(b),
        Shot b => ShotView(b),
        LongMul b => LongMulView(b, shown: open ? b.b.v.length : 0),
        ConvLab b => ConvLabView(b),
        Steps b => StepsView(b, open: open),
        Graph b => GraphView(b),
        Plane b => PlaneView(b),
        Grid b => GridBlockView(b),
        Code b => CodeView(b),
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
            child: Rich(
              widget.block.caption!,
              links: false,
              style: noteText(pens, size: 15, color: pens.muted),
            ),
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
      row: widget.block.tall ? 2 * square : square,
      valueLabel: widget.block.tall ? fracLabel : null,
      label: 'גרף דגימות: ${seqTex(r.sig)}',
      onPick: (n) => setState(() => _picked = n == _picked ? null : n),
    );
    // The name goes over the last samples if they leave room, else above.
    final room = [for (var n = to - 3; n <= to; n++) r.sig[n]]
        .every((v) => v <= (plot.top - 0.4) * plot.step);
    final key = PlotKey(inkColor(pens, r.ink), '${r.name}[n]');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!room) Padding(padding: noteSide, child: key),
        Stack(
          children: [
            Directionality(textDirection: TextDirection.ltr, child: plot),
            if (room) PositionedDirectional(top: 0, start: noteSide.start, child: key),
          ],
        ),
      ],
    );
  }
}

/// Magnitude and phase, picked together.
class DftView extends StatefulWidget {
  const DftView(this.block, {super.key});
  final Dft block;

  @override
  State<DftView> createState() => _DftViewState();
}

class _DftViewState extends State<DftView> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final color = Pens.of(context).input;
    final b = widget.block;
    final name = '\\mathcal{F}_{${b.name}}[k]';
    void pick(int k) => setState(() => _picked = k == _picked ? null : k);
    Series row(num Function(Cx) of) => Series(
      Sig([for (var k = b.from; k <= b.to; k++) of(b[k])], b.from),
      color,
      period: b.period,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _name(color, '|$name|'),
          StemPlot.fit(
            [row(mag)],
            from: b.from,
            to: b.to,
            picked: _picked,
            onPick: pick,
            valueLabel: rootLabel,
            label: 'גודל ה-DFT',
          ),
          _name(color, '\\mathrm{Arg}($name)'),
          StemPlot(
            series: [row((z) => phase(z) / pi * 2)],
            from: b.from,
            to: b.to,
            top: 2,
            bottom: 2,
            picked: _picked,
            onPick: pick,
            axisLabel: (v) => piLabel(v / 2),
            valueLabel: (v) => angleLabel(v / 2 * pi),
            label: 'פאזת ה-DFT',
          ),
        ],
      ),
    );
  }

  Widget _name(Color color, String tex) => Padding(
    padding: noteSide,
    child: Align(
      alignment: Alignment.centerRight,
      child: Directionality(textDirection: TextDirection.rtl, child: PlotKey(color, tex)),
    ),
  );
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
            child: Rich(
              [?shot.caption, shot.source].join('. '),
              links: false,
              style: noteText(pens, size: 15, color: pens.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// Python on the page: one line of code to a line of paper, always from the left.
class CodeView extends StatelessWidget {
  const CodeView(this.block, {super.key});
  final Code block;

  static final _words = RegExp(r'(#.*)|\b(def|return|for|in|if|import|from|as)\b');

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final style = noteText(
      pens,
      size: 15,
    ).copyWith(fontFamily: 'packages/flutter_math_fork/KaTeX_Typewriter');
    List<TextSpan> marked(String line) {
      final spans = <TextSpan>[];
      line.splitMapJoin(
        _words,
        onMatch: (m) {
          final color = m[1] == null ? pens.plum : pens.muted;
          spans.add(
            TextSpan(
              text: m[0],
              style: TextStyle(color: color),
            ),
          );
          return '';
        },
        onNonMatch: (s) {
          spans.add(TextSpan(text: s));
          return '';
        },
      );
      return spans;
    }

    Widget lines(String text, {required bool code}) => Align(
      alignment: Alignment.centerLeft,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final line in text.split('\n'))
              Text.rich(
                TextSpan(children: code ? marked(line) : null, text: code ? null : line),
                softWrap: false,
                style: code ? style : style.copyWith(color: pens.plum),
              ),
          ],
        ),
      ),
    );
    return Padding(
      padding: noteSide.add(const EdgeInsets.only(bottom: square / 2)),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Snap(child: lines(block.text, code: true)),
            if (block.out case final out?) ...[
              Align(
                alignment: Alignment.centerRight,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text('מודפס:', style: noteText(pens, size: 15, color: pens.muted)),
                ),
              ),
              Snap(child: lines(out, code: false)),
            ],
          ],
        ),
      ),
    );
  }
}

class StepsView extends StatefulWidget {
  const StepsView(this.block, {super.key, this.open = false});
  final Steps block;
  final bool open;

  @override
  State<StepsView> createState() => _StepsViewState();
}

class _StepsViewState extends State<StepsView> {
  late int _shown = widget.open ? widget.block.steps.length : 0;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final steps = widget.block.steps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.open)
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
                child: Text(_shown == 0 ? 'לנסות לבד, ואז הצעד הראשון' : 'הצעד הבא'),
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
