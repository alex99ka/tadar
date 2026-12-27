import '../dsp.dart';
import '../model.dart';
import 'ch04_convolution.dart';

const _must = Weight.must, _useful = Weight.useful, _bg = Weight.background;

/// The whole course in study order. Lessons without cards are still being
/// written and show as such.
const course = <Chapter>[
  Chapter('א', 'מרוכבים', [
    Lesson(1, 'חשבון וחזקות של j', _must, 'מטלה 1'),
    Lesson(2, 'צמוד, ערך מוחלט וחילוק', _must, 'מטלה 1'),
    Lesson(3, 'המישור המרוכב ו-Arg', _must, 'מטלה 1'),
    Lesson(4, 'הצגה מעריכית', _must, 'מטלה 1'),
    Lesson(5, 'אוילר ואוילר הפוכה', _must, 'מטלה 1'),
    Lesson(6, 'שורשי יחידה וסיבוב', _must, 'מטלה 1'),
    Lesson(7, 'גודל, פאזה וקפיצות', _must, 'מטלה 1'),
  ]),
  Chapter('ב', 'אותות ודגימה', [
    Lesson(8, 'רציף, בדיד ודגימה', _useful, 'הרצאות 1–2'),
    Lesson(9, 'נייקוויסט וקיפול', _useful, 'הרצאה 2, מטלה 2'),
    Lesson(10, 'אמפליטודה, תדר ופאזה', _useful, 'הרצאות 2–3, מטלה 2'),
    Lesson(11, 'לקרוא אות מגרף', _useful, 'הרצאה 3, מטלה 2'),
    Lesson(12, 'מחזור, DC וקול', _bg, 'הרצאה 3'),
  ]),
  Chapter('ג', 'פעולות על אותות', [
    Lesson(13, 'כפל, סכום ומכפלה', _useful, 'הרצאה 4, מטלה 2'),
    Lesson(
      14,
      'הזזה, היפוך וכיווץ',
      _useful,
      'הרצאה 4, מטלה 2',
      questions: [
        Question(
          'shift-direction',
          r'לאן זז הגרף של $x[n-2]$ ביחס ל-$x[n]$?',
          options: ['שתי דגימות ימינה', 'שתי דגימות שמאלה', 'הוא לא זז, רק מתהפך'],
          answer: 0,
          why: r'מה שקרה ב-$n=0$ קורה עכשיו כש-$n-2=0$, כלומר ב-$n=2$. מינוס הוא השהיה, ימינה.',
          traps: {1: r'שמאלה זז $x[n+2]$.'},
        ),
      ],
    ),
    Lesson(15, 'מדרגה, חלון ומלבן', _useful, 'הרצאה 4, מטלה 2'),
    Lesson(
      16,
      'הלם ופירוק להלמים',
      _must,
      'הרצאה 4, מטלה 2',
      questions: [
        Question(
          'impulse-sum',
          r'איך כותבים את $\{\underset{\uparrow}{3},0,-2\}$ כסכום הלמים?',
          options: [
            r'$3\delta[n]-2\delta[n-2]$',
            r'$3\delta[n]-2\delta[n+2]$',
            r'$3\delta[n]-2\delta[n-1]$',
          ],
          answer: 0,
          why: r'דגימה שערכה $c$ במקום $k$ היא $c\,\delta[n-k]$. הערך $-2$ נמצא ב-$n=2$.',
          traps: {1: r'$\delta[n+2]$ נמצא ב-$n=-2$.'},
        ),
      ],
    ),
    Lesson(17, 'סכומים, טור הנדסי ואנרגיה', _useful, 'הרצאה 5'),
  ]),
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
