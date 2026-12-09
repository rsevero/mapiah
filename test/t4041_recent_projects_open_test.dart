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
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _th2 =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

/// Open recent projects plan (§4.3, §5): opening a project from the list
/// asks about the open project's unsaved files first.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final MPGeneralController general = locator.mpGeneralController;

  late int questionCount;
  late Queue<MPUnsavedChangesDecision> answers;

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
  });

  tearDown(() {
    final MPUnsavedChangesGuard guard = locator.mpUnsavedChangesGuard;

    guard.prompt = null;
    guard.waitForFrame = MPUnsavedChangesGuard.waitForNextFrame;
    guard.showMessage = MPUnsavedChangesGuard.showSnackBar;
    locator.thProjectController.closeProject();
    locator.mpRecentProjectsController.clear();
    general.reset();
  });

  String write(Directory directory, String name, String contents) {
    final String path = p.join(directory.path, name);

    File(path).writeAsStringSync(contents);

    return THProjectPathResolver.canonicalize(p.absolute(path));
  }

  /// Writes a project whose `thconfig` sources `cave.th`, which inputs
  /// `cave.th2`; returns the paths of `thconfig` and `cave.th2`.
  (String, String) writeProject() {
    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String config = write(
      directory,
      'thconfig',
      'encoding UTF-8\nsource cave.th\n',
    );

    write(directory, 'cave.th', 'survey cave\n  input cave.th2\nendsurvey\n');

    return (config, write(directory, 'cave.th2', _th2));
  }

  /// Opens a project and leaves its `cave.th2` with an unsaved change;
  /// returns the project's `thconfig`.
  Future<String> openEditedProject() async {
    final (String config, String th2) = writeProject();

    await locator.thProjectController.openProject(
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

    return config;
  }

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

  testWidgets('Cancel leaves the open project as it was', (
    WidgetTester tester,
  ) async {
    final String other = writeProject().$1;
    final String open = (await tester.runAsync(openEditedProject))!;
    final BuildContext context = await pumpAndGetContext(tester);
    final String lastDirectory = general.lastAccessedDirectory;

    locator.mpRecentProjectsController.recordOpened(other);
    answers.add(MPUnsavedChangesDecision.cancel);

    await tester.runAsync(() => MPDialogAux.openRecentProject(context, other));

    expect(questionCount, 1);
    expect(locator.thProjectController.rootConfigPath, open);
    expect(general.lastAccessedDirectory, lastDirectory);
    expect(locator.mpRecentProjectsController.paths, <String>[other, open]);
  });

  testWidgets("Don't save opens the chosen project and moves it to the top", (
    WidgetTester tester,
  ) async {
    final String other = writeProject().$1;
    final String open = (await tester.runAsync(openEditedProject))!;
    final BuildContext context = await pumpAndGetContext(tester);

    locator.mpRecentProjectsController.recordOpened(other);
    locator.mpRecentProjectsController.recordOpened(open);
    answers.add(MPUnsavedChangesDecision.discard);

    await tester.runAsync(() => MPDialogAux.openRecentProject(context, other));

    expect(questionCount, 1);
    expect(locator.thProjectController.rootConfigPath, other);
    expect(general.lastAccessedDirectory, '${p.dirname(other)}/');
    expect(locator.mpRecentProjectsController.paths, <String>[other, open]);
  });
}
