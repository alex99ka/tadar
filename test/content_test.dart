import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tadar/study/ask_claude.dart';
import 'package:tadar/study/content/course.dart';
import 'package:tadar/study/content/terms.dart';
import 'package:tadar/study/dsp.dart';
import 'package:tadar/study/model.dart';
import 'package:tadar/study/progress.dart';

Question q(String id) => lessons.expand((l) => l.questions).firstWhere((q) => q.id == id);
String right(String id) => q(id).options[q(id).answer];
Sig rect(int a, int b) => Sig(List.filled(b - a + 1, 1), a);

void main() {
  group('worked answers agree with the maths', () {
    const x1 = Sig([-1, -1, 2, 1], -1), x2 = Sig([1, 0, 1, 0, -2, 3], -3);

    test('lecture 5: the table, its place and the sum check', () {
      final y = conv(x1, x2);
      expect(y.v, [-1, -1, 1, 0, 4, 0, -7, 4, 3]);
      expect([y.start, y.end], [-4, 4]);
      expect(y.sum, x1.sum * x2.sum);
      expect(y[-4], -1); // the notebook's line says 1
    });

    test('2025 B, question 1', () {
      const s = Sig([1, 1, -1], -1), t = Sig([1, -1]);
      final first = combine(2, s, -1, t);
      expect(seqTex(first), r'\{2,\underset{\uparrow}{1},-1\}');
      expect(seqTex(conv(first, s)), r'\{2,3,\underset{\uparrow}{-2},-2,1\}');
    });

    test('questions', () {
      expect(right('conv-length'), '${conv(rect(0, 4), rect(0, 2)).v.length}');
      final range = conv(rect(-2, 1), rect(0, 3));
      expect(right('conv-start'), '\$[${range.start},${range.end}]\$');
      expect(
        right('conv-small'),
        '\$${seqTex(conv(const Sig([1, 2], -1), const Sig([1, -1], -1)))}\$',
      );
      expect(right('conv-sum-check'), '${conv(const Sig([1, 2, 1]), const Sig([3, -1])).sum}');
      expect(right('conv-rect'), '${conv(rect(0, 3), rect(-2, 1))[0]}');
    });
  });

  group('every lesson', () {
    final questions = lessons.expand((l) => l.questions).toList();

    test('is numbered in order', () {
      expect(lessons.map((l) => l.n), [for (var i = 1; i <= 67; i++) i]);
    });

    test('question ids are unique, answers and traps point at options', () {
      expect(questions.map((q) => q.id).toSet().length, questions.length);
      for (final q in questions) {
        expect(q.answer, lessThan(q.options.length), reason: q.id);
        expect(q.options.toSet().length, q.options.length, reason: q.id);
        for (final t in q.traps.keys) {
          expect(t, allOf(isNot(q.answer), lessThan(q.options.length)), reason: q.id);
        }
      }
    });

    test('written ones are whole, and their notebook crops exist', () {
      for (final l in lessons.where((l) => l.ready)) {
        expect(l.goal, isNotEmpty, reason: l.title);
        expect(l.summary, isNotEmpty, reason: l.title);
        expect(l.questions.length, inInclusiveRange(4, 8), reason: l.title);
        for (final b in l.cards.expand((c) => c.blocks).whereType<Shot>()) {
          expect(File('assets/notebook/${b.name}.webp').existsSync(), isTrue, reason: b.name);
        }
      }
    });
  });

  /// A rough clock: reading, then thinking time for whatever isn't prose.
  double minutes(Lesson l) {
    int words(String s) => s
        .replaceAll(RegExp(r'\$[^$]+\$'), 'x')
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    double seconds(Block b) => switch (b) {
      P(:final text) => words(text) / 2,
      M() => 6,
      Steps(:final steps) => steps.fold(
        0,
        (s, x) => s + words(x.text) / 2 + (x.tex == null ? 3 : 9),
      ),
      Graph(:final knobs) => knobs.isEmpty ? 10 : 30,
      Plane(:final knobs) => knobs.isEmpty ? 10 : 25,
      LongMul() || ConvLab() => 40,
      Grid(:final rows) => rows.length * 4,
      Code(:final text) => text.split('\n').length * 4,
      Dft() => 20,
      Stems() || Shot() || Diagram() => 8,
    };
    final cards = l.cards.expand((c) => c.blocks).fold(0.0, (s, b) => s + seconds(b));
    final questions = l.questions.fold(
      0.0,
      (s, q) => s + 25 + (words(q.text) + words(q.why)) / 2 + q.given.length * 10,
    );
    const warmup = 3 * 25;
    return (cards + questions + warmup) / 60;
  }

  test('no Hebrew inside a formula: its fonts have no such letters', () {
    final hebrew = RegExp(r'\\text\{[^}]*[א-ת]');
    for (final f in Directory('lib/study').listSync(recursive: true).whereType<File>()) {
      expect(hebrew.firstMatch(f.readAsStringSync())?[0], isNull, reason: f.path);
    }
  });

  test('a lesson takes about ten minutes', () {
    final off = {
      for (final l in lessons.where((l) => l.ready))
        if (minutes(l) case final m when m < 7 || m > 12) '${l.n}. ${l.title}': m,
    };
    expect(off, isEmpty);
  });

  group('concepts', () {
    test('the longest one wins, with prefixes, and not inside a word', () {
      Iterable<String> found(String s) => termsIn(s).map((t) => t.id);
      expect(found('מצא את תגובת ההלם'), ['impulse-response']);
      expect(found('בקונבולוציה ושההלמים'), ['convolution', 'impulse']);
      expect(found('נהלמים'), isEmpty);
    });

    test('every form is caught whole, and every lesson exists', () {
      for (final t in terms) {
        expect(lessonAt(t.lesson).n, t.lesson);
        for (final f in t.forms) {
          expect(termsIn('יש $f כאן'), {t}, reason: f);
        }
      }
    });
  });

  test('a question sent to Claude stands on its own', () {
    for (final l in lessons) {
      for (final q in l.questions) {
        final order = [for (var i = q.options.length - 1; i >= 0; i--) i];
        final wrong = q.answer == 0 ? 1 : 0;
        final t = askClaudeText(
          lesson: l,
          question: q,
          order: order,
          picked: wrong,
          doubt: 'למה?',
          pictures: 1,
        );
        for (final part in [
          'למה?', 'שיעור ${l.n}: ${l.title}', chapterOf(l).title, l.source, //
          q.text, ...q.options, q.why, ...l.formulas, 'לא נכון', r'\Delta_S[n]',
          for (final term in termsIn(q.text)) term.short,
        ]) {
          expect(t, contains(part), reason: q.id);
        }
        // Letters follow the order that was on screen.
        const letters = ['א', 'ב', 'ג', 'ד', 'ה'];
        expect(t, contains('התשובה הנכונה: ${letters[order.indexOf(q.answer)]}'));
      }
      for (final c in l.cards) {
        final t = askClaudeText(lesson: l, card: c);
        expect(t, contains(c.title));
        expect(t, isNot(contains('Instance of')));
      }
    }
  });

  test('days left count calendar days, never below zero', () {
    final p = Progress.instance;
    expect(p.daysLeft(DateTime(2026, 12, 27, 23, 59)), 49);
    expect(p.daysLeft(DateTime(2027, 2, 14, 8)), 0);
    expect(p.daysLeft(DateTime(2027, 3)), 0);
  });
}
