import '../dsp.dart';
import '../model.dart';
import 'ch01_complex.dart';
import 'ch02_sampling.dart';
import 'ch03_operations.dart';
import 'ch04_convolution.dart';
import 'ch05_correlation.dart';
import 'ch06_fourier.dart';
import 'ch07_dft.dart';
import 'ch08_leakage.dart';
import 'ch09_systems.dart';
import 'ch10_response.dart';
import 'ch11_python.dart';

/// The whole course in study order. Lessons without cards are still being
/// written and show as such.
const course = <Chapter>[ch01, ch02, ch03, ch04, ch05, ch06, ch07, ch08, ch09, ch10, ch11];

final lessons = [for (final c in course) ...c.lessons];
Lesson lessonAt(int n) => lessons[n - 1];
Lesson lessonOf(Question q) => lessons.firstWhere((l) => l.questions.contains(q));
Chapter chapterOf(Lesson l) => course.firstWhere((c) => c.lessons.contains(l));

/// What the five past papers asked: one row per exam topic, one flag per paper.
const examPapers = ['2024 ב', '2025 א', '2025 ב', '2026 א', '2026 ב'];
const examTopics = <(String, List<bool>)>[
  ('תגובת תדר ומסננים', [true, true, true, true, true]),
  ('DFT והפוך', [false, true, true, true, true]),
  ('פורייה וזליגה', [true, true, false, false, true]),
  ('תגובת הלם וקונבולוציה', [true, false, true, true, false]),
];

/// A signal used where a picture of "a signal" is all that's needed.
const sampleSignal = Sig([1, 2, 3, 4, 3, 2, 1], -2);
