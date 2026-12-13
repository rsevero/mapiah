// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_file_aux.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_new_file_aux.dart';
import 'package:mapiah/src/controllers/th_project_unincluded_files_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// Files not included in the project
/// (`docs/plans/2026-12-13-unincluded-project-files.md`), §4.2 and §4.3: the
/// list of files the project doesn't read, and including one of them.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  final THProjectController controller = mpLocator.thProjectController;
  final THProjectUnincludedFilesController unincluded =
      mpLocator.thProjectUnincludedFilesController;

  const String caveContent =
      'encoding UTF-8\n'
      'survey cave\n'
      '  input entrance.th2\n'
      '  survey north\n'
      '  endsurvey\n'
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

  THDataFileNode caveNode() => findNode(
    (THProjectNode node) =>
        (node is THDataFileNode) && node.absolutePath.endsWith('cave.th'),
  ) as THDataFileNode;

  Future<void> openProject() async {
    write(<String>['thconfig'], 'encoding UTF-8\nsource cave.th\n');
    write(<String>['cave.th'], caveContent);
    write(<String>['entrance.th2'], 'encoding UTF-8\nscrap s1\nendscrap\n');
    await controller.openProject(
      inTemp(<String>['thconfig']),
      rootShape: THProjectShape.config,
    );
    await unincluded.refresh();
  }

  String projectContent(List<String> parts) =>
      controller.textContentSnapshot(inTemp(parts)).content;

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    unincluded.scanner = THProjectUnincludedFilesAux.scan;
    tempDir = Directory.systemTemp.createTempSync('mapiah_include_existing_');
  });

  tearDown(() {
    controller.closeProject();
    mpLocator.mpGeneralController.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('the list of files not included', () {
    test('lists the .th and .th2 files the project does not read, sorted '
        'by relative path', () async {
      write(<String>['sections', 'b.th2'], '');
      write(<String>['a.th'], '');
      await openProject();

      expect(unincluded.paths, <String>[
        inTemp(<String>['a.th']),
        inTemp(<String>['sections', 'b.th2']),
      ]);
      expect(unincluded.truncated, isFalse);
      expect(unincluded.projectFolder, tempDir.path);
    });

    test('a file the project reads after an edit leaves the list at once, '
        'and comes back when the line is removed', () async {
      write(<String>['loose.th2'], 'encoding UTF-8\n');
      await openProject();
      expect(unincluded.paths, <String>[
        inTemp(<String>['loose.th2']),
      ]);

      final String withLine = caveContent.replaceFirst(
        '  input entrance.th2\n',
        '  input entrance.th2\n  input loose.th2\n',
      );
      final int revision = controller.registerTextContentChange(
        canonicalPath: inTemp(<String>['cave.th']),
        content: withLine,
        expectedProjectEpoch: controller.projectEpoch,
        expectedRootPath: controller.rootConfigPath,
      );

      await controller.flushPendingReparse(
        canonicalPath: inTemp(<String>['cave.th']),
        expectedRevision: revision,
        expectedProjectEpoch: controller.projectEpoch,
        expectedRootPath: controller.rootConfigPath,
      );
      expect(unincluded.paths, isEmpty);

      final int back = controller.registerTextContentChange(
        canonicalPath: inTemp(<String>['cave.th']),
        content: caveContent,
        expectedProjectEpoch: controller.projectEpoch,
        expectedRootPath: controller.rootConfigPath,
      );

      await controller.flushPendingReparse(
        canonicalPath: inTemp(<String>['cave.th']),
        expectedRevision: back,
        expectedProjectEpoch: controller.projectEpoch,
        expectedRootPath: controller.rootConfigPath,
      );
      expect(unincluded.paths, <String>[
        inTemp(<String>['loose.th2']),
      ]);
    });

    test('refresh finds files created meanwhile', () async {
      await openProject();
      expect(unincluded.paths, isEmpty);

      write(<String>['new.th2'], '');
      await unincluded.refresh();

      expect(unincluded.paths, <String>[
        inTemp(<String>['new.th2']),
      ]);
    });

    test('closing the project clears the list', () async {
      write(<String>['loose.th2'], '');
      await openProject();
      expect(unincluded.paths, isNotEmpty);

      controller.closeProject();

      expect(unincluded.paths, isEmpty);
      expect(unincluded.projectFolder, isEmpty);
    });

    test('a scan that ends after the project changed is dropped', () async {
      write(<String>['loose.th2'], '');
      await openProject();

      final Directory other = Directory.systemTemp.createTempSync(
        'mapiah_include_existing_other_',
      );

      addTearDown(() => other.deleteSync(recursive: true));
      File(p.join(other.path, 'thconfig')).writeAsStringSync('');
      bool isFirstScan = true;

      unincluded.scanner = (String folder) async {
        if (!isFirstScan) {
          return THProjectUnincludedFilesAux.scan(folder);
        }

        isFirstScan = false;
        await controller.openProject(
          p.join(other.path, 'thconfig'),
          rootShape: THProjectShape.config,
        );

        return THProjectUnincludedScanResult(
          paths: <String>[
            inTemp(<String>['loose.th2']),
          ],
          truncated: true,
        );
      };

      await unincluded.refresh();

      expect(unincluded.truncated, isFalse);
      expect(unincluded.paths, isNot(contains(inTemp(<String>['loose.th2']))));
    });
  });

  group('includeExistingFile', () {
    test('a .th2 inside a survey: one line before its endsurvey, the '
        'including file dirty and not written, the file unchanged and in '
        'the tree', () async {
      const String looseContent = 'encoding UTF-8\nscrap loose-s1\nendscrap\n';

      write(<String>['sections', 'loose.th2'], looseContent);
      await openProject();

      final THSurveyNode north = findNode(
        (THProjectNode node) =>
            (node is THSurveyNode) && (node.label == 'north'),
      ) as THSurveyNode;
      final THProjectAddFileResult result = await controller
          .includeExistingFile(
            node: north,
            anchor: MPIncludeAnchor.inside,
            filePath: inTemp(<String>['sections', 'loose.th2']),
          );

      expect(result.status, THProjectAddFileStatus.added);
      expect(result.newFilePath, inTemp(<String>['sections', 'loose.th2']));
      expect(
        projectContent(<String>['cave.th']),
        'encoding UTF-8\n'
        'survey cave\n'
        '  input entrance.th2\n'
        '  survey north\n'
        '    input sections/loose.th2\n'
        '  endsurvey\n'
        'endsurvey\n',
      );
      expect(File(inTemp(<String>['cave.th'])).readAsStringSync(), caveContent);
      expect(controller.dirtyFilePaths, contains(inTemp(<String>['cave.th'])));
      expect(
        File(inTemp(<String>['sections', 'loose.th2'])).readAsStringSync(),
        looseContent,
      );
      expect(
        controller.nodeByCanonicalPath(
          inTemp(<String>['sections', 'loose.th2']),
        ),
        isA<TH2FileNode>(),
      );
      expect(unincluded.paths, isEmpty);
    });

    test('a .th inside the configuration file gets a source line after '
        'the last source line', () async {
      write(<String>['extra.th'], 'encoding UTF-8\nsurvey extra\nendsurvey\n');
      await openProject();

      final THProjectAddFileResult result = await controller
          .includeExistingFile(
            node: controller.projectRootNode!,
            anchor: MPIncludeAnchor.inside,
            filePath: inTemp(<String>['extra.th']),
          );

      expect(result.status, THProjectAddFileStatus.added);
      expect(
        projectContent(<String>['thconfig']),
        'encoding UTF-8\nsource cave.th\nsource extra.th\n',
      );
      expect(
        controller.nodeByCanonicalPath(inTemp(<String>['extra.th'])),
        isA<THDataFileNode>(),
      );
    });

    test(
      'a .th included by a .th file opens with its content, not empty',
      () async {
        const String extraContent =
            'encoding UTF-8\nsurvey extra\n  centreline\n  endcentreline\n'
            'endsurvey\n';

        write(<String>['extra.th'], extraContent);
        await openProject();

        final THProjectAddFileResult result = await controller
            .includeExistingFile(
              node: caveNode(),
              anchor: MPIncludeAnchor.inside,
              filePath: inTemp(<String>['extra.th']),
            );

        expect(result.status, THProjectAddFileStatus.added);
        expect(
          controller.nodeByCanonicalPath(inTemp(<String>['extra.th'])),
          isA<THDataFileNode>(),
        );
        expect(projectContent(<String>['extra.th']), extraContent);

        final THTextEditorController editor = THTextEditorController(
          projectController: controller,
        );

        await editor.loadFile(inTemp(<String>['extra.th']));

        expect(editor.content, extraContent);
        expect(editor.isDirty, isFalse);
      },
    );

    test('a .th2 never goes into the configuration file', () async {
      write(<String>['loose.th2'], 'encoding UTF-8\n');
      await openProject();

      final THProjectAddFileResult inside = await controller
          .includeExistingFile(
            node: controller.projectRootNode!,
            anchor: MPIncludeAnchor.inside,
            filePath: inTemp(<String>['loose.th2']),
          );
      final THProjectAddFileResult after = await controller.includeExistingFile(
        node: caveNode(),
        anchor: MPIncludeAnchor.after,
        filePath: inTemp(<String>['loose.th2']),
      );

      expect(inside.status, THProjectAddFileStatus.failed);
      expect(after.status, THProjectAddFileStatus.failed);
      expect(controller.dirtyFilePaths, isEmpty);
      expect(
        projectContent(<String>['thconfig']),
        'encoding UTF-8\nsource cave.th\n',
      );
    });

    test('a new .th2 is never added to the configuration file', () async {
      await openProject();

      final THProjectAddFileResult result = await controller.addFileToProject(
        node: controller.projectRootNode!,
        anchor: MPIncludeAnchor.inside,
        newFilePath: inTemp(<String>['new.th2']),
        newFileContent: 'encoding UTF-8\n',
      );

      expect(result.status, THProjectAddFileStatus.failed);
      expect(File(inTemp(<String>['new.th2'])).existsSync(), isFalse);
      expect(controller.dirtyFilePaths, isEmpty);
    });

    test('the anchors for a .th2 leave out those whose line would go into '
        'the configuration file', () async {
      await openProject();

      expect(
        THProjectNewFileAux.anchorsForType(
          controller,
          controller.projectRootNode!,
          MPNewProjectFileType.th2,
        ),
        isEmpty,
      );
      expect(
        THProjectNewFileAux.anchorsForType(
          controller,
          controller.projectRootNode!,
          MPNewProjectFileType.th,
        ),
        <MPIncludeAnchor>{MPIncludeAnchor.inside},
      );
      expect(
        THProjectNewFileAux.anchorsForType(
          controller,
          caveNode(),
          MPNewProjectFileType.th2,
        ),
        <MPIncludeAnchor>{MPIncludeAnchor.inside},
      );
      expect(
        THProjectNewFileAux.anchorsForType(
          controller,
          caveNode(),
          MPNewProjectFileType.th,
        ),
        MPIncludeAnchor.values.toSet(),
      );
    });

    test('after an included file, at its indentation', () async {
      write(<String>['loose.th2'], 'encoding UTF-8\n');
      await openProject();

      final THProjectAddFileResult result = await controller
          .includeExistingFile(
            node: controller.nodeByCanonicalPath(
              inTemp(<String>['entrance.th2']),
            )!,
            anchor: MPIncludeAnchor.after,
            filePath: inTemp(<String>['loose.th2']),
          );

      expect(result.status, THProjectAddFileStatus.added);
      expect(
        projectContent(<String>['cave.th']),
        'encoding UTF-8\n'
        'survey cave\n'
        '  input entrance.th2\n'
        '  input loose.th2\n'
        '  survey north\n'
        '  endsurvey\n'
        'endsurvey\n',
      );
    });

    test('an open text tab of the including file gets the line', () async {
      write(<String>['loose.th2'], 'encoding UTF-8\n');
      await openProject();

      final THTextEditorController editor = mpLocator.mpGeneralController
          .getTextEditorController(inTemp(<String>['cave.th']));

      await editor.loadFile(inTemp(<String>['cave.th']));

      final THProjectAddFileResult result = await controller
          .includeExistingFile(
            node: caveNode(),
            anchor: MPIncludeAnchor.inside,
            filePath: inTemp(<String>['loose.th2']),
          );

      expect(result.status, THProjectAddFileStatus.added);
      expect(editor.content, contains('input loose.th2'));
      expect(editor.isDirty, isTrue);
    });

    test('refused when the including file already reads it', () async {
      await openProject();

      final THProjectAddFileResult result = await controller
          .includeExistingFile(
            node: caveNode(),
            anchor: MPIncludeAnchor.inside,
            filePath: inTemp(<String>['entrance.th2']),
          );

      expect(result.status, THProjectAddFileStatus.alreadyIncluded);
      expect(projectContent(<String>['cave.th']), caveContent);
      expect(controller.dirtyFilePaths, isEmpty);
    });

    test('refused when the file is gone', () async {
      await openProject();

      final THProjectAddFileResult result = await controller
          .includeExistingFile(
            node: caveNode(),
            anchor: MPIncludeAnchor.inside,
            filePath: inTemp(<String>['gone.th2']),
          );

      expect(result.status, THProjectAddFileStatus.fileMissing);
      expect(controller.dirtyFilePaths, isEmpty);
    });

    test('refused when there is no place for the line', () async {
      write(<String>['loose.th2'], 'encoding UTF-8\n');
      await openProject();

      final THProjectAddFileResult result = await controller
          .includeExistingFile(
            node: controller.nodeByCanonicalPath(
              inTemp(<String>['entrance.th2']),
            )!,
            anchor: MPIncludeAnchor.inside,
            filePath: inTemp(<String>['loose.th2']),
          );

      expect(result.status, THProjectAddFileStatus.failed);
      expect(controller.dirtyFilePaths, isEmpty);
    });

    test('scrapIDsIn reads the scrap ids of a drawing', () async {
      write(
        <String>['loose.th2'],
        'encoding UTF-8\nscrap s1 -projection plan\nendscrap\n'
        '  scrap s2\nendscrap\n',
      );

      expect(
        THProjectNewFileAux.scrapIDsIn(inTemp(<String>['loose.th2'])),
        <String>{'s1', 's2'},
      );
      expect(
        THProjectNewFileAux.scrapIDsIn(inTemp(<String>['gone.th2'])),
        isEmpty,
      );
    });

    test('the plan of a clashing drawing lists the taken scrap ids', () async {
      write(<String>['loose.th2'], 'encoding UTF-8\nscrap s1\nendscrap\n');
      await openProject();

      final THProjectIncludePlan plan = THProjectNewFileAux.plan(
        controller: controller,
        node: findNode(
          (THProjectNode node) =>
              (node is THSurveyNode) && (node.label == 'cave'),
        ),
        anchor: MPIncludeAnchor.inside,
        newFilePath: inTemp(<String>['loose.th2']),
      )!;

      expect(
        THProjectNewFileAux.scrapIDsIn(inTemp(<String>['loose.th2']))
            .intersection(plan.takenScrapIDs),
        <String>{'s1'},
      );
    });

    test('the type of a listed file comes from its extension', () {
      expect(MPNewProjectFileAux.typeOfPath('A.TH2'), MPNewProjectFileType.th2);
    });
  });

  group('includeExistingFiles', () {
    test('several files get one line each, in order, in one edit', () async {
      write(<String>['loose.th2'], 'encoding UTF-8\n');
      write(<String>['sections', 'other.th2'], 'encoding UTF-8\n');
      write(<String>['extra.th'], 'encoding UTF-8\n');
      await openProject();

      final THProjectIncludeFilesResult result = await controller
          .includeExistingFiles(
            node: controller.nodeByCanonicalPath(
              inTemp(<String>['entrance.th2']),
            )!,
            anchor: MPIncludeAnchor.after,
            filePaths: <String>[
              inTemp(<String>['sections', 'other.th2']),
              inTemp(<String>['loose.th2']),
              inTemp(<String>['extra.th']),
            ],
          );

      expect(result.status, THProjectAddFileStatus.added);
      expect(result.includedPaths, <String>[
        inTemp(<String>['sections', 'other.th2']),
        inTemp(<String>['loose.th2']),
        inTemp(<String>['extra.th']),
      ]);
      expect(
        projectContent(<String>['cave.th']),
        'encoding UTF-8\n'
        'survey cave\n'
        '  input entrance.th2\n'
        '  input sections/other.th2\n'
        '  input loose.th2\n'
        '  input extra.th\n'
        '  survey north\n'
        '  endsurvey\n'
        'endsurvey\n',
      );
      expect(
        controller.nodeByCanonicalPath(inTemp(<String>['loose.th2'])),
        isA<TH2FileNode>(),
      );
      expect(unincluded.paths, isEmpty);
    });

    test(
      'files already read or gone are left out, the others included',
      () async {
        write(<String>['loose.th2'], 'encoding UTF-8\n');
        await openProject();

        final THProjectIncludeFilesResult result = await controller
            .includeExistingFiles(
              node: caveNode(),
              anchor: MPIncludeAnchor.inside,
              filePaths: <String>[
                inTemp(<String>['entrance.th2']),
                inTemp(<String>['gone.th2']),
                inTemp(<String>['loose.th2']),
              ],
            );

        expect(result.status, THProjectAddFileStatus.added);
        expect(result.includedPaths, <String>[
          inTemp(<String>['loose.th2']),
        ]);
        expect(result.alreadyIncludedPaths, <String>[
          inTemp(<String>['entrance.th2']),
        ]);
        expect(result.missingPaths, <String>[
          inTemp(<String>['gone.th2']),
        ]);
        expect(
          'input loose.th2'.allMatches(projectContent(<String>['cave.th'])),
          hasLength(1),
        );
      },
    );

    test('refused for every file when one is a .th2 file and the line would '
        'go into the configuration file', () async {
      write(<String>['loose.th2'], 'encoding UTF-8\n');
      write(<String>['extra.th'], 'encoding UTF-8\n');
      await openProject();

      final THProjectIncludeFilesResult result = await controller
          .includeExistingFiles(
            node: controller.projectRootNode!,
            anchor: MPIncludeAnchor.inside,
            filePaths: <String>[
              inTemp(<String>['extra.th']),
              inTemp(<String>['loose.th2']),
            ],
          );

      expect(result.status, THProjectAddFileStatus.failed);
      expect(controller.dirtyFilePaths, isEmpty);
    });
  });
}
