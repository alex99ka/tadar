import '../dsp.dart';
import '../model.dart';
import 'ch01_complex.dart';
import 'ch02_sampling.dart';
import 'ch03_operations.dart';
import 'ch04_convolution.dart';

const _must = Weight.must, _useful = Weight.useful, _bg = Weight.background;

/// The whole course in study order. Lessons without cards are still being
/// written and show as such.
const course = <Chapter>[
  ch01,
  ch02,
  ch03,
  ch04,
  Chapter('ה', 'מתאם', [
    Lesson(23, 'זווית בין אותות', _bg, 'הרצאה 6'),
    Lesson(24, 'מתאם מנורמל', _bg, 'הרצאה 7'),
    Lesson(25, 'מתאם צולב', _bg, 'הרצאה 7, מטלה 3'),
    Lesson(26, 'אותות זוגיים ואי-זוגיים', _bg, 'מטלה 3'),
    Lesson(27, 'רעש, תבניות ומחזור', _bg, 'הרצאה 8, מטלה 3'),
  ]),
  Chapter('ו', 'טור פורייה', [
    Lesson(28, 'קוסינוס בריבוע', _must, 'הרצאה 8'),
    Lesson(29, 'חזקות של סינוס וקוסינוס', _must, 'הרצאות 9, 17, מטלה 4'),
    Lesson(30, 'מכפלות עם פאזה', _must, 'מטלה 4, מבחן 2025 א'),
    Lesson(31, 'משפט פורייה וספקטרום', _must, 'הרצאה 9'),
    Lesson(32, 'התכנסות ותופעת גיבס', _useful, 'הרצאות 9–10'),
    Lesson(33, 'DC, הרמוניות וקיטום', _useful, 'הרצאה 10, מטלה 4'),
    Lesson(34, 'מתי סכום הוא מחזורי', _must, 'הרצאה 16'),
    Lesson(35, 'מקדמים ושן המסור', _useful, 'מבחן 2024 ב'),
  ]),
  Chapter('ז', 'DFT', [
    Lesson(36, 'מה DFT עושה', _must, 'הרצאות 10–11'),
    Lesson(37, 'ארבע נקודות ביד', _must, 'הרצאה 11'),
    Lesson(38, 'שלוש ושש נקודות', _must, 'הרצאה 12, מטלה 4'),
    Lesson(39, 'ליניאריות, מחזוריות והזזה', _must, 'הרצאות 12–13, מטלה 4'),
    Lesson(40, 'סימטריה וציור על טווח רחב', _must, 'הרצאות 12–13, מטלה 4'),
    Lesson(41, 'פרסבל ורכבת הלמים', _useful, 'הרצאות 11–12, מטלה 4'),
    Lesson(42, 'DFT הפוך', _must, 'הרצאה 13'),
    Lesson(43, 'סכום קוסינוסים', _must, 'הרצאות 13–14'),
  ]),
  Chapter('ח', 'תדרים וזליגה', [
    Lesson(44, 'ממקום k לתדר', _must, 'הרצאות 14–15'),
    Lesson(45, 'אמפליטודה, פאזה ו-DC כפול', _must, 'הרצאה 15'),
    Lesson(46, 'לבחור N ו-L', _must, 'הרצאה 16'),
    Lesson(47, 'מהי זליגה', _must, 'הרצאות 17–18'),
    Lesson(48, 'למה זליגה קורית', _must, 'הרצאות 17–18'),
    Lesson(49, 'איזה גרף נכון', _must, 'הרצאה 18, מבחן 2026 ב'),
    Lesson(50, 'למנוע זליגה', _useful, 'הרצאה 18'),
  ]),
  Chapter('ט', 'מערכות', [
    Lesson(51, 'מערכת וליניאריות', _must, 'הרצאות 19–20'),
    Lesson(52, 'קביעות בזמן', _must, 'הרצאה 20'),
    Lesson(53, 'סיבתיות ויציבות', _must, 'הרצאה 20'),
    Lesson(54, 'תגובת הלם', _must, 'הרצאות 19–20'),
    Lesson(55, 'תכונות מתוך תגובת ההלם', _must, 'הרצאה 20'),
    Lesson(56, 'חיבור בטור ובמקביל', _must, 'הרצאה 21'),
    Lesson(57, 'למצוא מערכת חסרה', _must, 'מבחנים 2025 ב, 2026 א'),
    Lesson(58, 'מערכת רקורסיבית', _must, 'מבחן 2024 ב'),
  ]),
  Chapter('י', 'תגובת תדר', [
    Lesson(59, 'קוסינוס נכנס, קוסינוס יוצא', _must, 'הרצאה 21'),
    Lesson(60, 'תגובת התדר, אמפליטודה ופאזה', _must, 'הרצאות 22–23'),
    Lesson(61, 'השהיה וקיפול תדר', _must, 'הרצאה 22'),
    Lesson(62, 'ממוצע וקפיצת הפאזה', _must, 'הרצאה 23'),
    Lesson(63, 'הפרש וארבעת המסננים', _must, 'הרצאה 23'),
    Lesson(64, 'המסנן שחזר בשלושה מבחנים', _must, 'מבחנים 2025 ב, 2026 א, 2026 ב'),
    Lesson(65, 'ממוצע נע ומעבר בין הצגות', _must, 'הרצאה 23, מבחנים 2024 ב, 2025 א'),
  ]),
  Chapter('יא', 'Python', [
    Lesson(66, 'אותות וקונבולוציה בקוד', _bg, 'מטלות 1–3'),
    Lesson(67, 'DFT וגרפים בקוד', _bg, 'מטלות 1, 4'),
  ]),
];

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
