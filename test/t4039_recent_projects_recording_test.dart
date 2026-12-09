// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_recent_projects_aux.dart';
import 'package:mapiah/src/controllers/mp_recent_projects_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller_operations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:path/path.dart' as p;

import 'th_project_controller_operations_fake.dart';
import 'th_test_aux.dart';

/// Open recent projects plan (§4.2, §4.3, §5): every project
/// `openProject` loads is recorded; the folder shown for each entry.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController projectController = locator.thProjectController;

  late Directory tempDir;

  String canonical(String path) =>
      THProjectPathResolver.canonicalize(p.absolute(path));

  /// Writes a project under the temporary folder and returns the canonical
  /// path of its `thconfig`.
  String writeProject(String name, {String source = 'cave.th'}) {
    final Directory directory = Directory(p.join(tempDir.path, name))
      ..createSync(recursive: true);

    File(p.join(directory.path, 'thconfig'))
        .writeAsStringSync('encoding UTF-8\nsource $source\n');
    File(p.join(directory.path, 'cave.th'))
        .writeAsStringSync('survey cave\nendsurvey\n');

    return canonical(p.join(directory.path, 'thconfig'));
  }

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
    await locator.mpRecentProjectsController.loaded;
    locator.mpRecentProjectsController.clear();
    tempDir = Directory.systemTemp.createTempSync('mapiah_t4039_');
  });

  tearDown(() {
    projectController.closeProject();
    projectController.setOperationsForTesting(
      THProjectControllerOperations.defaults(),
    );
    locator.mpRecentProjectsController.clear();
    tempDir.deleteSync(recursive: true);
  });

  group('recording through openProject', () {
    test('opening a project records its canonical path', () async {
      final String config = writeProject('one');
      final MPRecentProjectsController recent =
          locator.mpRecentProjectsController;

      await projectController.openProject(
        p.join(tempDir.path, 'one', '..', 'one', 'thconfig'),
        rootShape: THProjectShape.config,
      );

      expect(recent.paths, <String>[config]);
    });

    test('the most recently opened comes first', () async {
      final String one = writeProject('one');
      final String two = writeProject('two');

      await projectController.openProject(
        one,
        rootShape: THProjectShape.config,
      );
      await projectController.openProject(
        two,
        rootShape: THProjectShape.config,
      );
      await projectController.openProject(
        one,
        rootShape: THProjectShape.config,
      );

      expect(locator.mpRecentProjectsController.paths, <String>[one, two]);
    });

    test('a missing root file is not recorded', () async {
      await projectController.openProject(
        p.join(tempDir.path, 'nowhere', 'thconfig'),
        rootShape: THProjectShape.config,
      );

      expect(locator.mpRecentProjectsController.paths, isEmpty);
    });

    test('a load that throws is not recorded', () async {
      final String config = writeProject('one');
      final FakeProjectOperations fake = FakeProjectOperations()
        ..loadError = StateError('load failed');

      projectController.setOperationsForTesting(fake.build());

      await projectController.openProject(
        config,
        rootShape: THProjectShape.config,
      );

      expect(projectController.projectErrors, isNotEmpty);
      expect(locator.mpRecentProjectsController.paths, isEmpty);
    });

    test('a project with errors is recorded', () async {
      final String config = writeProject('one', source: 'missing.th');

      await projectController.openProject(
        config,
        rootShape: THProjectShape.config,
      );

      expect(projectController.allDiagnostics, isNotEmpty);
      expect(locator.mpRecentProjectsController.paths, <String>[config]);
    });

    test("reloading doesn't change the order", () async {
      final String one = writeProject('one');
      final String two = writeProject('two');

      await projectController.openProject(
        one,
        rootShape: THProjectShape.config,
      );
      await projectController.openProject(
        two,
        rootShape: THProjectShape.config,
      );
      locator.mpRecentProjectsController.recordOpened(one);
      await projectController.reloadProject();

      expect(locator.mpRecentProjectsController.paths, <String>[one, two]);
    });
  });

  group('MPRecentProjectsAux.displayFolder', () {
    test('the home folder becomes ~', () {
      expect(
        MPRecentProjectsAux.displayFolder(
          '/home/ana/caves/alpha/thconfig',
          home: '/home/ana',
          pathContext: p.posix,
        ),
        '~/caves/alpha',
      );
      expect(
        MPRecentProjectsAux.displayFolder(
          '/home/ana/thconfig',
          home: '/home/ana/',
          pathContext: p.posix,
        ),
        '~',
      );
    });

    test('other folders are unchanged', () {
      expect(
        MPRecentProjectsAux.displayFolder(
          '/data/caves/thconfig',
          home: '/home/ana',
          pathContext: p.posix,
        ),
        '/data/caves',
      );
      expect(
        MPRecentProjectsAux.displayFolder(
          '/home/anabela/thconfig',
          home: '/home/ana',
          pathContext: p.posix,
        ),
        '/home/anabela',
      );
    });

    test('without a home folder, as on Windows, paths are unchanged', () {
      expect(
        MPRecentProjectsAux.displayFolder(
          r'C:\Users\ana\caves\thconfig',
          home: null,
          pathContext: p.windows,
        ),
        r'C:\Users\ana\caves',
      );
    });
  });
}
