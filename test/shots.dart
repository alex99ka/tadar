// Renders the real screens with the real fonts, at a phone's size, in both
// themes. Overflow or a formula that can't be drawn fails; the pictures land in
// build/shots for a look.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tadar/study/content/course.dart';
import 'package:tadar/study/content/papers.dart';
import 'package:tadar/study/content/terms.dart';
import 'package:tadar/study/progress.dart';
import 'package:tadar/study/review.dart';
import 'package:tadar/ui/home_screen.dart';
import 'package:tadar/ui/settings_page.dart';
import 'package:tadar/ui/study/exam_player.dart';
import 'package:tadar/ui/study/lesson_player.dart';
import 'package:tadar/ui/study/term_sheet.dart';
import 'package:tadar/ui/theme.dart';

Future<void> loadFonts() async {
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
  for (final family in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(family['family'] as String);
    for (final f in family['fonts'] as List) {
      loader.addFont(rootBundle.load((f as Map)['asset'] as String));
    }
    await loader.load();
  }
}

final _root = GlobalKey();

Future<void> show(
  WidgetTester t,
  Widget home,
  Brightness b, {
  Size size = const Size(360, 760),
}) async {
  t.view
    ..physicalSize = size * 2
    ..devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    RepaintBoundary(
      key: _root,
      child: MediaQuery(
        data: MediaQueryData(size: size, devicePixelRatio: 2, disableAnimations: true),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: appTheme(b),
          locale: const Locale('he'),
          supportedLocales: const [Locale('he')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (_, child) => MediaQuery(
            data: MediaQueryData(size: size, devicePixelRatio: 2, disableAnimations: true),
            child: child!,
          ),
          home: home,
        ),
      ),
    ),
  );
  // Images decode outside the test's fake clock.
  await t.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e);
    }
  });
  await t.pump(const Duration(milliseconds: 400));
}

Future<void> snap(WidgetTester t, String name) async {
  debugDisableShadows = false; // the test default paints them as solid blocks
  await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 60)));
  for (final r in t.allRenderObjects) {
    r.markNeedsPaint();
  }
  await t.pump();
  expect(find.textContaining('⚠'), findsNothing, reason: '$name: a formula did not parse');
  expect(find.textContaining(r'$'), findsNothing, reason: '$name: a formula shown as text');
  await t.runAsync(() async {
    final box = _root.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final png = await (await box.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png);
    File('build/shots/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(png!.buffer.asUint8List());
  });
  debugDisableShadows = true;
}

/// One theme per file, so the two run side by side.
void shots(Brightness b) {
  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
    return loadFonts();
  });

  {
    testWidgets('home, exams, concepts (${b.name})', (t) async {
      Progress.instance.done
        ..clear()
        ..addAll([1, 2, 3, 4, 5, 6, 7, 8, 9]);
      // Nine lessons after one day, four and seven.
      final today = dayOf(DateTime.now());
      final exam = Progress.instance.exam;
      Progress.instance.exam = DateTime.now().add(const Duration(days: 42));
      for (final (days, say) in [(1, 'יתרון'), (4, 'בקצב'), (7, 'פיגור')]) {
        Progress.instance.start = today - days;
        await show(t, HomeScreen(key: UniqueKey()), b);
        expect(find.textContaining(say), findsWidgets);
        await snap(t, '${b.name}_pace_$days');
      }
      Progress.instance.exam = exam;
      for (final (i, name) in ['home', 'review', 'exams', 'terms'].indexed) {
        await show(t, HomeScreen(key: ValueKey(i), tab: i), b);
        await snap(t, '${b.name}_$name');
      }
      await show(t, HomeScreen(key: UniqueKey()), b, size: const Size(360, 1900));
      expect(find.textContaining('ד״ר בועז כהן'), findsOneWidget);
      await snap(t, '${b.name}_home_all');
      // One lesson left in the middle is the next one, another is further on.
      const place = (at: 6, seed: 1, drawn: <String>[], picked: <String, int>{});
      Progress.instance.places.addAll({'10': place, '19': place});
      await show(t, HomeScreen(key: UniqueKey()), b, size: const Size(360, 1100));
      expect(find.text('המשך השיעור מעמוד 7'), findsOneWidget);
      expect(find.textContaining('נעצר באמצע'), findsOneWidget);
      await snap(t, '${b.name}_home_halfway');
      Progress.instance.places.clear();
      await show(t, const SettingsPage(), b);
      await snap(t, '${b.name}_settings');
      await show(t, TermPage(termById('convolution')), b);
      await snap(t, '${b.name}_term');
    });

    testWidgets('in a window on the PC (${b.name})', (t) async {
      const size = Size(1000, 820);
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      try {
        for (final (i, name) in ['home', 'review', 'exams', 'terms'].indexed) {
          await show(
            t,
            HomeScreen(key: UniqueKey(), tab: i),
            b,
            size: size,
          );
          await snap(t, '${b.name}_pc_$name');
        }
        await show(t, const SettingsPage(), b, size: size);
        expect(find.text('מקלדת'), findsOneWidget);
        await snap(t, '${b.name}_pc_settings');
        final l = lessonAt(19);
        final cards = 1 + Progress.instance.warmup(l).length;
        for (final (name, at) in [
          ('cover', 0),
          ('card', cards + 1),
          ('question', cards + l.cards.length),
        ]) {
          await show(
            t,
            LessonPlayer(l, key: UniqueKey(), start: at, shuffle: false),
            b,
            size: size,
          );
          await snap(t, '${b.name}_pc_$name');
        }
        await t.tap(find.text('שאל את Claude'));
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
        await t.pumpAndSettle();
        expect(find.text('העתקת התמונה'), findsOneWidget);
        await snap(t, '${b.name}_pc_ask');
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    for (var part = 0; part < 3; part++) {
      testWidgets('concept drawings $part (${b.name})', (t) async {
        for (final (i, term) in terms.indexed) {
          if (i % 3 != part) continue;
          await show(t, TermPage(term, key: UniqueKey()), b, size: const Size(360, 1000));
          await snap(t, '${b.name}_term_${term.id}');
          showTerm(t.element(find.byType(TermPage)), term).ignore();
          await t.pumpAndSettle();
          await snap(t, '${b.name}_peek_${term.id}');
          Navigator.pop(t.element(find.byType(TermPage)));
          await t.pumpAndSettle();
        }
      });
    }

    testWidgets('the whole list of concepts (${b.name})', (t) async {
      await show(t, const Scaffold(body: GlossaryPage()), b, size: const Size(360, 7000));
      await snap(t, '${b.name}_terms_all');
    });

    testWidgets('a chapter quiz, questions that wait (${b.name})', (t) async {
      final p = Progress.instance;
      final c = course.first;
      p.done.addAll(c.lessons.map((l) => l.n));
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      for (final l in c.lessons) {
        for (final (i, q) in l.questions.indexed) {
          await p.answer(q, right: i > 0, now: yesterday);
        }
      }
      expect(p.openQuiz, c);
      for (final (i, name) in ['quiz_card', 'waiting'].indexed) {
        await show(t, HomeScreen(key: UniqueKey(), tab: i), b);
        await snap(t, '${b.name}_$name');
      }
      final quiz = p.quiz(c);
      await show(t, LessonPlayer.quiz(quiz, key: UniqueKey(), shuffle: false), b);
      await snap(t, '${b.name}_quiz_first');
      await show(t, LessonPlayer.quiz(quiz, key: UniqueKey(), start: quiz.length), b);
      await snap(t, '${b.name}_quiz_end');
      p.recalls.clear();
    });

    testWidgets('an answer, a peek at a concept, the export (${b.name})', (t) async {
      final l = lessonAt(19);
      await show(
        t,
        LessonPlayer(
          l,
          start: 1 + Progress.instance.warmup(l).length + l.cards.length,
          shuffle: false,
        ),
        b,
      );
      await snap(t, '${b.name}_q_open');
      await t.tap(find.text('ב'));
      await t.pumpAndSettle();
      await snap(t, '${b.name}_q_answered');
      expect(Progress.instance.recalls, contains(l.questions.first.id));
      await t.tap(find.text('שאל את Claude'));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
      await t.pumpAndSettle();
      expect(find.text('לשאול את Claude'), findsOneWidget);
      await snap(t, '${b.name}_ask');

      await show(t, TermPage(termById('convolution'), key: UniqueKey()), b);
      showTerm(t.element(find.byType(TermPage)), termById('support')).ignore();
      await t.pumpAndSettle();
      await snap(t, '${b.name}_peek');
    });

    testWidgets('a past paper, start to grade (${b.name})', (t) async {
      final p = Progress.instance;
      final paper = papers.first;
      const size = Size(360, 1150);
      await show(t, ExamPlayer(paper, key: UniqueKey()), b, size: size);
      await snap(t, '${b.name}_x_cover');
      await t.tap(find.text('להתחיל, 3 שעות'));
      await t.pumpAndSettle();
      expect(find.text('נשארו 3:00'), findsOneWidget);
      expect(find.text('שאל את Claude'), findsNothing);
      expect(find.text('לפתרון המלא'), findsNothing);
      await snap(t, '${b.name}_x_sitting');
      await t.tap(find.text('השאלה הבאה'));
      await t.pumpAndSettle();
      await t.tap(find.text('השאלה הבאה'));
      await t.pumpAndSettle();
      await t.tap(find.text('הגשה ובדיקה'));
      await t.pumpAndSettle();
      await snap(t, '${b.name}_x_sure');
      await t.tap(find.text('הגשה'));
      await t.pumpAndSettle();
      expect(p.sitting, isNull);
      await snap(t, '${b.name}_x_unmarked');
      // Straight to a part from the table, and a mark for it.
      await t.tap(find.text('ד').first);
      await t.pumpAndSettle();
      await t.tap(find.text('לפתרון המלא'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.textContaining('בערך חצי'));
      await t.tap(find.textContaining('בערך חצי'));
      await t.pumpAndSettle();
      expect(p.marks, {'24b.1ד': 0.5});
      await snap(t, '${b.name}_x_marked');
      await t.tap(find.text('שאל את Claude'));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
      await t.pumpAndSettle();
      expect(find.textContaining('השאלה המלאה מהמבחן'), findsOneWidget);
      await t.tapAt(const Offset(20, 20));
      await t.pumpAndSettle();
      for (final key in paper.worth.keys) {
        await p.mark(key, key.endsWith('ג') ? 0 : 1);
      }
      await show(t, ExamPlayer(paper, key: UniqueKey()), b, size: size);
      await snap(t, '${b.name}_x_graded');
      await show(t, HomeScreen(key: UniqueKey(), tab: 2), b);
      await snap(t, '${b.name}_x_list');
      // The list follows along without being opened anew.
      expect(find.text('ציון 90'), findsOneWidget);
      await p.sit(paper);
      await t.pump();
      expect(find.text('נשארו 3:00'), findsOneWidget);
      p.sitting = (paper.id, DateTime.now().subtract(const Duration(hours: 4)));
      await t.pump(const Duration(seconds: 6));
      await t.pump();
      expect(find.text('נגמר הזמן'), findsOneWidget);
      await p.handIn();
      await t.pump();
      expect(find.text('מחכה לבדיקה'), findsOneWidget);
      p.marks.clear();
      p.took.clear();
    });

    for (final paper in papers) {
      testWidgets('paper ${paper.id} (${b.name})', (t) async {
        final pages = 1 + paper.problems.length + paper.worth.length;
        for (var i = 1; i < pages; i++) {
          await show(
            t,
            ExamPlayer(paper, key: ValueKey(i), start: i),
            b,
            size: const Size(360, 1900),
          );
          final open = find.text('לפתרון המלא');
          if (open.evaluate().isNotEmpty) {
            await t.tap(open);
            await t.pumpAndSettle();
          }
          expect(t.takeException(), isNull, reason: '${paper.id}, page $i');
          await snap(t, '${b.name}_x${paper.id}_${'$i'.padLeft(2, '0')}');
        }
      });
    }

    // LESSONS=28,29 renders only those.
    final only = Platform.environment['LESSONS']?.split(',');
    for (final l in lessons.where((l) => l.ready && (only?.contains('${l.n}') ?? true))) {
      testWidgets('lesson ${l.n} (${b.name})', (t) async {
        // Tall enough to see each page whole.
        const size = Size(360, 1150);
        final pages = 2 + Progress.instance.warmup(l).length + l.cards.length + l.questions.length;
        for (var i = 0; i < pages; i++) {
          await show(
            t,
            LessonPlayer(l, key: ValueKey(i), start: i, shuffle: false),
            b,
            size: size,
          );
          for (final label in [
            'לנסות לבד, ואז הצעד הראשון',
            'הצעד הבא',
            'עוד שורה',
            'שורה אחרונה וסכום',
          ]) {
            while (find.text(label).evaluate().isNotEmpty) {
              await t.ensureVisible(find.text(label));
              await t.tap(find.text(label));
              await t.pump(const Duration(milliseconds: 300));
            }
          }
          final wrong = t.takeException();
          expect(wrong, isNull, reason: 'lesson ${l.n}, page $i');
          await snap(t, '${b.name}_l${l.n}_${'$i'.padLeft(2, '0')}');
        }
      });
    }
  }
}
