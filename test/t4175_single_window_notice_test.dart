// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:material_ui/material_ui.dart';

import 'th_test_aux.dart';

/// The Multiwindow build running as a single window, under Linux X11: a
/// dialog says so once every 24 hours, and a notice at the bottom the other
/// times.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  final AppLocalizations appLocalizations = AppLocalizationsEn();
  final String settingName = MPSettingID.Internal_LastSingleWindowDialogMS.name;

  setUp(() async {
    mpLocator.appLocalizations = appLocalizations;
    await mpLocator.mpSettingsController.initialized;
    await mpLocator.mpSettingsController.prefs.remove(settingName);
  });

  tearDown(() => mpLocator.mpSettingsController.prefs.remove(settingName));

  Future<void> start(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        navigatorKey: mpLocator.mpGeneralController.mainWindow.navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: SizedBox.expand()),
      ),
    );
    unawaited(
      MPDialogAux.showSingleWindowNotice(tester.element(find.byType(Scaffold))),
    );
    await tester.pumpAndSettle();
  }

  final Finder message = find.text(
    appLocalizations.multiWindowSingleWindowNotice,
  );

  testWidgets('the first notice is a dialog only its button closes', (
    WidgetTester tester,
  ) async {
    await start(tester);

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(message, findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);

    await tester.tap(find.text(appLocalizations.mpButtonOK));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('within 24 hours the notice is at the bottom', (
    WidgetTester tester,
  ) async {
    await start(tester);
    await tester.tap(find.text(appLocalizations.mpButtonOK));
    await tester.pumpAndSettle();
    await start(tester);

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(message, findsOneWidget);
  });

  testWidgets('after 24 hours the notice is a dialog again', (
    WidgetTester tester,
  ) async {
    await mpLocator.mpSettingsController.prefs.setInt(
      settingName,
      DateTime.now()
          .toUtc()
          .subtract(
            const Duration(seconds: mpSecondsPauseBetweenSingleWindowDialogs),
          )
          .millisecondsSinceEpoch,
    );
    await start(tester);

    expect(find.byType(AlertDialog), findsOneWidget);
  });
}
