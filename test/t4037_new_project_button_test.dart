// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_new_project_aux.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_project/th2_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/elements/th_project/th_project_node.dart';
import 'package:mapiah/src/elements/th_project/th_survey_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/widgets/mp_new_project_dialog_widget.dart';
import 'package:mapiah/src/widgets/th_project_tree_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// New project plan (`docs/plans/2026-12-07-new-project.md`), §4.3 and §5:
/// the starter project loads cleanly, and the project tree's _New project_
/// button creates and opens it.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(() async {
    await TH2TextModeTestAux.setUp();
  });

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  List<THProjectNode> allNodes(THProjectNode root) {
    final List<THProjectNode> nodes = <THProjectNode>[];

    void visit(THProjectNode node) {
      nodes.add(node);
      node.children.forEach(visit);
    }

    visit(root);

    return nodes;
  }

  group('the starter project', () {
    test('loads with its three files and the survey, without errors', () async {
      final Directory location = TH2TextModeTestAux.tempDirectory();
      final String configPath = await MPNewProjectAux.createProject(
        MPNewProjectAux.createFolder(location.path, 'cave'),
      );
      final THProjectLoadResult result = THProjectParser.loadProject(
        configPath,
        expectedShape: THProjectShape.config,
      );
      final List<THProjectNode> nodes = allNodes(result.rootNode);

      expect(result.projectErrors, isEmpty);
      expect(nodes.where((THProjectNode node) => node.hasErrors), isEmpty);
      expect(nodes.whereType<THDataFileNode>(), hasLength(1));
      expect(nodes.whereType<TH2FileNode>(), hasLength(1));
      expect(
        nodes.whereType<THSurveyNode>().map((THSurveyNode node) => node.label),
        <String>['cave'],
      );
    });

    test('its drawing parses without errors', () async {
      final Directory location = TH2TextModeTestAux.tempDirectory();
      final String configPath = await MPNewProjectAux.createProject(
        MPNewProjectAux.createFolder(location.path, 'cave'),
      );
      final (
        TH2File file,
        bool isSuccessful,
        List<String> errors,
      ) = await TH2FileParser().parse(
        p.join(p.dirname(configPath), 'cave.th2'),
      );

      expect(isSuccessful, isTrue, reason: '$errors');
      expect(file.getScraps().single.thID, 'cave-s1');
    });
  });

  group('MPDialogAux.newProject', () {
    Future<BuildContext> pumpAndGetContext(WidgetTester tester) async {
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

    testWidgets('opens the created project and remembers its location', (
      WidgetTester tester,
    ) async {
      final Directory location = TH2TextModeTestAux.tempDirectory();
      final BuildContext context = await pumpAndGetContext(tester);
      final String configPath = (await tester.runAsync(
        () => MPNewProjectAux.createProject(
          MPNewProjectAux.createFolder(location.path, 'cave'),
        ),
      ))!;
      final List<String> dialogStarts = <String>[];

      locator.mpGeneralController.lastAccessedDirectory = location.path;

      await tester.runAsync(
        () => MPDialogAux.newProject(
          context,
          openDialog: (BuildContext _, String initialLocation) async {
            dialogStarts.add(initialLocation);

            return configPath;
          },
        ),
      );

      expect(dialogStarts.map(p.canonicalize), <String>[
        p.canonicalize(location.path),
      ]);
      expect(
        locator.thProjectController.rootConfigPath,
        THProjectPathResolver.canonicalize(configPath),
      );
      expect(locator.thProjectController.projectErrors, isEmpty);
      expect(
        p.canonicalize(locator.mpGeneralController.lastAccessedDirectory),
        p.canonicalize(location.path),
      );
    });

    testWidgets('cancelling opens nothing', (WidgetTester tester) async {
      final BuildContext context = await pumpAndGetContext(tester);

      await tester.runAsync(
        () => MPDialogAux.newProject(
          context,
          openDialog: (BuildContext _, String _) async => null,
        ),
      );

      expect(locator.thProjectController.rootConfigPath, isEmpty);
    });
  });

  testWidgets('the New project button opens the New project dialog', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: const Scaffold(body: THProjectTreeWidget()),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('THProjectTreeNewProjectButton')),
    );
    // The dialog opens only after the real file I/O that checks its initial
    // location, which can take more than one event-loop turn on slow CI
    // runners (macOS): wait for it instead of assuming it's done.
    for (int attempt = 0; attempt < 50; attempt++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pumpAndSettle();

      if (find.byType(MPNewProjectDialogWidget).evaluate().isNotEmpty) {
        break;
      }
    }

    expect(find.byType(MPNewProjectDialogWidget), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey<String>('MPNewProjectDialogCancel')),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MPNewProjectDialogWidget), findsNothing);
    expect(locator.thProjectController.rootConfigPath, isEmpty);
  });

  testWidgets('the New project button uses the injected action', (
    WidgetTester tester,
  ) async {
    int calls = 0;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(
          body: THProjectTreeWidget(
            newProject: (BuildContext _) async {
              calls++;
            },
          ),
        ),
      ),
    );

    await tester.tap(
      find.byKey(const ValueKey<String>('THProjectTreeNewProjectButton')),
    );
    await tester.pump();

    expect(calls, 1);
  });
}
