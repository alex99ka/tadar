import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/errors.dart';
import '../../study/model.dart';
import '../theme.dart';

class AskButton extends StatelessWidget {
  const AskButton(this.onPressed, {super.key});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(
      foregroundColor: Pens.of(context).plum,
      minimumSize: const Size(48, 48),
    ),
    onPressed: onPressed,
    icon: const Icon(Icons.chat_bubble_outline, size: 20),
    label: const Text('שאל את Claude', style: TextStyle(fontSize: 15)),
  );
}

/// Sends the question, its context and its pictures to the Claude app through
/// the phone's share sheet. No API and no key: the user picks Claude there.
Future<void> askClaude(
  BuildContext context, {
  required String what,
  required String Function(String doubt, int pictures) words,
  required Iterable<Shot> shots,
  required GlobalKey screen,
}) async {
  final pens = Pens.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final phone = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final files = <XFile>[];
  try {
    final box = screen.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await box.toImage(pixelRatio: 2);
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    files.add(XFile.fromData(png!.buffer.asUint8List(), mimeType: 'image/png', name: 'screen.png'));
    for (final s in shots) {
      final data = await rootBundle.load('assets/notebook/${s.name}.webp');
      files.add(
        XFile.fromData(data.buffer.asUint8List(), mimeType: 'image/webp', name: '${s.name}.webp'),
      );
    }
  } catch (e, stack) {
    recordError('X1', e, stack); // the words are enough without pictures
  }
  if (!context.mounted) return;

  final doubt = TextEditingController();
  String text() => words(doubt.text, phone ? files.length : 0);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.viewInsetsOf(sheet).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'לשאול את Claude',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: pens.ink),
            ),
            const SizedBox(height: 8),
            Text(
              '$what, '
              'יחד עם ההקשר מהשיעור, הסימונים של הקורס'
              '${phone && files.isNotEmpty
                  ? files.length == 1
                        ? ' וצילום המסך'
                        : ' ו-${files.length} תמונות'
                  : ''}.',
              style: TextStyle(fontSize: 16, height: 1.5, color: pens.ink),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: doubt,
              minLines: 2,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: 'מה לא ברור? (לא חובה)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: FilledButton(
                    onPressed: () async {
                      final t = text();
                      Navigator.pop(sheet);
                      try {
                        // Also copied: some apps take only the pictures.
                        await Clipboard.setData(ClipboardData(text: t));
                        if (phone) {
                          await SharePlus.instance.share(
                            ShareParams(text: t, files: files.isEmpty ? null : files),
                          );
                        } else {
                          await launchUrl(Uri.parse('https://claude.ai/new'));
                          messenger.showSnackBar(
                            const SnackBar(content: Text('הועתק. אפשר להדביק ב-Claude.')),
                          );
                        }
                      } catch (e) {
                        showError(messenger, e, 'השיתוף נכשל');
                      }
                    },
                    child: Text(phone ? 'בחירת Claude ושליחה' : 'העתקה ופתיחת Claude'),
                  ),
                ),
                if (phone) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        foregroundColor: pens.ink,
                      ),
                      onPressed: () async {
                        await Clipboard.setData(ClipboardData(text: text()));
                        if (sheet.mounted) Navigator.pop(sheet);
                        messenger.showSnackBar(const SnackBar(content: Text('הטקסט הועתק')));
                      },
                      child: const Text('העתקה'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
