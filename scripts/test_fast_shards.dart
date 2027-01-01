// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// Helper of scripts/test_fast.sh.
///
/// `dart scripts/test_fast_shards.dart generate SHARDS DURATIONS` writes
/// `test/all_tests_shard_N.dart` and prints their paths, one per line. The
/// test files are spread so the shards take about the same time: the slowest
/// first, each into the shard with the least work so far, using the durations
/// of earlier runs stored in the DURATIONS file. A file without one, such as a
/// new test file, counts as an average one.
///
/// `dart scripts/test_fast_shards.dart record REPORT DURATIONS` reads the
/// report of `flutter test --file-reporter json:REPORT` and stores how long
/// each test file took in the DURATIONS file, for the next generate.
///
/// The DURATIONS file may be shared by several checkouts (see
/// scripts/test_fast.sh), so it is replaced in one step, by renaming a
/// complete new file over it: a run never reads a half-written one. Two runs
/// that record at the same time may lose one of their updates, which only
/// costs a less balanced next run.
library;

import 'dart:convert';
import 'dart:io';

const String _testDirectory = 'test';
const String _shardPrefix = 'all_tests_shard_';

/// Assumed for every file when no earlier run has a duration for any.
const int _defaultDurationMs = 1000;

void main(List<String> arguments) {
  if ((arguments.length == 3) && (arguments[0] == 'generate')) {
    final int? shards = int.tryParse(arguments[1]);

    if ((shards == null) || (shards < 1)) {
      _usage();
    }

    _generate(shards, arguments[2]);
  } else if ((arguments.length == 3) && (arguments[0] == 'record')) {
    _record(arguments[1], arguments[2]);
  } else if ((arguments.length == 2) && (arguments[0] == 'failed')) {
    _printFailed(arguments[1]);
  } else {
    _usage();
  }
}

Never _usage() {
  stderr.writeln(
    'Usage: dart scripts/test_fast_shards.dart generate <shards> <durations>\n'
    '       dart scripts/test_fast_shards.dart record <json report> <durations>\n'
    '       dart scripts/test_fast_shards.dart failed <json report>',
  );
  exit(64);
}

Map<String, int> _readDurations(String durationsPath) {
  final File file = File(durationsPath);

  if (!file.existsSync()) {
    return <String, int>{};
  }

  try {
    final Map<String, dynamic> json =
        jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;

    return json.map(
      (String name, dynamic value) => MapEntry<String, int>(name, value as int),
    );
  } on FormatException {
    return <String, int>{};
  } on TypeError {
    return <String, int>{};
  }
}

void _generate(int shards, String durationsPath) {
  final Directory testDirectory = Directory(_testDirectory);

  for (final FileSystemEntity entity in testDirectory.listSync()) {
    final String name = entity.uri.pathSegments.last;

    if (name.startsWith(_shardPrefix) && name.endsWith('.dart')) {
      entity.deleteSync();
    }
  }

  final List<String> testFiles =
      testDirectory
          .listSync()
          .whereType<File>()
          .map((File file) => file.uri.pathSegments.last)
          .where((String name) => name.endsWith('_test.dart'))
          .map((String name) => name.substring(0, name.length - 5))
          .toList()
        ..sort();

  final Map<String, int> durations = _readDurations(durationsPath);
  final Iterable<int> known = testFiles
      .where(durations.containsKey)
      .map((String name) => durations[name]!);

  // A file no earlier run timed, such as a new one, counts as an average one.
  final int unknownDurationMs = known.isEmpty
      ? _defaultDurationMs
      : (known.reduce((int a, int b) => a + b) ~/ known.length);

  int durationOf(String name) => durations[name] ?? unknownDurationMs;

  final List<String> slowestFirst = testFiles.toList()
    ..sort((String a, String b) {
      final int byDuration = durationOf(b).compareTo(durationOf(a));

      return (byDuration != 0) ? byDuration : a.compareTo(b);
    });

  final List<List<String>> shardFiles = List<List<String>>.generate(
    shards,
    (_) => <String>[],
  );
  final List<int> shardLoads = List<int>.filled(shards, 0);

  for (final String name in slowestFirst) {
    int lightest = 0;

    for (int shard = 1; shard < shards; shard++) {
      if (shardLoads[shard] < shardLoads[lightest]) {
        lightest = shard;
      }
    }

    shardFiles[lightest].add(name);
    shardLoads[lightest] += durationOf(name);
  }

  for (int shard = 0; shard < shards; shard++) {
    final List<String> files = shardFiles[shard]..sort();

    if (files.isEmpty) {
      continue;
    }

    final String path = '$_testDirectory/$_shardPrefix$shard.dart';

    File(path).writeAsStringSync(_shardSource(files));
    stdout.writeln(path);
  }

  stderr.writeln(
    '${testFiles.length} test files in $shards shards, '
    '${known.length} with a duration from an earlier run',
  );
}

String _shardSource(List<String> files) {
  final StringBuffer buffer = StringBuffer()
    ..writeln('// GENERATED by scripts/test_fast.sh. Do not edit.')
    ..writeln('// ignore_for_file: directives_ordering')
    ..writeln()
    ..writeln("import 'package:flutter/services.dart' show rootBundle;")
    ..writeln("import 'package:flutter_test/flutter_test.dart';")
    ..writeln("import 'package:mapiah/src/auxiliary/mp_locator.dart';")
    ..writeln(
      "import 'package:mapiah/src/controllers/th_project_controller_operations.dart';",
    )
    ..writeln()
    ..writeln("import 'th_test_aux.dart';")
    ..writeln();

  for (int i = 0; i < files.length; i++) {
    buffer.writeln("import '${files[i]}.dart' as t$i;");
  }

  buffer
    ..writeln()
    ..writeln('void main() {')
    ..writeln('  THTestAux.ensureTestEnvironment();')
    ..writeln()
    ..writeln(
      '  // The locator creates its controllers on first use. Created inside a',
    )
    ..writeln(
      '  // testWidgets fake clock, their loading futures never complete for the',
    )
    ..writeln(
      '  // tests that await them later in this same process, so create them here.',
    )
    ..writeln('  setUpAll(() async {')
    ..writeln('    final MPLocator locator = MPLocator();')
    ..writeln()
    ..writeln('    await locator.mpSettingsController.initialized;')
    ..writeln('    await locator.mpProjectTreeViewController.loaded;')
    ..writeln('    await locator.mpRecentProjectsController.loaded;')
    ..writeln('  });')
    ..writeln();

  for (int i = 0; i < files.length; i++) {
    buffer
      ..writeln("  group('${files[i]}', () {")
      ..writeln('    setUpAll(_resetSharedState);')
      ..writeln(
        "    testWidgets('(reset the test surface)', _resetTestSurface);",
      )
      ..writeln('    t$i.main();')
      ..writeln('  });');
  }

  buffer
    ..writeln('}')
    ..writeln()
    ..writeln(
      '/// Each test file expects the state a fresh test process starts with, so',
    )
    ..writeln(
      '/// whatever the files before it left behind is reset before it runs.',
    )
    ..writeln('void _resetSharedState() {')
    ..writeln('  final MPLocator locator = MPLocator();')
    ..writeln()
    ..writeln('  locator.mpSettingsController.reset();')
    ..writeln('  locator.thProjectController')
    ..writeln(
      '    ..setOperationsForTesting(THProjectControllerOperations.defaults())',
    )
    ..writeln('    ..closeProject();')
    ..writeln('  locator.mpGeneralController')
    ..writeln('    ..reset()')
    ..writeln('    ..mainWindow.showTree()')
    ..writeln('    ..mainWindow.setSidebarCollapsed(false);')
    ..writeln('  locator.thProjectUnincludedFilesController.resetForTesting();')
    ..writeln(
      '  // An asset, such as a help page, still loading as its test ended would',
    )
    ..writeln('  // never finish loading for the next ones.')
    ..writeln('  rootBundle.clear();')
    ..writeln('}')
    ..writeln()
    ..writeln(
      '/// flutter_test keeps a surface size and the test values of the view and',
    )
    ..writeln(
      '/// the platform from one test to the next, unless a test resets them. The',
    )
    ..writeln(
      '/// surface size can only be set inside a widget test, so this runs as one.',
    )
    ..writeln('Future<void> _resetTestSurface(WidgetTester tester) async {')
    ..writeln('  await tester.binding.setSurfaceSize(null);')
    ..writeln('  tester.platformDispatcher.clearAllTestValues();')
    ..writeln('  tester.view.reset();')
    ..writeln('}');

  return buffer.toString();
}

/// Prints the path of each test file with a failed test in the report of a
/// run of the shards, one per line. Exits with an error, printing nothing,
/// when the report doesn't tell them all: no report, a run that didn't
/// finish, or a failure outside the tests of a file, such as a shard that
/// doesn't compile.
void _printFailed(String reportPath) {
  final File report = File(reportPath);

  if (!report.existsSync()) {
    stderr.writeln('No test report at $reportPath.');
    exit(1);
  }

  final Map<int, String> nameOfTest = <int, String>{};
  final Set<String> failedFiles = <String>{};
  final RegExp testFileName = RegExp(r'^(\S+_test)( |$)');
  bool isFinished = false;

  for (final String line in report.readAsLinesSync()) {
    final Object? decoded;

    try {
      decoded = jsonDecode(line);
    } on FormatException {
      continue;
    }

    if (decoded is! Map<String, dynamic>) {
      continue;
    }

    final Object? type = decoded['type'];

    if (type == 'testStart') {
      final Map<String, dynamic> test = decoded['test'] as Map<String, dynamic>;

      nameOfTest[test['id'] as int] = test['name'] as String;
    } else if ((type == 'testDone') && (decoded['result'] != 'success')) {
      final String name = nameOfTest[decoded['testID'] as int] ?? '';
      final RegExpMatch? match = testFileName.firstMatch(name);

      if (match == null) {
        stderr.writeln('A failure outside the test files: $name');
        exit(1);
      }

      failedFiles.add('$_testDirectory/${match.group(1)!}.dart');
    } else if (type == 'done') {
      isFinished = true;
    }
  }

  if (!isFinished || failedFiles.isEmpty) {
    stderr.writeln('$reportPath does not tell which test files failed.');
    exit(1);
  }

  (failedFiles.toList()..sort()).forEach(stdout.writeln);
}

/// Adds up, per test file, the time between the start and the end of each of
/// its tests, setUpAll and tearDownAll included. A test's name starts with
/// the name of its file's group.
void _record(String reportPath, String durationsPath) {
  final File report = File(reportPath);

  if (!report.existsSync()) {
    stderr.writeln('No test report at $reportPath: durations not recorded.');
    return;
  }

  final Map<int, String> fileOfTest = <int, String>{};
  final Map<int, int> startOfTest = <int, int>{};
  final Map<String, int> measured = <String, int>{};
  final RegExp testFileName = RegExp(r'^(\S+_test)( |$)');

  for (final String line in report.readAsLinesSync()) {
    if (line.isEmpty) {
      continue;
    }

    final Object? decoded;

    try {
      decoded = jsonDecode(line);
    } on FormatException {
      continue;
    }

    if (decoded is! Map<String, dynamic>) {
      continue;
    }

    final Object? type = decoded['type'];

    if (type == 'testStart') {
      final Map<String, dynamic> test = decoded['test'] as Map<String, dynamic>;
      final RegExpMatch? match = testFileName.firstMatch(
        test['name'] as String,
      );

      if (match != null) {
        final int id = test['id'] as int;

        fileOfTest[id] = match.group(1)!;
        startOfTest[id] = decoded['time'] as int;
      }
    } else if (type == 'testDone') {
      final int id = decoded['testID'] as int;
      final String? file = fileOfTest[id];

      if (file != null) {
        final int elapsed = (decoded['time'] as int) - startOfTest[id]!;

        measured[file] = (measured[file] ?? 0) + elapsed;
      }
    }
  }

  if (measured.isEmpty) {
    stderr.writeln('No test durations in $reportPath: nothing recorded.');
    return;
  }

  final Map<String, int> durations = _readDurations(durationsPath)
    ..addAll(measured);
  final File file = File(durationsPath);
  final File newFile = File('$durationsPath.$pid.tmp');

  file.parent.createSync(recursive: true);
  newFile.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert(
      Map<String, int>.fromEntries(
        durations.entries.toList()..sort(
          (MapEntry<String, int> a, MapEntry<String, int> b) =>
              a.key.compareTo(b.key),
        ),
      ),
    ),
  );
  newFile.renameSync(durationsPath);
}
