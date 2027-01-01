// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_missing_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// New files inside a project (`docs/plans/2026-12-11-new-files-in-project.md`),
/// §4.3: planning and adding the include line, writing the new file and
/// creating missing files.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  final THProjectController controller = mpLocator.thProjectController;

  const String thconfigContent =
      'encoding UTF-8\n'
      'source cave.th\n'
      'export map -o cave.pdf\n';
  const String caveContent =
      'encoding UTF-8\n'
      'survey cave\n'
      '  input entrance.th2\n'
      '  survey north\n'
      '  endsurvey\n'
      'endsurvey\n';
  const String entranceContent =
      'encoding UTF-8\n'
      'scrap entrance-s1\n'
      'endscrap\n';

  late Directory tempDir;

  String canonicalPath(String path) =>
      THProjectPathResolver.canonicalize(p.absolute(path));

  String inTemp(List<String> parts) =>
      canonicalPath(p.joinAll(<String>[tempDir.path, ...parts]));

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

  THSurveyNode surveyNode(String label) => findNode(
    (THProjectNode node) => (node is THSurveyNode) && (node.label == label),
  ) as THSurveyNode;

  Future<void> openProject({String cave = caveContent}) async {
    File(inTemp(<String>['thconfig'])).writeAsStringSync(thconfigContent);
    File(inTemp(<String>['cave.th'])).writeAsStringSync(cave);
    File(inTemp(<String>['entrance.th2'])).writeAsStringSync(entranceContent);
    await controller.openProject(
      inTemp(<String>['thconfig']),
      rootShape: THProjectShape.config,
    );
  }

  Future<THProjectAddFileResult> add(
    THProjectNode node,
    MPIncludeAnchor anchor,
    List<String> newFileParts,
  ) {
    final String path = inTemp(newFileParts);

    return controller.addFileToProject(
      node: node,
      anchor: anchor,
      newFilePath: path,
      newFileContent: MPNewProjectFileAux.starterContent(
        MPNewProjectFileAux.typeOfPath(path)!,
        p.basenameWithoutExtension(path),
      ),
    );
  }

  String projectContent(List<String> parts) =>
      controller.textContentSnapshot(inTemp(parts)).content;

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    tempDir = Directory.systemTemp.createTempSync('mapiah_add_file_');
  });

  tearDown(() {
    controller.closeProject();
    mpLocator.mpGeneralController.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('a .th2 inside a survey: the line goes after its survey line, the '
      'including file is dirty but not written, and the new file is a '
      'tree node', () async {
    await openProject();

    final THProjectAddFileResult result = await add(
      surveyNode('north'),
      MPIncludeAnchor.inside,
      <String>['north.th2'],
    );

    expect(result.status, THProjectAddFileStatus.added);
    expect(
      File(inTemp(<String>['north.th2'])).readAsStringSync(),
      'encoding UTF-8\nscrap north-s1\nendscrap north-s1\n',
    );
    expect(
      projectContent(<String>['cave.th']),
      'encoding UTF-8\n'
      'survey cave\n'
      '  input entrance.th2\n'
      '  survey north\n'
      '    input north.th2\n'
      '  endsurvey\n'
      'endsurvey\n',
    );
    expect(controller.isFileDirty(inTemp(<String>['cave.th'])), isTrue);
    expect(File(inTemp(<String>['cave.th'])).readAsStringSync(), caveContent);
    expect(
      controller.nodeByCanonicalPath(inTemp(<String>['north.th2'])),
      isA<TH2FileNode>(),
    );
    expect(controller.projectErrors, isEmpty);
  });

  test('inside an included .th file: input goes into that file, inside its '
      'single survey, not into the configuration file', () async {
    await openProject();

    final THDataFileNode caveNode =
        controller.nodeByCanonicalPath(inTemp(<String>['cave.th']))!
            as THDataFileNode;
    final THProjectAddFileResult result = await add(
      caveNode,
      MPIncludeAnchor.inside,
      <String>['sections', 'south.th'],
    );

    expect(result.status, THProjectAddFileStatus.failed);
    expect(
      File(inTemp(<String>['sections', 'south.th'])).existsSync(),
      isFalse,
    );

    Directory(inTemp(<String>['sections'])).createSync();

    final THProjectAddFileResult second = await add(
      caveNode,
      MPIncludeAnchor.inside,
      <String>['sections', 'south.th'],
    );

    expect(second.status, THProjectAddFileStatus.added);
    expect(
      projectContent(<String>['cave.th']),
      'encoding UTF-8\n'
      'survey cave\n'
      '  input entrance.th2\n'
      '  input sections/south.th\n'
      '  survey north\n'
      '  endsurvey\n'
      'endsurvey\n',
    );
    expect(controller.isFileDirty(inTemp(<String>['thconfig'])), isFalse);
    expect(
      controller.nodeByCanonicalPath(inTemp(<String>['sections', 'south.th'])),
      isA<THDataFileNode>(),
    );
    expect(controller.projectErrors, isEmpty);
  });

  test(
    'inside the configuration file: source after the last source line',
    () async {
      await openProject();

      final THConfigFileNode root =
          controller.projectRootNode! as THConfigFileNode;
      final THProjectAddFileResult result = await add(
        root,
        MPIncludeAnchor.inside,
        <String>['other.th'],
      );

      expect(result.status, THProjectAddFileStatus.added);
      expect(
        projectContent(<String>['thconfig']),
        'encoding UTF-8\n'
        'source cave.th\n'
        'source other.th\n'
        'export map -o cave.pdf\n',
      );
    },
  );

  test('before and after an included .th file in the configuration file, '
      'and after a survey', () async {
    await openProject();

    THProjectNode caveNode() =>
        controller.nodeByCanonicalPath(inTemp(<String>['cave.th']))!;

    expect(
      (await add(caveNode(), MPIncludeAnchor.before, <String>['a.th'])).status,
      THProjectAddFileStatus.added,
    );
    expect(
      (await add(caveNode(), MPIncludeAnchor.after, <String>['b.th'])).status,
      THProjectAddFileStatus.added,
    );
    expect(
      projectContent(<String>['thconfig']),
      'encoding UTF-8\n'
      'source a.th\n'
      'source cave.th\n'
      'source b.th\n'
      'export map -o cave.pdf\n',
    );

    expect(
      (await add(surveyNode('north'), MPIncludeAnchor.after, <String>[
        'c.th2',
      ])).status,
      THProjectAddFileStatus.added,
    );
    expect(
      projectContent(<String>['cave.th']),
      'encoding UTF-8\n'
      'survey cave\n'
      '  input entrance.th2\n'
      '  survey north\n'
      '  endsurvey\n'
      '  input c.th2\n'
      'endsurvey\n',
    );
  });

  test('before and after a .th2 file in a .th file', () async {
    await openProject();

    final THProjectNode entrance = controller.nodeByCanonicalPath(
      inTemp(<String>['entrance.th2']),
    )!;

    expect(
      (await add(entrance, MPIncludeAnchor.before, <String>['a.th2'])).status,
      THProjectAddFileStatus.added,
    );

    final THProjectNode entranceAgain = controller.nodeByCanonicalPath(
      inTemp(<String>['entrance.th2']),
    )!;

    expect(
      (await add(entranceAgain, MPIncludeAnchor.after, <String>[
        'b.th2',
      ])).status,
      THProjectAddFileStatus.added,
    );
    expect(
      projectContent(<String>['cave.th']),
      'encoding UTF-8\n'
      'survey cave\n'
      '  input a.th2\n'
      '  input entrance.th2\n'
      '  input b.th2\n'
      '  survey north\n'
      '  endsurvey\n'
      'endsurvey\n',
    );
  });

  test('pending edits of the including file are kept', () async {
    await openProject();

    final String cavePath = inTemp(<String>['cave.th']);
    final int revision = controller.registerTextContentChange(
      canonicalPath: cavePath,
      content: '# edited\n$caveContent',
      expectedProjectEpoch: controller.projectEpoch,
      expectedRootPath: controller.rootConfigPath,
    );
    await controller.flushPendingReparse(
      canonicalPath: cavePath,
      expectedRevision: revision,
      expectedProjectEpoch: controller.projectEpoch,
      expectedRootPath: controller.rootConfigPath,
    );

    expect(
      (await add(surveyNode('north'), MPIncludeAnchor.inside, <String>[
        'north.th2',
      ])).status,
      THProjectAddFileStatus.added,
    );
    expect(
      projectContent(<String>['cave.th']),
      '# edited\n'
      'encoding UTF-8\n'
      'survey cave\n'
      '  input entrance.th2\n'
      '  survey north\n'
      '    input north.th2\n'
      '  endsurvey\n'
      'endsurvey\n',
    );
  });

  test('an open text tab of the including file gets the line', () async {
    await openProject();

    final String cavePath = inTemp(<String>['cave.th']);
    final THTextEditorController editor = mpLocator.mpGeneralController
        .getTextEditorController(cavePath);
    await editor.loadFile(cavePath);

    await add(surveyNode('north'), MPIncludeAnchor.inside, <String>['n.th2']);

    expect(editor.content, contains('    input n.th2\n'));
    expect(editor.isDirty, isTrue);
    expect(editor.content, projectContent(<String>['cave.th']));
  });

  test('an existing file: nothing is written or changed', () async {
    await openProject();

    final THProjectAddFileResult result = await add(
      surveyNode('north'),
      MPIncludeAnchor.inside,
      <String>['entrance.th2'],
    );

    expect(result.status, THProjectAddFileStatus.failed);
    expect(
      File(inTemp(<String>['entrance.th2'])).readAsStringSync(),
      entranceContent,
    );
    expect(controller.isFileDirty(inTemp(<String>['cave.th'])), isFalse);
  });

  test('anchors offered per row', () async {
    await openProject(
      cave:
          'encoding UTF-8\n'
          'survey cave\n'
          '  input entrance.th2\n'
          '  input missing.th2\n'
          '  survey north\n'
          '  endsurvey\n'
          '  survey open\n',
    );

    Set<MPIncludeAnchor> anchorsOf(THProjectNode node) =>
        THProjectNewFileAux.anchorsFor(controller, node);

    expect(anchorsOf(controller.projectRootNode!), <MPIncludeAnchor>{
      MPIncludeAnchor.inside,
    });
    expect(
      anchorsOf(controller.nodeByCanonicalPath(inTemp(<String>['cave.th']))!),
      MPIncludeAnchor.values.toSet(),
    );
    expect(
      anchorsOf(
        controller.nodeByCanonicalPath(inTemp(<String>['entrance.th2']))!,
      ),
      <MPIncludeAnchor>{MPIncludeAnchor.before, MPIncludeAnchor.after},
    );
    expect(
      anchorsOf(findNode((THProjectNode node) => node is THMissingFileNode)),
      <MPIncludeAnchor>{MPIncludeAnchor.before, MPIncludeAnchor.after},
    );
    expect(anchorsOf(surveyNode('north')), MPIncludeAnchor.values.toSet());

    // Neither `open` nor `cave` has its endsurvey.
    expect(anchorsOf(surveyNode('open')), <MPIncludeAnchor>{
      MPIncludeAnchor.before,
    });
  });

  test('the taken scrap ids of the survey the line lands in', () async {
    File(inTemp(<String>['north.th2']))
        .writeAsStringSync('encoding UTF-8\nscrap north-s1\nendscrap\n');
    await openProject(
      cave:
          'encoding UTF-8\n'
          'survey cave\n'
          '  input entrance.th2\n'
          '  input north.th2\n'
          '  scrap inline-s1\n'
          '  endscrap\n'
          'endsurvey\n',
    );

    final THProjectIncludePlan plan = THProjectNewFileAux.plan(
      controller: controller,
      node: controller.nodeByCanonicalPath(inTemp(<String>['cave.th']))!,
      anchor: MPIncludeAnchor.inside,
      newFilePath: inTemp(<String>['north2.th2']),
    )!;

    expect(plan.takenScrapIDs, <String>{
      'entrance-s1',
      'north-s1',
      'inline-s1',
    });
    expect(plan.includingFilePath, inTemp(<String>['cave.th']));
    expect(plan.line, '  input north2.th2');
    expect(plan.lineNumber, 5);
  });

  test('creating a missing file turns its node into a file node and changes '
      'no other file', () async {
    await openProject(
      cave:
          'encoding UTF-8\n'
          'survey cave\n'
          '  input entrance.th2\n'
          '  input parts/missing.th2\n'
          'endsurvey\n',
    );

    final THMissingFileNode missing = findNode(
      (THProjectNode node) => node is THMissingFileNode,
    ) as THMissingFileNode;
    final THProjectAddFileResult result = await controller.createMissingFile(
      missing,
    );

    expect(result.status, THProjectAddFileStatus.added);
    expect(
      File(inTemp(<String>['parts', 'missing.th2'])).readAsStringSync(),
      'encoding UTF-8\nscrap missing-s1\nendscrap missing-s1\n',
    );
    expect(
      controller.nodeByCanonicalPath(inTemp(<String>['parts', 'missing.th2'])),
      isA<TH2FileNode>(),
    );
    expect(controller.dirtyFilePaths, isEmpty);
  });
}
