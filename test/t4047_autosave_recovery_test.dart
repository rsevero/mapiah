// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_recovery.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_store.dart';
import 'package:mapiah/src/auxiliary/mp_encoding_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th2_text_validator.dart';
import 'package:mapiah/src/controllers/mp_autosave_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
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

/// The real lock probe, counting the locks it holds.
class _CountingLockProbe implements MPAutosaveSessionProbe {
  int held = 0;

  @override
  Future<MPAutosaveSessionLock?> tryLock(File lockFile) async {
    final MPAutosaveSessionLock? lock = await const MPAutosaveFileLockProbe()
        .tryLock(lockFile);

    if (lock == null) {
      return null;
    }

    held++;

    return _CountedLock(lock, this);
  }
}

class _CountedLock implements MPAutosaveSessionLock {
  final MPAutosaveSessionLock _lock;
  final _CountingLockProbe _probe;
  bool _released = false;

  _CountedLock(this._lock, this._probe);

  @override
  Future<void> release() async {
    if (_released) {
      return;
    }

    _released = true;
    _probe.held--;
    await _lock.release();
  }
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

/// Its encoding has é, but not €.
const String _latin1TH2 =
    'encoding ISO8859-1\n'
    '# Entrée\n'
    'scrap s1\n'
    '  point 1 1 label -text é\n'
    'endscrap\n';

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

      File(p.join(directory.path, '$number.backup')).writeAsBytesSync(
        MPEncodingAux.encode(backup.value, backup.key.encoding),
      );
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
    int backupTimeMS = 5000,
    String encoding = 'UTF-8',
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
      encoding: encoding,
      lineEnding: '\n',
      originalModifiedMS:
          modifiedMS ?? (exists ? stat.modified.millisecondsSinceEpoch : null),
      originalSize: size ?? (exists ? stat.size : null),
      backupTimeMS: backupTimeMS,
    );
  }

  Future<void> startAutosave() async {
    autosave = MPAutosaveController(
      settingsController: locator.mpSettingsController,
      generalController: locator.mpGeneralController,
      projectController: locator.thProjectController,
      autosaveDirectory: () async => autosaveRoot,
      pointerActivity: _FakePointerActivity(),
    );
    await autosave.start();
    addTearDown(autosave.endSession);
    recoverer = MPAutosaveRecoverer(
      autosaveController: autosave,
      generalController: locator.mpGeneralController,
      projectController: locator.thProjectController,
    );
  }

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    workDirectory = TH2TextModeTestAux.tempDirectory();
    autosaveRoot = Directory(p.join(workDirectory.path, 'Autosave'))
      ..createSync();
    sessionCount = 0;
    await startAutosave();
    addTearDown(locator.thProjectController.closeProject);
  });

  /// Stops Mapiah as `kill -9` does, then starts it again: only what its
  /// session folder held at that moment is left, without a lock.
  Future<void> crashAndRestart() async {
    final Map<String, Uint8List> left = <String, Uint8List>{
      for (final File file
          in autosave.session!.directory.listSync().whereType<File>())
        if (p.basename(file.path) != 'session.lock')
          p.basename(file.path): file.readAsBytesSync(),
    };

    await autosave.endSession();
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
    sessionCount++;

    final Directory dead = Directory(
      p.join(autosaveRoot.path, '${1000 + sessionCount}-$sessionCount'),
    )..createSync();

    File(p.join(dead.path, 'session.lock')).createSync();
    for (final MapEntry<String, Uint8List> file in left.entries) {
      File(p.join(dead.path, file.key)).writeAsBytesSync(file.value);
    }

    await startAutosave();
  }

  Future<MPAutosaveRecoveryModel> model() async =>
      MPAutosaveRecoveryModel.build(await autosave.findRecoverable());

  group('what is offered', () {
    test('the most recent crashed project and the files outside any '
        'project; other projects wait for a later start', () async {
      final String rootOld = copyProject('old');
      final String rootNew = copyProject('new');
      final String standalone = p.join(workDirectory.path, 'alone.th2');

      File(standalone).writeAsStringSync(_recoveredStandaloneTH2);
      writeDeadSession(<MPAutosaveEntry, String>{
        entry(
          1,
          MPAutosaveEntryKind.text,
          rootOld,
          inProject: true,
          backupTimeMS: 1000,
        ): _recoveredThconfig,
        entry(2, MPAutosaveEntryKind.th2, standalone): _recoveredTH2,
      }, projectRootPath: rootOld);
      writeDeadSession(<MPAutosaveEntry, String>{
        entry(
          1,
          MPAutosaveEntryKind.text,
          rootNew,
          inProject: true,
          backupTimeMS: 9000,
        ): _recoveredThconfig,
      }, projectRootPath: rootNew);

      final MPAutosaveRecoveryModel offered = await model();

      expect(offered.projectRootPath, rootNew);
      expect(offered.isProjectAvailable, isTrue);
      expect(offered.projectRows.single.entry.originalPath, rootNew);
      expect(offered.outsideRows.single.entry.originalPath, standalone);
      expect(offered.otherProjectCount, 1);

      /// Discarding them leaves the older project's backup for the next
      /// start, which offers it.
      await recoverer.discard(offered);

      final MPAutosaveRecoveryModel next = await model();

      expect(next.projectRootPath, rootOld);
      expect(next.outsideRows, isEmpty);
      expect(next.otherProjectCount, 0);
    });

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

        final MPAutosaveRecoveryResult result = await recoverer.recover(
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

      final MPAutosaveRecoveryResult result = await recoverer.recover(
        await model(),
      );

      expect(result.failed, isEmpty);

      final TH2FileEditController controller =
          locator.mpGeneralController.th2FileEditControllers.single;

      expect(controller.th2File.isNewFile, isTrue);
      expect(controller.textEditController!.content, _recoveredTH2);
      expect(controller.hasUnsavedChanges, isTrue);

      /// Save As suggests the original's name in its folder, even when the
      /// picker last opened elsewhere.
      final TH2TextModeFakeFilePicker picker =
          TH2TextModeTestAux.installPicker();
      final Directory elsewhere = Directory(
        p.join(workDirectory.path, 'elsewhere'),
      )..createSync();

      locator.mpGeneralController.lastAccessedDirectory = elsewhere.path;

      expect(await controller.saveAsTH2File(), TH2FileSaveStatus.cancelled);
      expect(picker.lastFileName, 'missing.th2');
      expect(
        picker.lastInitialDirectory,
        p.normalize(p.absolute(workDirectory.path)),
      );
    });

    test('a missing original whose folder is gone too suggests its name '
        'in the last folder used', () async {
      final String missing = p.join(workDirectory.path, 'gone', 'cave.th2');

      writeDeadSession(<MPAutosaveEntry, String>{
        entry(1, MPAutosaveEntryKind.th2, missing): _recoveredTH2,
      });
      await recoverer.recover(await model());

      final TH2TextModeFakeFilePicker picker =
          TH2TextModeTestAux.installPicker();

      locator.mpGeneralController.lastAccessedDirectory = workDirectory.path;

      expect(
        await locator.mpGeneralController.th2FileEditControllers.single
            .saveAsTH2File(),
        TH2FileSaveStatus.cancelled,
      );
      expect(picker.lastFileName, 'cave.th2');
      expect(
        picker.lastInitialDirectory,
        p.normalize(p.absolute(workDirectory.path)),
      );
    });

    test(
      'a recovered file that was new and unnamed suggests untitled.th2',
      () async {
        writeDeadSession(<MPAutosaveEntry, String>{
          entry(1, MPAutosaveEntryKind.th2, ''): _recoveredTH2,
        });
        await recoverer.recover(await model());

        final TH2TextModeFakeFilePicker picker =
            TH2TextModeTestAux.installPicker();

        expect(
          await locator.mpGeneralController.th2FileEditControllers.single
              .saveAsTH2File(),
          TH2FileSaveStatus.cancelled,
        );
        expect(picker.lastFileName, 'untitled.th2');
      },
    );

    test('a recovered .th2 file puts the cursor on its first scrap\'s line '
        'in the recovered text, so leaving text mode keeps the first scrap '
        'active, as a normal open does', () async {
      const String onDisk =
          'encoding utf-8\n'
          'scrap a\n'
          '  point 1 1 station -name 1\n'
          'endscrap\n'
          'scrap b\n'
          '  point 2 2 station -name 2\n'
          'endscrap\n';
      const String backup =
          'encoding utf-8\n'
          '# added before the crash\n'
          'comment\n'
          'scrap not-a-scrap\n'
          'endcomment\n'
          'scrap a\n'
          '  point 1 1 station -name 1\n'
          'endscrap\n'
          'scrap b\n'
          '  point 2 2 station -name 2\n'
          '  point 3 3 station -name 3\n'
          'endscrap\n';
      final String path = p.join(workDirectory.path, 'two-scraps.th2');

      File(path).writeAsStringSync(onDisk);
      writeDeadSession(<MPAutosaveEntry, String>{
        entry(1, MPAutosaveEntryKind.th2, path): backup,
      });

      final MPAutosaveRecoveryResult result = await recoverer.recover(
        await model(),
      );

      expect(result.failed, isEmpty);

      final TH2FileEditController controller = locator.mpGeneralController
          .getTH2FileEditControllerIfExists(canonical(path))!;
      final TH2TextEditController session = controller.textEditController!;
      final int scrapLine = backup.split('\n').indexOf('scrap a');

      expect(session.content, backup);
      expect(session.cursorLine, scrapLine);
      expect(session.cursorColumn, 0);
      expect(
        session.pendingSelectionRange,
        TextRange.collapsed(backup.indexOf('\nscrap a') + 1),
      );

      await controller.leaveTextMode();

      expect(controller.editMode, TH2EditMode.canvas);
      expect(
        controller.activeScrapID,
        controller.th2File.elementByTHID('a').mpID,
      );
    });

    test('with the project\'s main file gone, Recover writes its text '
        'files next to their originals with a timestamped .recovered name, '
        'never over a file, and opens its .th2 files standalone', () async {
      final String root = copyProject('gone');
      final String th2 = canonical(p.join(p.dirname(root), 'passage.th2'));
      final MPAutosaveEntry textEntry = entry(
        1,
        MPAutosaveEntryKind.text,
        root,
        inProject: true,
        backupTimeMS: DateTime(2026, 12, 9, 10, 30).millisecondsSinceEpoch,
      );

      writeDeadSession(<MPAutosaveEntry, String>{
        textEntry: _recoveredThconfig,
        entry(2, MPAutosaveEntryKind.th2, th2, inProject: true): _recoveredTH2,
      }, projectRootPath: root);
      File(root).deleteSync();

      /// A file already there under the first name is never overwritten.
      final String taken = '$root.recovered-20261209-103000';

      File(taken).writeAsStringSync('taken');

      final MPAutosaveRecoveryModel offered = await model();

      expect(offered.isProjectAvailable, isFalse);

      final MPAutosaveRecoveryResult result = await recoverer.recover(offered);

      expect(result.failed, isEmpty);
      expect(result.openedProjectRootPath, isNull);
      expect(result.writtenCopies, <String>['$taken-2']);
      expect(File('$taken-2').readAsStringSync(), _recoveredThconfig);
      expect(File(taken).readAsStringSync(), 'taken');
      expect(
        locator.mpGeneralController
            .getTH2FileEditControllerIfExists(th2)!
            .textEditController!
            .content,
        _recoveredTH2,
      );
      expect((await model()).isEmpty, isTrue);
    });

    /// Adds a € to the drawing [contents], which its encoding lacks, on the
    /// canvas or in its text. Returns its path and the text lost by a crash.
    Future<(String, String)> openWithEuro(
      String contents, {
      required bool inTextMode,
    }) async {
      final String path = canonical(p.join(workDirectory.path, 'euro.th2'));

      File(path).writeAsBytesSync(latin1.encode(contents));

      final TH2FileEditController controller = locator.mpGeneralController
          .getTH2FileEditController(filename: path);

      await controller.load();
      locator.mpGeneralController.addFileTab(path);

      if (inTextMode) {
        final TH2TextEditController session = await TH2TextModeTestAux.enter(
          controller,
        );
        final String edited = session.content.replaceFirst(
          '-text é',
          '-text "3 €"',
        );

        TH2TextModeTestAux.edit(controller, edited);

        return (path, edited);
      }

      TH2TextModeTestAux.setPointText(controller, '3 €');

      return (path, controller.serializeForTextMode().$1);
    }

    for (final (String name, bool inTextMode, String contents)
        in <(String, bool, String)>[
          ('on the canvas', false, _latin1TH2),
          ('in its text', true, _latin1TH2),
          (
            'with Windows line endings',
            false,
            _latin1TH2.replaceAll('\n', '\r\n'),
          ),
        ]) {
      test('a drawing with a character its encoding lacks, $name, survives '
          'two crashes, and can be corrected and saved', () async {
        final (String path, String lost) = await openWithEuro(
          contents,
          inTextMode: inTextMode,
        );
        final Uint8List onDisk = File(path).readAsBytesSync();

        expect(lost, contains('€'));
        expect(lost, startsWith('encoding ISO8859-1'));
        await autosave.backupNow();

        for (int crash = 1; crash <= 2; crash++) {
          await crashAndRestart();

          final MPAutosaveRecoveryModel offered = await model();

          expect(
            offered.rows.single.originalState,
            MPAutosaveOriginalState.unchanged,
          );
          expect((await recoverer.recover(offered)).failed, isEmpty);

          final TH2FileEditController recovered = locator.mpGeneralController
              .getTH2FileEditControllerIfExists(path)!;

          expect(recovered.editMode, TH2EditMode.text);
          expect(recovered.textEditController!.content, lost);
          expect(recovered.hasUnsavedChanges, isTrue);
          expect(recovered.th2File.encoding, 'ISO8859-1');
          expect(File(path).readAsBytesSync(), onDisk);
        }

        /// The message above the text leads to the character.
        final TH2FileEditController controller = locator.mpGeneralController
            .getTH2FileEditControllerIfExists(path)!;

        expect(
          await controller.saveTH2File(),
          TH2FileSaveStatus.textHasProblems,
        );

        final TH2TextDiagnostic problem =
            controller.textApplyRejection!.diagnostics.single;

        expect(problem.kind, TH2TextDiagnosticKind.unencodableCharacter);
        expect(
          problem.line,
          lost.split('\n').indexWhere((String line) => line.contains('€')),
        );
        expect(File(path).readAsBytesSync(), onDisk);

        final String corrected = lost.replaceFirst('€', 'è');

        TH2TextModeTestAux.edit(controller, corrected);
        expect(await controller.saveTH2File(), TH2FileSaveStatus.saved);
        expect(File(path).readAsBytesSync(), latin1.encode(corrected));
      });
    }

    test('a deleted drawing with a character its encoding lacks comes back '
        'as a new file in that encoding', () async {
      final (String path, String lost) = await openWithEuro(
        _latin1TH2,
        inTextMode: false,
      );

      await autosave.backupNow();
      File(path).deleteSync();

      /// The second time, it comes from the backup of a new file.
      for (int crash = 1; crash <= 2; crash++) {
        await crashAndRestart();
        expect((await recoverer.recover(await model())).failed, isEmpty);

        final TH2FileEditController controller =
            locator.mpGeneralController.th2FileEditControllers.single;

        expect(controller.th2File.isNewFile, isTrue);
        expect(controller.textEditController!.content, lost);
      }

      /// Corrected, it is saved in the encoding its text names.
      final TH2FileEditController controller =
          locator.mpGeneralController.th2FileEditControllers.single;
      final String corrected = lost.replaceFirst('€', 'è');

      TH2TextModeTestAux.installPicker().result = Uri.file(path);
      TH2TextModeTestAux.edit(controller, corrected);
      expect(await controller.saveAsTH2File(), TH2FileSaveStatus.saved);
      expect(File(path).readAsBytesSync(), latin1.encode(corrected));
    });

    test('a new drawing with a character its encoding lacks comes back in '
        'that encoding', () async {
      final TH2FileEditController controller = locator.mpGeneralController
          .getTH2FileEditControllerForNewFile(
            scrapTHID: 'new',
            scrapOptions: const <THCommandOption>[],
            encoding: 'ISO8859-1',
          );

      locator.mpGeneralController.addFileTab(controller.th2File.filename);

      final TH2TextEditController session = await TH2TextModeTestAux.enter(
        controller,
      );
      final String lost = '${session.content}# €\n';

      TH2TextModeTestAux.edit(controller, lost);
      await autosave.backupNow();
      await crashAndRestart();
      expect((await recoverer.recover(await model())).failed, isEmpty);

      final TH2FileEditController recovered =
          locator.mpGeneralController.th2FileEditControllers.single;

      expect(recovered.th2File.isNewFile, isTrue);
      expect(recovered.textEditController!.content, lost);
    });

    test('a backup Mapiah 1.7.0 or earlier wrote, in the encoding of the '
        'drawing, comes back exactly', () async {
      final String existing = canonical(
        p.join(workDirectory.path, 'existing.th2'),
      );
      final String missing = canonical(
        p.join(workDirectory.path, 'missing.th2'),
      );
      final String backup = _latin1TH2.replaceFirst('-text é', '-text "é è"');

      File(existing).writeAsBytesSync(latin1.encode(_latin1TH2));

      final Directory dead = writeDeadSession(<MPAutosaveEntry, String>{
        entry(1, MPAutosaveEntryKind.th2, existing, encoding: 'ISO8859-1'):
            backup,
        entry(2, MPAutosaveEntryKind.th2Text, missing, encoding: 'ISO8859-1'):
            backup,
      });

      /// Those versions wrote no encoding of the file.
      for (final int number in <int>[1, 2]) {
        final File description = File(p.join(dead.path, '$number.json'));
        final Map<String, dynamic> json =
            jsonDecode(description.readAsStringSync()) as Map<String, dynamic>;

        json.remove('fileEncoding');
        description.writeAsStringSync(jsonEncode(json));
        expect(
          File(p.join(dead.path, '$number.backup')).readAsBytesSync(),
          latin1.encode(backup),
        );
      }

      expect((await recoverer.recover(await model())).failed, isEmpty);

      final List<TH2FileEditController> controllers = locator
          .mpGeneralController
          .th2FileEditControllers
          .toList();

      expect(controllers, hasLength(2));
      for (final TH2FileEditController controller in controllers) {
        expect(controller.textEditController!.content, backup);
      }
    });

    /// The text of a backup, then the text and the bytes of its copy.
    for (final (String name, String backup, String copy, List<int> bytes)
        in <(String, String, String, List<int>)>[
          (
            'the encoding its text names',
            '# Entrée\r\nencoding ISO8859-1 # été\r\nsource cave.th\r\n',
            '# Entrée\r\nencoding ISO8859-1 # été\r\nsource cave.th\r\n',
            latin1.encode(
              '# Entrée\r\nencoding ISO8859-1 # été\r\nsource cave.th\r\n',
            ),
          ),
          (
            'UTF-8, which its encoding line then names, when the encoding its '
                'text names lacks a character',
            '# encoding ISO8859-1\r\n\r\n  Encoding  iso8859-1 # 3 €\r\n'
                'source cave.th\r\n# encoding ISO8859-1\r\n',
            '# encoding ISO8859-1\r\n\r\n  Encoding  UTF-8 # 3 €\r\n'
                'source cave.th\r\n# encoding ISO8859-1\r\n',
            utf8.encode(
              '# encoding ISO8859-1\r\n\r\n  Encoding  UTF-8 # 3 €\r\n'
              'source cave.th\r\n# encoding ISO8859-1\r\n',
            ),
          ),
          (
            'UTF-8 without an encoding line, with its invalid bytes',
            'source cave.th\n# €\uF7E9\n',
            'source cave.th\n# €\uF7E9\n',
            <int>[...utf8.encode('source cave.th\n# €'), 0xE9, 0x0A],
          ),
        ]) {
      test('a recovered copy is written in $name', () async {
        final String root = copyProject('gone');

        writeDeadSession(<MPAutosaveEntry, String>{
          entry(1, MPAutosaveEntryKind.text, root, inProject: true): backup,
        }, projectRootPath: root);
        File(root).deleteSync();

        final MPAutosaveRecoveryResult result = await recoverer.recover(
          await model(),
        );

        expect(result.failed, isEmpty);

        final String copyPath = result.writtenCopies.single;

        expect(File(copyPath).readAsBytesSync(), bytes);
        expect(THProjectParser.readFileContent(copyPath).content, copy);
      });
    }

    test('Discard deletes every offered backup', () async {
      final String path = p.join(workDirectory.path, 'gone.th2');

      File(path).writeAsStringSync(_recoveredTH2);

      final Directory dead = writeDeadSession(<MPAutosaveEntry, String>{
        entry(1, MPAutosaveEntryKind.th2, path): _recoveredTH2,
        entry(2, MPAutosaveEntryKind.th2, ''): _recoveredTH2,
      });

      await recoverer.discard(await model());

      expect(locator.mpGeneralController.th2FileEditControllers, isEmpty);
      expect(dead.existsSync(), isFalse);
    });

    test('ending the session releases the locks of the crashed sessions '
        'found, so their folders can be deleted on Windows too', () async {
      final _CountingLockProbe probe = _CountingLockProbe();
      final Directory root = Directory(p.join(workDirectory.path, 'Locks'))
        ..createSync();
      final MPAutosaveController counted = MPAutosaveController(
        settingsController: locator.mpSettingsController,
        generalController: locator.mpGeneralController,
        projectController: locator.thProjectController,
        autosaveDirectory: () async => root,
        pointerActivity: _FakePointerActivity(),
        probe: probe,
      );

      await counted.start();
      addTearDown(counted.endSession);

      final Directory dead = Directory(p.join(root.path, '1-1'))..createSync();

      File(p.join(dead.path, 'session.lock')).createSync();
      File(p.join(dead.path, '1.backup')).writeAsStringSync(_recoveredTH2);
      File(p.join(dead.path, '1.json')).writeAsStringSync(
        jsonEncode(
          entry(
            1,
            MPAutosaveEntryKind.th2,
            p.join(workDirectory.path, 'locked.th2'),
          ).toJson(),
        ),
      );

      expect(await counted.findRecoverable(), hasLength(1));

      /// Its own session's lock and the crashed one's.
      expect(probe.held, 2);

      await counted.endSession();

      expect(probe.held, 0);
      expect(File(p.join(dead.path, '1.backup')).existsSync(), isTrue);
    });

    test('release, when nothing was decided, keeps every backup', () async {
      final String path = p.join(workDirectory.path, 'later.th2');

      File(path).writeAsStringSync(_recoveredTH2);

      final Directory dead = writeDeadSession(<MPAutosaveEntry, String>{
        entry(1, MPAutosaveEntryKind.th2, path): _recoveredTH2,
      });

      await recoverer.release(await model());

      expect(File(p.join(dead.path, '1.backup')).existsSync(), isTrue);
      expect((await model()).rows, hasLength(1));
    });
  });
}
