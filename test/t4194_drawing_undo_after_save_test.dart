// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _valid =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

const String _withImage =
    'encoding utf-8\n'
    '##XTHERION## xth_me_image_insert {-36 1 1} 28 "croquis/croqui-007.jpg" 0 {}\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

/// A drawing keeps its undo history when it is saved (step A2 of
/// `docs/plans/2026-12-26-drawing-undo-history.md`).
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();

  setUp(TH2TextModeTestAux.setUp);

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  void addPoint(TH2FileEditController controller, double x) {
    final int scrapMPID = controller.th2File.getScraps().first.mpID;

    controller.execute(
      MPAddPointCommand(
        newPoint: THPoint.pointTypeFromString(
          parentMPID: scrapMPID,
          pointTypeString: 'station',
          position: THPositionPart(coordinates: Offset(x, 5)),
        ),
        posCommand: null,
      ),
    );
  }

  String textOf(TH2FileEditController controller) =>
      controller.serializeForTextMode().$1;

  test('undo and redo go past a save, and mark the drawing unsaved away from '
      'it', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _valid,
    );
    final String loadedText = textOf(controller);

    addPoint(controller, 5);
    addPoint(controller, 6);
    expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);

    final String savedText = TH2TextModeTestAux.readFile(controller);

    expect(controller.hasUnsavedChanges, isFalse);
    expect(controller.canSave, isFalse);
    expect(controller.hasUndo, isTrue);

    controller.undo();
    expect(controller.hasUnsavedChanges, isTrue);
    expect(controller.canSave, isTrue);

    controller.undo();
    expect(textOf(controller), loadedText);
    expect(controller.hasUnsavedChanges, isTrue);

    controller.redo();
    controller.redo();
    expect(textOf(controller), savedText);
    expect(controller.hasUnsavedChanges, isFalse);
  });

  test('redo is kept by a save', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _valid,
    );

    addPoint(controller, 5);
    addPoint(controller, 6);

    final String fullText = textOf(controller);

    controller.undo();
    expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);
    expect(controller.hasUnsavedChanges, isFalse);
    expect(controller.hasRedo, isTrue);

    controller.redo();
    expect(textOf(controller), fullText);
    expect(controller.hasUnsavedChanges, isTrue);
  });

  test('a change undone past the save and saved again is the new saved '
      'point', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _valid,
    );

    addPoint(controller, 5);
    expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);
    controller.undo();
    expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);
    expect(TH2TextModeTestAux.readFile(controller), _valid);
    expect(controller.hasUnsavedChanges, isFalse);

    controller.redo();
    expect(controller.hasUnsavedChanges, isTrue);
  });

  test('after undoing past the save, a new change never matches the saved '
      'drawing until undo gets back to it', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _valid,
    );

    addPoint(controller, 5);
    expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);

    final String savedText = TH2TextModeTestAux.readFile(controller);

    controller.undo();
    addPoint(controller, 6);
    expect(controller.hasUnsavedChanges, isTrue);

    int savedPoints = 0;

    while (controller.hasUndo) {
      controller.undo();
      expect(controller.hasUnsavedChanges, textOf(controller) != savedText);

      if (!controller.hasUnsavedChanges) {
        savedPoints++;
      }
    }

    expect(savedPoints, 1);
  });

  test('a text edit saved in text mode is undone after the save', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _valid,
    );

    await TH2TextModeTestAux.enter(controller);
    TH2TextModeTestAux.edit(
      controller,
      _valid.replaceFirst('endscrap', '  point 9 9 station -id p9\nendscrap'),
    );
    expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);
    expect(controller.hasUnsavedChanges, isFalse);

    await controller.requestCanvasHistory(redo: false);

    expect(controller.textEditController!.content, _valid);
    expect(controller.hasUnsavedChanges, isTrue);
  });

  test('Save as keeps the history and the new name', () async {
    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _valid,
      directory: directory,
    );
    final String newPath = p.join(directory.path, 'other.th2');

    addPoint(controller, 5);
    TH2TextModeTestAux.installPicker().result = Uri.file(newPath);
    expect(await controller.saveAsTH2File(), TH2FileSaveStatus.saved);
    expect(controller.hasUnsavedChanges, isFalse);

    controller.undo();

    expect(textOf(controller), _valid);
    expect(controller.th2File.filename, newPath);
    expect(controller.hasUnsavedChanges, isTrue);
  });

  test('Save as to another folder, which rewrites image paths, still clears '
      'the history', () async {
    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _withImage,
      directory: directory,
    );
    final Directory subfolder = Directory(p.join(directory.path, 'sub'))
      ..createSync();

    addPoint(controller, 5);
    TH2TextModeTestAux.installPicker().result = Uri.file(
      p.join(subfolder.path, 'other.th2'),
    );
    expect(await controller.saveAsTH2File(), TH2FileSaveStatus.saved);

    expect(controller.hasUndo, isFalse);
    expect(controller.hasUnsavedChanges, isFalse);
    expect(textOf(controller), contains('../croquis/croqui-007.jpg'));
  });
}
