// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/th_station_index/th_fix_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String caveContent =
    'survey cave\n'
    '  centreline\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    'endsurvey\n';

const ValueKey<String> _textFieldKey = ValueKey<String>(
  'THTextEditorWidget|TextField',
);

/// Longer than the undo grouping pause and the project's reparse debounce.
const Duration _settle = Duration(
  milliseconds: mpTextUndoGroupMilliseconds + 100,
);

final TargetPlatformVariant _linux = TargetPlatformVariant.only(
  TargetPlatform.linux,
);

/// Step 3 of `docs/plans/2026-12-16-text-file-undo-history.md`: Ctrl+Z and
/// Ctrl+Shift+Z in a text tab use the file's own history.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();
  final THProjectController project = locator.thProjectController;
  final List<THTextEditorController> controllers = <THTextEditorController>[];
  late Directory dir;

  String cavePath() =>
      THProjectPathResolver.canonicalize(p.join(dir.path, 'cave.th'));

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    project.closeProject();
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      false,
    );
    dir = Directory.systemTemp.createTempSync('mapiah_tab_undo_test_');
    File(p.join(dir.path, 'thconfig')).writeAsStringSync('source cave.th\n');
    File(p.join(dir.path, 'cave.th')).writeAsStringSync(caveContent);
  });

  tearDown(() {
    for (final THTextEditorController controller in controllers) {
      controller.dispose();
    }
    controllers.clear();
    project.closeProject();
    if (dir.existsSync()) {
      dir.deleteSync(recursive: true);
    }
  });

  Future<THTextEditorController> openEditor(WidgetTester tester) async {
    final THTextEditorController controller = THTextEditorController(
      projectController: project,
    );

    controllers.add(controller);
    await tester.runAsync(() => controller.loadFile(cavePath()));
    await tester.binding.setSurfaceSize(const Size(800, 400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: THTextEditorWidget(controller: controller)),
      ),
    );
    await tester.pump();

    return controller;
  }

  Future<void> press(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    bool shift = false,
    String? character,
  }) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    if (shift) {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyDownEvent(key, character: character);
    await tester.sendKeyUpEvent(key);
    if (shift) {
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    await tester.pump(_settle);
  }

  TextEditingController field(WidgetTester tester) =>
      tester.widget<TextField>(find.byKey(_textFieldKey)).controller!;

  testWidgets(
    'typing right after the tab opens is undone back to the text before it, '
    'and redone (the first half second was lost by the old history)',
    (WidgetTester tester) async {
      final THTextEditorController controller = await openEditor(tester);

      await tester.enterText(find.byKey(_textFieldKey), '# new\n$caveContent');
      await tester.pump();

      expect(controller.isDirty, isTrue);

      await press(tester, LogicalKeyboardKey.keyZ);

      expect(controller.content, caveContent);
      expect(field(tester).text, caveContent);
      expect(controller.isDirty, isFalse);

      await press(tester, LogicalKeyboardKey.keyZ, shift: true);

      expect(controller.content, '# new\n$caveContent');
      expect(controller.isDirty, isTrue);
    },
    variant: _linux,
  );

  testWidgets('a project command on the file before its tab opened is undone '
      'in the tab, with the change selected', (WidgetTester tester) async {
    await tester.runAsync(
      () => project.openProject(p.join(dir.path, 'thconfig')),
    );

    final THFixStatus status = (await tester.runAsync(
      () => project.setFix(
        station: project.stationIndex.stationByFullName('2@cave')!,
        x: '1',
        y: '2',
        z: '3',
        system: 'local',
      ),
    ))!;

    expect(status, THFixStatus.added);

    final THTextEditorController controller = await openEditor(tester);

    expect(controller.isDirty, isTrue);

    await tester.tap(find.byKey(_textFieldKey));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.keyZ);

    expect(controller.content, caveContent);
    expect(controller.isDirty, isFalse);
    expect(project.isFileDirty(cavePath()), isFalse);
    expect(field(tester).selection.isValid, isTrue);
  }, variant: _linux);

  testWidgets('toggle comment is an undo step of its own, apart from the '
      'typing before it', (WidgetTester tester) async {
    final THTextEditorController controller = await openEditor(tester);
    const String typed = 'survey cave\n  # note\n';

    await tester.enterText(
      find.byKey(_textFieldKey),
      caveContent.replaceFirst('survey cave\n', typed),
    );
    await tester.pump();
    field(tester).selection = const TextSelection.collapsed(offset: 3);
    await tester.pump();
    await press(tester, LogicalKeyboardKey.slash, character: '/');

    expect(controller.content, startsWith('#survey cave\n'));

    await press(tester, LogicalKeyboardKey.keyZ);

    expect(controller.content, startsWith(typed));

    await press(tester, LogicalKeyboardKey.keyZ);

    expect(controller.content, caveContent);
  }, variant: _linux);

  testWidgets('a file outside the project keeps its own history', (
    WidgetTester tester,
  ) async {
    final THTextEditorController controller = await openEditor(tester);

    expect(controller.isProjectBound, isFalse);

    await tester.enterText(find.byKey(_textFieldKey), '$caveContent# end\n');
    await tester.pump();

    expect(controller.canUndo, isTrue);

    await press(tester, LogicalKeyboardKey.keyZ);

    expect(controller.content, caveContent);
    expect(controller.isDirty, isFalse);
    expect(controller.canRedo, isTrue);
  }, variant: _linux);
}
