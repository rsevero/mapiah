// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/auxiliary/mp_platform_web.dart' as web_platform;

void main() {
  group('MPPlatform on a desktop system', () {
    test('answers what dart:io says', () {
      expect(MPPlatform.isWeb, isFalse);
      expect(MPPlatform.isLinux, Platform.isLinux);
      expect(MPPlatform.isMacOS, Platform.isMacOS);
      expect(MPPlatform.isWindows, Platform.isWindows);
      expect(MPPlatform.operatingSystem, Platform.operatingSystem);
      expect(
        MPPlatform.operatingSystemVersion,
        Platform.operatingSystemVersion,
      );
      expect(MPPlatform.environment, Platform.environment);
      expect(MPPlatform.resolvedExecutable, Platform.resolvedExecutable);
    });

    test('exactly one desktop system is the current one', () {
      final int current = <bool>[
        MPPlatform.isLinux,
        MPPlatform.isMacOS,
        MPPlatform.isWindows,
      ].where((bool isCurrent) => isCurrent).length;

      expect(current, 1);
    });
  });

  group('MPPlatform on the web', () {
    test('no desktop system is the current one', () {
      expect(web_platform.mpPlatformIsWeb, isTrue);
      expect(web_platform.mpPlatformIsLinux, isFalse);
      expect(web_platform.mpPlatformIsMacOS, isFalse);
      expect(web_platform.mpPlatformIsWindows, isFalse);
      expect(web_platform.mpPlatformOperatingSystem, 'web');
    });

    test('there is no environment, version or executable', () {
      expect(web_platform.mpPlatformEnvironment, isEmpty);
      expect(web_platform.mpPlatformOperatingSystemVersion, isEmpty);
      expect(web_platform.mpPlatformResolvedExecutable, isEmpty);
    });
  });
}
