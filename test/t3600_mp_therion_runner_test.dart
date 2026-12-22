// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/main.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/auxiliary/mp_therion_runner.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';

void main() {
  setUpAll(() async {
    await MPLocator().mpSettingsController.initialized;
  });

  // Therion puts the directory of the file it was given in front of every
  // `input` path of it, absolute ones too, so the configuration file is
  // passed by name, from its directory, as `therion thconfig` is run there.
  group('Therion file argument', () {
    // In a Flatpak too: flatpak-spawn --directory runs Therion on the host
    // in the configuration file's directory.
    test('is the configuration file name', () {
      expect(
        MPTherionRunner.therionFileArgument(
          thConfigFilePath: '/home/user/cave/thconfig',
        ),
        'thconfig',
      );
    });
  });

  group('Dart command resolver', () {
    test('uses resolved executable when it already points to dart', () {
      final String resolvedExecutablePath = r'C:\tools\dart-sdk\bin\dart.exe';

      final String command = _resolveDartCommandForPlatform(
        resolvedExecutablePath: resolvedExecutablePath,
        isWindows: true,
        flutterRootPath: null,
        fileExists: (String _) {
          return false;
        },
      );

      expect(command, resolvedExecutablePath);
    });

    test('falls back to FLUTTER_ROOT dart executable when available', () {
      final String flutterRootPath = r'D:\flutter';
      final String expectedWindowsDartPath =
          r'D:\flutter\bin\cache\dart-sdk\bin\dart.exe';

      final String command = _resolveDartCommandForPlatform(
        resolvedExecutablePath: r'C:\Windows\System32\cmd.exe',
        isWindows: true,
        flutterRootPath: flutterRootPath,
        fileExists: (String path) {
          return path == expectedWindowsDartPath;
        },
      );

      expect(command, expectedWindowsDartPath);
    });
  });

  group('MPTherionRunner monitoring', () {
    setUp(() {
      mpLocator.mpSettingsController.setString(
        MPSettingID.Therion_ExecutablePath,
        _dartCommandForPlatform(),
      );
      mpLocator.mpSettingsController.setBool(
        MPSettingID.Therion_DebugLog1,
        false,
      );
    });

    test('does not prepend diagnostic debug lines when Therion_DebugLog1 is disabled', () async {
      final String scriptSource = '''
void main(List<String> arguments) {
  print('line one');
}
''';

      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_runner_test_',
      );

      try {
        final String scriptPath = await _createScriptFile(
          directory: tempDirectory,
          filename: 'runner_debug_log_disabled.dart',
          source: scriptSource,
        );

        final MPTherionRunner runner = MPTherionRunner(
          thConfigFilePath: scriptPath,
        );

        try {
          await runner.start();

          final List<String> outputLines = runner.outputLinesNotifier.value;

          expect(
            outputLines.where(
              (String line) => line.startsWith(mpTherionRunDebugPrefix),
            ),
            isEmpty,
          );
          expect(outputLines, contains('line one'));
        } finally {
          runner.dispose();
        }
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    });

    test(
      'prepends diagnostic debug lines when Therion_DebugLog1 is enabled',
      () async {
        final String scriptSource = '''
void main(List<String> arguments) {
  print('line one');
}
''';

        final Directory tempDirectory = await Directory.systemTemp.createTemp(
          'mapiah_runner_test_',
        );

        try {
          mpLocator.mpSettingsController.setBool(
            MPSettingID.Therion_DebugLog1,
            true,
          );

          final String scriptPath = await _createScriptFile(
            directory: tempDirectory,
            filename: 'runner_debug_log_enabled.dart',
            source: scriptSource,
          );

          final MPTherionRunner runner = MPTherionRunner(
            thConfigFilePath: scriptPath,
          );

          try {
            await runner.start();

            final List<String> outputLines = runner.outputLinesNotifier.value;

            expect(
              outputLines.where(
                (String line) => line.startsWith(mpTherionRunDebugPrefix),
              ),
              isNotEmpty,
            );
            expect(outputLines, contains('line one'));
          } finally {
            runner.dispose();
          }
        } finally {
          await tempDirectory.delete(recursive: true);
        }
      },
    );

    test('escalates status from warning to error and records issues', () async {
      final String scriptSource = '''
void main(List<String> arguments) {
  print('normal line');
  print('WaRnInG: first issue');
  print('ERROR: second issue');
}
''';

      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_runner_test_',
      );

      try {
        final String scriptPath = await _createScriptFile(
          directory: tempDirectory,
          filename: 'runner_warning_error.dart',
          source: scriptSource,
        );

        final MPTherionRunner runner = MPTherionRunner(
          thConfigFilePath: scriptPath,
        );

        try {
          await runner.start();

          final MPTherionRunStatus finalStatus = runner.statusNotifier.value;
          final List<MPTherionIssue> issues = runner.issuesNotifier.value;

          expect(finalStatus, MPTherionRunStatus.error);
          expect(issues.length, 2);
          expect(issues[0].kind, MPTherionIssueKind.warning);
          expect(issues[0].lineIndex, 1);
          expect(issues[1].kind, MPTherionIssueKind.error);
          expect(issues[1].lineIndex, 2);
        } finally {
          runner.dispose();
        }
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('keeps final status as warning when no error exists', () async {
      final String scriptSource = '''
void main(List<String> arguments) {
  print('line one');
  print('warning: only warning issue');
}
''';

      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_runner_test_',
      );

      try {
        final String scriptPath = await _createScriptFile(
          directory: tempDirectory,
          filename: 'runner_warning_only.dart',
          source: scriptSource,
        );

        final MPTherionRunner runner = MPTherionRunner(
          thConfigFilePath: scriptPath,
        );

        try {
          await runner.start();

          final MPTherionRunStatus finalStatus = runner.statusNotifier.value;
          final List<MPTherionIssue> issues = runner.issuesNotifier.value;

          expect(finalStatus, MPTherionRunStatus.warning);
          expect(issues.length, 1);
          expect(issues[0].kind, MPTherionIssueKind.warning);
          expect(issues[0].lineIndex, 1);
        } finally {
          runner.dispose();
        }
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('finishes with ok status when no warning or error exists', () async {
      final String scriptSource = '''
void main(List<String> arguments) {
  print('line one');
  print('line two');
}
''';

      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_runner_test_',
      );

      try {
        final String scriptPath = await _createScriptFile(
          directory: tempDirectory,
          filename: 'runner_ok.dart',
          source: scriptSource,
        );

        final MPTherionRunner runner = MPTherionRunner(
          thConfigFilePath: scriptPath,
        );

        try {
          await runner.start();

          final MPTherionRunStatus finalStatus = runner.statusNotifier.value;
          final List<MPTherionIssue> issues = runner.issuesNotifier.value;

          expect(finalStatus, MPTherionRunStatus.ok);
          expect(issues, isEmpty);
        } finally {
          runner.dispose();
        }
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('does not treat error in a source file path as an error', () async {
      final String scriptSource = r'''
void main(List<String> arguments) {
  print(r'reading source files ... C:\surveys\error\cave.th');
}
''';

      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_runner_test_',
      );

      try {
        final String scriptPath = await _createScriptFile(
          directory: tempDirectory,
          filename: 'runner_error_in_path.dart',
          source: scriptSource,
        );

        final MPTherionRunner runner = MPTherionRunner(
          thConfigFilePath: scriptPath,
        );

        try {
          await runner.start();

          final MPTherionRunStatus finalStatus = runner.statusNotifier.value;
          final List<MPTherionIssue> issues = runner.issuesNotifier.value;

          expect(finalStatus, MPTherionRunStatus.ok);
          expect(issues, isEmpty);
        } finally {
          runner.dispose();
        }
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('does not treat warning in a source file path as a warning', () async {
      final String scriptSource = r'''
void main(List<String> arguments) {
  print(r'reading source files ... C:\surveys\warning\cave.th');
}
''';

      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_runner_test_',
      );

      try {
        final String scriptPath = await _createScriptFile(
          directory: tempDirectory,
          filename: 'runner_warning_in_path.dart',
          source: scriptSource,
        );

        final MPTherionRunner runner = MPTherionRunner(
          thConfigFilePath: scriptPath,
        );

        try {
          await runner.start();

          final MPTherionRunStatus finalStatus = runner.statusNotifier.value;
          final List<MPTherionIssue> issues = runner.issuesNotifier.value;

          expect(finalStatus, MPTherionRunStatus.ok);
          expect(issues, isEmpty);
        } finally {
          runner.dispose();
        }
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('recognizes Therion error marker using double hyphen', () async {
      final String scriptSource = '''
void main(List<String> arguments) {
  print('therion: error -- source file not found');
}
''';

      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_runner_test_',
      );

      try {
        final String scriptPath = await _createScriptFile(
          directory: tempDirectory,
          filename: 'runner_therion_error_marker.dart',
          source: scriptSource,
        );

        final MPTherionRunner runner = MPTherionRunner(
          thConfigFilePath: scriptPath,
        );

        try {
          await runner.start();

          final MPTherionRunStatus finalStatus = runner.statusNotifier.value;
          final List<MPTherionIssue> issues = runner.issuesNotifier.value;

          expect(finalStatus, MPTherionRunStatus.error);
          expect(issues.length, 1);
          expect(issues.single.kind, MPTherionIssueKind.error);
        } finally {
          runner.dispose();
        }
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('recognizes Therion warning marker using double hyphen', () async {
      final String scriptSource = '''
void main(List<String> arguments) {
  print('therion: warning -- source file is deprecated');
}
''';

      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_runner_test_',
      );

      try {
        final String scriptPath = await _createScriptFile(
          directory: tempDirectory,
          filename: 'runner_therion_warning_marker.dart',
          source: scriptSource,
        );

        final MPTherionRunner runner = MPTherionRunner(
          thConfigFilePath: scriptPath,
        );

        try {
          await runner.start();

          final MPTherionRunStatus finalStatus = runner.statusNotifier.value;
          final List<MPTherionIssue> issues = runner.issuesNotifier.value;

          expect(finalStatus, MPTherionRunStatus.warning);
          expect(issues.length, 1);
          expect(issues.single.kind, MPTherionIssueKind.warning);
        } finally {
          runner.dispose();
        }
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('drains warning output emitted right before process exit', () async {
      const int warningCount = 4000;
      final String scriptSource =
          '''
import 'dart:io';

void main(List<String> arguments) {
  for (int index = 0; index < $warningCount; index++) {
    stderr.writeln('warning: late issue \$index');
  }
}
''';

      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_runner_test_',
      );

      try {
        final String scriptPath = await _createScriptFile(
          directory: tempDirectory,
          filename: 'runner_late_warning_burst.dart',
          source: scriptSource,
        );

        final MPTherionRunner runner = MPTherionRunner(
          thConfigFilePath: scriptPath,
        );

        try {
          await runner.start();

          final MPTherionRunStatus finalStatus = runner.statusNotifier.value;
          final List<MPTherionIssue> issues = runner.issuesNotifier.value;
          final List<String> outputLines = runner.outputLinesNotifier.value;

          expect(finalStatus, MPTherionRunStatus.warning);
          expect(issues.length, warningCount);
          expect(outputLines.length, warningCount);
          expect(issues.last.lineIndex, warningCount - 1);
          expect(outputLines.last, 'warning: late issue ${warningCount - 1}');
        } finally {
          runner.dispose();
        }
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    });

    test(
      'finishes with error when Therion waits for ENTER after an error',
      () async {
        final String scriptSource = '''
import 'dart:io';

void main(List<String> arguments) {
  stderr.write('therion: error -- ');
  stderr.writeln('Map is too large for PDF format. Try smaller scale!');
  stdout.write('Press ENTER to exit!');
  stdin.readLineSync();
  exit(1);
}
''';

        final Directory tempDirectory = await Directory.systemTemp.createTemp(
          'mapiah_runner_test_',
        );

        try {
          final String scriptPath = await _createScriptFile(
            directory: tempDirectory,
            filename: 'runner_press_enter_to_exit.dart',
            source: scriptSource,
          );

          final MPTherionRunner runner = MPTherionRunner(
            thConfigFilePath: scriptPath,
          );

          try {
            await runner.start().timeout(const Duration(seconds: 30));

            final MPTherionRunStatus finalStatus = runner.statusNotifier.value;

            expect(finalStatus, MPTherionRunStatus.error);
          } finally {
            runner.dispose();
          }
        } finally {
          await tempDirectory.delete(recursive: true);
        }
      },
    );

    test('parses carriage return as line break without blank lines', () async {
      final String scriptSource = '''
import 'dart:io';

void main(List<String> arguments) {
  stdout.write('line one\\rline two\\rline three\\n');
}
''';

      final Directory tempDirectory = await Directory.systemTemp.createTemp(
        'mapiah_runner_test_',
      );

      try {
        final String scriptPath = await _createScriptFile(
          directory: tempDirectory,
          filename: 'runner_carriage_return_lines.dart',
          source: scriptSource,
        );

        final MPTherionRunner runner = MPTherionRunner(
          thConfigFilePath: scriptPath,
        );

        try {
          await runner.start();

          final List<String> outputLines = runner.outputLinesNotifier.value;

          expect(outputLines, <String>['line one', 'line two', 'line three']);
        } finally {
          runner.dispose();
        }
      } finally {
        await tempDirectory.delete(recursive: true);
      }
    });

    test(
      'overwrites final status to error when process exit code is non-zero',
      () async {
        final String scriptSource = '''
import 'dart:io';

void main(List<String> arguments) {
  print('warning: only warning issue');
  exitCode = 2;
}
''';

        final Directory tempDirectory = await Directory.systemTemp.createTemp(
          'mapiah_runner_test_',
        );

        try {
          final String scriptPath = await _createScriptFile(
            directory: tempDirectory,
            filename: 'runner_non_zero_exit.dart',
            source: scriptSource,
          );

          final MPTherionRunner runner = MPTherionRunner(
            thConfigFilePath: scriptPath,
          );

          try {
            await runner.start();

            final MPTherionRunStatus finalStatus = runner.statusNotifier.value;
            final List<MPTherionIssue> issues = runner.issuesNotifier.value;

            expect(finalStatus, MPTherionRunStatus.error);
            expect(issues.length, 1);
            expect(issues[0].kind, MPTherionIssueKind.warning);
          } finally {
            runner.dispose();
          }
        } finally {
          await tempDirectory.delete(recursive: true);
        }
      },
    );
  });

  // Issue #65: Therion's MetaPost macros report problems as "[Error: …]" or
  // "[Warning: …]", such as area borders that don't intersect, but the map is
  // still produced and Therion itself doesn't count them. Mapiah reports
  // them as warnings.
  group('MPTherionRunner MetaPost messages', () {
    const String metaPostHeader =
        'This is MetaPost, version 2.11 (TeX Live 2025) '
        '(kpathsea version 6.4.1)';
    const String metaPostFooter = 'Transcript written on data.log.';

    test('report errors as warnings', () {
      final MPTherionRunner runner = MPTherionRunner(
        thConfigFilePath: 'thconfig',
      );

      try {
        runner.appendOutputLines(<String>[
          metaPostHeader,
          "[Error: area borders l78-2294--2056 and l81-2266--2204 don't "
              'intersect in scrap',
          ' lowerEntrance@1.WesterlyWinds (file 1-WesterlyWinds.plan.th2 '
              '[80])]',
          "[Error: area borders l104-9140--6044 and l103-9234--5906 don't "
              'intersect in scr',
          'ap upperEntrance@1.WesterlyWinds (file 1-WesterlyWinds.plan.th2 '
              '[478])] [9]',
          '[Warning: strange path in scrap s1@cave]',
          metaPostFooter,
        ]);

        final List<MPTherionIssue> issues = runner.issuesNotifier.value;

        expect(runner.statusNotifier.value, MPTherionRunStatus.warning);
        expect(issues.length, 3);
        expect(
          issues.map((MPTherionIssue issue) => issue.kind),
          everyElement(MPTherionIssueKind.warning),
        );
        expect(issues.map((MPTherionIssue issue) => issue.lineIndex), <int>[
          1,
          3,
          5,
        ]);
      } finally {
        runner.dispose();
      }
    });

    test("keep Therion's own error when MetaPost fails", () {
      final MPTherionRunner runner = MPTherionRunner(
        thConfigFilePath: 'thconfig',
      );

      try {
        runner.appendOutputLines(<String>[
          metaPostHeader,
          "[Error: area borders l78-2294--2056 and l81-2266--2204 don't "
              'intersect in scrap s1@cave (file cave.th2 [80])]',
          '! Missing `)\' has been inserted.',
          metaPostFooter,
          'therion: error -- metapost exit code -- 1',
        ]);

        final List<MPTherionIssue> issues = runner.issuesNotifier.value;

        expect(runner.statusNotifier.value, MPTherionRunStatus.error);
        expect(issues.length, 2);
        expect(issues[0].kind, MPTherionIssueKind.warning);
        expect(issues[1].kind, MPTherionIssueKind.error);
        expect(issues[1].lineIndex, 4);
      } finally {
        runner.dispose();
      }
    });

    test('keep an error marker inside MetaPost output when it is '
        "Therion's own", () {
      final MPTherionRunner runner = MPTherionRunner(
        thConfigFilePath: 'thconfig',
      );

      try {
        runner.appendOutputLines(<String>[
          metaPostHeader,
          'therion: error -- cave.th2 [line 12] -- unknown command',
        ]);

        final List<MPTherionIssue> issues = runner.issuesNotifier.value;

        expect(runner.statusNotifier.value, MPTherionRunStatus.error);
        expect(issues.length, 1);
        expect(issues[0].kind, MPTherionIssueKind.error);
      } finally {
        runner.dispose();
      }
    });

    test('stop being warnings once MetaPost output ends', () {
      final MPTherionRunner runner = MPTherionRunner(
        thConfigFilePath: 'thconfig',
      );

      try {
        runner.appendOutputLines(<String>[
          metaPostHeader,
          metaPostFooter,
          'error: something went wrong',
        ]);

        final List<MPTherionIssue> issues = runner.issuesNotifier.value;

        expect(runner.statusNotifier.value, MPTherionRunStatus.error);
        expect(issues.length, 1);
        expect(issues[0].kind, MPTherionIssueKind.error);
      } finally {
        runner.dispose();
      }
    });
  });
}

Future<String> _createScriptFile({
  required Directory directory,
  required String filename,
  required String source,
}) async {
  final String scriptPath = '${directory.path}/$filename';
  final File scriptFile = File(scriptPath);

  await scriptFile.writeAsString(source);

  return scriptPath;
}

String _dartCommandForPlatform() {
  final String? flutterRootPath = Platform.environment['FLUTTER_ROOT'];

  return _resolveDartCommandForPlatform(
    resolvedExecutablePath: Platform.resolvedExecutable,
    isWindows: Platform.isWindows,
    flutterRootPath: flutterRootPath,
    fileExists: (String path) {
      final File file = File(path);

      return file.existsSync();
    },
  );
}

String _resolveDartCommandForPlatform({
  required String resolvedExecutablePath,
  required bool isWindows,
  required String? flutterRootPath,
  required bool Function(String path) fileExists,
}) {
  final String normalizedResolvedExecutablePath = resolvedExecutablePath
      .toLowerCase();
  final bool resolvedExecutableIsDart =
      normalizedResolvedExecutablePath.endsWith('dart.exe') ||
      normalizedResolvedExecutablePath.endsWith('/dart');

  if (resolvedExecutableIsDart) {
    return resolvedExecutablePath;
  }

  final bool hasFlutterRootPath =
      flutterRootPath != null && flutterRootPath.isNotEmpty;

  if (hasFlutterRootPath) {
    final String flutterDartExecutablePath = isWindows
        ? '$flutterRootPath\\bin\\cache\\dart-sdk\\bin\\dart.exe'
        : '$flutterRootPath/bin/cache/dart-sdk/bin/dart';
    final bool flutterDartExecutableExists = fileExists(
      flutterDartExecutablePath,
    );

    if (flutterDartExecutableExists) {
      return flutterDartExecutablePath;
    }
  }

  return 'dart';
}
