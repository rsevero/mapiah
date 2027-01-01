// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_option_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:mapiah/src/widgets/inputs/mp_azimuth_picker_widget.dart';
import 'package:mapiah/src/widgets/inputs/mp_decimal_separator_formatter.dart';
import 'package:mapiah/src/widgets/options/mp_scrap_scale_option_widget.dart';
import 'package:mapiah/src/widgets/types/mp_option_state_type.dart';
import 'package:material_ui/material_ui.dart';

import 'th_test_aux.dart';

/// Fields for numbers with decimals accept a comma or a point.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final AppLocalizationsEn en = AppLocalizationsEn();

  setUpAll(() async {
    await locator.mpSettingsController.initialized;
  });

  setUp(() {
    locator.appLocalizations = en;
  });

  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(1200, 6000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: home,
      ),
    );
  }

  test('the formatter changes commas to points and keeps the cursor', () {
    const MPDecimalSeparatorFormatter formatter = MPDecimalSeparatorFormatter();
    const TextEditingValue typed = TextEditingValue(
      text: '10,25',
      selection: TextSelection.collapsed(offset: 3),
    );
    final TextEditingValue formatted = formatter.formatEditUpdate(
      TextEditingValue.empty,
      typed,
    );

    expect(formatted.text, '10.25');
    expect(formatted.selection, typed.selection);
  });

  testWidgets('a setting accepts a comma', (WidgetTester tester) async {
    const MPSettingID setting = MPSettingID.TH2Edit_TwoFingerDragSpeed;

    addTearDown(() => locator.mpSettingsController.resetDouble(setting));
    await pump(tester, const MPSettingsPage());

    final Finder field = find.widgetWithText(
      TextFormField,
      en.mpSettingsSettingTH2EditTwoFingerDragSpeed,
    );

    await tester.enterText(field, '0,5');
    await tester.pump();

    expect(find.text(en.mpSettingsInvalidNumber), findsNothing);

    await tester.tap(find.text(en.mpButtonApply));
    await tester.pump();

    expect(locator.mpSettingsController.getDoubleWithDefault(setting), 0.5);
  });

  /// This field also refuses any other character, which cleared it when a
  /// comma was typed.
  testWidgets('an option writes a comma as a point', (
    WidgetTester tester,
  ) async {
    THScrapScaleCommandOption? option;

    await pump(
      tester,
      Scaffold(
        body: MPScrapScaleOptionWidget(
          optionInfo: MPOptionInfo(
            type: THCommandOptionType.scrapScale,
            state: MPOptionStateType.unset,
          ),
          onValidOptionChanged: (THScrapScaleCommandOption? newOption) =>
              option = newOption,
        ),
      ),
    );
    await tester.tap(
      find.byWidgetPredicate(
        (Widget widget) =>
            (widget is RadioListTile<String>) &&
            (widget.value == mpScrapScale1ValueID),
      ),
    );
    await tester.pump();
    await tester.enterText(find.byType(TextField).first, '2,54');
    await tester.pump();

    expect(option, isNotNull);
    expect(option!.specToFile(), contains('2.54'));
    expect(option!.specToFile(), isNot(contains(',')));
  });

  testWidgets('the azimuth accepts a comma', (WidgetTester tester) async {
    final TextEditingController controller = TextEditingController();
    double? azimuth;

    addTearDown(controller.dispose);
    await pump(
      tester,
      Scaffold(
        body: MPAzimuthPickerWidget(
          initialAzimuth: 0,
          azimuthLabel: 'Azimuth',
          azimuthTextController: controller,
          onChanged: (double value) => azimuth = value,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '45,5');
    await tester.pump();

    expect(controller.text, '45.5');
    expect(azimuth, 45.5);
  });
}
