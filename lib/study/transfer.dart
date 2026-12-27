import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:share_plus/share_plus.dart';

import 'progress.dart';

bool get _windows => defaultTargetPlatform == TargetPlatform.windows;
const _json = XTypeGroup(label: 'התקדמות של תדר', extensions: ['json']);

/// Writes the progress to a file: a save dialog on the PC, the share sheet on
/// the phone. False when the dialog was closed without saving.
Future<bool> saveProgress() async {
  final name = 'tadar-progress-${DateTime.now().toIso8601String().substring(0, 10)}.json';
  final file = XFile.fromData(
    Uint8List.fromList(utf8.encode(Progress.instance.toFile())),
    mimeType: 'application/json',
  );
  if (_windows) {
    final where = await getSaveLocation(suggestedName: name, acceptedTypeGroups: [_json]);
    if (where == null) return false;
    await file.saveTo(where.path);
  } else {
    // An XFile made from bytes forgets its name.
    await SharePlus.instance.share(ShareParams(files: [file], fileNameOverrides: [name]));
  }
  return true;
}

/// Lets the user pick a file another device saved. Null when none was picked,
/// a [FormatException] when it is some other file.
Future<Progress?> pickProgress() async {
  // Android greys out a file when the app that brought it got its type wrong,
  // so there every file can be picked.
  final file = await openFile(acceptedTypeGroups: [if (_windows) _json]);
  if (file == null) return null;
  // The whole course answered is under 100 KB.
  if (await file.length() > 1 << 20) throw const FormatException('too big');
  return Progress.parse(await file.readAsString());
}
