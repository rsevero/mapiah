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

/// Undo and redo on the canvas go through a text edit by its small steps, and
/// show the text while it has errors (step A4c of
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

  /// What the user sees: the text in text mode, or the drawing's.
  String shown(TH2FileEditController controller) =>
      (controller.editMode == TH2EditMode.text)
      ? controller.textEditController!.content
      : modelText(controller);

  String step(TH2TextEditController session, String from, String to) {
    final String text = session.content.replaceFirst(from, to);

    expect(text, isNot(session.content));
    expect(session.setContent(text, undoMode: MPTextUndoMode.command), isTrue);

    return text;
  }

  Future<void> waitForOperation(TH2FileEditController controller) async {
    await pumpEventQueue();

    while (controller.isOperationBusy) {
      await Future<void>.delayed(const Duration(milliseconds: 2));
    }
  }

  /// Ctrl+Z or Ctrl+Shift+Z where the user is.
  Future<void> press(
    TH2FileEditController controller, {
    required bool redo,
  }) async {
    final TH2TextEditController? session = controller.textEditController;

    if (controller.editMode == TH2EditMode.canvas) {
      if (redo) {
        controller.requestRedo();
      } else {
        controller.requestUndo();
      }
    } else if (session!.wantsCanvasHistory(redo: redo)) {
      await session.requestCanvasHistory(redo: redo);
    } else if (redo) {
      session.redo();
    } else {
      session.undo();
    }

    await waitForOperation(controller);
  }

  void removePoint(TH2FileEditController controller, String thID) {
    controller.execute(
      MPCommandFactory.removePointFromExisting(
        existingPointMPID: controller.th2File.mpIDByTHID(thID)!,
        th2File: controller.th2File,
      ),
    );
  }

  /// A drawing whose last change is a text edit with a half-typed line, back
  /// on the canvas, and the texts it went through.
  Future<(TH2FileEditController, List<String>)> openWithEdit() async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final TH2TextEditController session = await TH2TextModeTestAux.enter(
      controller,
    );
    final List<String> texts = <String>[
      _text,
      step(session, 'point 1 1', 'point 1 5'),
      step(session, 'endscrap', '  point 10\nendscrap'),
      step(session, 'point 10\n', 'point 10 20 station\n'),
      step(session, 'point 2 2', 'point 2 7'),
    ];

    await controller.leaveTextMode();
    expect(controller.undoRedoController.undoCount, 1);

    return (controller, texts);
  }

  const List<TH2EditMode> modes = <TH2EditMode>[
    TH2EditMode.canvas,
    TH2EditMode.canvas,
    TH2EditMode.text,
    TH2EditMode.canvas,
    TH2EditMode.canvas,
  ];

  test('undo and redo go through every step, showing the drawing or, while it '
      'has errors, the text', () async {
    final List<String> messages = TH2TextModeTestAux.captureUserMessages();
    final (TH2FileEditController controller, List<String> texts) =
        await openWithEdit();
    final Map<String, dynamic> end = controller.th2File.toMap();

    /// Twice: the second time, the drawings are already in the history.
    for (int round = 0; round < 2; round++) {
      for (int i = texts.length - 2; i >= 0; i--) {
        await press(controller, redo: false);
        expect(shown(controller), texts[i], reason: 'undo to $i');
        expect(controller.editMode, modes[i], reason: 'undo to $i');
      }

      expect(controller.hasUndo, isFalse);

      for (int i = 1; i < texts.length; i++) {
        await press(controller, redo: true);
        expect(shown(controller), texts[i], reason: 'redo to $i');
        expect(controller.editMode, modes[i], reason: 'redo to $i');
      }

      expect(controller.hasRedo, isFalse);
      expect(controller.th2File.toMap(), end);
    }

    expect(
      messages,
      everyElement(locator.appLocalizations.th2TextShownByHistoryMessage),
    );
    expect(messages, hasLength(4));
  });

  test('the saved point is found again', () async {
    final (TH2FileEditController controller, List<String> texts) =
        await openWithEdit();

    await controller.saveTH2File();
    expect(controller.hasUnsavedChanges, isFalse);
    await press(controller, redo: false);
    expect(controller.hasUnsavedChanges, isTrue);
    await press(controller, redo: false);
    expect(controller.editMode, TH2EditMode.text);
    expect(controller.hasUnsavedChanges, isTrue);
    await press(controller, redo: true);
    await press(controller, redo: true);
    expect(modelText(controller), texts.last);
    expect(controller.hasUnsavedChanges, isFalse);
  });

  test('typing in the text shown makes it ordinary text mode', () async {
    final (TH2FileEditController controller, List<String> texts) =
        await openWithEdit();

    await press(controller, redo: false);
    await press(controller, redo: false);

    final TH2TextEditController session = controller.textEditController!;

    expect(session.diagnostics, isNotEmpty);
    expect(session.isShownByHistory, isTrue);

    final String typed = step(session, 'point 10\n', 'point 10 30 station\n');

    expect(session.isShownByHistory, isFalse);
    await press(controller, redo: false);
    expect(controller.editMode, TH2EditMode.text);
    expect(session.content, texts[2]);
    await press(controller, redo: true);
    expect(controller.editMode, TH2EditMode.text);
    await controller.leaveTextMode();
    expect(controller.editMode, TH2EditMode.canvas);
    expect(modelText(controller), typed);

    await press(controller, redo: false);
    expect(controller.editMode, TH2EditMode.text);
    expect(shown(controller), texts[2]);
    await press(controller, redo: false);
    expect(controller.editMode, TH2EditMode.canvas);
    expect(shown(controller), texts[1]);
  });

  test('text mode entered by the user never goes back by itself', () async {
    final (TH2FileEditController controller, List<String> texts) =
        await openWithEdit();

    await TH2TextModeTestAux.enter(controller);

    for (int i = texts.length - 2; i >= 0; i--) {
      await press(controller, redo: false);
      expect(shown(controller), texts[i]);
      expect(controller.editMode, TH2EditMode.text);
    }
  });

  test('leaving the text shown with errors is refused, and discarding it '
      'gives the drawing back', () async {
    final (TH2FileEditController controller, List<String> texts) =
        await openWithEdit();

    await press(controller, redo: false);
    await press(controller, redo: false);
    await controller.leaveTextMode();
    expect(controller.editMode, TH2EditMode.text);
    expect(controller.showTextApplyRejection, isTrue);
    await controller.discardTextEdits();
    expect(controller.editMode, TH2EditMode.canvas);
    expect(modelText(controller), texts[3]);
    await press(controller, redo: true);
    expect(modelText(controller), texts[4]);
  });

  test('changes on the canvas around the text edit', () async {
    final (TH2FileEditController controller, List<String> texts) =
        await openWithEdit();

    removePoint(controller, 'p2');

    final String afterCanvas = modelText(controller);

    await press(controller, redo: false);
    expect(modelText(controller), texts[4]);
    await press(controller, redo: false);
    expect(modelText(controller), texts[3]);
    await press(controller, redo: true);
    await press(controller, redo: true);
    expect(modelText(controller), afterCanvas);

    /// A new change halfway keeps the undone steps, copied back.
    await press(controller, redo: false);
    await press(controller, redo: false);
    removePoint(controller, 'p1');

    final Set<String> seen = <String>{};

    while (controller.hasUndo || (controller.editMode == TH2EditMode.text)) {
      await press(controller, redo: false);
      seen.add(shown(controller));
      expect(seen.length, lessThan(30));
    }

    expect(seen, containsAll(<String>[afterCanvas, ...texts]));
    expect(shown(controller), _text);
  });

  test('text typed and undone in text mode can be redone on the '
      'canvas', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final TH2TextEditController session = await TH2TextModeTestAux.enter(
      controller,
    );
    final String first = step(session, 'point 1 1', 'point 1 5');
    final String second = step(session, 'endscrap', '  point 10\nendscrap');
    final String third = step(session, 'point 10\n', 'point 10 20 station\n');

    session.undo();
    session.undo();
    await controller.leaveTextMode();
    expect(modelText(controller), first);
    expect(controller.hasRedo, isTrue);

    await press(controller, redo: true);
    expect(controller.editMode, TH2EditMode.text);
    expect(shown(controller), second);
    await press(controller, redo: true);
    expect(controller.editMode, TH2EditMode.canvas);
    expect(shown(controller), third);
    expect(controller.hasRedo, isFalse);
    await press(controller, redo: false);
    expect(shown(controller), second);
    await press(controller, redo: false);
    expect(shown(controller), first);
  });

  test('an undo while a text is being read is ignored', () async {
    final (TH2FileEditController controller, List<String> texts) =
        await openWithEdit();

    controller.requestUndo();
    expect(controller.isOperationBusy, isTrue);
    controller.requestUndo();
    controller.requestUndo();
    await waitForOperation(controller);
    expect(modelText(controller), texts[3]);
    expect(controller.editMode, TH2EditMode.canvas);
  });

  test('a step that is only what Mapiah tidied isn\'t one on the '
      'canvas', () async {
    const String setting = '##XTHERION## xth_me_area_adjust 0 0 10 10\n';
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final TH2TextEditController session = await TH2TextModeTestAux.enter(
      controller,
    );

    /// Mapiah moves the setting to the top of the file.
    step(session, 'point 1 1', 'point 1 5');
    step(session, 'endscrap\n', 'endscrap\n$setting');
    step(session, 'point 2 2', 'point 2 7');
    await controller.leaveTextMode();

    final String end = modelText(controller);

    expect(end, isNot(endsWith(setting)));
    expect(end, contains(setting));
    await press(controller, redo: false);
    expect(modelText(controller), contains('point 2 2'));
    expect(modelText(controller), contains(setting));
    await press(controller, redo: false);
    expect(modelText(controller), isNot(contains(setting)));
    expect(modelText(controller), contains('point 1 5'));
    await press(controller, redo: false);
    expect(modelText(controller), _text);
    await press(controller, redo: true);
    await press(controller, redo: true);
    await press(controller, redo: true);
    expect(modelText(controller), end);
  });
}
