// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_join_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_scrap_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_join_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const String _caveContents =
    'survey cave\n'
    '  input a.th2\n'
    '  input b.th2\n'
    '  scrap inline1\n'
    '  endscrap\n'
    'endsurvey\n';

const String _aContents =
    'encoding utf-8\n'
    'scrap a1 -projection plan\n'
    '  point 1 1 blocks -id p1\n'
    '  point 2 2 blocks\n'
    '  line wall -id w1\n'
    '    0 0\n'
    '    mark low\n'
    '    10 0\n'
    '  endline\n'
    '  line wall -id w2 -reverse on\n'
    '    0 9\n'
    '    mark low\n'
    '    10 9\n'
    '  endline\n'
    'endscrap\n'
    'scrap a2 -projection plan\n'
    '  line wall -id w3\n'
    '    10 0\n'
    '    30 0\n'
    '  endline\n'
    'endscrap\n';

const String _bContents =
    'encoding utf-8\n'
    'scrap b1 -projection plan\n'
    '  line wall -id v1\n'
    '    50 0\n'
    '    60 0\n'
    '  endline\n'
    'endscrap\n'
    'scrap x1 -projection extended\n'
    '  line wall -id x2\n'
    '    50 0\n'
    '    60 0\n'
    '  endline\n'
    'endscrap\n';

/// The _Join…_ dialog and its entries in the project and element trees. See
/// `docs/plans/2026-12-22-join-command.md`, phase 3.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late TH2TreeTestProject project;

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    controller.closeProject();
    locator.mpGeneralController.reset();
    locator.thProjectTreeUIController.setFilterText('');
    locator.thProjectTreeUIController.expandedNodeIds.clear();
    locator.thProjectTreeUIController.expandedTH2ScrapIds.clear();
    locator.mpGeneralController.mainWindow.setSidebarCollapsed(false);
    project = TH2TreeTestProject.create(
      aContents: _aContents,
      bContents: _bContents,
    );
    project.write('cave.th', _caveContents);
    addTearDown(project.delete);
  });

  tearDown(() {
    controller.closeProject();
    locator.mpGeneralController.reset();
  });

  Finder byKey(String key) => find.byKey(ValueKey<String>(key));

  Finder field(int position) => byKey('MPJoinDialogField|$position');

  String textOf(WidgetTester tester, int position) =>
      tester.widget<TextField>(field(position)).controller!.text;

  bool isJoinEnabled(WidgetTester tester) =>
      tester.widget<ButtonStyleButton>(byKey('MPJoinDialogJoin')).onPressed !=
      null;

  String? textAt(WidgetTester tester, String key) =>
      tester.any(byKey(key)) ? tester.widget<Text>(byKey(key)).data : null;

  Future<void> type(WidgetTester tester, int position, String text) async {
    await tester.enterText(field(position), text);
    await tester.pump();
  }

  T findNode<T extends THProjectNode>() {
    T? found;

    void visit(THProjectNode node) {
      if ((found == null) && (node is T)) {
        found = node;
      }
      node.children.forEach(visit);
    }

    visit(controller.projectRootNode!);

    return found!;
  }

  group('MPJoinDialogWidget', () {
    late List<(MPJoinRequest, THProjectCommandPlace)> applied;

    Future<void> showDialogUnderTest(
      WidgetTester tester, {
      Set<String> initial = const <String>{},
      Future<THJoinIndex?>? loading,
      THProjectCommandStatus status = THProjectCommandStatus.added,
    }) async {
      applied = <(MPJoinRequest, THProjectCommandPlace)>[];

      final THJoinIndex? index = await tester.runAsync<THJoinIndex?>(() async {
        await controller.openProject(project.configPath);

        return controller.joinIndex();
      });

      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: MPJoinDialogWidget(
              loadIndex: () => loading ?? Future<THJoinIndex?>.value(index),
              isInitial: (THJoinObject object) =>
                  initial.contains(object.fullName),
              placesFor: (List<THJoinEntry> entries) =>
                  THJoinAux.candidatePlaces(
                    entries: entries,
                    root: controller.projectRootNode,
                  ),
              planFor: (MPJoinRequest request, THProjectCommandPlace place) =>
                  controller.planJoin(
                    entries: request.entries,
                    place: place,
                    isSmooth: request.isSmooth,
                    count: request.count,
                  ),
              apply:
                  (MPJoinRequest request, THProjectCommandPlace place) async {
                    applied.add((request, place));

                    return status;
                  },
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('shows progress while the drawings are read, then says when '
        'the project changed meanwhile', (WidgetTester tester) async {
      final Completer<THJoinIndex?> completer = Completer<THJoinIndex?>();

      await showDialogUnderTest(tester, loading: completer.future);

      expect(byKey('MPJoinDialogLoading'), findsOneWidget);
      expect(field(0), findsNothing);
      expect(isJoinEnabled(tester), isFalse);

      completer.complete(null);
      await tester.pump();
      await tester.pump();

      expect(byKey('MPJoinDialogLoading'), findsNothing);
      expect(byKey('MPJoinDialogError'), findsOneWidget);
      expect(isJoinEnabled(tester), isFalse);
    });

    testWidgets('previews the line and joins with the chosen line points', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester, initial: <String>{'w1@cave'});

      expect(textOf(tester, 0), 'w1@cave');
      expect(textOf(tester, 1), isEmpty);
      expect(isJoinEnabled(tester), isFalse);

      await type(tester, 1, 'v1');

      expect(
        textAt(tester, 'MPJoinDialogPreview'),
        contains('"join w1 v1" to cave.th'),
      );

      await tester.tap(byKey('MPJoinDialogLinePoint|0'));
      await tester.pumpAndSettle();

      /// The nearest end, the first and last points and the line's mark.
      expect(find.text('Nearest end'), findsWidgets);
      expect(find.text('First point'), findsOneWidget);
      expect(find.text('low'), findsOneWidget);
      await tester.tap(find.text('Last point').last);
      await tester.pumpAndSettle();

      expect(textOf(tester, 0), 'w1@cave:end');

      await tester.tap(byKey('MPJoinDialogSmooth'));
      await tester.pumpAndSettle();

      expect(
        textAt(tester, 'MPJoinDialogPreview'),
        contains('"join w1:end v1 -smooth off" to cave.th'),
      );
      expect(isJoinEnabled(tester), isTrue);

      await tester.tap(byKey('MPJoinDialogJoin'));
      await tester.pump();

      expect(applied, hasLength(1));
      expect(applied.single.$1.isSmooth, isFalse);
      expect(applied.single.$1.count, isNull);
      expect(applied.single.$2.survey, same(findNode<THSurveyNode>()));
    });

    testWidgets('the number of connections is offered for scraps only', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester);

      await type(tester, 0, 'w1');
      await type(tester, 1, 'v1');
      expect(byKey('MPJoinDialogCount'), findsNothing);

      await type(tester, 0, 'a1');
      await type(tester, 1, 'b1');
      await tester.enterText(byKey('MPJoinDialogCount'), '1');
      await tester.pump();
      expect(
        textAt(tester, 'MPJoinDialogProblem'),
        'The number of connections must be 2 or more, or empty.',
      );
      expect(isJoinEnabled(tester), isFalse);

      await tester.enterText(byKey('MPJoinDialogCount'), '3');
      await tester.pump();
      expect(
        textAt(tester, 'MPJoinDialogPreview'),
        contains('"join a1 b1 -count 3"'),
      );
      expect(isJoinEnabled(tester), isTrue);
    });

    testWidgets('says why a join is refused', (WidgetTester tester) async {
      await showDialogUnderTest(tester);

      for (final (String first, String second, String problem)
          in <(String, String, String)>[
            ('w1', '', 'Fill in at least two items.'),
            ('w1', 'w1@cave', 'The same item is named twice.'),
            ('w1', 'x2', 'The items are in scraps of different projections.'),
            ('a1', 'v1', 'A scrap can only be joined to another scrap.'),
            (
              'p1:0',
              'v1',
              'Only lines have line points: remove the ":" and what follows '
                  'it.',
            ),
            (
              'w1:nowhere',
              'v1',
              "A line doesn't have the line point chosen for it.",
            ),
          ]) {
        await type(tester, 0, first);
        await type(tester, 1, second);

        expect(textAt(tester, 'MPJoinDialogProblem'), problem);
        expect(isJoinEnabled(tester), isFalse);
      }
    });

    testWidgets('warns about unknown items, misread points and lines Therion '
        'already joins', (WidgetTester tester) async {
      await showDialogUnderTest(tester);

      await type(tester, 0, 'nowhere@other');
      await type(tester, 1, 'v1');
      expect(
        find.text("Not found in the project's drawings: written as typed."),
        findsOneWidget,
      );
      expect(
        textAt(tester, 'MPJoinDialogPreview'),
        contains('"join nowhere@other v1@cave"'),
      );

      await type(tester, 0, 'w2:low');
      expect(find.textContaining('Therion 6.3.4 and earlier'), findsOneWidget);
      await type(tester, 0, 'w2:end');
      expect(find.textContaining('Therion 6.3.4 and earlier'), findsNothing);
      expect(byKey('MPJoinDialogAutomatic'), findsNothing);

      await type(tester, 0, 'w1');
      await type(tester, 1, 'w3');
      expect(byKey('MPJoinDialogAutomatic'), findsOneWidget);
      expect(isJoinEnabled(tester), isTrue);
    });

    testWidgets('a suggestion fills its field and goes on to the next empty '
        'one, then to Join', (WidgetTester tester) async {
      await showDialogUnderTest(tester);

      await type(tester, 0, 'w');
      expect(byKey('MPJoinDialogSuggestion|w1@cave'), findsOneWidget);
      expect(find.text('Line, a1, a.th2'), findsNWidgets(2));
      await tester.tap(byKey('MPJoinDialogSuggestion|w1@cave'));
      await tester.pumpAndSettle();

      expect(textOf(tester, 0), 'w1@cave');
      expect(tester.widget<TextField>(field(1)).focusNode!.hasFocus, isTrue);

      await type(tester, 1, 'v');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(textOf(tester, 1), 'v1@cave');
      expect(
        tester
            .widget<FilledButton>(byKey('MPJoinDialogJoin'))
            .focusNode!
            .hasFocus,
        isTrue,
      );
    });

    testWidgets('an empty field lists what can still be joined', (
      WidgetTester tester,
    ) async {
      List<String> listed() => tester
          .widgetList(
            find.byWidgetPredicate(
              (Widget widget) =>
                  (widget is ListTile) &&
                  widget.key.toString().contains('MPJoinDialogSuggestion|'),
            ),
          )
          .map(
            (Widget widget) =>
                ((widget as ListTile).title! as Text).data!.split('@').first,
          )
          .toList();

      await showDialogUnderTest(tester);
      await tester.pumpAndSettle();

      /// Everything, in project order, as many as fit.
      expect(listed().take(4), <String>['a1', 'p1', 'w1', 'w2']);

      /// Seen first with no item chosen, then again with one.
      await tester.tap(field(0));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(listed().first, 'a1');

      await type(tester, 0, 'w1');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(MPJoinDialogWidget), findsOneWidget);
      expect(listed(), isEmpty);

      await tester.tap(field(1));
      await tester.pumpAndSettle();
      expect(listed(), <String>['w3', 'v1', 'p1', 'w2']);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(textOf(tester, 1), 'v1@cave');

      /// Scraps only go with scraps of the same projection.
      await type(tester, 0, 'a1');
      await type(tester, 1, '');
      await tester.pumpAndSettle();
      expect(listed(), <String>['a2', 'b1', 'inline1']);
    });

    testWidgets('items can be added and removed, down to two', (
      WidgetTester tester,
    ) async {
      await showDialogUnderTest(tester);

      expect(byKey('MPJoinDialogRemoveItem|0'), findsNothing);

      await tester.tap(byKey('MPJoinDialogAddItem'));
      await tester.pump();
      await type(tester, 0, 'w1');
      await type(tester, 1, 'w3');
      await type(tester, 2, 'v1');
      expect(
        textAt(tester, 'MPJoinDialogPreview'),
        contains('"join w1 w3 v1"'),
      );

      await tester.tap(byKey('MPJoinDialogRemoveItem|1'));
      await tester.pump();

      expect(textOf(tester, 1), 'v1');
      expect(field(2), findsNothing);
      expect(textAt(tester, 'MPJoinDialogPreview'), contains('"join w1 v1"'));
    });

    testWidgets('names the drawings that couldn\'t be read, and stays open '
        'when the project changed', (WidgetTester tester) async {
      project.write('b.th2', th2TreeBrokenContents);
      await showDialogUnderTest(
        tester,
        initial: <String>{'w1@cave', 'w3@cave'},
        status: THProjectCommandStatus.projectChanged,
      );

      expect(
        textAt(tester, 'MPJoinDialogUnreadableFiles'),
        endsWith(': b.th2'),
      );

      await tester.tap(byKey('MPJoinDialogJoin'));
      await tester.pump();

      expect(find.byType(MPJoinDialogWidget), findsOneWidget);
      expect(byKey('MPJoinDialogError'), findsOneWidget);
    });
  });

  group('entries', () {
    late TH2FileEditController th2Controller;

    String path() => project.pathOf('a.th2');

    Finder entry(String rowID) =>
        find.byKey(ValueKey('THProjectTreeRowContextMenuJoin|$rowID'));

    Future<void> openTree(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(buildTH2TreeTestApp());
      await openTH2TreeProject(tester, project);

      void expandAll(THProjectNode node) {
        locator.thProjectTreeUIController.expand(node.id);
        node.children.forEach(expandAll);
      }

      expandAll(controller.projectRootNode!);
      await tester.pump();
      th2Controller = (await settleTH2Load(tester, path()))!;
      await settleTH2Loads(tester);
      expandTH2TreeScraps(path());
      await tester.pump();
    }

    Future<void> rightClick(WidgetTester tester, Finder row) async {
      await tester.tap(row.first, buttons: kSecondaryButton);
      await tester.pump();
      await tester.pump();
    }

    Future<void> closeMenu(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
    }

    Finder projectRow(THProjectNode node) =>
        find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}'));

    String elementRowID(THElement element) =>
        th2ElementTreeRowId(th2FilePath: path(), elementMPID: element.mpID);

    Finder elementRow(THElement element) => find.byKey(
      ValueKey('TH2ElementTreeRowWidget|${elementRowID(element)}'),
    );

    Future<void> openDialog(WidgetTester tester, String rowID) async {
      await tester.tap(entry(rowID));
      await settleTH2Tree(tester, until: () => tester.any(field(0)));
      await tester.pumpAndSettle();
    }

    testWidgets('project tree: on root, survey, .th file and .th scrap rows, '
        'writing the line into the project', (WidgetTester tester) async {
      await openTree(tester);

      final THSurveyNode survey = findNode<THSurveyNode>();

      for (final THProjectNode node in <THProjectNode>[
        controller.projectRootNode!,
        survey,
        controller.nodeByCanonicalPath(project.pathOf('cave.th'))!,
        findNode<THScrapNode>(),
      ]) {
        await rightClick(tester, projectRow(node));
        expect(entry(node.id), findsOneWidget, reason: node.id);
        await closeMenu(tester);
      }

      await rightClick(tester, projectRow(survey));
      await openDialog(tester, survey.id);
      expect(textOf(tester, 0), isEmpty);

      await type(tester, 0, 'w1:end');
      await type(tester, 1, 'v1:0');
      await tester.tap(byKey('MPJoinDialogJoin'));
      await settleTH2Tree(
        tester,
        until: () => !tester.any(find.byType(MPJoinDialogWidget)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MPJoinDialogWidget), findsNothing);
      expect(
        controller.textContentSnapshot(project.pathOf('cave.th')).content,
        contains('  join w1:end v1:0\nendsurvey\n'),
      );
    });

    testWidgets('project tree: from a scrap written in a .th file, the '
        'dialog starts with it', (WidgetTester tester) async {
      await openTree(tester);

      final THScrapNode scrap = findNode<THScrapNode>();

      await rightClick(tester, projectRow(scrap));
      await openDialog(tester, scrap.id);

      expect(textOf(tester, 0), 'inline1@cave');
      expect(textOf(tester, 1), isEmpty);
    });

    testWidgets('element tree: from scraps, points and lines, the dialog '
        'starts with them, with a new id for one without it', (
      WidgetTester tester,
    ) async {
      await openTree(tester);

      final List<THPoint> points = th2Controller.th2File.elements.values
          .whereType<THPoint>()
          .toList();
      final THLine line = th2Controller.th2File.elements.values
          .whereType<THLine>()
          .first;
      final THScrap scrap = th2Controller.th2File.elements.values
          .whereType<THScrap>()
          .first;

      for (final (THElement element, String name) in <(THElement, String)>[
        (scrap, 'a1@cave'),
        (points[0], 'p1@cave'),
        (points[1], 'a1-point1@cave'),
        (line, 'w1@cave'),
      ]) {
        await rightClick(tester, elementRow(element));
        await openDialog(tester, elementRowID(element));

        expect(textOf(tester, 0), name);
        expect(textOf(tester, 1), isEmpty);

        /// The suggestions of the empty field cover the button.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await tester.tap(byKey('MPJoinDialogCancel'));
        await tester.pumpAndSettle();
        expect(find.byType(MPJoinDialogWidget), findsNothing);
      }
    });
  });
}
