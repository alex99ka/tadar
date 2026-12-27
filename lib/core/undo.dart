import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

typedef DocRef = DocumentReference<Map<String, dynamic>>;

/// One change to the user's data and how to take it back. [redo] is the change
/// itself: [UndoStack.run] calls it the first time too.
class UndoStep {
  UndoStep(this.label, {required this.undo, required this.redo});

  /// A new document. Make [ref] with `collection.doc()`, so redo keeps its id.
  UndoStep.add(String label, DocRef ref, Map<String, dynamic> data)
      : this(label, undo: ref.delete, redo: () => ref.set(data));

  /// Changes [after]'s fields; [now] is the whole document as it is.
  UndoStep.edit(String label, DocRef ref, Map<String, dynamic> now, Map<String, dynamic> after)
      : this(label,
            undo: () => ref.update({
                  for (final k in after.keys) k: now.containsKey(k) ? now[k] : FieldValue.delete(),
                }),
            redo: () => ref.update(after));

  /// Undo writes [now] back under the same id.
  UndoStep.delete(String label, DocRef ref, Map<String, dynamic> now)
      : this(label,
            undo: () => ref.set({
                  ...now,
                  // Null while its own creation is still on the way to the server.
                  if (now.containsKey('createdAt') && now['createdAt'] == null)
                    'createdAt': FieldValue.serverTimestamp(),
                }),
            redo: ref.delete);

  final String label;
  final Future<void> Function() undo, redo;
}

/// Undo and redo over the user's own changes, until sign-out. Every change to
/// their data goes through [run]. What can't be taken back (a sent message, a
/// payment) doesn't: it asks for confirmation first.
///
/// The futures are for showing errors only. Firestore applies a write locally
/// at once, and offline its future waits for the connection.
class UndoStack extends ChangeNotifier {
  static final instance = UndoStack();
  static const max = 500;
  final _done = <UndoStep>[], _undone = <UndoStep>[];

  UndoStep? get nextUndo => _done.lastOrNull;
  UndoStep? get nextRedo => _undone.lastOrNull;

  /// Makes the change and remembers it. What was undone before can't be redone.
  Future<void> run(UndoStep step) {
    _done.add(step);
    if (_done.length > max) _done.removeAt(0);
    _undone.clear();
    notifyListeners();
    return _write(step, step.redo);
  }

  /// The last change, or [step] (a toast's own); nothing if already undone.
  Future<void> undo([UndoStep? step]) => _move(step ?? nextUndo, _done, _undone, (s) => s.undo);

  Future<void> redo() => _move(nextRedo, _undone, _done, (s) => s.redo);

  Future<void> _move(UndoStep? step, List<UndoStep> from, List<UndoStep> to,
      Future<void> Function() Function(UndoStep) action) async {
    if (step == null || !from.remove(step)) return;
    to.add(step);
    notifyListeners();
    await _write(step, action(step));
  }

  /// A rejected write is final (offline ones wait), so its step is dropped
  /// rather than left blocking the ones before it.
  Future<void> _write(UndoStep step, Future<void> Function() write) async {
    try {
      await write();
    } catch (_) {
      if (_done.remove(step) || _undone.remove(step)) notifyListeners();
      rethrow;
    }
  }

  /// Without notifying: called as the screens that show it go away.
  void clear() {
    _done.clear();
    _undone.clear();
  }
}
