// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/controllers/mp_window_host.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:mapiah/src/widgets/mp_help_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_new_project_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_unsaved_changes_dialog.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'mp_shortcut_test_aux.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

class _FullScreenHost extends MPSingleWindowHost {
  final List<MPWorkspaceWindowController> toggled =
      <MPWorkspaceWindowController>[];

  _FullScreenHost();

  @override
  void toggleFullScreen(MPWorkspaceWindowController window) {
    toggled.add(window);
  }
}

/// The window's shortcuts for full screen, tabs, new project, settings, help and quit.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  late MPWorkspaceWindowController window;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    window = locator.mpGeneralController.mainWindow;
  });

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  /// Opens a window with a tab for each of [names], the first one active, and
  /// returns their paths.
  Future<List<String>> pumpWindow(
    WidgetTester tester,
    List<String> names, {
    VoidCallback? quit,
  }) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final List<String> paths = <String>[];

    for (final String name in names) {
      final String path = p.join(directory.path, name);

      File(path).writeAsStringSync('survey s\nendsurvey\n');
      paths.add(THProjectPathResolver.canonicalize(p.absolute(path)));
      locator.mpGeneralController.getTextEditorController(paths.last);
      locator.mpGeneralController.addFileTab(paths.last, window: window);
    }
    locator.mpGeneralController.setActiveTab(0, window: window);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: MPWorkspaceWindowWidget(window: window, quit: quit),
      ),
    );
    await tester.pumpAndSettle();

    return paths;
  }

  /// Presses [key], and holds it for [repeats] repetitions.
  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey? modifier,
    bool isShift = false,
    int repeats = 0,
    String? character,
  }) async {
    final LogicalKeyboardKey held = modifier ?? MPShortcutTestAux.mainModifier;

    await tester.sendKeyDownEvent(held);
    if (isShift) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyDownEvent(key, character: character);
    for (int i = 0; i < repeats; i++) {
      await tester.sendKeyRepeatEvent(key, character: character);
    }
    await tester.sendKeyUpEvent(key);
    if (isShift) {
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyUpEvent(held);
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Ctrl+Tab goes around the tabs, also while held, with a text focused',
    (WidgetTester tester) async {
      await pumpWindow(tester, <String>['a.th', 'b.th', 'c.th']);

      Future<void> pressTab({bool isShift = false, int repeats = 0}) => press(
        tester,
        LogicalKeyboardKey.tab,
        modifier: LogicalKeyboardKey.controlLeft,
        isShift: isShift,
        repeats: repeats,
      );

      await pressTab();
      expect(window.activeTabIndex, 1);
      await pressTab(repeats: 1);
      expect(window.activeTabIndex, 0);
      await pressTab(isShift: true);
      expect(window.activeTabIndex, 2);
      await pressTab(isShift: true);
      expect(window.activeTabIndex, 1);
    },
    variant: TargetPlatformVariant.desktop(),
  );

  testWidgets('Ctrl+W closes only the active tab, also while held', (
    WidgetTester tester,
  ) async {
    final List<String> paths = await pumpWindow(tester, <String>[
      'a.th',
      'b.th',
      'c.th',
    ]);

    await press(tester, LogicalKeyboardKey.keyW, repeats: 3);
    expect(window.openFileOrder, paths.sublist(1));

    debugPrint('FOCUS ${FocusManager.instance.primaryFocus}'); // DBG
    await press(tester, LogicalKeyboardKey.f4);
    expect(
      window.openFileOrder,
      paths.sublist(defaultTargetPlatform == TargetPlatform.windows ? 2 : 1),
    );

    while (window.openFileOrder.isNotEmpty) {
      final int tabCount = window.openFileOrder.length;

      await press(tester, LogicalKeyboardKey.keyW);
      expect(window.openFileOrder.length, tabCount - 1);
    }

    /// Without tabs, the window itself has the focus.
    await press(tester, LogicalKeyboardKey.comma);
    expect(find.byType(MPSettingsPage), findsOneWidget);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('Ctrl+W asks first about unsaved changes', (
    WidgetTester tester,
  ) async {
    locator.mpUnsavedChangesGuard.prompt =
        (MPUnsavedFile file, {required bool offerSaveAll}) =>
            MPUnsavedChangesDialog.show(
              tester.element(find.byType(MPWorkspaceWindowWidget)),
              file,
              offerSaveAll: offerSaveAll,
            );
    addTearDown(() => locator.mpUnsavedChangesGuard.prompt = null);

    final List<String> paths = await pumpWindow(tester, <String>['a.th']);

    await tester.enterText(find.byType(EditableText).first, 'survey t\n');
    await tester.pumpAndSettle();
    await press(tester, LogicalKeyboardKey.keyW);

    expect(find.byType(MPUnsavedChangesDialog), findsOneWidget);
    expect(window.openFileOrder, paths);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(window.openFileOrder, paths);
  });

  testWidgets('Ctrl+N opens the New project dialog', (
    WidgetTester tester,
  ) async {
    await pumpWindow(tester, <String>[]);
    await tester.runAsync(() => press(tester, LogicalKeyboardKey.keyN));
    // The dialog opens only after the real file I/O that checks its initial
    // location, which can take long on slow CI runners (macOS): wait for it
    // instead of assuming it's done. While it is opening, Mapiah ignores the
    // key, so giving up too early would also fail the next variants.
    for (int attempt = 0; attempt < 500; attempt++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();

      if (find.byType(MPNewProjectDialogWidget).evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.byType(MPNewProjectDialogWidget), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('Ctrl+, opens the settings once, also while held', (
    WidgetTester tester,
  ) async {
    await pumpWindow(tester, <String>[]);
    await press(tester, LogicalKeyboardKey.comma, repeats: 2);

    expect(find.byType(MPSettingsPage, skipOffstage: false), findsOneWidget);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('F11 toggles full screen, but not on macOS', (
    WidgetTester tester,
  ) async {
    final MPWindowHost previousHost = locator.mpWindowHost;
    final _FullScreenHost host = _FullScreenHost();

    locator.mpWindowHost = host;
    addTearDown(() => locator.mpWindowHost = previousHost);
    await pumpWindow(tester, <String>[]);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.f11);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.f11);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.f11);

    expect(host.toggled, <MPWorkspaceWindowController>[
      if (defaultTargetPlatform != TargetPlatform.macOS) window,
    ]);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('Ctrl+Q quits, once while held', (WidgetTester tester) async {
    int quits = 0;

    await pumpWindow(tester, <String>[], quit: () => quits++);
    await press(tester, LogicalKeyboardKey.keyQ, repeats: 2);

    expect(quits, 1);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('Ctrl+? opens the shortcuts on Linux and the help on macOS', (
    WidgetTester tester,
  ) async {
    await pumpWindow(tester, <String>[]);
    await press(
      tester,
      LogicalKeyboardKey.slash,
      isShift: true,
      character: '?',
    );

    expect(
      tester
          .widgetList<MPHelpDialogWidget>(find.byType(MPHelpDialogWidget))
          .map((MPHelpDialogWidget dialog) => dialog.helpPage),
      switch (defaultTargetPlatform) {
        TargetPlatform.linux => <String>['keyboard_shortcuts_main'],
        TargetPlatform.macOS => <String>['mapiah_home_help'],
        _ => <String>[],
      },
    );

    /// The dialog's page finishes its timers.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }, variant: TargetPlatformVariant.desktop());
}
