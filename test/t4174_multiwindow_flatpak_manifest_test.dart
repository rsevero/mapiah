// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

const String _manifestFolder = 'packaging/linux/flatpak/built-locally';
const String _script = 'make_multiwindow_manifest.sh';
const String _source = 'org.mapiah.mapiah.yml';
const String _target = 'org.mapiah.mapiah_multiwindow.yml';

/// The manifest of Mapiah Multiwindow's Flatpak, which the Linux release
/// workflow writes from Mapiah's.
void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('mapiah_manifest_');
    for (final String name in <String>[_script, _source]) {
      File(p.join(_manifestFolder, name)).copySync(p.join(tempDir.path, name));
    }
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  ProcessResult run() =>
      Process.runSync('bash', <String>[p.join(tempDir.path, _script), '1.2.3']);

  test('has its own ID, flavor and Flutter, and no file types', () {
    final ProcessResult result = run();

    expect(result.exitCode, 0, reason: '${result.stderr}');

    final String manifest = File(p.join(tempDir.path, _target))
        .readAsStringSync();

    expect(manifest, contains('app-id: org.mapiah.mapiah_multiwindow\n'));
    expect(manifest, contains('--release --flavor multiwindow '));
    expect(manifest, contains('linux/x64/multiwindow/release/bundle'));
    expect(manifest, contains('linux/arm64/multiwindow/release/bundle'));
    expect(manifest, contains('tag: 1.2.3\n'));
    expect(manifest, isNot(contains('mime.xml')));
    expect(manifest, isNot(contains('/org.mapiah.mapiah.png')));
  }, skip: !Platform.isLinux);

  test('fails when a line to change is missing', () {
    final File source = File(p.join(tempDir.path, _source));

    source.writeAsStringSync(
      source.readAsStringSync().replaceFirst('mime.xml', 'other.xml'),
    );

    expect(run().exitCode, isNot(0));
    expect(File(p.join(tempDir.path, _target)).existsSync(), isFalse);
  }, skip: !Platform.isLinux);
}
