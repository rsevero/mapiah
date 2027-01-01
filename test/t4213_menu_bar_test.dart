// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_desktop_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/controllers/mp_menu_bar_controller.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_pt.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/widgets/mp_rename_station_dialog_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

class _RecordingMenuDelegate extends PlatformMenuDelegate {
  final List<List<PlatformMenuItem>> sent = <List<PlatformMenuItem>>[];

  @override
  void setMenus(List<PlatformMenuItem> topLevelMenus) {
    sent.add(topLevelMenus);
  }

  @override
  void clearMenus() {}

  @override
  bool debugLockDelegate(BuildContext context) => true;

  @override
  bool debugUnlockDelegate(BuildContext context) => true;
}

/// The menu bar of macOS. Its menus are plain data, so this runs everywhere.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final List<MethodCall> desktopCalls = <MethodCall>[];

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    desktopCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MPDesktopAux.channel, (
          MethodCall call,
        ) async {
          desktopCalls.add(call);

          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(MPDesktopAux.channel, null);
    locator.mpRecentProjectsController.clear();
    locator.mpGeneralController.reset();
  });

  Future<TH2FileEditController> openFile(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final TH2FileEditController controller = locator.mpGeneralController
        .getTH2FileEditController(
          filename: THTestAux.testPath('2025-10-07-002-point.th2'),
        );

    await tester.runAsync(controller.load);
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
    locator.mpGeneralController.addFileTab(controller.filename);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: locator.mpGeneralController.mainWindow.navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const TH2FileTabsPage(),
      ),
    );
    await tester.pumpAndSettle();

    return controller;
  }

  /// Every item of [items], with those of the submenus.
  Iterable<PlatformMenuItem> flatten(Iterable<PlatformMenuItem> items) sync* {
    for (final PlatformMenuItem item in items) {
      if (item is PlatformMenu) {
        yield* flatten(item.menus);
      } else if (item is PlatformMenuItemGroup) {
        yield* flatten(item.members);
      } else {
        yield item;
      }
    }
  }

  PlatformMenuItem itemOf(MPMenuBarController menuBar, String label) =>
      flatten(menuBar.buildMenus())
          .singleWhere((PlatformMenuItem item) => item.label == label);

  final TargetPlatformVariant macOS = TargetPlatformVariant.only(
    TargetPlatform.macOS,
  );

  testWidgets('the menus, and no two items with the same keys', (
    WidgetTester tester,
  ) async {
    await openFile(tester);

    final MPMenuBarController menuBar = MPMenuBarController();
    final List<PlatformMenu> menus = menuBar.buildMenus();

    expect(menus.map((PlatformMenu menu) => menu.label), <String>[
      'Mapiah',
      'File',
      'Edit',
      'View',
      'Draw',
      'Element',
      'Project',
      'Window',
      'Help',
    ]);

    final Set<String> keys = <String>{};

    for (final PlatformMenuItem item in flatten(menus)) {
      final MenuSerializableShortcut? shortcut = item.shortcut;

      if (shortcut != null) {
        expect(
          keys.add(
            shortcut.serializeForMenu().toChannelRepresentation().toString(),
          ),
          isTrue,
          reason: item.label,
        );
      }
    }

    expect(
      itemOf(menuBar, 'Save').shortcut,
      isA<SingleActivator>()
          .having((SingleActivator a) => a.meta, 'meta', isTrue)
          .having(
            (SingleActivator a) => a.trigger,
            'trigger',
            LogicalKeyboardKey.keyS,
          ),
    );
    expect(
      itemOf(menuBar, 'Mapiah help').shortcut,
      isA<CharacterActivator>().having(
        (CharacterActivator a) => a.character,
        'character',
        '?',
      ),
    );
  }, variant: macOS);

  testWidgets('every item of a command shows its keys', (
    WidgetTester tester,
  ) async {
    await openFile(tester);

    final MPMenuBarController menuBar = MPMenuBarController();

    expect(
      flatten(menuBar.buildMenus())
          .where(
            (PlatformMenuItem item) =>
                (item is! PlatformProvidedMenuItem) && (item.shortcut == null),
          )
          .map((PlatformMenuItem item) => item.label),
      // They have no keys.
      <String>[
        'About Mapiah',
        'Show all',
        'Close project',
        'Zoom',
        'Bring all to front',
      ],
    );

    void expectKey(
      String label,
      LogicalKeyboardKey key, {
      bool shift = false,
      bool alt = false,
    }) => expect(
      itemOf(menuBar, label).shortcut,
      isA<SingleActivator>()
          .having((SingleActivator a) => a.trigger, 'trigger', key)
          .having((SingleActivator a) => a.shift, 'shift', shift)
          .having((SingleActivator a) => a.alt, 'alt', alt)
          .having((SingleActivator a) => a.meta, 'meta', isFalse)
          .having((SingleActivator a) => a.control, 'control', isFalse),
      reason: label,
    );

    expectKey('Reverse line', LogicalKeyboardKey.keyR);
    expectKey('Add point', LogicalKeyboardKey.keyP);
    expectKey('Run Therion', LogicalKeyboardKey.keyT);
    expectKey('Change image', LogicalKeyboardKey.keyI, alt: true);
    expectKey(
      AppLocalizationsEn().th2FileEditPageToggleCloseOption,
      LogicalKeyboardKey.keyC,
      shift: true,
    );
    expectKey(
      AppLocalizationsEn().th2EditModeTextTooltip,
      LogicalKeyboardKey.f2,
    );
  }, variant: macOS);

  testWidgets('a command that does not apply is disabled', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester);
    final MPMenuBarController menuBar = MPMenuBarController();

    expect(itemOf(menuBar, 'Save').onSelected, isNull);
    expect(itemOf(menuBar, 'Save all').onSelected, isNull);
    expect(itemOf(menuBar, 'Next tab').onSelected, isNull);
    expect(itemOf(menuBar, 'Close project').onSelected, isNull);
    expect(itemOf(menuBar, 'Close tab').onSelected, isNotNull);
    expect(itemOf(menuBar, 'Save as…').onSelected, isNotNull);

    controller.selectionController.selectAllElements();
    controller.stateController.setState(
      MPTH2FileEditStateType.selectNonEmptySelection,
    );
    controller.stateController.performCommand(MPShortcut.duplicate);
    await tester.pumpAndSettle();
    expect(itemOf(menuBar, 'Save').onSelected, isNotNull);

    itemOf(menuBar, 'Close tab').onSelected!();
    await tester.pumpAndSettle();
    // It asks about the unsaved changes.
    expect(find.byType(AlertDialog), findsOneWidget);
  }, variant: macOS);

  /// Opens a project with a text tab, whose text it returns the editor of.
  Future<THTextEditorController> openProjectText(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String configPath = p.join(directory.path, 'thconfig');
    final String surveyPath = p.join(directory.path, 'cave.th');

    File(configPath).writeAsStringSync('source cave.th\n');
    File(surveyPath).writeAsStringSync('survey cave\nendsurvey\n');
    await tester.runAsync(
      () => locator.thProjectController.openProject(configPath),
    );

    final THTextEditorController controller = locator.mpGeneralController
        .getTextEditorController(surveyPath);

    await tester.runAsync(() => controller.loadFile(surveyPath));
    locator.mpGeneralController.addFileTab(surveyPath);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: locator.mpGeneralController.mainWindow.navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const TH2FileTabsPage(),
      ),
    );
    await tester.pumpAndSettle();

    return controller;
  }

  testWidgets('Edit and View act on the drawing', (WidgetTester tester) async {
    final TH2FileEditController controller = await openFile(tester);
    final MPMenuBarController menuBar = MPMenuBarController();
    final int count = controller.th2File.getPoints().length;

    controller.activeFocusNode.requestFocus();
    await tester.pumpAndSettle();

    for (final String label in <String>['Undo', 'Cut', 'Delete', 'Find']) {
      expect(itemOf(menuBar, label).onSelected, isNull, reason: label);
    }

    itemOf(menuBar, 'Select all').onSelected!();
    await tester.pumpAndSettle();
    itemOf(menuBar, 'Delete').onSelected!();
    await tester.pumpAndSettle();
    expect(controller.th2File.getPoints(), isEmpty);
    itemOf(menuBar, 'Undo').onSelected!();
    await tester.pumpAndSettle();
    expect(controller.th2File.getPoints(), hasLength(count));

    final double scale = controller.canvasScale;

    itemOf(menuBar, 'Zoom in').onSelected!();
    await tester.pumpAndSettle();
    expect(controller.canvasScale, greaterThan(scale));

    final String textMode = AppLocalizationsEn().th2EditModeTextTooltip;

    expect(itemOf(menuBar, textMode).onSelected, isNotNull);
  }, variant: macOS);

  testWidgets('Draw and Element act on the drawing', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester);
    final MPMenuBarController menuBar = MPMenuBarController();

    PlatformMenu menuOf(String label) => menuBar.buildMenus().singleWhere(
      (PlatformMenu menu) => menu.label == label,
    );

    Iterable<String> enabledIn(String label) =>
        flatten(menuOf(label).menus)
            .where((PlatformMenuItem item) => item.onSelected != null)
            .map((PlatformMenuItem item) => item.label);

    itemOf(menuBar, 'Add point').onSelected!();
    await tester.pumpAndSettle();
    expect(controller.stateController.state, isA<MPTH2FileEditStateAddPoint>());
    itemOf(menuBar, 'Select').onSelected!();
    await tester.pumpAndSettle();
    expect(enabledIn('Element'), <String>['Options…']);

    itemOf(menuBar, 'Select all').onSelected!();
    await tester.pumpAndSettle();
    expect(
      enabledIn('Element'),
      containsAll(<String>[
        'Options…',
        'Toggle visibility option on selected elements',
        'Bring to front',
      ]),
    );
    // There are only points.
    expect(enabledIn('Element'), isNot(contains('Merge areas')));
    expect(enabledIn('Element'), isNot(contains('Simplify lines')));
    expect(
      enabledIn('Element'),
      isNot(contains('Create map connection lines')),
    );
    itemOf(
      menuBar,
      'Toggle visibility option on selected elements',
    ).onSelected!();
    await tester.pumpAndSettle();
    expect(controller.hasUndo, isTrue);
  }, variant: macOS);

  testWidgets('Edit acts on the text, and on the field with the focus', (
    WidgetTester tester,
  ) async {
    final THTextEditorController controller = await openProjectText(tester);
    final MPMenuBarController menuBar = MPMenuBarController();
    final String original = controller.content;

    expect(itemOf(menuBar, 'Zoom in').onSelected, isNull);
    expect(itemOf(menuBar, 'Duplicate').onSelected, isNull);
    expect(itemOf(menuBar, 'Undo').onSelected, isNull);
    expect(itemOf(menuBar, 'Cut').onSelected, isNull);

    // Without the focus, the text is still the one of the tab.
    controller.textFieldFocusNode.unfocus();
    await tester.pumpAndSettle();
    itemOf(menuBar, 'Select all').onSelected!();
    await tester.pumpAndSettle();
    expect(controller.textFieldFocusNode.hasFocus, isTrue);
    itemOf(menuBar, 'Delete').onSelected!();
    await tester.pumpAndSettle();
    expect(controller.content, isEmpty);
    itemOf(menuBar, 'Undo').onSelected!();
    await tester.pumpAndSettle();
    expect(controller.content, original);
    expect(itemOf(menuBar, 'Undo').onSelected, isNull);
    itemOf(menuBar, 'Toggle comment').onSelected!();
    await tester.pumpAndSettle();
    expect(controller.content, startsWith('#'));

    itemOf(menuBar, 'Find').onSelected!();
    await tester.pumpAndSettle();
    expect(controller.isFindBarVisible, isTrue);
    expect(controller.textFieldFocusNode.hasFocus, isFalse);

    final Finder findField = find
        .descendant(
          of: find.byType(THTextEditorWidget),
          matching: find.byType(EditableText),
        )
        .evaluate()
        .map(
          (Element element) =>
              find.byElementPredicate((Element other) => other == element),
        )
        .firstWhere(
          (Finder finder) =>
              tester.widget<EditableText>(finder).focusNode.hasFocus,
        );
    final String content = controller.content;

    await tester.enterText(findField, 'cave');
    await tester.pumpAndSettle();
    itemOf(menuBar, 'Select all').onSelected!();
    itemOf(menuBar, 'Delete').onSelected!();
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(findField).controller.text, isEmpty);
    expect(controller.content, content);
  }, variant: macOS);

  testWidgets('Project has the commands of the project', (
    WidgetTester tester,
  ) async {
    await openProjectText(tester);

    final MPMenuBarController menuBar = MPMenuBarController();
    final List<PlatformMenuItem> items = flatten(
      menuBar
          .buildMenus()
          .singleWhere((PlatformMenu menu) => menu.label == 'Project')
          .menus,
    ).toList();

    expect(items.map((PlatformMenuItem item) => item.label), <String>[
      'Run Therion',
      'Rename station…',
      'Rename survey…',
      'Rename scrap…',
      'Rename file…',
      'Equate stations…',
      'Fix station…',
      'Join…',
      'Joins…',
      'Coordinate systems…',
    ]);
    expect(
      items.every((PlatformMenuItem item) => item.onSelected != null),
      isTrue,
    );

    itemOf(menuBar, 'Rename station…').onSelected!();
    await tester.pumpAndSettle();
    expect(find.byType(MPRenameStationDialogWidget), findsOneWidget);
    expect(itemOf(menuBar, 'Run Therion').onSelected, isNull);
  }, variant: macOS);

  testWidgets('the menus follow the active window', (
    WidgetTester tester,
  ) async {
    await openFile(tester);

    final MPWorkspaceWindowController window = locator.mpGeneralController
        .addWorkspaceWindow();
    final MPMenuBarController menuBar = MPMenuBarController();
    final List<MPShortcut> asked = <MPShortcut>[];

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: window.navigatorKey,
        home: const Material(child: TextField()),
      ),
    );
    window.commandAction = (MPShortcut command) =>
        (command == MPShortcut.save) ? () => asked.add(command) : null;
    locator.mpGeneralController.setActiveWindow(window);
    expect(itemOf(menuBar, 'Close tab').onSelected, isNull);
    itemOf(menuBar, 'Save').onSelected!();
    expect(asked, <MPShortcut>[MPShortcut.save]);

    // A list open in the window with the focus.
    unawaited(
      showDialog<void>(
        context: window.navigatorKey.currentContext!,
        builder: (_) => const AlertDialog(content: TextField(autofocus: true)),
      ),
    );
    await tester.pumpAndSettle();
    expect(itemOf(menuBar, 'Save').onSelected, isNull);
  }, variant: macOS);

  testWidgets('with no project, its commands are disabled', (
    WidgetTester tester,
  ) async {
    await openFile(tester);

    final MPMenuBarController menuBar = MPMenuBarController();

    expect(itemOf(menuBar, 'Run Therion').onSelected, isNull);
    expect(itemOf(menuBar, 'Joins…').onSelected, isNull);
  }, variant: macOS);

  testWidgets('with a dialog or a page over the window, only what is of the '
      'whole program is left', (WidgetTester tester) async {
    await openFile(tester);

    final MPMenuBarController menuBar = MPMenuBarController();

    itemOf(menuBar, 'Settings…').onSelected!();
    await tester.pumpAndSettle();
    expect(find.byType(MPSettingsPage), findsOneWidget);
    expect(
      flatten(menuBar.buildMenus())
          .where((PlatformMenuItem item) => item.onSelected != null)
          .map((PlatformMenuItem item) => item.label),
      <String>[
        'Hide Mapiah',
        'Hide others',
        'Show all',
        'Quit Mapiah',
        'Full screen',
        'Minimize',
        'Zoom',
        'Bring all to front',
      ],
    );
  }, variant: macOS);

  testWidgets(
    'the recent files, with their folders',
    (WidgetTester tester) async {
      await openFile(tester);

      final MPMenuBarController menuBar = MPMenuBarController();

      PlatformMenu recentMenu() => menuBar
          .buildMenus()[1]
          .menus
          .expand((PlatformMenuItem group) => group.members)
          .whereType<PlatformMenu>()
          .single;

      locator.mpRecentProjectsController.clear();
      expect(recentMenu().menus, isEmpty);

      locator.mpRecentProjectsController
        ..recordOpened('/caves/a/thconfig')
        ..recordOpened('/caves/b/thconfig');

      final List<PlatformMenuItem> items = flatten(recentMenu().menus).toList();

      expect(items, hasLength(3));
      expect(items.first.label, startsWith('thconfig — '));
      expect(items.first.label, contains('b'));

      items.last.onSelected!();
      expect(locator.mpRecentProjectsController.paths, isEmpty);
    },
    variant: macOS,
    skip: Platform.isWindows,
  ); // No POSIX paths there.

  testWidgets('the menus are sent only when they change, and never while one '
      'is open', (WidgetTester tester) async {
    await openFile(tester);

    final PlatformMenuDelegate original = tester.binding.platformMenuDelegate;
    final _RecordingMenuDelegate delegate = _RecordingMenuDelegate();

    tester.binding.platformMenuDelegate = delegate;
    addTearDown(() => tester.binding.platformMenuDelegate = original);

    final MPMenuBarController menuBar = MPMenuBarController();

    menuBar.refresh();
    menuBar.refresh();
    expect(delegate.sent, hasLength(1));
    expect(desktopCalls.last.method, MPDesktopAux.setMenuRolesMethod);
    expect(desktopCalls.last.arguments, <String, Object?>{
      MPDesktopAux.windowMenuKey: 7,
      MPDesktopAux.helpMenuKey: 8,
    });

    locator.appLocalizations = AppLocalizationsPt();
    delegate.sent.last[1].onOpen!();
    menuBar.refresh();
    expect(delegate.sent, hasLength(1));

    delegate.sent.last[1].onClose!();
    await tester.pump(const Duration(seconds: 1));
    expect(delegate.sent, hasLength(2));
    expect(delegate.sent.last[1].label, 'Arquivo');
  }, variant: macOS);

  testWidgets('what macOS does itself is asked of it', (
    WidgetTester tester,
  ) async {
    await openFile(tester);
    desktopCalls.clear();
    itemOf(MPMenuBarController(), 'Minimize').onSelected!();
    await tester.pump();
    expect(desktopCalls.single.method, 'performSystemMenuAction');
    expect(desktopCalls.single.arguments, 'minimize');
  }, variant: macOS);

  testWidgets(
    'no menu bar on the other systems',
    (WidgetTester tester) async {
      await openFile(tester);

      final PlatformMenuDelegate original = tester.binding.platformMenuDelegate;
      final _RecordingMenuDelegate delegate = _RecordingMenuDelegate();

      tester.binding.platformMenuDelegate = delegate;
      addTearDown(() => tester.binding.platformMenuDelegate = original);
      MPMenuBarController().start();
      tester.binding.scheduleFrame();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(delegate.sent, isEmpty);
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.linux,
      TargetPlatform.windows,
    }),
  );

  testWidgets('Flutter accepts the menus', (WidgetTester tester) async {
    await openFile(tester);

    final List<MethodCall> menuCalls = <MethodCall>[];

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.menu,
      (MethodCall call) async {
        menuCalls.add(call);

        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.menu,
        null,
      ),
    );
    DefaultPlatformMenuDelegate(channel: SystemChannels.menu)
        .setMenus(MPMenuBarController().buildMenus());
    await tester.pump();
    expect(menuCalls.single.method, 'Menu.setMenus');
    expect(tester.takeException(), isNull);
  }, variant: macOS);

  test('every command is in the menus, or is left out on purpose', () {
    const Set<MPShortcut> leftOut = <MPShortcut>{
      // Only with the keyboard, or only in a state, a dialog or the tree.
      MPShortcut.close,
      MPShortcut.lastSegmentToCurve,
      MPShortcut.lastSegmentToStraight,
      MPShortcut.mirrorHorizontallyWhileRotating,
      MPShortcut.mirrorVerticallyWhileRotating,
      MPShortcut.nextPane,
      MPShortcut.openContextMenu,
      MPShortcut.openGeneratedFiles,
      MPShortcut.openMainMenu,
      MPShortcut.previousPane,
      MPShortcut.toggleActiveScrapExpanded,
      MPShortcut.toggleAllScrapsExpanded,
      // Has an item of its own, with the keys of macOS.
      MPShortcut.toggleFullScreen,
    };
    final String source = File(
      'lib/src/controllers/mp_menu_bar_controller.dart',
    ).readAsStringSync();

    for (final MPShortcut command in MPShortcut.values) {
      expect(
        RegExp('MPShortcut\\.${command.name}\\b').hasMatch(source),
        !leftOut.contains(command),
        reason: command.name,
      );
    }
  });

  test('macOS only shows the keys without a modifier', () {
    final String runner = File('macos/Runner/AppDelegate.swift')
        .readAsStringSync();

    expect(runner, contains('class MapiahMainMenu: NSMenu'));
    expect(runner, contains('NSApp.mainMenu = mainMenu'));
  });

  test('macOS knows the name of every action', () {
    final String runner = File('macos/Runner/AppDelegate.swift')
        .readAsStringSync();

    for (final MPSystemMenuAction action in MPSystemMenuAction.values) {
      expect(runner, contains('case "${action.name}":'));
    }
  });
}
