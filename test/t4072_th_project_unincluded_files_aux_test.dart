// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th_project_unincluded_files_aux.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

/// Files not included in the project
/// (`docs/plans/2026-12-13-unincluded-project-files.md`), §4.1: the folder
/// scan, the relative labels and the places to include a file in.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  final THProjectController controller = mpLocator.thProjectController;

  late Directory tempDir;

  String inTemp(List<String> parts) => THProjectPathResolver.canonicalize(
    p.absolute(p.joinAll(<String>[tempDir.path, ...parts])),
  );

  void write(List<String> parts, [String content = 'encoding UTF-8\n']) {
    final File file = File(inTemp(parts));

    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    tempDir = Directory.systemTemp.createTempSync('mapiah_unincluded_aux_');
  });

  tearDown(() {
    controller.closeProject();
    mpLocator.mpGeneralController.reset();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test('the tests scan the project folder synchronously', () async {
    final Directory directory = Directory.systemTemp.createTempSync(
      'mapiah_synchronous_scan_',
    );

    File(p.join(directory.path, 'cave.th')).writeAsStringSync('');

    /// `test/flutter_test_config.dart` makes the scan list the folder before
    /// the scanner returns, so deleting the folder right after doesn't change
    /// what it found. A scan in another isolate would list it only later.
    final Future<THProjectUnincludedScanResult> scan = MPLocator()
        .thProjectUnincludedFilesController
        .scanner(directory.path);

    directory.deleteSync(recursive: true);

    final THProjectUnincludedScanResult result = await scan;

    expect(result.paths.map(p.basename), <String>['cave.th']);
  });

  group('scanSync', () {
    test('finds .th and .th2 files at any depth, in any case, sorted', () {
      write(<String>['b.th2']);
      write(<String>['a.th']);
      write(<String>['sections', 'north', 'n1.TH2']);
      write(<String>['sections', 'cave.Th']);
      write(<String>['notes.txt']);
      write(<String>['cave.thconfig']);
      write(<String>['image.xvi']);

      final THProjectUnincludedScanResult result =
          THProjectUnincludedFilesAux.scanSync(tempDir.path);

      expect(result.truncated, isFalse);
      expect(
        result.paths,
        <String>[
          inTemp(<String>['a.th']),
          inTemp(<String>['b.th2']),
          inTemp(<String>['sections', 'cave.Th']),
          inTemp(<String>['sections', 'north', 'n1.TH2']),
        ]..sort(),
      );
    });

    test('skips folders whose name starts with a dot', () {
      write(<String>['a.th2']);
      write(<String>['.git', 'b.th2']);
      write(<String>['sub', '.hidden', 'c.th']);

      expect(THProjectUnincludedFilesAux.scanSync(tempDir.path).paths, <String>[
        inTemp(<String>['a.th2']),
      ]);
    });

    test('does not enter links to folders', () {
      final Directory outside = Directory.systemTemp.createTempSync(
        'mapiah_unincluded_outside_',
      );

      addTearDown(() => outside.deleteSync(recursive: true));
      File(p.join(outside.path, 'far.th2')).writeAsStringSync('');
      write(<String>['a.th2']);

      try {
        Link(inTemp(<String>['linked'])).createSync(outside.path);
      } on FileSystemException {
        markTestSkipped('This system does not allow creating links.');

        return;
      }

      expect(THProjectUnincludedFilesAux.scanSync(tempDir.path).paths, <String>[
        inTemp(<String>['a.th2']),
      ]);
    });

    test('stops at the entry limit and says so', () {
      for (int i = 0; i < 10; i++) {
        write(<String>['f$i.th2']);
      }

      final THProjectUnincludedScanResult result =
          THProjectUnincludedFilesAux.scanSync(tempDir.path, maxEntries: 4);

      expect(result.truncated, isTrue);
      expect(result.paths.length, 4);
    });

    test('scan runs the same scan off the UI thread', () async {
      write(<String>['sub', 'a.th2']);

      final THProjectUnincludedScanResult result =
          await THProjectUnincludedFilesAux.scan(tempDir.path);

      expect(result.paths, <String>[
        inTemp(<String>['sub', 'a.th2']),
      ]);
    });
  });

  test('relativeLabel uses / on every system', () {
    expect(
      THProjectUnincludedFilesAux.relativeLabel(
        tempDir.path,
        inTemp(<String>['a.th2']),
      ),
      'a.th2',
    );
    expect(
      THProjectUnincludedFilesAux.relativeLabel(
        tempDir.path,
        inTemp(<String>['sections', 'north', 'n1.th2']),
      ),
      'sections/north/n1.th2',
    );
  });

  group('places to include a file in', () {
    Future<void> openProject() async {
      write(<String>['thconfig'], 'encoding UTF-8\nsource cave.th\n');
      write(
        <String>['cave.th'],
        'encoding UTF-8\n'
        'survey cave\n'
        '  input sections/north/north.th\n'
        '  input sections/south.th\n'
        '  input sections/sump.th\n'
        '  survey inner\n'
        '  endsurvey\n'
        'endsurvey\n',
      );
      write(<String>[
        'sections',
        'north',
        'north.th',
      ], 'encoding UTF-8\nsurvey north\nendsurvey\n');
      write(<String>[
        'sections',
        'south.th',
      ], 'encoding UTF-8\nsurvey south\nendsurvey\n');
      write(<String>[
        'sections',
        'sump.th',
      ], 'encoding UTF-8\nsurvey sump\nendsurvey\n');
      await controller.openProject(
        inTemp(<String>['thconfig']),
        rootShape: THProjectShape.config,
      );
    }

    String? targetPath(String path) {
      final THProjectNode? node =
          THProjectUnincludedFilesAux.defaultIncludeTarget(controller, path);

      return (node is THProjectFileNode) ? node.absolutePath : null;
    }

    test('a .th2 goes into the .th file of its own folder', () async {
      await openProject();

      expect(
        targetPath(inTemp(<String>['sections', 'north', 'n1.th2'])),
        inTemp(<String>['sections', 'north', 'north.th']),
      );
    });

    test('among several in its folder, the one whose name shares the '
        'longest start wins', () async {
      await openProject();

      expect(
        targetPath(inTemp(<String>['sections', 'sump-s1.th2'])),
        inTemp(<String>['sections', 'sump.th']),
      );
      expect(
        targetPath(inTemp(<String>['sections', 'south-s2.th2'])),
        inTemp(<String>['sections', 'south.th']),
      );
    });

    test('a tie goes to the first in tree order', () async {
      await openProject();

      expect(
        targetPath(inTemp(<String>['sections', 'x.th2'])),
        inTemp(<String>['sections', 'south.th']),
      );
    });

    test('a .th2 in a folder without a .th file goes to the nearest parent '
        "folder's", () async {
      await openProject();

      expect(
        targetPath(inTemp(<String>['sections', 'north', 'deep', 'd.th2'])),
        inTemp(<String>['sections', 'north', 'north.th']),
      );
      expect(
        targetPath(inTemp(<String>['other', 'o.th2'])),
        inTemp(<String>['cave.th']),
      );
    });

    test('a .th starts looking one folder up', () async {
      await openProject();

      expect(
        targetPath(inTemp(<String>['sections', 'north', 'extra.th'])),
        inTemp(<String>['sections', 'south.th']),
      );
      expect(
        targetPath(inTemp(<String>['sections', 'east.th'])),
        inTemp(<String>['cave.th']),
      );
    });

    test('without any .th file above it, the root file', () async {
      write(<String>['thconfig'], 'encoding UTF-8\n');
      await controller.openProject(
        inTemp(<String>['thconfig']),
        rootShape: THProjectShape.config,
      );

      final THProjectNode? node =
          THProjectUnincludedFilesAux.defaultIncludeTarget(
            controller,
            inTemp(<String>['a.th']),
          );

      expect(node, isA<THConfigFileNode>());
    });

    test('a .th2 never goes into the configuration file: no default place '
        'without a .th file', () async {
      write(<String>['thconfig'], 'encoding UTF-8\n');
      await controller.openProject(
        inTemp(<String>['thconfig']),
        rootShape: THProjectShape.config,
      );

      expect(
        THProjectUnincludedFilesAux.defaultIncludeTarget(
          controller,
          inTemp(<String>['a.th2']),
        ),
        isNull,
      );
      expect(
        THProjectUnincludedFilesAux.insideTargets(
          controller,
          inTemp(<String>['a.th2']),
        ),
        isEmpty,
      );
    });

    test('insideTargets lists the files and surveys in tree order', () async {
      await openProject();

      final List<THProjectNode> targets =
          THProjectUnincludedFilesAux.insideTargets(
            controller,
            inTemp(<String>['a.th2']),
          );

      expect(targets.whereType<THConfigFileNode>(), isEmpty);
      expect(targets.first, isA<THDataFileNode>());
      expect(targets.whereType<THDataFileNode>().length, 4);
      expect(
        THProjectUnincludedFilesAux.insideTargets(
          controller,
          inTemp(<String>['a.th']),
        ).first,
        isA<THConfigFileNode>(),
      );
      expect(
        targets
            .whereType<THSurveyNode>()
            .map((THSurveyNode node) => node.label)
            .toSet(),
        containsAll(<String>['cave', 'inner', 'north']),
      );
    });

    test('targetLabel names files by relative path and surveys by name and '
        'file', () async {
      await openProject();

      final List<THProjectNode> targets =
          THProjectUnincludedFilesAux.insideTargets(
            controller,
            inTemp(<String>['a.th2']),
          );
      final THProjectNode north = targets.firstWhere(
        (THProjectNode node) =>
            (node is THDataFileNode) && node.absolutePath.endsWith('north.th'),
      );
      final THProjectNode inner = targets.firstWhere(
        (THProjectNode node) =>
            (node is THSurveyNode) && (node.label == 'inner'),
      );

      expect(
        THProjectUnincludedFilesAux.targetLabel(
          north,
          tempDir.path,
          AppLocalizationsEn(),
        ),
        'sections/north/north.th',
      );
      expect(
        THProjectUnincludedFilesAux.targetLabel(
          inner,
          tempDir.path,
          AppLocalizationsEn(),
        ),
        'survey inner (cave.th)',
      );
    });
  });
}
