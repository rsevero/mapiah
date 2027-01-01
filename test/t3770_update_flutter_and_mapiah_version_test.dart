// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The script is outside lib and therefore has no package import URI.
// ignore: always_use_package_imports
import '../scripts/update_flutter_and_mapiah_version.dart';

void main() {
  test('updates quoted workflow and CI Flutter versions', () {
    const String content = '''
flutter-version: '3.41.3'
flutter: "3.41.3"
''';

    final String updated = updateFlutterCiContent(content, '3.44.6');

    expect(updated, '''
flutter-version: '3.44.6'
flutter: "3.44.6"
''');
  });

  test('updates every active workflow that pins the Flutter version', () {
    final RegExp flutterPinRegex = RegExp(
      r'^\s*flutter(?:-version)?:\s*["\x27]?[0-9]',
      multiLine: true,
    );
    final List<String> pinningWorkflows =
        Directory('.github/workflows')
            .listSync()
            .whereType<File>()
            .where(
              (File file) =>
                  file.path.endsWith('.yml') || file.path.endsWith('.yaml'),
            )
            .where(
              (File file) => flutterPinRegex.hasMatch(file.readAsStringSync()),
            )
            .map(
              (File file) => '.github/workflows/${file.uri.pathSegments.last}',
            )
            .toList()
          ..sort();

    expect(pinningWorkflows, isNotEmpty);
    for (final String workflow in pinningWorkflows) {
      expect(targetFiles, contains(workflow), reason: workflow);
    }
  });

  test('leaves the Flutter version of the Linux Multiwindow build alone', () {
    final String workflow = File('.github/workflows/linux.yml')
        .readAsStringSync();
    final RegExp multiWindowPin = RegExp(r'MULTIWINDOW_FLUTTER: [0-9.]+');
    final String updated = updateFlutterCiContent(workflow, '9.9.9');

    expect(
      multiWindowPin.stringMatch(updated),
      multiWindowPin.stringMatch(workflow),
    );
    expect(multiWindowPin.hasMatch(workflow), isTrue);
    expect(RegExp(r' flutter: 9\.9\.9').allMatches(updated), hasLength(2));
  });

  test('writes the dated release in the metainfo', () {
    const String changelog = '''
## 1.8.0 - not yet released

## 1.7.0 - 2026-12-24 - The [Kintsugi](https://example.com) release
''';
    final String metainfo = File(metainfoPath).readAsStringSync();
    final String updated = updateMetainfoContent(
      metainfo,
      '9.8.7',
      '2030-01-02',
      highlights: changelogHighlights('''
## 9.8.7 - 2030-01-02

* Highlights:
  * New _Join…_ in `a_b.th2` & **more**, see [the page](https://example.com).
* Fixes:
  * Not this one.
'''),
    );

    expect(changelogReleaseDate(changelog, '1.7.0'), '2026-12-24');
    expect(changelogReleaseDate(changelog, '1.8.0'), isNull);
    expect(changelogReleaseDate(changelog, '1.7'), isNull);
    // A release without a name.
    expect(
      changelogReleaseDate('## 1.9.0 - 2027-01-02\n\n## 1.8.0', '1.9.0'),
      '2027-01-02',
    );
    expect('<release '.allMatches(updated), hasLength(1));
    expect(updated, contains('version="9.8.7" date="2030-01-02"'));
    expect(
      updated,
      contains('<li>New Join… in a_b.th2 &amp; more, see the page.</li>'),
    );
    expect(updated, isNot(contains('Not this one')));
    expect(updated, contains('/releases/tag/v9.8.7</url>'));
    expect(updated.trimRight(), endsWith('</component>'));
  });

  test('updates the Flutter Git tag in the Flatpak manifest', () {
    const String content = '''
      - type: git
        url: https://example.com/dependency.git
        tag: 1.2.3
        dest: dependency
      - type: git
        url: https://github.com/flutter/flutter.git
        tag: 3.41.3
        dest: flutter
''';

    final String updated = updateFlutterFlatpakManifestContent(
      content,
      '3.44.6',
    );

    expect(updated, '''
      - type: git
        url: https://example.com/dependency.git
        tag: 1.2.3
        dest: dependency
      - type: git
        url: https://github.com/flutter/flutter.git
        tag: 3.44.6
        dest: flutter
''');
  });

  test('runs the release brief generator without the app packages', () {
    expect(releaseBriefGeneratorArguments, <String>[
      '--packages=scripts/no_packages.json',
      'scripts/generate_releases_brief.dart',
    ]);
    expect(noPackagesConfigPath, 'scripts/no_packages.json');
  });

  test('the no-packages config lists no packages', () {
    final Map<String, dynamic> config = jsonDecode(
      File(noPackagesConfigPath).readAsStringSync(),
    ) as Map<String, dynamic>;

    expect(config['configVersion'], 2);
    expect(config['packages'], isEmpty);
  });

  test('the scripts run without packages import only dart: libraries', () {
    final RegExp importLine = RegExp(
      r'''^\s*(?:import|export|part)\s+['"]([^'"]+)['"]''',
      multiLine: true,
    );

    for (final String path in <String>[
      'scripts/update_flutter_and_mapiah_version.dart',
      'scripts/generate_releases_brief.dart',
    ]) {
      final Iterable<String> uris = importLine
          .allMatches(File(path).readAsStringSync())
          .map((Match match) => match.group(1)!);

      expect(uris, isNotEmpty, reason: path);
      for (final String uri in uris) {
        expect(uri, startsWith('dart:'), reason: '$path imports $uri');
      }
    }
  });

  test('runs the user guide generator without packages with hooks', () {
    expect(userGuideGeneratorArguments, <String>[
      '--packages=.dart_tool/package_config_without_hooks.json',
      'scripts/generate_user_guides.dart',
    ]);
    expect(
      packageConfigWithoutHooksPath,
      '.dart_tool/package_config_without_hooks.json',
    );
  });

  test('leaves the packages with build hooks out of the package config', () {
    const String content = '''
{
  "configVersion": 2,
  "packages": [
    {"name": "markdown", "rootUri": "file:///cache/markdown-7.3.1", "packageUri": "lib/", "languageVersion": "3.0"},
    {"name": "cnativeapi", "rootUri": "file:///cache/cnativeapi-0.6.3", "packageUri": "lib/", "languageVersion": "3.0"},
    {"name": "mapiah", "rootUri": "../", "packageUri": "lib/", "languageVersion": "3.14"}
  ],
  "generator": "pub"
}
''';
    final List<Uri> askedRoots = <Uri>[];

    final String filtered = packageConfigWithoutHookPackages(
      content,
      Uri.parse('file:///project/.dart_tool/package_config.json'),
      (Uri root) {
        askedRoots.add(root);

        return root.path.contains('cnativeapi');
      },
    );
    final Map<String, dynamic> config =
        jsonDecode(filtered) as Map<String, dynamic>;

    expect(askedRoots, <Uri>[
      Uri.parse('file:///cache/markdown-7.3.1/'),
      Uri.parse('file:///cache/cnativeapi-0.6.3/'),
      Uri.parse('file:///project/'),
    ]);
    expect(config['configVersion'], 2);
    expect(config['generator'], 'pub');
    expect(
      (config['packages'] as List<dynamic>).map(
        (dynamic package) => (package as Map<String, dynamic>)['name'],
      ),
      <String>['markdown', 'mapiah'],
    );
    expect(
      ((config['packages'] as List<dynamic>).last
          as Map<String, dynamic>)['rootUri'],
      '../',
    );
  });

  test(
    'a package has build hooks when it has hook/build.dart or hook/link.dart',
    () {
      final Directory temp = Directory.systemTemp.createTempSync('t3770_');

      addTearDown(() => temp.deleteSync(recursive: true));

      Uri packageWith(String name, List<String> files) {
        final Directory root = Directory('${temp.path}/$name')..createSync();

        for (final String file in files) {
          File('${root.path}/$file').createSync(recursive: true);
        }

        return root.uri;
      }

      expect(
        packageHasHooks(packageWith('build', <String>['hook/build.dart'])),
        isTrue,
      );
      expect(
        packageHasHooks(packageWith('link', <String>['hook/link.dart'])),
        isTrue,
      );
      expect(
        packageHasHooks(packageWith('none', <String>['lib/a.dart'])),
        isFalse,
      );
      expect(
        packageHasHooks(packageWith('other', <String>['hook/other.dart'])),
        isFalse,
      );
      expect(packageHasHooks(Uri.directory('${temp.path}/missing')), isFalse);
    },
  );
}
