import 'dart:math';

import '../dsp.dart';
import '../model.dart';

double _smooth(double t, List<double> _) => 2 + sin(t * 1.3) + 0.8 * sin(t * 2.1 + 1);
double _smoothAt(double t, List<double> k) => _smooth(t, k);
double _ts(List<double> k) => k[0];
String _tsSays(List<double> k) =>
    '\$T_s=${short(k[0])}\$ שניות, כלומר \$f_s=\\frac1{T_s}${4 % k[0] == 0 ? '=' : r'\approx'}${short(1 / k[0])}\$ דגימות בשנייה.';

/// What a sine of k[0] Hz looks like when taken k[1] times a second.
double _alias(List<double> k) => k[0] - k[1] * (k[0] / k[1]).round();
double _true(double t, List<double> k) => sin(2 * pi * k[0] * t);
double _seen(double t, List<double> k) => sin(2 * pi * _alias(k) * t);
double _fsGap(List<double> k) => 1 / k[1];
String _aliasSays(List<double> k) {
  final [f, fs] = k;
  if (f * 2 < fs) return '\$2f=${short(2 * f)}<f_s=${short(fs)}\$. הדגימה איכותית.';
  if ((f * 2 / fs - (f * 2 / fs).round()).abs() < 1e-9) {
    return '\$${short(f)}\$ הרץ בקצב \$${short(fs)}\$: כל הדגימות נופלות על 0.';
  }
  return '\$2f=${short(2 * f)}\\ge f_s=${short(fs)}\$. הדגימות נראות כמו \$${short(_alias(k).abs())}\$ הרץ.';
}

double _wave(double t, List<double> k) => k[0] * sin(2 * pi * k[1] * t + k[2] * pi);
String _waveSays(List<double> k) =>
    '\$x(t)=${k[0] == 1 ? '' : short(k[0])}\\sin(2\\pi\\cdot ${short(k[1])}t${k[2] == 0
        ? ''
        : k[2] > 0
        ? '+${piTex(k[2])}'
        : piTex(k[2])})\$';

double _plain(double t, List<double> k) => sin(2 * pi * k[0] * t);
double _shifted(double t, List<double> k) => sin(2 * pi * k[0] * t + k[1] * pi);
String _shiftSays(List<double> k) {
  final by = k[1] / (2 * k[0]);
  if (by == 0) return 'בלי פאזה אין הזזה.';
  return '\$\\frac{|\\varphi|}{2\\pi f}=${short(by.abs(), 3)}\$ שניות ${by > 0 ? 'שמאלה' : 'ימינה'}.';
}

double _riddle(double t, List<double> _) => 2 * sin(pi * t - pi / 2);
double _askF(double t, List<double> _) => 1.5 * sin(4 * pi * t);
double _askPhase(double t, List<double> _) => sin(2 * pi * t + pi / 4);
double _cycles(double t, List<double> k) => sin(2 * pi * k[0] * t);
String _cyclesSay(List<double> k) =>
    '${short(k[0])} מחזורים בשנייה, ולכן ${short(2 * k[0])} בשתי שניות. \$T=${short(1 / k[0])}\$';

double _lifted(double t, List<double> k) => k[0] + sin(2 * pi * t);
double _level(double t, List<double> k) => k[0];

const samplingGraph = Graph(
  [
    Trace('x(t)', Role.input, _smooth, faint: true),
    Trace('x[n]', Role.output, _smoothAt, every: _ts),
  ],
  x: Ruler(0, 8, name: 't'),
  y: Ruler(0, 4),
  knobs: [Knob('T_s', 0.25, 2, 1, step: 0.25)],
  say: _tsSays,
);

const aliasGraph = Graph(
  [
    Trace('', Role.input, _true, faint: true),
    Trace('', Role.system, _seen),
    Trace('x[n]', Role.output, _true, every: _fsGap),
  ],
  x: Ruler(0, 2, step: 0.25, name: 't'),
  y: Ruler(-1, 1, step: 0.5),
  knobs: [Knob('f', 1, 8, 5), Knob('f_s', 2, 20, 6)],
  say: _aliasSays,
);

const waveGraph = Graph(
  [Trace('x(t)', Role.input, _wave)],
  x: Ruler(-1, 2, step: 0.25, name: 't'),
  y: Ruler(-3, 3),
  knobs: [
    Knob('a', 0.5, 3, 2, step: 0.5),
    Knob('f', 0.5, 4, 1, step: 0.5),
    Knob(r'\varphi', -1, 1, 0, step: 0.25, pi: true),
  ],
  say: _waveSays,
);

const phaseGraph = Graph(
  [
    Trace(r'\sin(2\pi ft)', Role.input, _plain, faint: true),
    Trace(r'\sin(2\pi ft+\varphi)', Role.output, _shifted),
  ],
  x: Ruler(-1, 1, step: 0.25, name: 't'),
  y: Ruler(-1, 1, step: 0.5),
  knobs: [Knob('f', 0.5, 3, 1, step: 0.5), Knob(r'\varphi', -1, 1, 0.25, step: 0.25, pi: true)],
  say: _shiftSays,
);

const frequencyGraph = Graph(
  [Trace(r'\sin(2\pi ft)', Role.input, _cycles)],
  x: Ruler(0, 2, step: 0.25, name: 't'),
  y: Ruler(-1, 1, step: 0.5),
  knobs: [Knob('f', 1, 5, 2)],
  say: _cyclesSay,
);

const dcGraph = Graph(
  [Trace(r'a_0+\sin(2\pi t)', Role.input, _lifted), Trace('a_0', Role.system, _level, faint: true)],
  x: Ruler(0, 3, step: 0.5, name: 't'),
  y: Ruler(-3, 3),
  knobs: [Knob('a_0', -2, 2, 1, step: 0.5)],
);

const ch02 = Chapter('ב', 'אותות ודגימה', [
  Lesson(
    8,
    'רציף, בדיד ודגימה',
    Weight.useful,
    'הרצאות 1–2',
    goal: 'לעבור מאות רציף לסדרת מספרים, ולקרוא אותה בשתי הצורות שבהן היא נכתבת.',
    cover: Sig([2, 0, -3, 1, 1, -2, 2, 1], -3),
    cards: [
      LessonCard('אות בזמן רציף', [
        P(
          'אות הוא גודל פיזיקלי שמשתנה בזמן או במקום: טמפרטורה לאורך היום, מתח, לחץ אוויר, בהירות לאורך תמונה.',
        ),
        Shot('l01_continuous', 'הרצאה 1, עמוד 1', caption: 'טמפרטורה לאורך היום'),
        P(r'כאן $x(t)$ מוגדר לכל רגע $t$. זה **אות רציף**, וכותבים אותו עם סוגריים עגולים.'),
      ], mark: Mark.definition),
      LessonCard('דגימה', [
        P(r'מחשב לא יכול לשמור אינסוף ערכים, ולכן מודדים כל $T_s$ שניות ושומרים רק את המדידות:'),
        M(r'x[n]=x(nT_s)'),
        samplingGraph,
        P(
          r'$x[n]$ הוא **אות בדיד**. הוא מוגדר רק ל-$n$ שלם, וכותבים אותו עם סוגריים מרובעים. אין משמעות ל-$x[2.5]$.',
        ),
      ], mark: Mark.definition),
      LessonCard('מרווח וקצב', [
        P(r'$T_s$ הוא **מרווח הדגימה**, בשניות. ההופכי שלו הוא **קצב הדגימה**, בהרץ:'),
        M(r'f_s=\frac1{T_s}'),
        P(
          r'הקצב $48\,\mathrm{kHz}$ פירושו 48,000 דגימות בכל שנייה. המרווח ביניהן הוא $\frac1{48000}$ שנייה, בערך 0.02 אלפיות השנייה.',
        ),
        P(r'אם מודדים טמפרטורה כל שעתיים, אז $T_s=2$ שעות ובכל יום יש 12 דגימות.'),
        Shot('l01_sampled', 'הרצאה 1, עמוד 1'),
      ], mark: Mark.definition),
      LessonCard('שתי דרכים לכתוב אותו אות', [
        P('גרף של מקלות, שנקרא lollipop:'),
        Stems([
          StemRow('x', Sig([2, 0, -3, 1, 1, -2, 2, 1], -3), Role.input),
        ]),
        P(r'או סדרה, עם חץ מתחת לערך שנמצא ב-$n=0$:'),
        M(r'x=\{2,0,-3,\underset{\uparrow}{1},1,-2,2,1\}'),
        P(r'מהחץ סופרים לשני הצדדים. כאן $x[0]=1$, $x[-1]=-3$ ו-$x[3]=2$. כל מה שלא כתוב הוא 0.'),
        Shot('l02_lollipop', 'הרצאה 2, עמוד 2'),
      ], mark: Mark.definition),
      LessonCard('משך סופי', [
        P(r'אם מחוץ לקטע $[N_1,N_2]$ האות הוא 0, זה אות בעל משך סופי. המשך שלו:'),
        M(r'N_2-N_1+1'),
        P(r'האות מהכרטיס הקודם חי בקטע $[-3,4]$, ומשכו $4-(-3)+1=8$ דגימות.'),
        P(r'ה-$+1$ הוא המקום שבו טועים. בקטע $[0,1]$ יש שתי דגימות, לא אחת.'),
      ], mark: Mark.definition),
      LessonCard('אות סיבתי', [
        P(r'אות נקרא סיבתי אם $x[n]=0$ לכל $n<0$: לא קורה בו כלום לפני רגע ההתחלה.'),
        Shot('l02_causal', 'הרצאה 2, עמוד 2'),
        M(r'x=\{\underset{\uparrow}{0},0,0,-2,4,1,0,3\}'),
        P(
          r'האפסים הראשונים חשובים, כי הם קובעים את המקום של $-2$. האות מהכרטיסים הקודמים לא סיבתי, כי $x[-3]=2$.',
        ),
      ], mark: Mark.definition),
    ],
    questions: [
      Question(
        'fs-from-ts',
        'דוגמים כל חצי אלפית שנייה. מה קצב הדגימה?',
        options: ['2000 הרץ', '500 הרץ', '0.5 הרץ', '5000 הרץ'],
        answer: 0,
        why: r'$f_s=\frac1{0.0005}=2000$ דגימות בשנייה.',
      ),
      Question(
        'samples-count',
        'מקליטים 10 אלפיות שנייה בקצב 48 kHz. כמה דגימות נשמרות?',
        options: ['480', '48', '4800', '4.8'],
        answer: 0,
        why: r'$48000\cdot0.01=480$.',
      ),
      Question(
        'seq-read',
        r'$x=\{1,\underset{\uparrow}{3},0,-2\}$. כמה זה $x[1]$?',
        options: [r'$0$', r'$1$', r'$3$', r'$-2$'],
        answer: 0,
        why: r'החץ מתחת ל-3, ולכן $x[0]=3$. צעד אחד ימינה: $x[1]=0$.',
        traps: {1: r'ספרת מתחילת הסדרה. סופרים מהחץ.', 2: r'זה $x[0]$.'},
      ),
      Question(
        'sampled-value',
        r'דוגמים את $x(t)=\cos(\pi t)$ עם $T_s=0.5$. כמה זה $x[2]$?',
        options: [r'$-1$', r'$1$', r'$0$', r'$\cos2$'],
        answer: 0,
        why: r'$x[2]=x(2\cdot0.5)=x(1)=\cos\pi=-1$.',
        traps: {1: r'הצבת $t=2$. צריך $t=nT_s=1$.'},
      ),
      Question(
        'duration',
        r'אות חי בקטע $[-2,5]$. מה משכו?',
        options: ['8', '7', '3', '5'],
        answer: 0,
        why: r'$5-(-2)+1=8$.',
        traps: {1: r'חסר ה-$+1$: גם שני הקצוות נספרים.'},
      ),
      Question(
        'causal-which',
        'איזה מהאותות סיבתי?',
        options: [
          r'$\{\underset{\uparrow}{0},0,2,1\}$',
          r'$\{1,\underset{\uparrow}{0},2\}$',
          r'$\{3,2,\underset{\uparrow}{1}\}$',
        ],
        answer: 0,
        why: r'אין בו אף דגימה לפני $n=0$. בשני האחרים יש ערכים שונים מ-0 משמאל לחץ.',
      ),
    ],
    summary:
        r'$x[n]=x(nT_s)$. סופרים מהחץ, המשך הוא $N_2-N_1+1$, ואות סיבתי מתחיל לכל המוקדם ב-$n=0$.',
    formulas: [r'x[n]=x(nT_s)', r'f_s=\tfrac1{T_s}', r'N_2-N_1+1'],
  ),
  Lesson(
    9,
    'נייקוויסט וקיפול',
    Weight.useful,
    'הרצאה 2, מטלה 2',
    goal: 'לדעת כמה מהר צריך לדגום, ומה בדיוק משתבש כשדוגמים לאט מדי.',
    cover: Sig([0, 2, -2, 0, 2, -2, 0, 2, -2]),
    cards: [
      LessonCard('דגימה איכותית', [
        P('דגימה איכותית היא כזו שאפשר לשחזר ממנה את האות הרציף המקורי, בלי לאבד כלום.'),
        P(
          'זה נשמע בלתי אפשרי, כי בין הדגימות לא מדדנו. אבל אם האות לא משתנה מהר מדי, הדגימות מספיקות.',
        ),
      ]),
      LessonCard('משפט הדגימה', [
        P(r'אם התדר הגבוה ביותר באות הוא $B$, אפשר לשחזר אותו מהדגימות כאשר:'),
        M(r'f_s>2B\qquad\Longleftrightarrow\qquad T_s<\frac1{2B}'),
        P(r'$2B$ נקרא **קצב נייקוויסט**. אי השוויון חריף: דגימה בדיוק בקצב הזה עלולה להיכשל.'),
        Shot('l02_nyquist', 'הרצאה 2, עמוד 1', caption: 'משפט שאנון-נייקוויסט'),
      ], mark: Mark.theorem),
      LessonCard(r'כמה מהר לדגום את $\sin(2t)$', [
        Steps([
          Step(
            r'המחזור של $\sin(2t)$ הוא $\pi$ שניות, ולכן התדר:',
            r'f=\frac1\pi\approx0.318\ \mathrm{Hz}',
          ),
          Step(
            'יש רק תדר אחד, והוא הגבוה ביותר. קצב נייקוויסט:',
            r'2B=\frac2\pi\approx0.636\ \mathrm{Hz}',
          ),
          Step('מרווח הדגימה המותר:', r'T_s<\frac\pi2\approx1.57\ \mathrm{sec}'),
          Step('למשל דגימה פעם בשנייה מספיקה.'),
        ]),
      ], mark: Mark.example),
      LessonCard('מה קורה כשדוגמים לאט', [
        P('במחברת נשאר כאן מקום ריק, עם הערה להשלים. זה החלק החסר.'),
        P(
          r'הכחול הוא האות האמיתי, ב-$f$ הרץ. הכתום הוא האות הכי איטי שמתאים לאותן דגימות, ואותו נשחזר:',
        ),
        aliasGraph,
        P(
          'כל עוד הקצב גבוה מספיק שני הקווים מתלכדים. ברגע שהוא יורד מתחת לסף, תדר גבוה מתחזה לתדר נמוך. זו **תופעת ההתחזות**, או קיפול (aliasing).',
        ),
      ], mark: Mark.definition),
      LessonCard('למי הוא מתחזה', [
        P(r'הוספת $f_s$ לתדר לא משנה אף דגימה, כי היא מוסיפה סיבובים שלמים:'),
        M(r'\sin\!\Big(2\pi(f+f_s)\tfrac n{f_s}\Big)=\sin\!\Big(2\pi f\tfrac n{f_s}+2\pi n\Big)'),
        P(
          r'לכן $f,\ f\pm f_s,\ f\pm2f_s$ נראים אותו דבר בדיוק. **מחסירים את $f_s$ עד שמגיעים לתחום** $\left[-\frac{f_s}2,\frac{f_s}2\right]$, וזה התדר שנראה.',
        ),
        P('אם יצא תדר שלילי, זה סינוס הפוך בסימן. התדר שנראה הוא הערך המוחלט.'),
      ], mark: Mark.theorem),
      LessonCard('שלושה סינוסים, שני קצבים', [
        P(r'$x=\sin4\pi t$, $y=\sin8\pi t$, $z=\sin10\pi t$. אילו מהם אי אפשר להבדיל אחרי דגימה?'),
        Steps([
          Step(
            r'מחלקים את המקדם של $t$ ב-$2\pi$: התדרים הם 2, 4 ו-5 הרץ. המחזורים:',
            r'T=\tfrac12,\ \tfrac14,\ \tfrac15',
          ),
          Step(
            r'ב-$f_s=3$: $5-3=2$, ולכן ל-$x$ ול-$z$ בדיוק אותן דגימות.',
            r'\sin\tfrac{10\pi n}3=\sin\!\big(\tfrac{4\pi n}3+2\pi n\big)=\sin\tfrac{4\pi n}3',
          ),
          Step(r'ב-$f_s=4$: גם $x$ וגם $y$ נדגמים כולם באפסים.', r'\sin(\pi n)=\sin(2\pi n)=0'),
          Step(
            r'הקצב השלם הקטן ביותר שמתאים ל-$x$: צריך יותר מ-$2\cdot2=4$, ולכן 5. ב-4 בדיוק ראינו שהכול נעלם.',
          ),
        ]),
      ], mark: Mark.exercise),
      LessonCard('למה מוזיקה נדגמת ב-44,100', [
        P('האוזן שומעת עד 20,000 הרץ בערך, ולכן קצב נייקוויסט של מוזיקה הוא 40,000.'),
        P(
          'בתקליטור דוגמים 44,100 פעמים בשנייה, קצת יותר מפי 2. המרווח הזה חשוב, כי 40,000 בדיוק הוא כבר הגבול.',
        ),
      ]),
    ],
    questions: [
      Question(
        'nyq-rate',
        'התדר הגבוה ביותר באות הוא 15 kHz. מה קצב נייקוויסט שלו?',
        options: ['30 kHz', '15 kHz', '7.5 kHz', '44.1 kHz'],
        answer: 0,
        why: r'קצב נייקוויסט הוא $2B$.',
      ),
      Question(
        'nyq-ts',
        r'$B=50$ הרץ. איזה מרווח דגימה מבטיח שחזור?',
        options: [r'$T_s<0.01$', r'$T_s<0.02$', r'$T_s=0.01$', r'$T_s>0.01$'],
        answer: 0,
        why: r'$T_s<\frac1{2B}=\frac1{100}$ שנייה.',
        traps: {1: r'זה $\frac1B$. שכחת את ה-2.', 2: 'השוויון עצמו לא מספיק.'},
      ),
      Question(
        'alias-freq',
        'סינוס של 7 הרץ נדגם 8 פעמים בשנייה. איזה תדר נראה בדגימות?',
        options: ['1 הרץ', '7 הרץ', '8 הרץ', '3.5 הרץ'],
        answer: 0,
        why: r'$7-8=-1$, כלומר סינוס של הרץ אחד בסימן הפוך.',
      ),
      Question(
        'alias-same',
        r'$f_s=5$. לאיזה תדר יש בדיוק אותן דגימות כמו לסינוס של 2 הרץ?',
        options: ['7 הרץ', '4 הרץ', '10 הרץ', '5 הרץ'],
        answer: 0,
        why: r'$2+5=7$. מוסיפים או מחסירים כפולות של $f_s$.',
        traps: {1: r'זה $2f$. ההתחזות היא בהפרש של $f_s$.'},
      ),
      Question(
        'nyq-equal',
        r'דוגמים את $\sin(4\pi t)$ בקצב $f_s=4$ בדיוק. מה מקבלים?',
        options: ['רק אפסים', 'שחזור מושלם', 'סינוס של הרץ אחד', r'$\pm1$ לסירוגין'],
        answer: 0,
        why: r'$\sin(4\pi\cdot\frac n4)=\sin(\pi n)=0$. לכן במשפט כתוב גדול ממש.',
        traps: {1: r'$f_s=2B$ לא מספיק. צריך יותר.', 3: 'זה היה קורה לקוסינוס.'},
      ),
      Question(
        'nyq-int',
        r'מה הקצב השלם הקטן ביותר שמונע התחזות ב-$\sin(4\pi t)$?',
        options: ['5 הרץ', '4 הרץ', '3 הרץ', '8 הרץ'],
        answer: 0,
        why: 'התדר הוא 2, ולכן צריך יותר מ-4. המספר השלם הבא הוא 5.',
      ),
    ],
    summary: r'צריך $f_s>2B$, ממש יותר. אחרת כל תדר נראה כמו עצמו פחות כפולה של $f_s$.',
    formulas: [r'f_s>2B', r'T_s<\tfrac1{2B}', r'f\ \sim\ f\pm f_s\ \sim\ f\pm2f_s'],
  ),
  Lesson(
    10,
    'אמפליטודה, תדר ופאזה',
    Weight.useful,
    'הרצאות 2–3, מטלה 2',
    goal: r'להביא כל סינוס או קוסינוס לצורה התקנית, ולקרוא ממנה $a$, $f$ ו-$\varphi$.',
    exams: ['המרה בין סינוס לקוסינוס, בשאלות טור פורייה'],
    cover: Sig([0, 2, 3, 2, 0, -2, -3, -2, 0]),
    cards: [
      LessonCard('הצורה התקנית', [
        M(r'x(t)=a\sin(2\pi ft+\varphi)'),
        P(r'**אמפליטודה** $a\ge0$: כמה גבוה האות מגיע.'),
        P(r'**תדר** $f\ge0$ בהרץ: כמה מחזורים בשנייה.'),
        P(r'**פאזה** $\varphi\in(-\pi,\pi]$: מאיפה הוא מתחיל.'),
        P(
          r'לקוסינוס אותה צורה בדיוק, עם $\cos$. במחברת קוראים לאמפליטודה גם משרעת, לתדר תדירות ולפאזה מופע.',
        ),
      ], mark: Mark.definition),
      LessonCard('שלושה כפתורים', [
        waveGraph,
        P(r'$a$ מותח לגובה, $f$ דוחס לרוחב, ו-$\varphi$ מזיז הצידה.'),
      ]),
      LessonCard(r'לקרוא את $3\sin(2t)$', [
        P(r'**התדר הוא לא 2.** בצורה התקנית כתוב $2\pi f$, ולכן מחלקים ב-$2\pi$:'),
        Steps([
          Step(r'משווים את המקדם של $t$:', r'2\pi f=2'),
          Step('ולכן:', r'f=\frac1\pi\approx0.318\ \mathrm{Hz}'),
          Step(r'$a=3$, $\varphi=0$.'),
        ]),
      ], mark: Mark.example),
      LessonCard('ארבע זהויות שמספיקות', [
        M(r'-\sin\theta=\sin(\theta+\pi)'),
        M(r'-\cos\theta=\cos(\theta+\pi)'),
        M(r'\sin\theta=\cos\!\left(\theta-\tfrac\pi2\right)'),
        M(r'\cos\theta=\sin\!\left(\theta+\tfrac\pi2\right)'),
        P(
          r'שתי הראשונות מעלימות מינוס מלפנים, ושתי האחרונות מחליפות בין סינוס לקוסינוס. אם הפאזה יצאה מהתחום, מוסיפים או מחסירים $2\pi$.',
        ),
        P(r'לזכור את הכיוון: ב-$\theta=0$ הסינוס הוא 0, וגם $\cos({-}\frac\pi2)=0$ והוא בעלייה.'),
      ], mark: Mark.tip),
      LessonCard(r'$-2\sin(\frac\pi2t)$ בשתי הצורות', [
        P('אמפליטודה לא יכולה להיות שלילית, אז המינוס עובר לפאזה.'),
        Steps([
          Step(
            'כסינוס:',
            r'2\sin\!\left(\tfrac\pi2t+\pi\right)\ \Rightarrow\ a=2,\ f=\tfrac14,\ \varphi=\pi',
          ),
          Step(
            r'כקוסינוס, מחסירים עוד $\frac\pi2$:',
            r'2\cos\!\left(\tfrac\pi2t+\tfrac\pi2\right)\ \Rightarrow\ a=2,\ f=\tfrac14,\ \varphi=\tfrac\pi2',
          ),
        ]),
        P('אותו אות, אותם גובה ותדר. רק הפאזה תלויה בשאלה אם כותבים אותו כסינוס או כקוסינוס.'),
        Shot('l03_minus_sine', 'הרצאה 3, עמוד 1'),
      ], mark: Mark.example),
      LessonCard('כשהפאזה יוצאת מהתחום', [
        P(r'לכתוב את $\cos(\pi t+\frac{3\pi}4)$ כסינוס.'),
        Steps([
          Step(r'מוסיפים $\frac\pi2$:', r'\sin\!\left(\pi t+\tfrac{5\pi}4\right)'),
          Step(
            r'$\frac{5\pi}4>\pi$, ולכן מחסירים $2\pi$:',
            r'\sin\!\left(2\pi\cdot\tfrac12t-\tfrac{3\pi}4\right)',
          ),
          Step(r'$a=1$, $f=\frac12$, $\varphi=-\frac{3\pi}4$.'),
        ]),
        Shot('l02_cos_to_sin', 'הרצאה 2, עמוד 3', caption: r'במחברת עשו את שני הצעדים בבת אחת'),
      ], mark: Mark.example),
      LessonCard('שתי המרות', [
        P('לכתוב כקוסינוס ולמצוא את שלושת הגדלים.'),
        Steps([
          Step(
            r'$4\sin(3t+\frac\pi3)$. מחסירים $\frac\pi2$:',
            r'4\cos\!\left(3t-\tfrac\pi6\right):\quad a=4,\ f=\tfrac3{2\pi},\ \varphi=-\tfrac\pi6',
          ),
          Step(
            r'$-\frac12\cos(\frac{5\pi}3t-\frac\pi4)$. המינוס מוסיף $\pi$:',
            r'\tfrac12\cos\!\left(\tfrac{5\pi}3t+\tfrac{3\pi}4\right):\quad a=\tfrac12,\ f=\tfrac56,\ \varphi=\tfrac{3\pi}4',
          ),
        ]),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'afp-f',
        r'מה התדר של $5\cos(6\pi t+1)$?',
        options: [r'$3$ הרץ', r'$6\pi$ הרץ', r'$6$ הרץ', r'$\frac13$ הרץ'],
        answer: 0,
        why: r'$2\pi f=6\pi$, ולכן $f=3$.',
        traps: {3: r'זה המחזור $T$.'},
      ),
      Question(
        'afp-f-rad',
        r'מה התדר של $2\sin(5t)$?',
        options: [r'$\frac5{2\pi}$', r'$5$', r'$\frac52$', r'$\frac{2\pi}5$'],
        answer: 0,
        why: r'$2\pi f=5$. כשאין $\pi$ בתוך הסינוס, הוא יופיע בתדר.',
        traps: {1: r'5 הוא $2\pi f$, לא $f$.', 3: r'זה המחזור $T$.'},
      ),
      Question(
        'afp-neg',
        r'כתבו את $-3\cos(2\pi t)$ כאות קוסינוס תקני. מה $a$ ומה $\varphi$?',
        options: [
          r'$a=3,\ \varphi=\pi$',
          r'$a=-3,\ \varphi=0$',
          r'$a=3,\ \varphi=0$',
          r'$a=3,\ \varphi=\frac\pi2$',
        ],
        answer: 0,
        why: r'$-\cos\theta=\cos(\theta+\pi)$. האמפליטודה תמיד לא שלילית.',
        traps: {1: 'אמפליטודה לא יכולה להיות שלילית.'},
      ),
      Question(
        'afp-sin-to-cos',
        r'למה שווה $\sin(2\pi t+\frac\pi6)$?',
        options: [
          r'$\cos(2\pi t-\frac\pi3)$',
          r'$\cos(2\pi t+\frac{2\pi}3)$',
          r'$\cos(2\pi t+\frac\pi3)$',
          r'$\cos(2\pi t-\frac\pi6)$',
        ],
        answer: 0,
        why: r'$\sin\theta=\cos(\theta-\frac\pi2)$, ו-$\frac\pi6-\frac\pi2=-\frac\pi3$. בדיקה ב-$t=0$: שני הצדדים $\frac12$.',
        traps: {1: r'הוספת $\frac\pi2$ במקום להחסיר. זה הכיוון מקוסינוס לסינוס.'},
      ),
      Question(
        'afp-neg-sin',
        r'כתבו את $-\sin(4\pi t+\frac\pi4)$ כסינוס תקני. מה הפאזה?',
        options: [r'$-\frac{3\pi}4$', r'$\frac{5\pi}4$', r'$-\frac\pi4$', r'$\frac\pi4$'],
        answer: 0,
        why: r'$\frac\pi4+\pi=\frac{5\pi}4$, מחוץ לתחום. מחסירים $2\pi$: $-\frac{3\pi}4$.',
        traps: {
          1: r'נכון עד כאן, אבל $\frac{5\pi}4>\pi$.',
          2: r'המינוס לא נכנס כמו שהוא לפאזה. הוא מוסיף $\pi$.',
        },
      ),
    ],
    summary: r'מביאים ל-$a\sin(2\pi ft+\varphi)$ עם $a\ge0$: תדר מחלקים ב-$2\pi$, מינוס הוא $\pi$ בפאזה, וסינוס הוא קוסינוס פחות $\frac\pi2$.',
    formulas: [
      r'x(t)=a\cos(2\pi ft+\varphi)',
      r'\sin\theta=\cos(\theta-\tfrac\pi2)',
      r'-\cos\theta=\cos(\theta\pm\pi)',
    ],
  ),
  Lesson(
    11,
    'לקרוא אות מגרף',
    Weight.useful,
    'הרצאה 3, מטלה 2',
    goal: 'להסתכל על גל מצויר ולכתוב את הנוסחה שלו.',
    cover: Sig([-2, 0, 2, 0, -2, 0, 2, 0, -2]),
    cards: [
      LessonCard('הגובה', [
        P('האמפליטודה היא המרחק מהאפס לשיא, לא מהתחתית לשיא.'),
        Shot('l03_amp', 'הרצאה 3, עמוד 1', caption: 'אותו תדר, אמפליטודה 1 ו-2'),
      ], mark: Mark.definition),
      LessonCard('המחזור', [
        P(r'מודדים את המרחק בין שני שיאים סמוכים. זה המחזור $T$, והתדר הוא ההופכי:'),
        M(r'f=\frac1T'),
        Shot('l03_freq', 'הרצאה 3, עמוד 1', caption: 'מחזור של 0.25 שניות הוא 4 הרץ'),
        P(r'טעות נפוצה: למדוד בין שני חיתוכים סמוכים עם הציר. שם עבר רק **חצי** מחזור.'),
      ], mark: Mark.definition),
      LessonCard('ההזזה', [
        P(r'$\sin(2\pi ft+\varphi)$ חוצה את האפס בעלייה כאשר הביטוי בפנים הוא 0:'),
        M(r'2\pi ft_0+\varphi=0\ \Rightarrow\ t_0=-\frac\varphi{2\pi f}'),
        P(r'**פאזה חיובית מזיזה שמאלה.** שיעור ההזזה הוא $\frac{|\varphi|}{2\pi f}$.'),
        phaseGraph,
        P('כדאי לקבוע פאזה ולהגביר תדר: אותה פאזה היא פחות זמן כשהגל מהיר יותר.'),
      ], mark: Mark.theorem),
      LessonCard('הדוגמה מההרצאה', [
        P(r'$\sin(2\pi t+\frac\pi4)$ לעומת $\sin(2\pi t)$:'),
        Steps([
          Step('מחפשים איפה הביטוי בפנים מתאפס:', r'2\pi t+\tfrac\pi4=0'),
          Step('כלומר שמינית שנייה שמאלה:', r't=-\tfrac18'),
        ]),
        Shot('l03_phase', 'הרצאה 3, עמוד 1'),
      ], mark: Mark.example),
      LessonCard('לקרוא גרף שלם', [
        Graph(
          [Trace('x(t)', Role.input, _riddle)],
          x: Ruler(-1, 4, name: 't'),
          y: Ruler(-2, 2),
        ),
        Steps([
          Step('גובה: השיא הוא 2.', 'a=2'),
          Step(r'מחזור: שיאים ב-$t=1$ וב-$t=3$.', r'T=2\ \Rightarrow\ f=\tfrac12'),
          Step(
            r'הזזה: חיתוך בעלייה ב-$t_0=\frac12$.',
            r'\varphi=-2\pi ft_0=-2\pi\cdot\tfrac12\cdot\tfrac12=-\tfrac\pi2',
          ),
          Step('הנוסחה:', r'x(t)=2\sin\!\left(\pi t-\tfrac\pi2\right)'),
          Step(r'בדיקה: $x(0)=2\sin({-}\frac\pi2)=-2$, וזה מה שרואים בגרף.'),
        ]),
      ], mark: Mark.example),
      LessonCard('ובכיוון השני, לצייר', [
        P(
          r'במטלה ביקשו לצייר את $\sin4\pi t$, $\sin8\pi t$ ו-$\sin10\pi t$ בקטע $[0,2]$. התדרים הם 2, 4 ו-5:',
        ),
        frequencyGraph,
        P(
          r'קודם סופרים מחזורים בקטע: $f$ כפול אורך הקטע. אחר כך מסמנים את החיתוכים, ורק אז מציירים.',
        ),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'read-f',
        'מה התדר של הגל שבגרף?',
        given: [
          Graph(
            [Trace('x(t)', Role.input, _askF)],
            x: Ruler(0, 2, step: 0.25, name: 't'),
            y: Ruler(-1.5, 1.5, step: 0.5),
          ),
        ],
        options: ['2 הרץ', 'חצי הרץ', '4 הרץ', '1.5 הרץ'],
        answer: 0,
        why: r'בקטע של 2 שניות יש 4 מחזורים. כל אחד נמשך חצי שנייה, ולכן $f=2$.',
        traps: {1: 'זה המחזור.', 2: 'זה מספר המחזורים בשתי שניות.', 3: 'זו האמפליטודה.'},
      ),
      Question(
        'read-phase',
        r'כותבים את הגל שבגרף כ-$\sin(2\pi t+\varphi)$. מה $\varphi$?',
        given: [
          Graph(
            [Trace('x(t)', Role.input, _askPhase)],
            x: Ruler(-0.5, 1, step: 0.125, name: 't'),
            y: Ruler(-1, 1, step: 0.5),
          ),
        ],
        options: [r'$\frac\pi4$', r'$-\frac\pi4$', r'$\frac18$', r'$\frac\pi8$'],
        answer: 0,
        why: r'החיתוך בעלייה ב-$t_0=-\frac18$, ולכן $\varphi=-2\pi t_0=\frac\pi4$.',
        traps: {1: 'הגל זז שמאלה, ולכן הפאזה חיובית.', 2: 'זו ההזזה בשניות, לא הפאזה.'},
      ),
      Question(
        'read-shift',
        r'$f=2$ ו-$\varphi=-\frac\pi2$. לאן ובכמה זז הסינוס?',
        options: ['שמינית שנייה ימינה', 'שמינית שנייה שמאלה', 'רבע שנייה ימינה', 'חצי שנייה ימינה'],
        answer: 0,
        why: r'$\frac{\pi/2}{2\pi\cdot2}=\frac18$. הפאזה שלילית, ולכן ימינה.',
        traps: {1: 'שמאלה זזים עם פאזה חיובית.', 2: r'זה היה נכון עבור $f=1$.'},
      ),
      Question(
        'read-cycles',
        r'כמה מחזורים של $\sin(10\pi t)$ יש בקטע $[0,2]$?',
        options: ['10', '5', '20', '2.5'],
        answer: 0,
        why: r'$f=5$, ובשתי שניות $5\cdot2=10$.',
      ),
      Question(
        'read-crossing',
        'המרחק בין שני חיתוכים סמוכים של סינוס עם הציר הוא 0.1 שנייה. מה התדר?',
        options: ['5 הרץ', '10 הרץ', '0.2 הרץ', '20 הרץ'],
        answer: 0,
        why: r'בין שני חיתוכים סמוכים עובר חצי מחזור. $T=0.2$, ולכן $f=5$.',
        traps: {1: '0.1 הוא רק חצי מחזור.'},
      ),
    ],
    summary: r'גובה נותן $a$, מרחק בין שיאים נותן $T=\frac1f$, וחיתוך בעלייה ב-$t_0$ נותן $\varphi=-2\pi ft_0$.',
    formulas: [r'f=\tfrac1T', r't_0=-\frac{\varphi}{2\pi f}'],
  ),
  Lesson(
    12,
    'מחזור, DC וקול',
    Weight.background,
    'הרצאה 3',
    goal: 'להכיר את האות הקבוע, ולהבין מה אמפליטודה ותדר אומרים כשהאות הוא צליל.',
    cover: Sig([2, 2, 2, 2, 2, 2, 2, 2]),
    cards: [
      LessonCard('מחזור', [
        P(r'אם $f\ne0$, הסינוס והקוסינוס מחזוריים עם מחזור $T=\frac1f$. בודקים בהצבה:'),
        Steps([
          Step(
            r'מזיזים ב-$\frac1f$:',
            r'x\!\left(t+\tfrac1f\right)=a\sin\!\left(2\pi ft+2\pi+\varphi\right)',
          ),
          Step(r'$2\pi$ הוא סיבוב שלם, ולכן:', r'x\!\left(t+\tfrac1f\right)=x(t)'),
        ]),
      ], mark: Mark.theorem),
      LessonCard('אות DC', [
        P('גם אות קבוע הוא קוסינוס, בתדר אפס:'),
        M(r'x(t)=a=a\cos(2\pi\cdot0\cdot t+0)'),
        Shot('l03_dc', 'הרצאה 3, עמוד 2'),
        P(
          'הוא מחזורי, כי כל הזזה לא משנה אותו, אבל אין לו מחזור קטן ביותר. קוראים לו **DC**, כמו זרם ישר.',
        ),
        P(r'אם הקבוע שלילי, האמפליטודה היא הערך המוחלט והפאזה היא $\pi$.'),
      ], mark: Mark.definition),
      LessonCard('DC מרים את כל הגל', [
        dcGraph,
        P(
          'הוספת קבוע לא משנה את התנודה, רק את הגובה שסביבו היא קורית. הגובה הזה הוא הממוצע של האות, וזה מה שה-DFT ימדוד בתדר 0.',
        ),
      ]),
      LessonCard('קול הוא תנודה', [
        P(
          'כשגוף רוטט, למשל מיתר, מולקולות האוויר סביבו מתנגשות זו בזו, וההפרעה מתקדמת עד האוזן. ברמקול המתח מזיז ממברנה, והיא מזיזה את האוויר.',
        ),
        P(
          '**אמפליטודה** היא עוצמת הצליל. **תדר** הוא הגובה שלו: רעידה מהירה יותר נשמעת גבוהה יותר.',
        ),
        P(
          '**תיקון למחברת:** בהרצאה 3, עמוד 2, כתוב שהמשרעת מתבטאת בקצב הרעידות. הקצב הוא התדר. המשרעת, שהיא האמפליטודה, קובעת את העוצמה.',
        ),
        P(
          'אדם שומע בערך בין 20 ל-20,000 הרץ. מכשיר שמייצר תנודה בתדר שבוחרים נקרא **מחולל תדרים**, ומכשיר שמצייר אותה הוא אוסילוסקופ.',
        ),
      ]),
      LessonCard('למה יש כמה רמקולים בקופסה', [
        P('קשה לבנות רמקול אחד שמנגן היטב את כל הטווח (full range), ולכן מחלקים אותו לפי גודל:'),
        Grid(
          [
            ['רמקול', 'תדרים בהרץ', 'גודל'],
            ['סאב-וופר', '20 עד 200', 'גדול מאוד'],
            ['וופר', '300 עד 400', 'גדול'],
            ['מיד-ריינג׳', '500 עד 5,000', 'בינוני'],
            ['טוויטר', '2,000 עד 20,000', 'קטן'],
          ],
          flex: [1, 1.7, 1],
        ),
        Shot('l03_speakers', 'הרצאה 3, עמוד 2'),
        P(
          '**ככל שהתדר נמוך יותר, הרמקול גדול יותר.** השורה של הוופר מועתקת מהמחברת, והיא צרה מהרגיל: בפועל וופר מכסה גם את התדרים שמתחת ל-300.',
        ),
      ], mark: Mark.notebook),
    ],
    questions: [
      Question(
        'period-cos',
        r'מה המחזור של $\cos(8\pi t)$?',
        options: [r'$\frac14$ שנייה', '4 שניות', r'$\frac18$ שנייה', r'$8\pi$ שניות'],
        answer: 0,
        why: r'$f=4$, ולכן $T=\frac14$.',
        traps: {1: 'זה התדר.'},
      ),
      Question(
        'period-rad',
        r'מה המחזור של $\sin(3t)$?',
        options: [r'$\frac{2\pi}3$', r'$3$', r'$\frac3{2\pi}$', r'$\frac13$'],
        answer: 0,
        why: r'$2\pi f=3$, כלומר $f=\frac3{2\pi}$, והמחזור הוא ההופכי.',
        traps: {2: 'זה התדר.'},
      ),
      Question(
        'dc-negative',
        r'כתבו את $x(t)=-5$ כאות קוסינוס תקני.',
        options: [
          r'$a=5,\ f=0,\ \varphi=\pi$',
          r'$a=-5,\ f=0,\ \varphi=0$',
          r'$a=5,\ f=0,\ \varphi=0$',
          r'$a=5,\ f=1,\ \varphi=\pi$',
        ],
        answer: 0,
        why: r'$5\cos(0+\pi)=-5$. אמפליטודה לא שלילית, ולכן המינוס בפאזה.',
      ),
      Question(
        'dc-effect',
        r'מוסיפים 3 לכל ערך של $\sin(2\pi t)$. מה משתנה?',
        options: ['רק הממוצע', 'האמפליטודה', 'התדר', 'הפאזה'],
        answer: 0,
        why: 'הגל עולה כולו ב-3. התנודה עצמה, הקצב וההתחלה שלה לא השתנו.',
        traps: {1: 'האמפליטודה נמדדת סביב הממוצע, והיא נשארה 1.'},
      ),
      Question(
        'hear',
        'גל קול חוזר על עצמו כל 5 אלפיות שנייה. האם אדם שומע אותו?',
        options: [
          'כן, התדר הוא 200 הרץ',
          'לא, התדר הוא 5 הרץ',
          'לא, התדר הוא 200,000 הרץ',
          'כן, התדר הוא 5,000 הרץ',
        ],
        answer: 0,
        why: r'$f=\frac1{0.005}=200$, וזה בין 20 ל-20,000.',
        traps: {
          1: 'זה המחזור באלפיות שנייה, לא התדר.',
          3: r'התדר הוא $\frac1T$, לא $T$ ביחידה אחרת.',
        },
      ),
      Question(
        'speaker',
        'איזה רמקול יוצר צליל של 60 הרץ?',
        options: ['סאב-וופר', 'טוויטר', 'מיד-ריינג׳'],
        answer: 0,
        why: '60 הרץ הוא צליל נמוך מאוד, והוא דורש ממברנה גדולה.',
      ),
    ],
    summary: r'מחזור הוא $\frac1f$. DC הוא קוסינוס בתדר 0, כלומר הממוצע של האות. בצליל, אמפליטודה היא עוצמה ותדר הוא גובה.',
    formulas: [r'T=\tfrac1f', r'a=a\cos(2\pi\cdot0\cdot t)'],
  ),
]);
