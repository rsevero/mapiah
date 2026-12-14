// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_command_line_aux.dart';
import 'package:mapiah/src/auxiliary/mp_dialog_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_new_instance_aux.dart';
import 'package:mapiah/src/auxiliary/mp_open_file_aux.dart';
import 'package:mapiah/src/auxiliary/mp_system_open_files_aux.dart';
import 'package:mapiah/src/controllers/mp_general_controller.dart';
import 'package:mapiah/src/controllers/th_project_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_parser.dart';
import 'package:mapiah/src/mp_file_read_write/th_project_path_resolver.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/widgets/mp_open_another_project_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_element_tree_test_aux.dart';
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

/// File associations plan (`docs/plans/2026-12-13-file-associations.md`),
/// phase 2, step 1: the Dart side of handing files to the running Mapiah.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  group('MPCommandLineAux.parse (decision 14)', () {
    test('reads every flag', () {
      final MPCommandLine commandLine = MPCommandLineAux.parse(<String>[
        '--new_instance',
        '--thconfig',
        '/a/cave.thconfig',
        '--therion_run_parameters',
        '-d',
        'a.th2',
      ]);

      expect(commandLine.isNewInstance, isTrue);
      expect(commandLine.thConfigFile, '/a/cave.thconfig');
      expect(commandLine.therionRunParameters, '-d');
      expect(commandLine.positionalFiles, <String>['a.th2']);
      expect(commandLine.th2Files, isEmpty);
    });

    test('positional files are ignored when --th2 is given', () {
      final MPCommandLine commandLine = MPCommandLineAux.parse(<String>[
        'a.th2',
        '--th2',
        'b.th2',
        '--th2',
        'c.th2',
      ]);

      expect(commandLine.positionalFiles, isEmpty);
      expect(commandLine.th2Files, <String>['b.th2', 'c.th2']);
    });

    test('the IDE bridge endpoint is not taken for a file', () {
      final MPCommandLine twoTokens = MPCommandLineAux.parse(<String>[
        '--ide_bridge',
        '127.0.0.1:41234',
        'a.th2',
      ]);
      final MPCommandLine oneToken = MPCommandLineAux.parse(<String>[
        '--ide_bridge=127.0.0.1:41234',
        'a.th2',
      ]);

      expect(twoTokens.positionalFiles, <String>['a.th2']);
      expect(oneToken.positionalFiles, <String>['a.th2']);
    });

    test('without a working directory, relative paths stay as given', () {
      expect(
        MPCommandLineAux.parse(<String>['../a.th2']).positionalFiles,
        <String>['../a.th2'],
      );
    });

    test('relative paths are taken from the sender\'s working directory', () {
      final String cwd = p.join(p.separator, 'home', 'user', 'caves');
      final String absolute = p.join(p.separator, 'other', 'b.th2');
      final MPCommandLine commandLine = MPCommandLineAux.parse(<String>[
        '../a.th2',
        absolute,
        '--thconfig',
        'cave.thconfig',
      ], cwd: cwd);

      expect(commandLine.positionalFiles, <String>[
        p.join(p.separator, 'home', 'user', 'a.th2'),
        absolute,
      ]);
      expect(commandLine.thConfigFile, p.join(cwd, 'cave.thconfig'));
    });

    test('a flag without its value is an error', () {
      for (final String flag in <String>[
        '--th2',
        '--thconfig',
        '--therion_run_parameters',
      ]) {
        expect(
          () => MPCommandLineAux.parse(<String>[flag]),
          throwsA(isA<MPCommandLineException>()),
          reason: flag,
        );
      }
    });

    test('--thconfig twice is an error', () {
      expect(
        () => MPCommandLineAux.parse(<String>[
          '--thconfig',
          'a',
          '--thconfig',
          'b',
        ]),
        throwsA(isA<MPCommandLineException>()),
      );
    });
  });

  group('MPOpenFileAux.actionFor (section 6.2)', () {
    // Canonical, as the paths actionFor compares them with: on Windows
    // that turns the '/' separators into '\\'.
    final String root = THProjectPathResolver.canonicalize(
      '/caves/cave.thconfig',
    );
    final Set<String> projectFiles = <String>{
      root,
      THProjectPathResolver.canonicalize('/caves/cave.th'),
    };

    MPOpenFileAction actionFor(String path, {String? rootConfigPath}) =>
        MPOpenFileAux.actionFor(
          THProjectPathResolver.canonicalize(path),
          rootConfigPath: rootConfigPath ?? root,
          isProjectFile: projectFiles.contains,
        );

    test('a .th2 always opens in a tab', () {
      expect(actionFor('/caves/cave.th2'), MPOpenFileAction.th2Tab);
      expect(actionFor('/other/a.th2'), MPOpenFileAction.th2Tab);
      expect(
        actionFor('/other/a.th2', rootConfigPath: ''),
        MPOpenFileAction.th2Tab,
      );
    });

    test('without a project, any other file opens as the project', () {
      expect(
        actionFor('/other/b.th', rootConfigPath: ''),
        MPOpenFileAction.openProject,
      );
      expect(
        actionFor('/other/thconfig', rootConfigPath: ''),
        MPOpenFileAction.openProject,
      );
    });

    test('the open project\'s root and files are opened in place', () {
      expect(actionFor(root), MPOpenFileAction.projectRoot);
      expect(
        actionFor('/caves/sub/../cave.thconfig'),
        MPOpenFileAction.projectRoot,
      );
      expect(actionFor('/caves/cave.th'), MPOpenFileAction.projectFileTab);
      expect(actionFor('/caves/./cave.th'), MPOpenFileAction.projectFileTab);
    });

    test('a file outside the open project is asked about', () {
      expect(actionFor('/other/b.th'), MPOpenFileAction.askOtherProject);
      expect(
        actionFor('/other/cave.thconfig'),
        MPOpenFileAction.askOtherProject,
      );
    });
  });

  group('MPNewInstanceAux.commandFor (decision 16)', () {
    MPNewInstanceCommand? commandFor(
      String operatingSystem, {
      bool isFlatpak = false,
      bool isAppImage = false,
      Map<String, String> environment = const <String, String>{},
    }) => MPNewInstanceAux.commandFor(
      <String>['/caves/cave.thconfig'],
      operatingSystem: operatingSystem,
      isFlatpak: isFlatpak,
      isAppImage: isAppImage,
      environment: environment,
      resolvedExecutable: '/opt/mapiah/mapiah',
    );

    const List<String> mapiahArguments = <String>[
      '--new_instance',
      '/caves/cave.thconfig',
    ];

    test('native Linux and Windows start their own executable', () {
      for (final String operatingSystem in <String>['linux', 'windows']) {
        final MPNewInstanceCommand command = commandFor(operatingSystem)!;

        expect(command.executable, '/opt/mapiah/mapiah');
        expect(command.arguments, mapiahArguments);
      }
    });

    test('the AppImage starts its .AppImage file', () {
      final MPNewInstanceCommand command = commandFor(
        'linux',
        isAppImage: true,
        environment: <String, String>{'APPIMAGE': '/home/u/Mapiah.AppImage'},
      )!;

      expect(command.executable, '/home/u/Mapiah.AppImage');
      expect(command.arguments, mapiahArguments);
      expect(commandFor('linux', isAppImage: true), isNull);
    });

    test('the Flatpak starts a new sandbox through flatpak-spawn', () {
      final MPNewInstanceCommand command = commandFor(
        'linux',
        isFlatpak: true,
      )!;

      expect(command.executable, 'flatpak-spawn');
      expect(command.arguments, <String>[
        '/app/bin/mapiah',
        ...mapiahArguments,
      ]);
    });

    test('macOS starts none', () {
      expect(commandFor('macos'), isNull);
    });
  });

  group('MPSystemOpenFilesAux command lines (decision 13)', () {
    const MethodChannel channel = MPSystemOpenFilesAux.channel;
    final bool Function() originalIsSupported =
        MPSystemOpenFilesAux.isSupported;

    tearDown(() {
      MPSystemOpenFilesAux.isSupported = originalIsSupported;
      MPSystemOpenFilesAux.stopListening();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    test('takes the command lines sent before Dart asked', () async {
      MPSystemOpenFilesAux.isSupported = () => true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            expect(
              call.method,
              MPSystemOpenFilesAux.takePendingCommandLinesMethod,
            );

            return <Object?>[
              <String, Object?>{
                'cwd': '/home/u',
                'arguments': <String>['a.th2'],
              },
              'not a command line',
            ];
          });

      final List<MPReceivedCommandLine> commandLines =
          await MPSystemOpenFilesAux.takePendingCommandLines();

      expect(commandLines, hasLength(1));
      expect(commandLines.single.cwd, '/home/u');
      expect(commandLines.single.arguments, <String>['a.th2']);
    });

    test('a platform without command lines gives none', () async {
      MPSystemOpenFilesAux.isSupported = () => true;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (MethodCall call) async {
            throw MissingPluginException();
          });

      expect(await MPSystemOpenFilesAux.takePendingCommandLines(), isEmpty);
    });

    test('passes on the command lines sent while Mapiah runs', () async {
      final List<MPReceivedCommandLine> received = <MPReceivedCommandLine>[];

      MPSystemOpenFilesAux.isSupported = () => true;
      MPSystemOpenFilesAux.listen(
        (List<String> paths) async {},
        onOpenCommandLine: (MPReceivedCommandLine commandLine) async {
          received.add(commandLine);
        },
      );

      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
            MPSystemOpenFilesAux.channelName,
            const StandardMethodCodec().encodeMethodCall(
              const MethodCall(
                MPSystemOpenFilesAux.openCommandLineMethod,
                <String, Object?>{
                  'cwd': '/home/u',
                  'arguments': <String>['--th2', 'a.th2'],
                },
              ),
            ),
            (ByteData? _) {},
          );

      expect(received, hasLength(1));
      expect(received.single.arguments, <String>['--th2', 'a.th2']);
    });
  });

  group('received files and command lines (section 6.2)', () {
    final MPLocator locator = MPLocator();
    final MPGeneralController general = locator.mpGeneralController;
    final THProjectController projectController = locator.thProjectController;

    late List<String> messages;
    late List<MPNewInstanceCommand> startedCommands;
    late MPOpenAnotherProjectDecision? decision;
    late List<String> askedAbout;

    setUp(() async {
      await TH2TextModeTestAux.setUp();
      await locator.mpRecentProjectsController.loaded;
      locator.mpRecentProjectsController.clear();
      locator.mpSettingsController.setTherionAvailableForTesting(true);
      messages = <String>[];
      startedCommands = <MPNewInstanceCommand>[];
      askedAbout = <String>[];
      decision = null;
      MPDialogAux.showMessage = messages.add;
      MPNewInstanceAux.starter = (MPNewInstanceCommand command) async {
        startedCommands.add(command);
      };
    });

    tearDown(() {
      MPDialogAux.showMessage = MPDialogAux.showSnackBar;
      MPDialogAux.askOpenAnotherProject = MPOpenAnotherProjectDialog.show;
      MPNewInstanceAux.starter = MPNewInstanceAux.defaultStarter;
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

    /// A project, `cave.thconfig`, reading `cave.th`, in a folder of its
    /// own.
    ({String config, String th, String th2}) writeProject() {
      final Directory directory = TH2TextModeTestAux.tempDirectory();
      final String config = write(
        directory,
        'cave.thconfig',
        'encoding UTF-8\nsource cave.th\n',
      );
      final String th = write(directory, 'cave.th', _th);
      final String th2 = write(directory, 'cave.th2', _th2);

      return (config: config, th: th, th2: th2);
    }

    /// Answers the question with [decision] and records which project it
    /// was about, instead of showing the dialog.
    void answerQuestionWith(MPOpenAnotherProjectDecision answer) {
      decision = answer;
      MPDialogAux.askOpenAnotherProject =
          (
            BuildContext context, {
            required String openProjectName,
            required String newProjectName,
            required bool offerNewWindow,
          }) async {
            askedAbout.add(newProjectName);

            return decision!;
          };
    }

    Widget buildTabsPage() {
      return MaterialApp(
        navigatorKey: locator.mpGeneralController.mainWindow.navigatorKey,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: TH2FileTabsPage(
          rerunTherionForOpenProject: (BuildContext context) async {},
        ),
      );
    }

    Future<void> openProject(WidgetTester tester, String config) async {
      await tester.runAsync(
        () => projectController.openProject(
          config,
          rootShape: THProjectShape.config,
        ),
      );
    }

    testWidgets('without a project, a received file opens as the project', (
      WidgetTester tester,
    ) async {
      final ({String config, String th, String th2}) project = writeProject();

      await tester.pumpWidget(buildTabsPage());
      await tester.pump();
      await tester.runAsync(
        () => MPDialogAux.openReceivedCommandLine(
          MPReceivedCommandLine(
            cwd: p.dirname(project.config),
            arguments: <String>[p.basename(project.config)],
          ),
        ),
      );
      await tester.pump();

      expect(projectController.rootConfigPath, project.config);
      expect(askedAbout, isEmpty);
      expect(messages, isEmpty);
    });

    testWidgets('files of the open project open in place, without asking', (
      WidgetTester tester,
    ) async {
      final ({String config, String th, String th2}) project = writeProject();

      answerQuestionWith(MPOpenAnotherProjectDecision.cancel);
      await openProject(tester, project.config);
      await tester.pumpWidget(buildTabsPage());
      await tester.pump();

      final int epoch = projectController.projectEpoch;

      await tester.runAsync(
        () => MPDialogAux.openSystemFiles(<String>[
          project.config,
          project.th,
          project.th2,
        ]),
      );
      await tester.pump();

      expect(projectController.projectEpoch, epoch);
      expect(askedAbout, isEmpty);
      expect(
        general.mainWindow.openFileOrder,
        unorderedEquals(<String>[project.th, project.th2]),
      );

      // Opening the .th2 file loads it: let the load finish.
      await settleTH2Loads(tester);
    });

    testWidgets('another project: Cancel leaves the open project', (
      WidgetTester tester,
    ) async {
      final ({String config, String th, String th2}) project = writeProject();
      final ({String config, String th, String th2}) other = writeProject();

      answerQuestionWith(MPOpenAnotherProjectDecision.cancel);
      await openProject(tester, project.config);
      await tester.pumpWidget(buildTabsPage());
      await tester.pump();
      await tester.runAsync(
        () => MPDialogAux.openSystemFiles(<String>[other.config]),
      );
      await tester.pump();

      expect(askedAbout, <String>['cave.thconfig']);
      expect(projectController.rootConfigPath, project.config);
      expect(startedCommands, isEmpty);
    });

    testWidgets('another project: Replace opens it', (
      WidgetTester tester,
    ) async {
      final ({String config, String th, String th2}) project = writeProject();
      final ({String config, String th, String th2}) other = writeProject();

      answerQuestionWith(MPOpenAnotherProjectDecision.replace);
      await openProject(tester, project.config);
      await tester.pumpWidget(buildTabsPage());
      await tester.pump();
      await tester.runAsync(
        () => MPDialogAux.openSystemFiles(<String>[other.th]),
      );
      await tester.pump();

      expect(askedAbout, <String>['cave.th']);
      expect(projectController.rootConfigPath, other.th);
    });

    testWidgets('another project: a new window starts a second Mapiah', (
      WidgetTester tester,
    ) async {
      final ({String config, String th, String th2}) project = writeProject();
      final ({String config, String th, String th2}) other = writeProject();

      answerQuestionWith(MPOpenAnotherProjectDecision.newWindow);
      await openProject(tester, project.config);
      await tester.pumpWidget(buildTabsPage());
      await tester.pump();
      await tester.runAsync(
        () => MPDialogAux.openReceivedCommandLine(
          MPReceivedCommandLine(
            cwd: p.dirname(other.config),
            arguments: <String>['--thconfig', other.config],
          ),
        ),
      );
      await tester.pump();

      expect(projectController.rootConfigPath, project.config);

      if (MPNewInstanceAux.isSupported) {
        expect(startedCommands, hasLength(1));
        expect(
          startedCommands.single.arguments,
          containsAllInOrder(<String>[
            '--new_instance',
            '--thconfig',
            other.config,
          ]),
        );
      } else {
        expect(startedCommands, isEmpty);
        expect(messages, hasLength(1));
      }
    });

    testWidgets('missing files are named, not opened', (
      WidgetTester tester,
    ) async {
      final String missing = p.join(
        TH2TextModeTestAux.tempDirectory().path,
        'gone.th2',
      );

      await tester.pumpWidget(buildTabsPage());
      await tester.pump();
      await tester.runAsync(
        () => MPDialogAux.openSystemFiles(<String>[missing]),
      );
      await tester.pump();

      expect(general.mainWindow.openFileOrder, isEmpty);
      expect(messages, hasLength(1));
      expect(messages.single, contains('gone.th2'));
    });
  });

  group('MPOpenAnotherProjectDialog (decision 15)', () {
    Future<Future<MPOpenAnotherProjectDecision>> showDialogWith(
      WidgetTester tester, {
      required bool offerNewWindow,
    }) async {
      final GlobalKey<NavigatorState> navigatorKey =
          GlobalKey<NavigatorState>();

      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigatorKey,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const Scaffold(),
        ),
      );

      final Future<MPOpenAnotherProjectDecision> answer =
          MPOpenAnotherProjectDialog.show(
            navigatorKey.currentContext!,
            openProjectName: 'cave.thconfig',
            newProjectName: 'other.thconfig',
            offerNewWindow: offerNewWindow,
          );

      await tester.pumpAndSettle();

      return answer;
    }

    for (final (String key, MPOpenAnotherProjectDecision expected)
        in <(String, MPOpenAnotherProjectDecision)>[
          ('MPOpenAnotherProjectDialogReplace', .replace),
          ('MPOpenAnotherProjectDialogNewWindow', .newWindow),
          ('MPOpenAnotherProjectDialogCancel', .cancel),
        ]) {
      testWidgets('$key answers ${expected.name}', (WidgetTester tester) async {
        final Future<MPOpenAnotherProjectDecision> answer =
            await showDialogWith(tester, offerNewWindow: true);

        expect(find.textContaining('cave.thconfig'), findsOneWidget);
        expect(find.textContaining('other.thconfig'), findsOneWidget);

        await tester.tap(find.byKey(ValueKey<String>(key)));
        await tester.pumpAndSettle();

        expect(await answer, expected);
      });
    }

    testWidgets('Escape cancels', (WidgetTester tester) async {
      final Future<MPOpenAnotherProjectDecision> answer = await showDialogWith(
        tester,
        offerNewWindow: true,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(await answer, MPOpenAnotherProjectDecision.cancel);
    });

    testWidgets('without a new window (macOS) there is no such button', (
      WidgetTester tester,
    ) async {
      final Future<MPOpenAnotherProjectDecision> answer = await showDialogWith(
        tester,
        offerNewWindow: false,
      );

      expect(
        find.byKey(
          const ValueKey<String>('MPOpenAnotherProjectDialogNewWindow'),
        ),
        findsNothing,
      );

      await tester.tap(
        find.byKey(const ValueKey<String>('MPOpenAnotherProjectDialogCancel')),
      );
      await tester.pumpAndSettle();
      unawaited(answer);
    });
  });
}
