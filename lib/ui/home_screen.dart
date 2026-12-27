import 'dart:math';

import 'package:flutter/material.dart';

import '../core/tour.dart';
import '../study/content/course.dart';
import '../study/model.dart';
import '../study/pace.dart';
import '../study/progress.dart';
import '../study/review.dart';
import 'settings_page.dart';
import 'study/course_map.dart';
import 'study/exam_player.dart';
import 'study/lesson_player.dart';
import 'study/notebook.dart';
import 'study/term_sheet.dart';
import 'theme.dart';

/// The four places: lessons, review, exams, concepts.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.tab = 0});
  final int tab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _tab = widget.tab;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      fit: StackFit.expand,
      children: [
        IndexedStack(
          index: _tab,
          children: [
            _LessonsPage(onReview: () => setState(() => _tab = 1)),
            const _ReviewPage(),
            const _ExamsPage(),
            const GlossaryPage(),
          ],
        ),
        // Text scrolls away before it reaches the phone's clock.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: MediaQuery.paddingOf(context).top,
          child: ColoredBox(color: Pens.of(context).paper),
        ),
      ],
    ),
    bottomNavigationBar: DividerTabs(
      labels: const ['שיעורים', 'חזרה', 'מבחנים', 'מושגים'],
      at: _tab,
      onTap: (i) => setState(() => _tab = i),
    ),
  );
}

/// Number, then what it counts, for the sticky note.
(String, String) _days(int n) => switch (n) {
  0 => ('היום', 'המבחן'),
  1 => ('מחר', 'המבחן'),
  <= 10 => ('$n', 'ימים למבחן'),
  _ => ('$n', 'יום למבחן'),
};

/// A page's name at its top, with room for the status bar.
class _Heading extends StatelessWidget {
  const _Heading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: noteSide.add(EdgeInsets.only(top: MediaQuery.paddingOf(context).top + square / 2)),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: PenUnderline(child: Text(text, style: noteTitle(Pens.of(context), 32))),
    ),
  );
}

void _openQuiz(BuildContext context, Chapter c) {
  final quiz = Progress.instance.quiz(c); // once: the route may build again
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => LessonPlayer.quiz(
        quiz,
        chapter: c,
        onScore: (right, of) => Progress.instance.finishQuiz(c, right, of),
      ),
    ),
  );
}

class _LessonsPage extends StatefulWidget {
  const _LessonsPage({required this.onReview});
  final VoidCallback onReview;

  @override
  State<_LessonsPage> createState() => _LessonsPageState();
}

class _LessonsPageState extends State<_LessonsPage> {
  /// Null follows the next lesson, so finishing one moves on by itself.
  Lesson? _chosen;

  void _open(Lesson l) => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => LessonPlayer(l)),
  ).then((_) => setState(() => _chosen = null));

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    return ListenableBuilder(
      listenable: Progress.instance,
      builder: (context, _) {
        final done = Progress.instance.done;
        final places = Progress.instance.places;
        final l = _chosen ?? Progress.instance.next;
        final quiz = _chosen == null ? Progress.instance.openQuiz : null;
        final halfway = Progress.instance.halfway;
        final due = Progress.instance.due().length;
        final (count, unit) = _days(Progress.instance.daysLeft());
        final pace = Progress.instance.pace();
        final goal = pace == null || pace.onPapers ? null : pace.goal;
        return NotePage(
          children: [
            // A window has no status bar to keep clear of, only its own edge.
            SizedBox(height: max(MediaQuery.paddingOf(context).top, square / 2)),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: margin + 10, end: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PenUnderline(
                          child: Text('עיבוד אותות\nסיפרתי', style: noteTitle(pens, 30)),
                        ),
                        Text(
                          '${done.length} מתוך ${lessons.length} שיעורים',
                          style: noteText(pens, color: pens.muted),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Semantics(
                      label: '$count $unit',
                      excludeSemantics: true,
                      child: StickyNote(
                        child: SizedBox(
                          width: 92,
                          height: 88,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                count,
                                style: TextStyle(
                                  fontSize: 34,
                                  height: 1.1,
                                  fontWeight: FontWeight.w700,
                                  color: pens.ink,
                                ),
                              ),
                              Text(unit, style: TextStyle(fontSize: 15, color: pens.ink)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  TourTarget(
                    'settings',
                    child: IconButton(
                      tooltip: 'הגדרות',
                      icon: const Icon(Icons.settings_outlined),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(builder: (_) => const SettingsPage()),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (pace != null) _PaceNote(pace),
            CourseMap(picked: l, goal: goal, onPick: (p) => setState(() => _chosen = p)),
            Padding(
              padding: noteSide,
              child: Text(
                'כל מקל הוא שיעור. גבוה יותר: חשוב יותר למבחן.'
                '${goal == null ? '' : ' הקו: היעד להיום.'}',
                style: noteText(pens, size: 14, color: pens.muted),
              ),
            ),
            const SizedBox(height: square / 2),
            if (quiz != null) ...[
              MarginRow(
                mark: Text(
                  quiz.letter,
                  style: noteText(pens, color: pens.plum, weight: FontWeight.w700),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('בוחן: ${quiz.title}', style: noteTitle(pens, 25)),
                    Text(
                      quiz == course.first
                          ? 'סיימת את הפרק. עשר שאלות לסגור אותו.'
                          : 'סיימת את הפרק. עשר שאלות עליו ועל מה שלפניו.',
                      style: noteText(pens, size: 16, color: pens.muted),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => _openQuiz(context, quiz),
                      child: Text(places.containsKey(quiz.letter) ? 'המשך הבוחן' : 'התחלת הבוחן'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: square),
            ],
            MarginRow(
              mark: Text(
                '${l.n}',
                style: noteText(pens, color: pens.plum, weight: FontWeight.w700),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.title, style: noteTitle(pens, 25)),
                  Text(
                    '${l.weight.label}. ${l.source}.',
                    style: noteText(pens, size: 16, color: pens.muted),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: l.ready ? () => _open(l) : null,
                    child: Text(
                      !l.ready
                          ? 'השיעור עוד נכתב'
                          : places.containsKey('${l.n}')
                          ? 'המשך השיעור מעמוד ${places['${l.n}']!.at + 1}'
                          : done.contains(l.n)
                          ? 'לעבור על השיעור שוב'
                          : 'התחלת השיעור',
                    ),
                  ),
                  if (places.containsKey('${l.n}'))
                    TextButton(
                      onPressed: () {
                        Progress.instance.restart('${l.n}');
                        _open(l);
                      },
                      child: const Text('לפתוח מההתחלה'),
                    ),
                ],
              ),
            ),
            if (halfway != null && halfway != l)
              MarginRow(
                vertical: square / 2,
                onTap: () => _open(halfway),
                mark: Text(
                  '${halfway.n}',
                  style: noteText(pens, color: pens.plum, weight: FontWeight.w700),
                ),
                child: Text(
                  'נעצר באמצע: ${halfway.title}',
                  style: noteText(pens, color: pens.plum, weight: FontWeight.w500),
                ),
              ),
            if (due > 0)
              MarginRow(
                vertical: square / 2,
                onTap: widget.onReview,
                mark: Text(
                  '$due',
                  style: noteText(pens, color: pens.plum, weight: FontWeight.w700),
                ),
                child: Text(
                  due == 1 ? 'שאלה אחת מחכה לחזרה' : 'שאלות מחכות לחזרה',
                  style: noteText(pens, color: pens.plum, weight: FontWeight.w500),
                ),
              ),
            const SizedBox(height: square),
            Padding(
              padding: noteSide,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: PenUnderline(child: Text('תוכן העניינים', style: noteTitle(pens, 24))),
              ),
            ),
            for (final c in course) _ChapterRows(c, onOpen: _open),
            const SizedBox(height: square),
            Padding(
              padding: noteSide,
              child: Text(
                'החומר מבוסס על הקורס "מבוא לעיבוד אותות סיפרתי" של ד״ר בועז כהן: '
                'ההרצאות, המטלות והמבחנים שלו. ההסברים והפתרונות נכתבו לאפליקציה '
                'ולא נבדקו על ידו.',
                style: noteText(pens, size: 15, color: pens.muted),
              ),
            ),
            const SizedBox(height: square),
          ],
        );
      },
    );
  }
}

/// Behind the plan, on it or ahead of it, and what to do today.
class _PaceNote extends StatelessWidget {
  const _PaceNote(this.pace);
  final Pace pace;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final late = pace.behind > 0;
    final color = late ? pens.wrong : pens.right;
    final (title, body) = pace.words;
    return MarginRow(
      vertical: square / 2,
      mark: Icon(late ? Icons.priority_high : Icons.check, size: 22, color: color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: noteText(pens, size: 19, color: color, weight: FontWeight.w700),
          ),
          Text(body, style: noteText(pens, size: 16)),
        ],
      ),
    );
  }
}

/// A chapter's line in the contents, dotted across to how much of it is done.
class _ChapterRows extends StatefulWidget {
  const _ChapterRows(this.chapter, {required this.onOpen});
  final Chapter chapter;
  final ValueChanged<Lesson> onOpen;

  @override
  State<_ChapterRows> createState() => _ChapterRowsState();
}

class _ChapterRowsState extends State<_ChapterRows> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final c = widget.chapter;
    final done = Progress.instance.done;
    final n = c.lessons.where((l) => done.contains(l.n)).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          child: MarginRow(
            onTap: () => setState(() => _open = !_open),
            vertical: square / 2,
            mark: Text(
              c.letter,
              style: noteText(pens, size: 18, color: pens.plum, weight: FontWeight.w700),
            ),
            child: Leader(
              Text(c.title, style: noteText(pens, size: 18, weight: FontWeight.w500)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$n מתוך ${c.lessons.length}',
                    style: noteText(pens, size: 15, color: pens.muted),
                  ),
                  Icon(_open ? Icons.expand_less : Icons.expand_more, color: pens.muted, size: 22),
                ],
              ),
            ),
          ),
        ),
        if (_open)
          for (final l in c.lessons)
            MarginRow(
              onTap: l.ready ? () => widget.onOpen(l) : null,
              vertical: square / 4,
              mark: Text('${l.n}', style: noteText(pens, size: 15, color: pens.muted)),
              child: Leader(
                Text(
                  l.title,
                  style: noteText(pens, size: 16, color: l.ready ? pens.ink : pens.muted),
                ),
                done.contains(l.n)
                    ? Icon(Icons.check, color: pens.plum, size: 22, semanticLabel: 'הושלם')
                    : Text(
                        Progress.instance.places.containsKey('${l.n}')
                            ? 'באמצע'
                            : l.ready
                            ? 'מוכן'
                            : 'עוד נכתב',
                        style: noteText(pens, size: 14, color: l.ready ? pens.plum : pens.muted),
                      ),
              ),
            ),
        if (_open && c.lessons.every((l) => l.ready))
          MarginRow(
            onTap: Progress.instance.finished(c) ? () => _openQuiz(context, c) : null,
            vertical: square / 4,
            mark: const SizedBox(),
            child: Leader(
              Text(
                'בוחן הפרק',
                style: noteText(
                  pens,
                  size: 16,
                  color: Progress.instance.finished(c) ? pens.ink : pens.muted,
                ),
              ),
              Text(
                switch (Progress.instance.quizzes[c.letter]) {
                  (final right, final of) => '$right מתוך $of',
                  _ when Progress.instance.places.containsKey(c.letter) => 'באמצע',
                  null => Progress.instance.finished(c) ? 'מוכן' : 'אחרי השיעורים',
                },
                style: noteText(
                  pens,
                  size: 14,
                  color: Progress.instance.finished(c) ? pens.plum : pens.muted,
                ),
              ),
            ),
          ),
        if (_open) const SizedBox(height: square / 2),
      ],
    );
  }
}

/// Questions from what was learned, coming back in growing gaps.
class _ReviewPage extends StatelessWidget {
  const _ReviewPage();

  /// About ten minutes.
  static const _session = 20;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    return ListenableBuilder(
      listenable: Progress.instance,
      builder: (context, _) {
        final p = Progress.instance;
        final due = p.due();
        final today = dayOf(DateTime.now());
        // Today's row holds what is overdue too.
        final days = <int, int>{};
        for (final r in p.recalls.values) {
          final d = r.due <= today ? 0 : r.due - today;
          days[d] = (days[d] ?? 0) + 1;
        }
        final ahead = days.keys.where((d) => d > 0).toList()..sort();
        final count = due.length < _session ? due.length : _session;
        return NotePage(
          children: [
            const _Heading('חזרה'),
            Padding(
              padding: noteSide,
              child: Text(
                p.recalls.isEmpty
                    ? 'כל שאלה משיעור שנלמד חוזרת לכאן: אחרי יום, 3 ימים, שבוע ושבועיים. שאלה שטעית בה חוזרת כבר למחרת.'
                    : due.isEmpty
                    ? 'אין מה לחזור עליו היום.'
                    : due.length == 1
                    ? 'שאלה אחת מחכה.'
                    : '${due.length} שאלות מחכות.',
                style: noteText(pens),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(height: square / 2),
              Padding(
                padding: noteSide,
                child: FilledButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => LessonPlayer.quiz(due.take(count).toList()..shuffle()),
                    ),
                  ),
                  child: Text(count == due.length ? 'התחלת החזרה' : 'חזרה על $count הראשונות'),
                ),
              ),
            ],
            if (ahead.isNotEmpty) ...[
              const SizedBox(height: square),
              Padding(
                padding: noteSide,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: PenUnderline(child: Text('בהמשך', style: noteTitle(pens, 24))),
                ),
              ),
              for (final d in ahead)
                MarginRow(
                  mark: Text(
                    '${days[d]}',
                    style: noteText(pens, color: pens.plum, weight: FontWeight.w700),
                  ),
                  child: Text(switch (d) {
                    1 => 'מחר',
                    2 => 'מחרתיים',
                    _ => 'בעוד $d ימים',
                  }, style: noteText(pens)),
                ),
              const SizedBox(height: square / 2),
              Padding(
                padding: noteSide,
                child: Text(
                  'שאלה שידעת חוזרת אחרי יום, 3 ימים, שבוע ושבועיים. שאלה שטעית בה חוזרת למחרת. הכול חוזר לפחות פעם אחת לפני המבחן.',
                  style: noteText(pens, size: 16, color: pens.muted),
                ),
              ),
            ],
            const SizedBox(height: square),
          ],
        );
      },
    );
  }
}

/// What the past papers asked: squares coloured in, one column per paper.
class _ExamsPage extends StatelessWidget {
  const _ExamsPage();

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    return NotePage(
      children: [
        const _Heading('לפתור מבחן שלם'),
        const ExamList(),
        const SizedBox(height: square),
        Padding(
          padding: noteSide,
          child: Text('מה באמת נשאל', style: noteTitle(pens)),
        ),
        Padding(
          padding: noteSide,
          child: Text(
            'חמישה מבחנים, 15 שאלות. משבצת צבועה: הנושא היה במבחן.',
            style: noteText(pens, size: 16, color: pens.muted),
          ),
        ),
        const SizedBox(height: square / 2),
        LayoutBuilder(
          builder: (context, box) {
            // The columns fall on the page's own squares.
            final edge = (box.maxWidth - margin) % square;
            Widget row(Widget name, List<Widget> cells) => Padding(
              padding: EdgeInsetsDirectional.only(
                start: margin + 10,
                end: edge < 10 ? edge + square : edge,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: name),
                  for (final c in cells) SizedBox(width: square, child: c),
                ],
              ),
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                row(const SizedBox(), [
                  for (final p in examPapers)
                    Text(
                      "${p.split(' ').first.substring(2)}'\n${p.split(' ').last}",
                      textAlign: TextAlign.center,
                      style: noteText(pens, size: 14, color: pens.muted),
                    ),
                ]),
                for (final (topic, asked) in examTopics)
                  Semantics(
                    label: '$topic: ${asked.where((a) => a).length} מתוך ${asked.length} מבחנים',
                    excludeSemantics: true,
                    child: row(
                      SizedBox(
                        height: 2 * square,
                        child: Text(topic, style: noteText(pens, size: 16)),
                      ),
                      [
                        for (final a in asked)
                          Container(
                            height: square - 3,
                            margin: const EdgeInsets.fromLTRB(2, 2, 1, 1),
                            color: a ? pens.plum : null,
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
        Padding(
          padding: noteSide.add(const EdgeInsets.only(bottom: 10)),
          child: Text(
            'לא נשאלו עד עכשיו: מתאם, אנרגיה, מכ״ם, קול, קיטום, Hamming, עלות FFT ו-Python. '
            'השיעורים עליהם קצרים ומסומנים "רקע".',
            style: noteText(pens),
          ),
        ),
      ],
    );
  }
}
