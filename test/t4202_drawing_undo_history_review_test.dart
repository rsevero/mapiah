// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_autosave_controller.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:path/path.dart' as p;

import 'ide_bridge_test_aux.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _text =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    '  point 2 2 station -id p2\n'
    'endscrap\n';

/// What else depends on a drawing's unsaved changes, once undo goes past a
/// save (step A5 of `docs/plans/2026-12-26-drawing-undo-history.md`): auto
/// save, closing the tab and the IDE bridge.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();

  setUp(TH2TextModeTestAux.setUp);

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  /// A drawing saved after p1 was removed, with that change in its history.
  Future<TH2FileEditController> openAndSaveAChange() async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );

    controller.execute(
      MPCommandFactory.removePointFromExisting(
        existingPointMPID: controller.th2File.mpIDByTHID('p1')!,
        th2File: controller.th2File,
      ),
    );
    expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);
    expect(TH2TextModeTestAux.readFile(controller), isNot(contains('p1')));

    return controller;
  }

  test('a drawing undone past its save is backed up, until redo gets back to '
      'the save', () async {
    final Directory root = TH2TextModeTestAux.tempDirectory();

    locator.mpSettingsController.setInt(
      MPSettingID.Main_AutoSaveIntervalMinutes,
      mpAutosaveDefaultIntervalMinutes,
    );

    final MPAutosaveController autosave = MPAutosaveController(
      settingsController: locator.mpSettingsController,
      generalController: locator.mpGeneralController,
      projectController: locator.thProjectController,
      autosaveDirectory: () async => root,
      pointerActivity: IDEBridgeFakePointerActivity(),
    );

    await autosave.start();
    addTearDown(autosave.endSession);

    List<File> backups() => autosave.session!.directory
        .listSync()
        .whereType<File>()
        .where((File file) => p.extension(file.path) == '.backup')
        .toList();

    final TH2FileEditController controller = await openAndSaveAChange();

    await autosave.backupNow();
    expect(backups(), isEmpty);

    controller.undo();
    await autosave.backupNow();
    expect(backups(), hasLength(1));
    expect(backups().single.readAsStringSync(), _text);

    controller.redo();
    await autosave.idle;
    expect(backups(), isEmpty);
  });

  test('closing the tab of a drawing undone past its save drops the undo, '
      'not the saved file', () async {
    final TH2FileEditController controller = await openAndSaveAChange();
    final String path = controller.th2File.filename;
    final String saved = TH2TextModeTestAux.readFile(controller);

    controller.undo();
    expect(controller.hasUnsavedChanges, isTrue);
    expect(
      locator.mpGeneralController.shouldKeepTablessTH2Controller(path),
      isFalse,
    );

    locator.mpGeneralController.removeFileTab(filename: path);

    final TH2FileEditController reopened = locator.mpGeneralController
        .getTH2FileEditController(filename: path);

    await reopened.load();
    expect(reopened, isNot(same(controller)));
    expect(reopened.serializeForTextMode().$1, saved);
    expect(reopened.hasUnsavedChanges, isFalse);
    expect(reopened.hasUndo, isFalse);
  });

  test('the IDE is told that a drawing undone past its save has unsaved '
      'changes, and still gets the lines of the saved file', () async {
    final IDEBridgeFakePeer peer = await IDEBridgeFakePeer.start();
    final MPIDEBridgeController bridge = MPIDEBridgeController(
      pointerActivityFactory: IDEBridgeFakePointerActivity.new,
      confirmReload: ({
        required String filename,
        required String peerName,
      }) async => false,
      clientVersion: '9.9.9',
    );

    locator.setIDEBridgeControllerForTesting(bridge);
    addTearDown(() async {
      bridge.stop();
      await peer.close();
      locator.setIDEBridgeControllerForTesting(null);
    });
    expect(
      await bridge.start(endpoint: peer.endpoint, token: 'secret'),
      isTrue,
    );

    final TH2FileEditController controller = await openAndSaveAChange();

    await peer.waitForMethod('document/saved');

    int dirtyCount = peer.withMethod('document/dirty').length;

    Future<Object?> nextDirty() async {
      final Map<String, Object?> message = await peer.waitForMethod(
        'document/dirty',
        after: dirtyCount++,
      );

      return (message['params']! as Map<String, Object?>)['dirty'];
    }

    /// The change and its save may have been told as one.
    await pumpEventQueue();
    dirtyCount = peer.withMethod('document/dirty').length;

    controller.undo();
    expect(await nextDirty(), isTrue);

    final THElement p1 = controller.th2File.elementByTHID('p1');
    final THElement p2 = controller.th2File.elementByTHID('p2');

    controller.setActiveScrapByChildElement(p1);
    controller.selectionController.setSelectedElements(<THElement>[
      p1,
      p2,
    ], setState: true);

    final Map<String, Object?> selection =
        (await peer.waitForMethod('selection/changed'))['params']!
            as Map<String, Object?>;
    final Map<Object?, Object?> lineByID = <Object?, Object?>{
      for (final Object? element in selection['elements']! as List<Object?>)
        (element! as Map<String, Object?>)['id']:
            (element as Map<String, Object?>)['firstLine'],
    };

    /// The saved file has p2 where p1 was, and no line for p1.
    expect(lineByID, <String, Object?>{'p1': null, 'p2': 3});
    expect(selection['dirty'], isTrue);

    controller.redo();
    expect(await nextDirty(), isFalse);
    expect(peer.withMethod('document/saved'), hasLength(1));
  });
}
