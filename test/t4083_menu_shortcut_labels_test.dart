// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut_aux.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const ValueKey<String> _textFieldKey = ValueKey<String>(
  'THTextEditorWidget|TextField',
);

final TargetPlatformVariant _linux = TargetPlatformVariant.only(
  TargetPlatform.linux,
);

final TargetPlatformVariant _macOS = TargetPlatformVariant.only(
  TargetPlatform.macOS,
);

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
  });

  group('MPShortcutAux', () {
    const MaterialLocalizations localizations = DefaultMaterialLocalizations();

    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('Ctrl on Linux and Windows, Cmd on macOS', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;

      SingleActivator activator = MPShortcutAux.primary(
        LogicalKeyboardKey.keyX,
      );

      expect(activator.control, isTrue);
      expect(activator.meta, isFalse);
      expect(activator.shift, isFalse);

      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      activator = MPShortcutAux.primary(
        LogicalKeyboardKey.bracketRight,
        shift: true,
      );
      expect(activator.control, isTrue);
      expect(activator.meta, isFalse);
      expect(activator.shift, isTrue);

      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      activator = MPShortcutAux.primary(LogicalKeyboardKey.keyX);
      expect(activator.control, isFalse);
      expect(activator.meta, isTrue);
    });

    test('labels read as the menus show them', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;

      expect(
        MPShortcutAux.label(
          MPShortcutAux.primary(LogicalKeyboardKey.keyX),
          localizations,
        ),
        'Ctrl+X',
      );
      expect(
        MPShortcutAux.label(
          MPShortcutAux.primary(LogicalKeyboardKey.slash),
          localizations,
        ),
        'Ctrl+/',
      );
      expect(
        MPShortcutAux.label(
          MPShortcutAux.primary(LogicalKeyboardKey.bracketLeft, shift: true),
          localizations,
        ),
        'Ctrl+Shift+[',
      );
      expect(
        MPShortcutAux.label(
          const SingleActivator(LogicalKeyboardKey.keyK),
          localizations,
        ),
        'K',
      );

      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(
        MPShortcutAux.label(
          MPShortcutAux.primary(LogicalKeyboardKey.keyX),
          localizations,
        ),
        '⌘ X',
      );
      expect(
        MPShortcutAux.label(
          MPShortcutAux.primary(LogicalKeyboardKey.bracketRight, shift: true),
          localizations,
        ),
        '⇧ ⌘ ]',
      );
    });
  });

  group('text editor context menu', () {
    final List<THTextEditorController> controllers = <THTextEditorController>[];
    Directory? tempDir;

    tearDown(() {
      for (final THTextEditorController controller in controllers) {
        controller.dispose();
      }
      controllers.clear();

      final Directory? dir = tempDir;

      if ((dir != null) && dir.existsSync()) {
        dir.deleteSync(recursive: true);
      }
      tempDir = null;
    });

    Future<void> openMenuWithSelection(WidgetTester tester) async {
      tempDir ??= Directory.systemTemp.createTempSync('mapiah_menu_shortcut_');

      final String path = p.join(tempDir!.path, 'cave.th');

      File(path).writeAsStringSync('survey cave\nendsurvey\n');

      final THTextEditorController controller = THTextEditorController(
        projectController: mpLocator.thProjectController,
      );

      controllers.add(controller);
      await tester.runAsync(() => controller.loadFile(path));
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'Clipboard.hasStrings') {
            return <String, dynamic>{'value': true};
          }

          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.binding.setSurfaceSize(const Size(800, 400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: THTextEditorWidget(controller: controller)),
        ),
      );
      await tester.pump();
      controller.textFieldFocusNode.requestFocus();
      await tester.pump();

      final EditableTextState editableTextState = tester
          .state<EditableTextState>(
            find.descendant(
              of: find.byKey(_textFieldKey),
              matching: find.byType(EditableText),
            ),
          );

      editableTextState.userUpdateTextEditingValue(
        editableTextState.textEditingValue.copyWith(
          selection: const TextSelection(baseOffset: 0, extentOffset: 6),
        ),
        SelectionChangedCause.keyboard,
      );
      await tester.pump();
      await tester.tapAt(
        tester.getTopLeft(find.byKey(_textFieldKey)) + const Offset(8, 6),
        buttons: kSecondaryMouseButton,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
    }

    testWidgets('each item shows its shortcut on Linux', (
      WidgetTester tester,
    ) async {
      await openMenuWithSelection(tester);

      expect(find.text('Toggle comment'), findsOneWidget);
      expect(find.text('Ctrl+/'), findsOneWidget);
      expect(find.text('Cut'), findsOneWidget);
      expect(find.text('Ctrl+X'), findsOneWidget);
      expect(find.text('Copy'), findsOneWidget);
      expect(find.text('Ctrl+C'), findsOneWidget);
      expect(find.text('Paste'), findsOneWidget);
      expect(find.text('Ctrl+V'), findsOneWidget);
      expect(find.text('Select all'), findsOneWidget);
      expect(find.text('Ctrl+A'), findsOneWidget);
    }, variant: _linux);

    testWidgets('each item shows its shortcut on macOS', (
      WidgetTester tester,
    ) async {
      await openMenuWithSelection(tester);

      expect(find.text('Toggle comment'), findsOneWidget);
      expect(find.text('⌘ /'), findsOneWidget);
      expect(find.text('⌘ X'), findsOneWidget);
      expect(find.text('⌘ C'), findsOneWidget);
      expect(find.text('⌘ V'), findsOneWidget);
      // macOS offers Select all only when nothing is selected.
    }, variant: _macOS);
  });

  group('project tree menus', () {
    late TH2TreeTestProject project;

    setUp(() async {
      MPTextToUser.initialize();
      mpLocator.thProjectController.closeProject();
      mpLocator.mpGeneralController.reset();
      mpLocator.thProjectTreeUIController.setFilterText('');
      mpLocator.thProjectTreeUIController.expandedNodeIds.clear();
      mpLocator.thProjectTreeUIController.expandedTH2ScrapIds.clear();
      mpLocator.mpGeneralController.mainWindow.setSidebarCollapsed(false);
      mpLocator.mpSettingsController.setBool(
        MPSettingID.Main_TelemetryConsent,
        false,
      );
      project = TH2TreeTestProject.create();
      addTearDown(project.delete);
    });

    Future<TH2FileEditController> openTree(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TH2FileTabsPage(),
        ),
      );
      await openTH2TreeProject(tester, project);
      await tester.tap(
        find.byKey(
          ValueKey(
            'THProjectTreeNodeChevron|'
            '${th2NodeOf(project, 'a.th2').id}',
          ),
        ),
      );
      await tester.pump();

      final TH2FileEditController controller = (await settleTH2Load(
        tester,
        project.pathOf('a.th2'),
      ))!;

      expandTH2TreeScraps(project.pathOf('a.th2'));
      await tester.pump();

      return controller;
    }

    MenuItemButton menuItem(WidgetTester tester, String key) =>
        tester.widget<MenuItemButton>(find.byKey(ValueKey<String>(key)));

    /// [activator]'s keys, as SingleActivator has no value equality.
    List<Object?> keysOf(ShortcutActivator? activator) {
      if (activator is! SingleActivator) {
        return <Object?>[activator];
      }

      return <Object?>[
        activator.trigger,
        activator.control,
        activator.meta,
        activator.shift,
        activator.alt,
      ];
    }

    void expectShortcut(
      WidgetTester tester,
      String key,
      LogicalKeyboardKey trigger, {
      bool shift = false,
    }) {
      expect(keysOf(menuItem(tester, key).shortcut), <Object?>[
        trigger,
        true,
        false,
        shift,
        false,
      ]);
    }

    void expectDrawingOrderShortcuts(WidgetTester tester, String rowId) {
      expectShortcut(
        tester,
        'THProjectTreeRowContextMenuBringForward|$rowId',
        LogicalKeyboardKey.bracketRight,
      );
      expectShortcut(
        tester,
        'THProjectTreeRowContextMenuSendBackward|$rowId',
        LogicalKeyboardKey.bracketLeft,
      );
      expectShortcut(
        tester,
        'THProjectTreeRowContextMenuBringToFront|$rowId',
        LogicalKeyboardKey.bracketRight,
        shift: true,
      );
      expectShortcut(
        tester,
        'THProjectTreeRowContextMenuSendToBack|$rowId',
        LogicalKeyboardKey.bracketLeft,
        shift: true,
      );
      expect(find.text('Ctrl+]'), findsOneWidget);
      expect(find.text('Ctrl+Shift+['), findsOneWidget);
    }

    testWidgets('an element row shows the drawing-order shortcuts', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openTree(tester);
      final int id = controller.th2File.mpIDByTHID('p3')!;
      final String rowId = th2ElementTreeRowId(
        th2FilePath: project.pathOf('a.th2'),
        elementMPID: id,
      );

      await tester.tap(
        find.byKey(ValueKey('TH2ElementTreeRowWidget|$rowId')),
        buttons: kSecondaryButton,
      );
      await tester.pump();
      await tester.pump();
      expectDrawingOrderShortcuts(tester, rowId);
    }, variant: _linux);

    testWidgets('a scrap row shows the drawing-order shortcuts', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openTree(tester);
      final int id = controller.th2File.mpIDByTHID('s1')!;
      final String rowId = th2ElementTreeRowId(
        th2FilePath: project.pathOf('a.th2'),
        elementMPID: id,
      );

      await tester.tap(
        find.byKey(ValueKey('TH2ElementTreeRowWidget|$rowId')),
        buttons: kSecondaryButton,
      );
      await tester.pump();
      await tester.pump();
      expectDrawingOrderShortcuts(tester, rowId);
    }, variant: _linux);

    testWidgets('a .th2 file row shows K on Add scrap', (
      WidgetTester tester,
    ) async {
      await openTree(tester);
      await tester.tap(
        find.byKey(
          ValueKey('THProjectTreeNodeWidget|${th2NodeOf(project, 'a.th2').id}'),
        ),
        buttons: kSecondaryButton,
      );
      await tester.pump();
      await tester.pump();

      final MenuItemButton addScrap = tester.widget<MenuItemButton>(
        find.ancestor(
          of: find.text(mpLocator.appLocalizations.th2ElementTreeAddScrap),
          matching: find.byType(MenuItemButton),
        ),
      );

      expect(keysOf(addScrap.shortcut), <Object?>[
        LogicalKeyboardKey.keyK,
        false,
        false,
        false,
        false,
      ]);
    }, variant: _linux);
  });
}
