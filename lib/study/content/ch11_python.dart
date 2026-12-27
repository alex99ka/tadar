import 'dart:math';

import '../dsp.dart';
import '../model.dart';

const _x = Sig([1, 2, 0, -1], -2);

double _decay(double t, List<double> _) => exp(-t) * cos(2 * pi * t);
double _one(double t, List<double> _) => sin(t);
double _two(double t, List<double> _) => sin(2 * t);

double _ratio(double t) => t == 0 ? 1 : sin(t) / t;
double _size(double t, List<double> _) => _ratio(t).abs();
double _angle(double t, List<double> _) => arg(_ratio(t) * cos(t), _ratio(t) * sin(t));

/// |F[k]| of a pulse train against f = k/N.
double _train(double f, List<double> k) =>
    sin(pi * f).abs() < 1e-9 ? k[0] : (sin(pi * f * k[0]) / sin(pi * f)).abs();
double _trainArg(double f, List<double> k) => phase(fourier(Sig(List.filled(k[0].round(), 1)), f));
double _bins(List<double> k) => 1 / k[1];
String _trainSay(List<double> k) {
  final m = k[0].round(), n = k[1].round();
  return '\$M=$m,\\;N=$n\$: גובה $m, ומתאפס לראשונה ב-\$k=${short(n / m)}\$.';
}

const ch11 = Chapter('יא', 'Python', [
  Lesson(
    66,
    'אותות וקונבולוציה בקוד',
    Weight.background,
    'מטלות 1–3',
    goal: 'לייצג אות ב-Python, ולכתוב את הפעולות של הקורס בשורות ספורות.',
    cover: _x,
    cards: [
      LessonCard('מספרים מרוכבים', [
        P(
          r'הקוד הופיע רק במטלות, ולא באף אחד מחמשת מבחני העבר. שווה לקרוא אותו כחזרה: כל פונקציה היא הגדרה מהקורס.',
        ),
        Code(
          r'''
import numpy as np
z = -3 + 4j
print(np.real(z), np.imag(z))
print(np.conj(z), np.abs(z))
print(np.angle(z))
print(np.rad2deg(np.angle(z)))''',
          out: r'''
-3.0 4.0
(-3-4j) 5.0
2.214297435588181
126.86989764584402''',
        ),
        P(
          r'המספר $j$ נכתב תמיד דבוק לספרה: $\texttt{-2+1j}$. הכתיב $\texttt{-2+j}$ הוא שגיאה, כי Python מחפש משתנה בשם j.',
        ),
        P(r'$\texttt{np.angle}$ היא ה-$\mathrm{Arg}$ שלנו, ברדיאנים.'),
      ], mark: Mark.exercise),
      LessonCard('רשימה היא לא מערך', [
        Code(
          r'''
L = [-3+4j, 1+1j]
R = [2-3j, 2j]
print(L + R)
print(np.array(L) + np.array(R))''',
          out: r'''
[(-3+4j), (1+1j), (2-3j), 2j]
[-1.+1.j  1.+3.j]''',
        ),
        P(
          'סכום של רשימות **משרשר** אותן. סכום של מערכים מחבר איבר מול איבר, וזה מה שרוצים מאותות.',
        ),
        P(r'גם כפל, חיסור וחילוק עובדים רק על מערכים. לכן מתחילים ב-$\texttt{np.array}$.'),
      ], mark: Mark.exercise),
      LessonCard('מכפלה פנימית', [
        P(r'שאלה 14 במטלה 1: פונקציה שמקבלת שני וקטורים ומחזירה $\sum_k u_k\overline{v_k}$.'),
        Code(r'''
def Cdot(u, v):
    u = np.array(u)
    return np.sum(u * np.conj(v))

print(Cdot([1, 1j], [1, 1j]))''', out: '(2+0j)'),
        P(r'מכפלה איבר מול איבר, ואז סכום. בלי $\texttt{conj}$ היה יוצא כאן 0.'),
      ], mark: Mark.exercise),
      LessonCard('איך שומרים אות', [
        P(
          r'במטלה 2 אות הוא זוג: רשימת הערכים, והמקום של הראשון. למשל $\texttt{x=([1,2,0,-1],-2)}$ הוא',
        ),
        Stems([StemRow('x', _x, Role.input)]),
        Code(r'''
def ComputeSignal(x, n):
    val, a = x
    if a <= n < a + len(val):
        return val[n - a]
    return 0

x = ([1, 2, 0, -1], -2)
print(ComputeSignal(x, 1))
print(ComputeSignal(x, -5))''', out: '-1\n0'),
        P(
          r'בלי הבדיקה, $\texttt{n=-3}$ היה נותן $\texttt{val[-1]}$. ב-Python זה **האיבר האחרון**, ולא שגיאה.',
        ),
      ], mark: Mark.exercise),
      LessonCard('לצייר אות', [
        P(
          r'כדי לצייר את האות מ-$\texttt{-N}$ עד $\texttt{N}$ מחשבים כל דגימה, ומציירים עם $\texttt{stem}$:',
        ),
        Code(r'''
import matplotlib.pyplot as plt

def DisplaySignal(x, N):
    n = np.arange(-N, N + 1)
    val = [ComputeSignal(x, i) for i in n]
    plt.stem(n, val)'''),
        P(
          r'$\texttt{stem}$ מציירת עמודות עם עיגול, כמו במחברת. $\texttt{plot}$ הייתה מחברת את הדגימות בקו.',
        ),
      ], mark: Mark.exercise),
      LessonCard('שיקוף, כפל וסכום', [
        Code(r'''
def FlipSignal(x):
    val, a = x
    b = a + len(val) - 1
    return (np.flip(val), -b)

def ScaleSignal(c, x):
    return (c * np.array(x[0]), x[1])

def AddSignals(x1, x2):
    a = min(x1[1], x2[1])
    b = max(x1[1] + len(x1[0]),
            x2[1] + len(x2[0]))
    val = [ComputeSignal(x1, n) +
           ComputeSignal(x2, n)
           for n in range(a, b)]
    return (np.array(val), a)

print(FlipSignal(x))''', out: '(array([-1,  0,  2,  1]), -1)'),
        P('בשיקוף, הסוף הופך להתחלה: אות שנגמר ב-1 מתחיל אחרי השיקוף ב-1 עם מינוס.'),
      ], mark: Mark.exercise),
      LessonCard('קונבולוציה', [
        Code(r'''
def ConvolveSignals(x, y):
    val = np.convolve(x[0], y[0])
    return (val, x[1] + y[1])

y = ([2, 1, 1], 3)
print(ConvolveSignals(x, y))''', out: '(array([ 2,  5,  3,  0, -1, -1]), 1)'),
        P('הערכים הם הכפל הארוך משיעור 19, וההתחלות מתחברות.'),
        P(r'ומתאם צולב? הופכים ומצמידים את השני, ועושים קונבולוציה:'),
        Code(r'''
def CorrelateSignals(x, y):
    val, a = FlipSignal(y)
    return ConvolveSignals(
        x, (np.conj(val), a))'''),
      ], mark: Mark.exercise),
      LessonCard('להחזיר שני אותות', [
        P('פונקציה יכולה להחזיר כמה ערכים. כך מפרקים אות לחלק זוגי ולחלק אי-זוגי:'),
        Code(
          r'''
def Decompose2EvenOdd(x):
    half = ScaleSignal(0.5, x)
    flip = FlipSignal(half)
    minus = ScaleSignal(-1, flip)
    return (AddSignals(half, flip),
            AddSignals(half, minus))

even, odd = Decompose2EvenOdd(x)
print(even)
print(odd)''',
          out: r'''
(array([0.5, 0.5, 0. , 0.5, 0.5]), -2)
(array([ 0.5,  1.5,  0. , -1.5, -0.5]), -2)''',
        ),
        P(r'מי שצריך רק את הראשון כותב $\texttt{even, \_ = ...}$, והשני נזרק.'),
      ], mark: Mark.exercise),
      LessonCard('המחזור של כתמי השמש', [
        P(
          r'במערך $\texttt{w}$ יש מאה שנים של כתמי שמש, משיעור 27. מחפשים שיאים מקומיים באוטו-קורלציה, ומודדים את המרווח הממוצע:',
        ),
        Code(
          r'''
from scipy.signal import find_peaks

val, a = CorrelateSignals((w, 0), (w, 0))
peaks, _ = find_peaks(val)
gaps = np.diff(peaks)
print(gaps[9:])
print(np.mean(gaps))''',
          out: r'''
[10 12 10 17 10 11 11  8  9]
10.88888888888889''',
        ),
        P(
          r'$\texttt{np.diff}$ מחזירה הפרשים בין שכנים. מדפיסים מהשיא של $n=0$ והלאה, כי הצד השני הוא תמונת ראי. אם יש שיאים קטנים מיותרים, $\texttt{find\_peaks}$ מקבלת גם $\texttt{distance}$, המרחק הקטן ביותר בין שיאים.',
        ),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'py-list-add',
        r'מה מדפיסה השורה $\texttt{print([1,2] + [3,4])}$?',
        options: [r'$\texttt{[1, 2, 3, 4]}$', r'$\texttt{[4, 6]}$', r'$\texttt{10}$', 'שגיאה'],
        answer: 0,
        why: 'אלה רשימות, ולכן הסכום משרשר אותן.',
        traps: {1: r'כך היה עם $\texttt{np.array}$.'},
      ),
      Question(
        'py-j',
        r'איך כותבים את המספר $2-j$ ב-Python?',
        options: [r'$\texttt{2-1j}$', r'$\texttt{2-j}$', r'$\texttt{(2,-1)}$', r'$\texttt{2-j1}$'],
        answer: 0,
        why: 'האות j חייבת להיות דבוקה לספרה שלפניה.',
        traps: {1: 'Python יחפש משתנה בשם j.'},
      ),
      Question(
        'py-cdot',
        r'איזו שורה מחשבת את $\sum_ku_k\overline{v_k}$ עבור מערכים?',
        options: [
          r'$\texttt{np.sum(u*np.conj(v))}$',
          r'$\texttt{np.sum(u*v)}$',
          r'$\texttt{np.conj(np.sum(u*v))}$',
          r'$\texttt{np.sum(np.abs(u*v))}$',
        ],
        answer: 0,
        why: 'קודם מצמידים את השני, כופלים איבר מול איבר ורק אז סוכמים.',
        traps: {2: 'כאן שני הווקטורים הוצמדו.'},
      ),
      Question(
        'py-flip',
        r'האות $\texttt{([5,1,2],3)}$ עובר שיקוף. איזה זוג מתקבל?',
        options: [
          r'$\texttt{([2,1,5],-5)}$',
          r'$\texttt{([2,1,5],-3)}$',
          r'$\texttt{([5,1,2],-3)}$',
          r'$\texttt{([2,1,5],3)}$',
        ],
        answer: 0,
        why: r'האות חי בקטע $[3,5]$. אחרי השיקוף הוא חי בקטע $[-5,-3]$, בסדר הפוך.',
        traps: {1: 'זה המקום של הדגימה האחרונה. המספר בזוג הוא של הראשונה.'},
      ),
      Question(
        'py-negative',
        r'$\texttt{val=[1,2,0,-1]}$. מה מחזיר $\texttt{val[-1]}$?',
        options: [r'$\texttt{-1}$', r'$\texttt{0}$', r'$\texttt{1}$', 'שגיאה'],
        answer: 0,
        why: r'אינדקס שלילי סופר מהסוף, והאיבר האחרון הוא $-1$. לכן $\texttt{ComputeSignal}$ בודקת קודם את הגבולות.',
      ),
      Question(
        'py-conv',
        r'$\texttt{x}$ הוא $\texttt{([1,1],-2)}$ ו-$\texttt{y}$ הוא $\texttt{([1,3],5)}$. מה מחזירה $\texttt{ConvolveSignals(x,y)}$?',
        options: [
          r'$\texttt{([1,4,3],3)}$',
          r'$\texttt{([1,4,3],-2)}$',
          r'$\texttt{([1,3],3)}$',
          r'$\texttt{([1,4,3],7)}$',
        ],
        answer: 0,
        why: r'כפל ארוך נותן $1,4,3$, וההתחלה היא $-2+5=3$.',
      ),
    ],
    summary: r'אות הוא זוג: ערכים והתחלה. עם $\texttt{np.array}$ פעולות עובדות דגימה מול דגימה, ו-$\texttt{np.convolve}$ היא הכפל הארוך.',
    formulas: [r'\texttt{x = ([1,2,0,-1], -2)}', r'\texttt{np.convolve(x[0], y[0])}'],
  ),
  Lesson(
    67,
    'DFT וגרפים בקוד',
    Weight.background,
    'מטלות 1, 4',
    goal: 'לצייר גודל ופאזה, ולחשב DFT בשורה אחת.',
    cover: Sig([4, 2, 1, 0, 1, 2]),
    cards: [
      LessonCard('לצייר פונקציה', [
        Code(r'''
import matplotlib.pyplot as plt

def f(t):
    return np.exp(-t)*np.cos(2*np.pi*t)

t = np.arange(-2, 2, 0.01)
plt.plot(t, f(t), color='r')
plt.grid(True)
plt.xlabel("t (sec)")'''),
        Graph(
          [Trace('e^{-t}\\cos(2\\pi t)', Role.output, _decay)],
          x: Ruler(-2, 2, step: 0.5, name: 't'),
          y: Ruler(-6, 8, step: 2),
        ),
        P(
          r'$\texttt{np.arange}$ מכינה מערך של זמנים צפופים, ו-$\texttt{f(t)}$ מחשבת את כולם בבת אחת. המחשב תמיד מצייר אות בדיד, רק צפוף מאוד.',
        ),
      ], mark: Mark.exercise),
      LessonCard('שני גרפים', [
        P(r'שתי קריאות ל-$\texttt{plt.plot}$ מציירות על אותם צירים. לשני גרפים נפרדים:'),
        Code(r'''
t = np.arange(-2*np.pi, 2*np.pi, 0.01)
fig, axes = plt.subplots(2, 1)
plt.sca(axes[0])
plt.plot(t, np.sin(t), label='sin(t)')
plt.legend()
plt.sca(axes[1])
plt.plot(t, np.sin(2*t), label='sin(2t)')
plt.legend()'''),
        Graph(
          [Trace(r'\sin(t)', Role.input, _one)],
          x: Ruler(-2, 2, step: 0.5, pi: true, name: 't'),
          y: Ruler(-1, 1),
        ),
        Graph(
          [Trace(r'\sin(2t)', Role.input, _two)],
          x: Ruler(-2, 2, step: 0.5, pi: true, name: 't'),
          y: Ruler(-1, 1),
        ),
        P(
          r'$\texttt{subplots(2,1)}$: שתי שורות, עמודה אחת. $\texttt{sca}$ בוחרת על איזה מהם מציירים עכשיו.',
        ),
      ], mark: Mark.exercise),
      LessonCard('גודל ופאזה של פונקציה מרוכבת', [
        P(r'שאלה 15 במטלה 1: לצייר את $f(t)=\frac{\sin t}{t}e^{tj}$ בקטע $[-6\pi,6\pi]$.'),
        Code(r'''
def f(t):
    return np.sin(t)/t * np.exp(1j*t)

t = np.arange(-6*np.pi, 6*np.pi, 0.01)
fig, axes = plt.subplots(2, 1)
plt.sca(axes[0])
plt.plot(t, np.abs(f(t)))
plt.sca(axes[1])
plt.plot(t, np.angle(f(t)))'''),
        Graph(
          [Trace('|f(t)|', Role.output, _size)],
          x: Ruler(-6, 6, pi: true, name: 't'),
          y: Ruler(0, 1, step: 0.5),
        ),
        Graph(
          [Trace(r'\mathrm{Arg}\,f(t)', Role.output, _angle)],
          x: Ruler(-6, 6, pi: true, name: 't'),
          y: Ruler(-1, 1, step: 0.5, pi: true),
        ),
        P(
          r'הגודל הוא $\left|\frac{\sin t}{t}\right|$. הפאזה היא $t$, ובכל מקום ש-$\frac{\sin t}{t}$ שלילי נוספת לה קפיצה של $\pi$. לסעיף א, $f(t)=tj$, מחליפים רק את השורה של $\texttt{return}$.',
        ),
      ], mark: Mark.exercise),
      LessonCard('שורשי יחידה בשתי שורות', [
        Code(r'''
def RootsOfUnity(N):
    k = np.arange(0, N)
    return np.exp(2*np.pi*k*1j/N)

print(np.round(RootsOfUnity(4), 3))''', out: '[ 1.+0.j  0.+1.j -1.+0.j -0.-1.j]'),
        P(r'$\texttt{np.arange(0,N)}$ היא $0,1,\dots,N-1$. הסוף לא נכלל, בדיוק כמו בסכום של DFT.'),
      ], mark: Mark.exercise),
      LessonCard('DFT בשורה אחת', [
        Code(
          r'''
F = np.fft.fft([1, 2, 3, 4])
print(F)
print(F[-1])
print(np.fft.ifft(F).real)''',
          out: r'''
[10.+0.j -2.+2.j -2.+0.j -2.-2.j]
(-2-2j)
[1. 2. 3. 4.]''',
        ),
        P(
          r'אותם מספרים שיצאו ביד בשיעור 37. $\texttt{fft}$ לא מחלקת ב-$N$, כמו ההגדרה שלנו, ו-$\texttt{ifft}$ כן.',
        ),
        P(
          r'ומתנה: אינדקס שלילי סופר מהסוף, ולכן $\texttt{F[-1]}$ הוא $\mathcal F_x[N-1]$, שהוא באמת $\mathcal F_x[-1]$.',
        ),
      ], mark: Mark.exercise),
      LessonCard('רכבת פולסים', [
        P(r'שאלה 7 במטלה 4: מחזור אחד הוא $M$ אחדות ואחריהן $N-M$ אפסים.'),
        Code(
          r'''
def RectDFT(M, N):
    x = np.concatenate(
        (np.ones(M), np.zeros(N - M)))
    return np.fft.fft(x)

for v in np.round(RectDFT(4, 6), 3):
    print(v)''',
          out: r'''
(4+0j)
-1.732j
(1+0j)
0j
(1+0j)
1.732j''',
        ),
        P(r'זה ה-DFT של $\{1,1,1,1,0,0\}$, שאלה 2 ב-2026 מועד ב.'),
      ], mark: Mark.exercise),
      LessonCard('לצייר סביב האפס', [
        P(r'המערך מתחיל ב-$k=0$, ובמטלה ביקשו את $k\in[-\frac N2+1,\frac N2]$. המחזוריות עוזרת:'),
        Code(r'''
M, N = 3, 60
F = RectDFT(M, N)
k = np.arange(-N//2 + 1, N//2 + 1)
plt.stem(k, np.abs(F[k % N]))'''),
        Graph(
          [Trace(r'|\mathcal F_x[k]|', Role.output, _train, every: _bins)],
          x: Ruler(-0.5, 0.5, step: 0.125, frac: true, name: 'k/N'),
          y: Ruler(0, 12, step: 2),
          knobs: [Knob('M', 1, 12, 3), Knob('N', 24, 120, 60, step: 12)],
          say: _trainSay,
        ),
        P(
          r'שלושת הסעיפים במטלה: $(3,60)$, $(3,120)$ ו-$(12,120)$. הגדלת $N$ רק מצופפת את הדגימות. הגדלת $M$ מגביהה את השיא ומצרה אותו.',
        ),
      ], mark: Mark.exercise),
      LessonCard('והפאזה', [
        Code(r'''
plt.figure()
plt.stem(k, np.angle(F[k % N]))'''),
        Graph(
          [Trace(r'\mathrm{Arg}\,\mathcal F_x[k]', Role.output, _trainArg, every: _bins)],
          x: Ruler(-0.5, 0.5, step: 0.125, frac: true, name: 'k/N'),
          y: Ruler(-1, 1, step: 0.5, pi: true),
          knobs: [Knob('M', 1, 12, 3), Knob('N', 24, 120, 60, step: 12)],
        ),
        P(
          r'הפאזה היא $-\frac{\pi(M-1)k}N$, עם קפיצה של $\pi$ בכל מקום שבו הגודל מתאפס. היא גם מקופלת ל-$(-\pi,\pi]$.',
        ),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'py-fft0',
        r'מה נמצא ב-$\texttt{F[0]}$ אחרי $\texttt{F=np.fft.fft([2,-1,4,3])}$?',
        options: [r'$8$', r'$2$', r'$0$', r'$10$'],
        answer: 0,
        why: r'$\mathcal F_x[0]$ הוא סכום הדגימות, בלי חלוקה ב-$N$.',
        traps: {1: r'זה $\frac{8}{4}$. $\texttt{fft}$ לא מחלקת ב-$N$.'},
      ),
      Question(
        'py-arange',
        r'אילו מספרים יש ב-$\texttt{np.arange(0,4)}$?',
        options: [r'$0,1,2,3$', r'$0,1,2,3,4$', r'$1,2,3,4$', r'$0,4$'],
        answer: 0,
        why: 'המספר השני הוא הגבול, והוא לא נכלל.',
      ),
      Question(
        'py-krange',
        r'כמה מספרים יש ב-$\texttt{np.arange(-N//2+1, N//2+1)}$ כש-$N=60$?',
        options: [r'$60$', r'$61$', r'$59$', r'$30$'],
        answer: 0,
        why: r'מ-$-29$ עד 30, כולל 0: מחזור אחד שלם.',
      ),
      Question(
        'py-wrap',
        r'אות עם $N=8$, ו-$\texttt{F}$ הוא ה-DFT שלו ב-numpy. איפה נמצא $\mathcal F_x[-3]$?',
        options: [
          r'$\texttt{F[5]}$',
          r'$\texttt{F[3]}$',
          r'$\texttt{F[11]}$',
          'אי אפשר לדעת מהמערך',
        ],
        answer: 0,
        why: r'ה-DFT מחזורי: $-3+8=5$. גם $\texttt{F[-3]}$ נותן את אותו איבר.',
        traps: {
          1: r'באות ממשי זה הצמוד שלו, לא הוא עצמו.',
          2: r'נכון לפי המחזוריות, אבל במערך יש רק מקומות 0 עד 7.',
        },
      ),
      Question(
        'py-angle',
        r'מה מחזיר $\texttt{np.angle(-2)}$?',
        options: [r'$\pi$', r'$180$', r'$0$', r'$-\pi$'],
        answer: 0,
        why: r'מספר ממשי שלילי יושב בזווית $\pi$, והתשובה תמיד ברדיאנים.',
        traps: {1: r'למעלות צריך $\texttt{np.rad2deg}$.'},
      ),
      Question(
        'py-train',
        r'$\texttt{RectDFT(12,120)}$: באיזה $k>0$ הגודל מתאפס לראשונה?',
        options: [r'$k=10$', r'$k=12$', r'$k=60$', r'$k=1$'],
        answer: 0,
        why: r'$\sin\frac{\pi kM}{N}$ מתאפס כש-$\frac{kM}{N}$ שלם, ולראשונה ב-$k=\frac{N}{M}$.',
      ),
    ],
    summary: r'$\texttt{np.abs}$ ו-$\texttt{np.angle}$ הם הגודל והפאזה, ו-$\texttt{np.fft.fft}$ הוא ה-DFT של הקורס, בלי חלוקה ב-$N$.',
    formulas: [r'\texttt{F = np.fft.fft(x)}', r'\texttt{F[k \% N]}'],
  ),
]);
