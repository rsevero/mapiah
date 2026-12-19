// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/widgets/mp_help_dialog_widget.dart';
import 'package:path/path.dart' as p;

// The script is outside lib and therefore has no package import URI.
// ignore: always_use_package_imports
import '../scripts/generate_user_guides.dart';

/// A Markdown link to a heading of the same page.
final RegExp _localLinkRegExp = RegExp(r'\]\(#([^)]+)\)');

/// A heading id, and a link to one, of a generated guide.
final RegExp _guideIDRegExp = RegExp(r' id="([^"]+)"');
final RegExp _guideLinkRegExp = RegExp(r' href="#([^"]+)"');

Set<String> _groups(RegExp regExp, String text) =>
    regExp.allMatches(text).map((RegExpMatch match) => match.group(1)!).toSet();

void main() {
  for (final MPGuideLanguage language in guideLanguages) {
    test('local links of the ${language.code} help pages reach a heading', () {
      final Iterable<File> pages = Directory(
        p.join('assets', 'help', language.code),
      ).listSync().whereType<File>();

      for (final File page in pages) {
        final String text = page.readAsStringSync();

        expect(
          mpBuildHelpHeadingAnchorToIndexMap(text).keys,
          containsAll(
            _groups(_localLinkRegExp, text).map(mpSlugifyHelpHeading),
          ),
          reason: page.path,
        );
      }
    });

    test('local links of the ${language.code} guide reach a heading', () async {
      final String html = await buildGuideHtml(
        Directory.current,
        language,
        '1.0.0',
      );

      expect(
        _groups(_guideIDRegExp, html),
        containsAll(_groups(_guideLinkRegExp, html)),
      );
    });

    test('the ${language.code} guide names the chapter of every page', () {
      final Iterable<String> pages = Directory(
        p.join('assets', 'help', language.code),
      ).listSync().map((FileSystemEntity page) => p.basename(page.path));

      expect(
        language.titles.keys,
        unorderedEquals(<String>[language.installationName, ...pages]),
      );
    });
  }

  /// A non-breaking space after a bullet or before an image is not Markdown:
  /// the item would be shown inside the one before it.
  test('non-breaking spaces do not break the lists and images of the help', () {
    final RegExp brokenRegExp = RegExp(
      r'^\s*(?:[*-]|\d+\.)\u00a0|\u00a0!\[',
      multiLine: true,
    );

    for (final MPGuideLanguage language in guideLanguages) {
      for (final File page in Directory(
        p.join('assets', 'help', language.code),
      ).listSync().whereType<File>()) {
        expect(
          brokenRegExp.hasMatch(page.readAsStringSync()),
          isFalse,
          reason: page.path,
        );
      }
    }
  });
}
