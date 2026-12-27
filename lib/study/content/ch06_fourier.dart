import 'dart:math';

import '../dsp.dart';
import '../model.dart';

const _time = Ruler(0, 2, step: 0.25, name: 't');
const _unit = Ruler(-1, 1, step: 0.5);

double _cos1(double t, List<double> _) => cos(2 * pi * t);
double _cos1sq(double t, List<double> _) => pow(cos(2 * pi * t), 2).toDouble();
double _built(double t, List<double> k) => k[0] + k[1] * cos(4 * pi * t);
String _builtSay(List<double> k) => k[0] == 0.5 && k[1] == 0.5
    ? r'זה בדיוק $\cos^2(2\pi t)$.'
    : 'הקבוע מרים את הגל, והאמפליטודה קובעת כמה הוא מתנדנד סביבו.';

double _lecture9(double t, List<double> _) =>
    (pow(sin(2 * pi * t), 3) + pow(cos(3 * pi * t), 2)).toDouble();

double _product(double t, List<double> k) => cos(2 * pi * k[0] * t) * cos(2 * pi * k[1] * t);
String _productSay(List<double> k) {
  final a = (k[0] - k[1]).abs(), b = k[0] + k[1];
  return 'במכפלה יש שני גלים: ${a == 0 ? 'DC' : '${short(a)} הרץ'} ו-${short(b)} הרץ.';
}

double _amp9(double f, List<double> _) => const [0.5, 0.75, 0.0, 0.5590, 0.0][f.round()];
double _phase9(double f, List<double> _) => const [0.0, -pi / 2, 0.0, 0.4636, 0.0][f.round()];

double _square(double t, List<double> _) => (t + 0.25) % 1 < 0.5 ? 1 : 0;
double _squareAmp(double f, List<double> _) => f == 0 ? 0.5 : (f.round().isOdd ? 2 / (pi * f) : 0);
double _partial(double t, List<double> k) {
  var s = 0.5;
  for (var i = 1; i <= k[0]; i++) {
    s += 2 * (i.isOdd ? 1 : -1) / ((2 * i - 1) * pi) * cos(2 * pi * (2 * i - 1) * t);
  }
  return s;
}

String _partialSay(List<double> k) {
  final m = k[0].round();
  if (m == 0) return 'רק הממוצע: קו ישר בגובה חצי.';
  if (m == 1) return 'הממוצע ועוד גל אחד, ב-1 הרץ.';
  return 'הממוצע ועוד $m גלים. התדר הגבוה ביותר: ${2 * m - 1} הרץ.';
}

String _gibbsSay(List<double> k) {
  var top = 0.0, at = 0.0;
  for (var t = 0.0; t < 0.25; t += 0.0005) {
    final v = _partial(t, k);
    if (v > top) (top, at) = (v, t);
  }
  return 'השיא: ${short(top)}, במרחק ${short(0.25 - at, 3)} שניות מהקפיצה.';
}

double _teeth(double t, List<double> _) {
  final s = (t + 1) % 3;
  return s <= 2 ? s : 2 * (3 - s);
}

double _hat(double t, List<double> _) => 1 - (t % 2 - 1).abs();
double _fraction(double t, List<double> _) => t - t.floorToDouble();
double _arcsin(double t, List<double> _) => asin(sin(t));
double _raised(double t, List<double> k) => 0.9 * sin(2 * pi * t) + k[0];
double _clipped(double t, List<double> k) => _raised(t, k).clamp(-1.0, 1.0);
String _clippedSay(List<double> k) =>
    k[0].abs() <= 0.1 ? 'הכול נכנס, שום דבר לא נחתך.' : 'הגל עבר את הגבול, ומה שמעליו נחתך ואבד.';

double _together(double t, List<double> k) => cos(2 * pi * t) + cos(2 * pi * k[0] * t);
String _togetherSay(List<double> k) {
  final n = (k[0] * 4).round(), g = n.gcd(4);
  return 'התדרים 1 ו-${short(k[0])}. שניהם חוזרים להתחלה יחד כל ${4 ~/ g} שניות.';
}

double _crossed(double t, List<double> k) => cos(2 * pi * t) * cos(2 * pi * k[0] * t);
String _crossedSay(List<double> k) => k[0] == 1
    ? 'אותו תדר: המכפלה כולה מעל האפס, והממוצע הוא חצי.'
    : 'תדרים שונים: מה שמעל הציר ומה שמתחתיו מתבטלים, והממוצע הוא 0.';

double sawtooth(double t, List<double> _) {
  final s = t % (2 * pi);
  return s < 1e-9 || 2 * pi - s < 1e-9 ? 0 : (pi - s) / 2;
}

double _sawPartial(double t, List<double> k) {
  var s = 0.0;
  for (var n = 1; n <= k[0]; n++) {
    s += sin(n * t) / n;
  }
  return s;
}

const _wideTime = Ruler(-0.75, 1.25, step: 0.25, name: 't');

const mixGraph = Graph(
  [Trace('x(t)', Role.input, _lecture9)],
  x: Ruler(0, 2, step: 0.25, name: 't'),
  y: Ruler(-1, 2, step: 0.5),
);

const spectrumGraph = Graph(
  [Trace(r'a_k', Role.input, _amp9, every: everyOne)],
  x: Ruler(0, 4, name: 'f'),
  y: Ruler(0, 1, step: 0.25),
);

const squareGraph = Graph(
  [Trace('x(t)', Role.input, _square)],
  x: _wideTime,
  y: Ruler(0, 1, step: 0.5),
);

const squareLines = Graph(
  [Trace('a_k', Role.input, _squareAmp, every: everyOne)],
  x: Ruler(0, 9, name: 'f'),
  y: Ruler(0, 0.75, step: 0.25),
);

const fourierGraph = Graph(
  [Trace('x(t)', Role.input, _square, faint: true), Trace('x_M(t)', Role.output, _partial)],
  x: _wideTime,
  y: Ruler(-0.25, 1.25, step: 0.25),
  knobs: [Knob('M', 0, 20, 1)],
  say: _partialSay,
);

const gibbsGraph = Graph(
  [Trace('x(t)', Role.input, _square, faint: true), Trace('x_M(t)', Role.output, _partial)],
  x: Ruler(0, 0.4, step: 0.05, name: 't'),
  y: Ruler(-0.25, 1.25, step: 0.25),
  knobs: [Knob('M', 1, 40, 5)],
  say: _gibbsSay,
);

const clippingGraph = Graph(
  [Trace('x(t)', Role.input, _raised, faint: true), Trace('y(t)', Role.output, _clipped)],
  x: Ruler(0, 2, step: 0.25, name: 't'),
  y: Ruler(-2, 2),
  knobs: [Knob('a_0', -1, 1, 0.5, step: 0.1)],
  say: _clippedSay,
);

const ch06 = Chapter('ו', 'טור פורייה', [
  Lesson(
    28,
    'קוסינוס בריבוע',
    Weight.must,
    'הרצאה 8',
    goal: r'לפרק $\cos^2$ לסכום של קוסינוסים, בשתי דרכים, ולקרוא ממנו תדרים.',
    exams: ['2026 מועד ב, שאלה 1'],
    cover: Sig([4, 3, 1, 0, 1, 3, 4, 3, 1, 0, 1, 3, 4]),
    cards: [
      LessonCard('אבני הבניין', [
        P(
          'סינוס וקוסינוס הם האותות המחזוריים הפשוטים ביותר. הפרק הזה מראה שכמעט כל אות מחזורי הוא סכום שלהם.',
        ),
        P(r'מתחילים באות אחד קטן: $\cos^2(2\pi t)$.'),
        Graph(
          [
            Trace(r'\cos(2\pi t)', Role.input, _cos1, faint: true),
            Trace(r'\cos^2(2\pi t)', Role.output, _cos1sq),
          ],
          x: _time,
          y: _unit,
        ),
        P('שלושה דברים רואים בעין: הוא אף פעם לא שלילי, הוא מתנדנד סביב חצי, והוא מהיר פי 2.'),
      ]),
      LessonCard('דרך א: הזהות', [
        P('מתחילים מהזהות של זווית כפולה ומבודדים את הריבוע:'),
        M(r'\cos2x=2\cos^2x-1'),
        M(r'\cos^2x=\tfrac12+\tfrac12\cos2x'),
        P(r'מציבים $x=2\pi t$:'),
        M(r'\cos^2(2\pi t)=\tfrac12+\tfrac12\cos(4\pi t)'),
        P('זה בדיוק מה שראינו בגרף: קבוע של חצי, ועוד גל מהיר פי 2.'),
      ], mark: Mark.theorem),
      LessonCard('דרך ב: אוילר ההפוכה', [
        P('הדרך הזו ארוכה יותר, אבל היא עובדת לכל חזקה. לכן היא הדרך של הקורס.'),
        Steps([
          Step(
            'מחליפים את הקוסינוס בשתי מעריכיות:',
            r'\cos^2(2\pi t)=\Big(\frac{e^{2\pi tj}+e^{-2\pi tj}}2\Big)^2',
          ),
          Step(
            r'פותחים סוגריים. באמצע $e^{2\pi tj}\cdot e^{-2\pi tj}=1$:',
            r'\frac{e^{4\pi tj}+2+e^{-4\pi tj}}4',
          ),
          Step(
            'מחברים את הזוג בחזרה לקוסינוס:',
            r'\frac12+\frac{2\cos(4\pi t)}4=\frac12+\frac12\cos(4\pi t)',
          ),
        ]),
        Shot('l08_cos2', 'הרצאה 8, עמוד 2', caption: 'שתי הדרכים, זו מתחת לזו'),
      ], mark: Mark.example),
      LessonCard('לקרוא את התוצאה', [
        P(r'כל מחובר נכתב בצורה $a\cos(2\pi ft+\varphi)$, ואז קוראים ממנו שלושה מספרים.'),
        M(r'\tfrac12\cos(2\pi\cdot0\cdot t+0)+\tfrac12\cos(2\pi\cdot2\cdot t+0)'),
        Grid([
          ['תדר', 'אמפליטודה', 'פאזה'],
          ['0 הרץ', r'$\tfrac12$', '0'],
          ['2 הרץ', r'$\tfrac12$', '0'],
        ]),
        P(r'הקבוע הוא גל בתדר 0, כלומר DC. התדר השני הוא 2 ולא 4, כי $4\pi t=2\pi\cdot2t$.'),
      ]),
      LessonCard('לבנות אותו משני חלקים', [
        P('כאן הקו הדהוי הוא המטרה. מזיזים את שני המספרים עד שהגלים מתלכדים.'),
        Graph(
          [
            Trace(r'\cos^2(2\pi t)', Role.output, _cos1sq, faint: true),
            Trace(r'a_0+a_1\cos(4\pi t)', Role.input, _built),
          ],
          x: _time,
          y: _unit,
          knobs: [Knob('a_0', -0.5, 1, 0, step: 0.25), Knob('a_1', 0, 1, 0.25, step: 0.25)],
          say: _builtSay,
        ),
      ]),
      LessonCard('מתוך 2026 מועד ב, שאלה 1א', [
        P('למצוא את הפיתוח לטור פורייה של'),
        M(r'x(t)=4\cos^2(1.2\pi t)+2\cos^2(3\pi t)-3'),
        Steps([
          Step('מפרקים כל ריבוע לבדו:', r'4\cos^2(1.2\pi t)=2+2\cos(2.4\pi t)'),
          Step('וגם השני:', r'2\cos^2(3\pi t)=1+\cos(6\pi t)'),
          Step(
            r'מחברים. הקבועים מתבטלים, כי $2+1-3=0$:',
            r'x(t)=2\cos(2\pi\cdot1.2\,t)+\cos(2\pi\cdot3\,t)',
          ),
          Step(
            'הספקטרום: בתדר 1.2 הרץ אמפליטודה 2, בתדר 3 הרץ אמפליטודה 1. שתי הפאזות 0, ואין DC.',
          ),
        ]),
        P('אותו דבר עובד לסינוס, עם מינוס אחד:'),
        M(r'\sin^2x=\tfrac12-\tfrac12\cos2x'),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'cos2-open',
        r'מהו $\cos^2(3\pi t)$?',
        options: [
          r'$\tfrac12+\tfrac12\cos(6\pi t)$',
          r'$\tfrac12+\tfrac12\cos(3\pi t)$',
          r'$\tfrac12\cos(6\pi t)$',
          r'$\tfrac12-\tfrac12\cos(6\pi t)$',
        ],
        answer: 0,
        why: r'$\cos^2x=\frac12+\frac12\cos2x$, וכאן $2x=6\pi t$.',
        traps: {
          1: 'הזווית חייבת להיות כפולה.',
          2: 'חסר הקבוע. בלעדיו האות היה יורד מתחת לאפס, וריבוע לא יכול.',
          3: r'זה $\sin^2(3\pi t)$.',
        },
      ),
      Question(
        'cos2-freq',
        r'איזה תדר, חוץ מ-0, יש באות $\cos^2(5\pi t)$?',
        options: ['5 הרץ', '2.5 הרץ', '10 הרץ', '25 הרץ'],
        answer: 0,
        why: r'$\cos^2(5\pi t)=\frac12+\frac12\cos(10\pi t)$, ו-$10\pi t=2\pi\cdot5t$.',
        traps: {
          1: r'זה התדר של $\cos(5\pi t)$. הריבוע מכפיל אותו.',
          2: r'צריך לחלק ב-$2\pi$, לא ב-$\pi$.',
        },
      ),
      Question(
        'cos2-dc',
        r'מה ה-DC של $6\cos^2(t)-1$?',
        options: [r'$2$', r'$-1$', r'$5$', r'$3$'],
        answer: 0,
        why: r'$6\cos^2(t)=3+3\cos(2t)$, ולכן הקבוע הוא $3-1=2$.',
        traps: {1: 'גם בתוך הריבוע מסתתר קבוע.', 3: r'שכחת את ה-$-1$.'},
      ),
      Question(
        'cos2-amp',
        r'מה האמפליטודה בתדר 1.2 הרץ של $4\cos^2(1.2\pi t)$?',
        options: ['2', '4', '1', '16'],
        answer: 0,
        why: 'הריבוע נותן חצי, והמקדם 4 מכפיל אותו: 2.',
      ),
      Question(
        'sin2-phase',
        r'כותבים $\sin^2(\pi t)=\tfrac12+\tfrac12\cos(2\pi t+\varphi)$. מהי $\varphi$?',
        options: [r'$\pi$', r'$0$', r'$-\frac\pi2$', r'$\frac\pi2$'],
        answer: 0,
        why: r'$\sin^2x=\frac12-\frac12\cos2x$, ומינוס לפני קוסינוס הוא פאזה $\pi$.',
        traps: {2: r'כך הופכים סינוס רגיל לקוסינוס. כאן הוא בריבוע.'},
      ),
    ],
    summary: r'ריבוע של קוסינוס הוא חצי, ועוד חצי קוסינוס בתדר כפול. אוילר ההפוכה מוכיחה את זה, ועובדת לכל חזקה.',
    formulas: [
      r'\cos^2x=\tfrac12+\tfrac12\cos2x',
      r'\sin^2x=\tfrac12-\tfrac12\cos2x',
      r'\cos\theta=\frac{e^{\theta j}+e^{-\theta j}}2',
    ],
  ),
  Lesson(
    29,
    'חזקות של סינוס וקוסינוס',
    Weight.must,
    'הרצאות 9, 17, מטלה 4',
    goal: 'לפתח כל חזקה של סינוס וקוסינוס לסכום של קוסינוסים, עם הפאזה הנכונה.',
    cover: Sig([2, 4, 1, 0, 3, 5, 2, 0, 1, 4, 2]),
    cards: [
      LessonCard('המתכון', [
        P('כל תרגיל כזה נפתר באותם ארבעה צעדים:'),
        Grid(
          [
            ['', 'מה עושים'],
            ['1', 'מחליפים כל סינוס וקוסינוס לפי אוילר ההפוכה.'],
            ['2', 'פותחים סוגריים.'],
            [
              '3',
              r'אוספים את המקדם $c$ של כל $e^{\theta j}$. אין צורך לחשב את המקדם של $e^{-\theta j}$: הוא תמיד הצמוד.',
            ],
            ['4', 'כל זוג הופך לקוסינוס אחד:'],
          ],
          flex: [1, 11],
        ),
        M(r'c\,e^{\theta j}+\bar c\,e^{-\theta j}=2|c|\cos(\theta+\mathrm{Arg}\,c)'),
        P(r'זה בגלל ש-$z+\bar z=2\,\mathrm{Re}(z)$.'),
      ], mark: Mark.theorem),
      LessonCard('הדוגמה מההרצאה', [
        M(r'x(t)=\sin^3(2\pi t)+\cos^2(3\pi t)'),
        mixGraph,
        Steps([
          Step(
            r'הסינוס בשלישית. במכנה $(2j)^3=-8j$, ולכן מכפילים ב-$\frac1{-8j}=\frac j8$:',
            r'\sin^3(2\pi t)=\tfrac j8\big(e^{6\pi tj}-3e^{2\pi tj}+3e^{-2\pi tj}-e^{-6\pi tj}\big)',
          ),
          Step('הקוסינוס בריבוע:', r'\cos^2(3\pi t)=\tfrac14\big(e^{6\pi tj}+2+e^{-6\pi tj}\big)'),
          Step(
            r'המקדם של $e^{6\pi tj}$ מקבל משניהם, והמקדם של $e^{2\pi tj}$ רק מהראשון:',
            r'c_3=\tfrac14+\tfrac j8\qquad c_1=-\tfrac{3j}8',
          ),
          Step(
            'גודל וזווית של כל אחד:',
            r'|c_3|=\tfrac{\sqrt5}8,\ \mathrm{Arg}\,c_3=\arctan\tfrac12\approx0.46',
          ),
          Step(
            r'השני יושב על הציר המדומה, למטה:',
            r'|c_1|=\tfrac38,\ \mathrm{Arg}\,c_1=-\tfrac\pi2',
          ),
          Step(
            'מכפילים כל גודל ב-2 ומחברים:',
            r'x(t)=\tfrac12+\tfrac34\cos\big(2\pi t-\tfrac\pi2\big)+\tfrac{\sqrt5}4\cos(6\pi t+0.46)',
          ),
        ]),
      ], mark: Mark.example),
      LessonCard('פאזה אחת עם סימן הפוך', [
        P('בסיכום של הרצאה 9 כתוב:'),
        Shot('l09_plus_half_pi', 'הרצאה 9, עמוד 1'),
        P(r'בתדר 1 הרץ צריך להיות $-\frac\pi2$. בודקים בהצבה אחת, $t=\frac14$:'),
        M(r'\sin^3\tfrac\pi2+\cos^2\tfrac{3\pi}4=1+\tfrac12=1.5'),
        P(
          r'עם $-\frac\pi2$ יוצא $\frac12+\frac34+\frac14=1.5$. עם $+\frac\pi2$ יוצא 0, ולכן זה לא יכול להיות.',
        ),
        P('בהרצאות 14 ו-17 אותה תוצאה כתובה כבר עם הסימן הנכון.'),
        P(
          r'באותו עמוד גם אוילר ההפוכה של הקוסינוס כתובה עם מינוס, $\frac12(e^{\theta j}-e^{-\theta j})$. צריך פלוס. הפיתוח שאחריה נעשה נכון.',
        ),
      ], mark: Mark.fix),
      LessonCard('חזקה חמישית, בלי לפתוח הכול', [
        P(
          r'מטלה 4, שאלה 1ג: $\cos^5\big(\frac\pi2t+\frac\pi3\big)$. מסמנים את כל הזווית ב-$\theta$.',
        ),
        Steps([
          Step(
            r'המקדמים של חזקה חמישית הם $1,5,10,10,5,1$, והמכנה הוא $2^5=32$. כל זוג מקבל 2:',
            r'\cos^5\theta=\tfrac1{16}\big(10\cos\theta+5\cos3\theta+\cos5\theta\big)',
          ),
          Step(
            r'מציבים $\theta$ בחזרה. הפאזה נכפלת יחד עם התדר:',
            r'3\theta=\tfrac{3\pi}2t+\pi\qquad 5\theta=\tfrac{5\pi}2t+\tfrac{5\pi}3',
          ),
          Step(r'$\frac{5\pi}3$ יוצא מהתחום. מחסירים $2\pi$ ונשאר $-\frac\pi3$.'),
          Step(
            'התוצאה:',
            r'0.625\cos\big(\tfrac\pi2t+\tfrac\pi3\big)+0.3125\cos\big(\tfrac{3\pi}2t+\pi\big)+0.0625\cos\big(\tfrac{5\pi}2t-\tfrac\pi3\big)',
          ),
        ]),
        Shot('l17_three', 'הרצאה 17, עמוד 1', caption: 'התשובות לכל שלושת הפיתוחים'),
      ], mark: Mark.exercise),
      LessonCard('שני גלים באותו תדר מתמזגים', [
        P(
          r'מטלה 4, שאלה 1ב: $\sin(\pi t)+\cos^2\big(\frac\pi2t\big)$. אחרי הפיתוח נשארים שני גלים בחצי הרץ:',
        ),
        M(r'\tfrac12+\tfrac12\cos(\pi t)+\cos\big(\pi t-\tfrac\pi2\big)'),
        P(r'מחברים אותם כמספרים מרוכבים, גודל וזווית: $\frac12$ ועוד $-j$.'),
        Plane(
          size: 1.5,
          dots: [
            Dot(0.5, 0, r'\tfrac12'),
            Dot(0, -1, '-j'),
            Dot(0.5, -1, r'\tfrac12-j', Role.output, true, true, true),
          ],
        ),
        M(r'|\tfrac12-j|=\tfrac{\sqrt5}2\qquad\mathrm{Arg}\big(\tfrac12-j\big)=-\arctan2'),
        M(r'\tfrac12+\tfrac{\sqrt5}2\cos(\pi t-\arctan2)'),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'pow-2j-cubed',
        r'כמה זה $\frac1{(2j)^3}$?',
        options: [r'$\frac j8$', r'$-\frac j8$', r'$\frac18$', r'$-\frac18$'],
        answer: 0,
        why: r'$(2j)^3=8j^3=-8j$, ו-$\frac1{-8j}=\frac j8$ כי $\frac1j=-j$.',
        traps: {1: r'שכחת ש-$\frac1j=-j$.'},
      ),
      Question(
        'pow-pair',
        r'מהו $\frac j2e^{2\pi tj}-\frac j2e^{-2\pi tj}$ בתור קוסינוס?',
        options: [
          r'$\cos(2\pi t+\frac\pi2)$',
          r'$\cos(2\pi t-\frac\pi2)$',
          r'$\frac12\cos(2\pi t+\frac\pi2)$',
          r'$\cos(2\pi t)$',
        ],
        answer: 0,
        why: r'$c=\frac j2$: הגודל $\frac12$ נכפל ב-2, והזווית היא $\frac\pi2$.',
        traps: {1: r'הזווית של $\frac j2$ היא למעלה, $+\frac\pi2$.', 2: 'שכחת לכפול את הגודל ב-2.'},
      ),
      Question(
        'pow-cos3',
        r'$\cos^3\theta=A\cos\theta+B\cos3\theta$. כמה זה $B$?',
        options: [r'$\frac14$', r'$\frac34$', r'$\frac18$', r'$1$'],
        answer: 0,
        why: r'המקדם של $e^{3\theta j}$ הוא $\frac18$, וזוג נותן $2\cdot\frac18$.',
        traps: {1: r'זה $A$.', 2: 'זה המקדם של המעריכית. הקוסינוס מקבל פי 2.'},
      ),
      Question(
        'pow-freqs',
        r'אילו תדרים יש ב-$\sin^3(2\pi t)$?',
        options: ['1 ו-3 הרץ', 'רק 3 הרץ', '1, 2 ו-3 הרץ', '0 ו-3 הרץ'],
        answer: 0,
        why: r'בפתיחת הסוגריים יוצאות החזקות $e^{\pm6\pi tj}$ ו-$e^{\pm2\pi tj}$. חזקה אי-זוגית נותנת רק כפולות אי-זוגיות, ובלי DC.',
      ),
      Question(
        'pow-wrap',
        r'אחרי פיתוח יצא $\cos(10\pi t+\frac{7\pi}4)$. איזו פאזה כותבים בספקטרום?',
        options: [r'$-\frac\pi4$', r'$\frac{7\pi}4$', r'$\frac\pi4$', r'$\frac{3\pi}4$'],
        answer: 0,
        why: r'הפאזה חייבת להיות בתחום $(-\pi,\pi]$: $\frac{7\pi}4-2\pi=-\frac\pi4$.',
        traps: {3: r'מחסירים $2\pi$, לא $\pi$.'},
      ),
      Question(
        'pow-merge',
        r'מה האמפליטודה של $3\cos(2\pi t)+4\cos\big(2\pi t-\frac\pi2\big)$?',
        options: ['5', '7', '1', '3.5'],
        answer: 0,
        why: r'אותו תדר, ולכן מחברים כמרוכבים: $|3-4j|=5$.',
        traps: {1: 'אפשר לחבר אמפליטודות רק כשהפאזות שוות.'},
      ),
    ],
    summary: r'אוילר ההפוכה, פתיחת סוגריים, איסוף זוגות. כל מקדם $c$ נותן קוסינוס בגובה $2|c|$ ובפאזה $\mathrm{Arg}\,c$, ובסוף בודקים בהצבה.',
    formulas: [
      r'c\,e^{\theta j}+\bar c\,e^{-\theta j}=2|c|\cos(\theta+\mathrm{Arg}\,c)',
      r'\sin\theta=\frac{e^{\theta j}-e^{-\theta j}}{2j}',
      r'\frac1j=-j',
    ],
  ),
  Lesson(
    30,
    'מכפלות עם פאזה',
    Weight.must,
    'מטלה 4, מבחן 2025 א',
    goal: 'להפוך מכפלה של שני גלים לסכום של שניים, ולסדר את הפאזות בלי לטעות.',
    exams: ['2025 מועד א, שאלה 1'],
    cover: Sig([0, 2, 1, -2, -1, 3, 1, -3, 0, 2, 0]),
    cards: [
      LessonCard('מכפלה היא סכום', [
        P('כשכופלים שני קוסינוסים, מקבלים שני גלים חדשים: אחד בתדר ההפרש ואחד בתדר הסכום.'),
        M(r'\cos A\cos B=\tfrac12\cos(A-B)+\tfrac12\cos(A+B)'),
        Graph(
          [Trace(r'\cos(2\pi f_1t)\cos(2\pi f_2t)', Role.output, _product)],
          x: _time,
          y: _unit,
          knobs: [Knob('f_1', 1, 6, 5), Knob('f_2', 1, 6, 1)],
          say: _productSay,
        ),
        P('כשהתדרים שווים ההפרש הוא 0, ומופיע DC. זה בדיוק המקרה של קוסינוס בריבוע.'),
      ]),
      LessonCard('ומה עם סינוס', [
        P('סינוס כפול קוסינוס נותן שני סינוסים:'),
        M(r'\sin A\cos B=\tfrac12\sin(A+B)+\tfrac12\sin(A-B)'),
        P('הזהויות יוצאות מאוילר ההפוכה. למשל הראשונה:'),
        Steps([
          Step(
            'מציבים את שני הקוסינוסים וכופלים:',
            r'\frac{e^{Aj}+e^{-Aj}}2\cdot\frac{e^{Bj}+e^{-Bj}}2',
          ),
          Step(
            'ארבעה מחוברים, שני זוגות צמודים:',
            r'\frac{e^{(A+B)j}+e^{-(A+B)j}}4+\frac{e^{(A-B)j}+e^{-(A-B)j}}4',
          ),
          Step('כל זוג הוא שני קוסינוסים:', r'\tfrac12\cos(A+B)+\tfrac12\cos(A-B)'),
        ]),
        P('לכן מי ששכח את הזהות במבחן יכול לשחזר אותה בדקה.'),
      ], mark: Mark.theorem),
      LessonCard('ארבעה תיקוני פאזה', [
        P(
          r'בסוף צריך קוסינוס, תדר חיובי, אמפליטודה חיובית ופאזה בתחום $(-\pi,\pi]$. אלה התיקונים:',
        ),
        Grid([
          ['מה יש', 'מה כותבים'],
          [r'$\sin(\theta)$', r'$\cos(\theta-\tfrac\pi2)$'],
          [r'$-\cos(\theta)$', r'$\cos(\theta+\pi)$'],
          [r'$\cos(-\theta+\varphi)$', r'$\cos(\theta-\varphi)$'],
          [r'פאזה מחוץ לתחום', r'מוסיפים או מחסירים $2\pi$'],
        ]),
        P(r'בשורה השלישית הסימן של הפאזה מתהפך **יחד** עם התדר, כי $\cos(-x)=\cos(x)$.'),
      ], mark: Mark.tip),
      LessonCard('מטלה 4, שאלה 1א', [
        M(r'x(t)=\sin(\pi t)\cos^2\big(\tfrac\pi2t\big)'),
        Steps([
          Step('קודם הריבוע:', r'\cos^2\big(\tfrac\pi2t\big)=\tfrac12+\tfrac12\cos(\pi t)'),
          Step('כופלים בסינוס:', r'\tfrac12\sin(\pi t)+\tfrac12\sin(\pi t)\cos(\pi t)'),
          Step(
            r'במכפלה $A=B$, ולכן נשאר רק $\sin(A+B)$, כי $\sin0=0$:',
            r'\tfrac12\sin(\pi t)+\tfrac14\sin(2\pi t)',
          ),
          Step(
            'עוברים לקוסינוסים:',
            r'\tfrac12\cos\big(\pi t-\tfrac\pi2\big)+\tfrac14\cos\big(2\pi t-\tfrac\pi2\big)',
          ),
        ]),
        P('התדרים הם חצי הרץ ו-1 הרץ, ושתי הפאזות שוות.'),
      ], mark: Mark.exercise),
      LessonCard('מתוך 2025 מועד א, שאלה 1ב', [
        P('למצוא את הפיתוח לטור פורייה של'),
        M(r'x(t)=\sin\big(\pi t+\tfrac\pi4\big)\cos\big(\tfrac\pi4t-\tfrac\pi2\big)'),
        Steps([
          Step(
            'סכום והפרש של הזוויות, כולל הפאזות:',
            r'A+B=\tfrac{5\pi}4t-\tfrac\pi4\qquad A-B=\tfrac{3\pi}4t+\tfrac{3\pi}4',
          ),
          Step(
            'לפי הזהות:',
            r'\tfrac12\sin\big(\tfrac{5\pi}4t-\tfrac\pi4\big)+\tfrac12\sin\big(\tfrac{3\pi}4t+\tfrac{3\pi}4\big)',
          ),
          Step(
            r'מחסירים $\frac\pi2$ מכל פאזה כדי לקבל קוסינוסים:',
            r'\tfrac12\cos\big(\tfrac{5\pi}4t-\tfrac{3\pi}4\big)+\tfrac12\cos\big(\tfrac{3\pi}4t+\tfrac\pi4\big)',
          ),
          Step(
            r'מחלקים כל מקדם של $t$ ב-$2\pi$ כדי לקרוא את התדרים:',
            r'f_1=\tfrac38\qquad f_2=\tfrac58',
          ),
        ]),
        Grid([
          ['תדר', 'אמפליטודה', 'פאזה'],
          [r'$\tfrac38$ הרץ', r'$\tfrac12$', r'$\tfrac\pi4$'],
          [r'$\tfrac58$ הרץ', r'$\tfrac12$', r'$-\tfrac{3\pi}4$'],
        ]),
      ], mark: Mark.exam),
      LessonCard('בדיקה בהצבה אחת', [
        P(r'מציבים $t=0$ באות המקורי ובתוצאה. במקור:'),
        M(r'\sin\tfrac\pi4\cdot\cos\big({-}\tfrac\pi2\big)=0'),
        P('בתוצאה:'),
        M(r'\tfrac12\cos\big({-}\tfrac{3\pi}4\big)+\tfrac12\cos\tfrac\pi4=0'),
        P(
          'אם אחת הפאזות הייתה שגויה, כמעט תמיד זה היה נשבר כאן. הצבה אחת לוקחת עשר שניות ושווה אותן.',
        ),
      ], mark: Mark.tip),
    ],
    questions: [
      Question(
        'prod-freqs',
        r'אילו תדרים יש ב-$\cos(10\pi t)\cos(4\pi t)$?',
        options: ['3 ו-7 הרץ', '2 ו-5 הרץ', '10 הרץ', '6 ו-14 הרץ'],
        answer: 0,
        why: 'התדרים המקוריים הם 5 ו-2. במכפלה מופיעים ההפרש והסכום שלהם.',
        traps: {1: 'אלה התדרים לפני הכפל. הם נעלמים מהמכפלה.', 3: r'צריך לחלק ב-$2\pi$.'},
      ),
      Question(
        'prod-dc',
        'מתי יכול להופיע DC במכפלה של שני קוסינוסים?',
        options: ['רק כשהתדרים שלהם שווים', 'תמיד', 'אף פעם', 'רק כשהאמפליטודות שוות'],
        answer: 0,
        why: r'DC הוא תדר 0, וזה קורה רק כשההפרש $f_1-f_2$ הוא 0.',
      ),
      Question(
        'prod-sin-phase',
        r'כותבים $\sin\big(2\pi t+\frac{3\pi}4\big)$ בתור קוסינוס. מה הפאזה?',
        options: [r'$\frac\pi4$', r'$\frac{5\pi}4$', r'$-\frac\pi4$', r'$\frac{3\pi}4$'],
        answer: 0,
        why: r'$\frac{3\pi}4-\frac\pi2=\frac\pi4$.',
        traps: {1: r'מחסירים $\frac\pi2$, לא מוסיפים.'},
      ),
      Question(
        'prod-neg-freq',
        r'מהו $\cos\big({-}6\pi t+\frac\pi3\big)$ עם תדר חיובי?',
        options: [
          r'$\cos(6\pi t-\frac\pi3)$',
          r'$\cos(6\pi t+\frac\pi3)$',
          r'$-\cos(6\pi t+\frac\pi3)$',
          r'$\cos(6\pi t+\frac{2\pi}3)$',
        ],
        answer: 0,
        why: r'$\cos(-x)=\cos(x)$, ולכן מחליפים את הסימן של כל הזווית, גם של הפאזה.',
        traps: {1: 'הסימן של הפאזה חייב להתהפך עם התדר.'},
      ),
      Question(
        'prod-expand',
        r'מהו $2\sin(3\pi t)\cos(\pi t)$?',
        options: [
          r'$\sin(4\pi t)+\sin(2\pi t)$',
          r'$\cos(4\pi t)+\cos(2\pi t)$',
          r'$\sin(3\pi t)+\sin(\pi t)$',
          r'$2\sin(4\pi t)$',
        ],
        answer: 0,
        why: r'$A+B=4\pi t$ ו-$A-B=2\pi t$, וה-2 מבטל את החצאים.',
      ),
      Question(
        'prod-top-f',
        r'מה התדר הגבוה ביותר ב-$\sin\big(\pi t+\frac\pi4\big)\cos\big(\frac\pi4t-\frac\pi2\big)$?',
        options: [r'$\frac58$ הרץ', r'$\frac54$ הרץ', r'$\frac12$ הרץ', r'$\frac38$ הרץ'],
        answer: 0,
        why: r'התדרים הם $\frac12$ ו-$\frac18$. הסכום שלהם הוא $\frac58$.',
        traps: {1: r'חילקת ב-$\pi$ במקום ב-$2\pi$.', 2: 'זה התדר של הסינוס לבדו, לפני הכפל.'},
      ),
    ],
    summary: 'מכפלה של גלים היא חצי גל בהפרש ועוד חצי גל בסכום. מחברים ומחסירים גם את הפאזות, ואז מסדרים אותן לתחום.',
    formulas: [
      r'\cos A\cos B=\tfrac12\cos(A-B)+\tfrac12\cos(A+B)',
      r'\sin A\cos B=\tfrac12\sin(A+B)+\tfrac12\sin(A-B)',
      r'\sin\theta=\cos\big(\theta-\tfrac\pi2\big)',
    ],
  ),
  Lesson(
    31,
    'משפט פורייה וספקטרום',
    Weight.must,
    'הרצאה 9',
    goal: 'להבין מה המשפט מבטיח ולאילו אותות, ולקרוא ספקטרום מנוסחה ומגרף.',
    cover: Sig([3, 4, 0, 3, 0, 1, 0, 1]),
    cards: [
      LessonCard('המשפט', [
        P('כל אות מחזורי שהוא חלק למקוטעין הוא סכום של קוסינוסים, ובדרך אחת בלבד:'),
        M(r'x(t)=a_0+\sum_{k=1}^{M}a_k\cos(2\pi f_kt+\varphi_k)'),
        P(
          r'כאשר $a_k>0$, $f_k>0$ ו-$\varphi_k\in(-\pi,\pi]$. הסכום הזה הוא **הפיתוח לטור פורייה** של האות.',
        ),
        P(r'מספר המחוברים $M$ יכול להיות סופי, כמו בשיעורים הקודמים, או אינסופי.'),
      ], mark: Mark.theorem),
      LessonCard('ספקטרום', [
        P(
          r'אוסף השלשות $(a_k,f_k,\varphi_k)$ הוא **הספקטרום** של האות. מי שמחזיק אותו מחזיק את האות כולו.',
        ),
        P(
          r'כך נראה הספקטרום של $\sin^3(2\pi t)+\cos^2(3\pi t)$ מהשיעור הקודם. למעלה האמפליטודות, למטה הפאזות:',
        ),
        spectrumGraph,
        Graph(
          [Trace(r'\varphi_k', Role.input, _phase9, every: everyOne)],
          x: Ruler(0, 4, name: 'f'),
          y: Ruler(-0.5, 0.5, step: 0.25, pi: true),
        ),
        P('המילה באה מאופטיקה: צבעי הקשת הם התדרים שמרכיבים אור לבן.'),
      ], mark: Mark.definition),
      LessonCard('מה זה "חלק למקוטעין"', [
        P(
          r'**רציף למקוטעין:** בכל קטע סופי יש רק מספר סופי של נקודות אי-רציפות, וכל אחת מהן היא קפיצה בגובה סופי או נקודה אחת חסרה. למשל $\lfloor t\rfloor$ בקטע $[0,5]$.',
        ),
        P('**חלק למקוטעין:** גם הנגזרת רציפה למקוטעין. מותרים שפיצים וקפיצות, אבל מספר סופי שלהם.'),
        Graph(
          [Trace('x(t)', Role.input, _hat)],
          x: Ruler(-4, 4, name: 't'),
          y: Ruler(0, 1, step: 0.5),
        ),
        P(
          r'המשולש הזה, עם $T=2$, רציף. הנגזרת שלו קופצת בכל שפיץ, ולכן הוא חלק למקוטעין והמשפט חל עליו.',
        ),
        P(
          'יש פונקציות רציפות שהן "שפיץ" בכל נקודה, כמו פונקציית ויירשטראס. עליהן המשפט לא מבטיח דבר.',
        ),
      ]),
      LessonCard('הגל הריבועי', [
        squareGraph,
        P(r'המחזור הוא $T=1$. הפיתוח שלו, בלי הוכחה:'),
        M(r'x(t)=\tfrac12+\sum_{k=1}^{\infty}\frac{2(-1)^{k-1}}{(2k-1)\pi}\cos(2\pi(2k-1)t)'),
        M(
          r'\tfrac12+\tfrac2\pi\cos(2\pi t)-\tfrac2{3\pi}\cos(6\pi t)+\tfrac2{5\pi}\cos(10\pi t)-\dots',
        ),
        P('רק תדרים אי-זוגיים: 1, 3, 5 הרץ וכן הלאה. האמפליטודות קטנות לאט.'),
        Shot('l09_square', 'הרצאה 9, עמוד 2'),
      ], mark: Mark.example),
      LessonCard('אמפליטודה לא יכולה להיות שלילית', [
        P(
          r'במחברת מסומן $a_k=\frac{2(-1)^{k-1}}{(2k-1)\pi}$ ו-$\varphi_k=0$. עבור $k=2$ זה מספר שלילי.',
        ),
        P(r'לפי המשפט $a_k>0$, ולכן המינוס עובר לפאזה:'),
        M(r'-\tfrac2{3\pi}\cos(6\pi t)=\tfrac2{3\pi}\cos(6\pi t+\pi)'),
        P('כך נראה ספקטרום האמפליטודה שלו:'),
        squareLines,
      ], mark: Mark.tip),
      LessonCard('מנוסחה לספקטרום', [
        P(r'לכתוב את הספקטרום של $3-2\cos(4\pi t)+\sin(10\pi t)$.'),
        Steps([
          Step(r'הקבוע הוא $a_0=3$, בתדר 0.'),
          Step(r'מינוס לפני קוסינוס הוא פאזה $\pi$:', r'-2\cos(4\pi t)=2\cos(2\pi\cdot2t+\pi)'),
          Step(
            r'סינוס הוא קוסינוס בפאזה $-\frac\pi2$:',
            r'\sin(10\pi t)=\cos\big(2\pi\cdot5t-\tfrac\pi2\big)',
          ),
          Step(r'הספקטרום: $(3,0,0)$, $(2,2,\pi)$, $(1,5,-\frac\pi2)$.'),
        ]),
      ], mark: Mark.example),
    ],
    questions: [
      Question(
        'fs-triple',
        r'מהו הספקטרום של $4-3\cos(6\pi t)$, בשלשות $(a,f,\varphi)$?',
        options: [
          r'$(4,0,0)$ ו-$(3,3,\pi)$',
          r'$(4,0,0)$ ו-$(-3,3,0)$',
          r'$(4,0,0)$ ו-$(3,6,\pi)$',
          r'$(4,0,0)$ ו-$(3,3,-\frac\pi2)$',
        ],
        answer: 0,
        why: r'$-3\cos(6\pi t)=3\cos(2\pi\cdot3t+\pi)$.',
        traps: {1: 'אמפליטודה חייבת להיות חיובית.', 2: r'$6\pi t=2\pi\cdot3t$, ולכן התדר הוא 3.'},
      ),
      Question(
        'fs-unique',
        'האם לאות אחד יכולים להיות שני ספקטרומים שונים?',
        options: ['לא, הפיתוח יחיד', 'כן, אם הוא אינסופי', 'כן, תלוי בדרך החישוב'],
        answer: 0,
        why: 'המשפט מבטיח שהפיתוח יחיד. לכן זהות טריגונומטרית ואוילר ההפוכה חייבות לתת אותה תשובה.',
      ),
      Question(
        'fs-which',
        'על איזה אות המשפט **לא** חל?',
        options: [r'$\tan(t)$', r'$|\sin(t)|$', 'גל ריבועי', 'גל משולש'],
        answer: 0,
        why: r'ל-$\tan(t)$ יש קפיצות לאינסוף, ולכן הוא לא רציף למקוטעין. לאחרים יש רק שפיצים או קפיצות סופיות.',
      ),
      Question(
        'fs-square-amp',
        'זה הפיתוח של הגל הריבועי. מה האמפליטודה שלו בתדר 3 הרץ?',
        options: [r'$\frac2{3\pi}$', r'$-\frac2{3\pi}$', r'$\frac2{5\pi}$', '0'],
        answer: 0,
        why: r'$2k-1=3$, ולכן $k=2$. המינוס נכנס לפאזה, שהיא $\pi$.',
        given: [M(r'x(t)=\tfrac12+\tfrac2\pi\cos(2\pi t)-\tfrac2{3\pi}\cos(6\pi t)+\dots')],
        traps: {1: 'אמפליטודה אף פעם לא שלילית.', 2: 'זו האמפליטודה ב-5 הרץ.'},
      ),
      Question(
        'fs-square-even',
        'מה האמפליטודה של הגל הריבועי בתדר 2 הרץ?',
        options: ['0', r'$\frac1\pi$', r'$\frac2{3\pi}$', r'$\frac12$'],
        answer: 0,
        why: 'בפיתוח מופיעים רק תדרים אי-זוגיים.',
        given: [
          M(
            r'x(t)=\tfrac12+\tfrac2\pi\cos(2\pi t)-\tfrac2{3\pi}\cos(6\pi t)+\tfrac2{5\pi}\cos(10\pi t)-\dots',
          ),
        ],
      ),
    ],
    summary: 'כל אות מחזורי חלק למקוטעין הוא סכום יחיד של קוסינוסים. האמפליטודות, התדרים והפאזות שלהם הם הספקטרום.',
    formulas: [
      r'x(t)=a_0+\sum_{k=1}^{M}a_k\cos(2\pi f_kt+\varphi_k)',
      r'a_k>0,\quad f_k>0,\quad\varphi_k\in(-\pi,\pi]',
    ],
  ),
  Lesson(
    32,
    'התכנסות ותופעת גיבס',
    Weight.useful,
    'הרצאות 9–10',
    goal: 'לדעת מה הטור נותן בכל נקודה, גם על קפיצה, ולהשתמש בזה כדי לחשב סכומים.',
    exams: ['2024 מועד ב, שאלה 3'],
    cover: Sig([2, 2, 3, 2, 3, 0, -1, 0, -1, 0]),
    cards: [
      LessonCard('לבנות ריבוע מגלים', [
        P('הסכומים החלקיים של הגל הריבועי. בכל צעד מוסיפים עוד גל אחד:'),
        fourierGraph,
        P('הצורה מתקרבת לריבוע, אבל ליד הקפיצות משהו מסרב להסתדר.'),
      ]),
      LessonCard('לאן הטור מתכנס', [
        P(r'**בנקודה שבה $x$ רציף** הטור שווה בדיוק ל-$x(t)$.'),
        P('**על קפיצה** הטור נותן את האמצע בין שני הצדדים, ולא את הערך של האות שם.'),
        P(r'בגל הריבועי, ב-$t=\frac14$, כל הקוסינוסים מתאפסים:'),
        M(
          r'\tfrac12+\sum_{k=1}^{\infty}\frac{2(-1)^{k-1}}{(2k-1)\pi}\cos\big(\tfrac\pi2(2k-1)\big)=\tfrac12',
        ),
        P('ואילו ערך האות שם הוא 0. לכן אין שוויון:'),
        Shot('l09_jump', 'הרצאה 9, עמוד 3'),
      ], mark: Mark.theorem),
      LessonCard('תופעת גיבס', [
        P('מתקרבים לקפיצה. ככל שמוסיפים גלים, הזיז מתקרב אל הקפיצה, אבל לא נעשה נמוך יותר:'),
        gibbsGraph,
        P('הזיז נשאר בערך 9 אחוזים מגובה הקפיצה. לזה קוראים **תופעת גיבס**.'),
        Shot('l10_gibbs', 'הרצאה 10, עמוד 1'),
      ], mark: Mark.definition),
      LessonCard('קפיצה עולה באינסוף גלים', [
        P(
          'סכום סופי של קוסינוסים הוא תמיד רציף. כדי לטפס בבת אחת צריך קוסינוסים בתדרים שהולכים וגדלים, ולכן אות עם קפיצה חייב אינסוף מחוברים.',
        ),
        P('ההפך לא נכון: גם פונקציה רציפה יכולה להזדקק לאינסוף. המשולש רציף, והפיתוח שלו אינסופי.'),
        P(
          'זה יחזור בפרק ח: כשדוגמים קטע שלא מכיל מחזורים שלמים נוצרת קפיצה מלאכותית, והיא ממלאת את הספקטרום בתדרים שלא היו שם.',
        ),
      ]),
      LessonCard('סכום שיוצא במתנה', [
        P(r'מציבים בגל הריבועי נקודה שבה הוא רציף, $t=1$. שם $x(1)=1$ וכל הקוסינוסים שווים 1.'),
        Steps([
          Step('מציבים:', r'1=\tfrac12+\tfrac2\pi\sum_{k=1}^{\infty}\frac{(-1)^{k-1}}{2k-1}'),
          Step(r'מעבירים את החצי ומכפילים ב-$\frac\pi2$:'),
          Step('מקבלים את טור לייבניץ:', r'1-\tfrac13+\tfrac15-\tfrac17+\dots=\tfrac\pi4'),
        ]),
        Shot(
          'l09_leibniz',
          'הרצאה 9, עמוד 2',
          caption: r'כאן נפלה טעות: אחרי שליש צריך לבוא חמישית, לא רבע',
        ),
      ], mark: Mark.fix),
      LessonCard('מתוך 2024 מועד ב, שאלה 3ב', [
        P(r'נתון אות שן מסור, עם $x(t)=\frac{\pi-t}2$ בקטע $(0,2\pi)$, והפיתוח שלו:'),
        M(r'x(t)=\sum_{n=1}^{\infty}\frac{\sin(nt)}n'),
        Graph(
          [Trace('x(t)', Role.input, sawtooth)],
          x: Ruler(-2, 4, pi: true, name: 't'),
          y: Ruler(-0.5, 0.5, step: 0.25, pi: true),
        ),
        P(r'לחשב את $1-\frac13+\frac15-\frac17+\dots$'),
        Steps([
          Step(r'מחפשים $t$ שבו $\sin(nt)$ נותן $1,0,-1,0,1$. זה $t=\frac\pi2$, ואין שם קפיצה.'),
          Step('צד שמאל:', r'x\big(\tfrac\pi2\big)=\frac{\pi-\frac\pi2}2=\frac\pi4'),
          Step(r'בצד ימין נשארים רק $n$ אי-זוגיים, בסימנים מתחלפים. לכן הסכום הוא $\frac\pi4$.'),
        ]),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'series-jump',
        r'אות קופץ מ-5 ל-1 בנקודה $t_0$. מה נותן טור פורייה שלו ב-$t_0$?',
        options: ['3', '5', '1', '0'],
        answer: 0,
        why: r'על קפיצה הטור נותן את האמצע: $\frac{5+1}2=3$.',
      ),
      Question(
        'series-gibbs',
        'מוסיפים עוד ועוד גלים לסכום החלקי של הגל הריבועי. מה קורה לזיז שליד הקפיצה?',
        options: [
          'נצמד לקפיצה, באותו גובה בערך',
          'נעלם',
          'גדל בלי גבול',
          'נשאר במקום ונעשה נמוך יותר',
        ],
        answer: 0,
        why: 'זו תופעת גיבס: בערך 9 אחוזים מגובה הקפיצה, תמיד, רק קרוב יותר ויותר אליה.',
      ),
      Question(
        'series-finite',
        'אות הוא סכום של שבעה קוסינוסים. האם יכולה להיות בו קפיצה?',
        options: [
          'לא, סכום סופי של קוסינוסים הוא רציף',
          'כן, אם התדרים גבוהים מספיק',
          'כן, אם הפאזות שונות',
        ],
        answer: 0,
        why: 'כל קוסינוס רציף, וסכום סופי של רציפים הוא רציף.',
      ),
      Question(
        'series-infinite',
        'לאות יש אינסוף הרמוניות. האם בהכרח יש בו קפיצה?',
        options: ['לא, למשל המשולש רציף', 'כן', 'רק אם ה-DC הוא 0'],
        answer: 0,
        why: 'קפיצה מחייבת אינסוף מחוברים, אבל לא להפך.',
      ),
      Question(
        'series-leibniz',
        r'כמה זה $1-\frac13+\frac15-\frac17+\dots$?',
        options: [r'$\frac\pi4$', r'$\frac\pi2$', r'$1$', r'$\frac12$'],
        answer: 0,
        why: r'טור לייבניץ. הוא יוצא גם מהגל הריבועי ב-$t=1$ וגם משן המסור ב-$t=\frac\pi2$.',
      ),
      Question(
        'series-saw-zero',
        r'שן המסור קופצת ב-$t=0$ מ-$-\frac\pi2$ ל-$\frac\pi2$. מה נותן הטור $\sum\frac{\sin(nt)}n$ שם?',
        options: ['0', r'$\frac\pi2$', r'$-\frac\pi2$', r'$\frac\pi4$'],
        answer: 0,
        why: r'האמצע הוא 0, וגם בהצבה כל $\sin(0)=0$. לכן בציור במבחן יש נקודה מלאה ב-0.',
      ),
    ],
    summary:
        'בנקודת רציפות הטור שווה לאות. על קפיצה הוא נותן את האמצע, ולידה נשאר זיז של 9 אחוזים.',
    formulas: [
      r'1-\tfrac13+\tfrac15-\tfrac17+\dots=\tfrac\pi4',
      r'\sum_{n=1}^{\infty}\frac{\sin(nt)}n=\frac{\pi-t}2\quad(0<t<2\pi)',
    ],
  ),
  Lesson(
    33,
    'DC, הרמוניות וקיטום',
    Weight.useful,
    'הרצאה 10, מטלה 4',
    goal: 'לחשב את רכיב ה-DC של אות מתוך הציור שלו, ולהבין למה הוא מפריע.',
    cover: Sig([0, 1, 2, 0, 1, 2, 0, 1, 2]),
    cards: [
      LessonCard('השמות', [
        P(
          r'בפיתוח $x(t)=a_0+\sum a_k\cos(2\pi f_kt+\varphi_k)$ המחובר $a_0$ הוא **רכיב ה-DC**, וכל השאר הם **הרמוניות**.',
        ),
        P('רכיב ה-DC הוא הממוצע של האות על מחזור שלם:'),
        M(r'a_0=\frac1T\int_0^Tx(t)\,dt'),
        P(
          'למה? כל הרמוניה עולה ויורדת במידה שווה, ולכן הממוצע שלה על מחזור שלם הוא 0. נשאר רק הקבוע.',
        ),
      ], mark: Mark.definition),
      LessonCard('המשולש מההרצאה', [
        Graph(
          [Trace('x(t)', Role.input, _teeth)],
          x: Ruler(-4, 5, name: 't'),
          y: Ruler(0, 2),
        ),
        P(r'המחזור הוא $T=3$. במקום אינטגרל מחשבים שטח של משולש.'),
        Steps([
          Step(
            r'מותר להתחיל את המחזור מכל מקום, אז בוחרים קטע נוח, $[-1,2]$. שם יש משולש אחד שלם:',
            r'\int_0^Tx(t)\,dt=\int_a^{a+T}x(t)\,dt',
          ),
          Step('שטח המשולש, בסיס כפול גובה חלקי 2:', r'\frac{3\cdot2}2=3'),
          Step('מחלקים במחזור:', r'a_0=\frac33=1'),
        ]),
        Shot('l10_triangle', 'הרצאה 10, עמוד 1'),
      ], mark: Mark.example),
      LessonCard('שני אותות ממטלה 4', [
        P(r'**הראשון:** $x(t)=t-\lfloor t\rfloor$, החלק השברי של $t$.'),
        Graph(
          [Trace('x(t)', Role.input, _fraction)],
          x: Ruler(-3, 4, name: 't'),
          y: Ruler(0, 1, step: 0.5),
        ),
        P(
          r'הוא מחזורי עם $T=1$, כי $\lfloor t+1\rfloor=\lfloor t\rfloor+1$. השטח של משולש אחד הוא חצי, ולכן $a_0=\frac12$.',
        ),
        P(r'**השני:** $x(t)=\arcsin(\sin t)$.'),
        Graph(
          [Trace('x(t)', Role.input, _arcsin)],
          x: Ruler(-2, 3, step: 0.5, pi: true, name: 't'),
          y: Ruler(-0.5, 0.5, step: 0.25, pi: true),
        ),
        P(
          r'המחזור הוא $2\pi$, כי $\sin(t+2\pi)=\sin t$. מה שמעל הציר שווה למה שמתחתיו, ולכן $a_0=0$.',
        ),
      ], mark: Mark.exercise),
      LessonCard('היסט DC וקיטום', [
        P('במערכות שמע רכיב DC הוא מטרד. אם הוא לא 0 אומרים שיש לאות **היסט DC**.'),
        P(
          r'מערכת שמקבלת רק ערכים בין $-1$ ל-1 חותכת כל מה שמעבר. זה **קיטום** (clipping). ככה גם במערכת של 16 ביט, שיש לה ערך גדול ביותר. מזיזים את ההיסט:',
        ),
        clippingGraph,
        P(
          r'הפתרון: להחסיר מהאות את $a_0$. זה אפשרי כשכל האות שמור מראש. בזמן אמת הממוצע עוד לא ידוע.',
        ),
        Shot('l10_clipping', 'הרצאה 10, עמוד 2'),
      ]),
      LessonCard('עיוות שרוצים בו', [
        P(
          'שינוי צורה שנגרם מחיתוך נקרא **עיוות** (distortion). הוא מוסיף לאות הרמוניות שלא היו בו, ולכן הצליל נשמע אחרת.',
        ),
        P('בגיטרה חשמלית עושים את זה בכוונה: מגבירים את האות עד שהוא נחתך. זה אפקט הדיסטורשן.'),
        P('במבחני העבר לא שאלו על קיטום. חישוב ה-DC, לעומת זאת, חוזר בכל שאלת DFT.'),
      ]),
    ],
    questions: [
      Question(
        'dc-triangle',
        r'אות מחזורי עם $T=4$. בכל מחזור יש משולש אחד, בסיסו כל המחזור וגובהו 6. מה ה-DC?',
        options: ['3', '6', '12', '1.5'],
        answer: 0,
        why: r'השטח הוא $\frac{4\cdot6}2=12$, והממוצע $\frac{12}4=3$.',
        traps: {2: 'זה השטח. צריך עוד לחלק במחזור.'},
      ),
      Question(
        'dc-duty',
        'אות שווה 5 ברבע הראשון של כל מחזור, ו-1 בשאר. מה ה-DC?',
        options: ['2', '3', '1.25', '6'],
        answer: 0,
        why: r'$5\cdot\frac14+1\cdot\frac34=2$.',
        traps: {1: 'זה הממוצע של 5 ו-1, בלי להתחשב בכמה זמן כל אחד נמשך.'},
      ),
      Question(
        'dc-frac',
        r'מה ה-DC של $t-\lfloor t\rfloor$?',
        options: [r'$\frac12$', '1', '0', r'$\frac14$'],
        answer: 0,
        why: 'האות עולה מ-0 ל-1 בקו ישר בכל מחזור, ולכן הממוצע הוא חצי.',
      ),
      Question(
        'dc-cos2',
        r'מה ה-DC של $3+2\cos^2(7t)$?',
        options: ['4', '3', '5', '2'],
        answer: 0,
        why: r'$2\cos^2(7t)=1+\cos(14t)$, והקבוע הוא $3+1$.',
        traps: {1: 'גם הריבוע תורם קבוע.'},
      ),
      Question(
        'clip-fix',
        r'אות מקבל ערכים בין 0 ל-2, והמערכת מקבלת רק $[-1,1]$. מה עושים כדי שלא ייחתך?',
        options: ['מחסירים 1', 'מוסיפים 1', 'דוגמים מהר יותר', 'כופלים ב-2'],
        answer: 0,
        why: r'אחרי החיסור הערכים בין $-1$ ל-1. ההיסט ירד, וצורת האות לא השתנתה.',
      ),
      Question(
        'dc-anywhere',
        r'מחשבים את הממוצע על $[5,5+T]$ במקום על $[0,T]$. מה קורה לתוצאה?',
        options: ['לא משתנה', 'גדלה', 'תלוי בפאזה', 'קטנה פי 5'],
        answer: 0,
        why: 'באות מחזורי כל קטע באורך מחזור מכיל בדיוק את אותם ערכים, רק בסדר אחר.',
      ),
    ],
    summary: 'רכיב ה-DC הוא הממוצע על מחזור: שטח חלקי מחזור, מכל נקודת התחלה. כל השאר הרמוניות.',
    formulas: [r'a_0=\frac1T\int_0^Tx(t)\,dt', r'\int_0^Tx(t)\,dt=\int_a^{a+T}x(t)\,dt'],
  ),
  Lesson(
    34,
    'מתי סכום הוא מחזורי',
    Weight.must,
    'הרצאה 16',
    goal: 'להחליט אם סכום של גלים הוא מחזורי, ולמצוא את המחזור הקצר ביותר.',
    exams: ['2025 מועד א, שאלה 1', '2026 מועד ב, שאלה 1'],
    cover: Sig([4, 1, -1, 2, 3, -1, 0, 4, 1, -1, 2, 3]),
    cards: [
      LessonCard('שני גלים שנפגשים', [
        P(
          'שני גלים מתחילים יחד. הסכום שלהם חוזר על עצמו רק ברגע ששניהם מסיימים יחד מספר שלם של מחזורים.',
        ),
        Graph(
          [Trace(r'\cos(2\pi t)+\cos(2\pi f_2t)', Role.output, _together)],
          x: Ruler(0, 8, name: 't'),
          y: Ruler(-2, 2),
          knobs: [Knob('f_2', 0.25, 3, 1.5, step: 0.25)],
          say: _togetherSay,
        ),
        P('אם היחס בין התדרים לא רציונלי, הם לא ייפגשו לעולם.'),
      ]),
      LessonCard('המשפט', [
        P(
          r'אות $x(t)=a_0+\sum a_k\cos(2\pi f_kt+\varphi_k)$ מחזורי אם ורק אם כל היחסים $\frac{f_k}{f_1}$ רציונליים.',
        ),
        P('אז התדר של האות כולו הוא המחלק המשותף הגדול ביותר, והמחזור הוא ההופכי שלו:'),
        M(r'f=\gcd(f_1,f_2,\dots)\qquad T_0=\frac1f'),
        P('האמפליטודות, הפאזות וה-DC לא משנים כלום. רק התדרים קובעים.'),
      ], mark: Mark.theorem),
      LessonCard('gcd של שברים', [
        P(
          r'$\gcd(a,b)$ הוא המספר הגדול ביותר שנכנס מספר שלם של פעמים גם ב-$a$ וגם ב-$b$. למשל $\gcd(12,18)=6$.',
        ),
        P('זה עובד גם על שברים. מביאים למכנה משותף ומחשבים על המונים:'),
        Steps([
          Step(
            'מכנה משותף:',
            r'\gcd\big(\tfrac8{15},\tfrac25\big)=\gcd\big(\tfrac8{15},\tfrac6{15}\big)',
          ),
          Step('המכנה יוצא החוצה:', r'\frac{\gcd(8,6)}{15}=\frac2{15}'),
          Step(r'בדיקה: $\frac2{15}$ נכנס 4 פעמים ב-$\frac8{15}$ ו-3 פעמים ב-$\frac6{15}$.'),
        ]),
        P(
          r'במספרים גדולים מפרקים לגורמים ראשוניים, ולוקחים מכל גורם את החזקה הקטנה. $12=2^2\cdot3$ ו-$18=2\cdot3^2$, ולכן $\gcd(12,18)=2\cdot3=6$.',
        ),
        Shot('l16_gcd', 'הרצאה 16, עמוד 1'),
      ], mark: Mark.definition),
      LessonCard('שני מבחנים, אותו צעד', [
        P(r'**2026 מועד ב, 1ב.** התדרים הם $1.2$ ו-3. להוכיח ש-$T=\frac53$:'),
        M(r'\gcd\big(\tfrac65,\tfrac{15}5\big)=\tfrac35\qquad T=\tfrac53'),
        P(r'**2025 מועד א, 1א.** התדרים הם $\frac38$ ו-$\frac58$. להוכיח ש-$T=8$:'),
        M(r'\gcd\big(\tfrac38,\tfrac58\big)=\tfrac18\qquad T=8'),
        P('כשכתוב "הוכיחו", אפשר גם להציב ישירות:'),
        Steps([
          Step(
            r'מציבים $t+8$ בסינוס:',
            r'\sin\big(\pi(t+8)+\tfrac\pi4\big)=\sin\big(\pi t+\tfrac\pi4+8\pi\big)',
          ),
          Step(
            'ובקוסינוס:',
            r'\cos\big(\tfrac\pi4(t+8)-\tfrac\pi2\big)=\cos\big(\tfrac\pi4t-\tfrac\pi2+2\pi\big)',
          ),
          Step(r'התוספות $8\pi$ ו-$2\pi$ הן כפולות שלמות של $2\pi$, ולכן שום דבר לא השתנה.'),
        ]),
      ], mark: Mark.exam),
      LessonCard('לא לבלבל בין תדר למקדם של t', [
        P(r'בהרצאה 16 שואלים אם $\cos(\pi t)+\cos(2t)$ מחזורי, ורשום שם שהתדרים הם $\pi$ ו-2.'),
        P(r'אלה המקדמים של $t$. את התדרים מקבלים אחרי חלוקה ב-$2\pi$:'),
        M(r'f_1=\frac{\pi}{2\pi}=\frac12\qquad f_2=\frac2{2\pi}=\frac1\pi'),
        P(
          r'היחס $\frac{f_2}{f_1}=\frac2\pi$ לא רציונלי, ולכן האות לא מחזורי. המסקנה נכונה, כי בחילוק ה-$2\pi$ מצטמצם.',
        ),
        P('אבל כשמחשבים את המחזור עצמו, השכחה הזו כבר משנה את התשובה.'),
      ], mark: Mark.fix),
      LessonCard('הדוגמה השנייה, עם המחזור הנכון', [
        M(
          r'\sin\big(\tfrac{5\pi}{3\sqrt2}t\big)-\cos\big(\tfrac{3\sqrt2\pi}4t\big)+3\cos\big(\tfrac{2\pi}{3\sqrt8}t+1\big)',
        ),
        Steps([
          Step(
            r'מחלקים כל מקדם ב-$2\pi$:',
            r'f_1=\tfrac5{6\sqrt2}\qquad f_2=\tfrac{3\sqrt2}8\qquad f_3=\tfrac1{3\sqrt8}',
          ),
          Step(
            r'מוציאים גורם משותף $\frac1{12\sqrt2}$ מכולם:',
            r'f_1=\tfrac{10}{12\sqrt2}\qquad f_2=\tfrac9{12\sqrt2}\qquad f_3=\tfrac2{12\sqrt2}',
          ),
          Step(
            r'היחסים $\frac9{10}$ ו-$\frac15$ רציונליים, ולכן האות מחזורי, ו-$\gcd(10,9,2)=1$:',
            r'f=\frac1{12\sqrt2}\qquad T=12\sqrt2\approx16.97',
          ),
        ]),
        P(
          r'במחברת יצא $\frac{6\sqrt2}\pi$, כי ה-$2\pi$ לא חולק החוצה, והיחס הראשון נרשם $\frac92$ במקום $\frac9{10}$.',
        ),
      ], mark: Mark.fix),
    ],
    questions: [
      Question(
        'gcd-frac',
        r'כמה זה $\gcd\big(\frac34,\frac12\big)$?',
        options: [r'$\frac14$', r'$\frac12$', r'$\frac18$', r'$1$'],
        answer: 0,
        why: r'במכנה 4: $\gcd(3,2)=1$, ולכן $\frac14$.',
        traps: {
          1: r'$\frac12$ לא נכנס מספר שלם של פעמים ב-$\frac34$.',
          2: 'הוא נכנס בשניהם, אבל יש גדול ממנו.',
        },
      ),
      Question(
        'period-two',
        r'מה המחזור של $\cos(0.8\pi t)+3\cos(1.2\pi t)$?',
        options: ['5 שניות', '2.5 שניות', '10 שניות', '1 שנייה'],
        answer: 0,
        why: r'התדרים הם $0.4$ ו-$0.6$. ה-gcd הוא $0.2$, ולכן $T=5$.',
        traps: {1: r'שכחת לחלק ב-$2\pi$: התדרים הם 0.4 ו-0.6.'},
      ),
      Question(
        'period-irr',
        'איזה אות **לא** מחזורי?',
        options: [
          r'$\cos(2\pi t)+\cos(3t)$',
          r'$\cos(t)+\cos(3t)$',
          r'$\cos(\sqrt2t)+\cos(3\sqrt2t)$',
          r'$\cos(\pi t)+\cos(\frac{\pi t}7)$',
        ],
        answer: 0,
        why: r'היחס בין המקדמים הוא $\frac3{2\pi}$, לא רציונלי. בשאר היחסים הם 3, 3 ו-$\frac17$.',
        traps: {2: r'ה-$\sqrt2$ מצטמצם ביחס.'},
      ),
      Question(
        'period-exam',
        r'מה המחזור הקצר ביותר של $2\cos(2.4\pi t)+\cos(6\pi t)$?',
        options: [r'$\frac53$', r'$\frac56$', r'$\frac35$', r'$5$'],
        answer: 0,
        why: r'התדרים $\frac65$ ו-$\frac{15}5$, ולכן $f=\frac35$ והמחזור הוא $\frac53$.',
        traps: {2: 'זה התדר. המחזור הוא ההופכי.', 3: 'זה מחזור, אבל לא הקצר ביותר.'},
      ),
      Question(
        'period-three',
        'אות מורכב מהתדרים 2, 3 ו-4.5 הרץ. מה המחזור שלו?',
        options: ['2 שניות', 'שנייה אחת', 'חצי שנייה', '4.5 שניות'],
        answer: 0,
        why: r'$\gcd(2,3,4.5)=\frac{\gcd(4,6,9)}2=\frac12$, ולכן $T=2$.',
        traps: {1: r'ב-4.5 הרץ, אחרי שנייה עברו ארבעה מחזורים וחצי.'},
      ),
      Question(
        'period-phase',
        'משנים את הפאזות והאמפליטודות של כל הגלים בסכום. מה קורה למחזור?',
        options: ['לא משתנה', 'מתארך', 'מתקצר', 'האות מפסיק להיות מחזורי'],
        answer: 0,
        why: 'המחזור נקבע רק מהתדרים.',
      ),
    ],
    summary: r'סכום גלים מחזורי רק אם יחסי התדרים רציונליים. אז $T=\frac1{\gcd}$, אחרי שמחלקים ב-$2\pi$.',
    formulas: [
      r'f=\gcd(f_1,f_2,\dots)',
      r'T_0=\frac1f',
      r'\gcd\big(\tfrac am,\tfrac bm\big)=\tfrac{\gcd(a,b)}m',
    ],
  ),
  Lesson(
    35,
    'מקדמים ושן המסור',
    Weight.useful,
    'מבחן 2024 ב',
    goal: 'למצוא את מקדמי הטור באינטגרל, כשאי אפשר לפרק עם זהויות.',
    exams: ['2024 מועד ב, שאלה 3'],
    cover: Sig([4, 3, 2, 1, -1, -2, -3, 4, 3, 2, 1]),
    cards: [
      LessonCard('כשאין זהות', [
        P(
          'שן מסור, גל ריבועי ומשולש לא בנויים מסינוסים, ולכן אין מה לפתוח עם אוילר. את המקדמים מוצאים באינטגרל.',
        ),
        P(r'כותבים את הטור עם קוסינוס וסינוס לכל תדר, במקום עם פאזה:'),
        M(r'x(t)=a_0+\sum_{k=1}^{\infty}\Big(A_k\cos\tfrac{2\pi kt}T+B_k\sin\tfrac{2\pi kt}T\Big)'),
        M(r'A_k=\frac2T\int_0^Tx(t)\cos\tfrac{2\pi kt}T\,dt'),
        M(r'B_k=\frac2T\int_0^Tx(t)\sin\tfrac{2\pi kt}T\,dt'),
        P(
          'הנוסחאות האלה לא מופיעות בהרצאות, אבל במבחן של 2024 ב היה צריך אותן. כדאי לבדוק אם הן בדף הנוסחאות.',
        ),
      ], mark: Mark.definition),
      LessonCard('למה זה עובד', [
        P(r'כופלים את האות בגל שמחפשים, ומחשבים ממוצע. כל הגלים האחרים מתבטלים:'),
        Graph(
          [Trace(r'\cos(2\pi t)\cos(2\pi mt)', Role.output, _crossed)],
          x: Ruler(0, 1, step: 0.125, name: 't'),
          y: _unit,
          knobs: [Knob('m', 1, 6, 2)],
          say: _crossedSay,
        ),
        P('נשאר רק חצי מהמקדם, ולכן יש 2 לפני האינטגרל. אותו רעיון בדיוק יעמוד מאחורי ה-DFT.'),
      ]),
      LessonCard('לחסוך חצי מהעבודה', [
        Grid([
          ['האות', 'מה מתאפס'],
          [r'אי-זוגי, $x(-t)=-x(t)$', r'$a_0$ וכל $A_k$'],
          [r'זוגי, $x(-t)=x(t)$', r'כל $B_k$'],
        ]),
        P('למה? אות אי-זוגי כפול קוסינוס הוא אי-זוגי, והאינטגרל שלו על מחזור הוא 0.'),
        P(r'מזוג $A,B$ חוזרים לאמפליטודה ולפאזה דרך מספר מרוכב אחד:'),
        M(r'A\cos\theta+B\sin\theta=|A-Bj|\cos\big(\theta+\mathrm{Arg}(A-Bj)\big)'),
      ], mark: Mark.tip),
      LessonCard('מתוך 2024 מועד ב, שאלה 3א', [
        Shot('x24b_saw', 'מבחן 2024 מועד ב, שאלה 3'),
        P(r'להוכיח שלכל $t$ מתקיים $x(t)=\sum_{n=1}^{\infty}\frac{\sin(nt)}n$. 25 נקודות.'),
        Steps([
          Step(
            r'קוראים מהציור: $T=2\pi$, ועל $(0,2\pi)$ קו ישר מ-$\frac\pi2$ ל-$-\frac\pi2$:',
            r'x(t)=\frac{\pi-t}2',
          ),
          Step(
            r'האות אי-זוגי, ולכן $a_0=0$ וכל $A_n=0$. נשאר לחשב:',
            r'B_n=\frac1\pi\int_0^{2\pi}\frac{\pi-t}2\sin(nt)\,dt',
          ),
          Step(
            r'אינטגרציה בחלקים, גוזרים את $\pi-t$:',
            r'B_n=\frac1{2\pi}\Big[-(\pi-t)\frac{\cos(nt)}n\Big]_0^{2\pi}-\frac1{2\pi}\int_0^{2\pi}\frac{\cos(nt)}n\,dt',
          ),
          Step(
            'האינטגרל הימני הוא על מחזורים שלמים, ולכן 0. בסוגריים:',
            r'\frac\pi n-\Big({-}\frac\pi n\Big)=\frac{2\pi}n',
          ),
          Step('לכן:', r'B_n=\frac1{2\pi}\cdot\frac{2\pi}n=\frac1n'),
        ]),
      ], mark: Mark.exam),
      LessonCard('המילים "לכל t"', [
        P('השאלה מבקשת שוויון בכל נקודה, ולכן ההוכחה צריכה עוד שני משפטים:'),
        P(r'**בין הקפיצות** $x$ רציף וחלק למקוטעין, ולפי משפט פורייה הטור שווה לו.'),
        P(
          r'**על הקפיצות**, כלומר $t=2\pi m$, כל המחוברים הם $\sin(2\pi mn)=0$. גם האות שווה שם 0, כי בציור יש שם נקודה מלאה על הציר.',
        ),
        P('מי שמחשב את המקדמים ושוכח את הקפיצות מפסיד נקודות על משהו שלוקח שורה אחת.'),
      ], mark: Mark.exam),
      LessonCard('לראות את זה קורה', [
        Graph(
          [
            Trace('x(t)', Role.input, sawtooth, faint: true),
            Trace(r'\sum_{n=1}^{M}\frac{\sin(nt)}n', Role.output, _sawPartial),
          ],
          x: Ruler(-2, 4, pi: true, name: 't'),
          y: Ruler(-0.75, 0.75, step: 0.25, pi: true),
          knobs: [Knob('M', 1, 30, 3)],
        ),
        P(r'כל הסכומים החלקיים עוברים דרך 0 בנקודות $2\pi m$, ולידן רואים את הזיז של גיבס.'),
        P(r'סעיף ב, הצבת $t=\frac\pi2$, כבר נפתר בשיעור 32.'),
      ]),
    ],
    questions: [
      Question(
        'coef-half',
        r'מה הממוצע של $\cos^2(2\pi t)$ על מחזור?',
        options: [r'$\frac12$', '0', '1', r'$\frac14$'],
        answer: 0,
        why: r'$\cos^2(2\pi t)=\frac12+\frac12\cos(4\pi t)$, והגל מתמצע ל-0. מכאן בא ה-2 שלפני האינטגרל.',
      ),
      Question(
        'coef-ortho',
        r'כמה זה $\int_0^1\cos(2\pi t)\cos(6\pi t)\,dt$?',
        options: ['0', r'$\frac12$', '1', r'$\frac14$'],
        answer: 0,
        why: 'התדרים 1 ו-3 שונים. המכפלה היא גלים ב-2 וב-4 הרץ, והממוצע של שניהם 0.',
      ),
      Question(
        'coef-odd',
        'אות מחזורי הוא אי-זוגי. אילו מקדמים בטוח מתאפסים?',
        options: [r'$a_0$ וכל $A_k$', r'כל $B_k$', r'רק $a_0$', 'אף אחד'],
        answer: 0,
        why: 'אות אי-זוגי נבנה רק מסינוסים, שגם הם אי-זוגיים.',
        traps: {1: 'זה קורה באות זוגי.', 2: 'גם הקוסינוסים זוגיים, ולכן גם הם לא יכולים להופיע.'},
      ),
      Question(
        'coef-saw',
        r'בשן המסור $\sum_{n=1}^{\infty}\frac{\sin(nt)}n$, מה האמפליטודה של הגל $n=4$?',
        options: [r'$\frac14$', r'$4$', r'$\frac12$', '0'],
        answer: 0,
        why: r'המחובר הוא $\frac{\sin(4t)}4$.',
      ),
      Question(
        'coef-saw-phase',
        'כותבים גל של סינוס בתור קוסינוס. מה הפאזה?',
        options: [r'$-\frac\pi2$', r'$\frac\pi2$', '0', r'$\pi$'],
        answer: 0,
        why: r'$\sin(\theta)=\cos(\theta-\frac\pi2)$, וזה נכון לכל $n$.',
        given: [M(r'\tfrac14\sin(4t)=\tfrac14\cos(4t+\varphi)')],
      ),
      Question(
        'coef-pair',
        r'מה האמפליטודה של $5\cos\theta+12\sin\theta$?',
        options: ['13', '17', '7', '8.5'],
        answer: 0,
        why: r'$|5-12j|=\sqrt{25+144}=13$.',
        traps: {1: 'הקוסינוס והסינוס לא מגיעים לשיא יחד, ולכן לא מחברים.'},
      ),
    ],
    summary: 'כופלים בגל שמחפשים, עושים אינטגרל על מחזור ומחלקים בחצי מחזור. אות אי-זוגי נבנה רק מסינוסים.',
    formulas: [
      r'A_k=\frac2T\int_0^Tx(t)\cos\tfrac{2\pi kt}T\,dt',
      r'B_k=\frac2T\int_0^Tx(t)\sin\tfrac{2\pi kt}T\,dt',
      r'\frac{\pi-t}2=\sum_{n=1}^{\infty}\frac{\sin(nt)}n',
    ],
  ),
]);
