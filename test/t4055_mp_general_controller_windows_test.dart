// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _th2 =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

/// Detachable file tabs, phase 1, step 1
/// (`docs/plans/2026-12-09-detachable-tabs-phase1-per-window-tab-model.md`):
/// `MPGeneralController`'s rules across windows, with a second window
/// created directly in the model.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final MPGeneralController general = locator.mpGeneralController;

  late Directory tempDir;
  late MPWorkspaceWindowController main;
  late MPWorkspaceWindowController second;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    tempDir = TH2TextModeTestAux.tempDirectory();
    main = general.mainWindow;
    second = general.addWorkspaceWindow();
  });

  tearDown(() {
    locator.thProjectController.closeProject();
    general.reset();
  });

  String canonical(String path) =>
      THProjectPathResolver.canonicalize(p.absolute(path));

  String write(String name, String contents) {
    final String path = p.join(tempDir.path, name);

    File(path).writeAsStringSync(contents);

    return canonical(path);
  }

  /// A text file with a registered editor controller, not opened.
  String textFile(String name) {
    final String path = write(name, 'survey $name\nendsurvey\n');

    general.getTextEditorController(path);

    return path;
  }

  group('windows', () {
    test('the main window comes first and starts active', () {
      expect(main.windowID, mpMainWorkspaceWindowID);
      expect(main.isMainWindow, isTrue);
      expect(general.windows, <MPWorkspaceWindowController>[main, second]);
      expect(general.activeWindow, same(main));
      expect(second.isMainWindow, isFalse);
      expect(second.windowID, isNot(mpMainWorkspaceWindowID));
    });

    test('each new window gets a new ID', () {
      final MPWorkspaceWindowController third = general.addWorkspaceWindow();

      expect(third.windowID, isNot(second.windowID));
      expect(third.windowID, isNot(main.windowID));
    });

    test('reset leaves one empty main window, active', () {
      general.addFileTab(textFile('a.th'), window: second);
      general.addFileTab(textFile('b.th'), window: main);
      general.reset();

      expect(general.windows, <MPWorkspaceWindowController>[main]);
      expect(general.activeWindow, same(main));
      expect(main.openFileOrder, isEmpty);
      expect(general.allOpenFiles, isEmpty);
    });
  });

  group('addFileTab', () {
    test('opens in the active window, or in the given one', () {
      final String a = textFile('a.th');
      final String b = textFile('b.th');
      final String c = textFile('c.th');

      general.addFileTab(a);
      general.addFileTab(b, window: second);

      expect(main.openFileOrder, <String>[a]);
      expect(second.openFileOrder, <String>[b]);
      expect(general.activeWindow, same(second));

      general.addFileTab(c);

      expect(second.openFileOrder, <String>[b, c]);
      expect(second.activeFilename, c);
    });

    test('a file open in another window activates that tab and that '
        'window, and opens nothing', () {
      final String a = textFile('a.th');
      final String b = textFile('b.th');
      final String c = textFile('c.th');

      general.addFileTab(a);
      general.addFileTab(b);
      general.addFileTab(c, window: second);
      general.addFileTab(a, window: second);

      expect(main.openFileOrder, <String>[a, b]);
      expect(main.activeFilename, a);
      expect(second.openFileOrder, <String>[c]);
      expect(general.activeWindow, same(main));
    });

    test('asks the file\'s window, and only it, to focus its tab, also when '
        'the tab is already active', () {
      final String a = textFile('a.th');
      final String b = textFile('b.th');

      general.addFileTab(a);

      final int mainRequests = main.focusRequest;

      general.addFileTab(a);

      expect(main.focusRequest, mainRequests + 1);

      general.addFileTab(b, window: second);

      expect(second.focusRequest, 1);
      expect(main.focusRequest, mainRequests + 1);
    });
  });

  group('setActiveTab', () {
    test('acts on the given window and makes it active', () {
      final String a = textFile('a.th');
      final String b = textFile('b.th');
      final String c = textFile('c.th');

      general.addFileTab(a);
      general.addFileTab(b, window: second);
      general.addFileTab(c, window: second);
      general.setActiveTab(0, window: main);

      expect(general.activeWindow, same(main));

      general.setActiveTab(0, window: second);

      expect(second.activeFilename, b);
      expect(main.activeFilename, a);
      expect(general.activeWindow, same(second));
    });

    test('asks the window to focus its tab, also when the index doesn\'t '
        'change', () {
      final String a = textFile('a.th');

      general.addFileTab(a, window: second);

      final int requests = second.focusRequest;

      general.setActiveTab(0, window: second);

      expect(second.focusRequest, requests + 1);
    });
  });

  group('across windows', () {
    test('windowForFile, allOpenFiles and hasOpenTab', () {
      final String a = textFile('a.th');
      final String b = textFile('b.th');
      final String c = textFile('c.th');

      general.addFileTab(c, window: second);
      general.addFileTab(a, window: main);
      general.addFileTab(b, window: main);

      expect(general.windowForFile(a), same(main));
      expect(general.windowForFile(c), same(second));
      expect(general.windowForFile(textFile('z.th')), isNull);
      expect(general.allOpenFiles, <String>[a, b, c]);
      expect(general.hasOpenTab(c), isTrue);
      expect(general.hasOpenTab(textFile('y.th')), isFalse);
    });

    test('removeFileTab, renameFileController and closeProjectFileTabs '
        'find the file in either window', () {
      final String a = textFile('a.th');
      final String b = textFile('b.th');
      final String c = textFile('c.th');
      final String renamed = canonical(p.join(tempDir.path, 'renamed.th'));

      general.addFileTab(a, window: main);
      general.addFileTab(b, window: second);
      general.addFileTab(c, window: second);

      general.removeFileTab(filename: b);

      expect(second.openFileOrder, <String>[c]);

      general.renameFileController(oldFilename: c, newFilename: renamed);

      expect(second.openFileOrder, <String>[renamed]);

      general.closeProjectFileTabs(<String>[renamed, a]);

      expect(general.allOpenFiles, isEmpty);
    });

    test('disposeTablessTH2Controllers keeps a file whose tab is in another '
        'window', () async {
      final String path = write('a.th2', _th2);
      final TH2FileEditController controller = general.getTH2FileEditController(
        filename: path,
      );

      await controller.load();
      general.addFileTab(path, window: second);
      general.disposeTablessTH2Controllers(<String>[path]);

      expect(general.getTH2FileEditControllerIfExists(path), same(controller));
    });

    test('isActiveTabLooseFile answers for the given window', () {
      final String loose = write('loose.th2', _th2);
      final String text = textFile('a.th');

      general.getTH2FileEditController(filename: loose);
      general.addFileTab(loose, window: second);
      general.addFileTab(text, window: main);

      expect(general.isActiveTabLooseFile(second), isTrue);
      expect(general.isActiveTabLooseFile(main), isFalse);
    });

    test('unsavedFiles lists both windows\' files: project files first, then '
        'the main window\'s other tabs, then the second window\'s', () async {
      final String config = write(
        'thconfig',
        'encoding UTF-8\nsource cave.th\n',
      );
      final String cave = write('cave.th', 'survey cave\nendsurvey\n');
      final String outsideMain = textFile('main.th');
      final String outsideSecond = textFile('second.th');

      await locator.thProjectController.openProject(
        config,
        rootShape: THProjectShape.config,
      );

      general.addFileTab(outsideSecond, window: second);
      general.addFileTab(cave, window: second);
      general.addFileTab(outsideMain, window: main);

      for (final String path in <String>[outsideSecond, cave, outsideMain]) {
        general.getTextEditorController(path).isDirty = true;
      }

      expect(
        general.unsavedFiles().map((MPUnsavedFile file) => file.filename),
        <String>[cave, outsideMain, outsideSecond],
      );
    });
  });

  group('moveFileTab', () {
    test('the file leaves its window and is active in the target, at the '
        'end', () {
      final String a = textFile('a.th');
      final String b = textFile('b.th');
      final String c = textFile('c.th');

      general.addFileTab(a, window: main);
      general.addFileTab(b, window: main);
      general.addFileTab(c, window: second);
      general.setActiveTab(1, window: main);
      general.moveFileTab(filename: b, targetWindow: second);

      expect(main.openFileOrder, <String>[a]);
      expect(main.activeFilename, a);
      expect(second.openFileOrder, <String>[c, b]);
      expect(second.activeFilename, b);
      expect(general.activeWindow, same(second));
      expect(second.focusRequest, greaterThan(0));
    });

    test('at the given index', () {
      final String a = textFile('a.th');
      final String b = textFile('b.th');
      final String c = textFile('c.th');

      general.addFileTab(a, window: main);
      general.addFileTab(b, window: second);
      general.addFileTab(c, window: second);
      general.moveFileTab(filename: a, targetWindow: second, targetIndex: 1);

      expect(main.openFileOrder, isEmpty);
      expect(second.openFileOrder, <String>[b, a, c]);
      expect(second.activeFilename, a);
    });

    test('keeps the same controller, with its undo history', () async {
      final String path = write('a.th2', _th2);
      final TH2FileEditController controller = general.getTH2FileEditController(
        filename: path,
      );

      await controller.load();
      general.addFileTab(path, window: main);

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

      general.moveFileTab(filename: path, targetWindow: second);

      expect(general.getTH2FileEditControllerIfExists(path), same(controller));
      expect(controller.undoRedoController.hasUndo, isTrue);
      expect(second.openFileOrder, <String>[path]);
    });

    test('a file without a tab moves nothing', () {
      general.moveFileTab(filename: textFile('a.th'), targetWindow: second);

      expect(general.allOpenFiles, isEmpty);
    });
  });
}
