import '../dsp.dart';
import '../model.dart';
import 'ch06_fourier.dart';
import 'ch08_leakage.dart';
import 'ch09_systems.dart';
import 'ch10_response.dart';

const _root3 = 1.7320508075688772;
const _f = Ruler(0, 0.5, step: 0.125, frac: true, name: 'f');
const _unit = Ruler(0, 1, step: 0.25, frac: true);
const _halfTurn = Ruler(-0.5, 0.5, step: 0.25, pi: true);
const _omega = Ruler(-1, 1, step: 0.5, name: 'ω/π');
const _turn = Ruler(-1, 1, step: 0.5, pi: true);

double _four(double f, List<double> _) => exam26Amp(f, const [4]);
double _ten(double f, List<double> _) => exam26Amp(f, const [10]);
double _quarter(List<double> _) => 1 / 4;
double _tenth(List<double> _) => 1 / 10;

/// 2025 ב 2 and 2026 א 2 are the same question, word for word.
const _plusGiven = <Block>[P('נתון מסנן ה-FIR הבא:'), M(r'S(x)[n]=\tfrac12x[n]+\tfrac12x[n-2]')];
const _filterAsk = r'לשרטט (אמפליטודה ופאזה) את תגובת התדר של $S$ בטווח $f\in[0,\frac12]$.';
const _kindAsk = 'מהו סוג המסנן: Low-Pass או High-Pass או Band-Pass או Band-Stop? לנמק.';
const _plusParts = <Part>[
  Part('א', 24, _filterAsk, [
    Steps([
      Step('תגובת ההלם, ישר מהנוסחה:', r'\Delta_S=\{\underset{\uparrow}{\tfrac12},0,\tfrac12\}'),
      Step(
        'מציבים בהגדרה:',
        r'H_S(f)=\sum_k\Delta_S[k]e^{-2\pi fkj}=\tfrac12+\tfrac12e^{-4\pi fj}',
      ),
      Step(
        r'מוציאים החוצה חצי מהסיבוב, $e^{-2\pi fj}$:',
        r'H_S(f)=e^{-2\pi fj}\cdot\frac{e^{2\pi fj}+e^{-2\pi fj}}2',
      ),
      Step('השבר הוא קוסינוס, לפי אוילר ההפוכה:', r'H_S(f)=\cos(2\pi f)\,e^{-2\pi fj}'),
      Step(r'**אמפליטודה.** $|e^{-2\pi fj}|=1$, ולכן', r'c(f)=|\cos(2\pi f)|'),
      Step(
        r'**פאזה, לפני $\frac14$.** כש-$0\le f<\frac14$ הקוסינוס חיובי, והזווית היא זו של המעריכית:',
        r'\theta(f)=-2\pi f',
      ),
      Step(
        r'**פאזה, אחרי $\frac14$.** כש-$\frac14<f\le\frac12$ הקוסינוס שלילי. $-1=e^{\pi j}$, ולכן מוסיפים $\pi$, וזה נשאר בקטע $(-\pi,\pi]$:',
        r'\theta(f)=\pi-2\pi f',
      ),
      Step(r'ב-$f=\frac14$ עצמו $H_S=0$, ולאפס אין זווית. מסמנים שני עיגולים ריקים.'),
    ]),
    Graph([Trace('c(f)', Role.system, plusAmp)], x: _f, y: _unit),
    Graph([plusPhase], x: _f, y: _halfTurn),
    Grid([
      [r'$f$', '0', r'$\frac18$', r'$\frac14$', r'$\frac38$', r'$\frac12$'],
      [r'$c$', '1', r'$\frac{\sqrt2}2$', '0', r'$\frac{\sqrt2}2$', '1'],
      [r'$\theta$', '0', r'$-\frac\pi4$', 'אין', r'$\frac\pi4$', '0'],
    ]),
  ]),
  Part('ב', 10, _kindAsk, [
    Steps([
      Step(
        'קוראים את הגובה בקצוות ובאמצע:',
        r'c(0)=1\qquad c\big(\tfrac14\big)=0\qquad c\big(\tfrac12\big)=1',
      ),
      Step(
        r'התדרים הנמוכים והגבוהים עוברים בלי שינוי כמעט, והתדרים שסביב $\frac14$ נחסמים. זה **Band-Stop**.',
      ),
      Step(r'בדיקה בזמן: ב-$f=\frac14$ דגימות במרחק 2 הן הפוכות, $x[n-2]=-x[n]$, והממוצע שלהן 0.'),
    ]),
  ]),
];

const papers = <Paper>[
  Paper('24b', '2024, מועד ב', [
    Problem(
      1,
      scans: [Shot('x24b_q1', 'מבחן 2024 מועד ב, שאלה 1')],
      given: [
        P(r'תהי $S$ מערכת בזמן בדיד, המוגדרת בנוסחה הרקורסיבית'),
        M(r'S(x)[n]=\tfrac12S(x)[n-1]\,u[n-1]+x[n]'),
        P(r'($u[n]$ הוא אות מדרגת היחידה.)'),
      ],
      fix: r'מודפס $u[n-2]$, וצריך להיות $u[n-1]$. בלי התיקון סעיף ד לא נכון, ולכן פותרים עם $u[n-1]$.',
      parts: [
        Part('א', 9, r'לחשב את $S(u)[n]$, ולשרטט אותו בטווח $n\in[-4,4]$.', [
          Steps([
            Step(
              r'הגורם $u[n-1]$ הוא 0 עד $n=0$ ו-1 מ-$n=1$. לכן עבור $n<0$ גם הרקורסיה וגם הקלט הם 0, והפלט 0.',
            ),
            Step(r'ב-$n=0$ הרקורסיה עוד כבויה, ונשאר הקלט:', r'S(u)[0]=u[0]=1'),
            Step(
              r'מ-$n=1$ כל פלט הוא חצי מהקודם ועוד 1:',
              r'S(u)[1]=\tfrac12\cdot1+1=\tfrac32\qquad S(u)[2]=\tfrac12\cdot\tfrac32+1=\tfrac74',
            ),
            Step(
              'וממשיכים:',
              r'S(u)[3]=\tfrac12\cdot\tfrac74+1=\tfrac{15}8\qquad S(u)[4]=\tfrac12\cdot\tfrac{15}8+1=\tfrac{31}{16}',
            ),
          ]),
          Stems([
            StemRow('S(u)', Sig([0, 0, 0, 0, 1, 1.5, 1.75, 1.875, 1.9375], -4), Role.output),
          ], tall: true),
          P(
            r'מי שפתר בדיוק כמו שמודפס, עם $u[n-2]$, קיבל $1,1,\frac32,\frac74,\frac{15}8$. גם זה חישוב נכון, של המערכת המודפסת.',
          ),
        ]),
        Part('ב', 9, r'לחשב את $S(u)[n]$ לכל $n\ge0$, ולהוכיח את הטענה באינדוקציה על $n$.', [
          Steps([
            Step(
              r'המרחק של הערכים מ-2 הוא $1,\frac12,\frac14,\frac18,\frac1{16}$, ולכן טוענים שלכל $n\ge0$:',
              r'S(u)[n]=2-\frac1{2^n}',
            ),
            Step(r'**בסיס.** עבור $n=0$ הנוסחה נותנת $2-1=1$, וזה $S(u)[0]$ מסעיף א.'),
            Step(r'**הנחת האינדוקציה.** נניח שעבור $n\ge0$ מסוים $S(u)[n]=2-2^{-n}$.'),
            Step(
              r'**צעד.** $n+1\ge1$, ולכן $u[(n+1)-1]=1$ וגם $u[n+1]=1$. מציבים בהגדרת המערכת:',
              r'S(u)[n+1]=\tfrac12S(u)[n]+1=\tfrac12\Big(2-\frac1{2^n}\Big)+1',
            ),
            Step('פותחים סוגריים:', r'S(u)[n+1]=1-\frac1{2^{n+1}}+1=2-\frac1{2^{n+1}}'),
            Step(r'זו הטענה עבור $n+1$. לכן היא נכונה לכל $n\ge0$.'),
          ]),
        ]),
        Part('ג', 8, r'לחשב את תגובת ההלם $\Delta[n]$ של $S$, ולשרטט אותה בטווח $n\in[-4,4]$.', [
          Steps([
            Step(r'מכניסים $x=\delta$. עבור $n<0$ הכול 0, וב-$n=0$:', r'\Delta[0]=\delta[0]=1'),
            Step(
              r'מ-$n=1$ הקלט הוא 0, והפלט הוא חצי מהקודם:',
              r'\Delta[n]=\tfrac12\Delta[n-1]\qquad n\ge1',
            ),
            Step(
              r'זו סדרה הנדסית שמתחילה ב-1. עבור $n<0$ היא 0, ולכן כותבים את שני המקרים יחד:',
              r'\Delta[n]=\frac1{2^n}u[n]',
            ),
          ]),
          Graph(
            [Trace(r'\Delta[n]', Role.system, halves, every: everyOne)],
            x: Ruler(-4, 4, name: 'n'),
            y: Ruler(0, 1, step: 0.25, frac: true),
          ),
          P(
            r'בדיקה: $1+\frac12+\frac14=\frac74$, וזה באמת $S(u)[2]$. תגובה למדרגה היא סכום מצטבר.',
          ),
        ]),
        Part(
          'ד',
          9,
          r'בהנחה ש-$S$ היא מערכת LTI (אין צורך להוכיח), להוכיח ש-$S(x)[n]=\sum_{k=0}^{\infty}\frac1{2^k}x[n-k]$.',
          [
            Steps([
              Step(
                'במערכת LTI הפלט הוא קונבולוציה של הקלט עם תגובת ההלם:',
                r'S(x)[n]=(\Delta*x)[n]=\sum_{k=-\infty}^{\infty}\Delta[k]\,x[n-k]',
              ),
              Step(
                'מציבים את תגובת ההלם מסעיף ג:',
                r'S(x)[n]=\sum_{k=-\infty}^{\infty}\frac1{2^k}u[k]\,x[n-k]',
              ),
              Step(
                r'$u[k]=0$ לכל $k<0$, ולכן המחוברים האלה נעלמים. לכל $k\ge0$ מתקיים $u[k]=1$:',
                r'S(x)[n]=\sum_{k=0}^{\infty}\frac1{2^k}x[n-k]',
              ),
            ]),
          ],
        ),
      ],
      lessons: [54, 58],
    ),
    Problem(
      2,
      scans: [Shot('x24b_q2', 'מבחן 2024 מועד ב, שאלה 2')],
      given: [
        P(r'תהי $S$ מערכת LTI בזמן בדיד, שתגובת ההלם שלה היא'),
        M(r'\Delta[n]=\tfrac12\delta[n]+\delta[n-1]+\tfrac12\delta[n-2]'),
      ],
      parts: [
        Part('א', 7, 'לשרטט את תגובת ההלם של המערכת.', [
          P(r'$\delta[n-a]$ הוא דגימה אחת של 1 במקום $a$. לכן יש שלוש דגימות, במקומות 0, 1, 2:'),
          M(r'\Delta=\{\underset{\uparrow}{\tfrac12},1,\tfrac12\}'),
          Stems([
            StemRow(r'\Delta', Sig([0, 0, 0.5, 1, 0.5, 0, 0], -2), Role.system),
          ], tall: true),
        ]),
        Part('ב', 7, r'לחשב את תגובת התדר של $S$.', [
          Steps([
            Step(
              'לפי ההגדרה:',
              r'H(\omega)=\sum_k\Delta[k]e^{-\omega kj}=\tfrac12+e^{-\omega j}+\tfrac12e^{-2\omega j}',
            ),
            Step(
              r'הדגימות סימטריות סביב 1, ולכן מוציאים החוצה $e^{-\omega j}$:',
              r'H(\omega)=e^{-\omega j}\Big(\tfrac12e^{\omega j}+1+\tfrac12e^{-\omega j}\Big)',
            ),
            Step(
              r'בסוגריים $\cos\omega$ לפי אוילר ההפוכה:',
              r'H(\omega)=(1+\cos\omega)\,e^{-\omega j}',
            ),
          ]),
        ]),
        Part('ג', 7, r'לשרטט את ספקטרום האמפליטודה בטווח $\omega\in(-\pi,\pi]$.', [
          Steps([
            Step(
              r'$|e^{-\omega j}|=1$, ו-$1+\cos\omega\ge0$ תמיד, ולכן אפשר להוריד את הערך המוחלט:',
              r'|H(\omega)|=1+\cos\omega',
            ),
            Step(
              r'נקודות לציור: 2 ב-$\omega=0$, 1 ב-$\omega=\pm\frac\pi2$, ו-0 כשמתקרבים ל-$\pm\pi$.',
            ),
          ]),
          Graph([Trace(r'|H(\omega)|', Role.system, omegaAmp)], x: _omega, y: Ruler(0, 2)),
        ]),
        Part('ד', 7, r'לשרטט את ספקטרום הפאזה בטווח $\omega\in(-\pi,\pi]$.', [
          Steps([
            Step(
              r'$1+\cos\omega$ חיובי לכל $\omega\in(-\pi,\pi)$, ולכן הזווית היא של המעריכית בלבד:',
              r'\mathrm{Arg}\,H(\omega)=-\omega',
            ),
            Step(r'$-\omega$ כבר בקטע $(-\pi,\pi]$, ולכן אין קיפול ואין קפיצות. יוצא קו ישר.'),
            Step(r'ב-$\omega=\pi$ מתקיים $H(\pi)=0$, ושם הפאזה לא מוגדרת. מסמנים עיגול ריק.'),
          ]),
          Graph(
            [Trace(r'\mathrm{Arg}\,H(\omega)', Role.system, omegaArg, holes: omegaHoles)],
            x: _omega,
            y: _turn,
          ),
        ]),
        Part(
          'ה',
          7,
          r'יהי $x$ אות שהתגובה אליו היא $S(x)=\delta$. לחשב את $\mathcal F_x\big(\frac\pi4\big)$, ולהציג בצורה $a+bj$.',
          [
            Steps([
              Step(
                r'$S(x)=\Delta*x$, וקונבולוציה בזמן היא כפל בתדר. להלם יש 1 בכל תדר:',
                r'H(\omega)\,\mathcal F_x(\omega)=\mathcal F_\delta(\omega)=1',
              ),
              Step(
                r'$H\big(\frac\pi4\big)\ne0$, ולכן אפשר לחלק:',
                r'\mathcal F_x\big(\tfrac\pi4\big)=\frac1{\big(1+\frac{\sqrt2}2\big)e^{-\frac\pi4j}}=\frac{2}{2+\sqrt2}\,e^{\frac\pi4j}',
              ),
              Step(
                'מכפילים בצמוד של המכנה כדי להיפטר מהשורש:',
                r'\frac2{2+\sqrt2}=\frac{2(2-\sqrt2)}{4-2}=2-\sqrt2',
              ),
              Step(
                r'מציבים $e^{\frac\pi4j}=\frac{\sqrt2}2(1+j)$:',
                r'(2-\sqrt2)\cdot\tfrac{\sqrt2}2(1+j)=(\sqrt2-1)(1+j)',
              ),
            ]),
            M(r'\mathcal F_x\big(\tfrac\pi4\big)=(\sqrt2-1)+(\sqrt2-1)j\approx0.414+0.414j'),
          ],
        ),
      ],
      lessons: [60, 65],
    ),
    Problem(
      3,
      scans: [Shot('x24b_q3', 'מבחן 2024 מועד ב, שאלה 3')],
      given: [
        P(r'נתון האות בזמן רציף $x(t)$ הבא:'),
        Graph(
          [Trace('x(t)', Role.input, sawtooth)],
          x: Ruler(-4, 4, pi: true, name: 't'),
          y: Ruler(-0.5, 0.5, step: 0.25, pi: true),
        ),
        P(r'בכפולות של $2\pi$ ערך האות הוא 0.'),
      ],
      parts: [
        Part('א', 25, r'להוכיח כי **לכל** $t$ מתקיים $x(t)=\sum_{n=1}^{\infty}\frac{\sin(nt)}n$.', [
          Steps([
            Step(
              r'קוראים מהציור: המחזור $T=2\pi$, ובקטע $(0,2\pi)$ האות הוא קו ישר מ-$\frac\pi2$ ל-$-\frac\pi2$:',
              r'x(t)=\frac{\pi-t}2',
            ),
            Step(
              r'האות אי-זוגי, $x(-t)=-x(t)$. לכן הממוצע 0 וכל מקדמי הקוסינוס 0. נשארים הסינוסים, עם $\frac2{2\pi}\cdot\frac12=\frac1{2\pi}$ לפני האינטגרל:',
              r'B_n=\frac1{2\pi}\int_0^{2\pi}(\pi-t)\sin(nt)\,dt',
            ),
            Step(
              r'אינטגרציה בחלקים. הנגזרת של $\pi-t$ היא $-1$, והאינטגרל של $\sin(nt)$ הוא $-\frac{\cos(nt)}n$. יוצא:',
              r'\Big[{-}(\pi-t)\frac{\cos(nt)}n\Big]_0^{2\pi}-\int_0^{2\pi}\frac{\cos(nt)}n\,dt',
            ),
            Step(
              r'בסוגריים $\cos(2\pi n)=\cos0=1$. ב-$2\pi$ יוצא $\frac\pi n$ וב-0 יוצא $-\frac\pi n$:',
              r'\frac\pi n-\Big({-}\frac\pi n\Big)=\frac{2\pi}n',
            ),
            Step(
              r'האינטגרל שנשאר הוא של קוסינוס על $n$ מחזורים שלמים, ולכן 0. מכאן:',
              r'B_n=\frac1{2\pi}\cdot\frac{2\pi}n=\frac1n',
            ),
            Step(
              r'**בין הקפיצות.** האות גזיר ברציפות למקוטעין, ולכן לפי משפט פורייה הטור שווה ל-$x(t)$ בכל נקודה שבה $x$ רציף.',
            ),
            Step(
              r'**על הקפיצות.** ב-$t=2\pi m$ כל מחובר הוא $\frac{\sin(2\pi mn)}n=0$, ולכן הטור שווה 0. גם $x(2\pi m)=0$ לפי הציור. לכן השוויון נכון **לכל** $t$.',
            ),
          ]),
          P('הצעד האחרון הוא מה שהמילה "לכל" בשאלה מבקשת. בלעדיו ההוכחה לא שלמה.'),
        ]),
        Part(
          'ב',
          10,
          r'להיעזר בסעיף א, ולחשב את סכום הטור $1-\frac13+\frac15-\frac17+\frac19-\dots$',
          [
            Steps([
              Step(
                r'מחפשים $t$ שבו $\sin(nt)$ עובר על $1,0,-1,0$ וחוזר. זה $t=\frac\pi2$. צד ימין:',
                r'\sum_{n=1}^{\infty}\frac{\sin(\frac{\pi n}2)}n=1-\tfrac13+\tfrac15-\tfrac17+\tfrac19-\dots',
              ),
              Step(
                r'$\frac\pi2$ נמצאת בקטע $(0,2\pi)$. צד שמאל:',
                r'x\big(\tfrac\pi2\big)=\frac{\pi-\frac\pi2}2=\frac\pi4',
              ),
              Step(r'לפי סעיף א הצדדים שווים, ולכן סכום הטור הוא $\frac\pi4$.'),
            ]),
          ],
        ),
      ],
      lessons: [32, 35],
    ),
  ]),
  Paper('25a', '2025, מועד א', [
    Problem(
      1,
      scans: [Shot('x25a_q1', 'מבחן 2025 מועד א, שאלה 1')],
      given: [
        P('נתון האות בזמן רציף'),
        M(r'x(t)=\sin\big(\pi t+\tfrac\pi4\big)\cos\big(\tfrac\pi4t-\tfrac\pi2\big)'),
      ],
      parts: [
        Part('א', 8, r'להוכיח ש-$x(t)$ מחזורי עם מחזור $T=8\ \mathrm{sec}$.', [
          Steps([
            Step(
              r'מציבים $t+8$ בסינוס. $8\pi$ הם ארבעה סיבובים שלמים, ולכן הוא לא משתנה:',
              r'\sin\big(\pi(t+8)+\tfrac\pi4\big)=\sin\big(\pi t+\tfrac\pi4+8\pi\big)',
            ),
            Step(
              r'בקוסינוס יוצא סיבוב שלם אחד, $2\pi$, וגם הוא לא משתנה:',
              r'\cos\big(\tfrac\pi4(t+8)-\tfrac\pi2\big)=\cos\big(\tfrac\pi4t-\tfrac\pi2+2\pi\big)',
            ),
            Step(r'שני הגורמים לא השתנו, ולכן גם המכפלה: $x(t+8)=x(t)$ לכל $t$.'),
            Step(
              r'**אין מחזור קטן יותר.** בסעיף ב רואים שהתדרים הם $\frac38$ ו-$\frac58$, והמחזור הקטן ביותר הוא 1 חלקי ה-gcd שלהם:',
              r'\gcd\big(\tfrac38,\tfrac58\big)=\tfrac18\ \Rightarrow\ T=8',
            ),
          ]),
        ]),
        Part('ב', 9, r'להיעזר בזהויות טריגונומטריות, ולמצוא את הפיתוח של $x(t)$ לטור פורייה.', [
          Steps([
            Step(
              'הזהות למכפלה של סינוס בקוסינוס:',
              r'\sin A\cos B=\tfrac12\big(\sin(A+B)+\sin(A-B)\big)',
            ),
            Step(
              'מחברים ומחסירים את הזוויות, כולל הפאזות:',
              r'A+B=\tfrac{5\pi}4t-\tfrac\pi4\qquad A-B=\tfrac{3\pi}4t+\tfrac{3\pi}4',
            ),
            Step(
              'מציבים:',
              r'x(t)=\tfrac12\sin\big(\tfrac{5\pi}4t-\tfrac\pi4\big)+\tfrac12\sin\big(\tfrac{3\pi}4t+\tfrac{3\pi}4\big)',
            ),
            Step(
              r'עוברים לקוסינוסים, $\sin\alpha=\cos\big(\alpha-\frac\pi2\big)$, וכותבים כל תדר כ-$2\pi f$:',
              r'x(t)=\tfrac12\cos\big(2\pi\tfrac38t+\tfrac\pi4\big)+\tfrac12\cos\big(2\pi\tfrac58t-\tfrac{3\pi}4\big)',
            ),
          ]),
          P(
            r'התדר הבסיסי הוא $\frac18$, ולכן אלה ההרמוניות השלישית והחמישית. אין DC. גם הצורה עם הסינוסים היא טור פורייה תקין.',
          ),
        ]),
        Part(
          'ג',
          9,
          r'דוגמים את $x(t)$ ב-$N=24$ נקודות בטווח הזמנים $[0,L]$. למצוא את ה-$L>0$ **הגדול ביותר** כך שבחישוב ה-DFT של האות הדגום אין זליגה ספקטרלית.',
          [
            Steps([
              Step(
                r'אין זליגה כשבקטע נכנס מספר שלם של מחזורים, ולכן $L$ הוא כפולה של המחזור:',
                r'L=8m\qquad m=1,2,3,\dots',
              ),
              Step(
                r'כדי שהתדרים יופיעו במקומם צריך גם את תנאי נייקוויסט. קצב הדגימה הוא $\frac NL$, והתדר הגבוה $\frac58$:',
                r'\tfrac{24}L>2\cdot\tfrac58\ \Rightarrow\ L<19.2',
              ),
              Step(r'הכפולה הגדולה ביותר של 8 שקטנה מ-19.2:', r'L=16\ \mathrm{sec}'),
            ]),
            P(
              r'צריך לכתוב את נייקוויסט במפורש. בלעדיו כל כפולה של 8 נראית טובה, ואין "הגדול ביותר". ב-$L=24$ התדר $\frac58$ כבר מתקפל בדיוק על $\frac38$.',
            ),
          ],
        ),
        Part(
          'ד',
          8,
          r'לשרטט את הספקטרום $\mathcal F_x\big(\frac kL\big)$ (פאזה ואמפליטודה) של האות הדגום, עם ה-$L$ מסעיף ג.',
          [
            Steps([
              Step(r'המקום של כל תדר הוא $k=fL$:', r'\tfrac38\cdot16=6\qquad\tfrac58\cdot16=10'),
              Step(
                r'שניהם שלמים וקטנים מ-$\frac N2=12$. לכן יש ערך רק ב-$k=6$ וב-$k=10$, ובכל שאר המקומות 0.',
              ),
              Step(
                r'הגובה הוא האמפליטודה והזווית היא הפאזה מסעיף ב: ב-$\frac6{16}$ גובה $\frac12$ ופאזה $\frac\pi4$, וב-$\frac{10}{16}$ גובה $\frac12$ ופאזה $-\frac{3\pi}4$.',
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
              y: _turn,
            ),
            P(
              r'זה בנרמול של ההרצאה, כפול $\frac2N$. בלי נרמול הגובה הוא $\frac{24}2\cdot\frac12=6$. רושמים על הציר באיזה מהם השתמשו.',
            ),
          ],
        ),
      ],
      lessons: [30, 34, 45, 46],
    ),
    Problem(
      2,
      scans: [Shot('x25a_q2', 'מבחן 2025 מועד א, שאלה 2')],
      given: [
        P(r'נתון האות בזמן בדיד $x$, המתקבל מהמשכה מחזורית של'),
        M(r'\{\underset{\uparrow}{1},-1,3,1\}'),
      ],
      parts: [
        Part('א', 17, r'לשרטט (אמפליטודה ופאזה) את ה-DFT של $x$ עם $N=4$, בטווח $k\in[-4,4]$.', [
          Steps([
            Step(
              r'עבור $N=4$ המקדם הוא $e^{-\frac{2\pi kn}4j}=(-j)^{kn}$:',
              r'\mathcal F_x[k]=1-(-j)^k+3(-j)^{2k}+(-j)^{3k}',
            ),
            Step(r'$k=0$, סכום הדגימות:', r'1-1+3+1=4'),
            Step(r'$k=1$:', r'1-1\cdot(-j)+3\cdot(-1)+1\cdot j=-2+2j'),
            Step(r'$k=2$, סימנים מתחלפים:', r'1+1+3-1=4'),
            Step(r'$k=3$. האות ממשי, ולכן זה הצמוד של $k=1$:', r'\overline{-2+2j}=-2-2j'),
            Step(
              r'גודל וזווית. $-2+2j$ ברביע השני:',
              r'|{-}2+2j|=2\sqrt2\qquad\mathrm{Arg}(-2+2j)=\tfrac{3\pi}4',
            ),
            Step(
              r'משכפלים עם מחזור 4. למשל $\mathcal F_x[-1]=\mathcal F_x[3]$ ו-$\mathcal F_x[\pm4]=\mathcal F_x[0]$.',
            ),
          ]),
          Dft('x', Sig([1, -1, 3, 1]), from: -4, to: 4),
        ]),
        Part('ב', 17, r'להציג את $x$ כסכום של אותות קוסינוס.', [
          Steps([
            Step('ה-DFT ההפוך:', r'x[n]=\tfrac14\sum_{k=0}^3\mathcal F_x[k]\,e^{\frac{2\pi kn}4j}'),
            Step(r'$k=0$ הוא הממוצע:', r'\tfrac44=1'),
            Step(
              r'$k=1$ ו-$k=3$ הם זוג צמוד, ויחד הם קוסינוס אחד. הגובה הוא $\frac2N|\mathcal F_x[1]|$:',
              r'\tfrac24\cdot2\sqrt2\cos\big(\tfrac{2\pi n}4+\tfrac{3\pi}4\big)=\sqrt2\cos\big(\tfrac{\pi n}2+\tfrac{3\pi}4\big)',
            ),
            Step(
              r'$k=2$ הוא בדיוק $\frac N2$. הוא נשאר בלי בן זוג, ולכן מחלקים רק ב-$N$:',
              r'\tfrac44\cos\big(\tfrac{2\pi\cdot2n}4\big)=\cos(\pi n)',
            ),
            Step('מחברים:', r'x[n]=1+\sqrt2\cos\big(\tfrac{\pi n}2+\tfrac{3\pi}4\big)+\cos(\pi n)'),
            Step(r'בדיקה ב-$n=0$, ומתאים לדגימה הראשונה:', r'1+\sqrt2\cos\tfrac{3\pi}4+1=1-1+1=1'),
          ]),
        ]),
      ],
      lessons: [37, 40, 43],
    ),
    Problem(
      3,
      scans: [Shot('x25a_q3', 'מבחן 2025 מועד א, שאלה 3')],
      given: [
        P(r'תהי $S$ מערכת LTI יציבה (בזמן בדיד), שתגובת התדר שלה היא'),
        M(r'H_S(f)=1-j\sin(2\pi f)'),
      ],
      parts: [
        Part('א', 10, r'להוכיח שתגובת ההלם של $S$ היא אות ממשי.', [
          Steps([
            Step(
              r'לפי ההגדרה $H_S(-f)=\sum_k\Delta_S[k]e^{2\pi fkj}$. מצמידים, ויוצאת תגובת התדר של האות $\overline{\Delta_S}$:',
              r'\overline{H_S(-f)}=\sum_k\overline{\Delta_S[k]}\,e^{-2\pi fkj}',
            ),
            Step(
              r'מחשבים את אותו דבר מהנתון. הסינוס אי-זוגי, ולכן $H_S(-f)=1+j\sin(2\pi f)$, ואחרי הצמדה:',
              r'\overline{H_S(-f)}=1-j\sin(2\pi f)=H_S(f)',
            ),
            Step(
              r'לאותות $\Delta_S$ ו-$\overline{\Delta_S}$ יש אותה תגובת תדר. תגובת התדר קובעת את תגובת ההלם, ולכן',
              r'\overline{\Delta_S[n]}=\Delta_S[n]',
            ),
            Step(r'מספר ששווה לצמוד שלו הוא ממשי, ולכן $\Delta_S$ ממשית.'),
          ]),
          P(
            r'אפשר גם לפתור קודם את סעיף ג ולכתוב: מצאנו את $\Delta_S$ במפורש, וכל הדגימות שלה ממשיות.',
          ),
        ]),
        Part('ב', 10, r'מהו האות שמתקבל כשמזינים ל-$S$ את $x[n]=\cos\big(\frac\pi2n\big)$?', [
          Steps([
            Step(
              r'$\Delta_S$ ממשית לפי סעיף א, ולכן קוסינוס נכנס וקוסינוס באותו תדר יוצא:',
              r'S(x)[n]=|H_S(f)|\cos\big(2\pi fn+\mathrm{Arg}\,H_S(f)\big)',
            ),
            Step(
              r'$2\pi f=\frac\pi2$, ולכן $f=\frac14$. מציבים:',
              r'H_S\big(\tfrac14\big)=1-j\sin\tfrac\pi2=1-j',
            ),
            Step('גודל וזווית, רביע רביעי:', r'|1-j|=\sqrt2\qquad\mathrm{Arg}(1-j)=-\tfrac\pi4'),
            Step('הפלט:', r'S(x)[n]=\sqrt2\cos\big(\tfrac\pi2n-\tfrac\pi4\big)'),
          ]),
          P(
            r'עם סעיף ג אפשר לבדוק: ב-$n=0$ הפלט הוא $-\frac12x[1]+x[0]+\frac12x[-1]=1$, וגם $\sqrt2\cos\frac\pi4=1$.',
          ),
        ]),
        Part('ג', 10, r'לחשב את תגובת ההלם של $S$.', [
          Steps([
            Step(
              'כותבים את הסינוס לפי אוילר ההפוכה:',
              r'j\sin(2\pi f)=\tfrac12e^{2\pi fj}-\tfrac12e^{-2\pi fj}',
            ),
            Step('מציבים:', r'H_S(f)=1-\tfrac12e^{2\pi fj}+\tfrac12e^{-2\pi fj}'),
            Step(
              r'משווים להגדרה $\sum_k\Delta_S[k]e^{-2\pi fkj}$. המקדם של $e^{-2\pi fkj}$ הוא $\Delta_S[k]$:',
              r'\Delta_S[0]=1\qquad\Delta_S[1]=\tfrac12\qquad\Delta_S[-1]=-\tfrac12',
            ),
            Step(
              r'שימו לב לסימן: $e^{2\pi fj}$ שייך ל-$k=-1$. כל שאר הדגימות הן 0:',
              r'\Delta_S=\{-\tfrac12,\underset{\uparrow}{1},\tfrac12\}',
            ),
          ]),
          Stems([
            StemRow(r'\Delta_S', Sig([0, 0, -0.5, 1, 0.5, 0, 0], -3), Role.system),
          ], tall: true),
        ]),
        Part('ד', 4, r'האם המערכת $S$ סיבתית?', [
          Steps([
            Step(r'מערכת LTI סיבתית אם ורק אם $\Delta_S[n]=0$ לכל $n<0$.'),
            Step(r'כאן $\Delta_S[-1]=-\frac12\ne0$, ולכן **לא**.'),
            Step(
              'רואים את זה גם בנוסחה. הפלט צריך דגימה מהעתיד:',
              r'S(x)[n]=-\tfrac12x[n+1]+x[n]+\tfrac12x[n-1]',
            ),
          ]),
        ]),
      ],
      lessons: [55, 60, 65],
    ),
  ]),
  Paper('25b', '2025, מועד ב', [
    Problem(
      1,
      scans: [Shot('x25b_q1', 'מבחן 2025 מועד ב, שאלה 1')],
      given: [
        P(r'תהיינה $S$ ו-$T$ מערכות LTI, ותהי $R$ המערכת שבסכימה:'),
        exam25Blocks,
        P(r'תגובות ההלם של $R$ ו-$T$ הן'),
        M(
          r'\Delta_R=\{2,3,\underset{\uparrow}{-2},-2,1\}\qquad\Delta_T=\{\underset{\uparrow}{1},-1\}',
        ),
      ],
      fix: r'בסעיף א מודפס $S(x)[n]=0$, והכוונה ל-$\Delta_S[n]=0$.',
      parts: [
        Part('א', 10, r'להראות ש-$\Delta_S[n]=0$ לכל $n\notin[-1,1]$ שלם.', [
          Steps([
            Step(
              r'קוראים את הסכימה: במקביל $-T$ ו-$2S$, ואחריהן בטור $S$. מקביל הוא סכום, טור הוא קונבולוציה:',
              r'\Delta_R=\Delta_S*(2\Delta_S-\Delta_T)',
            ),
            Step(
              r'יהיו $p$ ו-$q$ המקום הראשון והמקום האחרון שבהם $\Delta_S$ שונה מ-0 (מניחים שהיא סופית).',
            ),
            Step(
              r'**הקצה הימני.** נניח בשלילה ש-$q>1$. $\Delta_T$ נגמרת ב-1, ולכן הדגימה האחרונה של $2\Delta_S-\Delta_T$ היא $2\Delta_S[q]$, במקום $q$.',
            ),
            Step(
              'הדגימה האחרונה של קונבולוציה היא מכפלת הדגימות האחרונות, בסכום המקומות:',
              r'\Delta_R[2q]=2\Delta_S[q]^2\ne0',
            ),
            Step(r'אבל $2q>2$, ו-$\Delta_R$ נגמרת ב-2. סתירה, ולכן $q\le1$.'),
            Step(
              r'**הקצה השמאלי.** נניח בשלילה ש-$p<-1$. $\Delta_T$ מתחילה ב-0, ולכן באותו אופן $\Delta_R[2p]=2\Delta_S[p]^2\ne0$. אבל $2p<-2$, ו-$\Delta_R$ מתחילה ב-$-2$. סתירה, ולכן $p\ge-1$.',
            ),
            Step(r'לכן $\Delta_S[n]=0$ לכל $n\notin[-1,1]$.'),
          ]),
        ]),
        Part('ב', 24, r'למצוא את תגובת ההלם של $S$.', [
          Steps([
            Step(
              r'לפי סעיף א יש שלושה נעלמים, $\Delta_S=\{a,\underset{\uparrow}{b},c\}$. מכאן:',
              r'2\Delta_S-\Delta_T=\{2a,\underset{\uparrow}{2b-1},2c+1\}',
            ),
            Step(
              r'כופלים כפל ארוך ומשווים ל-$\Delta_R$, מהקצה השמאלי. ב-$n=-2$:',
              r'2a^2=2\ \Rightarrow\ a=\pm1',
            ),
            Step(
              r'ב-$n=-1$ מקבלים $a(2b-1)+2ab=3$, כלומר $4ab-a=3$. עבור $a=1$ יוצא $b=1$, ועבור $a=-1$ יוצא $b=-\frac12$.',
            ),
            Step(
              r'ב-$n=0$ מקבלים $4ac+a+2b^2-b=-2$. מהפתרון הראשון $4c+2=-2$, ולכן $c=-1$. מהשני $-4c=-2$, ולכן $c=\frac12$.',
            ),
            Step(r'נשארו שתי משוואות לבדיקה. ב-$n=1$ צריך $4bc+b-c=-2$. בראשון:', r'-4+1+1=-2'),
            Step('ובשני:', r'-1-\tfrac12-\tfrac12=-2'),
            Step(
              r'ב-$n=2$ צריך $2c^2+c=1$. בראשון $2-1=1$, ובשני $\frac12+\frac12=1$. שניהם עוברים.',
            ),
          ]),
          M(r'\Delta_S=\{1,\underset{\uparrow}{1},-1\}'),
          P('או'),
          M(r'\Delta_S=\{-1,\underset{\uparrow}{-\tfrac12},\tfrac12\}'),
          Stems([
            StemRow(r'\Delta_S', Sig([0, 1, 1, -1, 0], -2), Role.system),
            StemRow(r'\Delta_S', Sig([0, -1, -0.5, 0.5, 0], -2), Role.system),
          ], tall: true),
          P('בשאלון אין תנאי שבוחר ביניהם, ולכן כותבים את שני הפתרונות.'),
        ]),
      ],
      lessons: [19, 56, 57],
    ),
    Problem(
      2,
      scans: [Shot('x25b_q2', 'מבחן 2025 מועד ב, שאלה 2')],
      given: _plusGiven,
      parts: _plusParts,
      lessons: [64],
    ),
    Problem(
      3,
      scans: [Shot('x25b_q3', 'מבחן 2025 מועד ב, שאלה 3')],
      given: [
        P(r'יהי $x[n]$ אות ממשי מחזורי עם מחזור $N=9$. ערכי ה-DFT שלו עבור $k\in[0,4]$ הם'),
        M(r'\mathcal F_x[0]=\sqrt3-j\qquad\mathcal F_x[1]=1+\sqrt3j'),
        M(r'\mathcal F_x[2]=-1\qquad\mathcal F_x[3]=2-2j\qquad\mathcal F_x[4]=3'),
      ],
      fix: r'באות ממשי $\mathcal F_x[0]$ הוא סכום הדגימות, ולכן חייב להיות ממשי. $\sqrt3-j$ לא אפשרי. כותבים את זה, ופותרים עם המספרים כמו שהם.',
      parts: [
        Part(
          'א',
          18,
          r'להיעזר במידע הזה, ולשרטט את $|\mathcal F_x[k]|$ ואת $\mathrm{Arg}(\mathcal F_x[k])$ בטווח $k\in[-8,15]$.',
          [
            Steps([
              Step(
                r'לאות ממשי יש סימטריה צמודה, ולכל DFT יש מחזור $N$:',
                r'\mathcal F_x[9-k]=\overline{\mathcal F_x[k]}\qquad\mathcal F_x[k+9]=\mathcal F_x[k]',
              ),
              Step('משלימים את המחזור:', r'\mathcal F_x[5]=3\qquad\mathcal F_x[6]=2+2j'),
              Step('ועוד שניים:', r'\mathcal F_x[7]=-1\qquad\mathcal F_x[8]=1-\sqrt3j'),
              Step('גדלים, לפי פיתגורס. למשל:', r'|\sqrt3-j|=\sqrt{3+1}=2\qquad|2-2j|=2\sqrt2'),
              Step(
                'זוויות, כל אחת לפי הרביע שלה. למשל:',
                r'\mathrm{Arg}(\sqrt3-j)=-\tfrac\pi6\qquad\mathrm{Arg}(-1)=\pi',
              ),
              Step(
                r'ב-$k=5,\dots,8$ אותם גדלים בסדר הפוך, והזוויות מחליפות סימן, חוץ מ-$\pi$ שנשאר $\pi$. אחר כך משכפלים עם מחזור 9 עד שמכסים את $[-8,15]$.',
              ),
            ]),
            Grid([
              [r'$k$', '0', '1', '2', '3', '4'],
              [r'$|\mathcal F_x|$', '2', '2', '1', r'$2\sqrt2$', '3'],
              [r'$\mathrm{Arg}$', r'$-\frac\pi6$', r'$\frac\pi3$', r'$\pi$', r'$-\frac\pi4$', '0'],
            ]),
            Dft.given(
              'x',
              9,
              [(_root3, -1), (1, _root3), (-1, 0), (2, -2), (3, 0)],
              from: -8,
              to: 15,
            ),
          ],
        ),
        Part('ב', 16, r'לחשב את $x[0]$ ואת $x[3]$.', [
          Steps([
            Step(
              'ה-DFT ההפוך. כל זוג צמוד מתחבר לפעמיים החלק הממשי:',
              r'x[n]=\tfrac19\Big(\mathcal F_x[0]+2\sum_{k=1}^4\mathrm{Re}\big(\mathcal F_x[k]\,e^{\frac{2\pi kn}9j}\big)\Big)',
            ),
            Step(
              r'ב-$n=0$ כל המעריכיות הן 1, ונשארים החלקים הממשיים $1,-1,2,3$:',
              r'x[0]=\tfrac19\big(\sqrt3-j+2(1-1+2+3)\big)=\tfrac{10+\sqrt3-j}9',
            ),
            Step(
              r'ב-$n=3$ המעריכית היא $e^{\frac{2\pi k}3j}$, ומסמנים $w=e^{\frac{2\pi}3j}=-\frac12+\frac{\sqrt3}2j$. ארבעת החלקים הממשיים:',
              r'\mathrm{Re}\big((1+\sqrt3j)w\big)=-2\qquad\mathrm{Re}(-w^2)=\tfrac12',
            ),
            Step(
              r'$w^3=1$, ולכן $w^4=w$:',
              r'\mathrm{Re}\big((2-2j)w^3\big)=2\qquad\mathrm{Re}(3w^4)=-\tfrac32',
            ),
            Step(
              'מחברים:',
              r'x[3]=\tfrac19\big(\sqrt3-j+2({-}2+\tfrac12+2-\tfrac32)\big)=\tfrac{\sqrt3-2-j}9',
            ),
          ]),
          P(
            r'יצאו מספרים מרוכבים אף על פי שהאות אמור להיות ממשי. זה בגלל הנתון הלא אפשרי ב-$\mathcal F_x[0]$. הדרך נכונה, וכותבים את ההערה הזו ליד התשובה.',
          ),
        ]),
      ],
      lessons: [40, 42],
    ),
  ]),
  Paper('26a', '2026, מועד א', [
    Problem(
      1,
      scans: [Shot('x26a_q1', 'מבחן 2026 מועד א, שאלה 1')],
      given: [
        P(r'תהיינה $S$ ו-$T$ מערכות LTI סיבתיות מסוג FIR, ותהי $R$ המערכת שבסכימה:'),
        exam26Blocks,
        P(r'תגובות ההלם של $R$ ו-$T$ הן'),
        M(
          r'\Delta_R=\{\underset{\uparrow}{1},-2,-1,3,4\}\qquad\Delta_T=\{\underset{\uparrow}{0},0,2,-1\}',
        ),
      ],
      parts: [
        Part('א', 17, r'למצוא את תגובת ההלם $\Delta_S$, אם נתון ש-$\Delta_S[0]<0$.', [
          Steps([
            Step(
              r'הסכימה: $S$ בטור עם עצמה, במקביל ל-$T$. טור הוא קונבולוציה ומקביל הוא סכום:',
              r'\Delta_R=\Delta_S*\Delta_S+\Delta_T',
            ),
            Step(
              'מעבירים אגף ומחסירים דגימה מול דגימה:',
              r'\Delta_S*\Delta_S=\{\underset{\uparrow}{1},-2,-3,4,4\}',
            ),
            Step(
              r'$S$ סיבתית, ולכן $\Delta_S$ מתחילה ב-0 או אחריו. התוצאה נגמרת ב-4, ו-$2q=4$ נותן שהיא נגמרת ב-$q=2$. לכן $\Delta_S=\{\underset{\uparrow}{a},b,c\}$.',
            ),
            Step(
              'כפל ארוך של הסדרה בעצמה:',
              r'\{\underset{\uparrow}{a^2},\;2ab,\;2ac+b^2,\;2bc,\;c^2\}',
            ),
            Step(r'$a^2=1$ ונתון $a<0$, ולכן $a=-1$.'),
            Step(r'$2ab=-2$, ולכן $b=1$.'),
            Step(r'$2ac+b^2=-3$, כלומר $-2c+1=-3$, ולכן $c=2$.'),
            Step(r'שתי המשוואות שנשארו הן בדיקה, והן מתקיימות: $2bc=4$ ו-$c^2=4$.'),
          ]),
          M(r'\Delta_S=\{\underset{\uparrow}{-1},1,2\}'),
          LongMul(Sig([-1, 1, 2]), Sig([-1, 1, 2]), aName: r'\Delta_S', bName: r'\Delta_S'),
        ]),
        Part('ב', 17, r'למצוא את אות התגובה של $S$ לאות $u[n]$, ולהוסיף שרטוט מתאים.', [
          Steps([
            Step(
              r'הפלט הוא $\Delta_S*u$, וקונבולוציה עם מדרגה היא סכום מצטבר:',
              r'S(u)[n]=\sum_{k=-\infty}^n\Delta_S[k]',
            ),
            Step(r'עבור $n<0$ אין עדיין דגימות, והסכום 0.'),
            Step(
              r'ב-$n=0$ נכנסת הדגימה הראשונה, ובכל מקום אחריו עוד אחת:',
              r'S(u)[0]=-1\qquad S(u)[1]=-1+1=0',
            ),
            Step(r'ב-$n=2$ נכנסת האחרונה:', r'S(u)[2]=0+2=2'),
            Step(r'אחרי $n=2$ לא מתווסף כלום, ולכן $S(u)[n]=2$ לכל $n\ge2$.'),
          ]),
          M(r'S(u)[n]=-u[n]+u[n-1]+2u[n-2]'),
          Stems([
            StemRow('u', Sig([0, 0, 1, 1, 1, 1, 1, 1], -2), Role.input),
            StemRow('S(u)', Sig([0, 0, -1, 0, 2, 2, 2, 2], -2), Role.output),
          ]),
        ]),
      ],
      lessons: [19, 56, 57],
    ),
    Problem(
      2,
      scans: [Shot('x26a_q2', 'מבחן 2026 מועד א, שאלה 2')],
      given: _plusGiven,
      parts: _plusParts,
      lessons: [64],
    ),
    Problem(
      3,
      scans: [Shot('x26a_q3', 'מבחן 2026 מועד א, שאלה 3')],
      given: [
        P(r'יהי $x[n]$ אות ממשי מחזורי עם מחזור $N=4$. ערכי ה-DFT שלו עבור $k\in[0,2]$ הם'),
        M(r'\mathcal F_x[0]=8\qquad\mathcal F_x[1]=3+j\qquad\mathcal F_x[2]=2'),
      ],
      parts: [
        Part(
          'א',
          17,
          r'להיעזר במידע הזה, ולשרטט את $|\mathcal F_x[k]|$ ואת $\mathrm{Arg}(\mathcal F_x[k])$ בטווח $k\in[-4,4]$.',
          [
            Steps([
              Step(
                'האות ממשי, ולכן הערך החסר הוא צמוד:',
                r'\mathcal F_x[3]=\overline{\mathcal F_x[1]}=3-j',
              ),
              Step('גדלים:', r'8,\quad\sqrt{3^2+1^2}=\sqrt{10}\approx3.16,\quad2,\quad\sqrt{10}'),
              Step(
                r'זוויות. $3+j$ ברביע הראשון, והצמוד בסימן הפוך:',
                r'\mathrm{Arg}(3+j)=\arctan\tfrac13\approx0.32\qquad\mathrm{Arg}(3-j)\approx-0.32',
              ),
              Step(r'8 ו-2 חיוביים, ולכן הזווית שלהם 0.'),
              Step(
                r'משכפלים עם מחזור 4: $\mathcal F_x[-1]=\mathcal F_x[3]$, $\mathcal F_x[-2]=\mathcal F_x[2]$, $\mathcal F_x[-3]=\mathcal F_x[1]$, ו-$\mathcal F_x[\pm4]=\mathcal F_x[0]$.',
              ),
            ]),
            Dft.given('x', 4, [(8, 0), (3, 1), (2, 0)], from: -4, to: 4),
          ],
        ),
        Part('ב', 17, r'לשרטט את $x$ בטווח $n\in[-3,3]$.', [
          Steps([
            Step(
              r'ה-DFT ההפוך. עבור $N=4$ המקדם הוא $e^{\frac{2\pi kn}4j}=j^{kn}$:',
              r'x[n]=\tfrac14\big(8+(3+j)j^n+2(-1)^n+(3-j)(-j)^n\big)',
            ),
            Step(r'$n=0$:', r'x[0]=\tfrac14\big(8+(3+j)+2+(3-j)\big)=\tfrac{16}4=4'),
            Step(r'$n=1$:', r'x[1]=\tfrac14\big(8+(3j-1)-2+({-}3j-1)\big)=\tfrac44=1'),
            Step(r'$n=2$:', r'x[2]=\tfrac14\big(8-(3+j)+2-(3-j)\big)=\tfrac44=1'),
            Step(r'$n=3$:', r'x[3]=\tfrac14\big(8+(1-3j)-2+(1+3j)\big)=\tfrac84=2'),
            Step(r'בדיקה: $4+1+1+2=8$, וזה $\mathcal F_x[0]$.'),
            Step(r'משכפלים שמאלה עם מחזור 4:', r'x[-3]=1\qquad x[-2]=1\qquad x[-1]=2'),
          ]),
          Stems([
            StemRow('x', Sig([1, 1, 2, 4, 1, 1, 2], -3), Role.output),
          ]),
        ]),
      ],
      lessons: [40, 42],
    ),
  ]),
  Paper('26b', '2026, מועד ב', [
    Problem(
      1,
      scans: [
        Shot('x26b_q1', 'מבחן 2026 מועד ב, שאלה 1'),
        Shot('x26b_q1d', 'מבחן 2026 מועד ב, שאלה 1, סעיף ד'),
      ],
      given: [P('נתון האות בזמן רציף'), M(r'x(t)=4\cos^2(1.2\pi t)+2\cos^2(3\pi t)-3')],
      fix: 'בציורים הפסגה הימנית נמצאת ב-3.5 הרץ, ולפי הנוסחה היא צריכה להיות ב-3. זה לא משנה את התשובות.',
      parts: [
        Part(
          'א',
          10,
          r'להיעזר בזהויות אוילר ההפוכות, ולמצוא את הפיתוח של $x(t)$ לטור פורייה. לזהות את ספקטרום התדירויות, האמפליטודות והפאזות.',
          [
            Steps([
              Step(
                'אוילר ההפוכה, בריבוע:',
                r'\cos^2\alpha=\Big(\frac{e^{\alpha j}+e^{-\alpha j}}2\Big)^2=\frac{e^{2\alpha j}+2+e^{-2\alpha j}}4',
              ),
              Step(
                r'שתי המעריכיות הן יחד $2\cos2\alpha$:',
                r'\cos^2\alpha=\tfrac12+\tfrac12\cos2\alpha',
              ),
              Step(r'המחובר הראשון, $\alpha=1.2\pi t$:', r'4\cos^2(1.2\pi t)=2+2\cos(2.4\pi t)'),
              Step(r'השני, $\alpha=3\pi t$:', r'2\cos^2(3\pi t)=1+\cos(6\pi t)'),
              Step(
                r'מחברים. הקבועים מתבטלים, $2+1-3=0$:',
                r'x(t)=2\cos(2\pi\cdot1.2t)+\cos(2\pi\cdot3t)',
              ),
            ]),
            Grid([
              ['תדר', 'אמפליטודה', 'פאזה'],
              ['1.2 הרץ', '2', '0'],
              ['3 הרץ', '1', '0'],
            ]),
            P('אין DC.'),
          ],
        ),
        Part('ב', 8, r'להוכיח ש-$x(t)$ מחזורי עם מחזור $T=\frac53\ \mathrm{sec}$.', [
          Steps([
            Step(
              r'מציבים $t+\frac53$ בכל קוסינוס מסעיף א:',
              r'2.4\pi\big(t+\tfrac53\big)=2.4\pi t+4\pi\qquad6\pi\big(t+\tfrac53\big)=6\pi t+10\pi',
            ),
            Step(
              r'$4\pi$ ו-$10\pi$ הן כפולות שלמות של $2\pi$, ולכן שני הקוסינוסים לא משתנים, ו-$x\big(t+\frac53\big)=x(t)$ לכל $t$.',
            ),
            Step(
              '**אין מחזור קטן יותר**, כי ה-gcd של התדרים הוא',
              r'\gcd\big(\tfrac65,\tfrac{15}5\big)=\tfrac35\ \Rightarrow\ T=\tfrac53',
            ),
          ]),
        ]),
        Part(
          'ג',
          8,
          r'דוגמים את $x(t)$ ב-$N=100$ נקודות בטווח $t\in[0,4]$. איזה מהשרטוטים הוא ספקטרום האמפליטודה של האות? לנמק.',
          [
            Steps([
              Step(
                r'קצב הדגימה הוא $\frac{100}4=25$ הרץ, יותר מ-$2\cdot3=6$. נייקוויסט מתקיים, ולכן אין קיפול.',
              ),
              Step(
                r'תדר יושב בדיוק על קו כש-$fL$ שלם. כאן $L=4$:',
                r'1.2\cdot4=4.8\qquad3\cdot4=12',
              ),
              Step(
                '4.8 לא שלם: סביב 1.2 הרץ יש **זליגה**, והפסגה קצת נמוכה מ-2. 12 שלם: ב-3 הרץ קו **נקי** בגובה בערך 1.',
              ),
              Step(
                r'(i) נופל, כי יש בו זליגה סביב שתי הפסגות. (ii) ו-(iv) נופלים, כי בהם הפסגה הגבוהה היא הימנית.',
              ),
              Step('**התשובה: (iii).** פסגה גבוהה עם זליגה משמאל, וקו נקי בגובה 1 מימין.'),
            ]),
            Graph(
              [Trace(r'|\mathcal F_x(f)|', Role.input, _four, every: _quarter)],
              x: Ruler(0, 5, name: 'f'),
              y: Ruler(0, 2, step: 0.5),
            ),
            P('זה החישוב המדויק עם 3 הרץ. הזנב של הזליגה מוסיף קצת גם לקו שב-3.'),
          ],
        ),
        Part(
          'ד',
          8,
          r'דוגמים את $x(t)$ ב-$N=100$ נקודות בטווח $t\in[0,10]$. איזה מהשרטוטים הוא ספקטרום האמפליטודה של האות? לנמק.',
          [
            Steps([
              Step(r'קצב הדגימה הוא $\frac{100}{10}=10$ הרץ, ועדיין יותר מ-6.'),
              Step(r'עכשיו $L=10$, ושני המקומות שלמים:', r'1.2\cdot10=12\qquad3\cdot10=30'),
              Step(
                r'$L=10$ הוא גם 6 מחזורים שלמים של $\frac53$. אין זליגה בכלל, ולכן רואים שני קווים נקיים: 2 ב-1.2 הרץ, ו-1 ב-3 הרץ.',
              ),
              Step(
                '**התשובה: (iv).** בכל השאר יש זליגה סביב פסגה אחת לפחות, וב-(i) גם הגבהים הפוכים.',
              ),
            ]),
            Graph(
              [Trace(r'|\mathcal F_x(f)|', Role.input, _ten, every: _tenth)],
              x: Ruler(0, 5, name: 'f'),
              y: Ruler(0, 2, step: 0.5),
            ),
          ],
        ),
      ],
      lessons: [28, 34, 47, 49],
    ),
    Problem(
      2,
      scans: [Shot('x26b_q2', 'מבחן 2026 מועד ב, שאלה 2')],
      given: [
        P(r'נתון האות בזמן בדיד $x$, המתקבל מהמשכה מחזורית של'),
        M(r'\{\underset{\uparrow}{1},1,1,1,0,0\}'),
      ],
      parts: [
        Part('א', 17, r'לשרטט (אמפליטודה ופאזה) את ה-DFT של $x$ עם $N=6$, בטווח $k\in[-3,3]$.', [
          Steps([
            Step(
              r'מסמנים $\zeta=e^{-\frac\pi3j}=\frac12-\frac{\sqrt3}2j$. רק ארבע דגימות שונות מ-0:',
              r'\mathcal F_x[k]=1+\zeta^k+\zeta^{2k}+\zeta^{3k}',
            ),
            Step(r'$k=0$:', r'1+1+1+1=4'),
            Step(
              r'$k=1$. $\zeta^3=-1$ מתבטל עם ה-1:',
              r'\big(\tfrac12-\tfrac{\sqrt3}2j\big)+\big({-}\tfrac12-\tfrac{\sqrt3}2j\big)=-\sqrt3j',
            ),
            Step(r'$k=2$. $1+\zeta^2+\zeta^4=0$ כסכום של שורשי יחידה מסדר 3, ונשאר $\zeta^6=1$.'),
            Step(r'$k=3$, סימנים מתחלפים:', r'1-1+1-1=0'),
            Step(
              r'האות ממשי, ולכן ב-$k$ שלילי מקבלים את הצמוד:',
              r'\mathcal F_x[-1]=\sqrt3j\qquad\mathcal F_x[-2]=1\qquad\mathcal F_x[-3]=0',
            ),
            Step(
              r'גדלים עבור $k=0,1,2,3$: $4,\sqrt3,1,0$. זוויות: 0, אחר כך $-\frac\pi2$, אחר כך 0. ב-$k=\pm3$ הערך 0, ואין לו זווית.',
            ),
          ]),
          Dft('x', Sig([1, 1, 1, 1, 0, 0]), from: -3, to: 3),
        ]),
        Part('ב', 17, r'להציג את $x$ כסכום של אותות קוסינוס.', [
          Steps([
            Step(r'$k=0$ הוא הממוצע:', r'\tfrac46=\tfrac23'),
            Step(
              r'$k=1$ עם הצמוד שלו. הגובה $\frac2N|\mathcal F_x[1]|$, הפאזה $-\frac\pi2$:',
              r'\tfrac26\cdot\sqrt3\cos\big(\tfrac{2\pi n}6-\tfrac\pi2\big)=\tfrac{\sqrt3}3\cos\big(\tfrac{\pi n}3-\tfrac\pi2\big)',
            ),
            Step(
              r'$k=2$ עם הצמוד שלו, פאזה 0:',
              r'\tfrac26\cdot1\cdot\cos\big(\tfrac{2\pi\cdot2n}6\big)=\tfrac13\cos\big(\tfrac{2\pi n}3\big)',
            ),
            Step(r'$k=3$ הוא 0, ואין מחובר.'),
            Step(
              'מחברים:',
              r'x[n]=\tfrac23+\tfrac{\sqrt3}3\cos\big(\tfrac{\pi n}3-\tfrac\pi2\big)+\tfrac13\cos\big(\tfrac{2\pi n}3\big)',
            ),
            Step(
              r'בדיקה ב-$n=0$, ומתאים לדגימה הראשונה:',
              r'\tfrac23+\tfrac{\sqrt3}3\cdot0+\tfrac13=1',
            ),
          ]),
        ]),
      ],
      lessons: [38, 43],
    ),
    Problem(
      3,
      scans: [Shot('x26b_q3', 'מבחן 2026 מועד ב, שאלה 3')],
      given: [P('נתון מסנן ה-FIR הבא:'), M(r'S(x)[n]=\tfrac12x[n]-\tfrac12x[n-2]')],
      parts: [
        Part('א', 24, _filterAsk, [
          Steps([
            Step(
              'תגובת ההלם, ישר מהנוסחה:',
              r'\Delta_S=\{\underset{\uparrow}{\tfrac12},0,-\tfrac12\}',
            ),
            Step('מציבים בהגדרה:', r'H_S(f)=\tfrac12-\tfrac12e^{-4\pi fj}'),
            Step(
              r'מוציאים החוצה חצי מהסיבוב, $e^{-2\pi fj}$:',
              r'H_S(f)=e^{-2\pi fj}\cdot\frac{e^{2\pi fj}-e^{-2\pi fj}}2',
            ),
            Step(r'הפעם השבר הוא סינוס, עם $j$:', r'H_S(f)=j\sin(2\pi f)\,e^{-2\pi fj}'),
            Step(
              r'$j=e^{\frac\pi2j}$, ולכן הוא מוסיף $\frac\pi2$ לזווית:',
              r'H_S(f)=\sin(2\pi f)\,e^{(\frac\pi2-2\pi f)j}',
            ),
            Step(
              r'**אמפליטודה.** בטווח $[0,\frac12]$ הסינוס לא שלילי, ולכן אין צורך בערך מוחלט:',
              r'c(f)=\sin(2\pi f)',
            ),
            Step(
              r'**פאזה.** מאותה סיבה גם אין קפיצה. קו ישר מ-$\frac\pi2$ ל-$-\frac\pi2$:',
              r'\theta(f)=\tfrac\pi2-2\pi f\qquad0<f<\tfrac12',
            ),
            Step(r'ב-$f=0$ וב-$f=\frac12$ מתקיים $H_S=0$, והפאזה לא מוגדרת. מסמנים עיגולים ריקים.'),
          ]),
          Graph([Trace('c(f)', Role.system, minusAmp)], x: _f, y: _unit),
          Graph([minusPhase], x: _f, y: _halfTurn),
          Grid([
            [r'$f$', '0', r'$\frac18$', r'$\frac14$', r'$\frac38$', r'$\frac12$'],
            [r'$c$', '0', r'$\frac{\sqrt2}2$', '1', r'$\frac{\sqrt2}2$', '0'],
            [r'$\theta$', 'אין', r'$\frac\pi4$', '0', r'$-\frac\pi4$', 'אין'],
          ]),
        ]),
        Part('ב', 10, _kindAsk, [
          Steps([
            Step(
              'קוראים את הגובה בקצוות ובאמצע:',
              r'c(0)=0\qquad c\big(\tfrac14\big)=1\qquad c\big(\tfrac12\big)=0',
            ),
            Step(r'הנמוכים והגבוהים נחסמים, והתדרים שסביב $\frac14$ עוברים. זה **Band-Pass**.'),
            Step(
              r'בדיקה בזמן: אות קבוע נותן $\frac12-\frac12=0$. גם $(-1)^n$ נותן 0, כי דגימות במרחק 2 שוות.',
            ),
          ]),
        ]),
      ],
      lessons: [64],
    ),
  ]),
];
