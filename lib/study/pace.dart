import 'dart:math';

/// Where the work stands against a steady plan: every lesson by [finish], then
/// the past papers up to the exam. Days are `dayOf` numbers.
class Pace {
  Pace({
    required int start,
    required int exam,
    required this.today,
    required this.lessons,
    required this.done,
    required this.papers,
    required this.sat,
    // Ten days for the papers, less when the whole time is short.
  }) : finish = exam - min(10, max(1, exam - start) ~/ 4) {
    onPapers = done >= lessons;
    int by(int day) => onPapers
        ? _by(day, finish, exam, papers)
        : _by(day, min(start, finish - 1), finish, lessons);
    final have = onPapers ? sat : done;
    goal = by(today);
    behind = max(0, by(today - 1) - have);
    left = max(0, goal - have);
    ahead = max(0, have - goal);
    final end = !onPapers && today < finish ? finish : exam;
    perDay = ((onPapers ? papers : lessons) - have) / max(1, end - today);
  }

  final int today, lessons, done, papers, sat;

  /// The first day kept for the papers.
  final int finish;
  late final bool onPapers;

  /// How many should be done by tonight, how many were missing this morning,
  /// how many are still missing for tonight, and how many are done beyond it.
  late final int goal, behind, left, ahead;

  /// What is enough from now on to finish on time.
  late final double perDay;

  /// [n] things spread evenly over the days [from] to [to] - 1: how many are
  /// due by the end of [day].
  static int _by(int day, int from, int to, int n) =>
      day < from ? 0 : min(n, (n * (day - from + 1) / (to - from)).ceil());

  String _count(int n) => switch (n) {
    1 => onPapers ? 'מבחן אחד' : 'שיעור אחד',
    2 => onPapers ? 'שני מבחנים' : 'שני שיעורים',
    _ => '$n ${onPapers ? 'מבחנים' : 'שיעורים'}',
  };

  /// How it stands, and what to do about it.
  (String, String) get words {
    final day = DateTime.fromMillisecondsSinceEpoch(finish * 86400000, isUtc: true);
    final date = '${day.day}.${day.month}';
    if (onPapers && sat >= papers) {
      return ('הכול הושלם', 'כל השיעורים וכל המבחנים. עד המבחן נשארת החזרה.');
    }
    if (onPapers && today < finish) {
      return ('כל השיעורים הושלמו', 'לפי התוכנית מבחני העבר מתחילים ב-$date. אפשר גם קודם.');
    }
    if (behind > 0) {
      final daily = perDay.ceil();
      final until = !onPapers && today < finish ? ', ולסיים לפני $date' : ' עד המבחן';
      final slow = daily < left ? ' אפשר גם ${daily == 1 ? 'אחד' : daily} ביום$until.' : '';
      return ('פיגור של ${_count(behind)}', 'להשלמה היום: ${_count(left)}.$slow');
    }
    if (left > 0) {
      final end = onPapers ? '' : ' בקצב הזה מסיימים הכול לפני $date.';
      return ('בקצב', 'להיום: ${_count(left)}.$end');
    }
    return (ahead > 0 ? 'יתרון של ${_count(ahead)}' : 'בקצב', 'המנה של היום הושלמה.');
  }
}
