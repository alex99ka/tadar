import 'dart:math';

import '../dsp.dart';
import '../model.dart';

const _f = Ruler(0, 0.5, step: 0.125, frac: true, name: 'f');
const _unit = Ruler(0, 1, step: 0.25, frac: true);
const _low = Ruler(0, 1);
const _whole = Ruler(-1, 1, step: 0.5, pi: true);
const _half = Ruler(-0.5, 0.5, step: 0.25, pi: true);

double _c(Sig d, double f) => mag(fourier(d, f));

/// No phase where nothing comes out.
double _arg(Sig d, double f) => _c(d, f) < 1e-9 ? double.nan : phase(fourier(d, f));

String _tex(num v) => short(v).replaceAll('\u2212', '-');

const _mean = Sig([0.5, 0.5]);
const _diff = Sig([0.5, -0.5]);
const _plus = Sig([0.5, 0, 0.5]);
const _minus = Sig([0.5, 0, -0.5]);
const _three = Sig([1, 1, 1]);
const _third = Sig([1 / 3, 1 / 3, 1 / 3]);

double _in(double n, List<double> k) => cos(2 * pi * k[0] * n);
double _meanOut(double n, List<double> k) =>
    (cos(2 * pi * k[0] * n) + cos(2 * pi * k[0] * (n - 1))) / 2;
String _meanOutSay(List<double> k) {
  if (k[0] == 0) return 'הקלט קבוע, והפלט זהה לו.';
  if (k[0] == 0.5) return r'$f=\frac12$: הקלט קופץ בין 1 ל-$-1$, והממוצע מוחק אותו לגמרי.';
  return 'אותו תדר. הגובה \$${_tex(_c(_mean, k[0]))}\$, והפאזה \$${piTex(_arg(_mean, k[0]) / pi)}\$.';
}

List<Dot> _arrows(List<double> k) {
  final (re, im) = fourier(const Sig([0, 1]), k[0]);
  return [
    const Dot(1, 0, '1'),
    Dot(re, im, r'e^{-2\pi fj}', Role.system),
    Dot(1 + re, im, r'\Sigma', Role.output),
  ];
}

String _arrowsSay(List<double> k) {
  const d = Sig([1, 1]);
  return k[0] == 0.5
      ? 'שני החצים הפוכים, והסכום 0.'
      : 'אורך הסכום \$${_tex(_c(d, k[0]))}\$, והזווית שלו \$${piTex(_arg(d, k[0]) / pi)}\$.';
}

double _delayArg(double f, List<double> k) => arg(cos(2 * pi * f * k[0]), -sin(2 * pi * f * k[0]));
double _delay2(double f, List<double> _) => _arg(const Sig([0, 0, 1]), f);
String _delaySay(List<double> k) {
  final d = k[0].round(), jumps = (d + 1) ~/ 2;
  // An odd delay jumps for the last time at f=1/2 itself, where the drawing ends.
  final where = d == 1
      ? r'בדיוק בקצה, ב-$f=\frac12$'
      : 'הראשונה ב-\$f=\\frac1{${2 * d}}\$${d.isOdd ? r', והאחרונה בדיוק בקצה, ב-$f=\frac12$' : ''}';
  return 'השיפוע \$-${2 * d}\\pi\$. ${jumps == 1 ? 'קפיצה אחת' : '$jumps קפיצות'} '
      'של \$2\\pi\$, $where.';
}

double folded(double f) => (f - f.round()).abs();
double _fast(double t, List<double> k) => cos(2 * pi * k[0] / 12 * t);
double _slow(double t, List<double> k) => cos(2 * pi * folded(k[0] / 12) * t);
String _foldSay(List<double> k) {
  final f = k[0] / 12, low = folded(f);
  return low == f
      ? '\$f=${_tex(f)}\$ כבר בתוך \$[0,\\frac12]\$.'
      : '\$f=${_tex(f)}\$ נראה בדיוק כמו \$f_0=${_tex(low)}\$: כל הדגימות משותפות.';
}

double _meanAmp(double f, List<double> _) => _c(_mean, f);
double _meanArg(double f, List<double> _) => _arg(_mean, f);
double _threeReal(double f, List<double> _) => 1 + 2 * cos(2 * pi * f);
double _threeAmp(double f, List<double> _) => _c(_three, f);
double _threeArg(double f, List<double> _) => _arg(_three, f);

double _diffAmp(double f, List<double> _) => _c(_diff, f);
double _diffArg(double f, List<double> _) => _arg(_diff, f);
double _lowPass(double f, List<double> _) => f < 0.25 ? 1 : 0;
double _highPass(double f, List<double> _) => f < 0.25 ? 0 : 1;
double _bandPass(double f, List<double> _) => f >= 0.125 && f < 0.375 ? 1 : 0;
double _bandStop(double f, List<double> _) => f >= 0.125 && f < 0.375 ? 0 : 1;
double _mixAmp(double f, List<double> k) => _c(Sig([0.5, k[0]]), f);
String _mixSay(List<double> k) => switch (k[0]) {
  0 => r'$b=0$: רק חצי מהקלט. כל התדרים עוברים באותה מידה.',
  > 0 => 'הנמוכים עוברים יותר מהגבוהים: ${k[0] == 0.5 ? '' : 'כיוון של '}Low-Pass.',
  _ => 'הגבוהים עוברים יותר מהנמוכים: ${k[0] == -0.5 ? '' : 'כיוון של '}High-Pass.',
};

double plusAmp(double f, List<double> _) => _c(_plus, f);
double plusArg(double f, List<double> _) => _arg(_plus, f);
double minusAmp(double f, List<double> _) => _c(_minus, f);
double minusArg(double f, List<double> _) => _arg(_minus, f);
double _comb(double f, List<double> k) => cos(pi * f * k[0]).abs();
String _combSay(List<double> k) {
  final d = k[0].round(), zeros = (d + 1) ~/ 2;
  return '${zeros == 1 ? 'תדר אחד נמחק' : '$zeros תדרים נמחקים'}, הראשון \$f=\\frac1{${2 * d}}\$.';
}

double _thirdAmp(double f, List<double> _) => _c(_third, f);
double _moving(double f, List<double> k) => _c(Sig(List.filled(k[0].round(), 1 / k[0].round())), f);
String _movingSay(List<double> k) =>
    'ממוצע של ${k[0].round()} דגימות. האפס הראשון ב-\$f_c=\\frac1{${k[0].round()}}\$.';
double _power(double f, List<double> k) => pow(cos(pi * f), k[0]) * 1.0;
String _powerSay(List<double> k) =>
    'ב-\$f=\\frac14\$ נשאר \$${_tex(pow(cos(pi / 4), k[0]))}\$ מהגובה.';
double omegaAmp(double w, List<double> _) => 1 + cos(w * pi);
double omegaArg(double w, List<double> _) => w <= -1 || w >= 1 ? double.nan : -w * pi;

const plusPhase = Trace(
  r'\theta(f)',
  Role.system,
  plusArg,
  holes: [(1 / 4, -pi / 2), (1 / 4, pi / 2)],
);
const minusPhase = Trace(
  r'\theta(f)',
  Role.system,
  minusArg,
  holes: [(0, pi / 2), (1 / 2, -pi / 2)],
);
const omegaHoles = [(-1.0, pi), (1.0, -pi)];

const lowPassGraph = Graph([Trace(r'\text{Low-Pass}', Role.system, _lowPass)], x: _f, y: _low);

const highPassGraph = Graph([Trace(r'\text{High-Pass}', Role.system, _highPass)], x: _f, y: _low);

const bandPassGraph = Graph([Trace(r'\text{Band-Pass}', Role.system, _bandPass)], x: _f, y: _low);

const bandStopGraph = Graph([Trace(r'\text{Band-Stop}', Role.system, _bandStop)], x: _f, y: _low);

const movingGraph = Graph(
  [Trace('c(f)', Role.system, _moving)],
  x: _f,
  y: _unit,
  knobs: [Knob('N', 2, 10, 4)],
  say: _movingSay,
);

const meanAmpGraph = Graph([Trace('c(f)', Role.system, _meanAmp)], x: _f, y: _unit);

const meanArgGraph = Graph([Trace(r'\theta(f)', Role.system, _meanArg)], x: _f, y: _half);

const ch10 = Chapter('י', 'תגובת תדר', [
  Lesson(
    59,
    'קוסינוס נכנס, קוסינוס יוצא',
    Weight.must,
    'הרצאה 21',
    goal: 'לראות שמערכת LTI לא משנה תדר, ולמצוא מה היא עושה לגובה ולפאזה.',
    cover: Sig([1, 0.81, 0.31, -0.31, -0.81, -1, -0.81, -0.31, 0.31, 0.81, 1]),
    cards: [
      LessonCard('המטרה: מסנן', [
        P(
          'רוצים לבנות מערכת שמעבירה חלק מהתדרים ומוחקת אחרים. למשל, להוריד מהקלטה רעש שנמצא בתדרים גבוהים.',
        ),
        P('בונים אותה כמסנן FIR סיבתי, כי הוא תמיד יציב וקל לחשב אותו.'),
        P(
          'כדי לדעת מה היא עושה לכל אות, מספיק לבדוק קוסינוסים: כל אות מחזורי הוא סכום של קוסינוסים, והמערכת ליניארית.',
        ),
      ]),
      LessonCard('המשפט', [
        P(r'$S$ היא מערכת LTI יציבה, ונכנס קוסינוס:'),
        M(r'x[n]=\cos(2\pi fn)'),
        P('אז יוצא קוסינוס **באותו תדר**:'),
        M(r'S(x)[n]=c(f)\cos\big(2\pi fn+\theta(f)\big)'),
        P(r'עם $c(f)\ge0$ ו-$\theta(f)\in(-\pi,\pi]$. רק שני דברים יכולים להשתנות: הגובה והפאזה.'),
        P(r'**תיקון למחברת:** כתוב שם $c(f)>0$. יש תדרים שהמערכת מוחקת לגמרי, ואז $c(f)=0$.'),
      ], mark: Mark.theorem),
      LessonCard('לראות את זה', [
        P(r'המערכת היא ממוצע, $S(x)[n]=\frac12x[n]+\frac12x[n-1]$. מזיזים את התדר:'),
        Graph(
          [
            Trace('x[n]', Role.input, _in, faint: true),
            Trace('S(x)[n]', Role.output, _meanOut, every: everyOne),
          ],
          x: Ruler(0, 12, name: 'n'),
          y: Ruler(-1, 1, step: 0.5),
          knobs: [Knob('f', 0, 0.5, 0.1, step: 0.05)],
          say: _meanOutSay,
        ),
        P('כל תדר מקבל טיפול אחר. ככה בדיוק עובד מסנן.'),
      ]),
      LessonCard('דוגמה: השהיה', [
        P(r'$S(x)[n]=x[n-2]$ ו-$x[n]=\cos\big(2\pi\cdot\frac13n\big)$'),
        Steps([
          Step(r'מציבים $n-2$:', r'S(x)[n]=\cos\big(\tfrac{2\pi}3n-\tfrac{4\pi}3\big)'),
          Step(
            r'הפאזה יצאה מהתחום $(-\pi,\pi]$, ולכן מוסיפים $2\pi$:',
            r'S(x)[n]=\cos\big(\tfrac{2\pi}3n+\tfrac{2\pi}3\big)',
          ),
          Step(r'לכן $c\big(\frac13\big)=1$ ו-$\theta\big(\frac13\big)=\frac{2\pi}3$.'),
        ]),
        P(r'בתדר כללי הפאזה היא $-4\pi f$, ולכן היא תלויה ב-$f$. אותה השהיה, פאזה אחרת לכל תדר.'),
      ], mark: Mark.example),
      LessonCard('דוגמה: סכום', [
        P(r'$S(x)[n]=x[n]+x[n-1]$ ו-$x[n]=\cos\frac{\pi n}2$, כלומר $f=\frac14$:'),
        Stems([
          StemRow('x', Sig([1, 0, -1, 0, 1, 0, -1, 0]), Role.input),
          StemRow('S(x)', Sig([1, 1, -1, -1, 1, 1, -1, -1]), Role.output),
        ]),
        P('הפלט נראה כמו גל ריבועי, אבל אלה דגימות של קוסינוס אחד:'),
        M(r'S(x)[n]=\sqrt2\cos\big(\tfrac{\pi n}2-\tfrac\pi4\big)'),
        P(
          r'בדיקה: ב-$n=0$ יוצא $\sqrt2\cos\frac\pi4=1$, וב-$n=2$ יוצא $\sqrt2\cos\frac{3\pi}4=-1$.',
        ),
      ], mark: Mark.example),
      LessonCard('חצים במקום קוסינוסים', [
        P(
          r'השהיה ב-$d$ מוסיפה פאזה $-2\pi fd$. במישור המרוכב זה כפל ב-$e^{-2\pi fdj}$. ב-$x[n]+x[n-1]$ מחברים שני חצים:',
        ),
        Plane(
          moving: _arrows,
          size: 2,
          circle: 1,
          knobs: [Knob('f', 0, 0.5, 0.25, step: 0.05)],
          say: _arrowsSay,
        ),
        P(r'האורך של הסכום הוא $c(f)$, והזווית שלו היא $\theta(f)$. זה כל הפרק, בציור אחד.'),
      ], mark: Mark.tip),
    ],
    questions: [
      Question(
        'cr-same',
        r'$\cos(0.4\pi n)$ נכנס למערכת LTI יציבה. מה **לא** יכול לצאת?',
        options: [r'$\cos(0.8\pi n)$', r'$3\cos(0.4\pi n+1)$', '0', r'$-\cos(0.4\pi n)$'],
        answer: 0,
        why: r'התדר לא יכול להשתנות. $-\cos$ הוא קוסינוס עם פאזה $\pi$, וזה מותר.',
        traps: {2: r'מותר: $c(f)=0$.'},
      ),
      Question(
        'cr-delay',
        r'$S(x)[n]=x[n-1]$. מה הפאזה $\theta(f)$ כשנכנס $\cos\frac{\pi n}2$?',
        options: [r'$-\frac\pi2$', r'$\frac\pi2$', r'$-1$', r'$-\pi$'],
        answer: 0,
        why: r'$\cos\frac{\pi(n-1)}2=\cos\big(\frac{\pi n}2-\frac\pi2\big)$.',
      ),
      Question(
        'cr-wrap',
        r'$S(x)[n]=x[n-3]$ ו-$f=\frac14$. מהי $\theta(f)$, בתחום $(-\pi,\pi]$?',
        options: [r'$\frac\pi2$', r'$-\frac{3\pi}2$', r'$-\frac\pi2$', r'$\frac{3\pi}4$'],
        answer: 0,
        why: r'$-2\pi\cdot\frac14\cdot3=-\frac{3\pi}2$, ומוסיפים $2\pi$.',
        traps: {1: r'הזווית נכונה, אבל היא מחוץ לתחום.'},
      ),
      Question(
        'cr-minus',
        r'$S(x)[n]=-2x[n]$. מהם $c(f)$ ו-$\theta(f)$?',
        options: [r'$2$ ו-$\pi$', r'$-2$ ו-$0$', r'$2$ ו-$0$', r'$2$ ו-$-\pi$'],
        answer: 0,
        why: r'$c(f)\ge0$, ולכן המינוס עובר לפאזה: $-\cos\alpha=\cos(\alpha+\pi)$.',
        traps: {
          1: r'$c(f)$ הוא גובה, והוא אף פעם לא שלילי.',
          3: r'$-\pi$ לא נמצא בתחום $(-\pi,\pi]$.',
        },
      ),
      Question(
        'cr-kill',
        r'$S(x)[n]=x[n]+x[n-1]$ ו-$x[n]=\cos(\pi n)$. מה יוצא?',
        options: ['0', r'$2\cos(\pi n)$', r'$\cos(\pi n)$', '1'],
        answer: 0,
        why: r'$x[n]$ קופץ בין 1 ל-$-1$, ולכן כל שתי דגימות סמוכות מתבטלות.',
      ),
      Question(
        'cr-why',
        'למה מספיק לבדוק מה מערכת LTI עושה לקוסינוסים?',
        options: [
          'כי אותות הם סכומים של קוסינוסים, והמערכת ליניארית',
          'כי במציאות יש רק קוסינוסים',
          'כי קוסינוס הוא אות סיבתי',
          'כי המערכת מוחקת כל אות אחר',
        ],
        answer: 0,
        why: 'מפרקים את האות, מטפלים בכל תדר לבד, ומחברים בחזרה.',
      ),
    ],
    summary: 'ב-LTI יציבה קוסינוס נשאר קוסינוס באותו תדר. לכל תדר יש גובה ופאזה משלו, ואלה האורך והזווית של סכום חצים.',
    formulas: [
      r'\cos(2\pi fn)\ \to\ c(f)\cos\big(2\pi fn+\theta(f)\big)',
      r'c(f)\ge0\qquad\theta(f)\in(-\pi,\pi]',
    ],
  ),
  Lesson(
    60,
    'תגובת התדר, אמפליטודה ופאזה',
    Weight.must,
    'הרצאות 22–23',
    goal: 'לכתוב את תגובת התדר ישר מהנוסחה, ולהוציא ממנה גובה ופאזה.',
    exams: ['2024 מועד ב, שאלה 2', '2025 מועד א, שאלה 3'],
    cover: Sig([2, 3, 0, 0], 0),
    cards: [
      LessonCard('תגובת התדר', [
        P(r'$S$ היא LTI יציבה עם תגובת הלם $\Delta$. תגובת התדר שלה:'),
        M(r'H_S(f)=\sum_k\Delta[k]\,e^{-2\pi fkj}'),
        P('זה מספר מרוכב אחד לכל תדר. יש בו את שני הדברים שמחפשים:'),
        M(r'c(f)=|H_S(f)|\qquad\theta(f)=\mathrm{Arg}\,H_S(f)'),
        P(r'$c$ היא **תגובת האמפליטודה**, ו-$\theta$ היא **תגובת הפאזה**.'),
        P(r'**תיקון למחברת:** בהרצאה 22 חסר $j$ במעריך. בלי $j$ זה לא סיבוב.'),
      ], mark: Mark.definition),
      LessonCard('לקרוא מהנוסחה', [
        P(r'כל $x[n-d]$ הופך ל-$e^{-2\pi fdj}$, והמקדם נשאר:'),
        Grid(
          [
            [r'$S(x)[n]$', r'$H_S(f)$'],
            [r'$x[n]$', r'$1$'],
            [r'$x[n-1]$', r'$e^{-2\pi fj}$'],
            [r'$x[n+1]$', r'$e^{2\pi fj}$'],
            [r'$2x[n]-x[n-3]$', r'$2-e^{-6\pi fj}$'],
          ],
          flex: [1, 1],
        ),
        P('זה צעד ראשון בכל שאלת מסנן במבחן.'),
      ], mark: Mark.tip),
      LessonCard('דוגמה בתדר אחד', [
        P(r'$S(x)[n]=2x[n]+3x[n-1]$ ו-$x[n]=\cos\big(\frac{2\pi}3n\big)$, כלומר $f=\frac13$:'),
        Steps([
          Step('מציבים את התדר:', r'H\big(\tfrac13\big)=2+3e^{-\frac{2\pi}3j}'),
          Step(
            r'אוילר, עם $\cos\frac{2\pi}3=-\frac12$ ו-$\sin\frac{2\pi}3=\frac{\sqrt3}2$:',
            r'2-\tfrac32-\tfrac{3\sqrt3}2j=\tfrac12-\tfrac{3\sqrt3}2j',
          ),
          Step('גובה:', r'c=\sqrt{\tfrac14+\tfrac{27}4}=\sqrt7'),
          Step('פאזה, ברביע הרביעי:', r'\theta=-\arctan(3\sqrt3)\approx-1.38'),
          Step('הפלט:', r'S(x)[n]=\sqrt7\cos\big(\tfrac{2\pi}3n-1.38\big)'),
        ]),
        Shot('l22_h', 'הרצאה 22, עמוד 3', caption: r'אותה תוצאה דרך $A$ ו-$B$'),
      ], mark: Mark.example),
      LessonCard('A ו-B', [
        P('בהרצאה 22 מגיעים לזה בלי מרוכבים. מגדירים'),
        M(r'A(f)=\sum_k\Delta[k]\cos(2\pi fk)'),
        M(r'B(f)=\sum_k\Delta[k]\sin(2\pi fk)'),
        P(r'לפי אוילר $H_S(f)=A(f)-B(f)j$. לכן'),
        M(r'c=|A-Bj|\qquad\theta=\mathrm{Arg}(A-Bj)'),
        P('שימו לב למינוס. הוא מגיע מהמינוס שבמעריך.'),
      ], mark: Mark.theorem),
      LessonCard('למה זה נכון', [
        P(r'נכנס קוסינוס כללי, $x[n]=a\cos(2\pi fn+\varphi)$. נסמן $\alpha=2\pi fn+\varphi$:'),
        Steps([
          Step('קונבולוציה:', r'S(x)[n]=\sum_k\Delta[k]\,a\cos(\alpha-2\pi fk)'),
          Step(
            'קוסינוס של הפרש, ומוציאים מהסכום את מה שלא תלוי ב-k:',
            r'S(x)[n]=a\,A\cos\alpha+a\,B\sin\alpha',
          ),
          Step(r'מ-$A-Bj=c\,e^{\theta j}$ מקבלים', r'A=c\cos\theta\qquad B=-c\sin\theta'),
          Step('מציבים, ושוב נוסחת קוסינוס של סכום:', r'S(x)[n]=a\,c\cos(\alpha+\theta)'),
        ]),
        P(r'הגובה הוכפל ב-$c$ והפאזה גדלה ב-$\theta$. גם סינוס מתנהג בדיוק כך.'),
      ], mark: Mark.theorem),
      LessonCard('למה צריך יציבות', [
        P(r'$H_S(f)$ הוא סכום, ואולי אינסופי. האורך של $e^{-2\pi fkj}$ הוא 1, ולכן'),
        M(r'|H_S(f)|\le\sum_k|\Delta[k]|'),
        P('במערכת יציבה הסכום הזה סופי, ולכן תגובת התדר קיימת בכל תדר.'),
        P(r'ב-FIR אין מה לבדוק. במערכת $\Delta=u$ כבר ב-$f=0$ מקבלים $1+1+1+\dots$'),
      ], mark: Mark.theorem),
      LessonCard('מתוך 2025 מועד א, שאלה 3ב', [
        P(r'נתון $H_S(f)=1-j\sin(2\pi f)$. מה יוצא כשנכנס $x[n]=\cos\big(\frac\pi2n\big)$?'),
        Steps([
          Step(r'$2\pi f=\frac\pi2$, ולכן $f=\frac14$.'),
          Step('מציבים:', r'H_S\big(\tfrac14\big)=1-j\sin\tfrac\pi2=1-j'),
          Step(r'גובה $\sqrt2$, פאזה $-\frac\pi4$:'),
          Step('הפלט:', r'S(x)[n]=\sqrt2\cos\big(\tfrac\pi2n-\tfrac\pi4\big)'),
        ]),
        P('עשר נקודות, ולא היה צריך לדעת את תגובת ההלם.'),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'hf-read',
        r'$S(x)[n]=x[n]-x[n-2]$. מהי $H_S(f)$?',
        options: [
          r'$1-e^{-4\pi fj}$',
          r'$1-e^{-2\pi fj}$',
          r'$1-e^{4\pi fj}$',
          r'$1+e^{-4\pi fj}$',
        ],
        answer: 0,
        why: r'$x[n-2]$ נותן $e^{-2\pi f\cdot2j}=e^{-4\pi fj}$.',
        traps: {1: r'זה $x[n-1]$.', 2: r'זה $x[n+2]$, דגימה מהעתיד.'},
      ),
      Question(
        'hf-zero',
        r'$\Delta=\{\underset{\uparrow}{1},2,-1\}$. כמה זה $H(0)$?',
        options: ['2', '4', '1', '0'],
        answer: 0,
        why: r'ב-$f=0$ כל החצים שווים 1, ולכן $H(0)$ הוא סכום הדגימות.',
        traps: {1: 'זה סכום הערכים המוחלטים.'},
      ),
      Question(
        'hf-half',
        r'$\Delta=\{\underset{\uparrow}{1},2,-1\}$. כמה זה $H\big(\frac12\big)$?',
        options: [r'$-2$', '2', '0', r'$-4$'],
        answer: 0,
        why: r'$e^{-\pi kj}=(-1)^k$, ולכן סוכמים בסימנים מתחלפים: $1-2-1=-2$.',
        traps: {1: r'זה $c\big(\frac12\big)$, הגובה.'},
      ),
      Question(
        'hf-out',
        r'$H\big(\frac14\big)=2j$. מה יוצא כשנכנס $\cos\frac{\pi n}2$?',
        options: [
          r'$2\cos\big(\frac{\pi n}2+\frac\pi2\big)$',
          r'$2\cos\big(\frac{\pi n}2-\frac\pi2\big)$',
          r'$2j\cos\big(\frac{\pi n}2\big)$',
          r'$2\cos\big(\frac{\pi n}2\big)$',
        ],
        answer: 0,
        why: r'$|2j|=2$ ו-$\mathrm{Arg}(2j)=\frac\pi2$.',
        traps: {2: r'הפלט של קלט ממשי הוא ממשי. $j$ הוא סיבוב, כלומר פאזה.'},
      ),
      Question(
        'hf-phase',
        r'בתדר $f$ נתון $c(f)=3$ ו-$\theta(f)=-\frac\pi3$. נכנס $2\sin\big(2\pi fn+\frac\pi2\big)$. מה הפאזה של הסינוס שיוצא?',
        options: [r'$\frac\pi6$', r'$-\frac\pi3$', r'$\frac{5\pi}6$', r'$-\frac{\pi^2}6$'],
        answer: 0,
        why: r'הפאזות מתחברות: $\frac\pi2-\frac\pi3=\frac\pi6$. הגבהים מוכפלים: $2\cdot3=6$.',
        traps: {1: 'זו רק התוספת של המערכת.', 3: 'גבהים כופלים, פאזות מחברים.'},
      ),
      Question(
        'hf-abs',
        r'בתדר מסוים $A(f)=3$ ו-$B(f)=4$. כמה זה $c(f)$?',
        options: ['5', '7', r'$-1$', '25'],
        answer: 0,
        why: r'$|3-4j|=\sqrt{9+16}=5$.',
      ),
    ],
    summary: r'במקום $x[n-d]$ כותבים $e^{-2\pi fdj}$, וזו תגובת התדר. האורך שלה הוא מה שקורה לגובה, והזווית שלה היא מה שמתווסף לפאזה.',
    formulas: [
      r'H_S(f)=\sum_k\Delta[k]\,e^{-2\pi fkj}',
      r'c(f)=|H_S(f)|\qquad\theta(f)=\mathrm{Arg}\,H_S(f)',
      r'a\cos(2\pi fn+\varphi)\ \to\ a\,c(f)\cos\big(2\pi fn+\varphi+\theta(f)\big)',
    ],
  ),
  Lesson(
    61,
    'השהיה וקיפול תדר',
    Weight.must,
    'הרצאה 22',
    goal: r'לשרטט פאזה שקופצת, ולהבין למה מספיק לצייר מ-0 עד חצי.',
    cover: Sig([0, 0, 1, 0, 0]),
    cards: [
      LessonCard('השהיה בשתי דגימות', [
        P(r'$S(x)[n]=x[n-2]$, ולכן $H_S(f)=e^{-4\pi fj}$.'),
        Steps([
          Step('הגובה 1 בכל תדר. השהיה לא מוחקת כלום:', r'c(f)=|e^{-4\pi fj}|=1'),
          Step(
            r'הזווית $-4\pi f$ יורדת מ-0 עד $-2\pi$. עד $f=\frac14$ היא בתחום:',
            r'\theta(f)=-4\pi f\qquad0\le f<\tfrac14',
          ),
          Step(
            r'מ-$f=\frac14$ היא יוצאת מהתחום, ומוסיפים $2\pi$:',
            r'\theta(f)=2\pi-4\pi f\qquad\tfrac14\le f\le\tfrac12',
          ),
        ]),
        Graph([Trace(r'\theta(f)', Role.system, _delay2)], x: _f, y: _whole),
      ], mark: Mark.example),
      LessonCard('במחברת', [
        Shot('l22_delay', 'הרצאה 22, עמוד 1'),
        P(
          r'ב-$f=\frac14$ עצמו הזווית היא בדיוק $-\pi$. התחום $(-\pi,\pi]$ לא כולל אותה, ולכן הנקודה המלאה למעלה, ב-$\pi$, והריקה למטה.',
        ),
        P('בשרטוט במבחן מסמנים את שתי הנקודות.'),
      ], mark: Mark.notebook),
      LessonCard('השהיה כללית', [
        P(r'$H(f)=e^{-2\pi fdj}$. מזיזים את $d$:'),
        Graph(
          [Trace(r'\theta(f)', Role.system, _delayArg)],
          x: _f,
          y: _whole,
          knobs: [Knob('d', 1, 6, 3)],
          say: _delaySay,
        ),
        P(
          r'קפיצה של $2\pi$ היא רק כתיב: שני הקצוות הם אותה זווית. המערכת לא עושה שום דבר מיוחד בתדר הזה.',
        ),
      ]),
      LessonCard('תדר חדש? לא LTI', [
        P('מערכת LTI לא יוצרת תדרים חדשים. לכן אם יוצא תדר שלא נכנס, המערכת לא LTI.'),
        P(r'למשל $S(x)[n]=x^2[n]$ עם $x[n]=\cos(2\pi fn)$:'),
        M(r'\cos^2(2\pi fn)=\tfrac12+\tfrac12\cos(2\pi\cdot2fn)'),
        P(r'נכנס תדר $f$, יצאו 0 ו-$2f$. המערכת לא LTI, והפעם בלי לבדוק את ההגדרה.'),
      ], mark: Mark.tip),
      LessonCard('קיפול לחצי', [
        P(r'כל קוסינוס בדיד אפשר לכתוב עם תדר בקטע $[0,\frac12]$. למשל $f=\frac{11}6$:'),
        Steps([
          Step(
            r'$n$ שלם, ולכן מותר להחסיר $2\pi n$. מחסירים מהתדר את השלם הקרוב, 2:',
            r'\cos\big(2\pi\cdot\tfrac{11}6n\big)=\cos\big(2\pi\cdot(-\tfrac16)n\big)',
          ),
          Step('קוסינוס זוגי, ולכן המינוס נעלם:', r'\cos\big(2\pi\cdot\tfrac16n\big)'),
        ]),
        P(r'**אם יש פאזה, גם היא מתהפכת:**'),
        M(r'\cos\big({-}2\pi fn+\varphi\big)=\cos(2\pi fn-\varphi)'),
      ], mark: Mark.theorem),
      LessonCard('לראות את הקיפול', [
        P(r'$f=\frac m{12}$. הדגימות הן במספרים שלמים בלבד, ושני הגלים עוברים דרך כולן:'),
        Graph(
          [
            Trace(r'\cos(2\pi ft)', Role.input, _fast, faint: true),
            Trace(r'\cos(2\pi f_0t)', Role.output, _slow),
            Trace('x[n]', Role.input, _fast, every: everyOne),
          ],
          x: Ruler(0, 6, name: 't'),
          y: Ruler(-1, 1, step: 0.5),
          knobs: [Knob('m', 0, 24, 22)],
          say: _foldSay,
        ),
      ]),
      LessonCard('למה מציירים רק עד חצי', [
        P(r'$H$ חוזרת על עצמה כל 1, כי $e^{-2\pi kj}=1$ לכל $k$ שלם:'),
        M(r'H(f+1)=H(f)'),
        P(r'ואם $\Delta$ ממשית, החצי השני הוא הצמוד של הראשון:'),
        M(r'H({-}f)=\overline{H(f)}'),
        P(
          r'לכן מה שקורה ב-$[0,\frac12]$ קובע הכול. זה אותו כלל של חצי קצב הדגימה, כשדוגמים פעם בשנייה.',
        ),
      ], mark: Mark.theorem),
    ],
    questions: [
      Question(
        'fold-first',
        r'לאיזה תדר בקטע $[0,\frac12]$ שקול $f=\frac74$, באות בזמן בדיד?',
        options: [r'$\frac14$', r'$\frac34$', r'$\frac12$', r'$\frac38$'],
        answer: 0,
        why: r'השלם הקרוב הוא 2: $\frac74-2=-\frac14$, ובערך מוחלט $\frac14$.',
        traps: {1: r'החסרת 1. $\frac34$ עדיין גדול מ-$\frac12$.'},
      ),
      Question(
        'fold-omega',
        r'לאיזה תדר בקטע $[0,\frac12]$ שקול התדר של $\cos(2.6\pi n)$?',
        options: ['0.3', '1.3', '0.6', '0.4'],
        answer: 0,
        why: r'$2\pi f=2.6\pi$, ולכן $f=1.3$. מחסירים 1.',
        traps: {1: 'זה התדר לפני הקיפול.', 2: r'שכחת לחלק ב-2: $2.6\pi=2\pi\cdot1.3$.'},
      ),
      Question(
        'fold-phase',
        r'איזה אות שווה ל-$\cos\big(2\pi\cdot\frac56n+\frac\pi4\big)$ לכל $n$ שלם?',
        options: [
          r'$\cos\big(\frac{\pi n}3-\frac\pi4\big)$',
          r'$\cos\big(\frac{\pi n}3+\frac\pi4\big)$',
          r'$\cos\big(\frac{\pi n}6-\frac\pi4\big)$',
          r'$-\cos\big(\frac{\pi n}3-\frac\pi4\big)$',
        ],
        answer: 0,
        why: r'$\frac56-1=-\frac16$. כשהתדר מתהפך, גם הפאזה מתהפכת.',
        traps: {1: 'התדר נכון. הפאזה לא התהפכה.'},
      ),
      Question(
        'dl-phase',
        r'$S(x)[n]=x[n-2]$. מהי $\theta\big(\frac38\big)$, בתחום $(-\pi,\pi]$?',
        options: [r'$\frac\pi2$', r'$-\frac{3\pi}2$', r'$-\frac\pi2$', r'$-\frac{3\pi}4$'],
        answer: 0,
        why: r'$-4\pi\cdot\frac38=-\frac{3\pi}2$, ומוסיפים $2\pi$.',
      ),
      Question(
        'dl-jump',
        r'$S(x)[n]=x[n-3]$. באיזה תדר הפאזה $\theta(f)$ קופצת לראשונה?',
        options: [r'$\frac16$', r'$\frac13$', r'$\frac14$', r'$\frac12$'],
        answer: 0,
        why: r'$-6\pi f=-\pi$ כאשר $f=\frac16$.',
      ),
      Question(
        'dl-new',
        'למערכת נכנס קוסינוס בתדר 0.1, ויצא סכום של תדרים 0.1 ו-0.2. מה בטוח?',
        options: ['המערכת לא LTI', 'המערכת לא סיבתית', 'המערכת לא יציבה', 'המערכת היא השהיה'],
        answer: 0,
        why: 'LTI משנה רק גובה ופאזה. תדר חדש אומר שהיא לא ליניארית או לא קבועה בזמן.',
      ),
    ],
    summary: r'השהיה לא משנה גובה, רק פאזה. פאזה שיוצאת מ-$(-\pi,\pi]$ מקבלת $2\pi$. תדר גדול מחצי מתקפל: מחסירים את השלם הקרוב ולוקחים ערך מוחלט.',
    formulas: [
      r'x[n-d]\ \to\ e^{-2\pi fdj}',
      r'\cos({-}2\pi fn+\varphi)=\cos(2\pi fn-\varphi)',
      r'H(f+1)=H(f)\qquad H({-}f)=\overline{H(f)}',
    ],
  ),
  Lesson(
    62,
    'ממוצע וקפיצת הפאזה',
    Weight.must,
    'הרצאה 23',
    goal: 'לכתוב תגובת תדר כמספר ממשי כפול סיבוב, ולדעת מתי הפאזה קופצת.',
    cover: Sig([0.5, 0.5, 0, 0]),
    cards: [
      LessonCard('ממוצע של שתי דגימות', [
        P(r'$S(x)[n]=\frac12x[n]+\frac12x[n-1]$. מכניסים אות שמורכב מקבוע ומרעש שקופץ:'),
        Stems([
          StemRow('x', Sig([3, 1, 3, 1, 3, 1, 3, 1]), Role.input),
          StemRow('S(x)', Sig([2, 2, 2, 2, 2, 2, 2, 2]), Role.output),
        ]),
        P('הקבוע 2 עבר, והרעש נעלם. עכשיו מראים את זה בתגובת התדר.'),
      ], mark: Mark.example),
      LessonCard('להוציא חצי מהסיבוב', [
        P(
          r'$H(f)=\frac12+\frac12e^{-2\pi fj}$. שני חצים, בזוויות $0$ ו-$-2\pi f$. האמצע ביניהן הוא $-\pi f$:',
        ),
        Steps([
          Step(
            r'מוציאים $e^{-\pi fj}$ מחוץ לסוגריים:',
            r'H(f)=e^{-\pi fj}\big(\tfrac12e^{\pi fj}+\tfrac12e^{-\pi fj}\big)',
          ),
          Step('בסוגריים נשאר קוסינוס, לפי אוילר ההפוכה:', r'H(f)=\cos(\pi f)\,e^{-\pi fj}'),
        ]),
        P('זה הטריק של הפרק: **מספר ממשי כפול סיבוב**. הוא מופיע בכל שאלת מסנן במבחן.'),
      ]),
      LessonCard('גובה ופאזה', [
        P(
          r'ב-$[0,\frac12]$ מתקיים $\cos(\pi f)\ge0$. לכן הגובה הוא הקוסינוס עצמו, והפאזה היא הסיבוב:',
        ),
        M(r'c(f)=\cos(\pi f)\qquad\theta(f)=-\pi f'),
        meanAmpGraph,
        meanArgGraph,
        P(
          r'תדר 0 עובר בשלמותו, ותדר $\frac12$ נמחק, ולכן אין לו פאזה. הנמוכים עוברים יותר מהגבוהים.',
        ),
      ], mark: Mark.solution),
      LessonCard('במחברת', [
        Shot('l23_mean', 'הרצאה 23, עמוד 1'),
        P(
          r'ההערות באפור הן חלק מהפתרון. צריך לכתוב **למה** מותר להוריד את הערך המוחלט: כי $\cos(\pi f)\ge0$ בכל הקטע.',
        ),
      ], mark: Mark.notebook),
      LessonCard('ומה אם הממשי שלילי?', [
        P(
          r'$\Delta=\{\underset{\uparrow}{1},1,1\}$. האמצע הוא הדגימה השנייה, ולכן מוציאים $e^{-2\pi fj}$:',
        ),
        M(r'H(f)=e^{-2\pi fj}\big(1+2\cos(2\pi f)\big)'),
        P(
          r'הסוגריים חיוביים עד $f=\frac13$, ומשם שליליים. הקו הדהוי: הסוגריים. הקו המלא: הגובה, שאף פעם לא שלילי.',
        ),
        Graph(
          [
            Trace(r'1+2\cos(2\pi f)', Role.system, _threeReal, faint: true),
            Trace('c(f)', Role.system, _threeAmp),
          ],
          x: _f,
          y: Ruler(-1, 3),
        ),
        P('הסימן שהלך לאיבוד עובר לפאזה.'),
      ], mark: Mark.example),
      LessonCard('הסימן עובר לפאזה', [
        P(r'אם $H(f)=r\,e^{\psi j}$ ו-$r$ ממשי, אז $c=|r|$ וגם:'),
        M(r'\theta=\begin{cases}\psi&r>0\\\psi\pm\pi&r<0\end{cases}'),
        P(
          r'בוחרים $+$ או $-$ כדי להישאר ב-$(-\pi,\pi]$. אצלנו $\psi=-2\pi f$, ומ-$f=\frac13$ מוסיפים $\pi$:',
        ),
        Graph([Trace(r'\theta(f)', Role.system, _threeArg)], x: _f, y: _whole),
      ], mark: Mark.theorem),
      LessonCard('שתי קפיצות שונות', [
        Grid(
          [
            ['', r'קפיצה של $\pi$', r'קפיצה של $2\pi$'],
            ['למה', 'הממשי החליף סימן', r'הזווית יצאה מהתחום'],
            ['הגובה שם', '0', 'לא מיוחד'],
            ['המשמעות', 'הגל מתהפך', 'רק כתיב'],
          ],
          flex: [2, 3, 3],
        ),
        P(r'בדיקה מהירה בשרטוט: בכל מקום שיש קפיצה של $\pi$, הגובה חייב לגעת ב-0.'),
      ], mark: Mark.tip),
    ],
    questions: [
      Question(
        'av-c',
        r'$S(x)[n]=\frac12x[n]+\frac12x[n-1]$. כמה זה $c\big(\frac14\big)$?',
        options: [r'$\frac{\sqrt2}2$', r'$\frac12$', '1', '0'],
        answer: 0,
        why: r'$c(f)=\cos(\pi f)$, ו-$\cos\frac\pi4=\frac{\sqrt2}2$.',
        traps: {3: r'זה $\cos(2\pi f)$. הוצאנו חצי מהזווית.'},
      ),
      Question(
        'av-theta',
        r'$S(x)[n]=\frac12x[n]+\frac12x[n-1]$. מהי $\theta\big(\frac13\big)$?',
        options: [r'$-\frac\pi3$', r'$-\frac{2\pi}3$', r'$\frac\pi3$', r'$\frac{2\pi}3$'],
        answer: 0,
        why: r'$\theta(f)=-\pi f$ בכל $[0,\frac12]$.',
        traps: {1: r'זו הפאזה של $x[n-1]$ לבדו.'},
      ),
      Question(
        'av-factor',
        r'למה שווה $1+e^{-6\pi fj}$?',
        options: [
          r'$2\cos(3\pi f)\,e^{-3\pi fj}$',
          r'$2\cos(6\pi f)\,e^{-3\pi fj}$',
          r'$2\cos(3\pi f)\,e^{-6\pi fj}$',
          r'$\cos(3\pi f)\,e^{-3\pi fj}$',
        ],
        answer: 0,
        why:
            r'חצי מ-$6\pi f$ הוא $3\pi f$. בסוגריים נשאר $e^{3\pi fj}+e^{-3\pi fj}=2\cos(3\pi f)$.',
        traps: {3: 'חסר 2 מאוילר ההפוכה.'},
      ),
      Question(
        'av-negative',
        r'$H(f)=r(f)\,e^{-2\pi fj}$ ו-$r(0.4)=-0.2$. מהי $\theta(0.4)$?',
        options: [r'$0.2\pi$', r'$-0.8\pi$', r'$0.8\pi$', r'$-0.2\pi$'],
        answer: 0,
        why: r'הסיבוב הוא $-0.8\pi$, והממשי שלילי, ולכן מוסיפים $\pi$.',
        traps: {1: r'זה נכון רק כש-$r$ חיובי.'},
      ),
      Question(
        'av-zero',
        r'$\Delta=\{\underset{\uparrow}{1},1,1\}$. איזה תדר ב-$[0,\frac12]$ נמחק?',
        options: [r'$\frac13$', r'$\frac12$', r'$\frac14$', r'$\frac16$'],
        answer: 0,
        why: r'$1+2\cos(2\pi f)=0$ כאשר $\cos(2\pi f)=-\frac12$, כלומר $f=\frac13$.',
        traps: {1: r'ב-$\frac12$ יוצא $1-1+1=1$.'},
      ),
      Question(
        'av-out',
        r'$S(x)[n]=\frac12x[n]+\frac12x[n-1]$ ו-$x[n]=4+\cos(\pi n)$. מה יוצא?',
        options: ['4', r'$4+\cos(\pi n)$', r'$2+\frac12\cos(\pi n)$', '5'],
        answer: 0,
        why: r'$c(0)=1$ משאיר את ה-4, ו-$c\big(\frac12\big)=0$ מוחק את הקוסינוס.',
      ),
    ],
    summary: r'מוציאים החוצה את הסיבוב של האמצע, ונשאר מספר ממשי. הערך המוחלט שלו הוא הגובה. כשהוא שלילי הפאזה קופצת ב-$\pi$.',
    formulas: [
      r'\tfrac12+\tfrac12e^{-2\pi fj}=\cos(\pi f)\,e^{-\pi fj}',
      r'\theta=\begin{cases}\psi&r>0\\\psi\pm\pi&r<0\end{cases}',
    ],
  ),
  Lesson(
    63,
    'הפרש וארבעת המסננים',
    Weight.must,
    'הרצאה 23',
    goal: 'לזהות מהגרף או מהמקדמים איזה סוג מסנן זה, ולנמק.',
    cover: Sig([0.5, -0.5, 0, 0]),
    cards: [
      LessonCard('חצי ומינוס חצי', [
        P(r'$S(x)[n]=\frac12x[n]-\frac12x[n-1]$'),
        Steps([
          Step(
            'אותו טריק, אבל עכשיו בסוגריים יש חיסור:',
            r'H(f)=e^{-\pi fj}\big(\tfrac12e^{\pi fj}-\tfrac12e^{-\pi fj}\big)',
          ),
          Step(r'חיסור נותן סינוס כפול $j$:', r'H(f)=j\sin(\pi f)\,e^{-\pi fj}'),
          Step(
            r'$j$ הוא סיבוב ברבע סיבוב, $e^{\frac\pi2j}$. מחברים מעריכים:',
            r'H(f)=\sin(\pi f)\,e^{\pi(\frac12-f)j}',
          ),
        ]),
        P(r'קל לשכוח את $j$, ואז כל הפאזה זזה ב-$\frac\pi2$.'),
      ]),
      LessonCard('גובה ופאזה', [
        P(r'ב-$[0,\frac12]$ מתקיים $\sin(\pi f)\ge0$, ולכן אין קפיצות:'),
        M(r'c(f)=\sin(\pi f)\qquad\theta(f)=\tfrac\pi2-\pi f'),
        Graph([Trace('c(f)', Role.system, _diffAmp)], x: _f, y: _unit),
        Graph([Trace(r'\theta(f)', Role.system, _diffArg)], x: _f, y: _half),
        P(r'קבוע נמחק, ולכן ב-$f=0$ אין פאזה. תדר $\frac12$ עובר בשלמותו. בדיוק הפוך מהממוצע.'),
      ], mark: Mark.solution),
      LessonCard('ארבעה סוגים', [
        P(
          'כך נראה מסנן אידאלי מכל סוג: מה שעובר נשאר בגובה 1, ומה שלא נמחק. בעברית Low-Pass הוא **מעביר נמוכים**, ו-High-Pass הוא **מעביר גבוהים**.',
        ),
        lowPassGraph,
        highPassGraph,
        bandPassGraph,
        bandStopGraph,
        P(
          r'התדר שבו עוברים ממצב למצב הוא **תדר הקיטעון** $f_c$. ל-Band-Pass ול-Band-Stop יש שניים.',
        ),
      ], mark: Mark.definition),
      LessonCard('לזהות בשלוש הצבות', [
        P(r'מחשבים את הגובה בקצוות ובאמצע:'),
        Grid(
          [
            ['סוג', r'$c(0)$', r'$c(\frac14)$', r'$c(\frac12)$'],
            ['Low-Pass', 'גבוה', '', 'נמוך'],
            ['High-Pass', 'נמוך', '', 'גבוה'],
            ['Band-Pass', 'נמוך', 'גבוה', 'נמוך'],
            ['Band-Stop', 'גבוה', 'נמוך', 'גבוה'],
          ],
          flex: [3, 2, 2, 2],
        ),
        P(
          r'הקצוות מיידיים מתוך $\Delta$: ב-0 סוכמים את הדגימות, וב-$\frac12$ סוכמים בסימנים מתחלפים.',
        ),
        P('במבחן ביקשו לנמק. משפט אחד עם שלושת הערכים האלה הוא נימוק מלא.'),
      ], mark: Mark.tip),
      LessonCard('לשנות את המסנן ביד', [
        P(r'$S(x)[n]=\frac12x[n]+b\,x[n-1]$. מזיזים את $b$ ממינוס לפלוס:'),
        Graph(
          [Trace('c(f)', Role.system, _mixAmp)],
          x: _f,
          y: _unit,
          knobs: [Knob('b', -0.5, 0.5, 0.5, step: 0.1)],
          say: _mixSay,
        ),
        P('מקדם אחד קובע מה המסנן שומע ומה הוא מוחק.'),
      ]),
      LessonCard('אידאלי מול אמיתי', [
        P(
          'מסנן FIR קצר לא חותך בבת אחת. הגובה יורד לאט, ולכן הוא מחליש גם תדרים שרצינו לשמור. ככל שיש יותר מקדמים, אפשר להתקרב יותר למסנן האידאלי.',
        ),
        P(
          'שימושים: Low-Pass מוריד רעש מהיר. High-Pass מוריד רכיב DC וזמזום נמוך. Band-Pass משאיר תחום אחד, כמו תחנת רדיו. Band-Stop מוחק הפרעה בתדר ידוע.',
        ),
      ]),
    ],
    questions: [
      Question(
        'ft-type',
        r'$c(0)=0$, $c\big(\frac14\big)=1$ ו-$c\big(\frac12\big)=0$. איזה מסנן זה?',
        options: ['Band-Pass', 'Band-Stop', 'Low-Pass', 'High-Pass'],
        answer: 0,
        why: 'רק תחום באמצע עובר. שני הקצוות נמחקים.',
      ),
      Question(
        'ft-high',
        'איזו תגובת הלם שייכת ל-High-Pass?',
        options: [
          r'$\{\underset{\uparrow}{1},-1\}$',
          r'$\{\underset{\uparrow}{1},1\}$',
          r'$\{\underset{\uparrow}{1},1,1\}$',
          r'$\{\underset{\uparrow}{1},0,-1\}$',
        ],
        answer: 0,
        why: r'$c(0)=|1-1|=0$ ו-$c\big(\frac12\big)=|1+1|=2$.',
        traps: {3: r'גם כאן $c(0)=0$, אבל $c\big(\frac12\big)=0$ ולכן זה Band-Pass.'},
      ),
      Question(
        'ft-theta',
        r'$S(x)[n]=\frac12x[n]-\frac12x[n-1]$. מהי $\theta\big(\frac14\big)$?',
        options: [r'$\frac\pi4$', r'$-\frac\pi4$', r'$\frac\pi2$', '0'],
        answer: 0,
        why: r'$\frac\pi2-\pi\cdot\frac14=\frac\pi4$.',
        traps: {1: r'שכחת את ה-$j$, שמוסיף $\frac\pi2$.'},
      ),
      Question(
        'ft-c',
        r'$S(x)[n]=\frac12x[n]-\frac12x[n-1]$. כמה זה $c\big(\frac16\big)$?',
        options: ['0.5', r'$\frac{\sqrt3}2$', '1', r'$\frac13$'],
        answer: 0,
        why: r'$\sin\frac\pi6=\frac12$.',
        traps: {1: r'זה $\cos\frac\pi6$, של הממוצע.'},
      ),
      Question(
        'ft-ends',
        r'$\Delta=\{\underset{\uparrow}{1},-3,2\}$. כמה זה $c\big(\frac12\big)$?',
        options: ['6', '0', '4', '2'],
        answer: 0,
        why: r'סימנים מתחלפים: $1+3+2=6$.',
        traps: {1: r'זה $c(0)$.'},
      ),
      Question(
        'ft-noise',
        'בהקלטה יש קול נמוך ורעש בתדר גבוה. איזה מסנן מנקה אותה?',
        options: ['Low-Pass', 'High-Pass', 'Band-Stop סביב הקול', 'השהיה'],
        answer: 0,
        why: 'מעבירים את הנמוכים ומוחקים את הגבוהים.',
      ),
    ],
    summary: r'חיבור נותן קוסינוס, חיסור נותן סינוס ועוד $\frac\pi2$ בפאזה. את סוג המסנן קוראים מהגובה ב-0, ב-$\frac14$ וב-$\frac12$.',
    formulas: [
      r'\tfrac12-\tfrac12e^{-2\pi fj}=\sin(\pi f)\,e^{\pi(\frac12-f)j}',
      r'j=e^{\frac\pi2j}',
    ],
  ),
  Lesson(
    64,
    'המסנן שחזר בשלושה מבחנים',
    Weight.must,
    'מבחנים 2025 ב, 2026 א, 2026 ב',
    goal: 'לפתור שאלת מסנן שלמה, 34 נקודות, מההתחלה ועד הנימוק.',
    exams: ['2025 מועד ב, שאלה 2', '2026 מועד א, שאלה 2', '2026 מועד ב, שאלה 3'],
    cover: Sig([0.5, 0, 0.5, 0, 0]),
    cards: [
      LessonCard('השאלה', [
        P('ב-2025 מועד ב וב-2026 מועד א הופיעה אותה שאלה, מילה במילה:'),
        M(r'S(x)[n]=\tfrac12x[n]+\tfrac12x[n-2]'),
        P('וב-2026 מועד ב רק הסימן התחלף:'),
        M(r'S(x)[n]=\tfrac12x[n]-\tfrac12x[n-2]'),
        P(r'**א.** (24 נק׳) לשרטט אמפליטודה ופאזה של תגובת התדר ב-$[0,\frac12]$.'),
        P('**ב.** (10 נק׳) איזה סוג מסנן זה? לנמק.'),
      ], mark: Mark.exam),
      LessonCard('פלוס: הגובה', [
        Steps([
          Step(r'$x[n-2]$ הופך ל-$e^{-4\pi fj}$:', r'H(f)=\tfrac12+\tfrac12e^{-4\pi fj}'),
          Step(r'חצי הסיבוב הוא $-2\pi f$. מוציאים אותו:', r'H(f)=\cos(2\pi f)\,e^{-2\pi fj}'),
          Step(
            r'ב-$[0,\frac12]$ הקוסינוס מחליף סימן, ולכן הערך המוחלט נשאר:',
            r'c(f)=|\cos(2\pi f)|',
          ),
        ]),
        Graph([Trace('c(f)', Role.system, plusAmp)], x: _f, y: _unit),
      ]),
      LessonCard('פלוס: הפאזה', [
        Steps([
          Step(
            r'עד $f=\frac14$ הקוסינוס חיובי, והפאזה היא הסיבוב:',
            r'\theta(f)=-2\pi f\qquad0\le f<\tfrac14',
          ),
          Step(
            r'מ-$f=\frac14$ הוא שלילי, ומוסיפים $\pi$:',
            r'\theta(f)=\pi-2\pi f\qquad\tfrac14<f\le\tfrac12',
          ),
          Step(r'ב-$f=\frac14$ עצמו $H=0$, ול-0 אין זווית. מסמנים שם שני עיגולים ריקים.'),
        ]),
        Graph([plusPhase], x: _f, y: _half),
        P(r'הקפיצה היא של $\pi$, מ-$-\frac\pi2$ ל-$\frac\pi2$, בדיוק במקום שבו הגובה נוגע ב-0.'),
      ]),
      LessonCard('פלוס: סוג המסנן', [
        P(
          r'$c(0)=1$, $c\big(\frac14\big)=0$ ו-$c\big(\frac12\big)=1$. נמוכים וגבוהים עוברים, והאמצע נמחק:',
        ),
        P(r'**Band-Stop**, סביב $f=\frac14$.'),
        P(
          r'**בדיקה בזמן:** ב-$f=\frac14$ שתי דגימות בהפרש 2 הן הפוכות, $x[n-2]=-x[n]$, ולכן הממוצע שלהן 0:',
        ),
        Stems([
          StemRow('x', Sig([1, 0, -1, 0, 1, 0, -1, 0]), Role.input),
          StemRow('S(x)', Sig([0, 0, 0, 0, 0, 0, 0, 0]), Role.output),
        ]),
      ], mark: Mark.solution),
      LessonCard('מינוס: הכול ביחד', [
        Steps([
          Step('מוציאים חצי סיבוב, ובסוגריים נשאר סינוס:', r'H(f)=j\sin(2\pi f)\,e^{-2\pi fj}'),
          Step(r'$j=e^{\frac\pi2j}$, ולכן', r'H(f)=\sin(2\pi f)\,e^{(\frac\pi2-2\pi f)j}'),
          Step(
            r'ב-$[0,\frac12]$ הסינוס לא שלילי. אין ערך מוחלט ואין קפיצה:',
            r'c(f)=\sin(2\pi f)\qquad\theta(f)=\tfrac\pi2-2\pi f',
          ),
        ]),
        Graph([Trace('c(f)', Role.system, minusAmp)], x: _f, y: _unit),
        Graph([minusPhase], x: _f, y: _half),
        P(
          r'$c(0)=0$, $c\big(\frac14\big)=1$, $c\big(\frac12\big)=0$. רק האמצע עובר: **Band-Pass**. בקצוות הגובה 0, ולכן אין שם פאזה.',
        ),
      ]),
      LessonCard('זה ליד זה', [
        Grid(
          [
            ['', r'$\frac12x[n]+\frac12x[n-2]$', r'$\frac12x[n]-\frac12x[n-2]$'],
            [r'$c$', r'$|\cos(2\pi f)|$', r'$\sin(2\pi f)$'],
            [r'$\theta$', r'$-2\pi f$, ומ-$\frac14$ עוד $\pi$', r'$\frac\pi2-2\pi f$'],
            ['סוג', 'Band-Stop', 'Band-Pass'],
          ],
          flex: [1, 3, 3],
        ),
        P(r'איפה מאבדים נקודות: שוכחים ערך מוחלט, שוכחים את הקפיצה, או שוכחים את $j$ במינוס.'),
      ], mark: Mark.tip),
      LessonCard('ואם ישנו את ה-2?', [
        P(r'$S(x)[n]=\frac12x[n]+\frac12x[n-d]$, ולכן $c(f)=|\cos(\pi fd)|$:'),
        Graph(
          [Trace('c(f)', Role.system, _comb)],
          x: _f,
          y: _unit,
          knobs: [Knob('d', 1, 6, 2)],
          say: _combSay,
        ),
        P(r'$d=1$ הוא Low-Pass, $d=2$ הוא Band-Stop, ומ-$d=3$ מתקבל מסרק. אותה דרך פותרת את כולם.'),
      ]),
    ],
    questions: [
      Question(
        'ex-amp',
        r'$S(x)[n]=\frac12x[n]+\frac12x[n-2]$. כמה זה $c\big(\frac13\big)$?',
        options: [r'$\frac12$', r'$-\frac12$', r'$\frac{\sqrt3}2$', '1'],
        answer: 0,
        why: r'$|\cos\frac{2\pi}3|=\frac12$.',
        traps: {1: 'שכחת את הערך המוחלט.'},
      ),
      Question(
        'ex-theta',
        r'$S(x)[n]=\frac12x[n]+\frac12x[n-2]$. מהי $\theta\big(\frac38\big)$?',
        options: [r'$\frac\pi4$', r'$-\frac{3\pi}4$', r'$\frac{3\pi}4$', r'$-\frac\pi4$'],
        answer: 0,
        why: r'אחרי $\frac14$ הפאזה היא $\pi-2\pi f$, וזה $\pi-\frac{3\pi}4$.',
        traps: {1: r'שכחת להוסיף $\pi$ אחרי $f=\frac14$.'},
      ),
      Question(
        'ex-plus',
        r'איזה סוג מסנן הוא $S(x)[n]=\frac12x[n]+\frac12x[n-2]$?',
        options: ['Band-Stop', 'Band-Pass', 'Low-Pass', 'High-Pass'],
        answer: 0,
        why: r'$c$ היא 1 בקצוות ו-0 ב-$f=\frac14$.',
        traps: {2: r'זה $\frac12x[n]+\frac12x[n-1]$.'},
      ),
      Question(
        'ex-minus',
        r'איזה סוג מסנן הוא $S(x)[n]=\frac12x[n]-\frac12x[n-2]$?',
        options: ['Band-Pass', 'Band-Stop', 'High-Pass', 'Low-Pass'],
        answer: 0,
        why: r'$c(f)=\sin(2\pi f)$: 0 בקצוות ו-1 ב-$f=\frac14$.',
        traps: {2: r'זה $\frac12x[n]-\frac12x[n-1]$.'},
      ),
      Question(
        'ex-minus-theta',
        r'$S(x)[n]=\frac12x[n]-\frac12x[n-2]$. מהי $\theta\big(\frac18\big)$?',
        options: [r'$\frac\pi4$', r'$-\frac\pi4$', r'$\frac\pi2$', r'$\frac{3\pi}8$'],
        answer: 0,
        why: r'$\frac\pi2-2\pi\cdot\frac18=\frac\pi4$.',
        traps: {1: r'שכחת את ה-$j$.'},
      ),
      Question(
        'ex-out',
        r'$S(x)[n]=\frac12x[n]+\frac12x[n-2]$ ו-$x[n]=3+\cos\frac{\pi n}2$. מה יוצא?',
        options: ['3', r'$3+\cos\frac{\pi n}2$', r'$\cos\frac{\pi n}2$', r'$\frac32$'],
        answer: 0,
        why: r'$\cos\frac{\pi n}2$ הוא בתדר $\frac14$, ולכן הוא נמחק. הקבוע עובר.',
      ),
      Question(
        'ex-four',
        r'$S(x)[n]=\frac12x[n]+\frac12x[n-4]$. מה התדר הראשון שנמחק?',
        options: [r'$\frac18$', r'$\frac14$', r'$\frac12$', r'$\frac1{16}$'],
        answer: 0,
        why: r'$c(f)=|\cos(4\pi f)|$, והאפס הראשון ב-$4\pi f=\frac\pi2$.',
      ),
    ],
    summary: r'פלוס: $|\cos(2\pi f)|$, קפיצה ב-$\frac14$, Band-Stop. מינוס: $\sin(2\pi f)$, בלי קפיצה, Band-Pass. הדרך: חצי סיבוב החוצה, סימן, שרטוט, שלוש הצבות.',
    formulas: [
      r'\tfrac12+\tfrac12e^{-4\pi fj}=\cos(2\pi f)\,e^{-2\pi fj}',
      r'\tfrac12-\tfrac12e^{-4\pi fj}=\sin(2\pi f)\,e^{(\frac\pi2-2\pi f)j}',
    ],
  ),
  Lesson(
    65,
    'ממוצע נע ומעבר בין הצגות',
    Weight.must,
    'הרצאה 23, מבחנים 2024 ב, 2025 א',
    goal: 'לחשב תגובת תדר של ממוצע נע ושל חיבורים, ולחזור ממנה לתגובת ההלם.',
    exams: ['2024 מועד ב, שאלה 2', '2025 מועד א, שאלה 3'],
    cover: Sig([0.33, 0.33, 0.33, 0, 0]),
    cards: [
      LessonCard('ממוצע של שלוש דגימות', [
        P(r'$\Delta=\{\underset{\uparrow}{\frac13},\frac13,\frac13\}$, ולכן $H(f)$ היא טור הנדסי:'),
        Steps([
          Step(
            r'עבור $0<f\le\frac12$:',
            r'H(f)=\tfrac13\sum_{k=0}^2e^{-2\pi fkj}=\tfrac13\cdot\frac{1-e^{-6\pi fj}}{1-e^{-2\pi fj}}',
          ),
          Step(
            'מוציאים חצי סיבוב מהמונה ומהמכנה:',
            r'H(f)=\tfrac13\cdot\frac{\sin(3\pi f)}{\sin(\pi f)}\,e^{-2\pi fj}',
          ),
          Step(r'ב-$f=0$ המכנה 0, ומחשבים ישר: $H(0)=\frac13\cdot3=1$.'),
        ]),
        Graph(
          [Trace('c(f)', Role.system, _thirdAmp)],
          x: Ruler(0, 0.5, step: 1 / 6, frac: true, name: 'f'),
          y: Ruler(0, 1, step: 1 / 3, frac: true),
        ),
      ], mark: Mark.example),
      LessonCard('תיקון קטן לגרף', [
        Shot('l23_three', 'הרצאה 23, עמוד 3'),
        P(r'במחברת הגרף חוזר ל-0 ב-$f=\frac12$. בפועל'),
        M(r'c\big(\tfrac12\big)=|\tfrac13-\tfrac13+\tfrac13|=\tfrac13'),
        P(r'והפאזה: עד $f=\frac13$ היא $-2\pi f$. משם $\sin(3\pi f)$ שלילי, והיא $\pi-2\pi f$.'),
      ], mark: Mark.fix),
      LessonCard('ממוצע נע', [
        P(r'אותו חישוב ל-$N$ דגימות:'),
        M(r'H(f)=\frac1N\cdot\frac{\sin(\pi fN)}{\sin(\pi f)}\,e^{-(N-1)\pi fj}'),
        movingGraph,
        P(
          r'זה Low-Pass. תדר הקיטעון הוא האפס הראשון, $f_c=\frac1N$. ממוצע ארוך יותר חותך נמוך יותר.',
        ),
      ], mark: Mark.definition),
      LessonCard('חיבורים בתדר', [
        P('בתדר, חיבור בטור הוא פשוט כפל:'),
        M(r'H_{S+T}(f)=H_S(f)+H_T(f)'),
        M(r'H_{T\circ S}(f)=H_T(f)\cdot H_S(f)'),
        P('הקונבולוציה של תגובות ההלם הפכה לכפל. גבהים מוכפלים, ופאזות מתחברות.'),
        P(r'דוגמה: הממוצע $\frac12,\frac12$, מחובר לעצמו $N$ פעמים בטור:'),
        Graph(
          [Trace(r'\cos^N(\pi f)', Role.system, _power)],
          x: _f,
          y: _unit,
          knobs: [Knob('N', 1, 8, 4)],
          say: _powerSay,
        ),
        P(r'הפאזה של כל אחד היא $-\pi f$, ולכן של כולם יחד $-N\pi f$, מקופלת ל-$(-\pi,\pi]$.'),
      ], mark: Mark.theorem),
      LessonCard('חזרה לתגובת ההלם', [
        P(r'2025 מועד א, שאלה 3: $H_S(f)=1-j\sin(2\pi f)$. למצוא את $\Delta$.'),
        Steps([
          Step('אוילר ההפוכה:', r'j\sin(2\pi f)=\tfrac12e^{2\pi fj}-\tfrac12e^{-2\pi fj}'),
          Step('מציבים:', r'H_S(f)=1-\tfrac12e^{2\pi fj}+\tfrac12e^{-2\pi fj}'),
          Step(r'המקדם של $e^{-2\pi fkj}$ הוא $\Delta[k]$. $e^{2\pi fj}$ שייך ל-$k=-1$:'),
        ]),
        M(r'\Delta=\{-\tfrac12,\underset{\uparrow}{1},\tfrac12\}'),
        P(r'זה עונה גם על סעיף א: $\Delta$ ממשית. וגם על ד: היא לא סיבתית, כי $\Delta[-1]\ne0$.'),
      ], mark: Mark.exam),
      LessonCard('הסימון אומגה', [
        P(r'ב-2024 מועד ב כתבו $\omega$ במקום $2\pi f$, בטווח $(-\pi,\pi]$. נתון'),
        M(r'\Delta=\{\underset{\uparrow}{\tfrac12},1,\tfrac12\}'),
        Steps([
          Step(
            r'מוציאים את האמצע, $e^{-\omega j}$:',
            r'H(\omega)=e^{-\omega j}\big(\tfrac12e^{\omega j}+1+\tfrac12e^{-\omega j}\big)',
          ),
          Step('ובסוגריים קוסינוס:', r'H(\omega)=(1+\cos\omega)\,e^{-\omega j}'),
          Step(
            r'$1+\cos\omega\ge0$ תמיד, ולכן אין קפיצות:',
            r'c(\omega)=1+\cos\omega\qquad\theta(\omega)=-\omega',
          ),
        ]),
        Graph(
          [Trace(r'c(\omega)', Role.system, omegaAmp)],
          x: Ruler(-1, 1, step: 0.5, name: 'ω/π'),
          y: Ruler(0, 2),
        ),
        Graph(
          [Trace(r'\theta(\omega)', Role.system, omegaArg, holes: omegaHoles)],
          x: Ruler(-1, 1, step: 0.5, name: 'ω/π'),
          y: _whole,
        ),
      ], mark: Mark.exam),
      LessonCard('סעיף ה: מי נתן הלם?', [
        P(
          r'באותה מערכת ידוע ש-$S(x)=\delta$. למצוא את $\mathcal F_x\big(\frac\pi4\big)$. כאן $\mathcal F_x$ היא אותו סכום כמו $H$, על האות $x$.',
        ),
        Steps([
          Step(
            r'$\Delta*x=\delta$, ובתדר זה כפל. להלם יש 1 בכל תדר:',
            r'H(\omega)\cdot\mathcal F_x(\omega)=1',
          ),
          Step(
            'מחלקים ומציבים:',
            r'\frac{e^{\frac\pi4j}}{1+\frac{\sqrt2}2}=(2-\sqrt2)\,e^{\frac\pi4j}',
          ),
          Step(
            r'$e^{\frac\pi4j}=\frac{\sqrt2}2(1+j)$, ולכן',
            r'\mathcal F_x\big(\tfrac\pi4\big)=(\sqrt2-1)+(\sqrt2-1)j',
          ),
        ]),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'ma-cut',
        r'מערכת מחזירה את הממוצע $\frac15(x[n]+\dots+x[n-4])$. מה התדר הראשון שנמחק?',
        options: [r'$\frac15$', r'$\frac14$', r'$\frac1{10}$', r'$\frac12$'],
        answer: 0,
        why: r'ממוצע של $N=5$ דגימות, ו-$f_c=\frac1N$.',
        traps: {1: r'סופרים דגימות, לא השהיות: מ-0 עד 4 יש חמש.'},
      ),
      Question(
        'ma-half',
        r'$\Delta=\{\underset{\uparrow}{\frac13},\frac13,\frac13\}$. כמה זה $c\big(\frac12\big)$?',
        options: [r'$\frac13$', '0', '1', r'$\frac23$'],
        answer: 0,
        why: r'סימנים מתחלפים: $\frac13-\frac13+\frac13$.',
        traps: {1: r'האפס הוא ב-$f=\frac13$, לא בקצה.'},
      ),
      Question(
        'ma-series',
        r'בתדר מסוים $H_S(f)=2j$ ו-$H_T(f)=1-j$. מהי תגובת התדר של חיבור בטור?',
        options: [r'$2+2j$', r'$1+j$', r'$2-2j$', r'$-2+2j$'],
        answer: 0,
        why: r'$2j(1-j)=2j-2j^2=2+2j$.',
        traps: {1: 'זה חיבור במקביל.', 3: r'$-2j^2=+2$.'},
      ),
      Question(
        'ma-delta',
        r'$H(f)=2+e^{-2\pi fj}-e^{-6\pi fj}$. מהי $\Delta$?',
        options: [
          r'$\{\underset{\uparrow}{2},1,0,-1\}$',
          r'$\{\underset{\uparrow}{2},1,-1\}$',
          r'$\{-1,0,1,\underset{\uparrow}{2}\}$',
          r'$\{\underset{\uparrow}{2},0,1,-1\}$',
        ],
        answer: 0,
        why: r'$e^{-6\pi fj}=e^{-2\pi f\cdot3j}$, ולכן $-1$ במקום 3. במקום 2 יש 0.',
        traps: {1: r'$6\pi f$ שייך ל-$k=3$, לא ל-2.'},
      ),
      Question(
        'ma-cos',
        r'$H(f)=\cos(2\pi f)$. מהי $\Delta$?',
        options: [
          r'$\{\frac12,\underset{\uparrow}{0},\frac12\}$',
          r'$\{\underset{\uparrow}{\frac12},\frac12\}$',
          r'$\{\underset{\uparrow}{\frac12},0,\frac12\}$',
          r'$\{\underset{\uparrow}{0},1\}$',
        ],
        answer: 0,
        why: r'$\cos(2\pi f)=\frac12e^{2\pi fj}+\frac12e^{-2\pi fj}$, כלומר $k=-1$ ו-$k=1$.',
        traps: {2: r'זה $\cos(2\pi f)\,e^{-2\pi fj}$, מוזז בדגימה אחת.'},
      ),
      Question(
        'ma-inverse',
        r'$S(x)=\delta$, ובתדר מסוים $H_S(f)=2j$. כמה שווה שם $\mathcal F_x(f)=\sum_nx[n]\,e^{-2\pi fnj}$?',
        options: [r'$-\frac j2$', r'$\frac j2$', r'$-2j$', r'$\frac12$'],
        answer: 0,
        why: r'$\frac1{2j}=\frac{-j}2$.',
        traps: {1: r'$\frac1j=-j$.'},
      ),
      Question(
        'ma-omega',
        r'$\Delta=\{\underset{\uparrow}{\frac12},1,\frac12\}$. כמה זה $c$ ב-$\omega=\frac\pi2$?',
        options: ['1', '2', '0', r'$\frac12$'],
        answer: 0,
        why: r'$1+\cos\frac\pi2=1$.',
      ),
    ],
    summary: r'ממוצע נע של $N$ הוא Low-Pass עם אפס ראשון ב-$\frac1N$. בתדר חיבור בטור הוא כפל. כדי לחזור ל-$\Delta$ כותבים את $H$ כסכום מעריכיות וקוראים מקדמים.',
    formulas: [
      r'H(f)=\frac1N\cdot\frac{\sin(\pi fN)}{\sin(\pi f)}\,e^{-(N-1)\pi fj}',
      r'H_{T\circ S}=H_T\cdot H_S\qquad H_{S+T}=H_S+H_T',
      r'\omega=2\pi f',
    ],
  ),
]);
