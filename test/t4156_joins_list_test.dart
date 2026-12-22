// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_written_join_aux.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_data/th_join.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_edit_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_entry.dart';
import 'package:mapiah/src/elements/th_station_index/th_join_index.dart';
import 'package:mapiah/src/elements/th_station_index/th_project_command_place.dart';
import 'package:mapiah/src/elements/th_station_index/th_written_join.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_join_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_joins_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

/// `gone@inner` names nothing: only `other` has an `inner` with a `gone`.
const String _caveContents =
    'survey cave\n'
    '  input a.th2\n'
    '  survey side\n'
    '    input b.th2\n'
    '    join v1:end v2 # inside side\n'
    '  endsurvey\n'
    '\tjoin w1 v1@side:0 -id j1 -smooth on -count 2  # walls\n'
    '  join gone@inner \\\n'
    '    w1\n'
    '  centreline\n'
    '  endcentreline\n'
    'endsurvey\n'
    'survey other\n'
    '  survey inner\n'
    '    input c.th2\n'
    '  endsurvey\n'
    'endsurvey\n'
    'join w1@cave gone@inner.other\n';

String _drawing(String scrap, List<String> lines) =>
    'encoding utf-8\n'
    'scrap $scrap -projection plan\n'
    '${<String>[for (final String line in lines) '  line wall -id $line\n    0 0\n    10 0\n  endline\n'].join()}'
    'endscrap\n';

/// Listing, editing and removing the project's `join` lines. See
/// `docs/plans/2026-12-22-join-command.md`, phase 5.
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
    locator.mpGeneralController.mainWindow.setSidebarCollapsed(false);
    project = TH2TreeTestProject.create(
      aContents: _drawing('a1', <String>['w1', 'w2']),
      bContents: _drawing('b1', <String>['v1', 'v2']),
    );
    project.write('c.th2', _drawing('c1', <String>['gone']));
    project.write('cave.th', _caveContents);
    addTearDown(project.delete);
  });

  tearDown(() {
    controller.closeProject();
    locator.mpGeneralController.reset();
  });

  String content() => controller
      .textContentSnapshot(
        THProjectPathResolver.canonicalize(project.pathOf('cave.th')),
      )
      .content;

  THSurveyNode surveyNode(String id) {
    THSurveyNode? found;

    void visit(THProjectNode node) {
      if ((node is THSurveyNode) && (node.survey.surveyId == id)) {
        found ??= node;
      }
      node.children.forEach(visit);
    }

    visit(controller.projectRootNode!);

    return found!;
  }

  List<String> summary(List<THWrittenJoin> joins) => joins
      .map(
        (THWrittenJoin written) =>
            '${written.join.lineNumber} ${written.namespace.join('.')}: '
            '${written.join.items.join(' ')}',
      )
      .toList();

  THWrittenJoin joinAt(int lineNumber) => controller.writtenJoins().singleWhere(
    (THWrittenJoin written) => written.join.lineNumber == lineNumber,
  );

  group('options', () {
    THJoin joinWith(List<String> options) =>
        THJoin(items: const [], rawOptions: options);

    test('are read as Therion does, the last one winning', () {
      expect(joinWith(<String>[]).isSmooth, isTrue);
      expect(joinWith(<String>['-smooth', 'off']).isSmooth, isFalse);
      expect(joinWith(<String>['-count', '2', '-count', '3']).rawCount, '3');
      expect(joinWith(<String>['-id', '-count']).rawCount, isNull);
    });

    test('keep what does not change as it is written', () {
      final THJoin join = joinWith(<String>[
        '-smooth',
        'on',
        '-title',
        'a',
        'b',
        '-count',
        '2',
      ]);

      expect(join.optionsWith(isSmooth: true, count: 2), join.rawOptions);
      expect(join.optionsWith(isSmooth: false, count: null), <String>[
        '-title',
        'a',
        'b',
        '-smooth',
        'off',
      ]);
      expect(
        joinWith(<String>[]).optionsWith(isSmooth: true, count: 4),
        <String>['-count', '4'],
      );
    });
  });

  group('THProjectController', () {
    test('lists the joins of the project or of a survey', () async {
      await controller.openProject(project.configPath);

      expect(
        summary(controller.writtenJoins()),
        unorderedEquals(<String>[
          '5 side.cave: v1:end v2',
          '7 cave: w1 v1@side:0',
          '8 cave: gone@inner w1',
          '18 : w1@cave gone@inner.other',
        ]),
      );
      expect(
        summary(controller.writtenJoins(survey: surveyNode('side'))),
        <String>['5 side.cave: v1:end v2'],
      );
      expect(controller.writtenJoins(survey: surveyNode('other')), isEmpty);
    });

    test('edits a line in its place, keeping the rest of it', () async {
      await controller.openProject(project.configPath);

      final THJoinIndex index = (await controller.joinIndex())!;
      final THWrittenJoin written = joinAt(7);
      final List<THJoinEntry> entries = THWrittenJoinAux.entriesOf(
        written,
        index,
      );

      expect(
        entries.map((THJoinEntry entry) => entry.object?.fullName),
        <String>['w1@cave', 'v1@side.cave'],
      );

      final THProjectCommandStatus status = await controller.editJoin(
        written: written,
        entries: <THJoinEntry>[
          entries.last,
          THJoinEntry.known(index.objectByFullName('w2@cave')!, mark: 'end'),
        ],
        isSmooth: false,
        count: 2,
      );

      expect(status, THProjectCommandStatus.added);
      expect(
        content(),
        _caveContents.replaceFirst(
          '\tjoin w1 v1@side:0 -id j1 -smooth on -count 2  # walls\n',
          '\tjoin v1@side:0 w2:end -id j1 -count 2 -smooth off  # walls\n',
        ),
      );
    });

    test('keeps an item it can\'t find as written, and writes a continued '
        'line as one', () async {
      await controller.openProject(project.configPath);

      final THJoinIndex index = (await controller.joinIndex())!;
      final THWrittenJoin written = joinAt(8);
      final List<THJoinEntry> entries = THWrittenJoinAux.entriesOf(
        written,
        index,
      );

      expect(entries.first.object, isNull);
      await controller.editJoin(
        written: written,
        entries: entries,
        isSmooth: false,
        count: null,
      );

      expect(
        content(),
        _caveContents.replaceFirst(
          '  join gone@inner \\\n    w1\n',
          '  join gone@inner w1 -smooth off\n',
        ),
      );
    });

    test('moves a line with an item outside its survey to where it can name '
        'them all', () async {
      await controller.openProject(project.configPath);

      final THJoinIndex index = (await controller.joinIndex())!;
      final THWrittenJoin written = joinAt(5);

      expect(
        await controller.editJoin(
          written: written,
          entries: <THJoinEntry>[
            THWrittenJoinAux.entriesOf(written, index).first,
            THJoinEntry.known(index.objectByFullName('w1@cave')!),
          ],
          isSmooth: true,
          count: null,
        ),
        THProjectCommandStatus.added,
      );
      expect(
        content(),
        _caveContents
            .replaceFirst('    join v1:end v2 # inside side\n', '')
            .replaceFirst(
              '  endcentreline\nendsurvey\n',
              '  endcentreline\n'
                  '  join v1@side:end w1 # inside side\nendsurvey\n',
            ),
      );
    });

    test('previews the number the moved line gets, also when it goes above '
        'the old one', () async {
      await controller.openProject(project.configPath);

      final THJoinIndex index = (await controller.joinIndex())!;

      for (final (int lineNumber, List<String> names) in <(int, List<String>)>[
        (5, <String>['v1@side.cave', 'w1@cave']),
        (5, <String>['w1@cave', 'gone@inner.other']),
      ]) {
        final THJoinEditPlan plan = controller.planJoinEdit(
          written: joinAt(lineNumber),
          entries: names
              .map(
                (String name) =>
                    THJoinEntry.known(index.objectByFullName(name)!),
              )
              .toList(),
          isSmooth: true,
          count: null,
        )!;

        expect(plan.movedTo, isNotNull);
        expect(plan.leftFile, isNull);
        expect(plan.newContent.split('\n')[plan.lineNumber - 1], plan.line);
        expect(
          'join'.allMatches(plan.newContent).length,
          'join'.allMatches(_caveContents).length,
        );
      }

      /// From the second survey to one above it.
      project.write(
        'cave.th',
        _caveContents.replaceFirst(
          '    input c.th2\n',
          '    input c.th2\n    join gone gone:end\n',
        ),
      );
      await controller.openProject(project.configPath);

      final THJoinIndex newIndex = (await controller.joinIndex())!;
      final THJoinEditPlan plan = controller.planJoinEdit(
        written: joinAt(16),
        entries: <THJoinEntry>[
          THJoinEntry.known(newIndex.objectByFullName('v1@side.cave')!),
          THJoinEntry.known(newIndex.objectByFullName('v2@side.cave')!),
        ],
        isSmooth: true,
        count: null,
      )!;

      expect(plan.line, '    join v1 v2');
      expect(plan.lineNumber, 6);
      expect(plan.newContent.split('\n')[5], plan.line);
      expect(plan.newContent, isNot(contains('join gone gone:end')));
    });

    test('names an item it can\'t find again from the new place', () async {
      await controller.openProject(project.configPath);

      final THJoinIndex index = (await controller.joinIndex())!;
      final THJoinEditPlan plan = controller.planJoinEdit(
        written: joinAt(5),
        entries: <THJoinEntry>[
          THJoinEntry.typed('lost@deep:end'),
          THJoinEntry.known(index.objectByFullName('w1@cave')!),
        ],
        isSmooth: true,
        count: null,
      )!;

      expect(plan.line, '  join lost@deep.side:end w1 # inside side');
    });

    test('moves a line to another file as an edit of both', () async {
      project.write(
        'side.th',
        'survey side\n  input b.th2\n  join v1 v2\nendsurvey\n',
      );
      project.write(
        'cave.th',
        'survey cave\n  input a.th2\n  input side.th\nendsurvey\n',
      );
      await controller.openProject(project.configPath);

      final THJoinIndex index = (await controller.joinIndex())!;

      expect(
        await controller.editJoin(
          written: joinAt(3),
          entries: <THJoinEntry>[
            THJoinEntry.known(index.objectByFullName('v1@side.cave')!),
            THJoinEntry.known(index.objectByFullName('w1@cave')!),
          ],
          isSmooth: true,
          count: null,
        ),
        THProjectCommandStatus.added,
      );
      expect(
        content(),
        'survey cave\n  input a.th2\n  input side.th\n'
        '  join v1@side w1\nendsurvey\n',
      );
      expect(
        controller
            .textContentSnapshot(
              THProjectPathResolver.canonicalize(project.pathOf('side.th')),
            )
            .content,
        'survey side\n  input b.th2\nendsurvey\n',
      );
      expect(summary(controller.writtenJoins()), <String>[
        '4 cave: v1@side w1',
      ]);
    });

    test('removes a line with those it continues on, but not one that '
        'changed since it was listed', () async {
      await controller.openProject(project.configPath);

      final THWrittenJoin continued = joinAt(8);
      final THWrittenJoin last = joinAt(18);

      expect(await controller.removeJoin(continued), isTrue);

      final String expected = _caveContents.replaceFirst(
        '  join gone@inner \\\n    w1\n',
        '',
      );

      expect(content(), expected);

      /// Two lines higher now.
      expect(await controller.removeJoin(last), isFalse);
      expect(content(), expected);
      expect(await controller.removeJoin(joinAt(16)), isTrue);
      expect(content(), isNot(contains('join w1@cave')));
      expect(File(project.pathOf('cave.th')).readAsStringSync(), _caveContents);
    });

    test('keeps CRLF line endings', () async {
      final String crlf = _caveContents.replaceAll('\n', '\r\n');

      project.write('cave.th', crlf);
      await controller.openProject(project.configPath);
      expect(await controller.removeJoin(joinAt(8)), isTrue);
      expect(
        content(),
        crlf.replaceFirst('  join gone@inner \\\r\n    w1\r\n', ''),
      );
    });
  });

  group('dialog', () {
    Finder byKey(String key) => find.byKey(ValueKey<String>(key));

    Future<void> open(WidgetTester tester, {String? survey}) async {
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
      await settleTH2Loads(tester);

      final THProjectNode node = (survey == null)
          ? controller.projectRootNode!
          : surveyNode(survey);

      await tester.tap(
        find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}')).first,
        buttons: kSecondaryButton,
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(
        find.byKey(ValueKey('THProjectTreeRowContextMenuJoins|${node.id}')),
      );
      await tester.pumpAndSettle();
    }

    String fieldText(WidgetTester tester, int position) => tester
        .widget<TextField>(byKey('MPJoinDialogField|$position'))
        .controller!
        .text;

    testWidgets('edits a line, and shows it changed', (
      WidgetTester tester,
    ) async {
      await open(tester);

      expect(find.text('Joins of the project'), findsOneWidget);

      final int index = controller.writtenJoins().indexWhere(
        (THWrittenJoin written) => written.join.lineNumber == 8,
      );

      await tester.tap(byKey('MPJoinsDialogEdit|$index'));
      await settleTH2Tree(
        tester,
        until: () => tester.any(byKey('MPJoinDialogField|0')),
      );
      await tester.pumpAndSettle();

      expect(find.text('Edit join'), findsOneWidget);
      expect(byKey('MPJoinDialogPlace'), findsNothing);
      expect(fieldText(tester, 0), 'gone@inner');
      expect(fieldText(tester, 1), 'w1@cave');
      expect(
        tester.widget<Text>(byKey('MPJoinDialogPreview')).data,
        'Changes line 8 of cave.th to "join gone@inner w1".',
      );

      await tester.enterText(byKey('MPJoinDialogField|1'), 'w2@cave');
      await tester.pump();
      await tester.tap(byKey('MPJoinDialogJoin'));
      await settleTH2Tree(
        tester,
        until: () => !tester.any(find.byType(MPJoinDialogWidget)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MPJoinsDialogWidget), findsOneWidget);
      expect(find.text('gone@inner w2'), findsOneWidget);
      expect(content(), contains('  join gone@inner w2\n  centreline\n'));
    });

    testWidgets('Esc in a field closes its list, then the dialog', (
      WidgetTester tester,
    ) async {
      await open(tester, survey: 'side');
      await tester.tap(byKey('MPJoinsDialogEdit|0'));
      await settleTH2Tree(
        tester,
        until: () => tester.any(byKey('MPJoinDialogField|0')),
      );
      await tester.pumpAndSettle();
      await tester.tap(byKey('MPJoinDialogField|1'));
      await tester.enterText(byKey('MPJoinDialogField|1'), '');
      await tester.pumpAndSettle();
      expect(byKey('MPJoinDialogSuggestion|w1@cave'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(byKey('MPJoinDialogSuggestion|w1@cave'), findsNothing);
      expect(find.byType(MPJoinDialogWidget), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(MPJoinDialogWidget), findsNothing);
      expect(find.byType(MPJoinsDialogWidget), findsOneWidget);
    });

    testWidgets('says that an edited line moves', (WidgetTester tester) async {
      await open(tester, survey: 'side');
      await tester.tap(byKey('MPJoinsDialogEdit|0'));
      await settleTH2Tree(
        tester,
        until: () => tester.any(byKey('MPJoinDialogField|0')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(byKey('MPJoinDialogField|1'), 'w1@cave');
      await tester.pump();

      expect(
        tester.widget<Text>(byKey('MPJoinDialogPreview')).data,
        'An item is outside the survey the line is in, so the line moves to '
        'line 11 of cave.th, as "join v1@side:end w1 # inside side". New '
        'place: Inside survey cave (cave.th).',
      );
      await tester.tap(byKey('MPJoinDialogJoin'));
      await settleTH2Tree(
        tester,
        until: () => !tester.any(find.byType(MPJoinDialogWidget)),
      );
      await tester.pumpAndSettle();

      expect(byKey('MPJoinsDialogNone'), findsOneWidget);
      expect(content(), contains('  join v1@side:end w1 # inside side\n'));
    });

    testWidgets('removes the lines of a survey, and shows a line in its '
        'file', (WidgetTester tester) async {
      await open(tester, survey: 'side');

      expect(find.text('Joins of survey side'), findsOneWidget);
      await tester.tap(byKey('MPJoinsDialogRemove|0'));
      await settleTH2Tree(
        tester,
        until: () => tester.any(byKey('MPJoinsDialogNone')),
      );
      await tester.pumpAndSettle();

      expect(byKey('MPJoinsDialogNone'), findsOneWidget);
      expect(find.textContaining('The line was removed.'), findsOneWidget);
      expect(content(), isNot(contains('# inside side')));

      await tester.tap(byKey('MPJoinsDialogClose'));
      await tester.pumpAndSettle();
      await open(tester);
      await tester.tap(byKey('MPJoinsDialogJoin|0'));
      await tester.pumpAndSettle();

      expect(find.byType(MPJoinsDialogWidget), findsNothing);
      expect(
        locator.mpGeneralController.mainWindow.openFileOrder,
        contains(endsWith('cave.th')),
      );
    });
  });
}
