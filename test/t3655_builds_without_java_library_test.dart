// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Only the Android plugins use the jni plugin. Where it finds Java, as on
/// GitHub's machines, it adds a library that needs Java to the build.
void main() {
  for (final String platform in <String>['linux', 'windows']) {
    test('the $platform build tells the jni plugin there is no Java', () {
      final String settings = File('$platform/CMakeLists.txt')
          .readAsStringSync();
      final int withoutJava = settings.indexOf(
        'set(CMAKE_DISABLE_FIND_PACKAGE_JNI TRUE)',
      );

      expect(withoutJava, isNonNegative);
      expect(
        settings.indexOf('include(flutter/generated_plugins.cmake)'),
        greaterThan(withoutJava),
        reason: 'The plugins are read after the setting',
      );
    });
  }
}
