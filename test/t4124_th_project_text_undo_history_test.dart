// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_station_index/th_fix_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String caveContent =
    'survey cave\n'
    '  input other.th\n'
    '  centreline\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    'endsurvey\n';

const String otherContent =
    'centreline\n'
    '  extend left 2\n'
    'endcentreline\n';

/// Step 2 of `docs/plans/2026-12-16-text-file-undo-history.md`: the undo
/// history of each project text file, in the project controller.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late Directory dir;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

  String contentOf(String name) =>
      controller.textContentSnapshot(pathOf(name)).content;

  bool isDirty(String name) => controller.isFileDirty(pathOf(name));

  THStationIndexEntry station(String fullName) =>
      controller.stationIndex.stationByFullName(fullName)!;

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    controller.closeProject();
    locator.mpGeneralController.reset();
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );

    dir = Directory.systemTemp.createTempSync('mapiah_text_undo_test_');
    File(p.join(dir.path, 'thconfig')).writeAsStringSync('source cave.th\n');
    File(p.join(dir.path, 'cave.th')).writeAsStringSync(caveContent);
    File(p.join(dir.path, 'other.th')).writeAsStringSync(otherContent);
    await controller.openProject(p.join(dir.path, 'thconfig'));
  });

  tearDown(() {
    controller.closeProject();
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  test('a project command on a file without a tab is one undo step, undone '
      'back to the saved text, which clears the unsaved mark', () async {
    final THFixStatus status = await controller.setFix(
      station: station('2@cave'),
      x: '1',
      y: '2',
      z: '3',
      system: 'local',
    );

    expect(status, THFixStatus.added);
    expect(isDirty('cave.th'), isTrue);

    final MPTextUndoHistory history = controller.textUndoHistoryOf(
      pathOf('cave.th'),
    );

    expect(history.undoCount, 1);
    expect(history.undoSteps.single.groupID, isNotNull);

    expect(await controller.undoTextFile(pathOf('cave.th')), isNotNull);
    expect(contentOf('cave.th'), caveContent);
    expect(isDirty('cave.th'), isFalse);
    expect(controller.stationIndex.fixedStationGroups, isEmpty);

    expect(
      await controller.undoTextFile(pathOf('cave.th'), redo: true),
      isNotNull,
    );
    expect(contentOf('cave.th'), contains('fix 2 1 2 3'));
    expect(isDirty('cave.th'), isTrue);
    expect(controller.stationIndex.fixedStationGroups, isNotEmpty);
  });

  test('a rename gives the steps of every file it changes one group', () async {
    final THStationRenameResult result = await controller.renameStation(
      station: station('2@cave'),
      newName: '20',
    );

    expect(result.status, THNameRenameStatus.renamed);

    final int? caveGroup = controller
        .textUndoHistoryOf(pathOf('cave.th'))
        .undoSteps
        .single
        .groupID;
    final int? otherGroup = controller
        .textUndoHistoryOf(pathOf('other.th'))
        .undoSteps
        .single
        .groupID;

    expect(caveGroup, isNotNull);
    expect(caveGroup, otherGroup);

    /// Undoing in one file undoes only its part (decision 1).
    await controller.undoTextFile(pathOf('other.th'));

    expect(contentOf('other.th'), otherContent);
    expect(contentOf('cave.th'), contains('1 20 10 0 0'));
  });

  test('typing joins one step; saving keeps the history, and undo after it '
      'marks the file unsaved again', () async {
    String content = caveContent;

    void type(String text) {
      content = '$content$text';
      controller.registerTextContentChange(
        canonicalPath: pathOf('cave.th'),
        content: content,
        expectedProjectEpoch: controller
            .textContentSnapshot(pathOf('cave.th'))
            .projectEpoch,
        expectedRootPath: controller.rootConfigPath,
      );
    }

    type('#');
    type(' a');
    type(' note');

    expect(controller.textUndoHistoryOf(pathOf('cave.th')).undoCount, 1);

    await controller.flushPendingReparse(
      canonicalPath: pathOf('cave.th'),
      expectedRevision: controller.textRevisionOf(pathOf('cave.th')),
      expectedProjectEpoch: controller
          .textContentSnapshot(pathOf('cave.th'))
          .projectEpoch,
      expectedRootPath: controller.rootConfigPath,
    );
    await controller.saveTextProjectFile(
      canonicalPath: pathOf('cave.th'),
      requestedRevision: controller.textRevisionOf(pathOf('cave.th')),
      expectedProjectEpoch: controller
          .textContentSnapshot(pathOf('cave.th'))
          .projectEpoch,
      expectedRootPath: controller.rootConfigPath,
    );

    expect(isDirty('cave.th'), isFalse);
    expect(controller.textUndoHistoryOf(pathOf('cave.th')).canUndo, isTrue);

    await controller.undoTextFile(pathOf('cave.th'));

    expect(contentOf('cave.th'), caveContent);
    expect(isDirty('cave.th'), isTrue);
  });

  test('closing the project drops the histories', () async {
    await controller.setFix(
      station: station('2@cave'),
      x: '1',
      y: '2',
      z: '3',
      system: 'local',
    );
    controller.closeProject();
    await controller.openProject(p.join(dir.path, 'thconfig'));

    expect(controller.textUndoHistoryOf(pathOf('cave.th')).canUndo, isFalse);
  });
}
