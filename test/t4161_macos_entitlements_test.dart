// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Apple's sandbox would let the macOS app use only the files the user picks
/// one by one, while a Therion project is many files that name each other,
/// and would block its connections to the internet.
void main() {
  const List<String> entitlementsPaths = <String>[
    'macos/Runner/DebugProfile.entitlements',
    'macos/Runner/Release.entitlements',
  ];

  for (final String path in entitlementsPaths) {
    test('$path doesn\'t put the app in the sandbox', () {
      expect(
        File(path).readAsStringSync(),
        isNot(contains('com.apple.security.app-sandbox')),
      );
    });
  }

  /// Without the sandbox's entitlements, file_picker refuses to open any
  /// dialog unless it is told to skip its check.
  test('main() tells file_picker to skip its entitlements check', () {
    expect(
      File('lib/main.dart').readAsStringSync(),
      contains('await FilePicker.skipEntitlementsChecks();'),
    );
  });
}
