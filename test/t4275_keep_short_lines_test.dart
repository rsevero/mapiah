// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_map.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th2_text_apply_test_aux.dart';
import 'th2_text_line_map_test_aux.dart';
import 'th_test_aux.dart';

/// Lines with fewer than two points and areas without a border, in the
/// contexts that matter: with comments, options, blank lines, a repeated
/// point, a multiline comment and an odd layout.
const String _contents =
    'encoding utf-8\n'
    'scrap s1\n'
    '  line  wall -id empty   # nothing here\n'
    '  endline\n'
    '  point 10 10 station\n'
    '\tline wall -id one\n'
    '    # a comment\n'
    '    5000 5000   # far away\n'
    '\n'
    '      smooth off\n'
    '    close on\n'
    '  endline  # end\n'
    '  line border -id twice\n'
    '    7000 7000\n'
    '    comment\n'
    '      free  text\n'
    '    endcomment\n'
    '    7000 7000\n'
    '  endline\n'
    '  line border -id good -close on\n'
    '    0 0\n'
    '    20 0\n'
    '    20 20\n'
    '  endline\n'
    '  area water\n'
    '    one   # short\n'
    '    good\n'
    '    twice@cave\n'
    '  endarea\n'
    '  area clay\n'
    '    one\n'
    '\n'
    '    twice   # only short lines\n'
    '  endarea\n'
    '  area sand\n'
    '    place bottom\n'
    '  endarea\n'
    '  line wall -attr note "a long \\\n'
    '      value"\n'
    '    1 \\\n'
    '      1\n'
    '  endline\n'
    'endscrap\n';

/// The lines with fewer than two points and the areas without a border are
/// not drawn, but stay in the file as they were written.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    MPTextToUser.initialize();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpGeneralController.reset();
    mpLocator.mpSettingsController.setBool(
      MPSettingID.TH2Edit_KeepJunkLines,
      true,
    );
  });

  tearDown(() {
    mpLocator.mpSettingsController.resetBool(MPSettingID.TH2Edit_KeepJunkLines);
    mpLocator.mpGeneralController.reset();
  });

  String saved(TH2FileEditController controller) =>
      TH2TextLineMapTestAux.asSaved(controller.th2File);

  void movePoint(TH2FileEditController controller) {
    controller.execute(
      MPCommandFactory.moveElementsFromDeltaOnCanvas(
        mpSelectedElements: <MPSelectedElement>[
          MPSelectedPoint(originalPoint: controller.th2File.getPoints().single),
        ],
        deltaOnCanvas: const Offset(5, 0),
        decimalPositions: 0,
      ),
    );
  }

  for (final (String name, String contents) in <(String, String)>[
    ('LF', _contents),
    ('CRLF', _contents.replaceAll('\n', '\r\n')),
  ]) {
    test('$name: they are written back as they were', () async {
      final TH2TextParsed parsed = await TH2TextLineMapTestAux.parseText(
        contents,
      );

      expect(parsed.isSuccessful, isTrue, reason: parsed.errors.join('\n'));
      expect(TH2TextLineMapTestAux.asSaved(parsed.file), contents);
      expect(TH2TextLineMapTestAux.savedBytes(parsed.file), contents.codeUnits);
    });

    test('$name: editing another element changes only its line', () async {
      final TH2FileEditController controller = await TH2TextApplyTestAux.load(
        contents,
      );

      movePoint(controller);
      expect(
        saved(controller),
        contents.replaceFirst('point 10 10', 'point 15 10'),
      );

      controller.undo();
      expect(saved(controller), contents);
    });
  }

  test('they are not in the drawing', () async {
    final TH2FileEditController controller = await TH2TextApplyTestAux.load(
      _contents,
    );
    final TH2File file = controller.th2File;
    final THLine line = file.getLines().single;
    final THArea area = file.getAreas().single;

    expect(file.thidByElement(line), 'good');
    expect(area.getLineTHIDs(file), <String>{'good'});
    expect(file.hasElementByTHID('one'), isFalse);
    expect(
      file.getBoundingBox(controller),
      file.getScraps().single.getBoundingBox(controller),
    );
    expect(file.getBoundingBox(controller)!.right, lessThan(100));

    final Set<int> selectable = controller.selectionController
        .getMPSelectableElements()
        .keys
        .toSet();

    expect(
      file.elements.values.whereType<THUnrecognizedCommand>().where(
        (THUnrecognizedCommand kept) => selectable.contains(kept.mpID),
      ),
      isEmpty,
    );
  });

  test('each line of the text still has the element that writes it', () async {
    final TH2TextParsed parsed = await TH2TextLineMapTestAux.parseText(
      _contents,
    );
    final TH2TextLineMap parserMap = parsed.parserMap;
    final (String text, TH2TextLineMap writerMap) =
        TH2TextLineMapTestAux.asSavedWithLineMap(parsed.file);

    expect(text, _contents);
    expect(parserMap.removedLines, isEmpty);
    expect(parserMap.lineCount, writerMap.lineCount);

    for (int line = 0; line < writerMap.lineCount; line++) {
      expect(
        parserMap.ownerOfLine(line),
        writerMap.ownerOfLine(line),
        reason: 'line $line',
      );
    }
  });

  test('every area that names a short line keeps its reference', () async {
    const String contents =
        'encoding utf-8\n'
        'scrap s1\n'
        '  line border -id b@1\n'
        '    5 5\n'
        '  endline\n'
        '  line border -id good -close on\n'
        '    0 0\n'
        '    20 0\n'
        '    20 20\n'
        '  endline\n'
        '  area water\n'
        '    b@1\n'
        '    b@1\n'
        '    good\n'
        '  endarea\n'
        '  area clay\n'
        '    good\n'
        '    b@1\n'
        '  endarea\n'
        'endscrap\n';
    final TH2TextParsed parsed = await TH2TextLineMapTestAux.parseText(
      contents,
    );

    expect(parsed.isSuccessful, isTrue, reason: parsed.errors.join('\n'));
    expect(parsed.file.getAreas(), hasLength(2));
    expect(TH2TextLineMapTestAux.asSaved(parsed.file), contents);
  });

  test('a reference to a line the file lacks is still a problem', () async {
    final TH2TextParsed parsed = await TH2TextLineMapTestAux.parseText(
      'encoding utf-8\n'
      'scrap s1\n'
      '  area water\n'
      '    missing\n'
      '  endarea\n'
      'endscrap\n',
    );

    expect(parsed.isSuccessful, isFalse);
  });

  test('removing the area or the scrap that has them can be undone', () async {
    final TH2FileEditController controller = await TH2TextApplyTestAux.load(
      _contents,
    );

    controller.selectionController.getMPSelectableElements();
    controller.selectionController.setSelectedElements(<THElement>[
      controller.th2File.getAreas().single,
    ]);
    controller.selectionController.removeSelected();
    expect(saved(controller), isNot(contains('area water')));
    controller.undo();
    expect(saved(controller), _contents);

    controller.elementEditController.removeScrap(
      controller.th2File.scrapMPIDs.single,
    );
    expect(saved(controller), 'encoding utf-8\n');
    controller.undo();
    expect(saved(controller), _contents);
  });

  testWidgets('the project tree has no row for them', (
    WidgetTester tester,
  ) async {
    final TH2TreeTestProject project = TH2TreeTestProject.create(
      aContents: _contents,
    );

    addTearDown(project.delete);
    addTearDown(mpLocator.thProjectController.closeProject);
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTH2TreeTestApp());
    await openTH2TreeProject(tester, project);

    void expandAll(THProjectNode node) {
      mpLocator.thProjectTreeUIController.expand(node.id);
      node.children.forEach(expandAll);
    }

    expandAll(mpLocator.thProjectController.projectRootNode!);
    await tester.pump();
    await settleTH2Loads(tester);

    final String path = th2NodeOf(project, 'a.th2').absolutePath;

    expandTH2TreeScraps(path);
    await tester.pumpAndSettle();

    final TH2File file = mpLocator.mpGeneralController
        .getTH2FileEditControllerIfExists(path)!
        .th2File;

    expect(_rowOf(path, file.getLines().single), findsOneWidget);
    expect(_rowOf(path, file.getAreas().single), findsOneWidget);

    for (final THUnrecognizedCommand kept
        in file.elements.values.whereType<THUnrecognizedCommand>()) {
      expect(_rowOf(path, kept), findsNothing);
    }
  });
}

Finder _rowOf(String path, THElement element) => find.byKey(
  ValueKey<String>(
    'TH2ElementTreeRowWidget|'
    '${th2ElementTreeRowId(th2FilePath: path, elementMPID: element.mpID)}',
  ),
);
