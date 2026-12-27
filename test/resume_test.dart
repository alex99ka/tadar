// Closing a lesson or a quiz in the middle must not lose it.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadar/study/content/course.dart';
import 'package:tadar/study/model.dart';
import 'package:tadar/study/progress.dart';
import 'package:tadar/ui/home_screen.dart';
import 'package:tadar/ui/study/lesson_player.dart';
import 'package:tadar/ui/study/rich.dart';

import 'shots.dart';

void main() {
  final p = Progress.instance;
  setUpAll(loadFonts);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    p
      ..done.clear()
      ..recalls.clear()
      ..quizzes.clear()
      ..places.clear();
  });

  /// What is left after the phone closed the app: only what was saved.
  Future<void> reopen() async {
    final saved = (await SharedPreferences.getInstance()).getString('study')!;
    p
      ..done.clear()
      ..recalls.clear()
      ..quizzes.clear()
      ..places.clear()
      ..read(jsonDecode(saved) as Map<String, dynamic>);
  }

  Future<void> press(WidgetTester t, String label) async {
    await t.tap(find.text(label));
    await t.pumpAndSettle();
  }

  /// The options, in the order they are on the page.
  List<String> options(WidgetTester t, Question q) {
    final rows = {
      for (final o in q.options)
        o: t.getTopLeft(find.byWidgetPredicate((w) => w is Rich && w.text == o).first).dy,
    };
    return q.options.toList()..sort((a, b) => rows[a]!.compareTo(rows[b]!));
  }

  testWidgets('a lesson opens where it was closed, with its answers and warm-up', (t) async {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    for (final q in lessonAt(1).questions) {
      await p.answer(q, right: true, now: yesterday);
    }
    final l = lessonAt(2);
    final warmup = p.warmup(l);
    expect(warmup, hasLength(3));
    const size = Size(360, 1500);
    await show(t, LessonPlayer(l, key: UniqueKey()), Brightness.light, size: size);
    final pages = 2 + warmup.length + l.cards.length + l.questions.length;
    await press(t, 'התחלה');
    await press(t, 'א'); // answered today, so a new draw would leave it out
    final order = options(t, warmup.first);
    final picked = {...p.places['2']!.picked};
    expect(picked.keys, [warmup.first.id]);
    await press(t, 'המשך');
    expect(find.text('עמוד 3 מתוך $pages'), findsOneWidget);

    await reopen();
    await show(t, HomeScreen(key: UniqueKey()), Brightness.light, size: size);
    expect(find.text('נעצר באמצע: ${l.title}'), findsOneWidget);
    p.done.add(1);
    await show(t, HomeScreen(key: UniqueKey()), Brightness.light, size: size);
    await press(t, 'המשך השיעור מעמוד 3');
    expect(find.text('עמוד 3 מתוך $pages'), findsOneWidget);
    await t.drag(find.byType(PageView).last, const Offset(-300, 0)); // back, right to left
    await t.pumpAndSettle();
    expect(find.text('עמוד 2 מתוך $pages'), findsOneWidget);
    expect(find.text('המשך'), findsOneWidget); // still answered
    expect(options(t, warmup.first), order);
    expect(p.places['2']!.picked, picked);

    // Finishing it, or asking for a clean start, forgets the place.
    await t.tap(find.byTooltip('סגירה'));
    await t.pumpAndSettle();
    await press(t, 'לפתוח מההתחלה');
    expect(find.text('התחלה'), findsOneWidget);
    await press(t, 'התחלה');
    expect(p.places, contains('2'));
    await p.finish(l);
    expect(p.places, isEmpty);
  });

  testWidgets('a chapter quiz keeps its ten questions', (t) async {
    final c = course.first;
    p.done.addAll(c.lessons.map((l) => l.n));
    var quiz = p.quiz(c);
    Future<void> open() => show(
      t,
      LessonPlayer.quiz(
        quiz,
        key: UniqueKey(),
        chapter: c,
        onScore: (right, of) => p.finishQuiz(c, right, of),
      ),
      Brightness.light,
      size: const Size(360, 1500),
    );
    await open();
    await press(t, 'א');
    await press(t, 'המשך');
    final place = p.places[c.letter]!;
    expect(place.at, 1);
    expect(place.drawn, [for (final q in quiz) q.id]);

    await reopen();
    quiz = p.quiz(c); // another draw, as opening it from home makes
    await open();
    expect(find.text('עמוד 2 מתוך 11'), findsOneWidget);
    for (var i = 1; i < 10; i++) {
      await press(t, 'דילוג על השאלה');
    }
    expect(p.places[c.letter]!.drawn, place.drawn);
    final first = Progress.questions(place.drawn).first;
    final right = place.picked[first.id] == first.answer ? 1 : 0;
    expect(find.text('$right מתוך 10 נכונות'), findsOneWidget);
    await press(t, 'סיום');
    expect(p.quizzes, {c.letter: (right, 10)});
    expect(p.places, isEmpty);
  });
}
