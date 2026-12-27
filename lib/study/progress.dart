import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content/course.dart';
import 'model.dart';

/// What was finished and answered, on this device.
class Progress extends ChangeNotifier {
  Progress._();
  static final instance = Progress._();
  static const _key = 'study';

  final done = <int>{};

  /// Question id → right on the first try, last time it was asked.
  final answers = <String, bool>{};
  DateTime exam = DateTime(2027, 2, 14);

  Future<void> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null) return;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      done.addAll((j['done'] as List).cast<int>());
      answers.addAll((j['answers'] as Map).cast<String, bool>());
      exam = DateTime.parse(j['exam'] as String);
    } catch (_) {} // unreadable: start clean, the next save rewrites it
  }

  Future<void> _save() async {
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode({'done': done.toList(), 'answers': answers, 'exam': exam.toIso8601String()}),
    );
  }

  Future<void> answer(Question q, {required bool right}) {
    answers[q.id] = right;
    return _save();
  }

  Future<void> finish(Lesson l) {
    done.add(l.n);
    return _save();
  }

  Future<void> setExam(DateTime day) {
    exam = day;
    return _save();
  }

  /// Whole days from today to the exam, never negative.
  int daysLeft([DateTime? now]) {
    final t = now ?? DateTime.now();
    final d = DateTime.utc(
      exam.year,
      exam.month,
      exam.day,
    ).difference(DateTime.utc(t.year, t.month, t.day)).inDays;
    return d < 0 ? 0 : d;
  }

  /// The first written lesson not done yet, else the last written one.
  Lesson get next {
    final ready = lessons.where((l) => l.ready);
    return ready.firstWhere((l) => !done.contains(l.n), orElse: () => ready.last);
  }
}
