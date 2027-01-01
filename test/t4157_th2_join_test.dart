// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_directory_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_rename_plan.dart';
import 'package:mapiah/src/elements/th_station_index/th_written_join.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';
import 'package:material_ui/material_ui.dart';

import 'auxiliary/th2_unreadable_file_test_aux.dart';
import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const String _joinInScrap = '  JOIN  w1:end "w2" -smooth off   # inside';
const String _joinInFile = 'join w1 v1@side:0';

const String _aContents =
    'encoding utf-8\n'
    'scrap a1 -projection plan\n'
    '  line wall -id w1\n'
    '    0 0\n'
    '    10 0\n'
    '  endline\n'
    '$_joinInScrap\n'
    '\n'
    '  line wall -id w2\n'
    '    10 0\n'
    '    20 0\n'
    '  endline\n'
    'endscrap\n'
    '$_joinInFile\n';

const String _bContents =
    'encoding utf-8\n'
    'scrap b1 -projection plan\n'
    '  line wall -id v1\n'
    '    0 0\n'
    '    10 0\n'
    '  endline\n'
    'endscrap\n';

const String _caveContents =
    'survey cave\n'
    '  input a.th2\n'
    '  survey side\n'
    '    input b.th2\n'
    '  endsurvey\n'
    '  join w1 w2\n'
    'endsurvey\n';

/// `join` lines in `.th2` files. See
/// `docs/plans/2026-12-22-join-command.md`, phase 6.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late TH2TreeTestProject project;

  setUp(() async {
    TH2UnreadableFileTestAux.install();
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    controller.closeProject();
    locator.mpGeneralController.reset();
    locator.thProjectTreeUIController.setFilterText('');
    locator.thProjectTreeUIController.expandedNodeIds.clear();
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

  Future<(TH2File, bool, List<String>)> parse(String contents) =>
      TH2FileParser().parse('t4157.th2', contents: contents);

  String written(TH2File file, {bool isOriginal = true}) =>
      TH2FileWriter().serialize(
        file,
        includeEmptyLines: true,
        useOriginalRepresentation: isOriginal,
      );

  List<TH2Join> joinsOf(TH2File file) =>
      file.elements.values.whereType<TH2Join>().toList();

  TH2FileEditController fileController(String name) =>
      locator.mpGeneralController.getTH2FileEditController(
        filename: th2NodeOf(project, name).absolutePath,
      );

  group('file', () {
    test('keeps join lines as they are written', () async {
      final (TH2File file, bool isOk, List<String> errors) = await parse(
        _aContents,
      );

      expect(errors, isEmpty);
      expect(isOk, isTrue);
      expect(joinsOf(file).map((TH2Join join) => join.arguments), <String>[
        'w1:end "w2" -smooth off',
        'w1 v1@side:0',
      ]);
      expect(joinsOf(file).first.sameLineComment, 'inside');
      expect(written(file), _aContents);
      expect(
        written(file, isOriginal: false),
        contains(
          '  join w1:end "w2" -smooth off # inside'
          '${MPDirectoryAux.getDefaultLineEnding()}',
        ),
      );
    });

    test('survives a trip through a map', () async {
      final TH2Join join = joinsOf((await parse(_aContents)).$1).first;

      expect(THElement.fromMap(join.toMap()), join);
    });

    test('refuses what Therion stops at, and longer words', () async {
      for (final String line in <String>[
        'join',
        'join w1',
        'join w1 -smooth off',
        'joint w1 w2',
      ]) {
        final (TH2File file, bool isOk, _) = await parse(
          _aContents.replaceFirst(_joinInFile, line),
        );

        expect(isOk, isFalse, reason: line);
        expect(joinsOf(file), hasLength(1), reason: line);
      }
    });

    test('changes only the words asked for', () async {
      final TH2Join join = joinsOf((await parse(_aContents)).$1).first;

      expect(
        join.withWords(<int, String>{1: 'w3@x'}).arguments,
        'w1:end w3@x -smooth off',
      );
    });
  });

  group('project', () {
    test('lists them with their survey and line', () async {
      await controller.openProject(project.configPath);

      final ({List<THWrittenJoin> joins, List<String> unreadablePaths}) found =
          await controller.writtenTH2Joins();

      expect(found.unreadablePaths, isEmpty);
      expect(
        found.joins.map(
          (THWrittenJoin join) =>
              '${join.join.lineNumber} ${join.namespace.join('.')}: '
              '${join.join.items.join(' ')} ${join.isReadOnly}',
        ),
        <String>['7 cave: w1:end w2 true', '14 cave: w1 v1@side:0 true'],
      );
      expect(controller.writtenJoins(), hasLength(1));
    });

    test('names the files it cannot read', () async {
      project.write('b.th2', TH2UnreadableFileTestAux.contents);
      await controller.openProject(project.configPath);

      final ({List<THWrittenJoin> joins, List<String> unreadablePaths}) found =
          await controller.writtenTH2Joins();

      expect(found.joins, hasLength(2));
      expect(found.unreadablePaths, <String>[
        th2NodeOf(project, 'b.th2').absolutePath,
      ]);
      expect((await controller.joinIndex())!.unreadablePaths, <String>[
        th2NodeOf(project, 'b.th2').absolutePath,
      ]);
    });

    test('a rename names the file it cannot read', () async {
      project.write('b.th2', TH2UnreadableFileTestAux.contents);
      await controller.openProject(project.configPath);

      final THSurveyRenameResult result = await controller.renameSurvey(
        surveyFullPath: <String>['side', 'cave'],
        newName: 'east',
      );

      expect(result.status, THNameRenameStatus.th2NotLoaded);
      expect(result.filePath, th2NodeOf(project, 'b.th2').absolutePath);
    });

    test('renaming a survey changes them, and undo restores them', () async {
      await controller.openProject(project.configPath);

      final THSurveyRenameResult result = await controller.renameSurvey(
        surveyFullPath: <String>['side', 'cave'],
        newName: 'east',
      );

      expect(result.status, THNameRenameStatus.renamed);

      final TH2FileEditController edited = fileController('a.th2');

      expect(
        written(edited.th2File),
        _aContents.replaceFirst('v1@side:0', 'v1@east:0'),
      );
      edited.undo();
      expect(written(edited.th2File), _aContents);
      edited.redo();
      expect(written(edited.th2File), contains('join w1 v1@east:0\n'));
    });

    test('a duplicated scrap leaves them out; a cut one keeps them', () async {
      await controller.openProject(project.configPath);

      final TH2FileEditController edited = fileController('a.th2');

      await edited.load();
      edited.copyPasteController.duplicateScraps(<int>[
        edited.th2File.scrapMPIDs.first,
      ]);
      expect(edited.th2File.scrapMPIDs, hasLength(2));
      expect(joinsOf(edited.th2File), hasLength(2));

      edited.copyPasteController.cutScrap(edited.th2File.scrapMPIDs.first);
      expect(joinsOf(edited.th2File), hasLength(1));
      edited.copyPasteController.pasteElements();
      expect(joinsOf(edited.th2File), hasLength(2));
    });
  });

  group('interface', () {
    Finder byKey(String key) => find.byKey(ValueKey<String>(key));

    Future<TH2FileEditController> open(WidgetTester tester) async {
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

      final String path = th2NodeOf(project, 'a.th2').absolutePath;

      expandTH2TreeScraps(path);
      await tester.pumpAndSettle();

      return fileController('a.th2');
    }

    /// Waits for the text to open and gives the text after its cursor.
    Future<String> textAtCursor(
      WidgetTester tester,
      TH2FileEditController edited,
    ) async {
      final Finder field = byKey('THTextEditorWidget|TextField');

      TextEditingValue? value() => tester.any(field)
          ? tester.widget<TextField>(field).controller!.value
          : null;

      await settleTH2Tree(
        tester,
        until: () => (value()?.selection.start ?? 0) > 0,
      );
      expect(edited.editMode, TH2EditMode.text);

      return value()!.text.substring(value()!.selection.start);
    }

    testWidgets('a click on the tree row shows the line in the text', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController edited = await open(tester);
      final TH2Join join = joinsOf(edited.th2File).first;
      final Finder row = find.byKey(
        ValueKey(
          'TH2JoinTreeRow|${th2ElementTreeRowId(th2FilePath: th2NodeOf(project, 'a.th2').absolutePath, elementMPID: join.mpID)}',
        ),
      );

      expect(row, findsOneWidget);
      expect(find.bySemanticsLabel('Join ${join.arguments}'), findsOneWidget);

      await tester.tap(row);
      expect(await textAtCursor(tester, edited), startsWith('JOIN  w1:end'));
    });

    testWidgets('Joins… lists them read-only and shows their line', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController edited = await open(tester);
      final THProjectNode root = controller.projectRootNode!;

      await tester.tap(
        find.byKey(ValueKey('THProjectTreeNodeWidget|${root.id}')).first,
        buttons: kSecondaryButton,
      );
      await tester.pump();
      await tester.pump();
      await tester.tap(
        find.byKey(ValueKey('THProjectTreeRowContextMenuJoins|${root.id}')),
      );
      await settleTH2Tree(
        tester,
        until: () => tester.any(byKey('MPJoinsDialogJoin|2')),
      );
      await tester.pumpAndSettle();

      expect(byKey('MPJoinsDialogLoading'), findsNothing);
      expect(byKey('MPJoinsDialogEdit|0'), findsOneWidget);
      expect(byKey('MPJoinsDialogEdit|2'), findsNothing);
      expect(byKey('MPJoinsDialogRemove|2'), findsNothing);
      expect(byKey('MPJoinsDialogReadOnly|2'), findsOneWidget);
      expect(find.text('cave, a.th2:14'), findsOneWidget);

      await tester.tap(byKey('MPJoinsDialogJoin|2'));
      expect(await textAtCursor(tester, edited), startsWith(_joinInFile));
    });
  });
}
