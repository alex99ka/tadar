// Moving the progress between the phone and the PC must never lose any of it.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadar/study/content/course.dart';
import 'package:tadar/study/content/papers.dart';
import 'package:tadar/study/progress.dart';
import 'package:tadar/study/review.dart';

void main() {
  final p = Progress.instance;
  final day1 = DateTime(2027, 1, 1, 18), day2 = DateTime(2027, 1, 2, 18);

  void clean() => p
    ..done.clear()
    ..recalls.clear()
    ..quizzes.clear()
    ..places.clear()
    ..exam = DateTime(2027, 2, 14)
    ..start = null
    ..remindAt = null
    ..sitting = null
    ..marks.clear()
    ..took.clear();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    clean();
  });

  /// The file a device would save after [learn], leaving this one clean.
  Future<String> device(Future<void> Function() learn) async {
    clean();
    await learn();
    final file = p.toFile();
    clean();
    return file;
  }

  Object state() => jsonDecode(p.toFile()) as Object;
  const half = (at: 5, seed: 7, drawn: <String>[], picked: <String, int>{});

  Future<void> everything() async {
    await p.finish(lessonAt(1), now: day1);
    await p.answer(lessonAt(1).questions.first, right: true, now: day1);
    await p.finishQuiz(course.first, 8, 10);
    await p.leave('2', (at: 3, seed: 9, drawn: ['j-power'], picked: {'j-power': 2}));
    await p.sit(papers.first, now: day1);
    await p.handIn(now: day1.add(const Duration(minutes: 100)));
    await p.mark(papers.first.worth.keys.first, .5);
    await p.setExam(DateTime(2027, 2, 10), now: day1);
    p.start = dayOf(day1);
  }

  test('a clean device gets everything, and the same file twice changes nothing', () async {
    late Object there;
    final file = await device(() async {
      await everything();
      there = state();
    });
    await p.merge(Progress.parse(file), now: day1);
    expect(state(), there);
    await p.merge(Progress.parse(file), now: day1);
    expect(state(), there);
    // And it was saved, not only shown.
    final saved = (await SharedPreferences.getInstance()).getString('study')!;
    expect((jsonDecode(saved) as Map)['done'], [1]);
  });

  test('an empty file takes nothing away', () async {
    final file = await device(() async {});
    await everything();
    final before = state();
    await p.merge(Progress.parse(file), now: day1);
    expect(state(), before);
  });

  test('both devices learned: the lessons add up and the later answer counts', () async {
    final [a, b, c, ...] = lessonAt(3).questions;
    final file = await device(() async {
      p.done.addAll([1, 2]);
      p.start = dayOf(day1);
      await p.answer(a, right: false, now: day2);
      await p.answer(b, right: true, now: day1);
      await p.answer(c, right: false, now: day2);
      p.recalls[c.id] = Recall(box: 0, due: dayOf(day2) + 1, right: false, asked: dayOf(day2));
      p.quizzes.addAll({'א': (9, 10), 'ב': (3, 10)});
    });
    p.done.addAll([2, 3]);
    p.start = dayOf(day2);
    await p.answer(a, right: true, now: day1);
    await p.answer(b, right: false, now: day2);
    p.recalls[c.id] = Recall(box: 1, due: dayOf(day2) + 3, right: true, asked: dayOf(day2));
    p.quizzes.addAll({'א': (7, 10), 'ב': (4, 10)});
    await p.merge(Progress.parse(file), now: day2);
    expect(p.done, {1, 2, 3});
    expect(p.start, dayOf(day1));
    expect(p.recalls[a.id]!.asked, dayOf(day2));
    expect(p.recalls[b.id]!.asked, dayOf(day2));
    expect(p.recalls[a.id]!.right || p.recalls[b.id]!.right || p.recalls[c.id]!.right, isFalse);
    expect(p.quizzes, {'א': (9, 10), 'ב': (4, 10)});
  });

  test('a lesson finished on one device is not in the middle on the other', () async {
    final file = await device(() async {
      p.done.add(1);
      p.places.addAll({'2': half, '4': half, 'א': half});
    });
    p.done.add(2);
    p.quizzes['א'] = (8, 10);
    p.places.addAll({'1': half, '4': (at: 8, seed: 1, drawn: [], picked: {})});
    await p.merge(Progress.parse(file), now: day1);
    expect(p.places.keys, ['4']);
    expect(p.places['4']!.at, 8);
  });

  test('a paper comes whole from the device that marked more of it', () async {
    final [x, y, ...] = papers.first.worth.keys.toList();
    final other = papers[1].worth.keys.first;
    final file = await device(() async {
      p.took[papers.first.id] = 100;
      p.marks.addAll({x: 1, y: .5, other: 1});
    });
    p.took.addAll({papers.first.id: 170, papers[1].id: 90});
    p.marks.addAll({x: 0, other: 0});
    await p.merge(Progress.parse(file), now: day1);
    expect((p.marks[x], p.marks[y], p.took[papers.first.id]), (1, .5, 100));
    expect((p.marks[other], p.took[papers[1].id]), (0, 90));
    // Not while its clock is running here.
    clean();
    await p.sit(papers.first, now: day1);
    await p.merge(Progress.parse(file), now: day1);
    expect(p.marks.containsKey(x), isFalse);
    expect(p.sitting, isNotNull);
  });

  test('the reminder and the clock stay on their device', () async {
    final file = await device(() async {
      p.remindAt = 480;
      await p.sit(papers.first, now: day1);
    });
    p.remindAt = 1200;
    await p.merge(Progress.parse(file), now: day1);
    expect((p.remindAt, p.sitting), (1200, null));
  });

  test('an exam date set here stays, and an earlier one pulls the review in', () async {
    final file = await device(() => p.setExam(DateTime(2027, 2, 20), now: day1));
    await p.setExam(DateTime(2027, 1, 6), now: day1);
    final other = Progress.parse(file)
      ..recalls['j-power'] = Recall(box: 3, due: dayOf(day1) + 14, right: true, asked: dayOf(day1));
    await p.merge(other, now: day1);
    expect(p.exam, DateTime(2027, 1, 6));
    expect(p.recalls['j-power']!.due, dayOf(DateTime(2027, 1, 5)));
  });

  test('any other file is refused, and bad values in a good one are dropped', () async {
    final good = await device(everything);
    for (final text in [
      '',
      'hello',
      '[]',
      '{}',
      '{"tadar":1}',
      '{"tadar":2,"done":[],"exam":"2027-02-14"}',
      '{"tadar":1,"done":["x"],"exam":"2027-02-14"}',
      good.substring(0, good.length ~/ 2),
    ]) {
      expect(() => Progress.parse(text), throwsFormatException, reason: text);
    }
    final bad = Progress.parse(
      '{"tadar":1,"done":[0,5,900],"exam":"2027-02-14","recalls":{"a":[-3,1,true,1],"b":[9,1,true,1]},'
      '"places":{"3":[-1,1,[],{}]},"quizzes":{"א":[5,0]},"marks":{"x":7}}',
    );
    expect(bad.done, {5});
    expect([bad.recalls, bad.places, bad.quizzes, bad.marks], everyElement(isEmpty));
  });
}
