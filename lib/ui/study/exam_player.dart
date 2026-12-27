import 'dart:async';

import 'package:flutter/material.dart';

import '../../study/ask_claude.dart';
import '../../study/content/course.dart';
import '../../study/content/papers.dart';
import '../../study/dsp.dart';
import '../../study/model.dart';
import '../../study/progress.dart';
import '../../study/reminder.dart';
import '../theme.dart';
import 'ask_sheet.dart';
import 'blocks.dart';
import 'lesson_player.dart';
import 'notebook.dart';
import 'rich.dart';

/// Hours and minutes, the way a clock on the wall is read.
String clock(int minutes) => '${minutes ~/ 60}:${'${minutes % 60}'.padLeft(2, '0')}';

/// Rounded up, so that it starts at 3:00 and reaches 0:00 only at the end.
String timeLeft() => clock((Progress.instance.timeLeft().inSeconds / 60).ceil());

String timeLeftNote() =>
    Progress.instance.timeLeft() > Duration.zero ? 'נשארו ${timeLeft()}' : 'נגמר הזמן';

/// A past paper: sat against the clock with nothing but the questions, then
/// checked part by part against the solutions.
class ExamPlayer extends StatelessWidget {
  const ExamPlayer(this.paper, {super.key, this.start = 0});
  final Paper paper;

  /// First page, for the screenshot tests.
  final int start;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Progress.instance,
    builder: (_, _) {
      final sitting = Progress.instance.sitting?.$1 == paper.id;
      return _Pages(paper, sitting: sitting, start: start, key: ValueKey(sitting));
    },
  );
}

class _Pages extends StatefulWidget {
  const _Pages(this.paper, {super.key, required this.sitting, required this.start});
  final Paper paper;
  final bool sitting;
  final int start;

  @override
  State<_Pages> createState() => _PagesState();
}

class _PagesState extends State<_Pages> {
  late final _pages = PageController(initialPage: widget.start);
  late int _at = widget.start;
  final _screen = GlobalKey();

  /// Parts whose solution was opened.
  final _opened = <String>{};
  Timer? _tick;

  Paper get paper => widget.paper;

  late final _steps = <(Problem, Part?)?>[
    if (!widget.sitting) null,
    for (final q in paper.problems) ...[
      (q, null),
      if (!widget.sitting)
        for (final p in q.parts) (q, p),
    ],
  ];

  @override
  void initState() {
    super.initState();
    if (widget.sitting) {
      _tick = Timer.periodic(const Duration(seconds: 5), (_) => setState(() {}));
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _pages.dispose();
    super.dispose();
  }

  void _turn(int to) => _pages.turn(context, to);

  Future<bool> _sure(String title, String text, String yes) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('ביטול')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: Text(yes)),
          ],
        ),
      ) ??
      false;

  Future<void> _sit() async {
    final p = Progress.instance;
    if ((p.grade(paper) != null || p.took.containsKey(paper.id)) &&
        !await _sure('להתחיל מחדש?', 'הניקוד והזמן מהפעם הקודמת יימחקו.', 'להתחיל')) {
      return;
    }
    await p.sit(paper);
    await allowReminders();
    await syncReminders();
  }

  Future<void> _handIn() async {
    if (await _sure(
      'להגיש?',
      '${timeLeftNote()}. אחרי ההגשה השעון נעצר והפתרונות נפתחים.',
      'הגשה',
    )) {
      await Progress.instance.handIn();
      await syncReminders();
    }
  }

  void _ask(Problem q, Part? part) => askClaude(
    context,
    what: 'השאלה המלאה מהמבחן והפתרון',
    words: (doubt, pictures) =>
        askAboutExam(paper: paper, problem: q, part: part, doubt: doubt, pictures: pictures),
    shots: q.scans,
    screen: _screen,
  );

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final p = Progress.instance;
    final step = _steps[_at];
    final last = _at == _steps.length - 1;
    final fresh = p.grade(paper) == null && !p.took.containsKey(paper.id);
    final out = widget.sitting && p.timeLeft() == Duration.zero;
    return OpenBook(
      pages: _pages,
      at: _at,
      count: _steps.length,
      onPage: (i) => setState(() => _at = i),
      page: (i) => switch (_steps[i]) {
        null => _Sheet(
          paper,
          onOpen: (key) => _turn(_steps.indexWhere((s) => _key(s) == key)),
          onSit: _sit,
          onBrowse: () => _turn(1),
        ),
        (final q, null) => _ProblemPage(q, lessons: !widget.sitting),
        (final q, final part?) => _PartPage(
          paper,
          q,
          part,
          open: _opened.contains(paper.key(q, part)),
          onOpen: () => setState(() => _opened.add(paper.key(q, part))),
        ),
      },
      screen: _screen,
      action: widget.sitting
          ? Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Text(
                timeLeftNote(),
                style: noteText(
                  pens,
                  size: 18,
                  weight: FontWeight.w700,
                  color: out ? pens.wrong : pens.ink,
                ),
              ),
            )
          : step == null
          ? null
          : AskButton(() => _ask(step.$1, step.$2)),
      button: switch (step) {
        null when fresh => FilledButton(
          onPressed: p.sitting == null ? _sit : null,
          child: Text(p.sitting == null ? 'להתחיל, 3 שעות' : 'קודם מגישים את המבחן הפתוח'),
        ),
        null => FilledButton(onPressed: () => _turn(1), child: const Text('לשאלות ולפתרונות')),
        _ when !last => FilledButton(
          onPressed: () => _turn(_at + 1),
          child: Text(widget.sitting ? 'השאלה הבאה' : 'המשך'),
        ),
        _ when widget.sitting => FilledButton(onPressed: _handIn, child: const Text('הגשה ובדיקה')),
        _ => FilledButton(onPressed: () => _turn(0), child: const Text('לטבלת הניקוד')),
      },
    );
  }

  String? _key((Problem, Part?)? s) => switch (s) {
    (final q, final part?) => paper.key(q, part),
    _ => null,
  };
}

/// The paper's cover: the rules before, the marks after.
class _Sheet extends StatelessWidget {
  const _Sheet(this.paper, {required this.onOpen, required this.onSit, required this.onBrowse});
  final Paper paper;
  final ValueChanged<String> onOpen;
  final VoidCallback onSit, onBrowse;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final p = Progress.instance;
    final grade = p.grade(paper);
    final took = p.took[paper.id];
    Widget line(String s, {Color? color}) => Padding(
      padding: noteSide.add(const EdgeInsets.only(bottom: 10)),
      child: Rich(s, links: false, style: noteText(pens, color: color)),
    );
    return NotePage(
      children: [
        const SizedBox(height: square),
        Padding(
          padding: noteSide,
          child: Text('מבחן אמיתי', style: noteText(pens, color: pens.muted)),
        ),
        Padding(
          padding: noteSide.add(const EdgeInsets.only(bottom: 10)),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: PenUnderline(child: Text(paper.title, style: noteTitle(pens, 32))),
          ),
        ),
        if (grade == null && took == null) ...[
          line('שלוש שאלות, שלוש שעות. עונים על **כולן**, והציון לא עובר 100.'),
          line('מנמקים כל פתרון, גם כשזה רק חישוב. כך כתוב על המבחן עצמו.'),
          line('על השולחן: דפים, מחשבון ודף הנוסחאות. שום דבר אחר.'),
          line(
            'השעון ממשיך לרוץ גם כשהאפליקציה סגורה, ובסוף הזמן מגיעה התראה. את הפתרונות רואים רק אחרי ההגשה.',
            color: pens.muted,
          ),
        ] else ...[
          if (grade case (final sum, final left))
            Padding(
              padding: noteSide,
              child: Text(
                left == 0 ? 'הציון: ${short(sum)}' : 'עד עכשיו ${short(sum)} נקודות',
                style: noteTitle(pens, 24),
              ),
            ),
          line(
            [
              if (took != null) 'נכתב ב-${clock(took)} שעות.',
              switch (grade?.$2) {
                0 => 'בוחרים סעיף כדי לחזור לפתרון שלו.',
                1 => 'נשאר סעיף אחד לבדוק.',
                final left? => 'נשארו $left סעיפים לבדוק.',
                null => 'עכשיו משווים כל סעיף לפתרון, ורושמים כמה נקודות הוא שווה.',
              },
            ].join(' '),
            color: pens.muted,
          ),
        ],
        for (final q in paper.problems) ...[
          Padding(
            padding: noteSide,
            child: Text('שאלה ${q.n}', style: noteText(pens, weight: FontWeight.w700)),
          ),
          for (final part in q.parts)
            MarginRow(
              onTap: grade == null && took == null ? null : () => onOpen(paper.key(q, part)),
              mark: Text(
                part.letter,
                style: noteText(pens, color: pens.plum, weight: FontWeight.w700),
              ),
              child: Leader(const SizedBox(), switch (p.marks[paper.key(q, part)]) {
                null => Text(
                  '${part.points} נק׳',
                  style: noteText(pens, size: 16, color: pens.muted),
                ),
                final share => Text(
                  '${short(share * part.points)} מתוך ${part.points}',
                  style: noteText(
                    pens,
                    size: 16,
                    weight: FontWeight.w500,
                    color: _color(pens, share),
                  ),
                ),
              }),
            ),
          const SizedBox(height: square / 2),
        ],
        if (p.sitting == null)
          Padding(
            padding: noteSide.add(const EdgeInsets.symmetric(vertical: 8)),
            child: grade == null && took == null
                ? OutlinedButton(
                    onPressed: onBrowse,
                    child: const Text('בלי שעון, ישר לשאלות ולפתרונות'),
                  )
                : OutlinedButton(onPressed: onSit, child: const Text('לפתור שוב, עם שעון')),
          ),
      ],
    );
  }
}

Color _color(Pens pens, double share) => share == 1
    ? pens.right
    : share == 0
    ? pens.wrong
    : pens.plum;

/// The question as printed, and again in type that a phone can show.
class _ProblemPage extends StatelessWidget {
  const _ProblemPage(this.q, {required this.lessons});
  final Problem q;

  /// Points to where it is taught. Not in the middle of an exam.
  final bool lessons;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    return NotePage(
      children: [
        const SizedBox(height: square / 2),
        Padding(
          padding: noteSide,
          child: Text('${q.points} נקודות', style: noteText(pens, color: pens.plum)),
        ),
        Padding(
          padding: noteSide,
          child: Text('שאלה ${q.n}', style: noteTitle(pens)),
        ),
        for (final s in q.scans) BlockView(s),
        if (q.fix case final fix?)
          Padding(
            padding: noteSide.add(const EdgeInsets.symmetric(vertical: 14)),
            child: StickyNote(
              tilt: -0.012,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Rich(
                  '**תיקון לשאלון.** $fix',
                  links: false,
                  style: noteText(pens, size: 16, color: pens.ink),
                ),
              ),
            ),
          ),
        Padding(
          padding: noteSide.add(const EdgeInsets.only(top: 14)),
          child: Text('אותה שאלה, בגודל קריא', style: noteText(pens, color: pens.plum)),
        ),
        for (final b in q.given) BlockView(b),
        for (final part in q.parts)
          MarginRow(
            mark: Text(
              part.letter,
              style: noteText(pens, color: pens.plum, weight: FontWeight.w700),
            ),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Rich('${part.ask} (${part.points}\u00A0נק׳)', links: lessons),
            ),
          ),
        if (lessons) ...[
          Padding(
            padding: noteSide.add(const EdgeInsets.only(top: 14)),
            child: Text('איפה לומדים את זה', style: noteText(pens, color: pens.plum)),
          ),
          for (final l in q.lessons.map(lessonAt))
            MarginRow(
              onTap: () =>
                  Navigator.push(context, MaterialPageRoute<void>(builder: (_) => LessonPlayer(l))),
              vertical: square / 4,
              mark: Text('${l.n}', style: noteText(pens, size: 15, color: pens.muted)),
              child: Text(l.title, style: noteText(pens, size: 16)),
            ),
        ],
      ],
    );
  }
}

/// One part: what it asks, then its solution, then what the answer was worth.
class _PartPage extends StatelessWidget {
  const _PartPage(this.paper, this.q, this.part, {required this.open, required this.onOpen});
  final Paper paper;
  final Problem q;
  final Part part;
  final bool open;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final key = paper.key(q, part);
    final share = Progress.instance.marks[key];
    return NotePage(
      children: [
        const SizedBox(height: square / 2),
        Padding(
          padding: noteSide.add(const EdgeInsets.only(bottom: 10)),
          child: Text(
            'שאלה ${q.n}, סעיף ${part.letter}. ${part.points} נקודות',
            style: noteText(pens, color: pens.plum, weight: FontWeight.w500),
          ),
        ),
        for (final b in q.given) BlockView(b),
        Padding(
          padding: noteSide.add(const EdgeInsets.only(bottom: 10)),
          child: Rich(part.ask, style: noteText(pens, size: 20, weight: FontWeight.w500)),
        ),
        if (!open)
          Padding(
            padding: noteSide.add(const EdgeInsets.symmetric(vertical: 4)),
            child: OutlinedButton(onPressed: onOpen, child: const Text('לפתרון המלא')),
          )
        else ...[
          const Padding(
            padding: noteSide,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: MarkLabel(Mark.solution),
            ),
          ),
          for (final (i, b) in part.solution.indexed) ...[
            // Or a remark reads as the end of the last step.
            if (b is P && i > 0 && part.solution[i - 1] is Steps) const SizedBox(height: square),
            BlockView(b, open: true),
          ],
          Padding(
            padding: noteSide.add(const EdgeInsets.only(top: square / 2)),
            child: Text(
              'כמה מזה היה על הדף?',
              style: noteText(pens, size: 20, weight: FontWeight.w500),
            ),
          ),
          for (final (s, label) in const [(1.0, 'הכול'), (0.5, 'בערך חצי'), (0.0, 'לא יצא')])
            Semantics(
              button: true,
              selected: share == s,
              child: MarginRow(
                vertical: square / 4,
                onTap: () => Progress.instance.mark(key, s),
                mark: PenRing(
                  color: share == s ? _color(pens, s) : null,
                  child: SizedBox.square(
                    dimension: square,
                    child: Center(
                      child: switch (s) {
                        1.0 => Icon(Icons.check, size: 17, color: pens.ink),
                        0.0 => Icon(Icons.close, size: 17, color: pens.ink),
                        _ => Text('½', style: TextStyle(fontSize: 17, height: 1, color: pens.ink)),
                      },
                    ),
                  ),
                ),
                child: Text('$label, ${short(s * part.points)} נקודות', style: noteText(pens)),
              ),
            ),
        ],
      ],
    );
  }
}

/// The five papers, each on its line of the contents.
class ExamList extends StatelessWidget {
  const ExamList({super.key});

  @override
  Widget build(BuildContext context) {
    final pens = Pens.of(context);
    final p = Progress.instance;
    final note = noteText(pens, size: 15, color: pens.muted);
    return ListenableBuilder(
      listenable: p,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final paper in papers)
            MarginRow(
              vertical: square / 4,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => ExamPlayer(paper)),
              ),
              mark: Icon(
                p.sitting?.$1 == paper.id ? Icons.timer_outlined : Icons.description_outlined,
                size: 20,
                color: pens.plum,
              ),
              child: Leader(
                Text(paper.title, style: noteText(pens, size: 18, weight: FontWeight.w500)),
                p.sitting?.$1 == paper.id
                    ? StreamBuilder(
                        stream: Stream<void>.periodic(const Duration(seconds: 5)),
                        builder: (_, _) => Text(timeLeftNote(), style: note),
                      )
                    : Text(switch (p.grade(paper)) {
                        (final sum, 0) => 'ציון ${short(sum)}',
                        (_, _) => 'באמצע הבדיקה',
                        null => p.took.containsKey(paper.id) ? 'מחכה לבדיקה' : '3 שעות',
                      }, style: note),
              ),
            ),
        ],
      ),
    );
  }
}
