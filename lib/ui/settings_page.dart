import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config.dart';
import '../core/app_info.dart';
import '../core/auth.dart';
import '../core/diagnostics.dart';
import '../core/errors.dart';
import '../core/export.dart';
import '../core/home_widgets.dart';
import '../core/lock.dart';
import '../core/notifications.dart';
import '../core/report.dart';
import '../core/settings_store.dart';
import '../core/tour.dart';
import '../study/progress.dart';
import '../study/reminder.dart';
import '../study/share_app.dart';
import '../study/transfer.dart';
import 'skeleton.dart';
import 'study/notebook.dart' show widest;

/// The standard set, in this order: updates, sign-in and security, look,
/// notifications, help, data, account. A new app adds its own section above
/// "עזרה".
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool? _fingerprint;

  @override
  void initState() {
    super.initState();
    fingerprintSetting().then((v) {
      if (mounted) setState(() => _fingerprint = v);
    });
  }

  ScaffoldMessengerState get _messenger => ScaffoldMessenger.of(context);
  void _say(String text) => _messenger.showSnackBar(SnackBar(content: Text(text)));

  Future<void> _toggleFingerprint(bool on) async {
    if (!on) {
      await disableFingerprint();
      setState(() => _fingerprint = false);
      return;
    }
    final r = await enableFingerprint();
    if (!mounted) return;
    setState(() => _fingerprint = r == FingerprintResult.enabled);
    if (r == FingerprintResult.unsupported) _say(errorText(Errors.noBiometrics));
  }

  Future<void> _report() async {
    final c = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('דיווח על בעיה'),
        content: TextField(
          controller: c,
          autofocus: true,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'מה קרה? מה ניסיתם לעשות?',
            helperText: 'יישלחו גם הגרסה, המכשיר והשגיאות האחרונות',
            helperMaxLines: 2,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('ביטול')),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: const Text('שליחה')),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    try {
      await sendProblemReport(text.trim());
      _say('הדיווח נשלח. תודה!');
    } catch (e) {
      showError(_messenger, e, 'שליחת הדיווח נכשלה');
    }
  }

  void _whatsNew() {
    // This version's own steps, else its release notes as one card.
    final steps = whatsNew(AppInfo.previousVersion(), AppInfo.version);
    Navigator.pop(context);
    runningTour.value = steps.isNotEmpty
        ? steps
        : [
            TourStep(
              'מה חדש בגרסה ${AppInfo.version}',
              AppConfig.releaseNotes.isEmpty ? 'תיקונים ושיפורים.' : AppConfig.releaseNotes,
            ),
          ];
  }

  Future<void> _openProgress() async {
    final messenger = _messenger;
    try {
      final other = await pickProgress();
      if (other == null || !mounted) return;
      final yes = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('להוסיף את ההתקדמות מהקובץ?'),
          content: Text(
            'שיעורים שהסתיימו: ${other.done.length}\n'
            'שאלות שנענו: ${other.recalls.length}\n\n'
            'מה שנלמד במכשיר הזה נשאר.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('ביטול')),
            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('הוספה')),
          ],
        ),
      );
      if (yes != true) return;
      await Progress.instance.merge(other);
      await syncReminders();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'ההתקדמות נוספה. שיעורים שהסתיימו בסך הכול: ${Progress.instance.done.length}',
          ),
        ),
      );
    } on FormatException {
      messenger.showSnackBar(
        const SnackBar(content: Text('זה לא קובץ התקדמות של תדר. שום דבר לא השתנה.')),
      );
    } catch (e) {
      showError(messenger, e, 'הקובץ לא נפתח');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AppConfig.connected ? FirebaseAuth.instance.currentUser : null;
    final screen = MediaQuery.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('הגדרות')),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          max(0, (screen.size.width - widest) / 2),
          0,
          max(0, (screen.size.width - widest) / 2),
          screen.padding.bottom,
        ),
        children: [
          _Section('לימוד'),
          ListenableBuilder(
            listenable: Progress.instance,
            builder: (context, _) {
              final e = Progress.instance.exam;
              return ListTile(
                leading: const Icon(Icons.event_outlined),
                title: const Text('תאריך המבחן'),
                subtitle: Text('${e.day}.${e.month}.${e.year}'),
                onTap: () async {
                  final day = await showDatePicker(
                    context: context,
                    initialDate: e,
                    firstDate: DateTime(2026, 12),
                    lastDate: DateTime(2027, 12),
                  );
                  if (day != null) await Progress.instance.setExam(day);
                  await syncReminders();
                },
              );
            },
          ),
          if (remindersWork)
            ListenableBuilder(
              listenable: Progress.instance,
              builder: (context, _) {
                final at = Progress.instance.remindAt;
                final time = at == null ? null : TimeOfDay(hour: at ~/ 60, minute: at % 60);
                Future<void> set(int? minutes) async {
                  final messenger = ScaffoldMessenger.of(context);
                  await Progress.instance.setReminder(minutes);
                  if (minutes != null && !await allowReminders()) {
                    showError(messenger, Errors.notificationsBlocked);
                  }
                  await syncReminders();
                }

                return ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('תזכורת יומית'),
                  subtitle: Text(
                    time == null
                        ? 'כבויה'
                        : 'בשעה ${time.format(context)}: השיעור הבא וכמה שאלות מחכות',
                  ),
                  trailing: Switch(value: at != null, onChanged: (on) => set(on ? 19 * 60 : null)),
                  onTap: () async {
                    final t = await showTimePicker(
                      context: context,
                      initialTime: time ?? const TimeOfDay(hour: 19, minute: 0),
                    );
                    if (t != null) await set(t.hour * 60 + t.minute);
                  },
                );
              },
            ),

          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows)
            const ListTile(
              leading: Icon(Icons.keyboard_outlined),
              title: Text('מקלדת'),
              subtitle: Text(
                'חץ שמאלה לעמוד הבא וימינה לקודם. מספר בוחר תשובה, '
                'Enter ממשיך, Esc סוגר.',
              ),
            ),

          if (!kIsWeb) ...[
            _Section('מעבר בין מכשירים'),
            ListTile(
              leading: const Icon(Icons.upload_file_outlined),
              title: const Text('שמירת ההתקדמות לקובץ'),
              subtitle: Text(
                defaultTargetPlatform == TargetPlatform.windows
                    ? 'שולחים את הקובץ לטלפון, ופותחים אותו שם מההגדרות'
                    : 'שולחים את הקובץ למחשב, ופותחים אותו שם מההגדרות',
              ),
              onTap: () async {
                final messenger = _messenger;
                try {
                  if (await saveProgress() && defaultTargetPlatform == TargetPlatform.windows) {
                    messenger.showSnackBar(const SnackBar(content: Text('ההתקדמות נשמרה בקובץ')));
                  }
                } catch (e) {
                  showError(messenger, e, 'השמירה נכשלה');
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_open_outlined),
              title: const Text('פתיחת קובץ התקדמות'),
              subtitle: const Text('מוסיף את מה שנלמד במכשיר השני. מה שנלמד כאן נשאר'),
              onTap: _openProgress,
            ),
          ],

          _Section('האפליקציה'),
          TourTarget(
            'settings.update',
            child: ListTile(
              leading: const Icon(Icons.system_update),
              title: Text('גרסה ${AppInfo.versionLabel}'),
              subtitle: const Text(
                'לחיצה פותחת את דף הגרסאות. גרסה חדשה מתקינים מעל הקיימת, וההתקדמות נשמרת',
              ),
              onTap: () async {
                final messenger = _messenger;
                try {
                  await launchUrl(
                    Uri.https('github.com', '/${AppConfig.githubRepo}/releases'),
                    mode: LaunchMode.externalApplication,
                  );
                } catch (e) {
                  showError(messenger, e, 'הדף לא נפתח');
                }
              },
            ),
          ),
          if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android)
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: const Text('שיתוף האפליקציה עם חברים'),
              subtitle: const Text('שולח את קובץ ההתקנה. ההתקדמות נשארת במכשיר הזה'),
              onTap: () async {
                final messenger = _messenger;
                try {
                  await shareApp();
                } catch (e) {
                  showError(messenger, e, 'השיתוף נכשל');
                }
              },
            ),
          ListTile(
            leading: const Icon(Icons.new_releases_outlined),
            title: const Text('מה חדש בגרסה הזו'),
            onTap: _whatsNew,
          ),

          if (AppConfig.connected) _Section('כניסה ואבטחה'),
          if (AppConfig.connected && _fingerprint != null)
            TourTarget(
              'settings.fingerprint',
              child: SwitchListTile(
                secondary: const Icon(Icons.fingerprint),
                title: const Text('כניסה בטביעת אצבע'),
                subtitle: const Text('נפתח בטביעת אצבע, ואחרי 5 דקות בחוץ'),
                value: _fingerprint!,
                onChanged: _toggleFingerprint,
              ),
            ),
          if (user != null)
            StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance.doc('users/${user.uid}').snapshots(),
              builder: (context, snap) {
                final prev = snap.data?.data()?['previousSignIn'];
                final where = snap.data?.data()?['previousPlatform'];
                return ListTile(
                  leading: const Icon(Icons.history),
                  title: const Text('כניסה קודמת לחשבון'),
                  subtitle: Text(
                    prev is Timestamp
                        ? '${prev.toDate().toString().substring(0, 16)}${where == null ? '' : ' · $where'}'
                        : 'זו הכניסה הראשונה',
                  ),
                );
              },
            ),
          if (AppConfig.connected)
            const ListTile(
              leading: Icon(Icons.shield_outlined),
              title: Text('מה מגן על הנתונים'),
              subtitle: Text(
                'רק חשבונות מורשים נכנסים, והשרת בודק כל בקשה. '
                'מומלץ אימות דו-שלבי בחשבון Google.',
              ),
            ),

          _Section('תצוגה'),
          ListenableBuilder(
            listenable: SettingsStore.instance,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('כמו במכשיר')),
                  ButtonSegment(value: ThemeMode.light, label: Text('בהיר')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('כהה')),
                ],
                selected: {SettingsStore.instance.themeMode},
                onSelectionChanged: (s) => SettingsStore.instance.setThemeMode(s.first),
              ),
            ),
          ),
          if (AppConfig.connected && homeWidgetsSupported)
            ListTile(
              leading: const Icon(Icons.widgets_outlined),
              title: const Text('הוספת וידג׳ט למסך הבית'),
              onTap: () => pinHomeWidget(context),
            ),

          if (AppConfig.connected) _Section('התראות'),
          if (kIsWeb)
            ListTile(
              leading: const Icon(Icons.notifications_active_outlined),
              title: const Text('התראות במכשיר הזה'),
              onTap: () async => _say(await enableWebNotifications()),
            ),
          if (user != null)
            StreamBuilder<Map<String, bool>>(
              stream: notificationPrefs(),
              builder: (context, snap) => Column(
                children: [
                  for (final e in notificationTypes.entries)
                    SwitchListTile(
                      title: Text(e.value),
                      value: snap.data?[e.key] ?? true,
                      onChanged: (v) => setNotificationPref(e.key, v),
                    ),
                ],
              ),
            ),

          if (AppConfig.connected) ...[
            _Section('עזרה'),
            TourTarget(
              'settings.tour',
              child: ListTile(
                leading: const Icon(Icons.school_outlined),
                title: const Text('סיור באפליקציה'),
                subtitle: const Text('הדרכה אינטראקטיבית בכל מה שיש כאן'),
                onTap: () {
                  Navigator.pop(context);
                  runningTour.value = fullTour;
                },
              ),
            ),
            TourTarget(
              'settings.report',
              child: ListTile(
                leading: const Icon(Icons.bug_report_outlined),
                title: const Text('דיווח על בעיה'),
                onTap: _report,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.monitor_heart_outlined),
              title: const Text('מצב המערכת'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(builder: (_) => const DiagnosticsPage()),
              ),
            ),

            _Section('נתונים'),
            ListTile(
              leading: const Icon(Icons.download_outlined),
              title: const Text('ייצוא נתונים'),
              subtitle: const Text('JSON וקובץ CSV לאקסל'),
              onTap: () async {
                try {
                  final n = await exportData();
                  _say('יוצאו $n רשומות');
                } catch (e) {
                  showError(_messenger, e, 'הייצוא נכשל');
                }
              },
            ),

            _Section('חשבון'),
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(user?.displayName ?? ''),
              subtitle: Text(user?.email ?? ''),
            ),
            ListTile(
              leading: const Icon(Icons.switch_account_outlined),
              title: const Text('החלפת חשבון'),
              onTap: () async {
                Navigator.popUntil(context, (r) => r.isFirst);
                try {
                  await Auth.switchAccount();
                } catch (e) {
                  showError(_messenger, e, 'החלפת החשבון נכשלה');
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('יציאה'),
              onTap: () async {
                final yes = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('לצאת מהחשבון?'),
                    content: const Text('הכניסה הבאה תהיה שוב עם Google.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('ביטול'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('יציאה'),
                      ),
                    ],
                  ),
                );
                if (yes != true || !context.mounted) return;
                Navigator.popUntil(context, (r) => r.isFirst);
                await Auth.signOut();
              },
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );
}

class DiagnosticsPage extends StatefulWidget {
  const DiagnosticsPage({super.key});

  @override
  State<DiagnosticsPage> createState() => _DiagnosticsPageState();
}

class _DiagnosticsPageState extends State<DiagnosticsPage> {
  late Future<List<Check>> _checks = runDiagnostics();

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('מצב המערכת')),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _checks = runDiagnostics());
          await _checks;
        },
        child: FutureBuilder<List<Check>>(
          future: _checks,
          builder: (context, snap) => !snap.hasData
              ? const SkeletonList(rows: 5)
              : ListView(
                  children: [
                    for (final check in snap.data!)
                      ListTile(
                        leading: Icon(
                          check.ok == null
                              ? Icons.info_outline
                              : check.ok!
                              ? Icons.check_circle_outline
                              : Icons.error_outline,
                          color: check.ok == false ? c.error : c.primary,
                        ),
                        title: Text(check.label),
                        subtitle: Text(check.value),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
