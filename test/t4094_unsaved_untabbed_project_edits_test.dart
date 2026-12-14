// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_project_controller_test_aux.dart';
import 'th_test_aux.dart';

const String _cave =
    'survey cave\n'
    '  centreline\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    'endsurvey\n';

const String _edited =
    'survey cave\n'
    '  centreline\n'
    '    1 2 10 0 0\n'
    '  endcentreline\n'
    '  equate 1 2\n'
    'endsurvey\n';

/// A project command such as _Equate stations…_ changes a `.th` file that
/// has no tab: the change is still an unsaved file, which the
/// unsaved-changes guard asks about and saves, and _Save all_ writes.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final MPGeneralController general = locator.mpGeneralController;

  late List<String> questions;
  late Queue<MPUnsavedChangesDecision> answers;
  late MPUnsavedChangesGuard guard;
  late String config;
  late String cave;

  Future<MPUnsavedChangesDecision> fakePrompt(
    MPUnsavedFile file, {
    required bool offerSaveAll,
  }) async {
    questions.add(file.filename);

    return answers.removeFirst();
  }

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    questions = <String>[];
    answers = Queue<MPUnsavedChangesDecision>();
    guard = MPUnsavedChangesGuard(
      prompt: fakePrompt,
      waitForFrame: () async {},
      showMessage: (_) {},
    );

    final Directory directory = TH2TextModeTestAux.tempDirectory();

    String write(String name, String contents) {
      final String path = p.join(directory.path, name);

      File(path).writeAsStringSync(contents);

      return THProjectPathResolver.canonicalize(p.absolute(path));
    }

    config = write('thconfig', 'encoding UTF-8\nsource cave.th\n');
    cave = write('cave.th', _cave);
    await locator.thProjectController.openProject(config);
    await THProjectControllerTestAux.editAndFlush(
      locator.thProjectController,
      filePath: cave,
      content: _edited,
    );
  });

  tearDown(() {
    locator.thProjectController.closeProject();
    general.reset();
  });

  test('an edit of a file without a tab is an unsaved file', () {
    expect(general.mainWindow.openFileOrder, isNot(contains(cave)));
    expect(
      general.unsavedFiles().map((MPUnsavedFile file) => file.filename),
      <String>[cave],
    );
  });

  test('closing the project asks about it, and Save writes it', () async {
    answers.add(MPUnsavedChangesDecision.save);

    expect(await guard.closeProject(), isTrue);

    expect(questions, <String>[cave]);
    expect(File(cave).readAsStringSync(), _edited);
  });

  test("Don't save drops it", () async {
    answers.add(MPUnsavedChangesDecision.discard);

    expect(await guard.closeProject(), isTrue);
    expect(File(cave).readAsStringSync(), _cave);
  });

  test('Save all writes every unsaved file, with or without a tab', () async {
    expect(await guard.saveAll(), isTrue);

    expect(File(cave).readAsStringSync(), _edited);
    expect(general.unsavedFiles(), isEmpty);
    expect(questions, isEmpty);
  });
}
