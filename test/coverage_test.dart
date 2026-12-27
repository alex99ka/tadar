import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tadar/study/content/course.dart';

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
