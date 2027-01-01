// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_text_line_diff_aux.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_buffer.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/elements/th_station_index/th_survey_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/th_text_editor_line_marks_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_overview_ruler_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _configContent = 'source cave.th\nselect main.cave\n';

const String _caveContent =
    'survey cave\n'
    '  input cave.th2\n'
    '  survey main\n'
    '    centreline\n'
    '      1 2 10 0 0\n'
    '    endcentreline\n'
    '  endsurvey main\n'
    'endsurvey\n';

const String _th2Content =
    'encoding  utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 0 0 station -name 1@main\n'
    '  point 10 0 station -name 2@main\n'
    '  point 20 0 label -text hi\n'
    'endscrap\n';

/// The lines changed by a project command, or on the canvas, are marked in
/// the text editors of `.th2` and configuration files.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController project = locator.thProjectController;
  late Directory dir;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

  Future<void> openProject() async {
    dir = TH2TextModeTestAux.tempDirectory();
    File(p.join(dir.path, 'thconfig')).writeAsStringSync(_configContent);
    File(p.join(dir.path, 'cave.th')).writeAsStringSync(_caveContent);
    File(p.join(dir.path, 'cave.th2')).writeAsStringSync(_th2Content);
    await project.openProject(p.join(dir.path, 'thconfig'));
    addTearDown(project.closeProject);
  }

  Future<void> renameSurvey() async {
    final THSurveyRenameResult result = await project.renameSurvey(
      surveyFullPath: <String>['main', 'cave'],
      newName: 'gallery',
    );

    expect(result.status, THNameRenameStatus.renamed);
  }

  Future<THTextEditorController> openText(String name) async {
    final THTextEditorController controller = locator.mpGeneralController
        .getTextEditorController(pathOf(name));

    await controller.loadFile(pathOf(name));

    return controller;
  }

  Future<TH2FileEditController> openDrawing() async {
    final String path = pathOf('cave.th2');
    final TH2FileEditController controller = locator.mpGeneralController
        .getTH2FileEditController(filename: path);

    await controller.load();
    locator.mpGeneralController.addFileTab(path);

    return controller;
  }

  Future<void> pumpEditor(
    WidgetTester tester,
    THTextEditorBuffer buffer,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: THTextEditorWidget(controller: buffer)),
      ),
    );
    await tester.pump();
  }

  /// The modified lines, the same in the ruler and in the stripe.
  List<THTextLineRange> modifiedLines(WidgetTester tester) {
    final THTextEditorOverviewRulerMarks ruler = tester
        .widget<THTextEditorOverviewRulerWidget>(
          find.byType(THTextEditorOverviewRulerWidget),
        )
        .marks;
    final THTextEditorOverviewRulerMarks stripe = tester
        .widget<THTextEditorLineMarksWidget>(
          find.byType(THTextEditorLineMarksWidget),
        )
        .marks;

    expect(stripe.modifiedLines, ruler.modifiedLines);
    expect(ruler.addedLines, isEmpty);
    expect(ruler.removalLines, isEmpty);

    return ruler.modifiedLines;
  }

  setUp(TH2TextModeTestAux.setUp);

  testWidgets('a rename marks its lines in the text mode of a drawing, until '
      'it is saved', (WidgetTester tester) async {
    late TH2FileEditController drawing;
    late TH2TextEditController session;

    await tester.runAsync(() async {
      await openProject();
      await renameSurvey();
      drawing = await openDrawing();
      session = await TH2TextModeTestAux.enter(drawing);
    });
    expect(session.isDirty, isFalse);

    await pumpEditor(tester, session);
    expect(modifiedLines(tester), <THTextLineRange>[
      const THTextLineRange(2, 4),
    ]);

    /// A change typed after it is marked too.
    TH2TextModeTestAux.edit(
      drawing,
      session.content.replaceFirst('-text hi', '-text hello'),
    );
    await tester.pump();
    expect(modifiedLines(tester), <THTextLineRange>[
      const THTextLineRange(2, 5),
    ]);

    await tester.runAsync(() async {
      expect(await drawing.saveTH2File(), TH2FileSaveStatus.saved);
    });
    await tester.pump();
    expect(modifiedLines(tester), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('undoing the rename in text mode takes its marks away', (
    WidgetTester tester,
  ) async {
    late TH2FileEditController drawing;
    late TH2TextEditController session;

    await tester.runAsync(() async {
      await openProject();
      await renameSurvey();
      drawing = await openDrawing();
      session = await TH2TextModeTestAux.enter(drawing);
    });
    await pumpEditor(tester, session);
    expect(modifiedLines(tester), isNotEmpty);

    await tester.runAsync(() async {
      while (drawing.hasUnsavedChanges) {
        final int revision = session.sessionRevision;

        await drawing.requestCanvasHistory(redo: false);
        expect(session.sessionRevision, greaterThan(revision));
      }
    });
    await tester.pump();
    expect(session.content, _th2Content);
    expect(modifiedLines(tester), isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a rename marks its lines in a configuration file, opened '
      'after it or already open', (WidgetTester tester) async {
    for (final bool isOpenBefore in <bool>[false, true]) {
      late THTextEditorController config;

      await tester.runAsync(() async {
        await openProject();
        if (isOpenBefore) {
          config = await openText('thconfig');
        }
      });
      if (isOpenBefore) {
        await pumpEditor(tester, config);
        expect(modifiedLines(tester), isEmpty);
      }

      await tester.runAsync(() async {
        await renameSurvey();
        if (!isOpenBefore) {
          config = await openText('thconfig');
        }
      });
      await pumpEditor(tester, config);
      expect(config.content, contains('gallery.cave'));
      expect(modifiedLines(tester), <THTextLineRange>[
        const THTextLineRange(1, 2),
      ], reason: 'isOpenBefore: $isOpenBefore');

      await tester.pumpWidget(const SizedBox());
      project.closeProject();
      locator.mpGeneralController.reset();
    }
  });
}
