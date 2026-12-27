import 'dart:math';

import '../dsp.dart';
import '../model.dart';

const _x1 = Sig([1, 2, -4, -6, 1, 4, 0, 2]);
const _x2 = Sig([1, 3, -3, -4, 0, 2, 0, 1]);

String _n(num v, [int digits = 2]) => short(v, digits).replaceAll('\u2212', '-');

double _dot(double a, double b, double c, double d) => a * c + b * d;
String _angleSay(List<double> k) {
  final long = sqrt(_dot(k[0], k[1], k[0], k[1]));
  if (long == 0) return r'לאות שכולו אפסים אין כיוון, ולכן אין זווית.';
  final cosine = _dot(k[0], k[1], 3, 1) / (long * sqrt(10));
  final deg = acos(cosine.clamp(-1, 1)) * 180 / pi;
  return '\$\\cos\\theta=${_n(cosine)}\$, זווית של ${deg.round()} מעלות.';
}

/// The dotted line the notebook draws through the tops of the samples.
double _through(Sig x, double t) {
  if (t < x.start || t > x.end) return double.nan;
  final n = t.floor();
  return x[n] + (t - n) * (x[n + 1] - x[n]).toDouble();
}

const _w = Sig([2, -1, 1, 2, 2, -2, -2, 1]);
double _mixed(double n, List<double> k) =>
    n < 0 || n > 7 ? double.nan : k[0] * _x1[n.round()] + k[1] * _w[n.round()];
String _mixedSay(List<double> k) {
  final x = Sig([for (var n = 0; n < 8; n++) _mixed(n * 1.0, k)]);
  final e = xcorr(x, x)[0];
  if (e == 0) return r'$x_2$ כולו אפסים, ולכן $\rho$ לא מוגדר.';
  return '\$\\rho(x_1,x_2)=${_n(xcorr(_x1, x)[0] / sqrt(78 * e))}\$';
}

double _windows(double n, List<double> k) =>
    max(0, min(k[1] + k[0], n + k[0]) - max(-k[0], n - k[0]) + 1).toDouble();
String _windowsSay(List<double> k) {
  final [half, more] = [for (final v in k) v.round()];
  return 'מ-\$n=${-2 * half}\$ עד \$n=${more + 2 * half}\$, ובגובה ${2 * half + 1} ${more == 0 ? r'רק ב-$n=0$.' : 'מ-0 עד $more.'}';
}

/// An echo of {0,1,2,3,4}, half as strong and 9 samples late, with noise.
const _ramp = Sig([0, 1, 2, 3, 4]);
const _noise = Sig([
  .6, -.8, .3, .9, -.5, -.2, .7, -.9, .4, -.3, .8, -.6, //
  .1, .5, -.7, .9, -.4, .2, -1, .6, .3, -.5, .8, -.2,
]);
double _echo(double n, List<double> k) => 0.5 * _ramp[n.round() - 9] + k[0] * _noise[n.round()];
double _found(double n, List<double> k) =>
    [for (var i = 1; i < 5; i++) i * _echo(n + i, k)].reduce((a, b) => a + b);
String _foundSay(List<double> k) {
  final all = [for (var n = 0; n < 20; n++) _found(n * 1.0, k)];
  final best = all.reduce(max);
  return 'השיא ב-\$n=${all.indexOf(best)}\$, וגובהו \$${_n(best, 1)}\$.';
}

const _long = Sig([3, 3, 2, 4, 1, 3, 8, 4, 0, 3, 8, 0, 7, 7, 7, 1, 2, 2]);
const _short = Sig([3, 7, 5]);
double _overlay(double t, List<double> k) =>
    _through(_short, t - k[0]) * xcorr(_long, _short)[k[0].round()] / 83;
String _overlaySay(List<double> k) {
  final n = k[0].round(), raw = xcorr(_long, _short)[n];
  final piece = [for (var i = 0; i < 3; i++) _long[n + i]];
  final e = piece.map((v) => v * v).reduce((a, b) => a + b);
  return '\$\\{${piece.join(',')}\\}\$: בלי נרמול $raw, עם נרמול \$${_n(raw / sqrt(e * 83), 3)}\$.';
}

/// Yearly means of the sunspot number, 1770 to 1869.
const _spots = Sig([
  101, 82, 66, 35, 31, 7, 20, 92, 154, 126, 85, 68, 38, 23, 10, 24, 83, 132, 131, 118, //
  90, 67, 60, 47, 41, 21, 16, 6, 4, 7, 14, 34, 45, 43, 48, 42, 28, 10, 8, 2, //
  0, 1, 5, 12, 14, 35, 46, 41, 30, 24, 16, 7, 4, 2, 8, 17, 36, 50, 64, 67, //
  71, 48, 28, 8, 13, 57, 122, 138, 103, 86, 65, 37, 24, 11, 15, 40, 62, 98, 125, 96, //
  67, 64, 54, 39, 21, 7, 4, 23, 55, 94, 96, 77, 59, 44, 47, 30, 16, 7, 38, 74, //
], 1770);
double _year(double t, List<double> _) => _through(_spots, t);
double _spotsAuto(double n, List<double> _) =>
    [for (var t = 1770; t < 1870; t++) _spots[t] * _spots[t - n.round()]].reduce((a, b) => a + b) /
    359677;

const ch05 = Chapter('ה', 'מתאם', [
  Lesson(
    23,
    'זווית בין אותות',
    Weight.background,
    'הרצאה 6',
    goal: 'לתת מספר אחד לשאלה עד כמה שני אותות דומים.',
    cover: _x2,
    cards: [
      LessonCard('דומים, אבל כמה?', [
        P(
          'שני האותות האלה לא זהים, ובכל זאת רואים מיד שהם דומים: עולים, יורדים וחוזרים באותם מקומות.',
        ),
        Stems([StemRow('x_1', _x1, Role.input), StemRow('x_2', _x2, Role.system)]),
        P(
          '**מתאם**, ובלועזית קורלציה, הוא המדד שאומר עד כמה. בפרק הזה בונים אותו, ומוצאים איתו הד שנקבר ברעש.',
        ),
        Shot(
          'l06_similar',
          'הרצאה 6, עמוד 3',
          caption:
              r'כאן $x_1[3]=-5$ ו-$x_1[5]=5$. החישוב בהרצאה 7, וגם באפליקציה, הוא עם $-6$ ו-$4$',
        ),
      ]),
      LessonCard('אות הוא חץ', [
        P(
          r'אות שחי בקטע $[0,N-1]$ הוא רשימה של $N$ מספרים. רשימה כזו היא גם וקטור במרחב $\mathbb R^N$.',
        ),
        P(
          'כשיש רק שתי דגימות אפשר ממש לצייר: הדגימה הראשונה היא הצעד ימינה, השנייה היא הצעד למעלה.',
        ),
        Plane(
          dots: [
            Dot(3, 1, r'\{\underset{\uparrow}{3},1\}', Role.system),
            Dot(1, 2, r'\{\underset{\uparrow}{1},2\}'),
          ],
          size: 4,
          axes: ('x[0]', 'x[1]'),
        ),
        P('עם 8 דגימות אי אפשר לצייר, אבל כל החישובים נשארים אותם חישובים.'),
      ]),
      LessonCard('מכפלה פנימית ואורך', [
        P('כופלים דגימה מול דגימה וסוכמים:'),
        M(r'\langle x_1,x_2\rangle=\sum_{k=0}^{N-1}x_1[k]\,x_2[k]'),
        P('האורך של אות הוא השורש של המכפלה הפנימית שלו עם עצמו:'),
        M(r'\|x\|=\sqrt{\langle x,x\rangle}=\sqrt{\sum_{k=0}^{N-1}x[k]^2}'),
        P(
          r'בתוך השורש יושבת האנרגיה מפרק ג. למשל, האורך של $\{\underset{\uparrow}{3},4\}$ הוא $\sqrt{9+16}=5$.',
        ),
      ], mark: Mark.definition),
      LessonCard('קוסינוס הזווית', [
        M(r'\cos\theta=\frac{\langle x_1,x_2\rangle}{\|x_1\|\,\|x_2\|}'),
        P('ככל שהזווית קטנה יותר, הקוסינוס קרוב יותר ל-1 והאותות דומים יותר.'),
        Grid(
          [
            [r'$\cos\theta$', 'מה זה אומר'],
            [r'$1$', 'אותו כיוון בדיוק: האחד הוא כפולה חיובית של השני'],
            [r'$0$', 'מאונכים: אין שום דמיון'],
            [r'$-1$', 'כיוונים הפוכים: כפולה שלילית'],
          ],
          flex: [1, 3],
        ),
        P('חילקנו באורכים, ולכן אות חזק ואות חלש נשפטים רק לפי הצורה.'),
      ], mark: Mark.definition),
      LessonCard('לגרור ולראות', [
        P(r'גוררים את הקצה של $\vec u$, ו-$\vec v$ נשאר במקום.'),
        Plane(
          moving: _arrows,
          size: 5,
          knobs: [Knob('u_0', -5, 5, 1, step: 0.5), Knob('u_1', -5, 5, 3, step: 0.5)],
          drag: true,
          axes: ('x[0]', 'x[1]'),
          say: _angleSay,
        ),
        P(
          r'שווה לנסות: להאריך את $\vec u$ בלי לשנות כיוון, למצוא זווית של 90 מעלות, ולהפוך את $\vec u$ לצד השני.',
        ),
      ]),
      LessonCard('זווית היא לא מרחק', [
        P(
          r'$\{\underset{\uparrow}{1},1\}$ ו-$\{\underset{\uparrow}{10},10\}$ רחוקים זה מזה, אבל הזווית ביניהם 0. $\{\underset{\uparrow}{1},1\}$ ו-$\{\underset{\uparrow}{1},0\}$ קרובים, והזווית ביניהם 45 מעלות.',
        ),
        P('זה דומה לדמיון משולשים בגאומטריה: שתי צורות דומות אם האחת היא הגדלה של השנייה.'),
      ]),
      LessonCard('כפל במספר שלילי', [
        P('בהרצאה 6 כתוב שהקוסינוס לא משתנה כשכופלים את הווקטורים בסקלרים כלשהם.'),
        P('זה נכון לסקלרים **חיוביים**. מספר שלילי הופך את החץ, ואז הקוסינוס מחליף סימן:'),
        M(r'\frac{\langle -2x_1,\,x_2\rangle}{\|{-}2x_1\|\,\|x_2\|}=-\cos\theta'),
        P('הגודל נשאר אותו גודל, כי ה-2 מצטמצם עם האורך.'),
      ], mark: Mark.fix),
      LessonCard('דוגמה עם שלוש דגימות', [
        P('מה הזווית בין שני האותות?'),
        M(r'x_1=\{\underset{\uparrow}{1},2,2\}\qquad x_2=\{\underset{\uparrow}{2},0,1\}'),
        Steps([
          Step('מכפלה פנימית:', r'1\cdot2+2\cdot0+2\cdot1=4'),
          Step('האורכים:', r'\sqrt{1+4+4}=3\qquad \sqrt{4+0+1}=\sqrt5'),
          Step('הקוסינוס:', r'\cos\theta=\frac{4}{3\sqrt5}\approx0.596'),
          Step(r'במחשבון, $\cos^{-1}(0.596)$ הוא בערך 53 מעלות. דומים קצת, לא יותר.'),
        ]),
      ], mark: Mark.example),
    ],
    questions: [
      Question(
        'corr-inner',
        r'מה המכפלה הפנימית של שני האותות?',
        given: [M(r'x_1=\{\underset{\uparrow}{1},-2,3\}\qquad x_2=\{\underset{\uparrow}{2},1,1\}')],
        options: [r'$3$', r'$7$', r'$8$', r'$-3$'],
        answer: 0,
        why: r'$1\cdot2-2\cdot1+3\cdot1=3$.',
        traps: {
          1: 'הסימן של הדגימה השנייה נעלם.',
          2: 'זו מכפלת הסכומים. כאן כופלים כל דגימה רק בדגימה שמולה.',
        },
      ),
      Question(
        'corr-norm',
        r'מה האורך של $\{\underset{\uparrow}{1},2,2,4\}$?',
        options: [r'$5$', r'$25$', r'$9$', r'$3$'],
        answer: 0,
        why: r'$\sqrt{1+4+4+16}=5$.',
        traps: {1: 'זו האנרגיה. האורך הוא השורש שלה.', 2: 'זה סכום הדגימות.'},
      ),
      Question(
        'corr-cos',
        r'מה $\cos\theta$ בין $\{\underset{\uparrow}{1},1\}$ ל-$\{\underset{\uparrow}{1},0\}$?',
        options: [r'$\frac{1}{\sqrt2}$', r'$\frac12$', r'$1$', r'$\sqrt2$'],
        answer: 0,
        why: r'המכפלה הפנימית 1, האורכים $\sqrt2$ ו-1. זו זווית של 45 מעלות.',
        traps: {1: 'כאן צריך לחלק באורך, לא באנרגיה.', 3: 'קוסינוס לא יכול לעבור את 1.'},
      ),
      Question(
        'corr-scale',
        r'$\cos\theta$ בין $x_1$ ל-$x_2$ הוא $0.6$. מה הוא בין $-2x_1$ ל-$5x_2$?',
        options: [r'$-0.6$', r'$0.6$', r'$-6$', r'$-0.24$'],
        answer: 0,
        why:
            'הגדלים 2 ו-5 מצטמצמים עם האורכים. המינוס הופך את הכיוון של אחד מהם, ולכן הסימן מתחלף.',
        traps: {1: 'זה היה נכון לו שני המספרים היו חיוביים.', 2: 'שכחנו לחלק באורכים החדשים.'},
      ),
      Question(
        'corr-perp',
        r'איזה אות מאונך ל-$\{\underset{\uparrow}{1},2,-1\}$?',
        options: [
          r'$\{\underset{\uparrow}{1},0,1\}$',
          r'$\{\underset{\uparrow}{1},1,1\}$',
          r'$\{\underset{\uparrow}{-1},-2,1\}$',
          r'$\{\underset{\uparrow}{2},4,-2\}$',
        ],
        answer: 0,
        why: r'$1\cdot1+2\cdot0-1\cdot1=0$. מכפלה פנימית 0 פירושה 90 מעלות.',
        traps: {2: r'זה האות עצמו כפול $-1$: כיוון הפוך, לא מאונך.', 3: 'זה האות עצמו כפול 2.'},
      ),
      Question(
        'corr-far',
        r'מה אפשר לומר על $\{\underset{\uparrow}{1},1\}$ ו-$\{\underset{\uparrow}{10},10\}$?',
        options: [
          'הקוסינוס הוא 1, למרות המרחק ביניהם',
          'הקוסינוס קרוב ל-0, כי הם רחוקים',
          r'הקוסינוס הוא $\frac{1}{10}$, היחס ביניהם',
        ],
        answer: 0,
        why: 'האחד הוא פי 10 מהשני, ולכן שניהם באותו כיוון. הזווית לא מתייחסת לגודל.',
      ),
    ],
    summary: 'אות סופי הוא וקטור. כופלים דגימה מול דגימה, סוכמים ומחלקים באורכים: יוצא קוסינוס של זווית, מ-1 (אותה צורה) דרך 0 ועד מינוס 1.',
    formulas: [
      r'\langle x_1,x_2\rangle=\sum_kx_1[k]\,x_2[k]',
      r'\cos\theta=\frac{\langle x_1,x_2\rangle}{\|x_1\|\,\|x_2\|}',
    ],
  ),
  Lesson(
    24,
    'מתאם מנורמל',
    Weight.background,
    'הרצאה 7',
    goal: 'לחשב את מקדם המתאם של שני אותות, ולדעת מה אומר כל ערך שלו.',
    cover: _x1,
    cards: [
      LessonCard('אותו קוסינוס, שם חדש', [
        P('האותות לא חייבים להיות סופיים או להתחיל ב-0. מספיק שהאנרגיה שלהם סופית:'),
        M(
          r'\rho(x_1,x_2)=\frac{\sum_{k=-\infty}^{\infty}x_1[k]\,x_2[k]}{\sqrt{E_{x_1}}\,\sqrt{E_{x_2}}}',
        ),
        P(
          r'זהו **מקדם המתאם המנורמל** של שני אותות ממשיים. למעלה המכפלה הפנימית, למטה שני האורכים.',
        ),
        Shot('l07_rho', 'הרצאה 7, עמוד 1'),
      ], mark: Mark.definition),
      LessonCard('הדוגמה מההרצאה', [
        P('עד כמה דומים שני האותות מתחילת הפרק?'),
        M(r'x_1=\{\underset{\uparrow}{1},2,-4,-6,1,4,0,2\}'),
        M(r'x_2=\{\underset{\uparrow}{1},3,-3,-4,0,2,0,1\}'),
        Steps([
          Step('מתחילים מהאנרגיות:', r'E_{x_1}=1+4+16+36+1+16+0+4=78'),
          Step('וגם:', r'E_{x_2}=1+9+9+16+0+4+0+1=40'),
          Step('המכפלה הפנימית. מינוס כפול מינוס הוא פלוס:', r'1+6+12+24+0+8+0+2=53'),
          Step('מחלקים:', r'\rho(x_1,x_2)=\frac{53}{\sqrt{78}\,\sqrt{40}}\approx0.9488'),
          Step('קרוב מאוד ל-1. העין צדקה.'),
        ]),
        Shot('l07_example', 'הרצאה 7, עמוד 1'),
      ], mark: Mark.example),
      LessonCard('מה משנה את המתאם', [
        P(r'$x_2$ הוא $x_1$ כפול $c$, ועוד "לכלוך" בעוצמה $r$. הקו הדהוי הוא $x_1$.'),
        Graph(
          [
            Trace('x_1', Role.input, _firstLine, faint: true),
            Trace('x_2', Role.system, _mixed, every: everyOne),
          ],
          x: Ruler(0, 7, name: 'n'),
          y: Ruler(-8, 8, step: 2),
          knobs: [Knob('c', -1, 1, 0.5, step: 0.25), Knob('r', 0, 1, 0, step: 0.25)],
          say: _mixedSay,
        ),
        P(r'כל עוד $r=0$, הערך של $c$ לא משנה כלום חוץ מהסימן. רק הלכלוך מרחיק מ-1.'),
      ]),
      LessonCard('למה זה אף פעם לא עובר את 1', [
        P('לכל שני וקטורים, ובכל מכפלה פנימית, מתקיים אי-שוויון קושי-שוורץ:'),
        M(r'|\langle a,b\rangle|\le\|a\|\,\|b\|'),
        P('מחלקים בשני האורכים, ולכן תמיד:'),
        M(r'-1\le\rho(x_1,x_2)\le1'),
        P('זו גם בדיקה: אם יצא 1.2, יש טעות באנרגיה או בסימן.'),
      ], mark: Mark.theorem),
      LessonCard('מתי יוצא בדיוק 1', [
        P('במחברת כתוב שהמתאם הוא 1 אם ורק אם האותות תלויים ליניארית:'),
        Shot('l07_remark', 'הרצאה 7, עמוד 1'),
        P(r'אבל גם $x_2=-3x_1$ תלוי ב-$x_1$, ושם יוצא $-1$. הנוסח המדויק:'),
        Grid(
          [
            ['המצב', 'המתאם'],
            [r'$x_2=\lambda x_1$, $\lambda>0$', r'$\rho=1$'],
            [r'$x_2=\lambda x_1$, $\lambda<0$', r'$\rho=-1$'],
            ['לא תלויים', r'$|\rho|<1$'],
          ],
          flex: [2, 1],
        ),
      ], mark: Mark.fix),
      LessonCard('אותות מרוכבים', [
        P('אם הדגימות מרוכבות, על האות השני שמים צמוד:'),
        M(r'\langle x_1,x_2\rangle=\sum_{k=-\infty}^{\infty}x_1[k]\,\overline{x_2[k]}'),
        P(r'למה? כדי שהאורך יצא אורך. לאות $\{\underset{\uparrow}{1},j\}$ בלי צמוד היה יוצא'),
        M(r'1\cdot1+j\cdot j=0'),
        P(r'אורך 0 לאות שאינו אפס. עם צמוד משתמשים ב-$z\bar z=|z|^2$, ויוצאת בדיוק האנרגיה:'),
        M(r'1\cdot1+j\cdot(-j)=2'),
      ]),
      LessonCard('להשוות צורות', [
        P(
          'מתאם משווה כל דבר שאפשר לכתוב כרשימה. למשל מצולע: רושמים את הזוויות הפנימיות שלו לפי הסדר.',
        ),
        Shot('l07_polygon', 'הרצאה 7, עמוד 2'),
        P('הגדלה או סיבוב של המצולע לא משנים את הזוויות, ולכן המתאם נשאר 1.'),
        P(
          'שתי הסתייגויות: למלבן ולריבוע אותן זוויות, אז זוויות לבדן לא מספרות הכול. ומי שמתחיל מקודקוד אחר מקבל רשימה מוזזת. בהזזה מטפלים בשיעור הבא.',
        ),
      ], mark: Mark.example),
    ],
    questions: [
      Question(
        'rho-calc',
        r'מהו $\rho(x_1,x_2)$?',
        given: [M(r'x_1=\{\underset{\uparrow}{1},2,2\}\qquad x_2=\{\underset{\uparrow}{2},1,2\}')],
        options: [r'$\frac89$', r'$\frac{8}{81}$', r'$8$', r'$\frac83$'],
        answer: 0,
        why: r'המכפלה הפנימית $2+2+4=8$, ושתי האנרגיות 9. לכן $\frac{8}{3\cdot3}$.',
        traps: {1: 'חילקנו באנרגיות במקום בשורשים שלהן.', 2: 'זו רק המכפלה הפנימית.'},
      ),
      Question(
        'rho-neg',
        r'$x_2=-3x_1$. מהו $\rho(x_1,x_2)$?',
        options: [r'$-1$', r'$1$', r'$-3$', r'$-\frac13$'],
        answer: 0,
        why: r'המונה $-3E$, והמכנה $\sqrt{E}\cdot\sqrt{9E}=3E$.',
        traps: {1: 'הם באמת תלויים ליניארית, אבל בכיוונים הפוכים.'},
      ),
      Question(
        'rho-complex',
        r'מה המכפלה הפנימית $\langle x_1,x_2\rangle$ של האותות המרוכבים?',
        given: [M(r'x_1=\{\underset{\uparrow}{1},j\}\qquad x_2=\{\underset{\uparrow}{j},1\}')],
        options: [r'$0$', r'$2j$', r'$2$', r'$-2j$'],
        answer: 0,
        why: r'$1\cdot\bar{j}+j\cdot\bar{1}=-j+j=0$.',
        traps: {1: 'זה בלי הצמוד על האות השני.', 3: 'הצמוד הוא רק על האות השני, לא על שניהם.'},
      ),
      Question(
        'rho-bound',
        r'בחישוב של שני אותות ממשיים יצא $\rho=1.3$. מה המסקנה?',
        options: [
          'יש טעות בחישוב',
          'האותות דומים במיוחד',
          'האותות תלויים ליניארית',
          'באחד האותות יש יותר אנרגיה',
        ],
        answer: 0,
        why: 'לפי קושי-שוורץ הערך תמיד בין מינוס 1 ל-1. בודקים שוב את האנרגיות.',
      ),
      Question(
        'rho-overlap',
        r'$x_1=\mathrm{rect}_0^3$ ו-$x_2=\mathrm{rect}_2^5$. מהו $\rho(x_1,x_2)$?',
        options: [r'$\frac12$', r'$\frac14$', r'$2$', r'$1$'],
        answer: 0,
        why: r'שתי דגימות משותפות, ובכל חלון אנרגיה 4: $\frac{2}{\sqrt4\cdot\sqrt4}=\frac12$.',
        traps: {3: 'החלונות באותו אורך, אבל לא באותו מקום.'},
      ),
      Question(
        'rho-energy',
        r'$E_{x_1}=9$, $E_{x_2}=4$ והמכפלה הפנימית היא 3. מהו $\rho$?',
        options: [r'$\frac12$', r'$\frac{1}{12}$', r'$\frac{3}{13}$', r'$2$'],
        answer: 0,
        why: r'$\frac{3}{\sqrt9\cdot\sqrt4}=\frac{3}{6}$.',
        traps: {1: r'חילקנו ב-$9\cdot4$, בלי השורשים.'},
      ),
    ],
    summary: r'$\rho$ הוא הקוסינוס של הזווית בין שני אותות. הוא תמיד בין $-1$ ל-1, ומגיע לקצוות רק כשאות אחד הוא כפולה של השני.',
    formulas: [
      r'\rho(x_1,x_2)=\frac{\sum_kx_1[k]\,x_2[k]}{\sqrt{E_{x_1}}\,\sqrt{E_{x_2}}}',
      r'\langle x_1,x_2\rangle=\sum_kx_1[k]\,\overline{x_2[k]}',
    ],
  ),
  Lesson(
    25,
    'מתאם צולב',
    Weight.background,
    'הרצאה 7, מטלה 3',
    goal: 'למצוא דמיון בין אותות שאחד מהם מוזז, ולחשב מתאם צולב בכפל ארוך.',
    cover: Sig([1, 2, 3, 2, 1], 1),
    cards: [
      LessonCard('אותו חלון, מתאם 0', [
        Stems([
          StemRow('x_1', Sig([1, 1, 1], 4), Role.input),
          StemRow('x_2', Sig([1, 1, 1], 1), Role.system),
        ]),
        P(r'שני חלונות זהים, אבל אין אף $k$ ששניהם שונים בו מ-0. לכן $\rho(x_1,x_2)=0$.'),
        P('המתאם המנורמל משווה דגימה מול דגימה, ולא יודע שאחד מהם פשוט איחר. צריך לתת לו לזוז.'),
      ]),
      LessonCard('מזיזים ומשווים', [
        P(
          r'מזיזים את $x_2$ ב-$n$ דגימות, ומחשבים מתאם מחדש לכל $n$. יוצא אות חדש, $r[n]=\rho(x_1,(\hat x_2)_n)$:',
        ),
        Stems([
          StemRow('r', Sig([1 / 3, 2 / 3, 1, 2 / 3, 1 / 3], 1), Role.output),
        ], tall: true),
        P(r'השיא הוא 1, ב-$n=3$. בדיוק ההזזה שמביאה את $x_2$ אל $x_1$.'),
        Shot('l07_slide', 'הרצאה 7, עמוד 2'),
      ], mark: Mark.example),
      LessonCard('ההגדרה', [
        M(r'(x_1\bar{*}x_2)[n]=\sum_{k=-\infty}^{\infty}x_1[k]\,\overline{x_2[k-n]}'),
        P(
          r'זהו **מתאם צולב**: המכפלה הפנימית של $x_1$ עם $x_2$ שהוזז ב-$n$ ימינה. באותות ממשיים מוחקים את הצמוד.',
        ),
        P(
          r'באותות ממשיים, ה-$n$ של השיא הוא ההזזה. הזזה לא משנה אנרגיה, ולכן מידת הדמיון היא השיא של',
        ),
        M(r'\frac{(x_1\bar{*}x_2)[n]}{\sqrt{E_{x_1}}\,\sqrt{E_{x_2}}}'),
        Shot('l07_cross', 'הרצאה 7, עמוד 2'),
      ], mark: Mark.definition),
      LessonCard('לשחק עם זה', [
        P(r'הכתום הוא $x_2$ כמו שהוא, רק מוזז ל-$n$. גוררים דגימה כחולה, או מזיזים את $n$.'),
        ConvLab(Sig([-1, 1, 3, -2], -1), Sig([2, 0, -1, 3]), corr: true),
        P('בקונבולוציה הכתום היה הפוך. כאן הוא רק מחליק.'),
      ]),
      LessonCard('לא להתבלבל עם קונבולוציה', [
        Grid(
          [
            ['', 'קונבולוציה', 'מתאם צולב'],
            ['סימן', r'$x*y$', r'$x\bar{*}y$'],
            ['בסכום', r'$y[n-k]$', r'$\overline{y[k-n]}$'],
            ['מה עושים', 'הופכים ומזיזים', 'רק מזיזים'],
            ['סדר', 'לא משנה', 'משנה'],
          ],
          flex: [2, 3, 3],
        ),
        P(
          r'הקו מעל הכוכבית הוא כל ההבדל בכתיבה. כשמחליפים סדר במתאם, התוצאה יוצאת הפוכה בזמן (ובאותות מרוכבים גם צמודה).',
        ),
      ]),
      LessonCard('חישוב בכפל ארוך', [
        P(r'ממטלה 3: לחשב את $x\bar{*}y$ עבור'),
        M(r'x=\{-1,\underset{\uparrow}{1},3,-2\}\qquad y=\{\underset{\uparrow}{2},0,-1,3\}'),
        Steps([
          Step(
            r'הופכים את $y$ בזמן. עכשיו מתאם הוא קונבולוציה רגילה עם האות ההפוך:',
            r'\{3,-1,0,\underset{\uparrow}{2}\}',
          ),
          Step(
            'כפל ארוך:',
            r'\begin{array}{rrrrrrr} -1&1&3&-2&&&\\ 3&-1&0&2&&&\\ \hline -3&3&9&-6&&&\\ &1&-1&-3&2&&\\ &&0&0&0&0&\\ &&&-2&2&6&-4\\ \hline -3&4&8&-11&4&6&-4\end{array}',
          ),
          Step(
            r'איפה מתחילים? $x$ מתחיל ב-$-1$ וההפוך מתחיל ב-$-3$, ולכן ב-$-4$:',
            r'\{-3,4,8,-11,\underset{\uparrow}{4},6,-4\}',
          ),
          Step(r'בדיקה ב-$n=0$, לפי ההגדרה: $1\cdot2+3\cdot0-2\cdot(-1)=4$.'),
          Step(
            r'ובסדר ההפוך, $y\bar{*}x$ הוא אותם מספרים מהסוף להתחלה:',
            r'\{-4,6,\underset{\uparrow}{4},-11,8,4,-3\}',
          ),
          Step(
            r'ביקשו גם את הקונבולוציה $x*y$. שם לא הופכים כלום, והתוצאה מתחילה ב-$-1$:',
            r'\{-2,\underset{\uparrow}{2},7,-8,0,11,-6\}',
          ),
        ]),
      ], mark: Mark.exercise),
      LessonCard('אותו דבר עם מרוכבים', [
        P(r'עוד ממטלה 3: $x\bar{*}y$ ו-$y\bar{*}x$ עבור'),
        M(r'x=\{\underset{\uparrow}{1},j,-1,-j\}\qquad y=\{\underset{\uparrow}{1},1,1\}'),
        Steps([
          Step(
            r'$y$ ממשי, אז הצמוד שלו לא משנה. ההפוך שלו הוא שלושה 1 שמתחילים ב-$-2$, ולכן סוכמים כל שלוש דגימות סמוכות של $x$:',
            r'x\bar{*}y=\{1,1+j,\underset{\uparrow}{j},-1,-1-j,-j\}',
          ),
          Step(
            r'ב-$y\bar{*}x$ הצמוד כבר על $x$. הופכים את הסדר ומצמידים:',
            r'y\bar{*}x=\{j,-1+j,-1,\underset{\uparrow}{-j},1-j,1\}',
          ),
          Step(r'ב-$n=0$ יצא $j$ באחד ו-$-j$ בשני, צמודים זה לזה כמו שצריך.'),
          Step(
            r'ובקונבולוציה $x*y$ יוצאים אותם מספרים כמו ב-$x\bar{*}y$, כי שלושה 1 נראים אותו דבר גם הפוך. רק ההתחלה אחרת:',
            r'x*y=\{\underset{\uparrow}{1},1+j,j,-1,-1-j,-j\}',
          ),
        ]),
      ], mark: Mark.exercise),
      LessonCard('חלון מול חלון', [
        P(
          r'שאלה 3 במטלה: $x=\mathrm{rect}_{-N}^{n_0+N}$ ו-$y=\mathrm{rect}_{-N}^{N}$. החלון $y$ מחליק מעל $x$, והמתאם סופר כמה דגימות חופפות.',
        ),
        Graph(
          [Trace(r'(x\bar{*}y)[n]', Role.output, _windows, every: everyOne)],
          x: Ruler(-6, 12, name: 'n'),
          y: Ruler(0, 7),
          knobs: [Knob('N', 1, 3, 2), Knob('n_0', 0, 6, 3)],
          say: _windowsSay,
        ),
        P(r'טרפז: עולה מ-$-2N$, שטוח בגובה $2N+1$ מ-0 עד $n_0$, ויורד עד $n_0+2N$.'),
        M(
          r'\begin{cases}2N+1+n&-2N\le n<0\\2N+1&0\le n\le n_0\\2N+1+n_0-n&n_0<n\le n_0+2N\end{cases}',
        ),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'xc-shift',
        r'$x[n]=y[n-5]$, ושניהם ממשיים. באיזה $n$ השיא של $x\bar{*}y$?',
        options: [r'$n=5$', r'$n=-5$', r'$n=0$', r'$n=10$'],
        answer: 0,
        why: r'צריך להזיז את $y$ חמש דגימות ימינה כדי שיתלכד עם $x$.',
        traps: {1: r'זה השיא של $y\bar{*}x$, בסדר ההפוך.'},
      ),
      Question(
        'xc-value',
        r'כמה זה $(x\bar{*}y)[1]$?',
        given: [M(r'x=\{\underset{\uparrow}{1},2,3\}\qquad y=\{\underset{\uparrow}{1},1\}')],
        options: [r'$5$', r'$3$', r'$6$', r'$2$'],
        answer: 0,
        why: r'$y$ מוזז ב-1 ונמצא מעל $x[1]$ ו-$x[2]$: $2+3=5$.',
        traps: {1: r'זו הקונבולוציה: $x[1]y[0]+x[0]y[1]$.'},
      ),
      Question(
        'xc-seq',
        r'מהו $x\bar{*}y$?',
        given: [M(r'x=\{\underset{\uparrow}{1},2\}\qquad y=\{\underset{\uparrow}{3},1\}')],
        options: [
          r'$\{1,\underset{\uparrow}{5},6\}$',
          r'$\{\underset{\uparrow}{3},7,2\}$',
          r'$\{6,\underset{\uparrow}{5},1\}$',
          r'$\{\underset{\uparrow}{1},5,6\}$',
        ],
        answer: 0,
        why: r'כופלים את $x$ ב-$\{1,\underset{\uparrow}{3}\}$. ב-$n=0$ יוצא $1\cdot3+2\cdot1=5$.',
        traps: {
          1: 'זו קונבולוציה, בלי להפוך את האות השני.',
          2: r'זה $y\bar{*}x$.',
          3: r'המספרים נכונים, אבל האות ההפוך מתחיל ב-$-1$.',
        },
      ),
      Question(
        'xc-start',
        r'$x$ חי בקטע $[2,6]$ ו-$y$ בקטע $[1,3]$. באיזה קטע חי $x\bar{*}y$?',
        options: [r'$[-1,5]$', r'$[3,9]$', r'$[1,3]$', r'$[-1,3]$'],
        answer: 0,
        why: r'$y$ ההפוך חי בקטע $[-3,-1]$. מחברים: $[2-3,\;6-1]$.',
        traps: {1: 'זה הקטע של הקונבולוציה.'},
      ),
      Question(
        'xc-conj',
        r'נתון $x\bar{*}y=\{\underset{\uparrow}{1},j,2\}$. מהו $y\bar{*}x$?',
        options: [
          r'$\{2,-j,\underset{\uparrow}{1}\}$',
          r'$\{2,j,\underset{\uparrow}{1}\}$',
          r'$\{\underset{\uparrow}{1},-j,2\}$',
          r'$\{\underset{\uparrow}{2},-j,1\}$',
        ],
        answer: 0,
        why: r'החלפת הסדר הופכת בזמן ומצמידה. מה שהיה ב-$n=2$ עובר ל-$n=-2$.',
        traps: {1: 'חסר הצמוד.', 2: 'חסר ההיפוך בזמן.', 3: r'ההיפוך הוא סביב $n=0$.'},
      ),
      Question(
        'xc-flat',
        r'$x=\mathrm{rect}_{-2}^{5}$ ו-$y=\mathrm{rect}_{-2}^{2}$. מה הערך הגדול ביותר של $x\bar{*}y$?',
        options: [r'$5$', r'$8$', r'$4$', r'$13$'],
        answer: 0,
        why: r'לכל היותר חופפות כל 5 הדגימות של $y$. זה קורה ב-$n=0,1,2,3$.',
        traps: {1: r'זה מספר הדגימות של $x$. החלון הקצר הוא שקובע.'},
      ),
    ],
    summary:
        r'מזיזים את האות השני בלי להפוך אותו, ובכל $n$ מחשבים מכפלה פנימית. השיא אומר בכמה הוא זז.',
    formulas: [r'(x_1\bar{*}x_2)[n]=\sum_kx_1[k]\,\overline{x_2[k-n]}'],
  ),
  Lesson(
    26,
    'זוגי ואי-זוגי',
    Weight.background,
    'מטלה 3',
    goal: 'לפרק אות לחלק זוגי וחלק אי-זוגי, ולקצר חישובי מתאם בעזרת זהות אחת.',
    cover: Sig([1, 2, 3, 2, 1], -2),
    cards: [
      LessonCard('שתי סימטריות', [
        Stems([
          StemRow('x', Sig([1, 2, -1, 3, -1, 2, 1], -3), Role.input),
          StemRow('y', Sig([1, -2, 1, 0, -1, 2, -1], -3), Role.system),
        ]),
        P(r'$x$ הוא **אות זוגי**: $x[-n]=x[n]$. ציר האפס הוא מראה.'),
        P(
          r'$y$ הוא **אות אי-זוגי**: $y[-n]=-y[n]$. אותו גודל משני הצדדים, בסימן הפוך. לכן תמיד $y[0]=0$.',
        ),
      ], mark: Mark.definition),
      LessonCard('בדיקה לפי הנוסחה', [
        P(r'מציבים $-n$ במקום $n$ ורואים מה יצא.'),
        Steps([
          Step(
            r'$x[n]=(-1)^n$. החזקה $-n$ זוגית בדיוק כש-$n$ זוגי, ולכן $x$ זוגי:',
            r'(-1)^{-n}=(-1)^n',
          ),
          Step(
            r'$y[n]=u[n]-u[-n]$. ההצבה מחליפה בין שני המחוברים, ולכן $y$ אי-זוגי:',
            r'u[-n]-u[n]=-(u[n]-u[-n])',
          ),
        ]),
        Stems([
          StemRow('y', Sig([-1, -1, -1, 0, 1, 1, 1], -3), Role.system),
        ], caption: r'ב-$n=0$ שתי המדרגות שוות 1 ומתבטלות'),
      ], mark: Mark.exercise),
      LessonCard('כל אות הוא סכום של שניהם', [
        M(r'x[n]=\frac{x[n]+x[-n]}{2}+\frac{x[n]-x[-n]}{2}'),
        P('המחובר הראשון זוגי, השני אי-זוגי, והסכום הוא האות עצמו.'),
        P('דוגמה מהמטלה:'),
        Stems([
          StemRow('x', Sig([1, 2, 0, -1], -2), Role.input),
          StemRow(r'x_{\mathrm{even}}', Sig([.5, .5, 0, .5, .5], -2), Role.system),
          StemRow(r'x_{\mathrm{odd}}', Sig([.5, 1.5, 0, -1.5, -.5], -2), Role.output),
        ], tall: true),
        P(
          r'למשל ב-$n=1$: $\frac{-1+2}{2}=\frac12$ בזוגי, ו-$\frac{-1-2}{2}=-\frac32$ באי-זוגי. ביחד $-1$.',
        ),
      ], mark: Mark.theorem),
      LessonCard('היפוך וצמוד ביחד', [
        P(r'במטלה 3 מסמנים בקו עליון אות שהפכו בזמן וגם הצמידו:'),
        M(r'\bar x[n]=\overline{x[-n]}'),
        P(r'למשל, מהאות $\{-1,2,\underset{\uparrow}{1},-2,1,3\}$ מקבלים'),
        M(r'\{3,1,-2,\underset{\uparrow}{1},2,-1\}'),
        P(r'באות ממשי זה רק היפוך. אות ממשי הוא זוגי בדיוק כאשר $\bar x=x$.'),
      ], mark: Mark.definition),
      LessonCard('זהות אחת שמספיקה', [
        M(r'x\bar{*}y=x*\bar y'),
        P('מתאם הוא קונבולוציה עם האות ההפוך והצמוד. לכן הכפל הארוך מהשיעור הקודם עבד.'),
        Steps([
          Step('פותחים את הקונבולוציה לפי ההגדרה:', r'(x*\bar y)[n]=\sum_kx[k]\,\bar y[n-k]'),
          Step(r'$\bar y[n-k]$ הוא הצמוד של $y$ במקום $-(n-k)$:', r'\sum_kx[k]\,\overline{y[k-n]}'),
          Step(r'וזו בדיוק ההגדרה של $(x\bar{*}y)[n]$.'),
        ]),
      ], mark: Mark.theorem),
      LessonCard('שאר הזהויות', [
        P(
          'שתי תכונות קלות של הקו העליון: הוא עובר דרך סכום ודרך קונבולוציה, ופעמיים קו מחזיר את האות.',
        ),
        M(r'\overline{x+y}=\bar x+\bar y\qquad \overline{x*y}=\bar x*\bar y'),
        P('מכאן, ומהזהות הקודמת, מקבלים את כל המטלה:'),
        Steps([
          Step('החלפת סדר:', r'\overline{x\bar{*}y}=\overline{x*\bar y}=\bar x*y=y\bar{*}x'),
          Step('פתיחת סוגריים:', r'x\bar{*}(y+z)=x\bar{*}y+x\bar{*}z'),
          Step('קונבולוציה יוצאת החוצה:', r'(x*y)\bar{*}z=x*y*\bar z=x*(y\bar{*}z)'),
          Step(
            r'מתאם של מתאם. בשני הצדדים יוצאת קונבולוציה של אותם ארבעה אותות, $x,\bar x,y,\bar y$:',
            r'(x\bar{*}y)\bar{*}(x\bar{*}y)=(x\bar{*}x)\bar{*}(y\bar{*}y)',
          ),
        ]),
      ], mark: Mark.exercise),
      LessonCard('מתאם וסימטריה', [
        P(
          r'אם מחליפים סדר ב-$x\bar{*}x$ לא קורה כלום. לכן $\overline{x\bar{*}x}=x\bar{*}x$, ולאות ממשי:',
        ),
        P(r'**המתאם של אות ממשי עם עצמו הוא תמיד אות זוגי.**'),
        P(r'ואם $x$ זוגי ו-$y$ אי-זוגי, שניהם ממשיים?'),
        Steps([
          Step(r'הסימטריה אומרת $\bar x=x$ ו-$\bar y=-y$. לכן:', r'x\bar{*}y=x*\bar y=-(x*y)'),
          Step('הופכים בזמן:', r'\overline{x\bar{*}y}=y\bar{*}x=y*\bar x=x*y'),
          Step(r'ההיפוך נתן את אותו אות במינוס, ולכן $x\bar{*}y$ אי-זוגי.'),
        ]),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'eo-which',
        'איזה אות הוא אי-זוגי?',
        options: [r'$n^3-n$', r'$n^2$', r'$n+1$', r'$|n|$'],
        answer: 0,
        why: r'$(-n)^3-(-n)=-(n^3-n)$.',
        traps: {2: r'ב-$n=0$ הוא 1, ואות אי-זוגי חייב להתאפס שם.', 3: 'ערך מוחלט זוגי.'},
      ),
      Question(
        'eo-zero',
        r'$x$ אי-זוגי ו-$x[3]=4$. כמה זה $x[0]+x[-3]$?',
        options: [r'$-4$', r'$4$', r'$0$', 'אי אפשר לדעת'],
        answer: 0,
        why: r'$x[0]=0$ תמיד, ו-$x[-3]=-x[3]$.',
        traps: {1: 'כך באות זוגי.', 3: r'$x[0]$ ידוע: אות אי-זוגי מתאפס ב-0.'},
      ),
      Question(
        'eo-part',
        r'מה החלק הזוגי של $\{\underset{\uparrow}{2},4\}$?',
        options: [
          r'$\{2,\underset{\uparrow}{2},2\}$',
          r'$\{-2,\underset{\uparrow}{0},2\}$',
          r'$\{4,\underset{\uparrow}{2},4\}$',
          r'$\{2,\underset{\uparrow}{1},2\}$',
        ],
        answer: 0,
        why: r'ב-$\pm1$: $\frac{4+0}{2}=2$. ב-0: $\frac{2+2}{2}=2$.',
        traps: {1: 'זה החלק האי-זוגי.', 2: 'חסרה החלוקה ב-2.', 3: r'ב-0 מחברים את $x[0]$ פעמיים.'},
      ),
      Question(
        'eo-bar',
        r'מהו $\bar x$, כלומר $\overline{x[-n]}$?',
        given: [M(r'x=\{1,\underset{\uparrow}{2},j\}')],
        options: [
          r'$\{-j,\underset{\uparrow}{2},1\}$',
          r'$\{j,\underset{\uparrow}{2},1\}$',
          r'$\{1,\underset{\uparrow}{2},-j\}$',
          r'$\{-j,\underset{\uparrow}{-2},-1\}$',
        ],
        answer: 0,
        why: 'הופכים את הסדר סביב 0, ומחליפים את הסימן של החלק המדומה בלבד.',
        traps: {1: 'חסר הצמוד.', 2: 'חסר ההיפוך בזמן.', 3: 'צמוד לא נוגע במספרים ממשיים.'},
      ),
      Question(
        'eo-identity',
        r'למה שווה $x\bar{*}y$?',
        options: [r'$x*\bar y$', r'$\bar x*y$', r'$\bar x*\bar y$', r'$x*y$'],
        answer: 0,
        why: r'הופכים ומצמידים את האות השני, ואז עושים קונבולוציה רגילה.',
        traps: {1: r'זה $y\bar{*}x$.', 3: r'זה נכון רק כש-$y$ זוגי וממשי.'},
      ),
      Question(
        'eo-auto',
        r'$x$ ממשי ו-$(x\bar{*}x)[4]=7$. כמה זה $(x\bar{*}x)[-4]$?',
        options: [r'$7$', r'$-7$', r'$0$', 'אי אפשר לדעת'],
        answer: 0,
        why: 'מתאם של אות ממשי עם עצמו הוא אות זוגי.',
      ),
    ],
    summary: r'כל אות הוא חלק זוגי ועוד חלק אי-זוגי. מתאם הוא קונבולוציה עם האות השני אחרי היפוך וצמוד, וכל שאר הזהויות נובעות מזה.',
    formulas: [r'x[n]=\frac{x[n]+x[-n]}{2}+\frac{x[n]-x[-n]}{2}', r'x\bar{*}y=x*\bar y'],
  ),
  Lesson(
    27,
    'רעש, תבניות ומחזור',
    Weight.background,
    'הרצאה 8, מטלה 3',
    goal: 'להשתמש במתאם צולב בשלושה מקומות: הד ברעש, חיפוש תבנית, ומציאת מחזור.',
    cover: Sig([
      3,
      10,
      22,
      30,
      28,
      30,
      47,
      60,
      53,
      50,
      72,
      90,
      72,
      50,
      53,
      60,
      47,
      30,
      28,
      30,
      22,
      10,
      3,
    ], -11),
    cards: [
      LessonCard('ההד שמגיע באמת', [
        P('בשיעור 22 ההד חזר נקי. במציאות המגבר מוסיף רעש, והאות שחוזר הוא'),
        M(r'y[n]=a\,x[n-d]+w[n]'),
        P(r'$a$ הוא מה שנשאר מהעוצמה, $d$ הוא האיחור, ו-$w$ הוא הרעש.'),
        Shot('l08_echo', 'הרצאה 8, עמוד 1', caption: 'ההד לבדו, בלי הרעש'),
        P(r'המטרה: לדעת אם יש שם הד בכלל, ומהו $d$.'),
      ]),
      LessonCard('למצוא הד בתוך רעש', [
        P(r'שודר $x=\{\underset{\uparrow}{0},1,2,3,4\}$, וחזר $y$. ככל ש-$r$ גדל, הרעש חזק יותר:'),
        Graph(
          [Trace('y[n]', Role.input, _echo, every: everyOne)],
          x: Ruler(0, 18, name: 'n'),
          y: Ruler(-2, 3),
          knobs: [Knob('r', 0, 2, 1.5, step: 0.25)],
        ),
        P(r'ועכשיו המתאם $y\bar{*}x$, באותו רעש:'),
        Graph(
          [Trace(r'(y\bar{*}x)[n]', Role.output, _found, every: everyOne)],
          x: Ruler(0, 18, name: 'n'),
          y: Ruler(-8, 20, step: 4),
          knobs: [Knob('r', 0, 2, 1.5, step: 0.25)],
          say: _foundSay,
        ),
        P(
          r'השיא נשאר ב-$n=9$, וזה $d$. במקום הנכון כל המכפלות מצטברות באותו סימן, ובשאר המקומות הרעש מתבטל עם עצמו.',
        ),
      ], mark: Mark.example),
      LessonCard('לחפש תבנית', [
        P(r'איפה בתוך $x$ מופיע משהו שדומה ל-$y$?'),
        M(r'x=\{\underset{\uparrow}{3},3,2,4,1,3,8,4,0,3,8,0,7,7,7,1,2,2\}'),
        M(r'y=\{\underset{\uparrow}{3},7,5\}'),
        P(
          r'ב-$x\bar{*}y$ השיא הוא 105, ב-$n=12$, מעל $\{7,7,7\}$. אבל זה לא דומה. המספרים שם פשוט גדולים.',
        ),
        P('לכן בכל מקום מחלקים באנרגיה של **הקטע שמתחת לתבנית**:'),
        M(r'\frac{(x\bar{*}y)[n]}{\sqrt{x[n]^2+x[n+1]^2+x[n+2]^2}\,\sqrt{E_y}}'),
      ], mark: Mark.example),
      LessonCard('מנצחים אחרים', [
        P(r'הקו הוא $y$, מוגדל כך שיתאים לקטע הכי טוב שאפשר.'),
        Graph(
          [Trace('x', Role.input, _longAt, every: everyOne), Trace('y', Role.system, _overlay)],
          x: Ruler(0, 17, name: 'n'),
          y: Ruler(0, 9),
          knobs: [Knob('n', 0, 15, 12)],
          say: _overlaySay,
        ),
        Steps([
          Step(r'האנרגיה של התבנית:', r'E_y=9+49+25=83'),
          Step(r'ב-$n=0$:', r'\frac{40}{\sqrt{9+9+4}\,\sqrt{83}}\approx0.936'),
          Step(
            r'ב-$n=5$, מעל $\{3,8,4\}$, השיא:',
            r'\frac{85}{\sqrt{9+64+16}\,\sqrt{83}}\approx0.989',
          ),
          Step(
            r'ומיד אחריו $n=15$, מעל $\{1,2,2\}$. נכון, כי $\{3,7,5\}$ הוא בערך $3\cdot\{1,2,2\}$:',
            r'\frac{27}{\sqrt{1+4+4}\,\sqrt{83}}\approx0.988',
          ),
        ]),
        Shot('l08_pattern', 'הרצאה 8, עמוד 1', caption: 'במחברת הספרה האחרונה נחתכה ולא עוגלה'),
      ], mark: Mark.example),
      LessonCard('למצוא מחזור', [
        P(r'מתאם של אות עם עצמו, $x\bar{*}x$, נקרא **אוטו-קורלציה**. ניקח דפוס שחוזר שלוש פעמים:'),
        Stems([
          StemRow('x', Sig([1, 2, 4, 3, 1, 2, 4, 3, 1, 2, 4, 3]), Role.input),
          StemRow(
            r'(x\bar{*}x)',
            Sig([90, 72, 50, 53, 60, 47, 30, 28, 30, 22, 10, 3]),
            Role.output,
          ),
        ], caption: r'רק $n\ge0$: הצד השני הוא תמונת ראי'),
        P(r'כשההזזה היא מחזור שלם, הדפוסים מתלכדים ויש שיא מקומי. כאן ב-4 וב-8, ולכן המחזור 4.'),
      ], mark: Mark.example),
      LessonCard('למה השיא הגדול לא עוזר', [
        M(r'|(x\bar{*}x)[n]|\le E_x'),
        P(
          r'לאות עם אנרגיה סופית (שאינו כולו 0), שוויון יש רק ב-$n=0$. שם האות מונח בדיוק על עצמו.',
        ),
        P(
          r'לכן השיא הגבוה ביותר תמיד ב-0, ולא מספר כלום על המחזור. מחפשים את **השיאים המקומיים** שאחריו.',
        ),
        Shot('l08_theorem', 'הרצאה 8, עמוד 2'),
      ], mark: Mark.theorem),
      LessonCard('כתמי השמש', [
        P(
          'מטלה 3 לוקחת נתון אמיתי: כמה כתמים נראו על השמש בכל שנה. אלה אזורים קרים יותר, ולכן כהים. בסוף המאה ה-17 כמעט לא נראו כתמים במשך עשרות שנים, ובאותה תקופה החורפים היו קרים במיוחד.',
        ),
        Graph(
          [Trace('w', Role.input, _year)],
          x: Ruler(1770, 1860, step: 10),
          y: Ruler(0, 160, step: 20),
        ),
        P('עולה ויורד, אבל לא בדיוק. האוטו-קורלציה (חלקי האנרגיה) מיישרת את זה:'),
        Graph(
          [Trace(r'(w\bar{*}w)[n]/E_w', Role.output, _spotsAuto, every: everyOne)],
          x: Ruler(0, 45, step: 5, name: 'n'),
          y: Ruler(0, 1, step: 0.25, frac: true),
        ),
        P(
          r'שיאים מקומיים ב-10, 22, 32, וכן הלאה. תשעה מרווחים מ-0 עד 98, ובממוצע $\frac{98}{9}\approx10.9$: מחזור השמש הוא בערך 11 שנים.',
        ),
        P('הקוד שמוצא את השיאים לבד מחכה בשיעור 66.'),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'app-delay',
        r'מכ״ם דוגם כל מילישנייה. השיא של $y\bar{*}x$ הוא ב-$n=40$. אחרי כמה זמן חזר ההד?',
        options: ['40 מילישניות', '20 מילישניות', '80 מילישניות', '4 מילישניות'],
        answer: 0,
        why: r'השיא הוא ב-$d$, ו-40 דגימות של מילישנייה הן 40 מילישניות.',
        traps: {1: 'חצי מהזמן נותן את המרחק למטרה. השאלה היא מתי ההד חזר.'},
      ),
      Question(
        'app-norm',
        'מחפשים תבנית קצרה במערך ארוך. למה מחלקים באנרגיה של כל קטע בנפרד?',
        options: [
          'כי קטע של מספרים גדולים מנצח גם בלי להיות דומה',
          'כי התבנית קצרה מהמערך, ואחרת אי אפשר לחשב',
          'כדי שהתוצאה תצא חיובית',
        ],
        answer: 0,
        why: r'בדוגמה $\{7,7,7\}$ נתן 105, יותר מ-$\{3,8,4\}$, רק בגלל הגודל.',
      ),
      Question(
        'app-local',
        r'מחפשים את $y$ בתוך $x$, עם נרמול לכל קטע. באיזה $n$ הדמיון הגדול ביותר?',
        given: [M(r'x=\{\underset{\uparrow}{0},2,1,0,3,6\}\qquad y=\{\underset{\uparrow}{2},1\}')],
        options: [r'$n=1$', r'$n=4$', r'$n=0$', r'$n=2$'],
        answer: 0,
        why: r'ב-$n=1$ נמצא $\{2,1\}$ עצמו, ולכן יוצא 1. אי אפשר יותר.',
        traps: {1: r'זה השיא בלי נרמול: $3\cdot2+6\cdot1=12$.'},
      ),
      Question(
        'app-period',
        r'לאוטו-קורלציה של אות יש שיאים מקומיים ב-$n=0,6,12,18$. מה המחזור?',
        options: [r'$6$', r'$18$', r'$3$', r'$0$'],
        answer: 0,
        why: 'המחזור הוא המרווח בין שיאים סמוכים.',
        traps: {3: r'ב-0 יש שיא בכל אות, גם אם אין לו מחזור.'},
      ),
      Question(
        'app-zero',
        r'מה הערך הגדול ביותר של $x\bar{*}x$?',
        given: [M(r'x=\{\underset{\uparrow}{2},-1,3\}')],
        options: [r'$14$', r'$16$', r'$6$', r'$4$'],
        answer: 0,
        why: r'השיא הוא ב-0, ושווה לאנרגיה: $4+1+9=14$.',
        traps: {1: 'זה ריבוע הסכום. צריך סכום של ריבועים.'},
      ),
      Question(
        'app-noise',
        r'במתאם $y\bar{*}x$ אין אף שיא שבולט מעל השאר. מה סביר להניח?',
        options: ['חזר רק רעש, ואין מטרה', 'המטרה קרובה מאוד', 'יש מטרה אחת רחוקה'],
        answer: 0,
        why: 'הד, גם חלש, מצטבר במקום אחד ובולט. רעש לבדו מתפזר.',
      ),
    ],
    summary: r'השיא של המתאם הצולב מגלה איפה מסתתר הד או תבנית. במתאם של אות עם עצמו השיא תמיד ב-0, והמחזור הוא המרחק לשיא המקומי הבא.',
    formulas: [r'y[n]=a\,x[n-d]+w[n]', r'|(x\bar{*}x)[n]|\le E_x'],
  ),
]);

List<Dot> _arrows(List<double> k) => [
  Dot(k[0], k[1], r'\vec u'),
  const Dot(3, 1, r'\vec v', Role.system),
];
double _firstLine(double t, List<double> _) => _through(_x1, t);
double _longAt(double n, List<double> _) => _long[n.round()].toDouble();
