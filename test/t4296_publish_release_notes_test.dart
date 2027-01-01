// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// The script is outside lib and therefore has no package import URI.
// ignore: always_use_package_imports
import '../scripts/publish_release_notes.dart';

void main() {
  const String header = '<!-- License -->\n# Changelog\n\n';
  const String heading =
      '## 3.1.0 - 2027-02-03 - The [Some (new) name](https://example.com/a_(b)) release';
  const String link =
      'The full changelog for version [3.1.0](https://github.com/rsevero/mapiah/blob/v3.1.0/changelog/CHANGELOG-3.1.0.md).\n';

  group('releaseNotes', () {
    test('has the heading, the text below it, the highlights and the link', () {
      const String top =
          '$heading\n\n_A sentence._\n\n* Highlights:\n  * One.\n  * Two.';
      final ({String title, String body}) notes = releaseNotes(
        '$header$top\n* New features:\n  * Three.\n* Fixes:\n  * Four.\n',
        'v3.1.0',
      );

      expect(notes.title, 'Mapiah v3.1.0 - The Some (new) name release');
      expect(notes.body, '$top\n\n$link');
    });

    test('accepts CRLF line endings and highlights with nothing after', () {
      final ({String title, String body}) notes = releaseNotes(
        '$header$heading\n\n* Highlights:\n  * One.\n'.replaceAll('\n', '\r\n'),
        'v3.1.0',
      );

      expect(notes.body, '$heading\n\n* Highlights:\n  * One.\n\n$link');
    });

    test('makes the links to files of the repository absolute', () {
      final ({String title, String body}) notes = releaseNotes(
        '$heading\n\n* Highlights:\n  * See [this](../docs/a.md).\n',
        'v3.1.0',
      );

      expect(
        notes.body,
        contains(
          '[this](https://github.com/rsevero/mapiah/blob/v3.1.0/docs/a.md)',
        ),
      );
    });

    test('accepts a release without a URL or without a name', () {
      for (final (String heading, String title) in <(String, String)>[
        (
          '## 3.1.0 - 2027-02-03 - The [Name] release',
          'Mapiah v3.1.0 - The Name release',
        ),
        ('## 3.1.0 - 2027-02-03', 'Mapiah v3.1.0'),
      ]) {
        final ({String title, String body}) notes = releaseNotes(
          '$header$heading\n\n* Highlights:\n  * One.\n',
          'v3.1.0',
        );

        expect(notes.title, title);
        expect(notes.body, '$heading\n\n* Highlights:\n  * One.\n\n$link');
      }
    });

    test('refuses a release that is not ready', () {
      const String highlights = '* Highlights:\n  * One.\n';

      for (final String changelog in <String>[
        '',
        '## 3.1.0 - not yet released\n\n$highlights',
        '${heading.replaceFirst('3.1.0', '3.0.0')}\n\n$highlights',
        '$heading\n\n* New features:\n  * One.\n',
        '$heading\n\n* Highlights:\n* Fixes:\n  * One.\n',
      ]) {
        expect(
          () => releaseNotes(changelog, 'v3.1.0'),
          throwsFormatException,
          reason: changelog,
        );
      }
    });

    test('refuses a tag that is not of a release', () {
      expect(() => releaseNotes(heading, 'v3.1.0-rc1'), throwsFormatException);
    });

    test('reads the changelog files of the releases', () {
      for (final (String tag, String title) in <(String, String)>[
        ('v1.7.0', 'Mapiah v1.7.0 - The Kintsugi release'),
        ('v2.0.0', 'Mapiah v2.0.0 - The Metamorfose Ambulante release'),
      ]) {
        final ({String title, String body}) notes = releaseNotes(
          File(releaseChangelogPath(tag)).readAsStringSync(),
          tag,
        );

        expect(notes.title, title);
        expect(notes.body, isNot(contains('* New features:')));
      }
    });
  });

  test('pubspecTag is the tag of the version in pubspec.yaml', () {
    expect(pubspecTag('name: mapiah\r\nversion: 3.1.0\r\n'), 'v3.1.0');
    expect(() => pubspecTag('name: mapiah\n'), throwsFormatException);
  });
}
