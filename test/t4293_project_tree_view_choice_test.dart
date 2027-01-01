// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_menu_bar_controller.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/types/mp_project_tree_view.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:mapiah/src/widgets/th_project_folder_row_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

/// Choosing how the project tree is shown
/// (`docs/plans/2027-01-01-project-file-locations.md`), step 5: the button,
/// the shortcut, the _View_ menu and the setting.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final Finder button = find.byKey(const ValueKey('THProjectTreeViewButton'));
  final Finder folderRows = find.byType(THProjectFolderRowWidget);

  MPWorkspaceWindowController mainWindow() =>
      locator.mpGeneralController.mainWindow;

  void resetState() {
    locator.mpSettingsController
      ..resetStringList(MPSettingID.Internal_ProjectTreeViews)
      ..resetEnum(MPSettingID.ProjectTree_DefaultView);
    mainWindow()
      ..showTree()
      ..setSidebarCollapsed(false);
  }

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    await locator.mpProjectTreeViewController.loaded;
    MPTextToUser.initialize();
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
    locator.thProjectTreeUIController.setFilterText('');
    resetState();
    addTearDown(resetState);

    locator.thProjectUnincludedFilesController.scanner = (
      String folder,
    ) async => THProjectUnincludedFilesAux.scanSync(folder);
    addTearDown(
      () => locator.thProjectUnincludedFilesController.scanner =
          THProjectUnincludedFilesAux.scan,
    );
  });

  Future<void> pumpApp(WidgetTester tester, {bool opensProject = true}) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTH2TreeTestApp());
    await tester.pump();

    if (opensProject) {
      final TH2TreeTestProject project = TH2TreeTestProject.create();

      addTearDown(project.delete);
      await openTH2TreeProject(tester, project);
      await tester.pump();
    }
  }

  Future<void> pressShortcut(WidgetTester tester) async {
    final LogicalKeyboardKey mainKey =
        (defaultTargetPlatform == TargetPlatform.macOS)
        ? LogicalKeyboardKey.metaLeft
        : LogicalKeyboardKey.controlLeft;

    await tester.sendKeyDownEvent(mainKey);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyB);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(mainKey);
    await tester.pump();
    await tester.pump();
  }

  testWidgets('the button changes the way, and says what it does now', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);
    expect(folderRows, findsNothing);
    expect(
      find.byTooltip(
        MPShortcut.toggleProjectTreeView.tooltip('Show project tree by folder'),
      ),
      findsOneWidget,
    );

    await tester.tap(button);
    await tester.pump();
    expect(folderRows, findsOneWidget);
    expect(
      find.byTooltip(
        MPShortcut.toggleProjectTreeView.tooltip(
          'Show project tree by project structure',
        ),
      ),
      findsOneWidget,
    );

    await tester.tap(button);
    await tester.pump();
    expect(folderRows, findsNothing);
  });

  testWidgets('without a project there is no button, and the shortcut does '
      'nothing', (WidgetTester tester) async {
    await pumpApp(tester, opensProject: false);
    expect(button, findsNothing);

    await pressShortcut(tester);

    expect(
      locator.mpSettingsController.getStringListWithDefault(
        MPSettingID.Internal_ProjectTreeViews,
      ),
      isEmpty,
    );
  });

  testWidgets(
    'the shortcut changes the way',
    (WidgetTester tester) async {
      await pumpApp(tester);
      await pressShortcut(tester);
      expect(folderRows, findsOneWidget);

      await pressShortcut(tester);
      expect(folderRows, findsNothing);
    },
    variant: const TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.linux,
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );

  testWidgets('the shortcut also shows the tree when it is hidden, or when '
      'Search in files is in its place', (WidgetTester tester) async {
    await pumpApp(tester);
    mainWindow().setSidebarCollapsed(true);
    await tester.pump();
    await pressShortcut(tester);
    expect(mainWindow().isSidebarCollapsed, isFalse);
    expect(folderRows, findsOneWidget);

    mainWindow().showProjectSearch();
    await tester.pump();
    await pressShortcut(tester);
    expect(mainWindow().sidebarMode, THProjectSidebarMode.tree);
    expect(button, findsOneWidget);
  });

  testWidgets('the header fits in the narrowest tree', (
    WidgetTester tester,
  ) async {
    await pumpApp(tester);

    /// The width is saved after a short pause.
    Future<void> setWidth(double width) async {
      mainWindow().setSidebarWidth(width);
      await tester.pump(const Duration(seconds: 1));
    }

    await setWidth(mpProjectTreeSidebarMinWidth);

    expect(tester.takeException(), isNull);
    expect(button.hitTestable(), findsOneWidget);
    expect(
      find
          .byKey(const ValueKey('THProjectTreeCloseProjectButton'))
          .hitTestable(),
      findsOneWidget,
    );

    await setWidth(mpProjectTreeSidebarDefaultWidth);
    locator.mpSettingsController.resetDouble(
      MPSettingID.ProjectTree_SidebarWidth,
    );
  });

  testWidgets('the View menu has the command', (WidgetTester tester) async {
    await pumpApp(tester);

    List<String> labels() => <String>[
      for (final PlatformMenuItem group
          in MPMenuBarController()
              .buildMenus()
              .singleWhere((PlatformMenu menu) => menu.label == 'View')
              .menus)
        for (final PlatformMenuItem item
            in (group is PlatformMenuItemGroup)
                ? group.members
                : <PlatformMenuItem>[group])
          item.label,
    ];

    expect(labels(), contains('Show project tree by folder'));

    locator.mpProjectTreeViewController.toggle();
    await tester.pump();

    expect(labels(), contains('Show project tree by project structure'));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the settings page has the default', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 4000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('en'),
        home: MPSettingsPage(),
      ),
    );
    await tester.pump();

    expect(find.text('Show project tree'), findsOneWidget);
    expect(find.text('By project structure'), findsWidgets);
  });

  test('the keys are of no other command', () {
    final String label = MPShortcut.toggleProjectTreeView.label;

    expect(
      /// Some commands have no keys on macOS.
      MPShortcut.values.where(
        (MPShortcut other) => other.keys.isNotEmpty && (other.label == label),
      ),
      hasLength(1),
    );
  });

  test('the default applies to a project without a choice', () {
    locator.mpSettingsController.setEnum(
      MPSettingID.ProjectTree_DefaultView,
      MPProjectTreeView.folder,
    );

    expect(locator.thProjectTreeUIController.isByFolder, isTrue);
  });
}
