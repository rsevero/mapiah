// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_groups.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/th_join_aux.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_fix_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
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
    '  line wall\n'
    '    0 0\n'
    '    10 0\n'
    '  endline\n'
    'endscrap\n'
    'scrap s2 -projection plan\n'
    '  line wall\n'
    '    10 0\n'
    '    20 0\n'
    '  endline\n'
    'endscrap\n';

/// Steps 1 and 2 of `docs/plans/2026-12-26-project-undo.md`: the steps of a
/// project command are marked in every file, and the project knows whether
/// they can be undone together.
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
      .getTH2FileEditControllerIfExists(pathOf('cave.th2'))!;

  void type(String name, String content) =>
      controller.registerTextContentChange(
        canonicalPath: pathOf(name),
        content: content,
        expectedProjectEpoch: controller
            .textContentSnapshot(pathOf(name))
            .projectEpoch,
        expectedRootPath: controller.rootConfigPath,
      );

  String contentOf(String name) =>
      controller.textContentSnapshot(pathOf(name)).content;

  Future<MPProjectUndoGroup> rename() async {
    expect(
      (await controller.renameStation(
        station: station('2@cave'),
        newName: '20',
      )).status,
      THNameRenameStatus.renamed,
    );

    return controller.undoGroups.last;
  }

  List<String> blocking(MPProjectUndoGroup group, {bool redo = false}) =>
      controller.filesBlockingUndoGroup(group, redo: redo);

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

    dir = Directory.systemTemp.createTempSync('mapiah_project_undo_test_');
    File(p.join(dir.path, 'thconfig')).writeAsStringSync('source cave.th\n');
    File(p.join(dir.path, 'cave.th')).writeAsStringSync(caveContent);
    File(p.join(dir.path, 'other.th')).writeAsStringSync(otherContent);
    File(p.join(dir.path, 'cave.th2')).writeAsStringSync(th2Content);
    await controller.openProject(p.join(dir.path, 'thconfig'));
  });

  tearDown(() {
    controller.closeProject();
    locator.mpGeneralController.reset();
    THTestAux.deleteTempDirectory(dir);
  });

  test('a rename is one group, next to undo in each of its files', () async {
    final MPProjectUndoGroup group = await rename();

    expect(controller.undoGroups, hasLength(1));
    expect(group.type, MPProjectUndoGroupType.renameStation);
    expect(group.filePaths, <String>{
      pathOf('cave.th'),
      pathOf('other.th'),
      pathOf('cave.th2'),
    });

    for (final String path in group.filePaths) {
      expect(controller.nextUndoGroupOf(path, redo: false), same(group));
      expect(controller.nextUndoGroupOf(path, redo: true), isNull);
    }

    expect(controller.nextUndoGroupOf(pathOf('thconfig'), redo: false), isNull);
    expect(blocking(group), isEmpty);
    expect(blocking(group, redo: true), hasLength(3));
  });

  test('a command that changed one file is no group', () async {
    expect(
      await controller.setFix(
        station: station('2@cave'),
        x: '1',
        y: '2',
        z: '3',
        system: 'local',
      ),
      THFixStatus.added,
    );
    expect(controller.undoGroups, isEmpty);
    expect(controller.nextUndoGroupOf(pathOf('cave.th'), redo: false), isNull);
  });

  test('typing in a .th file blocks the group until it is undone', () async {
    final MPProjectUndoGroup group = await rename();

    type('other.th', '${contentOf('other.th')}# note\n');
    expect(blocking(group), <String>[pathOf('other.th')]);

    await controller.undoTextFile(pathOf('other.th'));
    expect(blocking(group), isEmpty);
  });

  test('a change on the canvas blocks the group until it is undone', () async {
    final MPProjectUndoGroup group = await rename();

    th2Controller().elementEditController.prepareCreateTHIDs();
    expect(blocking(group), <String>[pathOf('cave.th2')]);

    th2Controller().undo();
    expect(blocking(group), isEmpty);
  });

  test('once undone in every file, the group can be redone, until one of them '
      'changes', () async {
    final MPProjectUndoGroup group = await rename();

    await controller.undoTextFile(pathOf('cave.th'));
    await controller.undoTextFile(pathOf('other.th'));
    expect(blocking(group, redo: true), <String>[pathOf('cave.th2')]);

    th2Controller().undo();
    expect(blocking(group, redo: true), isEmpty);

    th2Controller().redo();
    expect(th2Controller().undoRedoController.nextUndo!.groupID, group.id);

    /// The undone rename is copied back into the drawing's history, as steps
    /// of its own.
    th2Controller().undo();
    th2Controller().elementEditController.prepareCreateTHIDs();
    expect(blocking(group), contains(pathOf('cave.th2')));
    expect(blocking(group, redo: true), <String>[pathOf('cave.th2')]);

    while (th2Controller().hasUndo) {
      expect(th2Controller().undoRedoController.nextUndo!.groupID, isNull);
      th2Controller().undo();
    }
  });

  test('saving the files doesn\'t block the group', () async {
    final MPProjectUndoGroup group = await rename();

    await controller.saveAllModifiedFiles();

    expect(controller.dirtyFilePaths, isEmpty);
    expect(blocking(group), isEmpty);
  });

  test('a drawing edited in text mode blocks the group, one only in text mode '
      'doesn\'t', () async {
    final MPProjectUndoGroup group = await rename();

    locator.mpGeneralController.addFileTab(pathOf('cave.th2'));
    await TH2TextModeTestAux.enter(th2Controller());
    expect(blocking(group), isEmpty);

    TH2TextModeTestAux.edit(
      th2Controller(),
      '${th2Controller().textEditController!.content}# note\n',
    );
    expect(blocking(group), <String>[pathOf('cave.th2')]);
  });

  test('a drawing no longer loaded blocks the group', () async {
    final MPProjectUndoGroup group = await rename();

    locator.mpGeneralController.reset();
    expect(blocking(group), <String>[pathOf('cave.th2')]);
  });

  test('splitting the group makes its steps ordinary ones', () async {
    final MPProjectUndoGroup group = await rename();

    controller.splitUndoGroup(group);

    expect(controller.undoGroups, isEmpty);
    expect(controller.nextUndoGroupOf(pathOf('cave.th'), redo: false), isNull);
  });

  test('closing the project forgets the groups', () async {
    await rename();
    controller.closeProject();

    expect(controller.undoGroups, isEmpty);
  });

  test('Join… with the ids it creates is one group', () async {
    await controller.joinIndex();

    final THJoinIndex index = (await controller.joinIndex(
      newIDNode: controller.th2FileNodeAt(pathOf('cave.th2')),
      newIDMPIDs: th2Controller().th2File.elements.keys,
    ))!;
    final List<THJoinEntry> entries = <THJoinEntry>[
      for (final THJoinObject object in index.objects)
        if (object.isNewID && (object.type == THElementType.line))
          THJoinEntry.known(object),
    ];

    expect(entries, hasLength(2));
    expect(
      await controller.addJoin(
        entries: entries,
        place: THJoinAux.candidatePlaces(
          entries: entries,
          root: controller.projectRootNode,
        ).first,
      ),
      THProjectCommandStatus.added,
    );

    final MPProjectUndoGroup group = controller.undoGroups.single;

    expect(group.type, MPProjectUndoGroupType.join);
    expect(group.filePaths, <String>{pathOf('cave.th'), pathOf('cave.th2')});
    expect(blocking(group), isEmpty);
  });

  test('Save as changes the path of the file in its groups', () {
    final MPProjectUndoGroups groups = MPProjectUndoGroups()
      ..add(
        MPProjectUndoGroup(
          id: 1,
          type: MPProjectUndoGroupType.renameScrap,
          filePaths: <String>{'a.th', 'b.th2'},
        ),
      )
      ..renameFile('b.th2', 'c.th2')
      ..renameFile('z.th', 'y.th');

    expect(groups.byID(1)!.filePaths, <String>{'a.th', 'c.th2'});
  });

  test('looking at the next step of a text changes nothing', () {
    final MPTextUndoHistory history = MPTextUndoHistory()
      ..record(oldText: 'a', newText: 'ab', isCommand: true, groupID: 7);

    expect(history.nextStep('ab', redo: false)!.groupID, 7);
    expect(history.nextStep('ab', redo: true), isNull);
    expect(history.nextStep('a', redo: false), isNull);
    expect(history.undoCount, 1);
    expect(history.undo('ab')!.text, 'a');
    expect(history.nextStep('a', redo: true)!.groupID, 7);
  });
}
