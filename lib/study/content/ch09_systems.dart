import 'dart:math';

import '../dsp.dart';
import '../model.dart';

double _hill(double n) => max(0, 4 - n.abs());

/// x[2n]: the delay before the system, and after it.
double _delayFirst(double n, List<double> k) => _hill(2 * n - k[0]);
double _delayLast(double n, List<double> k) => _hill(2 * (n - k[0]));
String _delaySay(List<double> k) => k[0] == 0
    ? r'$k=0$: אין הזזה, ושני הפלטים זהים.'
    : 'הזזה לפני המערכת הזיזה את הפלט ב-${short(k[0] / 2)}. הזזה אחריה הזיזה ב-${short(k[0])}.';

double _power(double n, List<double> k) => n < 0 ? 0 : pow(k[0], n) * 1.0;
String _powerSay(List<double> k) => k[0] < 1
    ? 'הסכום הוא \$\\frac1{1-${short(k[0])}}=${short(1 / (1 - k[0]))}\$. המערכת יציבה.'
    : 'הערכים לא יורדים, והסכום אינסופי. המערכת לא יציבה.';

double halves(double n, List<double> _) => n < 0 ? 0 : pow(2, -n) * 1.0;

double _stepped(double n, List<double> k) => n < 0 ? 0 : (1 - pow(k[0], n + 1)) / (1 - k[0]);
String _steppedSay(List<double> k) =>
    'הפלט עולה ומתייצב ליד \$\\frac1{1-a}=${short(1 / (1 - k[0]))}\$.';

/// y[n] = a·y[n−1] + x[n] for five samples of 1, and what is left of them.
double _memory(double n, List<double> k) {
  var y = 0.0;
  for (var i = 0; i <= n; i++) {
    y = k[0] * y + (i < 5 ? 1 : 0);
  }
  return y;
}

double _five(double n, List<double> _) => n >= 0 && n < 5 ? 1 : 0;
String _memorySay(List<double> k) => switch (k[0]) {
  0 => r'$a=0$: אין זיכרון. הפלט הוא הקלט.',
  < 0 => r'$a$ שלילי: הזיכרון מתהפך בכל צעד, והפלט מתנדנד.',
  _ => 'גם אחרי שהקלט נגמר, הפלט דועך לאט. בכל צעד הוא נכפל ב-${short(k[0])}.',
};

const _missS = Sig([-1, 1, 2]);
const _h = Sig([1, -1, -1, 0, 2, -1]);

const exam26Blocks = Diagram(
  Parallel([
    Chain([Box('S'), Box('S')]),
    Box('T'),
  ]),
  frame: 'R',
);
const exam25Blocks = Diagram(
  Chain([
    Parallel([
      Chain([Gain(-1), Box('T')]),
      Chain([Gain(2), Box('S')]),
    ]),
    Box('S'),
  ]),
  frame: 'R',
);

const memoryGraph = Graph(
  [
    Trace('x[n]', Role.input, _five, every: everyOne, faint: true),
    Trace('y[n]', Role.output, _memory, every: everyOne),
  ],
  x: Ruler(0, 12, name: 'n'),
  y: Ruler(-1, 4),
  knobs: [Knob('a', -0.8, 0.8, 0.5, step: 0.1)],
  say: _memorySay,
);

const decayGraph = Graph(
  [Trace(r'\Delta[n]', Role.system, _power, every: everyOne)],
  x: Ruler(-2, 10, name: 'n'),
  y: Ruler(0, 3, step: 0.5),
  knobs: [Knob('a', 0.5, 1.1, 0.7, step: 0.1)],
  say: _powerSay,
);

const ch09 = Chapter('ט', 'מערכות', [
  Lesson(
    51,
    'מערכת וליניאריות',
    Weight.must,
    'הרצאות 19–20',
    goal: 'להבין מהי מערכת, ולהוכיח או להפריך שהיא ליניארית.',
    cover: Sig([-4, -3, -2, -1, 0, 1, 1, 1, 1], -4),
    cards: [
      LessonCard('אות נכנס, אות יוצא', [
        P('מערכת בזמן בדיד מקבלת אות ומחזירה אות:'),
        Diagram(Box('S'), input: 'x[n]', output: 'S(x)[n]'),
        P('לאות שנכנס קוראים בקורס גם **אות מבוא**, ולאות שיוצא **אות תגובה**.'),
        P(
          r'$x[n]$ הוא הערך של הקלט בזמן $n$. הפלט הוא אות שנקרא $S(x)$, ו-$S(x)[n]$ הוא הערך שלו בזמן $n$.',
        ),
        P(
          r'שימו לב: כותבים $S(x)[n]$ ולא $S(x[n])$. המערכת מקבלת אות שלם, לא מספר אחד. לכן הפלט ברגע מסוים יכול להיות תלוי בהרבה דגימות.',
        ),
      ], mark: Mark.definition),
      LessonCard('דוגמה: מערכת שחותכת', [
        P(r'$S(x)[n]=\min\{1,x[n]\}$, והקלט הוא $x[n]=n$:'),
        Stems([
          StemRow('x', Sig([-4, -3, -2, -1, 0, 1, 2, 3, 4], -4), Role.input),
          StemRow('S(x)', Sig([-4, -3, -2, -1, 0, 1, 1, 1, 1], -4), Role.output),
        ]),
        P('כל מה שמעל 1 נחתך. מה שמתחת עובר בלי שינוי.'),
      ], mark: Mark.example),
      LessonCard('קונבולוציה מול כפל', [
        P(r'$S(x)=u*x$ ו-$T(x)=u\cdot x$. מה יוצא מכל אחת כש-$x[n]=2^n$?'),
        Steps([
          Step(
            r'ב-$S$ סוכמים את כל העבר. זה טור הנדסי:',
            r'S(x)[n]=\sum_{k=0}^\infty2^{n-k}=2^n\cdot\frac1{1-\frac12}=2^{n+1}',
          ),
          Step(r'ב-$T$ כופלים דגימה בדגימה:', r'T(x)[n]=\begin{cases}2^n&n\ge0\\0&n<0\end{cases}'),
        ]),
        P('סימן דומה, מערכות שונות לגמרי. כוכבית היא קונבולוציה.'),
      ], mark: Mark.example),
      LessonCard('מערכת ליניארית', [
        P('**חיבוריות:** לכל שני אותות'),
        M(r'S(x_1+x_2)=S(x_1)+S(x_2)'),
        P(r'**הומוגניות:** לכל אות ולכל מספר $c$'),
        M(r'S(cx)=c\,S(x)'),
        P('מערכת ליניארית מקיימת את שתיהן. אפשר לחבר לפני המערכת או אחריה, ומקבלים אותו דבר:'),
        Shot('l19_blocks', 'הרצאה 19, עמוד 3'),
        P('למה זה חשוב: אפשר לחתוך קלט ארוך לחתיכות, לטפל בכל אחת לבד ולחבר.'),
      ], mark: Mark.definition),
      LessonCard('להוכיח שמערכת ליניארית', [
        P(r'$S(x)[n]=2x[n]+3x[n-1]$'),
        Steps([
          Step(
            r'חיבוריות. מציבים $x_1+x_2$ במקום $x$:',
            r'2\big(x_1[n]+x_2[n]\big)+3\big(x_1[n-1]+x_2[n-1]\big)',
          ),
          Step(
            'פותחים ומקבצים לפי אות:',
            r'\big(2x_1[n]+3x_1[n-1]\big)+\big(2x_2[n]+3x_2[n-1]\big)',
          ),
          Step(r'זה בדיוק $S(x_1)[n]+S(x_2)[n]$.'),
          Step('הומוגניות:', r'2c\,x[n]+3c\,x[n-1]=c\big(2x[n]+3x[n-1]\big)'),
        ]),
        Shot('l19_homog', 'הרצאה 19, עמוד 2'),
        P(r'**תיקון למחברת:** בשורה הזאת כתוב $3cx[n]$. צריך $3cx[n-1]$.'),
      ]),
      LessonCard('בדיקת האפס', [
        P('במערכת ליניארית, אם נכנס האות 0 יוצא האות 0.'),
        P(r'הסיבה: אם $x=0$ אז $2x=x$, ולכן $2S(x)=S(2x)=S(x)$. רק 0 שווה לפעמיים עצמו.'),
        P(
          r'**לכן:** אם מ-0 יוצא משהו אחר, המערכת לא ליניארית. ב-$S(x)[n]=3x[n]+1$ יוצא 1, וסיימנו.',
        ),
        P(r'**אבל לא להפך:** ב-$x^2[n]$ יוצא 0 מ-0, והיא לא ליניארית.'),
      ], mark: Mark.theorem),
      LessonCard('להפריך בדוגמה אחת', [
        P(
          r'$\min\{1,x[n]\}$ עוברת את בדיקת האפס. כדי להפריך ליניאריות מספיק אות אחד ומספר אחד. לוקחים $\delta$ ו-2:',
        ),
        Shot('l19_counter', 'הרצאה 19, עמוד 3'),
        P(r'ב-$n=0$: $S(2\delta)=\min\{1,2\}=1$, אבל $2S(\delta)=2$. לא שווה, ולכן לא ליניארית.'),
        P('דוגמה נגדית אחת היא הוכחה מלאה. דוגמה אחת שעובדת לא מוכיחה כלום.'),
      ], mark: Mark.solution),
    ],
    questions: [
      Question(
        'sys-min',
        r'$S(x)[n]=\min\{1,x[n]\}$ ו-$x[n]=n$. כמה זה $S(x)[5]$?',
        options: ['1', '5', '0', '6'],
        answer: 0,
        why: r'$\min\{1,5\}=1$.',
      ),
      Question(
        'sys-zero',
        'איזו מערכת נפסלת מיד בבדיקת האפס?',
        options: [r'$x[n]+2$', r'$n\,x[n]$', r'$x[n-3]$', r'$x^2[n]$'],
        answer: 0,
        why: 'מהקלט 0 יוצא 2, ולכן היא לא ליניארית.',
        traps: {3: 'היא באמת לא ליניארית, אבל את בדיקת האפס היא עוברת.'},
      ),
      Question(
        'sys-square',
        r'$S(x)[n]=x^2[n]$. פי כמה גדל הפלט כשמכפילים את הקלט ב-2?',
        options: ['4', '2', '1', '8'],
        answer: 0,
        why: r'$(2x)^2=4x^2$. במערכת ליניארית היה יוצא 2, ולכן היא לא הומוגנית.',
      ),
      Question(
        'sys-combine',
        r'$S$ ליניארית, $S(x_1)[3]=2$ ו-$S(x_2)[3]=-1$. כמה זה $S(3x_1-2x_2)[3]$?',
        options: ['8', '4', '1', '6'],
        answer: 0,
        why: r'$3\cdot2-2\cdot(-1)=8$.',
        traps: {1: r'$-2\cdot(-1)$ הוא $+2$.'},
      ),
      Question(
        'sys-past',
        r'$S(x)=u*x$ ו-$x[n]=2^n$. כמה זה $S(x)[3]$?',
        options: ['16', '8', '15', '9'],
        answer: 0,
        why: r'$S(x)[n]=2^{n+1}$, ולכן $2^4=16$. סוכמים $8+4+2+1+\frac12+\dots$',
        traps: {1: r'זה $x[3]$ עצמו, כמו בכפל $u\cdot x$.', 2: 'הסכום ממשיך גם לזמנים שליליים.'},
      ),
      Question(
        'sys-converse',
        'מהאות 0 יוצא האות 0. האם המערכת ליניארית?',
        options: [r'לא בהכרח, למשל $x^2[n]$', 'כן, תמיד', 'לא, אף פעם', 'כן, אם היא גם מוגבלת'],
        answer: 0,
        why: 'הבדיקה עובדת רק בכיוון אחד: היא יכולה לפסול, אבל לא להוכיח.',
      ),
    ],
    summary: 'מערכת מקבלת אות ומחזירה אות. להוכיח ליניאריות: חיבוריות והומוגניות לכל אות. להפריך: דוגמה אחת, או בדיקת האפס.',
    formulas: [
      r'S(x_1+x_2)=S(x_1)+S(x_2)',
      r'S(cx)=c\,S(x)',
      r'S(0)\ne0\ \Rightarrow\ \text{not linear}',
    ],
  ),
  Lesson(
    52,
    'קביעות בזמן',
    Weight.must,
    'הרצאה 20',
    goal: 'לבדוק אם מערכת קבועה בזמן, עם שני ביטויים שמשווים ביניהם.',
    cover: Sig([0, 1, 2, 3, 0, 0, 1, 2, 3, 0]),
    cards: [
      LessonCard('לא משנה מתי', [
        P(
          r'מערכת קבועה בזמן עושה את אותו דבר היום ומחר. אם הקלט מאחר ב-$k$, הפלט מאחר ב-$k$ ולא משתנה בכלל.',
        ),
        P(r'$D$ היא הזזה ב-$k$. אפשר לשים אותה לפני המערכת או אחריה:'),
        Diagram(Chain([Box('D'), Box('S')]), input: 'x', output: r'S(\hat x_k)'),
        Diagram(Chain([Box('S'), Box('D')]), input: 'x', output: r'\widehat{S(x)}_k'),
        P(r'המערכת **קבועה בזמן** אם לכל $x$ ולכל $k$ שלם:'),
        M(r'S(\hat x_k)=\widehat{S(x)}_k'),
      ], mark: Mark.definition),
      LessonCard('שני ביטויים', [
        P('זה כל המתכון. כותבים את שני הצדדים ומשווים:'),
        P(r'**הזזה לפני:** בכל מקום שכתוב $x[\dots]$, מוסיפים $-k$ **בתוך הסוגריים** של $x$.'),
        P(r'**הזזה אחרי:** בכל מקום שכתוב $n$, כותבים $n-k$. גם מחוץ ל-$x$.'),
        Grid(
          [
            [r'$S(x)[n]$', 'הזזה לפני', 'הזזה אחרי'],
            [r'$x[n-1]$', r'$x[n-1-k]$', r'$x[n-k-1]$'],
            [r'$n\,x[n]$', r'$n\,x[n-k]$', r'$(n-k)\,x[n-k]$'],
            [r'$x[2n]$', r'$x[2n-k]$', r'$x[2n-2k]$'],
          ],
          flex: [2, 2, 3],
        ),
        P('השורה הראשונה זהה, ולכן קבועה בזמן. שתי האחרות לא.'),
      ], mark: Mark.tip),
      LessonCard('דוגמה שמצליחה', [
        P(r'$S(x)[n]=2x[n]+3x[n-1]$'),
        Steps([
          Step('הזזה לפני:', r'S(\hat x_k)[n]=2x[n-k]+3x[n-1-k]'),
          Step('הזזה אחרי:', r'S(x)[n-k]=2x[n-k]+3x[n-k-1]'),
          Step(r'$n-1-k=n-k-1$, ולכן שני הצדדים שווים לכל $n$, $k$ ו-$x$.'),
        ]),
        P('כל צירוף של הזזות עם מקדמים קבועים הוא ליניארי וקבוע בזמן.'),
      ]),
      LessonCard('דוגמה שנכשלת', [
        P(r'המערכת $S(x)[n]=x[2n]$ זורקת כל דגימה שנייה. היא ליניארית, כי'),
        M(r'(x_1+x_2)[2n]=x_1[2n]+x_2[2n]'),
        P(r'אבל לא קבועה בזמן. לוקחים $\delta$ ו-$k=1$:'),
        Shot('l20_shift', 'הרצאה 20, עמוד 2'),
        P(
          r'**למעלה:** מזיזים ל-1. המערכת לוקחת רק מקומות זוגיים, ולכן ההלם נעלם. **למטה:** ההלם עובר, ואז זז ל-1.',
        ),
        P(
          r'**תיקון למחברת:** בסוף ההפרכה כתוב $=$ בין שני הצדדים. צריך $\ne$, וזה בדיוק מה שמפריך.',
        ),
      ], mark: Mark.example),
      LessonCard('לראות את ההבדל', [
        P(r'שוב $x[2n]$, עם אות בצורת הר. הקו הדהוי: הזזה אחרי המערכת. הקו המלא: הזזה לפניה.'),
        Graph(
          [
            Trace(r'\widehat{S(x)}_k', Role.system, _delayLast, every: everyOne, faint: true),
            Trace(r'S(\hat x_k)', Role.output, _delayFirst, every: everyOne),
          ],
          x: Ruler(-3, 8, name: 'n'),
          y: Ruler(0, 4),
          knobs: [Knob('k', 0, 6, 2)],
          say: _delaySay,
        ),
        P('המערכת מכווצת את ציר הזמן, ולכן גם ההזזה מתכווצת.'),
      ]),
      LessonCard('למה זה חשוב, ומה זה LTI', [
        P(
          'מסנן צריך לעבוד אותו דבר בכל רגע שבו מפעילים אותו. לעומת זאת, מערכת שמורידה נתונים מהרשת תלויה בשעה, ולכן היא לא קבועה בזמן.',
        ),
        P(
          '**מערכת LTI** היא מערכת ליניארית וקבועה בזמן (linear time-invariant). כמעט כל המערכות בקורס כאלה, והשיעורים הבאים מראים כמה אפשר לדעת עליהן.',
        ),
      ], mark: Mark.definition),
    ],
    questions: [
      Question(
        'ti-which',
        'איזו מערכת קבועה בזמן?',
        options: [r'$x[n]-x[n-2]$', r'$n\,x[n]$', r'$x[2n]$', r'$x[{-}n]$'],
        answer: 0,
        why: r'רק שם $n$ מופיע אך ורק כהזזה בתוך $x$, עם מקדמים קבועים.',
      ),
      Question(
        'ti-reverse',
        r'$S(x)[n]=x[{-}n]$. מהו $S(\hat x_k)[n]$?',
        options: [r'$x[{-}n-k]$', r'$x[{-}n+k]$', r'$x[n-k]$', r'$x[n+k]$'],
        answer: 0,
        why: r'מוסיפים $-k$ בתוך הסוגריים של $x$. הזזה אחרי המערכת נותנת $x[{-}(n-k)]=x[{-}n+k]$, ולכן היא לא קבועה בזמן.',
        traps: {1: r'זה $\widehat{S(x)}_k[n]$, ההזזה אחרי המערכת.'},
      ),
      Question(
        'ti-use',
        r'$S$ קבועה בזמן, ו-$S(\delta)=\{\underset{\uparrow}{1},2\}$. כמה זה $S(\hat\delta_3)[4]$?',
        options: ['2', '1', '0', '3'],
        answer: 0,
        why: r'הפלט זז ב-3: $\{1,2\}$ מתחיל ב-$n=3$, ולכן ב-$n=4$ נמצא 2.',
      ),
      Question(
        'ti-gain',
        r'$S(x)[n]=n\,x[n]$. כמה זה $S(\hat\delta_2)[2]$?',
        options: ['2', '0', '1', '4'],
        answer: 0,
        why: r'$2\cdot\hat\delta_2[2]=2$. אבל $S(\delta)=0$ בכל מקום, ולכן הזזה של הפלט הייתה נותנת 0. לא קבועה בזמן.',
      ),
      Question(
        'ti-double',
        r'מה נכון על $S(x)[n]=x[2n]$?',
        options: [
          'ליניארית, לא קבועה בזמן',
          'ליניארית וקבועה בזמן',
          'קבועה בזמן, לא ליניארית',
          'לא זה ולא זה',
        ],
        answer: 0,
        why: r'חיבור וכפל עוברים דרכה, אבל $x[2n-k]\ne x[2n-2k]$.',
      ),
      Question(
        'ti-square',
        r'מה נכון על $S(x)[n]=x^2[n]$?',
        options: [
          'קבועה בזמן, לא ליניארית',
          'ליניארית, לא קבועה בזמן',
          'ליניארית וקבועה בזמן',
          'לא זה ולא זה',
        ],
        answer: 0,
        why: r'שתי ההזזות נותנות $x^2[n-k]$. אבל $(2x)^2\ne2x^2$.',
      ),
    ],
    summary: r'הזזה לפני: $-k$ בתוך הסוגריים של $x$. הזזה אחרי: $n-k$ במקום כל $n$. אם יצא אותו ביטוי, המערכת קבועה בזמן.',
    formulas: [r'S(\hat x_k)=\widehat{S(x)}_k', r'\text{LTI}=\text{linear}+\text{time invariant}'],
  ),
  Lesson(
    53,
    'סיבתיות ויציבות',
    Weight.must,
    'הרצאה 20',
    goal: 'לזהות מערכת סיבתית, ולהוכיח או להפריך שמערכת יציבה.',
    cover: Sig([1, 1, 1, 1, 1, 1, 1]),
    cards: [
      LessonCard('בלי להציץ לעתיד', [
        P(r'מערכת היא **סיבתית** אם הפלט בזמן $n$ תלוי רק בקלט של אותו רגע ושל העבר.'),
        Grid(
          [
            ['מערכת', 'סיבתית?'],
            [r'$2x[n]+3x[n-1]$', 'כן'],
            [r'$(n+1)\,x[n]$', 'כן'],
            [r'$5x[n]-2x[n+1]$', r'לא, צריך את $x[n+1]$'],
          ],
          flex: [1, 1],
        ),
        P(
          'במערכת שעובדת בזמן אמת אין ברירה, העתיד עוד לא קרה. בקובץ מוקלט אפשר להשתמש גם במערכת לא סיבתית.',
        ),
      ], mark: Mark.definition),
      LessonCard('להסתכל רק בתוך הסוגריים', [
        P(
          r'ב-$(n+1)\,x[n]$ מופיע $n+1$, ובכל זאת היא סיבתית. $n+1$ הוא מקדם, מספר שיודעים מראש. קובע רק מה שכתוב **בתוך** $x[\dots]$.',
        ),
        P(r'ולפעמים צריך להציב. ב-$x[2n]$ וב-$x[{-}n]$ אין פלוס, אבל'),
        M(r'S(x)[1]=x[2]\qquad S(x)[-1]=x[1]'),
        P('בשתיהן יש רגע שבו הפלט צריך את העתיד. לכן שתיהן לא סיבתיות.'),
      ], mark: Mark.tip),
      LessonCard('חסום נכנס, חסום יוצא', [
        P(r'אות הוא **חסום** אם יש מספר $M$ כך ש-$|x[n]|\le M$ לכל $n$.'),
        P('מערכת היא **יציבה** אם מכל קלט חסום יוצא פלט חסום. קוראים לזה BIBO:'),
        P('bounded input, bounded output'),
        P(r'הפלט יכול להיות גדול מהקלט. אסור לו רק לגדול בלי סוף.'),
      ], mark: Mark.definition),
      LessonCard('להוכיח יציבות', [
        P(r'$S(x)[n]=2x[n]+3x[n-1]$'),
        Steps([
          Step(r'מתחילים מקלט חסום כלשהו: $|x[n]|\le M$ לכל $n$.'),
          Step('אי-שוויון המשולש:', r'|S(x)[n]|\le2|x[n]|+3|x[n-1]|'),
          Step('חוסמים כל איבר:', r'|S(x)[n]|\le2M+3M=5M'),
          Step(r'$5M$ לא תלוי ב-$n$, ולכן הפלט חסום. המערכת יציבה.'),
        ]),
        P('החסם הוא סכום הערכים המוחלטים של המקדמים. זה יחזור בשיעור 55.'),
      ]),
      LessonCard('להפריך יציבות', [
        P(r'$T(x)[n]=n\,x[n]$. מספיק קלט חסום אחד שמקלקל. לוקחים $x[n]=1$ לכל $n$:'),
        Stems([
          StemRow('x', Sig([1, 1, 1, 1, 1, 1, 1]), Role.input),
          StemRow('T(x)', Sig([0, 1, 2, 3, 4, 5, 6]), Role.output),
        ]),
        P(r'הקלט חסום ב-1, והפלט הוא $n$. הוא גדל בלי סוף, ולכן $T$ לא יציבה.'),
      ], mark: Mark.solution),
      LessonCard('המערכת שזוכרת הכול', [
        P(r'$S(x)=u*x$ סוכמת את כל העבר. מכניסים את המדרגה $u$, שחסומה ב-1:'),
        M(r'S(u)[n]=\sum_{k=0}^n1=n+1'),
        P('גם היא לא יציבה, למרות שאין בה שום מקדם שגדל. היא פשוט לא שוכחת.'),
        P('ומה עם מערכת שזוכרת, אבל שוכחת לאט? זה תלוי בקצב, וזה הנושא של שיעור 55.'),
      ], mark: Mark.example),
      LessonCard('ארבע תכונות, ארבע שאלות', [
        Grid(
          [
            ['תכונה', 'השאלה'],
            ['ליניארית', 'אפשר לחבר ולכפול אחרי?'],
            ['קבועה בזמן', 'אפשר להזיז אחרי?'],
            ['סיבתית', 'בלי העתיד?'],
            ['יציבה', 'חסום נותן חסום?'],
          ],
          flex: [2, 3],
        ),
        P(
          r'התכונות לא תלויות זו בזו. למשל $n\,x[n]$ ליניארית וסיבתית, אבל לא קבועה בזמן ולא יציבה.',
        ),
      ], mark: Mark.tip),
    ],
    questions: [
      Question(
        'ca-which',
        'איזו מערכת **לא** סיבתית?',
        options: [r'$x[n]+x[n+1]$', r'$x[n-1]$', r'$(n+2)\,x[n]$', r'$x[n]-x[n-5]$'],
        answer: 0,
        why: r'כדי לחשב את הפלט ב-$n$ צריך את $x[n+1]$, שעוד לא הגיע.',
        traps: {2: r'$n+2$ הוא מקדם, לא זמן של $x$.'},
      ),
      Question(
        'ca-double',
        r'האם $S(x)[n]=x[2n]$ סיבתית?',
        options: [
          r'לא, כי $S(x)[1]=x[2]$',
          r'כן, כי אין בה $n+1$',
          r'כן, כי $S(x)[0]=x[0]$',
          'לא, כי היא לא ליניארית',
        ],
        answer: 0,
        why: 'רגע אחד שבו צריך את העתיד מספיק כדי לפסול.',
      ),
      Question(
        'st-bound',
        r'$|x[n]|\le2$ לכל $n$, ו-$S(x)[n]=3x[n]-4x[n-1]$. מה החסם שמקבלים על $|S(x)[n]|$?',
        options: ['14', '2', '7', '8'],
        answer: 0,
        why: r'$3\cdot2+4\cdot2=14$. המינוס לא עוזר, כי $x[n-1]$ יכול להיות שלילי.',
        traps: {1: r'$|3-4|\cdot2$. בערך מוחלט מחברים, לא מחסירים.', 2: r'שכחת לכפול ב-$M=2$.'},
      ),
      Question(
        'st-which',
        'איזו מערכת **לא** יציבה?',
        options: [r'$n\,x[n]$', r'$x^2[n]$', r'$x[2n]$', r'$x[n+7]$'],
        answer: 0,
        why: r'הקלט הקבוע 1 נותן $n$, והוא לא חסום. בשאר הפלט חסום ב-$M^2$ או ב-$M$.',
      ),
      Question(
        'st-refute',
        'מה מספיק כדי להוכיח שמערכת לא יציבה?',
        options: [
          'קלט חסום אחד שהפלט שלו לא חסום',
          'קלט לא חסום אחד שהפלט שלו לא חסום',
          'להראות שהפלט גדול מהקלט',
          'להראות שהיא לא סיבתית',
        ],
        answer: 0,
        why: 'יציבות היא טענה על כל הקלטים החסומים, ולכן דוגמה נגדית אחת מפריכה אותה.',
      ),
      Question(
        'st-sum',
        r'$S(x)=u*x$. כמה זה $S(u)[9]$?',
        options: ['10', '9', '1', '45'],
        answer: 0,
        why: r'$S(u)[n]=n+1$: סוכמים את עשר הדגימות מ-0 עד 9.',
      ),
    ],
    summary: r'סיבתית: בתוך $x[\dots]$ אין זמן עתידי, לאף $n$. יציבה: כל קלט חסום נותן פלט חסום. להפריך מספיק דוגמה אחת.',
    formulas: [r'|x[n]|\le M\ \Rightarrow\ |S(x)[n]|\le M_1'],
  ),
  Lesson(
    54,
    'תגובת הלם',
    Weight.must,
    'הרצאות 19–20',
    goal: 'למצוא תגובת הלם בשנייה, ולחשב איתה את הפלט לכל קלט.',
    exams: ['2024 מועד ב, שאלה 1'],
    cover: Sig([2, 3, 0, 0, 0], 0),
    cards: [
      LessonCard('מה יוצא מהלם אחד', [
        P(
          r'תגובת ההלם של $S$ היא הפלט שלה לקלט $\delta$. מסמנים אותה $\Delta_S$, או סתם $\Delta$:',
        ),
        M(r'\Delta_S=S(\delta)'),
        P(r'כדי למצוא אותה כותבים $\delta$ בכל מקום שכתוב $x$. למשל $S(x)[n]=2x[n]+3x[n-1]$:'),
        M(r'\Delta_S[n]=2\delta[n]+3\delta[n-1]'),
        Stems([
          StemRow(r'\Delta_S', Sig([2, 3, 0, 0, 0]), Role.system),
        ]),
      ], mark: Mark.definition),
      LessonCard('לקרוא ישר מהנוסחה', [
        P(r'המקדם של $x[n-d]$ הולך למקום $d$:'),
        Grid(
          [
            [r'$S(x)[n]$', r'$\Delta_S$'],
            [r'$x[n-2]$', r'$\{\underset{\uparrow}{0},0,1\}$'],
            [r'$x[n]+x[n-1]$', r'$\{\underset{\uparrow}{1},1\}$'],
            [r'$x[n]-2x[n-1]$', r'$\{\underset{\uparrow}{1},-2\}$'],
            [r'$x[n+1]$', r'$\{1,\underset{\uparrow}{0}\}$'],
          ],
          flex: [1, 1],
        ),
        P(r'$x[n+1]$ הולך למקום $-1$. זה גם הסימן שהמערכת לא סיבתית.'),
        P(
          r'שתיים מהשיעור הראשון: ל-$u*x$ יש $\Delta=u*\delta=u$, ול-$u\cdot x$ יש $\Delta=u\cdot\delta=\delta$.',
        ),
      ], mark: Mark.tip),
      LessonCard('משפט הקונבולוציה', [
        P(r'אם $S$ היא LTI, אז לכל קלט $x$:'),
        M(r'S(x)=\Delta_S*x'),
        P('מי שיודע מה יוצא מהלם אחד, יודע מה יוצא מכל אות. זה המשפט החשוב בפרק.'),
      ], mark: Mark.theorem),
      LessonCard('למה זה נכון', [
        Steps([
          Step('כל אות הוא סכום של הלמים מוזזים:', r'x=\sum_kx[k]\,\hat\delta_k'),
          Step('ליניאריות מכניסה את המערכת לתוך הסכום:', r'S(x)=\sum_kx[k]\,S(\hat\delta_k)'),
          Step('קביעות בזמן: הלם שהוזז נותן תגובה שהוזזה.', r'S(x)[n]=\sum_kx[k]\,\Delta[n-k]'),
          Step(r'וזו בדיוק ההגדרה של $x*\Delta$.'),
        ]),
        P('כל אחת משתי התכונות נוצלה פעם אחת. בלי אחת מהן המשפט לא נכון.'),
      ], mark: Mark.theorem),
      LessonCard('לנסות ביד', [
        P(r'$\Delta=\{\underset{\uparrow}{2},3\}$. גוררים את הדגימות של הקלט ומזיזים את $n$:'),
        ConvLab(Sig([1, 2, 1]), Sig([2, 3])),
      ]),
      LessonCard('תגובה למדרגה', [
        P(r'$S$ היא LTI עם $\Delta[n]=a^nu[n]$, $0<a<1$. מה יוצא מהמדרגה $u$?'),
        Steps([
          Step(r'עבור $n<0$ אין חפיפה, והפלט 0.'),
          Step(
            r'עבור $n\ge0$ סוכמים את $\Delta$ מ-0 עד $n$:',
            r'S(u)[n]=\sum_{k=0}^na^k=\frac{1-a^{n+1}}{1-a}',
          ),
        ]),
        Graph(
          [Trace('S(u)[n]', Role.output, _stepped, every: everyOne)],
          x: Ruler(-2, 10, name: 'n'),
          y: Ruler(0, 5),
          knobs: [Knob('a', 0.1, 0.8, 0.5, step: 0.1)],
          say: _steppedSay,
        ),
        P('תגובה למדרגה היא תמיד הסכום המצטבר של תגובת ההלם.'),
      ], mark: Mark.example),
      LessonCard('בלי הלם אמיתי', [
        P(
          r'קשה לייצר הלם במציאות. כשבודקים רמקול, נוח יותר להשמיע אות ארוך כמו מדרגה. אפשר למצוא את $\Delta$ גם ממנה, כי $\delta=u-\hat u_1$:',
        ),
        M(r'\Delta[n]=S(u)[n]-S(u)[n-1]'),
        P(
          r'**זהירות:** כל זה רק ב-LTI. ל-$S(x)[n]=x^2[n]$ יש $\Delta=\delta$, אבל $\delta*x=x$ ולא $x^2$.',
        ),
      ]),
    ],
    questions: [
      Question(
        'ir-read',
        r'$S(x)[n]=x[n]-4x[n-2]$. מהי $\Delta_S$?',
        options: [
          r'$\{\underset{\uparrow}{1},0,-4\}$',
          r'$\{\underset{\uparrow}{1},-4\}$',
          r'$\{-4,0,\underset{\uparrow}{1}\}$',
          r'$\{\underset{\uparrow}{0},1,-4\}$',
        ],
        answer: 0,
        why: r'המקדם של $x[n-2]$ הולך למקום 2, ובמקום 1 יש 0.',
        traps: {1: 'דילגת על האפס שבאמצע.', 2: r'$x[n-2]$ הולך ימינה, לא שמאלה.'},
      ),
      Question(
        'ir-future',
        r'$S(x)[n]=x[n+1]-x[n]$. מהי $\Delta_S$?',
        options: [
          r'$\{1,\underset{\uparrow}{-1}\}$',
          r'$\{\underset{\uparrow}{-1},1\}$',
          r'$\{\underset{\uparrow}{1},-1\}$',
          r'$\{-1,\underset{\uparrow}{1}\}$',
        ],
        answer: 0,
        why: r'$\delta[n+1]$ שווה 1 כש-$n=-1$.',
        traps: {1: r'$\delta[n+1]$ נמצא ב-$n=-1$, לא ב-1.'},
      ),
      Question(
        'ir-apply',
        r'מערכת LTI עם $\Delta=\{\underset{\uparrow}{1},2\}$ מקבלת $x=\{\underset{\uparrow}{3},0,1\}$. מה יוצא?',
        options: [
          r'$\{\underset{\uparrow}{3},6,1,2\}$',
          r'$\{\underset{\uparrow}{3},0\}$',
          r'$\{\underset{\uparrow}{4},2,1\}$',
          r'$\{\underset{\uparrow}{3},6,1\}$',
        ],
        answer: 0,
        why: r'קונבולוציה: $3\{1,2\}$ ב-0, ועוד $\{1,2\}$ ב-2.',
        traps: {1: 'זו מכפלה דגימה מול דגימה.', 2: 'זה חיבור.'},
      ),
      Question(
        'ir-step',
        r'מערכת LTI עם $\Delta[n]=\big(\frac12\big)^nu[n]$. כמה זה $S(u)[2]$?',
        options: ['1.75', '0.25', '2', '1.5'],
        answer: 0,
        why: r'$1+\frac12+\frac14=1.75$.',
        traps: {1: r'זה $\Delta[2]$. לתגובה למדרגה סוכמים.', 2: r'זה הגבול כש-$n\to\infty$.'},
      ),
      Question(
        'ir-from-step',
        r'במערכת LTI, $S(u)[n]$ שווה 0 לפני $n=0$, שווה 1 ב-$n=0$, ו-3 לכל $n\ge1$. מהי $\Delta$?',
        options: [
          r'$\{\underset{\uparrow}{1},2\}$',
          r'$\{\underset{\uparrow}{1},3\}$',
          r'$\{\underset{\uparrow}{1},2,3\}$',
          r'$\{\underset{\uparrow}{1},4\}$',
        ],
        answer: 0,
        why: r'ההפרשים בין דגימות סמוכות: $1-0=1$, $3-1=2$, ואחר כך 0.',
      ),
      Question(
        'ir-square',
        r'ל-$S(x)[n]=x^2[n]$ יש $\Delta=\delta$. האם $S(x)=\delta*x=x$?',
        options: [
          'לא, כי המערכת לא ליניארית',
          'כן, לפי משפט הקונבולוציה',
          'לא, כי היא לא קבועה בזמן',
          'כן, אבל רק לאות סיבתי',
        ],
        answer: 0,
        why: 'המשפט נכון רק ל-LTI. כאן חסרה ליניאריות.',
      ),
    ],
    summary: r'$\Delta_S=S(\delta)$, והמקדם של $x[n-d]$ הולך למקום $d$. במערכת LTI הפלט לכל קלט הוא $\Delta_S*x$.',
    formulas: [r'\Delta_S=S(\delta)', r'S(x)=\Delta_S*x', r'S(u)[n]=\sum_{k\le n}\Delta[k]'],
  ),
  Lesson(
    55,
    'תכונות מתוך תגובת ההלם',
    Weight.must,
    'הרצאה 20',
    goal: 'לראות את תגובת ההלם ולומר מיד אם המערכת סיבתית ואם היא יציבה.',
    exams: ['2025 מועד א, שאלה 3'],
    cover: Sig([1, 0.7, 0.49, 0.34, 0.24, 0.17, 0.12]),
    cards: [
      LessonCard('שני משפטים', [
        P(r'$S$ היא LTI עם תגובת הלם $\Delta$.'),
        P(r'**סיבתית** אם ורק אם $\Delta[n]=0$ לכל $n<0$.'),
        P(r'**יציבה** אם ורק אם הסכום הזה סופי:'),
        M(r'\sum_{k=-\infty}^\infty|\Delta[k]|<\infty'),
        Shot('l20_causal', 'הרצאה 20, עמוד 4'),
      ], mark: Mark.theorem),
      LessonCard('למה סיבתיות', [
        P('פותחים את הקונבולוציה:'),
        M(r'S(x)[n]=\sum_k\Delta[k]\,x[n-k]'),
        P(
          r'$\Delta[k]$ הוא המשקל שנותנים לקלט מלפני $k$ צעדים. $k$ שלילי פירושו קלט מהעתיד, ולכן במערכת סיבתית המשקל שלו חייב להיות 0.',
        ),
        P('בציור: אין אף דגימה משמאל לחץ.'),
      ], mark: Mark.theorem),
      LessonCard('למה יציבות', [
        P(r'אם $|x[n]|\le M$, אז'),
        M(r'|S(x)[n]|\le\sum_k|\Delta[k]|\cdot|x[n-k]|\le M\sum_k|\Delta[k]|'),
        P(r'סכום סופי נותן חסם. זה בדיוק $2M+3M$ מהשיעור על יציבות.'),
        P(
          r'**ובכיוון השני:** אם הסכום אינסופי, בוחרים קלט של $\pm1$ שמתאים את הסימן שלו ל-$\Delta$. אז כל המחוברים חיוביים, והפלט ב-0 הוא הסכום עצמו, אינסוף.',
        ),
      ], mark: Mark.theorem),
      LessonCard('מעריכית', [
        P(r'$\Delta[n]=a^nu[n]$. מזיזים את $a$ ומסתכלים אם הזנב נעלם:'),
        decayGraph,
        M(r'\sum_{k=0}^\infty|a|^k=\frac1{1-|a|}\qquad|a|<1'),
        P(r'היא סיבתית תמיד, בגלל $u[n]$. היא יציבה רק כש-$|a|<1$.'),
      ], mark: Mark.example),
      LessonCard('לתרגל את העין', [
        Grid(
          [
            [r'$\Delta$', 'סיבתית', 'יציבה'],
            [r'$\{\underset{\uparrow}{2},3\}$', 'כן', 'כן'],
            [r'$\{1,\underset{\uparrow}{2},1\}$', 'לא', 'כן'],
            [r'$u[n]$', 'כן', 'לא'],
            [r'$2^nu[n]$', 'כן', 'לא'],
            [r'$2^nu[{-}n]$', 'לא', 'כן'],
          ],
          flex: [2, 1, 1],
        ),
        P(
          r'השורה האחרונה: $1+\frac12+\frac14+\dots=2$. החזקות הולכות שמאלה, לזמנים שליליים, ושם הן קטנות.',
        ),
      ]),
      LessonCard('מסנן FIR', [
        P(r'מערכת LTI היא **FIR** אם ל-$\Delta$ יש משך סופי:'),
        P('finite impulse response'),
        P('אם היא גם סיבתית, היא נראית כך:'),
        M(r'S(x)[n]=c_1x[n-d_1]+\dots+c_mx[n-d_m]'),
        P(
          r'עם $0\le d_1<d_2<\dots<d_m$. סכום סופי של ערכים מוחלטים הוא תמיד סופי, ולכן **כל מסנן FIR יציב**.',
        ),
        P('זה סוג המסננים שמתכננים בפרק הבא, וזה הסוג שמופיע במבחן.'),
      ], mark: Mark.definition),
      LessonCard('מתוך 2025 מועד א, שאלה 3ד', [
        P(r'בסעיף ג מוצאים (בשיעור 65 נראה איך) את תגובת ההלם'),
        M(r'\Delta=\{-\tfrac12,\underset{\uparrow}{1},\tfrac12\}'),
        P('האם המערכת סיבתית?'),
        P(r'**לא.** $\Delta[-1]=-\frac12\ne0$. בנוסחה זה נראה כך, והפלט צריך את $x[n+1]$:'),
        M(r'S(x)[n]=-\tfrac12x[n+1]+x[n]+\tfrac12x[n-1]'),
        P('ארבע נקודות על שורה אחת, למי שזוכר את המשפט.'),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'pr-causal',
        'איזו תגובת הלם שייכת למערכת סיבתית?',
        options: [
          r'$\{\underset{\uparrow}{0},3,1\}$',
          r'$\{1,\underset{\uparrow}{3}\}$',
          r'$\{2,0,\underset{\uparrow}{0}\}$',
          r'$\{1,\underset{\uparrow}{0},1\}$',
        ],
        answer: 0,
        why: 'רק שם אין דגימה שונה מ-0 משמאל לחץ.',
      ),
      Question(
        'pr-sum',
        r'$\Delta[n]=\big(\frac13\big)^nu[n]$. כמה זה $\sum_k|\Delta[k]|$?',
        options: ['1.5', '3', r'$\frac13$', r'$\infty$'],
        answer: 0,
        why: r'$\frac1{1-\frac13}=\frac32$. סופי, ולכן המערכת יציבה.',
      ),
      Question(
        'pr-negative',
        r'$\Delta[n]=\big({-}\frac12\big)^nu[n]$. כמה זה $\sum_k|\Delta[k]|$?',
        options: ['2', r'$\frac23$', '1', r'$\infty$'],
        answer: 0,
        why: r'קודם ערך מוחלט: $\frac1{1-\frac12}=2$.',
        traps: {1: 'זה הסכום עם הסימנים. ליציבות סוכמים ערכים מוחלטים.'},
      ),
      Question(
        'pr-step',
        r'$\Delta=u$. מה נכון על המערכת?',
        options: ['סיבתית ולא יציבה', 'יציבה ולא סיבתית', 'סיבתית ויציבה', 'לא זה ולא זה'],
        answer: 0,
        why: r'אין ערכים לפני 0, אבל $1+1+1+\dots$ אינסופי.',
      ),
      Question(
        'pr-fir',
        r'$\Delta=\{3,-2,\underset{\uparrow}{1},5\}$. מה נכון על המערכת?',
        options: ['יציבה ולא סיבתית', 'סיבתית ולא יציבה', 'סיבתית ויציבה', 'לא זה ולא זה'],
        answer: 0,
        why: r'משך סופי, ולכן FIR ויציבה. יש ערכים ב-$-1$ וב-$-2$, ולכן לא סיבתית.',
      ),
      Question(
        'pr-delay',
        r'$\Delta=\{3,-2,\underset{\uparrow}{1},5\}$. בכמה דגימות לפחות צריך לעכב את הפלט כדי שהמערכת תהיה סיבתית?',
        options: ['2', '1', '3', '4'],
        answer: 0,
        why: r'הדגימה הראשונה ב-$n=-2$. הזזה ב-2 מביאה אותה ל-0.',
      ),
    ],
    summary: r'סיבתית: אין כלום משמאל לחץ. יציבה: סכום הערכים המוחלטים סופי. כל FIR יציב.',
    formulas: [
      r'\Delta[n]=0\ \ (n<0)',
      r'\sum_k|\Delta[k]|<\infty',
      r'\sum_{k=0}^\infty|a|^k=\frac1{1-|a|}\qquad|a|<1',
    ],
  ),
  Lesson(
    56,
    'חיבור בטור ובמקביל',
    Weight.must,
    'הרצאה 21',
    goal: 'לתרגם דיאגרמת בלוקים לתגובת הלם אחת.',
    exams: ['2025 מועד ב, שאלה 1', '2026 מועד א, שאלה 1'],
    cover: Sig([1, -1, -1, 0, 2, -1]),
    cards: [
      LessonCard('בטור: זו אחרי זו', [
        Diagram(Chain([Box('S'), Box('T')]), input: 'x', output: 'T(S(x))'),
        P(
          r'הפלט של $S$ הוא הקלט של $T$. המערכת הכוללת נקראת $T\circ S$. קוראים מימין לשמאל: קודם $S$, אחר כך $T$.',
        ),
        P('תגובות ההלם עוברות קונבולוציה:'),
        M(r'\Delta_{T\circ S}=\Delta_T*\Delta_S'),
      ], mark: Mark.theorem),
      LessonCard('במקביל: זו ליד זו', [
        Diagram(Parallel([Box('S'), Box('T')]), input: 'x', output: 'S(x)+T(x)'),
        P('אותו קלט נכנס לשתיהן, והפלטים מתחברים. גם תגובות ההלם מתחברות:'),
        M(r'\Delta_{S+T}=\Delta_S+\Delta_T'),
        P(
          r'משולש עם מספר הוא כפל. $2$ לפני $S$ נותן $2\Delta_S$, ו-$-1$ לפני $T$ נותן $-\Delta_T$.',
        ),
      ], mark: Mark.theorem),
      LessonCard('למה בטור זו קונבולוציה', [
        Steps([
          Step(r'מכניסים $\delta$ לכל המערכת:', r'\Delta_{T\circ S}=T(S(\delta))=T(\Delta_S)'),
          Step(
            r'$T$ היא LTI, ולכן היא עושה קונבולוציה עם $\Delta_T$ לכל אות שנכנס אליה:',
            r'T(\Delta_S)=\Delta_T*\Delta_S',
          ),
        ]),
        P(
          r'אם $S$ ו-$T$ סיבתיות, גם החיבורים שלהן סיבתיים: קונבולוציה של שני אותות שמתחילים מ-0 ואילך מתחילה מ-0 ואילך.',
        ),
        P(
          r'ואם שתיהן יציבות, גם החיבורים יציבים: חסום נכנס ל-$S$, יוצא חסום, נכנס ל-$T$, ויוצא חסום.',
        ),
        P(
          r'וגם LTI נשמר. צירוף והזזה עוברים דרך $S$ בלי להשתנות, ואז דרך $T$: $T(S(\hat x_k))=T(\widehat{S(x)}_k)=\widehat{T(S(x))}_k$. במקביל זה נכון לכל מחובר, ולכן גם לסכום.',
        ),
      ], mark: Mark.theorem),
      LessonCard('הסדר לא משנה', [
        P(
          r'קונבולוציה היא חילופית, ולכן $T\circ S=S\circ T$. גם לא משנה איזה זוג מחשבים קודם. בוחרים את הסדר הנוח.',
        ),
        P(r'**רק ב-LTI.** אם $S(x)=x^2$ ו-$T(x)=2x$, אז $T(S(x))=2x^2$ אבל $S(T(x))=4x^2$.'),
      ], mark: Mark.tip),
      LessonCard('הדוגמה מההרצאה', [
        M(r'S(x)[n]=x[n]-2x[n-1]\quad T(x)[n]=x[n-2]'),
        M(r'R(x)[n]=x[n]+x[n-1]-x[n-3]'),
        Diagram(
          Chain([
            Parallel([Box('S'), Box('T')]),
            Box('R'),
          ]),
          frame: 'H',
        ),
        Steps([
          Step(
            'קוראים תגובות הלם מהנוסחאות:',
            r'\Delta_S=\{\underset{\uparrow}{1},-2\}\quad\Delta_T=\{\underset{\uparrow}{0},0,1\}\quad\Delta_R=\{\underset{\uparrow}{1},1,0,-1\}',
          ),
          Step('במקביל, ולכן חיבור:', r'\Delta_S+\Delta_T=\{\underset{\uparrow}{1},-2,1\}'),
          Step(r'ואז בטור עם $R$, ולכן קונבולוציה:'),
        ]),
        LongMul(
          Sig([1, -2, 1]),
          Sig([1, 1, 0, -1]),
          aName: r'\Delta_S+\Delta_T',
          bName: r'\Delta_R',
        ),
      ], mark: Mark.example),
      LessonCard('ועכשיו קלט', [
        P(r'מה יוצא מ-$H$ כשנכנס $\mathrm{rect}_{-2}^1$? שוב קונבולוציה, $\Delta_H*x$:'),
        LongMul(_h, Sig([1, 1, 1, 1], -2), aName: r'\Delta_H', bName: 'x'),
        P(
          r'התחום: $\Delta_H$ ב-$[0,5]$ ו-$x$ ב-$[-2,1]$, ולכן התוצאה ב-$[-2,6]$. תשע דגימות, והחץ תחת השלישית.',
        ),
        Shot('l21_mult2', 'הרצאה 21, עמוד 2'),
      ], mark: Mark.example),
    ],
    questions: [
      Question(
        'sc-series',
        r'$\Delta_S=\{\underset{\uparrow}{1},1\}$ ו-$\Delta_T=\{\underset{\uparrow}{1},-1\}$ מחוברות בטור. מהי תגובת ההלם?',
        options: [
          r'$\{\underset{\uparrow}{1},0,-1\}$',
          r'$\{\underset{\uparrow}{2},0\}$',
          r'$\{\underset{\uparrow}{1},-1\}$',
          r'$\{\underset{\uparrow}{1},2,-1\}$',
        ],
        answer: 0,
        why: r'קונבולוציה: $\{1,1\}$ פחות $\{1,1\}$ מוזז ב-1.',
        traps: {1: 'זה חיבור במקביל.', 2: 'זו מכפלה דגימה מול דגימה.'},
      ),
      Question(
        'sc-parallel',
        r'$\Delta_S=\{\underset{\uparrow}{1},2\}$ ו-$\Delta_T=\{\underset{\uparrow}{3},0,1\}$ מחוברות במקביל. מהי תגובת ההלם?',
        options: [
          r'$\{\underset{\uparrow}{4},2,1\}$',
          r'$\{\underset{\uparrow}{3},6,1,2\}$',
          r'$\{\underset{\uparrow}{3},0\}$',
          r'$\{\underset{\uparrow}{4},3\}$',
        ],
        answer: 0,
        why: 'מחברים דגימה לדגימה.',
        traps: {1: 'זה חיבור בטור.'},
      ),
      Question(
        'sc-gain',
        r'נתון $\Delta_S=\{\underset{\uparrow}{1},1\}$ ו-$\Delta_T=\{\underset{\uparrow}{1},-1\}$. מהי תגובת ההלם של המערכת בציור?',
        given: [
          Diagram(
            Parallel([
              Chain([Gain(2), Box('S')]),
              Chain([Gain(-1), Box('T')]),
            ]),
          ),
        ],
        options: [
          r'$\{\underset{\uparrow}{1},3\}$',
          r'$\{\underset{\uparrow}{3},1\}$',
          r'$\{\underset{\uparrow}{1},1\}$',
          r'$\{\underset{\uparrow}{2},0,-2\}$',
        ],
        answer: 0,
        why: r'$2\{1,1\}-\{1,-1\}=\{1,3\}$.',
        traps: {1: r'המינוס של $T$ הלך לאיבוד.'},
      ),
      Question(
        'sc-diagram',
        'מהי תגובת ההלם של המערכת בציור?',
        given: [
          Diagram(
            Chain([
              Parallel([Box('S'), Box('T')]),
              Box('R'),
            ]),
          ),
        ],
        options: [
          r'$(\Delta_S+\Delta_T)*\Delta_R$',
          r'$\Delta_S*\Delta_T+\Delta_R$',
          r'$\Delta_S+\Delta_T*\Delta_R$',
          r'$\Delta_S*\Delta_T*\Delta_R$',
        ],
        answer: 0,
        why: 'במקביל מחברים, ואת כל הסכום מעבירים דרך R.',
        traps: {2: r'חסרים סוגריים: גם $S$ עוברת דרך $R$.'},
      ),
      Question(
        'sc-range',
        r'$\Delta_S$ בקטע $[0,2]$ ו-$\Delta_T$ בקטע $[-1,3]$. באיזה קטע תגובת ההלם של חיבור בטור?',
        options: [r'$[-1,5]$', r'$[-1,3]$', r'$[0,2]$', r'$[0,5]$'],
        answer: 0,
        why: r'בקונבולוציה הקצוות מתחברים: $0-1=-1$ ו-$2+3=5$.',
        traps: {1: 'זה הקטע של חיבור במקביל.'},
      ),
      Question(
        'sc-order',
        r'במערכת $T\circ S$, מי מקבלת את $x$ ראשונה?',
        options: [r'$S$', r'$T$', 'שתיהן יחד', 'תלוי בקלט'],
        answer: 0,
        why: r'$(T\circ S)(x)=T(S(x))$. קודם מה שצמוד ל-$x$. ב-LTI התוצאה זהה בכל סדר.',
      ),
    ],
    summary: 'בטור: קונבולוציה של תגובות ההלם. במקביל: חיבור. משולש: כפל במספר. פותרים את הדיאגרמה מהפנים החוצה.',
    formulas: [r'\Delta_{T\circ S}=\Delta_T*\Delta_S', r'\Delta_{S+T}=\Delta_S+\Delta_T'],
  ),
  Lesson(
    57,
    'למצוא מערכת חסרה',
    Weight.must,
    'מבחנים 2025 ב, 2026 א',
    goal: 'למצוא את תגובת ההלם של מערכת אחת מתוך הדיאגרמה ותגובות ההלם של השאר.',
    exams: ['2025 מועד ב, שאלה 1', '2026 מועד א, שאלה 1'],
    cover: Sig([-1, 1, 2]),
    cards: [
      LessonCard('2026 מועד א, שאלה 1', [
        P(r'$S$ ו-$T$ הן מערכות LTI סיבתיות מסוג FIR:'),
        exam26Blocks,
        M(
          r'\Delta_R=\{\underset{\uparrow}{1},-2,-1,3,4\}\qquad\Delta_T=\{\underset{\uparrow}{0},0,2,-1\}',
        ),
        P(r'למצוא את $\Delta_S$, אם ידוע ש-$\Delta_S[0]<0$.'),
        P('אותו סוג שאלה הופיע בשני מבחנים: נותנים את התוצאה, ומבקשים את אחד החלקים.'),
      ], mark: Mark.exam),
      LessonCard('מהציור למשוואה', [
        Steps([
          Step('המסלול העליון בטור, והתחתון במקביל לו:', r'\Delta_R=\Delta_S*\Delta_S+\Delta_T'),
          Step(
            'מעבירים אגף ומחסרים דגימה מדגימה:',
            r'\Delta_S*\Delta_S=\Delta_R-\Delta_T=\{\underset{\uparrow}{1},-2,-3,4,4\}',
          ),
          Step(
            r'כמה דגימות יש ב-$\Delta_S$? אם יש $m$, אז בקונבולוציה עם עצמה יש $2m-1$:',
            r'2m-1=5\ \Rightarrow\ m=3',
          ),
          Step(r'המערכת סיבתית, ולכן מסמנים $\Delta_S=\{\underset{\uparrow}{a},b,c\}$.'),
        ]),
      ]),
      LessonCard('פותרים מהקצה', [
        P(
          r'כפל ארוך של $\{a,b,c\}$ בעצמו נותן $\{a^2,\,2ab,\,2ac+b^2,\,2bc,\,c^2\}$. בקצה יש נעלם אחד בלבד:',
        ),
        Steps([
          Step(r'$a^2=1$, ונתון $a<0$, ולכן $a=-1$.'),
          Step(r'$2ab=-2$, ולכן $b=1$.'),
          Step(r'$2ac+b^2=-3$, כלומר $-2c+1=-3$, ולכן $c=2$.'),
          Step(r'שתי המשוואות שנשארו הן בדיקה: $2bc=4$ ו-$c^2=4$. מתאים.'),
        ]),
        M(r'\Delta_S=\{\underset{\uparrow}{-1},1,2\}'),
        LongMul(_missS, _missS, aName: r'\Delta_S', bName: r'\Delta_S'),
      ]),
      LessonCard('סעיף ב: תגובה למדרגה', [
        P(r'הפלט של $S$ לקלט $u$ הוא הסכום המצטבר של $\Delta_S$:'),
        Stems([
          StemRow(r'\Delta_S', Sig([0, 0, -1, 1, 2, 0, 0, 0], -2), Role.system),
          StemRow('S(u)', Sig([0, 0, -1, 0, 2, 2, 2, 2], -2), Role.output),
        ]),
        P(
          r'$-1$, אחר כך $-1+1=0$, אחר כך $0+2=2$, ומשם הוא נשאר 2 לתמיד. ב-FIR הפלט למדרגה תמיד מתייצב על סכום הדגימות.',
        ),
      ], mark: Mark.solution),
      LessonCard('2025 מועד ב, שאלה 1', [
        exam25Blocks,
        M(
          r'\Delta_R=\{2,3,\underset{\uparrow}{-2},-2,1\}\qquad\Delta_T=\{\underset{\uparrow}{1},-1\}',
        ),
        P(r'**א.** להראות ש-$\Delta_S$ מתאפסת מחוץ ל-$[-1,1]$. **ב.** למצוא את $\Delta_S$.'),
        P(
          r'**תיקון לשאלון:** בסעיף א כתוב $S(x)[n]=0$. הכוונה ל-$\Delta_S[n]=0$, אחרת המערכת לא עושה כלום.',
        ),
        M(r'\Delta_R=\Delta_S*(2\Delta_S-\Delta_T)'),
      ], mark: Mark.exam),
      LessonCard('סעיף א: הקצוות', [
        P(
          r'מניחים ש-$\Delta_S$ ממשך סופי, ומסמנים את הקטע שלה $[p,q]$. $\Delta_R$ חיה ב-$[-2,2]$, ו-$\Delta_T$ ב-$[0,1]$.',
        ),
        Steps([
          Step(
            r'**שמאל.** אם $p\ge0$, הכול מתחיל מ-0 ואילך, אבל $\Delta_R$ מתחילה ב-$-2$. לכן $p<0$.',
          ),
          Step(
            r'אז $\Delta_T$ לא מגיעה לשם, וגם $2\Delta_S-\Delta_T$ מתחילה ב-$p$. הקצוות מתחברים: $p+p=-2$, ולכן $p=-1$.',
          ),
          Step(r'**ימין.** אם $q>1$, אותו נימוק נותן $2q=2$, כלומר $q=1$, וזו סתירה. לכן $q\le1$.'),
        ]),
        P(r'לכן $\Delta_S$ מתאפסת מחוץ ל-$[-1,1]$.'),
      ]),
      LessonCard('סעיף ב: שלושה נעלמים', [
        P(
          r'$\Delta_S=\{a,\underset{\uparrow}{b},c\}$, ולכן $2\Delta_S-\Delta_T=\{2a,\underset{\uparrow}{2b-1},2c+1\}$.',
        ),
        Steps([
          Step(r'קצה שמאלי: $2a^2=2$, ולכן $a=\pm1$.'),
          Step(r'הבא אחריו: $4ab-a=3$. מ-$a=1$ יוצא $b=1$. מ-$a=-1$ יוצא $b=-\frac12$.'),
          Step(r'במקום $n=1$: $4bc+b-c=-2$. מהראשון $c=-1$, ומהשני $c=\frac12$.'),
          Step('בודקים את שתי המשוואות שנשארו. שני הפתרונות עוברים.'),
        ]),
        M(r'\{1,\underset{\uparrow}{1},-1\}\qquad\{-1,\underset{\uparrow}{-\tfrac12},\tfrac12\}'),
        P('בשאלון אין תנאי שבוחר ביניהם, כמו שהיה ב-2026. במבחן כותבים את שניהם.'),
      ]),
    ],
    questions: [
      Question(
        'ms-length',
        r'ב-$\Delta_S*\Delta_S$ יש 7 דגימות. כמה יש ב-$\Delta_S$?',
        options: ['4', '7', '3', '14'],
        answer: 0,
        why: r'$2m-1=7$, ולכן $m=4$.',
        traps: {2: r'$2\cdot3-1=5$, לא 7.'},
      ),
      Question(
        'ms-first',
        r'$\Delta_S*\Delta_S=\{\underset{\uparrow}{4},-12,9\}$ ו-$\Delta_S[0]<0$. מהי $\Delta_S$?',
        options: [
          r'$\{\underset{\uparrow}{-2},3\}$',
          r'$\{\underset{\uparrow}{2},-3\}$',
          r'$\{\underset{\uparrow}{-2},-3\}$',
          r'$\{\underset{\uparrow}{-2},6\}$',
        ],
        answer: 0,
        why: r'$a^2=4$ ו-$a<0$ נותנים $a=-2$. ואז $2ab=-12$ נותן $b=3$, ו-$b^2=9$ מתאים.',
        traps: {1: r'זה הפתרון השני, אבל נתון $\Delta_S[0]<0$.'},
      ),
      Question(
        'ms-divide',
        r'$\Delta_S*\{\underset{\uparrow}{1},1\}=\{\underset{\uparrow}{1},3,2\}$. מהי $\Delta_S$?',
        options: [
          r'$\{\underset{\uparrow}{1},2\}$',
          r'$\{\underset{\uparrow}{1},3\}$',
          r'$\{\underset{\uparrow}{0},2,2\}$',
          r'$\{\underset{\uparrow}{2},1\}$',
        ],
        answer: 0,
        why: r'$a=1$, ו-$a+b=3$ נותן $b=2$. בדיקה בקצה הימני: $b=2$.',
        traps: {2: 'זה חיסור. בטור צריך להפוך קונבולוציה.'},
      ),
      Question(
        'ms-equation',
        r'במערכת שבציור ידועות $\Delta_R$ ו-$\Delta_T$. למה שווה $\Delta_S*\Delta_S$?',
        given: [exam26Blocks],
        options: [
          r'$\Delta_R-\Delta_T$',
          r'$\Delta_R+\Delta_T$',
          r'$\Delta_R*\Delta_T$',
          r'$\Delta_T-\Delta_R$',
        ],
        answer: 0,
        why: r'$\Delta_R=\Delta_S*\Delta_S+\Delta_T$, ומעבירים אגף.',
      ),
      Question(
        'ms-step',
        r'מסנן FIR עם $\Delta=\{\underset{\uparrow}{-1},1,2\}$. כמה זה $S(u)[5]$?',
        options: ['2', '0', '4', '10'],
        answer: 0,
        why: r'סוכמים את כל $\Delta$: $-1+1+2=2$. מ-$n=2$ והלאה הפלט קבוע.',
        traps: {1: r'$\Delta[5]=0$, אבל התגובה למדרגה היא סכום.'},
      ),
      Question(
        'ms-edge',
        r'$\Delta_R=\Delta_S*\Delta_S$ מתחילה ב-$n=-4$. איפה מתחילה $\Delta_S$?',
        options: [r'$-2$', r'$-4$', r'$0$', r'$-8$'],
        answer: 0,
        why: r'ההתחלות מתחברות: $p+p=-4$.',
      ),
    ],
    summary: 'מתרגמים את הציור למשוואה, מוצאים כמה דגימות חסרות, ופותרים מהקצה, שם יש נעלם אחד. המשוואות שנשארו הן בדיקה.',
    formulas: [
      r'\Delta_R=\Delta_S*\Delta_S+\Delta_T',
      r'\{a,b,c\}*\{a,b,c\}=\{a^2,2ab,2ac+b^2,2bc,c^2\}',
    ],
  ),
  Lesson(
    58,
    'מערכת רקורסיבית',
    Weight.must,
    'מבחן 2024 ב',
    goal: 'לחשב פלט של מערכת שמשתמשת בפלט הקודם שלה, ולהוכיח נוסחה באינדוקציה.',
    exams: ['2024 מועד ב, שאלה 1'],
    cover: Sig([1, 1.5, 1.75, 1.88, 1.94, 1.97]),
    cards: [
      LessonCard('פלט שחוזר פנימה', [
        P('במערכת רקורסיבית הפלט החדש בנוי מהפלט הקודם ומהקלט החדש:'),
        M(r'y[n]=a\,y[n-1]+x[n]'),
        P('כאן הקלט הוא חמש דגימות של 1, ואחריהן אפסים:'),
        memoryGraph,
        P('בנוסחה יש רק שני מחוברים, אבל הזיכרון אינסופי. לכן היא לא FIR.'),
      ]),
      LessonCard('2024 מועד ב, שאלה 1', [
        M(r'S(x)[n]=\tfrac12S(x)[n-1]\,u[n-1]+x[n]'),
        P(r'**א.** לחשב ולשרטט את $S(u)$ בטווח $[-4,4]$.'),
        P(r'**ב.** למצוא נוסחה ל-$S(u)[n]$ עבור $n\ge0$, ולהוכיח באינדוקציה.'),
        P(r'**ג.** לחשב את $\Delta$ ולשרטט ב-$[-4,4]$.'),
        P(r'**ד.** בהנחה ש-$S$ היא LTI, להוכיח ש-$S(x)[n]=\sum_{k=0}^\infty\frac1{2^k}x[n-k]$.'),
        P(
          r'הגורם $u[n-1]$ הוא מתג: הרקורסיה כבויה עד $n=0$, ונדלקת מ-$n=1$. ככה יש לה מאיפה להתחיל.',
        ),
      ], mark: Mark.exam),
      LessonCard('תיקון לשאלון', [
        P(r'בשאלון המודפס כתוב $u[n-2]$ ולא $u[n-1]$. אז המתג נדלק רק ב-$n=2$, ויוצא:'),
        M(r'\Delta[0]=1\qquad\Delta[1]=0\qquad\Delta[2]=\tfrac12\cdot0=0'),
        P(
          r'כלומר $\Delta=\delta$, וסעיף ד לא נכון. לכן ברור שהכוונה הייתה ל-$u[n-1]$, וכך פותרים כאן.',
        ),
        P(
          r'ואם פותרים את סעיף א בדיוק כמו שמודפס, יוצא $S(u)=\{\underset{\uparrow}{1},1,\frac32,\frac74,\frac{15}8\}$: אותם ערכים, באיחור של צעד. במבחן כותבים איזו גרסה פתרתם ולמה.',
        ),
      ], mark: Mark.exam),
      LessonCard('סעיף א: צעד אחרי צעד', [
        Steps([
          Step(r'$n<0$: המתג כבוי ו-$u[n]=0$, ולכן הפלט 0.'),
          Step(r'$n=0$: המתג עדיין כבוי. נשאר $u[0]=1$.'),
          Step(r'$n=1$: $\frac12\cdot1+1=\frac32$'),
          Step(r'$n=2$: $\frac12\cdot\frac32+1=\frac74$'),
          Step(r'$n=3$: $\frac12\cdot\frac74+1=\frac{15}8$'),
          Step(r'$n=4$: $\frac12\cdot\frac{15}8+1=\frac{31}{16}$'),
        ]),
        Stems([
          StemRow('S(u)', Sig([0, 0, 0, 0, 1, 1.5, 1.75, 1.875, 1.9375], -4), Role.output),
        ]),
      ]),
      LessonCard('סעיף ב: לנחש ולהוכיח', [
        P(r'המרחק מ-2 הוא $1,\frac12,\frac14,\frac18,\frac1{16}$. לכן הניחוש:'),
        M(r'S(u)[n]=2-2^{-n}\qquad n\ge0'),
        Steps([
          Step(r'**בסיס.** $n=0$: $2-2^0=1$, וזה מה שיצא.'),
          Step(r'**הנחה.** נניח שהנוסחה נכונה ל-$n$ מסוים.'),
          Step(
            r'**צעד.** ב-$n+1$ המתג דולק ו-$u[n+1]=1$:',
            r'\tfrac12\big(2-2^{-n}\big)+1=2-2^{-(n+1)}',
          ),
          Step(r'זו הנוסחה עבור $n+1$, ולכן היא נכונה תמיד.'),
        ]),
      ]),
      LessonCard('סעיפים ג ו-ד', [
        P(r'מכניסים $\delta$. הקלט נגמר אחרי צעד אחד, ומשם רק מחלקים ב-2:'),
        Graph(
          [Trace(r'\Delta[n]', Role.system, halves, every: everyOne)],
          x: Ruler(-4, 4, name: 'n'),
          y: Ruler(0, 1, step: 0.25, frac: true),
        ),
        M(r'\Delta[n]=2^{-n}u[n]'),
        P('בדיקה: הסכום המצטבר של זה הוא בדיוק סעיף ב.'),
        Steps([
          Step(
            r'**סעיף ד.** ב-LTI הפלט הוא $\Delta*x$:',
            r'S(x)[n]=\sum_{k=-\infty}^\infty2^{-k}u[k]\,x[n-k]',
          ),
          Step(r'$u[k]$ מוחק את כל ה-$k$ השליליים:', r'S(x)[n]=\sum_{k=0}^\infty\frac1{2^k}x[n-k]'),
        ]),
      ]),
    ],
    questions: [
      Question(
        'rc-next',
        r'$y[n]=\frac12y[n-1]+x[n]$, $y[3]=6$ ו-$x[4]=1$. כמה זה $y[4]$?',
        options: ['4', '7', '3', '3.5'],
        answer: 0,
        why: r'$\frac12\cdot6+1=4$.',
        traps: {3: r'חילקת גם את $x[4]$ ב-2.'},
      ),
      Question(
        'rc-impulse',
        r'$y[n]=3y[n-1]+x[n]$, עם $y[n]=0$ לפני $n=0$. מהי תגובת ההלם?',
        options: [r'$3^nu[n]$', r'$3\,u[n]$', r'$3^{-n}u[n]$', r'$\delta[n]+3\delta[n-1]$'],
        answer: 0,
        why: r'1, 3, 9, 27 וכן הלאה. הסכום אינסופי, ולכן המערכת גם לא יציבה.',
        traps: {3: r'זה $x[n]+3x[n-1]$, בלי רקורסיה.'},
      ),
      Question(
        'rc-limit',
        r'$S(u)[n]=2-2^{-n}$. לאיזה ערך הפלט מתקרב?',
        options: ['2', '1', r'$\infty$', '0'],
        answer: 0,
        why: r'$2^{-n}\to0$. זה גם $\frac1{1-\frac12}$, סכום תגובת ההלם.',
      ),
      Question(
        'rc-induction',
        r'בצעד האינדוקציה מציבים $2-2^{-n}$ בתוך $\frac12y+1$. מה יוצא?',
        options: [r'$2-2^{-(n+1)}$', r'$2-2^{-(n-1)}$', r'$1-2^{-(n+1)}$', r'$3-2^{-n}$'],
        answer: 0,
        why: r'$\frac12\cdot2+1=2$, ו-$\frac12\cdot2^{-n}=2^{-n-1}$.',
      ),
      Question(
        'rc-delayed',
        r'מערכת LTI עם $\Delta[n]=2^{-n}u[n]$ מקבלת $x=\hat\delta_3$. כמה זה $S(x)[5]$?',
        options: [r'$\frac14$', r'$\frac1{32}$', r'$\frac18$', '0'],
        answer: 0,
        why: r'הפלט הוא $\Delta[n-3]$, ולכן $2^{-2}=\frac14$.',
        traps: {1: r'זה $\Delta[5]$, בלי ההזזה.'},
      ),
      Question(
        'rc-fir',
        r'למה $y[n]=\frac12y[n-1]+x[n]$ היא לא FIR?',
        options: [
          'כי הפלט חוזר פנימה, ותגובת ההלם לא נגמרת',
          'כי היא לא יציבה',
          'כי היא לא סיבתית',
          'כי יש בה רק שני מחוברים',
        ],
        answer: 0,
        why: r'$\Delta[n]=2^{-n}$ לכל $n\ge0$. היא יציבה וסיבתית, אבל המשך אינסופי.',
      ),
    ],
    summary: 'ברקורסיה מחשבים צעד אחרי צעד, מנחשים נוסחה ומוכיחים באינדוקציה. תגובת ההלם אינסופית, ואם המערכת LTI היא נותנת את הפלט לכל קלט.',
    formulas: [
      r'S(u)[n]=2-2^{-n}',
      r'\Delta[n]=2^{-n}u[n]',
      r'S(x)[n]=\sum_{k=0}^\infty2^{-k}x[n-k]',
    ],
  ),
]);
