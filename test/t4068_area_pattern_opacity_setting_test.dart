// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:mapiah/src/widgets/inputs/mp_int_spin_box_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'th_test_aux.dart';

/// The _Area pattern opacity (%)_ setting: the opacity of the fill of every
/// area under the Therion visualization methods.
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

    test('is 35% by default', () async {
      final MPSettingsController settings = await freshSettings();

      expect(mpAreaPatternOpacityDefaultPercent, 35);
      expect(settings.areaPatternOpacityPercent, 35);
      expect(settings.areaPatternOpacity, closeTo(0.35, 1e-9));
    });

    test('clamps stored values to 0–100', () async {
      final MPSettingsController settings = await freshSettings();

      settings.setInt(MPSettingID.TH2Edit_AreaPatternOpacityPercent, -5);
      expect(settings.areaPatternOpacityPercent, 0);
      expect(settings.areaPatternOpacity, 0.0);

      settings.setInt(MPSettingID.TH2Edit_AreaPatternOpacityPercent, 150);
      expect(settings.areaPatternOpacityPercent, 100);
      expect(settings.areaPatternOpacity, 1.0);

      settings.setInt(MPSettingID.TH2Edit_AreaPatternOpacityPercent, 60);
      expect(settings.areaPatternOpacity, closeTo(0.6, 1e-9));
    });

    test('has the range 0–100', () {
      expect(
        MPSettingID.intRanges[MPSettingID.TH2Edit_AreaPatternOpacityPercent],
        (min: 0, max: 100),
      );
    });
  });

  group('the drawing follows it', () {
    late TH2FileEditController controller;

    setUp(() async {
      await locator.mpSettingsController.initialized;
      locator.appLocalizations = AppLocalizationsEn();
      locator.mpGeneralController.reset();

      final Directory directory = Directory.systemTemp.createTempSync(
        'mapiah_area_pattern_opacity_',
      );

      addTearDown(() => directory.deleteSync(recursive: true));

      final String path = p.join(directory.path, 'file.th2');

      File(path).writeAsStringSync('encoding utf-8\nscrap s1\nendscrap\n');
      controller = locator.mpGeneralController.getTH2FileEditController(
        filename: path,
      );
      await controller.load();
    });

    tearDown(() {
      locator.mpSettingsController.resetInt(
        MPSettingID.TH2Edit_AreaPatternOpacityPercent,
      );
      locator.mpSettingsController.resetEnum(
        MPSettingID.TH2Edit_VisualizationMethod,
      );
    });

    for (final THAreaType areaType in <THAreaType>[
      THAreaType.water,
      THAreaType.sand,
      THAreaType.pillar,
    ]) {
      test('a ${areaType.name} area fill takes the setting\'s opacity', () {
        locator.mpSettingsController.setEnum(
          MPSettingID.TH2Edit_VisualizationMethod,
          MPTH2EditVisualizationMethod.therionDefault,
        );

        for (final int percent in <int>[35, 60, 100]) {
          locator.mpSettingsController.setInt(
            MPSettingID.TH2Edit_AreaPatternOpacityPercent,
            percent,
          );

          final THLinePaint linePaint = controller.visualController
              .getDefaultAreaPaint(areaType: areaType);

          expect(
            linePaint.fillOpacity,
            closeTo(percent / 100, 1e-9),
            reason: '$percent%',
          );
        }
      });
    }

    test('placeholder areas are not affected', () {
      locator.mpSettingsController.setEnum(
        MPSettingID.TH2Edit_VisualizationMethod,
        MPTH2EditVisualizationMethod.mapiahPlaceholder,
      );
      locator.mpSettingsController.setInt(
        MPSettingID.TH2Edit_AreaPatternOpacityPercent,
        60,
      );

      expect(
        controller.visualController
            .getDefaultAreaPaint(areaType: THAreaType.water)
            .fillOpacity,
        1.0,
      );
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
        MPSettingID.TH2Edit_AreaPatternOpacityPercent,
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

    Finder opacityField() =>
        find.widgetWithText(MPIntSpinBoxWidget, 'Area pattern opacity (%)');

    testWidgets('shows a spin box in the TH2 edit section with the default '
        '35', (WidgetTester tester) async {
      await pumpSettingsPage(tester);

      expect(opacityField(), findsOneWidget);
      expect(
        find.descendant(of: opacityField(), matching: find.text('35')),
        findsOneWidget,
      );

      final Finder th2EditCard = find.ancestor(
        of: find.text('Loupe magnification'),
        matching: find.byType(Card),
      );

      expect(
        find.descendant(of: th2EditCard, matching: opacityField()),
        findsOneWidget,
      );
    });

    testWidgets('typing rejects 101 and applies 60', (
      WidgetTester tester,
    ) async {
      await pumpSettingsPage(tester);

      await tester.enterText(opacityField(), '101');
      await tester.pump();

      expect(find.text('Enter a whole number from 0 to 100'), findsOneWidget);

      await tester.enterText(opacityField(), '60');
      await tester.pump();
      await tester.tap(find.text('Apply'));
      await tester.pump();

      expect(locator.mpSettingsController.areaPatternOpacityPercent, 60);
    });
  });
}
