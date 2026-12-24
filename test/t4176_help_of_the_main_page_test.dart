// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_help_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

/// _Help_ and _Keyboard Shortcuts_ show the pages of the main page while no
/// file is open, and those of the drawing editor otherwise.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();
  final AppLocalizationsEn en = AppLocalizationsEn();

  setUp(() async {
    mpLocator.appLocalizations = en;
    mpLocator.mpGeneralController.reset();
    mpLocator.thProjectController.closeProject();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
  });

  tearDown(() {
    mpLocator.mpGeneralController.reset();
  });

  Future<void> pumpPage(WidgetTester tester, {required bool withFile}) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    if (withFile) {
      final TH2FileEditController controller = mpLocator.mpGeneralController
          .getTH2FileEditController(
            filename: THTestAux.testPath('2025-10-07-002-point.th2'),
          );

      await tester.runAsync(() async {
        await controller.load();
      });
      await tester.pumpWidget(
        buildTH2FileTabsPageTestApp(th2FileEditController: controller),
      );
    } else {
      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: TH2FileTabsPage(),
        ),
      );
    }

    await tester.pump();
    await tester.pump();
  }

  void expectHelp(WidgetTester tester, String page, String title) {
    final MPHelpDialogWidget dialog = tester.widget<MPHelpDialogWidget>(
      find.byType(MPHelpDialogWidget),
    );

    expect(dialog.helpPage, page);
    expect(dialog.title, title);
  }

  for (final bool withFile in <bool>[false, true]) {
    final String when = withFile ? 'with a file open' : 'with no file open';
    final String helpPage = withFile
        ? mpHelpPageTh2FileEdit
        : mpHelpPageMapiahHome;
    final String helpTitle = withFile
        ? en.th2FileEditPageHelpDialogTitle
        : en.mapiahHomeHelpDialogTitle;
    final String shortcutsPage = withFile
        ? mpHelpPageKeyboardShortcutsEdit
        : mpHelpPageKeyboardShortcutsMain;

    testWidgets('F1 shows the right help $when', (WidgetTester tester) async {
      await pumpPage(tester, withFile: withFile);
      await tester.sendKeyEvent(LogicalKeyboardKey.f1);
      await tester.pump();

      expectHelp(tester, helpPage, helpTitle);
    });

    for (final LogicalKeyboardKey modifier in <LogicalKeyboardKey>[
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      testWidgets('${modifier.keyLabel}+K shows the right shortcuts $when', (
        WidgetTester tester,
      ) async {
        await pumpPage(tester, withFile: withFile);
        await tester.sendKeyDownEvent(modifier);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await tester.sendKeyUpEvent(modifier);
        await tester.pump();

        expectHelp(tester, shortcutsPage, en.mapiahKeyboardShortcutsTitle);
      });
    }

    testWidgets('the Help button shows the right help $when', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester, withFile: withFile);
      await tester.tap(
        find.byKey(ValueKey<String>('$helpPage HelpPageButton')),
      );
      await tester.pump();

      expectHelp(tester, helpPage, helpTitle);
    });

    testWidgets('the shortcuts button shows the right shortcuts $when', (
      WidgetTester tester,
    ) async {
      await pumpPage(tester, withFile: withFile);
      await tester.tap(
        find.byKey(ValueKey<String>('$shortcutsPage HelpPageButton')),
      );
      await tester.pump();

      expectHelp(tester, shortcutsPage, en.mapiahKeyboardShortcutsTitle);
    });
  }

  testWidgets('the buttons change when the last file is closed', (
    WidgetTester tester,
  ) async {
    final Finder mainButton = find.byKey(
      const ValueKey<String>('$mpHelpPageMapiahHome HelpPageButton'),
    );
    final Finder editButton = find.byKey(
      const ValueKey<String>('$mpHelpPageTh2FileEdit HelpPageButton'),
    );

    await pumpPage(tester, withFile: true);
    expect(editButton, findsOneWidget);
    expect(mainButton, findsNothing);

    mpLocator.mpGeneralController.removeFileTab(
      filename: mpLocator.mpGeneralController.mainWindow.openFileOrder.single,
    );
    await tester.pump();
    expect(mainButton, findsOneWidget);
    expect(editButton, findsNothing);
  });
}
