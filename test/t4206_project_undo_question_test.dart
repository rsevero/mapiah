// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_project_undo_dialog.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String caveContent =
    'survey cave\n'
    '  input cave.th2\n'
    '  input other.th\n'
    '  centreline\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    'endsurvey\n';

const String otherContent =
    'centreline\n'
    '  extend left 2\n'
    'endcentreline\n';

const String th2Content =
    'encoding  utf-8\n'
    'scrap s1 -projection plan\n'
    '  point 0 0 station -name 2\n'
    'endscrap\n';

const ValueKey<String> _textFieldKey = ValueKey<String>(
  'THTextEditorWidget|TextField',
);

const ValueKey<String> _all = ValueKey<String>('MPProjectUndoDialogAll');

const ValueKey<String> _onlyHere = ValueKey<String>(
  'MPProjectUndoDialogOnlyHere',
);

const ValueKey<String> _cancel = ValueKey<String>('MPProjectUndoDialogCancel');

/// Longer than the undo grouping pause and the project's reparse debounce.
const Duration _settle = Duration(
  milliseconds: mpTextUndoGroupMilliseconds + 100,
);

final TargetPlatformVariant _linux = TargetPlatformVariant.only(
  TargetPlatform.linux,
);

/// Step 4 of `docs/plans/2026-12-26-project-undo.md`: undo and redo ask
/// whether to go on in all the files of a project command.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();
  final THProjectController project = locator.thProjectController;
  late Directory dir;

  String pathOf(String name) =>
      THProjectPathResolver.canonicalize(p.absolute(p.join(dir.path, name)));

  String contentOf(String name) =>
      project.textContentSnapshot(pathOf(name)).content;

  TH2FileEditController drawing() => locator.mpGeneralController
      .getTH2FileEditControllerIfExists(pathOf('cave.th2'))!;

  String drawingText() => drawing().serializeForTextMode().$1;

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    project.closeProject();
    locator.mpGeneralController.reset();
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
    dir = Directory.systemTemp.createTempSync('mapiah_undo_question_test_');
    File(p.join(dir.path, 'thconfig')).writeAsStringSync('source cave.th\n');
    File(p.join(dir.path, 'cave.th')).writeAsStringSync(caveContent);
    File(p.join(dir.path, 'other.th')).writeAsStringSync(otherContent);
    File(p.join(dir.path, 'cave.th2')).writeAsStringSync(th2Content);
  });

  tearDown(() {
    project.closeProject();
    locator.mpGeneralController.reset();
    THTestAux.deleteTempDirectory(dir);
  });

  /// Lets the real file reads of an undo and the project's parse end.
  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }

    await tester.pump(_settle);
  }

  /// Waits, in real time, until [isDone], or gives up after a while.
  Future<void> waitFor(WidgetTester tester, bool Function() isDone) async {
    for (int i = 0; (i < 200) && !isDone(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// The project with station 2 renamed to 20, and the tab of `cave.th`.
  Future<THTextEditorController> open(WidgetTester tester) async {
    final THTextEditorController tab = (await tester.runAsync(() async {
      await project.openProject(p.join(dir.path, 'thconfig'));
      locator.mpGeneralController.addFileTab(pathOf('cave.th'));

      final THTextEditorController tab = locator.mpGeneralController
          .getTextEditorController(pathOf('cave.th'));

      await tab.loadFile(pathOf('cave.th'));
      expect(
        (await project.renameStation(
          station: project.stationIndex.stationByFullName('2@cave')!,
          newName: '20',
        )).status,
        THNameRenameStatus.renamed,
      );

      return tab;
    }))!;

    await tester.binding.setSurfaceSize(const Size(1000, 600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: locator.mpGeneralController.navigatorKeyForFile(
          pathOf('cave.th'),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: THTextEditorWidget(controller: tab)),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(_textFieldKey));
    await tester.pump();

    return tab;
  }

  Future<void> press(WidgetTester tester, {bool redo = false}) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    if (redo) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyZ);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyZ);
    if (redo) {
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
  }

  Future<void> choose(WidgetTester tester, ValueKey<String> button) async {
    await tester.tap(find.byKey(button));
    await tester.pumpAndSettle();
    await settle(tester);
    expect(find.byType(MPProjectUndoDialog), findsNothing);
  }

  void expectRenamed({
    required bool cave,
    required bool other,
    required bool th2,
  }) {
    expect(contentOf('cave.th').contains('1 20 10'), cave, reason: 'cave.th');
    expect(
      contentOf('other.th').contains('left 20'),
      other,
      reason: 'other.th',
    );
    expect(drawingText().contains('-name 20'), th2, reason: 'cave.th2');
  }

  testWidgets('Ctrl+Z in a text tab, held down, asks once, and undoes in all '
      'the files; Ctrl+Shift+Z redoes in all', (WidgetTester tester) async {
    final THTextEditorController tab = await open(tester);

    await press(tester);
    expect(find.byType(MPProjectUndoDialog), findsOneWidget);
    expect(
      find.text('Undo "Rename station" in all its files?'),
      findsOneWidget,
    );
    expect(find.text('Undo in all 3 files'), findsOneWidget);
    for (final String name in <String>['cave.th', 'other.th', 'cave.th2']) {
      expect(find.text(name), findsOneWidget);
    }
    expectRenamed(cave: true, other: true, th2: true);

    await choose(tester, _all);
    expectRenamed(cave: false, other: false, th2: false);
    expect(tab.content, caveContent);
    expect(
      tester.widget<TextField>(find.byKey(_textFieldKey)).controller!.text,
      caveContent,
    );

    await press(tester, redo: true);
    expect(find.text('Redo in all 3 files'), findsOneWidget);
    await choose(tester, _all);
    expectRenamed(cave: true, other: true, th2: true);
  }, variant: _linux);

  testWidgets('Enter undoes in all the files', (WidgetTester tester) async {
    await open(tester);
    await press(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await settle(tester);
    expectRenamed(cave: false, other: false, th2: false);
  }, variant: _linux);

  testWidgets('Cancel changes nothing, and Ctrl+Z asks again', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await press(tester);
    await choose(tester, _cancel);
    expectRenamed(cave: true, other: true, th2: true);

    await press(tester);
    expect(find.byType(MPProjectUndoDialog), findsOneWidget);
    await choose(tester, _cancel);
  }, variant: _linux);

  testWidgets('Only in this file splits the command: the drawing no longer '
      'asks', (WidgetTester tester) async {
    await open(tester);
    await press(tester);
    await choose(tester, _onlyHere);
    expectRenamed(cave: false, other: true, th2: true);

    drawing().requestUndo();
    await tester.pumpAndSettle();
    expect(find.byType(MPProjectUndoDialog), findsNothing);
    expectRenamed(cave: false, other: true, th2: false);
    await settle(tester);
  }, variant: _linux);

  testWidgets('the undo of the canvas asks too', (WidgetTester tester) async {
    await open(tester);

    drawing().requestUndo();
    await tester.pumpAndSettle();
    expect(find.byType(MPProjectUndoDialog), findsOneWidget);
    expectRenamed(cave: true, other: true, th2: true);

    await choose(tester, _all);
    expectRenamed(cave: false, other: false, th2: false);
  }, variant: _linux);

  testWidgets('Ctrl+Z in the text mode of the drawing asks too, and goes back '
      'to text mode', (WidgetTester tester) async {
    await open(tester);
    locator.mpGeneralController.addFileTab(pathOf('cave.th2'));
    await tester.runAsync(() => TH2TextModeTestAux.enter(drawing()));
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: locator.mpGeneralController.navigatorKeyForFile(
          pathOf('cave.th2'),
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: THTextEditorWidget(controller: drawing().textEditController!),
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(_textFieldKey));
    await tester.pump();

    await press(tester);
    expect(find.byType(MPProjectUndoDialog), findsOneWidget);
    await choose(tester, _all);
    await waitFor(tester, () => drawing().editMode == TH2EditMode.text);

    expect(drawing().editMode, TH2EditMode.text);
    expect(drawing().textEditController!.content, contains('-name 2\n'));
    expectRenamed(cave: false, other: false, th2: false);
  }, variant: _linux);

  testWidgets('when another file changed since, undoes only this one and names '
      'the other', (WidgetTester tester) async {
    await open(tester);
    project.registerTextContentChange(
      canonicalPath: pathOf('other.th'),
      content: '${contentOf('other.th')}# note\n',
      expectedProjectEpoch: project
          .textContentSnapshot(pathOf('other.th'))
          .projectEpoch,
      expectedRootPath: project.rootConfigPath,
    );

    await press(tester);
    expect(find.byType(MPProjectUndoDialog), findsNothing);
    expect(
      find.text(
        '"Rename station" was undone only in this file. These files changed '
        'since, or lost their undo history: other.th.',
      ),
      findsOneWidget,
    );
    expectRenamed(cave: false, other: true, th2: true);
    await settle(tester);
  }, variant: _linux);
}
