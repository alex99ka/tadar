// On the PC a lesson is read with the keyboard, and the window is wider than
// the page.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadar/study/content/course.dart';
import 'package:tadar/study/progress.dart';
import 'package:tadar/ui/study/lesson_player.dart';
import 'package:tadar/ui/study/notebook.dart';

import 'shots.dart';

void main() {
  setUpAll(loadFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('arrows, numbers and Enter go through a lesson', (t) async {
    final p = Progress.instance;
    final l = lessonAt(1);
    final pages = 2 + l.cards.length + l.questions.length;
    await show(
      t,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => LessonPlayer(l, shuffle: false)),
          ),
          child: const Text('home'),
        ),
      ),
      Brightness.light,
      size: const Size(1000, 420),
    );
    await t.tap(find.text('home'));
    await t.pumpAndSettle();
    Future<void> key(LogicalKeyboardKey k) async {
      await t.sendKeyEvent(k);
      await t.pumpAndSettle();
    }

    void at(int page) => expect(find.text('עמוד $page מתוך $pages'), findsOneWidget);

    at(1);
    await key(LogicalKeyboardKey.arrowRight); // nothing before the cover
    at(1);
    await key(LogicalKeyboardKey.enter);
    at(2);
    await key(LogicalKeyboardKey.arrowRight);
    at(1);
    for (var i = 0; i < l.cards.length; i++) {
      await key(LogicalKeyboardKey.arrowLeft);
    }
    at(1 + l.cards.length);

    // Down the page and back, on whichever page is open.
    ScrollPosition page() => Scrollable.of(t.element(find.byType(Snap).first)).position;
    expect(page().maxScrollExtent, greaterThan(0));
    await key(LogicalKeyboardKey.arrowDown);
    expect(page().pixels, greaterThan(0));
    await key(LogicalKeyboardKey.pageUp);
    expect(page().pixels, 0);

    await key(LogicalKeyboardKey.arrowLeft);
    final q = l.questions.first;
    await key(LogicalKeyboardKey.enter); // skipping is a choice, not a slip
    at(2 + l.cards.length);
    await key(LogicalKeyboardKey(LogicalKeyboardKey.digit1.keyId + q.options.length));
    expect(p.recalls, isNot(contains(q.id))); // no such answer
    await key(LogicalKeyboardKey.digit2);
    expect(p.places['1']!.picked.keys, [q.id]);
    await key(LogicalKeyboardKey.digit1); // answered once
    expect(p.places['1']!.picked, hasLength(1));

    for (var i = 1; i < l.questions.length + 1; i++) {
      await key(LogicalKeyboardKey.arrowLeft);
    }
    at(pages);
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.sendKeyEvent(LogicalKeyboardKey.enter); // must not close what is under it
    await t.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(p.done, contains(1));
  });
}
