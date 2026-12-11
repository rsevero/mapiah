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
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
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

/// A question the fake prompt was asked, with the tab active at that moment.
class _Question {
  final String filename;
  final String? activeFilename;

  const _Question(this.filename, this.activeFilename);
}

/// The paths of a temporary project: `thconfig` sources `cave.th`, which
/// inputs `zeta.th2` and then `alpha.th2`. `outside.th2` isn't in it.
class _Project {
  final String config;
  final String zeta;
  final String alpha;
  final String outside;

  const _Project(this.config, this.zeta, this.alpha, this.outside);
}

/// Unsaved-changes guard plan, phase 3 (§4.4): opening another project,
/// opening one and running Therion, closing the project and reloading it
/// ask about the outgoing project's unsaved files.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final MPGeneralController general = locator.mpGeneralController;

  late List<_Question> questions;
  late Queue<MPUnsavedChangesDecision> answers;

  String? activeFilename() {
    final List<String> tabs = general.mainWindow.openFileOrder;
    final int index = general.mainWindow.activeTabIndex;

    return (index < tabs.length) ? tabs[index] : null;
  }

  Future<MPUnsavedChangesDecision> fakePrompt(
    MPUnsavedFile file, {
    required bool offerSaveAll,
  }) async {
    questions.add(_Question(file.filename, activeFilename()));

    return answers.removeFirst();
  }

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    questions = <_Question>[];
    answers = Queue<MPUnsavedChangesDecision>();
  });

  tearDown(() {
    final MPUnsavedChangesGuard guard = locator.mpUnsavedChangesGuard;

    guard.prompt = null;
    guard.waitForFrame = MPUnsavedChangesGuard.waitForNextFrame;
    guard.showMessage = MPUnsavedChangesGuard.showSnackBar;
    locator.thProjectController.closeProject();
    general.reset();
  });

  String write(Directory directory, String name, String contents) {
    final String path = p.join(directory.path, name);

    File(path).writeAsStringSync(contents);

    return THProjectPathResolver.canonicalize(p.absolute(path));
  }

  _Project writeProject() {
    final Directory directory = TH2TextModeTestAux.tempDirectory();

    return _Project(
      write(directory, 'thconfig', 'encoding UTF-8\nsource cave.th\n'),
      () {
        write(
          directory,
          'cave.th',
          'survey cave\n  input zeta.th2\n  input alpha.th2\nendsurvey\n',
        );

        return write(directory, 'zeta.th2', _th2);
      }(),
      write(directory, 'alpha.th2', _th2),
      write(directory, 'outside.th2', _th2),
    );
  }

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

  Future<TH2FileEditController> editedTH2(
    String path, {
    bool openTab = true,
  }) async {
    final TH2FileEditController controller = general.getTH2FileEditController(
      filename: path,
    );

    await controller.load();
    if (openTab) {
      general.addFileTab(path);
    }
    addPoint(controller);

    return controller;
  }

  /// Opens the project, then edits `zeta.th2` (with a tab), `alpha.th2`
  /// (tab-less) and `outside.th2` (a standalone tab).
  Future<_Project> openEditedProject() async {
    final _Project project = writeProject();

    await locator.thProjectController.openProject(project.config);
    await editedTH2(project.zeta);
    await editedTH2(project.alpha, openTab: false);
    await editedTH2(project.outside);

    return project;
  }

  group('the guard', () {
    late MPUnsavedChangesGuard guard;

    setUp(() {
      guard = MPUnsavedChangesGuard(
        prompt: fakePrompt,
        waitForFrame: () async {},
        showMessage: (_) {},
      );
    });

    test('asks only about the project files, in tree order, each shown in '
        'its tab', () async {
      final _Project project = await openEditedProject();

      answers.addAll(<MPUnsavedChangesDecision>[
        MPUnsavedChangesDecision.discard,
        MPUnsavedChangesDecision.discard,
      ]);

      expect(await guard.confirmDiscardProject(), isTrue);

      expect(questions.map((_Question question) => question.filename), <String>[
        project.zeta,
        project.alpha,
      ]);
      expect(questions.first.activeFilename, project.zeta);
      expect(questions.last.activeFilename, project.alpha);
    });

    test('with no project open nothing is asked', () async {
      final _Project project = writeProject();

      await editedTH2(project.outside);

      expect(await guard.confirmDiscardProject(), isTrue);
      expect(questions, isEmpty);
    });

    test('Cancel leaves the project and its tabs as they were', () async {
      final _Project project = await openEditedProject();
      final TH2FileEditController zeta = general
          .getTH2FileEditControllerIfExists(project.zeta)!;

      answers.add(MPUnsavedChangesDecision.cancel);

      expect(await guard.closeProject(), isFalse);

      expect(locator.thProjectController.rootConfigPath, project.config);
      expect(general.mainWindow.openFileOrder, contains(project.zeta));
      expect(general.mainWindow.openFileOrder, contains(project.outside));
      expect(
        identical(general.getTH2FileEditControllerIfExists(project.zeta), zeta),
        isTrue,
      );
      expect(zeta.hasUnsavedChanges, isTrue);
    });

    test("closing with Don't save closes the project but not standalone "
        'tabs', () async {
      final _Project project = await openEditedProject();

      answers.addAll(<MPUnsavedChangesDecision>[
        MPUnsavedChangesDecision.discard,
        MPUnsavedChangesDecision.discard,
      ]);

      expect(await guard.closeProject(), isTrue);

      expect(locator.thProjectController.rootConfigPath, isEmpty);
      expect(general.mainWindow.openFileOrder, <String>[project.outside]);
      expect(general.getTH2FileEditControllerIfExists(project.zeta), isNull);
      expect(general.getTH2FileEditControllerIfExists(project.alpha), isNull);
      expect(File(project.zeta).readAsStringSync(), _th2);
    });

    test('Save all saves the project files, then closes', () async {
      final _Project project = await openEditedProject();

      answers.add(MPUnsavedChangesDecision.saveAll);

      expect(await guard.closeProject(), isTrue);

      expect(questions, hasLength(1));
      expect(locator.thProjectController.rootConfigPath, isEmpty);
      expect(File(project.zeta).readAsStringSync(), isNot(_th2));
      expect(File(project.alpha).readAsStringSync(), isNot(_th2));
      expect(File(project.outside).readAsStringSync(), _th2);
    });

    test('reloading asks; Cancel keeps the edits', () async {
      final _Project project = await openEditedProject();
      final TH2FileEditController zeta = general
          .getTH2FileEditControllerIfExists(project.zeta)!;

      answers.add(MPUnsavedChangesDecision.cancel);

      expect(await guard.reloadProject(), isFalse);

      expect(
        identical(general.getTH2FileEditControllerIfExists(project.zeta), zeta),
        isTrue,
      );
      expect(zeta.hasUnsavedChanges, isTrue);
    });

    test("reloading with Don't save drops the edits", () async {
      final _Project project = await openEditedProject();

      answers.addAll(<MPUnsavedChangesDecision>[
        MPUnsavedChangesDecision.discard,
        MPUnsavedChangesDecision.discard,
      ]);

      expect(await guard.reloadProject(), isTrue);

      expect(locator.thProjectController.rootConfigPath, project.config);
      expect(general.getTH2FileEditControllerIfExists(project.zeta), isNull);
      expect(general.mainWindow.openFileOrder, <String>[project.outside]);
    });
  });

  group('MPDialogAux', () {
    Future<BuildContext> pumpAndGetContext(WidgetTester tester) async {
      final MPUnsavedChangesGuard guard = locator.mpUnsavedChangesGuard;

      guard.prompt = fakePrompt;
      guard.waitForFrame = () async {};
      guard.showMessage = (_) {};

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(body: SizedBox.shrink()),
        ),
      );
      await tester.pump();

      return tester.element(find.byType(Scaffold));
    }

    /// Open loose files plan (§4.2): the guard is asked after the pick,
    /// and only when the picked file opens as a project.
    testWidgets('opening a project: Cancel after the pick keeps the project', (
      WidgetTester tester,
    ) async {
      final _Project project = (await tester.runAsync(openEditedProject))!;
      final String other = writeProject().config;
      final BuildContext context = await pumpAndGetContext(tester);
      int pickerCalls = 0;

      answers.add(MPUnsavedChangesDecision.cancel);

      await tester.runAsync(
        () => MPDialogAux.pickProjectFile(
          context,
          pickFile: () async {
            pickerCalls++;

            return MPFakePlatformFile(other);
          },
        ),
      );

      expect(pickerCalls, 1);
      expect(questions, hasLength(1));
      expect(locator.thProjectController.rootConfigPath, project.config);
    });

    testWidgets('opening a project: picking nothing asks nothing', (
      WidgetTester tester,
    ) async {
      await tester.runAsync(openEditedProject);

      final BuildContext context = await pumpAndGetContext(tester);
      int pickerCalls = 0;

      await MPDialogAux.pickProjectFile(
        context,
        pickFile: () async {
          pickerCalls++;

          return null;
        },
      );

      expect(pickerCalls, 1);
      expect(questions, isEmpty);
    });

    testWidgets('opening a .th2 asks nothing and keeps the project', (
      WidgetTester tester,
    ) async {
      final _Project project = (await tester.runAsync(openEditedProject))!;
      final String loose = p.join(
        TH2TextModeTestAux.tempDirectory().path,
        'loose.th2',
      );

      File(loose).writeAsStringSync(_th2);

      final BuildContext context = await pumpAndGetContext(tester);

      await tester.runAsync(
        () => MPDialogAux.pickProjectFile(
          context,
          pickFile: () async => MPFakePlatformFile(loose),
        ),
      );

      expect(questions, isEmpty);
      expect(locator.thProjectController.rootConfigPath, project.config);
      expect(
        general.mainWindow.openFileOrder,
        contains(THProjectPathResolver.canonicalize(p.absolute(loose))),
      );
    });

    testWidgets('open and run: Cancel after the pick never launches', (
      WidgetTester tester,
    ) async {
      await tester.runAsync(openEditedProject);

      final String other = writeProject().config;
      final BuildContext context = await pumpAndGetContext(tester);
      bool launched = false;

      locator.mpSettingsController.setTherionAvailableForTesting(true);
      answers.add(MPUnsavedChangesDecision.cancel);

      await MPDialogAux.pickProjectFileAndRunTherion(
        context,
        pickFile: () async => MPFakePlatformFile(other),
        launch: (BuildContext launchContext, String path) async {
          launched = true;
        },
      );

      expect(questions, hasLength(1));
      expect(launched, isFalse);
    });

    testWidgets('closing the project asks; Cancel keeps it open', (
      WidgetTester tester,
    ) async {
      final _Project project = (await tester.runAsync(openEditedProject))!;
      final BuildContext context = await pumpAndGetContext(tester);

      answers.add(MPUnsavedChangesDecision.cancel);

      await MPDialogAux.closeOpenProject(context);

      expect(questions, hasLength(1));
      expect(locator.thProjectController.rootConfigPath, project.config);

      answers.addAll(<MPUnsavedChangesDecision>[
        MPUnsavedChangesDecision.discard,
        MPUnsavedChangesDecision.discard,
      ]);

      await MPDialogAux.closeOpenProject(context);

      expect(locator.thProjectController.rootConfigPath, isEmpty);
    });
  });
}
