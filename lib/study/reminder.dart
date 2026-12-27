import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

import '../config.dart';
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

bool get _windows => !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

/// Android and Windows ring by themselves, with the app closed.
bool get remindersWork => _windows || !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

Future<void> _start() => _started ??= _plugin.initialize(
  settings: const InitializationSettings(
    android: AndroidInitializationSettings('ic_stat'),
    // Both ids are also in installer/app.iss and windows/runner/main.cpp.
    windows: WindowsInitializationSettings(
      appName: AppConfig.name,
      appUserModelId: 'com.alex99ka.tadar',
      guid: '805D3226-99F1-43AB-8D15-3FC1C5DFF29F',
    ),
  ),
  // Android opens the app by itself. Here a second copy brings the first
  // one's window forward and leaves (main.cpp).
  onDidReceiveNotificationResponse: (_) {
    if (_windows) Process.start(Platform.resolvedExecutable, const []).ignore();
  },
);

/// Hands the device the current plan in place of the old one.
Future<void> syncReminders() async {
  if (!remindersWork) return;
  try {
    await _start();
    await _plugin.cancelAll();
    final p = Progress.instance;
    if (_windows && (p.remindAt != null || p.sitting != null)) await _introduce();
    // shortcut: two weeks ahead on the PC, where each one holds the window up
    // for 10 ms. Opening the app plans the next two.
    final plan = planReminders(Progress.instance, DateTime.now()).take(_windows ? 14 : 60);
    for (final (i, r) in plan.indexed) {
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

/// Windows silently drops whatever an app schedules until the app has shown
/// one notification by itself. So the first one comes at once.
Future<void> _introduce() async {
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool('introduced') ?? false) return;
  await _plugin.show(
    id: 1001,
    title: 'ההתראות פועלות',
    body: 'כאן תופיע התזכורת היומית, וגם סוף הזמן בסימולציה של מבחן.',
  );
  await prefs.setBool('introduced', true);
}

/// Asks the phone for permission to notify. True when it is there.
Future<bool> allowReminders() async {
  if (!remindersWork) return false;
  try {
    await _start();
    if (_windows) return true; // it never asks
    return await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission() ??
        false;
  } catch (e, stack) {
    recordError('P4', e, stack); // a clock without a bell still runs
    return false;
  }
}
