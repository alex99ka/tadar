import 'dart:math';

import '../dsp.dart';
import '../model.dart';

const _x1 = Sig([-1, -1, 2, 1], -1);
const _x2 = Sig([1, 0, 1, 0, -2, 3], -3);

/// Two windows of k[0] and k[1] samples from 0, convolved.
double _boxes(double n, List<double> k) =>
    max(0, [n + 1, k[0], k[1], k[0] + k[1] - 1 - n].reduce(min)).toDouble();
String _boxesSay(List<double> k) {
  final a = k[0].round(), b = k[1].round();
  return 'אורך \$$a+$b-1=${a + b - 1}\$, גובה ${min(a, b)}. ${a == b ? 'משולש.' : 'טרפז: באמצע ${(a - b).abs() + 1} דגימות בשיא.'}';
}

double _third(double n, List<double> _) => n < 0 ? 0 : pow(1 / 3, n).toDouble();
double _halfPow(double n, List<double> _) => n < 0 ? 0 : pow(1 / 2, n).toDouble();
double _both(double n, List<double> k) => n < 0 ? 0 : 3 * _halfPow(n, k) - 2 * _third(n, k);

const _pulse = Sig([1, 2, 3, 4], 1);
double _echoes(double n, List<double> k) =>
    (_pulse[(n - k[0]).round()] + _pulse[(n - k[1]).round()]).toDouble();
String _echoesSay(List<double> k) {
  final gap = (k[1] - k[0]).abs().round();
  return gap >= 4 ? 'הפרש $gap: שני החזרים נפרדים.' : 'הפרש $gap: ההחזרים נכנסים זה בזה ומתחברים.';
}

const ch04 = Chapter('ד', 'קונבולוציה', [
  Lesson(
    18,
    'הרעיון וההגדרה',
    Weight.must,
    'הרצאה 5',
    goal: 'להבין מה קונבולוציה עושה, לפני שמחשבים אותה מהר.',
    exams: ['קונבולוציה ותגובת הלם, בשלושה מחמשת המבחנים'],
    cover: Sig([1, 2, 3, 4, 3, 2, 1]),
    cards: [
      LessonCard('כל דגימה משאירה הד', [
        P('נניח שמחיאת כף אחת באולם נשמעת כך: פעם אחת חזק, ועוד הד חלש רגע אחריה.'),
        Stems([
          StemRow('h', Sig([2, 1]), Role.system),
        ], caption: 'התגובה למחיאה אחת'),
        P('עכשיו מוחאים שלוש פעמים, בעוצמות שונות:'),
        Stems([
          StemRow('x', Sig([1, 3, 1]), Role.input),
        ]),
        P(
          'כל מחיאה יוצרת עותק משלה של התגובה, במקום שלה ובעוצמה שלה. מה שנשמע הוא **סכום העותקים**:',
        ),
        Stems([
          StemRow('y', Sig([2, 7, 5, 1]), Role.output),
        ], caption: r'2, אחר כך 1+6, אחר כך 3+2, ולבסוף 1'),
      ]),
      LessonCard('ההגדרה', [
        M(r'(x_1*x_2)[n]=\sum_{k=-\infty}^{\infty}x_1[k]\,x_2[n-k]'),
        P(
          r'לכל $k$, הדגימה $x_1[k]$ שולחת עותק של $x_2$ שזז ל-$k$. בתוך הסכום $n$ קבוע, ו-$k$ רץ.',
        ),
        P(r'התוצאה היא אות. בשביל כל $n$ עושים סכום חדש.'),
        Shot('l05_definition', 'הרצאה 5, עמוד 2'),
      ], mark: Mark.definition),
      LessonCard('אותו דבר, בתנועה', [
        P(
          r'דרך שנייה להסתכל: הופכים את $x_2$, מניחים אותו כך שה-0 שלו ב-$n$, כופלים דגימה מול דגימה וסוכמים.',
        ),
        ConvLab(Sig([1, 3, 1], 0), Sig([2, 1], 0)),
        P(
          r'למה הפוך? כי $x_2[n-k]$, בתור פונקציה של $k$, הוא $x_2$ אחרי היפוך והזזה ב-$n$. זה מה שראינו בשיעור 14.',
        ),
      ]),
      LessonCard('ערך אחד לפי ההגדרה', [
        P(r'למצוא את $(x_1*x_2)[0]$ עבור האותות:'),
        M(r'x_1=\{-1,\underset{\uparrow}{-1},2,1\}'),
        M(r'x_2=\{1,0,1,\underset{\uparrow}{0},-2,3\}'),
        Steps([
          Step(
            r'$x_1$ שונה מ-0 רק עבור $k=-1,0,1,2$, ולכן יש ארבעה מחוברים:',
            r'-x_2[n+1]-x_2[n]+2x_2[n-1]+x_2[n-2]',
          ),
          Step(r'מציבים $n=0$:', r'-x_2[1]-x_2[0]+2x_2[-1]+x_2[-2]'),
          Step(r'קוראים את הערכים מ-$x_2$:', r'-(-2)-0+2\cdot1+0=4'),
        ]),
        P('כך אפשר למצוא דגימה אחת. כשצריך את כולן, הטבלה שבשיעור הבא מהירה בהרבה.'),
      ], mark: Mark.example),
      LessonCard('למה זה בלב הקורס', [
        P('מערכת ליניארית וקבועה בזמן עושה תמיד קונבולוציה, ושום דבר אחר:'),
        M(r'S(x)=\Delta_S*x'),
        P(
          r'כש-$\Delta_S$ היא תגובת ההלם שלה. מסנן, הד, החלקה של תמונה: כולם אותה פעולה עם $\Delta_S$ אחר.',
        ),
        P('בשלושה מחמשת מבחני העבר היה צריך לחשב קונבולוציה או לפרק אותה.'),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'conv-def-index',
        r'בסכום $\sum_k x_1[k]\,x_2[n-k]$, מה קבוע ומה רץ?',
        options: [r'$n$ קבוע, $k$ רץ', r'$k$ קבוע, $n$ רץ', 'שניהם רצים יחד'],
        answer: 0,
        why: r'בוחרים מקום אחד בפלט, $n$, וסוכמים על כל $k$. בשביל המקום הבא מתחילים סכום חדש.',
      ),
      Question(
        'conv-one-value',
        r'כמה זה $(x_1*x_2)[1]$ עבור האותות האלה?',
        given: [M(r'x_1=\{\underset{\uparrow}{1},2\}\qquad x_2=\{\underset{\uparrow}{3},1,4\}')],
        options: [r'$7$', r'$2$', r'$3$', r'$6$'],
        answer: 0,
        why: r'$x_1[0]x_2[1]+x_1[1]x_2[0]=1\cdot1+2\cdot3=7$. סכום האינדקסים בכל מכפלה הוא 1.',
        traps: {1: r'זו המכפלה $x_1[1]\cdot x_2[1]$, לא קונבולוציה.', 3: 'חסר מחובר אחד.'},
      ),
      Question(
        'conv-copies',
        r'$\Delta=2\delta[n]-\delta[n-1]$. למה שווה $x*\Delta$?',
        options: [r'$2x[n]-x[n-1]$', r'$2x[n]-x[n+1]$', r'$x[2n]-x[n-1]$', r'$2x[n]\cdot x[n-1]$'],
        answer: 0,
        why: r'כל הלם שולח עותק של $x$: אחד במקום, כפול 2, ואחד מושהה בדגימה, כפול $-1$.',
        traps: {1: r'$\delta[n-1]$ מזיז ימינה, כלומר $x[n-1]$.'},
      ),
      Question(
        'conv-echo',
        r'$x=\{\underset{\uparrow}{1},0,0,2\}$ ו-$h=\{\underset{\uparrow}{1},1\}$. מהו $x*h$?',
        options: [
          r'$\{\underset{\uparrow}{1},1,0,2,2\}$',
          r'$\{\underset{\uparrow}{1},0,0,2\}$',
          r'$\{\underset{\uparrow}{1},1,2,2\}$',
          r'$\{\underset{\uparrow}{1},1,0,2\}$',
        ],
        answer: 0,
        why: r'עותק אחד של $h$ ב-0, ועותק כפול 2 ב-3. ביניהם נשאר 0.',
        traps: {3: 'חסר ההד של הדגימה האחרונה.'},
      ),
      Question(
        'conv-index-sum',
        r'איזו מכפלה **לא** מופיעה בסכום של $(x_1*x_2)[5]$?',
        options: [
          r'$x_1[2]\,x_2[2]$',
          r'$x_1[0]\,x_2[5]$',
          r'$x_1[7]\,x_2[-2]$',
          r'$x_1[3]\,x_2[2]$',
        ],
        answer: 0,
        why: r'בכל מכפלה $k+(n-k)=n$, כלומר סכום האינדקסים חייב להיות 5.',
        traps: {2: r'$7+(-2)=5$, אז היא מופיעה.'},
      ),
    ],
    summary: r'כל דגימה של האחד שולחת עותק של השני, והפלט הוא סכום העותקים. סכום האינדקסים בכל מכפלה הוא $n$.',
    formulas: [r'(x_1*x_2)[n]=\sum_kx_1[k]\,x_2[n-k]', r'S(x)=\Delta_S*x'],
  ),
  Lesson(
    19,
    'כפל ארוך ותחום',
    Weight.must,
    'הרצאה 5',
    goal: r'לחשב קונבולוציה של שני אותות סופיים בטבלה אחת, ולדעת איפה נמצא $n=0$.',
    exams: ['2025 מועד ב, שאלה 1', '2026 מועד א, שאלה 1'],
    cover: Sig([-1, -1, 1, 0, 4, 0, -7, 4, 3], -4),
    cards: [
      LessonCard('תשעה סכומים, או טבלה אחת', [
        P(r'נתונים שני אותות, וצריך את הקונבולוציה שלהם $x_1*x_2$.'),
        Stems([StemRow('x_1', _x1, Role.input), StemRow('x_2', _x2, Role.system)]),
        P(r'לפי ההגדרה צריך סכום נפרד לכל $n$. כאן יוצאים תשעה סכומים, וקל להתבלבל באינדקסים.'),
        P('במבחן עושים את זה בכפל ארוך, כמו בבית הספר היסודי. התשובה זהה והסיכוי לטעות קטן בהרבה.'),
      ]),
      LessonCard('למה כפל ארוך עובד', [
        P(r'כל דגימה של $x_2$ שולחת לפלט עותק של $x_1$: מוכפל בערך שלה, ומוזז למקום שלה.'),
        M(r'(x_1*x_2)[n]=\sum_k x_2[k]\,x_1[n-k]'),
        P(
          r'**הפלט הוא סכום העותקים.** בכפל ארוך כל שורה היא עותק אחד, וההזזה ימינה של השורה היא ההזזה בזמן.',
        ),
      ], mark: Mark.definition),
      LessonCard('לשחק עם זה', [
        P(
          r'גוררים דגימה כחולה למעלה או למטה כדי לשנות את $x_1$. בגרף התחתון גוררים כדי להזיז את $n$.',
        ),
        ConvLab(Sig([1, 2, 1], 0), Sig([1, 1, -1], 0)),
        P(
          r'הכתום הוא $x_2$ הפוך ומוזז ל-$n$. בכל מקום ששני הצבעים נפגשים יש מכפלה, והפלט הוא סכומן.',
        ),
      ]),
      LessonCard('בונים את הטבלה', [
        P(r'למעלה $x_1$, מתחתיו $x_2$. בכל לחיצה נוספת שורה אחת.'),
        LongMul(_x1, _x2),
      ], mark: Mark.example),
      LessonCard('שני כללים שקל לשכוח', [
        P('**אין נשיאה.** אם בעמודה יצא 12, כותבים 12. כל עמודה היא דגימה, לא ספרה.'),
        P(
          '**לא מדלגים על אפסים.** דגימה שערכה 0 נותנת שורת אפסים, והשורה הבאה עדיין זזה מקום נוסף. מי שמדלג עליה מזיז את כל ההמשך.',
        ),
        Shot('l05_long_mul', 'הרצאה 5, עמוד 2', caption: 'אותה טבלה במחברת'),
      ], mark: Mark.notebook),
      LessonCard(r'איפה נמצא $n=0$?', [
        P(r'אם $x_1$ חי בקטע $[a,b]$ ו-$x_2$ חי בקטע $[c,d]$, אז התוצאה חיה בקטע:'),
        M(r'[\,a+c,\; b+d\,]'),
        P(
          r'אצלנו $[-1,2]$ ו-$[-3,2]$, ולכן $[-4,4]$. המספר הראשון בטבלה יושב ב-$n=-4$. סופרים ממנו ארבעה צעדים, ושם החץ.',
        ),
        Stems([
          StemRow('(x_1*x_2)', Sig([-1, -1, 1, 0, 4, 0, -7, 4, 3], -4), Role.output),
        ]),
        Shot('l05_support', 'הרצאה 5, עמוד 2'),
      ], mark: Mark.theorem),
      LessonCard('סימן אחד שהתהפך', [
        P(r'בחישוב הידני של הדגימה הראשונה כתוב במחברת:'),
        Shot('l05_first_value', 'הרצאה 5, עמוד 2'),
        P(r'אבל $x_2[-3]=1$, ולכן:'),
        M(r'(x_1*x_2)[-4]=-x_2[-3]=-1'),
        P(
          'התוצאה הסופית שם נכונה, רק השורה הזו לא. בטבלה רואים את זה מיד: המספר הראשון הוא מכפלת שני המספרים הראשונים.',
        ),
      ], mark: Mark.fix),
      LessonCard('בדיקה בחמש שניות', [
        P('סכום הדגימות של הפלט שווה תמיד למכפלת הסכומים:'),
        M(r'\sum_n (x_1*x_2)[n]=\Big(\sum_n x_1[n]\Big)\Big(\sum_n x_2[n]\Big)'),
        P(r'אצלנו: $1\cdot 3=3$. ובתוצאה:'),
        M('-1-1+1+0+4+0-7+4+3=3'),
        P('הבדיקה לא תופסת כל טעות, אבל היא תופסת כמעט כל טעות סימן. שווה חמש שניות במבחן.'),
      ], mark: Mark.tip),
      LessonCard('מתוך 2025 מועד ב, שאלה 1', [
        P(r'מערכת $R$ מורכבת כך: $x$ עובר דרך $2S-T$, ואז שוב דרך $S$. נתון'),
        M(r'\Delta_S=\{1,\underset{\uparrow}{1},-1\}\qquad \Delta_T=\{\underset{\uparrow}{1},-1\}'),
        P(r'למצוא את תגובת ההלם $\Delta_R$.'),
        P(
          r'במבחן הכיוון היה הפוך: נתנו את $\Delta_R$ ואת $\Delta_T$ וביקשו את $\Delta_S$. את זה פותרים בשיעור 57, אבל הבדיקה שם היא בדיוק החישוב הזה.',
        ),
        Steps([
          Step(
            'חיבור במקביל מחבר תגובות הלם. קודם מחשבים את החלק הראשון:',
            r'2\Delta_S-\Delta_T=\{2,\underset{\uparrow}{1},-1\}',
          ),
          Step(
            'חיבור בטור הוא קונבולוציה, ולכן כפל ארוך:',
            r'\begin{array}{rrrrr} 2&1&-1&&\\ 1&1&-1&&\\ \hline 2&1&-1&&\\ &2&1&-1&\\ &&-2&-1&1\\ \hline 2&3&-2&-2&1\end{array}',
          ),
          Step(
            r'שני האותות מתחילים ב-$-1$, ולכן התוצאה מתחילה ב-$-2$:',
            r'\Delta_R=\{2,3,\underset{\uparrow}{-2},-2,1\}',
          ),
          Step(
            r'בדיקה: $2\cdot 1=2$, וגם $2+3-2-2+1=2$. מתאים, וזה בדיוק ה-$\Delta_R$ שנתנו במבחן.',
          ),
        ]),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'conv-length',
        r'ל-$x_1$ יש 5 דגימות ול-$x_2$ יש 3. כמה דגימות יש ב-$x_1*x_2$?',
        options: ['7', '8', '15', '5'],
        answer: 0,
        why: r'בטבלה השורה הראשונה תופסת 5 עמודות, וכל שורה נוספת מוסיפה אחת: $5+3-1=7$.',
        traps: {1: r'חיברת את האורכים. שתי השורות הראשונות חופפות, ולכן מחסירים 1.'},
      ),
      Question(
        'conv-start',
        r'$x_1$ חי בקטע $[-2,1]$ ו-$x_2$ חי בקטע $[0,3]$. באיזה קטע חי $x_1*x_2$?',
        options: [r'$[-2,4]$', r'$[-2,3]$', r'$[0,1]$', r'$[-3,4]$'],
        answer: 0,
        why: r'מחברים התחלות ומחברים סופים: $[-2+0,\;1+3]=[-2,4]$.',
        traps: {
          1: 'זה איחוד הקטעים. בקונבולוציה מחברים את הקצוות.',
          2: 'זה חיתוך הקטעים, והוא מתאים למכפלה של אותות ולא לקונבולוציה.',
        },
      ),
      Question(
        'conv-small',
        r'חשבו $\{1,\underset{\uparrow}{2}\}*\{1,\underset{\uparrow}{-1}\}$.',
        options: [
          r'$\{1,1,\underset{\uparrow}{-2}\}$',
          r'$\{1,\underset{\uparrow}{1},-2\}$',
          r'$\{1,\underset{\uparrow}{-2}\}$',
          r'$\{1,3,\underset{\uparrow}{-2}\}$',
        ],
        answer: 0,
        why: r'השורות הן $1,2$ ומתחתיהן, מוזז, $-1,-2$. הסכום $1,1,-2$. שני האותות מתחילים ב-$-1$, ולכן התוצאה מתחילה ב-$-2$ והחץ תחת האיבר השלישי.',
        traps: {
          1: 'המספרים נכונים. החץ לא: ההתחלות מתחברות.',
          2: 'זו מכפלה דגימה מול דגימה. קונבולוציה היא סכום של עותקים.',
          3: r'בעמודה האמצעית $2+(-1)=1$, לא 3.',
        },
      ),
      Question(
        'conv-sum-check',
        r'$x_1=\{\underset{\uparrow}{1},2,1\}$ ו-$x_2=\{\underset{\uparrow}{3},-1\}$. בלי לחשב את האות עצמו: מה סכום כל הדגימות של $x_1*x_2$?',
        options: ['8', '4', '12', '6'],
        answer: 0,
        why: r'מכפלת הסכומים: $(1+2+1)\cdot(3-1)=4\cdot 2=8$.',
        traps: {3: 'חיברת את הסכומים. צריך להכפיל אותם.'},
      ),
      Question(
        'conv-rect',
        r'מה הערך של $\mathrm{rect}_0^3*\mathrm{rect}_{-2}^1$ בנקודה $n=0$?',
        options: ['3', '4', '2', '1'],
        answer: 0,
        why: r'התוצאה היא משולש $1,2,3,4,3,2,1$ שמתחיל ב-$n=-2$. ב-$n=0$ נמצא האיבר השלישי, 3.',
        traps: {1: r'4 הוא השיא, והוא ב-$n=1$.'},
      ),
      Question(
        'conv-no-carry',
        'בעמודה אחת בכפל הארוך יצא 12. מה כותבים?',
        options: ['12', '2, ומעבירים 1 לעמודה הבאה', '1, ומעבירים 2'],
        answer: 0,
        why: 'כל עמודה היא הערך של דגימה אחת, ודגימה יכולה להיות 12. נשיאה הייתה משנה דגימה שכנה.',
      ),
    ],
    summary: 'כופלים שורה אחרי שורה בלי נשיאה, מחברים התחלות כדי למקם את החץ, ובודקים שמכפלת הסכומים יוצאת.',
    formulas: [
      r'(x_1*x_2)[n]=\sum_k x_1[k]\,x_2[n-k]',
      r'[a,b],\ [c,d]\ \Rightarrow\ [a+c,\,b+d]',
      r'\sum (x_1*x_2)=\sum x_1\cdot\sum x_2',
    ],
  ),
  Lesson(
    20,
    'חלונות ומעריכיות',
    Weight.must,
    'הרצאה 5, מטלה 2',
    goal: 'שני סוגי הקונבולוציות שחוזרים כל הזמן: חלון עם חלון, ואותות אינסופיים שפותרים עם טור הנדסי.',
    cover: Sig([1, 2, 3, 4, 3, 2, 1], -2),
    cards: [
      LessonCard('חלון עם חלון', [
        P(r'לחשב את $\mathrm{rect}_0^3*\mathrm{rect}_{-2}^1$. שני חלונות של ארבע דגימות.'),
        Stems([
          StemRow(r'\mathrm{rect}_0^3', Sig([1, 1, 1, 1], 0), Role.input),
          StemRow(r'\mathrm{rect}_{-2}^1', Sig([1, 1, 1, 1], -2), Role.system),
          StemRow('x', Sig([1, 2, 3, 4, 3, 2, 1], -2), Role.output),
        ]),
        P(r'קודם גדלה החפיפה בין החלונות, ואז קטנה. לאות כזה קוראים **אות משולש**.'),
        P(r'התחום הוא $[0-2,\,3+1]=[-2,4]$, והשיא באמצע שלו, ב-$n=1$.'),
        Shot('l05_triangle', 'הרצאה 5, עמוד 3'),
      ], mark: Mark.example),
      LessonCard('חלונות באורך שונה', [
        Graph(
          [Trace(r'(\mathrm{rect}*\mathrm{rect})[n]', Role.output, _boxes, every: everyOne)],
          x: Ruler(-1, 11, name: 'n'),
          y: Ruler(0, 6),
          knobs: [Knob('L_1', 1, 6, 4), Knob('L_2', 1, 6, 4)],
          say: _boxesSay,
        ),
        P(
          '**הגובה הוא האורך הקצר. האורך הוא סכום האורכים פחות 1.** שני אורכים שווים נותנים משולש, ושונים נותנים טרפז.',
        ),
      ], mark: Mark.theorem),
      LessonCard('אותות אינסופיים', [
        P(r'כאן אין טבלה. מציבים בהגדרה, מוציאים החוצה את מה שלא תלוי ב-$k$, ומזהים טור הנדסי.'),
        M(r'x_1[n]=\begin{cases}2^n&n\ge0\\4^n&n<0\end{cases}\qquad x_2[n]=3^n'),
        Steps([
          Step(
            r'מפצלים את הסכום לפי ההגדרה של $x_1$:',
            r'\sum_{k=-\infty}^{-1}4^k3^{n-k}+\sum_{k=0}^{\infty}2^k3^{n-k}',
          ),
          Step(
            r'$3^{n-k}=3^n\cdot3^{-k}$, ו-$3^n$ יוצא החוצה. בסכום הראשון הופכים $k\to-k$:',
            r'3^n\left[\sum_{k=1}^{\infty}\left(\tfrac34\right)^k+\sum_{k=0}^{\infty}\left(\tfrac23\right)^k\right]',
          ),
          Step(
            'שני טורים הנדסיים, כל אחד עם האיבר הראשון שלו:',
            r'\frac{3/4}{1/4}=3\qquad\frac1{1/3}=3',
          ),
          Step('ולכן:', r'(x_1*x_2)[n]=6\cdot3^n'),
        ]),
        Shot('l05_exp', 'הרצאה 5, עמוד 3'),
      ], mark: Mark.example),
      LessonCard('המדרגה קובעת את הגבולות', [
        P(r'כשיש $u$, הוא מוחק חלק מהסכום. מתרגמים אותו לגבולות לפני שמחשבים:'),
        Grid([
          ['מופיע', r'המשמעות', 'הסכום'],
          [r'$u[k]$', r'$k\ge0$', r'$\sum_{k=0}^{\infty}$'],
          [r'$u[n-k]$', r'$k\le n$', r'$\sum_{k=-\infty}^{n}$'],
          ['שניהם', r'$0\le k\le n$', r'$\sum_{k=0}^{n}$'],
        ]),
        P(
          r'כששניהם מופיעים ו-$n<0$, אין אף $k$ מתאים והתוצאה 0. לכן **קונבולוציה של שני אותות סיבתיים היא סיבתית**.',
        ),
      ], mark: Mark.tip),
      LessonCard('שתי מעריכיות, עם מדרגה ובלי', [
        P(r'$x_1[n]=(\frac13)^nu[n]$. פעם עם $x_2[n]=(\frac12)^n$, ופעם עם $(\frac12)^nu[n]$.'),
        Steps([
          Step(
            r'בלי מדרגה על $x_2$ הסכום הוא מ-0 עד אינסוף:',
            r'\sum_{k=0}^{\infty}\left(\tfrac13\right)^k\left(\tfrac12\right)^{n-k}=\left(\tfrac12\right)^n\sum_{k=0}^{\infty}\left(\tfrac23\right)^k=3\left(\tfrac12\right)^n',
          ),
          Step(
            r'עם שתי המדרגות הסכום נגמר ב-$n$, ונכון רק ל-$n\ge0$:',
            r'\left(\tfrac12\right)^n\cdot\frac{1-(\frac23)^{n+1}}{1-\frac23}=3\left(\tfrac12\right)^n-2\left(\tfrac13\right)^n',
          ),
          Step(r'בדיקה ב-$n=0$: $3-2=1$, ואכן $x_1[0]x_2[0]=1$.'),
        ]),
        Graph(
          [
            Trace(r'(\tfrac13)^nu', Role.input, _third, every: everyOne, faint: true),
            Trace(r'(\tfrac12)^nu', Role.system, _halfPow, every: everyOne, faint: true),
            Trace('x_1*x_2', Role.output, _both, every: everyOne),
          ],
          x: Ruler(-2, 8, name: 'n'),
          y: Ruler(0, 1, step: 0.25),
        ),
      ], mark: Mark.exercise),
      LessonCard('וקונבולוציה מגרף', [
        P('הסעיף האחרון של שאלה 3 במטלה, עם האותות משיעור 13:'),
        Stems([
          StemRow('x_1', Sig([1, 2, 3, 0, 0, 2, 2], 0), Role.input),
          StemRow('x_2', Sig([-2, -2, 2, 2, 0, -2], -2), Role.system),
          StemRow('(x_1*x_2)', Sig([-2, -6, -8, 0, 10, 0, -12, -6, 8, 4, -4, -4], -2), Role.output),
        ]),
        P(r'כפל ארוך עם 6 שורות. התחום $[0-2,\,6+3]=[-2,9]$, כלומר 12 דגימות.'),
        P(r'בדיקה: סכום $x_1$ הוא 10, סכום $x_2$ הוא $-2$, וסכום התוצאה $-20$.'),
      ], mark: Mark.exercise),
    ],
    questions: [
      Question(
        'tri-peak',
        r'איפה השיא של $\mathrm{rect}_0^4*\mathrm{rect}_0^4$, ומה גובהו?',
        options: [r'ב-$n=4$, גובה 5', r'ב-$n=4$, גובה 4', r'ב-$n=5$, גובה 5', r'ב-$n=0$, גובה 5'],
        answer: 0,
        why: r'בכל חלון 5 דגימות, ולכן הגובה 5. התחום $[0,8]$, והאמצע שלו 4.',
        traps: {1: r'ב-$[0,4]$ יש 5 דגימות, לא 4.'},
      ),
      Question(
        'trap-shape',
        'חלון של 6 דגימות בקונבולוציה עם חלון של 3. כמה דגימות נמצאות בגובה המרבי?',
        options: ['4', '3', '6', '1'],
        answer: 0,
        why: r'$1,2,3,3,3,3,2,1$. החלון הקצר נמצא כולו בתוך הארוך ב-$6-3+1=4$ מקומות.',
        traps: {1: '3 הוא הגובה.', 3: 'שיא יחיד יש רק כשהאורכים שווים.'},
      ),
      Question(
        'exp-limits',
        r'מה הגבולות של הסכום $\sum_kx_1[k]u[k]\,x_2[n-k]u[n-k]$ כאשר $n\ge0$?',
        options: [
          r'$k=0$ עד $n$',
          r'$k=0$ עד $\infty$',
          r'$k=-\infty$ עד $n$',
          r'$k=n$ עד $\infty$',
        ],
        answer: 0,
        why: r'$u[k]$ דורש $k\ge0$, ו-$u[n-k]$ דורש $k\le n$.',
      ),
      Question(
        'step-step',
        r'כמה זה $(u*u)[3]$?',
        options: ['4', '3', '1', 'אינסוף'],
        answer: 0,
        why: r'$\sum_{k=0}^31=4$. באופן כללי $(u*u)[n]=n+1$ עבור $n\ge0$.',
        traps: {1: r'מ-0 עד 3 יש ארבעה איברים.'},
      ),
      Question(
        'exp-pull',
        r'מהו $\left(\frac14\right)^nu[n]*\left(\frac12\right)^n$?',
        options: [
          r'$2\left(\frac12\right)^n$',
          r'$\frac43\left(\frac12\right)^n$',
          r'$\left(\frac18\right)^n$',
          r'$2\left(\frac14\right)^n$',
        ],
        answer: 0,
        why: r'$\left(\frac12\right)^n\sum_{k\ge0}\left(\frac14\cdot2\right)^k=\left(\frac12\right)^n\cdot\frac1{1-\frac12}$.',
        traps: {
          1: r'המנה בטור היא $\frac14\cdot2=\frac12$, לא $\frac14$.',
          2: 'זו מכפלה דגימה מול דגימה.',
        },
      ),
    ],
    summary: 'חלון עם חלון: גובה כמו הקצר, אורך סכום פחות 1. מעריכיות: מוציאים החוצה, מתרגמים מדרגות לגבולות, וטור הנדסי.',
    formulas: [
      r'L=L_1+L_2-1,\quad \max=\min(L_1,L_2)',
      r'a^nu[n]*b^nu[n]=\frac{b^{n+1}-a^{n+1}}{b-a}u[n]',
    ],
  ),
  Lesson(
    21,
    'חוקי הקונבולוציה והזזה עם הלם',
    Weight.must,
    'הרצאות 5–6',
    goal:
        'לפתור קונבולוציה עם הלמים בלי לחשב סכום, ולהכיר את החוקים שעליהם בנויות דיאגרמות הבלוקים.',
    exams: ['פלט של מערכת עם שני הלמים, בשלושה מחמשת המבחנים'],
    cover: Sig([1, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 1], -6),
    cards: [
      LessonCard('ארבעה חוקים', [
        M(r'x_1*x_2=x_2*x_1'),
        M(r'x_1*(x_2*x_3)=(x_1*x_2)*x_3'),
        M(r'x_1*(x_2+x_3)=x_1*x_2+x_1*x_3'),
        M(r'x*\delta=x\qquad x*\hat\delta_a=\hat x_a'),
        P('חילוף, קיבוץ, פילוג, ואיבר יחידה. **ההלם הוא ה-1 של הקונבולוציה**, והלם מוזז מזיז.'),
        P(
          'בהמשך: קיבוץ וחילוף אומרים שסדר המערכות בטור לא חשוב, ופילוג אומר שמערכות במקביל מתחברות.',
        ),
      ], mark: Mark.theorem),
      LessonCard('הלם מוזז מזיז', [
        M(r'x*\hat\delta_a=\hat x_a\qquad\text{i.e.}\qquad x[n]*\delta[n-a]=x[n-a]'),
        Steps([
          Step('לפי ההגדרה:', r'\sum_kx[k]\,\delta[n-k-a]'),
          Step(r'ההלם שונה מ-0 רק כאשר $n-k-a=0$, כלומר $k=n-a$. נשאר מחובר אחד:', r'x[n-a]'),
        ]),
        P(
          r'לא להתבלבל עם מכפלה: $x[n]\cdot\delta[n-a]$ משאירה דגימה אחת, ו-$x*\hat\delta_a$ מזיזה את האות כולו.',
        ),
        Shot('l06_shift_proof', 'הרצאה 6, עמוד 1', caption: 'ההוכחה במחברת, דרך החלפת אינדקס'),
      ], mark: Mark.theorem),
      LessonCard('הלם עם הלם', [
        M(r'\hat\delta_a*\hat\delta_b=\hat\delta_{a+b}'),
        Steps([
          Step('לפי ההגדרה:', r'\sum_k\hat\delta_a[k]\,\hat\delta_b[n-k]'),
          Step(
            r'$\hat\delta_a[k]=0$ לכל $k\ne a$, ולכן נשאר רק המחובר $k=a$:',
            r'\hat\delta_b[n-a]=\delta[n-a-b]=\hat\delta_{a+b}[n]',
          ),
        ]),
        P(r'**תיקון למחברת:** בהוכחה כתוב "לכל $k\ne0$". צריך $k\ne a$.'),
        P(
          r'הזזה ב-$a$ ואחריה הזזה ב-$b$ היא הזזה ב-$a+b$. למשל $\delta[n-2]*\delta[n+5]=\delta[n+3]$.',
        ),
        P(
          'עכשיו קונבולוציה של אותות עם מעט דגימות היא פתיחת סוגריים. ההזזות מתנהגות כמו מעריכים בחזקות.',
        ),
      ], mark: Mark.theorem),
      LessonCard('הדוגמה מההרצאה', [
        P(r'$x=\hat\delta_a+\hat\delta_{-a}$. לחשב את $x*x$.'),
        Steps([
          Step(
            'פותחים סוגריים לפי חוק הפילוג:',
            r'\hat\delta_a*\hat\delta_a+\hat\delta_a*\hat\delta_{-a}+\hat\delta_{-a}*\hat\delta_a+\hat\delta_{-a}*\hat\delta_{-a}',
          ),
          Step('מחברים הזזות:', r'\hat\delta_{2a}+\delta+\delta+\hat\delta_{-2a}'),
          Step('ולכן:', r'x*x=\hat\delta_{2a}+2\delta+\hat\delta_{-2a}'),
        ]),
        P(r'עבור $a=3$:'),
        Stems([
          StemRow('x', Sig([1, 0, 0, 0, 0, 0, 1], -3), Role.input),
          StemRow('(x*x)', Sig([1, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 1], -6), Role.output),
        ]),
        Shot('l06_deltas', 'הרצאה 6, עמוד 1'),
      ], mark: Mark.example),
      LessonCard('למה סדר לא משנה', [
        P('ההוכחה משתמשת רק בשתי זהויות האינדקס משיעור 17, הזזה והיפוך:'),
        Steps([
          Step('מתחילים מההגדרה:', r'(x_1*x_2)[n]=\sum_kx_1[k]\,x_2[n-k]'),
          Step(r'מזיזים את האינדקס, $k\to n+k$:', r'\sum_kx_1[n+k]\,x_2[-k]'),
          Step(r'הופכים, $k\to-k$:', r'\sum_kx_1[n-k]\,x_2[k]=(x_2*x_1)[n]'),
        ]),
        P('חוק הפילוג עוד קצר יותר. פותחים סוגריים בתוך הסכום ומפצלים אותו לשניים:'),
        M(r'\sum_kx_1[k]\big(x_2[n-k]+x_3[n-k]\big)'),
        M(r'=\sum_kx_1[k]x_2[n-k]+\sum_kx_1[k]x_3[n-k]'),
        Shot('l05_commute', 'הרצאה 5, עמוד 4'),
      ], mark: Mark.theorem),
      LessonCard('הביטוי שחזר בשלושה מבחנים', [
        M(r'\Delta=\tfrac12\delta[n]\pm\tfrac12\delta[n-2]'),
        P('לפי החוקים כאן, הפלט של מערכת כזו נכתב מיד, בלי אף סכום:'),
        M(r'x*\Delta=\tfrac12x[n]\pm\tfrac12x[n-2]'),
        P(
          'וגם בכיוון השני: רואים את הנוסחה של המערכת, וכותבים את תגובת ההלם שלה. כל שאלת תגובת תדר מתחילה בזה.',
        ),
      ], mark: Mark.exam),
    ],
    questions: [
      Question(
        'law-delta-shift',
        r'למה שווה $x[n]*\delta[n-3]$?',
        options: [r'$x[n-3]$', r'$x[3]\,\delta[n-3]$', r'$x[n+3]$', r'$x[3]$'],
        answer: 0,
        why: 'קונבולוציה עם הלם מוזז מזיזה את האות כולו.',
        traps: {1: r'זו המכפלה $x[n]\cdot\delta[n-3]$.'},
      ),
      Question(
        'law-two-delta',
        r'למה שווה $\delta[n-4]*\delta[n+1]$?',
        options: [r'$\delta[n-3]$', r'$\delta[n-5]$', r'$\delta[n+3]$', r'$0$'],
        answer: 0,
        why: r'$\hat\delta_4*\hat\delta_{-1}=\hat\delta_3$.',
        traps: {1: r'$\delta[n+1]$ הוא הזזה ב-$-1$.', 3: 'זו המכפלה שלהם.'},
      ),
      Question(
        'law-square',
        r'חשבו $(\delta-\hat\delta_1)*(\delta-\hat\delta_1)$.',
        options: [
          r'$\delta-2\hat\delta_1+\hat\delta_2$',
          r'$\delta+\hat\delta_1$',
          r'$\delta-\hat\delta_2$',
          r'$\delta-2\hat\delta_1+\hat\delta_1$',
        ],
        answer: 0,
        why: r'כמו $(1-t)^2=1-2t+t^2$, כאשר $\hat\delta_1$ הוא $t$ ו-$\hat\delta_1*\hat\delta_1=\hat\delta_2$.',
        traps: {1: 'זו המכפלה דגימה מול דגימה.', 2: 'חסרים האיברים המעורבים.'},
      ),
      Question(
        'law-output',
        r'$\Delta=\frac12\delta[n]-\frac12\delta[n-2]$. מה $x*\Delta$ עבור $x=\{\underset{\uparrow}{4},2,4\}$?',
        options: [
          r'$\{\underset{\uparrow}{2},1,0,-1,-2\}$',
          r'$\{\underset{\uparrow}{2},1,2\}$',
          r'$\{\underset{\uparrow}{2},0,-2\}$',
          r'$\{\underset{\uparrow}{2},1,4,1,2\}$',
        ],
        answer: 0,
        why: r'$\{2,1,2,0,0\}$ פחות $\{0,0,2,1,2\}$.',
        traps: {3: 'חיברת במקום לחסר.'},
      ),
      Question(
        'law-parallel',
        r'ידוע ש-$x*h_1=\{\underset{\uparrow}{1},2\}$ ו-$x*h_2=\{\underset{\uparrow}{3},-2\}$. מהו $x*(h_1+h_2)$?',
        options: [
          r'$\{\underset{\uparrow}{4}\}$',
          r'$\{\underset{\uparrow}{3},4,-4\}$',
          r'$\{\underset{\uparrow}{3},-4\}$',
          'אי אפשר לדעת בלי x',
        ],
        answer: 0,
        why: r'לפי חוק הפילוג זה סכום שתי התוצאות: $\{4,0\}$.',
        traps: {1: 'זו קונבולוציה של שתי התוצאות.', 2: 'זו מכפלה שלהן.'},
      ),
    ],
    summary: r'$\delta$ לא משנה, $\hat\delta_a$ מזיז ב-$a$, והזזות מתחברות. עם הלמים פותחים סוגריים במקום לסכם.',
    formulas: [
      r'x*\delta=x,\quad x*\hat\delta_a=\hat x_a',
      r'\hat\delta_a*\hat\delta_b=\hat\delta_{a+b}',
      r'x_1*(x_2+x_3)=x_1*x_2+x_1*x_3',
    ],
  ),
  Lesson(
    22,
    'מכ״ם',
    Weight.background,
    'הרצאה 6',
    goal: 'לראות את הקונבולוציה עם הלמים עובדת במכשיר אמיתי.',
    cover: Sig([0, 1, 2, 3, 4, 0, 0, 0, 1, 2, 3, 4]),
    cards: [
      LessonCard('איך מכ״ם עובד', [
        P(
          'מכ״ם הוא ראשי תיבות של מגלה כיוון ומרחק. הוא משדר פולס קצר של גלי רדיו, הפולס פוגע בעצם, וחלק ממנו חוזר לאנטנה.',
        ),
        Shot('l06_radar', 'הרצאה 6, עמוד 1'),
        P('מודדים כמה זמן עבר עד שההד חזר. מהירות הגל ידועה, ולכן יודעים את המרחק.'),
      ]),
      LessonCard('ההד הוא הזזה', [
        P(r'נסמן ב-$x$ את הפולס. אם ההחזר אידיאלי, מה שחוזר הוא אותו פולס, מאוחר ב-$a$ דגימות:'),
        Stems([
          StemRow('x', Sig([0, 1, 2, 3, 4], 0), Role.input),
          StemRow(r'\hat x_7', Sig([0, 1, 2, 3, 4], 7), Role.output),
        ]),
        M(r'\hat x_a=x*\hat\delta_a'),
        P(r'**עצם רחוק יותר, $a$ גדול יותר.**'),
      ], mark: Mark.definition),
      LessonCard('מדגימות למרחק', [
        P(
          r'גלי רדיו נעים במהירות האור, $3\cdot10^8$ מטר בשנייה. נניח שדוגמים בקצב $f_s=10^6$, וההד מאחר ב-$a=200$ דגימות.',
        ),
        Steps([
          Step('כמה זמן עבר:', r'\frac{200}{10^6}=0.0002\ \mathrm{sec}'),
          Step('כמה הגל עבר בזמן הזה:', r'0.0002\cdot3\cdot10^8=60000\ \mathrm{m}'),
          Step('זו הדרך הלוך **ושוב**, ולכן מחלקים ב-2: העצם במרחק 30 קילומטר.'),
        ]),
        P('החלוקה ב-2 היא מה ששוכחים. הדוגמה הזו היא תוספת, היא לא מופיעה במחברת.'),
      ], mark: Mark.example),
      LessonCard('רכבת פולסים', [
        P(r'המכ״ם משדר שוב ושוב, ולכן יש כמה החזרים. שניים, למשל:'),
        M(r'\hat x_a+\hat x_b=x*(\hat\delta_a+\hat\delta_b)'),
        P('זה חוק הפילוג משיעור 21. **פולס אחד, קונבולוציה עם רכבת הלמים.**'),
        Shot('l06_two_pulses', 'הרצאה 6, עמוד 2'),
      ], mark: Mark.theorem),
      LessonCard('כשההחזרים נפגשים', [
        P('אם שני החזרים קרובים מדי הם נכנסים זה בזה, והאות שמתקבל לא נראה כמו אף אחד מהם:'),
        Graph(
          [Trace('(x*(\\hat\\delta_a+\\hat\\delta_b))[n]', Role.output, _echoes, every: everyOne)],
          x: Ruler(0, 14, name: 'n'),
          y: Ruler(0, 8, step: 2),
          knobs: [Knob('a', 0, 9, 1), Knob('b', 0, 9, 7)],
          say: _echoesSay,
        ),
        P('לכן משדרים פולסים קצרים, ומחכים ביניהם.'),
        Shot('l06_overlap', 'הרצאה 6, עמוד 2'),
      ], mark: Mark.example),
      LessonCard('מה עוד חסר', [
        P('בעולם האמיתי ההד חלש ומכוסה ברעש, ובגרף לא רואים איפה הוא מתחיל.'),
        P(
          'הפתרון הוא לחפש בתוך הרעש את המקום שהכי **דומה** לפולס ששידרנו. מידת הדמיון הזו נקראת מתאם, והיא הנושא של הפרק הבא.',
        ),
      ]),
    ],
    questions: [
      Question(
        'radar-far',
        'עצם התרחק מהאנטנה. מה קורה להד שלו?',
        options: [
          r'$a$ גדל, וההד זז ימינה',
          r'$a$ קטן, וההד זז שמאלה',
          'ההד מתהפך',
          'משתנה התדר בלבד',
        ],
        answer: 0,
        why: 'הדרך הלוך ושוב ארוכה יותר, ולכן ההד מגיע מאוחר יותר.',
      ),
      Question(
        'radar-distance',
        r'ההד חזר אחרי $0.0001$ שנייה. מה המרחק לעצם? מהירות הגל $3\cdot10^8$ מטר בשנייה.',
        options: ['15 ק״מ', '30 ק״מ', '60 ק״מ', '3 ק״מ'],
        answer: 0,
        why: r'$0.0001\cdot3\cdot10^8=30000$ מטר, הלוך ושוב. בכיוון אחד זה חצי.',
        traps: {1: 'זו הדרך הלוך ושוב.'},
      ),
      Question(
        'radar-model',
        r'פולס $x$ חוזר משלושה עצמים, אחרי 2, 5 ו-9 דגימות. מה נקלט?',
        options: [
          r'$x*(\hat\delta_2+\hat\delta_5+\hat\delta_9)$',
          r'$x\cdot(\hat\delta_2+\hat\delta_5+\hat\delta_9)$',
          r'$x*\hat\delta_{16}$',
          r'$3x$',
        ],
        answer: 0,
        why: 'שלושה עותקים מוזזים, וסכומם הוא קונבולוציה עם שלושה הלמים.',
        traps: {1: 'מכפלה הייתה משאירה שלוש דגימות בלבד.', 2: 'זו הזזה אחת, אחרי הזזה אחרי הזזה.'},
      ),
      Question(
        'radar-sum',
        r'$x=\{\underset{\uparrow}{1},2\}$. מהו $x*(\delta+\hat\delta_1)$?',
        options: [
          r'$\{\underset{\uparrow}{1},3,2\}$',
          r'$\{\underset{\uparrow}{1},2,1,2\}$',
          r'$\{\underset{\uparrow}{2},4\}$',
          r'$\{\underset{\uparrow}{1},2,2\}$',
        ],
        answer: 0,
        why: r'$\{1,2,0\}+\{0,1,2\}$. באמצע שני העותקים נפגשים.',
        traps: {1: r'זה $x*(\delta+\hat\delta_2)$.'},
      ),
      Question(
        'radar-gap',
        'בפולס 5 דגימות. מה ההפרש הקטן ביותר בין שני החזרים שבו הם לא נוגעים?',
        options: ['5', '4', '6', '10'],
        answer: 0,
        why: r'אם הראשון תופס את $0,\dots,4$, השני יכול להתחיל ב-5.',
      ),
    ],
    summary:
        r'הד הוא הזזה, והזזה היא קונבולוציה עם הלם. כמה הדים: $x*(\hat\delta_a+\hat\delta_b)$.',
    formulas: [r'\hat x_a=x*\hat\delta_a', r'\hat x_a+\hat x_b=x*(\hat\delta_a+\hat\delta_b)'],
  ),
]);
