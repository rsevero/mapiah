// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_store.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_project_undo_groups.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/th_file_move_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_tree_visible_row.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_autosave_controller.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_workspace_window_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_search_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th_file_rename_plan.dart';
import 'package:mapiah/src/elements/th_project/th_project_parse_error.dart';
import 'package:mapiah/src/elements/th_project_search/th_project_search_scope.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_workspace_window_widget.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

class _IdlePointerActivity implements MPPointerActivity {
  @override
  bool get isPointerDown => false;

  @override
  VoidCallback? onPointersReleased;

  @override
  void dispose() {}
}

const String _config = 'source cave.th\n';

const String _cave =
    'survey cave\n'
    '  input a.th2\n'
    'endsurvey\n';

const String _th2 =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -name 1\n'
    'endscrap\n';

const String _brokenTH2 =
    'encoding utf-8\n'
    'scrap s1\n'
    '  poin 1 1 station -name 1\n'
    'endscrap\n';

/// Everything kept by the path of a project file follows it to its new one
/// (`docs/plans/2026-12-27-rename-project-file.md`, step 3).
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController project = locator.thProjectController;
  final MPGeneralController general = locator.mpGeneralController;

  late Directory tempDir;

  String inTemp(String name) => THProjectPathResolver.canonicalize(
    p.absolute(p.join(tempDir.path, name)),
  );

  void write(String name, String content) =>
      File(inTemp(name)).writeAsStringSync(content);

  Future<void> openProject({String th2 = _th2}) {
    write('thconfig', _config);
    write('cave.th', _cave);
    write('a.th2', th2);

    return project.openProject(inTemp('thconfig'));
  }

  /// Renames [oldName] to [newName] on disk and in the project, with the
  /// lines that read it left as they will be, not registered as edits: that
  /// is step 4.
  Future<void> move(String oldName, String newName) async {
    final String oldPath = inTemp(oldName);
    final THFileRenamePlan plan = project.planFileRename(
      filePath: oldPath,
      newName: newName,
    );

    expect(plan.problem, isNull);
    File(oldPath).renameSync(plan.newPath);

    final Map<String, THProjectContentOverride> overrides = project
        .fileMoveOverrides(
          oldPath: oldPath,
          newPath: plan.newPath,
          newContents: plan.newContents,
        );

    project.applyFileMove(
      oldPath: oldPath,
      newPath: plan.newPath,
      result: THProjectParser.loadFileNode(
        (oldPath == project.rootConfigPath)
            ? plan.newPath
            : project.rootConfigPath,
        contentOverrides: overrides,
      ),
      overrides: overrides,
    );
  }

  Future<THTextEditorController> openText(
    String name, {
    MPWorkspaceWindowController? window,
  }) async {
    final THTextEditorController editor = general.getTextEditorController(
      inTemp(name),
    );

    general.addFileTab(inTemp(name), window: window);
    await editor.loadFile(inTemp(name));

    return editor;
  }

  Future<TH2FileEditController> openTH2(String name) async {
    final TH2FileEditController controller = general.getTH2FileEditController(
      filename: inTemp(name),
    );

    await controller.load();
    general.addFileTab(inTemp(name));

    return controller;
  }

  void addPoint(TH2FileEditController controller) {
    final int scrapMPID = controller.th2File.getScraps().first.mpID;

    controller
      ..setActiveScrap(scrapMPID)
      ..execute(
        MPAddPointCommand(
          newPoint: THPoint.pointTypeFromString(
            parentMPID: scrapMPID,
            pointTypeString: 'station',
            position: THPositionPart(coordinates: const Offset(5, 5)),
          ),
          posCommand: null,
        ),
      );
  }

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    tempDir = TH2TextModeTestAux.tempDirectory();
  });

  tearDown(() async {
    await locator.thProjectUnincludedFilesController.scansFinished();
    project.closeProject();
    general.reset();
    locator.mpRecentProjectsController.clear();
  });

  group('the IDs of the rows', () {
    test('those of the file and of what is in it', () {
      const Map<String, String> moved = <String, String>{
        'file:/x/a.th': 'file:/x/b.th',
        'standalone:/x/a.th': 'standalone:/x/b.th',
        'survey:/x/a.th:3': 'survey:/x/b.th:3',
        'th2el:/x/a.th:12': 'th2el:/x/b.th:12',
        'file:/x/a.th2': 'file:/x/a.th2',
        'file:/x/a.th:2': 'file:/x/a.th:2',
        'survey:/x/a.th2:3': 'survey:/x/a.th2:3',
        'unincluded:header': 'unincluded:header',
        'other': 'other',
      };

      moved.forEach((String rowId, String expected) {
        expect(THFileMoveAux.movedRowId(rowId, '/x/a.th', '/x/b.th'), expected);
      });
    });

    test('a Windows path', () {
      expect(
        THFileMoveAux.movedRowId(
          r'map:C:\x\a.th:3',
          r'C:\x\a.th',
          r'C:\x\b.th',
        ),
        r'map:C:\x\b.th:3',
      );
    });
  });

  group('a text file', () {
    test('keeps its unsaved changes, undo history and tab, and is saved with '
        'its new name', () async {
      await openProject();

      final THTextEditorController editor = await openText('cave.th');
      final MPTextUndoHistory history = project.textUndoHistoryOf(
        inTemp('cave.th'),
      );
      final int revision;

      expect(editor.setContent('$_cave# one\n'), isTrue);
      revision = project.textRevisionOf(inTemp('cave.th'));
      await move('cave.th', 'new');

      final String newPath = inTemp('new.th');

      expect(project.nodeByCanonicalPath(newPath), isNotNull);
      expect(project.nodeByCanonicalPath(inTemp('cave.th')), isNull);
      expect(project.dirtyFilePaths, <String>{newPath});
      expect(project.pendingTextContents, <String, String>{
        newPath: '$_cave# one\n',
      });
      expect(project.savedContentOf(newPath), _cave);
      expect(project.savedContentOf(inTemp('cave.th')), isNull);
      expect(project.textRevisionOf(newPath), revision);
      expect(project.textUndoHistoryOf(newPath), same(history));
      expect(File(newPath).readAsStringSync(), _cave);

      expect(general.allOpenFiles, <String>[newPath]);
      expect(general.getTextEditorControllerIfExists(newPath), same(editor));
      expect(editor.canonicalPath, newPath);
      expect(editor.matchesCurrentProject(), isTrue);

      expect(editor.setContent('$_cave# two\n'), isTrue);
      expect((await editor.save()).status, THTextFileSaveStatus.saved);
      expect(File(newPath).readAsStringSync(), '$_cave# two\n');
      expect(File(inTemp('cave.th')).existsSync(), isFalse);
      expect(project.dirtyFilePaths, isEmpty);
    });

    test('without a tab nor changes', () async {
      await openProject();
      await move('cave.th', 'new');

      expect(project.dirtyFilePaths, isEmpty);
      expect(project.pendingTextContents, isEmpty);
      expect(project.textContentSnapshot(inTemp('new.th')).content, _cave);
      expect(general.allOpenFiles, isEmpty);
    });

    test('its rows stay expanded and selected, and the active tab does not '
        'change the selected row', () async {
      await openProject();
      await openText('cave.th');

      final String survey = 'survey:${inTemp('cave.th')}:1';

      locator.thProjectTreeUIController
        ..expand('file:${inTemp('cave.th')}')
        ..expand(survey);
      project.selectNode(survey);
      await move('cave.th', 'new');

      final String movedSurvey = 'survey:${inTemp('new.th')}:1';

      expect(project.activeSelectedNodeId, movedSurvey);
      expect(
        locator.thProjectTreeUIController.expandedNodeIds,
        allOf(
          containsAll(<String>['file:${inTemp('new.th')}', movedSurvey]),
          isNot(contains(survey)),
        ),
      );
    });

    test('a project command that changed it can still be undone in all its '
        'files', () async {
      await openProject();

      final int groupID = project.nextUndoGroupID();
      final List<String> paths = <String>[
        inTemp('thconfig'),
        inTemp('cave.th'),
      ];

      for (final String path in paths) {
        project.registerTextContentChange(
          canonicalPath: path,
          content: '# x\n${project.textContentSnapshot(path).content}',
          expectedProjectEpoch: project.projectEpoch,
          expectedRootPath: project.rootConfigPath,
          undoMode: MPTextUndoMode.command,
          undoGroupID: groupID,
        );
      }
      project.registerUndoGroup(groupID, MPProjectUndoGroupType.join, paths);
      expect(project.undoGroups, hasLength(1));
      await move('cave.th', 'new');

      final MPProjectUndoGroup group = project.nextUndoGroup(redo: false)!;

      expect(group.filePaths, <String>{inTemp('thconfig'), inTemp('new.th')});
      expect(project.filesBlockingUndoGroup(group, redo: false), isEmpty);
    });

    test('its diagnostics and search results lead to the new name, and the '
        'old one is not listed as not included', () async {
      await openProject();
      await locator.thProjectUnincludedFilesController.scansFinished();

      final THProjectSearchController search =
          locator.thProjectSearchController;

      project.applyTherionRunDiagnostics(<THProjectParseError>[
        THProjectParseError(
          message: 'x',
          severity: THProjectParseErrorSeverity.error,
          filePath: inTemp('cave.th'),
          lineNumber: 2,
        ),
      ]);
      search
        ..scope = THProjectSearchScope.projectFiles
        ..query = 'endsurvey';
      await search.submitQuery();
      expect(search.results.single.displayPath, 'cave.th');
      await move('cave.th', 'new');

      expect(project.compilerErrorsForPath(inTemp('new.th')), hasLength(1));
      expect(search.results.single.canonicalPath, inTemp('new.th'));
      expect(search.results.single.displayPath, 'new.th');
      expect(
        search.results.single.matches.single.canonicalPath,
        inTemp('new.th'),
      );
      expect(locator.thProjectUnincludedFilesController.paths, isEmpty);
      await locator.thProjectUnincludedFilesController.scansFinished();
      expect(locator.thProjectUnincludedFilesController.paths, isEmpty);
    });
  });

  test('the root file: every open text tab can still be edited and saved, '
      'also in another window', () async {
    await openProject();

    final MPWorkspaceWindowController window = general.addWorkspaceWindow();
    final THTextEditorController root = await openText('thconfig');
    final THTextEditorController cave = await openText(
      'cave.th',
      window: window,
    );
    final int epoch = project.projectEpoch;

    expect(root.setContent('$_config# root\n'), isTrue);
    await move('thconfig', 'cave.thconfig');

    final String newRoot = inTemp('cave.thconfig');

    expect(project.rootConfigPath, newRoot);
    expect(project.projectEpoch, epoch);
    expect(general.mainWindow.openFileOrder, <String>[newRoot]);
    expect(window.openFileOrder, <String>[inTemp('cave.th')]);
    expect(locator.mpRecentProjectsController.paths, contains(newRoot));
    expect(
      locator.mpRecentProjectsController.paths,
      isNot(contains(inTemp('thconfig'))),
    );

    expect(cave.setContent('$_cave# cave\n'), isTrue);
    expect((await cave.save()).status, THTextFileSaveStatus.saved);
    expect((await root.save()).status, THTextFileSaveStatus.saved);
    expect(File(newRoot).readAsStringSync(), '$_config# root\n');
    expect(File(inTemp('cave.th')).readAsStringSync(), '$_cave# cave\n');
    expect(File(inTemp('thconfig')).existsSync(), isFalse);
  });

  group('a drawing', () {
    test('keeps its unsaved changes, undo and expanded rows, and is saved '
        'with its new name', () async {
      await openProject();

      final TH2FileEditController controller = await openTH2('a.th2');
      final int scrapMPID = controller.th2File.getScraps().first.mpID;

      addPoint(controller);
      locator.thProjectTreeUIController
        ..expand('file:${inTemp('a.th2')}')
        ..expandedTH2ScrapIds.add(
          th2ElementTreeRowId(
            th2FilePath: inTemp('a.th2'),
            elementMPID: scrapMPID,
          ),
        );
      await move('a.th2', 'b');

      final String newPath = inTemp('b.th2');

      expect(controller.filename, newPath);
      expect(general.allOpenFiles, <String>[newPath]);
      expect(general.getTH2FileEditControllerIfExists(newPath), controller);
      expect(project.dirtyFilePaths, <String>{newPath});
      expect(
        locator.thProjectTreeUIController.isExpanded('file:$newPath'),
        isTrue,
      );
      expect(locator.thProjectTreeUIController.expandedTH2ScrapIds, <String>{
        th2ElementTreeRowId(th2FilePath: newPath, elementMPID: scrapMPID),
      });

      controller.undo();
      expect(project.dirtyFilePaths, isEmpty);
      controller.redo();
      await controller.saveTH2File();
      expect(project.dirtyFilePaths, isEmpty);
      expect(File(newPath).readAsStringSync(), contains('point 5 5 station'));
      expect(File(inTemp('a.th2')).existsSync(), isFalse);
    });

    test('in text mode, broken too', () async {
      await openProject(th2: _brokenTH2);

      final TH2FileEditController controller = await openTH2('a.th2');

      await TH2TextModeTestAux.enter(controller);
      TH2TextModeTestAux.edit(controller, '$_brokenTH2# x\n');
      await move('a.th2', 'b');

      expect(controller.editMode, TH2EditMode.text);
      expect(controller.textEditController!.content, '$_brokenTH2# x\n');

      TH2TextModeTestAux.edit(controller, '$_th2# x\n');
      expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);
      expect(File(inTemp('b.th2')).readAsStringSync(), '$_th2# x\n');
      expect(File(inTemp('a.th2')).existsSync(), isFalse);
    });
  });

  test('the auto save backups are of the new name at once', () async {
    await locator.mpSettingsController.initialized;
    locator.mpSettingsController.setInt(
      MPSettingID.Main_AutoSaveIntervalMinutes,
      mpAutosaveDefaultIntervalMinutes,
    );

    final Directory backups = TH2TextModeTestAux.tempDirectory();
    final MPAutosaveController autosave = MPAutosaveController(
      settingsController: locator.mpSettingsController,
      generalController: general,
      projectController: project,
      autosaveDirectory: () async => backups,
      pointerActivity: _IdlePointerActivity(),
    );

    await autosave.start();
    addTearDown(autosave.endSession);

    Set<String> originalPaths() => <String>{
      for (final FileSystemEntity entity
          in autosave.session!.directory.listSync())
        if (RegExp(r'^\d+\.json$').hasMatch(p.basename(entity.path)))
          MPAutosaveEntry.fromJson(
            jsonDecode(File(entity.path).readAsStringSync())
                as Map<String, dynamic>,
          ).originalPath,
    };

    await openProject();
    addPoint(await openTH2('a.th2'));
    (await openText('thconfig')).setContent('$_config# x\n');
    await autosave.backupNow();
    expect(originalPaths(), <String>{inTemp('a.th2'), inTemp('thconfig')});

    await move('a.th2', 'b');
    await autosave.idle;
    expect(originalPaths(), <String>{inTemp('b.th2'), inTemp('thconfig')});

    await move('thconfig', 'root');
    await autosave.idle;
    expect(originalPaths(), <String>{inTemp('b.th2'), inTemp('root')});
  });

  group('the tab shown', () {
    Future<void> pumpWindow(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: MPWorkspaceWindowWidget(window: general.mainWindow),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('a text tab stays as it was, with its focus', (
      WidgetTester tester,
    ) async {
      late final THTextEditorController editor;

      await tester.runAsync(() async {
        await openProject();
        editor = await openText('cave.th');
      });
      await pumpWindow(tester);
      editor.textFieldFocusNode.requestFocus();
      await tester.pump();

      final State before = tester.state(find.byType(THTextEditorWidget));

      await tester.runAsync(() => move('cave.th', 'new'));
      await tester.pumpAndSettle();

      expect(tester.state(find.byType(THTextEditorWidget)), same(before));
      expect(editor.textFieldFocusNode.hasFocus, isTrue);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('a text tab stays as it was after Save as too', (
      WidgetTester tester,
    ) async {
      late final THTextEditorController editor;
      final TH2TextModeFakeFilePicker picker =
          TH2TextModeTestAux.installPicker();

      await tester.runAsync(() async {
        await openProject();
        editor = await openText('cave.th');
      });
      await pumpWindow(tester);
      editor.textFieldFocusNode.requestFocus();
      await tester.pump();

      final State before = tester.state(find.byType(THTextEditorWidget));

      picker.result = Uri.file(inTemp('copy.th'));
      await tester.runAsync(editor.saveAs);
      await tester.pumpAndSettle();

      expect(general.allOpenFiles, <String>[inTemp('copy.th')]);
      expect(tester.state(find.byType(THTextEditorWidget)), same(before));
      expect(editor.textFieldFocusNode.hasFocus, isTrue);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('a broken drawing edited as text is not loaded again', (
      WidgetTester tester,
    ) async {
      late final TH2FileEditController controller;

      await tester.runAsync(() async {
        await openProject(th2: _brokenTH2);
        controller = await openTH2('a.th2');
        await TH2TextModeTestAux.enter(controller);
      });
      await pumpWindow(tester);
      TH2TextModeTestAux.edit(controller, '$_brokenTH2# x\n');
      await tester.pumpAndSettle();
      await tester.runAsync(() => move('a.th2', 'b'));
      await tester.pumpAndSettle();

      expect(controller.editMode, TH2EditMode.text);
      expect(controller.textEditController!.content, '$_brokenTH2# x\n');
      expect(find.byType(THTextEditorWidget), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    });
  });
}
