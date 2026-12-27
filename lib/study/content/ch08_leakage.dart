import 'dart:math';

import '../dsp.dart';
import '../model.dart';

/// The lectures' example of leakage: 1.5 Hz, period 2/3.
double _wave(double t) => 2 * cos(3 * pi * t);

/// 2026 session B, question 1, as a sum of waves.
double _exam26(double t) => 2 * cos(2.4 * pi * t) + cos(6 * pi * t);
double _lecture16(double t) => pow(sin(2 * pi * t), 3) + pow(cos(3 * pi * t), 2) * 1.0;
double _exam25(double t) => sin(pi * t + pi / 4) * cos(pi * t / 4 - pi / 2);
double _dcWave(double t) => 0.5 + 0.75 * cos(2 * pi * t - pi / 2);
double _mystery(double t) => cos(2 * pi * t) + 2 * cos(5 * pi * t);

bool _whole(double v) => (v - v.round()).abs() < 1e-6;

/// |F(f)| of [x] sampled at [count] points of [0, length].
double _amp(double Function(double) x, double length, int count, double f) =>
    mag(spectrum(x, length, count, (f * length).round()));
double _arg(double Function(double) x, double length, int count, double f) {
  final z = spectrum(x, length, count, (f * length).round());
  return mag(z) < 1e-9 ? 0 : phase(z);
}

double _cycles(double t, List<double> k) => cos(2 * pi * k[0] * t / k[1] + pi / 3);
double _inside(double t, List<double> k) => t <= k[1] ? _cycles(t, k) : double.nan;
double _tenth(List<double> k) => k[1] / 10;
String _cyclesSay(List<double> k) {
  final n = k[0].round();
  final what = n == 1 ? 'מחזור אחד' : '$n מחזורים';
  final long = switch (k[1]) {
    0.5 => 'חצי שנייה',
    1 => 'שנייה אחת',
    2 => 'שתי שניות',
    _ => '${short(k[1])} שניות',
  };
  return '$what בקטע של $long: התדר הוא ${short(k[0] / k[1])} Hz.';
}

double _dcLines(double f, List<double> k) => f == 0 ? 2 * k[0] : (f == 3 ? k[1] : 0);
String _dcSay(List<double> k) =>
    r'$x(t)='
    '${short(k[0])}+${short(k[1])}'
    r'\cos(6\pi t)$'
    '. בתדר 0 מופיע ${short(2 * k[0])}, ובתדר 3 מופיע ${short(k[1])}.';

double exam25Amp(double f, List<double> _) => _amp(_exam25, 16, 24, f);
double exam25Arg(double f, List<double> _) => _arg(_exam25, 16, 24, f);
double sixteenth(List<double> _) => 1 / 16;
double _dcWaveAmp(double f, List<double> _) => _amp(_dcWave, 2, 20, f);
double _dcWaveArg(double f, List<double> _) => _arg(_dcWave, 2, 20, f);
double _half(List<double> _) => 0.5;

double _byPeriods(List<double> k) => 1 / k[0];
double _lecture16Amp(double f, List<double> k) => _amp(_lecture16, k[0], 50, f);
String _lecture16Say(List<double> k) {
  final m = k[0].round();
  return 'הציר בקפיצות של \$\\frac1$m\\ \\mathrm{Hz}\$ ונגמר ב-${short(25 / m)} Hz. הקווים נשארים ב-1 וב-3.';
}

double _leak(double f, List<double> k) => _amp(_wave, k[0], 50, f);
double _leak15(double f, List<double> _) => _amp(_wave, 1.5, 50, f);
double _leak15Arg(double f, List<double> _) => _arg(_wave, 1.5, 50, f);
double _leak3(double f, List<double> _) => _amp(_wave, 3, 50, f);
double _twoThirds(List<double> _) => 2 / 3;
double _third(List<double> _) => 1 / 3;
String _leakSay(List<double> k) {
  final cycles = 1.5 * k[0];
  return _whole(cycles)
      ? '\$fL=${short(cycles)}\$ שלם: קו אחד בגובה 2, בדיוק ב-1.5 Hz.'
      : '\$fL=${short(cycles)}\$ לא שלם: הגובה התפזר בין תדרים שכנים.';
}

double _repeated(double t, List<double> k) => _wave(t % k[0]);
double _original(double t, List<double> _) => _wave(t);
String _repeatedSay(List<double> k) {
  final jump = 2 - _wave(k[0]);
  return jump.abs() < 1e-6
      ? '\$L\$ הוא ${short(1.5 * k[0])} מחזורים שלמים: התפר חלק, והגל המקורי חוזר.'
      : 'בכל תפר יש קפיצה בגובה ${short(jump)}.';
}

double _sinq(double t, List<double> k) {
  final n = k[0], low = sin(t / n);
  return low.abs() < 1e-9 ? n : (sin(t) / low).abs();
}

String _sinqSay(List<double> k) =>
    'גבעה בגובה ${short(k[0])}, שחוזרת כל \$${short(k[0])}\\pi\$. בשאר הכפולות של \$\\pi\$ הפונקציה מתאפסת.';

double exam26Amp(double f, List<double> k) => _amp(_exam26, k[0], 100, f);
String _exam26Say(List<double> k) {
  String of(double f) {
    final cycles = f * k[0];
    return '\$${short(f)}\\cdot ${short(k[0])}=${short(cycles)}\$ '
        '${_whole(cycles) ? 'שלם, קו נקי' : 'לא שלם, גבעה'}';
  }

  return '${of(1.2)}. ${of(3)}.';
}

double _mysteryAmp(double f, List<double> _) => _amp(_mystery, 3, 60, f);

double _near(double f, List<double> _) => _amp(_wave, 3.9, 70, f);
double _far(double f, List<double> _) => _amp(_wave, 21, 200, f);
double _perNear(List<double> _) => 1 / 3.9;
double _perFar(List<double> _) => 1 / 21;

double hamming(double n, int count) => 0.54 - 0.46 * cos(2 * pi * n / (count - 1));
double _window(double t, List<double> _) => hamming(t * 49.5, 100);
double _windowed(double t, List<double> k) => _window(t, k) * _wave(t);
double _hammed(double f, List<double> k) {
  final length = k[0];
  final x = Sig([for (var n = 0; n < 100; n++) hamming(n * 1.0, 100) * _wave(n * length / 100)]);
  return mag(fourier(x, (f * length).round() / 100)) / 50;
}

double _plain(double f, List<double> k) => _amp(_wave, k[0], 100, f);
String _hammedSay(List<double> k) => _whole(1.5 * k[0])
    ? 'בלי חלון יש כאן קו נקי בגובה 2. החלון רק מרחיב אותו.'
    : 'בלי חלון הזליגה מגיעה רחוק. עם חלון היא נגמרת אחרי שניים או שלושה תדרים.';

const _phase = Ruler(-1, 1, step: 0.5, pi: true);

const leakGraph = Graph(
  [Trace(r'|\mathcal F_x(f)|', Role.input, _leak, every: _byPeriods)],
  x: Ruler(0, 5, step: 0.5, name: 'f'),
  y: Ruler(0, 2, step: 0.5),
  knobs: [Knob('L', 1, 4, 1.5, step: 0.25)],
  say: _leakSay,
);

const sinqGraph = Graph(
  [Trace(r'|\mathrm{sinq}_N(t)|', Role.system, _sinq)],
  x: Ruler(-3, 3, pi: true, name: 't'),
  y: Ruler(0, 8),
  knobs: [Knob('N', 2, 8, 5)],
  say: _sinqSay,
);

const hammingGraph = Graph(
  [Trace('w', Role.system, _window), Trace(r'w\cdot x', Role.output, _windowed)],
  x: Ruler(0, 2, step: 0.25, name: 't'),
  y: Ruler(-2, 2),
);

const ch08 = Chapter('ח', 'תדרים וזליגה', [
  Lesson(
    44,
    'ממקום k לתדר',
    Weight.must,
    'הרצאות 14–15',
    goal: 'לדגום גל, לחשב לו DFT, ולדעת איזה תדר בהרץ יושב בכל מקום.',
    cover: Sig([0, 0, 0, 2.5, 0, 0]),
    cards: [
      LessonCard('כמה מחזורים נכנסים בקטע', [
        P(
          r'דוגמים אות בקטע $[0,L]$ ב-$N$ נקודות, ומחשבים DFT. המקום $k$ מתאים לגל שמשלים בדיוק $k$ מחזורים בקטע.',
        ),
        P(r'$k$ מחזורים ב-$L$ שניות הם $\frac kL$ מחזורים בשנייה. זה התדר שלו:'),
        M(r'f=\frac kL'),
        Graph(
          [Trace('x(t)', Role.input, _inside), Trace('x[n]', Role.input, _inside, every: _tenth)],
          x: Ruler(0, 2, step: 0.25, name: 't'),
          y: Ruler(-1, 1, step: 0.5),
          knobs: [Knob('k', 1, 4, 3), Knob('L', 0.5, 2, 1, step: 0.5)],
          say: _cyclesSay,
        ),
      ]),
      LessonCard('האות הדגום', [
        P(r'מתחילים מגל אחד, $x(t)=a\cos(2\pi ft+\varphi)$, עם $N$ דגימות בקטע $[0,L]$:'),
        M(r'T_s=\frac LN\qquad f_s=\frac NL'),
        P(r'מציבים $t=nT_s$:'),
        M(r'x[n]=a\cos\Big(2\pi\frac{fL}Nn+\varphi\Big)'),
        P(r'המספר $fL$ הוא מספר המחזורים בקטע. הוא קובע כמעט הכול בפרק הזה.'),
      ], mark: Mark.definition),
      LessonCard('תדר אחד, מקום אחד', [
        P('שני תנאים:'),
        P(r'**1.** $2fL<N$. זה תנאי נייקוויסט, $2f<f_s$, אחרי כפל ב-$L$.'),
        P(r'**2.** $fL$ מספר שלם. כלומר בקטע יש מספר שלם של מחזורים.'),
        P(r'כששניהם מתקיימים, לכל $0\le k\le\frac N2$:'),
        M(r'\mathcal F_x[k]=\begin{cases}\frac{aN}2e^{\varphi j}&k=fL\\0&\text{else}\end{cases}'),
        P('כל הגל התקפל לערך אחד: המקום אומר את התדר, הגודל את האמפליטודה והזווית את הפאזה.'),
      ], mark: Mark.theorem),
      LessonCard('למה כל השאר אפס', [
        Steps([
          Step(
            'אוילר ההפוכה הופכת את הקוסינוס לשני סיבובים, ולכן ה-DFT הוא שני סכומים:',
            r'\mathcal F_x[k]=\frac a2\big(e^{\varphi j}A+e^{-\varphi j}B\big)',
          ),
          Step(
            'כל אחד מהם הוא טור הנדסי:',
            r'A=\sum_{n=0}^{N-1}e^{2\pi\frac{fL-k}Nnj}\qquad B=\sum_{n=0}^{N-1}e^{-2\pi\frac{fL+k}Nnj}',
          ),
          Step(r'כש-$fL\ne k$ שלמים, המונה של $A$ הוא $1-e^{2\pi(fL-k)j}=1-1=0$. לכן $A=0$.'),
          Step(r'כש-$k=fL$ כל המחוברים ב-$A$ הם 1, ולכן $A=N$.'),
          Step(r'$fL+k$ נמצא תמיד בין 0 ל-$N$, ולכן אף פעם לא כפולה של $N$, ו-$B=0$.'),
        ]),
      ], mark: Mark.theorem),
      LessonCard('שני סימנים בהוכחה', [
        Shot('l14_minus', 'הרצאה 14, עמוד 2'),
        P(
          r'כאן כתוב מינוס בין שני הסכומים, וליד $B$ כתוב $e^{\varphi j}$. צריך פלוס, ו-$e^{-\varphi j}$, כי'
          r' $\cos\theta=\frac{e^{\theta j}+e^{-\theta j}}2$.',
        ),
        P('בהרצאה 15 הסימנים כבר נכונים, והמסקנה זהה.'),
      ], mark: Mark.fix),
      LessonCard('הדוגמה מההרצאה', [
        P(r'$x(t)=\frac12\cos\big(6\pi t+\frac\pi3\big)$ בקטע $[0,1]$. מהו ה-DFT כש-$N=10$?'),
        Steps([
          Step(r'קוראים מהנוסחה: $a=\frac12$, $f=3$, $\varphi=\frac\pi3$, $L=1$.'),
          Step(r'בודקים: $fL=3$ שלם, ו-$2fL=6<10$.'),
          Step(
            r'לכן יש ערך אחד, ב-$k=3$:',
            r'\frac{aN}2e^{\varphi j}=\frac{0.5\cdot10}2e^{\frac\pi3j}=\frac52e^{\frac\pi3j}',
          ),
        ]),
        Dft.given(
          'x',
          10,
          [(0, 0), (0, 0), (0, 0), (1.25, 2.1650635094610964), (0, 0), (0, 0)],
          from: 0,
          to: 5,
        ),
        P(r'ועם $N=15$? אותו מקום, אותה פאזה, וגובה אחר: $\frac{0.5\cdot15}2=\frac{15}4$.'),
      ], mark: Mark.example),
    ],
    questions: [
      Question(
        'bin-k',
        r'גל של 3 Hz נדגם בקטע $[0,2]$ ב-20 נקודות. באיזה $k$ הוא מופיע ב-DFT (עד $\frac N2$)?',
        options: ['6', '3', '1.5', '2'],
        answer: 0,
        why: r'$k=fL=3\cdot2=6$. בשתי שניות הוא משלים 6 מחזורים.',
        traps: {1: r'זה נכון רק כש-$L=1$.', 2: r'חילקת ב-$L$ במקום לכפול.'},
      ),
      Question(
        'bin-f',
        r'אות נדגם בקטע $[0,4]$, ובספקטרום יש שיא ב-$k=10$. מה התדר?',
        options: ['2.5 Hz', '10 Hz', '40 Hz', '0.4 Hz'],
        answer: 0,
        why: r'$f=\frac kL=\frac{10}4=2.5\ \mathrm{Hz}$.',
        traps: {2: r'כפלת ב-$L$. עשרה מחזורים בארבע שניות הם פחות מעשרה בשנייה.'},
      ),
      Question(
        'bin-height',
        r'$x(t)=3\cos(4\pi t)$ נדגם בקטע $[0,1]$ עם $N=20$. מהו $|\mathcal F_x[2]|$?',
        options: ['30', '3', '60', '1.5'],
        answer: 0,
        why: r'התדר הוא 2 Hz, ולכן $k=2$, והגודל הוא $\frac{aN}2=\frac{3\cdot20}2=30$.',
        traps: {
          1: r'זו האמפליטודה. ב-DFT עצמו היא מוכפלת ב-$\frac N2$.',
          2: r'חסרה החלוקה ב-2: חצי מהגל נמצא ב-$N-k$.',
        },
      ),
      Question(
        'bin-phase',
        r'$x(t)=\cos\big(4\pi t-\frac\pi4\big)$ נדגם בקטע $[0,1]$ עם $N=12$. מהי $\mathrm{Arg}\,\mathcal F_x[2]$?',
        options: [r'$-\frac\pi4$', r'$\frac\pi4$', r'$0$', r'$4\pi$'],
        answer: 0,
        why: r'$fL=2$ שלם, ולכן $\mathcal F_x[2]=6e^{-\frac\pi4j}$. הזווית היא הפאזה של הגל.',
        traps: {1: r'זו הפאזה ב-$k=10$, הצמוד של $k=2$.'},
      ),
      Question(
        'bin-minn',
        r'גל של 3 Hz נדגם בקטע $[0,2]$. מהו ה-$N$ הקטן ביותר שמקיים את תנאי נייקוויסט?',
        options: ['13', '12', '7', '6'],
        answer: 0,
        why: r'צריך $N>2fL=2\cdot3\cdot2=12$, ולכן 13.',
        traps: {1: 'התנאי הוא גדול ממש, לא שווה.', 2: r'שכחת לכפול ב-$L$.'},
      ),
      Question(
        'bin-mirror',
        r'$x(t)=\frac12\cos\big(6\pi t+\frac\pi3\big)$ נדגם בקטע $[0,1]$ עם $N=10$. מהו $\mathcal F_x[7]$?',
        options: [
          r'$\frac52e^{-\frac\pi3j}$',
          r'$0$',
          r'$\frac52e^{\frac\pi3j}$',
          r'$\frac5{14}e^{\frac\pi3j}$',
        ],
        answer: 0,
        why: r'$7=10-3$, ולאות ממשי $\mathcal F_x[N-k]=\overline{\mathcal F_x[k]}$. זה הצמוד של $\frac52e^{\frac\pi3j}$.',
        traps: {1: r'המשפט מדבר רק על $k$ עד $\frac N2$. מעבר לזה יש צמודים.'},
      ),
    ],
    summary: r'המקום $k$ הוא התדר $\frac kL$. גל שמשלים מספר שלם של מחזורים בקטע נותן ערך אחד, $\frac{aN}2e^{\varphi j}$, ב-$k=fL$.',
    formulas: [
      r'f=\frac kL\qquad k=fL',
      r'\mathcal F_x[fL]=\frac{aN}2e^{\varphi j}',
      r'2fL<N\qquad fL\in\mathbb N',
    ],
  ),
  Lesson(
    45,
    'אמפליטודה, פאזה ו-DC כפול',
    Weight.must,
    'הרצאה 15',
    goal: 'לצייר ספקטרום מעל ציר בהרץ, ולקרוא ממנו בחזרה את האות.',
    exams: ['2025 מועד א, שאלה 1'],
    cover: Sig([2, 0, 0, 1.5, 0, 0.8, 0, 0]),
    cards: [
      LessonCard('הספקטרום של אות דגום', [
        P(r'הגובה $\frac{aN}2$ תלוי במספר הדגימות. כופלים ב-$\frac2N$, ונשארת האמפליטודה עצמה:'),
        M(r'\mathcal F_x\big(\tfrac kL\big)=\frac2N\,\mathcal F_x[k]\qquad 0\le k\le\tfrac N2'),
        P(
          r'הסוגריים העגולים אומרים שהציר הוא תדר בהרץ, ולא מקום. לגל $a\cos(2\pi ft+\varphi)$ שמקיים את שני התנאים מתקבל:',
        ),
        M(
          r'\mathcal F_x\big(\tfrac kL\big)=\begin{cases}a\,e^{\varphi j}&\frac kL=f\\0&\text{else}\end{cases}',
        ),
        P('הגודל הוא **ספקטרום האמפליטודה**, והזווית היא **ספקטרום הפאזה**.'),
        Shot('l15_spectra', 'הרצאה 15, עמוד 2'),
      ], mark: Mark.definition),
      LessonCard('שני הצירים', [
        P(r'אותן $N$ דגימות נותנות ציר זמן וציר תדר:'),
        Grid([
          ['', 'זמן', 'תדר'],
          ['ערכים', r'$x[n]$', r'$\mathcal F_x\big(\tfrac kL\big)$'],
          ['קפיצה', r'$\tfrac LN$ שניות', r'$\tfrac1L\ \mathrm{Hz}$'],
          ['סוף', r'$L$', r'$\lfloor\tfrac N2\rfloor\cdot\tfrac1L$'],
        ]),
        P('בקורס קוראים להם **מרחב הזמן** ו**מרחב התדר**. זה אותו אות בשתי תצוגות.'),
        P(
          r'הדוגמה מהשיעור הקודם, $\frac12\cos\big(6\pi t+\frac\pi3\big)$: עם $N=10$ הגובה ב-DFT היה $\frac52$, ועם $N=15$ הוא היה $\frac{15}4$. בספקטרום שניהם אותו דבר:',
        ),
        M(r'\tfrac2{10}\cdot\tfrac52=\tfrac2{15}\cdot\tfrac{15}4=\tfrac12'),
      ]),
      LessonCard('סכום של גלים', [
        M(r'x(t)=a_0+\sum_{m=1}^M a_m\cos(2\pi f_mt+\varphi_m)'),
        P('ה-DFT ליניארי, ולכן כל גל מופיע לבד במקום שלו. שני התנאים צריכים להתקיים לכולם:'),
        M(r'f_1L,\dots,f_ML\in\mathbb N\qquad 2L\cdot\max f_m<N'),
        P(r'ואז בכל תדר $f_m$ רואים $a_me^{\varphi_mj}$, ובשאר המקומות 0.'),
      ], mark: Mark.theorem),
      LessonCard('ה-DC מופיע כפול', [
        P(
          r'לקבוע $a_0$ אין בן זוג ב-$N-k$, ולכן $\mathcal F_x[0]=a_0N$ בלי החלוקה ב-2. אחרי הכפל:',
        ),
        M(r'\mathcal F_x(0)=\frac2N\cdot a_0N=2a_0'),
        Graph(
          [Trace(r'|\mathcal F_x(f)|', Role.input, _dcLines, every: everyOne)],
          x: Ruler(0, 6, name: 'f'),
          y: Ruler(0, 3, step: 0.5),
          knobs: [Knob('a_0', 0, 1.5, 0.5, step: 0.25), Knob('a_1', 0, 3, 2, step: 0.5)],
          say: _dcSay,
        ),
        P('כשקוראים ספקטרום, את הערך בתדר 0 מחלקים ב-2.'),
      ]),
      LessonCard('אפס קטן שחסר', [
        Shot('l15_dc', 'הרצאה 15, עמוד 3'),
        P(r'בשורה הראשונה כתוב $2a$. הכוונה ל-$2a_0$, פעמיים הקבוע.'),
      ], mark: Mark.fix),
      LessonCard('2025 מועד א, שאלה 1ד', [
        P(
          r'$x(t)=\sin\big(\pi t+\frac\pi4\big)\cos\big(\frac\pi4t-\frac\pi2\big)$ נדגם ב-$N=24$ נקודות בקטע $[0,16]$. לשרטט את $\mathcal F_x\big(\frac kL\big)$.',
        ),
        Steps([
          Step(
            'מפרקים לסכום, כמו בשיעור על מכפלות:',
            r'\tfrac12\cos\big(2\pi\tfrac38t+\tfrac\pi4\big)+\tfrac12\cos\big(2\pi\tfrac58t-\tfrac{3\pi}4\big)',
          ),
          Step(r'המקומות: $\frac38\cdot16=6$ ו-$\frac58\cdot16=10$. שניהם שלמים.'),
          Step(r'נייקוויסט: $2\cdot\frac58\cdot16=20<24$.'),
          Step(
            r'לכן שני קווים בגובה $\frac12$, בתדרים 0.375 ו-0.625, עם הפאזות $\frac\pi4$ ו-$-\frac{3\pi}4$.',
          ),
        ]),
        Graph(
          [Trace(r'|\mathcal F_x(f)|', Role.input, exam25Amp, every: sixteenth)],
          x: Ruler(0, 0.75, step: 0.125, name: 'f'),
          y: Ruler(0, 0.5, step: 0.25),
        ),
        Graph(
          [Trace(r'\mathrm{Arg}\,\mathcal F_x(f)', Role.input, exam25Arg, every: sixteenth)],
          x: Ruler(0, 0.75, step: 0.125, name: 'f'),
          y: _phase,
        ),
        P(
          r'רושמים על הציר גם את הקפיצה, $\frac1{16}\ \mathrm{Hz}$, ואת הסוף, $\frac{12}{16}=0.75\ \mathrm{Hz}$.',
        ),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'sp-amp',
        r'$x(t)=3\cos\big(10\pi t+\frac\pi6\big)$ נדגם כך ששני התנאים מתקיימים. מה הגובה בספקטרום האמפליטודה ב-5 Hz?',
        options: ['3', r'$\frac32$', r'$\frac{3N}2$', '6'],
        answer: 0,
        why: r'הכפל ב-$\frac2N$ נועד בדיוק לזה: רואים את האמפליטודה עצמה.',
        traps: {2: r'זה הגודל של $\mathcal F_x[k]$, לפני הכפל ב-$\frac2N$.'},
      ),
      Question(
        'sp-dc',
        r'$x(t)=2+\cos(2\pi t)$ נדגם בקטע $[0,1]$ עם $N=10$. מהו $\mathcal F_x(0)$, הערך בספקטרום בתדר 0?',
        options: ['4', '2', '20', '1'],
        answer: 0,
        why: r'ה-DC מופיע כפול: $2a_0=4$.',
        traps: {1: 'זה ה-DC עצמו. בספקטרום הוא מוכפל ב-2.', 2: r'זה $\mathcal F_x[0]=a_0N$.'},
      ),
      Question(
        'sp-dc-back',
        r'בספקטרום של אות דגום מופיע 3 בתדר 0. מה ה-DC של האות?',
        options: ['1.5', '3', '6', '0'],
        answer: 0,
        why: r'$\mathcal F_x(0)=2a_0$, ולכן $a_0=1.5$.',
        traps: {1: 'בתדר 0 מחלקים ב-2.'},
      ),
      Question(
        'sp-from-f',
        r'$N=50$, $L=2$, ו-$\mathcal F_x[4]=-25j$. איזה גל זה?',
        options: [
          r'$\cos\big(4\pi t-\frac\pi2\big)$',
          r'$25\cos\big(4\pi t-\frac\pi2\big)$',
          r'$\cos\big(8\pi t-\frac\pi2\big)$',
          r'$\cos\big(4\pi t+\frac\pi2\big)$',
        ],
        answer: 0,
        why: r'התדר $\frac42=2\ \mathrm{Hz}$, האמפליטודה $\frac2{50}\cdot25=1$, והזווית של $-25j$ היא $-\frac\pi2$.',
        traps: {1: r'חסר הכפל ב-$\frac2N$.', 2: r'$k=4$ הוא לא התדר. מחלקים ב-$L=2$.'},
      ),
      Question(
        'sp-end',
        r'דוגמים 50 נקודות בקטע $[0,2]$. מה התדר הגבוה ביותר על ציר הספקטרום?',
        options: ['12.5 Hz', '25 Hz', '50 Hz', '24 Hz'],
        answer: 0,
        why: r'$\frac N2\cdot\frac1L=\frac{25}2=12.5\ \mathrm{Hz}$. זה בדיוק $\frac{f_s}2$.',
        traps: {1: r'זה $f_s$, או המקום $k=25$. מחלקים עוד ב-$L$.'},
      ),
      Question(
        'sp-read',
        'הגרפים הם האמפליטודה והפאזה של אות דגום. מהו האות?',
        given: [
          Graph(
            [Trace(r'|\mathcal F_x(f)|', Role.input, _dcWaveAmp, every: _half)],
            x: Ruler(0, 3, step: 0.5, name: 'f'),
            y: Ruler(0, 1, step: 0.25),
          ),
          Graph(
            [Trace(r'\mathrm{Arg}\,\mathcal F_x(f)', Role.input, _dcWaveArg, every: _half)],
            x: Ruler(0, 3, step: 0.5, name: 'f'),
            y: _phase,
          ),
        ],
        options: [
          r'$0.5+0.75\cos\big(2\pi t-\frac\pi2\big)$',
          r'$1+0.75\cos\big(2\pi t-\frac\pi2\big)$',
          r'$0.5+0.75\cos\big(2\pi t+\frac\pi2\big)$',
          r'$0.5+0.75\cos\big(4\pi t-\frac\pi2\big)$',
        ],
        answer: 0,
        why: 'בתדר 0 מופיע 1, ולכן ה-DC הוא 0.5. בתדר 1 הגובה 0.75 והפאזה שלילית.',
        traps: {1: 'בתדר 0 מופיע פעמיים ה-DC.'},
      ),
    ],
    summary: r'כופלים את ה-DFT ב-$\frac2N$ ומחליפים את $k$ ב-$\frac kL$. בכל תדר רואים את האמפליטודה והפאזה שלו, ורק ה-DC מופיע כפול.',
    formulas: [
      r'\mathcal F_x\big(\tfrac kL\big)=\tfrac2N\mathcal F_x[k]',
      r'\mathcal F_x(f_m)=a_me^{\varphi_mj}',
      r'\mathcal F_x(0)=2a_0',
    ],
  ),
  Lesson(
    46,
    'לבחור N ו-L',
    Weight.must,
    'הרצאה 16',
    goal: 'לבחור קטע דגימה ומספר דגימות כך שהספקטרום ייצא נקי.',
    exams: ['2025 מועד א, שאלה 1'],
    cover: Sig([1, 0, 0.75, 0, 0, 0, 0.56, 0, 0, 0]),
    cards: [
      LessonCard('אות מוגבל פס', [
        P(
          r'אות מחזורי הוא **מוגבל פס** אם בטור פורייה שלו יש מספר סופי של גלים. אז יש לו תדר מקסימלי, $f_{\max}$.',
        ),
        Grid([
          ['מוגבל פס', 'לא מוגבל פס'],
          [r'$\cos^2(3\pi t)$', 'גל ריבועי'],
          [r'$\sin^3(2\pi t)$', 'שן מסור'],
        ]),
        P('רק לאות מוגבל פס יש קצב דגימה שמספיק:'),
        M(r'f_s>2f_{\max}'),
        P(r'**תיקון למחברת:** בהרצאה 16, עמוד 2, כתוב $f_{\max}<f_s$. חסר שם ה-2 של נייקוויסט.'),
      ], mark: Mark.definition),
      LessonCard('המתכון', [
        P(r'נתון אות מוגבל פס עם מחזור $T$:'),
        Steps([
          Step(r'בוחרים קטע של כמה מחזורים שלמים:', r'L=mT'),
          Step(r'בוחרים מספיק דגימות:', r'N>2f_{\max}L'),
          Step(r'מחשבים DFT, כופלים ב-$\frac2N$, ורושמים ציר $\frac kL$.'),
        ]),
        P(
          r'**למה זה עובד:** $f=\frac1T$ הוא ה-gcd של כל התדרים, ולכן כל תדר הוא $f_k=m_kf$. אז'
          r' $f_kL=m_kf\cdot mT=m_k\cdot m$, וזה תמיד שלם.',
        ),
      ], mark: Mark.theorem),
      LessonCard('מה כל אחד קובע', [
        Grid(
          [
            ['', 'מה הוא קובע', 'כשמגדילים אותו'],
            [r'$L$', r'קפיצה של $\tfrac1L$', 'הציר צפוף יותר'],
            [r'$N$', r'סוף הציר, $\tfrac N{2L}$', 'הציר מגיע רחוק יותר'],
          ],
          flex: [1, 3, 3],
        ),
        P(
          r'$\sin^3(2\pi t)+\cos^2(3\pi t)$ עם $N=50$. המחזור הוא שנייה אחת, ו-$L$ הוא מספר המחזורים:',
        ),
        Graph(
          [Trace(r'|\mathcal F_x(f)|', Role.input, _lecture16Amp, every: _byPeriods)],
          x: Ruler(0, 4, step: 0.5, name: 'f'),
          y: Ruler(0, 1, step: 0.25),
          knobs: [Knob('L', 1, 6, 2)],
          say: _lecture16Say,
        ),
        P(r'$L$ גדול מקצר את הציר, כי אותן 50 דגימות נפרסות על זמן ארוך יותר.'),
      ]),
      LessonCard('הדוגמה מההרצאה', [
        P(r'לתאר את הספקטרום של $x(t)=\sin^3(2\pi t)+\cos^2(3\pi t)$.'),
        Steps([
          Step(r'$T=2$ הוא מחזור: $x(t+2)=x(t)$. זה לא המחזור הקצר ביותר, וזה בסדר. בוחרים $L=2$.'),
          Step(r'התדרים לא ידועים מראש, ולכן לוקחים $N$ גדול מספיק: $N=50$.'),
          Step(
            r'הדגימות הן ב-$t=\frac{2n}N$:',
            r'x[n]=\sin^3\big(\tfrac{4\pi n}N\big)+\cos^2\big(\tfrac{6\pi n}N\big)',
          ),
          Step(
            'הערכים שאינם אפס:',
            r'\mathcal F_x(0)=1\qquad\mathcal F_x(1)\approx0.75e^{-1.57j}\qquad\mathcal F_x(3)\approx0.56e^{0.46j}',
          ),
          Step(
            'קוראים את האות. ה-DC הוא חצי מהערך ב-0:',
            r'x(t)\approx\tfrac12+0.75\cos(2\pi t-1.57)+0.56\cos(6\pi t+0.46)',
          ),
        ]),
        Shot('l16_band', 'הרצאה 16, עמוד 2'),
        P('זה בדיוק מה שיצא בפרק הקודם עם הזהויות, והפעם בלי אף זהות.'),
      ], mark: Mark.example),
      LessonCard('2025 מועד א, שאלה 1ג', [
        P(
          r'$x(t)=\sin\big(\pi t+\frac\pi4\big)\cos\big(\frac\pi4t-\frac\pi2\big)$ עם $N=24$ דגימות בקטע $[0,L]$. מהו ה-$L$ הגדול ביותר שאין בו זליגה?',
        ),
        Steps([
          Step(r'התדרים הם $\frac38$ ו-$\frac58$. המחזור הוא 8, ולכן $L=8m$.'),
          Step('תנאי נייקוויסט:', r'2\cdot\tfrac58\cdot L<24\ \Rightarrow\ L<19.2'),
          Step(r'הכפולה הגדולה ביותר של 8 מתחת ל-19.2 היא $L=16$.'),
        ]),
        P(
          r'$L=24$ מפתה, כי גם שם $fL$ שלם. אבל $\frac58\cdot24=15>12$, והתדר הגבוה מתקפל לתוך $k=9$, בדיוק על התדר השני.',
        ),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'nl-l',
        r'באות יש תדרים של 2 Hz ו-3 Hz. איזה $L$ **לא** מתאים?',
        options: ['1.5', '1', '2', '5'],
        answer: 0,
        why: r'$3\cdot1.5=4.5$ לא שלם. המחזור הוא 1, ולכן צריך $L$ שלם.',
      ),
      Question(
        'nl-minn',
        r'באות יש תדרים של 2 Hz ו-3 Hz, ודוגמים אותו בקטע $[0,4]$. מהו ה-$N$ הקטן ביותר?',
        options: ['25', '24', '17', '13'],
        answer: 0,
        why: r'$N>2f_{\max}L=2\cdot3\cdot4=24$, ולכן 25.',
        traps: {1: 'צריך גדול ממש.', 2: 'חישבת עם התדר הנמוך. קובע התדר הגבוה.'},
      ),
      Question(
        'nl-maxl',
        r'התדרים הם $\frac12\ \mathrm{Hz}$ ו-$\frac34\ \mathrm{Hz}$, ויש 40 דגימות. מהו ה-$L$ הגדול ביותר בלי זליגה ובלי קיפול?',
        options: ['24', '26', '28', '40'],
        answer: 0,
        why: r'$\gcd=\frac14$, ולכן $L$ הוא כפולה של 4. נייקוויסט: $L<\frac{40}{1.5}\approx26.7$. הכפולה הגדולה היא 24.',
        traps: {1: r'$\frac34\cdot26$ לא שלם.', 2: r'$2\cdot\frac34\cdot28=42>40$.'},
      ),
      Question(
        'nl-step',
        'רוצים ציר תדר בקפיצות של 0.1 Hz. מה בוחרים?',
        options: [r'$L=10$', r'$N=10$', r'$L=0.1$', r'$N=100$'],
        answer: 0,
        why: r'הקפיצה היא $\frac1L$, ולכן $L=10$ שניות.',
        traps: {1: r'$N$ קובע איפה הציר נגמר, לא את הקפיצה.'},
      ),
      Question(
        'nl-band',
        'איזה אות מוגבל פס?',
        options: [r'$\cos^5(\pi t)$', 'גל ריבועי', 'שן מסור', r'$|\cos(\pi t)|$'],
        answer: 0,
        why: 'חזקה של קוסינוס נפתחת למספר סופי של גלים. בשאר יש קפיצה או שבירה, והטור אינסופי.',
      ),
      Question(
        'nl-double',
        r'מכפילים את $L$ פי 2 ומשאירים את $N$. מה קורה לציר התדר?',
        options: [
          'צפוף פי 2, ונגמר בחצי מהתדר',
          'צפוף פי 2, ונגמר באותו תדר',
          'דליל פי 2, ונגמר בתדר כפול',
          'לא משתנה',
        ],
        answer: 0,
        why: r'הקפיצה היא $\frac1L$ והסוף הוא $\frac N{2L}$. שניהם קטנים פי 2.',
        traps: {1: r'בשביל זה צריך להכפיל גם את $N$.'},
      ),
    ],
    summary: r'$L$ הוא כפולה שלמה של המחזור, ו-$N$ גדול מ-$2f_{\max}L$. $L$ קובע את צפיפות הציר, ו-$N$ את האורך שלו.',
    formulas: [r'L=mT', r'2f_{\max}L<N', r'\Delta f=\frac1L\qquad f_{end}=\frac N{2L}'],
  ),
  Lesson(
    47,
    'מהי זליגה',
    Weight.must,
    'הרצאות 17–18',
    goal: 'לזהות זליגה ספקטרלית, ולדעת מראש אם היא תקרה.',
    exams: ['2026 מועד ב, שאלה 1'],
    cover: Sig([0.32, 0.42, 1.83, 0.58, 0.25, 0.16, 0.12, 0.1]),
    cards: [
      LessonCard('כשהתדר לא על הציר', [
        P(
          r'$x(t)=2\cos(3\pi t)$ הוא גל של 1.5 Hz בגובה 2. דוגמים אותו ב-50 נקודות, ומזיזים את אורך הקטע:',
        ),
        leakGraph,
        P(r'רק ב-$L=2$ וב-$L=4$ מקבלים את מה שציפינו לו. האות הוא תמיד אותו אות.'),
      ]),
      LessonCard('זליגה ספקטרלית', [
        P(
          r'כש-$fL$ לא שלם, התדר $f$ לא נמצא על הציר $0,\frac1L,\frac2L,\dots$. אין לו מקום משלו, והוא מתפזר בין השכנים.',
        ),
        P(
          'זו **זליגה ספקטרלית** (spectral leakage): בספקטרום מופיעים תדרים שלא נמצאים באות המקורי.',
        ),
        Shot(
          'l18_leak',
          'הרצאה 18, עמוד 1',
          caption: 'האפור במחברת: הדגימות סביב הדגימה הגבוהה הן הזליגה',
        ),
      ], mark: Mark.definition),
      LessonCard('לקרוא את המספרים', [
        P(
          r'$2\cos(3\pi t)$ בקטע $[0,1.5]$ עם $N=50$. הדגימות הן $x[n]=2\cos(0.09\pi n)$, במרווח $0.03$ שניות. כאן $fL=2.25$, והציר בקפיצות של $\frac23\ \mathrm{Hz}$:',
        ),
        Graph(
          [Trace(r'|\mathcal F_x(f)|', Role.input, _leak15, every: _twoThirds)],
          x: Ruler(0, 6, name: 'f'),
          y: Ruler(0, 2, step: 0.5),
        ),
        Grid([
          [r'$k$', 'תדר', 'גובה'],
          ['1', '0.67', '0.42'],
          ['2', '1.33', '1.83'],
          ['3', '2', '0.58'],
          ['4', '2.67', '0.25'],
        ]),
        P('השיא לא ב-1.5 אלא במקום הקרוב אליו, 1.33. והוא נמוך מ-2, כי חלק מהגובה זלג.'),
        P(r'**תיקון למחברת:** בהרצאה 17 כתוב $0\le n\le25$. הטווח הזה הוא של $k$, לא של $n$.'),
      ], mark: Mark.example),
      LessonCard('כשהתדר בדיוק באמצע', [
        P(r'אותו גל בקטע $[0,3]$: $fL=4.5$, באמצע בין שני מקומות.'),
        Graph(
          [Trace(r'|\mathcal F_x(f)|', Role.input, _leak3, every: _third)],
          x: Ruler(0, 5, step: 0.5, name: 'f'),
          y: Ruler(0, 2, step: 0.5),
        ),
        P(
          'שני שיאים כמעט שווים, 1.21 ב-1.33 Hz ו-1.33 ב-1.67 Hz. אף אחד מהם לא מתקרב ל-2. זה המקרה הגרוע ביותר.',
        ),
      ], mark: Mark.example),
      LessonCard('הפאזה קופצת בשיא', [
        P(r'ספקטרום הפאזה של אותו גל עם $L=1.5$:'),
        Graph(
          [Trace(r'\mathrm{Arg}\,\mathcal F_x(f)', Role.input, _leak15Arg, every: _twoThirds)],
          x: Ruler(0, 6, name: 'f'),
          y: _phase,
        ),
        P(
          r'הפאזה של הגל היא 0, אבל בשיא היא 0.71, ומיד אחריו $-2.16$. קפיצה של 2.87, כמעט $\pi$. הסיבה בשיעור הבא.',
        ),
        P('מסקנה: כשיש זליגה אי אפשר לקרוא את הפאזה מהגרף.'),
      ]),
      LessonCard('בודקים כל תדר לחוד', [
        P(r'באות עם כמה גלים, מכפילים כל תדר ב-$L$:'),
        Grid(
          [
            [r'$fL$', 'מה רואים'],
            ['שלם', 'קו אחד נקי, בגובה המדויק'],
            ['לא שלם', 'גבעה נמוכה יותר, עם שכנים'],
          ],
          flex: [1, 3],
        ),
        P('לכן באותו גרף יכול להיות תדר אחד נקי ותדר אחד שזולג. זו בדיוק השאלה מ-2026.'),
      ], mark: Mark.tip),
    ],
    questions: [
      Question(
        'leak-when',
        r'גל של 2.5 Hz. באיזה קטע אין זליגה?',
        options: [r'$[0,2]$', r'$[0,1]$', r'$[0,1.5]$', r'$[0,3]$'],
        answer: 0,
        why: r'$fL=2.5\cdot2=5$ שלם. בשאר יוצא 2.5, 3.75 ו-7.5.',
      ),
      Question(
        'leak-peak',
        r'גל של 1.7 Hz נדגם בקטע $[0,2]$. באיזה תדר יופיע השיא?',
        options: ['1.5 Hz', '1.7 Hz', '2 Hz', '3 Hz'],
        answer: 0,
        why: r'$fL=3.4$. המקום הקרוב הוא $k=3$, ולכן $\frac32=1.5\ \mathrm{Hz}$.',
        traps: {1: r'1.7 לא נמצא על הציר, שיש בו רק כפולות של $\frac12$.', 3: r'זה $k$, לא התדר.'},
      ),
      Question(
        'leak-n',
        r'גל של 1.5 Hz נדגם בקטע $[0,1.5]$. מגדילים את $N$ מ-50 ל-500. מה קורה לזליגה?',
        options: ['נשארת כמעט אותו דבר', 'נעלמת', 'קטנה פי 10', 'השיא עובר ל-1.5 Hz'],
        answer: 0,
        why: r'$fL=2.25$ לא תלוי ב-$N$. יותר דגימות רק מאריכות את הציר.',
        traps: {1: r'זליגה תלויה ב-$L$ ולא ב-$N$.'},
      ),
      Question(
        'leak-two',
        r'$x(t)=2\cos(2.4\pi t)+\cos(6\pi t)$ נדגם בקטע $[0,2.5]$. מה זולג?',
        options: ['רק הגל של 3 Hz', 'רק הגל של 1.2 Hz', 'שניהם', 'אף אחד'],
        answer: 0,
        why: r'$1.2\cdot2.5=3$ שלם, ו-$3\cdot2.5=7.5$ לא שלם.',
      ),
      Question(
        'leak-axis',
        r'דוגמים בקטע $[0,4]$. איזה תדר **לא** נמצא על ציר הספקטרום?',
        options: ['1.3 Hz', '0.25 Hz', '1.5 Hz', '2.75 Hz'],
        answer: 0,
        why: r'על הציר יש רק כפולות של $\frac14\ \mathrm{Hz}$.',
      ),
      Question(
        'leak-what',
        'מהי זליגה ספקטרלית?',
        options: [
          'בספקטרום מופיעים תדרים שלא נמצאים באות',
          'תדר גבוה מתחזה לתדר נמוך',
          'הסכום החלקי עובר את הגובה ליד קפיצה',
          'חלק מהדגימות הולכות לאיבוד',
        ],
        answer: 0,
        why: r'היא קורית כש-$L$ הוא לא מספר שלם של מחזורים.',
        traps: {1: 'זה aliasing, והוא קשור לקצב הדגימה.', 2: 'זו תופעת גיבס.'},
      ),
    ],
    summary: r'כש-$fL$ לא שלם, הגל לא יושב על אף מקום בציר. הוא מתפזר סביב המקום הקרוב ביותר, והשיא נמוך מהאמפליטודה.',
    formulas: [
      r'fL\in\mathbb N\ \Rightarrow\ \text{no leakage}',
      r'k_0=\lfloor fL\rfloor\ \text{or}\ \lceil fL\rceil',
    ],
  ),
  Lesson(
    48,
    'למה זליגה קורית',
    Weight.must,
    'הרצאות 17–18',
    goal: 'להסביר זליגה בשתי דרכים: דרך התפר בזמן, ודרך הנוסחה בתדר.',
    cover: Sig([2, 0.3, -1.6, -1.1, 1, 2, 0.3, -1.6, -1.1, 1, 2, 0.3]),
    cards: [
      LessonCard('התפר', [
        P(
          r'ה-DFT לא רואה את מה שמחוץ ל-$[0,L]$. מבחינתו הקטע חוזר על עצמו לנצח. מזיזים את $L$ ומסתכלים על התפרים:',
        ),
        Graph(
          [
            Trace('x(t)', Role.input, _original, faint: true),
            Trace('x_L(t)', Role.output, _repeated),
          ],
          x: Ruler(0, 4, step: 0.5, name: 't'),
          y: Ruler(-2, 2),
          knobs: [Knob('L', 1, 3, 1.5, step: 0.25)],
          say: _repeatedSay,
        ),
        P(r'$x_L$ היא ההמשכה המחזורית. כש-$L$ הוא מספר שלם של מחזורים, היא בדיוק האות המקורי.'),
      ]),
      LessonCard('מקפיצה לתדרים מיותרים', [
        Shot('l18_smooth', 'הרצאה 18, עמוד 2', caption: 'הסוף מתחבר להתחלה'),
        Shot('l18_jump', 'הרצאה 18, עמוד 2', caption: 'הסוף לא מתחבר, ונוצרות קפיצות'),
        P(
          'כדי לבנות קפיצה צריך אינסוף גלים, כמו בגל הריבועי. לכן בספקטרום של ההמשכה המחזורית מופיעים תדרים שלא היו באות.',
        ),
        P(r'הציר נגמר ב-$\frac N{2L}$, אז רואים רק חלק מהם. אבל לכל $N$ יהיו שם תדרים מיותרים.'),
      ]),
      LessonCard('למה מספיק קטע אחד', [
        P('דגמנו רק חתיכה של האות. איך אפשר לדעת ממנה את כל התדרים?'),
        P(
          r'כש-$L$ הוא כפולה של המחזור, החתיכה מכילה הכול: כשמשכפלים אותה מקבלים בדיוק את האות המקורי, ולכן אותו ספקטרום.',
        ),
        P(r'כש-$L$ לא כפולה, מקבלים את הספקטרום של אות אחר.'),
      ]),
      LessonCard('החישוב', [
        P(
          r'שוב $\mathcal F_x[k]=\frac a2\big(e^{\varphi j}A+e^{-\varphi j}B\big)$, והפעם $fL$ לא שלם:',
        ),
        Steps([
          Step(
            'טור הנדסי:',
            r'A=\sum_{n=0}^{N-1}e^{2\pi\frac{fL-k}Nnj}=\frac{1-e^{2\pi(fL-k)j}}{1-e^{2\pi\frac{fL-k}Nj}}',
          ),
          Step(
            'מוציאים חצי זווית מהמונה ומהמכנה:',
            r'A=e^{\pi(fL-k)(1-\frac1N)j}\cdot\frac{\sin(\pi(fL-k))}{\sin\frac{\pi(fL-k)}N}',
          ),
          Step(
            'ובאותה דרך:',
            r'B=e^{-\pi(fL+k)(1-\frac1N)j}\cdot\frac{\sin(\pi(fL+k))}{\sin\frac{\pi(fL+k)}N}',
          ),
          Step('אי-שוויון המשולש:', r'|\mathcal F_x[k]|\le\tfrac a2\big(|A|+|B|\big)'),
        ]),
        P(
          r'**תיקון למחברת:** בהרצאה 18, עמוד 1, חסר $\pi$ בתוך הסינוסים, וחסר מינוס בחזקה של $B$. בהרצאה 17 כתוב ליד $B$ גם $fL-k$ במקום $fL+k$.',
        ),
      ], mark: Mark.theorem),
      LessonCard('הפונקציה sinq', [
        P(r'שני הגדלים הם אותה פונקציה, $|A|=|\mathrm{sinq}_N(\pi(fL-k))|$:'),
        M(r'\mathrm{sinq}_N(t)=\frac{\sin t}{\sin\frac tN}'),
        sinqGraph,
        P(
          r'הגבעה באמצע נקראת **האונה הראשית**: מ-$-\pi$ עד $\pi$, בגובה $N$. ככל שמתרחקים ממנה הגבעות נעשות נמוכות יותר, עד אמצע הדרך לאונה הראשית הבאה. הקו שעובר מעל הפסגות שלהן נקרא **המעטפת**.',
        ),
        Shot('l17_sinq', 'הרצאה 17, עמוד 2'),
      ], mark: Mark.definition),
      LessonCard('איפה השיא', [
        P(
          r'ככל ש-$k$ קרוב ל-$fL$, הזווית $\pi(fL-k)$ קרובה ל-0, ו-$|A|$ קרוב ל-$N$. רחוק משם $|A|$ קטן.',
        ),
        P(r'לכן השיא ב-$k_0$, המספר השלם הקרוב ביותר ל-$fL$:'),
        M(r'k_0=\lfloor fL\rfloor\quad\text{or}\quad k_0=\lceil fL\rceil'),
        P(
          r'וזה מסביר גם את המקרה הנקי: כש-$fL$ שלם, כל שאר הזוויות הן כפולות של $\pi$, ושם $\mathrm{sinq}$ מתאפסת.',
        ),
      ], mark: Mark.theorem),
      LessonCard('ולמה הפאזה קופצת', [
        P(r'ליד השיא קובע $A$, והזווית שלו היא בערך $\pi(fL-k)$ (עבור $\varphi=0$ ו-$N$ גדול).'),
        Steps([
          Step(r'ב-$k=\lfloor fL\rfloor$ ההפרש $fL-k$ בין 0 ל-1, ולכן הזווית חיובית.'),
          Step(r'ב-$k+1$ ההפרש בין $-1$ ל-0, ולכן הזווית שלילית.'),
          Step(r'ההפרש ביניהן הוא $\pi\big(1-\frac1N\big)\approx\pi$.'),
        ]),
        P(r'למשל $fL=2.25$: בערך $\frac\pi4$ ב-$k=2$, ובערך $-\frac{3\pi}4$ ב-$k=3$.'),
      ]),
    ],
    questions: [
      Question(
        'why-seam',
        r'דוגמים קוסינוס בקטע שאינו מספר שלם של מחזורים. מה קורה בהמשכה המחזורית?',
        options: ['יש קפיצה בכל תפר', 'היא זהה לאות המקורי', 'היא מתאפסת בקצוות', 'התדר שלה כפול'],
        answer: 0,
        why: 'הסוף של הקטע לא מתחבר להתחלה. מהקפיצות באים התדרים המיותרים.',
      ),
      Question(
        'why-peak',
        r'$fL=4.3$. באיזה $k$ השיא?',
        options: ['4', '5', '4.3', '3'],
        answer: 0,
        why: r'המספר השלם הקרוב ביותר ל-4.3 הוא 4, ושם $|A|$ הכי גדול.',
        traps: {2: r'$k$ חייב להיות שלם. זו כל הבעיה.'},
      ),
      Question(
        'why-zero',
        r'$A=\sum_{n=0}^{N-1}e^{2\pi\frac{fL-k}Nnj}$ עם $fL=3$, $k=5$ ו-$N=20$. כמה זה $|A|$?',
        options: ['0', '20', '2', '1'],
        answer: 0,
        why: r'$fL-k=-2$ שלם, ולכן $\sin(\pi(fL-k))=0$, והמכנה לא 0.',
        traps: {1: r'זה הערך ב-$k=fL$.'},
      ),
      Question(
        'why-half',
        r'כמה זה $\mathrm{sinq}_3\big(\frac\pi2\big)=\frac{\sin\frac\pi2}{\sin\frac\pi6}$?',
        options: ['2', '3', r'$\frac12$', '1'],
        answer: 0,
        why: r'$\frac1{1/2}=2$. בחצי הדרך לאפס הראשון הפונקציה עוד קרובה לשיא, 3.',
      ),
      Question(
        'why-top',
        r'$L=2$ ו-$N=60$, ויש זליגה. מה התדר הגבוה ביותר שיכול להופיע בספקטרום?',
        options: ['15 Hz', '30 Hz', '60 Hz', 'אין גבול'],
        answer: 0,
        why: r'הציר נגמר ב-$\frac N{2L}=\frac{60}4=15\ \mathrm{Hz}$.',
        traps: {3: 'לקפיצה יש אינסוף תדרים, אבל ה-DFT מראה רק עד סוף הציר.'},
      ),
      Question(
        'why-phase',
        r'$fL=6.4$ והפאזה של הגל 0. בכמה בערך קופצת הפאזה בין $k=6$ ל-$k=7$?',
        options: [r'$\pi$', r'$2\pi$', r'$\frac\pi2$', r'$0.4$'],
        answer: 0,
        why: r'הזוויות הן בערך $0.4\pi$ ו-$-0.6\pi$, וההפרש הוא $\pi$.',
      ),
    ],
    summary: r'ה-DFT משכפל את הקטע. אם הסוף לא מתחבר להתחלה נוצרת קפיצה, והיא מביאה תדרים מיותרים. גובה כל תדר נקבע לפי המרחק שלו מ-$fL$.',
    formulas: [
      r'\mathrm{sinq}_N(t)=\frac{\sin t}{\sin\frac tN}',
      r'|A|=|\mathrm{sinq}_N(\pi(fL-k))|',
      r'f_{end}=\frac N{2L}',
    ],
  ),
  Lesson(
    49,
    'איזה גרף נכון',
    Weight.must,
    'הרצאה 18, מבחן 2026 ב',
    goal: 'לבחור את ספקטרום האמפליטודה הנכון מתוך ארבעה, ולנמק.',
    exams: ['2026 מועד ב, שאלה 1'],
    cover: Sig([0, 0, 2, 0, 0, 1, 0, 0]),
    cards: [
      LessonCard('השאלה', [
        M(r'x(t)=4\cos^2(1.2\pi t)+2\cos^2(3\pi t)-3'),
        P(r'דוגמים 100 נקודות בקטע $[0,4]$. איזה ציור הוא ספקטרום האמפליטודה?'),
        Shot('x26b_four', 'מבחן 2026 מועד ב, שאלה 1ג'),
        P('לפני שמסתכלים על הציורים, מחשבים מה צריך לראות.'),
      ], mark: Mark.exam),
      LessonCard('שלב ראשון: תדרים ואמפליטודות', [
        Steps([
          Step(
            r'לפי $\cos^2\theta=\frac12+\frac12\cos2\theta$, הראשון:',
            r'4\cos^2(1.2\pi t)=2+2\cos(2.4\pi t)',
          ),
          Step('והשני:', r'2\cos^2(3\pi t)=1+\cos(6\pi t)'),
          Step('מחברים, והקבועים מתבטלים:', r'x(t)=2\cos(2\pi\cdot1.2t)+\cos(2\pi\cdot3t)'),
        ]),
        P('גל בגובה 2 ב-1.2 Hz, גל בגובה 1 ב-3 Hz, ו-DC אפס.'),
      ]),
      LessonCard('שלב שני: מי זולג', [
        P(r'כופלים כל תדר ב-$L$:'),
        Grid([
          ['תדר', r'$L=4$', r'$L=10$'],
          ['1.2', '4.8, זולג', '12, נקי'],
          ['3', '12, נקי', '30, נקי'],
        ]),
        P(
          r'**$L=4$:** מחפשים גבעה סביב 1.2, קצת מתחת ל-2, ולידה קו נקי בגובה 1. זה **ציור (iii)**.',
        ),
        P('ב-(i) גם הגל השני זולג. ב-(ii) וב-(iv) הגל הגבוה הוא זה שמימין.'),
      ], mark: Mark.solution),
      LessonCard('ואותו אות עם L=10', [
        Shot('x26b_ten', 'מבחן 2026 מועד ב, שאלה 1ד'),
        P('כאן שני התדרים נקיים. מחפשים קו בגובה 2 ב-1.2 Hz, וקו בגובה 1 מימינו: **ציור (iv)**.'),
        P('ב-(ii) הגובה נכון בקו הראשון, אבל השני מפוצל לשניים. זה סימן לזליגה.'),
      ], mark: Mark.solution),
      LessonCard('לראות את זה זז', [
        P('הספקטרום של האות מהמבחן, מחושב מהדגימות:'),
        Graph(
          [Trace(r'|\mathcal F_x(f)|', Role.input, exam26Amp, every: _byPeriods)],
          x: Ruler(0, 5, step: 0.5, name: 'f'),
          y: Ruler(0, 2, step: 0.25),
          knobs: [Knob('L', 2, 10, 4, step: 0.5)],
          say: _exam26Say,
        ),
        P(r'מצאו $L$ שבו הגל של 1.2 נקי והגל של 3 זולג.'),
      ]),
      LessonCard('הציורים לא תואמים לנוסחה', [
        P('בכל שמונת הציורים הקו השני נמצא ב-3.5 Hz ולא ב-3 Hz. כנראה הם צוירו עבור נוסחה אחרת.'),
        P(
          r'זה לא משנה את הבחירה: גם $3.5\cdot4=14$ וגם $3.5\cdot10=35$ שלמים. אבל במבחן כדאי לציין את זה במשפט ולהמשיך.',
        ),
      ], mark: Mark.fix),
      LessonCard('ארבעה דברים שבודקים בציור', [
        P(r'**סוף הציר:** $\frac N{2L}$. עבור $L=4$ זה 12.5, ועבור $L=10$ זה 5. כך בציורים.'),
        P(r'**נקי או זולג:** לפי $fL$, לכל תדר לחוד.'),
        P('**גבהים:** קו נקי בגובה המדויק. גבעה נמוכה ממנו.'),
        P('**תדר 0:** פעמיים ה-DC. כאן 0.'),
        P(r'בנימוק כותבים את המכפלות $fL$. זה כל ההסבר שצריך.'),
      ], mark: Mark.tip),
    ],
    questions: [
      Question(
        'pick-five',
        r'$x(t)=2\cos(2.4\pi t)+\cos(6\pi t)$ נדגם ב-100 נקודות בקטע $[0,5]$. מה רואים בספקטרום האמפליטודה?',
        options: [
          'שני קווים נקיים',
          'גבעה ב-1.2 וקו נקי ב-3',
          'קו נקי ב-1.2 וגבעה ב-3',
          'שתי גבעות',
        ],
        answer: 0,
        why: r'$1.2\cdot5=6$ ו-$3\cdot5=15$. שניהם שלמים.',
      ),
      Question(
        'pick-three',
        r'$x(t)=\cos(3\pi t)+2\cos(4\pi t)$ נדגם בקטע $[0,3]$ עם 100 דגימות. מה רואים?',
        options: [
          'גבעה סביב 1.5 וקו נקי ב-2',
          'קו נקי ב-1.5 וגבעה סביב 2',
          'שני קווים נקיים',
          'שתי גבעות',
        ],
        answer: 0,
        why: r'התדרים הם 1.5 ו-2. $1.5\cdot3=4.5$ לא שלם, $2\cdot3=6$ שלם.',
      ),
      Question(
        'pick-end',
        'ספקטרום של 100 דגימות נגמר ב-5 Hz. מה אורך הקטע?',
        options: [r'$L=10$', r'$L=20$', r'$L=5$', r'$L=4$'],
        answer: 0,
        why: r'$\frac N{2L}=\frac{100}{2L}=5$, ולכן $L=10$.',
        traps: {1: r'שכחת את ה-2 במכנה.'},
      ),
      Question(
        'pick-height',
        r'גל $2\cos(2.4\pi t)$ נדגם בקטע $[0,4]$ עם $N=100$, ולכן $fL=4.8$. מה גובה השיא?',
        options: ['קצת פחות מ-2', 'בדיוק 2', 'קצת יותר מ-2', '1'],
        answer: 0,
        why: r'חלק מהגובה זולג לשכנים. החישוב נותן בערך 1.87, ב-$k=5$.',
      ),
      Question(
        'pick-zero',
        r'האות $4\cos^2(1.2\pi t)+2\cos^2(3\pi t)-3$ נדגם בקטע $[0,10]$ עם $N=100$. מה הגובה בתדר 0?',
        options: ['0', r'$-3$', '3', '6'],
        answer: 0,
        why: r'כל $\cos^2$ תורם חצי מהמקדם שלו: $2+1-3=0$.',
        traps: {1: r'ה-$-3$ מתקזז עם ה-DC של שני הריבועים.'},
      ),
      Question(
        'pick-l',
        r'זה הספקטרום של $\cos(2\pi t)+2\cos(5\pi t)$ עם $N=60$. מהו $L$?',
        given: [
          Graph(
            [Trace(r'|\mathcal F_x(f)|', Role.input, _mysteryAmp, every: _third)],
            x: Ruler(0, 5, step: 0.5, name: 'f'),
            y: Ruler(0, 2, step: 0.5),
          ),
        ],
        options: ['3', '2', '4', '1.5'],
        answer: 0,
        why: r'הגל של 1 Hz נקי והגל של 2.5 Hz זולג. $1\cdot L$ שלם ו-$2.5L$ לא, ולכן $L=3$. גם הקפיצות על הציר הן $\frac13$.',
        traps: {1: 'אז שני הגלים היו נקיים.', 3: 'אז גם הגל של 1 Hz היה זולג.'},
      ),
    ],
    summary: r'מפרקים לגלים, כופלים כל תדר ב-$L$, ומחליטים לכל אחד: שלם הוא קו נקי בגובה מדויק, לא שלם הוא גבעה נמוכה יותר.',
    formulas: [r'\cos^2\theta=\tfrac12+\tfrac12\cos2\theta', r'f_{end}=\frac N{2L}'],
  ),
  Lesson(
    50,
    'למנוע זליגה',
    Weight.useful,
    'הרצאה 18',
    goal: 'להכיר שלוש דרכים להקטין זליגה: אורך קרוב לכפולה, קטע ארוך וחלון.',
    cover: Sig([0.08, 0.2, 0.5, 0.8, 1, 0.8, 0.5, 0.2, 0.08]),
    cards: [
      LessonCard('אי אפשר למנוע לגמרי', [
        P(
          r'באות אמיתי לא יודעים מראש את התדרים, ולכן לא יודעים איזה $L$ יתאים. כל תדר שלא נמצא על הציר חייב להתפזר לאן שהוא.',
        ),
        P('אבל אפשר לשלוט בזליגה, כך שרוב הגובה יישאר ליד התדר האמיתי. יש לזה שלוש שיטות.'),
        P(r'בכל הדוגמאות: $x(t)=2\cos(3\pi t)$, גל של 1.5 Hz בגובה 2.'),
      ]),
      LessonCard('שיטה 1: L קרוב לכפולה', [
        P(r'בוחרים $L$ כך שהקפיצה בתפר תהיה קטנה. למשל $L=3.9$ במקום 4, עם $N=70$:'),
        Graph(
          [Trace(r'|\mathcal F_x(f)|', Role.input, _near, every: _perNear)],
          x: Ruler(0, 5, step: 0.5, name: 'f'),
          y: Ruler(0, 2, step: 0.5),
        ),
        P(
          r'$fL=5.85$, קרוב מאוד ל-6. השיא 1.92 בתדר 1.54, והשכנים בסביבות $\frac14$ עד $\frac13$.',
        ),
        Shot('l18_near', 'הרצאה 18, עמוד 3'),
      ], mark: Mark.example),
      LessonCard('שיטה 2: L גדול', [
        P(
          r'קטע ארוך נותן ציר צפוף, בקפיצות של $\frac1L$. הזליגה עדיין שם, אבל היא צמודה לתדר האמיתי. $L=21$, $N=200$:',
        ),
        Graph(
          [Trace(r'|\mathcal F_x(f)|', Role.input, _far, every: _perFar)],
          x: Ruler(1.2, 1.8, step: 0.1, name: 'f'),
          y: Ruler(0, 2, step: 0.5),
        ),
        P('הגרף מוגדל, רק התדרים שבין 1.2 ל-1.8 Hz.'),
        P(
          r'$fL=31.5$, המקרה הגרוע ביותר. ובכל זאת שני השיאים הם ב-1.48 וב-1.52 Hz, וקל לזהות שהתדר הוא 1.5.',
        ),
      ], mark: Mark.example),
      LessonCard('גובה השיאים בשיטה 2', [
        Shot('l18_long', 'הרצאה 18, עמוד 3'),
        P('במחברת הגובה הוא בערך 1. החישוב נותן בערך 1.27 לכל אחד משני השיאים.'),
        P(
          r'זה גם מתאים לנוסחה: $\frac a2|A|\cdot\frac2N$ עם $fL-k=\frac12$ נותן $\frac{2}{\pi/2}\approx1.27$.',
        ),
      ], mark: Mark.fix),
      LessonCard('שיטה 3: חלון המינג', [
        P(r'לפני ה-DFT כופלים את הדגימות באות שמנמיך את הקצוות:'),
        M(r'w[n]=0.54-0.46\cos\Big(\frac{2\pi n}{N-1}\Big)'),
        hammingGraph,
        P('בקצוות החלון הוא 0.08, ובאמצע 1. המכפלה מתחילה ונגמרת כמעט ב-0.'),
        P(r'השיטה נקראת **windowing**, והאות $w$ הוא חלון המינג (Hamming).'),
      ], mark: Mark.definition),
      LessonCard('מה החלון עושה לספקטרום', [
        P(r'אותו גל, 100 דגימות, עם חלון ובלי:'),
        Graph(
          [
            Trace(r'x', Role.input, _plain, every: _byPeriods, faint: true),
            Trace(r'w\cdot x', Role.output, _hammed, every: _byPeriods),
          ],
          x: Ruler(0, 5, step: 0.5, name: 'f'),
          y: Ruler(0, 2, step: 0.5),
          knobs: [Knob('L', 1.5, 4, 2.25, step: 0.25)],
          say: _hammedSay,
        ),
        P('המחיר: השיא נמוך יותר, בערך חצי, והוא תמיד רחב. גם באות נקי לגמרי.'),
      ]),
      LessonCard('הדוגמה מההרצאה', [
        P(r'$L=2$, $N=100$, עם חלון המינג. $fL=3$ שלם, ובכל זאת מופיעים שלושה קווים:'),
        Shot('l18_hamming', 'הרצאה 18, עמוד 4'),
        P(
          r'הגבהים המחושבים הם 0.46, 1.07, 0.46. השיא הוא בערך $0.54a$ והשכנים בערך $0.23a$, עם $a=2$.',
        ),
        P(
          '**למה זה עוזר:** בקצוות החלון קטן, ולכן בהמשכה המחזורית הקפיצות קטנות. במרכז הוא 1, ולכן התדרים העיקריים כמעט לא נפגעים.',
        ),
      ], mark: Mark.example),
    ],
    questions: [
      Question(
        'win-edge',
        r'$w[n]=0.54-0.46\cos\big(\frac{2\pi n}{N-1}\big)$. כמה זה $w[0]$?',
        options: ['0.08', '0', '1', '0.54'],
        answer: 0,
        why: r'$0.54-0.46=0.08$. קטן, אבל לא אפס.',
        traps: {2: r'זה הערך באמצע, שם הקוסינוס הוא $-1$.'},
      ),
      Question(
        'win-middle',
        r'חלון המינג עם $N=101$: $w[n]=0.54-0.46\cos\big(\frac{2\pi n}{100}\big)$. כמה זה $w[50]$?',
        options: ['1', '0.54', '0.08', '0.46'],
        answer: 0,
        why: r'$\cos\pi=-1$, ולכן $0.54+0.46=1$.',
      ),
      Question(
        'win-reason',
        'למה חלון המינג מקטין זליגה?',
        options: [
          'הוא מקטין את הקפיצה בתפר של ההמשכה המחזורית',
          'הוא מעלה את קצב הדגימה',
          'הוא מוסיף דגימות לקטע',
          r'הוא הופך את $fL$ למספר שלם',
        ],
        answer: 0,
        why: 'הקצוות מוכפלים ב-0.08, ולכן הסוף וההתחלה כמעט נפגשים.',
      ),
      Question(
        'win-cost',
        r'$fL$ שלם, ומפעילים חלון המינג. מה קורה לקו הנקי?',
        options: [
          'הוא מתרחב לשלושה קווים והשיא יורד',
          'הוא לא משתנה',
          'הוא זז לתדר אחר',
          'הוא נעלם',
        ],
        answer: 0,
        why: 'החלון תמיד מרחיב את השיא. הוא משתלם רק כשיש זליגה.',
      ),
      Question(
        'win-long',
        r'גל של 1.5 Hz נדגם בקטע $[0,21]$. למה קל לזהות את התדר למרות הזליגה?',
        options: [
          r'הקפיצה בציר היא רק $\frac1{21}\ \mathrm{Hz}$',
          r'$fL$ הוא מספר שלם',
          'אין קפיצה בתפר',
          'הגובה בשיא הוא בדיוק האמפליטודה',
        ],
        answer: 0,
        why: r'$fL=31.5$, ולכן יש זליגה. אבל התדרים השכנים קרובים מאוד זה לזה.',
      ),
      Question(
        'win-near',
        r'גל של 1.5 Hz. באיזה $L$ הקפיצה בתפר הכי קטנה?',
        options: ['3.9', '3', '3.6', '1'],
        answer: 0,
        why: r'המחזור הוא $\frac23$. הכי קרוב לכפולה הוא 3.9, ליד 4. ב-3 וב-1 נוסף חצי מחזור, וזו הקפיצה הגדולה ביותר.',
      ),
    ],
    summary: 'זליגה אי אפשר למנוע, אפשר להקטין: אורך קרוב לכפולה של המחזור, קטע ארוך, או חלון שמנמיך את הקצוות.',
    formulas: [r'w[n]=0.54-0.46\cos\Big(\frac{2\pi n}{N-1}\Big)', r'\Delta f=\frac1L'],
  ),
]);
