// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The macOS app runs in Apple's sandbox, which blocks every connection to
/// the internet, such as the check for new versions, unless its entitlements
/// ask for it.
void main() {
  const List<String> entitlementsPaths = <String>[
    'macos/Runner/DebugProfile.entitlements',
    'macos/Runner/Release.entitlements',
  ];
  final RegExp networkClientEnabled = RegExp(
    r'<key>com\.apple\.security\.network\.client</key>\s*<true/>',
  );

  for (final String path in entitlementsPaths) {
    test('$path lets the app connect to the internet', () {
      final String entitlements = File(path).readAsStringSync();

      expect(networkClientEnabled.hasMatch(entitlements), isTrue);
    });
  }
}
