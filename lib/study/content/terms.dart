import 'dart:math';

import '../dsp.dart';
import '../model.dart';
import 'ch02_sampling.dart';
import 'ch03_operations.dart';
import 'ch06_fourier.dart';
import 'ch08_leakage.dart';
import 'ch09_systems.dart';
import 'ch10_response.dart';

/// The course's concepts. Order doesn't matter: the longest form wins.
const terms = <Term>[
  Term(
    'inner-product',
    'מכפלה פנימית',
    forms: ['מכפלה פנימית', 'המכפלה הפנימית', 'מכפלה סקלרית', 'המכפלה הסקלרית'],
    short: 'כופלים דגימה מול דגימה וסוכמים. יוצא מספר אחד, שגדול כשהאותות הולכים באותו כיוון.',
    tex: r'\langle x_1,x_2\rangle=\sum_kx_1[k]\,\overline{x_2[k]}',
    lesson: 23,
    example: Plane(
      dots: [
        Dot(3, 1, r'\{\underset{\uparrow}{3},1\}', Role.system),
        Dot(1, 2, r'\{\underset{\uparrow}{1},2\}'),
      ],
      size: 4,
      axes: ('x[0]', 'x[1]'),
      say: _innerSay,
    ),
    full: [
      P('באותות ממשיים אין צורך בצמוד. כשהתוצאה 0, האותות מאונכים.'),
      P(r'המכפלה הפנימית של אות עם עצמו היא האנרגיה שלו, והשורש שלה הוא האורך $\|x\|$.'),
    ],
  ),
  Term(
    'correlation',
    'מתאם (קורלציה)',
    forms: ['מתאם', 'המתאם', 'קורלציה', 'הקורלציה', 'מתאם מנורמל', 'המתאם המנורמל'],
    short: r'מדד לדמיון בין שני אותות: הקוסינוס של הזווית ביניהם, מספר בין $-1$ ל-1.',
    tex: r'\rho(x_1,x_2)=\frac{\langle x_1,x_2\rangle}{\sqrt{E_{x_1}}\,\sqrt{E_{x_2}}}',
    lesson: 24,
    example: Stems([
      StemRow('x_1', Sig([1, 2, -4, -6, 1, 4, 0, 2]), Role.input),
      StemRow('x_2', Sig([1, 3, -3, -4, 0, 2, 0, 1]), Role.system),
    ], caption: r'דומים מאוד: $\rho\approx0.95$'),
    full: [
      P(
        r'$\rho=1$ כשאות אחד הוא כפולה חיובית של השני, $\rho=-1$ כשהכפולה שלילית, ו-0 כשאין דמיון.',
      ),
      P('המדד לא מתייחס לעוצמה, רק לצורה. לפי קושי-שוורץ הוא אף פעם לא עובר את 1.'),
    ],
  ),
  Term(
    'cross-correlation',
    'מתאם צולב',
    forms: ['מתאם צולב', 'המתאם הצולב', 'מתאם מוצלב', 'המתאם המוצלב'],
    short: 'מתאם בין אות אחד לבין כל ההזזות של אות שני. השיא מגלה בכמה הוא זז.',
    tex: r'(x_1\bar{*}x_2)[n]=\sum_kx_1[k]\,\overline{x_2[k-n]}',
    lesson: 25,
    example: Stems([
      StemRow('x_1', Sig([1, 1, 1], 4), Role.input),
      StemRow('x_2', Sig([1, 1, 1], 1), Role.system),
      StemRow(r'(x_1\bar{*}x_2)', Sig([1, 2, 3, 2, 1], 1), Role.output),
    ], caption: r'השיא ב-$n=3$: בכמה צריך להזיז את $x_2$'),
    full: [
      P('בשונה מקונבולוציה, האות השני רק מוזז ולא מתהפך, והסדר משנה.'),
      P(r'לחישוב: הופכים בזמן (ומצמידים) את השני, ועושים קונבולוציה רגילה, $x\bar{*}y=x*\bar y$.'),
    ],
  ),
  Term(
    'autocorrelation',
    'אוטו-קורלציה',
    forms: ['אוטו-קורלציה', 'האוטו-קורלציה'],
    short: 'מתאם צולב של אות עם עצמו. השיאים המקומיים שלה נמצאים בכפולות של המחזור.',
    tex: r'(x\bar{*}x)[n]=\sum_kx[k]\,\overline{x[k-n]}',
    lesson: 27,
    example: Stems([
      StemRow('x', Sig([1, 2, 4, 3, 1, 2, 4, 3]), Role.input),
      StemRow(
        r'(x\bar{*}x)',
        Sig([3, 10, 22, 30, 28, 30, 47, 60, 47, 30, 28, 30, 22, 10, 3], -7),
        Role.output,
      ),
    ]),
    full: [
      P(r'השיא הגבוה תמיד ב-$n=0$, ושווה לאנרגיה. לכן מחפשים את השיא המקומי הבא.'),
      P('באות ממשי היא תמיד אות זוגי.'),
    ],
  ),
  Term(
    'even',
    'אות זוגי',
    forms: ['אות זוגי', 'האות הזוגי', 'אותות זוגיים'],
    short: r'אות שציר האפס הוא מראה שלו: $x[-n]=x[n]$. בזמן רציף, $x(-t)=x(t)$.',
    lesson: 26,
    example: Stems([
      StemRow('x', Sig([1, 2, -1, 3, -1, 2, 1], -3), Role.input),
    ]),
    full: [
      P('קוסינוס הוא זוגי. לאות זוגי, ממשי ומחזורי יש DFT ממשי.'),
      P('כל אות הוא סכום של חלק זוגי וחלק אי-זוגי:'),
      M(r'x[n]=\frac{x[n]+x[-n]}{2}+\frac{x[n]-x[-n]}{2}'),
    ],
  ),
  Term(
    'odd',
    'אות אי-זוגי',
    forms: ['אות אי-זוגי', 'האות האי-זוגי', 'אותות אי-זוגיים'],
    short: r'אות שמשני צידי האפס יש לו אותו גודל בסימן הפוך: $x[-n]=-x[n]$. לכן $x[0]=0$.',
    lesson: 26,
    example: Stems([
      StemRow('x', Sig([1, -2, 1, 0, -1, 2, -1], -3), Role.input),
    ]),
    full: [P('סינוס הוא אי-זוגי. סכום כל הדגימות של אות אי-זוגי סופי הוא 0.')],
  ),
  Term(
    'noise',
    'רעש',
    forms: ['רעש', 'הרעש'],
    short: 'תוספת אקראית שמצטרפת לאות בדרך, למשל מהמגבר. אי אפשר לנבא אותה דגימה אחר דגימה.',
    tex: r'y[n]=a\,x[n-d]+w[n]',
    lesson: 27,
    example: Stems([
      StemRow('x', Sig([1, 3, 5, 3, 1, 3, 5, 3, 1, 3, 5, 3]), Role.input),
      StemRow('x+w', Sig([2, 3, 4, 4, 1, 1, 6, 3, 0, 4, 4, 5]), Role.output),
    ]),
    full: [
      P('במתאם צולב הרעש מתבטל עם עצמו ברובו, והאות החבוי מצטבר. כך מוצאים הד חלש.'),
      P('מסנן מעביר נמוכים, כמו ממוצע נע, מחליש רעש שמשתנה מהר.'),
    ],
  ),
  Term(
    'convolution',
    'קונבולוציה',
    forms: ['קונבולוציה', 'הקונבולוציה'],
    short: 'פעולה שבונה אות חדש משני אותות: סכום של עותקים מוזזים ומוכפלים של האחד, לפי הדגימות של השני.',
    tex: r'(x_1*x_2)[n]=\sum_{k=-\infty}^{\infty}x_1[k]\,x_2[n-k]',
    lesson: 18,
    example: Stems([
      StemRow('x_1', Sig([1, 1, 1, 1], 0), Role.input),
      StemRow('x_2', Sig([1, 1, 1, 1], -2), Role.system),
      StemRow('(x_1*x_2)', Sig([1, 2, 3, 4, 3, 2, 1], -2), Role.output),
    ], caption: 'שני חלונות זהים נותנים משולש'),
    full: [
      P(r'לכל $n$ הופכים את $x_2$, מזיזים אותו ל-$n$, כופלים ב-$x_1$ דגימה מול דגימה וסוכמים.'),

      P('היא חשובה כי מערכת LTI עושה רק את זה: הפלט הוא קונבולוציה של הקלט עם תגובת ההלם.'),
    ],
  ),
  Term(
    'impulse',
    'הלם יחידה',
    forms: ['הלם יחידה', 'הלם', 'הלמים'],
    short: r'אות ששווה 1 ב-$n=0$ ו-0 בכל מקום אחר.',
    tex: r'\delta[n]=\begin{cases}1&n=0\\0&n\ne 0\end{cases}',
    lesson: 16,
    example: Stems([
      StemRow(r'\delta', Sig([0, 0, 0, 1, 0, 0, 0], -3), Role.input),
    ]),
    full: [
      P(r'הזזה שלו, $\delta[n-k]$, מסמנת את המקום $k$. לכן כל אות הוא סכום של הלמים:'),
      M(r'x[n]=\sum_k x[k]\,\delta[n-k]'),
    ],
  ),
  Term(
    'impulse-response',
    'תגובת הלם',
    forms: ['תגובת הלם', 'תגובת ההלם', 'תגובות הלם', 'תגובות ההלם'],
    short: 'מה שיוצא מהמערכת כשמכניסים לה הלם יחידה. במערכת LTI היא קובעת את כל שאר הפלטים.',
    tex: r'\Delta_S=S(\delta)',
    lesson: 54,
    example: Stems([
      StemRow(r'\delta', Sig([1, 0, 0, 0], 0), Role.input),
      StemRow(r'S(\delta)', Sig([2, 3, 0, 0], 0), Role.system),
    ], caption: r'$S(x)[n]=2x[n]+3x[n-1]$'),
    full: [
      P(
        r'במערכת LTI הפלט לכל קלט הוא $S(x)=\Delta_S*x$. לכן מי שיודע את $\Delta_S$ יודע הכול על המערכת.',
      ),
      P(r'במבחן מוצאים אותה בהצבה: במקום $x[n]$ כותבים $\delta[n]$.'),
    ],
  ),
  Term(
    'sample',
    'דגימה',
    forms: ['דגימה', 'דגימות', 'הדגימות'],
    short: r'ערך אחד של אות בדיד, במקום $n$ אחד.',
    tex: r'x[n]=x(nT_s)',
    lesson: 8,
    example: samplingGraph,
    full: [
      P(
        r'דוגמים אות רציף $x(t)$ כל $T_s$ שניות ומקבלים סדרת מספרים. בגרף כל דגימה היא מקל עם נקודה בראשו.',
      ),
    ],
  ),
  Term(
    'support',
    'תחום האות',
    forms: ['חי בקטע', 'חיה בקטע'],
    short: 'הקטע שמחוצה לו כל הדגימות הן אפס.',
    tex: r'x[n]=0\ \text{ if }\ n<a\ \text{ or }\ n>b',
    lesson: 19,
    example: Stems([
      StemRow(r'x', Sig([0, 0, 2, 1, -1, 3, 0, 0], -3), Role.input),
    ], caption: r'חי בקטע $[-1,2]$'),
    full: [
      P(
        r'אם $x_1$ חי בקטע $[a,b]$ ו-$x_2$ בקטע $[c,d]$, הקונבולוציה שלהם חיה בקטע $[a+c,b+d]$, ומשכה הוא סכום המשכים פחות 1.',
      ),
    ],
  ),
  Term(
    'series',
    'חיבור בטור',
    forms: ['חיבור בטור'],
    short: 'הפלט של מערכת אחת הוא הקלט של הבאה. תגובות ההלם עוברות קונבולוציה.',
    tex: r'\Delta_{T\circ S}=\Delta_T*\Delta_S',
    lesson: 56,
    example: Diagram(Chain([Box('S'), Box('T')]), frame: r'T\circ S'),
    full: [P('הסדר לא משנה, כי קונבולוציה היא פעולה חילופית. זה נכון רק למערכות LTI.')],
  ),
  Term(
    'parallel',
    'חיבור במקביל',
    forms: ['חיבור במקביל'],
    short: 'אותו קלט נכנס לשתי מערכות, והפלטים מתחברים. גם תגובות ההלם מתחברות.',
    tex: r'\Delta_{T+S}=\Delta_T+\Delta_S',
    lesson: 56,
    example: Diagram(Parallel([Box('S'), Box('T')]), frame: 'S+T'),
    full: [
      P(
        r'אם יש מינוס או כפל בקבוע בדיאגרמה, הוא עובר לתגובת ההלם כמו שהוא: $2S-T$ נותן $2\Delta_S-\Delta_T$.',
      ),
    ],
  ),
  Term(
    'complex',
    'מספר מרוכב',
    forms: ['מספר מרוכב', 'מספרים מרוכבים', 'מרוכבים', 'מרוכב'],
    short: r'מספר עם חלק ממשי וחלק מדומה, $z=x+yj$, כאשר $j^2=-1$.',
    tex: r'z=x+yj,\qquad j^2=-1',
    lesson: 1,
    example: Plane(size: 4, dots: [Dot(3, 2, 'z', Role.input, true, true, true)]),
    full: [P('מספר אחד שמחזיק גם גודל וגם זווית. לכן בתיאור לפי תדר הכול כתוב במרוכבים.')],
  ),
  Term(
    'real-part',
    'חלק ממשי',
    forms: ['חלק ממשי', 'חלק הממשי'],
    short: r'ה-$x$ של $z=x+yj$. על המישור זה הרוחב.',
    tex: r'\mathrm{Re}(z)=\tfrac12(z+\bar z)',
    lesson: 1,
    example: Plane(size: 3, dots: [Dot(2, -1, r'2-j', Role.input, true, false, true)]),
    full: [P(r'למשל $\mathrm{Re}(2-j)=2$ ו-$\mathrm{Re}(2j)=0$.')],
  ),
  Term(
    'imaginary-part',
    'חלק מדומה',
    forms: ['חלק מדומה', 'חלק המדומה'],
    short: r'ה-$y$ של $z=x+yj$. זה מספר ממשי, בלי ה-$j$.',
    tex: r'\mathrm{Im}(z)=\tfrac1{2j}(z-\bar z)',
    lesson: 1,
    example: Plane(size: 3, dots: [Dot(2, -1, r'2-j', Role.input, true, false, true)]),
    full: [P(r'למשל $\mathrm{Im}(2-j)=-1$, ולא $-j$.')],
  ),
  Term(
    'conjugate',
    'צמוד',
    forms: ['צמוד'],
    short: 'אותו מספר עם סימן הפוך בחלק המדומה. על המישור: תמונת ראי ביחס לציר הממשי.',
    tex: r'\overline{x+yj}=x-yj,\qquad z\bar z=|z|^2',
    lesson: 2,
    example: Plane(
      size: 4,
      dots: [Dot(3, 2, r'z', Role.input, true), Dot(3, -2, r'\bar z', Role.output, true)],
    ),
    full: [
      P('כופלים בו כדי לחלק במספר מרוכב, כי המכנה הופך לממשי.'),
      P(r'מספר הוא ממשי בדיוק כאשר $\bar z=z$.'),
    ],
  ),
  Term(
    'modulus',
    'ערך מוחלט',
    forms: ['ערך מוחלט', 'ערך המוחלט'],
    short: 'המרחק של המספר מהראשית. נקרא גם הגודל שלו.',
    tex: r'|x+yj|=\sqrt{x^2+y^2}',
    lesson: 2,
    example: Plane(size: 5, dots: [Dot(3, 4, r'3+4j', Role.input, true, false, true)]),
    full: [
      P('מתחלק על כפל, חילוק וחזקה. לא על חיבור.'),
      M(r'|zw|=|z||w|\qquad|z^n|=|z|^n'),
      P(r'בציור: $|3+4j|=\sqrt{9+16}=5$.'),
    ],
  ),
  Term(
    'plane',
    'המישור המרוכב',
    forms: ['מישור מרוכב', 'מישור המרוכב'],
    short: r'המישור שבו $x+yj$ הוא הנקודה $(x,y)$: ממשי לרוחב, מדומה לגובה.',
    tex: r'x+yj\ \leftrightarrow\ (x,y)',
    lesson: 3,
    example: Plane(
      size: 4,
      dots: [Dot(-2, 3, '-2+3j', Role.input, true, false, true), Dot(0, -2, '-2j', Role.output)],
    ),
    full: [],
  ),
  Term(
    'argument',
    'ארגומנט',
    forms: ['ארגומנט'],
    short: r'הזווית של מספר מרוכב עם הצד החיובי של הציר הממשי, תמיד בתחום $(-\pi,\pi]$.',
    tex: r'\mathrm{Arg}(z)\in(-\pi,\pi]',
    lesson: 3,
    example: Plane(size: 3, dots: [Dot(-2, 2, r'-2+2j', Role.input, true, true)]),
    full: [
      P(r'בצד ימין: $\arctan\frac yx$. בצד שמאל מתקנים ב-$\pi$: מוסיפים למעלה, מחסירים למטה.'),
      P(r'ל-0 אין ארגומנט.'),
      P(r'בציור: $\mathrm{Arg}(-2+2j)=\frac{3\pi}4$.'),
    ],
  ),
  Term(
    'polar',
    'הצגה מעריכית',
    forms: ['הצגה מעריכית', 'הצגה המעריכית', 'הצגה ראשית', 'הצגה הראשית', 'צורה מעריכית'],
    short: r'כתיבה לפי גודל וזווית. ההצגה היא הראשית כשהזווית בתחום $(-\pi,\pi]$.',
    tex: r'z=|z|\,e^{j\,\mathrm{Arg}(z)}',
    lesson: 4,
    example: Plane(
      size: 2.5,
      circle: 2,
      dots: [Dot(1, 1.7321, r'2e^{\frac\pi3j}', Role.input, true, true)],
    ),
    full: [P('נוחה לכפל, לחילוק ולחזקות: הגדלים נכפלים והזוויות מתחברות.')],
  ),
  Term(
    'cartesian',
    'הצגה קרטזית',
    forms: ['הצגה קרטזית', 'צורה קרטזית', 'קרטזית'],
    short: r'הכתיבה $x+yj$, לפי רוחב וגובה.',
    tex: r'z=x+yj',
    lesson: 4,
    example: Plane(size: 4, dots: [Dot(3, -2, r'3-2j', Role.input, true, false, true)]),
    full: [P('נוחה לחיבור ולחיסור.')],
  ),
  Term(
    'euler',
    'נוסחת אוילר',
    forms: ['נוסחת אוילר'],
    short: r'$e^{\theta j}$ הוא הנקודה בזווית $\theta$ על מעגל היחידה.',
    tex: r'e^{\theta j}=\cos\theta+j\sin\theta',
    lesson: 5,
    example: Plane(
      size: 1.5,
      circle: 1,
      dots: [Dot(0.7071, 0.7071, r'e^{\theta j}', Role.input, true, true, true)],
    ),
    full: [],
  ),
  Term(
    'inverse-euler',
    'אוילר ההפוכה',
    forms: ['אוילר הפוכה', 'אוילר ההפוכה'],
    short: 'כתיבה של קוסינוס וסינוס כסכום של שתי מעריכיות מרוכבות.',
    tex: r'\cos\theta=\tfrac{e^{\theta j}+e^{-\theta j}}2\qquad\sin\theta=\tfrac{e^{\theta j}-e^{-\theta j}}{2j}',
    lesson: 5,
    example: Plane(
      size: 2,
      circle: 1,
      moving: _pair,
      knobs: [Knob(r'\theta', -1, 1, 0.25, step: 0.125, pi: true)],
    ),
    full: [
      P('הצעד הראשון בכל שאלת טור פורייה: מציבים, פותחים סוגריים ואוספים זוגות.'),
      P(r'בציור: שני הסיבובים ההפוכים, והסכום שלהם $2\cos\theta$, תמיד על הציר הממשי.'),
    ],
  ),
  Term(
    'roots',
    'שורשי יחידה',
    forms: ['שורשי יחידה', 'שורשי היחידה', 'שורש יחידה'],
    short: r'כל הפתרונות של $z^N=1$: $N$ נקודות במרווחים שווים על מעגל היחידה.',
    tex: r'z_k=e^{\frac{2\pi k}Nj},\qquad\sum_{k=0}^{N-1}z_k=0',
    lesson: 6,
    example: Plane(
      size: 1.5,
      circle: 1,
      closed: true,
      dots: [
        Dot(1, 0),
        Dot(0.5, 0.8660),
        Dot(-0.5, 0.8660),
        Dot(-1, 0),
        Dot(-0.5, -0.8660),
        Dot(0.5, -0.8660),
      ],
    ),
    full: [P(r'הסכום שלהם הוא 0 לכל $N\ge2$. על זה בנוי ה-DFT.')],
  ),
  Term(
    'continuous',
    'אות רציף',
    forms: ['אות רציף', 'אות הרציף'],
    short: r'אות שמוגדר לכל רגע $t$. כותבים אותו עם סוגריים עגולים, $x(t)$.',
    tex: r'x(t),\qquad t\in\mathbb R',
    lesson: 8,
    example: Graph(
      [Trace('x(t)', Role.input, _day)],
      x: Ruler(0, 8, name: 't'),
      y: Ruler(0, 4),
    ),
    full: [
      P('למשל טמפרטורה או מתח. כדי לשמור אותו במחשב דוגמים אותו.'),
      Shot('l01_continuous', 'הרצאה 1, עמוד 1', caption: 'טמפרטורה לאורך היום'),
    ],
  ),
  Term(
    'discrete',
    'אות בדיד',
    forms: ['אות בדיד'],
    short: r'סדרה של מספרים, $x[n]$, שמוגדרת רק ל-$n$ שלם.',
    tex: r'x[n],\qquad n\in\mathbb Z',
    lesson: 8,
    example: Stems([
      StemRow(r'x', Sig([2, 0, -3, 1, 1, -2, 2, 1], -3), Role.input),
    ]),
    full: [
      P(r'כותבים אותו כגרף של מקלות או כסדרה עם חץ ב-$n=0$:'),
      M(r'\{2,0,-3,\underset{\uparrow}{1},1,-2,2,1\}'),
    ],
  ),
  Term(
    'sampling-interval',
    'מרווח הדגימה',
    forms: ['מרווח הדגימה', 'מרווח דגימה'],
    short: 'הזמן שעובר בין שתי דגימות סמוכות, בשניות.',
    tex: r'T_s=\frac1{f_s}',
    lesson: 8,
    example: samplingGraph,
    full: [
      P(r'בקצב $48\,\mathrm{kHz}$ המרווח הוא $\frac1{48000}$ שנייה.'),
      Shot('l01_sampled', 'הרצאה 1, עמוד 1'),
    ],
  ),
  Term(
    'sampling-rate',
    'קצב הדגימה',
    forms: ['קצב הדגימה', 'קצב דגימה'],
    short: 'כמה דגימות נלקחות בכל שנייה, בהרץ.',
    tex: r'f_s=\frac1{T_s}',
    lesson: 8,
    example: Graph(
      [
        Trace('x(t)', Role.input, _sine, faint: true),
        Trace('x[n]', Role.output, _sine, every: _byRate),
      ],
      x: Ruler(0, 2, step: 0.25, name: 't'),
      y: Ruler(-1, 1, step: 0.5),
      knobs: [Knob('f_s', 3, 16, 8)],
      say: _rateSay,
    ),
    full: [P('כדי שאפשר יהיה לשחזר את האות, הקצב חייב להיות גבוה מקצב נייקוויסט.')],
  ),
  Term(
    'nyquist',
    'קצב נייקוויסט',
    forms: ['קצב נייקוויסט'],
    short: r'פי 2 מהתדר הגבוה ביותר באות. צריך לדגום מהר ממנו, ממש יותר.',
    tex: r'f_s>2B',
    lesson: 9,
    example: Graph(
      [
        Trace(r'\sin(2\pi t)', Role.input, _sine, faint: true),
        Trace('x[n]', Role.output, _sine, every: _byRate),
      ],
      x: Ruler(0, 4, step: 0.5, name: 't'),
      y: Ruler(-1, 1, step: 0.5),
      knobs: [Knob('f_s', 1, 6, 2, step: 0.5)],
      say: _nyquistSay,
    ),
    full: [
      P(
        r'$B$ הוא התדר הגבוה ביותר. למוזיקה, עם $B=20\,\mathrm{kHz}$, הקצב הוא $40\,\mathrm{kHz}$.',
      ),
    ],
  ),
  Term(
    'aliasing',
    'התחזות (קיפול)',
    forms: ['תופעת ההתחזות', 'התחזות', 'קיפול', 'aliasing'],
    short: 'בדגימה איטית מדי, תדר גבוה נראה בדיוק כמו תדר נמוך.',
    tex: r'f\ \sim\ f-f_s\ \sim\ f+f_s',
    lesson: 9,
    example: aliasGraph,
    full: [
      P(
        r'מחסירים את $f_s$ עד שמגיעים לתחום $\left[-\frac{f_s}2,\frac{f_s}2\right]$. שם נמצא התדר שנראה.',
      ),
    ],
  ),
  Term(
    'amplitude',
    'אמפליטודה',
    forms: ['אמפליטודה', 'אמפליטודות', 'משרעת'],
    short: 'כמה גבוה הגל מגיע מעל הממוצע שלו. תמיד לא שלילית.',
    tex: r'x(t)=a\sin(2\pi ft+\varphi),\quad a\ge0',
    lesson: 10,
    example: waveGraph,
    full: [
      P(r'מינוס לפני סינוס לא נכנס לאמפליטודה. הוא מוסיף $\pi$ לפאזה.'),
      Shot('l03_amp', 'הרצאה 3, עמוד 1', caption: 'אותו תדר, אמפליטודה 1 ו-2'),
    ],
  ),
  Term(
    'frequency',
    'תדר',
    forms: ['תדר', 'תדרים', 'תדירות'],
    short: 'כמה מחזורים שלמים יש בשנייה, בהרץ.',
    tex: r'f=\frac1T',
    lesson: 10,
    example: frequencyGraph,
    full: [
      P(r'קוראים אותו מהמקדם של $t$: מחלקים ב-$2\pi$. ב-$\sin(2t)$ התדר הוא $\frac1\pi$, לא 2.'),
      Shot('l03_freq', 'הרצאה 3, עמוד 1', caption: 'מחזור של 0.25 שניות הוא 4 הרץ'),
    ],
  ),
  Term(
    'phase',
    'פאזה',
    forms: ['פאזה', 'פאזות'],
    short: r'הזווית שבה הגל מתחיל, בתחום $(-\pi,\pi]$. פאזה חיובית מזיזה את הגל שמאלה.',
    tex: r'\varphi=-2\pi ft_0',
    lesson: 10,
    example: phaseGraph,
    full: [
      P(
        r'$t_0$ הוא המקום שבו הסינוס חוצה את האפס בעלייה. ההזזה בשניות היא $\frac{|\varphi|}{2\pi f}$.',
      ),
      Shot('l03_phase', 'הרצאה 3, עמוד 1'),
    ],
  ),
  Term(
    'period',
    'מחזור',
    forms: ['מחזור', 'מחזורים'],
    short: 'הזמן הקצר ביותר שאחריו האות חוזר על עצמו.',
    tex: r'x(t+T)=x(t),\qquad T=\frac1f',
    lesson: 12,
    example: Graph(
      [Trace('x(t)', Role.input, _ripple)],
      x: Ruler(-2, 4, name: 't'),
      y: Ruler(-2, 2),
    ),
    full: [
      P(
        'בגרף: המרחק בין שיא גבוה אחד לבא אחריו. בסינוס פשוט, בין שני חיתוכים סמוכים עם הציר יש רק חצי מחזור.',
      ),
      P(r'בציור האות חוזר על עצמו כל 2 שניות: $T=2$, ולכן $f=\frac12$.'),
    ],
  ),
  Term(
    'dc',
    'DC',
    forms: ['DC'],
    short: 'אות קבוע, או החלק הקבוע של אות. זה הממוצע שלו, והוא יושב בתדר 0.',
    tex: r'a=a\cos(2\pi\cdot0\cdot t)',
    lesson: 12,
    example: dcGraph,
    full: [P('השם בא מזרם ישר, direct current.')],
  ),
  Term(
    'causal-signal',
    'אות סיבתי',
    forms: ['אות סיבתי', 'אותות סיבתיים'],
    short: r'אות ששווה 0 לכל $n<0$.',
    tex: r'x[n]=0\ \text{ if }\ n<0',
    lesson: 8,
    example: Stems([
      StemRow(r'x', Sig([0, 0, 0, 1, 3, 2, -1, 1], -3), Role.input),
    ]),
    full: [
      P(r'כפל ב-$u[n]$ הופך כל אות לסיבתי. קונבולוציה של שני אותות סיבתיים היא סיבתית.'),
      Shot('l02_causal', 'הרצאה 2, עמוד 2'),
    ],
  ),
  Term(
    'duration',
    'משך סופי',
    forms: ['משך סופי', 'משכו'],
    short: 'מספר הדגימות מהראשונה ששונה מאפס ועד האחרונה, כולל שתיהן.',
    tex: r'N_2-N_1+1',
    lesson: 8,
    example: Stems([
      StemRow(r'x', Sig([1, 2, 1, 0, 3, 1, -1, 2], -3), Role.input),
    ], caption: r'$4-(-3)+1=8$ דגימות'),
    full: [P(r'אות שחי בקטע $[-3,4]$ נמשך 8 דגימות.')],
  ),
  Term(
    'shift',
    'הזזה בזמן',
    forms: ['הזזה', 'הזזות'],
    short: r'$x[n-a]$ הוא אותו אות, $a$ דגימות ימינה.',
    tex: r'\hat x_a[n]=x[n-a]',
    lesson: 14,
    example: Stems([
      StemRow('x', Sig([1, 2, 3], 0), Role.input),
      StemRow(r'\hat x_2', Sig([1, 2, 3], 2), Role.output),
    ]),
    full: [P(r'זה גם $x*\hat\delta_a$.')],
  ),
  Term(
    'step',
    'מדרגת יחידה',
    forms: ['מדרגת יחידה', 'מדרגה', 'מדרגות'],
    short: r'0 לפני $n=0$, ו-1 מ-$n=0$ והלאה.',
    tex: r'u[n]=\begin{cases}1&n\ge0\\0&n<0\end{cases}',
    lesson: 15,
    example: stepGraph,
    full: [P(r'$\delta=u-\hat u_1$.')],
  ),
  Term(
    'window',
    'חלון (אות מלבני)',
    forms: ['אות מלבני', 'חלון', 'חלונות'],
    short: r'1 בכל הקטע $[a,b]$ ו-0 מחוצה לו. כפל בו חותך קטע מאות.',
    tex: r'\mathrm{rect}_a^b=\hat u_a-\hat u_{b+1}',
    lesson: 15,
    example: windowGraph,
    full: [
      P(r'יש בו $b-a+1$ דגימות.'),
      Shot('l04_window', 'הרצאה 4, עמוד 3', caption: 'חיתוך של קטע מאות'),
    ],
  ),
  Term(
    'geometric',
    'טור הנדסי',
    forms: ['טור הנדסי', 'סכום הנדסי', 'טורים הנדסיים'],
    short: 'סכום שבו כל איבר הוא הקודם כפול אותה מנה. האינסופי שווה לאיבר הראשון חלקי 1 פחות המנה.',
    tex: r'\sum_{k=m}^{\infty}q^k=\frac{q^m}{1-q}\qquad|q|<1',
    lesson: 17,
    example: geometricGraph,
    full: [
      P('כשהסכום סופי, החזקה במונה היא מספר האיברים:'),
      M(r'\sum_{k=0}^{m}q^k=\frac{1-q^{m+1}}{1-q}'),
    ],
  ),
  Term(
    'energy',
    'אנרגיה של אות',
    forms: ['אנרגיה'],
    short: 'סכום ריבועי הגדלים של כל הדגימות.',
    tex: r'E_x=\sum_{k=-\infty}^{\infty}|x[k]|^2',
    lesson: 17,
    example: Stems([
      StemRow(r'x', Sig([1, 2, -1, 1], 0), Role.input),
      StemRow(r'|x|^2', Sig([1, 4, 1, 1], 0), Role.output),
    ], caption: r'$1+4+1+1=7$'),
    full: [P('באות מרוכב הערך המוחלט הכרחי. הזזה לא משנה את האנרגיה.')],
  ),
  Term(
    'triangle',
    'אות משולש',
    forms: ['אות משולש'],
    short: 'מה שיוצא מקונבולוציה של שני חלונות באותו אורך.',
    tex: r'\mathrm{rect}_0^3*\mathrm{rect}_{-2}^1=\{1,2,\underset{\uparrow}{3},4,3,2,1\}',
    lesson: 20,
    example: Stems([
      StemRow(r'x', Sig([1, 2, 3, 4, 3, 2, 1], -2), Role.output),
    ]),
    full: [
      P('הגובה הוא אורך החלון. כשהאורכים שונים יוצא טרפז.'),
      Shot('l05_triangle', 'הרצאה 5, עמוד 3', caption: 'שני חלונות באורך 4, והמשולש שיוצא מהם'),
    ],
  ),
  Term(
    'spectrum',
    'ספקטרום',
    forms: ['ספקטרום'],
    short: 'הרשימה של כל הגלים שמרכיבים את האות: לכל תדר, האמפליטודה והפאזה שלו.',
    tex: r'(a_k,f_k,\varphi_k)',
    lesson: 31,
    example: spectrumGraph,
    full: [
      P(
        'מציירים אותו בשני גרפים מעל ציר התדר, אחד לאמפליטודה ואחד לפאזה. הוא קובע את האות לגמרי, ולכל אות יש רק אחד.',
      ),
      P('באות דגום מקבלים אותו מה-DFT.'),
      P(r'בציור: הספקטרום של $\sin^3(2\pi t)+\cos^2(3\pi t)$. קו לקבוע, קו ב-1 Hz וקו ב-3 Hz.'),
    ],
  ),
  Term(
    'fourier-series',
    'פיתוח לטור פורייה',
    forms: ['פיתוח לטור פורייה', 'טור פורייה', 'משפט פורייה'],
    short: 'כתיבה של אות מחזורי כסכום של קבוע וקוסינוסים. לכל אות מחזורי חלק למקוטעין יש בדיוק פיתוח אחד.',
    tex: r'x(t)=a_0+\sum_{k=1}^{M}a_k\cos(2\pi f_kt+\varphi_k)',
    lesson: 31,
    example: fourierGraph,
    full: [
      P(r'דורשים $a_k>0$, $f_k>0$ ו-$\varphi_k\in(-\pi,\pi]$, אחרת אותו גל היה נכתב בכמה דרכים.'),
      P('חזקות ומכפלות של סינוסים מפתחים עם אוילר ההפוכה. צורות כמו שן מסור מפתחים באינטגרל.'),
    ],
  ),
  Term(
    'piecewise',
    'חלק למקוטעין',
    forms: ['חלק למקוטעין', 'רציף למקוטעין'],
    short: 'מותרים שפיצים וקפיצות סופיות, אבל רק מספר סופי שלהם בכל קטע סופי.',
    lesson: 31,
    example: squareGraph,
    full: [
      P('רציף למקוטעין מדבר על האות עצמו. חלק למקוטעין דורש את זה גם מהנגזרת.'),
      Shot('l09_square', 'הרצאה 9, עמוד 2'),
    ],
  ),
  Term(
    'harmonic',
    'הרמוניה',
    forms: ['הרמוניה', 'הרמוניות'],
    short: 'כל אחד מהגלים בטור פורייה, חוץ מהקבוע.',
    tex: r'a_k\cos(2\pi f_kt+\varphi_k)',
    lesson: 33,
    example: squareLines,
    full: [
      P(
        'באות מחזורי התדרים של ההרמוניות הם כפולות שלמות של תדר אחד, ולכן צליל עשיר בהרמוניות עדיין נשמע כתו אחד.',
      ),
      P('בציור: גל ריבועי. הקו בתדר 0 הוא הקבוע, וכל קו אחר הוא הרמוניה אחת.'),
    ],
  ),
  Term(
    'gibbs',
    'תופעת גיבס',
    forms: ['תופעת גיבס', 'גיבס'],
    short: 'ליד קפיצה, סכום סופי של גלים חורג מהאות בכ-9 אחוזים מגובה הקפיצה. עוד גלים מצרים את הזיז, אבל לא מנמיכים אותו.',
    lesson: 32,
    example: gibbsGraph,
    full: [
      P(
        'בכל נקודה קבועה שאינה הקפיצה הטור עדיין מתכנס לאות, כי הזיז מתקרב אל הקפיצה ועובר את הנקודה.',
      ),
      Shot('l10_gibbs', 'הרצאה 10, עמוד 1'),
    ],
  ),
  Term(
    'clipping',
    'קיטום',
    forms: ['קיטום'],
    short: 'חיתוך של ערכים שחורגים מהתחום שהמערכת מקבלת. מה שנחתך אבד, והצורה התעוותה.',
    tex: r'x(t)\to\max\{-1,\min\{1,x(t)\}\}',
    lesson: 33,
    example: clippingGraph,
    full: [
      P('היסט DC מקרב את האות לאחד הגבולות וגורם לקיטום מוקדם. מורידים אותו לפני שמגבירים.'),
      Shot('l10_clipping', 'הרצאה 10, עמוד 2'),
    ],
  ),
  Term(
    'gcd',
    'gcd',
    forms: ['gcd', 'מחלק המשותף הגדול ביותר'],
    short: 'המספר הגדול ביותר שנכנס מספר שלם של פעמים בכל המספרים. מוגדר גם לשברים.',
    tex: r'\gcd\big(\tfrac8{15},\tfrac6{15}\big)=\tfrac{\gcd(8,6)}{15}=\tfrac2{15}',
    lesson: 34,
    example: Grid([
      ['המספרים', 'ה-gcd'],
      ['12, 18', '6'],
      [r'$\frac12,\frac34$', r'$\frac14$'],
      [r'$\frac8{15},\frac6{15}$', r'$\frac2{15}$'],
    ]),
    full: [P('בסכום של גלים, ה-gcd של התדרים הוא התדר של האות כולו, וההופכי שלו הוא המחזור.')],
  ),
  Term(
    'rational',
    'מספר רציונלי',
    forms: ['רציונלי', 'רציונליים'],
    short: r'מספר שאפשר לכתוב כשבר של שני שלמים. $\pi$ ו-$\sqrt2$ הם לא כאלה.',
    lesson: 34,
    example: Grid([
      ['מספר', 'רציונלי?'],
      [r'$\frac38$', 'כן'],
      [r'$0.25$', 'כן'],
      [r'$\sqrt2$', 'לא'],
      [r'$\pi$', 'לא'],
    ]),
    full: [P(r'גם $\sqrt2/(3\sqrt2)$ רציונלי, כי השורש מצטמצם. בודקים את היחס ולא כל מספר לבדו.')],
  ),
  Term(
    'dft',
    'DFT',
    forms: ['DFT'],
    short: r'התמרת פורייה הבדידה. מקבלת $N$ דגימות של מחזור ומחזירה $N$ מספרים מרוכבים: גודל ופאזה לכל תדר.',
    tex: r'\mathcal F_x[k]=\sum_{n=0}^{N-1}x[n]\,e^{-2\pi\frac{kn}Nj}',
    lesson: 36,
    example: Dft('x', Sig([1, 2, 3, 4]), from: 0, to: 7),
    full: [
      P(
        r'בקורס אין נרמול בהגדרה. לכן $\mathcal F_x[0]$ הוא סכום הדגימות ולא הממוצע, ואת ה-DC מקבלים אחרי חלוקה ב-$N$. האמפליטודה של גל היא $\frac2N|\mathcal F_x[k]|$, וב-$k=\frac N2$ בלי ה-2.',
      ),
    ],
  ),
  Term(
    'idft',
    'DFT הפוך',
    forms: ['DFT הפוך', 'DFT ההפוך'],
    short: 'הדרך חזרה מהספקטרום לדגימות. אותו סכום עם סימן הפוך בחזקה, חלקי N.',
    tex: r'x[n]=\frac1N\sum_{k=0}^{N-1}\mathcal F_x[k]\,e^{2\pi\frac{kn}Nj}',
    lesson: 42,
    example: M(r'\{10,-2+2j,-2,-2-2j\}\ \to\ \{1,2,3,4\}'),
    full: [P('בהרצאות הוא נקרא גם IDFT. הוא מחזיר בדיוק את האות המקורי, בלי שום אובדן.')],
  ),
  Term(
    'fft',
    'FFT',
    forms: ['FFT'],
    short: 'שיטה מהירה לחשב DFT. לא התמרה אחרת: התוצאה זהה.',
    lesson: 36,
    example: Grid([
      [r'$N$', 'DFT ישיר', 'FFT'],
      ['8', '128', '48'],
      ['1024', '2,097,152', '20,480'],
    ]),
    full: [P(r'כ-$2N\log_2N$ פעולות כפל במקום $2N^2$. ל-$N=1000$ זה בערך פי 100 פחות.')],
  ),
  Term(
    'n-point',
    'N-Point DFT',
    forms: ['N-Point DFT', 'N-Point'],
    short:
        r'DFT שחושב עם $N$ מסוים. לאותו אות מחזורי אפשר לבחור כל כפולה של המחזור, והתוצאה משתנה.',
    lesson: 37,
    example: Grid([
      [r'$N$', r'$x$', r'$\mathcal F_x$'],
      ['2', r'$\{1,0\}$', r'$\{1,1\}$'],
      ['4', r'$\{1,0,1,0\}$', r'$\{2,0,2,0\}$'],
    ]),
    full: [
      P(r'אם מכפילים את $N$ פי $m$, הערכים גדלים פי $m$ ומופיעים רק במקומות שהם כפולה של $m$.'),
    ],
  ),
  Term(
    'periodic-extension',
    'המשכה מחזורית',
    forms: ['המשכה מחזורית', 'המשכה המחזורית'],
    short: 'משכפלים אות סופי שוב ושוב, עד שהוא מחזורי. על האות הזה ה-DFT עובד.',
    lesson: 36,
    example: Stems([
      StemRow(r'x', Sig([1, 2, 3], 0), Role.input),
      StemRow(r'\tilde x', Sig([1, 2, 3, 1, 2, 3, 1, 2, 3], -3), Role.output),
    ]),
    full: [P('אם הסוף של הקטע לא מתחבר להתחלה, נוצרת בכל תפר קפיצה, וממנה באה הזליגה הספקטרלית.')],
  ),
  Term(
    'zero-padding',
    'ריפוד באפסים',
    forms: ['ריפוד באפסים'],
    short: 'הוספת אפסים בסוף האות לפני ה-DFT. ציר התדר נעשה צפוף יותר, אבל לא נוסף מידע.',
    lesson: 38,
    example: Stems([
      StemRow(r'x', Sig([1, 2, 3], 0), Role.input),
      StemRow(r'y', Sig([1, 2, 3, 0, 0, 0], 0), Role.output),
    ]),
    full: [P(r'ב-$\{1,2,3,0,0,0\}$ הערכים במקומות הזוגיים הם בדיוק ה-DFT של $\{1,2,3\}$.')],
  ),
  Term(
    'parseval',
    'זהות פרסבל',
    forms: ['זהות פרסבל', 'פרסבל'],
    short: 'האנרגיה בתדר שווה לאנרגיה בזמן, כפול N.',
    tex: r'\sum_{n=0}^{N-1}|x[n]|^2=\frac1N\sum_{k=0}^{N-1}|\mathcal F_x[k]|^2',
    lesson: 41,
    example: M(r'1+4+9+16=\tfrac14(100+8+4+8)=30'),
    full: [
      P('משמשת לבדיקה: מחשבים את שני הצדדים ורואים אם הם שווים. טעות בפאזה לא מתגלה כך.'),
      P(r'בדוגמה: $x=\{1,2,3,4\}$ ו-$\mathcal F_x=\{10,-2+2j,-2,-2-2j\}$.'),
    ],
  ),
  Term(
    'pulse-train',
    'רכבת פולסים',
    forms: ['רכבת פולסים', 'רכבת הלמים'],
    short: r'בכל מחזור $M$ דגימות של 1 ואחריהן אפסים. עם $M=1$ זו רכבת הלמים.',
    tex: r'|\mathcal F_x[k]|=\left|\frac{\sin\frac{\pi kM}N}{\sin\frac{\pi k}N}\right|',
    lesson: 41,
    example: Stems([
      StemRow(r'x', Sig([1, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 0], 0), Role.input),
    ], caption: r'$N=6$, $M=2$'),
    full: [P('פולסים רחבים נותנים ספקטרום צר סביב 0, וצרים נותנים ספקטרום רחב.')],
  ),
  Term(
    'leakage',
    'זליגה ספקטרלית',
    forms: ['זליגה ספקטרלית', 'הזליגה הספקטרלית', 'זליגה', 'הזליגה'],
    short:
        r'תדרים שמופיעים בספקטרום אבל לא נמצאים באות. קורה כשבקטע הדגימה אין מספר שלם של מחזורים.',
    tex: r'fL\notin\mathbb N',
    lesson: 47,
    example: leakGraph,
    full: [
      P('הגל לא יושב על אף מקום בציר התדר, ולכן הוא מתפזר בין המקומות הסמוכים.'),
      P(r'הסיבה בזמן: ה-DFT משכפל את הקטע, והסוף לא מתחבר להתחלה. מהקפיצות באים התדרים המיותרים.'),
    ],
  ),
  Term(
    'band-limited',
    'אות מוגבל פס',
    forms: ['אות מוגבל פס', 'מוגבל פס', 'אותות מוגבלי פס'],
    short: r'אות שבטור פורייה שלו יש מספר סופי של גלים, ולכן יש לו תדר מקסימלי $f_{\max}$.',
    lesson: 46,
    example: spectrumGraph,
    full: [
      P('חזקות ומכפלות של קוסינוסים הן מוגבלות פס. גל ריבועי ושן מסור לא.'),
      P(r'בציור: $\sin^3(2\pi t)+\cos^2(3\pi t)$, עם $f_{\max}=3$.'),
    ],
  ),
  Term(
    'sinq',
    'sinq',
    forms: ['sinq'],
    short: r'הפונקציה שקובעת כמה כל מקום $k$ מקבל מגל שזולג.',
    tex: r'\mathrm{sinq}_N(t)=\frac{\sin t}{\sin\frac tN}',
    lesson: 48,
    example: sinqGraph,
    full: [
      P(
        r'גבעה גבוהה בגובה $N$ סביב 0, ואחריה גבעות נמוכות. מתאפסת בכל כפולה של $\pi$, חוץ מכפולות של $N\pi$.',
      ),
    ],
  ),
  Term(
    'hamming',
    'חלון המינג',
    forms: ['חלון המינג'],
    short: 'אות שמנמיך את קצות הקטע לפני ה-DFT, כדי להקטין זליגה.',
    tex: r'w[n]=0.54-0.46\cos\Big(\frac{2\pi n}{N-1}\Big)',
    lesson: 50,
    example: hammingGraph,
    full: [
      P('בקצוות הוא 0.08 ובאמצע 1. המחיר: השיא נמוך ורחב יותר, גם כשלא הייתה זליגה.'),
      Shot('l18_hamming', 'הרצאה 18, עמוד 4'),
    ],
  ),
  Term(
    'system',
    'מערכת בזמן בדיד',
    forms: ['מערכת בזמן בדיד'],
    short: r'מקבלת אות ומחזירה אות. הפלט ברגע אחד יכול להיות תלוי בהרבה דגימות של הקלט.',
    tex: r'x\ \to\ S(x)',
    lesson: 51,
    example: Diagram(Box('S'), input: 'x[n]', output: 'S(x)[n]'),
    full: [P(r'כותבים $S(x)[n]$ ולא $S(x[n])$, כי המערכת מקבלת אות שלם ולא מספר.')],
  ),
  Term(
    'linear',
    'ליניאריות',
    forms: ['ליניאריות', 'ליניארית', 'ליניארי'],
    short: r'אפשר לחבר ולכפול במספר לפני הפעולה או אחריה, והתוצאה זהה.',
    tex: r'S(ax_1+bx_2)=a\,S(x_1)+b\,S(x_2)',
    lesson: 51,
    example: Grid([
      [r'מערכת', r'ליניארית?'],
      [r'$2x[n]+3x[n-1]$', r'כן'],
      [r'$n\,x[n]$', r'כן'],
      [r'$x^2[n]$', r'לא'],
      [r'$3x[n]+1$', r'לא'],
    ]),
    full: [
      P(r'בדיקה מהירה: אם מהאות 0 יוצא משהו אחר, המערכת לא ליניארית. ההפך לא נכון.'),
      P(r'גם ה-DFT ליניארי: ה-DFT של סכום הוא סכום ה-DFT.'),
    ],
  ),
  Term(
    'time-invariant',
    'קביעות בזמן',
    forms: ['קביעות בזמן', 'קבועה בזמן', 'קבוע בזמן'],
    short: r'אם הקלט מאחר, הפלט מאחר באותה מידה ולא משתנה בכלל.',
    tex: r'S(\hat x_k)=\widehat{S(x)}_k',
    lesson: 52,
    example: Grid([
      [r'מערכת', r'קבועה בזמן?'],
      [r'$2x[n]+3x[n-1]$', r'כן'],
      [r'$x^2[n]$', r'כן'],
      [r'$n\,x[n]$', r'לא'],
      [r'$x[2n]$', r'לא'],
    ]),
    full: [P(r'בודקים עם שני ביטויים: $-k$ בתוך הסוגריים של $x$, מול $n-k$ במקום כל $n$.')],
  ),
  Term(
    'lti',
    'מערכת LTI',
    forms: ['LTI'],
    short: r'מערכת ליניארית וקבועה בזמן. תגובת ההלם שלה קובעת את הפלט לכל קלט.',
    tex: r'S(x)=\Delta_S*x',
    lesson: 52,
    example: Stems([
      StemRow(r'x', Sig([1, 2, 1], 0), Role.input),
      StemRow(r'\Delta_S', Sig([2, 3], 0), Role.system),
      StemRow(r'S(x)', Sig([2, 7, 8, 3], 0), Role.output),
    ]),
    full: [
      P(r'השם בא מ-linear time-invariant.'),
      P(r'קוסינוס שנכנס אליה יוצא באותו תדר, עם גובה ופאזה אחרים.'),
    ],
  ),
  Term(
    'causal-system',
    'מערכת סיבתית',
    forms: ['מערכת סיבתית', 'מערכות סיבתיות', 'סיבתיות'],
    short:
        r'הפלט בזמן $n$ תלוי רק בקלט של אותו רגע ושל העבר. ב-LTI זה אומר $\Delta[n]=0$ לכל $n<0$.',
    lesson: 53,
    example: Grid([
      [r'מערכת', r'סיבתית?'],
      [r'$x[n]-x[n-2]$', r'כן'],
      [r'$(n+1)\,x[n]$', r'כן'],
      [r'$x[n+1]$', r'לא'],
      [r'$x[2n]$', r'לא'],
    ]),
    full: [
      P(
        r'קובע רק מה שכתוב בתוך $x[\dots]$. במערכת LTI מסתכלים על $\Delta$: אסור שתהיה דגימה משמאל לחץ.',
      ),
    ],
  ),
  Term(
    'stable',
    'יציבות (BIBO)',
    forms: ['BIBO', 'יציבות', 'יציבה', 'יציבים', 'יציב'],
    short: r'מכל קלט חסום יוצא פלט חסום.',
    tex: r'\sum_k|\Delta[k]|<\infty',
    lesson: 53,
    example: decayGraph,
    full: [
      P(r'התנאי עם הסכום הוא ל-LTI. בציור, $\Delta[n]=a^nu[n]$ יציבה רק כש-$|a|<1$.'),
      P(r'להפריך: קלט חסום אחד שהפלט שלו לא חסום. ב-$n\,x[n]$ מספיק הקלט הקבוע 1.'),
    ],
  ),
  Term(
    'fir',
    'מסנן FIR',
    forms: ['FIR'],
    short: r'מערכת LTI שתגובת ההלם שלה נגמרת אחרי מספר סופי של דגימות. תמיד יציבה.',
    tex: r'S(x)[n]=c_1x[n-d_1]+\dots+c_mx[n-d_m]',
    lesson: 55,
    example: Stems([
      StemRow(r'\Delta', Sig([1, -2, 1, 0, 0, 0], 0), Role.system),
    ], caption: r'$S(x)[n]=x[n]-2x[n-1]+x[n-2]$'),
    full: [P(r'השם בא מ-finite impulse response. זה סוג המסננים שמופיע במבחן.')],
  ),
  Term(
    'recursive',
    'מערכת רקורסיבית',
    forms: ['רקורסיבית', 'רקורסיה'],
    short: r'מערכת שמשתמשת בפלט הקודם שלה. לכן תגובת ההלם לא נגמרת.',
    tex: r'y[n]=a\,y[n-1]+x[n]',
    lesson: 58,
    example: memoryGraph,
    full: [P(r'תגובת ההלם היא $a^nu[n]$, ולכן היא יציבה רק כש-$|a|<1$.')],
  ),
  Term(
    'frequency-response',
    'תגובת תדר',
    forms: ['תגובת תדר', 'תגובת התדר'],
    short: r'מספר מרוכב לכל תדר: האורך שלו אומר מה קורה לגובה, והזווית שלו מה קורה לפאזה.',
    tex: r'H_S(f)=\sum_k\Delta[k]\,e^{-2\pi fkj}',
    lesson: 60,
    example: meanAmpGraph,
    full: [
      P(r'בציור: האורך $|H_S(f)|$ של $\frac12x[n]+\frac12x[n-1]$.'),
      P(r'קוראים אותה ישר מהנוסחה: במקום $x[n-d]$ כותבים $e^{-2\pi fdj}$.'),
    ],
  ),
  Term(
    'amplitude-response',
    'תגובת האמפליטודה',
    forms: ['תגובת האמפליטודה', 'תגובת אמפליטודה'],
    short: r'פי כמה המערכת מכפילה את הגובה של קוסינוס בתדר $f$. אף פעם לא שלילית.',
    tex: r'c(f)=|H_S(f)|',
    lesson: 60,
    example: meanAmpGraph,
    full: [
      P(r'בציור: $c(f)=\cos(\pi f)$, של הממוצע $\frac12x[n]+\frac12x[n-1]$. תדר $\frac12$ נמחק.'),
    ],
  ),
  Term(
    'phase-response',
    'תגובת הפאזה',
    forms: ['תגובת הפאזה', 'תגובת פאזה'],
    short: r'כמה המערכת מוסיפה לפאזה של קוסינוס בתדר $f$, בתחום $(-\pi,\pi]$.',
    tex: r'\theta(f)=\mathrm{Arg}\,H_S(f)',
    lesson: 60,
    example: meanArgGraph,
    full: [
      P(r'בציור: $\theta(f)=-\pi f$, של הממוצע $\frac12x[n]+\frac12x[n-1]$.'),
      P(r'קפיצה של $\pi$: הגובה עבר דרך 0. קפיצה של $2\pi$: רק חזרה לתחום.'),
    ],
  ),
  Term(
    'low-pass',
    'Low-Pass',
    forms: ['Low-Pass'],
    short: r'מסנן שמעביר תדרים נמוכים ומוחק גבוהים.',
    lesson: 63,
    example: lowPassGraph,
    full: [P(r'בציור מסנן אידאלי. דוגמה אמיתית: $\frac12x[n]+\frac12x[n-1]$, או כל ממוצע נע.')],
  ),
  Term(
    'high-pass',
    'High-Pass',
    forms: ['High-Pass'],
    short: r'מסנן שמעביר תדרים גבוהים ומוחק נמוכים.',
    lesson: 63,
    example: highPassGraph,
    full: [P(r'בציור מסנן אידאלי. דוגמה אמיתית: $\frac12x[n]-\frac12x[n-1]$.')],
  ),
  Term(
    'band-pass',
    'Band-Pass',
    forms: ['Band-Pass'],
    short: r'מסנן שמעביר רק תחום תדרים באמצע.',
    lesson: 63,
    example: bandPassGraph,
    full: [P(r'בציור מסנן אידאלי. דוגמה אמיתית, מ-2026 מועד ב: $\frac12x[n]-\frac12x[n-2]$.')],
  ),
  Term(
    'band-stop',
    'Band-Stop',
    forms: ['Band-Stop'],
    short: r'מסנן שמוחק תחום תדרים באמצע, ומעביר את השאר.',
    lesson: 63,
    example: bandStopGraph,
    full: [
      P(
        r'בציור מסנן אידאלי. דוגמה אמיתית, מ-2025 מועד ב ומ-2026 מועד א: $\frac12x[n]+\frac12x[n-2]$.',
      ),
    ],
  ),
  Term(
    'cutoff',
    'תדר קיטעון',
    forms: ['תדר קיטעון', 'תדר הקיטעון'],
    short: r'התדר $f_c$ שבו המסנן עובר ממעביר למוחק, או להפך.',
    lesson: 63,
    example: movingGraph,
    full: [P(r'בממוצע נע של $N$ דגימות זה האפס הראשון, $f_c=\frac1N$.')],
  ),
  Term(
    'moving-average',
    'ממוצע נע',
    forms: ['ממוצע נע'],
    short: r'כל דגימה מוחלפת בממוצע של $N$ הדגימות האחרונות. זה מסנן שמחליק את האות.',
    tex: r'S(x)[n]=\frac1N\sum_{k=0}^{N-1}x[n-k]',
    lesson: 65,
    example: Stems([
      StemRow(r'x', Sig([3, 0, 3, 0, 3, 0, 6, 3, 6, 3, 6, 3], 0), Role.input),
      StemRow(
        r'S(x)',
        Sig([1.5, 1.5, 1.5, 1.5, 1.5, 1.5, 3, 4.5, 4.5, 4.5, 4.5, 4.5], 0),
        Role.output,
      ),
    ], caption: r'$N=2$: הקפיצות נעלמו, והעלייה נשארה'),
    full: [P(r'בתדר זה Low-Pass, עם אפס ראשון ב-$f=\frac1N$.')],
  ),
];

double _day(double t, List<double> _) => 2 + 1.2 * sin(0.9 * t) + 0.6 * cos(2.1 * t);
double _sine(double t, List<double> _) => sin(2 * pi * t);
double _ripple(double t, List<double> _) => sin(pi * t) + 0.6 * sin(2 * pi * t);
double _byRate(List<double> k) => 1 / k[0];
String _rateSay(List<double> k) =>
    '${short(k[0])} דגימות בכל שנייה, כלומר אחת כל \$\\frac1{${short(k[0])}}\$ שנייה.';
String _nyquistSay(List<double> k) => switch (k[0]) {
  < 2 => 'פחות מ-2: הדגימות מתארות גל אחר, איטי יותר.',
  2 => 'בדיוק 2 לא מספיק: כאן כל הדגימות נפלו על 0.',
  _ => 'יותר מ-2: הדגימות קובעות את הגל.',
};

String _innerSay(List<double> _) => r'$3\cdot1+1\cdot2=5$';

List<Dot> _pair(List<double> k) {
  final re = cos(k[0] * pi), im = sin(k[0] * pi);
  return [
    Dot(re, im, r'e^{\theta j}'),
    Dot(re, -im, r'e^{-\theta j}', Role.system),
    Dot(2 * re, 0, r'\Sigma', Role.output),
  ];
}

Term termById(String id) => terms.firstWhere((t) => t.id == id);

final _formToTerm = {
  for (final t in terms)
    for (final f in t.forms) f: t,
};

/// Any term in running Hebrew, with up to three prefix letters before it, as
/// few as it can: a ה that belongs to the term stays in it.
/// Longest form first, so "תגובת הלם" wins over "הלם".
final termPattern = RegExp(
  '(?<![א-ת])([ובלכמשה]{0,3}?)(${(_formToTerm.keys.toList()..sort((a, b) => b.length - a.length)).map(RegExp.escape).join('|')})(?![א-ת])',
);

Term termOf(RegExpMatch m) => _formToTerm[m[2]]!;

Set<Term> termsIn(String text) => {for (final m in termPattern.allMatches(text)) termOf(m)};
