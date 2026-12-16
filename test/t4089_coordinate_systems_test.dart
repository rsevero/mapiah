// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_coordinate_systems_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_coordinate_systems_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_project_controller_test_aux.dart';
import 'th_test_aux.dart';

const String configContent =
    'encoding utf-8\n'
    'source index.th\n'
    'cs UTM33\n';

const String indexContent =
    'survey main\n'
    '  centreline\n'
    '    cs UTM33\n'
    '    fix 1 0 0 0\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    '  input second.th\n'
    'endsurvey\n';

const String secondContent =
    'survey second\n'
    '  centreline\n'
    '    fix a 0 0 0\n'
    '    a b 10 0 0\n'
    '  endcentreline\n'
    'endsurvey\n';

/// _Coordinate systems…_: the controller's `setCoordinateSystems`, the
/// dialog and the project tree's entry. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decisions 1,
/// 6 and 7.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late Directory dir;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

  THFixedStationGroup groupOf(THStationIndex index, String station) =>
      index.fixedStationGroups.firstWhere(
        (THFixedStationGroup group) =>
            group.fixedStations.first.name == station,
      );

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    controller.closeProject();
    locator.mpGeneralController.reset();
    locator.thProjectTreeUIController.setFilterText('');
    locator.thProjectTreeUIController.expandedNodeIds.clear();
    locator.mpGeneralController.mainWindow.setSidebarCollapsed(false);
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );

    dir = Directory.systemTemp.createTempSync('mapiah_cs_test_');

    void write(String name, String content) =>
        File(p.join(dir.path, name)).writeAsStringSync(content);

    write('thconfig', configContent);
    write('index.th', indexContent);
    write('second.th', secondContent);
  });

  tearDown(() {
    controller.closeProject();
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  group('THProjectController.setCoordinateSystems', () {
    test('changes several files as unsaved edits and reparses', () async {
      await controller.openProject(p.join(dir.path, 'thconfig'));

      final THStationIndex index = controller.stationIndex;
      final THCoordinateSystemsStatus status = await controller
          .setCoordinateSystems(
            outputCs: 'UTM34',
            inputCs: <THFixedStationGroup, String?>{
              groupOf(index, '1'): 'UTM34',
              groupOf(index, 'a'): 'UTM34',
            },
          );

      expect(status, THCoordinateSystemsStatus.applied);
      expect(
        controller.textContentSnapshot(pathOf('thconfig')).content,
        configContent.replaceFirst('cs UTM33', 'cs UTM34'),
      );
      expect(
        controller.textContentSnapshot(pathOf('index.th')).content,
        indexContent.replaceFirst('cs UTM33', 'cs UTM34'),
      );
      expect(
        controller.textContentSnapshot(pathOf('second.th')).content,
        secondContent.replaceFirst('    fix a', '    cs UTM34\n    fix a'),
      );
      expect(
        controller.dirtyFilePaths,
        containsAll(<String>[
          pathOf('thconfig'),
          pathOf('index.th'),
          pathOf('second.th'),
        ]),
      );
      expect(
        File(p.join(dir.path, 'second.th')).readAsStringSync(),
        secondContent,
      );
      expect(
        controller.stationIndex.fixedStationGroups.map(
          (THFixedStationGroup group) => group.cs,
        ),
        <String>['UTM34', 'UTM34'],
      );
    });

    test('fails, changing nothing, when a file lost the line', () async {
      await controller.openProject(p.join(dir.path, 'thconfig'));

      final THStationIndex index = controller.stationIndex;

      expect(
        controller.planCoordinateSystems(
          outputCs: null,
          inputCs: <THFixedStationGroup, String?>{groupOf(index, '1'): null},
        ),
        isNotNull,
      );

      await THProjectControllerTestAux.editAndFlush(
        controller,
        filePath: p.join(dir.path, 'index.th'),
        content: indexContent.replaceFirst('    cs UTM33\n', '    units m\n'),
      );

      final THCoordinateSystemsStatus status = await controller
          .setCoordinateSystems(
            outputCs: null,
            inputCs: <THFixedStationGroup, String?>{groupOf(index, '1'): null},
          );

      expect(status, THCoordinateSystemsStatus.failed);
      expect(controller.dirtyFilePaths, <String>[pathOf('index.th')]);
    });
  });

  group('MPCoordinateSystemsDialogWidget', () {
    late THStationIndex index;
    late List<(String?, Map<THFixedStationGroup, String?>)> applied;

    Future<void> showDialogUnderTest(
      WidgetTester tester, {
      bool showOutput = true,
    }) async {
      final THProjectNode root = THProjectParser.loadProject(
        p.join(dir.path, 'thconfig'),
      ).rootNode;

      index = THStationIndexAux.build(root);
      applied = <(String?, Map<THFixedStationGroup, String?>)>[];

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MPCoordinateSystemsDialogWidget(
              index: index,
              showOutput: showOutput,
              apply:
                  ({
                    required String? outputCs,
                    required Map<THFixedStationGroup, String?> inputCs,
                  }) async {
                    applied.add((outputCs, inputCs));

                    return THCoordinateSystemsStatus.applied;
                  },
            ),
          ),
        ),
      );
      await tester.pump();
    }

    Finder byKey(String key) => find.byKey(ValueKey<String>(key));

    bool isApplyEnabled(WidgetTester tester) =>
        tester
            .widget<ButtonStyleButton>(byKey('MPCoordinateSystemsDialogApply'))
            .onPressed !=
        null;

    String textOf(WidgetTester tester, String key) =>
        tester.widget<TextField>(byKey(key)).controller!.text;

    Future<void> type(WidgetTester tester, String key, String text) async {
      await tester.enterText(byKey(key), text);
      await tester.pump();
    }

    testWidgets('shows the current systems, and Apply only after a change', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester);

      expect(textOf(tester, 'MPCoordinateSystemsDialogOutput'), 'UTM33');
      expect(textOf(tester, 'MPCoordinateSystemsDialogInputRow|0'), 'UTM33');
      expect(textOf(tester, 'MPCoordinateSystemsDialogInputRow|1'), '');
      expect(find.text('1@main, 2@main'), findsNothing);
      expect(find.text('1@main'), findsOneWidget);
      expect(find.text('index.th, line 4'), findsOneWidget);
      expect(isApplyEnabled(tester), isFalse);
      expect(
        find.text(
          "Some location data have a coordinate system and others don't: "
          'once any has one, Therion requires one for all.',
        ),
        findsOneWidget,
      );

      await type(tester, 'MPCoordinateSystemsDialogInputRow|1', 'UTM33');

      expect(isApplyEnabled(tester), isTrue);
      expect(byKey('MPCoordinateSystemsDialogWarnings'), findsNothing);

      await tester.tap(byKey('MPCoordinateSystemsDialogApply'));
      await tester.pump();

      expect(applied, hasLength(1));
      expect(applied.single.$1, isNull);
      expect(applied.single.$2.values, <String>['UTM33']);
      expect(
        applied.single.$2.keys.single.fixedStations.single.fullName,
        'a@second.main',
      );
    });

    testWidgets('refuses unknown systems, and on output those Therion '
        "can't output", (WidgetTester tester) async {
      await showDialogUnderTest(tester);

      await type(tester, 'MPCoordinateSystemsDialogInputRow|0', 'UTM61');

      expect(find.text('Not a coordinate system Therion knows.'), findsOne);
      expect(isApplyEnabled(tester), isFalse);

      await type(tester, 'MPCoordinateSystemsDialogInputRow|0', 'lat-long');
      await type(tester, 'MPCoordinateSystemsDialogOutput', 'lat-long');

      expect(
        find.text("Therion can't write its output in this coordinate system."),
        findsOneWidget,
      );
      expect(isApplyEnabled(tester), isFalse);
    });

    testWidgets('Set all fills every row; local empties them', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester);

      await type(tester, 'MPCoordinateSystemsDialogSetAll', 'EPSG:32634');
      await tester.tap(byKey('MPCoordinateSystemsDialogSetAllButton'));
      await tester.pump();

      expect(
        textOf(tester, 'MPCoordinateSystemsDialogInputRow|0'),
        'EPSG:32634',
      );
      expect(
        textOf(tester, 'MPCoordinateSystemsDialogInputRow|1'),
        'EPSG:32634',
      );

      await type(tester, 'MPCoordinateSystemsDialogInputRow|0', 'local');
      await type(tester, 'MPCoordinateSystemsDialogInputRow|1', '');
      await type(tester, 'MPCoordinateSystemsDialogOutput', '');

      expect(isApplyEnabled(tester), isTrue);
      expect(byKey('MPCoordinateSystemsDialogWarnings'), findsNothing);

      await tester.tap(byKey('MPCoordinateSystemsDialogApply'));
      await tester.pump();

      expect(applied.single.$1, '');
      expect(applied.single.$2.values, <String?>[null]);
    });

    testWidgets('suggests only systems Therion can output for the output', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester);

      await type(tester, 'MPCoordinateSystemsDialogOutput', 'jtsk');

      expect(byKey('MPCoordinateSystemsDialogSuggestion|iJTSK'), findsOne);
      expect(byKey('MPCoordinateSystemsDialogSuggestion|JTSK'), findsNothing);

      await tester.tap(byKey('MPCoordinateSystemsDialogSuggestion|iJTSK03'));
      await tester.pump();

      expect(textOf(tester, 'MPCoordinateSystemsDialogOutput'), 'iJTSK03');
    });

    testWidgets('arrow keys move the highlighted suggestion and Enter picks '
        'it', (WidgetTester tester) async {
      await showDialogUnderTest(tester);
      await type(tester, 'MPCoordinateSystemsDialogOutput', 'jtsk');

      bool isHighlighted(String system) => tester
          .widget<ListTile>(
            byKey('MPCoordinateSystemsDialogSuggestion|$system'),
          )
          .selected;

      expect(isHighlighted('iJTSK'), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(isHighlighted('iJTSK'), isFalse);
      expect(isHighlighted('iJTSK03'), isTrue);

      /// Enter, as a desktop text field gets it: the text input's done
      /// action, which submits the field.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(textOf(tester, 'MPCoordinateSystemsDialogOutput'), 'iJTSK03');
    });

    testWidgets('its buttons stand out: Apply filled, Set all tonal, Cancel '
        'outlined', (WidgetTester tester) async {
      await showDialogUnderTest(tester);

      expect(
        tester.widget(byKey('MPCoordinateSystemsDialogApply')),
        isA<FilledButton>(),
      );
      expect(
        tester.widget(byKey('MPCoordinateSystemsDialogSetAllButton')),
        isA<FilledButton>(),
      );
      expect(
        tester.widget(byKey('MPCoordinateSystemsDialogCancel')),
        isA<OutlinedButton>(),
      );
    });

    testWidgets('hides the output field for a .th root', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester, showOutput: false);

      expect(byKey('MPCoordinateSystemsDialogOutput'), findsNothing);
      expect(byKey('MPCoordinateSystemsDialogInputRow|0'), findsOneWidget);
    });
  });

  group('project tree entry', () {
    Future<void> openTree(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const TH2FileTabsPage(),
        ),
      );
      await tester.runAsync(
        () => controller.openProject(p.join(dir.path, 'thconfig')),
      );

      void expandAll(THProjectNode node) {
        locator.thProjectTreeUIController.expand(node.id);
        node.children.forEach(expandAll);
      }

      expandAll(controller.projectRootNode!);
      await tester.pump();
    }

    Finder entry(THProjectNode node) => find.byKey(
      ValueKey('THProjectTreeRowContextMenuCoordinateSystems|${node.id}'),
    );

    Future<void> rightClick(WidgetTester tester, THProjectNode node) async {
      await tester.tap(
        find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}')).first,
        buttons: kSecondaryButton,
      );
      await tester.pump();
      await tester.pump();
    }

    testWidgets('only on the root row, and writes the change', (
      WidgetTester tester,
    ) async {
      await openTree(tester);

      final THProjectNode root = controller.projectRootNode!;
      final THProjectNode index = controller.nodeByCanonicalPath(
        pathOf('index.th'),
      )!;

      await rightClick(tester, index);
      expect(entry(index), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      await rightClick(tester, root);
      await tester.tap(entry(root));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('MPCoordinateSystemsDialogOutput')),
        'UTM34N',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('MPCoordinateSystemsDialogApply')),
      );

      for (int i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 1));
      }

      /// Lets the dialog's closing animation end.
      await tester.pumpAndSettle();

      expect(find.byType(MPCoordinateSystemsDialogWidget), findsNothing);
      expect(
        controller.textContentSnapshot(pathOf('thconfig')).content,
        configContent.replaceFirst('cs UTM33', 'cs UTM34N'),
      );
    });
  });
}
