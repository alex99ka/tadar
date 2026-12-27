import 'package:tadar/core/undo.dart';
import 'package:tadar/ui/undo_controls.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// ignore: subtype_of_sealed_class
/// Records the writes; no Firebase.
class FakeRef extends Fake implements DocumentReference<Map<String, dynamic>> {
  final log = <Object>[];

  @override
  Future<void> set(Map<String, dynamic> data, [SetOptions? options]) async => log.add(data);

  @override
  Future<void> update(Map<Object, Object?> data) async => log.add(data);

  @override
  Future<void> delete() async => log.add('delete');
}

void main() {
  final stack = UndoStack.instance;
  late List<String> log;
  UndoStep step(String name) => UndoStep(
    name,
    undo: () async => log.add('undo $name'),
    redo: () async => log.add('do $name'),
  );

  setUp(() {
    stack.clear();
    log = [];
  });

  test('do, undo, redo; a new change drops what was undone', () async {
    await stack.run(step('a'));
    await stack.run(step('b'));
    await stack.undo();
    await stack.undo();
    await stack.undo(); // nothing left
    await stack.redo();
    expect(log, ['do a', 'do b', 'undo b', 'undo a', 'do a']);
    await stack.run(step('c'));
    expect(stack.nextRedo, isNull);
    expect(stack.nextUndo!.label, 'c');
  });

  test("a toast undoes its own change once, even after a newer one", () async {
    final a = step('a');
    await stack.run(a);
    await stack.run(step('b'));
    await stack.undo(a);
    await stack.undo(a);
    expect(log, ['do a', 'do b', 'undo a']);
    expect(stack.nextUndo!.label, 'b');
  });

  test('keeps the newest ${UndoStack.max}', () async {
    for (var i = 0; i <= UndoStack.max; i++) {
      await stack.run(step('$i'));
    }
    while (stack.nextUndo != null) {
      await stack.undo();
    }
    expect(log.last, 'undo 1');
  });

  test("a rejected write is reported and doesn't block the steps before it", () async {
    await stack.run(step('a'));
    await stack.run(UndoStep('x', undo: () async => throw StateError('gone'), redo: () async {}));
    await expectLater(stack.undo(), throwsStateError);
    expect(stack.nextUndo!.label, 'a');
    expect(stack.nextRedo, isNull);
  });

  test('offline, a write that has not reached the server can already be undone', () {
    stack.run(UndoStep('a', undo: () async {}, redo: () => Future.any([])));
    expect(stack.nextUndo!.label, 'a');
  });

  test('Firestore steps restore the same document', () async {
    final ref = FakeRef();
    final now = {'title': 'חלב', 'done': false, 'createdAt': 5};
    await stack.run(UndoStep.edit('e', ref, now, {'title': 'לחם', 'note': 'x'}));
    await stack.undo();
    await stack.run(UndoStep.delete('d', ref, now));
    await stack.undo();
    await stack.run(UndoStep.add('a', ref, now));
    await stack.undo();
    await stack.redo();
    expect(ref.log, [
      {'title': 'לחם', 'note': 'x'},
      {'title': 'חלב', 'note': FieldValue.delete()},
      'delete',
      now,
      now,
      'delete',
      now,
    ]);
    await stack.run(UndoStep.delete('d', ref, {'createdAt': null}));
    await stack.undo();
    expect(ref.log.last, {'createdAt': FieldValue.serverTimestamp()});
  });

  testWidgets('the keys and buttons, wired as in main.dart; text fields keep their own undo', (
    tester,
  ) async {
    final field = FocusNode();
    addTearDown(field.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (_, screens) => UndoKeys(child: screens!),
        home: Scaffold(
          appBar: AppBar(actions: const [UndoButtons()]),
          body: TextField(focusNode: field),
        ),
      ),
    );
    Future<void> press(
      LogicalKeyboardKey key, {
      LogicalKeyboardKey ctrl = LogicalKeyboardKey.controlLeft,
      bool shift = false,
    }) async {
      await tester.sendKeyDownEvent(ctrl);
      if (shift) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(key);
      if (shift) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyUpEvent(ctrl);
      await tester.pumpAndSettle();
    }

    bool enabled(IconData icon) =>
        tester.widget<IconButton>(find.widgetWithIcon(IconButton, icon)).onPressed != null;

    expect(enabled(Icons.undo) || enabled(Icons.redo), isFalse);
    await stack.run(step('a'));
    log.clear();
    await press(LogicalKeyboardKey.keyZ);
    await press(LogicalKeyboardKey.keyY);
    await press(LogicalKeyboardKey.keyZ, ctrl: LogicalKeyboardKey.metaLeft);
    await press(LogicalKeyboardKey.keyZ, shift: true);
    expect(log, ['undo a', 'do a', 'undo a', 'do a']);

    field.requestFocus();
    await tester.pump();
    await press(LogicalKeyboardKey.keyZ);
    expect(log, hasLength(4));
    field.unfocus(); // as after a quick add
    await tester.pump();
    await press(LogicalKeyboardKey.keyZ);
    expect(log.last, 'undo a');

    expect(enabled(Icons.undo), isFalse);
    await tester.tap(find.byIcon(Icons.redo));
    await tester.pumpAndSettle();
    expect(log.last, 'do a');
    expect(enabled(Icons.undo), isTrue);
  });
}
