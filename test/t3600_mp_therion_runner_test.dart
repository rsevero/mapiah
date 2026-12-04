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
    test('is the configuration file name outside a Flatpak', () {
      expect(
        MPTherionRunner.therionFileArgument(
          thConfigFilePath: '/home/user/cave/thconfig',
          isFlatpak: false,
        ),
        'thconfig',
      );
    });

    test('is the whole configuration file path in a Flatpak', () {
      expect(
        MPTherionRunner.therionFileArgument(
          thConfigFilePath: '/home/user/cave/thconfig',
          isFlatpak: true,
        ),
        '/home/user/cave/thconfig',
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

    test(
      'does not prepend diagnostic debug lines when Therion_DebugLog1 is disabled',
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
      },
    );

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

    test(
      'does not treat warning in a source file path as a warning',
      () async {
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
      },
    );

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
      final String scriptSource = '''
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
