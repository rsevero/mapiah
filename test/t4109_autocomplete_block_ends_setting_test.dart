// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_text_editor_autocomplete.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'th_test_aux.dart';

/// The block ends setting of the text editor autocomplete, from
/// `docs/plans/2026-12-13-text-editor-autocomplete.md`, phase 5.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  test('is on by default', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(<String, Object>{});

    final MPSettingsController settings = MPSettingsController();

    await settings.initialized;

    expect(settings.textEditorAutocompleteBlockEnds, isTrue);

    settings.setBool(MPSettingID.TextEditor_AutocompleteBlockEnds, false);

    expect(settings.textEditorAutocompleteBlockEnds, isFalse);
  });

  group('settings page', () {
    setUpAll(() async {
      await locator.mpSettingsController.initialized;
    });

    setUp(() {
      locator.appLocalizations = AppLocalizationsEn();
    });

    tearDown(() {
      locator.mpSettingsController.resetEnum(
        MPSettingID.TextEditor_Autocomplete,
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
      await tester.pumpAndSettle();
    }

    SwitchListTile blockEndsSwitch(WidgetTester tester) =>
        tester.widget<SwitchListTile>(
          find.widgetWithText(SwitchListTile, 'Autocomplete adds block ends'),
        );

    testWidgets('is shown on, and enabled while autocomplete is on', (
      WidgetTester tester,
    ) async {
      await pumpSettingsPage(tester);

      expect(blockEndsSwitch(tester).value, isTrue);
      expect(blockEndsSwitch(tester).onChanged, isNotNull);
    });

    testWidgets('is disabled while autocomplete is off', (
      WidgetTester tester,
    ) async {
      locator.mpSettingsController.setEnum(
        MPSettingID.TextEditor_Autocomplete,
        MPTextEditorAutocomplete.off,
      );

      await pumpSettingsPage(tester);

      expect(blockEndsSwitch(tester).onChanged, isNull);
    });

    testWidgets('is disabled as soon as Off is chosen', (
      WidgetTester tester,
    ) async {
      await pumpSettingsPage(tester);
      await tester.tap(find.text('Automatic'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Off').last);
      await tester.pumpAndSettle();

      expect(blockEndsSwitch(tester).onChanged, isNull);
    });
  });
}
