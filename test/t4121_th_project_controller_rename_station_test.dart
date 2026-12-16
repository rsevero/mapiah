// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String caveContent =
    'survey cave\n'
    '  input cave.th2\n'
    '  centreline\n'
    '    fix 2 0 0 0\n'
    '    1 2 10 0 0\n'
    '    2 3 10 90 0\n'
    '  endcentreline\n'
    'endsurvey\n';

const String th2Content =
    'encoding  utf-8\n'
    'scrap s1 -projection plan -stations [1 2 3]\n'
    '  point 0 0 station -name 2\n'
    '  point 10 0 station -name 1\n'
    'endscrap\n';

/// _Rename station…_, step 3 (`docs/plans/2026-12-16-rename-station.md`):
/// the project controller's `renameStation`.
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

  TH2FileEditController th2Controller() => locator.mpGeneralController
      .getTH2FileEditController(filename: pathOf('cave.th2'));

  List<String> th2Names() => <String>[
    for (final THElement element in th2Controller().th2File.elements.values)
      if (element is THPoint)
        (element.getOption(
          THCommandOptionType.station,
        ) as THStationNameCommandOption).name,
  ];

  List<String> th2ScrapStations() =>
      (th2Controller().th2File.elements.values
                  .whereType<THScrap>()
                  .single
                  .getOption(THCommandOptionType.stations)
              as THStationsCommandOption)
          .stations;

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

    dir = Directory.systemTemp.createTempSync('mapiah_rename_station_test_');
    File(p.join(dir.path, 'thconfig')).writeAsStringSync('source cave.th\n');
    File(p.join(dir.path, 'cave.th')).writeAsStringSync(caveContent);
    File(p.join(dir.path, 'cave.th2')).writeAsStringSync(th2Content);
    await controller.openProject(p.join(dir.path, 'thconfig'));
  });

  tearDown(() {
    controller.closeProject();
    locator.mpGeneralController.reset();
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  test('finds the references in .th and .th2 files', () async {
    final references = await controller.stationReferences(station('2@cave'));

    expect(references, isNotNull);
    expect(references!.th, hasLength(3));
    expect(references.th2, hasLength(2));
  });

  test('renames in every file: the .th as an unsaved edit, the .th2 as one '
      'undoable command', () async {
    final THStationRenameResult result = await controller.renameStation(
      station: station('2@cave'),
      newName: '20',
    );

    expect(result.status, THStationRenameStatus.renamed);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      'survey cave\n'
      '  input cave.th2\n'
      '  centreline\n'
      '    fix 20 0 0 0\n'
      '    1 20 10 0 0\n'
      '    20 3 10 90 0\n'
      '  endcentreline\n'
      'endsurvey\n',
    );
    expect(controller.isFileDirty(pathOf('cave.th')), isTrue);
    expect(File(p.join(dir.path, 'cave.th')).readAsStringSync(), caveContent);
    expect(controller.stationIndex.stationByFullName('20@cave'), isNotNull);
    expect(controller.stationIndex.stationByFullName('2@cave'), isNull);

    expect(th2Names(), <String>['20', '1']);
    expect(th2ScrapStations(), <String>['1', '20', '3']);
    expect(File(p.join(dir.path, 'cave.th2')).readAsStringSync(), th2Content);

    th2Controller().undo();

    expect(th2Names(), <String>['2', '1']);
    expect(th2ScrapStations(), <String>['1', '2', '3']);
  });

  test('a refused plan changes nothing', () async {
    final THStationRenameResult result = await controller.renameStation(
      station: station('2@cave'),
      newName: 'a b',
    );

    expect(result.status, THStationRenameStatus.failed);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      caveContent,
    );
    expect(th2Names(), <String>['2', '1']);
  });

  test('a .th2 file in text mode leaves it to be renamed and goes back to '
      'it, with the new name in its text', () async {
    locator.mpGeneralController.addFileTab(pathOf('cave.th2'));
    await th2Controller().load();
    await TH2TextModeTestAux.enter(th2Controller());

    final THStationRenameResult result = await controller.renameStation(
      station: station('2@cave'),
      newName: '20',
    );

    expect(result.status, THStationRenameStatus.renamed);
    expect(th2Controller().editMode, TH2EditMode.text);
    expect(
      th2Controller().textEditController!.content,
      contains('point 0 0 station -name 20\n'),
    );
    expect(
      th2Controller().textEditController!.content,
      contains('-stations [ 1 20 3 ]'),
    );
  });

  test('a .th2 file in text mode with problems stops the rename before any '
      'change', () async {
    locator.mpGeneralController.addFileTab(pathOf('cave.th2'));
    await th2Controller().load();
    await TH2TextModeTestAux.enter(th2Controller());
    TH2TextModeTestAux.edit(th2Controller(), '$th2Content  point 1 1 bogus\n');

    final THStationRenameResult result = await controller.renameStation(
      station: station('2@cave'),
      newName: '20',
    );

    expect(result.status, THStationRenameStatus.th2TextHasProblems);
    expect(result.filePath, pathOf('cave.th2'));
    expect(th2Controller().editMode, TH2EditMode.text);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      caveContent,
    );
  });
}
