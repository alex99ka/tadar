import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tadar/study/content/course.dart';
import 'package:tadar/study/content/papers.dart';
import 'package:tadar/study/model.dart';

/// Pages per lecture. Lecture 8 has a third page, and it is blank.
const pages = [1, 3, 2, 4, 4, 3, 2, 2, 3, 3, 3, 3, 3, 2, 3, 2, 2, 4, 3, 4, 3, 3, 4];
const exercises = [15, 7, 6, 7];
const exams = ['24ב', '25א', '25ב', '26א', '26ב'];

Set<int> numbers(String s) => {
  for (final m in RegExp(r'(\d+)(?:–(\d+))?').allMatches(s))
    for (var i = int.parse(m[1]!); i <= int.parse(m[2] ?? m[1]!); i++) i,
};

/// The numbers after "הרצאה/הרצאות" or "מטלה/מטלות" in a lesson's label.
Set<int> labelled(String label, String word) =>
    numbers(RegExp('$word(?:ה|ות) ([\\d–, ]+)').firstMatch(label)?[1] ?? '');

void main() {
  final row = RegExp(r'^\| ([המב][\dאב]+\.\d+) \| ([\d, ]+) \| .+ \|$');
  final rows = [
    for (final line in File(
      'docs/material.md',
    ).readAsStringSync().split('## טעויות').first.split('\n'))
      if (row.firstMatch(line) case final m?) (m[1]!, numbers(m[2]!)),
  ];

  test('every page and every question has a lesson, once', () {
    expect(rows.map((r) => r.$1), [
      for (final (i, n) in pages.indexed)
        for (var p = 1; p <= n; p++) 'ה${i + 1}.$p',
      for (final (i, n) in exercises.indexed)
        for (var q = 1; q <= n; q++) 'מ${i + 1}.$q',
      for (final e in exams)
        for (var q = 1; q <= 3; q++) 'ב$e.$q',
    ]);
  });

  test('every past question is there whole, with its lessons from the table', () {
    final lessonsOf = {for (final (source, to) in rows) source: to};
    // What each part is worth, read off the scans.
    const points = {
      'ב24ב.1': [9, 9, 8, 9], 'ב24ב.2': [7, 7, 7, 7, 7], 'ב24ב.3': [25, 10], //
      'ב25א.1': [8, 9, 9, 8], 'ב25א.2': [17, 17], 'ב25א.3': [10, 10, 10, 4], //
      'ב25ב.1': [10, 24], 'ב25ב.2': [24, 10], 'ב25ב.3': [18, 16], //
      'ב26א.1': [17, 17], 'ב26א.2': [24, 10], 'ב26א.3': [17, 17], //
      'ב26ב.1': [10, 8, 8, 8], 'ב26ב.2': [17, 17], 'ב26ב.3': [24, 10],
    };
    final seen = <String, List<int>>{};
    for (final (i, p) in papers.indexed) {
      expect(p.title, '20${exams[i].substring(0, 2)}, מועד ${exams[i][2]}');
      for (final q in p.problems) {
        final label = 'ב${exams[i]}.${q.n}';
        seen[label] = [for (final a in q.parts) a.points];
        expect(q.lessons.toSet(), lessonsOf[label], reason: label);
        expect(q.parts.map((a) => a.letter).join(), 'אבגדה'.substring(0, q.parts.length));
        for (final s in q.scans) {
          expect(File('assets/notebook/${s.name}.webp').existsSync(), isTrue, reason: s.name);
          expect(s.source, contains(p.title.replaceFirst(',', '')));
        }
        for (final a in q.parts) {
          expect(a.solution.whereType<Steps>().length, lessThan(2), reason: label);
          expect(a.solution, isNotEmpty, reason: label);
        }
      }
    }
    expect(seen, points);
  });

  test('every lesson teaches something from the material, and says from where', () {
    for (final l in lessons) {
      final from = [
        for (final (source, to) in rows)
          if (to.contains(l.n)) source,
      ];
      expect(from, isNotEmpty, reason: l.title);
      Set<int> of(String kind) => {
        for (final s in from)
          if (s[0] == kind) int.parse(s.substring(1).split('.').first),
      };
      expect(labelled(l.source, 'הרצא'), of('ה'), reason: '${l.n} ${l.source}');
      expect(labelled(l.source, 'מטל'), of('מ'), reason: '${l.n} ${l.source}');
      for (final m in RegExp(r'20(\d\d) (?:מועד )?([אב])').allMatches('${l.source} ${l.exams}')) {
        expect(from.any((s) => s.startsWith('ב${m[1]}${m[2]}.')), isTrue, reason: '${l.n} ${m[0]}');
      }
    }
    expect(rows.expand((r) => r.$2).toSet().difference({for (final l in lessons) l.n}), isEmpty);
  });
}
