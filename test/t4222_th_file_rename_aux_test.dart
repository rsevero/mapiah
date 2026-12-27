// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_memory_file_system.dart';
import 'package:mapiah/src/auxiliary/th_file_rename_aux.dart';
import 'package:mapiah/src/auxiliary/th_include_lines_aux.dart';
import 'package:mapiah/src/auxiliary/mp_file_system.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_project/th_file_rename_plan.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_include_path_resolver.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// A file system whose names ignore case, as those of Windows and macOS.
class _IgnoreCaseFileSystem extends MPMemoryFileSystem {
  String _real(String path) {
    if (super.typeSync(path) != MPFileSystemEntityType.notFound) {
      return path;
    }

    return super
            .listDirectorySync(p.dirname(path))
            .map((MPFileSystemEntry entry) => entry.path)
            .where((String other) => other.toLowerCase() == path.toLowerCase())
            .firstOrNull ??
        path;
  }

  @override
  bool fileExistsSync(String path) => super.fileExistsSync(_real(path));

  @override
  MPFileSystemEntityType typeSync(String path, {bool followLinks = true}) =>
      super.typeSync(_real(path), followLinks: followLinks);
}

/// Planning the rename of a project file
/// (`docs/plans/2026-12-27-rename-project-file.md`, step 2).
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  final THProjectController controller = mpLocator.thProjectController;
  final MPFileSystem previousFileSystem = mpLocator.mpFileSystem;

  late Directory tempDir;

  String inTemp(String path) => THProjectPathResolver.canonicalize(
    p.absolute(p.joinAll(<String>[tempDir.path, ...path.split('/')])),
  );

  void write(String path, String content, {bool isLatin1 = false}) {
    final File file = File(inTemp(path));

    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(
      isLatin1 ? latin1.encode(content) : utf8.encode(content),
    );
  }

  Future<void> open(Map<String, String> files, {String root = 'thconfig'}) {
    files.forEach(write);

    return controller.openProject(inTemp(root));
  }

  THFileRenamePlan planOf(String path, String newName) =>
      controller.planFileRename(filePath: inTemp(path), newName: newName);

  /// Renames [path], checks that it can be done, and gives the new content
  /// of [reader].
  String newContent(String path, String newName, String reader) {
    final THFileRenamePlan plan = planOf(path, newName);

    expect(plan.problem, isNull);

    return plan.newContents[inTemp(reader)]!;
  }

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    tempDir = Directory.systemTemp.createTempSync('mapiah_file_rename_');
  });

  tearDown(() async {
    await mpLocator.thProjectUnincludedFilesController.scansFinished();
    controller.closeProject();
    mpLocator.mpGeneralController.reset();
    mpLocator.mpFileSystem = previousFileSystem;
    tempDir.deleteSync(recursive: true);
  });

  group('the lines', () {
    test('every line that reads the file, and nothing else', () async {
      const String cave =
          'survey cave\n'
          '  # input a.th2\n'
          '  input a.th2   # the a.th2 drawing\n'
          '  input ab.th2\n'
          '  survey inner\n'
          '    input ../project/a.th2\n'
          '  endsurvey\n'
          'endsurvey\n';

      await open(<String, String>{
        'project/thconfig':
            'source cave.th\nsource\n  input a.th2\nendsource\n',
        'project/cave.th': cave,
        'project/a.th2': 'encoding UTF-8\n',
        'project/ab.th2': 'encoding UTF-8\n',
      }, root: 'project/thconfig');

      final THFileRenamePlan plan = planOf('project/a.th2', 'b');

      expect(plan.problem, isNull);
      expect(plan.newPath, inTemp('project/b.th2'));
      expect(plan.newContents, <String, String>{
        inTemp('project/thconfig'):
            'source cave.th\nsource\n  input b.th2\nendsource\n',
        inTemp('project/cave.th'): cave
            .replaceFirst('  input a.th2 ', '  input b.th2 ')
            .replaceFirst('../project/a.th2', '../project/b.th2'),
      });
      expect(
        plan.edits.map(
          (THFileRenameEdit edit) =>
              '${edit.includeLine.firstLine}|${edit.oldText}|${edit.newText}',
        ),
        unorderedEquals(<String>[
          '3|  input a.th2|  input b.th2',
          '3|  input a.th2   # the a.th2 drawing'
              '|  input b.th2   # the a.th2 drawing',
          '6|    input ../project/a.th2|    input ../project/b.th2',
        ]),
      );
      expect(File(inTemp('project/a.th2')).existsSync(), isTrue);
      expect(controller.dirtyFilePaths, isEmpty);
    });

    test('names with spaces are quoted, and the quotes stay', () async {
      await open(<String, String>{
        'thconfig': 'source cave.th\n',
        'cave.th': 'input a.th2\ninput "b.th2"\n',
        'a.th2': 'encoding UTF-8\n',
        'b.th2': 'encoding UTF-8\n',
      });

      expect(
        newContent('a.th2', 'my map', 'cave.th'),
        'input "my map.th2"\ninput "b.th2"\n',
      );
      expect(
        newContent('b.th2', 'c', 'cave.th'),
        'input a.th2\ninput "c.th2"\n',
      );
    });

    test('CRLF and continued lines, also inside the path', () async {
      await open(<String, String>{
        'thconfig': 'source \\\r\n  cave.th\r\nsource ca\\\r\nve.th\r\n# x\r\n',
        'cave.th': 'encoding UTF-8\r\n',
      });

      expect(
        newContent('cave.th', 'new', 'thconfig'),
        'source \\\r\n  new.th\r\nsource new.th\r\n# x\r\n',
      );
    });

    test('a line without the extension stays without it, unless the new '
        'name needs it', () async {
      await open(<String, String>{
        'thconfig': 'source data/cave\n',
        'data/cave.th': 'encoding UTF-8\n',
      });

      expect(
        newContent('data/cave.th', 'new', 'thconfig'),
        'source data/new\n',
      );
      expect(
        newContent('data/cave.th', 'new.v2', 'thconfig'),
        'source data/new.v2.th\n',
      );
      expect(
        newContent('data/cave.th', 'maçã', 'thconfig'),
        'source data/maçã.th\n',
      );
    });

    test('an extension typed with the name is not repeated', () async {
      await open(<String, String>{
        'thconfig': 'source cave.th\n',
        'cave.th': 'encoding UTF-8\n',
      });

      expect(planOf('cave.th', ' new.th ').newPath, inTemp('new.th'));
    });

    test('a configuration file: its whole name, the root one without '
        'lines', () async {
      await open(<String, String>{
        'thconfig': 'input sub/inc.thc\n',
        'sub/inc.thc': 'source cave.th\n',
        'sub/cave.th': 'encoding UTF-8\n',
      });

      expect(
        newContent('sub/inc.thc', 'layouts', 'thconfig'),
        'input sub/layouts\n',
      );

      final THFileRenamePlan rootPlan = planOf('thconfig', 'cave.thconfig');

      expect(rootPlan.problem, isNull);
      expect(rootPlan.edits, isEmpty);
      expect(rootPlan.newContents, isEmpty);
    });

    test('an unsaved include line changes in the unsaved text', () async {
      await open(<String, String>{
        'thconfig': 'source cave.th\n',
        'cave.th': 'input a.th2\n',
        'a.th2': 'encoding UTF-8\n',
      });
      controller.registerTextContentChange(
        canonicalPath: inTemp('cave.th'),
        content: '# unsaved\ninput a.th2\n',
        expectedProjectEpoch: controller.projectEpoch,
        expectedRootPath: controller.rootConfigPath,
      );

      expect(newContent('a.th2', 'b', 'cave.th'), '# unsaved\ninput b.th2\n');
    });
  });

  group('refusals', () {
    Future<void> openSimple() => open(<String, String>{
      'thconfig': 'source cave.th\ninput inc.thc\n',
      'inc.thc': 'encoding UTF-8\n',
      'cave.th': 'input a.th2\ninput gone.th2\n',
      'a.th2': 'encoding UTF-8\n',
      'loose.th2': 'encoding UTF-8\n',
    });

    test('names', () async {
      await openSimple();

      final Map<String, THFileRenameProblem> problems =
          <String, THFileRenameProblem>{
            '': THFileRenameProblem.empty,
            '  ': THFileRenameProblem.empty,
            '.th2': THFileRenameProblem.empty,
            'a': THFileRenameProblem.sameName,
            'a.th2': THFileRenameProblem.sameName,
            'x/y': THFileRenameProblem.invalidName,
            r'x\y': THFileRenameProblem.invalidName,
            'x\ty': THFileRenameProblem.invalidName,
            'loose': THFileRenameProblem.nameTaken,
            'gone': THFileRenameProblem.nameTaken,
          };

      problems.forEach((String name, THFileRenameProblem problem) {
        expect(planOf('a.th2', name).problem, problem, reason: '"$name"');
      });
    });

    test('a configuration file named as another kind of file', () async {
      await openSimple();

      for (final String name in <String>['inc.th', 'inc.TH2']) {
        expect(
          planOf('inc.thc', name).problem,
          THFileRenameProblem.otherKindOfFile,
        );
      }
      expect(planOf('inc.thc', '..').problem, THFileRenameProblem.invalidName);
    });

    test('a missing file, and one outside the project', () async {
      await openSimple();

      for (final String path in <String>['gone.th2', 'loose.th2']) {
        expect(planOf(path, 'new').problem, THFileRenameProblem.notRenameable);
      }
    });

    test('the names Windows does not accept, only on Windows', () {
      final String folder = p.absolute('folder');

      THFileRenamePlan planFor(String newName, {required bool isWindows}) =>
          THFileRenameAux.plan(
            filePath: p.join(folder, 'thconfig'),
            isConfig: true,
            newName: newName,
            includeLines: const <THIncludeLine>[],
            resolver: THIncludePathResolver(
              projectRootDirectory: folder,
              fileExists: (String path) => false,
            ),
            contents: const <String, String>{},
            encodings: const <String, String>{},
            isTaken: (String path) => false,
            isWindows: isWindows,
          );

      for (final String name in <String>['a:b', 'a?', 'con', 'NUL.x', 'a.']) {
        expect(
          planFor(name, isWindows: true).problem,
          THFileRenameProblem.invalidName,
          reason: name,
        );
        expect(planFor(name, isWindows: false).problem, isNull, reason: name);
      }
      expect(planFor('console', isWindows: true).problem, isNull);
    });

    test('a name the encoding of the file that reads it can not '
        'write', () async {
      write(
        'cave.th',
        'encoding ISO8859-1\ninput a.th2 # ação\n',
        isLatin1: true,
      );
      await open(<String, String>{
        'thconfig': 'source cave.th\n',
        'a.th2': 'encoding UTF-8\n',
      });

      final THFileRenamePlan refused = planOf('a.th2', 'žába');

      expect(refused.problem, THFileRenameProblem.notInEncoding);
      expect(refused.includeLine!.includingPath, inTemp('cave.th'));
      expect(
        newContent('a.th2', 'ação', 'cave.th'),
        'encoding ISO8859-1\ninput ação.th2 # ação\n',
      );
    });
  });

  group('the search path check', () {
    test('a changed line would find another file first', () async {
      await open(<String, String>{
        'thconfig': 'input sub/inc.thc\n',
        'sub/inc.thc': 'source near.th\n',
        'sub/near.th': 'encoding UTF-8\n',
        'other.th': 'encoding UTF-8\n',
      });

      final THFileRenamePlan plan = planOf('sub/near.th', 'other');

      expect(plan.problem, THFileRenameProblem.readsAnotherFile);
      expect(plan.includeLine!.includingPath, inTemp('sub/inc.thc'));
      expect(
        newContent('sub/near.th', 'free', 'sub/inc.thc'),
        'source free.th\n',
      );
    });

    test('a line that is not changed would find the renamed file', () async {
      await open(<String, String>{
        'thconfig': 'input sub/inc.thc\nsource cave.th\n',
        'sub/inc.thc': 'source near.th\n',
        'sub/near.th': 'encoding UTF-8\n',
        'cave.th': 'encoding UTF-8\n',
      });

      final THFileRenamePlan plan = planOf('cave.th', 'near');

      expect(plan.problem, THFileRenameProblem.readsAnotherFile);
      expect(plan.includeLine!.rawPath, 'near.th');
    });

    test('a file with the new name no line would read does not '
        'matter', () async {
      await open(<String, String>{
        'thconfig': 'source data/a.th\n',
        'data/a.th': 'encoding UTF-8\n',
        'b.th': 'encoding UTF-8\n',
      });

      expect(newContent('data/a.th', 'b', 'thconfig'), 'source data/b.th\n');
    });
  });

  test('changing only the case, where names ignore it', () async {
    final _IgnoreCaseFileSystem fileSystem = _IgnoreCaseFileSystem();

    fileSystem
      ..createDirectorySync(tempDir.path, recursive: true)
      ..writeAsStringSync(inTemp('thconfig'), 'source Cave.th\n')
      ..writeAsStringSync(inTemp('Cave.th'), 'encoding UTF-8\n')
      ..writeAsStringSync(inTemp('Other.th'), 'encoding UTF-8\n');
    mpLocator.mpFileSystem = fileSystem;
    await controller.openProject(inTemp('thconfig'));

    expect(newContent('Cave.th', 'cave', 'thconfig'), 'source cave.th\n');
    expect(planOf('Cave.th', 'other').problem, THFileRenameProblem.nameTaken);
  });
}
