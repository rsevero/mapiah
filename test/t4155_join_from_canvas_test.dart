// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_command_option_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_join_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const String _aContents =
    'encoding utf-8\n'
    'scrap a1 -projection plan\n'
    '  point 1 1 blocks\n'
    '  line wall\n'
    '    0 0\n'
    '    10 0\n'
    '  endline\n'
    '  line wall -id w2\n'
    '    0 9\n'
    '    10 9\n'
    '  endline\n'
    '  line border -id b2\n'
    '    0 0\n'
    '    5 5\n'
    '    9 0\n'
    '    0 0\n'
    '  endline\n'
    '  area water\n'
    '    b2\n'
    '  endarea\n'
    'endscrap\n';

const String _bContents =
    'encoding utf-8\n'
    'scrap b1 -projection plan\n'
    '  line wall -id v1\n'
    '    50 0\n'
    '    60 0\n'
    '  endline\n'
    'endscrap\n';

/// The canvas's _Join…_ button, and the ids it creates. See
/// `docs/plans/2026-12-22-join-command.md`, phase 4.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController projectController = locator.thProjectController;
  late TH2TreeTestProject project;
  late TH2FileEditController controller;

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    projectController.closeProject();
    locator.mpGeneralController.reset();
    locator.thProjectTreeUIController.setFilterText('');
    locator.thProjectTreeUIController.expandedNodeIds.clear();
    locator.thProjectTreeUIController.expandedTH2ScrapIds.clear();
    project = TH2TreeTestProject.create(
      aContents: _aContents,
      bContents: _bContents,
    );
    addTearDown(project.delete);
  });

  tearDown(() {
    projectController.closeProject();
    locator.mpGeneralController.reset();
  });

  Finder byKey(String key) => find.byKey(ValueKey<String>(key));

  Finder field(int position) => byKey('MPJoinDialogField|$position');

  String textOf(WidgetTester tester, int position) =>
      tester.widget<TextField>(field(position)).controller!.text;

  List<T> elements<T extends THElement>() =>
      controller.th2File.elements.values.whereType<T>().toList();

  String caveContent() =>
      projectController.textContentSnapshot(project.pathOf('cave.th')).content;

  Finder joinButton() => find.byTooltip(MPShortcut.join.tooltip('Join…'));

  bool isJoinButtonEnabled(WidgetTester tester) =>
      tester
          .widget<FloatingActionButton>(
            find.ancestor(
              of: find.byIcon(Icons.link),
              matching: find.byType(FloatingActionButton),
            ),
          )
          .onPressed !=
      null;

  Future<void> openCanvas(WidgetTester tester, {bool inProject = true}) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTH2TreeTestApp());

    if (inProject) {
      await openTH2TreeProject(tester, project);
    }

    await tester.runAsync(
      () => locator.mpGeneralController
          .getTH2FileEditController(filename: project.pathOf('a.th2'))
          .load(),
    );
    locator.mpGeneralController.addFileTab(project.pathOf('a.th2'));
    await tester.pump();
    controller = (await settleTH2Load(tester, project.pathOf('a.th2')))!;
    await tester.pumpAndSettle();
  }

  Future<void> select(WidgetTester tester, List<THElement> selected) async {
    controller.setActiveScrapByChildElement(selected.first);
    controller.selectionController.setSelectedElements(
      selected,
      setState: true,
    );
    await tester.pumpAndSettle();
  }

  Future<void> openDialog(WidgetTester tester) async {
    await tester.tap(joinButton());
    await settleTH2Tree(tester, until: () => tester.any(field(0)));
    await tester.pumpAndSettle();
  }

  Future<void> join(WidgetTester tester) async {
    await tester.tap(byKey('MPJoinDialogJoin'));
    await settleTH2Tree(
      tester,
      until: () => !tester.any(find.byType(MPJoinDialogWidget)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('enabled for points and lines only, from one', (
    WidgetTester tester,
  ) async {
    await openCanvas(tester);

    await select(tester, <THElement>[elements<THLine>().first]);
    expect(isJoinButtonEnabled(tester), isTrue);

    await select(tester, <THElement>[
      elements<THPoint>().first,
      elements<THLine>().first,
    ]);
    expect(isJoinButtonEnabled(tester), isTrue);

    await select(tester, <THElement>[
      elements<THLine>().first,
      elements<THArea>().first,
    ]);
    expect(isJoinButtonEnabled(tester), isFalse);
  });

  testWidgets('disabled for a file that isn\'t in a project', (
    WidgetTester tester,
  ) async {
    await openCanvas(tester, inProject: false);
    await select(tester, <THElement>[elements<THLine>().first]);

    expect(isJoinButtonEnabled(tester), isFalse);
  });

  testWidgets('joins the selected line with one of another scrap, creating '
      'its id as an undo step of its own', (WidgetTester tester) async {
    await openCanvas(tester);
    await select(tester, <THElement>[elements<THLine>().first]);
    await openDialog(tester);

    expect(textOf(tester, 0), 'a1-line1@cave');
    expect(
      find.text('It has no ID yet: it gets this one when you join.'),
      findsOneWidget,
    );

    await tester.enterText(field(1), 'v1');
    await tester.pump();
    expect(
      tester.widget<Text>(byKey('MPJoinDialogPreview')).data,
      contains('"join a1-line1 v1" to cave.th'),
    );
    expect(MPCommandOptionAux.getID(elements<THLine>().first), isNull);

    await join(tester);

    expect(find.byType(MPJoinDialogWidget), findsNothing);
    expect(caveContent(), contains('  join a1-line1 v1\nendsurvey\n'));
    expect(MPCommandOptionAux.getID(elements<THLine>().first), 'a1-line1');

    controller.undo();
    await tester.pumpAndSettle();

    expect(MPCommandOptionAux.getID(elements<THLine>().first), isNull);
    expect(caveContent(), contains('  join a1-line1 v1\n'));
  });

  testWidgets('creates only the ids the line names, and none when '
      'cancelled', (WidgetTester tester) async {
    await openCanvas(tester);

    final List<THElement> selected = <THElement>[
      elements<THPoint>().first,
      elements<THLine>()[0],
      elements<THLine>()[1],
    ];

    await select(tester, selected);
    await openDialog(tester);
    expect(
      <String>[for (int i = 0; i < 3; i++) textOf(tester, i)],
      <String>['a1-point1@cave', 'a1-line1@cave', 'w2@cave'],
    );
    await tester.tap(byKey('MPJoinDialogCancel'));
    await tester.pumpAndSettle();

    expect(MPCommandOptionAux.getID(elements<THPoint>().first), isNull);
    expect(MPCommandOptionAux.getID(elements<THLine>().first), isNull);
    expect(caveContent(), isNot(contains('join')));

    await openDialog(tester);
    await tester.tap(byKey('MPJoinDialogRemoveItem|0'));
    await tester.pump();
    await join(tester);

    expect(caveContent(), contains('  join a1-line1 w2\n'));
    expect(MPCommandOptionAux.getID(elements<THPoint>().first), isNull);
    expect(MPCommandOptionAux.getID(elements<THLine>().first), 'a1-line1');
  });

  testWidgets('writes nothing when a planned id was taken meanwhile', (
    WidgetTester tester,
  ) async {
    await openCanvas(tester);
    await select(tester, <THElement>[
      elements<THLine>()[0],
      elements<THLine>()[1],
    ]);
    await openDialog(tester);

    /// As from another window, while the dialog is open.
    controller.elementEditController.prepareCreateTHIDs(
      mpIDs: <int>[elements<THLine>().first.mpID],
    );
    await tester.tap(byKey('MPJoinDialogJoin'));
    await tester.pumpAndSettle();

    expect(byKey('MPJoinDialogError'), findsOneWidget);
    expect(caveContent(), isNot(contains('join')));
  });
}
