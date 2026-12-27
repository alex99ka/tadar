<div dir="rtl">

# תדר

אפליקציית לימוד למבחן ב"מבוא לעיבוד אותות סיפרתי" (קורס 14221501). אני לומד באקדמית תל אביב-יפו, ובניתי אותה לקראת המבחן בפברואר 2027. היא חינמית, בעברית, ועובדת בלי אינטרנט ובלי הרשמה.

## התקנה

| | קובץ | איך מתקינים |
|---|---|---|
| **אנדרואיד** | [tadar-0.8.0.apk](https://github.com/alex99ka/tadar/releases/download/trial-9/tadar-0.8.0.apk) | פותחים את הקובץ, מאשרים התקנה ממקור לא מוכר ומתקינים |
| **Windows** | [tadar-setup-0.8.0.exe](https://github.com/alex99ka/tadar/releases/download/trial-9/tadar-setup-0.8.0.exe) | מפעילים את הקובץ. הוא לא חתום, ולכן Windows מזהיר: "מידע נוסף" ואז "הפעל בכל זאת" |

גרסאות חדשות מופיעות ב[דף הגרסאות](https://github.com/alex99ka/tadar/releases). מתקינים אותן מעל הקיימת, וההתקדמות נשמרת.

אין גרסה לאייפון.

## מה יש באפליקציה

<p>
<img src="docs/images/home.webp" width="170" alt="מסך הבית: הקצב מול תאריך המבחן ומפת השיעורים">
<img src="docs/images/lesson.webp" width="170" alt="עמוד בשיעור עם צילום מהמחברת">
<img src="docs/images/graph.webp" width="170" alt="גרף של תגובת תדר עם סליידר">
<img src="docs/images/exams.webp" width="170" alt="חמשת מבחני העבר ומה נשאל בהם">
</p>

- **67 שיעורים של עשר דקות** על כל חומר הקורס, עם צילומים מהמחברת וגרפים שאפשר להזיז.
- **חמישה מבחני עבר** כסימולציה של שלוש שעות, עם פתרון מלא בצעדים וסימון עצמי.
- **חזרה מרווחת:** כל שאלה חוזרת אחרי 1, 3, 7 ו-14 ימים. טעות חוזרת מחר.
- **קצב:** מסך הבית אומר אם עומדים בזמן, ביתרון או בפיגור מול תאריך המבחן.
- **מושגים:** לחיצה על מושג בתוך שיעור פותחת הסבר קצר, ומשם את ההגדרה המלאה.
- **"שאל את Claude":** שולח שאלה שלמה, עם ההקשר והתמונות, לאפליקציית Claude.

## טלפון ומחשב

ההתקדמות נשמרת רק במכשיר. כדי להמשיך במכשיר אחר: הגדרות, "שמירת ההתקדמות לקובץ", שולחים את הקובץ למכשיר השני, ושם הגדרות, "פתיחת קובץ התקדמות". מה שנלמד בשני המכשירים מתחבר.

## קרדיט

תודה לד״ר בועז כהן, מרצה הקורס באקדמית תל אביב-יפו. השיעורים נכתבו לפי ההרצאות שלו, והמטלות ושאלות המבחנים הן שלו. כל הזכויות על חומר הקורס שמורות לו.

זה פרויקט של סטודנט, ולא פרסום רשמי של המרצה או של המכללה. ההסברים והפתרונות נכתבו כאן, והאחריות לטעויות בהם היא שלי. מצאתם טעות? אפשר לפתוח [Issue](https://github.com/alex99ka/tadar/issues).

</div>

## Work on it

Flutter, built from the [`app-shell`](https://github.com/alex99ka/app-shell) starter.

```sh
flutter pub get
flutter analyze
flutter test          # also draws every screen into build/shots/
flutter build apk --release --target-platform android-arm64,android-x64
bash tool/build_windows.sh   # the Windows installer, into dist/
```

- `lib/study/content/`: the lessons, one file per chapter. `const` data, LaTeX in raw strings.
- `lib/study/dsp.dart`: the maths behind every plot and every checked answer.
- `lib/study/ask_claude.dart`: the text a question is sent to Claude with. No API.
- `lib/study/transfer.dart`: moving the progress between devices by a file.
- `lib/ui/study/notebook.dart`: the squared page and everything drawn on it.
- `lib/core/`: the starter's core. Runs without Firebase until
  `lib/firebase_options.dart` is filled in (`AppConfig.connected`).

A release build needs `android/key.properties` (gitignored) with a signing key.
