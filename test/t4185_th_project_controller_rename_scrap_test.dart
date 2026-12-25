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
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/elements/th_station_index/th_object_with_id.dart';
import 'package:mapiah/src/elements/th_station_index/th_scrap_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String configContent =
    'source cave.th\n'
    'select xs@main.cave\n';

const String caveContent =
    'survey cave\n'
    '  input other.th2\n'
    '  survey main\n'
    '    input main.th2\n'
    '    centreline\n'
    '      data normal from to length compass clino\n'
    '      1 2 10 0 0\n'
    '    endcentreline\n'
    '  endsurvey main\n'
    '  survey off -namespace off\n'
    '    input off.th2\n'
    '  endsurvey\n'
    '  map m1\n'
    '    xs@main\n'
    '    xo\n'
    '    xo@off\n'
    '  endmap\n'
    'endsurvey\n';

const String mainContent =
    'encoding  utf-8\n'
    'scrap   xs -projection plan\n'
    '  point 0 0 section -scrap xt\n'
    'endscrap   xs\n'
    'scrap xt\n'
    '  point 0 0 section -scrap xs\n'
    'endscrap\n'
    'join xs xt\n';

const String otherContent =
    'encoding  utf-8\n'
    'scrap xs\n'
    '  point 0 0 section -scrap xs@main\n'
    'endscrap\n';

const String offContent =
    'encoding  utf-8\n'
    'scrap xo\n'
    'endscrap\n';

/// _Rename scrap…_, step 7 (`docs/plans/2026-12-25-rename-scrap.md`): the
/// project controller's `renameScrap`.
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

  TH2FileEditController th2(String name) => locator.mpGeneralController
      .getTH2FileEditController(filename: pathOf(name));

  String th2Text(String name) => TH2FileWriter().serialize(
    th2(name).th2File,
    useOriginalRepresentation: true,
  );

  String text(String name) =>
      controller.textContentSnapshot(pathOf(name)).content;

  Future<THScrapRenameResult> rename(
    String newID, {
    String scrapID = 'xs',
    List<String> surveyPath = mainPath,
  }) => controller.renameScrap(
    scrapID: scrapID,
    surveyPath: surveyPath,
    newID: newID,
  );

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

    dir = Directory.systemTemp.createTempSync('mapiah_rename_scrap_test_');

    for (final MapEntry<String, String> file in <String, String>{
      'thconfig': configContent,
      'cave.th': caveContent,
      'main.th2': mainContent,
      'other.th2': otherContent,
      'off.th2': offContent,
    }.entries) {
      File(p.join(dir.path, file.key)).writeAsStringSync(file.value);
    }

    await controller.openProject(p.join(dir.path, 'thconfig'));
  });

  tearDown(() {
    controller.closeProject();
    locator.mpGeneralController.reset();
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  test('renames in every file: the .th and thconfig as unsaved edits, each '
      '.th2 as one undoable command', () async {
    final THScrapRenameResult result = await rename('gallery');

    expect(result.status, THNameRenameStatus.renamed);
    expect(text('thconfig'), 'source cave.th\nselect gallery@main.cave\n');
    expect(text('cave.th'), caveContent.replaceAll('xs@main', 'gallery@main'));
    expect(controller.isFileDirty(pathOf('cave.th')), isTrue);
    expect(File(p.join(dir.path, 'cave.th')).readAsStringSync(), caveContent);
    expect(
      th2Text('main.th2'),
      'encoding  utf-8\n'
      'scrap gallery -projection plan\n'
      '  point 0 0 section -scrap xt\n'
      'endscrap gallery\n'
      'scrap xt\n'
      '  point 0 0 section -scrap gallery\n'
      'endscrap\n'
      'join gallery xt\n',
    );
    expect(
      th2Text('other.th2'),
      otherContent.replaceAll('xs@main', 'gallery@main'),
    );
    expect(th2Text('off.th2'), offContent);
    expect(File(p.join(dir.path, 'main.th2')).readAsStringSync(), mainContent);

    th2('main.th2').undo();
    expect(th2Text('main.th2'), mainContent);
    expect(
      th2Text('other.th2'),
      otherContent.replaceAll('xs@main', 'gallery@main'),
    );

    th2('main.th2').redo();
    expect(th2Text('main.th2'), contains('endscrap gallery\n'));
  });

  test(
    'an ID endscrap refuses is removed from it, and undo restores it',
    () async {
      final THScrapRenamePlan plan = await controller.planScrapRename(
        scrapID: 'xs',
        surveyPath: mainPath,
        newID: 'x.s',
      );

      expect(plan.removesEndscrapID, isTrue);
      expect((await rename('x.s')).status, THNameRenameStatus.renamed);
      expect(
        th2Text('main.th2'),
        contains(
          'scrap x.s -projection plan\n'
          '  point 0 0 section -scrap xt\n'
          'endscrap\n',
        ),
      );

      th2('main.th2').undo();
      expect(th2Text('main.th2'), mainContent);
    },
  );

  test('a scrap of a survey with -namespace off', () async {
    final THScrapRenameResult result = await rename(
      'new',
      scrapID: 'xo',
      surveyPath: const <String>['off', 'cave'],
    );

    expect(result.status, THNameRenameStatus.renamed);
    expect(
      text('cave.th'),
      caveContent
          .replaceAll('    xo\n', '    new\n')
          .replaceAll('xo@off', 'new@off'),
    );
    expect(th2Text('off.th2'), 'encoding  utf-8\nscrap new\nendscrap new\n');
  });

  test('a refused plan changes nothing and says why', () async {
    final THScrapRenameResult result = await rename('1');

    expect(result.status, THNameRenameStatus.failed);
    expect(result.problem, THScrapRenameProblem.idTaken);
    expect(text('cave.th'), caveContent);
    expect(th2Text('main.th2'), mainContent);

    Future<THObjectWithIDKind?> takenBy(
      String newID,
      List<String> surveyPath,
    ) async => (await controller.planScrapRename(
      scrapID: 'xs',
      surveyPath: surveyPath,
      newID: newID,
    )).objectWithID?.kind;

    expect(await takenBy('1', mainPath), THObjectWithIDKind.station);
    expect(await takenBy('xt', mainPath), THObjectWithIDKind.scrap);
    expect(await takenBy('xo', <String>['cave']), THObjectWithIDKind.scrap);
    expect(await takenBy('m1', <String>['cave']), THObjectWithIDKind.map);
    expect(await takenBy('m1', mainPath), isNull);
  });

  test('a .th2 file in text mode leaves it to be renamed and goes back to '
      'it, with the new ID in its text', () async {
    locator.mpGeneralController.addFileTab(pathOf('main.th2'));
    await th2('main.th2').load();
    await TH2TextModeTestAux.enter(th2('main.th2'));

    expect((await rename('gallery')).status, THNameRenameStatus.renamed);
    expect(th2('main.th2').editMode, TH2EditMode.text);
    expect(
      th2('main.th2').textEditController!.content,
      contains('endscrap gallery\n'),
    );
  });

  test('a .th2 file in text mode with problems stops the rename before any '
      'change', () async {
    locator.mpGeneralController.addFileTab(pathOf('main.th2'));
    await th2('main.th2').load();
    await TH2TextModeTestAux.enter(th2('main.th2'));
    TH2TextModeTestAux.edit(
      th2('main.th2'),
      '$mainContent  bogus 1\nendline\n',
    );

    final THScrapRenameResult result = await rename('gallery');

    expect(result.status, THNameRenameStatus.th2TextHasProblems);
    expect(result.filePath, pathOf('main.th2'));
    expect(text('cave.th'), caveContent);
  });

  test('a .th2 file that can\'t be read stops the rename', () async {
    controller.closeProject();
    locator.mpGeneralController.reset();
    File(p.join(dir.path, 'other.th2'))
        .writeAsStringSync('encoding  utf-8\nendline\n');
    await controller.openProject(p.join(dir.path, 'thconfig'));

    final THScrapRenameResult result = await rename('gallery');

    expect(result.status, THNameRenameStatus.th2NotLoaded);
    expect(result.filePath, pathOf('other.th2'));
    expect(text('cave.th'), caveContent);
  });
}
