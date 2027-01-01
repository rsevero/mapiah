// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_autosave_store.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_autosave_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// A pointer state the test sets: [isPointerDown], and [release] to end the
/// gesture as the last pointer going up does.
class _FakePointerActivity implements MPPointerActivity {
  @override
  bool isPointerDown = false;

  @override
  VoidCallback? onPointersReleased;

  bool isDisposed = false;

  void release() {
    isPointerDown = false;
    onPointersReleased?.call();
  }

  @override
  void dispose() {
    isDisposed = true;
  }
}

const String _validTH2 =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -name 1\n'
    'endscrap\n';

const String _brokenTH2 =
    'encoding utf-8\n'
    'scrap s1\n'
    '  poin 1 1 station -name 1\n'
    'endscrap\n';

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  late Directory autosaveRoot;
  late _FakePointerActivity pointer;
  late MPAutosaveController autosave;

  String canonical(String path) =>
      THProjectPathResolver.canonicalize(p.absolute(path));

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    locator.mpSettingsController.setInt(
      MPSettingID.Main_AutoSaveIntervalMinutes,
      mpAutosaveDefaultIntervalMinutes,
    );
    autosaveRoot = TH2TextModeTestAux.tempDirectory();
    pointer = _FakePointerActivity();
    autosave = MPAutosaveController(
      settingsController: locator.mpSettingsController,
      generalController: locator.mpGeneralController,
      projectController: locator.thProjectController,
      autosaveDirectory: () async => autosaveRoot,
      pointerActivity: pointer,
    );
    await autosave.start();

    /// Registered after the temporary folder's deletion, so it runs before
    /// it: the session's last queued operations still find their folder.
    addTearDown(autosave.endSession);
  });

  tearDown(() async {
    locator.mpSettingsController.setInt(
      MPSettingID.Main_AutoSaveIntervalMinutes,
      mpAutosaveDefaultIntervalMinutes,
    );
  });

  /// The descriptions of the backups in the session folder, by number.
  Map<int, MPAutosaveEntry> entries() {
    final Map<int, MPAutosaveEntry> result = <int, MPAutosaveEntry>{};

    for (final FileSystemEntity entity
        in autosave.session!.directory.listSync()) {
      final String name = p.basename(entity.path);

      if (!RegExp(r'^\d+\.json$').hasMatch(name)) {
        continue;
      }

      final MPAutosaveEntry entry = MPAutosaveEntry.fromJson(
        jsonDecode(File(entity.path).readAsStringSync())
            as Map<String, dynamic>,
      );

      result[entry.number] = entry;
    }

    return result;
  }

  String backupText(int number) =>
      File(p.join(autosave.session!.directory.path, '$number.backup'))
          .readAsStringSync();

  void addPoint(TH2FileEditController controller) {
    final int scrapMPID = controller.th2File.getScraps().first.mpID;

    controller.setActiveScrap(scrapMPID);
    controller.execute(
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

  group('backing up .th2 files', () {
    test('a file with unsaved changes is backed up as Save would write '
        'it, and only once while it stays the same', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _validTH2,
      );

      await autosave.backupNow();
      expect(entries(), isEmpty, reason: 'nothing unsaved yet');

      addPoint(controller);
      await autosave.backupNow();

      final Map<int, MPAutosaveEntry> backedUp = entries();

      expect(backedUp, hasLength(1));

      final MPAutosaveEntry entry = backedUp.values.single;

      expect(entry.kind, MPAutosaveEntryKind.th2);
      expect(entry.originalPath, canonical(controller.th2File.filename));
      expect(entry.displayName, 'file.th2');
      expect(entry.belongsToSessionProject, isFalse);
      expect(entry.originalSize, _validTH2.length);
      expect(entry.originalModifiedMS, isNotNull);

      final int writesAfterFirst = autosave.writeCount;

      await autosave.backupNow();
      expect(autosave.writeCount, writesAfterFirst, reason: 'unchanged');

      final String backup = backupText(entry.number);

      await controller.saveTH2File();
      expect(TH2TextModeTestAux.readFile(controller), backup);
    });

    test('saving, undoing back to the saved state and closing the tab '
        'each delete the backup', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _validTH2,
      );

      addPoint(controller);
      await autosave.backupNow();
      expect(entries(), hasLength(1));

      await controller.saveTH2File();
      await autosave.idle;
      expect(entries(), isEmpty, reason: 'saved');

      addPoint(controller);
      await autosave.backupNow();
      expect(entries(), hasLength(1));

      controller.undo();
      await autosave.idle;
      expect(controller.hasUnsavedChanges, isFalse);
      expect(entries(), isEmpty, reason: 'undone back to the saved state');

      addPoint(controller);
      await autosave.backupNow();
      expect(entries(), hasLength(1));

      locator.mpGeneralController.removeFileTab(
        filename: controller.th2File.filename,
      );
      await autosave.idle;
      expect(entries(), isEmpty, reason: 'tab closed');
    });

    test('a later change rewrites the same backup', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _validTH2,
      );

      addPoint(controller);
      await autosave.backupNow();

      final int number = entries().keys.single;
      final String first = backupText(number);

      addPoint(controller);
      await autosave.backupNow();

      expect(entries().keys, <int>[number]);
      expect(backupText(number), isNot(first));
    });

    test('a new unnamed file is backed up without an original path', () async {
      final TH2FileEditController controller = locator.mpGeneralController
          .getTH2FileEditControllerForNewFile(
            scrapTHID: 'scrap-new',
            scrapOptions: const <THCommandOption>[],
            encoding: mpDefaultEncoding,
          );

      locator.mpGeneralController.addFileTab(controller.th2File.filename);
      addPoint(controller);
      await autosave.backupNow();

      final MPAutosaveEntry entry = entries().values.single;

      expect(entry.kind, MPAutosaveEntryKind.th2);
      expect(entry.originalPath, isEmpty);
      expect(entry.originalModifiedMS, isNull);
      expect(entry.originalSize, isNull);
      expect(backupText(entry.number), contains('scrap scrap-new'));
    });

    test('a broken file edited in text mode is backed up as its text, '
        'even while it still doesn\'t parse', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _brokenTH2,
      );

      await TH2TextModeTestAux.enter(controller);

      const String edited = '$_brokenTH2# still broken\n';

      TH2TextModeTestAux.edit(controller, edited);
      await autosave.backupNow();

      final MPAutosaveEntry entry = entries().values.single;

      expect(entry.kind, MPAutosaveEntryKind.th2Text);
      expect(backupText(entry.number), edited);
    });

    test('a text its encoding can\'t write is backed up in UTF-8, with the '
        'other files', () async {
      final Directory directory = TH2TextModeTestAux.tempDirectory();
      final TH2FileEditController first = await TH2TextModeTestAux.open(
        _validTH2,
        directory: directory,
        name: 'first.th2',
      );
      final TH2FileEditController unencodable = await TH2TextModeTestAux.open(
        _validTH2.replaceFirst('utf-8', 'ISO8859-1'),
        directory: directory,
      );
      final TH2FileEditController last = await TH2TextModeTestAux.open(
        _validTH2,
        directory: directory,
        name: 'last.th2',
      );
      final TH2TextEditController session = await TH2TextModeTestAux.enter(
        unencodable,
      );

      final String edited = '${session.content}# €\n';

      TH2TextModeTestAux.edit(unencodable, edited);
      addPoint(first);
      addPoint(last);
      await autosave.backupNow();

      expect(
        entries().values.map((MPAutosaveEntry entry) => entry.displayName),
        unorderedEquals(<String>['first.th2', 'file.th2', 'last.th2']),
      );

      final MPAutosaveEntry entry = entries().values.singleWhere(
        (MPAutosaveEntry entry) => entry.displayName == 'file.th2',
      );

      expect(entry.kind, MPAutosaveEntryKind.th2Text);
      expect(entry.encoding, mpDefaultEncoding);
      expect(entry.fileEncoding, 'ISO8859-1');
      expect(backupText(entry.number), edited);
    });

    test('a drawing with a character its encoding can\'t write is backed up '
        'in UTF-8, over its previous backup', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _validTH2
            .replaceFirst('utf-8', 'ISO8859-1')
            .replaceFirst('station -name 1', 'label'),
      );

      TH2TextModeTestAux.setPointText(controller, 'é');
      await autosave.backupNow();

      final int number = entries().keys.single;

      expect(backupText(number), contains('-text é'));

      TH2TextModeTestAux.setPointText(controller, '3 €');
      await autosave.backupNow();

      final MPAutosaveEntry entry = entries().values.single;

      expect(entry.number, number);
      expect(entry.kind, MPAutosaveEntryKind.th2);
      expect(entry.encoding, mpDefaultEncoding);
      expect(entry.fileEncoding, 'ISO8859-1');
      expect(backupText(number), controller.serializeForTextMode().$1);
      expect(backupText(number), startsWith('encoding ISO8859-1\n'));
      expect(backupText(number), contains('3 €'));
    });
  });

  group('project text files', () {
    final String fixtureRoot = p.join(
      Directory.current.path,
      'test',
      'auxiliary',
      'th_project',
    );

    test('a thconfig with unsaved text is backed up, and its backup goes '
        'when the project closes', () async {
      final String thconfigPath = p.join(
        fixtureRoot,
        'multiple-sources/thconfig',
      );

      await locator.thProjectController.openProject(thconfigPath);
      await autosave.idle;

      final String root = locator.thProjectController.rootConfigPath;
      const String edited = '# edited\n';

      locator.thProjectController.registerTextContentChange(
        canonicalPath: root,
        content: edited,
        expectedProjectEpoch: locator.thProjectController.projectEpoch,
        expectedRootPath: root,
      );
      await autosave.backupNow();

      final MPAutosaveEntry entry = entries().values.single;

      expect(entry.kind, MPAutosaveEntryKind.text);
      expect(entry.originalPath, root);
      expect(entry.belongsToSessionProject, isTrue);
      expect(backupText(entry.number), edited);

      final int writes = autosave.writeCount;

      await autosave.backupNow();
      expect(autosave.writeCount, writes, reason: 'unchanged');

      locator.thProjectController.closeProject();
      await autosave.idle;
      expect(entries(), isEmpty);
    });

    test('session.json follows the open project', () async {
      File sessionFile() =>
          File(p.join(autosave.session!.directory.path, 'session.json'));
      Object? recordedProject() =>
          (jsonDecode(sessionFile().readAsStringSync())
              as Map<String, dynamic>)['projectRootPath'];

      await autosave.idle;
      expect(recordedProject(), isNull);

      await locator.thProjectController.openProject(
        p.join(fixtureRoot, 'multiple-sources/thconfig'),
      );
      await autosave.idle;
      expect(recordedProject(), locator.thProjectController.rootConfigPath);

      locator.thProjectController.closeProject();
      await autosave.idle;
      expect(recordedProject(), isNull);
    });
  });

  group('timing', () {
    test(
      'a tick during a pointer gesture waits for the gesture to end',
      () async {
        final TH2FileEditController controller = await TH2TextModeTestAux.open(
          _validTH2,
        );

        addPoint(controller);
        pointer.isPointerDown = true;
        autosave.tick();
        await autosave.idle;
        expect(entries(), isEmpty, reason: 'gesture in progress');

        pointer.release();
        await autosave.idle;
        expect(entries(), hasLength(1));
      },
    );

    test('the interval setting drives the timer, and 0 stops it and '
        'deletes the backups', () async {
      expect(
        autosave.timerInterval,
        const Duration(minutes: mpAutosaveDefaultIntervalMinutes),
      );

      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _validTH2,
      );

      addPoint(controller);
      await autosave.backupNow();
      expect(entries(), hasLength(1));

      locator.mpSettingsController.setInt(
        MPSettingID.Main_AutoSaveIntervalMinutes,
        0,
      );
      await autosave.idle;
      expect(autosave.timerInterval, isNull);
      expect(entries(), isEmpty);

      autosave.tick();
      await autosave.idle;
      expect(entries(), isEmpty, reason: 'backups are off');

      locator.mpSettingsController.setInt(
        MPSettingID.Main_AutoSaveIntervalMinutes,
        7,
      );
      expect(autosave.timerInterval, const Duration(minutes: 7));
    });

    test('endSession removes the session folder and stops listening', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _validTH2,
      );

      addPoint(controller);
      await autosave.backupNow();

      final Directory sessionDirectory = autosave.session!.directory;

      await autosave.endSession();
      expect(sessionDirectory.existsSync(), isFalse);
      expect(autosave.timerInterval, isNull);
      expect(pointer.isDisposed, isTrue);

      /// Ending twice, as tearDown does, is harmless.
      await autosave.endSession();
    });
  });
}
