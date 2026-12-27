import 'dart:math';

/// The calendar day of [t] as a plain number, so a day later is always + 1.
int dayOf(DateTime t) => DateTime.utc(t.year, t.month, t.day).millisecondsSinceEpoch ~/ 86400000;

/// Days until a question comes back, by how many times it was known in a row.
const reviewSteps = [1, 3, 7, 14];

/// Where one question stands in the spaced review. Days are [dayOf] numbers.
class Recall {
  const Recall({required this.box, required this.due, required this.right, required this.asked});
  Recall.fromJson(List<dynamic> j)
    : box = j[0] as int,
      due = j[1] as int,
      right = j[2] as bool,
      asked = j[3] as int;

  final int box, due, asked;

  /// The last answer.
  final bool right;

  List<Object> toJson() => [box, due, right, asked];
}

/// Known: the next step. Missed: from the start, tomorrow. The gap is at most
/// half the way to the exam, so everything comes up again before it.
Recall recall(Recall? was, {required bool right, required int today, required int exam}) {
  // Knowing it again before its day proves nothing yet.
  if (right && was != null && today < was.due) {
    return Recall(box: was.box, due: was.due, right: true, asked: today);
  }
  final box = right && was != null ? min(was.box + 1, reviewSteps.length - 1) : 0;
  return Recall(
    box: box,
    due: today + min(reviewSteps[box], max(1, (exam - today) ~/ 2)),
    right: right,
    asked: today,
  );
}
