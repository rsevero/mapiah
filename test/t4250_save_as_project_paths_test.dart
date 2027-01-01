// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/controllers/th_text_file_save_as_result.dart';
import 'package:mapiah/src/controllers/th_text_file_save_result.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// _Save as_ of a file of the project keeps every line reading the file it
/// read, by Therion's rules: a `source` line starts from the folder of the
/// root file, whatever file it is in, and an `input` line from the folder of
/// its own file.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController project = locator.thProjectController;
  final MPGeneralController general = locator.mpGeneralController;

  late Directory tempDir;

  String inTemp(String name) => THProjectPathResolver.canonicalize(
    p.absolute(p.joinAll(<String>[tempDir.path, ...name.split('/')])),
  );

  String textOf(String name) =>
      project.textContentSnapshot(inTemp(name)).content;

  Future<void> open(
    Map<String, String> files, {
    String root = 'thconfig',
  }) async {
    for (final MapEntry<String, String> file in files.entries) {
      File(inTemp(file.key))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(file.value);
    }
    await project.openProject(inTemp(root));
    expect(project.projectErrors, isEmpty);
  }

  Future<THTextEditorController> openTab(String name) async {
    final THTextEditorController editor = general.getTextEditorController(
      inTemp(name),
    );

    general.addFileTab(inTemp(name));
    await editor.loadFile(inTemp(name));

    return editor;
  }

  Future<void> saveAs(String name, String newName) async {
    File(inTemp(newName)).parent.createSync(recursive: true);

    final THTextFileSaveAsResult result = await project.saveTextProjectFileAs(
      oldCanonicalPath: inTemp(name),
      newCanonicalPath: inTemp(newName),
      requestedRevision: project.textRevisionOf(inTemp(name)),
      expectedProjectEpoch: project.projectEpoch,
      expectedRootPath: project.rootConfigPath,
    );

    expect(result.status, THTextFileSaveAsStatus.saved);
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

  const String cave = 'survey cave\nendsurvey\n';

  group('source lines in a configuration file of another folder', () {
    test('of the saved file', () async {
      await open(<String, String>{
        'thconfig': 'input config/sub.thc\n',
        'config/sub.thc': 'source cave.th # the cave\n',
        'cave.th': cave,
      });
      await saveAs('cave.th', 'data/new.th');
      expect(textOf('config/sub.thc'), 'source ./data/new.th # the cave\n');
      expect(project.nodeByCanonicalPath(inTemp('data/new.th')), isNotNull);
      expect(project.nodeByCanonicalPath(inTemp('cave.th')), isNull);
      expect(project.projectErrors, isEmpty);
    });

    test('found through the search path', () async {
      await open(<String, String>{
        'thconfig': 'input config/sub.thc\n',
        'config/sub.thc': 'source cave.th\n',
        'config/cave.th': cave,
      });
      await saveAs('config/cave.th', 'config/new.th');
      expect(textOf('config/sub.thc'), 'source ./config/new.th\n');
      expect(project.nodeByCanonicalPath(inTemp('config/new.th')), isNotNull);
      expect(project.projectErrors, isEmpty);
    });

    test('stay as they are when the configuration file itself is saved in '
        'another folder', () async {
      await open(<String, String>{
        'thconfig': 'input config/sub.thc\n',
        'config/sub.thc': 'source cave.th\ninput layout.thc\n',
        'config/layout.thc': 'encoding utf-8\n',
        'cave.th': cave,
      });
      await saveAs('config/sub.thc', 'other/deep/sub.thc');
      expect(
        File(inTemp('other/deep/sub.thc')).readAsStringSync(),
        'source cave.th\ninput ../../config/layout.thc\n',
      );
      expect(textOf('thconfig'), 'input ./other/deep/sub.thc\n');
      expect(project.nodeByCanonicalPath(inTemp('cave.th')), isNotNull);
      expect(project.projectErrors, isEmpty);
    });

    test('follow the root file saved in another folder', () async {
      await open(<String, String>{
        'thconfig': 'input config/sub.thc\nsource main.th\n',
        'config/sub.thc': 'source cave.th\n',
        'main.th': 'survey main\nendsurvey\n',
        'cave.th': cave,
      });
      await saveAs('thconfig', 'run/thconfig');
      expect(
        textOf('run/thconfig'),
        'input ../config/sub.thc\nsource ../main.th\n',
      );
      expect(textOf('config/sub.thc'), 'source ../cave.th\n');
      expect(project.nodeByCanonicalPath(inTemp('cave.th')), isNotNull);
      expect(project.projectErrors, isEmpty);
    });

    test('found in the folder of the configuration file, which is saved in '
        'another one', () async {
      await open(<String, String>{
        'thconfig': 'input config/sub.thc\n',
        'config/sub.thc': 'source cave.th\n',
        'config/cave.th': cave,
      });
      await saveAs('config/sub.thc', 'other/sub.thc');
      expect(project.nodeByCanonicalPath(inTemp('config/cave.th')), isNotNull);
      expect(project.projectErrors, isEmpty);
    });
  });

  test('an input line that finds the file through the search path', () async {
    await open(<String, String>{
      'thconfig': 'input config/sub.thc\n',
      'config/sub.thc': 'source data/main.th\n',
      'data/main.th': 'survey main\n  input cave.th\nendsurvey\n',
      'config/cave.th': cave,
    });
    await saveAs('config/cave.th', 'config/new.th');
    expect(
      textOf('data/main.th'),
      'survey main\n  input ../config/new.th\nendsurvey\n',
    );
    expect(project.nodeByCanonicalPath(inTemp('config/new.th')), isNotNull);
    expect(project.projectErrors, isEmpty);
  });

  group('the other open text tabs', () {
    test(
      'can be edited, saved and undone after the root file is saved as',
      () async {
        await open(<String, String>{
          'thconfig': 'source cave.th\n',
          'cave.th': cave,
        });

        final THTextEditorController editor = await openTab('cave.th');

        await saveAs('thconfig', 'new.thconfig');
        expect(project.rootConfigPath, inTemp('new.thconfig'));
        expect(editor.matchesCurrentProject(), isTrue);

        editor.setContent('survey edited\nendsurvey\n');
        expect(editor.lastOperationRejectedByProjectChange, isFalse);
        expect(project.dirtyFilePaths, <String>{inTemp('cave.th')});

        final THTextFileSaveResult saved = await editor.save();

        expect(saved.status, THTextFileSaveStatus.saved);
        expect(
          File(inTemp('cave.th')).readAsStringSync(),
          'survey edited\nendsurvey\n',
        );
        editor.undo();
        expect(editor.content, cave);
        await editor.flushPendingReparse();
        expect(textOf('cave.th'), cave);
      },
    );

    test('show the lines that Save as changed', () async {
      await open(<String, String>{
        'thconfig': 'source cave.th\n',
        'cave.th': cave,
      });

      final THTextEditorController config = await openTab('thconfig');

      await saveAs('cave.th', 'new.th');
      expect(config.content, 'source ./new.th\n');
      expect(config.isDirty, isTrue);
      expect((await config.save()).status, THTextFileSaveStatus.saved);
      expect(File(inTemp('thconfig')).readAsStringSync(), 'source ./new.th\n');
    });
  });
}
