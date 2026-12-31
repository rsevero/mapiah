// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:material_ui/material_ui.dart';

import 'th_test_aux.dart';

/// Saving the settings answers the telemetry question only when its setting
/// was changed.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUpAll(() async {
    await locator.mpSettingsController.initialized;
  });

  setUp(() {
    locator.appLocalizations = AppLocalizationsEn();
    locator.mpGeneralController.reset();
    locator.mpSettingsController.reset();
    locator.mpTelemetryController.consentState = null;
  });

  tearDown(() {
    locator.mpSettingsController.reset();
    locator.mpTelemetryController.consentState = null;
  });

  bool? savedConsent() => locator.mpSettingsController.getBoolIfSet(
    MPSettingID.Main_TelemetryConsent,
  );

  Future<void> pumpPage(WidgetTester tester) =>
      tester.pumpWidget(const MaterialApp(home: MPSettingsPage()));

  Future<void> apply(WidgetTester tester) async {
    await tester.tap(find.text(locator.appLocalizations.mpButtonApply));
    await tester.pump();
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('saving keeps an unanswered question unanswered', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);
    await apply(tester);

    expect(savedConsent(), isNull);
    expect(locator.mpTelemetryController.consentState, isNull);
  });

  testWidgets('saving an unchanged choice does not answer again', (
    WidgetTester tester,
  ) async {
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      true,
    );
    await pumpPage(tester);
    await apply(tester);

    /// setConsent() would have set it.
    expect(locator.mpTelemetryController.consentState, isNull);
    expect(savedConsent(), isTrue);
  });

  testWidgets('saving a changed choice answers', (WidgetTester tester) async {
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      true,
    );
    await pumpPage(tester);
    await tapVisible(
      tester,
      find.text(locator.appLocalizations.telemetrySettingsToggleLabel),
    );
    await apply(tester);

    expect(locator.mpTelemetryController.consentState, isFalse);
    expect(savedConsent(), isFalse);
  });

  testWidgets('saving keeps the answer given in the review dialog', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);
    await tapVisible(
      tester,
      find.text(locator.appLocalizations.telemetrySettingsReviewLink),
    );
    await tapVisible(
      tester,
      find.text(locator.appLocalizations.telemetryConsentDialogAccept),
    );
    await apply(tester);

    expect(locator.mpTelemetryController.consentState, isTrue);
    expect(savedConsent(), isTrue);
  });
}
