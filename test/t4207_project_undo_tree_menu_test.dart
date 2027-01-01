// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_groups.dart';
import 'package:mapiah/src/auxiliary/mp_text_to_user.dart';
import 'package:mapiah/src/controllers/mp_menu_bar_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_station_index/th_name_rename_status.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_element_tree_test_aux.dart';
import 'th_test_aux.dart';

const String _caveContents =
    'survey cave\n'
    '  input a.th2\n'
    '  input b.th2\n'
    '  centreline\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    'endsurvey\n';

/// Step 5 of `docs/plans/2026-12-26-project-undo.md`: undo and redo of the
/// last project command in the right-click menu of the root file.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();
  final THProjectController controller = locator.thProjectController;
  late TH2TreeTestProject project;

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    MPTextToUser.initialize();
    controller.closeProject();
    locator.mpGeneralController.reset();
    project = TH2TreeTestProject.create();
    project.write('cave.th', _caveContents);
  });

  tearDown(() {
    controller.closeProject();
    locator.mpGeneralController.reset();
    project.delete();
  });

  String cave() => controller
      .textContentSnapshot(
        THProjectPathResolver.canonicalize(project.pathOf('cave.th')),
      )
      .content;

  Finder entry(String command) => find.byKey(
    ValueKey(
      'THProjectTreeRowContextMenu$command|${controller.projectRootNode!.id}',
    ),
  );

  bool isEnabled(WidgetTester tester, String command) =>
      tester.widget<MenuItemButton>(entry(command)).enabled;

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildTH2TreeTestApp());
    await openTH2TreeProject(tester, project);
    await settleTH2Loads(tester);
  }

  Future<void> rename(WidgetTester tester, String from, String to) async {
    await tester.runAsync(() async {
      expect(
        (await controller.renameStation(
          station: controller.stationIndex.stationByFullName('$from@cave')!,
          newName: to,
        )).status,
        THNameRenameStatus.renamed,
      );
    });
    await tester.pumpAndSettle();
  }

  /// Opens the root row's menu.
  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(
      find
          .byKey(
            ValueKey(
              'THProjectTreeNodeWidget|${controller.projectRootNode!.id}',
            ),
          )
          .first,
      buttons: kSecondaryButton,
    );
    await tester.pumpAndSettle();
  }

  Future<void> choose(
    WidgetTester tester,
    String command, {
    required bool Function() until,
  }) async {
    await tester.tap(entry(command));
    await tester.pump();
    await settleTH2Tree(tester, until: until);
    await tester.pumpAndSettle();
  }

  testWidgets('the menu bar of macOS has the same entry', (
    WidgetTester tester,
  ) async {
    List<String> projectLabels() {
      final List<PlatformMenuItem> items = MPMenuBarController()
          .buildMenus()
          .whereType<PlatformMenu>()
          .singleWhere((PlatformMenu menu) => menu.label == 'Project')
          .menus;

      return <String>[
        for (final PlatformMenuItem item in items)
          for (final PlatformMenuItem member
              in item.members.isEmpty ? <PlatformMenuItem>[item] : item.members)
            member.label,
      ];
    }

    await open(tester);
    expect(
      projectLabels().where((String label) => label.startsWith('Undo ')),
      isEmpty,
    );
    await rename(tester, '2', '20');
    expect(projectLabels(), contains("Undo 'Rename station'"));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('has no entry before a command, then its undo, then its redo', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await openMenu(tester);
    expect(entry('CoordinateSystems'), findsOneWidget);
    expect(entry('UndoCommand'), findsNothing);
    expect(entry('RedoCommand'), findsNothing);
    await tester.tapAt(const Offset(1500, 1100));
    await tester.pumpAndSettle();

    await rename(tester, '2', '20');
    await openMenu(tester);
    expect(find.text("Undo 'Rename station'"), findsOneWidget);
    expect(isEnabled(tester, 'UndoCommand'), isTrue);
    expect(entry('RedoCommand'), findsNothing);

    await choose(
      tester,
      'UndoCommand',
      until: () => (cave() == _caveContents) && !controller.isParsing,
    );
    expect(cave(), _caveContents);
    expect(controller.dirtyFilePaths, isEmpty);

    await openMenu(tester);
    expect(entry('UndoCommand'), findsNothing);
    expect(find.text("Redo 'Rename station'"), findsOneWidget);
    await choose(
      tester,
      'RedoCommand',
      until: () => (cave() != _caveContents) && !controller.isParsing,
    );
    expect(cave(), contains('1 20 10'));
  });

  testWidgets('is disabled when a file changed since', (
    WidgetTester tester,
  ) async {
    await open(tester);
    await rename(tester, '2', '20');
    controller.registerTextContentChange(
      canonicalPath: project.pathOf('cave.th'),
      content: '${cave()}# note\n',
      expectedProjectEpoch: controller
          .textContentSnapshot(project.pathOf('cave.th'))
          .projectEpoch,
      expectedRootPath: controller.rootConfigPath,
    );
    await tester.pumpAndSettle();
    await openMenu(tester);
    expect(isEnabled(tester, 'UndoCommand'), isFalse);
  });

  test('goes back through the commands, and a new one drops the undone', () {
    MPProjectUndoGroup group(int id) => MPProjectUndoGroup(
      id: id,
      type: MPProjectUndoGroupType.renameStation,
      filePaths: const <String>{'a.th', 'b.th2'},
    );

    final MPProjectUndoGroups groups = MPProjectUndoGroups()
      ..add(group(1))
      ..add(group(2));

    expect(groups.next(redo: false)!.id, 2);
    expect(groups.next(redo: true), isNull);

    groups.byID(2)!.isUndone = true;
    groups.byID(1)!.isUndone = true;
    expect(groups.next(redo: false), isNull);
    expect(groups.next(redo: true)!.id, 1);

    groups.byID(1)!.isUndone = false;
    groups.add(group(3));
    expect(groups.next(redo: true), isNull);
    expect(groups.all.map((MPProjectUndoGroup group) => group.id), <int>[1, 3]);
  });
}
