// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:flutter/services.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:mapiah/src/widgets/inputs/mp_int_spin_box_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'th_test_aux.dart';

/// Auto save backups plan, phase 2 (decision 5): the backup interval
/// setting.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  group('the setting', () {
    Future<MPSettingsController> freshSettings() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.withData(<String, Object>{});

      final MPSettingsController settings = MPSettingsController();

      await settings.initialized;

      return settings;
    }

    test('is 2 minutes by default', () async {
      final MPSettingsController settings = await freshSettings();

      expect(settings.autosaveIntervalMinutes, 2);
      expect(
        settings.autosaveIntervalMinutes,
        mpAutosaveDefaultIntervalMinutes,
      );
    });

    test('clamps stored values to 0–60, and keeps 0', () async {
      final MPSettingsController settings = await freshSettings();

      settings.setInt(MPSettingID.Main_AutoSaveIntervalMinutes, -3);
      expect(settings.autosaveIntervalMinutes, 0);

      settings.setInt(MPSettingID.Main_AutoSaveIntervalMinutes, 61);
      expect(settings.autosaveIntervalMinutes, 60);

      settings.setInt(MPSettingID.Main_AutoSaveIntervalMinutes, 0);
      expect(settings.autosaveIntervalMinutes, 0);
    });

    test('has the range 0–60', () {
      expect(MPSettingID.intRanges[MPSettingID.Main_AutoSaveIntervalMinutes], (
        min: 0,
        max: 60,
      ));
    });
  });

  group('settings page', () {
    setUpAll(() async {
      await locator.mpSettingsController.initialized;
    });

    setUp(() {
      locator.appLocalizations = AppLocalizationsEn();
    });

    tearDown(() {
      locator.mpSettingsController.resetInt(
        MPSettingID.Main_AutoSaveIntervalMinutes,
      );
    });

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

    Finder intervalField() => find.widgetWithText(
      MPIntSpinBoxWidget,
      'Auto save backup interval (minutes)',
    );

    Finder increaseButton() => find.descendant(
      of: intervalField(),
      matching: find.byTooltip('Increase'),
    );

    Finder decreaseButton() => find.descendant(
      of: intervalField(),
      matching: find.byTooltip('Decrease'),
    );

    bool isEnabled(WidgetTester tester, Finder button) =>
        tester
            .widget<IconButton>(
              find.ancestor(of: button, matching: find.byType(IconButton)),
            )
            .onPressed !=
        null;

    testWidgets('shows a spin box in the Main section with the default 2', (
      WidgetTester tester,
    ) async {
      await pumpSettingsPage(tester);

      expect(intervalField(), findsOneWidget);
      expect(
        find.descendant(of: intervalField(), matching: find.text('2')),
        findsOneWidget,
      );

      final Finder mainCard = find.ancestor(
        of: find.text('Language'),
        matching: find.byType(Card),
      );

      expect(
        find.descendant(of: mainCard, matching: intervalField()),
        findsOneWidget,
      );
    });

    testWidgets('steps by one and stops at 0 and 60', (
      WidgetTester tester,
    ) async {
      await pumpSettingsPage(tester);

      await tester.tap(increaseButton());
      await tester.pump();

      expect(
        find.descendant(of: intervalField(), matching: find.text('3')),
        findsOneWidget,
      );

      for (int i = 0; i < 3; i++) {
        await tester.tap(decreaseButton());
        await tester.pump();
      }

      expect(
        find.descendant(of: intervalField(), matching: find.text('0')),
        findsOneWidget,
      );
      expect(isEnabled(tester, decreaseButton()), isFalse);
      expect(isEnabled(tester, increaseButton()), isTrue);

      await tester.tap(find.text('Apply'));
      await tester.pump();

      expect(locator.mpSettingsController.autosaveIntervalMinutes, 0);

      for (int i = 0; i < 60; i++) {
        await tester.tap(increaseButton());
        await tester.pump();
      }

      expect(
        find.descendant(of: intervalField(), matching: find.text('60')),
        findsOneWidget,
      );
      expect(isEnabled(tester, increaseButton()), isFalse);
    });

    testWidgets('typing rejects 61 and accepts 0', (WidgetTester tester) async {
      await pumpSettingsPage(tester);

      await tester.enterText(intervalField(), '61');
      await tester.pump();

      expect(find.text('Enter a whole number from 0 to 60'), findsOneWidget);
      expect(isEnabled(tester, increaseButton()), isFalse);

      await tester.tap(find.text('Apply'));
      await tester.pump();

      expect(
        locator.mpSettingsController.isIntSet(
          MPSettingID.Main_AutoSaveIntervalMinutes,
        ),
        isFalse,
      );

      await tester.tap(decreaseButton());
      await tester.pump();

      expect(
        find.descendant(of: intervalField(), matching: find.text('60')),
        findsOneWidget,
      );
      expect(find.text('Enter a whole number from 0 to 60'), findsNothing);

      await tester.enterText(intervalField(), '0');
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.pump();

      expect(locator.mpSettingsController.autosaveIntervalMinutes, 0);
    });

    testWidgets('typing accepts only digits', (WidgetTester tester) async {
      await pumpSettingsPage(tester);

      await tester.enterText(intervalField(), '1a-5');
      await tester.pump();

      expect(
        find.descendant(of: intervalField(), matching: find.text('15')),
        findsOneWidget,
      );
    });

    testWidgets('arrow keys step the value when it has focus', (
      WidgetTester tester,
    ) async {
      await pumpSettingsPage(tester);

      await tester.tap(
        find.descendant(of: intervalField(), matching: find.text('2')),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(
        find.descendant(of: intervalField(), matching: find.text('3')),
        findsOneWidget,
      );
    });
  });
}
