// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/widgets/mp_coordinate_systems_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_equate_stations_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_fix_station_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_join_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_joins_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_rename_scrap_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_rename_station_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_rename_survey_dialog_widget.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_widget.dart';
import 'package:material_ui/material_ui.dart';

import 'mp_shortcut_test_aux.dart';
import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const Map<MPShortcut, Type> _dialogs = <MPShortcut, Type>{
  MPShortcut.coordinateSystems: MPCoordinateSystemsDialogWidget,
  MPShortcut.equateStations: MPEquateStationsDialogWidget,
  MPShortcut.fixStation: MPFixStationDialogWidget,
  MPShortcut.join: MPJoinDialogWidget,
  MPShortcut.joins: MPJoinsDialogWidget,
  MPShortcut.renameScrap: MPRenameScrapDialogWidget,
  MPShortcut.renameStation: MPRenameStationDialogWidget,
  MPShortcut.renameSurvey: MPRenameSurveyDialogWidget,
};

/// The keyboard shortcuts of the commands for the whole project.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
    locator.thProjectTreeUIController.setFilterText('');
    locator.mpGeneralController.mainWindow.setSidebarCollapsed(false);
  });

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  Future<TH2TreeTestProject> openProject(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final TH2TreeTestProject project = TH2TreeTestProject.create();

    addTearDown(project.delete);
    await tester.pumpWidget(buildTH2TreeTestApp());
    await openTH2TreeProject(tester, project);

    return project;
  }

  /// Presses the keys shown for [command], [times] times.
  Future<void> press(
    WidgetTester tester,
    MPShortcut command, {
    int times = 1,
  }) async {
    final MPShortcutKeys keys = command.keys.first;
    final List<LogicalKeyboardKey> modifiers = <LogicalKeyboardKey>[
      if (keys.main) MPShortcutTestAux.mainModifier,
      if (keys.alt) LogicalKeyboardKey.altLeft,
      if (keys.shift) LogicalKeyboardKey.shiftLeft,
    ];

    for (final LogicalKeyboardKey modifier in modifiers) {
      await tester.sendKeyDownEvent(modifier);
    }
    for (int i = 0; i < times; i++) {
      await tester.sendKeyEvent(keys.key!);
    }
    for (final LogicalKeyboardKey modifier in modifiers.reversed) {
      await tester.sendKeyUpEvent(modifier);
    }
    await tester.pump();
  }

  Future<void> expectEveryDialog(WidgetTester tester) async {
    for (final MapEntry<MPShortcut, Type> entry in _dialogs.entries) {
      final Finder dialog = find.byType(entry.value);

      await press(tester, entry.key, times: 2);
      await settleTH2Tree(tester, until: () => dialog.evaluate().isNotEmpty);
      await settleTH2Tree(tester, maxAttempts: 5);
      expect(dialog, findsOneWidget, reason: entry.key.name);

      Navigator.of(tester.element(dialog)).pop();
      await settleTH2Tree(tester, until: () => dialog.evaluate().isEmpty);
      await tester.pump(const Duration(seconds: 1));
      expect(dialog, findsNothing, reason: entry.key.name);
    }
  }

  testWidgets('open their dialogs without a tab', (WidgetTester tester) async {
    await openProject(tester);
    await expectEveryDialog(tester);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('open their dialogs from the drawing', (
    WidgetTester tester,
  ) async {
    final TH2TreeTestProject project = await openProject(tester);

    locator.mpGeneralController.addFileTab(project.pathOf('a.th2'));
    await tester.pump();

    final TH2FileEditController controller = (await settleTH2Load(
      tester,
      project.pathOf('a.th2'),
    ))!;

    controller.activeFocusNode.requestFocus();
    await tester.pump();
    expect(controller.activeFocusNode.hasFocus, isTrue);
    await expectEveryDialog(tester);
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('open their dialogs from a text, which stays as it is', (
    WidgetTester tester,
  ) async {
    final TH2TreeTestProject project = await openProject(tester);
    final String path = project.pathOf('cave.th');

    await tester.runAsync(
      () => locator.mpGeneralController
          .getTextEditorController(path)
          .loadFile(path),
    );

    final String content = locator.mpGeneralController
        .getTextEditorController(path)
        .content;

    locator.mpGeneralController.addFileTab(path);
    await settleTH2Tree(tester, maxAttempts: 5);
    await tester.showKeyboard(find.byType(EditableText).last);
    await tester.pump();
    expect(
      FocusManager.instance.primaryFocus!.context!
          .findAncestorStateOfType<EditableTextState>(),
      isNotNull,
    );
    await expectEveryDialog(tester);
    expect(
      locator.mpGeneralController.getTextEditorController(path).content,
      content,
    );
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('do nothing without a project', (WidgetTester tester) async {
    await tester.pumpWidget(buildTH2TreeTestApp());
    await tester.pump();

    for (final MapEntry<MPShortcut, Type> entry in _dialogs.entries) {
      await press(tester, entry.key);
      await settleTH2Tree(tester, maxAttempts: 3);
      expect(find.byType(entry.value), findsNothing, reason: entry.key.name);
      expect(
        locator.mpGeneralController.mainWindow.commandAction?.call(entry.key),
        isNull,
        reason: entry.key.name,
      );
    }
    expect(find.byType(MPWorkspaceWindowWidget), findsOneWidget);
  });

  testWidgets('do nothing while the project is being read', (
    WidgetTester tester,
  ) async {
    final TH2TreeTestProject project = await openProject(tester);

    await tester.runAsync(() async {
      final Future<void> reading = locator.thProjectController.openProject(
        project.configPath,
      );

      expect(locator.thProjectController.isParsing, isTrue);
      for (final MPShortcut command in _dialogs.keys) {
        expect(
          locator.mpGeneralController.mainWindow.commandAction?.call(command),
          isNull,
          reason: command.name,
        );
      }
      await press(tester, MPShortcut.renameSurvey);
      await reading;
    });
    await tester.pump();
    expect(find.byType(MPRenameSurveyDialogWidget), findsNothing);
  });

  testWidgets('do nothing with a dialog open', (WidgetTester tester) async {
    await openProject(tester);
    await press(tester, MPShortcut.renameStation);
    await settleTH2Tree(tester, maxAttempts: 5);
    expect(find.byType(MPRenameStationDialogWidget), findsOneWidget);

    await press(tester, MPShortcut.equateStations);
    await settleTH2Tree(tester, maxAttempts: 5);
    expect(find.byType(MPEquateStationsDialogWidget), findsNothing);
  });

  testWidgets(
    'are shown in the menus of every row, but Joins only for the project',
    (WidgetTester tester) async {
      final TH2TreeTestProject project = await openProject(tester);
      final THProjectNode root = locator.thProjectController.projectRootNode!;

      Future<void> openMenu(THProjectNode node) async {
        await tester.tap(
          find.byKey(ValueKey('THProjectTreeNodeWidget|${node.id}')).first,
          buttons: kSecondaryButton,
        );
        await tester.pump();
        await tester.pump();
      }

      await openMenu(root);
      for (final MPShortcut command in _dialogs.keys) {
        expect(find.text(command.label), findsOneWidget, reason: command.name);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      locator.thProjectTreeUIController.expand(root.id);
      await tester.pump();
      await openMenu(
        locator.thProjectController.nodeByCanonicalPath(
          project.pathOf('cave.th'),
        )!,
      );
      for (final MPShortcut command in _dialogs.keys) {
        expect(
          find.text(command.label),

          /// A `.th` file row doesn't have the last two.
          ((command == MPShortcut.joins) ||
                  (command == MPShortcut.coordinateSystems))
              ? findsNothing
              : findsOneWidget,
          reason: command.name,
        );
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();

      final THProjectNode survey = locator.thProjectController
          .nodeByCanonicalPath(project.pathOf('cave.th'))!
          .children
          .whereType<THSurveyNode>()
          .single;

      locator.thProjectTreeUIController.expand(survey.parent!.id);
      await tester.pump();
      await openMenu(survey);
      expect(find.text('Joins…'), findsOneWidget);
      expect(find.text(MPShortcut.joins.label), findsNothing);
      expect(find.text(MPShortcut.renameSurvey.label), findsOneWidget);
    },
  );

  test('no other command has their keys, on any system', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    for (final TargetPlatform platform in <TargetPlatform>[
      TargetPlatform.linux,
      TargetPlatform.macOS,
      TargetPlatform.windows,
    ]) {
      debugDefaultTargetPlatformOverride = platform;

      for (final MPShortcut command in <MPShortcut>[
        ..._dialogs.keys,
        MPShortcut.renameFile,
      ]) {
        expect(
          MPShortcut.values.where(
            (MPShortcut other) =>
                other.keys.any((MPShortcutKeys k) => k.label == command.label),
          ),
          <MPShortcut>[command],
          reason: '$platform ${command.name}',
        );
      }
    }
  });
}
