// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

// Flutter's multi-window API is experimental: see
// `docs/plans/2026-12-07-detachable-tabs.md`, section 3.2.
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: implementation_imports

import 'dart:collection';
import 'dart:io';
import 'dart:ui' show ViewFocusDirection, ViewFocusEvent, ViewFocusState;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/src/widgets/_window.dart';
import 'package:flutter/src/widgets/_window_positioner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/multi_window/mp_flutter_window_host.dart';
import 'package:mapiah/src/multi_window/mp_macos_panel_placer.dart';
import 'package:mapiah/src/multi_window/mp_gtk_window_closer.dart';
import 'package:mapiah/src/multi_window/mp_win32_panel_frame.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'auxiliary/mp_fake_window_controller.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// A panel's frame that records its moves.
class _FakePanelFrame implements MPPanelFrame {
  final List<String> moves = <String>[];

  @override
  void startMove() => moves.add('start');

  @override
  void move() => moves.add('move');
}

/// Records where the panels' windows are put on macOS.
class _FakePanelPlacer implements MPPanelPlacer {
  final List<String> calls = <String>[];
  BaseWindowController? panel;
  BaseWindowController? parent;

  @override
  void placePanel({
    required BaseWindowController panel,
    required BaseWindowController parent,
    required Offset topLeft,
  }) {
    calls.add('place $topLeft');
    this.panel = panel;
    this.parent = parent;
  }

  @override
  void hideSubPanel(BaseWindowController panel) {
    calls.add('hide');
    this.panel = panel;
  }

  @override
  void fitSubPanel({
    required BaseWindowController panel,
    required BaseWindowController parent,
    required Offset anchor,
    required Size size,
  }) {
    calls.add('fit $anchor $size');
    this.panel = panel;
    this.parent = parent;
  }
}

/// Runs the test as Linux, where panels are dialog windows and sub-panels are
/// popups: on Windows both are satellite windows.
void _runWithDialogPanels() {
  debugDefaultTargetPlatformOverride = TargetPlatform.linux;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}

/// Detachable file tabs, phase 3A, step 2
/// (`docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`):
/// the Multiwindow build's host opens and closes secondary windows, here
/// with fake native windows.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  const Size mainSize = Size(1000, 700);

  final MPLocator locator = MPLocator();
  final MPGeneralController general = locator.mpGeneralController;
  final MPUnsavedChangesGuard guard = locator.mpUnsavedChangesGuard;
  final MPUnsavedChangesPrompt? originalPrompt = guard.prompt;
  final Future<void> Function() originalWaitForFrame = guard.waitForFrame;

  late Directory tempDir;
  late List<MPFakeWindowController> created;
  late List<MPFakeDialogWindowController> dialogs;
  late List<MPFakeSatelliteWindowController> satellites;
  late List<MPFakePopupWindowController> popups;
  late MPFlutterWindowHost host;

  /// The windows given a parent on Linux, with it.
  late List<(BaseWindowController, BaseWindowController)> gtkParents;

  /// Each time a popup was shown (true) or hidden (false).
  late List<bool> popupVisibility;
  late MPFakeWindowController mainController;
  late MPWorkspaceWindowController main;
  late Queue<MPUnsavedChangesDecision> answers;
  late int notifications;

  /// The windows asked to lose their title bar, and what each gets.
  final List<BaseWindowController> framed = <BaseWindowController>[];
  _FakePanelFrame? frame;
  late _FakePanelPlacer placer;

  /// The windows closed by Mapiah, through the host's window closer.
  final List<BaseWindowController> closed = <BaseWindowController>[];

  setUp(() async {
    framed.clear();
    closed.clear();
    frame = null;
    await TH2TextModeTestAux.setUp();
    locator.appLocalizations = AppLocalizationsEn();
    tempDir = TH2TextModeTestAux.tempDirectory();
    created = <MPFakeWindowController>[];
    dialogs = <MPFakeDialogWindowController>[];
    satellites = <MPFakeSatelliteWindowController>[];
    popups = <MPFakePopupWindowController>[];
    placer = _FakePanelPlacer();
    gtkParents = <(BaseWindowController, BaseWindowController)>[];
    popupVisibility = <bool>[];
    host = MPFlutterWindowHost(
      macOSPlacer: placer,
      destroyWindow: (BaseWindowController controller) {
        closed.add(controller);
        MPGtkWindowCloser.destroy(controller);
      },
      setPopupVisible: (
        PopupWindowController popup, {
        required bool isVisible,
      }) => popupVisibility.add(isVisible),
      setGtkParent: ({
        required BaseWindowController panel,
        required BaseWindowController parent,
      }) => gtkParents.add((panel, parent)),
      takeTitleBarOff: (BaseWindowController controller) {
        framed.add(controller);

        return frame;
      },
      createPopup:
          ({
            required BaseWindowController parent,
            required Rect anchorRect,
            required WindowPositioner positioner,
            required BoxConstraints constraints,
            required PopupWindowControllerDelegate delegate,
          }) {
            final MPFakePopupWindowController controller =
                MPFakePopupWindowController(
                  parent: parent,
                  anchorRect: anchorRect,
                  positioner: positioner,
                  constraints: constraints,
                  delegate: delegate,
                );

            popups.add(controller);

            return controller;
          },
      createDialog:
          ({
            required Size size,
            String? title,
            required DialogWindowControllerDelegate delegate,
          }) {
            final MPFakeDialogWindowController controller =
                MPFakeDialogWindowController(
                  size: size,
                  title: title,
                  delegate: delegate,
                );

            dialogs.add(controller);

            return controller;
          },
      createSatellite:
          ({
            required BaseWindowController parent,
            required WindowPositioner initialPositioner,
            Rect? initialAnchorRect,
            required Size? size,
            String? title,
            required SatelliteWindowControllerDelegate delegate,
          }) {
            final MPFakeSatelliteWindowController controller =
                MPFakeSatelliteWindowController(
                  parent: parent,
                  initialPositioner: initialPositioner,
                  initialAnchorRect: initialAnchorRect,
                  size: size,
                  title: title,
                  delegate: delegate,
                );

            satellites.add(controller);

            return controller;
          },
      createController:
          ({
            required Size size,
            String? title,
            required WindowControllerDelegate delegate,
          }) {
            final MPFakeWindowController controller = MPFakeWindowController(
              size: size,
              title: title,
              delegate: delegate,
            );

            created.add(controller);

            return controller;
          },
    );
    notifications = 0;
    host.addListener(() => notifications++);
    locator.mpWindowHost = host;
    main = general.mainWindow;
    mainController = MPFakeWindowController(size: mainSize);
    host.addMainWindow(main, mainController);
    answers = Queue<MPUnsavedChangesDecision>();
    guard.waitForFrame = () async {};
    guard.prompt = (MPUnsavedFile file, {required bool offerSaveAll}) async =>
        answers.removeFirst();
  });

  tearDown(() {
    /// The main window outlives the test, also for the next test files, and
    /// this controller still tells it whether it is active.
    mainController.simulateActivation(true);
    host.dispose();
    locator.mpWindowHost = const MPSingleWindowHost();
    guard.prompt = originalPrompt;
    guard.waitForFrame = originalWaitForFrame;
    general.reset();
  });

  /// A text file with a registered editor controller, opened in the main
  /// window.
  String openTextFile(String name, {bool dirty = false}) {
    final String path = THProjectPathResolver.canonicalize(
      p.absolute(p.join(tempDir.path, name)),
    );

    File(path).writeAsStringSync('survey $name\nendsurvey\n');
    general.getTextEditorController(path).isDirty = dirty;
    general.addFileTab(path);

    return path;
  }

  MPFlutterWindow? shownWindow(MPWorkspaceWindowController window) {
    for (final MPFlutterWindow shown in host.windows) {
      if (shown.window == window) {
        return shown;
      }
    }

    return null;
  }

  test('shows more than one window', () {
    expect(host.supportsMultipleWindows, isTrue);
  });

  group('openWindow', () {
    test('detaching a tab opens a native window the size of the source '
        'window, with the Multiwindow title', () async {
      openTextFile('a.th');

      final String b = openTextFile('b.th');
      final int notificationsBefore = notifications;
      final MPWorkspaceWindowController? window = await general.detachFileTab(
        b,
      );

      expect(window, isNotNull);
      expect(created, hasLength(1));
      expect(created.single.contentSize, mainSize);
      expect(created.single.title, 'Mapiah Multiwindow (experimental)');
      expect(shownWindow(window!)?.controller, same(created.single));
      expect(
        host.windows.map((MPFlutterWindow shown) => shown.window),
        <MPWorkspaceWindowController>[main, window],
      );
      expect(notifications, greaterThan(notificationsBefore));
    });

    test('a given size wins', () async {
      final MPWorkspaceWindowController window = general.addWorkspaceWindow();

      await host.openWindow(window, size: const Size(640, 480));

      expect(created.single.contentSize, const Size(640, 480));
    });

    test('with no source window shown, the default size', () async {
      final MPFlutterWindowHost bareHost = MPFlutterWindowHost(
        createController:
            ({
              required Size size,
              String? title,
              required WindowControllerDelegate delegate,
            }) {
              final MPFakeWindowController controller = MPFakeWindowController(
                size: size,
                title: title,
                delegate: delegate,
              );

              created.add(controller);

              return controller;
            },
      );

      await bareHost.openWindow(general.addWorkspaceWindow());

      expect(created.single.contentSize, mpMultiWindowMainWindowSize);
    });
  });

  group('closing a secondary window', () {
    test(
      'without unsaved files closes its tabs and the native window',
      () async {
        final String a = openTextFile('a.th');
        final MPWorkspaceWindowController window = (await general.detachFileTab(
          a,
        ))!;
        final MPFakeWindowController controller = created.single;

        controller.delegate!.onWindowCloseRequested(controller);
        await pumpEventQueue();

        expect(general.windows, <MPWorkspaceWindowController>[main]);
        expect(general.allOpenFiles, isEmpty);
        expect(controller.isDestroyed, isTrue);
        expect(shownWindow(window), isNull);
        expect(shownWindow(main)?.controller, same(mainController));
        expect(mainController.isDestroyed, isFalse);
      },
    );

    test('Cancel keeps the window and its tab', () async {
      final String a = openTextFile('a.th', dirty: true);
      final MPWorkspaceWindowController window = (await general.detachFileTab(
        a,
      ))!;
      final MPFakeWindowController controller = created.single;

      answers.add(MPUnsavedChangesDecision.cancel);
      controller.delegate!.onWindowCloseRequested(controller);
      await pumpEventQueue();

      expect(general.windows, <MPWorkspaceWindowController>[main, window]);
      expect(window.openFileOrder, <String>[a]);
      expect(controller.isDestroyed, isFalse);
      expect(shownWindow(window)?.controller, same(controller));
    });

    test('moving its last tab back closes the native window', () async {
      final String a = openTextFile('a.th');
      final MPWorkspaceWindowController window = (await general.detachFileTab(
        a,
      ))!;

      general.moveFileTab(filename: a, targetWindow: main);

      expect(created.single.isDestroyed, isTrue);
      expect(shownWindow(window), isNull);
      expect(main.openFileOrder, <String>[a]);
    });

    test('a native window destroyed by the system is forgotten once', () async {
      final String a = openTextFile('a.th');
      final MPWorkspaceWindowController window = (await general.detachFileTab(
        a,
      ))!;
      final MPFakeWindowController controller = created.single;

      controller.destroy();

      expect(shownWindow(window), isNull);

      /// The model closing the window later doesn't destroy it again.
      general.moveFileTab(filename: a, targetWindow: main);

      expect(controller.destroyCount, 1);
    });
  });

  group('activation', () {
    test('a panel the system activates makes its owner the active window', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final MPWorkspaceWindowController window = general.addWorkspaceWindow();

      host.openPanel(
        owner: main,
        title: 'Test',
        size: const Size(200, 100),
        builder: (_) => const SizedBox(),
        onClosed: () {},
      );
      general.setActiveWindow(window);
      dialogs.single.simulateActivation(true);

      expect(general.activeWindow, same(main));

      /// Only when it is activated, not at its later changes.
      general.setActiveWindow(window);
      dialogs.single.simulateActivation(true);

      expect(general.activeWindow, same(window));
    });

    test('a window the system activates becomes the active window, with its '
        'tab focused', () async {
      final String a = openTextFile('a.th');
      final MPWorkspaceWindowController window = (await general.detachFileTab(
        a,
      ))!;
      final MPFakeWindowController controller = created.single;

      general.setActiveWindow(main);

      final int focusRequestBefore = window.focusRequest;

      controller.simulateActivation(true);

      expect(general.activeWindow, same(window));
      expect(window.focusRequest, focusRequestBefore + 1);

      /// Deactivating changes nothing; the main window activated takes over.
      expect(window.isActivatedBySystem.value, isTrue);

      controller.simulateActivation(false);

      expect(general.activeWindow, same(window));
      expect(window.isActivatedBySystem.value, isFalse);

      mainController.simulateActivation(true);

      expect(general.activeWindow, same(main));
    });

    test(
      'on macOS the focus of the views tells which window is active',
      () async {
        final String a = openTextFile('a.th');
        final MPWorkspaceWindowController window = (await general.detachFileTab(
          a,
        ))!;
        final MPFakeWindowController controller = created.single;

        void changeFocus() => WidgetsBinding.instance.handleViewFocusChanged(
          const ViewFocusEvent(
            viewId: 1,
            state: ViewFocusState.focused,
            direction: ViewFocusDirection.undefined,
          ),
        );

        mainController.simulateActivation(false, isReported: false);
        controller.simulateActivation(true, isReported: false);
        changeFocus();

        expect(general.activeWindow, same(window));

        controller.simulateActivation(false, isReported: false);
        mainController.simulateActivation(true, isReported: false);
        changeFocus();

        expect(general.activeWindow, same(main));
        expect(window.isActivatedBySystem.value, isFalse);
      },
    );

    test('a forgotten window no longer reacts', () async {
      final String a = openTextFile('a.th');

      await general.detachFileTab(a);

      final MPFakeWindowController controller = created.single;

      general.moveFileTab(filename: a, targetWindow: main);
      controller.simulateActivation(true);

      expect(general.activeWindow, same(main));
    });

    testWidgets('the main window being destroyed is no activation', (
      WidgetTester tester,
    ) async {
      mainController.destroy();

      /// A listener that throws is reported here by `notifyListeners`.
      expect(tester.takeException(), isNull);
      expect(general.activeWindow, same(main));
    });

    test('activate brings the native window up', () async {
      final String a = openTextFile('a.th');
      final MPWorkspaceWindowController window = (await general.detachFileTab(
        a,
      ))!;

      host.activate(window);

      expect(created.single.calls, contains('activate'));
    });
  });

  group('titles', () {
    test('follow each window\'s active file, once the main window\'s page '
        'sets its title', () async {
      host.updateTitle(main);
      await pumpEventQueue();

      expect(
        mainController.title,
        'Main window — Mapiah Multiwindow (experimental)',
      );

      final String a = openTextFile('a.th');
      final String b = openTextFile('b.th');

      expect(
        mainController.title,
        'b.th — Main window — Mapiah Multiwindow (experimental)',
      );

      final MPWorkspaceWindowController window = (await general.detachFileTab(
        b,
      ))!;

      expect(created.single.title, 'b.th — Mapiah Multiwindow (experimental)');
      expect(
        mainController.title,
        'a.th — Main window — Mapiah Multiwindow (experimental)',
      );

      general.removeFileTab(filename: a);

      expect(
        mainController.title,
        'Main window — Mapiah Multiwindow (experimental)',
      );
      expect(window.activeFilename, b);
    });

    testWidgets('set from a build, they reach the native window after it', (
      WidgetTester tester,
    ) async {
      /// As `Window` does, over the main window page, which sets the title
      /// from its build.
      await tester.pumpWidget(
        ListenableBuilder(
          listenable: mainController,
          builder: (BuildContext context, Widget? child) => Builder(
            builder: (BuildContext context) {
              host.updateTitle(main);

              return const SizedBox();
            },
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        mainController.title,
        'Main window — Mapiah Multiwindow (experimental)',
      );
    });

    testWidgets('a window destroyed before its title is set keeps quiet', (
      WidgetTester tester,
    ) async {
      host.updateTitle(main);
      mainController.destroy();
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });

  group('panel windows (phase 3A, steps 7A and 7B)', () {
    const Size panelSize = Size(320, 240);

    Widget panelContent(BuildContext context) => const SizedBox();

    test('satellite panels only on Windows', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      expect(host.supportsSatellitePanels, isTrue);

      for (final TargetPlatform platform in <TargetPlatform>[
        TargetPlatform.linux,
        TargetPlatform.macOS,
      ]) {
        debugDefaultTargetPlatformOverride = platform;

        expect(host.supportsSatellitePanels, isFalse, reason: '$platform');
      }
    });

    test('a dialog panel is a modeless dialog window', () {
      _runWithDialogPanels();

      final int notificationsBefore = notifications;
      final MPFlutterPanel panel = host.openPanel(
        owner: main,
        title: 'Test',
        size: panelSize,
        builder: panelContent,
        onClosed: () {},
      ) as MPFlutterPanel;

      expect(dialogs, hasLength(1));
      expect(dialogs.single.parent, isNull);
      expect(dialogs.single.size, panelSize);
      expect(dialogs.single.title, 'Test');
      expect(panel.controller, same(dialogs.single));
      expect(panel.owner, main);
      expect(host.panels, <MPFlutterPanel>[panel]);
      expect(notifications, notificationsBefore + 1);
    });

    test('a satellite panel is a child of its owner window', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      host.openPanel(
        owner: main,
        title: 'Test',
        size: panelSize,
        builder: panelContent,
        onClosed: () {},
      );

      expect(satellites, hasLength(1));
      expect(satellites.single.parent, same(mainController));
      expect(host.panels, hasLength(1));
    });

    test('closing a panel destroys its window and forgets it', () {
      _runWithDialogPanels();

      final MPFlutterPanel panel = host.openPanel(
        owner: main,
        title: 'Test',
        size: panelSize,
        builder: panelContent,
        onClosed: () {},
      ) as MPFlutterPanel;

      host.closePanel(panel);

      expect(dialogs.single.isDestroyed, isTrue);
      expect(host.panels, isEmpty);
    });

    test('closePanelShownIn closes the panel of that window', () {
      _runWithDialogPanels();

      host.openPanel(
        owner: main,
        title: 'Test',
        size: panelSize,
        builder: panelContent,
        onClosed: () {},
      );

      host.closePanelShownIn(dialogs.single);

      expect(dialogs.single.isDestroyed, isTrue);
      expect(host.panels, isEmpty);
    });

    test('a panel destroyed by the system is forgotten', () {
      _runWithDialogPanels();

      host.openPanel(
        owner: main,
        title: 'Test',
        size: panelSize,
        builder: panelContent,
        onClosed: () {},
      );

      dialogs.single.destroy();

      expect(host.panels, isEmpty);
    });

    test('closing its owner window closes the panel first', () async {
      _runWithDialogPanels();

      openTextFile('a.th');

      final String b = openTextFile('b.th');

      await general.detachFileTab(b);

      final MPWorkspaceWindowController second = general.windows.last;

      host.openPanel(
        owner: second,
        title: 'Test',
        size: panelSize,
        builder: panelContent,
        onClosed: () {},
      );
      host.openPanel(
        owner: main,
        title: 'Main',
        size: panelSize,
        builder: panelContent,
        onClosed: () {},
      );

      host.destroy(second);

      expect(dialogs.first.isDestroyed, isTrue);
      expect(dialogs.last.isDestroyed, isFalse);
      expect(host.panels.single.owner, main);
    });
  });

  group('panels (phase 3A, step 7B)', () {
    const Size panelSize = Size(320, 240);
    const Rect anchor = Rect.fromLTWH(100, 50, 20, 10);

    Widget panelContent(BuildContext context) => const SizedBox();

    test('the host shows panels', () {
      expect(host.supportsDetachedPanels, isTrue);
    });

    test('a panel is a modeless dialog window off Windows', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      host.openPanel(
        owner: main,
        title: 'Options',
        size: panelSize,
        anchorRect: anchor,
        builder: panelContent,
        onClosed: () {},
      );

      expect(dialogs, hasLength(1));
      expect(dialogs.single.parent, isNull);
      expect(dialogs.single.title, 'Options');
      expect(dialogs.single.size, panelSize);
      expect(satellites, isEmpty);
      expect(host.panels.single.kind, MPPanelKind.dialog);
    });

    test('a panel is a satellite window on Windows, at its anchor', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      host.openPanel(
        owner: main,
        title: 'Options',
        size: panelSize,
        anchorRect: anchor,
        builder: panelContent,
        onClosed: () {},
      );

      expect(satellites, hasLength(1));
      expect(satellites.single.parent, same(mainController));
      expect(satellites.single.initialAnchorRect, anchor);
      expect(dialogs, isEmpty);
    });

    test('on macOS it is put at its anchor in its owner window', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      host.openPanel(
        owner: main,
        title: 'Options',
        size: panelSize,
        anchorRect: anchor,
        builder: panelContent,
        onClosed: () {},
      );

      expect(placer.calls, <String>['place ${anchor.topLeft}']);
      expect(placer.panel, same(dialogs.single));
      expect(placer.parent, same(mainController));
    });

    test('on Linux its window belongs to its owner\'s, and nothing is placed; '
        'elsewhere it isn\'t told so', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      host.openPanel(
        owner: main,
        title: 'Options',
        size: panelSize,
        anchorRect: anchor,
        builder: panelContent,
        onClosed: () {},
      );

      expect(placer.calls, isEmpty);
      expect(gtkParents, <(BaseWindowController, BaseWindowController)>[
        (host.panels.single.controller, mainController),
      ]);

      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      host.openPanel(
        owner: main,
        title: 'Options',
        size: panelSize,
        anchorRect: anchor,
        builder: panelContent,
        onClosed: () {},
      );

      expect(gtkParents, hasLength(1));
    });

    test('closing it through its handle calls no onClosed', () {
      _runWithDialogPanels();

      int closedCount = 0;
      final MPPanelHandle handle = host.openPanel(
        owner: main,
        title: 'Options',
        size: panelSize,
        builder: panelContent,
        onClosed: () => closedCount++,
      );

      handle.close();
      handle.close();

      expect(dialogs.single.isDestroyed, isTrue);
      expect(host.panels, isEmpty);
      expect(closedCount, 0);
    });

    test('a panel closed by the system or its owner calls onClosed once', () {
      _runWithDialogPanels();

      int systemClosed = 0;
      int ownerClosed = 0;

      host.openPanel(
        owner: main,
        title: 'A',
        size: panelSize,
        builder: panelContent,
        onClosed: () => systemClosed++,
      );
      host.openPanel(
        owner: main,
        title: 'B',
        size: panelSize,
        builder: panelContent,
        onClosed: () => ownerClosed++,
      );

      dialogs.first.destroy();

      expect(systemClosed, 1);

      host.closePanelShownIn(dialogs.last);

      expect(ownerClosed, 1);
      expect(host.panels, isEmpty);
    });
  });

  group('sub-panels (phase 3A, step 7C2)', () {
    const Size panelSize = Size(320, 240);
    const Rect rowAnchor = Rect.fromLTWH(300, 80, 0, 0);

    Widget panelContent(BuildContext context) => const SizedBox();

    MPPanelHandle openParent() => host.openPanel(
      owner: main,
      title: 'Options',
      size: panelSize,
      builder: panelContent,
      onClosed: () {},
    );

    test('the host shows sub-panels', () {
      expect(host.supportsSubPanels, isTrue);
    });

    /// Flutter's popups never take the keyboard on macOS.
    test('a sub-panel is a dialog window on macOS, shown at the row once its '
        'content is measured', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      openParent();
      host.openSubPanel(
        parent: host.panels.single,
        anchorRect: rowAnchor,
        builder: panelContent,
        onClosed: () {},
      );

      expect(popups, isEmpty);
      expect(dialogs, hasLength(2));
      expect(host.panels.last.kind, MPPanelKind.dialog);
      expect(host.panels.last.isContentSized, isTrue);
      expect(host.panels.first.onContentSize, isNull);
      expect(placer.calls, <String>['hide']);

      const Size contentSize = Size(200, 120);
      final MPFlutterPanel subPanel = host.panels.last;

      subPanel.onContentSize!(contentSize);

      expect(placer.calls.last, 'fit ${rowAnchor.center} $contentSize');
      expect(placer.panel, same(dialogs.last));
      expect(placer.parent, same(dialogs.first));

      subPanel.close();
      subPanel.onContentSize!(contentSize);
      expect(placer.calls, hasLength(2), reason: 'its window is gone');
    });

    test('a sub-panel is a popup of its panel on Linux, at the row', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      openParent();
      host.openSubPanel(
        parent: host.panels.single,
        anchorRect: rowAnchor,
        builder: panelContent,
        onClosed: () {},
      );

      expect(popups, hasLength(1));
      expect(popups.single.parent, same(dialogs.single));
      expect(popups.single.anchorRect, rowAnchor);
      expect(
        popups.single.positioner.parentAnchor,
        WindowPositionerAnchor.center,
      );
      expect(popups.single.positioner.childAnchor, WindowPositionerAnchor.left);
      expect(popups.single.constraints.hasBoundedHeight, isTrue);
      expect(host.panels.last.kind, MPPanelKind.popup);
      expect(host.panels.last.owner, main);
    });

    testWidgets('a popup hides, without closing, while no window of its group '
        'is active, and comes back with one', (WidgetTester tester) async {
      openParent();
      host.openSubPanel(
        parent: host.panels.single,
        anchorRect: rowAnchor,
        builder: panelContent,
        onClosed: () => fail('it must not close'),
      );
      dialogs.single.simulateActivation(true);

      /// From the panel to its Mapiah window: none is active for a moment.
      dialogs.single.simulateActivation(false);
      mainController.simulateActivation(true);
      await tester.pump(mpPopupHideDelay * 2);

      expect(popupVisibility, isEmpty);

      /// To another program, and back.
      mainController.simulateActivation(false);

      expect(popupVisibility, isEmpty);

      await tester.pump(mpPopupHideDelay * 2);

      expect(popupVisibility, <bool>[false]);
      expect(popups.single.isDestroyed, isFalse);

      dialogs.single.simulateActivation(true);

      expect(popupVisibility, <bool>[false, true]);

      dialogs.single.simulateActivation(true);

      expect(popupVisibility, <bool>[false, true]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    test('panels and sub-panels lose the title bar; the content moves a '
        'panel, unless the system refuses, but never a sub-panel', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      openParent();

      expect(framed, <BaseWindowController>[satellites.single]);
      expect(host.panels.single.isMovedByContent, isFalse, reason: 'refused');
      host.panels.single.close();

      final _FakePanelFrame panelFrame = frame = _FakePanelFrame();

      openParent();

      final MPFlutterPanel panel = host.panels.single;

      expect(panel.isMovedByContent, isTrue);
      panel
        ..startMove()
        ..move();
      expect(panelFrame.moves, <String>['start', 'move']);

      final _FakePanelFrame subPanelFrame = frame = _FakePanelFrame();

      host.openSubPanel(
        parent: host.panels.single,
        anchorRect: rowAnchor,
        builder: panelContent,
        onClosed: () {},
      );

      final MPFlutterPanel subPanel = host.panels.last;

      expect(framed, satellites);
      expect(subPanel.isMovedByContent, isFalse);

      subPanel
        ..startMove()
        ..move();
      expect(subPanelFrame.moves, isEmpty, reason: 'attached to its panel');

      panel
        ..close()
        ..move();
      expect(panelFrame.moves, hasLength(2), reason: 'its window is gone');
    });

    test('a panel is closed through the window closer, which keeps Flutter '
        'from crashing on Linux when a key closed it', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      openParent();
      host.panels.single.close();

      expect(closed, <BaseWindowController>[dialogs.single]);
      expect(dialogs.single.isDestroyed, isTrue);

      openParent();
      dialogs.last.delegate!.onWindowCloseRequested(dialogs.last);

      expect(closed, dialogs);
      expect(dialogs.last.isDestroyed, isTrue);
    });

    for (final TargetPlatform platform in <TargetPlatform>[
      TargetPlatform.linux,
      TargetPlatform.macOS,
    ]) {
      test('on ${platform.name}, a panel loses the title bar and its content '
          'moves it; its sub-panel is not moved', () {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        final _FakePanelFrame panelFrame = frame = _FakePanelFrame();

        openParent();
        host.openSubPanel(
          parent: host.panels.single,
          anchorRect: rowAnchor,
          builder: panelContent,
          onClosed: () {},
        );

        expect(framed, <BaseWindowController>[dialogs.first]);
        expect(host.panels.first.isMovedByContent, isTrue);
        expect(host.panels.last.isMovedByContent, isFalse);

        host.panels.first
          ..startMove()
          ..move();

        expect(panelFrame.moves, <String>['start', 'move']);
      });
    }

    test('a sub-panel is a satellite of its panel on Windows, at the row', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      openParent();
      host.openSubPanel(
        parent: host.panels.single,
        anchorRect: rowAnchor,
        builder: panelContent,
        onClosed: () {},
      );

      expect(satellites, hasLength(2));
      expect(satellites.last.parent, same(satellites.first));
      expect(satellites.last.initialAnchorRect, rowAnchor);
      expect(satellites.last.size, isNull, reason: 'fits its content');
      expect(host.panels.last.isContentSized, isTrue);
      expect(host.panels.first.isContentSized, isFalse);
      expect(
        satellites.last.initialPositioner.constraintAdjustment.slideY,
        isTrue,
        reason: 'kept on the screen',
      );
      expect(
        satellites.first.initialPositioner.constraintAdjustment.slideY,
        isTrue,
        reason: 'kept on the screen',
      );
      expect(
        satellites.last.initialPositioner.childAnchor,
        WindowPositionerAnchor.left,
      );
      expect(popups, isEmpty);
    });

    test('closing its panel closes the sub-panel first, calling its '
        'onClosed', () {
      _runWithDialogPanels();

      final List<String> closed = <String>[];
      final MPPanelHandle parent = host.openPanel(
        owner: main,
        title: 'Options',
        size: panelSize,
        builder: panelContent,
        onClosed: () => closed.add('panel'),
      );

      host.openSubPanel(
        parent: parent,
        anchorRect: rowAnchor,
        builder: panelContent,
        onClosed: () => closed.add('sub-panel'),
      );
      dialogs.single.destroy();

      expect(closed, <String>['sub-panel', 'panel']);
      expect(popups.single.isDestroyed, isTrue);
      expect(host.panels, isEmpty);
    });

    test('when the application closes, the sub-panel goes before its panel, '
        'and the secondary windows last', () async {
      _runWithDialogPanels();

      await general.detachFileTab(openTextFile('a.th'));
      openParent();
      host.openSubPanel(
        parent: host.panels.single,
        anchorRect: rowAnchor,
        builder: panelContent,
        onClosed: () {},
      );

      expect(host.controllersToCloseOnExit, <BaseWindowController>[
        popups.single,
        dialogs.single,
        created.single,
      ]);
    });

    test('a sub-panel closed by itself leaves its panel open', () {
      _runWithDialogPanels();

      int closedCount = 0;

      openParent();
      host.openSubPanel(
        parent: host.panels.single,
        anchorRect: rowAnchor,
        builder: panelContent,
        onClosed: () => closedCount++,
      );
      popups.single.destroy();

      expect(closedCount, 1);
      expect(host.panels, hasLength(1));
      expect(dialogs.single.isDestroyed, isFalse);
    });
  });
}
