// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_desktop_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/controllers/mp_menu_bar_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_pt.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:material_ui/material_ui.dart';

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
      'View',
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
      MPDesktopAux.windowMenuKey: 3,
      MPDesktopAux.helpMenuKey: 4,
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

  test('macOS knows the name of every action', () {
    final String runner = File('macos/Runner/AppDelegate.swift')
        .readAsStringSync();

    for (final MPSystemMenuAction action in MPSystemMenuAction.values) {
      expect(runner, contains('case "${action.name}":'));
    }
  });
}
