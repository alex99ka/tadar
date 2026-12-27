import 'content/course.dart';
import 'content/terms.dart';
import 'dsp.dart';
import 'model.dart';

const _notation = '''
- אות בדיד נכתב כסדרה עם חץ תחת n=0, למשל \$\\{1,\\underset{\\uparrow}{2},3\\}\$. מחוץ לסדרה הכול אפס.
- \$\\Delta_S[n]\$ היא תגובת ההלם של המערכת S. \$T\\circ S\$ הוא חיבור בטור, \$S+T\$ חיבור במקביל.
- \$\\mathcal{F}_x[k]\$ הוא ה-DFT, בלי נרמול. \$H_S(f)\$ היא תגובת התדר, כאשר f הוא תדר מנורמל (לא ω).
- \$j=\\sqrt{-1}\$, ו-Arg תמיד בקטע \$(-\\pi,\\pi]\$.
- \$\\mathrm{rect}_a^b\$ שווה 1 כאשר \$a\\le n\\le b\$ ואפס בשאר.
- מתאם צולב נכתב \$(x_1\\bar{*}x_2)[n]=\\sum_k x_1[k]\\overline{x_2[k-n]}\$, ו-\$\\bar x[n]=\\overline{x[-n]}\$.''';

const _letters = ['א', 'ב', 'ג', 'ד', 'ה'];

/// The words of a block, for someone who can't see the screen. Graphs become
/// the numbers behind them.
String plain(Block b) => switch (b) {
  P(:final text) => text,
  M(:final tex) => '\$\$$tex\$\$',
  Stems(:final rows) => [
    for (final r in rows) 'גרף דגימות: \$${r.name}=${seqTex(r.sig)}\$',
  ].join('\n'),
  Dft b =>
    'ה-DFT של \$${b.name}\$, מחזור \$N=${b.period}\$. גודל ופאזה: '
        '${[for (var k = 0; k < b.period; k++) '\$|\\mathcal{F}_${b.name}[$k]|=${short(mag(b[k]))},\\ \\mathrm{Arg}=${short(phase(b[k]))}\$'].join('; ')}.',
  Diagram(:final body, :final frame) =>
    'דיאגרמת בלוקים: \$${frame.isEmpty ? '' : '$frame='}${body.tex}\$ (כתוב כהרכבה, הימנית פועלת ראשונה).',
  Shot(:final source, :final caption) => '[צילום, $source. ${caption ?? ''}]',
  LongMul(:final a, :final b, :final aName, :final bName) =>
    'טבלת כפל ארוך של \$$aName=${seqTex(a)}\$ ו-\$$bName=${seqTex(b)}\$. '
        'התוצאה \$${seqTex(conv(a, b))}\$.',
  ConvLab(:final a, :final b, :final corr) =>
    '[הדגמה אינטראקטיבית של ${corr ? 'מתאם צולב' : 'קונבולוציה'}, בהתחלה \$x_1=${seqTex(a)}\$ ו-\$x_2=${seqTex(b)}\$]',
  Graph(:final traces, :final x, :final knobs, :final say) => [
    'גרף בתחום ${_range(x)}: ${traces.where((t) => t.name.isNotEmpty).map((t) => '\$${t.name}\$${t.every == null ? '' : ' (דגימות)'}').join(', ')}.',
    if (knobs.isNotEmpty) _knobs(knobs),
    if (say != null) 'כתוב מתחתיו: ${say([for (final k in knobs) k.at])}',
  ].join(' '),
  Plane(:final dots, :final moving, :final knobs, :final say, :final axes) => [
    '${axes == null ? 'המישור המרוכב, עם הנקודות' : 'חצים במישור (שתי דגימות לכל אות):'} '
        '${(moving?.call([for (final k in knobs) k.at]) ?? dots).map((d) => '\$${d.name.isEmpty ? '' : '${d.name}='}${axes != null ? '(${short(d.re)},${short(d.im)})' : '${short(d.re)}${d.im < 0 ? '-' : '+'}${short(d.im.abs())}j'}\$').join(', ')}.',
    if (knobs.isNotEmpty) _knobs(knobs),
    if (say != null) 'כתוב מתחתיו: ${say([for (final k in knobs) k.at])}',
  ].join(' '),
  Code(:final text, :final out) =>
    '```python\n$text\n```${out == null ? '' : '\nמודפס:\n```\n$out\n```'}',
  Grid(:final rows) => rows.map((r) => '| ${r.join(' | ')} |').join('\n'),
  Steps(:final steps) => [
    for (final (i, s) in steps.indexed)
      'צעד ${i + 1}: ${s.text}${s.tex == null ? '' : '\n\$\$${s.tex}\$\$'}',
  ].join('\n'),
};

String _range(Ruler a) =>
    '\$[${a.pi ? piTex(a.from) : short(a.from)},${a.pi ? piTex(a.to) : short(a.to)}]\$';

String _knobs(List<Knob> knobs) =>
    'אפשר להזיז את ${knobs.map((k) => '\$${k.name}\$ (בהתחלה \$${k.pi ? piTex(k.at) : short(k.at)}\$)').join(', ')}.';

const _hello =
    'יש לי מבחן בקורס "מבוא לעיבוד אותות סיפרתי" (DSP), ומשהו לא ברור לי. '
    'אשמח להסבר בעברית, שלב אחרי שלב, בסימונים של הקורס שמופיעים כאן. '
    'אם יש טעות בחומר עצמו, חשוב לי לדעת.';

String _pictures(int n) => n == 1
    ? '## תמונה\nמצורף צילום המסך שלי.'
    : '## תמונות\nמצורפות $n תמונות: המסך שלי וצילומים מהמחברת או מהשאלון.';

String _concepts(String body) =>
    '### מושגים שמופיעים כאן\n${termsIn(body).map((t) => '- ${t.name}: ${t.short}').join('\n')}';

/// A question from a past paper, whole, with the solution of one [part] or of
/// all of them.
String askAboutExam({
  required Paper paper,
  required Problem problem,
  Part? part,
  String doubt = '',
  int pictures = 0,
}) {
  final parts = part == null ? problem.parts : [part];
  final question = [
    ...problem.given.map(plain),
    if (problem.fix case final fix?) 'תיקון לשאלון: $fix',
    for (final p in problem.parts) '(${p.letter}) (${p.points} נק׳) ${p.ask}',
  ].join('\n');
  final solution = [
    for (final p in parts) '### סעיף ${p.letter}\n${p.solution.map(plain).join('\n')}',
  ].join('\n\n');
  final from = problem.lessons.map(lessonAt);
  return [
    _hello,
    '## מה לא הבנתי\n${doubt.trim().isEmpty ? 'את הדרך לפתרון${part == null ? '' : ' של סעיף ${part.letter}'}. הסבר מאיפה מתחילים ולמה כל צעד נכון.' : doubt.trim()}',
    [
      '## ההקשר',
      'שאלה ${problem.n} ממבחן ${paper.title}, ${problem.points} נקודות מתוך 100. שלוש שעות, שלוש שאלות. מותרים מחשבון ודף נוסחאות, וחייבים לנמק.',
      'השיעורים שמלמדים את זה: ${from.map((l) => l.title).join('; ')}.',
      if (from.any((l) => l.formulas.isNotEmpty))
        'נוסחאות:\n${from.expand((l) => l.formulas).toSet().map((f) => '- \$$f\$').join('\n')}',
    ].join('\n'),
    '### סימונים בקורס\n${_notation.trim()}',
    if (termsIn('$question\n$solution').isNotEmpty) _concepts('$question\n$solution'),
    '## השאלה המלאה\n$question',
    '## הפתרון שקיבלתי\n$solution',
    if (pictures > 0) _pictures(pictures),
  ].join('\n\n');
}

/// Everything needed to answer without having seen the app: the course and
/// its notation, the lesson and what it covered so far, the whole question
/// with what was picked and the solution, or the card on screen.
String askClaudeText({
  required Lesson lesson,
  LessonCard? card,
  Question? question,
  List<int>? order,
  int? picked,
  String doubt = '',
  int pictures = 0,
}) {
  final body = question != null
      ? [question.text, ...question.given.map(plain), ...question.options, question.why].join('\n')
      : card == null
      ? lesson.goal
      : [card.title, ...card.blocks.map(plain)].join('\n');
  final shown = order ?? [for (var i = 0; i < (question?.options.length ?? 0); i++) i];
  final at = card == null ? lesson.cards.length : lesson.cards.indexOf(card);
  final chapter = chapterOf(lesson);

  return [
    _hello,
    '## מה לא הבנתי\n${doubt.trim().isEmpty ? (question == null ? 'את הכרטיס הזה. הסבר אותו אחרת, עם דוגמה.' : 'את הדרך לתשובה. הסבר למה היא נכונה ולמה האחרות לא.') : doubt.trim()}',
    [
      '## ההקשר',
      'פרק ${chapter.letter}, ${chapter.title}. שיעור ${lesson.n}: ${lesson.title}.',
      if (lesson.goal.isNotEmpty) 'מטרת השיעור: ${lesson.goal}',
      'מקור: ${lesson.source}.',
      if (lesson.exams.isNotEmpty) 'הופיע במבחנים: ${lesson.exams.join('; ')}.',
      if (at > 0) 'מה השיעור כבר הסביר: ${lesson.cards.take(at).map((c) => c.title).join('; ')}.',
      if (lesson.formulas.isNotEmpty)
        'נוסחאות השיעור:\n${lesson.formulas.map((f) => '- \$$f\$').join('\n')}',
    ].join('\n'),
    '### סימונים בקורס\n${_notation.trim()}',
    if (termsIn(body).isNotEmpty) _concepts(body),
    if (question != null)
      [
        '## השאלה המלאה',
        question.text,
        ...question.given.map(plain),
        for (final (i, o) in shown.indexed) '${_letters[i]}. ${question.options[o]}',
        '',
        if (picked != null)
          'עניתי: ${_letters[shown.indexOf(picked)]}${picked == question.answer ? ' (נכון)' : ' (לא נכון)'}'
        else
          'עוד לא עניתי.',
        'התשובה הנכונה: ${_letters[shown.indexOf(question.answer)]}',
        'ההסבר שקיבלתי: ${question.why}',
      ].join('\n')
    else if (card != null)
      '## הכרטיס שעל המסך\n**${card.title}**\n${card.blocks.map(plain).join('\n')}',
    if (pictures > 0) _pictures(pictures),
  ].join('\n\n');
}
