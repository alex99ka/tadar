import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/errors.dart';
import '../core/undo.dart';

void _run(BuildContext context, {required bool redo}) {
  final stack = UndoStack.instance;
  final step = redo ? stack.nextRedo : stack.nextUndo;
  if (step == null) return;
  final messenger = ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text('${redo ? 'בוצע שוב' : 'בוטל'}: ${step.label}'),
      ),
    );
  (redo ? stack.redo() : stack.undo()).catchError(
    (Object e) => showError(messenger, e, redo ? 'הביצוע מחדש נכשל' : 'הביטול נכשל'),
  );
}

class _UndoIntent extends Intent {
  const _UndoIntent({this.redo = false});
  final bool redo;
}

class _UndoAction extends ContextAction<_UndoIntent> {
  // Inside a text field the keys are the field's own text undo.
  @override
  bool isEnabled(_UndoIntent intent, [BuildContext? context]) =>
      FocusManager.instance.primaryFocus?.context?.findAncestorWidgetOfExactType<EditableText>() ==
      null;

  @override
  void invoke(_UndoIntent intent, [BuildContext? context]) {
    if (context != null) _run(context, redo: intent.redo);
  }
}

/// Ctrl+Z undoes; Ctrl+Y and Ctrl+Shift+Z redo; Cmd does the same on Apple
/// keyboards. Sits above the navigator, so it works on every screen.
class UndoKeys extends StatelessWidget {
  const UndoKeys({super.key, required this.child});
  final Widget child;

  static const _z = LogicalKeyboardKey.keyZ, _y = LogicalKeyboardKey.keyY;
  static const _redo = _UndoIntent(redo: true);

  @override
  Widget build(BuildContext context) => Shortcuts(
    shortcuts: const {
      SingleActivator(_z, control: true): _UndoIntent(),
      SingleActivator(_z, meta: true): _UndoIntent(),
      SingleActivator(_y, control: true): _redo,
      SingleActivator(_y, meta: true): _redo,
      SingleActivator(_z, control: true, shift: true): _redo,
      SingleActivator(_z, meta: true, shift: true): _redo,
    },
    child: Actions(actions: {_UndoIntent: _UndoAction()}, child: child),
  );
}

/// The two buttons for an app bar; each says what it would take back.
class UndoButtons extends StatelessWidget {
  const UndoButtons({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: UndoStack.instance,
    builder: (context, _) {
      final undo = UndoStack.instance.nextUndo, redo = UndoStack.instance.nextRedo;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: undo == null ? 'אין מה לבטל' : 'ביטול: ${undo.label} (Ctrl+Z)',
            icon: const Icon(Icons.undo),
            onPressed: undo == null ? null : () => _run(context, redo: false),
          ),
          IconButton(
            tooltip: redo == null ? 'אין מה לבצע שוב' : 'ביצוע שוב: ${redo.label} (Ctrl+Y)',
            icon: const Icon(Icons.redo),
            onPressed: redo == null ? null : () => _run(context, redo: true),
          ),
        ],
      );
    },
  );
}
