import 'dart:math';

import '../dsp.dart';
import '../model.dart';

const _p = Sig([1, 2, 1], 0), _q = Sig([1, 0, -1, 1], 0);
double _mix(double n, List<double> k) => k[0] * _p[n.round()] + k[1] * _q[n.round()];

/// Assignment 2, question 3.
const _e1 = Sig([1, 2, 3, 0, 0, 2, 2]), _e2 = Sig([-2, -2, 2, 2, 0, -2], -2);

const _hill = Sig([1, 2, 3, 1], 0);
double _ghost(double n, List<double> _) => _hill[n.round()].toDouble();
double _moved(double n, List<double> k) => _hill[(n - k[0]).round()].toDouble();
String _movedSays(List<double> k) {
  final a = k[0].round();
  return switch (a) {
    0 => r'$\hat x_0=x$. בלי הזזה.',
    > 0 => '\$\\hat x_{$a}[n]=x[n-$a]\$. ימינה $a.',
    _ => '\$\\hat x_{$a}[n]=x[n+${-a}]\$. שמאלה ${-a}.',
  };
}

double _turned(double n, List<double> k) => _hill[(k[0] - n).round()].toDouble();
String _turnedSays(List<double> k) {
  final a = k[0].round();
  return '\$x[${a == 0 ? '' : a}-n]\$: ההתחלה, \$x[0]\$, נמצאת עכשיו ב-\$n=$a\$.';
}

double _cap(double n, List<double> _) => min(3, n * n);
double _cap3(double n, List<double> _) => min(3, (n - 3) * (n - 3));
double _ramp4(double n, List<double> _) => (n - 4).abs() - n.abs();
double _ramp4Left(double n, List<double> _) => (n - 1).abs() - (n + 3).abs();
double _ramp4Up(double n, List<double> k) => _ramp4(n, k) / 2 + (n >= 0 ? 2 : 0);
double _ramp4Cut(double n, List<double> k) => n >= 2 ? _ramp4(n, k) : 0;

double _u(double n) => n >= 0 ? 1 : 0;
double _step(double n, List<double> _) => _u(n);
double _uA(double n, List<double> k) => _u(n - k[0]);
double _uB(double n, List<double> k) => _u(n - max(k[0], k[1]) - 1);
double _box(double n, List<double> k) => _uA(n, k) - _uB(n, k);
String _boxSays(List<double> k) {
  final a = k[0].round(), b = max(k[0], k[1]).round();
  return '\$\\mathrm{rect}_{$a}^{$b}=\\hat u_{$a}-\\hat u_{${b + 1}}\$, ויש בו ${b - a + 1} דגימות.';
}

double _line(double n, List<double> _) => n;
double _cut(double n, List<double> _) => n >= 3 && n <= 7 ? n : 0;

double _partial(double n, List<double> k) {
  var s = 0.0;
  for (var i = 0; i <= n; i++) {
    s += pow(k[0], i);
  }
  return n < 0 ? 0 : s;
}

double _limit(double n, List<double> k) => k[0].abs() < 1 ? 1 / (1 - k[0]) : double.nan;
String _partialSays(List<double> k) => k[0].abs() < 1
    ? 'הסכומים מתקרבים ל-\$\\frac1{1-q}\\approx${short(1 / (1 - k[0]))}\$.'
    : 'כאן \$|q|\\ge1\$, והסכום לא מתכנס.';
double _decay(double n, List<double> k) => n < 0 ? 0 : pow(k[0], n).toDouble();
String _decaySays(List<double> k) =>
    '\$E_x=\\frac1{1-q^2}\\approx${short(1 / (1 - k[0] * k[0]))}\$';

const shiftGraph = Graph(
  [
    Trace('x[n]', Role.input, _ghost, every: everyOne, faint: true),
    Trace(r'\hat x_a[n]', Role.output, _moved, every: everyOne),
  ],
  x: Ruler(-4, 7, name: 'n'),
  y: Ruler(0, 3),
  knobs: [Knob('a', -4, 4, 2)],
  say: _movedSays,
);

const stepGraph = Graph(
  [Trace('u[n]', Role.input, _step, every: everyOne)],
  x: Ruler(-4, 7, name: 'n'),
  y: Ruler(0, 1),
);

const windowGraph = Graph(
  [Trace(r'\mathrm{rect}_a^b[n]', Role.output, _box, every: everyOne)],
  x: Ruler(-4, 7, name: 'n'),
  y: Ruler(0, 1),
  knobs: [Knob('a', -4, 6, -1), Knob('b', -4, 6, 3)],
  say: _boxSays,
);

const geometricGraph = Graph(
  [
    Trace(r'\sum_{k=0}^nq^k', Role.output, _partial, every: everyOne),
    Trace(r'\tfrac1{1-q}', Role.system, _limit, faint: true),
  ],
  x: Ruler(0, 10, name: 'n'),
  y: Ruler(0, 5),
  knobs: [Knob('q', -0.9, 0.8, 0.5, step: 0.1)],
  say: _partialSays,
);

const ch03 = Chapter('ג', 'פעולות על אותות', [
  Lesson(
    13,
    'כפל, סכום ומכפלה',
    Weight.useful,
    'הרצאה 4, מטלה 2',
    goal: 'לבנות אות חדש משני אותות, דגימה אחר דגימה, ולא להתבלבל בין מכפלה לקונבולוציה.',
    cover: Sig([1, 1, 1, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 1, 1], -6),
    cards: [
      LessonCard(r'כל $n$ לבד', [
        P('בפעולות האלה מה שקורה בדגימה אחת לא משפיע על השכנות שלה:'),
        M(r'(ax)[n]=a\cdot x[n]'),
        M(r'(x_1\pm x_2)[n]=x_1[n]\pm x_2[n]'),
        M(r'(x_1x_2)[n]=x_1[n]\cdot x_2[n]'),
        P('כדי לא לטעות מיישרים את שני האותות לפי החץ, וממלאים אפסים איפה שאחד מהם נגמר.'),
      ], mark: Mark.definition),
      LessonCard('לערבב שני אותות', [
        Stems([StemRow('x_1', _p, Role.input), StemRow('x_2', _q, Role.system)]),
        P(r'צירוף ליניארי $ax_1+bx_2$. מזיזים את המקדמים:'),
        Graph(
          [Trace('(ax_1+bx_2)[n]', Role.output, _mix, every: everyOne)],
          x: Ruler(-2, 5, name: 'n'),
          y: Ruler(-4, 6, step: 2),
          knobs: [Knob('a', -2, 2, 1), Knob('b', -2, 2, 1)],
        ),
        P(r'חיסור הוא $a=1$, $b=-1$. ב-$a=0$ נשאר רק $x_2$ מוכפל ב-$b$.'),
      ]),
      LessonCard('הדוגמה מההרצאה', [
        P(r'לצייר את $2x_1-x_2$, כאשר ב-$n=0$ שני האותות הם 0, ובשאר המקומות:'),
        M(r'x_1[n]=\left\lceil\tfrac3n\right\rceil\qquad x_2[n]=\left\lceil\tfrac6n\right\rceil'),
        P(
          r'$\lceil\cdot\rceil$ הוא עיגול כלפי מעלה. שימו לב בשליליים: $\lceil-1.5\rceil=-1$, כי $-1$ גדול מ-$-1.5$.',
        ),
        Steps([
          Step(r'$n=2$: $\lceil1.5\rceil=2$ ו-$\lceil3\rceil=3$.', r'2\cdot2-3=1'),
          Step(r'$n=3$: $1$ ו-$2$.', r'2\cdot1-2=0'),
          Step(r'$n=-2$: $\lceil-1.5\rceil=-1$ ו-$-3$.', r'2\cdot(-1)+3=1'),
          Step(r'$n=-4$: $\lceil-0.75\rceil=0$ ו-$\lceil-1.5\rceil=-1$.', '0+1=1'),
          Step(r'ממשיכים כך לכל $n$, ומקבלים:'),
        ]),
        Shot('l04_combo', 'הרצאה 4, עמוד 1'),
        P(r'מימין זה לא נגמר: לכל $n\ge6$ שני האותות שווים 1, ולכן גם התוצאה 1.'),
      ], mark: Mark.example),
      LessonCard('הסוגריים בהגדרה', [
        P('במחברת הסוגריים נראים כמעט כמו סוגריים מרובעים רגילים:'),
        Shot('l04_ceil', 'הרצאה 4, עמוד 1'),
        P(
          r'זה חייב להיות ערך שלם **עליון**, $\lceil\ \rceil$. עם ערך תחתון היה יוצא $x_1[4]=\lfloor0.75\rfloor=0$, ובגרף של אותו עמוד $x_1[4]=1$.',
        ),
      ], mark: Mark.fix),
      LessonCard('נקודה או כוכבית', [
        P('שני סימונים דומים, שתי פעולות שונות לגמרי:'),
        Grid(
          [
            ['', r'$x_1x_2$', r'$x_1*x_2$'],
            ['שם', 'מכפלה', 'קונבולוציה'],
            ['איך', 'דגימה מול דגימה', 'סכום של עותקים'],
            ['איפה חי', 'בחיתוך הקטעים', 'בסכום הקצוות'],
            [r'$\delta$ עושה', r'משאיר רק את $x[0]$', 'לא משנה כלום'],
          ],
          flex: [0.8, 1.2, 1.2],
        ),
        P('בפרק הבא מתעמקים בקונבולוציה. כאן מספיק לזכור שהמכפלה היא הפשוטה.'),
      ], mark: Mark.tip),
      LessonCard('שלוש פעולות על אותו זוג', [
        Stems([StemRow('x_1', _e1, Role.input), StemRow('x_2', _e2, Role.system)]),
        P(r'למצוא סכום, $x_1-2x_2$ ומכפלה.'),
        Steps([
          Step(r'סכום:', r'\{-2,-2,\underset{\uparrow}{3},4,3,-2,0,2,2\}'),
          Step(
            r'$x_1-2x_2$. איפה ש-$x_2$ שלילי, החיסור מוסיף:',
            r'\{4,4,\underset{\uparrow}{-3},-2,3,4,0,2,2\}',
          ),
          Step(
            r'מכפלה. שונה מ-0 רק איפה ששניהם שונים מ-0, כלומר ב-$n=0$ וב-$n=1$:',
            r'\{\underset{\uparrow}{2},4\}',
          ),
        ]),
        P('הסעיף הרביעי, הקונבולוציה של שניהם, נמצא בשיעור 20.'),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'ops-ceil',
        r'כמה זה $\lceil\frac6{-4}\rceil$?',
        options: [r'$-1$', r'$-2$', r'$2$', r'$1$'],
        answer: 0,
        why: r'$\frac6{-4}=-1.5$, והשלם הבא כלפי מעלה הוא $-1$.',
        traps: {1: r'$-2$ קטן מ-$-1.5$. זה ערך תחתון.'},
      ),
      Question(
        'ops-diff',
        r'כמה זה $(x_1-2x_2)[1]$?',
        given: [
          Stems([
            StemRow('x_1', Sig([3, 1, 2], 0), Role.input),
            StemRow('x_2', Sig([1, 0, -1], -1), Role.system),
          ]),
        ],
        options: [r'$3$', r'$1$', r'$-1$', r'$4$'],
        answer: 0,
        why: r'$x_1[1]=1$ ו-$x_2[1]=-1$, ולכן $1-2\cdot(-1)=3$.',
        traps: {2: r'מינוס כפול מינוס הוא פלוס.'},
      ),
      Question(
        'ops-prod',
        r'חשבו את המכפלה של $\{\underset{\uparrow}{1},2,3\}$ ו-$\{2,\underset{\uparrow}{-1},4\}$.',
        options: [
          r'$\{\underset{\uparrow}{-1},8\}$',
          r'$\{\underset{\uparrow}{2},-2,12\}$',
          r'$\{2,\underset{\uparrow}{3},4,5,12\}$',
          r'$\{\underset{\uparrow}{-1},8,12\}$',
        ],
        answer: 0,
        why: r'מיישרים לפי החץ: ב-$n=0$ יש $1\cdot(-1)$, ב-$n=1$ יש $2\cdot4$, ובשאר אחד מהם 0.',
        traps: {1: 'כפלת לפי מקום ברשימה ולא לפי החץ.', 2: 'זו הקונבולוציה שלהם.'},
      ),
      Question(
        'ops-support',
        r'$x_1$ חי בקטע $[-3,2]$ ו-$x_2$ חי בקטע $[0,6]$. איפה המכפלה יכולה להיות שונה מ-0?',
        options: [r'$[0,2]$', r'$[-3,6]$', r'$[-3,8]$', r'$[0,6]$'],
        answer: 0,
        why: 'מספיק שאחד מהם 0 כדי שהמכפלה תהיה 0. נשאר רק החיתוך.',
        traps: {1: 'זה התחום של הסכום.', 2: 'זה התחום של הקונבולוציה.'},
      ),
      Question(
        'ops-scale',
        r'$x=\{1,\underset{\uparrow}{-2},4\}$. מהו $-\frac12x$?',
        options: [
          r'$\{-\frac12,\underset{\uparrow}{1},-2\}$',
          r'$\{\frac12,\underset{\uparrow}{-1},2\}$',
          r'$\{-\frac12,1,\underset{\uparrow}{-2}\}$',
        ],
        answer: 0,
        why: 'כל דגימה נכפלת בנפרד, והחץ לא זז.',
      ),
    ],
    summary: r'כפל בקבוע, סכום ומכפלה עובדים על כל $n$ לבד. קודם מיישרים לפי החץ.',
    formulas: [r'(ax_1+bx_2)[n]=ax_1[n]+bx_2[n]', r'(x_1x_2)[n]=x_1[n]x_2[n]'],
  ),
  Lesson(
    14,
    'הזזה, היפוך וכיווץ',
    Weight.useful,
    'הרצאה 4, מטלה 2',
    goal: r'לדעת מיד לאן זז גרף, גם כשיש בפנים מינוס לפני ה-$n$.',
    cover: Sig([3, 3, 1, 0, 1, 3, 3], 0),
    cards: [
      LessonCard('הזזה בזמן', [
        M(r'\hat x_a[n]=x[n-a]'),
        P(
          r'הכובע הוא הסימון של הקורס. $a$ חיובי מזיז **ימינה**, כלומר מאחר את האות. $a$ שלילי מזיז שמאלה.',
        ),
        shiftGraph,
        P(r'למה ימינה, אם יש מינוס? כי $x[0]$ מופיע עכשיו כאשר $n-a=0$, כלומר ב-$n=a$.'),
      ], mark: Mark.definition),
      LessonCard(r'הדוגמה $\min\{3,n^2\}$', [
        P(r'נתון $x[n]=\min\{3,n^2\}$. לצייר את $\hat x_3$.'),
        Graph(
          [Trace('x[n]', Role.input, _cap, every: everyOne)],
          x: Ruler(-4, 7, name: 'n'),
          y: Ruler(0, 3),
        ),
        Steps([
          Step(r'$x[0]=0$, $x[\pm1]=1$, ומשם והלאה 3, כי $2^2=4>3$.'),
          Step(r'$\hat x_3[n]=x[n-3]$. הכול זז שלוש ימינה, והאפס עובר ל-$n=3$.'),
        ]),
        Graph(
          [Trace(r'\hat x_3[n]', Role.output, _cap3, every: everyOne)],
          x: Ruler(-4, 7, name: 'n'),
          y: Ruler(0, 3),
        ),
      ], mark: Mark.example),
      LessonCard('שני תיקונים באותו ציור', [
        Shot('l04_shift', 'הרצאה 4, עמוד 2'),
        P(r'**הערך ב-$n=\pm2$.** בציור הוא 2, אבל $\min\{3,4\}=3$.'),
        P(
          r'**הכיוון.** בציור התחתון האות זז שמאלה, והאפס שלו ב-$n=-3$. לפי ההגדרה $\hat x_3[n]=x[n-3]$ זז ימינה, והאפס ב-$n=3$. מה שמצויר הוא $\hat x_{-3}$.',
        ),
        P(r'בדיקה שתופסת את זה תמיד: להציב נקודה אחת. $\hat x_3[3]=x[0]=0$.'),
      ], mark: Mark.fix),
      LessonCard('היפוך', [
        P(r'$x[-n]$ הוא תמונת הראי סביב $n=0$. הערך ב-0 נשאר במקום.'),
        Stems([
          StemRow('x', Sig([1, 2, 0, -1], -2), Role.input),
          StemRow('y', Sig([-1, 0, 2, 1], -1), Role.output),
        ], caption: 'y הוא x הפוך'),
        P(
          r'בסדרה: קוראים מהסוף להתחלה, והקטע $[a,b]$ הופך ל-$[-b,-a]$. כאן $[-2,1]$ הפך ל-$[-1,2]$.',
        ),
      ], mark: Mark.definition),
      LessonCard('היפוך עם הזזה', [
        P(r'$x[a-n]$ מופיע בכל קונבולוציה. הופכים, ואז מזיזים ב-$a$:'),
        Graph(
          [
            Trace('x[n]', Role.input, _ghost, every: everyOne, faint: true),
            Trace('x[a-n]', Role.system, _turned, every: everyOne),
          ],
          x: Ruler(-4, 7, name: 'n'),
          y: Ruler(0, 3),
          knobs: [Knob('a', -1, 7, 4)],
          say: _turnedSays,
        ),
        P(
          r'**אחרי היפוך, $a$ חיובי עדיין מזיז ימינה.** לא סומכים על הזיכרון: מציבים $n=a$ ומקבלים $x[0]$.',
        ),
      ], mark: Mark.theorem),
      LessonCard('כיווץ', [
        P(r'$x[2n]$ לוקח רק את הדגימות במקומות הזוגיים. האחרות נעלמות:'),
        M(
          r'x=\{\underset{\uparrow}{5},4,3,2,1\}\ \Rightarrow\ x[2n]=\{\underset{\uparrow}{5},3,1\}',
        ),
        P('באות רציף כיווץ לא מאבד מידע. באות בדיד הוא כן, ואי אפשר לשחזר את הדגימות שנזרקו.'),
      ], mark: Mark.definition),
      LessonCard('אות עם ערך מוחלט', [
        P(r'$x[n]=|n-4|-|n|$. לצייר את $x$ ואת $\hat x_{-3}$.'),
        Steps([
          Step(r'$n\le0$: שני הביטויים מתהפכים.', '(4-n)-(-n)=4'),
          Step(r'$0\le n\le4$:', '(4-n)-n=4-2n'),
          Step(r'$n\ge4$:', '(n-4)-n=-4'),
          Step(r'$\hat x_{-3}[n]=x[n+3]$, הכול שלוש שמאלה.'),
        ]),
        Graph(
          [Trace('x[n]', Role.input, _ramp4, every: everyOne)],
          x: Ruler(-5, 6, name: 'n'),
          y: Ruler(-4, 4, step: 2),
        ),
        Graph(
          [Trace(r'\hat x_{-3}[n]', Role.output, _ramp4Left, every: everyOne)],
          x: Ruler(-5, 6, name: 'n'),
          y: Ruler(-4, 4, step: 2),
        ),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'shift-direction',
        r'לאן זז הגרף של $x[n-2]$ ביחס ל-$x[n]$?',
        options: ['שתי דגימות ימינה', 'שתי דגימות שמאלה', 'הוא לא זז, רק מתהפך'],
        answer: 0,
        why: r'מה שקרה ב-$n=0$ קורה עכשיו כש-$n-2=0$, כלומר ב-$n=2$. מינוס הוא השהיה, ימינה.',
        traps: {1: r'שמאלה זז $x[n+2]$.'},
      ),
      Question(
        'shift-seq',
        r'$x=\{\underset{\uparrow}{1},2,3\}$. מהו $\hat x_{-1}$?',
        options: [
          r'$\{1,\underset{\uparrow}{2},3\}$',
          r'$\{\underset{\uparrow}{0},1,2,3\}$',
          r'$\{\underset{\uparrow}{2},3\}$',
        ],
        answer: 0,
        why: r'$\hat x_{-1}[n]=x[n+1]$, אחת שמאלה. ב-$n=0$ נמצא עכשיו $x[1]=2$.',
        traps: {1: r'זה $\hat x_1$.', 2: r'הדגימה הראשונה לא נעלמת, היא עוברת ל-$n=-1$.'},
      ),
      Question(
        'flip-seq',
        r'$x=\{1,\underset{\uparrow}{2},0,-1\}$. מהו $x[-n]$?',
        options: [
          r'$\{-1,0,\underset{\uparrow}{2},1\}$',
          r'$\{-1,\underset{\uparrow}{0},2,1\}$',
          r'$\{-1,\underset{\uparrow}{-2},0,1\}$',
        ],
        answer: 0,
        why: r'קוראים מהסוף להתחלה, והערך ב-$n=0$ נשאר 2.',
        traps: {1: 'הסדר נכון. החץ חייב להישאר מתחת ל-2.', 2: 'זה מינוס האות, לא ההיפוך שלו.'},
      ),
      Question(
        'flip-shift',
        r'$y[n]=x[3-n]$. איפה נמצאת ב-$y$ הדגימה $x[0]$?',
        options: [r'ב-$n=3$', r'ב-$n=-3$', r'ב-$n=0$'],
        answer: 0,
        why: r'$3-n=0$ כאשר $n=3$.',
      ),
      Question(
        'compress',
        r'$x=\{1,\underset{\uparrow}{2},3,4,5\}$. מהו $x[2n]$?',
        options: [
          r'$\{\underset{\uparrow}{2},4\}$',
          r'$\{\underset{\uparrow}{1},3,5\}$',
          r'$\{2,\underset{\uparrow}{4},6,8,10\}$',
        ],
        answer: 0,
        why: r'לוקחים את $x[0]=2$ ואת $x[2]=4$. הדגימות ב-$-1$, $1$ ו-$3$ נזרקות.',
        traps: {1: 'לקחת כל דגימה שנייה מתחילת הרשימה. סופרים מהחץ.', 2: r'זה $2x[n]$.'},
      ),
    ],
    summary: r'$x[n-a]$ זז ימינה, $x[-n]$ מתהפך סביב 0, ובכל ספק מציבים את ה-$n$ שמחזיר $x[0]$.',
    formulas: [r'\hat x_a[n]=x[n-a]', r'x[a-n]:\ x[0]\ \to\ n=a'],
  ),
  Lesson(
    15,
    'מדרגה, חלון ומלבן',
    Weight.useful,
    'הרצאה 4, מטלה 2',
    goal: 'להדליק ולכבות אות בזמן הנכון, ולכתוב כל חלון כהפרש של שתי מדרגות.',
    cover: Sig([0, 0, 1, 1, 1, 1, 1, 0, 0], -2),
    cards: [
      LessonCard('מדרגת יחידה', [
        M(r'u[n]=\begin{cases}1&n\ge0\\0&n<0\end{cases}'),
        P(r'כבוי עד רגע 0, ומשם דולק לתמיד. **ב-$n=0$ הוא כבר 1.**'),
        stepGraph,
        P(r'$\hat u_a[n]=u[n-a]$ נדלק ב-$n=a$.'),
        Shot('l04_step', 'הרצאה 4, עמוד 2'),
      ], mark: Mark.definition),
      LessonCard('אות מלבני', [
        M(r'\mathrm{rect}_a^b[n]=\begin{cases}1&a\le n\le b\\0&n<a,\ n>b\end{cases}'),
        P(r'1 בקטע $[a,b]$ ו-0 מחוצה לו. יש בו $b-a+1$ דגימות.'),
        P('נדלק במדרגה אחת וכבה במדרגה שנייה:'),
        windowGraph,
      ], mark: Mark.definition),
      LessonCard(r'למה $b+1$ ולא $b$', [
        M(r'\mathrm{rect}_a^b=\hat u_a-\hat u_{b+1}'),
        Steps([
          Step(r'$n<a$: שתי המדרגות עוד כבויות.', '0-0=0'),
          Step(r'$a\le n\le b$: הראשונה דולקת, והשנייה עוד לא, כי $n<b+1$.', '1-0=1'),
          Step(r'$n>b$: שתיהן דולקות.', '1-1=0'),
        ]),
        P(r'עם $\hat u_b$ הדגימה האחרונה, זו שב-$n=b$, הייתה נמחקת.'),
        Shot('l04_rect_proof', 'הרצאה 4, עמוד 3', caption: 'ההוכחה במחברת'),
        P(
          r'**תיקון למחברת:** בשורה הראשונה כתוב $a>b+1$. הכוונה ל-$a<b+1$, ולכן כש-$n<a$ גם המדרגה השנייה כבויה.',
        ),
      ], mark: Mark.theorem),
      LessonCard('חיתוך בחלון', [
        P(r'כפל באות מלבני משאיר רק את מה שבתוך הקטע. כפל ב-$u$ מוחק את כל מה שלפני 0.'),
        P(r'דוגמה: $x[n]=n\cdot\mathrm{rect}_3^7[n]$.'),
        Graph(
          [
            Trace('n', Role.input, _line, every: everyOne, faint: true),
            Trace(r'n\cdot\mathrm{rect}_3^7[n]', Role.output, _cut, every: everyOne),
          ],
          x: Ruler(-3, 9, name: 'n'),
          y: Ruler(-2, 8, step: 2),
        ),
        P(
          'זה בדיוק מה שקורה כשמקליטים: מהאות האינסופי נשאר רק קטע. בפרק ח נראה מה זה עושה לספקטרום.',
        ),
        Shot('l04_window', 'הרצאה 4, עמוד 3'),
      ], mark: Mark.example),
      LessonCard('אותו אות, עם מדרגה', [
        P(r'$x[n]=|n-4|-|n|$ מהשיעור הקודם. לצייר את $\frac12x+2u$ ואת $\hat u_2x$.'),
        Steps([
          Step(r'$n<0$: $u=0$ ו-$x=4$.', r'\tfrac12\cdot4+0=2'),
          Step(r'$0\le n\le4$: $u=1$.', r'\tfrac12(4-2n)+2=4-n'),
          Step(r'$n\ge4$:', r'\tfrac12(-4)+2=0'),
          Step(r'$\hat u_2x$: מוחקים הכול לפני $n=2$. נשארים $0,-2,-4,-4,\dots$'),
        ]),
        Graph(
          [Trace(r'(\tfrac12x+2u)[n]', Role.output, _ramp4Up, every: everyOne)],
          x: Ruler(-5, 6, name: 'n'),
          y: Ruler(0, 4),
        ),
        Graph(
          [Trace(r'(\hat u_2x)[n]', Role.output, _ramp4Cut, every: everyOne)],
          x: Ruler(-5, 6, name: 'n'),
          y: Ruler(-4, 0),
        ),
        P(r'ב-$n=0$ יש קפיצה מ-2 ל-4. זו המדרגה $2u$ שנדלקה.'),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'rect-u',
        r'איך כותבים את $\mathrm{rect}_2^5$ בעזרת מדרגות?',
        options: [
          r'$\hat u_2-\hat u_6$',
          r'$\hat u_2-\hat u_5$',
          r'$\hat u_5-\hat u_2$',
          r'$\hat u_2+\hat u_5$',
        ],
        answer: 0,
        why: r'נדלק ב-2, ונכבה בדגימה הראשונה שכבר בחוץ, 6.',
        traps: {1: r'ככה הדגימה ב-$n=5$ נמחקת.'},
      ),
      Question(
        'rect-len',
        r'כמה דגימות שונות מ-0 יש ב-$\mathrm{rect}_{-3}^3$?',
        options: ['7', '6', '3', '9'],
        answer: 0,
        why: r'$3-(-3)+1=7$.',
        traps: {1: 'שכחת לספור את 0, או את אחד הקצוות.'},
      ),
      Question(
        'u-diff',
        r'מה יוצא מ-$u[n]-u[n-1]$?',
        options: [r'$\delta[n]$', r'$u[n]$', r'$0$', r'$\mathrm{rect}_0^1[n]$'],
        answer: 0,
        why: r'זה $\hat u_0-\hat u_1=\mathrm{rect}_0^0$: 1 רק ב-$n=0$.',
        traps: {3: r'בשביל זה צריך $u[n]-u[n-2]$.'},
      ),
      Question(
        'window-sum',
        r'מה סכום כל הדגימות של $n\cdot\mathrm{rect}_1^4[n]$?',
        options: ['10', '4', '6', 'אינסוף'],
        answer: 0,
        why: r'$1+2+3+4=10$.',
        traps: {2: r'הדגימה ב-$n=4$ נמצאת בפנים.'},
      ),
      Question(
        'u-flip',
        r'מתי $u[2-n]=1$?',
        options: [r'$n\le2$', r'$n\ge2$', r'$n\le-2$', r'$n<2$'],
        answer: 0,
        why: r'צריך $2-n\ge0$, כלומר $n\le2$.',
        traps: {1: r'זה $u[n-2]$.', 3: r'ב-$n=2$ מקבלים $u[0]=1$, אז הוא בפנים.'},
      ),
    ],
    summary: r'$u$ מדליק אות, $\mathrm{rect}$ חותך ממנו קטע, והקטע $[a,b]$ נסגר במדרגה של $b+1$.',
    formulas: [r'\mathrm{rect}_a^b=\hat u_a-\hat u_{b+1}', r'\delta=u-\hat u_1'],
  ),
  Lesson(
    16,
    'הלם ופירוק להלמים',
    Weight.must,
    'הרצאה 4, מטלה 2',
    goal: 'לכתוב כל אות כסכום של הלמים. מכאן מגיעות הקונבולוציה ותגובת ההלם.',
    exams: ['הבסיס לשאלות תגובת הלם'],
    cover: Sig([2, 0, 0, 0, 1, 2, -1, 0, 0, 3], -4),
    cards: [
      LessonCard('הלם יחידה', [
        M(r'\delta[n]=\begin{cases}1&n=0\\0&n\ne0\end{cases}'),
        P(r'האות הפשוט ביותר: דגימה אחת. $\hat\delta_a[n]=\delta[n-a]$ הוא אותה דגימה במקום $a$.'),
        Stems([
          StemRow(r'\delta', Sig([1]), Role.input),
          StemRow(r'\hat\delta_2', Sig([1], 2), Role.output),
        ]),
      ], mark: Mark.definition),
      LessonCard('הלם בוחר דגימה אחת', [
        P('כשכופלים אות בהלם, הכול נמחק חוץ מהמקום של ההלם:'),
        M(r'x[n]\,\delta[n-k]=x[k]\,\delta[n-k]'),
        P('למשל:'),
        M(r'x=\{\underset{\uparrow}{4},1,7\}\ \Rightarrow\ x[n]\,\delta[n-2]=7\,\delta[n-2]'),
        P('נשאר **אות**, עם דגימה אחת, ולא המספר 7.'),
      ], mark: Mark.theorem),
      LessonCard('מנוסחה לגרף', [
        M(r'x[n]=\tfrac52\delta[n+2]-3\delta[n]+2\delta[n-1]'),
        P(
          r'כל מחובר הוא מקל אחד: המקדם הוא הגובה, ומה שמאפס את הסוגריים הוא המקום. $\delta[n+2]$ נמצא ב-$n=-2$.',
        ),
        Stems([
          StemRow('x', Sig([2.5, 0, -3, 2], -2), Role.output),
        ]),
        P(r'בסימון הקצר: $x=\frac52\hat\delta_{-2}-3\delta+2\hat\delta_1$.'),
      ], mark: Mark.example),
      LessonCard('מגרף לנוסחה', [
        Shot('l04_impulses', 'הרצאה 4, עמוד 4'),
        Steps([
          Step(r'עוברים משמאל לימין. ב-$n=-4$ גובה 2:', r'2\delta[n+4]'),
          Step(r'ב-$n=0$ גובה 1, ב-$n=1$ גובה 2:', r'+\,\delta[n]+2\delta[n-1]'),
          Step(r'ב-$n=2$ גובה $-1$, ב-$n=5$ גובה 3:', r'-\,\delta[n-2]+3\delta[n-5]'),
        ]),
        P(r'ובשאלה מהמטלה, $x_2=\{-2,-2,\underset{\uparrow}{2},2,0,-2\}$:'),
        M(r'x_2=-2\hat\delta_{-2}-2\hat\delta_{-1}+2\delta+2\hat\delta_1-2\hat\delta_3'),
      ], mark: Mark.example),
      LessonCard('כל אות הוא סכום של הלמים', [
        M(r'x[n]=\sum_{k=-\infty}^{\infty}x[k]\,\delta[n-k]'),
        P(r'$x[k]$ הוא מספר, הגובה. $\delta[n-k]$ הוא אות, המקום. למשל המדרגה:'),
        M(r'u[n]=\sum_{k=0}^{\infty}\delta[n-k]'),
        P(r'זה סכום אינסופי של **אותות**, ואין כאן בעיית התכנסות: לכל $n$ רק מחובר אחד שונה מ-0.'),
        Shot('l04_decompose', 'הרצאה 4, עמוד 4'),
      ], mark: Mark.theorem),
      LessonCard('למה זה הכרטיס הכי חשוב בפרק', [
        P(
          'נניח שמערכת היא ליניארית וקבועה בזמן, וידוע מה היא מוציאה כשנכנס הלם אחד. קוראים לזה תגובת ההלם שלה.',
        ),
        P(
          'כל אות הוא סכום של הלמים, אז הפלט לכל אות הוא אותו סכום, של תגובות ההלם. **מספיק למדוד מערכת פעם אחת, ויודעים עליה הכול.**',
        ),
        P('הסכום הזה הוא קונבולוציה, והוא הנושא של הפרק הבא.'),
      ], mark: Mark.exam),
    ],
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
      Question(
        'impulse-read',
        'איזה ביטוי מתאים לגרף?',
        given: [
          Stems([
            StemRow('x', Sig([2, 0, 0, -1, 1], -2), Role.input),
          ]),
        ],
        options: [
          r'$2\delta[n+2]-\delta[n-1]+\delta[n-2]$',
          r'$2\delta[n-2]-\delta[n+1]+\delta[n+2]$',
          r'$2\delta[n+2]-\delta[n]+\delta[n-1]$',
        ],
        answer: 0,
        why: r'2 ב-$n=-2$, $-1$ ב-$n=1$ ו-1 ב-$n=2$.',
        traps: {1: r'הסימנים בסוגריים הפוכים. $\delta[n-2]$ נמצא מימין.'},
      ),
      Question(
        'impulse-mult',
        r'$x=\{\underset{\uparrow}{4},1,7\}$. למה שווה $x[n]\cdot\delta[n-1]$?',
        options: [r'$\delta[n-1]$', r'$1$', r'$4\delta[n-1]$', r'$x[n-1]$'],
        answer: 0,
        why: r'$x[1]=1$, ולכן נשאר $1\cdot\delta[n-1]$.',
        traps: {1: 'התוצאה היא אות ולא מספר.', 3: 'זו קונבולוציה עם ההלם, לא מכפלה.'},
      ),
      Question(
        'impulse-rect',
        r'למה שווה $\mathrm{rect}_0^2$?',
        options: [
          r'$\delta+\hat\delta_1+\hat\delta_2$',
          r'$\delta-\hat\delta_3$',
          r'$3\delta$',
          r'$\hat\delta_0+\hat\delta_2$',
        ],
        answer: 0,
        why: 'שלוש דגימות של 1, במקומות 0, 1 ו-2.',
        traps: {1: r'זה מתאים למדרגות: $u-\hat u_3$.'},
      ),
      Question(
        'impulse-sift',
        r'$x=\{2,\underset{\uparrow}{1},5,-3\}$. כמה זה $\sum_nx[n]\,\delta[n-2]$?',
        options: [r'$-3$', r'$5$', r'$0$', r'$-6$'],
        answer: 0,
        why: r'ההלם משאיר רק את הדגימה במקום 2, והסכום הוא הערך שלה: $x[2]=-3$.',
        traps: {1: r'זה $x[1]$. סופרים מהחץ, שנמצא ב-0.', 2: 'זה היה נכון אם במקום 2 הערך היה 0.'},
      ),
      Question(
        'impulse-coef',
        r'בפירוק $x[n]=\sum_kx[k]\delta[n-k]$, מה המקדם של $\delta[n+1]$?',
        options: [r'$x[-1]$', r'$x[1]$', r'$x[n+1]$', r'$1$'],
        answer: 0,
        why: r'$\delta[n+1]=\delta[n-(-1)]$, כלומר $k=-1$.',
      ),
    ],
    summary: r'$c\,\delta[n-k]$ הוא מקל בגובה $c$ במקום $k$, וכל אות הוא סכום של מקלות כאלה.',
    formulas: [
      r'x[n]=\sum_kx[k]\,\delta[n-k]',
      r'x[n]\,\delta[n-k]=x[k]\,\delta[n-k]',
      r'u[n]=\sum_{k\ge0}\delta[n-k]',
    ],
  ),
  Lesson(
    17,
    'סכומים, טור הנדסי ואנרגיה',
    Weight.useful,
    'הרצאה 5',
    goal: 'לשלוט בסכומים שיופיעו בכל הוכחה בהמשך, ולחשב אנרגיה של אות.',
    cover: Sig([8, 6, 5, 4, 3, 2, 2, 1, 1]),
    cards: [
      LessonCard('סכום לשני הכיוונים', [
        P(r'סכום מ-$-\infty$ עד $\infty$ מחלקים לשני טורים רגילים:'),
        M(r'\sum_{k=-\infty}^{\infty}a_k=\sum_{k=1}^{\infty}a_{-k}+\sum_{k=0}^{\infty}a_k'),
        P('**הוא מתכנס רק אם שני החצאים מתכנסים.** אחד שמתבדר מספיק כדי לקלקל הכול.'),
        P(
          r'למשל $\sum_{k=-\infty}^{\infty}(\frac12)^k$ מתבדר. ימינה הוא בסדר, אבל שמאלה האיברים הם $2,4,8,\dots$',
        ),
        P(
          r'**תיקון למחברת:** בהרצאה 5 שני הטורים מתחילים ב-$k=0$, ואז $a_0$ נספר פעמיים. אחד מהם מתחיל ב-1.',
        ),
      ], mark: Mark.definition),
      LessonCard('שלוש זהויות של אינדקס', [
        P(r'כשסוכמים על כל השלמים, הסדר ונקודת ההתחלה לא משנים:'),
        M(r'\sum_ka_k=\sum_ka_{-k}'),
        M(r'\sum_ka_k=\sum_ka_{n+k}'),
        M(r'\sum_{k=-\infty}^{\infty}a_k=\sum_{k=-\infty}^{n}a_k+\sum_{k=n+1}^{\infty}a_k'),
        P('היפוך, הזזה ופיצול. שתי הראשונות הן כל ההוכחה שקונבולוציה היא חילופית, בשיעור 21.'),
      ], mark: Mark.theorem),
      LessonCard('טור הנדסי', [
        M(r'\sum_{k=m}^{\infty}q^k=\frac{q^m}{1-q}\qquad|q|<1'),
        P('**האיבר הראשון, חלקי אחד פחות המנה.** עובד מכל נקודת התחלה.'),
        geometricGraph,
        P('ובסכום סופי, כמו בשורשי היחידה, החזקה במונה היא מספר האיברים:'),
        M(r'\sum_{k=0}^{m}q^k=\frac{1-q^{m+1}}{1-q}'),
      ], mark: Mark.theorem),
      LessonCard('אנרגיה של אות', [
        M(r'E_x=\sum_{k=-\infty}^{\infty}|x[k]|^2'),
        P(r'עבור $x=\{-1,2,\underset{\uparrow}{1},0,0,-3\}$:'),
        M(r'E_x=1+4+1+0+0+9=15'),
        P(
          r'באות ממשי $|x[k]|^2=x[k]^2$. **באות מרוכב אסור לוותר על הערך המוחלט**: עבור $x=\{1,j\}$ האנרגיה היא $1+1=2$, בעוד ש-$1^2+j^2=0$.',
        ),
        P('ההזזה והמיקום של החץ לא משפיעים על האנרגיה.'),
      ], mark: Mark.definition),
      LessonCard(r'האנרגיה של $q^nu[n]$', [
        P(r'$q$ ממשי, $0<|q|<1$.'),
        Graph(
          [Trace('q^nu[n]', Role.input, _decay, every: everyOne)],
          x: Ruler(-3, 9, name: 'n'),
          y: Ruler(0, 1, step: 0.25),
          knobs: [Knob('q', 0.1, 0.9, 0.7, step: 0.1)],
          say: _decaySays,
        ),
        Steps([
          Step(
            r'$u$ מוחק את השליליים:',
            r'E_x=\sum_{k=0}^{\infty}(q^k)^2=\sum_{k=0}^{\infty}(q^2)^k',
          ),
          Step(r'טור הנדסי עם מנה $q^2$:', r'E_x=\frac1{1-q^2}'),
        ]),
        Shot('l05_energy', 'הרצאה 5, עמוד 1'),
      ], mark: Mark.example),
      LessonCard('מתי האנרגיה אינסופית', [
        P(
          r'אם $x[n]$ לא שואף ל-0 בשני הכיוונים, האנרגיה בטוח אינסופית. למשל $u[n]$, וגם $(0.5)^n$ בלי $u$, כי שמאלה הוא מתפוצץ.',
        ),
        P('**ההפך לא נכון.** יש אותות ששואפים ל-0, ובכל זאת האנרגיה שלהם אינסופית:'),
        M(r'x[n]=\begin{cases}\dfrac{u[n]}{\sqrt n}&n\ne0\\0&n=0\end{cases}'),
        M(r'E_x=\sum_{n=1}^{\infty}\frac1n=\infty'),
        P(r'$\frac1{\sqrt n}$ שואף ל-0, אבל לאט מדי. זה הטור ההרמוני.'),
      ], mark: Mark.theorem),
    ],
    questions: [
      Question(
        'geo-inf',
        r'כמה זה $\sum_{k=0}^{\infty}\left(\frac13\right)^k$?',
        options: [r'$\frac32$', r'$\frac13$', r'$\frac23$', r'$3$'],
        answer: 0,
        why: r'$\frac1{1-\frac13}=\frac32$.',
        traps: {2: r'$\frac23$ הוא $1-q$, ונשאר לקחת הופכי.'},
      ),
      Question(
        'geo-from2',
        r'כמה זה $\sum_{k=2}^{\infty}\left(\frac12\right)^k$?',
        options: [r'$\frac12$', r'$2$', r'$1$', r'$\frac14$'],
        answer: 0,
        why: r'האיבר הראשון הוא $\frac14$, ולכן $\frac{1/4}{1/2}=\frac12$.',
        traps: {1: r'זה הסכום מ-$k=0$.', 3: 'זה רק האיבר הראשון.'},
      ),
      Question(
        'energy-complex',
        r'מה האנרגיה של $\{\underset{\uparrow}{1},j,-1,-j\}$?',
        options: ['4', '0', '2', r'$-4$'],
        answer: 0,
        why: 'לכל דגימה גודל 1, ולכן ארבע פעמים 1.',
        traps: {1: r'העלית בריבוע בלי ערך מוחלט. $j^2=-1$ לא יכול להיות אנרגיה.'},
      ),
      Question(
        'energy-geo',
        r'מה האנרגיה של $\left(\frac12\right)^nu[n]$?',
        options: [r'$\frac43$', r'$2$', r'$\frac14$', 'אינסוף'],
        answer: 0,
        why: r'$\frac1{1-\frac14}=\frac43$.',
        traps: {1: r'זה סכום האות עצמו. באנרגיה המנה היא $q^2$.'},
      ),
      Question(
        'energy-inf',
        'איזה אות הוא בעל אנרגיה סופית?',
        options: [r'$(0.9)^nu[n]$', r'$(0.9)^n$', r'$u[n]$', r'$\cos(\pi n)$'],
        answer: 0,
        why: r'שלושת האחרים לא שואפים ל-0 בשני הכיוונים. $(0.9)^n$ גדל בלי גבול כש-$n\to-\infty$.',
      ),
      Question(
        'sum-shift',
        r'$\sum_{k=-\infty}^{\infty}a_k=7$. כמה זה $\sum_{k=-\infty}^{\infty}a_{5-k}$?',
        options: ['7', '2', '12', 'אי אפשר לדעת'],
        answer: 0,
        why: 'היפוך והזזה של האינדקס רק משנים את הסדר. אותם איברים בדיוק נסכמים.',
      ),
    ],
    summary: r'טור הנדסי: איבר ראשון חלקי $1-q$. אנרגיה: סכום של $|x[k]|^2$, עם הערך המוחלט.',
    formulas: [
      r'\sum_{k=m}^{\infty}q^k=\frac{q^m}{1-q}',
      r'\sum_ka_k=\sum_ka_{-k}=\sum_ka_{n+k}',
      r'E_x=\sum_k|x[k]|^2',
      r'x=q^nu[n]\ \Rightarrow\ E_x=\tfrac1{1-q^2}',
    ],
  ),
]);
