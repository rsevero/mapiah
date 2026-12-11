// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'th_test_aux.dart';

/// Detachable file tabs, phase 1, step 3
/// (`docs/plans/2026-12-09-detachable-tabs-phase1-per-window-tab-model.md`):
/// each window's own sidebar.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  /// Longer than `mpProjectTreeUIPersistDebounceMilliseconds`.
  const Duration persistWait = Duration(milliseconds: 400);

  late MPSettingsController settings;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    settings = MPSettingsController();
    await settings.initialized;
  });

  MPWorkspaceWindowController mainWindow() {
    final MPWorkspaceWindowController window = MPWorkspaceWindowController(
      windowID: mpMainWorkspaceWindowID,
      settingsController: settings,
    );

    addTearDown(window.dispose);

    return window;
  }

  MPWorkspaceWindowController secondWindow({double? initialSidebarWidth}) {
    final MPWorkspaceWindowController window = MPWorkspaceWindowController(
      windowID: mpMainWorkspaceWindowID + 1,
      initialSidebarWidth: initialSidebarWidth,
      settingsController: settings,
    );

    addTearDown(window.dispose);

    return window;
  }

  double savedWidth() =>
      settings.getDoubleWithDefault(MPSettingID.ProjectTree_SidebarWidth);

  test('the sidebar width is clamped to its bounds', () {
    final MPWorkspaceWindowController window = mainWindow();

    window.setSidebarWidth(10000);

    expect(window.sidebarWidth, mpProjectTreeSidebarMaxWidth);

    window.setSidebarWidth(1);

    expect(window.sidebarWidth, mpProjectTreeSidebarMinWidth);
  });

  test(
    'the main window saves its width after a pause and restores it',
    () async {
      final MPWorkspaceWindowController window = mainWindow();

      window.setSidebarWidth(321);
      await Future<void>.delayed(persistWait);

      expect(savedWidth(), 321);
      expect(mainWindow().sidebarWidth, 321);
    },
  );

  test('another window neither loads nor saves the width', () async {
    final MPWorkspaceWindowController main = mainWindow();

    main.setSidebarWidth(321);
    await Future<void>.delayed(persistWait);

    final MPWorkspaceWindowController second = secondWindow();

    expect(second.sidebarWidth, mpProjectTreeSidebarDefaultWidth);

    second.setSidebarWidth(400);
    await Future<void>.delayed(persistWait);

    expect(savedWidth(), 321);
  });

  test('a new window starts with the width it is given, clamped', () {
    expect(secondWindow(initialSidebarWidth: 280).sidebarWidth, 280);
    expect(
      secondWindow(initialSidebarWidth: 1).sidebarWidth,
      mpProjectTreeSidebarMinWidth,
    );
  });

  test('the sidebar always starts expanded, showing the tree', () {
    final MPWorkspaceWindowController window = mainWindow();

    window.setSidebarCollapsed(true);

    expect(window.isSidebarCollapsed, isTrue);

    final MPWorkspaceWindowController restored = mainWindow();

    expect(restored.isSidebarCollapsed, isFalse);
    expect(restored.sidebarMode, THProjectSidebarMode.tree);
  });

  test('project search expands the sidebar and asks for focus each time', () {
    final MPWorkspaceWindowController window = mainWindow();

    window.setSidebarCollapsed(true);
    window.showProjectSearch();

    expect(window.isSidebarCollapsed, isFalse);
    expect(window.sidebarMode, THProjectSidebarMode.projectSearch);
    expect(window.projectSearchFocusRequestGeneration, 1);

    window.showProjectSearch();

    expect(window.projectSearchFocusRequestGeneration, 2);

    window.showTree();

    expect(window.sidebarMode, THProjectSidebarMode.tree);
  });

  test('each window collapses, resizes and switches mode on its own', () {
    final MPWorkspaceWindowController main = mainWindow();
    final MPWorkspaceWindowController second = secondWindow(
      initialSidebarWidth: main.sidebarWidth,
    );

    second.setSidebarCollapsed(true);
    second.setSidebarWidth(main.sidebarWidth + 50);
    second.showProjectSearch();
    second.setSidebarCollapsed(true);

    expect(main.isSidebarCollapsed, isFalse);
    expect(main.sidebarWidth, second.sidebarWidth - 50);
    expect(main.sidebarMode, THProjectSidebarMode.tree);
    expect(main.projectSearchFocusRequestGeneration, 0);
    expect(second.isSidebarCollapsed, isTrue);
    expect(second.sidebarMode, THProjectSidebarMode.projectSearch);
  });

  group('MPGeneralController.addWorkspaceWindow', () {
    final MPGeneralController general = MPLocator().mpGeneralController;

    tearDown(general.reset);

    test('a new window starts with its source window\'s width', () {
      final MPWorkspaceWindowController main = general.mainWindow;
      final MPWorkspaceWindowController second = general.addWorkspaceWindow();

      second.setSidebarWidth(main.sidebarWidth + 40);

      final MPWorkspaceWindowController third = general.addWorkspaceWindow(
        sourceWindow: second,
      );

      expect(second.sidebarWidth, main.sidebarWidth + 40);
      expect(third.sidebarWidth, second.sidebarWidth);
      expect(general.addWorkspaceWindow().sidebarWidth, main.sidebarWidth);
    });
  });
}
