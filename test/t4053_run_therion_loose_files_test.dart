// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/elements/th_project/th_data_file_node.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_therion_run_dialog_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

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
    '  input cave.th2\n'
    'endsurvey\n';

const ValueKey<String> _runButtonKey = ValueKey<String>(
  'TH2FileTabsPageRunTherionButton',
);

/// Open loose files plan (`docs/plans/2026-12-09-open-loose-th-th2-files.md`,
/// decisions 7 and 8, §5): _Run Therion_ is disabled while the active tab is
/// a loose file, and the command line opens `.th` files as projects.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();
  final MPGeneralController general = locator.mpGeneralController;
  final THProjectController projectController = locator.thProjectController;

  late int rerunCount;
  late List<String> messages;

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    await locator.mpRecentProjectsController.loaded;
    locator.mpRecentProjectsController.clear();
    locator.mpSettingsController.setTherionAvailableForTesting(true);
    rerunCount = 0;
    messages = <String>[];
    MPDialogAux.showMessage = messages.add;
  });

  tearDown(() {
    MPDialogAux.showMessage = MPDialogAux.showSnackBar;
    locator.mpSettingsController.setTherionAvailableForTesting(false);
    projectController.closeProject();
    locator.mpRecentProjectsController.clear();
    general.reset();
  });

  String write(Directory directory, String name, String contents) {
    final String path = p.join(directory.path, name);

    File(path).writeAsStringSync(contents);

    return THProjectPathResolver.canonicalize(p.absolute(path));
  }

  /// Loads [path] into a registered controller and opens its tab, so the
  /// tab body doesn't load it inside the widget test's fake time.
  Future<void> openLoadedTab(String path) async {
    final TH2FileEditController controller = general.getTH2FileEditController(
      filename: path,
    );

    await controller.load();
    general.addFileTab(path);
  }

  Widget buildTabsPage({
    List<String> th2FilePaths = const <String>[],
    List<String> positionalFilePaths = const <String>[],
  }) {
    return MaterialApp(
      navigatorKey: locator.mpGeneralController.mainWindow.navigatorKey,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('en'),
      home: TH2FileTabsPage(
        th2FilePaths: th2FilePaths,
        positionalFilePaths: positionalFilePaths,
        rerunTherionForOpenProject: (BuildContext context) async {
          rerunCount++;
        },
      ),
    );
  }

  IconButton runButton(WidgetTester tester) =>
      tester.widget<IconButton>(find.byKey(_runButtonKey));

  testWidgets('the button follows the active tab: project file, loose .th2', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String config = write(
      directory,
      'thconfig',
      'encoding UTF-8\nsource cave.th\n',
    );
    final String projectTH2 = write(directory, 'cave.th2', _th2);
    final String loose = write(
      TH2TextModeTestAux.tempDirectory(),
      'loose.th2',
      _th2,
    );

    write(directory, 'cave.th', _th);

    await tester.runAsync(() async {
      await projectController.openProject(
        config,
        rootShape: THProjectShape.config,
      );
      await openLoadedTab(projectTH2);
      await openLoadedTab(loose);
    });

    await tester.pumpWidget(buildTabsPage());
    await tester.pump();

    expect(general.isActiveTabLooseFile(general.mainWindow), isTrue);
    expect(runButton(tester).onPressed, isNull);
    expect(
      runButton(tester).tooltip,
      locator.appLocalizations.mapiahRunTherionLooseFileTooltip,
    );

    /// The page's `T` and the canvas's own `T` shortcut both stay idle:
    /// no rerun and no Therion run dialog. (Other dialogs, such as the
    /// update check's, may show: the test's HTTP requests all fail.)
    await tester.sendKeyEvent(LogicalKeyboardKey.keyT);
    await tester.pump();

    expect(rerunCount, 0);
    expect(find.byType(MPRunTherionDialogWidget), findsNothing);

    general.addFileTab(projectTH2);
    await tester.pump();

    expect(runButton(tester).onPressed, isNotNull);
    expect(
      runButton(tester).tooltip,
      MPShortcut.runTherion.tooltip(
        locator.appLocalizations.mapiahRunTherionButtonTooltip,
      ),
    );

    /// Called directly: the update check's failure dialog may cover it.
    runButton(tester).onPressed!();
    await tester.pump();

    expect(rerunCount, 1);
  });

  testWidgets('the button is disabled for the files of a .th project', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String th = write(directory, 'cave.th', _th);
    final String th2 = write(directory, 'cave.th2', _th2);

    await tester.runAsync(() async {
      await projectController.openProject(th, rootShape: THProjectShape.data);
      await openLoadedTab(th2);
    });

    await tester.pumpWidget(buildTabsPage());
    await tester.pump();

    expect(runButton(tester).onPressed, isNull);
  });

  testWidgets('the compact menu entry is disabled for a loose .th2', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(400, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String config = write(
      directory,
      'thconfig',
      'encoding UTF-8\nsource cave.th\n',
    );
    final String loose = write(
      TH2TextModeTestAux.tempDirectory(),
      'loose.th2',
      _th2,
    );

    write(directory, 'cave.th', _th);
    write(directory, 'cave.th2', _th2);

    await tester.runAsync(() async {
      await projectController.openProject(
        config,
        rootShape: THProjectShape.config,
      );
      await openLoadedTab(loose);
    });

    await tester.pumpWidget(buildTabsPage());
    await tester.pump();
    await tester.tap(
      find.byKey(const ValueKey<String>('TH2FileTabsPageMoreActionsButton')),
    );
    await tester.pumpAndSettle();

    final Finder runItem = find.ancestor(
      of: find.text(
        MPShortcut.runTherion.tooltip(
          locator.appLocalizations.mapiahRunTherionButtonTooltip,
        ),
      ),
      matching: find.byWidgetPredicate(
        (Widget widget) => widget is PopupMenuItem,
      ),
    );

    expect((tester.widget(runItem) as PopupMenuItem).enabled, isFalse);
  });

  testWidgets('--th2 with a .th opens it as a project, not as a tab', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String th = write(directory, 'cave.th', _th);

    write(directory, 'cave.th2', _th2);

    await tester.pumpWidget(buildTabsPage(th2FilePaths: <String>[th]));

    /// The startup actions run after the first frame and read files.
    for (
      int i = 0;
      (i < 50) && (projectController.projectRootNode == null);
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }

    expect(projectController.rootConfigPath, th);
    expect(projectController.projectRootNode, isA<THDataFileNode>());
    expect(general.mainWindow.openFileOrder, isEmpty);
  });

  /// Waits for the startup actions, which run after the first frame and
  /// read files, to open a project.
  Future<void> waitForProject(WidgetTester tester) async {
    for (
      int i = 0;
      (i < 50) && (projectController.projectRootNode == null);
      i++
    ) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 20));
    }
  }

  /// File associations plan (`docs/plans/2026-12-13-file-associations.md`,
  /// decision 10): a file manager passes the file without a flag, and a
  /// double-clicked `.th` opens without the "needs a configuration file"
  /// message.
  testWidgets('a positional .th opens as a project, without a message', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String th = write(directory, 'cave.th', _th);

    write(directory, 'cave.th2', _th2);

    await tester.pumpWidget(buildTabsPage(positionalFilePaths: <String>[th]));
    await waitForProject(tester);

    expect(projectController.rootConfigPath, th);
    expect(projectController.projectRootNode, isA<THDataFileNode>());
    expect(messages, isEmpty);
  });

  /// Decision 11: a double-clicked `thconfig` opens the project without
  /// running Therion.
  testWidgets('a positional thconfig opens the project, without a run', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String config = write(
      directory,
      'cave.thconfig',
      'encoding UTF-8\nsource cave.th\n',
    );

    write(directory, 'cave.th', _th);
    write(directory, 'cave.th2', _th2);

    await tester.pumpWidget(
      buildTabsPage(positionalFilePaths: <String>[config]),
    );
    await waitForProject(tester);
    await tester.pump();

    expect(projectController.rootConfigPath, config);
    expect(find.byType(MPRunTherionDialogWidget), findsNothing);
    expect(messages, isEmpty);
  });

  /// Decisions 8, 10 and 11: files macOS sends while Mapiah runs open the
  /// same way, without a run or a message.
  testWidgets('files sent while Mapiah runs open without a run', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String config = write(
      directory,
      'cave.thconfig',
      'encoding UTF-8\nsource cave.th\n',
    );

    write(directory, 'cave.th', _th);
    write(directory, 'cave.th2', _th2);

    await tester.pumpWidget(buildTabsPage());
    await tester.pump();

    await tester.runAsync(() => MPDialogAux.openSystemFiles(<String>[config]));
    await tester.pump();

    expect(projectController.rootConfigPath, config);
    expect(find.byType(MPRunTherionDialogWidget), findsNothing);
    expect(messages, isEmpty);
  });

  /// Opens the project `cave.thconfig`, which reads `cave.th`, and returns
  /// both paths.
  Future<({String config, String th})> openCaveProject(
    WidgetTester tester,
  ) async {
    final Directory directory = TH2TextModeTestAux.tempDirectory();
    final String config = write(
      directory,
      'cave.thconfig',
      'encoding UTF-8\nsource cave.th\n',
    );
    final String th = write(directory, 'cave.th', _th);

    write(directory, 'cave.th2', _th2);

    await tester.runAsync(
      () => projectController.openProject(
        config,
        rootShape: THProjectShape.config,
      ),
    );

    return (config: config, th: th);
  }

  /// File associations plan, decision 12: a `.th` of the open project sent
  /// while Mapiah runs opens in a text tab, as from the project tree; it
  /// doesn't replace the project.
  testWidgets('a sent .th of the open project opens in a text tab', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final ({String config, String th}) project = await openCaveProject(tester);

    await tester.pumpWidget(buildTabsPage());
    await tester.pump();

    final int epoch = projectController.projectEpoch;

    await tester.runAsync(
      () => MPDialogAux.openSystemFiles(<String>[project.th]),
    );
    await tester.pump();

    expect(projectController.rootConfigPath, project.config);
    expect(projectController.projectEpoch, epoch);
    expect(general.mainWindow.openFileOrder, <String>[project.th]);
    expect(general.mainWindow.activeFilename, project.th);
  });

  /// Decision 12: the open project's own root, sent again, leaves the
  /// project as it is: it isn't closed and opened again.
  testWidgets('the sent root of the open project leaves it open', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final ({String config, String th}) project = await openCaveProject(tester);

    await tester.pumpWidget(buildTabsPage());
    await tester.pump();

    final int epoch = projectController.projectEpoch;

    await tester.runAsync(
      () => MPDialogAux.openSystemFiles(<String>[project.config]),
    );
    await tester.pump();

    expect(projectController.rootConfigPath, project.config);
    expect(projectController.projectEpoch, epoch);
    expect(general.mainWindow.openFileOrder, isEmpty);
  });
}
