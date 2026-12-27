// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _text =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    '  point 2 2 station -id p2\n'
    'endscrap\n';

/// Text mode undoes the text edits of the drawing's history by their small
/// steps, after a save and on entering text mode again (step A4a of
/// `docs/plans/2026-12-26-drawing-undo-history.md`).
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();

  setUp(TH2TextModeTestAux.setUp);

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  String modelText(TH2FileEditController controller) =>
      controller.serializeForTextMode().$1;

  /// Changes the text as a step of its own, as typing after a pause does.
  String step(TH2TextEditController session, String from, String to) {
    final String text = session.content.replaceFirst(from, to);

    expect(text, isNot(session.content));
    expect(session.setContent(text, undoMode: MPTextUndoMode.command), isTrue);

    return text;
  }

  /// Ctrl+Z or Ctrl+Shift+Z in the text editor.
  Future<void> press(
    TH2TextEditController session, {
    required bool redo,
  }) async {
    if (session.wantsCanvasHistory(redo: redo)) {
      await session.requestCanvasHistory(redo: redo);
    } else if (redo) {
      session.redo();
    } else {
      session.undo();
    }

    await pumpEventQueue();
  }

  /// Checks that undo goes back through [texts], given oldest first with the
  /// current one last, and that redo returns through them.
  Future<void> expectTraverses(
    TH2FileEditController controller,
    TH2TextEditController session,
    List<String> texts,
  ) async {
    expect(session.content, texts.last);

    for (final String text in texts.reversed.skip(1)) {
      await press(session, redo: false);
      expect(session.content, text);
    }

    expect(modelText(controller), texts.first);

    for (final String text in texts.skip(1)) {
      await press(session, redo: true);
      expect(session.content, text);
    }

    expect(modelText(controller), texts.last);
    expect(controller.editMode, TH2EditMode.text);
  }

  void removePoint(TH2FileEditController controller, String thID) {
    controller.execute(
      MPCommandFactory.removePointFromExisting(
        existingPointMPID: controller.th2File.mpIDByTHID(thID)!,
        th2File: controller.th2File,
      ),
    );
  }

  test('undo and redo go through every step across two saves, half-typed '
      'lines included', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final Map<String, dynamic> original = controller.th2File.toMap();
    final TH2TextEditController session = await TH2TextModeTestAux.enter(
      controller,
    );
    final List<String> texts = <String>[_text];

    texts.add(step(session, 'endscrap', '  point 10\nendscrap'));
    texts.add(step(session, 'point 10\n', 'point 10 20 station\n'));
    await session.save();
    expect(controller.hasUnsavedChanges, isFalse);
    texts.add(step(session, 'point 1 1', 'point 1 5'));
    texts.add(step(session, 'point 2 2', 'point 2 7'));
    await session.save();

    final Map<String, dynamic> last = controller.th2File.toMap();

    await expectTraverses(controller, session, texts);
    expect(controller.th2File.toMap(), last);
    expect(controller.hasUnsavedChanges, isFalse);

    for (int i = 1; i < texts.length; i++) {
      await press(session, redo: false);
      expect(controller.hasUnsavedChanges, isTrue);
    }

    expect(controller.th2File.toMap(), original);
  });

  test('the same on entering text mode again after a change on the '
      'canvas', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final List<String> texts = <String>[_text];
    TH2TextEditController session = await TH2TextModeTestAux.enter(controller);

    texts.add(step(session, 'point 1 1', 'point 1 5'));
    texts.add(step(session, 'point 1 5', 'point 4 5'));
    await controller.leaveTextMode();
    removePoint(controller, 'p2');
    texts.add(modelText(controller));
    session = await TH2TextModeTestAux.enter(controller);
    texts.add(step(session, 'point 4 5', 'point 4 6'));
    await controller.leaveTextMode();
    expect(controller.undoRedoController.undoCount, 3);

    session = await TH2TextModeTestAux.enter(controller);
    await expectTraverses(controller, session, texts);
  });

  test('turning back halfway through an edit', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final TH2TextEditController session = await TH2TextModeTestAux.enter(
      controller,
    );
    final String first = step(session, 'point 1 1', 'point 1 5');
    final String second = step(session, 'point 2 2', 'point 2 7');

    await session.save();
    await press(session, redo: false);
    expect(session.content, first);
    expect(controller.hasUnsavedChanges, isTrue);
    await press(session, redo: true);
    expect(session.content, second);
    expect(controller.hasUnsavedChanges, isFalse);
    await press(session, redo: false);
    await press(session, redo: false);
    expect(session.content, _text);
    expect(modelText(controller), _text);
    await press(session, redo: true);
    expect(session.content, first);
    await press(session, redo: false);
    expect(session.content, _text);
    expect(controller.undoRedoController.hasUndo, isFalse);
  });

  test('the text Mapiah tidies when it is applied is a step', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final TH2TextEditController session = await TH2TextModeTestAux.enter(
      controller,
    );
    final String typed = step(
      session,
      'endscrap\n',
      '  point   3   3   station\nendscrap',
    );

    await session.save();
    await expectTraverses(controller, session, <String>[
      _text,
      typed,
      if (session.content != typed) session.content,
    ]);
  });

  test('text typed and undone comes back after going through the drawing\'s '
      'history', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );

    removePoint(controller, 'p2');

    final String afterCanvas = modelText(controller);
    final TH2TextEditController session = await TH2TextModeTestAux.enter(
      controller,
    );
    final String typed = step(session, 'point 1 1', 'point 1 5');

    await press(session, redo: false);
    await press(session, redo: false);
    expect(session.content, _text);
    await press(session, redo: true);
    expect(session.content, afterCanvas);
    await press(session, redo: true);
    expect(session.content, typed);
  });

  test('an undo selects the change, and the cursor follows it', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final TH2TextEditController session = await TH2TextModeTestAux.enter(
      controller,
    );

    step(session, 'point 2 2', 'point 2 7');
    await session.save();
    session.setCursorPosition(line: 0, column: 0);
    await press(session, redo: false);
    expect(session.cursorLine, 3);
    expect(session.pendingSelectionRange, isNotNull);
  });
}
