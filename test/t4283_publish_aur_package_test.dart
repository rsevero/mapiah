// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const String _script = 'packaging/linux/aur/publish_aur_package.sh';
const String _package = 'mapiah-bin';

/// Runs the real script with a local git repository in place of the AUR's.
void main() {
  late Directory tempDir;
  late String repository;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('mapiah_aur_');
    repository = p.join(tempDir.path, '$_package.git');

    /// As the AUR gives a package that doesn't exist yet: empty.
    final ProcessResult result = Process.runSync('git', <String>[
      'init',
      '--quiet',
      '--bare',
      '--initial-branch=master',
      repository,
    ]);

    expect(result.exitCode, 0, reason: '${result.stderr}');
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  String git(List<String> arguments) {
    final ProcessResult result = Process.runSync('git', <String>[
      '-C',
      repository,
      ...arguments,
    ]);

    expect(result.exitCode, 0, reason: '${result.stderr}');

    return (result.stdout as String).trim();
  }

  ProcessResult publish(
    String version, {
    String release = '1',
    String package = _package,
    String key = 'not a real key',
  }) {
    final String folder = p.join(tempDir.path, 'files');

    Directory(folder).createSync();
    File(p.join(folder, 'PKGBUILD')).writeAsStringSync('pkgver=$version\n');
    File(p.join(folder, '.SRCINFO')).writeAsStringSync(
      'pkgbase = $package\n\tpkgver = $version\n\tpkgrel = $release\n',
    );

    /// Neither it nor the package made with it is ever published.
    File(p.join(folder, 'Mapiah.deb')).writeAsStringSync('');

    return Process.runSync(
      'bash',
      <String>[_script, _package, folder],
      environment: <String, String>{
        'AUR_URL': tempDir.path,
        'AUR_SSH_PRIVATE_KEY': key,
      },
    );
  }

  test('publishes only the two files, first and then each new version', () {
    for (final String version in <String>['2.0.0', '2.0.1', '2.0.10']) {
      final ProcessResult result = publish(version);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(git(<String>['show', 'master:PKGBUILD']), 'pkgver=$version');
    }

    expect(
      git(<String>['ls-tree', '--name-only', 'master']).split('\n'),
      unorderedEquals(<String>['.SRCINFO', 'PKGBUILD']),
    );
    expect(
      git(<String>['log', '--format=%s %an <%ae>', 'master']).split('\n'),
      <String>[
        '2.0.10 Mapiah developers <contact@mapiah.org>',
        '2.0.1 Mapiah developers <contact@mapiah.org>',
        '2.0.0 Mapiah developers <contact@mapiah.org>',
      ],
    );
  }, skip: !Platform.isLinux);

  test('does nothing when the AUR already has the files', () {
    expect(publish('2.0.0').exitCode, 0);

    final ProcessResult result = publish('2.0.0');

    expect(result.exitCode, 0, reason: '${result.stderr}');
    expect(result.stdout, contains('already has'));
    expect(git(<String>['rev-list', '--count', 'master']), '1');
  }, skip: !Platform.isLinux);

  test('never replaces a newer version or release', () {
    expect(publish('2.0.1', release: '2').exitCode, 0);

    for (final String version in <String>['2.0.0', '2.0.1']) {
      final ProcessResult result = publish(version);

      expect(result.exitCode, isNot(0));
      expect(result.stderr, contains('newer than'));
    }

    expect(git(<String>['rev-list', '--count', 'master']), '1');
  }, skip: !Platform.isLinux);

  test('refuses the files of another package, and a missing key', () {
    expect(
      publish('2.0.0', package: 'mapiah-multiwindow-bin').exitCode,
      isNot(0),
    );
    expect(publish('2.0.0', key: '').exitCode, isNot(0));
    expect(git(<String>['for-each-ref']), isEmpty);
  }, skip: !Platform.isLinux);
}
