// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/auxiliary/th_scrap_rename_aux.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/mp_settings_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_reference.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_edit.dart';
import 'package:mapiah/src/elements/th_station_index/th_scrap_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/mp_settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'th_test_aux.dart';

const String _thPath = '/p/cave.th';

/// The _Write the scrap ID on endscrap_ setting.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    locator.mpGeneralController.reset();
  });

  tearDown(() {
    locator.mpSettingsController.resetBool(
      MPSettingID.TH2Edit_WriteScrapIDOnEndscrap,
    );
  });

  void setSetting(bool isOn) => locator.mpSettingsController.setBool(
    MPSettingID.TH2Edit_WriteScrapIDOnEndscrap,
    isOn,
  );

  test('is on by default', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData(<String, Object>{});

    final MPSettingsController settings = MPSettingsController();

    await settings.initialized;

    expect(settings.writeScrapIDOnEndscrap, isTrue);
  });

  for (final bool isOn in <bool>[true, false]) {
    test('scraps created with the setting ${isOn ? 'on' : 'off'}', () {
      setSetting(isOn);

      final TH2FileEditController controller = locator.mpGeneralController
          .getTH2FileEditControllerForNewFile(
            scrapTHID: 's1',
            scrapOptions: <THCommandOption>[],
            encoding: 'UTF-8',
          );
      final TH2File file = controller.th2File;

      controller.execute(MPCommandFactory.addScrap(thID: 's2', th2File: file));
      controller.copyPasteController.duplicateScrap(
        file.getScraps().first.mpID,
      );

      final List<THEndscrap> endscraps = file.elements.values
          .whereType<THEndscrap>()
          .toList();

      expect(endscraps, hasLength(3));

      for (final THEndscrap endscrap in endscraps) {
        expect(
          endscrap.scrapTHID,
          isOn ? file.scrapByMPID(endscrap.parentMPID).thID : '',
        );
      }

      expect(
        MPNewProjectFileAux.starterContent(MPNewProjectFileType.th2, 'north'),
        endsWith(isOn ? '\nendscrap north-s1\n' : '\nendscrap\n'),
      );
    });
  }

  group('a rename that adds no ID', () {
    THScrapRenamePlan planFor(String word) => THScrapRenameAux.plan(
      scrapID: 'xs',
      newID: 'new',
      references: THNameReferences(
        th: <THNameReference>[
          THNameReference(
            filePath: _thPath,
            lineNumber: 1,
            start: word.isEmpty ? 8 : 9,
            end: word.isEmpty ? 8 : 9 + word.length,
            word: word,
            kind: THNameReferenceKind.endscrap,
          ),
        ],
        th2: <TH2NameReference>[
          TH2NameReference(
            filePath: '/p/a.th2',
            elementMPID: 1,
            optionType: null,
            elementType: THElementType.endscrap,
            word: word,
            start: 0,
            end: word.length,
          ),
        ],
      ),
      contents: <String, String>{
        _thPath: word.isEmpty ? 'endscrap\n' : 'endscrap $word\n',
      },
      objectWithID: (String id) => null,
      addsEndscrapID: false,
    );

    test('leaves an endscrap without an ID as it is', () {
      final THScrapRenamePlan plan = planFor('');

      expect(plan.textEdits, isEmpty);
      expect(plan.th2Edits, isEmpty);
      expect(plan.removesEndscrapID, isFalse);
    });

    test('still changes an ID already there', () {
      final THScrapRenamePlan plan = planFor('xs');

      expect(plan.newContents[_thPath], 'endscrap new\n');
      expect(
        plan.th2Edits.map((TH2NameRenameEdit edit) => edit.newWord),
        <String>['new'],
      );
    });
  });

  testWidgets('the settings page shows it, on', (WidgetTester tester) async {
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

    expect(
      tester
          .widget<SwitchListTile>(
            find.widgetWithText(
              SwitchListTile,
              'Write the scrap ID on endscrap',
            ),
          )
          .value,
      isTrue,
    );
  });
}
