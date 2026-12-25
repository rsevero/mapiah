// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_rename_station_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String caveContent =
    'survey cave\n'
    '  input cave.th2\n'
    '  centreline\n'
    '    fix 2 0 0 0\n'
    '    1 2 10 0 0\n'
    '    2 3 10 90 0\n'
    '  endcentreline\n'
    'endsurvey\n';

const String th2Content =
    'encoding  utf-8\n'
    'scrap s1 -projection plan -stations [1 2 3]\n'
    '  point 0 0 station -name 2\n'
    '  point 10 0 station -name 1\n'
    'endscrap\n';

/// _Rename station…_, step 3 (`docs/plans/2026-12-16-rename-station.md`):
/// the project controller's `renameStation`; step 4: the dialog.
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

  TH2FileEditController th2Controller() => locator.mpGeneralController
      .getTH2FileEditController(filename: pathOf('cave.th2'));

  List<String> th2Names() => <String>[
    for (final THElement element in th2Controller().th2File.elements.values)
      if (element is THPoint)
        (element.getOption(
          THCommandOptionType.station,
        ) as THStationNameCommandOption).name,
  ];

  List<String> th2ScrapStations() =>
      (th2Controller().th2File.elements.values
                  .whereType<THScrap>()
                  .single
                  .getOption(THCommandOptionType.stations)
              as THStationsCommandOption)
          .stations;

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

    dir = Directory.systemTemp.createTempSync('mapiah_rename_station_test_');
    File(p.join(dir.path, 'thconfig')).writeAsStringSync('source cave.th\n');
    File(p.join(dir.path, 'cave.th')).writeAsStringSync(caveContent);
    File(p.join(dir.path, 'cave.th2')).writeAsStringSync(th2Content);
    await controller.openProject(p.join(dir.path, 'thconfig'));
  });

  tearDown(() {
    controller.closeProject();
    locator.mpGeneralController.reset();
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  test('finds the references in .th and .th2 files', () async {
    final references = await controller.stationReferences(station('2@cave'));

    expect(references, isNotNull);
    expect(references!.th, hasLength(3));
    expect(references.th2, hasLength(2));
  });

  test('renames in every file: the .th as an unsaved edit, the .th2 as one '
      'undoable command', () async {
    final THStationRenameResult result = await controller.renameStation(
      station: station('2@cave'),
      newName: '20',
    );

    expect(result.status, THNameRenameStatus.renamed);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      'survey cave\n'
      '  input cave.th2\n'
      '  centreline\n'
      '    fix 20 0 0 0\n'
      '    1 20 10 0 0\n'
      '    20 3 10 90 0\n'
      '  endcentreline\n'
      'endsurvey\n',
    );
    expect(controller.isFileDirty(pathOf('cave.th')), isTrue);
    expect(File(p.join(dir.path, 'cave.th')).readAsStringSync(), caveContent);
    expect(controller.stationIndex.stationByFullName('20@cave'), isNotNull);
    expect(controller.stationIndex.stationByFullName('2@cave'), isNull);

    expect(th2Names(), <String>['20', '1']);
    expect(th2ScrapStations(), <String>['1', '20', '3']);
    expect(File(p.join(dir.path, 'cave.th2')).readAsStringSync(), th2Content);

    th2Controller().undo();

    expect(th2Names(), <String>['2', '1']);
    expect(th2ScrapStations(), <String>['1', '2', '3']);
  });

  test('a refused plan changes nothing', () async {
    final THStationRenameResult result = await controller.renameStation(
      station: station('2@cave'),
      newName: 'a b',
    );

    expect(result.status, THNameRenameStatus.failed);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      caveContent,
    );
    expect(th2Names(), <String>['2', '1']);
  });

  test('a .th2 file in text mode leaves it to be renamed and goes back to '
      'it, with the new name in its text', () async {
    locator.mpGeneralController.addFileTab(pathOf('cave.th2'));
    await th2Controller().load();
    await TH2TextModeTestAux.enter(th2Controller());

    final THStationRenameResult result = await controller.renameStation(
      station: station('2@cave'),
      newName: '20',
    );

    expect(result.status, THNameRenameStatus.renamed);
    expect(th2Controller().editMode, TH2EditMode.text);
    expect(
      th2Controller().textEditController!.content,
      contains('point 0 0 station -name 20\n'),
    );
    expect(
      th2Controller().textEditController!.content,
      contains('-stations [ 1 20 3 ]'),
    );
  });

  test('a .th2 file in text mode with problems stops the rename before any '
      'change', () async {
    locator.mpGeneralController.addFileTab(pathOf('cave.th2'));
    await th2Controller().load();
    await TH2TextModeTestAux.enter(th2Controller());
    TH2TextModeTestAux.edit(th2Controller(), '$th2Content  point 1 1 bogus\n');

    final THStationRenameResult result = await controller.renameStation(
      station: station('2@cave'),
      newName: '20',
    );

    expect(result.status, THNameRenameStatus.th2TextHasProblems);
    expect(result.filePath, pathOf('cave.th2'));
    expect(th2Controller().editMode, TH2EditMode.text);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      caveContent,
    );
  });

  test('renames the places outside centrelines too', () async {
    const String content =
        'survey main -entrance 2@cave\n'
        '  survey cave\n'
        '    centreline\n'
        '      1 2 10 0 0\n'
        '    endcentreline\n'
        '  endsurvey\n'
        '  scrap s1 -projection plan -stations 2@cave\n'
        '    point 0 0 station -name 2@cave\n'
        '  endscrap\n'
        '  revise cave.c1\n'
        '    station 2@cave "x"\n'
        '  endrevise\n'
        'endsurvey\n';

    controller.closeProject();
    File(p.join(dir.path, 'cave.th')).writeAsStringSync(content);
    await controller.openProject(p.join(dir.path, 'thconfig'));

    final THStationRenameResult result = await controller.renameStation(
      station: station('2@cave.main'),
      newName: '20',
    );

    expect(result.status, THNameRenameStatus.renamed);
    expect(
      controller.textContentSnapshot(pathOf('cave.th')).content,
      content.replaceAll('2@cave', '20@cave').replaceAll('1 2 ', '1 20 '),
    );
  });

  test(
    'a .th2 file that can\'t be read stops the rename and is named',
    () async {
      controller.closeProject();
      locator.mpGeneralController.reset();
      File(p.join(dir.path, 'cave.th2'))
          .writeAsStringSync('encoding  utf-8\nendline\n');
      await controller.openProject(p.join(dir.path, 'thconfig'));

      final THStationRenamePlan plan = await controller.planStationRename(
        station: station('2@cave'),
        newName: '20',
      );

      expect(plan.problem, THStationRenameProblem.th2NotLoaded);
      expect(plan.problemFilePath, pathOf('cave.th2'));

      final THStationRenameResult result = await controller.renameStation(
        station: station('2@cave'),
        newName: '20',
      );

      expect(result.status, THNameRenameStatus.th2NotLoaded);
      expect(result.filePath, pathOf('cave.th2'));
    },
  );

  group('MPRenameStationDialogWidget', () {
    late List<String> applied;
    late THStationRenameResult applyResult;

    setUp(() async {
      /// Loads the .th2 file now, in real time, so the dialog's plans don't
      /// wait for file I/O.
      await controller.stationReferences(station('2@cave'));
      applyResult = const THStationRenameResult(THNameRenameStatus.renamed);
    });

    Future<void> showDialogUnderTest(
      WidgetTester tester, {
      THStationIndexEntry? initialStation,
    }) async {
      applied = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MPRenameStationDialogWidget(
              index: controller.stationIndex,
              initialStation: initialStation,
              planFor: (THStationIndexEntry station, String newName) =>
                  controller.planStationRename(
                    station: station,
                    newName: newName,
                  ),
              apply: (THStationIndexEntry station, String newName) async {
                applied.add('${station.fullName} $newName');

                return applyResult;
              },
            ),
          ),
        ),
      );
      await tester.pump();
    }

    Finder field(String name) =>
        find.byKey(ValueKey<String>('MPRenameStationDialog$name'));

    bool isRenameEnabled(WidgetTester tester) =>
        tester.widget<ButtonStyleButton>(field('Rename')).onPressed != null;

    /// Types [text] and lets the dialog's plan arrive: planning reads the
    /// project's files, so it runs in real time.
    Future<void> type(WidgetTester tester, String name, String text) async {
      await tester.enterText(field(name), text);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('opened on a station, lists every change and renames it', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester, initialStation: station('2@cave'));

      expect(
        tester.widget<TextField>(field('Station')).controller!.text,
        '2@cave',
      );
      expect(isRenameEnabled(tester), isFalse);

      await type(tester, 'NewName', '20');

      expect(find.text('5 changes:'), findsOneWidget);
      expect(find.text('cave.th:4  fix 20 0 0 0'), findsOneWidget);
      expect(find.text('cave.th:6  20 3 10 90 0'), findsOneWidget);
      expect(find.text('cave.th2  -name 2 → 20'), findsOneWidget);
      expect(find.text('cave.th2  -stations 2 → 20'), findsOneWidget);
      expect(isRenameEnabled(tester), isTrue);

      await tester.tap(field('Rename'));
      await tester.pumpAndSettle();

      expect(applied, <String>['2@cave 20']);
    });

    testWidgets('choosing a suggested station moves to the new name', (
      WidgetTester tester,
    ) async {
      bool isNewNameFocused() =>
          tester.widget<TextField>(field('NewName')).focusNode!.hasFocus;

      await showDialogUnderTest(tester);
      await type(tester, 'Station', '2@ca');

      expect(isNewNameFocused(), isFalse);

      await tester.tap(field('Suggestion|2@cave'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(field('Station')).controller!.text,
        '2@cave',
      );
      expect(isNewNameFocused(), isTrue);

      await tester.tap(field('Station'));
      await type(tester, 'Station', '2@ca');

      expect(isNewNameFocused(), isFalse);

      // Enter submits the field, which picks the highlighted suggestion.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(field('Station')).controller!.text,
        '2@cave',
      );
      expect(isNewNameFocused(), isTrue);
    });

    testWidgets('an unknown station or a name Therion refuses disables '
        'Rename, with the reason', (WidgetTester tester) async {
      await showDialogUnderTest(tester);

      await type(tester, 'Station', 'nowhere');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(
        find.text('No station of the project has this name.'),
        findsOneWidget,
      );

      await type(tester, 'Station', '2@cave');
      await type(tester, 'NewName', 'a b');

      expect(find.textContaining("Therion doesn't accept"), findsOneWidget);
      expect(isRenameEnabled(tester), isFalse);

      await type(tester, 'NewName', '2');

      expect(find.text("This is already the station's name."), findsOneWidget);
      expect(isRenameEnabled(tester), isFalse);
    });

    testWidgets('a name already used warns and needs confirming', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester, initialStation: station('2@cave'));
      await type(tester, 'NewName', '3');

      expect(
        find.text('3@cave already exists: renaming makes the two one station.'),
        findsOneWidget,
      );
      expect(isRenameEnabled(tester), isFalse);

      await tester.tap(field('Confirm'));
      await tester.pumpAndSettle();

      expect(isRenameEnabled(tester), isTrue);
    });

    testWidgets('a rename that fails shows why and keeps the dialog', (
      WidgetTester tester,
    ) async {
      applyResult = THStationRenameResult(
        THNameRenameStatus.th2TextHasProblems,
        filePath: pathOf('cave.th2'),
      );
      await showDialogUnderTest(tester, initialStation: station('2@cave'));
      await type(tester, 'NewName', '20');
      await tester.tap(field('Rename'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'cave.th2 is in text mode, with problems: fix them, then rename '
          'again.',
        ),
        findsOneWidget,
      );
      expect(field('Rename'), findsOneWidget);
    });
  });
}
