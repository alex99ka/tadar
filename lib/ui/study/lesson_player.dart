import 'dart:math';

import 'package:flutter/material.dart';

import '../../study/content/course.dart';
import '../../study/model.dart';
import '../../study/progress.dart';
import '../../study/reminder.dart';
import '../theme.dart';
import 'ask_sheet.dart';
import 'blocks.dart';
import 'notebook.dart';
import 'plots.dart';
import 'rich.dart';

/// Opening, warm-up from earlier lessons, cards, questions, summary: one per
/// page, moved with the thumb. Or a quiz: just questions, then the score.
class LessonPlayer extends StatefulWidget {
  const LessonPlayer(Lesson this.lesson, {super.key, this.start = 0, this.shuffle = true})
    : quiz = const [],
      onScore = null;

  const LessonPlayer.quiz(this.quiz, {super.key, this.onScore, this.start = 0, this.shuffle = true})
    : lesson = null;

  /// Null in a quiz.
  final Lesson? lesson;
  final List<Question> quiz;

  /// Gets the right answers, out of all the quiz's questions.
  final void Function(int right, int of)? onScore;

  /// First page and fixed option order, for the screenshot tests.
  final int start;
  final bool shuffle;

  @override
  State<LessonPlayer> createState() => _LessonPlayerState();
}

class _LessonPlayerState extends State<LessonPlayer> {
  late final _pages = PageController(initialPage: widget.start);
  late int _at = widget.start;
  final _picked = <String, int>{};
  final _screen = GlobalKey();

  late final _warmup = [if (widget.lesson case final l?) ...Progress.instance.warmup(l)];
  late final List<Object> _steps = [
    if (widget.lesson case final l?) ...[#cover, ..._warmup, ...l.cards, ...l.questions],
    ...widget.quiz,
    #summary,
  ];
  late final _order = {
    for (final q in _steps.whereType<Question>())
      q.id: [for (var i = 0; i < q.options.length; i++) i]
        ..shuffle(widget.shuffle ? null : Random(q.id.length)),
  };

  @override
  void dispose() {
    _pages.dispose();
    syncReminders().ignore();
    super.dispose();
  }

  void _go(int to) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(to);
    } else {
      _pages.animateToPage(to, duration: const Duration(milliseconds: 200), curve: Curves.easeOut);
    }
  }

  void _pick(Question q, int option) {
    if (_picked.containsKey(q.id)) return;
    setState(() => _picked[q.id] = option);
    Progress.instance.answer(q, right: option == q.answer);
  }

  Future<void> _finish() async {
    final p = Progress.instance;
    if (widget.lesson case final l?) {
      final first = p.done.isEmpty;
      await p.finish(l);
      // Now a reminder makes sense, so now the phone asks about it.
      if (first && p.remindAt != null) await allowReminders();
    } else {
      final right = widget.quiz.where((q) => _picked[q.id] == q.answer).length;
      widget.onScore?.call(right, widget.quiz.length);
    }
    if (mounted) Navigator.pop(context);
  }

  void _ask() {
    final step = _steps[_at];
    final question = step is Question ? step : null;
    askClaude(
      context,
      // A question from elsewhere brings its own lesson's context.
      lesson: question == null ? widget.lesson! : lessonOf(question),
      card: step is LessonCard ? step : null,
      question: question,
      order: question == null ? null : _order[question.id],
      picked: question == null ? null : _picked[question.id],
      screen: _screen,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final step = _steps[_at];
    final last = _at == _steps.length - 1;
    final open = step is Question && !_picked.containsKey(step.id);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'סגירה',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                  Semantics(
                    label: 'עמוד ${_at + 1} מתוך ${_steps.length}',
                    excludeSemantics: true,
                    child: Text(
                      'עמוד ${_at + 1} מתוך ${_steps.length}',
                      style: TextStyle(fontSize: 15, color: pens.muted),
                    ),
                  ),
                  const Spacer(),
                  if (widget.lesson != null || step is Question)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: pens.plum,
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: _ask,
                      icon: const Icon(Icons.chat_bubble_outline, size: 20),
                      label: const Text('שאל את Claude', style: TextStyle(fontSize: 15)),
                    )
                  else
                    const SizedBox(height: 48),
                ],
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
                  widthFactor: (_at + 1) / _steps.length,
                  child: Container(height: 3, color: pens.plum),
                ),
              ],
            ),
            Expanded(
              child: RepaintBoundary(
                key: _screen,
                child: ColoredBox(
                  color: pens.paper,
                  child: PageView.builder(
                    controller: _pages,
                    itemCount: _steps.length,
                    onPageChanged: (i) => setState(() => _at = i),
                    itemBuilder: (context, i) => _page(_steps[i]),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
              child: SizedBox(
                width: double.infinity,
                child: open
                    ? TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: pens.muted,
                          minimumSize: const Size(0, 52),
                        ),
                        onPressed: () => _go(_at + 1),
                        child: const Text('דילוג על השאלה', style: TextStyle(fontSize: 16)),
                      )
                    : FilledButton(
                        onPressed: last ? _finish : () => _go(_at + 1),
                        child: Text(
                          last
                              ? (widget.lesson == null ? 'סיום' : 'סיום השיעור')
                              : step == #cover
                              ? 'התחלה'
                              : 'המשך',
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _page(Object step) => switch (step) {
    LessonCard c => _CardPage(c),
    Question q => _QuestionPage(
      q,
      order: _order[q.id]!,
      picked: _picked[q.id],
      onPick: (o) => _pick(q, o),
      heading: widget.lesson == null
          ? 'מתוך ${lessonOf(q).title}'
          : _warmup.contains(q)
          ? 'חימום: משהו שכבר למדת'
          : 'בדיקה עצמית',
    ),
    #cover => _CoverPage(widget.lesson!),
    _ => _SummaryPage(widget.lesson, widget.lesson?.questions ?? widget.quiz, _picked),
  };
}

class _CoverPage extends StatelessWidget {
  const _CoverPage(this.lesson);
  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final cover = lesson.cover ?? sampleSignal;
    return NotePage(
      children: [
        const SizedBox(height: square),
        Padding(
          padding: noteSide,
          child: Text('שיעור ${lesson.n}', style: noteText(pens, color: pens.muted)),
        ),
        Padding(
          padding: noteSide,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: PenUnderline(child: Text(lesson.title, style: noteTitle(pens, 32))),
          ),
        ),
        Padding(padding: noteSide.add(const EdgeInsets.only(bottom: 10)), child: Rich(lesson.goal)),
        ExcludeSemantics(
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: StemPlot.fit(
              [Series(cover, pens.plum)],
              from: cover.start,
              to: cover.end,
              label: '',
            ),
          ),
        ),
        const SizedBox(height: square / 2),
        for (final e in lesson.exams)
          Padding(
            padding: noteSide,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Highlight(child: Text('היה במבחן: $e', style: noteText(pens, size: 16))),
            ),
          ),
        Padding(
          padding: noteSide,
          child: Text(
            '${lesson.weight.label}. 10 דקות.',
            style: noteText(pens, size: 16, color: pens.muted),
          ),
        ),
      ],
    );
  }
}

class _CardPage extends StatelessWidget {
  const _CardPage(this.card);
  final LessonCard card;

  @override
  Widget build(BuildContext context) => NotePage(
    children: [
      const SizedBox(height: square / 2),
      if (card.mark != Mark.none)
        Padding(
          padding: noteSide,
          child: Align(alignment: AlignmentDirectional.centerStart, child: MarkLabel(card.mark)),
        ),
      Padding(
        padding: noteSide.add(const EdgeInsets.only(bottom: 8)),
        child: Rich(card.title, links: false, style: noteTitle(Pens.of(context))),
      ),
      for (final b in card.blocks) BlockView(b),
    ],
  );
}

const _letters = ['א', 'ב', 'ג', 'ד', 'ה'];

/// Answered the way it is on paper: the letter in the margin gets circled.
class _QuestionPage extends StatelessWidget {
  const _QuestionPage(
    this.q, {
    required this.order,
    required this.picked,
    required this.onPick,
    required this.heading,
  });
  final Question q;
  final List<int> order;
  final int? picked;
  final ValueChanged<int> onPick;
  final String heading;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final answered = picked != null;
    final right = picked == q.answer;
    return NotePage(
      children: [
        const SizedBox(height: square / 2),
        Padding(
          padding: noteSide,
          child: Text(
            heading,
            style: noteText(pens, color: pens.plum, weight: FontWeight.w500),
          ),
        ),
        Padding(
          padding: noteSide.add(const EdgeInsets.only(bottom: 10)),
          child: Rich(q.text, style: noteText(pens, size: 20, weight: FontWeight.w500)),
        ),
        for (final b in q.given) BlockView(b),
        if (!answered)
          Padding(
            padding: noteSide,
            child: Text('מקיפים את התשובה', style: noteText(pens, size: 15, color: pens.muted)),
          ),
        for (final (i, o) in order.indexed) _option(context, _letters[i], o),
        if (answered) ...[
          const SizedBox(height: square / 2),
          Padding(
            padding: noteSide,
            child: Text(
              right ? 'נכון' : 'לא בדיוק',
              style: noteText(
                pens,
                size: 20,
                weight: FontWeight.w700,
                color: right ? pens.right : pens.wrong,
              ),
            ),
          ),
          if (!right && q.traps[picked] != null)
            Padding(
              padding: noteSide.add(const EdgeInsets.only(bottom: 10)),
              child: Rich(q.traps[picked]!),
            ),
          Padding(padding: noteSide.add(const EdgeInsets.only(bottom: 10)), child: Rich(q.why)),
        ],
      ],
    );
  }

  Widget _option(BuildContext context, String letter, int o) {
    final pens = Pens.of(context);
    final answered = picked != null;
    final bool? state = !answered
        ? null
        : o == q.answer
        ? true
        : o == picked
        ? false
        : null;
    final color = switch (state) {
      true => pens.right,
      false => pens.wrong,
      null => null,
    };
    final ink = answered && state == null ? pens.muted : pens.ink;
    return Semantics(
      button: !answered,
      selected: o == picked,
      child: MarginRow(
        vertical: square / 2,
        onTap: answered ? null : () => onPick(o),
        mark: PenRing(
          color: color,
          child: SizedBox.square(
            dimension: square,
            child: Center(
              child: Text(
                letter,
                style: TextStyle(fontSize: 17, height: 1, fontWeight: FontWeight.w700, color: ink),
              ),
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Rich(q.options[o], links: false, style: noteText(pens, size: 18, color: ink)),
            ),
            if (state != null)
              Icon(
                state ? Icons.check : Icons.close,
                color: color,
                semanticLabel: state ? 'התשובה הנכונה' : 'הבחירה שלך, לא נכונה',
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryPage extends StatelessWidget {
  const _SummaryPage(this.lesson, this.questions, this.picked);
  final Lesson? lesson;
  final List<Question> questions;
  final Map<String, int> picked;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final asked = questions.where((q) => picked.containsKey(q.id)).toList();
    final right = asked.where((q) => picked[q.id] == q.answer).length;
    // A quiz counts what was skipped, as its score in the table of contents does.
    final of = lesson == null ? questions.length : asked.length;
    return NotePage(
      children: [
        const SizedBox(height: square / 2),
        if (lesson case final l?) ...[
          Padding(
            padding: noteSide,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: PenUnderline(child: Text('מה לקחת מכאן', style: noteTitle(pens))),
            ),
          ),
          Padding(padding: noteSide.add(const EdgeInsets.only(bottom: 10)), child: Rich(l.summary)),
          for (final f in l.formulas) Padding(padding: noteSide, child: MathLine(f)),
        ],
        if (of > 0) ...[
          const SizedBox(height: square / 2),
          Padding(
            padding: noteSide,
            child: Text(
              '$right מתוך $of נכונות',
              style: noteTitle(pens, lesson == null ? 27 : 22),
            ),
          ),
          if (asked.length < of)
            Padding(
              padding: noteSide,
              child: Text(
                'בלי תשובה: ${of - asked.length}',
                style: noteText(pens, size: 16, color: pens.muted),
              ),
            ),
          if (right < asked.length)
            Padding(
              padding: noteSide,
              child: Text('אלה יחזרו מחר:', style: noteText(pens, size: 16, color: pens.muted)),
            ),
          for (final q in asked.where((q) => picked[q.id] != q.answer))
            MarginRow(
              mark: Icon(Icons.close, color: pens.wrong, size: 20, semanticLabel: 'טעות'),
              child: Rich(q.text),
            ),
        ],
      ],
    );
  }
}
