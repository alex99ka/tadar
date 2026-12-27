import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/errors.dart';
import 'progress.dart';
import 'review.dart';

/// One reminder: when, and what waits then.
typedef Reminder = ({DateTime at, String title, String body});

/// A reminder for every evening until the exam, written ahead with what will
/// be waiting by then. Studying re-plans them, so today's goes quiet.
List<Reminder> planReminders(Progress p, DateTime now) {
  final minutes = p.remindAt;
  if (minutes == null) return const [];
  final lesson = p.nextNew;
  final today = dayOf(now);
  return [
    // shortcut: two months ahead, enough for one semester's exam.
    for (var i = p.studied(today) ? 1 : 0; i < 60 && i < p.daysLeft(now); i++)
      if (DateTime(now.year, now.month, now.day + i, minutes ~/ 60, minutes % 60) case final at
          when at.isAfter(now))
        if (_words(lesson?.title, p.due(today + i).length) case (final title, final body)?)
          (at: at, title: title, body: '$body ${_left(p.daysLeft(at))}'),
  ];
}

(String, String)? _words(String? lesson, int due) => switch ((lesson, due)) {
  (null, 0) => null,
  (null, 1) => ('שאלה אחת מחכה לחזרה', 'דקה, וזה מאחוריך.'),
  (null, _) => ('$due שאלות מחכות לחזרה', 'כמה דקות, וזה מאחוריך.'),
  (final l?, 0) => ('השיעור הבא: $l', '10 דקות.'),
  (final l?, 1) => ('השיעור הבא: $l', '10 דקות, ועוד שאלה אחת לחזרה.'),
  (final l?, _) => ('השיעור הבא: $l', '10 דקות, ועוד $due שאלות לחזרה.'),
};

String _left(int days) => switch (days) {
  1 => 'המבחן מחר.',
  2 => 'יומיים למבחן.',
  <= 10 => '$days ימים למבחן.',
  _ => '$days יום למבחן.',
};

final _plugin = FlutterLocalNotificationsPlugin();
Future<bool?>? _started;

bool get _here => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

Future<void> _start() => _started ??= _plugin.initialize(
  settings: const InitializationSettings(android: AndroidInitializationSettings('ic_stat')),
);

/// Hands the phone the current plan in place of the old one.
Future<void> syncReminders() async {
  if (!_here) return;
  try {
    await _start();
    await _plugin.cancelAll();
    for (final (i, r) in planReminders(Progress.instance, DateTime.now()).indexed) {
      await _plugin.zonedSchedule(
        id: i,
        title: r.title,
        body: r.body,
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC),
        // Inexact ones may come up to an hour late.
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails('daily', 'תזכורת יומית'),
        ),
      );
    }
    // The phone lies locked beside the paper: it has to ring by itself.
    if (Progress.instance.sitting case (_, final start)) {
      final end = start.add(Progress.sittingTime);
      if (end.isAfter(DateTime.now())) {
        await _plugin.zonedSchedule(
          id: 1000,
          title: 'נגמר הזמן',
          body: 'שלוש שעות עברו. מגישים ועוברים לבדיקה.',
          scheduledDate: tz.TZDateTime.from(end, tz.UTC),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'sitting',
              'סוף הסימולציה',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
        );
      }
    }
  } catch (e, stack) {
    recordError('P4', e, stack);
  }
}

/// Asks the phone for permission to notify. True when it is there.
Future<bool> allowReminders() async {
  if (!_here) return false;
  try {
    await _start();
    return await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission() ??
        false;
  } catch (e, stack) {
    recordError('P4', e, stack); // a clock without a bell still runs
    return false;
  }
}
