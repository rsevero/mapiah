// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_groups.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_undo_result.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String caveContent =
    'survey cave\n'
    '  input cave.th2\n'
    '  input other.th\n'
    '  centreline\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    'endsurvey\n';

const String otherContent =
    'centreline\n'
    '  extend left 2\n'
    'endcentreline\n';

const String th2Content =
    'encoding  utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 0 0 station -name 2\n'
    '  point 5 5 blocks\n'
    'endscrap\n';

/// Step 3 of `docs/plans/2026-12-26-project-undo.md`: a project command is
/// undone and redone in all its files, or in none.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  const List<String> names = <String>['cave.th', 'other.th', 'cave.th2'];

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late Directory dir;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

  TH2FileEditController drawing() => locator.mpGeneralController
      .getTH2FileEditControllerIfExists(pathOf('cave.th2'))!;

  Future<THTextEditorController> openTab(String name) async {
    locator.mpGeneralController.addFileTab(pathOf(name));

    final THTextEditorController tab = locator.mpGeneralController
        .getTextEditorController(pathOf(name));

    await tab.loadFile(pathOf(name));

    return tab;
  }

  Map<String, String> contents() => <String, String>{
    'cave.th': controller.textContentSnapshot(pathOf('cave.th')).content,
    'other.th': controller.textContentSnapshot(pathOf('other.th')).content,
    'cave.th2': drawing().serializeForTextMode().$1,
  };

  Set<String> unsaved() => <String>{
    for (final String name in names)
      if (controller.isFileDirty(pathOf(name))) name,
  };

  void expectStation(String name, {required String not}) {
    expect(controller.stationIndex.stationByFullName('$name@cave'), isNotNull);
    expect(controller.stationIndex.stationByFullName('$not@cave'), isNull);
  }

  Future<MPProjectUndoGroup> rename() async {
    expect(
      (await controller.renameStation(
        station: controller.stationIndex.stationByFullName('2@cave')!,
        newName: '20',
      )).status,
      THNameRenameStatus.renamed,
    );

    return controller.undoGroups.last;
  }

  Future<void> expectDone(MPProjectUndoGroup group, {bool redo = false}) async {
    expect(
      (await controller.undoProjectCommand(group, redo: redo)).status,
      THProjectUndoStatus.done,
    );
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

    dir = Directory.systemTemp.createTempSync('mapiah_undo_command_test_');
    File(p.join(dir.path, 'thconfig')).writeAsStringSync('source cave.th\n');
    File(p.join(dir.path, 'cave.th')).writeAsStringSync(caveContent);
    File(p.join(dir.path, 'other.th')).writeAsStringSync(otherContent);
    File(p.join(dir.path, 'cave.th2')).writeAsStringSync(th2Content);
    await controller.openProject(p.join(dir.path, 'thconfig'));
    await controller.joinIndex();
  });

  tearDown(() {
    controller.closeProject();
    locator.mpGeneralController.reset();
    THTestAux.deleteTempDirectory(dir);
  });

  test('undoes, redoes and undoes a rename again in a file with a tab, one '
      'without and a drawing', () async {
    final THTextEditorController tab = await openTab('cave.th');
    final Map<String, String> before = contents();
    final MPProjectUndoGroup group = await rename();
    final Map<String, String> after = contents();

    for (final String name in names) {
      expect(after[name], isNot(before[name]), reason: name);
    }

    for (int round = 0; round < 2; round++) {
      await expectDone(group);
      expect(contents(), before);
      expect(tab.content, before['cave.th']);
      expect(unsaved(), isEmpty);
      expectStation('2', not: '20');

      await expectDone(group, redo: true);
      expect(contents(), after);
      expect(tab.content, after['cave.th']);
      expect(unsaved(), names.toSet());
      expectStation('20', not: '2');
    }
  });

  test('once the files are saved, undoing marks them all as unsaved', () async {
    final Map<String, String> before = contents();
    final MPProjectUndoGroup group = await rename();

    await controller.saveAllModifiedFiles();
    expect(unsaved(), isEmpty);

    await expectDone(group);
    expect(contents(), before);
    expect(unsaved(), names.toSet());
  });

  test(
    'a file changed since prevents it in all of them, and is named',
    () async {
      final MPProjectUndoGroup group = await rename();
      final THTextEditorController tab = await openTab('other.th');

      tab.setContent('${tab.content}# note\n');

      final Map<String, String> changed = contents();
      final THProjectUndoResult result = await controller.undoProjectCommand(
        group,
      );

      expect(result.status, THProjectUndoStatus.blocked);
      expect(result.blockingPaths, <String>[pathOf('other.th')]);
      expect(contents(), changed);

      tab.undo();
      await expectDone(group);
    },
  );

  test('a drawing changed since prevents it too', () async {
    final MPProjectUndoGroup group = await rename();

    drawing().elementEditController.prepareCreateTHIDs();

    final Map<String, String> changed = contents();
    final THProjectUndoResult result = await controller.undoProjectCommand(
      group,
    );

    expect(result.status, THProjectUndoStatus.blocked);
    expect(result.blockingPaths, <String>[pathOf('cave.th2')]);
    expect(contents(), changed);
  });

  test(
    'a drawing in text mode goes back to it, with the text undone',
    () async {
      final String before = contents()['cave.th2']!;

      locator.mpGeneralController.addFileTab(pathOf('cave.th2'));

      final MPProjectUndoGroup group = await rename();

      await TH2TextModeTestAux.enter(drawing());
      await expectDone(group);

      expect(drawing().editMode, TH2EditMode.text);
      expect(drawing().textEditController!.content, before);

      await expectDone(group, redo: true);
      expect(drawing().editMode, TH2EditMode.text);
      expect(drawing().textEditController!.content, contains('-name 20'));
    },
  );

  test('a drawing whose text was edited keeps its text', () async {
    locator.mpGeneralController.addFileTab(pathOf('cave.th2'));

    final MPProjectUndoGroup group = await rename();

    await TH2TextModeTestAux.enter(drawing());

    final String edited = '${drawing().textEditController!.content}# note\n';

    TH2TextModeTestAux.edit(drawing(), edited);

    final THProjectUndoResult result = await controller.undoProjectCommand(
      group,
    );

    expect(result.status, THProjectUndoStatus.blocked);
    expect(result.blockingPaths, <String>[pathOf('cave.th2')]);
    expect(drawing().textEditController!.content, edited);
    expectStation('20', not: '2');
  });

  test('a second undo while one is running does nothing', () async {
    final Map<String, String> before = contents();
    final MPProjectUndoGroup group = await rename();
    final Future<THProjectUndoResult> first = controller.undoProjectCommand(
      group,
    );
    final THProjectUndoResult second = await controller.undoProjectCommand(
      group,
    );

    expect(second.status, THProjectUndoStatus.notNow);
    expect((await first).status, THProjectUndoStatus.done);
    expect(contents(), before);
  });

  test('a drawing being saved prevents it, changing nothing', () async {
    final MPProjectUndoGroup group = await rename();
    final Map<String, String> after = contents();
    final Future<void> saving = drawing().saveTH2File();
    final THProjectUndoResult result = await controller.undoProjectCommand(
      group,
    );

    expect(result.status, THProjectUndoStatus.notNow);
    await saving;
    expect(contents(), after);
    await expectDone(group);
  });

  test('two renames are undone one after the other', () async {
    final Map<String, String> before = contents();
    final MPProjectUndoGroup first = await rename();

    expect(
      (await controller.renameStation(
        station: controller.stationIndex.stationByFullName('20@cave')!,
        newName: '21',
      )).status,
      THNameRenameStatus.renamed,
    );

    final MPProjectUndoGroup second = controller.undoGroups.last;

    expect(
      (await controller.undoProjectCommand(first)).status,
      THProjectUndoStatus.blocked,
    );
    await expectDone(second);
    expectStation('20', not: '21');
    await expectDone(first);
    expect(contents(), before);
  });
}
