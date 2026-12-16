// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_station_index/th_fix_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String caveContent =
    'survey cave\n'
    '  centreline\n'
    '    cs UTM23S\n'
    '    fix 1 1 2 3\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    'endsurvey\n';

/// _Fix station…_, step 2 (`docs/plans/2026-12-16-fix-station-dialog.md`):
/// the controller's `planFix` and `setFix`.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late Directory dir;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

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

    dir = Directory.systemTemp.createTempSync('mapiah_fix_test_');
    File(p.join(dir.path, 'thconfig')).writeAsStringSync('source cave.th\n');
    File(p.join(dir.path, 'cave.th')).writeAsStringSync(caveContent);
    await controller.openProject(p.join(dir.path, 'thconfig'));
  });

  tearDown(() {
    controller.closeProject();
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  test('adds the lines as an unsaved edit and reparses', () async {
    final THFixStatus status = await controller.setFix(
      station: station('2@cave'),
      x: '10',
      y: '20',
      z: '30',
      system: 'UTM23S',
    );

    expect(status, THFixStatus.added);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      'survey cave\n'
      '  centreline\n'
      '    cs UTM23S\n'
      '    fix 1 1 2 3\n'
      '    cs UTM23S\n'
      '    fix 2 10 20 30\n'
      '    1 2 10 0 0\n'
      '  endcentreline\n'
      'endsurvey\n',
    );
    expect(controller.isFileDirty(pathOf('cave.th')), isTrue);
    expect(File(p.join(dir.path, 'cave.th')).readAsStringSync(), caveContent);
    expect(
      controller.stationIndex.fixedStationGroups.expand(
        (THFixedStationGroup group) => group.fixedStations,
      ),
      hasLength(2),
    );
  });

  test('edits an existing fix', () async {
    final THFixStatus status = await controller.setFix(
      station: station('1@cave'),
      x: '10',
      y: '20',
      z: '30',
      system: 'EPSG:31983',
    );

    expect(status, THFixStatus.updated);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      contains('    cs EPSG:31983\n    fix 1 10 20 30\n    1 2'),
    );
  });

  test('an open text tab of the file gets the lines', () async {
    final THTextEditorController editor = locator.mpGeneralController
        .getTextEditorController(pathOf('cave.th'));

    await editor.loadFile(pathOf('cave.th'));
    await controller.setFix(
      station: station('2@cave'),
      x: '10',
      y: '20',
      z: '30',
      system: 'local',
    );

    expect(editor.content, contains('    cs local\n    fix 2 10 20 30\n'));
    expect(editor.isDirty, isTrue);
  });

  test('fails, changing nothing, when the file no longer has the lines '
      'the index read', () async {
    final THStationIndexEntry entry = station('1@cave');

    controller.registerTextContentChange(
      canonicalPath: pathOf('cave.th'),
      content: caveContent.replaceFirst('    fix 1 1 2 3\n', ''),
      expectedProjectEpoch: controller
          .textContentSnapshot(pathOf('cave.th'))
          .projectEpoch,
      expectedRootPath: controller.rootConfigPath,
    );

    final THFixStatus status = await controller.setFix(
      station: entry,
      x: '10',
      y: '20',
      z: '30',
      system: 'local',
    );

    expect(status, THFixStatus.failed);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      isNot(contains('fix')),
    );
  });
}
