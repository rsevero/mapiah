// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_equate_aux.dart';
import 'package:mapiah/src/auxiliary/th_station_index_aux.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_project/th_centreline_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_equate_station.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/elements/th_station_index/th_station_index.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_equate_stations_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String indexContent =
    'survey main\n'
    '  input first.th\n'
    '  input second.th\n'
    'endsurvey\n';

/// _Equate stations…_: the controller's `addEquate`, the dialog and the
/// project tree's entry. See
/// `docs/plans/2026-12-13-project-commands-equate-and-cs.md`, decisions 1
/// to 4 and sections 4.3 to 4.5.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late Directory dir;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

  T findNode<T extends THProjectNode>(bool Function(T node) test) {
    T? found;

    void visit(THProjectNode node) {
      if ((found == null) && (node is T) && test(node)) {
        found = node;
      }
      node.children.forEach(visit);
    }

    visit(controller.projectRootNode!);

    return found!;
  }

  THSurveyNode surveyNode(String id) =>
      findNode<THSurveyNode>((THSurveyNode n) => n.survey.surveyId == id);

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

    dir = Directory.systemTemp.createTempSync('mapiah_equate_test_');

    void write(String name, String content) =>
        File(p.join(dir.path, name)).writeAsStringSync(content);

    write('thconfig', 'source index.th\n');
    write('index.th', indexContent);
    write(
      'first.th',
      'survey first\n'
          '  centreline\n'
          '    1 2 10 0 0\n'
          '  endcentreline\n'
          'endsurvey\n',
    );
    write(
      'second.th',
      'survey second\n'
          '  centreline\n'
          '    1 2 10 0 0\n'
          '  endcentreline\n'
          'endsurvey\n',
    );
  });

  tearDown(() {
    controller.closeProject();
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  group('THProjectController.addEquate', () {
    test('adds the line as an unsaved edit and reparses', () async {
      await controller.openProject(p.join(dir.path, 'thconfig'));

      final THStationIndex index = controller.stationIndex;
      final THProjectCommandStatus status = await controller.addEquate(
        stations: <THEquateStation>[
          THEquateStation.known(index.stationByFullName('2@first.main')!),
          THEquateStation.known(index.stationByFullName('1@second.main')!),
        ],
        place: THProjectCommandPlace.insideSurvey(surveyNode('main')),
      );

      expect(status, THProjectCommandStatus.added);
      expect(
        controller.textContentSnapshot(pathOf('index.th')).content,
        'survey main\n'
        '  input first.th\n'
        '  input second.th\n'
        '  equate 2@first 1@second\n'
        'endsurvey\n',
      );
      expect(controller.isFileDirty(pathOf('index.th')), isTrue);
      expect(
        File(p.join(dir.path, 'index.th')).readAsStringSync(),
        indexContent,
      );
      expect(controller.stationIndex.stations, hasLength(4));
    });

    test(
      'fails, changing nothing, when the place can\'t hold the line',
      () async {
        await controller.openProject(p.join(dir.path, 'thconfig'));

        final THStationIndex index = controller.stationIndex;
        final THProjectCommandStatus status = await controller.addEquate(
          stations: <THEquateStation>[
            THEquateStation.known(index.stationByFullName('1@first.main')!),
            THEquateStation.known(index.stationByFullName('1@second.main')!),
          ],
          place: THProjectCommandPlace.insideSurvey(surveyNode('first')),
        );

        expect(status, THProjectCommandStatus.failed);
        expect(controller.dirtyFilePaths, isEmpty);
      },
    );
  });

  group('MPEquateStationsDialogWidget', () {
    late THStationIndex index;
    late THProjectNode root;
    late List<(List<THEquateStation>, THProjectCommandPlace)> applied;

    Future<void> showDialogUnderTest(
      WidgetTester tester, {
      String? preferredSurveyId,
    }) async {
      root = THProjectParser.loadProject(p.join(dir.path, 'thconfig')).rootNode;
      index = THStationIndexAux.build(root);
      applied = <(List<THEquateStation>, THProjectCommandPlace)>[];

      THSurveyNode? preferredSurvey;

      void findPreferred(THProjectNode node) {
        if ((node is THSurveyNode) &&
            (node.survey.surveyId == preferredSurveyId)) {
          preferredSurvey ??= node;
        }
        node.children.forEach(findPreferred);
      }

      if (preferredSurveyId != null) {
        findPreferred(root);
      }

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MPEquateStationsDialogWidget(
              index: index,
              preferredSurvey: preferredSurvey,
              placesFor:
                  (
                    List<THStationIndexEntry> stations, {
                    required bool hasTypedStations,
                  }) => THEquateAux.candidatePlaces(
                    stations: stations,
                    root: root,
                    hasTypedStations: hasTypedStations,
                  ),
              planFor:
                  (
                    List<THEquateStation> stations,
                    THProjectCommandPlace place,
                  ) => THEquateAux.plan(
                    stations: stations,
                    place: place,
                    content: File(place.filePath).readAsStringSync(),
                  ),
              apply:
                  (
                    List<THEquateStation> stations,
                    THProjectCommandPlace place,
                  ) async {
                    applied.add((stations, place));

                    return THProjectCommandStatus.added;
                  },
            ),
          ),
        ),
      );
      await tester.pump();
    }

    Finder field(int index) =>
        find.byKey(ValueKey<String>('MPEquateStationsDialogField|$index'));

    Finder equateButton() =>
        find.byKey(const ValueKey<String>('MPEquateStationsDialogEquate'));

    bool isEquateEnabled(WidgetTester tester) =>
        tester.widget<ButtonStyleButton>(equateButton()).onPressed != null;

    Future<void> type(WidgetTester tester, int index, String text) async {
      await tester.enterText(field(index), text);
      await tester.pump();
    }

    /// The list open under an empty field covers what is below it.
    Future<void> closeSuggestions(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
    }

    bool isFocused(WidgetTester tester, int index) =>
        tester.widget<TextField>(field(index)).focusNode!.hasFocus;

    testWidgets('the survey the dialog was opened from is the default place '
        'when it holds every station', (WidgetTester tester) async {
      await showDialogUnderTest(tester, preferredSurveyId: 'main');

      await type(tester, 0, '1@first');
      await type(tester, 1, '2@first');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(
        find.textContaining(
          'Adds "equate 1@first 2@first" to index.th, '
          'on line 4.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('two known stations preview the line inside their common '
        'survey and equate it', (WidgetTester tester) async {
      await showDialogUnderTest(tester);

      expect(isEquateEnabled(tester), isFalse);

      await type(tester, 0, '2@first');
      await type(tester, 1, '1@second');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(
        find.textContaining(
          'Adds "equate 2@first 1@second" to index.th, '
          'on line 4.',
        ),
        findsOneWidget,
      );
      expect(isEquateEnabled(tester), isTrue);

      await tester.tap(equateButton());
      await tester.pump();

      expect(applied, hasLength(1));
      expect(applied.single.$1.map((THEquateStation s) => s.identity), <String>[
        '2@first.main',
        '1@second.main',
      ]);
      expect(applied.single.$2.survey!.survey.surveyId, 'main');
    });

    testWidgets('fewer than two stations, or the same twice, disable Equate', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester);

      await type(tester, 0, '2@first');

      expect(find.text('Fill in at least two stations.'), findsOneWidget);
      expect(isEquateEnabled(tester), isFalse);

      await type(tester, 1, '2@first.main');

      expect(find.text('The same station is named twice.'), findsOneWidget);
      expect(isEquateEnabled(tester), isFalse);
    });

    testWidgets('text that names no project station is accepted with a '
        'warning, as a full name at the top level', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester);

      await type(tester, 0, '2@first');
      await type(tester, 1, '9@elsewhere');

      expect(
        find.text("Not found in the project's centrelines: written as typed."),
        findsOneWidget,
      );
      expect(
        find.textContaining('"equate 2@first.main 9@elsewhere"'),
        findsOneWidget,
      );
      expect(isEquateEnabled(tester), isTrue);
    });

    testWidgets('suggestions list matching stations, the preferred survey '
        'first, and a tap fills the field and goes on to the next one', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester, preferredSurveyId: 'second');
      await type(tester, 0, '1@');

      final Finder suggestions = find.byWidgetPredicate(
        (Widget widget) =>
            (widget.key is ValueKey<String>) &&
            (widget.key! as ValueKey<String>).value.startsWith(
              'MPEquateStationsDialogSuggestion|',
            ),
      );

      expect(
        tester
            .widgetList(suggestions)
            .map(
              (Widget w) => (w.key! as ValueKey<String>).value.split('|').last,
            ),
        <String>['1@second.main', '1@first.main'],
      );

      await tester.tap(
        find.byKey(
          const ValueKey<String>(
            'MPEquateStationsDialogSuggestion|1@first.main',
          ),
        ),
      );
      await tester.pump();

      expect(
        tester.widget<TextField>(field(0)).controller!.text,
        '1@first.main',
      );
      expect(isFocused(tester, 1), isTrue);
    });

    testWidgets('an empty field lists the stations not chosen yet, those of '
        'other surveys first', (WidgetTester tester) async {
      await showDialogUnderTest(tester);
      await tester.pump();

      List<String> listed() => tester
          .widgetList(
            find.byWidgetPredicate(
              (Widget widget) =>
                  (widget.key is ValueKey<String>) &&
                  (widget.key! as ValueKey<String>).value.startsWith(
                    'MPEquateStationsDialogSuggestion|',
                  ),
            ),
          )
          .map((Widget w) => (w.key! as ValueKey<String>).value.split('|').last)
          .toList();

      expect(listed(), <String>[
        '1@first.main',
        '2@first.main',
        '1@second.main',
        '2@second.main',
      ]);

      await tester.tap(
        find.byKey(
          const ValueKey<String>(
            'MPEquateStationsDialogSuggestion|1@first.main',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(isFocused(tester, 1), isTrue);
      expect(listed(), <String>[
        '1@second.main',
        '2@second.main',
        '2@first.main',
      ]);
    });

    testWidgets('arrow keys move the highlighted suggestion and Enter picks '
        'it and goes on to the next field, then to Equate', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester, preferredSurveyId: 'second');
      await type(tester, 0, '1@');

      bool isHighlighted(String fullName) => tester
          .widget<ListTile>(
            find.byKey(
              ValueKey<String>('MPEquateStationsDialogSuggestion|$fullName'),
            ),
          )
          .selected;

      expect(isHighlighted('1@second.main'), isTrue);
      expect(isHighlighted('1@first.main'), isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(isHighlighted('1@second.main'), isFalse);
      expect(isHighlighted('1@first.main'), isTrue);

      /// Enter, as a desktop text field gets it: the text input's done
      /// action, which submits the field.
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();

      expect(
        tester.widget<TextField>(field(0)).controller!.text,
        '1@first.main',
      );
      expect(isFocused(tester, 1), isTrue);

      bool isEquateFocused() =>
          tester.widget<FilledButton>(equateButton()).focusNode!.hasFocus;

      /// The same station twice leaves _Equate_ disabled: the last field
      /// keeps the cursor.
      await type(tester, 1, '1@f');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(field(1)).controller!.text,
        '1@first.main',
      );
      expect(isEquateEnabled(tester), isFalse);
      expect(isFocused(tester, 1), isTrue);

      /// From the last field, a station that enables _Equate_ goes on to it.
      await type(tester, 1, '1@s');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(
        tester.widget<TextField>(field(1)).controller!.text,
        '1@second.main',
      );
      expect(isEquateEnabled(tester), isTrue);
      expect(isEquateFocused(), isTrue);
    });

    testWidgets('its buttons stand out: Equate filled, Add station tonal, '
        'Cancel outlined, Remove tonal', (WidgetTester tester) async {
      await showDialogUnderTest(tester);
      await closeSuggestions(tester);
      await tester.tap(
        find.byKey(const ValueKey<String>('MPEquateStationsDialogAddStation')),
      );
      await tester.pump();

      expect(
        find.byWidgetPredicate(
          (Widget widget) =>
              (widget is FilledButton) &&
              (widget.key ==
                  const ValueKey<String>('MPEquateStationsDialogEquate')),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget(
          find.byKey(
            const ValueKey<String>('MPEquateStationsDialogAddStation'),
          ),
        ),
        isA<FilledButton>(),
      );
      expect(
        tester.widget(
          find.byKey(const ValueKey<String>('MPEquateStationsDialogCancel')),
        ),
        isA<OutlinedButton>(),
      );
      expect(
        tester
            .widget<IconButton>(
              find.byKey(
                const ValueKey<String>('MPEquateStationsDialogRemoveStation|2'),
              ),
            )
            .style,
        isNotNull,
      );
    });

    testWidgets('stations can be added and removed, down to two', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester);

      expect(
        find.byKey(
          const ValueKey<String>('MPEquateStationsDialogRemoveStation|0'),
        ),
        findsNothing,
      );

      await closeSuggestions(tester);
      await tester.tap(
        find.byKey(const ValueKey<String>('MPEquateStationsDialogAddStation')),
      );
      await tester.pump();

      expect(field(2), findsOneWidget);

      await tester.tap(
        find.byKey(
          const ValueKey<String>('MPEquateStationsDialogRemoveStation|2'),
        ),
      );
      await tester.pump();

      expect(field(2), findsNothing);
    });

    testWidgets('choosing the top level writes full names', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester);

      await type(tester, 0, '2@first');
      await type(tester, 1, '1@second');
      await tester.tap(
        find.byKey(const ValueKey<String>('MPEquateStationsDialogPlace')),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.text('Top level of index.th, outside any survey').last,
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('"equate 2@first.main 1@second.main"'),
        findsOneWidget,
      );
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

    Finder rowOf(THProjectNode node) =>
        find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}'));

    Finder equateEntry(THProjectNode node) =>
        find.byKey(ValueKey('THProjectTreeRowContextMenuEquate|${node.id}'));

    Future<void> rightClick(WidgetTester tester, THProjectNode node) async {
      await tester.tap(rowOf(node).first, buttons: kSecondaryButton);
      await tester.pump();
      await tester.pump();
    }

    Future<void> closeMenu(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
    }

    testWidgets('on survey, centreline, .th file and root rows', (
      WidgetTester tester,
    ) async {
      await openTree(tester);

      final THProjectNode root = controller.projectRootNode!;
      final THProjectNode main = surveyNode('main');
      final THProjectNode centreline = findNode<THCentrelineNode>(
        (THCentrelineNode n) => true,
      );
      final THProjectNode first = controller.nodeByCanonicalPath(
        pathOf('first.th'),
      )!;

      for (final THProjectNode node in <THProjectNode>[
        root,
        main,
        centreline,
        first,
      ]) {
        await rightClick(tester, node);
        expect(equateEntry(node), findsOneWidget);
        await closeMenu(tester);
      }
    });

    testWidgets('opens the dialog, which writes the line into the project', (
      WidgetTester tester,
    ) async {
      await openTree(tester);

      final THProjectNode main = surveyNode('main');

      await rightClick(tester, main);
      await tester.tap(equateEntry(main));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey<String>('MPEquateStationsDialogField|0')),
        '2@first',
      );
      await tester.enterText(
        find.byKey(const ValueKey<String>('MPEquateStationsDialogField|1')),
        '1@second',
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.tap(
        find.byKey(const ValueKey<String>('MPEquateStationsDialogEquate')),
      );

      for (int i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 1));
      }

      /// Lets the dialog's closing animation end.
      await tester.pumpAndSettle();

      expect(find.byType(MPEquateStationsDialogWidget), findsNothing);
      expect(
        controller.textContentSnapshot(pathOf('index.th')).content,
        contains('  equate 2@first 1@second\nendsurvey\n'),
      );
    });
  });
}
