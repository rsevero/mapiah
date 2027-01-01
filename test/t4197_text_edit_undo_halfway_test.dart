// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _text =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    '  point 2 2 station -id p2\n'
    'endscrap\n';

const String _imageText =
    'encoding utf-8\n'
    '##XTHERION## xth_me_image_insert {-36 1 1} 28 "croquis/a.jpg" 0 {}\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    '  point 2 2 station -id p2\n'
    'endscrap\n';

/// Text mode left, saved or typed in halfway through a text edit of the
/// drawing's history, and the text steps in a _Save as_ (step A4b of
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

  /// Presses Ctrl+Z, or Ctrl+Shift+Z, until nothing changes: the texts seen,
  /// the first one included.
  Future<List<String>> pressToEnd(
    TH2TextEditController session, {
    required bool redo,
  }) async {
    final List<String> texts = <String>[session.content];

    while (true) {
      await press(session, redo: redo);

      if (session.content == texts.last) {
        return texts;
      }

      texts.add(session.content);
      expect(texts.length, lessThan(50));
    }
  }

  void removePoint(TH2FileEditController controller, String thID) {
    controller.execute(
      MPCommandFactory.removePointFromExisting(
        existingPointMPID: controller.th2File.mpIDByTHID(thID)!,
        th2File: controller.th2File,
      ),
    );
  }

  /// A drawing with a saved text edit of three steps, in text mode.
  Future<(TH2FileEditController, TH2TextEditController, List<String>)>
  openWithEdit() async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final TH2TextEditController session = await TH2TextModeTestAux.enter(
      controller,
    );
    final List<String> texts = <String>[
      _text,
      step(session, 'point 1 1', 'point 1 5'),
      step(session, 'point 1 5', 'point 4 5'),
      step(session, 'point 2 2', 'point 2 7'),
    ];

    await session.save();

    return (controller, session, texts);
  }

  for (final bool isRedo in <bool>[false, true]) {
    test('leaving text mode halfway through '
        '${isRedo ? 'a redo' : 'an undo'} splits the edit', () async {
      final (
        TH2FileEditController controller,
        TH2TextEditController session,
        List<String> texts,
      ) = await openWithEdit();
      final Map<String, dynamic> end = controller.th2File.toMap();

      if (isRedo) {
        await pressToEnd(session, redo: false);
        await press(session, redo: true);
      } else {
        await press(session, redo: false);
        await press(session, redo: false);
      }

      expect(session.content, texts[1]);
      await controller.leaveTextMode();

      expect(modelText(controller), texts[1]);
      expect(controller.undoRedoController.undoCount, 1);
      expect(controller.hasUnsavedChanges, isTrue);

      final Map<String, dynamic> middle = controller.th2File.toMap();

      controller.redo();
      expect(controller.th2File.toMap(), end);
      expect(controller.hasUnsavedChanges, isFalse);
      controller.undo();
      expect(controller.th2File.toMap(), middle);
      controller.undo();
      expect(modelText(controller), _text);
      expect(controller.undoRedoController.hasUndo, isFalse);
      controller.redo();
      controller.redo();
      expect(controller.th2File.toMap(), end);

      final TH2TextEditController again = await TH2TextModeTestAux.enter(
        controller,
      );

      expect(await pressToEnd(again, redo: false), texts.reversed.toList());
      expect(await pressToEnd(again, redo: true), texts);
    });

    test('typing halfway through ${isRedo ? 'a redo' : 'an undo'} drops the '
        'undone text', () async {
      final (
        TH2FileEditController controller,
        TH2TextEditController session,
        List<String> texts,
      ) = await openWithEdit();

      if (isRedo) {
        await pressToEnd(session, redo: false);
        await press(session, redo: true);
      } else {
        await press(session, redo: false);
        await press(session, redo: false);
      }

      final String typed = step(session, 'point 2 2', 'point 2 9');

      await session.save();
      expect(modelText(controller), typed);
      expect(controller.undoRedoController.undoCount, 1);
      expect(controller.undoRedoController.hasRedo, isFalse);

      expect(await pressToEnd(session, redo: false), <String>[
        typed,
        texts[1],
        _text,
      ]);
      expect(await pressToEnd(session, redo: true), <String>[
        _text,
        texts[1],
        typed,
      ]);
      expect(controller.hasUnsavedChanges, isFalse);
    });
  }

  test('typing halfway keeps the changes undone on the canvas', () async {
    final (
      TH2FileEditController controller,
      TH2TextEditController session,
      List<String> texts,
    ) = await openWithEdit();

    await controller.leaveTextMode();
    removePoint(controller, 'p2');

    final String afterCanvas = modelText(controller);
    final TH2TextEditController again = await TH2TextModeTestAux.enter(
      controller,
    );

    expect(session.sessionRevision, greaterThan(0));
    await press(again, redo: false);
    await press(again, redo: false);
    expect(again.content, texts[2]);

    final String typed = step(again, 'point 4 5', 'point 4 8');

    await again.save();

    final List<String> seen = await pressToEnd(again, redo: false);

    expect(seen.first, typed);
    expect(seen, contains(afterCanvas));
    expect(seen.last, _text);
    expect(await pressToEnd(again, redo: true), seen.reversed.toList());
    expect(modelText(controller), typed);
  });

  test('text typed halfway and undone comes back with redo, also from the '
      'start of the edit', () async {
    final (
      TH2FileEditController controller,
      TH2TextEditController session,
      List<String> texts,
    ) = await openWithEdit();

    await press(session, redo: false);
    await press(session, redo: false);

    final String typed = step(session, 'point 2 2', 'point 2 9');

    expect(await pressToEnd(session, redo: false), <String>[
      typed,
      texts[1],
      _text,
    ]);
    expect(modelText(controller), _text);
    expect(await pressToEnd(session, redo: true), <String>[
      _text,
      texts[1],
      typed,
    ]);
  });

  test('text typed and undone comes back after a save and after leaving text '
      'mode, but not after a new change', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    TH2TextEditController session = await TH2TextModeTestAux.enter(controller);
    final String first = step(session, 'point 1 1', 'point 1 5');
    final String second = step(session, 'endscrap', '  poin\nendscrap');

    await press(session, redo: false);
    await session.save();
    expect(session.content, first);
    await press(session, redo: true);
    expect(session.content, second);
    await press(session, redo: false);
    await controller.leaveTextMode();
    session = await TH2TextModeTestAux.enter(controller);
    await press(session, redo: true);
    expect(session.content, second);
    await press(session, redo: false);
    await controller.leaveTextMode();
    removePoint(controller, 'p2');
    controller.undo();
    session = await TH2TextModeTestAux.enter(controller);
    await press(session, redo: true);
    expect(session.content, isNot(contains('poin\n')));
    expect(session.content, isNot(contains('p2')));
  });

  test('going back to the start of an edit by typing leaves nothing new to '
      'undo', () async {
    final (
      TH2FileEditController controller,
      TH2TextEditController session,
      List<String> texts,
    ) = await openWithEdit();

    await press(session, redo: false);
    await press(session, redo: false);
    step(session, 'point 1 5', 'point 1 1');
    await controller.leaveTextMode();
    expect(modelText(controller), _text);
    expect(controller.undoRedoController.hasUndo, isFalse);
    controller.redo();
    expect(modelText(controller), texts.last);
    expect(controller.hasUnsavedChanges, isFalse);
  });

  test('a Save as to another folder keeps the text steps, with the new image '
      'paths', () async {
    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _imageText,
      directory: directory,
    );
    final Directory subfolder = Directory(p.join(directory.path, 'sub'))
      ..createSync();

    TH2TextModeTestAux.installPicker().result = Uri.file(
      p.join(subfolder.path, 'other.th2'),
    );

    TH2TextEditController session = await TH2TextModeTestAux.enter(controller);
    const String secondImage =
        '##XTHERION## xth_me_image_insert {5 1 1} 6 "croquis/b.jpg" 0 {}\n';

    step(session, 'point 1 1', 'point 1 5');
    step(session, 'encoding utf-8\n', 'encoding utf-8\n# a comment\n');
    step(session, 'scrap s1\n', '${secondImage}scrap s1\n');
    step(session, '{-36 1 1} 28', '{-40 1 1} 28');
    step(session, 'point 2 2', 'point 2 7');
    step(session, secondImage, '');
    step(session, 'endscrap\n', '  point 10\nendscrap\n');
    step(session, 'point 10\n', 'point 10 20 station\n');
    await session.save();

    /// An edit that starts where the one before it ended, and another after
    /// a change on the canvas.
    step(session, 'point 1 5', 'point 3 5');
    step(session, '{-40 1 1} 28', '{-40 1 1} 29');
    step(session, 'point 2 7', 'point 2 8');
    await controller.leaveTextMode();
    removePoint(controller, 'p1');
    session = await TH2TextModeTestAux.enter(controller);
    step(session, 'point 2 8', 'point 2 9');
    await session.save();

    /// The numbers and names of the images, however Mapiah writes them.
    String shapeOf(String text) => text
        .replaceAll('../croquis/', 'croquis/')
        .replaceAllMapped(
          RegExp(r'^(##XTHERION## xth_me_image_insert).*$', multiLine: true),
          (Match match) =>
              RegExp(r'-?\d+(?=[ .])|"[^"]*"')
                  .allMatches(match[0]!)
                  .take(4)
                  .map((Match m) => m[0])
                  .join(' '),
        );

    final List<String> before = await pressToEnd(session, redo: false);

    await pressToEnd(session, redo: true);
    expect(await controller.saveAsTH2File(), TH2FileSaveStatus.saved);
    session = controller.textEditController!;

    final List<String> after = await pressToEnd(session, redo: false);

    for (final String text in after) {
      expect(text, contains('"../croquis/a.jpg"'));
      expect(text, isNot(contains('"croquis/')));
    }

    expect(after.map(shapeOf).toList(), before.map(shapeOf).toList());
    expect(modelText(controller), after.last);
    expect(await pressToEnd(session, redo: true), after.reversed.toList());
    expect(controller.hasUnsavedChanges, isFalse);
  });
}
