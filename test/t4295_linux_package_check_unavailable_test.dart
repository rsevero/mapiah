// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const String _containerScript = 'packaging/linux/native/check_in_container.sh';
const String _checkScript = 'packaging/linux/native/check_package.sh';
const String _image = 'opensuse/tumbleweed';
const int _unavailableStatus = 75;

/// A distribution whose servers are unavailable doesn't fail the check of the
/// Linux packages, and any other failure does. The container gets the display
/// of the host.
///
/// Runs the real scripts with stand-ins for docker, sleep and apt-get, which
/// write down how they are called.
void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('mapiah_check_');
    Directory(p.join(tempDir.path, 'bin')).createSync();
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  void writeProgram(String name, String body) {
    final String path = p.join(tempDir.path, 'bin', name);

    File(path).writeAsStringSync(
      '#!/usr/bin/env bash\necho "$name \$*" >> "\$TEST_CALLS"\n$body\n',
    );
    Process.runSync('chmod', <String>['+x', path]);
  }

  String read(String name) {
    final File file = File(p.join(tempDir.path, name));

    return file.existsSync() ? file.readAsStringSync() : '';
  }

  ProcessResult run(String script, List<String> arguments) => Process.runSync(
    'bash',
    <String>[script, ...arguments],
    environment: <String, String>{
      'TEST_CALLS': p.join(tempDir.path, 'calls'),
      'GITHUB_OUTPUT': p.join(tempDir.path, 'output'),
      'PATH': '${p.join(tempDir.path, 'bin')}:${Platform.environment['PATH']}',
    },
  );

  /// Runs the check in a container whose image downloads with [pullStatus] and
  /// whose check ends with each of [checkStatuses], the last one repeated.
  ProcessResult checkInContainer({
    int pullStatus = 0,
    List<int> checkStatuses = const <int>[0],
  }) {
    writeProgram('sleep', '');
    writeProgram('docker', '''
[[ "\$1" != pull ]] || exit $pullStatus
STATUSES=(${checkStatuses.join(' ')})
RUN="\$(grep -c '^docker run' "\$TEST_CALLS")"
exit "\${STATUSES[RUN - 1]:-\${STATUSES[-1]}}"''');

    return run(_containerScript, <String>[
      _image,
      '--tarball',
      'packages/m.tar.xz',
      'packages/m.rpm',
    ]);
  }

  int count(String call) => call.allMatches(read('calls')).length;

  test('a check that passes runs once, with the files of the container', () {
    final ProcessResult result = checkInContainer();

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(
      read('calls'),
      contains(
        '$_image bash /work/$_checkScript '
        '--tarball /work/packages/m.tar.xz /work/packages/m.rpm\n',
      ),
    );
    expect(count('docker run'), 1);
    expect(read('output'), isEmpty);
  }, skip: !Platform.isLinux);

  test('the container gets the display of the host', () {
    writeProgram('Xvfb', 'echo 42');

    final ProcessResult result = checkInContainer();

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(
      read('calls'),
      contains(' -v /tmp/.X11-unix/X42:/host-display $_image '),
    );
  }, skip: !Platform.isLinux);

  test('a display of the host that does not start is only a warning', () {
    writeProgram('Xvfb', 'exit 1');

    final ProcessResult result = checkInContainer();

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(result.stdout, contains("::warning::The Xvfb of the host didn't"));
    expect(read('calls'), isNot(contains('/host-display')));
    expect(count('docker run'), 1);
  }, skip: !Platform.isLinux);

  test('a check that fails fails at once, with its status', () {
    final ProcessResult result = checkInContainer(checkStatuses: <int>[4]);

    expect(result.exitCode, 4);
    expect(count('docker run'), 1);
    expect(read('output'), isEmpty);
  }, skip: !Platform.isLinux);

  test('repositories that come back are checked', () {
    final ProcessResult result = checkInContainer(
      checkStatuses: <int>[_unavailableStatus, 0],
    );

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(count('docker run'), 2);
    expect(count('sleep'), 1);
    expect(read('output'), isEmpty);
  }, skip: !Platform.isLinux);

  test('a check that fails once the repositories come back fails', () {
    final ProcessResult result = checkInContainer(
      checkStatuses: <int>[_unavailableStatus, 1],
    );

    expect(result.exitCode, 1);
    expect(read('output'), isEmpty);
  }, skip: !Platform.isLinux);

  for (final (String what, int pullStatus, int checks) in <(String, int, int)>[
    ('repositories', 0, 4),
    ('an image', 1, 0),
  ]) {
    test('$what always unavailable only give a warning', () {
      final ProcessResult result = checkInContainer(
        pullStatus: pullStatus,
        checkStatuses: <int>[_unavailableStatus],
      );

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(count('docker pull'), 4);
      expect(count('docker run'), checks);
      expect(result.stdout, contains('::warning title=Not checked on $_image'));
      expect(read('output'), 'unavailable=true\n');
    }, skip: !Platform.isLinux);
  }

  /// The stand-in for apt-get never installs, so the check stops there.
  for (final (String what, int updateStatus, int status, int installs)
      in <(String, int, int, int)>[
        ('unavailable repositories', 100, _unavailableStatus, 0),
        ('a package that does not install', 0, 100, 1),
      ]) {
    test('the check tells $what by its status', () {
      writeProgram(
        'apt-get',
        '[[ "\$1" != update ]] || exit $updateStatus\nexit 100',
      );

      final String package = p.join(tempDir.path, 'Mapiah.deb');

      File(package).writeAsStringSync('');

      final ProcessResult result = run(_checkScript, <String>[package]);

      expect(result.exitCode, status, reason: '${result.stderr}');
      expect(count('apt-get update'), 1);
      expect(count('apt-get install'), installs);
    }, skip: !Platform.isLinux);
  }
}
