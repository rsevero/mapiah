// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_ide_bridge_controller.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/widgets/mp_ide_bridge_reload_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'ide_bridge_test_aux.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// An invented drawing. Lines, 1-based: 3 p1, 4–8 l1, 9 p2, 11 scrap s2,
/// 12 p3.
const String _text =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1 -name 1@a\n'
    '  line wall -id l1\n'
    '    0 0\n'
    '    10 0\n'
    '    10 10\n'
    '  endline\n'
    '  point 5 5 label -id p2 -text "x"\n'
    'endscrap\n'
    'scrap s2\n'
    '  point 5 5 station -id p3 -name 2@a\n'
    'endscrap\n';

/// The IDE bridge's `document/reload`, against a fake IDE, also of a file
/// in another workspace window, and its question.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  late IDEBridgeFakePeer peer;
  late MPIDEBridgeController bridge;
  late IDEBridgeFakePointerActivity pointer;
  late bool reloadAnswer;
  late List<String> reloadQuestions;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    pointer = IDEBridgeFakePointerActivity();
    reloadAnswer = false;
    reloadQuestions = <String>[];
    peer = await IDEBridgeFakePeer.start();
    bridge = MPIDEBridgeController(
      pointerActivityFactory: () => pointer,
      confirmReload:
          ({required String filename, required String peerName}) async {
            reloadQuestions.add('$peerName:${p.basename(filename)}');

            return reloadAnswer;
          },
      clientVersion: '9.9.9',
    );
    locator.setIDEBridgeControllerForTesting(bridge);
  });

  tearDown(() async {
    bridge.stop();
    await peer.close();
    locator.setIDEBridgeControllerForTesting(null);
  });

  Future<void> connect() async {
    expect(
      await bridge.start(endpoint: peer.endpoint, token: 'secret'),
      isTrue,
    );
  }

  test('document/reload reloads a clean file keeping the view', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final String file = controller.th2File.filename;

    final THElement p1 = controller.th2File.elementByTHID('p1');

    controller.setCanvasView(center: const Offset(3, 4), scale: 2.5);
    await connect();
    controller.setActiveScrapByChildElement(p1);
    controller.selectionController.setSelectedElements(<THElement>[
      p1,
    ], setState: true);
    await peer.waitForMethod('selection/changed');
    File(file).writeAsStringSync(_text.replaceFirst('-id p2', '-id p2b'));
    await bridge.reloadDocument(file);

    final TH2FileEditController reloaded = locator.mpGeneralController
        .getTH2FileEditControllerIfExists(file)!;

    expect(identical(reloaded, controller), isFalse);
    expect(reloaded.th2File.mpIDByTHID('p2b'), isNotNull);
    expect(reloaded.canvasScale, 2.5);
    expect(reloaded.canvasCenterX, 3);
    expect(reloaded.canvasCenterY, 4);
    expect(reloadQuestions, isEmpty);
    expect(peer.withMethod('document/saved'), isEmpty);

    /// The reload cleared the selection, but the user did not.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(peer.withMethod('selection/changed'), hasLength(1));
  });

  test('document/reload of a dirty file asks first', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final String file = controller.th2File.filename;
    final THElement p2 = controller.th2File.elementByTHID('p2');

    controller.setActiveScrapByChildElement(p2);
    controller.execute(
      MPCommandFactory.removeElements(
        mpIDs: <int>[p2.mpID],
        th2File: controller.th2File,
      ),
    );
    await connect();

    reloadAnswer = false;
    await bridge.reloadDocument(file);

    expect(
      identical(
        locator.mpGeneralController.getTH2FileEditControllerIfExists(file),
        controller,
      ),
      isTrue,
    );
    expect(reloadQuestions, <String>['FakeIDE:file.th2']);

    reloadAnswer = true;
    await bridge.reloadDocument(file);

    final TH2FileEditController reloaded = locator.mpGeneralController
        .getTH2FileEditControllerIfExists(file)!;

    expect(identical(reloaded, controller), isFalse);
    expect(reloaded.hasUnsavedChanges, isFalse);
    expect(reloaded.th2File.mpIDByTHID('p2'), isNotNull);
    expect(
      (await peer.waitForMethod('document/dirty', after: 1))['params'],
      <String, Object?>{'file': file, 'dirty': false},
    );
  });

  test('a dirty file in another window shows its tab there first', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final TH2FileEditController other = await TH2TextModeTestAux.open(
      _text,
      name: 'other.th2',
    );
    final String file = controller.th2File.filename;
    final MPGeneralController general = locator.mpGeneralController;
    final MPWorkspaceWindowController window = general.addWorkspaceWindow();
    final THElement p2 = controller.th2File.elementByTHID('p2');

    general.moveFileTab(filename: file, targetWindow: window);
    general.addFileTab(other.th2File.filename);
    controller.setActiveScrapByChildElement(p2);
    controller.execute(
      MPCommandFactory.removeElements(
        mpIDs: <int>[p2.mpID],
        th2File: controller.th2File,
      ),
    );
    await connect();

    reloadAnswer = false;
    await bridge.reloadDocument(file);

    expect(reloadQuestions, <String>['FakeIDE:file.th2']);
    expect(general.activeWindow, same(window));
    expect(window.activeFilename, file);
    expect(general.mainWindow.activeFilename, other.th2File.filename);
    expect(controller.hasUnsavedChanges, isTrue);
  });

  testWidgets('the reload question is asked in the file\'s window', (
    WidgetTester tester,
  ) async {
    final MPGeneralController general = locator.mpGeneralController;
    final String file = p.join(Directory.systemTemp.path, 'asked.th2');

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: general.navigatorKeyForFile(file),
        home: const SizedBox.shrink(),
      ),
    );

    final Future<bool> loadAnswer = MPIDEBridgeReloadDialog.prompt(
      filename: file,
      peerName: 'FakeIDE',
    );

    await tester.pumpAndSettle();
    expect(find.byType(MPIDEBridgeReloadDialog), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey<String>('MPIDEBridgeReloadDialogLoadFromDisk')),
    );
    await tester.pumpAndSettle();
    expect(await loadAnswer, isTrue);

    final Future<bool> keepAnswer = MPIDEBridgeReloadDialog.prompt(
      filename: file,
      peerName: 'FakeIDE',
    );

    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(await keepAnswer, isFalse);
  });
}
