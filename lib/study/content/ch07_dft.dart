import 'dart:math';

import '../dsp.dart';
import '../model.dart';

// The rect of lectures 12 to 14 and of the 2026 exam, and other signals that
// come back in several lessons.
const _box = Sig([1, 1, 1, 1, 0, 0]);
const _ramp4 = Sig([1, 2, 3, 4]);
const _exam25 = Sig([1, -1, 3, 1]);
const _root3 = 1.7320508075688772;
const _sheet9 = <Cx>[(3, 0), (_root3, -1), (2, -2), (-1, 0), (1, _root3)];

double _hum(double n, List<double> _) => 1 + cos(2 * pi * 3 * n / 16);

/// 1 + cos(2π·3n/16), wound around 0 at frequency k; the average is F[k]/16.
List<Dot> _wound(List<double> knobs) {
  var re = 0.0, im = 0.0;
  final out = <Dot>[];
  for (var n = 0; n < 16; n++) {
    final a = -2 * pi * knobs[0] * n / 16, r = _hum(n * 1.0, const []);
    out.add(Dot(r * cos(a), r * sin(a), '', Role.input, false));
    re += r * cos(a) / 16;
    im += r * sin(a) / 16;
  }
  return [...out, Dot(re, im, r'\tfrac1NF[k]', Role.output)];
}

String _woundSay(List<double> k) => switch (k[0].round()) {
  0 => r'$k=0$: הממוצע הוא 1. זה ה-DC.',
  3 => r'$k=3$: הנקודות נוטות לצד אחד. התדר הזה נמצא באות.',
  final n => '\$k=$n\$: הנקודות מתפזרות סביב 0 והממוצע מתאפס. התדר הזה לא באות.',
};

List<Dot> _turned(List<double> k) {
  final a = -pi / 2 - 2 * pi * k[0] / 6;
  return [
    const Dot(0, -_root3, r'\mathcal F_x[1]'),
    if (k[0] % 6 != 0)
      Dot(_root3 * cos(a), _root3 * sin(a), r'\mathcal F_{\hat x_a}[1]', Role.output),
  ];
}

String _turnedSay(List<double> k) {
  final a = k[0].round();
  return a % 6 == 0
      ? 'הזזה של $a מקומות באות עם מחזור 6: חזרנו לאותו מקום.'
      : 'הזזה של $a: סיבוב של ${60 * a} מעלות עם כיוון השעון. הגודל לא השתנה.';
}

double _train(double n, List<double> k) => n % 16 < k[0] ? 1 : 0;
double _trainDft(double k, List<double> knobs) {
  final m = knobs[0].round();
  return k % 16 == 0 ? m * 1.0 : (sin(pi * k * m / 16) / sin(pi * k / 16)).abs();
}

String _trainSay(List<double> k) => switch (k[0].round()) {
  1 => 'הלם אחד בכל מחזור: כל התדרים באותו גובה.',
  16 => 'אות קבוע: רק תדר 0 נשאר.',
  final m => 'ככל שהפולס רחב יותר ($m דגימות), הספקטרום צר יותר.',
};

double _boxWave(double n, List<double> k) =>
    2 / 3 +
    (k[0] >= 1 ? cos(pi * n / 3 - pi / 2) / _root3 : 0) +
    (k[0] >= 2 ? cos(2 * pi * n / 3) / 3 : 0);
double _boxAt(double n, List<double> _) => n % 6 < 4 ? 1 : 0;
String _boxSay(List<double> k) =>
    k[0] == 2 ? 'הגל עובר בדיוק בכל שש הדגימות.' : 'עדיין לא עובר בכל הדגימות.';

const ch07 = Chapter('ז', 'DFT', [
  Lesson(
    36,
    'מה DFT עושה',
    Weight.must,
    'הרצאות 10–11',
    goal: 'להבין מה נכנס ל-DFT, מה יוצא ממנו, ולמה הנוסחה שלו נראית כך.',
    cover: Sig([2, 1.4, 0, -1.4, -2, -1.4, 0, 1.4, 2]),
    cards: [
      LessonCard('מדגימות לספקטרום', [
        P(
          'בפרק הקודם פירקנו נוסחאות עם זהויות. למחשב אין נוסחה, יש לו רק דגימות. ה-DFT מקבל דגימות ומחזיר את הספקטרום.',
        ),
        P('אחרי שיש ספקטרום אפשר לשנות אותו, למשל למחוק רעש, ולחזור לאות. זו השרשרת של כל הקורס:'),
        Shot('l11_chain', 'הרצאה 11, עמוד 1'),
        P('דגימה, DFT, עיבוד, DFT הפוך, שחזור.'),
      ]),
      LessonCard('ההגדרה', [
        P(r'$x[n]$ הוא אות מחזורי עם מחזור $N$. ה-DFT שלו הוא האות'),
        M(r'\mathcal F_x[k]=\sum_{n=0}^{N-1}x[n]\,e^{-2\pi\frac{kn}Nj}'),
        P(
          r'לכל $k$ מקבלים מספר מרוכב אחד. הגודל שלו אומר כמה מהתדר הזה יש באות, והזווית היא הפאזה.',
        ),
        P(r'הציר נקרא $k$ ולא $n$ כדי לא להתבלבל: $n$ הוא מקום בזמן, $k$ הוא תדר.'),
      ], mark: Mark.definition),
      LessonCard('ללפף את האות סביב האפס', [
        P(
          r'כפל ב-$e^{-2\pi\frac{kn}Nj}$ מסובב כל דגימה. ככה הגרף "נכרך" סביב 0, מהר יותר ככל ש-$k$ גדול.',
        ),
        P(
          r'האות כאן הוא $1+\cos\big(2\pi\frac{3n}{16}\big)$. מזיזים את $k$ ומסתכלים לאן הממוצע הולך:',
        ),
        Plane(moving: _wound, size: 2, circle: 1, knobs: [Knob('k', 0, 8, 1)], say: _woundSay),
      ]),
      LessonCard('שורשי היחידה', [
        P(r'המספרים $\zeta_n=e^{-2\pi\frac nNj}$ הם שורשי היחידה מסדר $N$. איתם הנוסחה קצרה:'),
        M(r'\mathcal F_x[k]=\sum_{n=0}^{N-1}x[n]\,\zeta_n^{\,k}'),
        P('אלה כל הערכים שצריך ביד:'),
        Grid(
          [
            [r'$N$', r'$\zeta_0,\zeta_1,\zeta_2,\dots$'],
            ['2', r'$1,\,-1$'],
            ['3', r'$1,\,-\tfrac12-\tfrac{\sqrt3}2j,\,-\tfrac12+\tfrac{\sqrt3}2j$'],
            ['4', r'$1,\,-j,\,-1,\,j$'],
            [
              '6',
              r'$1,\,\tfrac12-\tfrac{\sqrt3}2j,\,-\tfrac12-\tfrac{\sqrt3}2j,\,-1,$ ואז הצמודים',
            ],
          ],
          flex: [1, 7],
        ),
        P(r'הסיבוב הוא עם כיוון השעון, בגלל המינוס בחזקה. לכן אחרי 1 בא $-j$ ולא $j$.'),
      ], mark: Mark.definition),
      LessonCard('טעות קטנה בטבלה', [
        Shot('l11_roots', 'הרצאה 11, עמוד 1'),
        P(r'בעמודה של $N=8$, בשורה $n=6$, כתוב $-j$. צריך להיות $+j$:'),
        M(r'\zeta_6=e^{-2\pi\frac68j}=e^{-\frac{3\pi}2j}=j'),
        P(r'בדיקה מהירה: $\zeta_2=-j$, ו-$\zeta_6$ נמצא בדיוק מולו על המעגל, ולכן הוא הנגדי שלו.'),
      ], mark: Mark.fix),
      LessonCard('אות סופי ו-FFT', [
        P('**ואם האות לא מחזורי?** משכפלים אותו שוב ושוב. זו המשכה מחזורית, ועליה ה-DFT עובד:'),
        Stems([
          StemRow('x', Sig([1, 2, 3, 4, 1, 2, 3, 4, 1, 2, 3, 4], -4), Role.input),
        ]),
        P(
          r'**FFT** הוא לא התמרה אחרת. זו שיטה מהירה לחשב בדיוק את אותו DFT: כ-$2N\log_2N$ פעולות כפל במקום $2N^2$.',
        ),
        P(r'עבור $N=1000$ זה כ-20 אלף פעולות במקום 2 מיליון.'),
      ]),
    ],
    questions: [
      Question(
        'dft-f0',
        r'מהו $\mathcal F_x[0]$ של $\{\underset{\uparrow}{2},-1,4,3\}$?',
        options: ['8', '2', '3', '10'],
        answer: 0,
        why: r'ב-$k=0$ כל המעריכיות הן 1, ונשאר סכום הדגימות.',
        traps: {1: r'זה $x[0]$.', 2: 'זו הדגימה האחרונה.', 3: 'סכום הגדלים. המינוס נחשב.'},
      ),
      Question(
        'dft-root2',
        r'מהו $\zeta_2$ כאשר $N=8$?',
        options: [r'$-j$', r'$j$', r'$-1$', r'$\frac1{\sqrt2}-\frac1{\sqrt2}j$'],
        answer: 0,
        why: r'$e^{-2\pi\frac28j}=e^{-\frac\pi2j}=-j$: רבע סיבוב עם כיוון השעון.',
        traps: {1: 'הסיבוב הוא עם כיוון השעון, בגלל המינוס בחזקה.', 3: r'זה $\zeta_1$.'},
      ),
      Question(
        'dft-root6',
        r'מהו $\zeta_6$ כאשר $N=8$?',
        options: [r'$j$', r'$-j$', r'$1$', r'$-1$'],
        answer: 0,
        why: r'$e^{-\frac{3\pi}2j}=j$. במחברת כתוב כאן בטעות $-j$.',
      ),
      Question(
        'dft-fft-what',
        'מה ההבדל בין FFT ל-DFT?',
        options: [
          'אותן תוצאות, פחות פעולות',
          'FFT מדויק פחות',
          'FFT מתאים רק לאותות סופיים',
          'FFT מחזיר רק את הגודל, בלי הפאזה',
        ],
        answer: 0,
        why: 'FFT הוא אלגוריתם לחישוב ה-DFT, לא התמרה חדשה.',
      ),
      Question(
        'dft-extend',
        r'האות הסופי $\{\underset{\uparrow}{1},2,3\}$ הומשך מחזורית עם $N=3$. כמה זה $x[7]$?',
        options: ['2', '1', '3', '0'],
        answer: 0,
        why: r'$7=2\cdot3+1$, ולכן $x[7]=x[1]=2$.',
        traps: {3: 'אחרי ההמשכה האות כבר לא מתאפס.'},
      ),
      Question(
        'dft-meaning',
        r'מצאו $|\mathcal F_x[5]|=0$. מה זה אומר על האות?',
        options: [r'אין בו רכיב בתדר של $k=5$', r'$x[5]=0$', 'הממוצע שלו 0', 'הפאזה שלו 0'],
        answer: 0,
        why: r'$k$ הוא מקום על ציר התדר, לא על ציר הזמן.',
        traps: {1: r'ה-5 כאן הוא $k$, לא $n$.', 2: r'הממוצע קשור ל-$k=0$.'},
      ),
    ],
    summary: 'ה-DFT מלפף את הדגימות סביב האפס בכל תדר, וסוכם. גודל התוצאה הוא כמה מהתדר יש באות, והזווית היא הפאזה.',
    formulas: [
      r'\mathcal F_x[k]=\sum_{n=0}^{N-1}x[n]\,e^{-2\pi\frac{kn}Nj}',
      r'\zeta_n=e^{-2\pi\frac nNj}',
      r'\mathcal F_x[0]=\sum_{n=0}^{N-1}x[n]',
    ],
  ),
  Lesson(
    37,
    'ארבע נקודות ביד',
    Weight.must,
    'הרצאה 11',
    goal: 'לחשב DFT של ארבע דגימות בלי לטעות, ולצייר גודל ופאזה.',
    exams: ['2025 מועד א, שאלה 2'],
    cover: _exam25,
    cards: [
      LessonCard('הטבלה של ארבע נקודות', [
        P(r'שורשי היחידה הם $1,-j,-1,j$. מעלים אותם בחזקת $k$ ומקבלים את כל המקדמים:'),
        Grid(
          [
            ['', r'$x[0]$', r'$x[1]$', r'$x[2]$', r'$x[3]$'],
            [r'$k=0$', '1', '1', '1', '1'],
            [r'$k=1$', '1', r'$-j$', r'$-1$', r'$j$'],
            [r'$k=2$', '1', r'$-1$', '1', r'$-1$'],
            [r'$k=3$', '1', r'$j$', r'$-1$', r'$-j$'],
          ],
          flex: [1.4, 1, 1, 1, 1],
        ),
        P(r'השורה של $k=3$ היא הצמודה של $k=1$. לכן באות ממשי מחשבים רק שלוש שורות.'),
      ], mark: Mark.tip),
      LessonCard('הדוגמה מההרצאה', [
        P(r'ה-DFT של $\{\underset{\uparrow}{1},2,3,4\}$:'),
        Steps([
          Step(r'$k=0$, סכום הכול:', r'1+2+3+4=10'),
          Step(r'$k=1$. כל דגימה כפול המקדם שלה בטבלה:', r'1+2(-j)+3(-1)+4j=-2+2j'),
          Step(r'$k=2$, סימנים מתחלפים:', r'1-2+3-4=-2'),
          Step(r'$k=3$, הצמוד של $k=1$:', r'-2-2j'),
        ]),
        Shot('l11_calc', 'הרצאה 11, עמוד 2'),
      ], mark: Mark.example),
      LessonCard('גודל ופאזה', [
        P('התוצאה מרוכבת, ולכן מציירים אותה בשני גרפים. מחשבים לכל ערך:'),
        Grid([
          [r'$k$', r'$\mathcal F_x[k]$', 'גודל', 'Arg'],
          ['0', '10', '10', '0'],
          ['1', r'$-2+2j$', r'$2\sqrt2$', r'$\tfrac{3\pi}4$'],
          ['2', r'$-2$', '2', r'$\pi$'],
          ['3', r'$-2-2j$', r'$2\sqrt2$', r'$-\tfrac{3\pi}4$'],
        ]),
        Dft('x', _ramp4, from: -4, to: 7),
        P('ערכים מחוץ ל-0 עד 3 הם חזרות. לוחצים על עמוד כדי לראות את שני הערכים שלו.'),
      ]),
      LessonCard('כך זה נראה במחברת', [
        Shot('l11_plots', 'הרצאה 11, עמוד 2'),
        P('שתי טעויות נפוצות בציור כזה:'),
        P(r'**מספר שלילי.** הגודל של $-2$ הוא 2, והפאזה היא $\pi$. גודל אף פעם לא שלילי.'),
        P(
          r'**הרביע.** $-2+2j$ נמצא בצד שמאל, ולכן $\arctan(-1)=-\frac\pi4$ לבדו לא נכון. מוסיפים $\pi$ ומקבלים $\frac{3\pi}4$.',
        ),
      ], mark: Mark.notebook),
      LessonCard('מתוך 2025 מועד א, שאלה 2א', [
        P(
          r'אות עם מחזור $N=4$ נתון על ידי $\{\underset{\uparrow}{1},-1,3,1\}$. לצייר את ה-DFT שלו על $[-4,4]$.',
        ),
        Steps([
          Step(r'$k=0$:', r'1-1+3+1=4'),
          Step(r'$k=1$:', r'1+(-1)(-j)+3(-1)+1\cdot j=-2+2j'),
          Step(r'$k=2$:', r'1+1+3-1=4'),
          Step(r'$k=3$ הוא הצמוד: $-2-2j$.'),
          Step(
            r'גדלים: $4,\,2\sqrt2,\,4,\,2\sqrt2$. פאזות: $0,\,\frac{3\pi}4,\,0,\,-\frac{3\pi}4$.',
          ),
          Step(r'משכפלים שמאלה וימינה עם מחזור 4. למשל $\mathcal F_x[-1]=\mathcal F_x[3]$.'),
        ]),
        Dft('x', _exam25, from: -4, to: 4),
      ], mark: Mark.exam),
      LessonCard('N הוא בחירה', [
        P(
          r'האות $\{1,2,3,4\}$ חוזר על עצמו גם אחרי 8 דגימות. אפשר לחשב לו DFT עם $N=8$, ויוצא משהו אחר:',
        ),
        Dft('x', Sig([1, 2, 3, 4, 1, 2, 3, 4]), from: 0, to: 7),
        P('אותם ערכים, פי 2, במקומות הזוגיים. במקומות האי-זוגיים 0.'),
        P('לכן אומרים N-Point DFT: תמיד מציינים עם איזה N חישבו.'),
      ]),
    ],
    questions: [
      Question(
        'n4-f1',
        r'מהו $\mathcal F_x[1]$ של $\{\underset{\uparrow}{2},0,1,-1\}$?',
        options: [r'$1-j$', r'$1+j$', r'$2$', r'$3-j$'],
        answer: 0,
        why: r'$2+0+1\cdot(-1)+(-1)\cdot j=1-j$.',
        traps: {
          1: r'המקדם של $x[3]$ הוא $+j$, והדגימה עצמה שלילית.',
          3: r'המקדם של $x[2]$ הוא $-1$.',
        },
      ),
      Question(
        'n4-f2',
        r'מהו $\mathcal F_x[2]$ של $\{\underset{\uparrow}{2},0,1,-1\}$?',
        options: ['4', '2', r'$-4$', '0'],
        answer: 0,
        why: r'סימנים מתחלפים: $2-0+1-(-1)=4$.',
        traps: {1: r'זה $\mathcal F_x[0]$. לא הפכת את הסימנים.'},
      ),
      Question(
        'n4-f3',
        r'אות ממשי עם $N=4$ ו-$\mathcal F_x[1]=5-2j$. מהו $\mathcal F_x[3]$?',
        options: [r'$5+2j$', r'$5-2j$', r'$-5+2j$', 'אי אפשר לדעת'],
        answer: 0,
        why: r'באות ממשי השורה של $k=3$ היא הצמודה של $k=1$.',
      ),
      Question(
        'n4-arg',
        r'מהי $\mathrm{Arg}(-2+2j)$?',
        options: [r'$\frac{3\pi}4$', r'$-\frac\pi4$', r'$\frac\pi4$', r'$-\frac{3\pi}4$'],
        answer: 0,
        why: r'המספר ברביע השני: $\pi-\frac\pi4=\frac{3\pi}4$.',
        traps: {1: r'זה מה שיוצא מ-$\arctan$ לבדו, בלי תיקון הרביע.'},
      ),
      Question(
        'n4-neg-mag',
        r'$\mathcal F_x[2]=-5$. מה מציירים בשני הגרפים?',
        options: [
          r'גודל 5 ופאזה $\pi$',
          r'גודל $-5$ ופאזה 0',
          'גודל 5 ופאזה 0',
          r'גודל 5 ופאזה $\frac\pi2$',
        ],
        answer: 0,
        why: r'$-5=5e^{\pi j}$.',
      ),
      Question(
        'n4-eight',
        r'מחשבים ל-$\{1,2,3,4\}$, שחוזר על עצמו, DFT עם $N=8$. מהו $\mathcal F_x[1]$?',
        options: ['0', '10', r'$-2+2j$', r'$-4+4j$'],
        answer: 0,
        why: r'בתוך 8 דגימות האות מסתובב פעמיים, ולכן רק $k$ זוגיים שונים מ-0.',
        traps: {2: r'זה הערך של $k=1$ כאשר $N=4$.', 3: r'זה הערך של $k=2$ כאשר $N=8$.'},
      ),
    ],
    summary: r'ארבע נקודות: המקדמים הם $1,-j,-1,j$. מחשבים $k=0,1,2$, ו-$k=3$ הוא הצמוד של $k=1$.',
    formulas: [
      r'\mathcal F_x[0]=x[0]+x[1]+x[2]+x[3]',
      r'\mathcal F_x[1]=x[0]-jx[1]-x[2]+jx[3]',
      r'\mathcal F_x[2]=x[0]-x[1]+x[2]-x[3]',
    ],
  ),
  Lesson(
    38,
    'שלוש ושש נקודות',
    Weight.must,
    'הרצאה 12, מטלה 4',
    goal: r'לחשב DFT עם $N=3$ ו-$N=6$, כולל האות שחזר מההרצאה למבחן.',
    exams: ['2026 מועד ב, שאלה 2'],
    cover: _box,
    cards: [
      LessonCard('שלוש נקודות', [
        P(r'שורשי היחידה הם 1 ועוד זוג צמוד. מטלה 4, שאלה 3, עם $\{\underset{\uparrow}{1},2,3\}$:'),
        Steps([
          Step(r'$k=0$: הסכום הוא 6.'),
          Step(
            r'$k=1$. המקדמים הם $1$, $-\frac12-\frac{\sqrt3}2j$, $-\frac12+\frac{\sqrt3}2j$:',
            r'1+\big({-}1-\sqrt3j\big)+\Big({-}\tfrac32+\tfrac{3\sqrt3}2j\Big)',
          ),
          Step('מחברים:', r'-\tfrac32+\tfrac{\sqrt3}2j'),
          Step(
            'גודל וזווית, ברביע השני:',
            r'\sqrt{\tfrac94+\tfrac34}=\sqrt3\qquad\mathrm{Arg}=\tfrac{5\pi}6',
          ),
          Step(r'$k=2$ הוא הצמוד.'),
        ]),
        Dft('x', Sig([1, 2, 3]), from: -3, to: 5),
      ], mark: Mark.exercise),
      LessonCard('שש נקודות', [
        P('שישה שורשים, כל 60 מעלות, עם כיוון השעון:'),
        Plane(
          size: 1.5,
          circle: 1,
          dots: [
            Dot(1, 0, r'\zeta_0', Role.input, false),
            Dot(0.5, -_root3 / 2, r'\zeta_1', Role.input, false),
            Dot(-0.5, -_root3 / 2, r'\zeta_2', Role.input, false),
            Dot(-1, 0, r'\zeta_3', Role.input, false),
            Dot(-0.5, _root3 / 2, r'\zeta_4', Role.input, false),
            Dot(0.5, _root3 / 2, r'\zeta_5', Role.input, false),
          ],
        ),
        P(r'לפי $k$ מדלגים על המעגל: ב-$k=1$ צעד אחד בכל דגימה, ב-$k=2$ שני צעדים, ב-$k=3$ שלושה.'),
      ]),
      LessonCard('מתוך 2026 מועד ב, שאלה 2א', [
        P(
          r'ה-DFT של $\{\underset{\uparrow}{1},1,1,1,0,0\}$. אותו אות בדיוק הופיע בהרצאות 12 ו-14.',
        ),
        Steps([
          Step(r'$k=0$: ארבע דגימות של 1, ולכן 4.'),
          Step(
            r'$k=1$, ארבעה צעדים ראשונים על המעגל. $1$ ו-$-1$ מתבטלים, וגם החצאים:',
            r'1+\big(\tfrac12-\tfrac{\sqrt3}2j\big)+\big({-}\tfrac12-\tfrac{\sqrt3}2j\big)-1=-\sqrt3j',
          ),
          Step(
            r'$k=2$, קפיצות של שניים. אחרי שלוש קפיצות הסיבוב נסגר והסכום 0. נשארת הדגימה הרביעית:',
            r'1+\zeta_2+\zeta_4+1=1',
          ),
          Step(r'$k=3$, סימנים מתחלפים:', r'1-1+1-1=0'),
          Step(r'$k=4,5$ הם הצמודים של $k=2,1$: 1 ו-$\sqrt3j$.'),
        ]),
        Dft('x', _box, from: -3, to: 6),
        Shot('l12_values', 'הרצאה 12, עמוד 1'),
      ], mark: Mark.exam),
      LessonCard('אותו דבר בנוסחה אחת', [
        P('הסכום הוא טור הנדסי עם ארבעה איברים, ולכן אפשר לסגור אותו:'),
        Steps([
          Step(r'המנה היא $q=e^{-\frac{\pi k}3j}$:', r'\sum_{n=0}^{3}q^n=\frac{1-q^4}{1-q}'),
          Step(
            r'מוציאים מכל אחד חצי זווית, $1-e^{-\theta j}=2j\sin\frac\theta2\,e^{-\frac\theta2j}$:',
            r'\frac{\sin\frac{2\pi k}3}{\sin\frac{\pi k}6}\cdot\frac{e^{-\frac{2\pi k}3j}}{e^{-\frac{\pi k}6j}}',
          ),
          Step(
            r'במעריכית נשאר $-\frac{\pi k}2j$, כלומר חזקה של $-j$:',
            r'\mathcal F_x[k]=(-j)^k\,\frac{\sin\frac{2\pi k}3}{\sin\frac{\pi k}6}',
          ),
        ]),
        P(r'ב-$k=0$ המכנה מתאפס, ולכן שם משתמשים בסכום: 4.'),
      ]),
      LessonCard('ריפוד באפסים', [
        P(r'אותו $\{1,2,3\}$, אבל עם שלושה אפסים אחריו ו-$N=6$. מטלה 4, שאלה 3:'),
        Dft('z', Sig([1, 2, 3, 0, 0, 0]), from: -6, to: 11),
        Grid(
          [
            [r'$k$', '0', '1', '2', '3'],
            [
              r'$\mathcal F_z[k]$',
              '6',
              r'$\tfrac12-\tfrac{5\sqrt3}2j$',
              r'$-\tfrac32+\tfrac{\sqrt3}2j$',
              '2',
            ],
          ],
          flex: [1.3, 0.6, 1.6, 1.8, 0.6],
        ),
        P(
          r'במקומות הזוגיים יש בדיוק את ה-DFT מ-$N=3$. ביניהם נוספו ערכים חדשים: האפסים נותנים ציר תדר צפוף יותר.',
        ),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'n3-root',
        r'מהו $\zeta_1$ כאשר $N=3$?',
        options: [
          r'$-\frac12-\frac{\sqrt3}2j$',
          r'$-\frac12+\frac{\sqrt3}2j$',
          r'$\frac12-\frac{\sqrt3}2j$',
          r'$-j$',
        ],
        answer: 0,
        why: r'$e^{-\frac{2\pi}3j}$: סיבוב של 120 מעלות עם כיוון השעון.',
        traps: {1: r'זה $\zeta_2$.', 2: r'זה $\zeta_1$ של $N=6$.', 3: r'זה $\zeta_1$ של $N=4$.'},
      ),
      Question(
        'n3-f1',
        r'מהו $\mathcal F_x[1]$ של $\{\underset{\uparrow}{1},1,0\}$?',
        options: [
          r'$\frac12-\frac{\sqrt3}2j$',
          r'$\frac12+\frac{\sqrt3}2j$',
          r'$2$',
          r'$-\frac12-\frac{\sqrt3}2j$',
        ],
        answer: 0,
        why: r'$1+\zeta_1=1-\frac12-\frac{\sqrt3}2j$.',
        traps: {2: r'זה $\mathcal F_x[0]$.', 3: r'שכחת את $x[0]$.'},
      ),
      Question(
        'n6-f3',
        r'מהו $\mathcal F_x[3]$ של $\{\underset{\uparrow}{1},2,0,0,0,1\}$?',
        options: [r'$-2$', r'$4$', r'$0$', r'$2$'],
        answer: 0,
        why: r'ב-$k=3$ הסימנים מתחלפים: $1-2-1=-2$.',
        traps: {1: r'זה $\mathcal F_x[0]$.', 2: r'$x[5]$ במקום אי-זוגי, ולכן גם הוא במינוס.'},
      ),
      Question(
        'n6-mag1',
        r'מהו $|\mathcal F_x[1]|$ של $\{\underset{\uparrow}{1},1,1,1,0,0\}$?',
        options: [r'$\sqrt3$', '4', '1', '2'],
        answer: 0,
        why: r'$\mathcal F_x[1]=-\sqrt3j$.',
      ),
      Question(
        'n6-f5',
        r'מהו $\mathcal F_x[5]$ של $\{\underset{\uparrow}{1},1,1,1,0,0\}$?',
        options: [r'$\sqrt3j$', r'$-\sqrt3j$', r'$1$', r'$0$'],
        answer: 0,
        why: r'$\mathcal F_x[5]$ הוא הצמוד של $\mathcal F_x[1]=-\sqrt3j$.',
        traps: {1: r'זה $\mathcal F_x[1]$.', 2: r'זה $\mathcal F_x[2]$ ו-$\mathcal F_x[4]$.'},
      ),
      Question(
        'n6-pad',
        r'מוסיפים ל-$\{a,b,c\}$ שלושה אפסים ומחשבים DFT עם $N=6$. לאיזה ערך של ה-DFT עם $N=3$ שווה $\mathcal F[4]$?',
        options: [r'$k=2$', r'$k=4$', r'$k=1$', 'לאף אחד'],
        answer: 0,
        why: r'$e^{-2\pi\frac{4n}6j}=e^{-2\pi\frac{2n}3j}$.',
      ),
    ],
    summary: 'עושים צעדים על מעגל היחידה, צעד לכל דגימה, וסוכמים. סיבוב שנסגר נותן 0, וזה חוסך את רוב החשבון.',
    formulas: [
      r'\mathcal F_x[k]=(-j)^k\,\frac{\sin\frac{2\pi k}3}{\sin\frac{\pi k}6}',
      r'1-e^{-\theta j}=2j\sin\tfrac\theta2\,e^{-\frac\theta2j}',
    ],
  ),
  Lesson(
    39,
    'ליניאריות, מחזוריות והזזה',
    Weight.must,
    'הרצאות 12–13, מטלה 4',
    goal: 'להשתמש בתכונות של ה-DFT כדי לחסוך חישוב, ובעיקר בהזזה.',
    cover: Sig([0, 1, 1, 1, 1, 0]),
    cards: [
      LessonCard('שלוש תכונות', [
        P('**ליניאריות.** DFT של צירוף הוא צירוף של DFT-ים, כשהמחזור משותף:'),
        M(r'\mathcal F_{ax+by}[k]=a\mathcal F_x[k]+b\mathcal F_y[k]'),
        P(
          r'זה פשוט לפצל את הסכום של ה-DFT לשני סכומים. אם $x$ ו-$y$ חוזרים כל $N$, גם $ax+by$ חוזר כל $N$. אבל המחזור הקצר ביותר יכול להתקצר, כאן מ-4 ל-2:',
        ),
        M(r'\{1,-1,0,1\}+\{1,2,2,0\}=\{2,1,2,1\}'),
        P('**מחזוריות.** גם ה-DFT חוזר על עצמו, עם אותו מחזור:'),
        M(r'\mathcal F_x[k+N]=\mathcal F_x[k]'),
        P('**הזזה.** הזזה בזמן מסובבת כל ערך, ולא משנה את הגודל שלו:'),
        M(r'\mathcal F_{\hat x_a}[k]=e^{-2\pi\frac{ka}Nj}\,\mathcal F_x[k]'),
        Shot('l12_properties', 'הרצאה 12, עמוד 2', caption: 'כל התכונות, כולל אלה של השיעור הבא'),
      ], mark: Mark.theorem),
      LessonCard('למה הוא מחזורי', [
        Steps([
          Step(
            r'מציבים $k+N$:',
            r'e^{-2\pi\frac{(k+N)n}Nj}=e^{-2\pi\frac{kn}Nj}\cdot e^{-2\pi nj}',
          ),
          Step(r'הגורם הימני הוא סיבוב שלם, כי $n$ שלם:', r'e^{-2\pi nj}=1'),
          Step('לכן כל מחובר בסכום לא השתנה.'),
        ]),
        P(
          r'**שימוש:** כדי למצוא $\mathcal F_x[20]$ כשהמחזור הוא 6, מחסירים 6 עד שנכנסים לתחום: $20-18=2$.',
        ),
        P(
          r'**והסכום עצמו?** מותר לסכום מכל נקודת התחלה, כי כשמזיזים את ההתחלה צעד אחד, $x[0]$ יוצא ו-$x[N]$ נכנס, והם שווים. זו שאלה 4 במטלה 4.',
        ),
        M(r'\sum_{n=0}^{N-1}x[n]=\sum_{n=a}^{a+N-1}x[n]'),
      ], mark: Mark.theorem),
      LessonCard('הזזה היא סיבוב', [
        P(
          r'הערך $\mathcal F_x[1]=-\sqrt3j$ של $\{1,1,1,1,0,0\}$. מזיזים את האות ורואים לאן הוא הולך:',
        ),
        Plane(
          moving: _turned,
          size: 2.5,
          circle: _root3,
          knobs: [Knob('a', 0, 6, 1)],
          say: _turnedSay,
        ),
        P(r'ב-$k=2$ אותה הזזה הייתה מסובבת פי 2, וב-$k=0$ היא לא מסובבת בכלל.'),
      ]),
      LessonCard('ההוכחה', [
        Steps([
          Step(
            'לפי ההגדרה:',
            r'\mathcal F_{\hat x_a}[k]=\sum_{n=0}^{N-1}x[n-a]\,e^{-2\pi\frac{kn}Nj}',
          ),
          Step(r'מחליפים משתנה, $m=n-a$:', r'\sum_{m=-a}^{N-1-a}x[m]\,e^{-2\pi\frac{k(m+a)}Nj}'),
          Step(
            r'מה שלא תלוי ב-$m$ יוצא החוצה:',
            r'e^{-2\pi\frac{ka}Nj}\sum_{m=-a}^{N-1-a}x[m]\,e^{-2\pi\frac{km}Nj}',
          ),
          Step(r'נשאר סכום על מחזור שלם, וההתחלה לא משנה. לכן הוא $\mathcal F_x[k]$.'),
        ]),
      ], mark: Mark.theorem),
      LessonCard('המלבן המוזז מהרצאה 13', [
        P(
          r'$y=\hat x_1$, כלומר $\{\underset{\uparrow}{0},1,1,1,1,0\}$. לא מחשבים מחדש, רק מסובבים ב-$-\frac{\pi k}3$:',
        ),
        Grid(
          [
            [r'$k$', '0', '1', '2', '3'],
            ['גודל', '4', r'$\sqrt3$', '1', '0'],
            [r'Arg של $x$', '0', r'$-\tfrac\pi2$', '0', '0'],
            [r'Arg של $y$', '0', r'$-\tfrac{5\pi}6$', r'$-\tfrac{2\pi}3$', '0'],
          ],
          flex: [2, 1, 1, 1, 1],
        ),
        Dft('y', Sig([0, 1, 1, 1, 1, 0]), from: -6, to: 12),
        Shot('l13_values', 'הרצאה 13, עמוד 1'),
      ], mark: Mark.example),
      LessonCard('אותו רעיון במטלה', [
        P(
          r'מטלה 4, שאלה 3: $x=\{\underset{\uparrow}{1},2,3\}$ ו-$y=\{\underset{\uparrow}{3},1,2\}$, שניהם עם $N=3$.',
        ),
        P(r'כשהאות מחזורי, מה שיוצא מימין נכנס משמאל. לכן $y=\hat x_1$.'),
        Steps([
          Step(
            r'מהשיעור הקודם $\mathcal F_x[1]=\sqrt3e^{\frac{5\pi}6j}$. מסובבים:',
            r'\sqrt3e^{\frac{5\pi}6j}\cdot e^{-\frac{2\pi}3j}=\sqrt3e^{\frac\pi6j}',
          ),
          Step('בקרטזית:', r'\mathcal F_y[1]=\tfrac32+\tfrac{\sqrt3}2j'),
          Step('בדיקה ישירה מההגדרה:', r'3+1\cdot\zeta_1+2\cdot\zeta_2=\tfrac32+\tfrac{\sqrt3}2j'),
        ]),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'sh-mag',
        r'מזיזים אות ב-3 דגימות. מה קורה ל-$|\mathcal F[k]|$?',
        options: ['לא משתנה', 'זז ב-3', 'נכפל ב-3', r'תלוי ב-$k$'],
        answer: 0,
        why: r'הכפל הוא במספר שגודלו 1, ולכן רק הפאזה משתנה.',
        traps: {1: 'האות זז בזמן. ציר התדר לא זז.'},
      ),
      Question(
        'sh-factor',
        r'$N=8$ והזזה של $a=2$. במה נכפל $\mathcal F_x[1]$?',
        options: [r'$-j$', r'$j$', r'$-1$', r'$e^{-\frac\pi4j}$'],
        answer: 0,
        why: r'$e^{-2\pi\frac{1\cdot2}8j}=e^{-\frac\pi2j}=-j$.',
        traps: {1: 'בחזקה יש מינוס.', 3: r'זו הזזה של $a=1$.'},
      ),
      Question(
        'per-wrap',
        r'$N=6$ והערכים $\mathcal F_x[0],\dots,\mathcal F_x[5]$ הם $4,\,-\sqrt3j,\,1,\,0,\,1,\,\sqrt3j$. מהו $\mathcal F_x[13]$?',
        options: [r'$-\sqrt3j$', r'$\sqrt3j$', '1', '0'],
        answer: 0,
        why: r'$13=2\cdot6+1$, ולכן זה $\mathcal F_x[1]$.',
        traps: {1: r'זה $\mathcal F_x[5]$, כלומר גם $\mathcal F_x[11]$.'},
      ),
      Question(
        'lin-mix',
        r'$\mathcal F_x[1]=1+j$ ו-$\mathcal F_y[1]=-2j$. מהו $\mathcal F_{2x+3y}[1]$?',
        options: [r'$2-4j$', r'$2+8j$', r'$1-j$', r'$2-6j$'],
        answer: 0,
        why: r'$2(1+j)+3(-2j)=2-4j$.',
      ),
      Question(
        'sh-cyclic',
        r'אות מחזורי עם $N=4$ ניתן על ידי $\{\underset{\uparrow}{1},2,3,4\}$. מהן ארבע הדגימות של $\hat x_1$ מ-$n=0$?',
        options: [r'$4,1,2,3$', r'$2,3,4,1$', r'$0,1,2,3$', r'$1,2,3,4$'],
        answer: 0,
        why: r'$\hat x_1[0]=x[-1]=x[3]=4$.',
        traps: {
          1: r'זו הזזה שמאלה, $x[n+1]$.',
          2: 'באות מחזורי לא נכנס 0, נכנסת הדגימה מהצד השני.',
        },
      ),
      Question(
        'sum-window',
        r'אות מחזורי עם $N=4$ ניתן על ידי $\{\underset{\uparrow}{1},2,3,4\}$. כמה זה $x[5]+x[6]+x[7]+x[8]$?',
        options: ['10', '26', '9', '14'],
        answer: 0,
        why: 'כל ארבע דגימות רצופות נותנות את אותו סכום.',
      ),
    ],
    summary: 'הזזה בזמן היא סיבוב בתדר: הגודל נשאר, והפאזה יורדת בקצב שגדל עם k. מחוץ לתחום פשוט מחסירים N.',
    formulas: [
      r'\mathcal F_{\hat x_a}[k]=e^{-2\pi\frac{ka}Nj}\,\mathcal F_x[k]',
      r'\mathcal F_x[k+N]=\mathcal F_x[k]',
    ],
  ),
  Lesson(
    40,
    'סימטריה וציור על טווח רחב',
    Weight.must,
    'הרצאות 12–13, מטלה 4',
    goal: 'לצייר גודל ופאזה על כל טווח מתוך מעט ערכים. זו שאלה קבועה במבחן.',
    exams: ['2025 מועד א, שאלה 2', '2025 מועד ב, שאלה 3', '2026 מועד א, שאלה 3'],
    cover: Sig([3, 2, 1, 3, 2, 2, 3, 1, 2, 3], 0),
    cards: [
      LessonCard('אות ממשי, ספקטרום סימטרי', [
        P(r'כשכל הדגימות של $x$ ממשיות:'),
        M(r'\mathcal F_x[-k]=\overline{\mathcal F_x[k]}'),
        P(r'כי הצמוד נכנס לתוך הסכום, הופך את סימן המעריך, ולא משנה את $x[n]$ הממשי:'),
        M(
          r'\overline{\sum_nx[n]e^{-2\pi\frac{kn}Nj}}=\sum_nx[n]e^{2\pi\frac{kn}Nj}=\mathcal F_x[-k]',
        ),
        P('צמוד שומר על הגודל והופך את הזווית, ולכן:'),
        P('**הגודל זוגי:** תמונת ראי משני צידי האפס.'),
        P(r'**הפאזה אי-זוגית:** תמונת ראי הפוכה בסימן.'),
        P('עם המחזוריות מקבלים גם את הצורה הנוחה:'),
        M(r'\mathcal F_x[N-k]=\overline{\mathcal F_x[k]}'),
      ], mark: Mark.theorem),
      LessonCard('כמה ערכים מספיקים', [
        P(r'רק $0\le k\le\lfloor\frac N2\rfloor$. את כל השאר משלימים.'),
        Grid([
          [r'$N$', 'צריך', 'משלימים'],
          ['4', '0, 1, 2', '3'],
          ['6', '0, 1, 2, 3', '4, 5'],
          ['9', '0, 1, 2, 3, 4', '5, 6, 7, 8'],
        ]),
        P(r'לכן במבחן נותנים רק חצי: ל-$N=9$ חמישה ערכים, ל-$N=4$ שלושה.'),
        P(
          r'ועוד מסקנה: $\mathcal F_x[0]$ שווה לצמוד של עצמו, ולכן הוא חייב להיות ממשי. כש-$N$ זוגי, גם $\mathcal F_x[\frac N2]$.',
        ),
        P(
          r'כשמציירים מחזור אחד סביב האפס, הטווח הוא $[-\frac N2+1,\frac N2]$ ל-$N$ זוגי, ו-$[-\frac{N-1}2,\frac{N-1}2]$ ל-$N$ אי-זוגי.',
        ),
      ]),
      LessonCard('מטלה 4, שאלה 5', [
        P(r'אות ממשי עם $N=9$. הערכים מ-$k=0$ עד 4 הם'),
        M(r'3,\quad\sqrt3-j,\quad2-2j,\quad-1,\quad1+\sqrt3j'),
        P(r'לצייר על $[-8,15]$.'),
        Steps([
          Step(r'גדלים: $3,\,2,\,2\sqrt2,\,1,\,2$.'),
          Step(r'פאזות: $0,\,-\frac\pi6,\,-\frac\pi4,\,\pi,\,\frac\pi3$.'),
          Step(r'משקפים שמאלה, $k=-1$ עד $-4$: אותם גדלים, פאזות הפוכות בסימן.'),
          Step(r'עכשיו יש מחזור שלם, מ-$-4$ עד 4. מעתיקים אותו ב-9 מקומות ימינה ושמאלה.'),
        ]),
        Dft.given('x', 9, _sheet9, from: -8, to: 15),
      ], mark: Mark.exercise),
      LessonCard('המלכודת של מספר שלילי', [
        P(r'בגרף הקודם $\mathcal F_x[3]=-1$, ולכן הפאזה ב-$k=3$ היא $\pi$. ומה ב-$k=-3$?'),
        P(
          r'לפי האי-זוגיות היה יוצא $-\pi$. אבל הצמוד של $-1$ הוא $-1$, והתחום הוא $(-\pi,\pi]$. לכן הפאזה היא $\pi$ **בשני הצדדים**.',
        ),
        P(r'גם המרצה מציין זאת: הפאזה אי-זוגית, חוץ מהמקומות שבהם הערך ממשי שלילי.'),
      ], mark: Mark.tip),
      LessonCard('מתוך 2026 מועד א, שאלה 3א', [
        P(
          r'אות ממשי עם $N=4$ ו-$\mathcal F_x[0]=8$, $\mathcal F_x[1]=3+j$, $\mathcal F_x[2]=2$. לצייר על $[-4,4]$.',
        ),
        Steps([
          Step(r'משלימים: $\mathcal F_x[3]=\overline{3+j}=3-j$.'),
          Step('גודל:', r'|3+j|=\sqrt{10}\approx3.16'),
          Step('פאזה:', r'\mathrm{Arg}(3+j)=\arctan\tfrac13\approx0.32'),
          Step(r'$\mathcal F_x[4]=\mathcal F_x[-4]=\mathcal F_x[0]=8$. קל לשכוח את הקצוות.'),
        ]),
        Dft.given('x', 4, [(8, 0), (3, 1), (2, 0)], from: -4, to: 4),
      ], mark: Mark.exam),
      LessonCard('אות זוגי נותן ספקטרום ממשי', [
        P(r'מטלה 4, שאלה 6: אם $x$ ממשי וגם $x[-n]=x[n]$, אז כל ערכי ה-DFT ממשיים.'),
        Steps([
          Step(
            r'מחליפים $n$ ב-$-n$ בהגדרה. מותר, כי סוכמים מחזור שלם:',
            r'\mathcal F_x[k]=\sum_nx[-n]\,e^{2\pi\frac{kn}Nj}',
          ),
          Step(r'האות זוגי, ולכן $x[-n]=x[n]$, ונשאר $\mathcal F_x[-k]$.'),
          Step(
            'האות ממשי, ולכן זה הצמוד. מספר ששווה לצמוד שלו הוא ממשי:',
            r'\mathcal F_x[k]=\overline{\mathcal F_x[k]}',
          ),
        ]),
        P(r'למשל $\{\underset{\uparrow}{3},1,0,1\}$ נותן $5,3,1,3$.'),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'sym-conj',
        r'אות ממשי, $N=9$, $\mathcal F_x[2]=2-2j$. מהו $\mathcal F_x[7]$?',
        options: [r'$2+2j$', r'$2-2j$', r'$-2+2j$', r'$-2-2j$'],
        answer: 0,
        why: r'$\mathcal F_x[9-2]=\overline{\mathcal F_x[2]}$.',
        traps: {2: 'צמוד הופך רק את הסימן של החלק המדומה.'},
      ),
      Question(
        'sym-phase',
        r'אות ממשי, $\mathcal F_x[4]=1+\sqrt3j$. מה הפאזה ב-$k=-4$?',
        options: [r'$-\frac\pi3$', r'$\frac\pi3$', r'$\frac{2\pi}3$', r'$-\frac\pi6$'],
        answer: 0,
        why: r'$\mathrm{Arg}(1+\sqrt3j)=\frac\pi3$, ובצד השני הסימן מתהפך.',
      ),
      Question(
        'sym-pi',
        r'אות ממשי, $N=9$, $\mathcal F_x[3]=-1$. מה הפאזה ב-$k=6$?',
        options: [r'$\pi$', r'$-\pi$', r'$0$', r'$\frac\pi2$'],
        answer: 0,
        why: r'$\mathcal F_x[6]=\overline{-1}=-1$, והפאזה של $-1$ היא $\pi$.',
        traps: {1: r'$-\pi$ לא בתחום $(-\pi,\pi]$.'},
      ),
      Question(
        'sym-count',
        r'אות ממשי עם $N=10$. כמה ערכי DFT, החל מ-$k=0$, מספיקים כדי לדעת את כולם?',
        options: ['6', '5', '10', '9'],
        answer: 0,
        why: r'$k=0,1,2,3,4,5$, כי $\lfloor\frac{10}2\rfloor=5$.',
        traps: {1: r'שכחת את $k=0$ או את $k=5$.'},
      ),
      Question(
        'sym-wide',
        r'אות ממשי, $N=9$, $\mathcal F_x[4]=1+\sqrt3j$. מהו $\mathcal F_x[14]$?',
        options: [r'$1-\sqrt3j$', r'$1+\sqrt3j$', r'$-1+\sqrt3j$', r'$-1-\sqrt3j$'],
        answer: 0,
        why: r'$14-9=5$, ו-$\mathcal F_x[5]=\overline{\mathcal F_x[4]}$.',
      ),
      Question(
        'sym-f0',
        r'איזה מספר **לא** יכול להיות $\mathcal F_x[0]$ של אות ממשי?',
        options: [r'$\sqrt3-j$', r'$-7$', r'$0$', r'$\sqrt3$'],
        answer: 0,
        why: r'$\mathcal F_x[0]$ הוא סכום הדגימות, ולכן הוא ממשי.',
      ),
      Question(
        'sym-even',
        r'$x$ ממשי ומקיים $x[-n]=x[n]$. מה אפשר לומר על ה-DFT שלו?',
        options: ['כל הערכים ממשיים', 'כל הערכים חיוביים', 'כל הערכים מדומים', 'כל הערכים שווים'],
        answer: 0,
        why: r'כל ערך שווה לצמוד שלו.',
        traps: {1: r'ממשי יכול להיות שלילי, ואז הפאזה היא $\pi$.'},
      ),
    ],
    summary: 'באות ממשי משקפים: גודל זוגי, פאזה אי-זוגית. אחר כך משכפלים כל N. ערך ממשי שלילי הוא פאזה π בשני הצדדים.',
    formulas: [
      r'\mathcal F_x[-k]=\mathcal F_x[N-k]=\overline{\mathcal F_x[k]}',
      r'0\le k\le\lfloor\tfrac N2\rfloor',
    ],
  ),
  Lesson(
    41,
    'פרסבל ורכבת הלמים',
    Weight.useful,
    'הרצאות 11–12, מטלה 4',
    goal: 'לבדוק DFT בשורה אחת, ולהכיר ארבעה זוגות של אות וספקטרום.',
    cover: Sig([1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1]),
    cards: [
      LessonCard('זהות פרסבל', [
        P('האנרגיה של מחזור אחד יוצאת אותו דבר בזמן ובתדר, עד כדי חלוקה ב-N:'),
        M(r'\sum_{n=0}^{N-1}|x[n]|^2=\frac1N\sum_{k=0}^{N-1}|\mathcal F_x[k]|^2'),
        P(r'מטלה 4 מבקשת לבדוק את זה על $\{1,2,3\}$:'),
        M(r'1+4+9=14'),
        M(r'\tfrac13(36+3+3)=14'),
        P(r'וגם על $\{1,2,3,0,0,0\}$ עם $N=6$. אותה אנרגיה:'),
        M(r'\tfrac16(36+19+3+4+3+19)=\tfrac{84}6=14'),
      ], mark: Mark.theorem),
      LessonCard('לבדוק את עצמך במבחן', [
        P(r'חישבת DFT של $\{1,-1,3,1\}$ וקיבלת $4,\,-2+2j,\,4,\,-2-2j$. האם זה נכון?'),
        M(r'1+1+9+1=12'),
        M(r'\tfrac14(16+8+16+8)=12'),
        P('עשרים שניות, ורוב טעויות החישוב נתפסות. רק טעויות פאזה חומקות, כי פרסבל רואה רק גדלים.'),
      ], mark: Mark.tip),
      LessonCard('למה זה נכון', [
        Steps([
          Step(
            r'כותבים $|\mathcal F_x[k]|^2$ בתור ערך כפול הצמוד שלו, ופותחים את שני הסכומים:',
            r'\sum_k\sum_n\sum_mx[n]\overline{x[m]}\,e^{-2\pi\frac{k(n-m)}Nj}',
          ),
          Step(
            r'סוכמים קודם על $k$. כש-$n\ne m$ זה סיבוב שלם על מעגל היחידה, ויוצא 0. כש-$n=m$ כל המחוברים 1, ויוצא $N$.',
          ),
          Step(r'נשארו רק המחוברים עם $n=m$:', r'N\sum_n|x[n]|^2'),
        ]),
        P(r'הצעד השני הוא הלב של כל הפרק: סכום של שורשי יחידה הוא 0, אלא אם כולם 1.'),
      ], mark: Mark.theorem),
      LessonCard('אות קבוע', [
        P(r'אם $x[n]=1$ לכל $n$:'),
        M(r'\mathcal F_x[k]=\begin{cases}N&N\mid k\\0&\text{else}\end{cases}'),
        Steps([
          Step(
            r'טור הנדסי עם המנה $q=e^{-2\pi\frac kNj}$:',
            r'\sum_{n=0}^{N-1}q^n=\frac{1-q^N}{1-q}',
          ),
          Step(
            r'$q^N$ הוא $k$ סיבובים שלמים, כלומר 1, ולכן המונה 0. כש-$N\mid k$ גם $q$ עצמו הוא 1, ואז סוכמים $N$ פעמים 1.',
          ),
        ]),
        P(r'הגיוני: אות קבוע הוא כולו DC, ולכן יש ערך רק ב-$k=0$ ובחזרות שלו.'),
        Shot('l11_constant', 'הרצאה 11, עמוד 3'),
        P('זה נקרא **רכבת הלמים**: הלם אחד בכל מחזור.'),
      ], mark: Mark.example),
      LessonCard('רכבת פולסים', [
        P(r'מטלה 4, שאלה 7: $M$ דגימות של 1 ואחריהן אפסים, במחזור $N$. מזיזים את $M$, כאן $N=16$:'),
        Graph(
          [Trace('x[n]', Role.input, _train, every: everyOne)],
          x: Ruler(0, 16, step: 4),
          y: Ruler(0, 1),
          knobs: [Knob('M', 1, 16, 4)],
        ),
      ], mark: Mark.exercise),
      LessonCard('הספקטרום של רכבת פולסים', [
        Graph(
          [Trace(r'|\mathcal F_x[k]|', Role.output, _trainDft, every: everyOne)],
          x: Ruler(-8, 8, step: 4),
          y: Ruler(0, 16, step: 4),
          knobs: [Knob('M', 1, 16, 4)],
          say: _trainSay,
        ),
        P('הנוסחה, מאותו טור הנדסי של השיעור על שש נקודות:'),
        M(r'\mathcal F_x[k]=\frac{\sin\frac{\pi kM}N}{\sin\frac{\pi k}N}\,e^{-\frac{\pi(M-1)k}Nj}'),
        P(
          r'וכש-$N\mid k$ פשוט $M$. פולס צר נותן ספקטרום רחב, ולהפך. הכלל הזה יסביר את הזליגה בפרק הבא.',
        ),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'pv-energy',
        r'כמה זה $\sum_{k=0}^{3}|\mathcal F_x[k]|^2$ עבור $\{\underset{\uparrow}{1},0,-1,2\}$?',
        options: ['24', '6', '4', '16'],
        answer: 0,
        why: r'האנרגיה בזמן היא $1+0+1+4=6$, ובתדר היא גדולה פי $N=4$.',
        traps: {1: 'זו האנרגיה בזמן.', 2: r'זה $|\mathcal F_x[0]|^2$.'},
      ),
      Question(
        'pv-missing',
        r'$N=4$, האנרגיה בזמן היא 12, והגדלים הם $6,\,2,\,?,\,2$. מה חסר?',
        options: ['2', '4', '0', '6'],
        answer: 0,
        why: r'$4\cdot12=48$, ו-$48-36-4-4=4=2^2$.',
        traps: {1: 'זה הריבוע. צריך שורש.'},
      ),
      Question(
        'const-f0',
        r'$x[n]=5$ לכל $n$, ו-$N=8$. מהו $\mathcal F_x[0]$?',
        options: ['40', '5', '8', '0'],
        answer: 0,
        why: 'סכום של שמונה דגימות, כל אחת 5.',
      ),
      Question(
        'const-f3',
        r'$x[n]=5$ לכל $n$, ו-$N=8$. מהו $\mathcal F_x[3]$?',
        options: ['0', '5', '40', '15'],
        answer: 0,
        why: 'סכום של כל שורשי היחידה הוא 0.',
      ),
      Question(
        'impulse-dft',
        r'במחזור $N=8$ יש הלם אחד, $x[0]=1$, והשאר אפסים. מהו $|\mathcal F_x[5]|$?',
        options: ['1', '0', '8', '5'],
        answer: 0,
        why: r'בסכום נשאר רק $x[0]\cdot1$. להלם יש אותה כמות מכל תדר.',
      ),
      Question(
        'pulse-zero',
        r'רכבת פולסים עם $M=4$ ו-$N=12$. מהו ה-$k$ החיובי הראשון שבו $\mathcal F_x[k]=0$?',
        options: ['3', '4', '12', '6'],
        answer: 0,
        why: r'$\sin\frac{\pi k\cdot4}{12}=0$ כאשר $\frac k3$ שלם.',
      ),
    ],
    summary: 'האנרגיה בתדר גדולה פי N מהאנרגיה בזמן, וזו בדיקה מהירה לכל DFT. קבוע והלם הם זוג: מה שצר באחד רחב בשני.',
    formulas: [
      r'\sum_{n=0}^{N-1}|x[n]|^2=\frac1N\sum_{k=0}^{N-1}|\mathcal F_x[k]|^2',
      r'\mathcal F_x[k]=\frac{\sin\frac{\pi kM}N}{\sin\frac{\pi k}N}\,e^{-\frac{\pi(M-1)k}Nj}',
    ],
  ),
  Lesson(
    42,
    'DFT הפוך',
    Weight.must,
    'הרצאה 13',
    goal: 'לחזור מהספקטרום לדגימות, גם כשנותנים רק חצי מהערכים.',
    exams: ['2025 מועד ב, שאלה 3', '2026 מועד א, שאלה 3'],
    cover: Sig([4, 1, 1, 2, 4, 1, 1, 2]),
    cards: [
      LessonCard('הנוסחה', [
        M(r'x[n]=\frac1N\sum_{k=0}^{N-1}\mathcal F_x[k]\,e^{2\pi\frac{kn}Nj}'),
        P('כמעט אותה נוסחה, עם שני הבדלים:'),
        P('**הסימן בחזקה** חיובי, כי עכשיו מסובבים בחזרה.'),
        P(r'**החלוקה ב-$N$**, כי הסכום הלוך ושוב צובר פי $N$.'),
        Shot('l13_idft', 'הרצאה 13, עמוד 2'),
      ], mark: Mark.definition),
      LessonCard('למה חוזרים בדיוק לאותו אות', [
        Steps([
          Step(
            'מציבים את הגדרת ה-DFT בתוך הסכום:',
            r'\frac1N\sum_k\Big(\sum_mx[m]\,e^{-2\pi\frac{km}Nj}\Big)e^{2\pi\frac{kn}Nj}',
          ),
          Step('מחליפים סדר סכימה:', r'\frac1N\sum_mx[m]\sum_ke^{2\pi\frac{k(n-m)}Nj}'),
          Step(r'הסכום הפנימי הוא $N$ כש-$m=n$, ו-0 אחרת. נשאר $x[n]$.'),
        ]),
        P('לכן ה-DFT לא מאבד מידע: N דגימות נכנסות, N ערכים יוצאים, ואפשר לחזור.'),
      ], mark: Mark.theorem),
      LessonCard('מתוך 2026 מועד א, שאלה 3ב', [
        P(
          r'אות ממשי, $N=4$, $\mathcal F_x[0]=8$, $\mathcal F_x[1]=3+j$, $\mathcal F_x[2]=2$. לצייר את $x[n]$ על $[-3,3]$.',
        ),
        Steps([
          Step(r'משלימים $\mathcal F_x[3]=3-j$. עכשיו המקדמים הם $1,j,-1,-j$, בסיבוב ההפוך.'),
          Step(r'$n=0$:', r'\tfrac14(8+3+j+2+3-j)=4'),
          Step(r'$n=1$:', r'\tfrac14\big(8+j(3+j)-2-j(3-j)\big)=\tfrac14(8-1-2-1)=1'),
          Step(r'$n=2$:', r'\tfrac14\big(8-(3+j)+2-(3-j)\big)=1'),
          Step(r'$n=3$:', r'\tfrac14\big(8-j(3+j)-2+j(3-j)\big)=\tfrac14(8+1-2+1)=2'),
          Step('משכפלים שמאלה עם מחזור 4.'),
        ]),
        Stems([
          StemRow('x', Sig([1, 1, 2, 4, 1, 1, 2], -3), Role.output),
        ]),
      ], mark: Mark.exam),
      LessonCard('קיצור לאות ממשי', [
        P(r'הערכים ב-$k$ וב-$N-k$ צמודים, ולכן כל זוג תורם פעמיים את החלק הממשי:'),
        M(
          r'x[n]=\frac1N\Big(\mathcal F_x[0]+2\sum_{k=1}^{(N-1)/2}\mathrm{Re}\big(\mathcal F_x[k]\,e^{2\pi\frac{kn}Nj}\big)\Big)',
        ),
        P(
          r'זה ל-$N$ אי-זוגי. ב-$N$ זוגי מוסיפים גם את $\mathcal F_x[\frac N2](-1)^n$, פעם אחת בלבד.',
        ),
        P(r'בפרט $x[0]$ הוא הסכום של כל הערכים, חלקי $N$.'),
      ], mark: Mark.tip),
      LessonCard('תשע נקודות', [
        P(
          r'הספקטרום ממטלה 4: $3,\,\sqrt3-j,\,2-2j,\,-1,\,1+\sqrt3j$, עם $N=9$. כמה זה $x[0]$ ו-$x[3]$?',
        ),
        Steps([
          Step(
            'ב-0 כל המעריכיות הן 1:',
            r'x[0]=\tfrac19\big(3+2(\sqrt3+2-1+1)\big)=\tfrac{7+2\sqrt3}9\approx1.16',
          ),
          Step(r'ב-3 הסיבוב הוא $2\pi\frac{3k}9=\frac{2\pi k}3$. בצורה מעריכית קל להוסיף זוויות.'),
          Step(r'$k=1$:', r'2\cos\big({-}\tfrac\pi6+\tfrac{2\pi}3\big)=2\cos\tfrac\pi2=0'),
          Step(r'$k=2$:', r'2\sqrt2\cos\big({-}\tfrac\pi4+\tfrac{4\pi}3\big)=-1-\sqrt3'),
          Step(
            r'$k=3$ הוא סיבוב שלם, ולכן $-1$. $k=4$:',
            r'2\cos\big(\tfrac\pi3+\tfrac{8\pi}3\big)=2\cos3\pi=-2',
          ),
          Step('מחברים:', r'x[3]=\tfrac19\big(3+2(-4-\sqrt3)\big)=\tfrac{-5-2\sqrt3}9\approx-0.94'),
        ]),
      ], mark: Mark.example),
      LessonCard('2025 מועד ב, שאלה 3: משהו לא מסתדר', [
        P(r'השאלה נותנת אות **ממשי** עם $N=9$ והערכים'),
        M(r'\sqrt3-j,\quad1+\sqrt3j,\quad-1,\quad2-2j,\quad3'),
        P(
          r'אבל $\mathcal F_x[0]$ הוא סכום הדגימות, ובאות ממשי הוא חייב להיות ממשי. $\sqrt3-j$ לא יכול להיות שם. כנראה הסדר התבלבל: במטלה 4 מופיעים אותם מספרים בסדר תקין.',
        ),
        Steps([
          Step('במבחן כותבים את זה במשפט אחד, ואז ממשיכים לפי הנוסחה.'),
          Step('הצבה ב-0:', r'x[0]=\tfrac19\big(\sqrt3-j+2(1-1+2+3)\big)=\tfrac{10+\sqrt3-j}9'),
          Step(
            'והצבה ב-3:',
            r'x[3]=\tfrac19\big(\sqrt3-j+2({-}2+\tfrac12+2-\tfrac32)\big)=\tfrac{\sqrt3-2-j}9',
          ),
          Step(r'יצאו מספרים מרוכבים, וזה בדיוק הסימן שהנתון לא מתאים לאות ממשי.'),
        ]),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'idft-diff',
        'במה DFT הפוך שונה מ-DFT?',
        options: [
          'בסימן שבחזקה ובחלוקה ב-N',
          'רק בסימן שבחזקה',
          'רק בחלוקה ב-N',
          'הוא מחזיר תמיד מספרים ממשיים',
        ],
        answer: 0,
        why: r'$x[n]=\frac1N\sum\mathcal F_x[k]e^{+2\pi\frac{kn}Nj}$.',
      ),
      Question(
        'idft-x0',
        r'$N=4$, והערכים הם $6,\,1+2j,\,0,\,1-2j$. מהו $x[0]$?',
        options: ['2', '8', '6', '1.5'],
        answer: 0,
        why: r'$\frac14(6+1+2j+0+1-2j)=2$.',
        traps: {1: 'שכחת לחלק ב-4.', 3: r'זה הממוצע של האות, $\frac{\mathcal F_x[0]}N$.'},
      ),
      Question(
        'idft-x1',
        r'$N=4$, והערכים הם $4,\,-2+2j,\,4,\,-2-2j$. מהו $x[1]$?',
        options: [r'$-1$', r'$1$', r'$3$', r'$-4$'],
        answer: 0,
        why: r'$\frac14\big(4+j(-2+2j)-4-j(-2-2j)\big)=\frac{-4}4=-1$.',
        traps: {1: r'זה $x[0]$.', 3: 'שכחת לחלק ב-4.'},
      ),
      Question(
        'idft-flat',
        r'$N=6$ ו-$\mathcal F_x[k]=6$ לכל $k$. מהו האות על $n=0,\dots,5$?',
        options: [r'$6,0,0,0,0,0$', r'$6,6,6,6,6,6$', r'$1,1,1,1,1,1$', r'$1,0,0,0,0,0$'],
        answer: 0,
        why: r'$x[0]=\frac16\cdot36=6$, ובכל מקום אחר סכום שורשי היחידה הוא 0.',
      ),
      Question(
        'idft-dc',
        r'$N=9$ ו-$\mathcal F_x[0]=3$. מה הממוצע של האות?',
        options: [r'$\frac13$', '3', '27', '0'],
        answer: 0,
        why: r'$\mathcal F_x[0]$ הוא סכום הדגימות, והממוצע הוא $\frac39$.',
      ),
      Question(
        'idft-pair',
        r'אות ממשי, $N=4$, $\mathcal F_x[1]=2j$. כמה תורמים יחד $k=1$ ו-$k=3$ ל-$x[1]$?',
        options: [r'$-1$', r'$1$', r'$-\frac12$', r'$0$'],
        answer: 0,
        why: r'$\frac14\cdot2\,\mathrm{Re}(2j\cdot j)=\frac{-4}4=-1$.',
        traps: {2: 'זה רק אחד מהזוג.'},
      ),
    ],
    summary: 'אותו סכום, סיבוב הפוך, חלקי N. באות ממשי משלימים צמודים, וכל זוג תורם פעמיים את החלק הממשי.',
    formulas: [
      r'x[n]=\frac1N\sum_{k=0}^{N-1}\mathcal F_x[k]\,e^{2\pi\frac{kn}Nj}',
      r'\sum_{k=0}^{N-1}e^{2\pi\frac{km}Nj}=\begin{cases}N&N\mid m\\0&\text{else}\end{cases}',
    ],
  ),
  Lesson(
    43,
    'סכום קוסינוסים',
    Weight.must,
    'הרצאות 13–14',
    goal: 'לכתוב אות בדיד מחזורי כסכום של קוסינוסים, ישר מתוך ה-DFT.',
    exams: ['2025 מועד א, שאלה 2', '2026 מועד ב, שאלה 2'],
    cover: Sig([1, 1, 1, 1, 0, 0, 1, 1, 1, 1, 0, 0]),
    cards: [
      LessonCard('המשפט', [
        P(r'$x$ ממשי ומחזורי עם מחזור $N$. מסמנים:'),
        M(
          r'a_k=\frac{|\mathcal F_x[k]|}N\qquad f_k=\frac kN\qquad\varphi_k=\mathrm{Arg}\big(\mathcal F_x[k]\big)',
        ),
        P(r'**$N$ אי-זוגי:**'),
        M(r'x[n]=a_0+\sum_{k=1}^{(N-1)/2}2a_k\cos(2\pi f_kn+\varphi_k)'),
        P(r'**$N$ זוגי:** הסכום עד $\frac N2-1$, ומוסיפים בסוף'),
        M(r'a_{N/2}\cos(\pi n+\varphi_{N/2})'),
        P(r'שני אלה בלי 2: ה-DC, והאחרון ב-$N$ זוגי. (אם $\mathcal F_x[0]<0$, ה-DC שלילי.)'),
        P(r'אפשר גם בלי לקפל, עם כל ה-$k$ ובלי 2. זה פשוט החלק הממשי של ה-DFT ההפוך, כי $x$ ממשי:'),
        M(r'x[n]=a_0+\sum_{k=1}^{N-1}a_k\cos(2\pi f_kn+\varphi_k)'),
      ], mark: Mark.theorem),
      LessonCard('למה פעמיים', [
        P(r'ב-DFT ההפוך, $k$ ו-$N-k$ הם זוג צמוד:'),
        M(
          r'\tfrac1N\big(z\,e^{\theta j}+\bar z\,e^{-\theta j}\big)=\tfrac{2|z|}N\cos(\theta+\mathrm{Arg}\,z)',
        ),
        P(r'ל-$k=0$ אין בן זוג. כש-$N$ זוגי, גם ל-$k=\frac N2$ אין, כי $N-\frac N2=\frac N2$.'),
        P(
          r'למשל $\cos(\pi n)$, כלומר $\{\underset{\uparrow}{1},-1\}$ עם $N=2$: ה-DFT הוא $0,2$, ולכן $a_1=\frac22=1$. בלי הכפלה.',
        ),
      ]),
      LessonCard('שני תיקונים קטנים', [
        P(
          r'**במשפט, הרצאה 13:** כתוב $|\mathcal F_x[k]|$ חלקי $n$, ו-"$n$ זוגי". הכוונה ל-$N$. $n$ הוא המקום בזמן ולא יכול להופיע שם.',
        ),
        Shot('l13_theorem', 'הרצאה 13, עמוד 2'),
        P(
          r'**בדוגמה, הרצאה 14:** הפאזות כתובות $\frac\pi2,0,0$ והסכום מתחיל מ-0. צריך $-\frac\pi2,0,0$, והסכום מ-1. התוצאה הסופית בעמוד נכונה.',
        ),
      ], mark: Mark.fix),
      LessonCard('מתוך 2026 מועד ב, שאלה 2ב', [
        P(
          r'לכתוב את $\{\underset{\uparrow}{1},1,1,1,0,0\}$ כסכום קוסינוסים. ה-DFT כבר ידוע: $4,\,-\sqrt3j,\,1,\,0,\,\dots$',
        ),
        Steps([
          Step(r'$a_0$:', r'\tfrac46=\tfrac23'),
          Step(r'$k=1$, תדר $\frac16$, פאזה $-\frac\pi2$:', r'\frac{2\sqrt3}6=\frac1{\sqrt3}'),
          Step(r'$k=2$, תדר $\frac26$, פאזה 0:', r'\tfrac26=\tfrac13'),
          Step(r'$k=3$: הערך 0, ולכן אין מחובר.'),
          Step(
            'התוצאה:',
            r'x[n]=\tfrac23+\tfrac1{\sqrt3}\cos\big(\tfrac{2\pi n}6-\tfrac\pi2\big)+\tfrac13\cos\big(\tfrac{2\pi n}3\big)',
          ),
        ]),
        Shot('l14_sum', 'הרצאה 14, עמוד 1'),
      ], mark: Mark.exam),
      LessonCard('לראות שזה עובר בדגימות', [
        Graph(
          [
            Trace('x[n]', Role.input, _boxAt, every: everyOne),
            Trace('s_K[n]', Role.output, _boxWave),
          ],
          x: Ruler(0, 12, step: 2),
          y: Ruler(-0.5, 1.5, step: 0.5),
          knobs: [Knob('K', 0, 2, 1)],
          say: _boxSay,
        ),
        P(
          r'$s_K$ הוא הממוצע ועוד $K$ גלים. מספיקים שניים, והתוצאה מדויקת. באות בדיד אין גיבס ואין אינסוף גלים.',
        ),
      ]),
      LessonCard('שתי דוגמאות נוספות', [
        P(r'**הרצאה 14:** $\{\underset{\uparrow}{1},2,-1\}$, $N=3$ אי-זוגי.'),
        Steps([
          Step(r'$\mathcal F_x[0]=2$, ו-$k=1$:', r'\mathcal F_x[1]=\tfrac12-\tfrac{3\sqrt3}2j'),
          Step(
            'גודל וזווית:',
            r'\sqrt{\tfrac14+\tfrac{27}4}=\sqrt7\qquad-\arctan(3\sqrt3)\approx-1.38',
          ),
          Step('התוצאה:', r'x[n]=\tfrac23+\tfrac{2\sqrt7}3\cos\big(\tfrac{2\pi n}3-1.38\big)'),
        ]),
        P(
          r'**2025 מועד א, שאלה 2ב:** $\{\underset{\uparrow}{1},-1,3,1\}$, $N=4$. ה-DFT הוא $4,\,-2+2j,\,4$:',
        ),
        M(r'x[n]=1+\sqrt2\cos\big(\tfrac{\pi n}2+\tfrac{3\pi}4\big)+\cos(\pi n)'),
        P(
          r'האחרון בלי 2: $\frac44=1$. בדיקה ב-$n=0$: $1+\sqrt2\cdot\big({-}\frac1{\sqrt2}\big)+1=1$.',
        ),
      ], mark: Mark.example),
    ],
    questions: [
      Question(
        'cs-dc',
        r'$N=4$ ו-$\mathcal F_x[0]=10$. מה הקבוע בסכום הקוסינוסים?',
        options: ['2.5', '5', '10', '40'],
        answer: 0,
        why: r'$a_0=\frac{10}4$, בלי הכפלה ב-2.',
        traps: {1: 'ה-DC לא מוכפל ב-2.'},
      ),
      Question(
        'cs-amp',
        r'$N=4$ ו-$\mathcal F_x[1]=-2+2j$. מה האמפליטודה של הקוסינוס בתדר $\frac14$?',
        options: [r'$\sqrt2$', r'$\frac{\sqrt2}2$', r'$2\sqrt2$', '1'],
        answer: 0,
        why: r'$\frac{2\cdot2\sqrt2}4=\sqrt2$.',
        traps: {1: 'שכחת לכפול ב-2.', 2: r'זה $|\mathcal F_x[1]|$, לפני החלוקה.'},
      ),
      Question(
        'cs-half',
        r'$N=6$ ו-$\mathcal F_x[3]=-12$. איזה מחובר מוסיפים?',
        options: [
          r'$2\cos(\pi n+\pi)$',
          r'$4\cos(\pi n+\pi)$',
          r'$-2\cos(\pi n+\pi)$',
          r'$2\cos(\pi n)$',
        ],
        answer: 0,
        why: r'$k=\frac N2$ בלי הכפלה: $\frac{12}6=2$, והפאזה של מספר שלילי היא $\pi$.',
        traps: {1: r'ל-$k=\frac N2$ אין בן זוג, ולכן לא כופלים ב-2.', 3: r'שכחת את הפאזה $\pi$.'},
      ),
      Question(
        'cs-freq',
        r'$N=6$. מה התדר של הגל שמגיע מ-$k=2$?',
        options: [r'$\frac13$', r'$2$', r'$\frac12$', r'$\frac16$'],
        answer: 0,
        why: r'$f_k=\frac kN=\frac26$.',
      ),
      Question(
        'cs-count',
        r'$N=9$. כמה קוסינוסים לכל היותר יש בסכום, חוץ מהקבוע?',
        options: ['4', '9', '8', '5'],
        answer: 0,
        why: r'$k$ רץ מ-1 עד $\frac{N-1}2=4$.',
      ),
      Question(
        'cs-back',
        r'$x[n]=2+3\cos\big(\frac{2\pi n}5+\frac\pi4\big)$, $N=5$. מהו $\mathcal F_x[1]$?',
        options: [
          r'$7.5e^{\frac\pi4j}$',
          r'$3e^{\frac\pi4j}$',
          r'$15e^{\frac\pi4j}$',
          r'$1.5e^{\frac\pi4j}$',
        ],
        answer: 0,
        why: r'$2a_1=3$, ולכן $|\mathcal F_x[1]|=\frac32\cdot5$.',
        traps: {2: 'שכחת לחלק ב-2.', 3: r'שכחת לכפול ב-$N$.'},
      ),
    ],
    summary: 'מחלקים את הגודל ב-N, מכפילים ב-2, והפאזה היא Arg. רק ה-DC, ובזוגי גם האחרון, נשארים בלי 2.',
    formulas: [
      r'a_k=\frac{|\mathcal F_x[k]|}N\qquad f_k=\frac kN',
      r'x[n]=a_0+\sum_{k=1}^{(N-1)/2}2a_k\cos(2\pi f_kn+\varphi_k)',
      r'+\,a_{N/2}\cos(\pi n+\varphi_{N/2})',
    ],
  ),
]);
