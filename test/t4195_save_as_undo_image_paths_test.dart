// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/commands/mp_undo_redo_command.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _text =
    'encoding utf-8\n'
    '##XTHERION## xth_me_image_insert {-36 1 1} 28 "croquis/a.jpg" 0 {}\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

const String _oldPath = 'croquis/a.jpg';

const String _newPath = '../croquis/a.jpg';

/// The image paths in the undo history after a _Save as_ to another folder
/// (step A3 of `docs/plans/2026-12-26-drawing-undo-history.md`).
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();

  setUp(TH2TextModeTestAux.setUp);

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
    TH2FileEditControllerBase.beforeWriteFileForTesting = null;
  });

  String textOf(TH2FileEditController controller) =>
      controller.serializeForTextMode().$1;

  int imageMPIDOf(TH2FileEditController controller) =>
      controller.th2File.getImages().single.mpID;

  void moveImage(TH2FileEditController controller, double dx) {
    controller.execute(
      MPCommandFactory.moveImageInsertConfig(
        imageMPID: imageMPIDOf(controller),
        deltaOnCanvas: Offset(dx, 7),
        th2File: controller.th2File,
      ),
    );
  }

  void removeImage(TH2FileEditController controller) {
    controller.execute(
      MPCommandFactory.removeImageInsertConfigFromExisting(
        existingImageInsertConfigMPID: imageMPIDOf(controller),
        th2File: controller.th2File,
      ),
    );
  }

  Future<void> editText(
    TH2FileEditController controller,
    String from,
    String to,
  ) async {
    await TH2TextModeTestAux.enter(controller);
    TH2TextModeTestAux.edit(
      controller,
      textOf(controller).replaceFirst(from, to),
    );
    await controller.leaveTextMode();
  }

  /// Opens the drawing and prepares a _Save as_ to a subfolder.
  Future<TH2FileEditController> open() async {
    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
      directory: directory,
    );
    final Directory subfolder = Directory(p.join(directory.path, 'sub'))
      ..createSync();

    TH2TextModeTestAux.installPicker().result = Uri.file(
      p.join(subfolder.path, 'other.th2'),
    );

    return controller;
  }

  /// The texts of every state of the drawing, from the current one back to
  /// the first, going back to the current one at the end.
  List<String> statesOf(TH2FileEditController controller) {
    final List<String> states = <String>[textOf(controller)];
    int undone = 0;

    while (controller.hasUndo) {
      controller.undo();
      undone++;
      states.add(textOf(controller));
    }

    for (; undone > 0; undone--) {
      controller.redo();
    }

    return states;
  }

  /// Saves [controller] in the subfolder and checks that each state of its
  /// history is the one before the save, with the new image path, both
  /// undoing and redoing.
  Future<void> expectHistoryRebased(TH2FileEditController controller) async {
    final List<String> before = statesOf(controller);

    expect(await controller.saveAsTH2File(), TH2FileSaveStatus.saved);
    expect(controller.hasUnsavedChanges, isFalse);

    final List<String> after = statesOf(controller);

    expect(after, hasLength(before.length));

    for (int i = 0; i < before.length; i++) {
      expect(after[i], isNot(contains('"$_oldPath"')), reason: 'state $i');
      expect(
        after[i].contains(_newPath),
        before[i].contains(_oldPath),
        reason: 'state $i',
      );
    }

    expect(statesOf(controller), after);
    expect(controller.hasUnsavedChanges, isFalse);
  }

  test('moved images', () async {
    final TH2FileEditController controller = await open();

    moveImage(controller, 10);
    moveImage(controller, 20);
    await expectHistoryRebased(controller);
  });

  test('an image removed before the save, which the drawing no longer '
      'has', () async {
    final TH2FileEditController controller = await open();

    moveImage(controller, 10);
    removeImage(controller);
    await expectHistoryRebased(controller);
  });

  test('text edits, whose steps hold the whole drawing', () async {
    final TH2FileEditController controller = await open();

    await editText(controller, 'point 1 1', 'point 2 2');
    moveImage(controller, 10);
    await editText(controller, 'point 2 2', 'point 3 3');
    await expectHistoryRebased(controller);
  });

  test('the steps to redo', () async {
    final TH2FileEditController controller = await open();

    moveImage(controller, 10);
    removeImage(controller);
    controller.undo();
    controller.undo();
    expect(await controller.saveAsTH2File(), TH2FileSaveStatus.saved);

    controller.redo();
    expect(textOf(controller), contains(_newPath));
    expect(textOf(controller), isNot(contains('"$_oldPath"')));
    controller.redo();
    expect(controller.th2File.getImages(), isEmpty);
    controller.undo();
    expect(textOf(controller), contains(_newPath));
  });

  test('the snapshots of a text edit stay shared by the maps of its '
      'step', () async {
    final TH2FileEditController controller = await open();

    await editText(controller, 'point 1 1', 'point 2 2');
    expect(await controller.saveAsTH2File(), TH2FileSaveStatus.saved);

    final MPUndoRedoCommand step =
        controller.undoRedoController.undosForTesting.single;

    expect(step.mapUndo['before'], same(step.mapRedo['after']));
    expect(step.mapUndo['after'], same(step.mapRedo['before']));
  });

  test('a failed Save as leaves the steps as they were', () async {
    final TH2FileEditController controller = await open();

    moveImage(controller, 10);
    removeImage(controller);

    final List<String> before = statesOf(controller);

    TH2FileEditControllerBase.beforeWriteFileForTesting = () =>
        throw const FileSystemException('forced');
    await expectLater(
      controller.saveAsTH2File(),
      throwsA(isA<FileSystemException>()),
    );

    expect(statesOf(controller), before);
    expect(controller.hasUnsavedChanges, isTrue);
  });
}
