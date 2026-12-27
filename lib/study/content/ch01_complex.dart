import 'dart:math';

import '../dsp.dart';
import '../model.dart';

// What the moving pictures draw. In a Plane the first two knobs are the point.

List<Dot> _jPower(List<double> k) {
  final a = k[0] * pi / 2;
  return [Dot(cos(a), sin(a), 'j^{${k[0].round()}}', Role.output)];
}

String _jPowerSays(List<double> k) {
  final n = k[0].round(), r = n % 4;
  return '\$$n=4\\cdot ${n ~/ 4}+$r\$, ולכן \$j^{$n}=${const ['1', 'j', '-1', '-j'][r]}\$';
}

String _z(num x, num y) {
  final re = short(x).replaceAll('\u2212', '-'), im = short(y.abs());
  if (y == 0) return re;
  final j = im == '1' ? 'j' : '${im}j';
  if (x == 0) return y < 0 ? '-$j' : j;
  return '$re${y < 0 ? '-' : '+'}$j';
}

List<Dot> _mirror(List<double> k) => [
  Dot(k[0], k[1], 'z'),
  Dot(k[0], -k[1], r'\bar z', Role.system),
];
String _mirrorSays(List<double> k) {
  final [x, y] = k;
  return '\$z=${_z(x, y)}\$, \$\\bar z=${_z(x, -y)}\$ ו-\$z\\bar z=${short(x * x + y * y)}\$, '
      'כלומר \$|z|\\approx ${short(sqrt(x * x + y * y))}\$';
}

List<Dot> _angle(List<double> k) => [Dot(k[0], k[1], 'z', Role.output, true, true)];
String _angleSays(List<double> k) {
  final [x, y] = k;
  if (x == 0 && y == 0) return 'ל-0 אין ארגומנט.';
  final a = arg(x, y);
  return '\$z=${_z(x, y)}\$, ${x > 0
      ? 'בצד ימין'
      : x < 0
      ? 'בצד שמאל'
      : 'על הציר המדומה'}: \$\\mathrm{Arg}(z)\\approx ${_z(a, 0)}\$, שהן \$${(a * 180 / pi).round()}^\\circ\$';
}

List<Dot> _polar(List<double> k) => [
  Dot(k[0] * cos(k[1] * pi), k[0] * sin(k[1] * pi), 'z', Role.output, true, false, true),
];
String _polarSays(List<double> k) {
  final [r, t] = k;
  var p = t;
  while (p > 1) {
    p -= 2;
  }
  while (p <= -1) {
    p += 2;
  }
  final z = '\$z\\approx ${_z(r * cos(t * pi), r * sin(t * pi))}\$';
  return p == t
      ? '$z. זו ההצגה הראשית.'
      : '$z. ההצגה הראשית של אותה נקודה: \$${short(r)}e^{${piTex(p)}j}\$';
}

List<Dot> _onCircle(List<double> k) => [
  Dot(cos(k[0] * pi), sin(k[0] * pi), r'e^{\theta j}', Role.output, true, true, true),
];
String _onCircleSays(List<double> k) =>
    '\$\\cos\\theta\\approx ${_z(cos(k[0] * pi), 0)}\$ ו-\$\\sin\\theta\\approx ${_z(sin(k[0] * pi), 0)}\$';

List<Dot> _halves(List<double> k) {
  final c = cos(k[0] * pi), s = sin(k[0] * pi);
  return [
    Dot(c, s, r'e^{\theta j}'),
    Dot(c, -s, r'e^{-\theta j}', Role.system),
    Dot(c, 0, r'\cos\theta', Role.output, false),
  ];
}

List<Dot> _turn(List<double> k) {
  final c = cos(k[0] * pi), s = sin(k[0] * pi);
  return [const Dot(2, 1, 'z'), Dot(2 * c - s, 2 * s + c, r'e^{\theta j}z', Role.output)];
}

List<Dot> _roots(List<double> k) {
  final n = k[0].round();
  return [
    for (var i = 0; i < n; i++)
      Dot(
        cos(2 * pi * i / n),
        sin(2 * pi * i / n),
        i < 3 ? 'z_$i' : '',
        i == 1 ? Role.system : Role.output,
        i < 2,
      ),
  ];
}

String _rootsSay(List<double> k) {
  final n = k[0].round();
  return '$n שורשים, זווית של \$${short(360 / n)}^\\circ\$ בין כל שניים סמוכים. הסכום שלהם הוא 0.';
}

List<Dot> _line(List<double> k) => [Dot(1, k[0], '1+tj', Role.output, true, true)];
String _lineSays(List<double> k) =>
    '\$|f(t)|\\approx ${short(sqrt(1 + k[0] * k[0]))}\$ ו-\$\\mathrm{Arg}\\,f(t)\\approx ${_z(atan(k[0]), 0)}\$';
double _lineAbs(double t, List<double> _) => sqrt(1 + t * t);
double _lineArg(double t, List<double> _) => atan(t);
double _half(double t, List<double> _) => pi / 2;
double _minusHalf(double t, List<double> _) => -pi / 2;

double _saw(double t, List<double> _) => arg(cos(t), sin(t));
double _axisAbs(double t, List<double> _) => t.abs();
double _axisArg(double t, List<double> _) => t.abs() < 0.01
    ? double.nan
    : t > 0
    ? pi / 2
    : -pi / 2;
double _sinc(double t) => t == 0 ? 1 : sin(t) / t;
double _sincAbs(double t, List<double> _) => _sinc(t).abs();
double _sincArg(double t, List<double> _) {
  final s = _sinc(t);
  return s.abs() < 1e-3 ? double.nan : arg(s * cos(t), s * sin(t));
}

const ch01 = Chapter('א', 'מרוכבים', [
  Lesson(
    1,
    'חשבון וחזקות של j',
    Weight.must,
    'מטלה 1',
    goal: r'לחשב כל ביטוי עם $j$ ולהגיע לצורה $x+yj$, בלי להסתבך בחזקות.',
    cover: Sig([1, 0, -1, 0, 1, 0, -1, 0, 1]),
    cards: [
      LessonCard('למה מתחילים במרוכבים', [
        P('אות אפשר לתאר בשתי דרכים: כפונקציה של זמן, או כפונקציה של תדר.'),
        P(
          'בתיאור לפי תדר, לכל תדר יש גודל וגם זווית. מספר מרוכב אחד מחזיק את שניהם, ולכן כל התיאור הזה כתוב במרוכבים.',
        ),
        P(
          '**בכל חמשת מבחני העבר היה צריך את זה:** ב-DFT, בתגובת תדר או בטור פורייה. שבעת השיעורים הראשונים הם הכלים, והם חוזרים עד הסוף.',
        ),
        P(r'בקורס כותבים $j$ ולא $i$, כי בחשמל $i$ הוא זרם. גם ב-Python כותבים j.'),
      ]),
      LessonCard('מספר מרוכב', [
        M(r'z=x+yj\qquad j^2=-1'),
        P(
          r'$x$ הוא החלק הממשי ו-$y$ הוא החלק המדומה. **שניהם מספרים ממשיים**, וה-$j$ לא נכנס לחלק המדומה.',
        ),
        Grid([
          [r'$z$', r'$\mathrm{Re}(z)$', r'$\mathrm{Im}(z)$'],
          [r'$2-j$', r'$2$', r'$-1$'],
          [r'$2j$', r'$0$', r'$2$'],
          [r'$-1$', r'$-1$', r'$0$'],
        ]),
        P(
          'שני מספרים מרוכבים שווים רק אם גם החלקים הממשיים שווים וגם המדומים. לכן משוואה מרוכבת אחת היא שתי משוואות ממשיות.',
        ),
        P(r'מספר כמו $2j$, שיש לו רק חלק מדומה, נקרא מדומה טהור.'),
      ], mark: Mark.definition),
      LessonCard('חיבור וכפל', [
        P(
          r'מחברים חלק ממשי עם ממשי ומדומה עם מדומה. כופלים כמו סוגריים רגילים, ובסוף מחליפים $j^2$ ב-$-1$.',
        ),
        M('(1-2j)(2+3j)-(3+j)'),
        Steps([
          Step('פותחים סוגריים:', '2+3j-4j-6j^2-3-j'),
          Step(r'מציבים $j^2=-1$, ולכן $-6j^2=+6$:', '2+3j-4j+6-3-j'),
          Step('אוספים ממשי לבד ומדומה לבד:', '5-2j'),
        ]),
      ], mark: Mark.example),
      LessonCard(r'החזקות של $j$ מסתובבות', [
        P(r'כל כפל ב-$j$ הוא רבע סיבוב. אחרי ארבעה כפלים חוזרים להתחלה.'),
        Plane(
          moving: _jPower,
          size: 1.5,
          circle: 1,
          knobs: [Knob('n', 0, 12, 7)],
          say: _jPowerSays,
        ),
        P(r'לכן בחזקה גדולה חשוב רק **השארית בחלוקה ל-4**.'),
      ], mark: Mark.definition),
      LessonCard('חזקה גדולה', [
        M('(j^7-j^{17})^2'),
        Steps([
          Step(r'$7=4+3$ ו-$17=16+1$:', r'j^7=j^3=-j\qquad j^{17}=j'),
          Step('מציבים:', '(-j-j)^2=(-2j)^2'),
          Step('מעלים בריבוע:', '4j^2=-4'),
        ]),
      ], mark: Mark.example),
      LessonCard('ארבע חזקות רצופות מתאפסות', [
        M('j+j^2+j^3+j^4=j-1-j+1=0'),
        P(
          'כל רביעייה רצופה נותנת 0, לא משנה איפה מתחילים. לכן בסכום ארוך מוחקים רביעיות שלמות ונשארים עם השארית.',
        ),
        P(
          'זה לא טריק חד פעמי. אותו רעיון, של חזקות שמתפזרות סביב מעגל ומתאפסות, הוא הלב של ה-DFT.',
        ),
      ], mark: Mark.tip),
    ],
    questions: [
      Question(
        'cx-im-part',
        r'מה החלק המדומה של $4-7j$?',
        options: [r'$-7$', r'$-7j$', r'$7$', r'$4$'],
        answer: 0,
        why: r'החלק המדומה הוא המספר הממשי שכופל את $j$, עם הסימן שלו.',
        traps: {1: r'ה-$j$ עצמו לא שייך לחלק המדומה.', 2: 'הסימן הוא חלק מהמספר.'},
      ),
      Question(
        'cx-mul',
        r'חשבו $(2+j)(1+2j)(3-2j)$.',
        options: [r'$10+15j$', r'$-10+15j$', r'$10-15j$', r'$6-4j$'],
        answer: 0,
        why: r'$(2+j)(1+2j)=2+4j+j+2j^2=5j$. אחר כך $5j(3-2j)=15j-10j^2=10+15j$.',
        traps: {1: r'$-10j^2$ הוא $+10$, כי $j^2=-1$.'},
      ),
      Question(
        'j-power',
        r'כמה זה $j^{42}$?',
        options: [r'$-1$', r'$1$', r'$j$', r'$-j$'],
        answer: 0,
        why: r'$42=4\cdot 10+2$, ולכן $j^{42}=j^2=-1$.',
      ),
      Question(
        'j-sum',
        r'חשבו $j+j^2+j^3+\dots+j^{2023}$.',
        options: [r'$-1$', r'$0$', r'$j$', r'$-j$'],
        answer: 0,
        why: r'$2023=4\cdot 505+3$. הרביעיות מתאפסות, ונשארים שלושת הראשונים: $j-1-j=-1$.',
        traps: {1: r'2023 לא מתחלק ב-4. נשארים שלושה איברים.'},
      ),
      Question(
        'cx-re',
        r'חשבו $\mathrm{Re}\big((3+2j)(5-j)\big)$.',
        options: [r'$17$', r'$13$', r'$15$', r'$7$'],
        answer: 0,
        why: r'$(3+2j)(5-j)=15-3j+10j-2j^2=17+7j$.',
        traps: {
          1: r'$-2j^2$ הוא $+2$ ולא $-2$.',
          2: r'גם המכפלה $2j\cdot(-j)$ תורמת לחלק הממשי.',
          3: '7 הוא החלק המדומה.',
        },
      ),
      Question(
        'j-inverse',
        r'כמה זה $\frac{1}{j}$?',
        options: [r'$-j$', r'$j$', r'$-1$', r'$1$'],
        answer: 0,
        why: r'$j\cdot(-j)=-j^2=1$, ולכן ההופכי של $j$ הוא $-j$. זה יחזור בכל פעם שמחלקים ב-$2j$.',
      ),
    ],
    summary: r'כופלים כמו סוגריים רגילים, מחליפים $j^2$ ב-$-1$, ובחזקות של $j$ משאירים רק את השארית בחלוקה ל-4.',
    formulas: [r'j^2=-1,\quad \tfrac1j=-j', r'j^{4m+r}=j^r', r'j+j^2+j^3+j^4=0'],
  ),
  Lesson(
    2,
    'צמוד, ערך מוחלט וחילוק',
    Weight.must,
    'מטלה 1',
    goal: 'לחלק מספרים מרוכבים, ולמצוא ערך מוחלט בלי לחשב את המספר עצמו.',
    cover: Sig([3, 2, 1, 0, -1, -2, -3], -3),
    cards: [
      LessonCard('הצמוד', [
        P(r'לצמוד של $z=x+yj$ מסמנים $\bar z$, והוא $x-yj$: הופכים רק את הסימן של החלק המדומה.'),
        P(r'גוררים את $z$, ורואים שהצמוד הוא תמונת הראי שלו:'),
        Plane(
          moving: _mirror,
          size: 4,
          drag: true,
          knobs: [Knob('x', -4, 4, 3), Knob('y', -4, 4, 2)],
          say: _mirrorSays,
        ),
      ], mark: Mark.definition),
      LessonCard('הצמוד נכנס פנימה', [
        P(r'צמוד פעמיים מחזיר את המספר עצמו: $\overline{\bar z}=z$. ולגבי חשבון:'),
        M(r'\overline{z\pm w}=\bar z\pm\bar w'),
        M(
          r'\overline{zw}=\bar z\,\bar w\qquad \overline{\left(\tfrac{z}{w}\right)}=\tfrac{\bar z}{\bar w}',
        ),
        P('הצמוד גם שולף את החלקים:'),
        M(r'\mathrm{Re}(z)=\tfrac12(z+\bar z)\qquad \mathrm{Im}(z)=\tfrac1{2j}(z-\bar z)'),
        P(
          r'ומכאן מבחן פשוט: **$z$ ממשי בדיוק כאשר $\bar z=z$**. ככה נוכיח בהמשך ש-DFT של אות מסוים יוצא ממשי.',
        ),
      ], mark: Mark.theorem),
      LessonCard('ערך מוחלט', [
        M(r'|z|=\sqrt{x^2+y^2}\qquad z\,\bar z=|z|^2'),
        P(
          r'למשל $|{-}4-3j|=\sqrt{16+9}=5$, $|2j|=2$ ו-$|{-}7|=7$. אם $z$ ממשי זה הערך המוחלט הרגיל.',
        ),
        P('ערך מוחלט מתחלק יפה על פני כפל, חילוק וחזקה:'),
        M(r'|zw|=|z||w|\qquad \left|\tfrac zw\right|=\tfrac{|z|}{|w|}\qquad |z^n|=|z|^n'),
        P(r'**על חיבור הוא לא מתחלק.** $|1+j|=\sqrt2$, ולא 2.'),
        P(r'ו-$|z|=0$ רק כאשר $z=0$.'),
      ], mark: Mark.definition),
      LessonCard('לחלק מספרים מרוכבים', [
        P(r'כופלים מונה ומכנה בצמוד של המכנה. המכנה הופך ל-$w\bar w=|w|^2$, מספר ממשי.'),
        M(r'\frac{6+7j}{4-j}'),
        Steps([
          Step(r'הצמוד של $4-j$ הוא $4+j$:', r'\frac{(6+7j)(4+j)}{(4-j)(4+j)}'),
          Step('פותחים סוגריים למעלה, ולמטה סכום ריבועים:', r'\frac{24+6j+28j-7}{16+1}'),
          Step('אוספים ומחלקים:', r'\frac{17+34j}{17}=1+2j'),
        ]),
      ], mark: Mark.example),
      LessonCard('הדרך הקצרה לערך מוחלט', [
        M(r'\left|\frac1{1-2j}-\frac1{1-3j}\right|'),
        P(
          'אפשר לחלק כל שבר, לחסר, ואז לחשב ערך מוחלט. קצר יותר לעשות מכנה משותף ולתת לערך המוחלט להתחלק:',
        ),
        Steps([
          Step(
            'מכנה משותף:',
            r'\left|\frac{(1-3j)-(1-2j)}{(1-2j)(1-3j)}\right|=\left|\frac{-j}{(1-2j)(1-3j)}\right|',
          ),
          Step('ערך מוחלט לכל גורם לבד:', r'\frac{|{-}j|}{|1-2j||1-3j|}=\frac{1}{\sqrt5\sqrt{10}}'),
          Step('מפשטים:', r'\frac1{\sqrt{50}}=\frac1{5\sqrt2}'),
        ]),
        P(
          r'אותו דבר בחזקה גבוהה: $|(\sqrt3+j)^{10}|=|\sqrt3+j|^{10}=2^{10}=1024$. לא פותחים אף סוגר.',
        ),
      ], mark: Mark.example),
      LessonCard('ערך מוחלט של סכום', [
        M(r'|z\pm w|^2=|z|^2\pm2\,\mathrm{Re}(z\bar w)+|w|^2'),
        P(
          r'זו נוסחת $(a+b)^2$, רק שבאמצע יש חלק ממשי. מוכיחים אותה דרך $|z+w|^2=(z+w)(\bar z+\bar w)$.',
        ),
        P(r'במטלה ביקשו להוכיח בעזרתה ש-$|\bar z+\frac1z|=|z|+\frac1{|z|}$:'),
        Steps([
          Step(
            'מעלים בריבוע לפי הנוסחה:',
            r'\left|\bar z+\tfrac1z\right|^2=|z|^2+2\,\mathrm{Re}\!\left(\bar z\cdot\tfrac1{\bar z}\right)+\tfrac1{|z|^2}',
          ),
          Step('המכפלה באמצע היא 1:', r'|z|^2+2+\tfrac1{|z|^2}=\left(|z|+\tfrac1{|z|}\right)^2'),
          Step('שני הצדדים חיוביים, ולכן מותר להוציא שורש.'),
        ]),
      ], mark: Mark.theorem),
    ],
    questions: [
      Question(
        'cx-conj-sum',
        r'$z=3-5j$. כמה זה $z+\bar z$?',
        options: [r'$6$', r'$-10j$', r'$0$', r'$34$'],
        answer: 0,
        why: r'$z+\bar z=2\,\mathrm{Re}(z)=6$. החלקים המדומים מתקזזים.',
        traps: {1: r'זה $z-\bar z$.', 3: r'זה $z\bar z$, כלומר $|z|^2$.'},
      ),
      Question(
        'cx-div',
        r'חשבו $\frac{1-17j}{3-j}-\frac{5-9j}{2+7j}$.',
        options: [r'$3-4j$', r'$1-6j$', r'$2-5j$', r'$3-6j$'],
        answer: 0,
        why: r'$\frac{(1-17j)(3+j)}{10}=2-5j$, וגם $\frac{(5-9j)(2-7j)}{53}=-1-j$. ההפרש: $2-5j+1+j=3-4j$.',
        traps: {1: 'חיברת במקום לחסר.', 2: 'זה רק השבר הראשון.', 3: r'$-(-j)$ הוא $+j$.'},
      ),
      Question(
        'cx-im-ratio',
        r'חשבו $\mathrm{Im}\left(\frac{1-2j}{1+2j}\right)$.',
        options: [r'$-\frac45$', r'$-\frac35$', r'$\frac45$', r'$0$'],
        answer: 0,
        why: r'$\frac{(1-2j)^2}{5}=\frac{1-4j-4}{5}=\frac{-3-4j}{5}$.',
        traps: {1: 'זה החלק הממשי.'},
      ),
      Question(
        'cx-abs-diff',
        r'חשבו $\left|\frac{2+j}{2-j}-\frac{3-j}{3+j}\right|$.',
        options: [r'$\sqrt2$', r'$0$', r'$2$', r'$\frac75$'],
        answer: 0,
        why: r'השברים הם $\frac{3+4j}{5}$ ו-$\frac{4-3j}{5}$. ההפרש $\frac{-1+7j}{5}$, וגודלו $\frac{\sqrt{50}}{5}=\sqrt2$.',
        traps: {1: r'לשני השברים גודל 1, אבל $|z-w|$ הוא לא $|z|-|w|$.'},
      ),
      Question(
        'cx-abs-pow',
        r'כמה זה $|(1+j)^8|$?',
        options: [r'$16$', r'$8$', r'$256$', r'$4$'],
        answer: 0,
        why: r'$|1+j|=\sqrt2$, ו-$(\sqrt2)^8=2^4=16$.',
        traps: {2: r'$|1+j|$ הוא $\sqrt2$ ולא 2.'},
      ),
    ],
    summary: r'חילוק: כופלים בצמוד של המכנה. ערך מוחלט מתחלק על כפל, חילוק וחזקה, אבל לא על חיבור.',
    formulas: [
      r'z\bar z=|z|^2=x^2+y^2',
      r'\frac zw=\frac{z\bar w}{|w|^2}',
      r'|zw|=|z||w|,\quad |z^n|=|z|^n',
      r'z+\bar z=2\,\mathrm{Re}(z),\quad z-\bar z=2j\,\mathrm{Im}(z)',
    ],
  ),
  Lesson(
    3,
    'המישור המרוכב ו-Arg',
    Weight.must,
    'מטלה 1',
    goal: r'למצוא את הזווית של כל מספר מרוכב, גם כשהמחשבון נותן תשובה לא נכונה.',
    cover: Sig([0, 1, 2, 3, -2, -1, 0]),
    cards: [
      LessonCard('מספר הוא נקודה', [
        P(r'את $x+yj$ מציירים בנקודה $(x,y)$: ממשי לרוחב, מדומה לגובה.'),
        Plane(
          size: 4,
          dots: [
            Dot(-2, 3, '-2+3j', Role.input, true, false, true),
            Dot(4, 0, '4', Role.system),
            Dot(0, -2, '-2j', Role.output),
          ],
        ),
        P(
          r'$|z|$ הוא המרחק מהראשית, ו-$|z-w|$ הוא המרחק בין שתי הנקודות. הצמוד הוא שיקוף ביחס לציר הממשי.',
        ),
      ], mark: Mark.definition),
      LessonCard('הארגומנט', [
        P(r'הזווית של $z$ עם הצד החיובי של הציר הממשי. בחצי העליון היא חיובית, ובתחתון שלילית.'),
        M(r'\mathrm{Arg}(z)\in(-\pi,\pi]'),
        Plane(
          moving: _angle,
          size: 4,
          drag: true,
          knobs: [Knob('x', -4, 4, -2), Knob('y', -4, 4, 1)],
          say: _angleSays,
        ),
        P(
          r'כדאי לגרור דרך הציר השלילי: הזווית קופצת מ-$180^\circ$ ל-$-180^\circ$ בבת אחת. הקפיצה הזו תופיע בכל גרף פאזה בקורס.',
        ),
      ], mark: Mark.definition),
      LessonCard('חמישה מקרים', [
        P(
          r'$\tan\theta=\frac yx$, אבל $\arctan$ מחזיר רק זוויות בין $-\frac\pi2$ ל-$\frac\pi2$, כלומר רק בצד ימין. בצד שמאל צריך לתקן.',
        ),
        Grid([
          ['איפה', r'$\mathrm{Arg}(x+yj)$'],
          [r'$x>0$', r'$\arctan\frac yx$'],
          [r'$x<0,\ y\ge0$', r'$\arctan\frac yx+\pi$'],
          [r'$x<0,\ y<0$', r'$\arctan\frac yx-\pi$'],
          [r'$x=0,\ y>0$', r'$\frac\pi2$'],
          [r'$x=0,\ y<0$', r'$-\frac\pi2$'],
        ]),
        P(r'ל-$z=0$ אין ארגומנט.'),
      ], mark: Mark.theorem),
      LessonCard(r'למצוא את $\mathrm{Arg}(-2+j)$', [
        Steps([
          Step(
            r'קודם ציור: $x=-2$, $y=1$. צד שמאל למעלה, אז התשובה חייבת להיות בין $90^\circ$ ל-$180^\circ$.',
          ),
          Step(
            'המחשבון נותן זווית בצד הלא נכון:',
            r'\arctan\left(\tfrac{1}{-2}\right)\approx-27^\circ',
          ),
          Step(r'מוסיפים $\pi$:', r'\mathrm{Arg}(-2+j)\approx-27^\circ+180^\circ=153^\circ'),
        ]),
        P(r'באותה דרך $\mathrm{Arg}(-2-j)\approx27^\circ-180^\circ=-153^\circ$.'),
        P('**תמיד לצייר קודם.** הציור תופס את הטעות הזו בשנייה.'),
      ], mark: Mark.example),
      LessonCard('זוויות לזכור', [
        Grid(
          [
            [r'$\frac{|y|}{|x|}$', 'זווית עם הציר הממשי', 'דוגמה'],
            [r'$\frac1{\sqrt3}$', r'$\frac\pi6=30^\circ$', r'$\sqrt3+j$'],
            [r'$1$', r'$\frac\pi4=45^\circ$', r'$2+2j$'],
            [r'$\sqrt3$', r'$\frac\pi3=60^\circ$', r'$1+\sqrt3j$'],
          ],
          flex: [1, 1.5, 1.2],
        ),
        P(r'מוצאים את הזווית החדה עם הציר הממשי, ואז מסתכלים באיזה רביע נמצאים.'),
      ], mark: Mark.tip),
      LessonCard('מה כפל עושה לזווית', [
        P(r'**כפל במספר חיובי** $a>0$ לא משנה זווית: $\mathrm{Arg}(az)=\mathrm{Arg}(z)$.'),
        P(
          r'**צמוד והופכי** הופכים אותה: $\mathrm{Arg}(\bar z)=\mathrm{Arg}(\frac1z)=-\mathrm{Arg}(z)$.',
        ),
        P(
          r'ההופכי הוא $\frac1z=\frac{\bar z}{|z|^2}$, כלומר הצמוד כפול מספר חיובי. לכן הזווית שלהם זהה.',
        ),
        P(
          r'יש יוצא דופן אחד: מספר ממשי שלילי. $\mathrm{Arg}(-1)=\pi$, וגם לצמוד שלו, שהוא אותו מספר.',
        ),
        P(r'**כפל במינוס** מסובב חצי סיבוב. מוסיפים או מחסירים $\pi$, מה שמשאיר אותנו בתחום:'),
        M(
          r'\mathrm{Arg}(-z)=\begin{cases}\mathrm{Arg}(z)-\pi&\mathrm{Im}(z)>0\\\mathrm{Arg}(z)+\pi&\mathrm{Im}(z)<0\end{cases}',
        ),
      ], mark: Mark.theorem),
      LessonCard('מרחק במישור', [
        P(r'להראות שהמשולש עם הקודקודים $z_1=-2+3j$, $z_2=-5-4j$ ו-$z_3=2-j$ שווה שוקיים.'),
        Plane(
          size: 6,
          closed: true,
          dots: [
            Dot(-2, 3, 'z_1', Role.output, false),
            Dot(-5, -4, 'z_2', Role.output, false),
            Dot(2, -1, 'z_3', Role.output, false),
          ],
        ),
        Steps([
          Step('צלע היא ערך מוחלט של הפרש:', r'|z_1-z_2|=|3+7j|=\sqrt{58}'),
          Step('הצלע השנייה:', r'|z_2-z_3|=|{-}7-3j|=\sqrt{58}'),
          Step(r'השלישית $|z_1-z_3|=|{-}4+4j|=\sqrt{32}$. שתיים שוות, ולכן שווה שוקיים.'),
        ]),
      ], mark: Mark.example),
    ],
    questions: [
      Question(
        'arg-q4',
        r'חשבו $\mathrm{Arg}(\sqrt2-\sqrt2j)$.',
        options: [r'$-\frac\pi4$', r'$\frac\pi4$', r'$\frac{3\pi}4$', r'$\frac{7\pi}4$'],
        answer: 0,
        why: r'צד ימין למטה, ולכן $\arctan(-1)=-\frac\pi4$ בלי תיקון.',
        traps: {3: r'זו אותה נקודה, אבל הארגומנט חייב להיות בתחום $(-\pi,\pi]$.'},
      ),
      Question(
        'arg-q3',
        r'חשבו $\mathrm{Arg}(-\sqrt3-j)$.',
        options: [r'$-\frac{5\pi}6$', r'$\frac\pi6$', r'$\frac{5\pi}6$', r'$\frac{7\pi}6$'],
        answer: 0,
        why: r'צד שמאל למטה: $\arctan\frac1{\sqrt3}-\pi=\frac\pi6-\pi=-\frac{5\pi}6$.',
        traps: {
          1: r'זה מה שהמחשבון נותן. הנקודה בצד שמאל, ולכן מתקנים ב-$\pi$.',
          3: r'הכיוון נכון, אבל המספר מחוץ לתחום $(-\pi,\pi]$.',
        },
      ),
      Question(
        'arg-real-neg',
        r'מה הארגומנט של $-3$?',
        options: [r'$\pi$', r'$-\pi$', r'$0$', 'לא מוגדר'],
        answer: 0,
        why: r'$-3$ נמצא על הציר השלילי. התחום $(-\pi,\pi]$ כולל את $\pi$ ולא את $-\pi$.',
        traps: {2: r'זווית 0 היא הצד החיובי.', 3: 'רק ל-0 אין ארגומנט.'},
      ),
      Question(
        'arg-imag',
        r'מה הארגומנט של $5j$?',
        options: [r'$\frac\pi2$', r'$0$', r'$5$', r'$\pi$'],
        answer: 0,
        why:
            r'הנקודה על הציר המדומה, ישר למעלה: $\frac\pi2$, שהן $90^\circ$. ה-5 משנה רק את המרחק.',
      ),
      Question(
        'arg-minus',
        r'$\mathrm{Arg}(z)=\frac{2\pi}3$. כמה זה $\mathrm{Arg}(-z)$?',
        options: [r'$-\frac\pi3$', r'$\frac{5\pi}3$', r'$-\frac{2\pi}3$', r'$\frac\pi3$'],
        answer: 0,
        why: r'חצי סיבוב. $\frac{2\pi}3+\pi$ יוצא מהתחום, ולכן מחסירים: $\frac{2\pi}3-\pi=-\frac\pi3$.',
        traps: {2: r'זה הארגומנט של הצמוד $\bar z$.'},
      ),
      Question(
        'cx-distance',
        r'מה המרחק בין $1+2j$ ל-$4-2j$?',
        options: [r'$5$', r'$3$', r'$\sqrt7$', r'$25$'],
        answer: 0,
        why: r'$|(1+2j)-(4-2j)|=|{-}3+4j|=\sqrt{9+16}=5$.',
      ),
    ],
    summary: r'מציירים את הנקודה, מחשבים $\arctan\frac yx$, ואם היא בצד שמאל מתקנים ב-$\pi$ כך שהתוצאה תישאר ב-$(-\pi,\pi]$.',
    formulas: [
      r'\mathrm{Arg}(z)\in(-\pi,\pi]',
      r'x<0:\ \arctan\tfrac yx\pm\pi',
      r'\mathrm{Arg}(\bar z)=-\mathrm{Arg}(z)',
    ],
  ),
  Lesson(
    4,
    'הצגה מעריכית',
    Weight.must,
    'מטלה 1',
    goal: r'לעבור בין $x+yj$ ל-$re^{\theta j}$, ולחשב חזקות גבוהות בשורה אחת.',
    cover: Sig([1, 2, 4, 3, 2, 1, 1]),
    cards: [
      LessonCard(r'מה זה $e$ בחזקת מספר מרוכב', [
        M(r'e^{x+yj}=e^x(\cos y+j\sin y)'),
        P(r'**החלק הממשי של החזקה קובע את הגודל, והחלק המדומה את הזווית.**'),
        Grid(
          [
            ['ביטוי', 'חישוב', 'תוצאה'],
            [r'$e^{\frac\pi3j}$', r'$\cos\frac\pi3+j\sin\frac\pi3$', r'$\frac12+\frac{\sqrt3}2j$'],
            [r'$e^{\ln2+3\pi j}$', r'$2(\cos3\pi+j\sin3\pi)$', r'$-2$'],
            [
              r'$e^{\frac56\pi j}$',
              r'$\cos\frac{5\pi}6+j\sin\frac{5\pi}6$',
              r'$-\frac{\sqrt3}2+\frac12j$',
            ],
            [r'$e^{1-j}$', r'$e(\cos1-j\sin1)$', r'$\approx1.47-2.29j$'],
          ],
          flex: [1, 1.7, 1.4],
        ),
      ], mark: Mark.definition),
      LessonCard('חוקי החזקות נשארים', [
        M(r'e^{z+w}=e^ze^w\qquad (e^z)^n=e^{nz}'),
        M(r'\overline{e^z}=e^{\bar z}\qquad |e^z|=e^{\mathrm{Re}(z)}'),
        P('ודבר אחד חדש, שלא קיים בממשיים:'),
        M(r'e^{z+2\pi j}=e^z'),
        P(r'סיבוב שלם לא משנה כלום. לכן $e^z$ מחזורית, ומשוויון $e^z=e^w$ אי אפשר להסיק ש-$z=w$.'),
        P(
          r'החוק הראשון נובע מנוסחאות הסכום. עבור $z=a+bj$ ו-$w=c+dj$ כופלים $(\cos b+j\sin b)(\cos d+j\sin d)$ ומקבלים',
        ),
        M(r'\cos(b+d)+j\sin(b+d)=e^{(b+d)j}'),
        P('שתי הוכחות שביקשו במטלה:'),
        Steps([
          Step(
            r'הצמוד: $\cos$ זוגית ו-$\sin$ אי-זוגית, ולכן',
            r'\overline{e^{x+yj}}=e^x(\cos y-j\sin y)=e^{x-yj}=e^{\bar z}',
          ),
          Step('הגודל: ', r'|e^{x+yj}|=e^x\sqrt{\cos^2y+\sin^2y}=e^x'),
        ]),
      ], mark: Mark.theorem),
      LessonCard('ההצגה המעריכית', [
        M(r'z=|z|\,e^{j\,\mathrm{Arg}(z)}'),
        P(
          r'גודל וזווית במקום רוחב וגובה. כשהזווית בתחום $(-\pi,\pi]$ זו **ההצגה הראשית**. הצורה $x+yj$ נקראת קרטזית, וחוזרים אליה עם $x=r\cos\theta$ ו-$y=r\sin\theta$.',
        ),
        Plane(
          moving: _polar,
          size: 3,
          knobs: [
            Knob('r', 0.5, 3, 2, step: 0.5),
            Knob(r'\theta', -3, 3, 0.75, step: 0.25, pi: true),
          ],
          say: _polarSays,
        ),
      ], mark: Mark.definition),
      LessonCard('אותה נקודה, אינסוף הצגות', [
        P(r'שתי הצגות מתארות אותו מספר אם הגודל זהה והזוויות נבדלות בכפולה שלמה של $2\pi$.'),
        P(
          r'למשל $3e^{\frac{6\pi}5j}$ ו-$3e^{-\frac{14\pi}5j}$: ההפרש הוא $\frac{20\pi}5=4\pi$, ולכן זה אותו מספר. אף אחת מהן לא ראשית.',
        ),
        Steps([
          Step(
            r'כדי להגיע להצגה הראשית מחסירים $2\pi$ עד שנכנסים לתחום:',
            r'\tfrac{6\pi}5-2\pi=-\tfrac{4\pi}5',
          ),
          Step('ולכן:', r'3e^{\frac{6\pi}5j}=3e^{-\frac{4\pi}5j}'),
          Step(
            'אותו דבר כדי למצוא ארגומנט:',
            r'\mathrm{Arg}\big(\sqrt2e^{\frac{8\pi}3j}\big)=\tfrac{8\pi}3-2\pi=\tfrac{2\pi}3',
          ),
        ]),
      ], mark: Mark.example),
      LessonCard('שש המרות', [
        P('מכסים את הצד השמאלי של הטבלה ומנסים לבד: גודל, ציור, זווית.'),
        Grid([
          ['הצגה ראשית', 'קרטזית'],
          [r'$2e^{-\frac\pi4j}$', r'$\sqrt2-\sqrt2j$'],
          [r'$3e^{\pi j}$', r'$-3$'],
          [r'$2e^{\frac{2\pi}3j}$', r'$-1+\sqrt3j$'],
          [r'$2e^{0j}$', r'$2$'],
          [r'$2\sqrt3e^{-\frac\pi3j}$', r'$\sqrt3-3j$'],
          [r'$e^{-\frac{3\pi}4j}$', r'$-\frac1{\sqrt2}-\frac1{\sqrt2}j$'],
        ]),
      ], mark: Mark.example),
      LessonCard('חזקות גבוהות', [
        P('בכפל מכפילים גדלים ומחברים זוויות. בחזקה מעלים את הגודל וכופלים את הזווית.'),
        M(r'\frac{(1-\sqrt3j)^7(1+j)^8}{(\sqrt3-j)^5}'),
        Steps([
          Step(
            'כל גורם להצגה מעריכית:',
            r'\frac{(2e^{-\frac\pi3j})^7(\sqrt2e^{\frac\pi4j})^8}{(2e^{-\frac\pi6j})^5}',
          ),
          Step('הגדלים:', r'\frac{2^7\cdot2^4}{2^5}=2^6=64'),
          Step('הזוויות:', r'-\tfrac{7\pi}3+2\pi+\tfrac{5\pi}6=\tfrac{\pi}2'),
          Step('מחברים:', r'64e^{\frac\pi2j}=64j'),
        ]),
        P(
          '**חיבור עושים בצורה קרטזית, כפל וחזקה בצורה מעריכית.** שווה לעבור ביניהן גם באמצע תרגיל.',
        ),
      ], mark: Mark.example),
    ],
    questions: [
      Question(
        'exp-cart',
        r'כתבו את $e^{\frac12+\pi j}$ בצורה $x+yj$.',
        options: [r'$-\sqrt e$', r'$\sqrt e$', r'$\sqrt e\,j$', r'$-\frac e2$'],
        answer: 0,
        why: r'$e^{\frac12}(\cos\pi+j\sin\pi)=-\sqrt e$.',
        traps: {1: r'$\cos\pi=-1$.', 3: r'$e^{\frac12}$ הוא $\sqrt e$ ולא $\frac e2$.'},
      ),
      Question(
        'exp-abs',
        r'כמה זה $|e^{2-3j}|$?',
        options: [r'$e^2$', r'$e^{\sqrt{13}}$', r'$1$', r'$e^{-1}$'],
        answer: 0,
        why: r'רק החלק הממשי של החזקה משפיע על הגודל: $e^{\mathrm{Re}(2-3j)}=e^2$.',
        traps: {1: r'חישבת את $|2-3j|$. הגודל תלוי רק בחלק הממשי.'},
      ),
      Question(
        'exp-principal',
        r'מה ההצגה המעריכית הראשית של $\sqrt3-3j$?',
        options: [
          r'$2\sqrt3\,e^{-\frac\pi3j}$',
          r'$2\sqrt3\,e^{\frac\pi3j}$',
          r'$12\,e^{-\frac\pi3j}$',
          r'$2\sqrt3\,e^{-\frac\pi6j}$',
        ],
        answer: 0,
        why: r'$|z|=\sqrt{3+9}=2\sqrt3$. צד ימין למטה, ו-$\arctan(-\sqrt3)=-\frac\pi3$.',
        traps: {2: r'12 הוא $|z|^2$.', 3: r'$\frac{|y|}{|x|}=\sqrt3$, וזה $60^\circ$.'},
      ),
      Question(
        'exp-pow-neg',
        r'חשבו $\left(\frac1{\sqrt2}-\frac1{\sqrt2}j\right)^{-6}$.',
        options: [r'$-j$', r'$j$', r'$1$', r'$-1$'],
        answer: 0,
        why: r'$(e^{-\frac\pi4j})^{-6}=e^{\frac{3\pi}2j}=-j$.',
      ),
      Question(
        'exp-arg-pow',
        r'חשבו $\mathrm{Arg}\big((-1+j)^7\big)$.',
        options: [r'$-\frac{3\pi}4$', r'$\frac{3\pi}4$', r'$\frac{5\pi}4$', r'$\frac{21\pi}4$'],
        answer: 0,
        why: r'$7\cdot\frac{3\pi}4=\frac{21\pi}4$. מחסירים $6\pi$ ומקבלים $-\frac{3\pi}4$.',
        traps: {
          2: r'אותה נקודה, אבל מחוץ לתחום $(-\pi,\pi]$.',
          3: r'נכון עד כאן. נשאר להכניס לתחום.',
        },
      ),
      Question(
        'exp-pow-30',
        r'חשבו $\left(\frac{1+\sqrt3j}{1-j}\right)^{30}$.',
        options: [r'$-2^{15}j$', r'$2^{15}j$', r'$-2^{30}j$', r'$2^{15}$'],
        answer: 0,
        why: r'$\frac{2e^{\frac\pi3j}}{\sqrt2e^{-\frac\pi4j}}=\sqrt2\,e^{\frac{7\pi}{12}j}$. בחזקת 30: $2^{15}e^{17.5\pi j}$, ו-$17.5\pi-18\pi=-\frac\pi2$.',
        traps: {2: r'$(\sqrt2)^{30}=2^{15}$.'},
      ),
    ],
    summary:
        'גודל וזווית במקום רוחב וגובה. בכפל הזוויות מתחברות, בחזקה הן נכפלות, ובסוף מחזירים לתחום.',
    formulas: [
      r'e^{x+yj}=e^x(\cos y+j\sin y)',
      r'z=|z|e^{j\,\mathrm{Arg}(z)}',
      r're^{\theta j}=re^{(\theta+2\pi k)j}',
      r'(re^{\theta j})^n=r^ne^{n\theta j}',
    ],
  ),
  Lesson(
    5,
    'אוילר ואוילר הפוכה',
    Weight.must,
    'מטלה 1',
    goal: 'להפוך סינוס וקוסינוס למעריכיות ובחזרה. זה הצעד הראשון בכל שאלת פורייה.',
    exams: ['הצעד הראשון בכל שאלת טור פורייה'],
    cover: Sig([4, 3, 0, -3, -4, -3, 0, 3, 4]),
    cards: [
      LessonCard('נוסחת אוילר', [
        M(r'e^{\theta j}=\cos\theta+j\sin\theta'),
        P(
          r'הגודל הוא תמיד 1, ולכן הנקודה נמצאת על מעגל היחידה. הרוחב שלה הוא $\cos\theta$ והגובה $\sin\theta$.',
        ),
        Plane(
          moving: _onCircle,
          size: 1.5,
          circle: 1,
          knobs: [Knob(r'\theta', -1, 1, 0.25, step: 1 / 12, pi: true)],
          say: _onCircleSays,
        ),
      ], mark: Mark.definition),
      LessonCard('אוילר ההפוכה', [
        M(r'\cos\theta=\frac{e^{\theta j}+e^{-\theta j}}2'),
        M(r'\sin\theta=\frac{e^{\theta j}-e^{-\theta j}}{2j}'),
        P('שתי נקודות סימטריות. כשמחברים אותן הגבהים מתקזזים, והממוצע נוחת על הציר הממשי:'),
        Plane(
          moving: _halves,
          size: 1.5,
          circle: 1,
          knobs: [Knob(r'\theta', -1, 1, 0.25, step: 1 / 12, pi: true)],
        ),
        P(
          r'זו בדיוק הנוסחה $\mathrm{Re}(z)=\frac12(z+\bar z)$ עבור $z=e^{\theta j}$, כי הצמוד של $e^{\theta j}$ הוא $e^{-\theta j}$.',
        ),
      ], mark: Mark.theorem),
      LessonCard(r'ה-$2j$ שבמכנה', [
        P(r'זוכרים ש-$\frac1j=-j$, ולכן:'),
        M(r'\sin\theta=-\tfrac j2e^{\theta j}+\tfrac j2e^{-\theta j}'),
        P(
          r'המקדם של $e^{\theta j}$ הוא $-\frac j2$: גודל $\frac12$ וזווית $-\frac\pi2$. **הזווית הזו היא ההבדל בין סינוס לקוסינוס**, ובהמשך נקרא לה פאזה.',
        ),
      ], mark: Mark.tip),
      LessonCard('להוכיח זהות', [
        P(r'להוכיח ש-$\cos3\theta=4\cos^3\theta-3\cos\theta$. מתחילים מהצד המסובך:'),
        Steps([
          Step(
            'מציבים אוילר הפוכה:',
            r'4\left(\frac{e^{\theta j}+e^{-\theta j}}2\right)^3-3\cdot\frac{e^{\theta j}+e^{-\theta j}}2',
          ),
          Step(
            r'פותחים לפי $(a+b)^3=a^3+3a^2b+3ab^2+b^3$. בכל איבר החזקות מתחברות:',
            r'\frac{e^{3\theta j}+3e^{\theta j}+3e^{-\theta j}+e^{-3\theta j}}2-\frac{3e^{\theta j}+3e^{-\theta j}}2',
          ),
          Step('האיברים עם 3 מתבטלים:', r'\frac{e^{3\theta j}+e^{-3\theta j}}2'),
          Step(r'וזו אוילר ההפוכה של $\cos3\theta$. מש״ל.'),
        ]),
      ], mark: Mark.example),
      LessonCard('שגיאת הדפסה במטלה', [
        P('בשתי השורות האחרונות של ההוכחה במטלה חסר מינוס באחת החזקות:'),
        Shot('e1_cos3', 'מטלה 1, עמוד 11'),
        P(
          r'צריך להיות $e^{3\theta j}+e^{-3\theta j}$. אם שתי החזקות היו זהות, התוצאה הייתה $e^{3\theta j}$ ולא $\cos3\theta$.',
        ),
      ], mark: Mark.fix),
      LessonCard('בשביל מה זה טוב', [
        P(r'הכיוון ההפוך של אותה זהות נותן $\cos^3\theta=\frac34\cos\theta+\frac14\cos3\theta$.'),
        P(
          'חזקה של קוסינוס הפכה לסכום של קוסינוסים בתדרים שונים. זה בדיוק טור פורייה, וככה פותרים את שאלות המבחן: מציבים אוילר הפוכה, פותחים סוגריים, ואוספים זוגות.',
        ),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'euler-cos',
        r'למה שווה $e^{5tj}+e^{-5tj}$?',
        options: [r'$2\cos5t$', r'$\cos5t$', r'$2j\sin5t$', r'$2\cos10t$'],
        answer: 0,
        why: r'$\cos\theta$ הוא חצי מהסכום, ולכן הסכום עצמו הוא $2\cos\theta$.',
      ),
      Question(
        'euler-sin-coef',
        r'מה המקדם של $e^{\theta j}$ ב-$\sin\theta$?',
        options: [r'$-\frac j2$', r'$\frac j2$', r'$\frac12$', r'$2j$'],
        answer: 0,
        why: r'$\frac1{2j}=\frac12\cdot\frac1j=-\frac j2$.',
        traps: {1: r'זה המקדם של $e^{-\theta j}$.', 2: 'זה המקדם בקוסינוס.'},
      ),
      Question(
        'euler-cube',
        r'פותחים את $\cos^3\theta=\left(\frac{e^{\theta j}+e^{-\theta j}}2\right)^3$. מה המקדם של $e^{\theta j}$?',
        options: [r'$\frac38$', r'$\frac18$', r'$\frac34$', r'$\frac12$'],
        answer: 0,
        why: r'$3a^2b$ נותן $3e^{2\theta j}e^{-\theta j}=3e^{\theta j}$, ומחלקים ב-$2^3=8$.',
        traps: {
          1: r'זה המקדם של $e^{3\theta j}$.',
          2: r'זה המקדם של $\cos\theta$, אחרי שאוספים זוג.',
        },
      ),
      Question(
        'euler-sin3',
        r'למה שווה $\sin3\theta$?',
        options: [
          r'$3\sin\theta-4\sin^3\theta$',
          r'$4\sin^3\theta-3\sin\theta$',
          r'$3\sin\theta+4\sin^3\theta$',
          r'$4\cos^3\theta-3\cos\theta$',
        ],
        answer: 0,
        why: r'בדיקה מהירה: ב-$\theta=\frac\pi2$ צריך לצאת $\sin\frac{3\pi}2=-1$, ואכן $3-4=-1$. ההוכחה זהה לזו של $\cos3\theta$, עם $(2j)^3=-8j$.',
        traps: {1: r'ב-$\theta=\frac\pi2$ זה נותן $+1$ במקום $-1$.', 3: r'זה $\cos3\theta$.'},
      ),
      Question(
        'euler-sin2',
        r'מציבים אוילר הפוכה ב-$\sin^2\theta$. מה יוצא?',
        options: [
          r'$\frac12-\frac12\cos2\theta$',
          r'$\frac12+\frac12\cos2\theta$',
          r'$\frac12\cos2\theta-\frac12$',
          r'$\frac12-\frac12\sin2\theta$',
        ],
        answer: 0,
        why: r'$\left(\frac{e^{\theta j}-e^{-\theta j}}{2j}\right)^2=\frac{e^{2\theta j}-2+e^{-2\theta j}}{-4}$. שני הקצוות נותנים $-\frac12\cos2\theta$, והאמצע $\frac12$.',
        traps: {1: r'זה $\cos^2\theta$.', 2: r'$(2j)^2=-4$, ולכן כל הסימנים מתהפכים.'},
      ),
      Question(
        'euler-abs',
        r'כמה זה $|e^{7j}|$?',
        options: [r'$1$', r'$7$', r'$e^7$', r'$0$'],
        answer: 0,
        why: r'$e^{\theta j}$ עם $\theta$ ממשי נמצא תמיד על מעגל היחידה.',
        traps: {2: r'זה היה נכון בלי ה-$j$.'},
      ),
    ],
    summary: r'אוילר ההפוכה הופכת כל $\cos$ ו-$\sin$ לסכום של שתי מעריכיות. פותחים, אוספים זוגות, וחוזרים.',
    formulas: [
      r'e^{\theta j}=\cos\theta+j\sin\theta',
      r'\cos\theta=\frac{e^{\theta j}+e^{-\theta j}}2',
      r'\sin\theta=\frac{e^{\theta j}-e^{-\theta j}}{2j}',
    ],
  ),
  Lesson(
    6,
    'שורשי יחידה וסיבוב',
    Weight.must,
    'מטלה 1',
    goal: r'למצוא את כל הפתרונות של $z^N=1$, ולהבין למה הסכום שלהם הוא אפס.',
    cover: Sig([2, 1, -1, -2, -1, 1, 2]),
    cards: [
      LessonCard('כפל הוא סיבוב', [
        M(r'r_1e^{\theta_1j}\cdot r_2e^{\theta_2j}=r_1r_2\,e^{(\theta_1+\theta_2)j}'),
        P(
          r'לכן כפל ב-$e^{\theta j}$ לא משנה את הגודל, רק מסובב. זווית חיובית מסובבת נגד כיוון השעון.',
        ),
        Plane(
          moving: _turn,
          size: 3,
          knobs: [Knob(r'\theta', -1, 1, 0.5, step: 1 / 12, pi: true)],
        ),
        P(r'למשל $zj=ze^{\frac\pi2j}$ הוא $z$ אחרי רבע סיבוב.'),
      ], mark: Mark.definition),
      LessonCard(r'שורשי היחידה מסדר $N$', [
        P(r'אלה כל הפתרונות של $z^N=1$. יש בדיוק $N$ כאלה:'),
        M(r'z_k=e^{\frac{2\pi k}Nj}\qquad k=0,1,\dots,N-1'),
        Plane(
          moving: _roots,
          size: 1.5,
          circle: 1,
          closed: true,
          knobs: [Knob('N', 2, 12, 7)],
          say: _rootsSay,
        ),
        P('הם מחלקים את מעגל היחידה לחלקים שווים, ולכן יוצרים מצולע משוכלל. אחד מהם הוא תמיד 1.'),
      ], mark: Mark.theorem),
      LessonCard('כולם חזקות של אחד', [
        P(
          r'השורש החשוב הוא $z_1=e^{\frac{2\pi}Nj}$, הצעד הראשון על המעגל. כל שורש אחר הוא חזקה שלו:',
        ),
        M(r'z_k=z_1^{\,k}'),
        P(
          r'במילים: כל שורש הוא הקודם אחרי סיבוב של $\frac{2\pi}N$. אחרי $N$ צעדים חוזרים ל-1, ולכן במעריך חשובה רק השארית בחלוקה ל-$N$.',
        ),
        P(r'זו הכללה של שיעור 1: החזקות של $j$ הן שורשי היחידה מסדר 4.'),
      ], mark: Mark.theorem),
      LessonCard('שישה ושמונה שורשים', [
        P(r'עבור $N=6$ הצעד הוא $\frac\pi3=60^\circ$:'),
        Grid([
          [r'$k$', 'זווית', 'קרטזית'],
          [r'$0,\ 3$', r'$0^\circ,\ 180^\circ$', r'$\pm1$'],
          [r'$1,\ 5$', r'$\pm60^\circ$', r'$\frac12\pm\frac{\sqrt3}2j$'],
          [r'$2,\ 4$', r'$\pm120^\circ$', r'$-\frac12\pm\frac{\sqrt3}2j$'],
        ]),
        P(r'עבור $N=8$, כמו במטלה, הצעד הוא $45^\circ$:'),
        Grid([
          [r'$k$', 'זווית', 'קרטזית'],
          [r'$0,\ 4$', r'$0^\circ,\ 180^\circ$', r'$\pm1$'],
          [r'$1,\ 7$', r'$\pm45^\circ$', r'$\frac{\sqrt2}2\pm\frac{\sqrt2}2j$'],
          [r'$2,\ 6$', r'$\pm90^\circ$', r'$\pm j$'],
          [r'$3,\ 5$', r'$\pm135^\circ$', r'$-\frac{\sqrt2}2\pm\frac{\sqrt2}2j$'],
        ]),
        P('השורשים באים בזוגות צמודים. מספיק לחשב את החצי העליון.'),
      ], mark: Mark.example),
      LessonCard('הסכום הוא אפס', [
        P(
          r'אם $N\ge2$, סכום כל שורשי היחידה מסדר $N$ הוא 0. חיצים שמתפזרים באופן שווה סביב מעגל מבטלים זה את זה.',
        ),
        Steps([
          Step('כותבים את כולם כחזקות:', r'z_0+z_1+\dots+z_{N-1}=1+z_1+z_1^2+\dots+z_1^{N-1}'),
          Step('זה סכום הנדסי:', r'\frac{1-z_1^{\,N}}{1-z_1}'),
          Step(r'$z_1^N=1$, ולכן המונה הוא 0. המכנה לא 0, כי $z_1\ne1$ כאשר $N\ge2$.'),
        ]),
        P('על זה בנוי ה-DFT: כל תדר שלא מחפשים מתאפס בסכום, ונשאר רק התדר שכן.'),
      ], mark: Mark.theorem),
      LessonCard('חזקה חסרה בנוסחה', [
        P('בהוכחה במטלה הסכום ההנדסי מודפס עם חזקה קטנה מדי:'),
        Shot('e1_geometric', 'מטלה 1, עמוד 13'),
        P(r'בסכום $1+a+\dots+a^m$ יש $m+1$ איברים, ולכן:'),
        M(r'1+a+\dots+a^m=\frac{1-a^{m+1}}{1-a}'),
        P(
          r'בדיקה עם $m=1$: $\frac{1-a^2}{1-a}=1+a$. השורה הבאה במטלה כבר נכונה, עם $z_1^N$. **החזקה במונה היא מספר האיברים.**',
        ),
      ], mark: Mark.fix),
    ],
    questions: [
      Question(
        'rot-90',
        r'מסובבים את $3+j$ רבע סיבוב נגד כיוון השעון. מה יוצא?',
        options: [r'$-1+3j$', r'$1-3j$', r'$-3-j$', r'$1+3j$'],
        answer: 0,
        why: r'$(3+j)\cdot j=3j+j^2=-1+3j$.',
        traps: {1: 'זה סיבוב עם כיוון השעון.', 2: 'זה חצי סיבוב.'},
      ),
      Question(
        'roots-which',
        r'איזה מהמספרים הוא שורש יחידה מסדר 8?',
        options: [
          r'$\frac{\sqrt2}2+\frac{\sqrt2}2j$',
          r'$1+j$',
          r'$\frac12+\frac{\sqrt3}2j$',
          r'$2j$',
        ],
        answer: 0,
        why: r'הזווית $45^\circ$ היא כפולה של $\frac{360^\circ}8$, והגודל 1.',
        traps: {
          1: r'הזווית נכונה, אבל הגודל $\sqrt2$. שורש יחידה נמצא על המעגל.',
          2: r'הזווית $60^\circ$ שייכת ל-$N=6$.',
        },
      ),
      Question(
        'roots-step',
        r'מה הזווית בין שני שורשי יחידה סמוכים מסדר 12?',
        options: [r'$\frac\pi6$', r'$\frac\pi{12}$', r'$\frac{2\pi}{11}$', r'$\frac\pi3$'],
        answer: 0,
        why: r'$\frac{2\pi}{12}=\frac\pi6$, שהן $30^\circ$.',
      ),
      Question(
        'roots-sum',
        r'מה הסכום של כל שורשי היחידה מסדר 5?',
        options: [r'$0$', r'$1$', r'$5$', r'$-1$'],
        answer: 0,
        why: r'הסכום הוא 0 לכל $N\ge2$, גם כש-$N$ אי-זוגי ואין זוגות נגדיים.',
        traps: {3: 'זה הסכום בלי השורש 1.'},
      ),
      Question(
        'roots-power',
        r'$z_1=e^{\frac{2\pi}6j}$. למה שווה $z_1^{\,20}$?',
        options: [r'$z_2$', r'$z_3$', r'$1$', r'$z_4$'],
        answer: 0,
        why: r'$20=3\cdot6+2$. שלושה סיבובים שלמים, ועוד שני צעדים.',
      ),
    ],
    summary: r'שורשי היחידה הם $N$ נקודות במרווחים שווים על המעגל, כולן חזקות של $e^{\frac{2\pi}Nj}$, וסכומן אפס.',
    formulas: [
      r'z_k=e^{\frac{2\pi k}Nj},\quad k=0,\dots,N-1',
      r'\sum_{k=0}^{N-1}z_k=0\quad(N\ge2)',
      r'1+a+\dots+a^m=\frac{1-a^{m+1}}{1-a}',
    ],
  ),
  Lesson(
    7,
    'גודל, פאזה וקפיצות',
    Weight.must,
    'מטלה 1',
    goal: 'לצייר פונקציה מרוכבת בשני גרפים, גודל וזווית, ולהסביר כל קפיצה.',
    exams: ['גרף אמפליטודה וגרף פאזה, בכל חמשת המבחנים'],
    cover: Sig([-3, -1, 1, 3, -3, -1, 1, 3]),
    cards: [
      LessonCard('פונקציה אחת, שני גרפים', [
        P(
          r'$f(t)=1+tj$ מקבלת מספר ממשי ומחזירה מרוכב. אי אפשר לצייר את זה בגרף רגיל אחד, אז מציירים שניים:',
        ),
        M(r'f(t)=|f(t)|\cdot e^{j\,\mathrm{Arg}\,f(t)}'),
        P('גרף של הגודל וגרף של הזווית. ביחד הם אומרים הכול.'),
        P('**בכל חמשת המבחנים ביקשו שני גרפים כאלה**, לתגובת תדר. שם קוראים להם אמפליטודה ופאזה.'),
      ], mark: Mark.definition),
      LessonCard(r'הדוגמה $1+tj$', [
        P(r'הנקודה נעה על קו אנכי, במרחק 1 מימין לראשית:'),
        Plane(moving: _line, size: 3, knobs: [Knob('t', -3, 3, 1, step: 0.25)], say: _lineSays),
        P(
          r'$|f(t)|=\sqrt{1+t^2}$. החלק הממשי חיובי תמיד, ולכן $\mathrm{Arg}\,f(t)=\arctan t$, בלי תיקון.',
        ),
        Graph(
          [Trace('|f(t)|', Role.input, _lineAbs)],
          x: Ruler(-4, 4, name: 't'),
          y: Ruler(0, 4),
        ),
        Graph(
          [
            Trace(r'\mathrm{Arg}\,f(t)', Role.system, _lineArg),
            Trace('', Role.system, _half, faint: true),
            Trace('', Role.system, _minusHalf, faint: true),
          ],
          x: Ruler(-4, 4, name: 't'),
          y: Ruler(-0.5, 0.5, step: 0.25, pi: true),
        ),
      ], mark: Mark.example),
      LessonCard('הגרפים במטלה הפוכים', [
        P('כך זה מצויר במטלה:'),
        Shot('e1_one_plus_tj', 'מטלה 1, עמוד 14'),
        P(
          r'שתי בדיקות קצרות מראות שזה לא מתאים. ב-$t=3$ הגודל הוא $\sqrt{10}\approx3.2$, כלומר גדול מ-1 ולא קטן ממנו. ו-$\arctan3$ חיובי, ולכן הפאזה עולה ולא יורדת.',
        ),
        P(r'הציור מתאים לפונקציה $\frac1{1+tj}$: הגודל מתהפך, והזווית מחליפה סימן.'),
      ], mark: Mark.fix),
      LessonCard(r'$e^{tj}$ והמסור', [
        P(
          r'הגודל הוא 1 תמיד. הזווית היא $t$, אבל רק כל עוד $t$ בתחום $(-\pi,\pi]$. אחרי כן מחסירים $2\pi$ ומתחילים שוב.',
        ),
        Graph(
          [Trace(r'\mathrm{Arg}(e^{tj})', Role.system, _saw)],
          x: Ruler(-3, 3, step: 0.5, pi: true, name: 't'),
          y: Ruler(-1, 1, step: 0.5, pi: true),
        ),
        M(r't\in\big((2k-1)\pi,\,(2k+1)\pi\big]\ \Rightarrow\ \mathrm{Arg}(e^{tj})=t-2\pi k'),
        P(
          r'**קפיצה של $2\pi$ היא רק החלפת שם לזווית.** הנקודה עצמה ממשיכה להסתובב חלק. בנקודת הקפיצה עצמה הערך הוא $\pi$.',
        ),
        P(r'במטלה אחת השורות בפירוט כתובה $(-3\pi,\pi]$. צריך להיות $(-3\pi,-\pi]$.'),
      ], mark: Mark.example),
      LessonCard(r'מינוס הופך לפאזה של $\pi$', [
        P(r'גודל הוא אף פעם לא שלילי. אם יש מינוס, הוא עובר לזווית:'),
        M(r'-r\,e^{\theta j}=r\,e^{(\theta\pm\pi)j}'),
        P(
          r'דוגמה: $f(t)=tj$, שאלה מהמטלה. הגודל הוא $|t|$. הזווית $\frac\pi2$ כש-$t$ חיובי ו-$-\frac\pi2$ כשהוא שלילי. ב-$t=0$ אין זווית.',
        ),
        Graph(
          [Trace('|tj|', Role.input, _axisAbs)],
          x: Ruler(-4, 4, name: 't'),
          y: Ruler(0, 4),
        ),
        Graph(
          [Trace(r'\mathrm{Arg}(tj)', Role.system, _axisArg)],
          x: Ruler(-4, 4, name: 't'),
          y: Ruler(-0.5, 0.5, step: 0.25, pi: true),
        ),
        P(r'**קפיצה של $\pi$ אומרת שהפונקציה עברה דרך 0** והחליפה סימן.'),
      ], mark: Mark.theorem),
      LessonCard('שתי הקפיצות יחד', [
        P(
          r'$f(t)=\frac{\sin t}t\cdot e^{tj}$, גם היא מהמטלה. ל-$\frac{\sin t}t$ יש סימן שמתחלף, ול-$e^{tj}$ יש זווית שרצה.',
        ),
        Graph(
          [Trace('|f(t)|', Role.input, _sincAbs)],
          x: Ruler(-3, 3, step: 0.5, pi: true, name: 't'),
          y: Ruler(0, 1, step: 0.5),
        ),
        Graph(
          [Trace(r'\mathrm{Arg}\,f(t)', Role.system, _sincArg)],
          x: Ruler(-3, 3, step: 0.5, pi: true, name: 't'),
          y: Ruler(-1, 1, step: 0.5, pi: true),
        ),
        P(
          r'ב-$t=\pi$ קורים שני הדברים בבת אחת: הזווית מגיעה ל-$\pi$, והסימן מתחלף. לכן היא יורדת ל-0 וממשיכה לעלות.',
        ),
        P('הצורה הזו תחזור כמעט זהה בזליגה ובתגובת התדר של ממוצע.'),
      ], mark: Mark.example),
    ],
    questions: [
      Question(
        'mag-neg',
        r'מה הגודל והארגומנט של $-2e^{\frac\pi3j}$?',
        options: [
          r'גודל $2$, זווית $-\frac{2\pi}3$',
          r'גודל $-2$, זווית $\frac\pi3$',
          r'גודל $2$, זווית $\frac\pi3$',
          r'גודל $2$, זווית $-\frac\pi3$',
        ],
        answer: 0,
        why: r'המינוס הוא חצי סיבוב: $\frac\pi3-\pi=-\frac{2\pi}3$. הגודל נשאר חיובי.',
        traps: {1: 'גודל הוא אף פעם לא שלילי.', 2: 'המינוס נעלם, והוא חייב לעבור לזווית.'},
      ),
      Question(
        'jump-kind',
        r'בגרף פאזה יש קפיצה של $\pi$, והגודל שם הוא 0. מה קרה?',
        options: [
          'הפונקציה עברה דרך 0 והחליפה סימן',
          'הזווית יצאה מהתחום והוחזרה אליו',
          'יש טעות בגרף',
        ],
        answer: 0,
        why: r'קפיצה של $\pi$ היא מינוס חדש, וזה קורה רק במעבר דרך 0. קפיצה של $2\pi$ היא חזרה לתחום.',
        traps: {1: r'זו קפיצה של $2\pi$.'},
      ),
      Question(
        'arg-e5j',
        r'כמה זה $\mathrm{Arg}(e^{5j})$?',
        options: [r'$5-2\pi$', r'$5$', r'$5-\pi$', r'$-5$'],
        answer: 0,
        why: r'5 גדול מ-$\pi$, אז מחסירים $2\pi$: $5-2\pi\approx-1.28$, וזה בתחום.',
        traps: {2: r'סיבוב שלם הוא $2\pi$. הפחתה של $\pi$ מעבירה לצד השני.'},
      ),
      Question(
        'abs-1tj',
        r'איפה $|1+tj|$ הכי קטן, וכמה הוא שם?',
        options: [r'ב-$t=0$, וערכו 1', r'ב-$t=0$, וערכו 0', r'ב-$t=1$, וערכו 1', 'אין לו מינימום'],
        answer: 0,
        why: r'$\sqrt{1+t^2}$ קטן ביותר כש-$t=0$. החלק הממשי הוא 1, ולכן הנקודה אף פעם לא מגיעה לראשית.',
      ),
      Question(
        'arg-tj',
        r'$f(t)=tj$. מה הארגומנט של $f(-2)$?',
        options: [r'$-\frac\pi2$', r'$\frac\pi2$', r'$-2$', r'$\pi$'],
        answer: 0,
        why: r'$f(-2)=-2j$, נקודה על הציר המדומה למטה.',
      ),
    ],
    summary: r'גודל לא שלילי, וזווית בתחום. קפיצה של $2\pi$ היא חזרה לתחום, וקפיצה של $\pi$ היא מעבר דרך אפס.',
    formulas: [
      r'f(t)=|f(t)|e^{j\,\mathrm{Arg}\,f(t)}',
      r'-re^{\theta j}=re^{(\theta\pm\pi)j}',
      r'\mathrm{Arg}(e^{tj})=t-2\pi k',
    ],
  ),
]);
