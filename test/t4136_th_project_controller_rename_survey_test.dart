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
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String configContent =
    'source cave.th\n'
    'select main.cave\n';

const String caveContent =
    'survey cave\n'
    '  input cave.th2\n'
    '  survey main\n'
    '    centreline\n'
    '      1 2 10 0 0\n'
    '    endcentreline\n'
    '  endsurvey main\n'
    '  survey side\n'
    '  endsurvey\n'
    '  equate 1@main 2@main\n'
    'endsurvey\n';

const String th2Content =
    'encoding  utf-8\n'
    'scrap s1 -projection plan -station-names "" "@main" -stations [1 2]\n'
    '  point 0 0 station -name 1\n'
    '  point 10 0 extra -from 2@main\n'
    'endscrap\n';

/// _Rename survey…_, step 3 (`docs/plans/2026-12-21-rename-survey.md`):
/// the project controller's `renameSurvey`.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late Directory dir;

  const List<String> mainPath = <String>['main', 'cave'];

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

  TH2FileEditController th2Controller() => locator.mpGeneralController
      .getTH2FileEditController(filename: pathOf('cave.th2'));

  THScrap scrap() =>
      th2Controller().th2File.elements.values.whereType<THScrap>().single;

  String stationNamesSuffix() => (scrap().getOption(
    THCommandOptionType.stationNames,
  ) as THStationNamesCommandOption).suffix;

  String fromStation() =>
      (th2Controller().th2File.elements.values
                  .whereType<THPoint>()
                  .last
                  .getOption(THCommandOptionType.from)
              as THFromCommandOption)
          .station;

  THSurveyNode surveyNode(String id) {
    final List<THProjectNode> pending = <THProjectNode>[
      controller.projectRootNode!,
    ];

    while (pending.isNotEmpty) {
      final THProjectNode node = pending.removeLast();

      if ((node is THSurveyNode) && (node.survey.surveyId == id)) {
        return node;
      }
      pending.addAll(node.children);
    }

    throw StateError('No survey $id');
  }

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

    dir = Directory.systemTemp.createTempSync('mapiah_rename_survey_test_');
    File(p.join(dir.path, 'thconfig')).writeAsStringSync(configContent);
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

  test('a survey node\'s full path has every survey around it', () {
    expect(controller.surveyFullPathOf(surveyNode('main')), mainPath);
    expect(controller.surveyFullPathOf(surveyNode('cave')), <String>['cave']);
  });

  test('finds the references in .th, thconfig and .th2 files', () async {
    final THSurveyReferences? references = await controller.surveyReferences(
      mainPath,
    );

    expect(references, isNotNull);
    expect(
      references!.th
          .map(
            (THSurveyReference r) => '${p.basename(r.filePath)} ${r.kind.name}',
          )
          .toList(),
      <String>[
        'cave.th survey',
        'cave.th endsurvey',
        'cave.th station',
        'cave.th station',
        'thconfig select',
      ],
    );
    expect(references.th2, hasLength(2));
  });

  test('renames in every file: the .th and thconfig as unsaved edits, the '
      '.th2 as one undoable command', () async {
    final THSurveyRenameResult result = await controller.renameSurvey(
      surveyFullPath: mainPath,
      newName: 'gallery',
    );

    expect(result.status, THSurveyRenameStatus.renamed);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      'survey cave\n'
      '  input cave.th2\n'
      '  survey gallery\n'
      '    centreline\n'
      '      1 2 10 0 0\n'
      '    endcentreline\n'
      '  endsurvey gallery\n'
      '  survey side\n'
      '  endsurvey\n'
      '  equate 1@gallery 2@gallery\n'
      'endsurvey\n',
    );
    expect(
      controller.textContentSnapshot(pathOf('thconfig')).content,
      'source cave.th\n'
      'select gallery.cave\n',
    );
    expect(controller.isFileDirty(pathOf('cave.th')), isTrue);
    expect(controller.isFileDirty(pathOf('thconfig')), isTrue);
    expect(File(p.join(dir.path, 'cave.th')).readAsStringSync(), caveContent);
    expect(
      controller.stationIndex.stationByFullName('1@gallery.cave'),
      isNotNull,
    );
    expect(controller.stationIndex.stationByFullName('1@main.cave'), isNull);

    expect(stationNamesSuffix(), '"@gallery"');
    expect(fromStation(), '2@gallery');
    expect(File(p.join(dir.path, 'cave.th2')).readAsStringSync(), th2Content);

    th2Controller().undo();

    expect(stationNamesSuffix(), '"@main"');
    expect(fromStation(), '2@main');
  });

  test('a refused plan changes nothing and says why', () async {
    final THSurveyRenameResult result = await controller.renameSurvey(
      surveyFullPath: mainPath,
      newName: 'side',
    );

    expect(result.status, THSurveyRenameStatus.failed);
    expect(result.problem, THSurveyRenameProblem.siblingExists);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      caveContent,
    );
    expect(
      controller.textContentSnapshot(pathOf('thconfig')).content,
      configContent,
    );
    expect(fromStation(), '2@main');
  });

  test('a .th2 file in text mode leaves it to be renamed and goes back to '
      'it, with the new name in its text', () async {
    locator.mpGeneralController.addFileTab(pathOf('cave.th2'));
    await th2Controller().load();
    await TH2TextModeTestAux.enter(th2Controller());

    final THSurveyRenameResult result = await controller.renameSurvey(
      surveyFullPath: mainPath,
      newName: 'gallery',
    );

    expect(result.status, THSurveyRenameStatus.renamed);
    expect(th2Controller().editMode, TH2EditMode.text);
    expect(
      th2Controller().textEditController!.content,
      contains('extra -from 2@gallery\n'),
    );
  });

  test('a .th2 file in text mode with problems stops the rename before any '
      'change', () async {
    locator.mpGeneralController.addFileTab(pathOf('cave.th2'));
    await th2Controller().load();
    await TH2TextModeTestAux.enter(th2Controller());
    TH2TextModeTestAux.edit(th2Controller(), '$th2Content  point 1 1 bogus\n');

    final THSurveyRenameResult result = await controller.renameSurvey(
      surveyFullPath: mainPath,
      newName: 'gallery',
    );

    expect(result.status, THSurveyRenameStatus.th2TextHasProblems);
    expect(result.filePath, pathOf('cave.th2'));
    expect(th2Controller().editMode, TH2EditMode.text);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      caveContent,
    );
  });
}
