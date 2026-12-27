import '../dsp.dart';
import '../model.dart';

/// The course's concepts. Order doesn't matter: the longest form wins.
const terms = <Term>[
  Term(
    'convolution',
    'קונבולוציה',
    forms: ['קונבולוציה', 'הקונבולוציה'],
    short: 'פעולה שבונה אות חדש משני אותות: סכום של עותקים מוזזים ומוכפלים של האחד, לפי הדגימות של השני.',
    tex: r'(x_1*x_2)[n]=\sum_{k=-\infty}^{\infty}x_1[k]\,x_2[n-k]',
    lesson: 18,
    full: [
      P(r'לכל $n$ הופכים את $x_2$, מזיזים אותו ל-$n$, כופלים ב-$x_1$ דגימה מול דגימה וסוכמים.'),
      Stems([
        StemRow('x_1', Sig([1, 1, 1, 1], 0), Role.input),
        StemRow('x_2', Sig([1, 1, 1, 1], -2), Role.system),
        StemRow('(x_1*x_2)', Sig([1, 2, 3, 4, 3, 2, 1], -2), Role.output),
      ], caption: 'שני חלונות זהים נותנים משולש'),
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
    full: [
      Stems([
        StemRow(r'\delta', Sig([0, 0, 0, 1, 0, 0, 0], -3), Role.input),
      ]),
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
    full: [P('הסדר לא משנה, כי קונבולוציה היא פעולה חילופית. זה נכון רק למערכות LTI.')],
  ),
  Term(
    'parallel',
    'חיבור במקביל',
    forms: ['חיבור במקביל'],
    short: 'אותו קלט נכנס לשתי מערכות, והפלטים מתחברים. גם תגובות ההלם מתחברות.',
    tex: r'\Delta_{T+S}=\Delta_T+\Delta_S',
    lesson: 56,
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
    full: [
      P('מספר אחד שמחזיק גם גודל וגם זווית. לכן בתיאור לפי תדר הכול כתוב במרוכבים.'),
      Plane(size: 4, dots: [Dot(3, 2, 'z', Role.input, true, true, true)]),
    ],
  ),
  Term(
    'real-part',
    'חלק ממשי',
    forms: ['חלק ממשי', 'חלק הממשי'],
    short: r'ה-$x$ של $z=x+yj$. על המישור זה הרוחב.',
    tex: r'\mathrm{Re}(z)=\tfrac12(z+\bar z)',
    lesson: 1,
    full: [P(r'למשל $\mathrm{Re}(2-j)=2$ ו-$\mathrm{Re}(2j)=0$.')],
  ),
  Term(
    'imaginary-part',
    'חלק מדומה',
    forms: ['חלק מדומה', 'חלק המדומה'],
    short: r'ה-$y$ של $z=x+yj$. זה מספר ממשי, בלי ה-$j$.',
    tex: r'\mathrm{Im}(z)=\tfrac1{2j}(z-\bar z)',
    lesson: 1,
    full: [P(r'למשל $\mathrm{Im}(2-j)=-1$, ולא $-j$.')],
  ),
  Term(
    'conjugate',
    'צמוד',
    forms: ['צמוד'],
    short: 'אותו מספר עם סימן הפוך בחלק המדומה. על המישור: תמונת ראי ביחס לציר הממשי.',
    tex: r'\overline{x+yj}=x-yj,\qquad z\bar z=|z|^2',
    lesson: 2,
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
    full: [P('מתחלק על כפל, חילוק וחזקה. לא על חיבור.'), M(r'|zw|=|z||w|\qquad|z^n|=|z|^n')],
  ),
  Term(
    'plane',
    'המישור המרוכב',
    forms: ['מישור מרוכב', 'מישור המרוכב'],
    short: r'המישור שבו $x+yj$ הוא הנקודה $(x,y)$: ממשי לרוחב, מדומה לגובה.',
    tex: r'x+yj\ \leftrightarrow\ (x,y)',
    lesson: 3,
    full: [
      Plane(
        size: 4,
        dots: [Dot(-2, 3, '-2+3j', Role.input, true, false, true), Dot(0, -2, '-2j', Role.output)],
      ),
    ],
  ),
  Term(
    'argument',
    'ארגומנט',
    forms: ['ארגומנט'],
    short: r'הזווית של מספר מרוכב עם הצד החיובי של הציר הממשי, תמיד בתחום $(-\pi,\pi]$.',
    tex: r'\mathrm{Arg}(z)\in(-\pi,\pi]',
    lesson: 3,
    full: [
      P(r'בצד ימין: $\arctan\frac yx$. בצד שמאל מתקנים ב-$\pi$: מוסיפים למעלה, מחסירים למטה.'),
      P(r'ל-0 אין ארגומנט.'),
    ],
  ),
  Term(
    'polar',
    'הצגה מעריכית',
    forms: ['הצגה מעריכית', 'הצגה המעריכית', 'הצגה ראשית', 'הצגה הראשית', 'צורה מעריכית'],
    short: r'כתיבה לפי גודל וזווית. ההצגה היא הראשית כשהזווית בתחום $(-\pi,\pi]$.',
    tex: r'z=|z|\,e^{j\,\mathrm{Arg}(z)}',
    lesson: 4,
    full: [P('נוחה לכפל, לחילוק ולחזקות: הגדלים נכפלים והזוויות מתחברות.')],
  ),
  Term(
    'cartesian',
    'הצגה קרטזית',
    forms: ['הצגה קרטזית', 'צורה קרטזית', 'קרטזית'],
    short: r'הכתיבה $x+yj$, לפי רוחב וגובה.',
    tex: r'z=x+yj',
    lesson: 4,
    full: [P('נוחה לחיבור ולחיסור.')],
  ),
  Term(
    'euler',
    'נוסחת אוילר',
    forms: ['נוסחת אוילר'],
    short: r'$e^{\theta j}$ הוא הנקודה בזווית $\theta$ על מעגל היחידה.',
    tex: r'e^{\theta j}=\cos\theta+j\sin\theta',
    lesson: 5,
    full: [
      Plane(
        size: 1.5,
        circle: 1,
        dots: [Dot(0.7071, 0.7071, r'e^{\theta j}', Role.input, true, true, true)],
      ),
    ],
  ),
  Term(
    'inverse-euler',
    'אוילר ההפוכה',
    forms: ['אוילר הפוכה', 'אוילר ההפוכה'],
    short: 'כתיבה של קוסינוס וסינוס כסכום של שתי מעריכיות מרוכבות.',
    tex: r'\cos\theta=\tfrac{e^{\theta j}+e^{-\theta j}}2\qquad\sin\theta=\tfrac{e^{\theta j}-e^{-\theta j}}{2j}',
    lesson: 5,
    full: [P('הצעד הראשון בכל שאלת טור פורייה: מציבים, פותחים סוגריים ואוספים זוגות.')],
  ),
  Term(
    'roots',
    'שורשי יחידה',
    forms: ['שורשי יחידה', 'שורשי היחידה', 'שורש יחידה'],
    short: r'כל הפתרונות של $z^N=1$: $N$ נקודות במרווחים שווים על מעגל היחידה.',
    tex: r'z_k=e^{\frac{2\pi k}Nj},\qquad\sum_{k=0}^{N-1}z_k=0',
    lesson: 6,
    full: [
      Plane(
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
      P(r'הסכום שלהם הוא 0 לכל $N\ge2$. על זה בנוי ה-DFT.'),
    ],
  ),
  Term(
    'continuous',
    'אות רציף',
    forms: ['אות רציף', 'אות הרציף'],
    short: r'אות שמוגדר לכל רגע $t$. כותבים אותו עם סוגריים עגולים, $x(t)$.',
    tex: r'x(t),\qquad t\in\mathbb R',
    lesson: 8,
    full: [P('למשל טמפרטורה או מתח. כדי לשמור אותו במחשב דוגמים אותו.')],
  ),
  Term(
    'discrete',
    'אות בדיד',
    forms: ['אות בדיד'],
    short: r'סדרה של מספרים, $x[n]$, שמוגדרת רק ל-$n$ שלם.',
    tex: r'x[n],\qquad n\in\mathbb Z',
    lesson: 8,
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
    full: [P(r'בקצב $48\,\mathrm{kHz}$ המרווח הוא $\frac1{48000}$ שנייה.')],
  ),
  Term(
    'sampling-rate',
    'קצב הדגימה',
    forms: ['קצב הדגימה', 'קצב דגימה'],
    short: 'כמה דגימות נלקחות בכל שנייה, בהרץ.',
    tex: r'f_s=\frac1{T_s}',
    lesson: 8,
    full: [P('כדי שאפשר יהיה לשחזר את האות, הקצב חייב להיות גבוה מקצב נייקוויסט.')],
  ),
  Term(
    'nyquist',
    'קצב נייקוויסט',
    forms: ['קצב נייקוויסט'],
    short: r'פי 2 מהתדר הגבוה ביותר באות. צריך לדגום מהר ממנו, ממש יותר.',
    tex: r'f_s>2B',
    lesson: 9,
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
    full: [P(r'מינוס לפני סינוס לא נכנס לאמפליטודה. הוא מוסיף $\pi$ לפאזה.')],
  ),
  Term(
    'frequency',
    'תדר',
    forms: ['תדר', 'תדרים', 'תדירות'],
    short: 'כמה מחזורים שלמים יש בשנייה, בהרץ.',
    tex: r'f=\frac1T',
    lesson: 10,
    full: [
      P(r'קוראים אותו מהמקדם של $t$: מחלקים ב-$2\pi$. ב-$\sin(2t)$ התדר הוא $\frac1\pi$, לא 2.'),
    ],
  ),
  Term(
    'phase',
    'פאזה',
    forms: ['פאזה', 'פאזות'],
    short: r'הזווית שבה הגל מתחיל, בתחום $(-\pi,\pi]$. פאזה חיובית מזיזה את הגל שמאלה.',
    tex: r'\varphi=-2\pi ft_0',
    lesson: 10,
    full: [
      P(
        r'$t_0$ הוא המקום שבו הסינוס חוצה את האפס בעלייה. ההזזה בשניות היא $\frac{|\varphi|}{2\pi f}$.',
      ),
    ],
  ),
  Term(
    'period',
    'מחזור',
    forms: ['מחזור', 'מחזורים'],
    short: 'הזמן הקצר ביותר שאחריו האות חוזר על עצמו.',
    tex: r'x(t+T)=x(t),\qquad T=\frac1f',
    lesson: 12,
    full: [P('בגרף: המרחק בין שני שיאים סמוכים. בין שני חיתוכים סמוכים עם הציר יש רק חצי מחזור.')],
  ),
  Term(
    'dc',
    'DC',
    forms: ['DC'],
    short: 'אות קבוע, או החלק הקבוע של אות. זה הממוצע שלו, והוא יושב בתדר 0.',
    tex: r'a=a\cos(2\pi\cdot0\cdot t)',
    lesson: 12,
    full: [P('השם בא מזרם ישר, direct current.')],
  ),
  Term(
    'causal-signal',
    'אות סיבתי',
    forms: ['אות סיבתי', 'אותות סיבתיים'],
    short: r'אות ששווה 0 לכל $n<0$.',
    tex: r'x[n]=0\ \text{ if }\ n<0',
    lesson: 8,
    full: [P(r'כפל ב-$u[n]$ הופך כל אות לסיבתי. קונבולוציה של שני אותות סיבתיים היא סיבתית.')],
  ),
  Term(
    'duration',
    'משך סופי',
    forms: ['משך סופי', 'משכו', 'משכה'],
    short: 'מספר הדגימות מהראשונה ששונה מאפס ועד האחרונה, כולל שתיהן.',
    tex: r'N_2-N_1+1',
    lesson: 8,
    full: [P(r'אות שחי בקטע $[-3,4]$ נמשך 8 דגימות.')],
  ),
  Term(
    'shift',
    'הזזה בזמן',
    forms: ['הזזה', 'הזזות'],
    short: r'$x[n-a]$ הוא אותו אות, $a$ דגימות ימינה.',
    tex: r'\hat x_a[n]=x[n-a]',
    lesson: 14,
    full: [
      Stems([
        StemRow('x', Sig([1, 2, 3], 0), Role.input),
        StemRow(r'\hat x_2', Sig([1, 2, 3], 2), Role.output),
      ]),
      P(r'זה גם $x*\hat\delta_a$.'),
    ],
  ),
  Term(
    'step',
    'מדרגת יחידה',
    forms: ['מדרגת יחידה', 'מדרגה', 'מדרגות'],
    short: r'0 לפני $n=0$, ו-1 מ-$n=0$ והלאה.',
    tex: r'u[n]=\begin{cases}1&n\ge0\\0&n<0\end{cases}',
    lesson: 15,
    full: [
      Graph(
        [Trace('u[n]', Role.input, _step, every: everyOne)],
        x: Ruler(-3, 6, name: 'n'),
        y: Ruler(0, 1),
      ),
      P(r'$\delta=u-\hat u_1$.'),
    ],
  ),
  Term(
    'window',
    'חלון (אות מלבני)',
    forms: ['אות מלבני', 'חלון', 'חלונות'],
    short: r'1 בכל הקטע $[a,b]$ ו-0 מחוצה לו. כפל בו חותך קטע מאות.',
    tex: r'\mathrm{rect}_a^b=\hat u_a-\hat u_{b+1}',
    lesson: 15,
    full: [
      Stems([
        StemRow(r'\mathrm{rect}_{-1}^3', Sig([1, 1, 1, 1, 1], -1), Role.input),
      ]),
      P(r'יש בו $b-a+1$ דגימות.'),
    ],
  ),
  Term(
    'geometric',
    'טור הנדסי',
    forms: ['טור הנדסי', 'סכום הנדסי', 'טורים הנדסיים'],
    short: 'סכום שבו כל איבר הוא הקודם כפול אותה מנה. האינסופי שווה לאיבר הראשון חלקי 1 פחות המנה.',
    tex: r'\sum_{k=m}^{\infty}q^k=\frac{q^m}{1-q}\qquad|q|<1',
    lesson: 17,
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
    full: [P('באות מרוכב הערך המוחלט הכרחי. הזזה לא משנה את האנרגיה.')],
  ),
  Term(
    'triangle',
    'אות משולש',
    forms: ['אות משולש'],
    short: 'מה שיוצא מקונבולוציה של שני חלונות באותו אורך.',
    tex: r'\{\underset{\uparrow}{1},1,1\}*\{\underset{\uparrow}{1},1,1\}=\{\underset{\uparrow}{1},2,3,2,1\}',
    lesson: 20,
    full: [P('הגובה הוא אורך החלון. כשהאורכים שונים יוצא טרפז.')],
  ),
  Term(
    'spectrum',
    'ספקטרום',
    forms: ['ספקטרום'],
    short: 'הרשימה של כל הגלים שמרכיבים את האות: לכל תדר, האמפליטודה והפאזה שלו.',
    tex: r'(a_k,f_k,\varphi_k)',
    lesson: 31,
    full: [
      P(
        'מציירים אותו בשני גרפים מעל ציר התדר, אחד לאמפליטודה ואחד לפאזה. הוא קובע את האות לגמרי, ולכל אות יש רק אחד.',
      ),
      P('באות דגום מקבלים אותו מה-DFT.'),
    ],
  ),
  Term(
    'fourier-series',
    'פיתוח לטור פורייה',
    forms: ['פיתוח לטור פורייה', 'טור פורייה', 'משפט פורייה'],
    short: 'כתיבה של אות מחזורי כסכום של קבוע וקוסינוסים. לכל אות מחזורי חלק למקוטעין יש בדיוק פיתוח אחד.',
    tex: r'x(t)=a_0+\sum_{k=1}^{M}a_k\cos(2\pi f_kt+\varphi_k)',
    lesson: 31,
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
    full: [P('רציף למקוטעין מדבר על האות עצמו. חלק למקוטעין דורש את זה גם מהנגזרת.')],
  ),
  Term(
    'harmonic',
    'הרמוניה',
    forms: ['הרמוניה', 'הרמוניות'],
    short: 'כל אחד מהגלים בטור פורייה, חוץ מהקבוע.',
    tex: r'a_k\cos(2\pi f_kt+\varphi_k)',
    lesson: 33,
    full: [
      P(
        'באות מחזורי התדרים של ההרמוניות הם כפולות שלמות של תדר אחד, ולכן צליל עשיר בהרמוניות עדיין נשמע כתו אחד.',
      ),
    ],
  ),
  Term(
    'gibbs',
    'תופעת גיבס',
    forms: ['תופעת גיבס', 'גיבס'],
    short: 'ליד קפיצה, סכום סופי של גלים חורג מהאות בכ-9 אחוזים מגובה הקפיצה. עוד גלים מצרים את הזיז, אבל לא מנמיכים אותו.',
    lesson: 32,
    full: [
      P(
        'בכל נקודה קבועה שאינה הקפיצה הטור עדיין מתכנס לאות, כי הזיז מתקרב אל הקפיצה ועובר את הנקודה.',
      ),
    ],
  ),
  Term(
    'clipping',
    'קיטום',
    forms: ['קיטום'],
    short: 'חיתוך של ערכים שחורגים מהתחום שהמערכת מקבלת. מה שנחתך אבד, והצורה התעוותה.',
    tex: r'x(t)\to\max\{-1,\min\{1,x(t)\}\}',
    lesson: 33,
    full: [P('היסט DC מקרב את האות לאחד הגבולות וגורם לקיטום מוקדם. מורידים אותו לפני שמגבירים.')],
  ),
  Term(
    'gcd',
    'gcd',
    forms: ['gcd', 'מחלק המשותף הגדול ביותר'],
    short: 'המספר הגדול ביותר שנכנס מספר שלם של פעמים בכל המספרים. מוגדר גם לשברים.',
    tex: r'\gcd\big(\tfrac8{15},\tfrac6{15}\big)=\tfrac{\gcd(8,6)}{15}=\tfrac2{15}',
    lesson: 34,
    full: [P('בסכום של גלים, ה-gcd של התדרים הוא התדר של האות כולו, וההופכי שלו הוא המחזור.')],
  ),
  Term(
    'rational',
    'מספר רציונלי',
    forms: ['רציונלי', 'רציונליים'],
    short: r'מספר שאפשר לכתוב כשבר של שני שלמים. $\pi$ ו-$\sqrt2$ הם לא כאלה.',
    lesson: 34,
    full: [
      P(r'גם $\frac{\sqrt2}{3\sqrt2}$ רציונלי, כי השורש מצטמצם. בודקים את היחס ולא כל מספר לבדו.'),
    ],
  ),
];

double _step(double n, List<double> _) => n >= 0 ? 1 : 0;

Term termById(String id) => terms.firstWhere((t) => t.id == id);

final _formToTerm = {
  for (final t in terms)
    for (final f in t.forms) f: t,
};

/// Any term in running Hebrew, with up to three prefix letters before it.
/// Longest form first, so "תגובת הלם" wins over "הלם".
final termPattern = RegExp(
  '(?<![א-ת])([ובלכמשה]{0,3})(${(_formToTerm.keys.toList()..sort((a, b) => b.length - a.length)).map(RegExp.escape).join('|')})(?![א-ת])',
);

Term termOf(RegExpMatch m) => _formToTerm[m[2]]!;

Set<Term> termsIn(String text) => {for (final m in termPattern.allMatches(text)) termOf(m)};
