// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'mp_shortcut_test_aux.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// Esc closes the project search and gives the focus back.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  late MPWorkspaceWindowController window;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    window = locator.mpGeneralController.mainWindow;
    window.showTree();
  });

  tearDown(() {
    window.showTree();
    locator.thProjectSearchController.setCaseSensitive(false);
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  Future<void> pumpWindow(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: MPWorkspaceWindowWidget(window: window),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Opens a tab with a text file and returns its path.
  String openTab() {
    final String path = p.join(
      TH2TextModeTestAux.tempDirectory().path,
      'cave.th',
    );

    File(path).writeAsStringSync('survey s\nendsurvey\n');

    final String canonicalPath = THProjectPathResolver.canonicalize(
      p.absolute(path),
    );

    locator.mpGeneralController.getTextEditorController(canonicalPath);
    locator.mpGeneralController.addFileTab(canonicalPath, window: window);

    return canonicalPath;
  }

  Future<void> openSearch(WidgetTester tester) async {
    final LogicalKeyboardKey modifier = MPShortcutTestAux.mainModifier;

    await tester.sendKeyDownEvent(modifier);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(modifier);
    await tester.pumpAndSettle();

    expect(window.sidebarMode, THProjectSidebarMode.projectSearch);
  }

  Future<void> pressEscape(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  }

  testWidgets('Esc closes the search and focuses the active tab', (
    WidgetTester tester,
  ) async {
    final String path = openTab();

    await pumpWindow(tester);
    await openSearch(tester);

    final FocusNode tabFocusNode = locator.mpGeneralController
        .getTextEditorController(path)
        .textFieldFocusNode;

    expect(tabFocusNode.hasFocus, isFalse);

    await pressEscape(tester);

    expect(window.sidebarMode, THProjectSidebarMode.tree);
    expect(tabFocusNode.hasFocus, isTrue);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets(
    'with no tab, Esc closes the search and the shortcuts still work',
    (WidgetTester tester) async {
      await pumpWindow(tester);
      await openSearch(tester);
      await pressEscape(tester);

      expect(window.sidebarMode, THProjectSidebarMode.tree);

      await openSearch(tester);
    },
    variant: TargetPlatformVariant.desktop(),
  );

  testWidgets('Esc closes the search after a click on one of its buttons', (
    WidgetTester tester,
  ) async {
    await pumpWindow(tester);
    await openSearch(tester);
    await tester.tap(
      find.byKey(const ValueKey('THProjectSearchWidget|CaseSensitiveToggle')),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    await pressEscape(tester);

    expect(window.sidebarMode, THProjectSidebarMode.tree);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('Esc in the list of scopes closes only the list', (
    WidgetTester tester,
  ) async {
    await pumpWindow(tester);
    await openSearch(tester);
    await tester.tap(
      find.byKey(const ValueKey('THProjectSearchWidget|ScopeSelector')),
    );
    await tester.pumpAndSettle();
    await pressEscape(tester);

    expect(window.sidebarMode, THProjectSidebarMode.projectSearch);

    await pressEscape(tester);

    expect(window.sidebarMode, THProjectSidebarMode.tree);
  });
}
