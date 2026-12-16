// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_station_index/th_fix_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_fix_station_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String caveContent =
    'survey cave\n'
    '  centreline\n'
    '    cs UTM23S\n'
    '    fix 1 1 2 3\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    'endsurvey\n';

/// _Fix station…_, step 2 (`docs/plans/2026-12-16-fix-station-dialog.md`):
/// the controller's `planFix` and `setFix`; step 3: the dialog.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late Directory dir;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

  THStationIndexEntry station(String fullName) =>
      controller.stationIndex.stationByFullName(fullName)!;

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    controller.closeProject();
    locator.mpGeneralController.reset();
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );

    dir = Directory.systemTemp.createTempSync('mapiah_fix_test_');
    File(p.join(dir.path, 'thconfig')).writeAsStringSync('source cave.th\n');
    File(p.join(dir.path, 'cave.th')).writeAsStringSync(caveContent);
    await controller.openProject(p.join(dir.path, 'thconfig'));
  });

  tearDown(() {
    controller.closeProject();
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  test('adds the lines as an unsaved edit and reparses', () async {
    final THFixStatus status = await controller.setFix(
      station: station('2@cave'),
      x: '10',
      y: '20',
      z: '30',
      system: 'UTM23S',
    );

    expect(status, THFixStatus.added);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      'survey cave\n'
      '  centreline\n'
      '    cs UTM23S\n'
      '    fix 1 1 2 3\n'
      '    cs UTM23S\n'
      '    fix 2 10 20 30\n'
      '    1 2 10 0 0\n'
      '  endcentreline\n'
      'endsurvey\n',
    );
    expect(controller.isFileDirty(pathOf('cave.th')), isTrue);
    expect(File(p.join(dir.path, 'cave.th')).readAsStringSync(), caveContent);
    expect(
      controller.stationIndex.fixedStationGroups.expand(
        (THFixedStationGroup group) => group.fixedStations,
      ),
      hasLength(2),
    );
  });

  test('edits an existing fix', () async {
    final THFixStatus status = await controller.setFix(
      station: station('1@cave'),
      x: '10',
      y: '20',
      z: '30',
      system: 'EPSG:31983',
    );

    expect(status, THFixStatus.updated);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      contains('    cs EPSG:31983\n    fix 1 10 20 30\n    1 2'),
    );
  });

  test('an open text tab of the file gets the lines', () async {
    final THTextEditorController editor = locator.mpGeneralController
        .getTextEditorController(pathOf('cave.th'));

    await editor.loadFile(pathOf('cave.th'));
    await controller.setFix(
      station: station('2@cave'),
      x: '10',
      y: '20',
      z: '30',
      system: 'local',
    );

    expect(editor.content, contains('    cs local\n    fix 2 10 20 30\n'));
    expect(editor.isDirty, isTrue);
  });

  test('fails, changing nothing, when the file no longer has the lines '
      'the index read', () async {
    final THStationIndexEntry entry = station('1@cave');

    controller.registerTextContentChange(
      canonicalPath: pathOf('cave.th'),
      content: caveContent.replaceFirst('    fix 1 1 2 3\n', ''),
      expectedProjectEpoch: controller
          .textContentSnapshot(pathOf('cave.th'))
          .projectEpoch,
      expectedRootPath: controller.rootConfigPath,
    );

    final THFixStatus status = await controller.setFix(
      station: entry,
      x: '10',
      y: '20',
      z: '30',
      system: 'local',
    );

    expect(status, THFixStatus.failed);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      isNot(contains('fix')),
    );
  });

  group('MPFixStationDialogWidget', () {
    late List<String> applied;

    Future<void> showDialogUnderTest(WidgetTester tester) async {
      applied = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MPFixStationDialogWidget(
              index: controller.stationIndex,
              infoFor: controller.fixInfo,
              planFor:
                  (
                    THStationIndexEntry station,
                    String x,
                    String y,
                    String z,
                    String system,
                  ) => controller.planFix(
                    station: station,
                    x: x,
                    y: y,
                    z: z,
                    system: system,
                  ),
              apply:
                  (
                    THStationIndexEntry station,
                    String x,
                    String y,
                    String z,
                    String system,
                  ) async {
                    applied.add('${station.fullName} $x $y $z $system');

                    return THFixStatus.added;
                  },
            ),
          ),
        ),
      );
      await tester.pump();
    }

    Finder field(String name) =>
        find.byKey(ValueKey<String>('MPFixStationDialog$name'));

    Finder fixButton() => field('Fix');

    bool isFixEnabled(WidgetTester tester) =>
        tester.widget<ButtonStyleButton>(fixButton()).onPressed != null;

    String textOf(WidgetTester tester, String name) =>
        tester.widget<TextField>(field(name)).controller!.text;

    Future<void> type(WidgetTester tester, String name, String text) async {
      await tester.enterText(field(name), text);
      await tester.pump();
    }

    Future<void> fill(
      WidgetTester tester,
      String station, {
      String x = '10',
      String y = '20',
      String z = '30',
    }) async {
      await type(tester, 'Station', station);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await type(tester, 'X', x);
      await type(tester, 'Y', y);
      await type(tester, 'Z', z);
    }

    testWidgets('a new station starts with the cs in effect, previews the '
        'lines and fixes it', (WidgetTester tester) async {
      await showDialogUnderTest(tester);

      expect(isFixEnabled(tester), isFalse);

      await fill(tester, '2@cave');

      expect(textOf(tester, 'System'), 'UTM23S');
      expect(
        find.text('Writes these lines in cave.th, from line 5:'),
        findsOneWidget,
      );
      expect(find.text('cs UTM23S'), findsOneWidget);
      expect(find.text('fix 2 10 20 30'), findsOneWidget);
      expect(find.text('Fix'), findsOneWidget);
      expect(isFixEnabled(tester), isTrue);

      await tester.tap(fixButton());
      await tester.pump();

      expect(applied, <String>['2@cave 10 20 30 UTM23S']);
    });

    testWidgets('a station already fixed fills the fields and is updated', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester);

      await type(tester, 'Station', '1@cave');

      expect(
        find.text(
          '1@cave is already fixed on line 4 of cave.th. '
          'Update edits that line.',
        ),
        findsOneWidget,
      );
      expect(textOf(tester, 'X'), '1');
      expect(textOf(tester, 'Y'), '2');
      expect(textOf(tester, 'Z'), '3');
      expect(textOf(tester, 'System'), 'UTM23S');
      expect(find.text('Update'), findsOneWidget);
      expect(isFixEnabled(tester), isTrue);

      await type(tester, 'Station', '2@cave');

      expect(textOf(tester, 'X'), isEmpty);
      expect(find.text('Fix'), findsOneWidget);
    });

    testWidgets('an unknown station or a coordinate that isn\'t a number '
        'disable Fix', (WidgetTester tester) async {
      await showDialogUnderTest(tester);

      await fill(tester, '9@cave');

      expect(
        find.text(
          'No station of the project has this name: a fix goes in the '
          'centreline of a known station.',
        ),
        findsOneWidget,
      );
      expect(isFixEnabled(tester), isFalse);

      await fill(tester, '2@cave', x: '10,5');

      expect(find.text('Not a number.'), findsOneWidget);
      expect(isFixEnabled(tester), isFalse);
    });

    testWidgets('an empty or unknown system disables Fix', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester);

      await fill(tester, '2@cave');
      await type(tester, 'System', '');

      expect(find.text('Choose a coordinate system.'), findsOneWidget);
      expect(isFixEnabled(tester), isFalse);

      await type(tester, 'System', 'nowhere');

      expect(
        find.text('Not a coordinate system Therion knows.'),
        findsOneWidget,
      );
      expect(isFixEnabled(tester), isFalse);
    });

    testWidgets('a local system among geographic fix lines is warned about, '
        'without disabling Fix', (WidgetTester tester) async {
      await showDialogUnderTest(tester);

      await fill(tester, '2@cave');

      expect(field('Warning'), findsNothing);

      await type(tester, 'System', 'local');

      expect(field('Warning'), findsOneWidget);
      expect(isFixEnabled(tester), isTrue);
    });
  });
}
