// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_command_line_aux.dart';
import 'package:mapiah/src/auxiliary/mp_command_line_output_aux.dart';
import 'package:mapiah/src/auxiliary/mp_win32_console.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_pt.dart';

/// `--help`, `--version` and the options Mapiah doesn't know.
void main() {
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('--help, -h and --version are read, and are no unknown options', () {
    for (final String flag in <String>['--help', '-h']) {
      final MPCommandLine commandLine = MPCommandLineAux.parse(<String>[flag]);

      expect(commandLine.asksForHelp, isTrue, reason: flag);
      expect(commandLine.asksForVersion, isFalse, reason: flag);
      expect(commandLine.unknownOptions, isEmpty, reason: flag);
    }

    final MPCommandLine commandLine = MPCommandLineAux.parse(<String>[
      '--version',
    ]);

    expect(commandLine.asksForVersion, isTrue);
    expect(commandLine.asksForHelp, isFalse);
    expect(commandLine.unknownOptions, isEmpty);
  });

  test('the value of an option asks for nothing', () {
    final MPCommandLine commandLine = MPCommandLineAux.parse(<String>[
      '--therion_run_parameters',
      '--version',
    ]);

    expect(commandLine.asksForVersion, isFalse);
    expect(commandLine.therionRunParameters, '--version');
  });

  test('unknown options are kept apart, and the files still open', () {
    final MPCommandLine commandLine = MPCommandLineAux.parse(<String>[
      '--th3',
      'a.th2',
      '-x',
      '--ide_bridge=127.0.0.1:41234',
      '--new_instance',
    ]);

    expect(commandLine.unknownOptions, <String>['--th3', '-x']);
    expect(commandLine.positionalFiles, <String>['a.th2']);
  });

  test('the options macOS gives the programs are unknown only elsewhere', () {
    const List<String> arguments = <String>['-psn_0_12345', '-NSQuitAlways'];

    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(MPCommandLineAux.parse(arguments).unknownOptions, isEmpty);

    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect(MPCommandLineAux.parse(arguments).unknownOptions, arguments);
  });

  test('the help names every option', () {
    for (final AppLocalizations appLocalizations in <AppLocalizations>[
      AppLocalizationsEn(),
      AppLocalizationsPt(),
    ]) {
      for (final String flag in <String>[
        MPCommandLineAux.th2Flag,
        MPCommandLineAux.thConfigFlag,
        MPCommandLineAux.therionRunParametersFlag,
        MPCommandLineAux.newInstanceFlag,
        mpIDEBridgeOption,
        MPCommandLineAux.shortHelpFlag,
        MPCommandLineAux.helpFlag,
        MPCommandLineAux.versionFlag,
      ]) {
        expect(appLocalizations.commandLineHelp, contains(flag));
      }

      expect(
        appLocalizations.commandLineUnknownOption('--th3'),
        contains('--th3'),
      );
    }
  });

  test('the version tells the builds apart', () {
    expect(
      MPCommandLineOutputAux.versionText('2.0.0', isMultiWindowBuild: false),
      'Mapiah 2.0.0',
    );
    expect(
      MPCommandLineOutputAux.versionText('2.0.0', isMultiWindowBuild: true),
      'Mapiah Multiwindow 2.0.0',
    );
  });

  test('only a Command Prompt with nothing typed counts as empty', () {
    expect(MPWin32Console.isEmptyPrompt(r'C:\caves>'), isTrue);

    for (final String line in <String>[
      '',
      r'C:\caves>del',
      r'C:\caves>del ',
      r'PS C:\caves> ',
      r'PS C:\caves> del cave.th2',
      'some text',
    ]) {
      expect(MPWin32Console.isEmptyPrompt(line), isFalse, reason: line);
    }
  });
}
