// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_config_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'mp_fake_platform_file.dart';
import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _th2 =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

const String _th =
    'encoding utf-8\n'
    'survey cave\n'
    '  centreline\n'
    '    data normal from to length compass clino\n'
    '    1 2 5.0 10 0\n'
    '  endcentreline\n'
    '  input cave.th2\n'
    'endsurvey\n';

/// Open loose files plan (`docs/plans/2026-12-09-open-loose-th-th2-files.md`,
/// §5): `.th2` and `.th` files picked with _Open project/file_, from the
/// recent list or through _Open project and run Therion_.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final MPGeneralController general = locator.mpGeneralController;
  final THProjectController projectController = locator.thProjectController;

  late int questionCount;
  late Queue<MPUnsavedChangesDecision> answers;
  late List<String> messages;

  Future<MPUnsavedChangesDecision> fakePrompt(
    MPUnsavedFile file, {
    required bool offerSaveAll,
  }) async {
    questionCount++;

    return answers.removeFirst();
  }

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    await locator.mpRecentProjectsController.loaded;
    locator.mpRecentProjectsController.clear();
    questionCount = 0;
    answers = Queue<MPUnsavedChangesDecision>();
    messages = <String>[];

    final MPUnsavedChangesGuard guard = locator.mpUnsavedChangesGuard;

    guard.prompt = fakePrompt;
    guard.waitForFrame = () async {};
    guard.showMessage = (_) {};
    MPDialogAux.showMessage = messages.add;
  });

  tearDown(() {
    final MPUnsavedChangesGuard guard = locator.mpUnsavedChangesGuard;

    guard.prompt = null;
    guard.waitForFrame = MPUnsavedChangesGuard.waitForNextFrame;
    guard.showMessage = MPUnsavedChangesGuard.showSnackBar;
    MPDialogAux.showMessage = MPDialogAux.showSnackBar;
    locator.mpSettingsController.setTherionAvailableForTesting(false);
    projectController.closeProject();
    locator.mpRecentProjectsController.clear();
    general.reset();
  });

  /// Before [directory] is deleted, waits for the reads the test started
  /// in it to finish: the scan of the project folder for files the project
  /// doesn't include and the `.th2` loads started (a controller reads its
  /// file only when asked to load it). Windows refuses to delete a
  /// folder a read still holds open. Tear-downs added later run first, so
  /// this runs before the deletion [TH2TextModeTestAux.tempDirectory] adds.
  Directory tempDirectory() {
    final Directory directory = TH2TextModeTestAux.tempDirectory();

    addTearDown(() async {
      await locator.thProjectUnincludedFilesController.scansFinished();

      while (general.th2FileEditControllers.any(
        (TH2FileEditController controller) => controller.isLoading,
      )) {
        await Future<void>.delayed(Duration.zero);
      }
    });

    return directory;
  }

  String write(Directory directory, String name, String contents) {
    final String path = p.join(directory.path, name);

    File(path).writeAsStringSync(contents);

    return THProjectPathResolver.canonicalize(p.absolute(path));
  }

  /// Writes a `.th` inputting `cave.th2`, without a configuration file;
  /// returns the paths of the `.th` and the `.th2`.
  (String, String) writeLooseTH() {
    final Directory directory = tempDirectory();

    return (
      write(directory, 'cave.th', _th),
      write(directory, 'cave.th2', _th2),
    );
  }

  /// Writes a project whose `thconfig` sources `cave.th`; returns the paths
  /// of the `thconfig` and of its `cave.th2`.
  (String, String) writeProject({String configName = 'thconfig'}) {
    final Directory directory = tempDirectory();
    final String config = write(
      directory,
      configName,
      'encoding UTF-8\nsource cave.th\n',
    );

    write(directory, 'cave.th', _th);

    return (config, write(directory, 'cave.th2', _th2));
  }

  String writeLooseTH2() => write(tempDirectory(), 'loose.th2', _th2);

  /// The nodes of the open project's tree, depth first.
  List<THProjectNode> allNodes() {
    final List<THProjectNode> nodes = <THProjectNode>[];

    void visit(THProjectNode node) {
      nodes.add(node);
      node.children.forEach(visit);
    }

    final THProjectNode? root = projectController.projectRootNode;

    if (root != null) {
      visit(root);
    }

    return nodes;
  }

  Future<void> pickFile(String path) => MPDialogAux.pickProjectFile(
    _FakeContext(),
    pickFile: () async => MPFakePlatformFile(path),
  );

  group('Open project/file', () {
    test('a .th2 opens in a tab without opening a project', () async {
      final String loose = writeLooseTH2();

      await pickFile(loose);

      expect(projectController.rootConfigPath, isEmpty);
      expect(general.mainWindow.openFileOrder, <String>[loose]);
      expect(general.mainWindow.activeTabIndex, 0);
      expect(general.getTH2FileEditControllerIfExists(loose), isNotNull);
      expect(general.lastAccessedDirectory, startsWith(p.dirname(loose)));
      expect(locator.mpRecentProjectsController.paths, <String>[loose]);
      expect(questionCount, 0);
    });

    test(
      'a .th2 of the open project opens its tab and keeps the project',
      () async {
        final (String config, String th2) = writeProject();

        await projectController.openProject(
          config,
          rootShape: THProjectShape.config,
        );
        await pickFile(th2);

        expect(projectController.rootConfigPath, config);
        expect(general.mainWindow.openFileOrder, <String>[th2]);
        expect(projectController.nodeByCanonicalPath(th2), isA<TH2FileNode>());
        expect(questionCount, 0);
      },
    );

    test('a .th opens as a project with a data root', () async {
      final (String th, String th2) = writeLooseTH();

      await pickFile(th);

      expect(projectController.rootConfigPath, th);
      expect(projectController.projectRootNode, isA<THDataFileNode>());
      expect(
        projectController.projectRootNode!.children.single,
        isA<THSurveyNode>(),
      );
      expect(projectController.nodeByCanonicalPath(th2), isA<TH2FileNode>());
      expect(
        allNodes().whereType<THConfigFileNode>(),
        isEmpty,
        reason: 'no file of the .th project is read as a configuration',
      );
      expect(projectController.hasConfigRoot, isFalse);
      expect(locator.mpRecentProjectsController.paths, <String>[th]);
    });

    test('reloading a .th project keeps its data root', () async {
      final (String th, _) = writeLooseTH();

      await pickFile(th);
      await projectController.reloadProject();

      expect(projectController.projectRootNode, isA<THDataFileNode>());
      expect(
        projectController.projectRootNode!.children.single,
        isA<THSurveyNode>(),
      );
    });

    test('a configuration with another extension still opens as one', () async {
      final (String config, String th2) = writeProject(
        configName: 'cave-config.txt',
      );

      await pickFile(config);

      expect(projectController.rootConfigPath, config);
      expect(projectController.projectRootNode, isA<THConfigFileNode>());
      expect(projectController.nodeByCanonicalPath(th2), isA<TH2FileNode>());
      expect(projectController.hasConfigRoot, isTrue);
    });

    test('Cancel for a .th leaves the open project as it was', () async {
      final (String config, String th2) = writeProject();
      final (String th, _) = writeLooseTH();

      await projectController.openProject(
        config,
        rootShape: THProjectShape.config,
      );

      final TH2FileEditController controller = general.getTH2FileEditController(
        filename: th2,
      );

      await controller.load();
      general.addFileTab(th2);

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
      answers.add(MPUnsavedChangesDecision.cancel);

      await pickFile(th);

      expect(questionCount, 1);
      expect(projectController.rootConfigPath, config);
      expect(projectController.projectRootNode, isA<THConfigFileNode>());
    });
  });

  group('recent projects/files', () {
    test('a .th2 entry opens a tab', () async {
      final String loose = writeLooseTH2();

      locator.mpRecentProjectsController.recordOpened(loose);

      await MPDialogAux.openRecentProject(_FakeContext(), loose);

      expect(projectController.rootConfigPath, isEmpty);
      expect(general.mainWindow.openFileOrder, <String>[loose]);
    });

    test('a .th entry opens a project with a data root', () async {
      final (String th, _) = writeLooseTH();

      await MPDialogAux.openRecentProject(_FakeContext(), th);

      expect(projectController.rootConfigPath, th);
      expect(projectController.projectRootNode, isA<THDataFileNode>());
    });

    test('a project .th2 opened from the tree is not recorded', () async {
      final (String config, String th2) = writeProject();

      await projectController.openProject(
        config,
        rootShape: THProjectShape.config,
      );
      general.getTH2FileEditController(filename: th2);
      general.addFileTab(th2);

      expect(locator.mpRecentProjectsController.paths, <String>[config]);
    });

    test('a missing .th2 opened on its own is not recorded', () async {
      final String missing = p.join(tempDirectory().path, 'missing.th2');

      general.openStandaloneTH2File(missing);

      expect(locator.mpRecentProjectsController.paths, isEmpty);
    });
  });

  group('Therion needs a configuration file', () {
    test('open and run with a .th2 opens it without a run', () async {
      final String loose = writeLooseTH2();
      bool started = false;
      bool loaded = false;

      locator.mpSettingsController.setTherionAvailableForTesting(true);

      await MPDialogAux.runTherionAndOpenProjectInBackground(
        _FakeContext(),
        loose,
        projectLoader: (String path, {THProjectShape? rootShape}) async {
          loaded = true;
        },
        runTherionStarter:
            (BuildContext context, {required String thConfigFilePath}) async {
              started = true;
            },
      );

      expect(started, isFalse);
      expect(loaded, isFalse);
      expect(general.mainWindow.openFileOrder, <String>[loose]);
      expect(messages, hasLength(1));
      expect(messages.single, contains('loose.th2'));
    });

    test(
      'open and run with a .th opens a data project without a run',
      () async {
        final (String th, _) = writeLooseTH();
        bool started = false;
        String? loadedPath;
        THProjectShape? loadedShape;

        locator.mpSettingsController.setTherionAvailableForTesting(true);

        await MPDialogAux.runTherionAndOpenProjectInBackground(
          _FakeContext(),
          th,
          projectLoader: (String path, {THProjectShape? rootShape}) async {
            loadedPath = path;
            loadedShape = rootShape;
          },
          runTherionStarter:
              (BuildContext context, {required String thConfigFilePath}) async {
                started = true;
              },
        );

        expect(started, isFalse);
        expect(loadedPath, th);
        expect(loadedShape, THProjectShape.data);
        expect(messages.single, contains('cave.th'));
      },
    );

    test('open and run with a configuration still runs Therion', () async {
      final (String config, _) = writeProject();
      String? startedPath;
      THProjectShape? loadedShape;

      locator.mpSettingsController.setTherionAvailableForTesting(true);

      await MPDialogAux.runTherionAndOpenProjectInBackground(
        _FakeContext(),
        config,
        projectLoader: (String path, {THProjectShape? rootShape}) async {
          loadedShape = rootShape;
        },
        runTherionStarter:
            (BuildContext context, {required String thConfigFilePath}) async {
              startedPath = thConfigFilePath;
            },
      );

      expect(startedPath, config);
      expect(loadedShape, THProjectShape.config);
      expect(messages, isEmpty);
    });

    test('rerunning never runs Therion on a .th project', () async {
      final (String th, _) = writeLooseTH();
      bool started = false;

      await projectController.openProject(th, rootShape: THProjectShape.data);

      await MPDialogAux.rerunTherionForOpenProject(
        _FakeContext(),
        therionAvailabilityChecker: () => true,
        runTherionStarter:
            (BuildContext context, {required String thConfigFilePath}) async {
              started = true;
            },
      );

      expect(started, isFalse);
    });
  });

  group('rerunning with a loose file in the active tab', () {
    test('a loose .th2 tab never runs Therion; a project tab does', () async {
      final (String config, String th2) = writeProject();
      final String loose = writeLooseTH2();
      final List<String> started = <String>[];

      Future<void> rerun() => MPDialogAux.rerunTherionForOpenProject(
        _FakeContext(),
        therionAvailabilityChecker: () => true,
        runTherionStarter:
            (BuildContext context, {required String thConfigFilePath}) async {
              started.add(thConfigFilePath);
            },
      );

      await projectController.openProject(
        config,
        rootShape: THProjectShape.config,
      );
      general.openStandaloneTH2File(loose);
      await rerun();

      expect(started, isEmpty);

      general.getTH2FileEditController(filename: th2);
      general.addFileTab(th2);
      await rerun();

      expect(started, <String>[config]);
    });
  });

  group('isActiveTabLooseFile', () {
    test('no tab is not loose', () {
      expect(general.isActiveTabLooseFile(general.mainWindow), isFalse);
    });

    test('a .th2 of a configuration project is not loose', () async {
      final (String config, String th2) = writeProject();

      await projectController.openProject(
        config,
        rootShape: THProjectShape.config,
      );
      general.getTH2FileEditController(filename: th2);
      general.addFileTab(th2);

      expect(general.isActiveTabLooseFile(general.mainWindow), isFalse);
    });

    test('a .th2 outside the project is loose', () async {
      final (String config, _) = writeProject();
      final String loose = writeLooseTH2();

      await projectController.openProject(
        config,
        rootShape: THProjectShape.config,
      );
      general.openStandaloneTH2File(loose);

      expect(general.isActiveTabLooseFile(general.mainWindow), isTrue);
    });

    test('a .th2 with no project open is loose', () {
      general.openStandaloneTH2File(writeLooseTH2());

      expect(general.isActiveTabLooseFile(general.mainWindow), isTrue);
    });

    test('a .th2 of a .th project is loose', () async {
      final (String th, String th2) = writeLooseTH();

      await projectController.openProject(th, rootShape: THProjectShape.data);
      general.getTH2FileEditController(filename: th2);
      general.addFileTab(th2);

      expect(general.isActiveTabLooseFile(general.mainWindow), isTrue);
    });
  });
}

/// A [BuildContext] for the [MPDialogAux] calls these tests make, which
/// never read it on these paths.
class _FakeContext extends Fake implements BuildContext {
  @override
  bool get mounted => true;

  /// Outside every workspace window.
  @override
  T? getInheritedWidgetOfExactType<T extends InheritedWidget>() => null;
}
