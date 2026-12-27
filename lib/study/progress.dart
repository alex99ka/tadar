import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content/course.dart';
import 'model.dart';
import 'review.dart';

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
  DateTime exam = DateTime(2027, 2, 14);

  /// The daily reminder, in minutes after midnight. Null is off.
  int? remindAt = 19 * 60;

  static final _byId = {
    for (final l in lessons)
      for (final q in l.questions) q.id: q,
  };

  Future<void> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw != null) read(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {} // unreadable: start clean, the next save rewrites it
  }

  void read(Map<String, dynamic> j) {
    done.addAll((j['done'] as List).cast<int>());
    exam = DateTime.parse(j['exam'] as String);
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
    if (j.containsKey('remindAt')) remindAt = j['remindAt'] as int?;
  }

  Map<String, Object?> toJson() => {
    'done': done.toList(),
    'exam': exam.toIso8601String(),
    'recalls': {for (final e in recalls.entries) e.key: e.value.toJson()},
    'quizzes': {
      for (final MapEntry(:key, value: (right, of)) in quizzes.entries) key: [right, of],
    },
    'remindAt': remindAt,
  };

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

  Future<void> finish(Lesson l, {DateTime? now}) {
    done.add(l.n);
    // What was skipped waits in tomorrow's review.
    for (final q in l.questions.where((q) => !recalls.containsKey(q.id))) {
      _asked(q, right: false, now: now);
    }
    return _save();
  }

  Future<void> finishQuiz(Chapter c, int right, int of) {
    quizzes[c.letter] = (right, of);
    return _save();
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

  bool studied(int day) => recalls.values.any((r) => r.asked == day);

  /// Seen before and still in the course, longest overdue first.
  List<Question> _known(bool Function(Recall r) where) {
    final ids = recalls.keys.where((id) => _byId.containsKey(id) && where(recalls[id]!)).toList()
      ..sort((a, b) => recalls[a]!.due - recalls[b]!.due);
    return [for (final id in ids) _byId[id]!];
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

  bool finished(Chapter c) => c.lessons.every((l) => done.contains(l.n));

  /// A finished chapter whose quiz was never taken.
  Chapter? get openQuiz =>
      course.where((c) => finished(c) && !quizzes.containsKey(c.letter)).firstOrNull;

  /// The first written lesson not done yet.
  Lesson? get nextNew => lessons.where((l) => l.ready && !done.contains(l.n)).firstOrNull;

  /// The same, or the last written one when all are done.
  Lesson get next => nextNew ?? lessons.lastWhere((l) => l.ready);
}
