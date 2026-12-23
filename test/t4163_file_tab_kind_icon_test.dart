// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_file_tab_widget.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    MPLocator().appLocalizations = AppLocalizationsEn();
  });

  Future<void> pumpTab(
    WidgetTester tester,
    String filename, {
    bool isActive = false,
  }) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: MPFileTabWidget(
            filename: filename,
            isActive: isActive,
            onClose: () {},
          ),
        ),
      ),
    ),
  );

  final Map<String, IconData> iconsByFilename = <String, IconData>{
    '/caves/cave.th2': Icons.draw_outlined,
    '/caves/cave.TH2': Icons.draw_outlined,
    '${mpNewFilePrefix}1': Icons.draw_outlined,
    '/caves/cave.th': Icons.description_outlined,
    '/caves/thconfig': Icons.settings_suggest_outlined,
    '/caves/cave.thconfig': Icons.settings_suggest_outlined,
  };

  for (final MapEntry<String, IconData> entry in iconsByFilename.entries) {
    testWidgets('the tab of ${entry.key} shows the icon of its kind of file', (
      WidgetTester tester,
    ) async {
      for (final bool isActive in <bool>[false, true]) {
        await pumpTab(tester, entry.key, isActive: isActive);

        expect(find.byIcon(entry.value), findsOneWidget);
        expect(find.byTooltip(entry.key), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
