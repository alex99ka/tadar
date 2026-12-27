import 'dart:math' show max;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../../study/content/terms.dart';
import '../../study/model.dart';
import '../theme.dart';
import 'notebook.dart';
import 'plots.dart' show ltr;
import 'term_sheet.dart';

/// Maths inside a Hebrew line stays left to right. Inside a paragraph the
/// paragraph already scales it for the reader's font size ([scaled] false).
Widget inlineMath(String tex, TextStyle style, {bool scaled = true}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Math.tex(
    tex,
    mathStyle: MathStyle.text,
    textScaleFactor: scaled ? null : 1,
    // Colour and size only: a weight would turn the letters upright.
    textStyle: TextStyle(color: style.color, fontSize: (style.fontSize ?? 16) * 1.08),
    onErrorFallback: (e) => Text('⚠ $tex', style: style),
  ),
);

/// A formula inside a sentence. A long chain may break before an equals sign,
/// and continues on the next line from the left.
class SentenceMath extends StatelessWidget {
  const SentenceMath(this.tex, this.style, {super.key});
  final String tex;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final sides = equalSides(tex);
    if (tex.length < 24 || sides.length < 2) return _piece(tex);
    return Wrap(
      textDirection: TextDirection.ltr,
      children: [
        for (final (i, side) in sides.indexed)
          // The same height for all, so they share a baseline.
          _piece('\\vphantom{$tex}${i == 0 ? '' : '{}='}$side'),
      ],
    );
  }

  /// What still doesn't fit shrinks.
  Widget _piece(String tex) =>
      FittedBox(fit: BoxFit.scaleDown, child: inlineMath(tex, style, scaled: false));
}

/// The parts of `a=b=c`, without splitting inside braces or |bars|.
List<String> equalSides(String tex) {
  final out = [''];
  var depth = 0;
  for (final m in RegExp(r'\\[a-zA-Z]+|\\.|.').allMatches(tex)) {
    final s = m[0]!;
    if (s == '{' || s == r'\left') depth++;
    if (s == '}' || s == r'\right') depth--;
    depth == 0 && s == '=' ? out.add('') : out.last += s;
  }
  return out;
}

/// Hebrew text with `$maths$`, `**bold**`, and every known concept linked to
/// its short definition. [skip] is a term not to link (inside its own page).
class Rich extends StatefulWidget {
  const Rich(this.text, {super.key, this.style, this.links = true, this.skip});

  final String text;
  final TextStyle? style;
  final bool links;
  final Term? skip;

  @override
  State<Rich> createState() => _RichState();
}

class _RichState extends State<Rich> {
  // A whole word around its formulas ("ל-$n$:"), or a bold stretch.
  static final _marks = RegExp(r'(?:[^\s$*]*\$[^$]+\$)+[^\s$*]*|\*\*(.+?)\*\*');
  final _taps = <TapGestureRecognizer>[];

  void _dropTaps() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _dropTaps();
    super.dispose();
  }

  List<InlineSpan> _spans(String text, TextStyle style) {
    final out = <InlineSpan>[];
    var at = 0;
    for (final m in _marks.allMatches(text)) {
      out.addAll(_words(text.substring(at, m.start), style));
      if (m[1] != null) {
        out.add(TextSpan(children: _spans(m[1]!, style.copyWith(fontWeight: FontWeight.w700))));
      } else {
        out
          ..add(_filler)
          ..add(
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: _word(m[0]!, style),
            ),
          )
          ..add(_filler)
          ..add(_filler);
      }
      at = m.end;
    }
    return out..addAll(_words(text.substring(at), style));
  }

  static const _filler = WidgetSpan(
    alignment: PlaceholderAlignment.baseline,
    baseline: TextBaseline.alphabetic,
    child: SizedBox.shrink(),
  );

  /// The engine would break a line between a formula and its colon.
  static Widget _word(String word, TextStyle style) {
    final parts = word.split(r'$');
    if (parts.length == 3 && parts.first.isEmpty && parts.last.isEmpty) {
      return SentenceMath(parts[1], style);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        for (final (i, part) in parts.indexed)
          if (i.isOdd)
            Flexible(child: SentenceMath(part, style))
          else if (part.isNotEmpty)
            Text(part, style: style, textScaler: TextScaler.noScaling),
      ],
    );
  }

  /// "Low-Pass" stays in one piece: a word joiner after its hyphen.
  static final _hyphen = RegExp(r'(?<=[A-Za-z])-(?=[A-Za-z])');
  static String _whole(String s) => s.replaceAll(_hyphen, '-\u2060');

  static final _hertz = RegExp(r'\d[\d.,]* k?Hz');

  List<InlineSpan> _words(String text, TextStyle style) {
    text = text.replaceAllMapped(_hertz, (m) => ltr(m[0]!));
    if (!widget.links) return [TextSpan(text: _whole(text), style: style)];
    final plum = Pens.of(context).plum;
    final out = <InlineSpan>[];
    var at = 0;
    for (final m in termPattern.allMatches(text)) {
      final term = termOf(m);
      if (term.id == widget.skip?.id) continue;
      final from = m.start + m[1]!.length;
      final tap = TapGestureRecognizer()..onTap = () => showTerm(context, term);
      _taps.add(tap);
      out
        ..add(TextSpan(text: _whole(text.substring(at, from)), style: style))
        ..add(
          TextSpan(
            text: _whole(m[2]!),
            recognizer: tap,
            semanticsLabel: '${m[2]}, הגדרה',
            style: style.copyWith(
              decoration: TextDecoration.underline,
              decorationColor: plum,
              decorationThickness: 1.6,
            ),
          ),
        );
      at = m.end;
    }
    return out..add(TextSpan(text: _whole(text.substring(at)), style: style));
  }

  @override
  Widget build(BuildContext context) {
    _dropTaps();
    final style = widget.style ?? noteText(Pens.of(context));
    return _HebrewText(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style.merge(style),
        children: _spans(widget.text, style),
      ),
      textScaler: MediaQuery.textScalerOf(context),
      // A formula doesn't push its line off the squares.
      strutStyle: StrutStyle.fromTextStyle(style, fontFamily: 'Rubik', forceStrutHeight: true),
    );
  }
}

/// RichText whose inline widgets sit where the sentence puts them. In a
/// right-to-left line the engine lays placeholders out backwards: the first
/// one gets the leftmost place and that place's width (test/rich_test.dart).
/// So each line's sizes go in reversed, and so do the places that come back.
/// A swapped size could also let a line's first word slip back up a line, so
/// the empty filler before that word takes up the rest of the line above.
/// The two fillers after a formula each take a whole line when it is so tall
/// that it hangs over the lines below.
/// Drop this once Flutter orders them itself.
class _HebrewText extends RichText {
  _HebrewText({required super.text, super.textScaler, super.strutStyle})
    : super(textDirection: TextDirection.rtl);

  @override
  RenderParagraph createRenderObject(BuildContext context) => _HebrewParagraph(
    text,
    textDirection: TextDirection.rtl,
    textScaler: textScaler,
    strutStyle: strutStyle,
    locale: Localizations.maybeLocaleOf(context),
  );
}

class _HebrewParagraph extends RenderParagraph {
  _HebrewParagraph(
    super.text, {
    required super.textDirection,
    super.textScaler,
    super.strutStyle,
    super.locale,
  });

  /// Filler, formula, filler, filler.
  static const _perFormula = 4;

  /// Which of the engine's places each formula takes.
  List<int> _place = const [];

  @override
  List<PlaceholderDimensions> layoutInlineChildren(
    double maxWidth,
    ChildLayouter layoutChild,
    ChildBaselineGetter getChildBaseline,
  ) {
    final own = [...super.layoutInlineChildren(maxWidth, layoutChild, getChildBaseline)];
    _place = [for (var i = 0; i < own.length; i++) i];
    if (own.isEmpty) return own;
    final line = textScaler.scale(strutStyle!.fontSize!) * strutStyle!.height!;
    PlaceholderDimensions wide(PlaceholderDimensions d, double width) => PlaceholderDimensions(
      size: Size(max(0, width - 0.5), 0),
      alignment: d.alignment,
      baseline: d.baseline,
      baselineOffset: d.baselineOffset,
    );
    for (var i = 1; i < own.length; i += _perFormula) {
      final below = own[i].size.height - (own[i].baselineOffset ?? 0);
      if (below > 0.75 * line) own[i + 1] = wide(own[i + 1], maxWidth);
      if (below > 1.75 * line) own[i + 2] = wide(own[i + 2], maxWidth);
    }
    final painter =
        TextPainter(
            text: text,
            textDirection: textDirection,
            textScaler: textScaler,
            strutStyle: strutStyle,
            locale: locale,
          )
          ..setPlaceholderDimensions(own)
          ..layout(maxWidth: maxWidth);
    final lines = painter.computeLineMetrics();
    final at = [
      for (final b in painter.inlinePlaceholderBoxes!)
        max(0, lines.lastIndexWhere((l) => b.toRect().center.dy > l.baseline - l.ascent)),
    ];
    painter.dispose();
    final sizes = [
      for (var i = 0; i < own.length; i++)
        i % _perFormula == 0 && at[i + 1] > at[i]
            ? wide(own[i], maxWidth - lines[at[i]].width)
            : own[i],
    ];
    _place = [for (var i = 0; i < at.length; i++) at.indexOf(at[i]) + at.lastIndexOf(at[i]) - i];
    return [for (final i in _place) sizes[i]];
  }

  @override
  void positionInlineChildren(List<TextBox> boxes) => super.positionInlineChildren(
    boxes.length == _place.length ? [for (final i in _place) boxes[i]] : boxes,
  );
}
