import 'dart:math' show max;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_math_fork/flutter_math.dart';

import '../../study/content/terms.dart';
import '../../study/model.dart';
import '../theme.dart';
import 'notebook.dart';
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
          );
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
      return inlineMath(parts[1], style, scaled: false);
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        for (final (i, part) in parts.indexed)
          if (i.isOdd)
            inlineMath(part, style, scaled: false)
          else if (part.isNotEmpty)
            Text(part, style: style, textScaler: TextScaler.noScaling),
      ],
    );
  }

  List<InlineSpan> _words(String text, TextStyle style) {
    if (!widget.links) return [TextSpan(text: text, style: style)];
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
        ..add(TextSpan(text: text.substring(at, from), style: style))
        ..add(
          TextSpan(
            text: m[2],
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
    return out..add(TextSpan(text: text.substring(at), style: style));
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

  /// Which of the engine's places each formula takes.
  List<int> _place = const [];

  @override
  List<PlaceholderDimensions> layoutInlineChildren(
    double maxWidth,
    ChildLayouter layoutChild,
    ChildBaselineGetter getChildBaseline,
  ) {
    final own = super.layoutInlineChildren(maxWidth, layoutChild, getChildBaseline);
    _place = [for (var i = 0; i < own.length; i++) i];
    if (own.length < 2) return own;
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
        own[i].size.width == 0 && i + 1 < own.length && at[i + 1] > at[i]
            ? PlaceholderDimensions(
                size: Size(max(0, maxWidth - lines[at[i]].width - 0.5), 0),
                alignment: own[i].alignment,
                baseline: own[i].baseline,
                baselineOffset: own[i].baselineOffset,
              )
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
