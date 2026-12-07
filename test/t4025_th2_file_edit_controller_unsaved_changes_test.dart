// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _valid =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

const String _broken =
    'encoding utf-8\n'
    'scrap s1\n'
    '  poin 1 1 station\n'
    'endscrap\n';

/// Unsaved-changes guard plan, phase 1 (§4.1): `hasUnsavedChanges` counts a
/// new file's canvas edits, while `canSave` keeps its value for every file,
/// and a broken file counts only through its text session.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(TH2TextModeTestAux.setUp);

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  TH2FileEditController newFile() {
    return locator.mpGeneralController.getTH2FileEditControllerForNewFile(
      scrapTHID: 'fresh',
      scrapOptions: const <THCommandOption>[],
      encoding: mpDefaultEncoding,
    );
  }

  void addPoint(TH2FileEditController controller) {
    final int scrapMPID = controller.th2File.getScraps().first.mpID;

    controller.setActiveScrap(scrapMPID);
    controller.execute(
      MPAddPointCommand(
        newPoint: THPoint.pointTypeFromString(
          parentMPID: scrapMPID,
          pointTypeString: 'station',
          position: THPositionPart(coordinates: const Offset(5, 5)),
        ),
        posCommand: null,
      ),
    );
  }

  String canonical(TH2FileEditController controller) =>
      THProjectPathResolver.canonicalize(
        p.absolute(controller.th2File.filename),
      );

  group('new files', () {
    test('an empty new file has no unsaved changes', () {
      final TH2FileEditController controller = newFile();

      expect(controller.hasUnsavedChanges, isFalse);
      expect(controller.canSave, isFalse);
      expect(controller.enableSaveButton, isFalse);
    });

    test('a new file with a drawing has unsaved changes but no Save', () {
      final TH2FileEditController controller = newFile();

      addPoint(controller);

      expect(controller.hasUnsavedChanges, isTrue);
      expect(controller.canSave, isFalse);
      expect(controller.enableSaveButton, isFalse);
      expect(locator.thProjectController.dirtyFilePaths, isEmpty);
    });

    test(
      'a new file with dirty text has unsaved changes but no Save',
      () async {
        final TH2FileEditController controller = newFile();

        locator.mpGeneralController.addFileTab(controller.th2File.filename);
        await TH2TextModeTestAux.enter(controller);
        TH2TextModeTestAux.edit(
          controller,
          '${controller.textEditController!.content}# note\n',
        );

        expect(controller.hasUnsavedChanges, isTrue);
        expect(controller.canSave, isFalse);
      },
    );
  });

  group('broken files', () {
    test('an encoding change on the broken-file body does not count', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _broken,
      );

      expect(controller.isBroken, isTrue);

      controller.execute(
        MPSetFileEncodingCommand(fromEncoding: 'UTF-8', toEncoding: 'ASCII'),
      );

      expect(controller.hasUndo, isTrue);
      expect(controller.hasUnsavedChanges, isFalse);
      expect(controller.canSave, isFalse);
      expect(locator.thProjectController.dirtyFilePaths, isEmpty);
    });

    test('a broken file with a dirty text session counts', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _broken,
      );

      await TH2TextModeTestAux.enter(controller);
      TH2TextModeTestAux.edit(controller, '$_broken# note\n');

      expect(controller.hasUnsavedChanges, isTrue);
      expect(controller.canSave, isTrue);
    });
  });

  group('named files keep their values', () {
    test('clean, canvas edit and after Save', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _valid,
      );
      final String path = canonical(controller);

      expect(controller.hasUnsavedChanges, isFalse);
      expect(controller.canSave, isFalse);

      addPoint(controller);

      expect(controller.hasUnsavedChanges, isTrue);
      expect(controller.canSave, isTrue);
      expect(controller.enableSaveButton, isTrue);
      expect(locator.thProjectController.dirtyFilePaths, contains(path));

      expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);

      expect(controller.hasUnsavedChanges, isFalse);
      expect(controller.canSave, isFalse);
      expect(locator.thProjectController.dirtyFilePaths, isNot(contains(path)));
    });

    test('a text edit', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _valid,
      );
      final String path = canonical(controller);

      await TH2TextModeTestAux.enter(controller);
      TH2TextModeTestAux.edit(controller, '$_valid# note\n');

      expect(controller.hasUnsavedChanges, isTrue);
      expect(controller.canSave, isTrue);
      expect(controller.enableSaveButton, isFalse);
      expect(locator.thProjectController.dirtyFilePaths, contains(path));
    });
  });
}
