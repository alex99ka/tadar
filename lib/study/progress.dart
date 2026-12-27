import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content/course.dart';
import 'content/papers.dart';
import 'model.dart';
import 'pace.dart';
import 'review.dart';

/// Where a lesson or a chapter quiz was left: the page, the dice its options
/// were shuffled with, the questions that were drawn for it, and the answers.
typedef Place = ({int at, int seed, List<String> drawn, Map<String, int> picked});

/// What was finished and answered, on this device.
class Progress extends ChangeNotifier {
  Progress._();
  static final instance = Progress._();
  static const _key = 'study';

  final done = <int>{};

  /// Question id → its place in the review.
  final recalls = <String, Recall>{};

  /// Chapter letter → right answers and questions, in its last quiz.
  final quizzes = <String, (int, int)>{};

  /// Lesson number or chapter letter → where it was left in the middle.
  final places = <String, Place>{};
  static final _examDay = DateTime(2027, 2, 14);
  DateTime exam = _examDay;

  /// The day the plan is counted from: the first one the app was opened.
  int? start;

  /// The past paper being sat now, and since when. The clock runs whether or
  /// not the app does.
  (String, DateTime)? sitting;
  static const sittingTime = Duration(hours: 3);

  /// Part of a paper → the share of its points it got: 0, a half or 1.
  final marks = <String, double>{};

  /// Paper → how many minutes it took.
  final took = <String, int>{};

  /// The daily reminder, in minutes after midnight. Null is off, as it is on
  /// the PC until asked for: only the phone asks for permission first.
  int? remindAt = defaultTargetPlatform == TargetPlatform.android ? 19 * 60 : null;

  static final _byId = {
    for (final l in lessons)
      for (final q in l.questions) q.id: q,
  };

  Future<void> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw != null) read(jsonDecode(raw) as Map<String, dynamic>);
      if (start == null) {
        start = dayOf(DateTime.now());
        await _save();
      }
    } catch (_) {} // unreadable: start clean, the next save rewrites it
  }

  void read(Map<String, dynamic> j) {
    done.addAll((j['done'] as List).cast<int>());
    exam = DateTime.parse(j['exam'] as String);
    start = j['start'] as int?;
    // Up to trial 1 only right or wrong was kept: ask those again now.
    final today = dayOf(DateTime.now());
    for (final MapEntry(:key, :value) in ((j['answers'] as Map?) ?? {}).entries) {
      recalls[key as String] = Recall(box: 0, due: today, right: value as bool, asked: today - 1);
    }
    for (final MapEntry(:key, :value) in ((j['recalls'] as Map?) ?? {}).entries) {
      recalls[key as String] = Recall.fromJson(value as List);
    }
    for (final MapEntry(:key, :value) in ((j['quizzes'] as Map?) ?? {}).entries) {
      final [right as int, of as int] = value as List;
      quizzes[key as String] = (right, of);
    }
    for (final MapEntry(:key, :value) in ((j['places'] as Map?) ?? {}).entries) {
      final [at as int, seed as int, drawn as List, picked as Map] = value as List;
      places[key as String] = (
        at: at,
        seed: seed,
        drawn: drawn.cast<String>(),
        picked: picked.cast<String, int>(),
      );
    }
    if (j.containsKey('remindAt')) remindAt = j['remindAt'] as int?;
    for (final MapEntry(:key, :value) in ((j['marks'] as Map?) ?? {}).entries) {
      marks[key as String] = (value as num).toDouble();
    }
    took.addAll(((j['took'] as Map?) ?? {}).cast<String, int>());
    if (j['sitting'] case [final String paper, final String start]) {
      sitting = (paper, DateTime.parse(start));
    }
  }

  Map<String, Object?> toJson() => {
    'done': done.toList(),
    'exam': exam.toIso8601String(),
    'start': start,
    'recalls': {for (final e in recalls.entries) e.key: e.value.toJson()},
    'quizzes': {
      for (final MapEntry(:key, value: (right, of)) in quizzes.entries) key: [right, of],
    },
    'places': {
      for (final MapEntry(:key, value: p) in places.entries) key: [p.at, p.seed, p.drawn, p.picked],
    },
    'remindAt': remindAt,
    'marks': marks,
    'took': took,
    if (sitting case (final paper, final start)) 'sitting': [paper, start.toIso8601String()],
  };

  /// What another device can go on from. The reminder and a running clock
  /// belong to this one.
  String toFile() => jsonEncode({
    'tadar': 1,
    ...toJson()
      ..remove('remindAt')
      ..remove('sitting'),
  });

  /// Reads such a file, which may have been through anything on the way.
  /// Throws a [FormatException] on whatever isn't one.
  static Progress parse(String text) {
    try {
      final j = jsonDecode(text) as Map<String, dynamic>;
      if (j['tadar'] != 1) throw const FormatException();
      final p = Progress._()..read(j);
      p.done.removeWhere((n) => n < 1 || n > lessons.length);
      p.recalls.removeWhere((_, r) => r.box < 0 || r.box >= reviewSteps.length);
      p.quizzes.removeWhere((_, q) => q.$1 < 0 || q.$1 > q.$2 || q.$2 == 0);
      p.places.removeWhere((_, place) => place.at < 0);
      p.marks.removeWhere((_, share) => share < 0 || share > 1);
      return p;
    } catch (_) {
      throw const FormatException('not a progress file');
    }
  }

  /// Adds what was learned on another device, and loses nothing learned here.
  /// Of two answers to a question the later one counts, of two quizzes the
  /// better one, of two places in a lesson the further one, and of two goes at
  /// a paper the one with more parts marked.
  Future<void> merge(Progress o, {DateTime? now}) {
    bool over(Progress p, String key) =>
        p.quizzes.containsKey(key) || p.done.contains(int.tryParse(key));
    // A lesson finished on one of the two is no longer in the middle.
    places.removeWhere((key, _) => over(o, key) && !over(this, key));
    for (final MapEntry(:key, :value) in o.places.entries) {
      if (over(this, key) && !over(o, key)) continue;
      if (value.at > (places[key]?.at ?? -1)) places[key] = value;
    }
    done.addAll(o.done);
    for (final MapEntry(:key, value: r) in o.recalls.entries) {
      final mine = recalls[key];
      // On the same day: the one that comes back sooner.
      if (mine == null || r.asked > mine.asked || r.asked == mine.asked && r.due < mine.due) {
        recalls[key] = r;
      }
    }
    for (final MapEntry(:key, value: q) in o.quizzes.entries) {
      final mine = quizzes[key];
      if (mine == null || q.$1 * mine.$2 > mine.$1 * q.$2) quizzes[key] = q;
    }
    for (final paper in papers.where((p) => p.id != sitting?.$1)) {
      final parts = paper.worth.keys;
      int seen(Progress p) =>
          2 * parts.where(p.marks.containsKey).length + (p.took.containsKey(paper.id) ? 1 : 0);
      if (seen(o) <= seen(this)) continue;
      for (final part in parts) {
        marks.remove(part);
        if (o.marks[part] case final share?) marks[part] = share;
      }
      took.remove(paper.id);
      if (o.took[paper.id] case final minutes?) took[paper.id] = minutes;
    }
    if (o.start case final first?) start = min(start ?? first, first);
    // Also pulls in what would come up after the exam, and saves.
    return setExam(exam == _examDay ? o.exam : exam, now: now);
  }

  /// The date may have changed since the screens were drawn.
  void refresh() => notifyListeners();

  Future<void> _save() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(toJson()));
  }

  void _asked(Question q, {required bool right, DateTime? now}) => recalls[q.id] = recall(
    recalls[q.id],
    right: right,
    today: dayOf(now ?? DateTime.now()),
    exam: dayOf(exam),
  );

  Future<void> answer(Question q, {required bool right, DateTime? now}) {
    _asked(q, right: right, now: now);
    return _save();
  }

  Future<void> leave(String key, Place place) {
    places.remove(key); // the last one left goes last
    places[key] = place;
    return _save();
  }

  /// The next time opens from the first page.
  Future<void> restart(String key) {
    places.remove(key);
    return _save();
  }

  Future<void> finish(Lesson l, {DateTime? now}) {
    done.add(l.n);
    places.remove('${l.n}');
    // What was skipped waits in tomorrow's review.
    for (final q in l.questions.where((q) => !recalls.containsKey(q.id))) {
      _asked(q, right: false, now: now);
    }
    return _save();
  }

  Future<void> finishQuiz(Chapter c, int right, int of) {
    quizzes[c.letter] = (right, of);
    places.remove(c.letter);
    return _save();
  }

  /// Starts the clock on a clean paper.
  Future<void> sit(Paper p, {DateTime? now}) {
    marks.removeWhere((key, _) => key.startsWith('${p.id}.'));
    took.remove(p.id);
    sitting = (p.id, now ?? DateTime.now());
    return _save();
  }

  Future<void> handIn({DateTime? now}) {
    final (paper, start) = sitting!;
    final spent = (now ?? DateTime.now()).difference(start);
    took[paper] = min(spent.inMinutes, sittingTime.inMinutes);
    sitting = null;
    return _save();
  }

  /// What is left on the clock, never below zero.
  Duration timeLeft([DateTime? now]) {
    final left = sitting!.$2.add(sittingTime).difference(now ?? DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  Future<void> mark(String part, double share) {
    marks[part] = share;
    return _save();
  }

  /// The grade so far, at most 100 as on the real cover, and the parts not
  /// marked yet. Null when none is.
  (double, int)? grade(Paper p) {
    final worth = p.worth;
    final marked = worth.keys.where(marks.containsKey);
    if (marked.isEmpty) return null;
    final sum = marked.fold(0.0, (s, k) => s + worth[k]! * marks[k]!);
    return (min(100, sum), worth.length - marked.length);
  }

  Future<void> setExam(DateTime day, {DateTime? now}) {
    exam = day;
    // An earlier exam pulls in what would have come up after it.
    final last = max(dayOf(now ?? DateTime.now()), dayOf(day) - 1);
    recalls.updateAll(
      (_, r) => r.due <= last ? r : Recall(box: r.box, due: last, right: r.right, asked: r.asked),
    );
    return _save();
  }

  Future<void> setReminder(int? minutes) {
    remindAt = minutes;
    return _save();
  }

  /// Whole days from today to the exam, never negative.
  int daysLeft([DateTime? now]) => max(0, dayOf(exam) - dayOf(now ?? DateTime.now()));

  /// Null from the exam day on.
  Pace? pace([DateTime? now]) {
    final today = dayOf(now ?? DateTime.now());
    return today >= dayOf(exam)
        ? null
        : Pace(
            start: start ?? today,
            exam: dayOf(exam),
            today: today,
            lessons: lessons.length,
            done: done.length,
            papers: papers.length,
            sat: papers.where((p) => took.containsKey(p.id)).length,
          );
  }

  bool studied(int day) => recalls.values.any((r) => r.asked == day);

  /// Skips what an update took out of the course.
  static List<Question> questions(Iterable<String> ids) => [for (final id in ids) ?_byId[id]];

  /// Seen before and still in the course, longest overdue first.
  List<Question> _known(bool Function(Recall r) where) {
    final ids = recalls.keys.where((id) => _byId.containsKey(id) && where(recalls[id]!)).toList()
      ..sort((a, b) => recalls[a]!.due - recalls[b]!.due);
    return questions(ids);
  }

  /// What waits for review on [day], today by default.
  List<Question> due([int? day]) {
    final d = day ?? dayOf(DateTime.now());
    return _known((r) => r.due <= d);
  }

  /// Three to open a lesson with: learned before today, elsewhere.
  List<Question> warmup(Lesson l, {DateTime? now}) {
    final today = dayOf(now ?? DateTime.now());
    return _known((r) => r.asked < today).where((q) => !l.questions.contains(q)).take(3).toList();
  }

  /// Ten questions to close a chapter: six of its own, the rest from the ones
  /// before it, the shakiest first.
  List<Question> quiz(Chapter c, [Random? random]) {
    int firm(Question q) {
      final r = recalls[q.id];
      return r == null || !r.right ? -1 : r.box;
    }

    List<Question> weakest(Iterable<Question> from) => from.toList()
      ..shuffle(random)
      ..sort((a, b) => firm(a) - firm(b));

    final own = weakest([for (final l in c.lessons) ...l.questions]);
    final before = weakest([
      for (final l in lessons.take(c.lessons.first.n - 1))
        if (done.contains(l.n)) ...l.questions,
    ]).take(4).toList();
    return [...own.take(10 - before.length), ...before]..shuffle(random);
  }

  /// The lesson left in the middle last.
  Lesson? get halfway => switch (places.keys.map(int.tryParse).nonNulls.lastOrNull) {
    final n? => lessonAt(n),
    null => null,
  };

  bool finished(Chapter c) => c.lessons.every((l) => done.contains(l.n));

  /// A finished chapter whose quiz was never taken.
  Chapter? get openQuiz =>
      course.where((c) => finished(c) && !quizzes.containsKey(c.letter)).firstOrNull;

  /// The first written lesson not done yet.
  Lesson? get nextNew => lessons.where((l) => l.ready && !done.contains(l.n)).firstOrNull;

  /// The same, or the last written one when all are done.
  Lesson get next => nextNew ?? lessons.lastWhere((l) => l.ready);
}
