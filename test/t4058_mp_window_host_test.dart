// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';
import 'dart:io';
import 'dart:ui' show Rect, Size, VoidCallback;

import 'package:flutter/widgets.dart'
    show BuildContext, SizedBox, WidgetBuilder;
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// Records what the model asks of the host.
class _FakeWindowHost implements MPWindowHost {
  final List<MPWorkspaceWindowController> opened =
      <MPWorkspaceWindowController>[];
  final List<MPWorkspaceWindowController> destroyed =
      <MPWorkspaceWindowController>[];
  final List<MPWorkspaceWindowController> activated =
      <MPWorkspaceWindowController>[];

  @override
  bool get supportsMultipleWindows => true;

  @override
  Future<void> openWindow(
    MPWorkspaceWindowController window, {
    Size? size,
  }) async {
    opened.add(window);
  }

  @override
  void setTitle(MPWorkspaceWindowController window, String title) {}

  @override
  void toggleFullScreen(MPWorkspaceWindowController window) {}

  @override
  void activate(MPWorkspaceWindowController window) {
    activated.add(window);
  }

  @override
  void destroy(MPWorkspaceWindowController window) {
    destroyed.add(window);
  }

  @override
  bool get supportsDetachedPanels => false;

  @override
  MPPanelHandle openPanel({
    required MPWorkspaceWindowController owner,
    required String title,
    required Size size,
    Rect? anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  }) {
    throw UnimplementedError();
  }

  @override
  bool get supportsSubPanels => false;

  @override
  MPPanelHandle openSubPanel({
    required MPPanelHandle parent,
    required Rect anchorRect,
    required WidgetBuilder builder,
    required VoidCallback onClosed,
  }) {
    throw UnimplementedError();
  }
}

/// Detachable file tabs, phase 1, step 5
/// (`docs/plans/2026-12-09-detachable-tabs-phase1-per-window-tab-model.md`):
/// detaching tabs, closing windows and the navigator keys, with a fake host.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final MPGeneralController general = locator.mpGeneralController;
  final MPUnsavedChangesGuard guard = locator.mpUnsavedChangesGuard;
  final MPUnsavedChangesPrompt? originalPrompt = guard.prompt;
  final Future<void> Function() originalWaitForFrame = guard.waitForFrame;

  late Directory tempDir;
  late _FakeWindowHost host;
  late MPWorkspaceWindowController main;
  late Queue<MPUnsavedChangesDecision> answers;
  late List<String> askedAbout;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    tempDir = TH2TextModeTestAux.tempDirectory();
    host = _FakeWindowHost();
    locator.mpWindowHost = host;
    main = general.mainWindow;
    answers = Queue<MPUnsavedChangesDecision>();
    askedAbout = <String>[];
    guard.waitForFrame = () async {};
    guard.prompt = (MPUnsavedFile file, {required bool offerSaveAll}) async {
      askedAbout.add(file.filename);

      return answers.removeFirst();
    };
  });

  tearDown(() {
    locator.mpWindowHost = const MPSingleWindowHost();
    guard.prompt = originalPrompt;
    guard.waitForFrame = originalWaitForFrame;
    general.reset();
  });

  /// A text file with a registered editor controller, not opened.
  String textFile(String name, {bool dirty = false}) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(p.join(tempDir.path, name)),
    );

    File(path).writeAsStringSync('survey $name\nendsurvey\n');
    general.getTextEditorController(path).isDirty = dirty;

    return path;
  }

  group('detachFileTab', () {
    test('creates a window, moves the tab into it and opens it', () async {
      final String a = textFile('a.th');
      final String b = textFile('b.th');

      general.addFileTab(a);
      general.addFileTab(b);
      main.setSidebarWidth(main.sidebarWidth + 30);

      final MPWorkspaceWindowController? window = await general.detachFileTab(
        b,
      );

      expect(window, isNotNull);
      expect(general.windows, <MPWorkspaceWindowController>[main, window!]);
      expect(window.openFileOrder, <String>[b]);
      expect(main.openFileOrder, <String>[a]);
      expect(general.activeWindow, same(window));
      expect(window.sidebarWidth, main.sidebarWidth);
      expect(host.opened, <MPWorkspaceWindowController>[window]);
    });

    test('does nothing with a single window host, or for a file without a '
        'tab', () async {
      final String a = textFile('a.th');

      general.addFileTab(a);

      expect(await general.detachFileTab(textFile('z.th')), isNull);

      locator.mpWindowHost = const MPSingleWindowHost();

      expect(await general.detachFileTab(a), isNull);
      expect(general.windows, <MPWorkspaceWindowController>[main]);
      expect(main.openFileOrder, <String>[a]);
      expect(host.opened, isEmpty);
    });
  });

  group('panels (phase 3A, step 7B)', () {
    test('a single window host shows no panel', () {
      const MPSingleWindowHost single = MPSingleWindowHost();

      expect(single.supportsDetachedPanels, isFalse);
      expect(
        () => single.openPanel(
          owner: main,
          title: 'Panel',
          size: const Size(100, 100),
          builder: (BuildContext context) => const SizedBox(),
          onClosed: () {},
        ),
        throwsUnsupportedError,
      );
      expect(single.supportsSubPanels, isFalse);
    });
  });

  group('closeWorkspaceWindow', () {
    test('closes every tab of a window without unsaved files, then the '
        'window', () async {
      final MPWorkspaceWindowController second = general.addWorkspaceWindow();
      final String a = textFile('a.th');
      final String b = textFile('b.th');

      general.addFileTab(a, window: second);
      general.addFileTab(b, window: second);

      expect(await general.closeWorkspaceWindow(second), isTrue);
      expect(general.windows, <MPWorkspaceWindowController>[main]);
      expect(general.activeWindow, same(main));
      expect(general.allOpenFiles, isEmpty);
      expect(askedAbout, isEmpty);
      expect(host.destroyed, <MPWorkspaceWindowController>[second]);
    });

    test('Discard closes an unsaved file and goes on', () async {
      final MPWorkspaceWindowController second = general.addWorkspaceWindow();
      final String a = textFile('a.th', dirty: true);
      final String b = textFile('b.th', dirty: true);

      general.addFileTab(a, window: second);
      general.addFileTab(b, window: second);
      answers.addAll(<MPUnsavedChangesDecision>[
        MPUnsavedChangesDecision.discard,
        MPUnsavedChangesDecision.discard,
      ]);

      expect(await general.closeWorkspaceWindow(second), isTrue);
      expect(askedAbout, <String>[a, b]);
      expect(general.windows, <MPWorkspaceWindowController>[main]);
      expect(host.destroyed, <MPWorkspaceWindowController>[second]);
    });

    test('Cancel keeps the window and its remaining tabs', () async {
      final MPWorkspaceWindowController second = general.addWorkspaceWindow();
      final String a = textFile('a.th', dirty: true);
      final String b = textFile('b.th', dirty: true);
      final String c = textFile('c.th', dirty: true);

      general.addFileTab(a, window: second);
      general.addFileTab(b, window: second);
      general.addFileTab(c, window: second);
      answers.addAll(<MPUnsavedChangesDecision>[
        MPUnsavedChangesDecision.discard,
        MPUnsavedChangesDecision.cancel,
      ]);

      expect(await general.closeWorkspaceWindow(second), isFalse);
      expect(askedAbout, <String>[a, b]);
      expect(second.openFileOrder, <String>[b, c]);
      expect(general.windows, <MPWorkspaceWindowController>[main, second]);
      expect(host.destroyed, isEmpty);
    });

    test('the main window can\'t be closed this way', () async {
      final String a = textFile('a.th');

      general.addFileTab(a);

      expect(await general.closeWorkspaceWindow(main), isFalse);
      expect(main.openFileOrder, <String>[a]);
      expect(general.windows, <MPWorkspaceWindowController>[main]);
    });

    test('does nothing with a single window host', () async {
      final MPWorkspaceWindowController second = general.addWorkspaceWindow();
      final String a = textFile('a.th');

      general.addFileTab(a, window: second);
      locator.mpWindowHost = const MPSingleWindowHost();

      expect(await general.closeWorkspaceWindow(second), isFalse);
      expect(second.openFileOrder, <String>[a]);
    });
  });

  group('a window left without tabs', () {
    test('closes when its last tab closes; the main window stays', () {
      final MPWorkspaceWindowController second = general.addWorkspaceWindow();
      final String a = textFile('a.th');
      final String b = textFile('b.th');

      general.addFileTab(a, window: main);
      general.addFileTab(b, window: second);
      general.removeFileTab(filename: b);

      expect(general.windows, <MPWorkspaceWindowController>[main]);
      expect(general.activeWindow, same(main));
      expect(host.destroyed, <MPWorkspaceWindowController>[second]);

      general.removeFileTab(filename: a);

      expect(general.windows, <MPWorkspaceWindowController>[main]);
      expect(host.destroyed, <MPWorkspaceWindowController>[second]);
    });

    test('closes when its last tab moves back to the main window', () {
      final MPWorkspaceWindowController second = general.addWorkspaceWindow();
      final String a = textFile('a.th');
      final String b = textFile('b.th');

      general.addFileTab(a, window: main);
      general.addFileTab(b, window: second);
      general.moveFileTab(filename: b, targetWindow: main);

      expect(main.openFileOrder, <String>[a, b]);
      expect(main.activeFilename, b);
      expect(general.windows, <MPWorkspaceWindowController>[main]);
      expect(general.activeWindow, same(main));
      expect(host.destroyed, <MPWorkspaceWindowController>[second]);
    });

    test('is removed from the model, but not destroyed, with a single '
        'window host', () {
      locator.mpWindowHost = const MPSingleWindowHost();

      final MPWorkspaceWindowController second = general.addWorkspaceWindow();
      final String b = textFile('b.th');

      general.addFileTab(b, window: second);
      general.removeFileTab(filename: b);

      expect(general.windows, <MPWorkspaceWindowController>[main]);
    });
  });

  test('navigatorKeyForFile gives the key of the file\'s window, and the '
      'active window\'s for a file without a tab', () {
    final MPWorkspaceWindowController second = general.addWorkspaceWindow();
    final String a = textFile('a.th');
    final String b = textFile('b.th');

    general.addFileTab(a, window: main);
    general.addFileTab(b, window: second);

    expect(general.navigatorKeyForFile(a), same(main.navigatorKey));
    expect(general.navigatorKeyForFile(b), same(second.navigatorKey));
    expect(
      general.navigatorKeyForFile(textFile('z.th')),
      same(second.navigatorKey),
    );
    expect(second.navigatorKey, isNot(same(main.navigatorKey)));
  });

  group('activating the file\'s window (phase 3A, step 4)', () {
    test('addFileTab of a file open in another window activates that '
        'window', () {
      final MPWorkspaceWindowController second = general.addWorkspaceWindow();
      final String a = textFile('a.th');
      final String b = textFile('b.th');

      general.addFileTab(a, window: main);
      general.addFileTab(b, window: second);
      general.setActiveWindow(main);
      host.activated.clear();

      general.addFileTab(b);

      expect(host.activated, <MPWorkspaceWindowController>[second]);
      expect(general.activeWindow, same(second));
    });

    test('nothing is activated when the file\'s window is already the '
        'active one', () {
      final String a = textFile('a.th');
      final String b = textFile('b.th');

      general.addFileTab(a);
      general.addFileTab(b);
      general.setActiveTab(0);

      expect(host.activated, isEmpty);
    });

    test('the unsaved changes question activates the file\'s window, also '
        'when it already is the active one', () async {
      final MPWorkspaceWindowController second = general.addWorkspaceWindow();
      final String b = textFile('b.th', dirty: true);

      general.addFileTab(b, window: second);
      general.setActiveWindow(second);
      host.activated.clear();
      guard.prompt = (MPUnsavedFile file, {required bool offerSaveAll}) async {
        expect(host.activated, <MPWorkspaceWindowController>[second]);

        return MPUnsavedChangesDecision.cancel;
      };

      expect(await guard.confirmDiscardAll(), isFalse);
      expect(host.activated, <MPWorkspaceWindowController>[second]);
    });

    test('setActiveTab in another window activates it', () {
      final MPWorkspaceWindowController second = general.addWorkspaceWindow();

      general.addFileTab(textFile('a.th'), window: main);
      general.addFileTab(textFile('b.th'), window: second);
      general.setActiveWindow(main);
      host.activated.clear();

      general.setActiveTab(0, window: second);

      expect(host.activated, <MPWorkspaceWindowController>[second]);
    });
  });
}
