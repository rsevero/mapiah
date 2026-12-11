// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_recent_projects_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:mapiah/src/widgets/inputs/mp_int_spin_box_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// Open recent projects plan (§4.4, §5): the project tree's empty state and
/// header menu, and the Recent projects setting on the settings page.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final List<String> openedFromList = <String>[];

  late Directory tempDir;
  late MPRecentProjectsController recent;

  const ValueKey<String> headerButtonKey = ValueKey<String>(
    'THProjectTreeRecentProjectsButton',
  );
  const ValueKey<String> clearKey = ValueKey<String>(
    'THProjectTreeRecentProjectsClear',
  );

  ValueKey<String> emptyStateRowKey(int index) =>
      ValueKey<String>('THProjectTreeRecentProject|$index');

  ValueKey<String> menuItemKey(int index) =>
      ValueKey<String>('THProjectTreeRecentProjectsMenuItem|$index');

  /// Writes `<name>/thconfig` under the temporary folder and returns its
  /// canonical path.
  String writeProject(String name) {
    final Directory directory = Directory(p.join(tempDir.path, name))
      ..createSync(recursive: true);
    final String path = p.join(directory.path, 'thconfig');

    File(path).writeAsStringSync('encoding UTF-8\n');

    return THProjectPathResolver.canonicalize(p.absolute(path));
  }

  Widget buildTreeApp() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: Scaffold(
        body: SizedBox(
          width: 320,
          child: THProjectTreeWidget(
            openRecentProject: (BuildContext context, String path) async {
              openedFromList.add(path);
            },
          ),
        ),
      ),
    );
  }

  setUpAll(() async {
    await locator.mpSettingsController.initialized;
    await locator.mpRecentProjectsController.loaded;
  });

  setUp(() {
    locator.appLocalizations = AppLocalizationsEn();
    locator.mpGeneralController.reset();
    locator.thProjectController.closeProject();
    recent = locator.mpRecentProjectsController;
    recent.clear();
    openedFromList.clear();
    tempDir = Directory.systemTemp.createTempSync('mapiah_t4040_');

    final THProjectTreeUIController uiController =
        locator.thProjectTreeUIController;

    uiController.setFilterText('');
    MPLocator().mpGeneralController.mainWindow.setSidebarCollapsed(false);
  });

  tearDown(() {
    locator.thProjectController.closeProject();
    recent.clear();
    tempDir.deleteSync(recursive: true);
  });

  group('empty state', () {
    testWidgets('without recent projects no section is shown', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTreeApp());

      expect(find.text('Recent projects/files'), findsNothing);
      expect(find.byKey(emptyStateRowKey(0)), findsNothing);
    });

    testWidgets('lists the projects, the most recent first, and opens the one '
        'clicked', (WidgetTester tester) async {
      final String alpha = writeProject('alpha');
      final String beta = writeProject('beta');

      recent.recordOpened(alpha);
      recent.recordOpened(beta);

      await tester.pumpWidget(buildTreeApp());

      expect(find.text('Recent projects/files'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(emptyStateRowKey(0)),
          matching: find.textContaining('beta'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(emptyStateRowKey(1)),
          matching: find.textContaining('alpha'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(emptyStateRowKey(1)));
      await tester.pump();

      expect(openedFromList, <String>[alpha]);
    });

    testWidgets('a missing project is disabled and says Not found', (
      WidgetTester tester,
    ) async {
      final String alpha = writeProject('alpha');
      final String gone = p.join(tempDir.path, 'gone', 'thconfig');

      recent.recordOpened(alpha);
      recent.recordOpened(gone);

      await tester.pumpWidget(buildTreeApp());

      final ListTile missingRow = tester.widget<ListTile>(
        find.byKey(emptyStateRowKey(0)),
      );

      expect(missingRow.enabled, isFalse);
      expect(
        find.descendant(
          of: find.byKey(emptyStateRowKey(0)),
          matching: find.text('Not found'),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<ListTile>(find.byKey(emptyStateRowKey(1))).enabled,
        isTrue,
      );

      await tester.tap(find.byKey(emptyStateRowKey(0)));
      await tester.pump();

      expect(openedFromList, isEmpty);
    });
  });

  /// Open loose files plan (decision 5, §5): each entry's icon says its
  /// kind, and an open `.th2` stays enabled.
  group('loose files', () {
    String writeFile(String name) {
      final String path = p.join(tempDir.path, name);

      File(path).writeAsStringSync('encoding UTF-8\n');

      return THProjectPathResolver.canonicalize(p.absolute(path));
    }

    testWidgets('each entry shows the icon of its kind', (
      WidgetTester tester,
    ) async {
      recent.recordOpened(writeProject('alpha'));
      recent.recordOpened(writeFile('cave.th'));
      recent.recordOpened(writeFile('plan.th2'));

      await tester.pumpWidget(buildTreeApp());

      Finder iconOf(int index, IconData icon) => find.descendant(
        of: find.byKey(emptyStateRowKey(index)),
        matching: find.byIcon(icon),
      );

      expect(iconOf(0, Icons.draw_outlined), findsOneWidget);
      expect(iconOf(1, Icons.description_outlined), findsOneWidget);
      expect(iconOf(2, Icons.history), findsOneWidget);
    });

    testWidgets('an open .th2 stays enabled; the open .th project does not', (
      WidgetTester tester,
    ) async {
      final String th = writeFile('cave.th');
      final String th2 = writeFile('plan.th2');

      await tester.runAsync(
        () => locator.thProjectController.openProject(
          th,
          rootShape: THProjectShape.data,
        ),
      );
      locator.mpGeneralController.openStandaloneTH2File(th2);
      recent.clear();
      recent.recordOpened(th);
      recent.recordOpened(th2);

      await tester.pumpWidget(buildTreeApp());
      await tester.tap(find.byKey(headerButtonKey));
      await tester.pumpAndSettle();

      expect(
        tester.widget<MenuItemButton>(find.byKey(menuItemKey(0))).onPressed,
        isNotNull,
      );
      expect(
        tester.widget<MenuItemButton>(find.byKey(menuItemKey(1))).onPressed,
        isNull,
      );
      expect(
        find.descendant(
          of: find.byKey(menuItemKey(0)),
          matching: find.byIcon(Icons.draw_outlined),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(menuItemKey(0)));
      await tester.pumpAndSettle();

      expect(openedFromList, <String>[th2]);
    });
  });

  group('header menu', () {
    testWidgets('the button is disabled with an empty list', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(buildTreeApp());

      expect(
        tester.widget<IconButton>(find.byKey(headerButtonKey)).onPressed,
        isNull,
      );
    });

    testWidgets('lists the projects with the open one disabled, and opens '
        'another', (WidgetTester tester) async {
      final String alpha = writeProject('alpha');
      final String beta = writeProject('beta');

      await tester.runAsync(
        () => locator.thProjectController.openProject(
          alpha,
          rootShape: THProjectShape.config,
        ),
      );
      recent.recordOpened(beta);
      recent.recordOpened(alpha);

      await tester.pumpWidget(buildTreeApp());
      await tester.tap(find.byKey(headerButtonKey));
      await tester.pumpAndSettle();

      expect(
        tester.widget<MenuItemButton>(find.byKey(menuItemKey(0))).onPressed,
        isNull,
      );
      expect(
        tester.widget<MenuItemButton>(find.byKey(menuItemKey(1))).onPressed,
        isNotNull,
      );

      await tester.tap(find.byKey(menuItemKey(1)));
      await tester.pumpAndSettle();

      expect(openedFromList, <String>[beta]);
    });

    testWidgets('Clear list empties the list and disables the button', (
      WidgetTester tester,
    ) async {
      recent.recordOpened(writeProject('alpha'));

      await tester.pumpWidget(buildTreeApp());
      await tester.tap(find.byKey(headerButtonKey));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(clearKey));
      await tester.pumpAndSettle();

      expect(recent.paths, isEmpty);
      expect(
        tester.widget<IconButton>(find.byKey(headerButtonKey)).onPressed,
        isNull,
      );
      expect(find.text('Recent projects/files'), findsNothing);
    });
  });

  group('settings page', () {
    Future<void> pumpSettingsPage(WidgetTester tester) async {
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
    }

    Finder recentProjectsField() =>
        find.widgetWithText(MPIntSpinBoxWidget, 'Recent projects/files');

    Finder recentProjectsButton(String tooltip) => find.descendant(
      of: recentProjectsField(),
      matching: find.byTooltip(tooltip),
    );

    tearDown(() {
      locator.mpSettingsController.resetInt(
        MPSettingID.Main_RecentProjectsCount,
      );
    });

    testWidgets('shows the field in the Main section with the default 5', (
      WidgetTester tester,
    ) async {
      await pumpSettingsPage(tester);

      expect(recentProjectsField(), findsOneWidget);
      expect(
        find.descendant(of: recentProjectsField(), matching: find.text('5')),
        findsOneWidget,
      );

      final Finder mainCard = find.ancestor(
        of: find.text('Language'),
        matching: find.byType(Card),
      );

      expect(
        find.descendant(of: mainCard, matching: recentProjectsField()),
        findsOneWidget,
      );
    });

    testWidgets('typing rejects 0 and 21', (WidgetTester tester) async {
      await pumpSettingsPage(tester);

      for (final String value in <String>['0', '21']) {
        await tester.enterText(recentProjectsField(), value);
        await tester.pump();

        expect(find.text('Enter a whole number from 1 to 20'), findsOneWidget);

        await tester.tap(find.text('Apply'));
        await tester.pump();

        expect(
          locator.mpSettingsController.isIntSet(
            MPSettingID.Main_RecentProjectsCount,
          ),
          isFalse,
        );
      }
    });

    testWidgets('stops at 1 and 20', (WidgetTester tester) async {
      await pumpSettingsPage(tester);

      for (int i = 0; i < 10; i++) {
        await tester.tap(recentProjectsButton('Decrease'));
        await tester.pump();
      }

      expect(
        find.descendant(of: recentProjectsField(), matching: find.text('1')),
        findsOneWidget,
      );

      for (int i = 0; i < 30; i++) {
        await tester.tap(recentProjectsButton('Increase'));
        await tester.pump();
      }

      expect(
        find.descendant(of: recentProjectsField(), matching: find.text('20')),
        findsOneWidget,
      );
    });

    testWidgets('applying a lower count trims the list', (
      WidgetTester tester,
    ) async {
      for (final String name in <String>['a', 'b', 'c']) {
        recent.recordOpened(writeProject(name));
      }

      await pumpSettingsPage(tester);
      for (int i = 0; i < 3; i++) {
        await tester.tap(recentProjectsButton('Decrease'));
        await tester.pump();
      }
      await tester.tap(find.text('Apply'));
      await tester.pump();

      expect(locator.mpSettingsController.recentProjectsCount, 2);
      expect(recent.paths, hasLength(2));
    });
  });
}
