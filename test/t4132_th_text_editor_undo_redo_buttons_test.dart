// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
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

/// The _Undo_ and _Redo_ buttons of a text tab's toolbar follow the file's
/// history, which outlives the tab, while _Revert_ follows its unsaved
/// changes.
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
    dir = Directory.systemTemp.createTempSync('mapiah_undo_buttons_test_');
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

  IconButton button(WidgetTester tester, String name) =>
      tester.widget<IconButton>(
        find.byKey(ValueKey<String>('THTextEditorWidget|$name')),
      );

  Future<void> closeEditor(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  testWidgets('undo and redo buttons follow the history and undo and redo '
      'the text', (WidgetTester tester) async {
    await tester.runAsync(
      () => project.openProject(p.join(dir.path, 'thconfig')),
    );

    final THTextEditorController controller = await openEditor(tester);

    expect(button(tester, 'UndoButton').onPressed, isNull);
    expect(button(tester, 'RedoButton').onPressed, isNull);
    expect(button(tester, 'RevertButton').onPressed, isNull);
    expect(
      find.descendant(
        of: find.byKey(
          const ValueKey<String>('THTextEditorWidget|RevertButton'),
        ),
        matching: find.byIcon(Icons.restore),
      ),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(_textFieldKey), '# new\n$caveContent');
    await tester.pump(_settle);

    expect(button(tester, 'UndoButton').onPressed, isNotNull);
    expect(button(tester, 'RedoButton').onPressed, isNull);
    expect(button(tester, 'RevertButton').onPressed, isNotNull);

    await tester.tap(
      find.byKey(const ValueKey<String>('THTextEditorWidget|UndoButton')),
    );
    await tester.pump(_settle);

    expect(controller.content, caveContent);
    expect(controller.isDirty, isFalse);
    expect(button(tester, 'UndoButton').onPressed, isNull);
    expect(button(tester, 'RedoButton').onPressed, isNotNull);

    await tester.tap(
      find.byKey(const ValueKey<String>('THTextEditorWidget|RedoButton')),
    );
    await tester.pump(_settle);

    expect(controller.content, '# new\n$caveContent');
    expect(button(tester, 'UndoButton').onPressed, isNotNull);
    expect(button(tester, 'RedoButton').onPressed, isNull);
  });

  testWidgets('a saved file reopened in a new tab has its undo button '
      'enabled and revert disabled', (WidgetTester tester) async {
    await tester.runAsync(
      () => project.openProject(p.join(dir.path, 'thconfig')),
    );

    final THTextEditorController first = await openEditor(tester);

    await tester.enterText(find.byKey(_textFieldKey), '# new\n$caveContent');
    await tester.pump(_settle);
    await tester.runAsync(() => first.save());
    await tester.pump();
    await closeEditor(tester);

    final THTextEditorController second = await openEditor(tester);

    expect(second.isDirty, isFalse);
    expect(button(tester, 'RevertButton').onPressed, isNull);
    expect(button(tester, 'UndoButton').onPressed, isNotNull);

    await tester.tap(
      find.byKey(const ValueKey<String>('THTextEditorWidget|UndoButton')),
    );
    await tester.pump(_settle);

    expect(second.content, caveContent);
    expect(second.isDirty, isTrue);
    expect(button(tester, 'RevertButton').onPressed, isNotNull);
  });
}
