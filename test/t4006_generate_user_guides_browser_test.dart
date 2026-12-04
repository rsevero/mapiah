// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

import 'package:flutter_test/flutter_test.dart';

// The script is outside lib and therefore has no package import URI.
// ignore: always_use_package_imports
import '../scripts/generate_user_guides.dart';

void main() {
  test('uses CHROME_BIN when it is set', () {
    final String? browser = resolveGuideBrowser(
      <String, String>{'CHROME_BIN': '/opt/chrome/chrome'},
      (String name) => true,
    );

    expect(browser, '/opt/chrome/chrome');
  });

  test('ignores an empty CHROME_BIN', () {
    final String? browser = resolveGuideBrowser(
      <String, String>{'CHROME_BIN': ''},
      (String name) => name == 'google-chrome',
    );

    expect(browser, 'google-chrome');
  });

  test('finds google-chrome-stable when google-chrome is missing', () {
    final String? browser = resolveGuideBrowser(
      <String, String>{},
      (String name) => name == 'google-chrome-stable',
    );

    expect(browser, 'google-chrome-stable');
  });

  test('falls back to Chromium', () {
    final String? browser = resolveGuideBrowser(
      <String, String>{},
      (String name) => name == 'chromium',
    );

    expect(browser, 'chromium');
  });

  test('prefers google-chrome over the other browsers', () {
    final String? browser = resolveGuideBrowser(
      <String, String>{},
      (String name) => true,
    );

    expect(browser, 'google-chrome');
  });

  test('returns null when no browser is found', () {
    final String? browser = resolveGuideBrowser(
      <String, String>{},
      (String name) => false,
    );

    expect(browser, isNull);
  });
}
