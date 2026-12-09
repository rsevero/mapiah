// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_recovery.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_store.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_autosave_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

class _FakePointerActivity implements MPPointerActivity {
  @override
  bool isPointerDown = false;

  @override
  VoidCallback? onPointersReleased;

  @override
  void dispose() {}
}

const String _recoveredTH2 =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -name 1\n'
    'endscrap\n';

const String _recoveredStandaloneTH2 =
    'encoding utf-8\n'
    'scrap s2\n'
    '  point 2 2 station -name 2\n'
    'endscrap\n';

const String _recoveredThconfig =
    'encoding UTF-8\n'
    'source cave.th\n'
    '# recovered\n';

/// Auto save backups plan, phase 3 (decisions 7, 8 and 11, step 5.4): the
/// recovery choices and how each kind of backup comes back.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  late Directory workDirectory;
  late Directory autosaveRoot;
  late MPAutosaveController autosave;
  late MPAutosaveRecoverer recoverer;

  String canonical(String path) =>
      THProjectPathResolver.canonicalize(p.absolute(path));

  /// A copy of the `two-level` project (thconfig → cave.th → passage.th2)
  /// in [workDirectory]; returns its canonical root path.
  String copyProject(String name) {
    final Directory source = Directory(
      p.join(
        Directory.current.path,
        'test',
        'auxiliary',
        'th_project',
        'two-level',
      ),
    );
    final Directory target = Directory(p.join(workDirectory.path, name))
      ..createSync(recursive: true);

    for (final FileSystemEntity entity in source.listSync()) {
      if (entity is File) {
        entity.copySync(p.join(target.path, p.basename(entity.path)));
      }
    }

    return canonical(p.join(target.path, 'thconfig'));
  }

  int sessionCount = 0;

  /// Writes a dead session (no lock held) with [backups]: entry → text.
  Directory writeDeadSession(
    Map<MPAutosaveEntry, String> backups, {
    String? projectRootPath,
  }) {
    sessionCount++;

    final Directory directory = Directory(
      p.join(autosaveRoot.path, '${1000 + sessionCount}-$sessionCount'),
    )..createSync(recursive: true);

    File(p.join(directory.path, 'session.lock')).createSync();
    File(p.join(directory.path, 'session.json')).writeAsStringSync(
      jsonEncode(<String, dynamic>{'projectRootPath': projectRootPath}),
    );

    for (final MapEntry<MPAutosaveEntry, String> backup in backups.entries) {
      final int number = backup.key.number;

      File(p.join(directory.path, '$number.backup'))
          .writeAsStringSync(backup.value);
      File(p.join(directory.path, '$number.json'))
          .writeAsStringSync(jsonEncode(backup.key.toJson()));
    }

    return directory;
  }

  MPAutosaveEntry entry(
    int number,
    MPAutosaveEntryKind kind,
    String originalPath, {
    bool inProject = false,
    int? modifiedMS,
    int? size,
  }) {
    final FileStat? stat = originalPath.isEmpty
        ? null
        : FileStat.statSync(originalPath);
    final bool exists =
        (stat != null) && (stat.type == FileSystemEntityType.file);

    return MPAutosaveEntry(
      number: number,
      kind: kind,
      originalPath: originalPath,
      belongsToSessionProject: inProject,
      displayName: originalPath.isEmpty ? 'new' : p.basename(originalPath),
      encoding: 'UTF-8',
      lineEnding: '\n',
      originalModifiedMS:
          modifiedMS ?? (exists ? stat.modified.millisecondsSinceEpoch : null),
      originalSize: size ?? (exists ? stat.size : null),
      backupTimeMS: 5000,
    );
  }

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    workDirectory = TH2TextModeTestAux.tempDirectory();
    autosaveRoot = Directory(p.join(workDirectory.path, 'Autosave'))
      ..createSync();
    sessionCount = 0;
    autosave = MPAutosaveController(
      settingsController: locator.mpSettingsController,
      generalController: locator.mpGeneralController,
      projectController: locator.thProjectController,
      autosaveDirectory: () async => autosaveRoot,
      pointerActivity: _FakePointerActivity(),
    );
    await autosave.start();
    addTearDown(autosave.endSession);
    addTearDown(locator.thProjectController.closeProject);
    recoverer = MPAutosaveRecoverer(
      autosaveController: autosave,
      generalController: locator.mpGeneralController,
      projectController: locator.thProjectController,
    );
  });

  Future<MPAutosaveRecoveryModel> model() async =>
      MPAutosaveRecoveryModel.build(await autosave.findRecoverable());

  group('the choices', () {
    test(
      'groups rows by project, the files outside any project last, and '
      'recovers the first project and the outside files by default',
      () async {
        final String rootA = copyProject('a');
        final String rootB = copyProject('b');
        final String standalone = p.join(workDirectory.path, 'alone.th2');

        File(standalone).writeAsStringSync(_recoveredStandaloneTH2);
        writeDeadSession(<MPAutosaveEntry, String>{
          entry(1, MPAutosaveEntryKind.text, rootA, inProject: true):
              _recoveredThconfig,
          entry(2, MPAutosaveEntryKind.th2, standalone): _recoveredTH2,
        }, projectRootPath: rootA);
        writeDeadSession(<MPAutosaveEntry, String>{
          entry(1, MPAutosaveEntryKind.text, rootB, inProject: true):
              _recoveredThconfig,
        }, projectRootPath: rootB);

        final MPAutosaveRecoveryModel choices = await model();

        expect(
          choices.groups.map(
            (MPAutosaveRecoveryGroup group) => group.projectRootPath,
          ),
          <String?>[rootA, rootB, null],
        );
        expect(choices.hasSeveralProjects, isTrue);
        expect(
          choices.groups[0].rows.single.action,
          MPAutosaveRowAction.recover,
        );
        expect(choices.groups[1].rows.single.action, MPAutosaveRowAction.keep);
        expect(
          choices.groups[2].rows.single.action,
          MPAutosaveRowAction.recover,
        );

        /// Only one project per start: recovering a row of the second
        /// project keeps the first project's rows for later.
        choices.setAction(
          choices.groups[1].rows.single,
          MPAutosaveRowAction.recover,
        );
        expect(choices.groups[0].rows.single.action, MPAutosaveRowAction.keep);
        expect(
          choices.groups[1].rows.single.action,
          MPAutosaveRowAction.recover,
        );
        expect(
          choices.groups[2].rows.single.action,
          MPAutosaveRowAction.recover,
        );
      },
    );

    test('tells a changed, a missing and a new original apart', () async {
      final String changed = p.join(workDirectory.path, 'changed.th2');
      final String same = p.join(workDirectory.path, 'same.th2');
      final String missing = p.join(workDirectory.path, 'missing.th2');

      File(changed).writeAsStringSync(_recoveredTH2);
      File(same).writeAsStringSync(_recoveredTH2);
      writeDeadSession(<MPAutosaveEntry, String>{
        entry(1, MPAutosaveEntryKind.th2, changed, size: 1): _recoveredTH2,
        entry(2, MPAutosaveEntryKind.th2, same): _recoveredTH2,
        entry(3, MPAutosaveEntryKind.th2, missing): _recoveredTH2,
        entry(4, MPAutosaveEntryKind.th2, ''): _recoveredTH2,
      });

      final List<MPAutosaveRecoveryRow> rows = (await model()).rows;

      expect(
        rows.map((MPAutosaveRecoveryRow row) => row.originalState),
        <MPAutosaveOriginalState>[
          MPAutosaveOriginalState.changed,
          MPAutosaveOriginalState.unchanged,
          MPAutosaveOriginalState.missing,
          MPAutosaveOriginalState.newFile,
        ],
      );
    });

    test('with the project\'s root file missing, its text files can\'t be '
        'recovered, but its .th2 files still can', () async {
      final String root = copyProject('gone');
      final String th2 = p.join(p.dirname(root), 'passage.th2');
      final MPAutosaveEntry textEntry = entry(
        1,
        MPAutosaveEntryKind.text,
        root,
        inProject: true,
      );

      writeDeadSession(<MPAutosaveEntry, String>{
        textEntry: _recoveredThconfig,
        entry(2, MPAutosaveEntryKind.th2, th2, inProject: true): _recoveredTH2,
      }, projectRootPath: root);
      File(root).deleteSync();

      final MPAutosaveRecoveryModel choices = await model();
      final MPAutosaveRecoveryGroup group = choices.groups.single;

      expect(group.isProjectAvailable, isFalse);
      expect(group.rows[0].canRecover, isFalse);
      expect(group.rows[0].action, MPAutosaveRowAction.keep);
      expect(group.rows[1].canRecover, isTrue);
      expect(group.rows[1].action, MPAutosaveRowAction.recover);
    });
  });

  group('recovering', () {
    test(
      'opens the project first, then brings back its .th2 file in text '
      'mode, its thconfig and the outside files, all as unsaved changes',
      () async {
        final String root = copyProject('project');
        final String passage = canonical(
          p.join(p.dirname(root), 'passage.th2'),
        );
        final String standalone = canonical(
          p.join(workDirectory.path, 'alone.th2'),
        );
        final String passageOnDisk = File(passage).readAsStringSync();

        File(standalone).writeAsStringSync('encoding utf-8\n');

        final Directory dead = writeDeadSession(<MPAutosaveEntry, String>{
          entry(1, MPAutosaveEntryKind.th2Text, passage, inProject: true):
              _recoveredTH2,
          entry(2, MPAutosaveEntryKind.text, root, inProject: true):
              _recoveredThconfig,
          entry(3, MPAutosaveEntryKind.th2, standalone):
              _recoveredStandaloneTH2,
        }, projectRootPath: root);

        final MPAutosaveRecoveryResult result = await recoverer.apply(
          await model(),
        );

        expect(result.failed, isEmpty);
        expect(result.openedProjectRootPath, root);
        expect(locator.thProjectController.rootConfigPath, root);

        /// Opened after the project, so the project's opening didn't close it.
        final TH2FileEditController passageController = locator
            .mpGeneralController
            .getTH2FileEditControllerIfExists(passage)!;

        expect(locator.mpGeneralController.hasOpenTab(passage), isTrue);
        expect(passageController.editMode, TH2EditMode.text);
        expect(passageController.textEditController!.content, _recoveredTH2);
        expect(passageController.hasUnsavedChanges, isTrue);
        expect(File(passage).readAsStringSync(), passageOnDisk);

        final THTextEditorController thconfigTab = locator.mpGeneralController
            .getTextEditorControllerIfExists(root)!;

        expect(locator.mpGeneralController.hasOpenTab(root), isTrue);
        expect(thconfigTab.content, _recoveredThconfig);
        expect(locator.thProjectController.dirtyFilePaths, contains(root));

        final TH2FileEditController standaloneController = locator
            .mpGeneralController
            .getTH2FileEditControllerIfExists(standalone)!;

        expect(
          standaloneController.textEditController!.content,
          _recoveredStandaloneTH2,
        );

        /// The old backups go once this session holds the work.
        expect(dead.existsSync(), isFalse);

        final List<String> liveBackups = autosave.session!.directory
            .listSync()
            .map((FileSystemEntity entity) => p.basename(entity.path))
            .where((String name) => name.endsWith('.backup'))
            .toList();

        expect(liveBackups, hasLength(3));
      },
    );

    test('a missing original comes back as a new file with the backup\'s '
        'text', () async {
      final String missing = p.join(workDirectory.path, 'missing.th2');

      writeDeadSession(<MPAutosaveEntry, String>{
        entry(1, MPAutosaveEntryKind.th2, missing): _recoveredTH2,
      });

      final MPAutosaveRecoveryResult result = await recoverer.apply(
        await model(),
      );

      expect(result.failed, isEmpty);

      final TH2FileEditController controller =
          locator.mpGeneralController.th2FileEditControllers.single;

      expect(controller.th2File.isNewFile, isTrue);
      expect(controller.textEditController!.content, _recoveredTH2);
      expect(controller.hasUnsavedChanges, isTrue);
    });

    test('discarded rows lose their backup; kept rows keep it for the next '
        'start', () async {
      final String keptPath = p.join(workDirectory.path, 'kept.th2');
      final String discardedPath = p.join(workDirectory.path, 'gone.th2');

      File(keptPath).writeAsStringSync(_recoveredTH2);
      File(discardedPath).writeAsStringSync(_recoveredTH2);

      final Directory dead = writeDeadSession(<MPAutosaveEntry, String>{
        entry(1, MPAutosaveEntryKind.th2, keptPath): _recoveredTH2,
        entry(2, MPAutosaveEntryKind.th2, discardedPath): _recoveredTH2,
      });
      final MPAutosaveRecoveryModel choices = await model();

      choices.setAction(choices.rows[0], MPAutosaveRowAction.keep);
      choices.setAction(choices.rows[1], MPAutosaveRowAction.discard);

      final MPAutosaveRecoveryResult result = await recoverer.apply(choices);

      expect(result.failed, isEmpty);
      expect(locator.mpGeneralController.th2FileEditControllers, isEmpty);
      expect(File(p.join(dead.path, '1.backup')).existsSync(), isTrue);
      expect(File(p.join(dead.path, '2.backup')).existsSync(), isFalse);

      /// The next start offers the kept row again.
      expect((await model()).rows.single.entry.originalPath, keptPath);
    });

    test('release keeps every backup and frees the sessions', () async {
      final String path = p.join(workDirectory.path, 'later.th2');

      File(path).writeAsStringSync(_recoveredTH2);

      final Directory dead = writeDeadSession(<MPAutosaveEntry, String>{
        entry(1, MPAutosaveEntryKind.th2, path): _recoveredTH2,
      });

      await recoverer.release(await model());

      expect(File(p.join(dead.path, '1.backup')).existsSync(), isTrue);
      expect((await model()).rows, hasLength(1));
    });

    test('saving a copy writes the backup to the picked file and deletes '
        'the backup', () async {
      final String root = copyProject('gone');
      final Directory dead = writeDeadSession(<MPAutosaveEntry, String>{
        entry(1, MPAutosaveEntryKind.text, root, inProject: true):
            _recoveredThconfig,
      }, projectRootPath: root);

      File(root).deleteSync();

      final TH2TextModeFakeFilePicker picker =
          TH2TextModeTestAux.installPicker();
      final String target = p.join(workDirectory.path, 'copy.thconfig');

      picker.result = Uri.file(target);

      final MPAutosaveRecoveryModel choices = await model();

      expect(await recoverer.saveCopy(choices.rows.single), isTrue);
      expect(File(target).readAsStringSync(), _recoveredThconfig);
      expect(File(p.join(dead.path, '1.backup')).existsSync(), isFalse);

      await recoverer.release(choices);
      expect(dead.existsSync(), isFalse);
    });
  });
}
