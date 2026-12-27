import 'dsp.dart';

/// How much a topic counts in the exam, from the five past papers.
enum Weight {
  must('חובה למבחן', 3),
  useful('מועיל', 2),
  background('רקע', 1);

  const Weight(this.label, this.height);
  final String label;
  final int height;
}

/// The notebook's own margin words.
enum Mark {
  none(''),
  definition('הגדרה'),
  theorem('משפט'),
  example('דוגמה'),
  solution('פתרון'),
  notebook('מהמחברת'),
  fix('תיקון למחברת'),
  tip('טיפ'),
  exam('מהמבחן');

  const Mark(this.label);
  final String label;
}

/// A signal's role keeps its colour in every lesson.
enum Role { input, system, output }

/// Text everywhere takes `$math$` and `**bold**`; terms link by themselves.
sealed class Block {
  const Block();
}

class P extends Block {
  const P(this.text);
  final String text;
}

class M extends Block {
  const M(this.tex, {this.note});
  final String tex;

  /// The grey remark beside a step.
  final String? note;
}

class StemRow {
  const StemRow(this.name, this.sig, this.ink);

  /// TeX.
  final String name;
  final Sig sig;
  final Role ink;
}

/// One plot per signal, under each other, on one shared n axis.
class Stems extends Block {
  const Stems(this.rows, {this.caption});
  final List<StemRow> rows;
  final String? caption;
}

class Shot extends Block {
  const Shot(this.name, this.source, {this.caption});

  /// assets/notebook/[name].webp, cut by tool/build_shots.py.
  final String name;
  final String source;
  final String? caption;
}

/// Long multiplication, revealed row by row.
class LongMul extends Block {
  const LongMul(this.a, this.b, {this.aName = 'x_1', this.bName = 'x_2'});
  final Sig a, b;
  final String aName, bName;
}

/// Hands-on convolution: drag x₁'s samples, move n, watch the sum and output.
class ConvLab extends Block {
  const ConvLab(this.a, this.b);
  final Sig a, b;
}

class Step {
  const Step(this.text, [this.tex]);
  final String text;
  final String? tex;
}

/// A worked solution, one step per tap.
class Steps extends Block {
  const Steps(this.steps);
  final List<Step> steps;
}

class LessonCard {
  const LessonCard(this.title, this.blocks, {this.mark = Mark.none});
  final String title;
  final Mark mark;
  final List<Block> blocks;
}

class Question {
  const Question(
    this.id,
    this.text, {
    this.given = const [],
    required this.options,
    required this.answer,
    required this.why,
    this.traps = const {},
  });

  /// Never reused or renamed: progress is stored under it.
  final String id;
  final String text;
  final List<Block> given;
  final List<String> options;
  final int answer;
  final String why;

  /// What a wrong option gives away, by its index.
  final Map<int, String> traps;
}

class Lesson {
  const Lesson(
    this.n,
    this.title,
    this.weight,
    this.source, {
    this.goal = '',
    this.exams = const [],
    this.cover,
    this.cards = const [],
    this.questions = const [],
    this.summary = '',
    this.formulas = const [],
  });

  final int n;
  final String title;
  final Weight weight;

  /// Where it comes from: lectures and exercise sheets.
  final String source;
  final String goal;

  /// Past papers that needed it.
  final List<String> exams;
  final Sig? cover;
  final List<LessonCard> cards;
  final List<Question> questions;
  final String summary;

  /// TeX, for the summary and for the context sent with a question.
  final List<String> formulas;

  bool get ready => cards.isNotEmpty;
}

class Chapter {
  const Chapter(this.letter, this.title, this.lessons);
  final String letter;
  final String title;
  final List<Lesson> lessons;
}

/// A concept. Its [forms] turn into links wherever they appear in a text.
class Term {
  const Term(
    this.id,
    this.name, {
    required this.forms,
    required this.short,
    this.tex,
    this.full = const [],
    required this.lesson,
  });

  final String id;
  final String name;

  /// Every spelling to catch, without prefixes (ה, ב, ל, ו, ש, כ, מ).
  final List<String> forms;

  /// One or two sentences for the popup.
  final String short;
  final String? tex;
  final List<Block> full;

  /// The lesson that teaches it.
  final int lesson;
}
