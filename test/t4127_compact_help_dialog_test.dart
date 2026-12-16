// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_help_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  test('the leading title of a help page is removed', () {
    expect(
      mpRemoveLeadingHelpTitle('# No Therion found\n\nFirst.\n\n## Sub\n'),
      'First.\n\n## Sub',
    );
    expect(mpRemoveLeadingHelpTitle('First.\n\n# Later'), 'First.\n\n# Later');
  });

  group('Compact help dialog', () {
    setUp(() async {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
      await mpLocator.mpSettingsController.initialized;
      mpLocator.mpSettingsController.setBool(
        MPSettingID.Main_TelemetryConsent,
        true,
      );
    });

    testWidgets('the Therion not found dialog fits its short text', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(1600, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MapiahApp());
      await tester.pumpAndSettle();

      final BuildContext tabsPageContext = tester.element(
        find.byType(TH2FileTabsPage),
      );

      MPDialogAux.showHelpDialog(
        tabsPageContext,
        'no_therion_found',
        mpLocator.appLocalizations.mpNoTherionFound,
        compact: true,
      );
      await tester.pumpAndSettle();

      expect(find.byType(MPHelpDialogWidget), findsOneWidget);
      expect(tester.takeException(), isNull);

      // The title shows once: the page's own heading is left out.
      expect(find.text('No Therion found'), findsOneWidget);
      expect(
        find.textContaining('Therion download page', findRichText: true),
        findsOneWidget,
      );

      final double dialogHeight = tester
          .getSize(find.byType(MPHelpDialogWidget))
          .height;

      expect(dialogHeight, lessThan(1000));

      await tester.tap(find.text(mpLocator.appLocalizations.buttonClose));
      await tester.pumpAndSettle();

      expect(find.byType(MPHelpDialogWidget), findsNothing);
    });
  });
}
