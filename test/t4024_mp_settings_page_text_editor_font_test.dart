// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_font_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:material_ui/material_ui.dart';

import 'mp_test_font_aux.dart';
import 'th_test_aux.dart';

const ValueKey<String> _fieldKey = ValueKey<String>(
  'MPSettingsPage|TextEditorFontFamily',
);

const ValueKey<String> _previewKey = ValueKey<String>(
  'MPSettingsPage|TextEditorFontFamilyPreview',
);

void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();

  final Object noRoboto = (MPTestFontAux.robotoPath() == null)
      ? 'Roboto not found in the Flutter SDK'
      : false;

  MPSettingsController settings() => mpLocator.mpSettingsController;

  AppLocalizations l10n() => mpLocator.appLocalizations;

  setUpAll(() async {
    await MPTestFontAux.loadBundledMonospaceFont();
    await MPTestFontAux.loadTestProportionalFont();
  });

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    await settings().initialized;
    settings().resetString(MPSettingID.TextEditor_FontFamily);
    MPFontAux.clearCaches();
    // The real wait, to check fonts one per turn of the event loop.
    MPFontAux.waitBeforeEachCheck = MPFontAux.nextEventLoopTurn;
  });

  tearDown(() {
    MPFontAux.waitBeforeEachCheck = () async {};
    settings().resetString(MPSettingID.TextEditor_FontFamily);
    MPFontAux.clearCaches();
  });

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const MPSettingsPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder textField() => find.descendant(
    of: find.byKey(_fieldKey),
    matching: find.byType(TextField),
  );

  String fieldText(WidgetTester tester) =>
      tester.widget<TextField>(textField()).controller!.text;

  /// The font list's entries the user can click; the dropdown also lays
  /// them out hidden, to size itself.
  Finder option(String label) =>
      find.widgetWithText(MenuItemButton, label).hitTestable();

  Finder arrow() => find
      .descendant(
        of: find.byKey(_fieldKey),
        matching: find.byIcon(Icons.arrow_drop_down),
      )
      .hitTestable();

  Future<void> apply(WidgetTester tester) async {
    await tester.tap(find.text(l10n().mpButtonApply));
    await tester.pumpAndSettle();
  }

  testWidgets('the first frame checks no fonts', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const MPSettingsPage(),
      ),
    );

    // Checking the installed fonts took 0.7 s before the page first drew.
    expect(MPFontAux.probeLayoutCount, 0);

    await tester.pumpAndSettle();
  });

  testWidgets('fonts found after the page opened are added to its list', (
    WidgetTester tester,
  ) async {
    final Completer<List<String>> platformFamilies = Completer<List<String>>();

    MPFontAux.platformMonospacedFamiliesLoader = () => platformFamilies.future;
    addTearDown(
      () => MPFontAux.platformMonospacedFamiliesLoader = () async =>
          const <String>[],
    );

    await pumpPage(tester);
    platformFamilies.complete(const <String>['Mapiah Found Later Mono']);
    await tester.pumpAndSettle();

    await tester.tap(arrow());
    await tester.pumpAndSettle();

    expect(option('Mapiah Found Later Mono'), findsOneWidget);
  });

  testWidgets('shows the built-in font when nothing was chosen', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);

    expect(find.byKey(_fieldKey), findsOneWidget);
    expect(fieldText(tester), l10n().mpSettingsTextEditorFontBuiltIn);
    expect(find.text(l10n().mpSettingsTextEditorFontNotFound), findsNothing);
    expect(
      find.text(l10n().mpSettingsTextEditorFontNotMonospaced),
      findsNothing,
    );
  });

  testWidgets('the preview uses the typed font', (WidgetTester tester) async {
    await pumpPage(tester);

    expect(
      tester.widget<Text>(find.byKey(_previewKey)).style!.fontFamily,
      mpMonospaceFontFamily,
    );

    await tester.enterText(textField(), 'Hack');
    await tester.pumpAndSettle();

    final Text preview = tester.widget<Text>(find.byKey(_previewKey));

    expect(preview.data, mpTextEditorFontPreviewText);
    expect(preview.style!.fontFamily, 'Hack');
    expect(preview.style!.fontFamilyFallback!.first, mpMonospaceFontFamily);
  });

  testWidgets('a font that isn\'t found warns but can be applied', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);

    await tester.enterText(textField(), 'Mapiah No Such Font 12345');
    await tester.pumpAndSettle();

    expect(find.text(l10n().mpSettingsTextEditorFontNotFound), findsOneWidget);

    await apply(tester);

    expect(
      settings().getStringWithDefault(MPSettingID.TextEditor_FontFamily),
      'Mapiah No Such Font 12345',
    );
  });

  testWidgets('a proportional font warns that columns won\'t line up', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);

    await tester.enterText(textField(), mpTestProportionalFontFamily);
    await tester.pumpAndSettle();

    expect(find.text(l10n().mpSettingsTextEditorFontNotFound), findsNothing);
    expect(
      find.text(l10n().mpSettingsTextEditorFontNotMonospaced),
      findsOneWidget,
    );
  }, skip: noRoboto != false);

  testWidgets('the built-in entry is stored as an empty value', (
    WidgetTester tester,
  ) async {
    settings().setString(MPSettingID.TextEditor_FontFamily, 'Hack');
    await pumpPage(tester);

    expect(fieldText(tester), 'Hack');

    await tester.enterText(textField(), l10n().mpSettingsTextEditorFontBuiltIn);
    await tester.pumpAndSettle();
    await apply(tester);

    expect(
      settings().getStringWithDefault(MPSettingID.TextEditor_FontFamily),
      mpTextEditorBuiltInFontFamilySetting,
    );
  });

  testWidgets('the field has a dropdown arrow that lists every font', (
    WidgetTester tester,
  ) async {
    settings().setString(MPSettingID.TextEditor_FontFamily, 'Hack');
    await pumpPage(tester);

    expect(arrow(), findsOneWidget);
    expect(option(l10n().mpSettingsTextEditorFontBuiltIn), findsNothing);

    await tester.tap(arrow());
    await tester.pumpAndSettle();

    // "Hack" isn't an option here, but the arrow lists every font anyway.
    expect(option(l10n().mpSettingsTextEditorFontBuiltIn), findsOneWidget);

    await tester.tap(option(l10n().mpSettingsTextEditorFontBuiltIn));
    await tester.pumpAndSettle();

    expect(fieldText(tester), l10n().mpSettingsTextEditorFontBuiltIn);

    await apply(tester);

    expect(
      settings().getStringWithDefault(MPSettingID.TextEditor_FontFamily),
      mpTextEditorBuiltInFontFamilySetting,
    );

    // The arrow opens the list again after a choice.
    await tester.tap(arrow());
    await tester.pumpAndSettle();

    expect(option(l10n().mpSettingsTextEditorFontBuiltIn), findsOneWidget);
  });

  testWidgets('the font field has no outline, like the other dropdowns', (
    WidgetTester tester,
  ) async {
    await pumpPage(tester);

    final InputDecorator decorator = tester.widget<InputDecorator>(
      find.descendant(
        of: find.byKey(_fieldKey),
        matching: find.byType(InputDecorator),
      ),
    );

    expect(decorator.decoration.border, isNot(isA<OutlineInputBorder>()));
  });

  testWidgets('typing filters the font list', (WidgetTester tester) async {
    await pumpPage(tester);

    await tester.enterText(textField(), 'noto');
    await tester.pumpAndSettle();

    expect(option(l10n().mpSettingsTextEditorFontBuiltIn), findsOneWidget);

    await tester.enterText(textField(), 'zzz-no-such-font');
    await tester.pumpAndSettle();

    expect(option(l10n().mpSettingsTextEditorFontBuiltIn), findsNothing);
  });

  testWidgets('reset restores the built-in font', (WidgetTester tester) async {
    settings().setString(MPSettingID.TextEditor_FontFamily, 'Hack');
    await pumpPage(tester);

    await tester.tap(
      find.descendant(
        of: find
            .ancestor(of: find.byKey(_fieldKey), matching: find.byType(Row))
            .first,
        matching: find.byIcon(Icons.restart_alt),
      ),
    );
    await tester.pumpAndSettle();

    expect(fieldText(tester), l10n().mpSettingsTextEditorFontBuiltIn);

    await apply(tester);

    expect(
      settings().getStringWithDefault(MPSettingID.TextEditor_FontFamily),
      mpTextEditorBuiltInFontFamilySetting,
    );
  });
}
