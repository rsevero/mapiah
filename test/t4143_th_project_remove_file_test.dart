// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/auxiliary/th_text_toggle_comment_aux.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/controllers/th_project_unincluded_files_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// Removing a file from the project
/// (`docs/plans/2026-12-13-remove-from-project.md`), §4.1: commenting the
/// include line, finding it, and the controller action.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  final THProjectController controller = mpLocator.thProjectController;
  final THProjectUnincludedFilesController unincluded =
      mpLocator.thProjectUnincludedFilesController;

  const String thconfigContent =
      'encoding UTF-8\n'
      'source cave.th\n'
      'source extra.th\n';
  const String caveContent =
      'encoding UTF-8\n'
      'survey cave\n'
      '  input entrance.th2\n'
      '  input \\\n'
      '    sections/north.th\n'
      '  survey inner\n'
      '    input missing.th2\n'
      '  endsurvey\n'
      'endsurvey\n';
  const String northContent =
      'encoding UTF-8\n'
      'survey north\n'
      '  input north.th2\n'
      'endsurvey\n';
  const String extraContent =
      'encoding UTF-8\n'
      'survey extra\n'
      '  input ../shared.th2\n'
      'endsurvey\n';

  late Directory tempDir;

  String inTemp(List<String> parts) => THProjectPathResolver.canonicalize(
    p.absolute(p.joinAll(<String>[tempDir.path, ...parts])),
  );

  void write(List<String> parts, String content) {
    final File file = File(inTemp(parts));

    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  THProjectNode findNode(bool Function(THProjectNode node) test) {
    THProjectNode? found;

    void visit(THProjectNode node) {
      if ((found == null) && test(node)) {
        found = node;
      }

      node.children.forEach(visit);
    }

    visit(controller.projectRootNode!);

    return found!;
  }

  THProjectNode nodeOf(List<String> parts) =>
      controller.nodeByCanonicalPath(inTemp(parts))!;

  Future<void> openProject() async {
    write(<String>['project', 'thconfig'], thconfigContent);
    write(<String>['project', 'cave.th'], caveContent);
    write(<String>['project', 'entrance.th2'], 'encoding UTF-8\n');
    write(<String>['project', 'sections', 'north.th'], northContent);
    write(<String>['project', 'sections', 'north.th2'], 'encoding UTF-8\n');
    write(<String>['project', 'extra.th'], extraContent);
    write(<String>['shared.th2'], 'encoding UTF-8\n');
    await controller.openProject(
      inTemp(<String>['project', 'thconfig']),
      rootShape: THProjectShape.config,
    );
  }

  String projectContent(List<String> parts) =>
      controller.textContentSnapshot(inTemp(parts)).content;

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    unincluded.scanner = THProjectUnincludedFilesAux.scan;
    tempDir = Directory.systemTemp.createTempSync('mapiah_remove_file_');
  });

  tearDown(() {
    controller.closeProject();
    mpLocator.mpGeneralController.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('commentLines', () {
    test('puts # at column 0 of each line, keeping the indentation', () {
      expect(
        THTextToggleCommentAux.commentLines('a\n  b\nc\n', 2, 2),
        'a\n#  b\nc\n',
      );
    });

    test('comments every line of a continued directive, skipping blank '
        'ones', () {
      expect(
        THTextToggleCommentAux.commentLines('x\n  input a \\\n  \nb\n', 2, 3),
        'x\n#  input a \\\n  \nb\n',
      );
      expect(
        THTextToggleCommentAux.commentLines(
          'x\n  input a \\\n  b.th\ny\n',
          2,
          3,
        ),
        'x\n#  input a \\\n#  b.th\ny\n',
      );
    });

    test('keeps CRLF and a last line without a line break', () {
      expect(
        THTextToggleCommentAux.commentLines('a\r\nb\r\n', 2, 2),
        'a\r\n#b\r\n',
      );
      expect(THTextToggleCommentAux.commentLines('a\nb', 2, 2), 'a\n#b');
    });

    test('Toggle comment gives the original line back', () {
      const String original = 'survey a\n  input b.th2\nendsurvey\n';
      final String commented = THTextToggleCommentAux.commentLines(
        original,
        2,
        2,
      );

      expect(commented, 'survey a\n#  input b.th2\nendsurvey\n');
      expect(
        THTextToggleCommentAux.toggle(
          TextEditingValue(
            text: commented,
            selection: const TextSelection.collapsed(offset: 10),
          ),
        ).text,
        original,
      );
    });
  });

  group('removalPlan', () {
    test('an input of a .th2 file in a survey', () async {
      await openProject();

      final THProjectRemovalPlan plan = THProjectNewFileAux.removalPlan(
        controller,
        nodeOf(<String>['project', 'entrance.th2']),
      )!;

      expect(plan.includingFilePath, inTemp(<String>['project', 'cave.th']));
      expect(plan.firstLine, 3);
      expect(plan.lastLine, 3);
      expect(
        plan.newContent,
        caveContent.replaceFirst('  input entrance', '#  input entrance'),
      );
      expect(plan.hasOtherReaders, isFalse);
    });

    test('a source line of the configuration file', () async {
      await openProject();

      final THProjectRemovalPlan plan = THProjectNewFileAux.removalPlan(
        controller,
        nodeOf(<String>['project', 'extra.th']),
      )!;

      expect(plan.includingFilePath, inTemp(<String>['project', 'thconfig']));
      expect(
        plan.newContent,
        'encoding UTF-8\nsource cave.th\n#source extra.th\n',
      );
    });

    test('a continued directive: every one of its lines', () async {
      await openProject();

      final THProjectRemovalPlan plan = THProjectNewFileAux.removalPlan(
        controller,
        nodeOf(<String>['project', 'sections', 'north.th']),
      )!;

      expect(plan.firstLine, 4);
      expect(plan.lastLine, 5);
    });

    test('a missing file: its dangling line', () async {
      await openProject();

      final THProjectNode missing = findNode(
        (THProjectNode node) => node is THMissingFileNode,
      );
      final THProjectRemovalPlan plan = THProjectNewFileAux.removalPlan(
        controller,
        missing,
      )!;

      expect(plan.firstLine, 7);
      expect(plan.newContent, contains('#    input missing.th2'));
    });

    test('a file found through the search path, read by a configuration file '
        'of another folder', () async {
      write(<String>['project', 'thconfig'], 'input sub/inc.thc\n');
      write(<String>['project', 'sub', 'inc.thc'], 'source near.th\n');
      write(<String>['project', 'sub', 'near.th'], 'survey near\nendsurvey\n');
      await controller.openProject(
        inTemp(<String>['project', 'thconfig']),
        rootShape: THProjectShape.config,
      );

      final THProjectRemovalPlan plan = THProjectNewFileAux.removalPlan(
        controller,
        nodeOf(<String>['project', 'sub', 'near.th']),
      )!;

      expect(
        plan.includingFilePath,
        inTemp(<String>['project', 'sub', 'inc.thc']),
      );
      expect(plan.newContent, '#source near.th\n');
    });

    test('none for the root file and for a survey', () async {
      await openProject();

      expect(
        THProjectNewFileAux.removalPlan(
          controller,
          controller.projectRootNode!,
        ),
        isNull,
      );
      expect(
        THProjectNewFileAux.removalPlan(
          controller,
          findNode((THProjectNode node) => node is THSurveyNode),
        ),
        isNull,
      );
    });

    test('a file read by two lines has other readers', () async {
      write(<String>['project', 'thconfig'], thconfigContent);
      write(<String>[
        'project',
        'cave.th',
      ], 'encoding UTF-8\nsurvey cave\n  input a.th2\nendsurvey\n');
      write(<String>['project', 'extra.th'], 'encoding UTF-8\ninput a.th2\n');
      write(<String>['project', 'a.th2'], 'encoding UTF-8\n');
      await controller.openProject(
        inTemp(<String>['project', 'thconfig']),
        rootShape: THProjectShape.config,
      );

      final THProjectRemovalPlan plan = THProjectNewFileAux.removalPlan(
        controller,
        nodeOf(<String>['project', 'a.th2']),
      )!;

      expect(plan.hasOtherReaders, isTrue);
    });
  });

  group('removeFileFromProject', () {
    test('comments the line as an unsaved edit; the file leaves the tree '
        'and stays on disk', () async {
      await openProject();

      final THProjectRemoveFileResult result = await controller
          .removeFileFromProject(nodeOf(<String>['project', 'entrance.th2']));

      expect(result.status, THProjectRemoveFileStatus.removed);
      expect(
        projectContent(<String>['project', 'cave.th']),
        caveContent.replaceFirst('  input entrance', '#  input entrance'),
      );
      expect(
        File(inTemp(<String>['project', 'cave.th'])).readAsStringSync(),
        caveContent,
      );
      expect(controller.dirtyFilePaths, <String>{
        inTemp(<String>['project', 'cave.th']),
      });
      expect(
        controller.nodeByCanonicalPath(
          inTemp(<String>['project', 'entrance.th2']),
        ),
        isNull,
      );
      expect(
        File(inTemp(<String>['project', 'entrance.th2'])).existsSync(),
        isTrue,
      );

      await unincluded.refresh();

      expect(
        unincluded.paths,
        contains(inTemp(<String>['project', 'entrance.th2'])),
      );
    });

    test('an open text tab of the including file gets the edit', () async {
      await openProject();

      final THTextEditorController editor = mpLocator.mpGeneralController
          .getTextEditorController(inTemp(<String>['project', 'cave.th']));

      await editor.loadFile(inTemp(<String>['project', 'cave.th']));

      final THProjectRemoveFileResult result = await controller
          .removeFileFromProject(nodeOf(<String>['project', 'entrance.th2']));

      expect(result.status, THProjectRemoveFileStatus.removed);
      expect(editor.content, contains('#  input entrance.th2'));
      expect(editor.isDirty, isTrue);
    });

    test('a file still read by another line stays, and the result says '
        'where', () async {
      write(<String>['project', 'thconfig'], thconfigContent);
      write(<String>[
        'project',
        'cave.th',
      ], 'encoding UTF-8\nsurvey cave\n  input a.th2\nendsurvey\n');
      write(<String>['project', 'extra.th'], 'encoding UTF-8\n\ninput a.th2\n');
      write(<String>['project', 'a.th2'], 'encoding UTF-8\n');
      await controller.openProject(
        inTemp(<String>['project', 'thconfig']),
        rootShape: THProjectShape.config,
      );

      final THProjectNode node = nodeOf(<String>['project', 'a.th2']);
      final String readerPath = node.sourceFilePath;
      final THProjectRemoveFileResult result = await controller
          .removeFileFromProject(node);

      expect(result.status, THProjectRemoveFileStatus.stillIncluded);
      expect(
        controller.nodeByCanonicalPath(inTemp(<String>['project', 'a.th2'])),
        isNotNull,
      );
      expect(result.stillReadBy, isNotNull);
      expect(result.stillReadBy, isNot(readerPath));
      expect(result.stillReadAtLine, greaterThan(0));
    });

    test('failed for the root file, changing nothing', () async {
      await openProject();

      final THProjectRemoveFileResult result = await controller
          .removeFileFromProject(controller.projectRootNode!);

      expect(result.status, THProjectRemoveFileStatus.failed);
      expect(controller.dirtyFilePaths, isEmpty);
    });
  });

  group('filesReadOnlyThrough', () {
    test('the existing files that leave the tree with a .th file, missing '
        'ones left out', () async {
      await openProject();

      expect(
        controller.filesReadOnlyThrough(inTemp(<String>['project', 'cave.th'])),
        <String>{
          inTemp(<String>['project', 'entrance.th2']),
          inTemp(<String>['project', 'sections', 'north.th']),
          inTemp(<String>['project', 'sections', 'north.th2']),
        },
      );
      expect(
        controller.filesReadOnlyThrough(
          inTemp(<String>['project', 'entrance.th2']),
        ),
        isEmpty,
      );
    });

    test('a file also read through another file does not leave', () async {
      write(<String>['project', 'thconfig'], thconfigContent);
      write(
        <String>['project', 'cave.th'],
        'encoding UTF-8\nsurvey cave\n  input a.th2\n  input b.th2\n'
        'endsurvey\n',
      );
      write(<String>['project', 'extra.th'], 'encoding UTF-8\ninput a.th2\n');
      write(<String>['project', 'a.th2'], 'encoding UTF-8\n');
      write(<String>['project', 'b.th2'], 'encoding UTF-8\n');
      await controller.openProject(
        inTemp(<String>['project', 'thconfig']),
        rootShape: THProjectShape.config,
      );

      expect(
        controller.filesReadOnlyThrough(inTemp(<String>['project', 'cave.th'])),
        <String>{
          inTemp(<String>['project', 'b.th2']),
        },
      );
      expect(nodeOf(<String>['project', 'cave.th']), isA<THDataFileNode>());
    });
  });
}
