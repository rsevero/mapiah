// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_memory_file_system.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller_operations.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/elements/th_project/th_file_rename_plan.dart';
import 'package:mapiah/src/elements/th_project/th_file_rename_result.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_project_controller_operations_fake.dart';
import 'th_test_aux.dart';

/// A disk that refuses to rename files.
class _NoRenameFileSystem extends MPMemoryFileSystem {
  @override
  void renameFileSync({required String source, required String destination}) =>
      throw FileSystemException('Cannot rename file', source);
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

/// Renaming a file of the project
/// (`docs/plans/2026-12-27-rename-project-file.md`, step 4).
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController project = locator.thProjectController;
  final MPGeneralController general = locator.mpGeneralController;
  final MPFileSystem previousFileSystem = locator.mpFileSystem;

  late Directory tempDir;
  late FakeProjectOperations operations;

  String inTemp(String name) => THProjectPathResolver.canonicalize(
    p.absolute(p.join(tempDir.path, name)),
  );

  String read(String name) => File(inTemp(name)).readAsStringSync();

  bool exists(String name) => File(inTemp(name)).existsSync();

  Future<void> openProject() async {
    File(inTemp('thconfig')).writeAsStringSync(_config);
    File(inTemp('cave.th')).writeAsStringSync(_cave);
    File(inTemp('a.th2')).writeAsStringSync(_th2);
    await project.openProject(inTemp('thconfig'));
    operations.loadCount = 0;
  }

  Future<THFileRenameResult> rename(String name, String newName) =>
      project.renameProjectFile(filePath: inTemp(name), newName: newName);

  Future<THTextEditorController> openText(String name) async {
    final THTextEditorController editor = general.getTextEditorController(
      inTemp(name),
    );

    general.addFileTab(inTemp(name));
    await editor.loadFile(inTemp(name));

    return editor;
  }

  /// Nothing of a rename of `cave.th` to `new.th` is left.
  void expectNotRenamed() {
    expect(exists('cave.th'), isTrue);
    expect(exists('new.th'), isFalse);
    expect(project.nodeByCanonicalPath(inTemp('cave.th')), isNotNull);
    expect(project.nodeByCanonicalPath(inTemp('new.th')), isNull);
    expect(project.textContentSnapshot(inTemp('thconfig')).content, _config);
    expect(project.isParsing, isFalse);
  }

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    tempDir = TH2TextModeTestAux.tempDirectory();
    operations = FakeProjectOperations();
    project.setOperationsForTesting(operations.build());
  });

  tearDown(() async {
    await locator.thProjectUnincludedFilesController.scansFinished();
    project.closeProject();
    general.reset();
    locator.mpFileSystem = previousFileSystem;
    project.setOperationsForTesting(THProjectControllerOperations.defaults());
    locator.mpRecentProjectsController.clear();
  });

  group('renamed', () {
    test('only the name changes on disk, the line that reads the file is an '
        'unsaved edit, and the project is parsed once', () async {
      await openProject();

      final THFileRenameResult result = await rename('cave.th', 'new');

      expect(result.status, THFileRenameStatus.renamed);
      expect(result.plan!.edits, hasLength(1));
      expect(exists('cave.th'), isFalse);
      expect(read('new.th'), _cave);
      expect(read('thconfig'), _config);
      expect(project.dirtyFilePaths, <String>{inTemp('thconfig')});
      expect(project.pendingTextContents, <String, String>{
        inTemp('thconfig'): 'source new.th\n',
      });
      expect(project.nodeByCanonicalPath(inTemp('new.th')), isNotNull);
      expect(project.nodeByCanonicalPath(inTemp('cave.th')), isNull);
      expect(project.projectErrors, isEmpty);
      expect(project.isParsing, isFalse);

      await project.saveProjectFile(project.dirtyFilePaths.single);
      expect(read('thconfig'), 'source new.th\n');
      expect(project.dirtyFilePaths, isEmpty);
      expect(operations.loadCount, 1);
    });

    test('with the reading file open: its text changes, keeps its unsaved '
        'edits, and Undo gives the line back', () async {
      await openProject();

      final THTextEditorController editor = await openText('thconfig');

      editor.setContent('# mine\n$_config');
      await editor.flushPendingReparse();
      operations.loadCount = 0;
      expect(
        (await rename('cave.th', 'new')).status,
        THFileRenameStatus.renamed,
      );
      expect(editor.content, '# mine\nsource new.th\n');
      expect(editor.isDirty, isTrue);
      expect(read('thconfig'), _config);

      /// The editor's own reparse finds the text already parsed.
      await Future<void>.delayed(
        const Duration(
          milliseconds: 3 * mpTextEditorReparseDebounceMilliseconds,
        ),
      );
      expect(operations.loadCount, 1);

      expect((await editor.save()).status, THTextFileSaveStatus.saved);
      expect(read('thconfig'), '# mine\nsource new.th\n');

      final String undone = project
          .textUndoHistoryOf(inTemp('thconfig'))
          .undo(editor.content)!
          .text;

      expect(undone, '# mine\n$_config');
    });

    test('the root file, and then a file it reads', () async {
      await openProject();

      final THTextEditorController cave = await openText('cave.th');

      expect(
        (await rename('thconfig', 'my.thconfig')).status,
        THFileRenameStatus.renamed,
      );
      expect(project.rootConfigPath, inTemp('my.thconfig'));
      expect(project.dirtyFilePaths, isEmpty);
      expect(
        (await rename('cave.th', 'new')).status,
        THFileRenameStatus.renamed,
      );
      expect(cave.canonicalPath, inTemp('new.th'));
      expect(project.dirtyFilePaths, <String>{inTemp('my.thconfig')});
      await project.saveProjectFile(project.dirtyFilePaths.single);
      expect(read('my.thconfig'), 'source new.th\n');
      expect(exists('thconfig'), isFalse);
    });

    test('an open drawing', () async {
      await openProject();

      final TH2FileEditController drawing = general.getTH2FileEditController(
        filename: inTemp('a.th2'),
      );

      await drawing.load();
      general.addFileTab(inTemp('a.th2'));
      expect((await rename('a.th2', 'b')).status, THFileRenameStatus.renamed);
      expect(drawing.filename, inTemp('b.th2'));
      expect(drawing.isOperationBusy, isFalse);
      expect(project.dirtyFilePaths, <String>{inTemp('cave.th')});
      expect(project.projectErrors, isEmpty);
    });
  });

  group('not renamed, and nothing changes', () {
    test('a problem of the plan', () async {
      await openProject();

      final THFileRenameResult result = await rename('cave.th', '');

      expect(result.status, THFileRenameStatus.refused);
      expect(result.plan!.problem, THFileRenameProblem.empty);
      expectNotRenamed();
      expect(operations.loadCount, 0);
    });

    test('the disk refuses it', () async {
      final _NoRenameFileSystem disk = _NoRenameFileSystem();

      disk
        ..createDirectorySync(tempDir.path, recursive: true)
        ..writeAsStringSync(inTemp('thconfig'), _config)
        ..writeAsStringSync(inTemp('cave.th'), _cave)
        ..writeAsStringSync(inTemp('a.th2'), _th2);
      locator.mpFileSystem = disk;
      await project.openProject(inTemp('thconfig'));

      final THFileRenameResult result = await rename('cave.th', 'new');

      expect(result.status, THFileRenameStatus.notRenamedOnDisk);
      expect(result.errorMessage, 'Cannot rename file');
      expect(project.nodeByCanonicalPath(inTemp('cave.th')), isNotNull);
      expect(project.dirtyFilePaths, isEmpty);
    });

    test('the project can not be parsed: the file gets its name '
        'back', () async {
      await openProject();
      operations.loadError = StateError('x');

      expect(
        (await rename('cave.th', 'new')).status,
        THFileRenameStatus.notParsed,
      );
      expectNotRenamed();
      expect(project.dirtyFilePaths, isEmpty);

      operations.loadError = null;
      expect(
        (await rename('cave.th', 'new')).status,
        THFileRenameStatus.renamed,
      );
    });

    test('a text changes meanwhile: the file gets its name back, and the '
        'edit stays', () async {
      await openProject();

      final THTextEditorController cave = await openText('cave.th');
      final MPAsyncGate gate = operations.loadGate = MPAsyncGate();
      final Future<THFileRenameResult> renaming = rename('cave.th', 'new');

      await gate.started;
      expect(exists('new.th'), isTrue);
      cave.setContent('$_cave# x\n');
      gate.release();
      operations.loadGate = null;

      expect((await renaming).status, THFileRenameStatus.projectChanged);
      expectNotRenamed();
      expect(cave.content, '$_cave# x\n');
      expect((await cave.save()).status, THTextFileSaveStatus.saved);
      expect(read('cave.th'), '$_cave# x\n');
    });

    test('the project closes meanwhile', () async {
      await openProject();

      final MPAsyncGate gate = operations.loadGate = MPAsyncGate();
      final Future<THFileRenameResult> renaming = rename('cave.th', 'new');

      await gate.started;
      project.closeProject();
      gate.release();

      expect((await renaming).status, THFileRenameStatus.projectChanged);
      expect(exists('cave.th'), isTrue);
      expect(exists('new.th'), isFalse);
      expect(project.isParsing, isFalse);
    });

    test('the old name is taken meanwhile: the file there is not '
        'replaced', () async {
      await openProject();

      final MPAsyncGate gate = operations.loadGate = MPAsyncGate();
      final Future<THFileRenameResult> renaming = rename('cave.th', 'new');

      await gate.started;
      File(inTemp('cave.th')).writeAsStringSync('# another\n');
      operations.loadError = StateError('x');
      gate.release();

      expect((await renaming).status, THFileRenameStatus.notRenamedBack);
      expect(read('cave.th'), '# another\n');
      expect(read('new.th'), _cave);
    });
  });

  group('at the same time', () {
    test('a save waits for the rename, and does not write the old '
        'name', () async {
      await openProject();

      final THTextEditorController config = await openText('thconfig');
      final THTextEditorController cave = await openText('cave.th');

      cave.setContent('$_cave# x\n');
      await cave.flushPendingReparse();
      config.setContent('$_config# x\n');
      await config.flushPendingReparse();

      final MPAsyncGate gate = operations.loadGate = MPAsyncGate();
      final Future<THFileRenameResult> renaming = rename('cave.th', 'new');

      await gate.started;

      final Future<THTextFileSaveResult> savingCave = cave.save();

      await Future<void>.delayed(Duration.zero);
      expect(operations.writtenPaths, isEmpty);
      gate.release();
      operations.loadGate = null;

      expect((await renaming).status, THFileRenameStatus.renamed);
      await savingCave;
      expect(exists('cave.th'), isFalse);

      expect((await cave.save()).status, THTextFileSaveStatus.saved);
      expect(read('new.th'), '$_cave# x\n');
      expect(exists('cave.th'), isFalse);
    });

    test('no rename during a save, a parse or another rename', () async {
      await openProject();

      final THTextEditorController config = await openText('thconfig');

      config.setContent('$_config# x\n');

      final MPAsyncGate parse = operations.loadGate = MPAsyncGate();
      final MPAsyncGate write = operations.writeGate = MPAsyncGate();
      final Future<THTextFileSaveResult> saving = config.save();

      await parse.started;
      expect((await rename('cave.th', 'new')).status, THFileRenameStatus.busy);
      parse.release();
      operations.loadGate = null;
      await write.started;
      expect(project.isParsing, isFalse);
      expect((await rename('cave.th', 'new')).status, THFileRenameStatus.busy);
      expect(exists('cave.th'), isTrue);
      expect(exists('new.th'), isFalse);
      write.release();
      expect((await saving).status, THTextFileSaveStatus.saved);

      final Future<THFileRenameResult> first = rename('cave.th', 'new');

      expect((await rename('a.th2', 'b')).status, THFileRenameStatus.busy);
      expect((await first).status, THFileRenameStatus.renamed);
    });
  });
}
