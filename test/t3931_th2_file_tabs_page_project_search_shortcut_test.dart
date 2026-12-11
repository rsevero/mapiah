// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_pt.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async => '/tmp';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    mpLocator.thProjectController.closeProject();
    mpLocator.mpGeneralController.mainWindow.showTree();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      true,
    );
  });

  tearDown(() {
    mpLocator.mpGeneralController.mainWindow.setSidebarWidth(
      mpProjectTreeSidebarDefaultWidth,
    );
    mpLocator.mpGeneralController.mainWindow.showTree();
    mpLocator.thProjectController.closeProject();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: TH2FileTabsPage(pickProjectAndRunTherion: (_) async {}),
      ),
    );
    await tester.pump();
  }

  for (final LogicalKeyboardKey modifier in <LogicalKeyboardKey>[
    LogicalKeyboardKey.controlLeft,
    LogicalKeyboardKey.metaLeft,
  ]) {
    testWidgets(
      '$modifier+Shift+F opens project search and refocuses on repeat',
      (WidgetTester tester) async {
        await pumpPage(tester);

        expect(
          MPLocator().mpGeneralController.mainWindow.sidebarMode,
          THProjectSidebarMode.tree,
        );
        final int baseGeneration = MPLocator()
            .mpGeneralController
            .mainWindow
            .projectSearchFocusRequestGeneration;

        Future<void> pressShortcut() async {
          await tester.sendKeyDownEvent(modifier);
          await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
          await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
          await tester.sendKeyUpEvent(modifier);
          await tester.pump();
        }

        await pressShortcut();
        expect(
          MPLocator().mpGeneralController.mainWindow.sidebarMode,
          THProjectSidebarMode.projectSearch,
        );
        expect(
          MPLocator()
              .mpGeneralController
              .mainWindow
              .projectSearchFocusRequestGeneration,
          baseGeneration + 1,
        );

        await pressShortcut();
        expect(
          MPLocator().mpGeneralController.mainWindow.sidebarMode,
          THProjectSidebarMode.projectSearch,
        );
        expect(
          MPLocator()
              .mpGeneralController
              .mainWindow
              .projectSearchFocusRequestGeneration,
          baseGeneration + 2,
        );
      },
    );
  }

  for (final Locale locale in <Locale>[
    const Locale('en'),
    const Locale('pt'),
  ]) {
    for (final double width in <double>[
      mpProjectTreeSidebarMinWidth,
      mpProjectTreeSidebarDefaultWidth,
      mpProjectTreeSidebarMaxWidth,
    ]) {
      testWidgets('the search panel fits a ${width.round()} px sidebar '
          '(${locale.languageCode})', (WidgetTester tester) async {
        mpLocator.appLocalizations = (locale.languageCode == 'pt')
            ? AppLocalizationsPt()
            : AppLocalizationsEn();
        mpLocator.mpGeneralController.mainWindow.setSidebarWidth(width);
        await pumpPage(tester, locale: locale);

        mpLocator.mpGeneralController.mainWindow.showProjectSearch();
        await tester.pump();

        // A layout overflow would fail the test on its own; also check
        // that both controls are fully inside the sidebar.
        final Finder scope = find.byKey(
          const ValueKey('THProjectSearchWidget|ScopeSelector'),
        );
        final Finder replaceAll = find.byKey(
          const ValueKey('THProjectSearchWidget|ReplaceAllButton'),
        );

        expect(scope, findsOneWidget);
        expect(replaceAll, findsOneWidget);
        expect(tester.getRect(replaceAll).right, lessThanOrEqualTo(width));
        expect(
          tester.getSize(scope).width,
          greaterThanOrEqualTo(mpProjectSearchScopeSelectorMinWidth),
        );

        // Drain the sidebar width persistence debounce timer.
        await tester.pump(
          const Duration(
            milliseconds: mpProjectTreeUIPersistDebounceMilliseconds,
          ),
        );
      });
    }
  }

  testWidgets('a collapsed sidebar is expanded by the shortcut', (
    WidgetTester tester,
  ) async {
    mpLocator.mpGeneralController.mainWindow.setSidebarCollapsed(true);
    await pumpPage(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(
      mpLocator.mpGeneralController.mainWindow.isSidebarCollapsed,
      isFalse,
    );
    expect(
      mpLocator.mpGeneralController.mainWindow.sidebarMode,
      THProjectSidebarMode.projectSearch,
    );

    // Drain the sidebar-collapsed persistence debounce timer.
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('plain Ctrl+F does not switch the sidebar to search mode', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();

    expect(
      mpLocator.mpGeneralController.mainWindow.sidebarMode,
      THProjectSidebarMode.tree,
    );
  });
}
