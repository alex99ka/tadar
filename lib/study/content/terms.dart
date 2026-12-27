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
    short: 'אות ששווה 1 ב-n=0 ו-0 בכל מקום אחר.',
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
    short: 'ערך אחד של אות בדיד, במקום n אחד.',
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
];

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
