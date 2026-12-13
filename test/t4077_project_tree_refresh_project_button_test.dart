// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/controllers/mp_unsaved_changes_guard.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/th_project_tree_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _th2 =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 1 station -id p1\n'
    'endscrap\n';

const ValueKey<String> _refreshButtonKey = ValueKey<String>(
  'THProjectTreeRefreshProjectButton',
);

/// The _Refresh project_ button of the project tree header reloads the open
/// project from disk, asking first about its unsaved files.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final THProjectController projectController = locator.thProjectController;

  late List<String> questions;
  late Queue<MPUnsavedChangesDecision> answers;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    questions = <String>[];
    answers = Queue<MPUnsavedChangesDecision>();

    final MPUnsavedChangesGuard guard = locator.mpUnsavedChangesGuard;

    guard.prompt = (MPUnsavedFile file, {required bool offerSaveAll}) async {
      questions.add(file.filename);

      return answers.removeFirst();
    };
    guard.waitForFrame = () async {};
    guard.showMessage = (_) {};
  });

  tearDown(() {
    final MPUnsavedChangesGuard guard = locator.mpUnsavedChangesGuard;

    guard.prompt = null;
    guard.waitForFrame = MPUnsavedChangesGuard.waitForNextFrame;
    guard.showMessage = MPUnsavedChangesGuard.showSnackBar;
    projectController.closeProject();
    locator.mpGeneralController.reset();
  });

  String write(Directory directory, String name, String contents) {
    final String path = p.join(directory.path, name);

    File(path).writeAsStringSync(contents);

    return THProjectPathResolver.canonicalize(p.absolute(path));
  }

  Widget buildTestApp() {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: const Scaffold(body: THProjectTreeWidget()),
    );
  }

  /// Lets the reload the tap started, which reads files, run to its end.
  Future<void> waitForReload(WidgetTester tester, bool Function() done) async {
    for (int attempt = 0; attempt < 200; attempt++) {
      if (done() && !projectController.isParsing) {
        break;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
    await tester.pump();
  }

  testWidgets('the button shows only while a project is open', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    expect(find.byKey(_refreshButtonKey), findsNothing);

    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String config = write(
      directory,
      'thconfig',
      'encoding UTF-8\nsource cave.th\n',
    );

    write(directory, 'cave.th', 'survey cave\nendsurvey\n');
    await tester.runAsync(() => projectController.openProject(config));
    await tester.pump();

    expect(find.byKey(_refreshButtonKey), findsOneWidget);
    expect(find.byTooltip('Refresh project'), findsOneWidget);
  });

  testWidgets('tapping it reloads the project from disk', (
    WidgetTester tester,
  ) async {
    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String config = write(
      directory,
      'thconfig',
      'encoding UTF-8\nsource cave.th\n',
    );

    write(directory, 'cave.th', 'survey cave\nendsurvey\n');

    final String added = write(directory, 'added.th2', _th2);

    await tester.runAsync(() => projectController.openProject(config));
    await tester.pumpWidget(buildTestApp());

    expect(projectController.nodeByCanonicalPath(added), isNull);

    /// Another program changes the project's file.
    write(directory, 'cave.th', 'survey cave\n  input added.th2\nendsurvey\n');

    await tester.tap(find.byKey(_refreshButtonKey));
    await waitForReload(
      tester,
      () => projectController.nodeByCanonicalPath(added) != null,
    );

    expect(projectController.rootConfigPath, config);
    expect(projectController.nodeByCanonicalPath(added), isNotNull);
    expect(questions, isEmpty);
  });

  testWidgets('it asks about unsaved files first; Cancel keeps them', (
    WidgetTester tester,
  ) async {
    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String config = write(
      directory,
      'thconfig',
      'encoding UTF-8\nsource cave.th\n',
    );

    write(directory, 'cave.th', 'survey cave\n  input zeta.th2\nendsurvey\n');

    final String zeta = write(directory, 'zeta.th2', _th2);

    await tester.runAsync(() => projectController.openProject(config));

    final TH2FileEditController controller = locator.mpGeneralController
        .getTH2FileEditController(filename: zeta);

    await tester.runAsync(controller.load);
    locator.mpGeneralController.addFileTab(zeta);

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

    await tester.pumpWidget(buildTestApp());

    answers.add(MPUnsavedChangesDecision.cancel);

    await tester.tap(find.byKey(_refreshButtonKey));
    await waitForReload(tester, () => questions.isNotEmpty);

    expect(questions, <String>[zeta]);
    expect(
      identical(
        locator.mpGeneralController.getTH2FileEditControllerIfExists(zeta),
        controller,
      ),
      isTrue,
    );
    expect(controller.hasUnsavedChanges, isTrue);
  });
}
