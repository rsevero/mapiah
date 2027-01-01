// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:path/path.dart' as p;

const String _script = 'packaging/linux/native/build_packages.sh';

/// The deb and the rpm of Mapiah and of Mapiah Multiwindow, both made by
/// build_packages.sh, install next to each other.
///
/// Runs the real script on a made up build, with stand-ins for the programs it
/// needs: the one for nfpm keeps the files it would pack.
void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('mapiah_packages_');

    void write(String path, String contents) => File(p.join(tempDir.path, path))
      ..createSync(recursive: true)
      ..writeAsStringSync(contents);

    write('bundle/mapiah', '');
    write('bundle/lib/some_plugin.so', '');
    write('bundle/data/icon', '');
    write('bin/patchelf', '#!/usr/bin/env bash\n');
    write('bin/uname', '#!/usr/bin/env bash\necho "\$TEST_MACHINE"\n');
    write('bin/nfpm', '''
#!/usr/bin/env bash
while [[ \$# -gt 0 ]]; do
  [[ "\$1" != --target ]] || TARGET="\$2"
  shift
done
cp -r . "\$TARGET"
''');
    Process.runSync('chmod', <String>[
      '+x',
      p.join(tempDir.path, 'bin/patchelf'),
      p.join(tempDir.path, 'bin/nfpm'),
      p.join(tempDir.path, 'bin/uname'),
    ]);
  });

  tearDown(() => tempDir.deleteSync(recursive: true));

  /// The folder with what the package [fileName] would have, made on a
  /// computer that `uname -m` calls [machine].
  String make(
    String fileName, {
    required bool isMultiWindow,
    String machine = 'x86_64',
  }) {
    final ProcessResult result = Process.runSync(
      'bash',
      <String>[
        _script,
        if (isMultiWindow) '--multiwindow',
        p.join(tempDir.path, 'bundle'),
        '1.8.0',
        p.join(tempDir.path, 'out'),
      ],
      environment: <String, String>{
        'TEST_MACHINE': machine,
        'PATH':
            '${p.join(tempDir.path, 'bin')}:${Platform.environment['PATH']}',
      },
    );

    expect(result.exitCode, 0, reason: '${result.stderr}');

    return p.join(tempDir.path, 'out', fileName);
  }

  String read(String folder, String path) =>
      File(p.join(folder, path)).readAsStringSync();

  for (final (String suffix, String marker) in <(String, String)>[
    (mpMapiahReleaseAssetDebSuffix, mpLinuxPackageMarkerDeb),
    (mpMapiahReleaseAssetRpmSuffix, mpLinuxPackageMarkerRpm),
  ]) {
    test('the $marker of Mapiah Multiwindow has names of its own and no file '
        'types', () {
      const String id = 'org.mapiah.mapiah_multiwindow';
      final String folder = make(
        '$mpMapiahReleaseAssetPrefix'
        '${mpMapiahReleaseAssetMultiWindowInfix}1.8.0$suffix',
        isMultiWindow: true,
      );
      final String recipe = read(folder, 'nfpm.yaml');
      final String desktop = read(folder, 'share/applications/$id.desktop');
      final String metainfo = read(folder, 'share/metainfo/$id.metainfo.xml');

      expect(recipe, contains('name: mapiah-multiwindow\n'));
      expect(recipe, contains('dst: /usr/lib/mapiah-multiwindow\n'));
      expect(recipe, contains('dst: /usr/bin/mapiah-multiwindow\n'));
      expect(recipe, isNot(contains('mime')));

      /// Nothing is installed where Mapiah's package installs it.
      expect(recipe, isNot(matches(RegExp(r'dst: .*/mapiah(/|\n)'))));
      expect(recipe, isNot(matches(RegExp(r'dst: .*org\.mapiah\.mapiah\.'))));
      expect(recipe, isNot(matches(RegExp('@[A-Z_]+@'))));

      expect(desktop, contains('Name=Mapiah Multiwindow\n'));
      expect(desktop, contains('Exec=mapiah-multiwindow %F\n'));
      expect(desktop, contains('Icon=$id\n'));
      expect(desktop, contains('StartupWMClass=O${id.substring(1)}\n'));
      expect(desktop, isNot(contains('MimeType')));

      expect(metainfo, contains('<id>$id</id>'));
      expect(metainfo, contains('<name>Mapiah Multiwindow</name>'));
      expect(metainfo, contains('>$id.desktop</launchable>'));
      expect(metainfo, isNot(contains('<mediatype>')));

      expect(read(folder, 'bundle/data/package'), '$marker\n');
    }, skip: !Platform.isLinux);

    test('the $marker of Mapiah keeps its names and the file types', () {
      const String id = 'org.mapiah.mapiah';
      final String folder = make(
        '${mpMapiahReleaseAssetPrefix}1.8.0$suffix',
        isMultiWindow: false,
      );
      final String recipe = read(folder, 'nfpm.yaml');
      final String desktop = read(folder, 'share/applications/$id.desktop');

      expect(recipe, contains('name: mapiah\n'));
      expect(recipe, contains('dst: /usr/bin/mapiah\n'));
      expect(recipe, contains('dst: /usr/share/mime/packages/$id.xml\n'));
      expect(
        File(p.join(folder, 'share/mime/packages/$id.xml')).existsSync(),
        isTrue,
      );
      expect(desktop, contains('Name=Mapiah\n'));
      expect(desktop, contains('MimeType='));
      expect(read(folder, 'bundle/data/package'), '$marker\n');
    }, skip: !Platform.isLinux);
  }

  for (final (bool isMultiWindow, String prefix, String machine, String suffix)
      in <(bool, String, String, String)>[
        (
          false,
          mpMapiahReleaseAssetPrefix,
          'x86_64',
          mpMapiahReleaseAssetTarballSuffix,
        ),
        (
          false,
          mpMapiahReleaseAssetPrefix,
          'aarch64',
          mpMapiahReleaseAssetTarballArm64Suffix,
        ),
        (
          true,
          '$mpMapiahReleaseAssetPrefix$mpMapiahReleaseAssetMultiWindowInfix',
          'x86_64',
          mpMapiahReleaseAssetTarballSuffix,
        ),
        (
          true,
          '$mpMapiahReleaseAssetPrefix$mpMapiahReleaseAssetMultiWindowInfix',
          'aarch64',
          mpMapiahReleaseAssetTarballArm64Suffix,
        ),
      ]) {
    test(
      'the ${prefix}tar.xz made on $machine has the program in one folder, ready to run',
      () {
        final String fileName = '${prefix}1.8.0$suffix';
        final String tarball = make(
          fileName,
          isMultiWindow: isMultiWindow,
          machine: machine,
        );
        final ProcessResult result = Process.runSync('tar', <String>[
          '-xJf',
          tarball,
          '-C',
          tempDir.path,
        ]);

        expect(result.exitCode, 0, reason: '${result.stderr}');

        final String folder = p.join(
          tempDir.path,
          fileName.replaceFirst('.tar.xz', ''),
        );

        expect(read(folder, 'data/package'), '$mpLinuxPackageMarkerTarball\n');
        expect(File(p.join(folder, 'LICENSE.md')).existsSync(), isTrue);
        expect(File(p.join(folder, 'lib/some_plugin.so')).existsSync(), isTrue);
        expect(
          File(p.join(folder, 'mapiah')).statSync().modeString(),
          'rwxr-xr-x',
        );
      },
      skip: !Platform.isLinux,
    );
  }

  for (final (String machine, String arch, List<String> suffixes)
      in <(String, String, List<String>)>[
        (
          'x86_64',
          'amd64',
          <String>[
            mpMapiahReleaseAssetDebSuffix,
            mpMapiahReleaseAssetRpmSuffix,
          ],
        ),
        (
          'aarch64',
          'arm64',
          <String>[
            mpMapiahReleaseAssetDebArm64Suffix,
            mpMapiahReleaseAssetRpmArm64Suffix,
          ],
        ),
      ]) {
    test('the packages made on $machine are for it and have the names Mapiah '
        'looks for', () {
      for (final String suffix in suffixes) {
        final String folder = make(
          '${mpMapiahReleaseAssetPrefix}1.8.0$suffix',
          isMultiWindow: false,
          machine: machine,
        );

        expect(read(folder, 'nfpm.yaml'), contains('arch: $arch\n'));
        Directory(p.join(tempDir.path, 'out')).deleteSync(recursive: true);
      }
    }, skip: !Platform.isLinux);
  }

  /// The window must have the name of the .desktop file, or desktops show it
  /// with Mapiah's name and icon.
  test('the packaged Mapiah Multiwindow names its windows after its own '
      '.desktop file', () {
    expect(
      File('linux/my_application.cc').readAsStringSync(),
      contains('return APPLICATION_ID "_multiwindow";'),
    );
  });
}
