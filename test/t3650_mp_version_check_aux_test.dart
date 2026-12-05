// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_version_check_aux.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('countNewerVersions', () {
    test('counts only newer stable tags', () {
      final List<dynamic> tags = <dynamic>[
        <String, dynamic>{'name': 'v0.2.42'},
        <String, dynamic>{'name': 'v0.2.41'},
        <String, dynamic>{'name': 'v0.2.40-rc11'},
        <String, dynamic>{'name': 'v0.2.40'},
        <String, dynamic>{'name': 'v0.2.39'},
      ];

      final int newerVersionCount = countNewerVersions(
        tags: tags,
        currentVersion: '0.2.40',
      );

      expect(newerVersionCount, 2);
    });

    test('returns zero when current version is not stable', () {
      final List<dynamic> tags = <dynamic>[
        <String, dynamic>{'name': 'v0.2.41'},
      ];

      final int newerVersionCount = countNewerVersions(
        tags: tags,
        currentVersion: '0.2.40-rc11',
      );

      expect(newerVersionCount, 0);
    });
  });

  group('summarizeNewerVersions', () {
    test('tracks the latest stable tag and ignores invalid tags', () {
      final List<dynamic> tags = <dynamic>[
        <String, dynamic>{'name': 'v0.2.41'},
        <String, dynamic>{'name': 'v0.2.43-rc1'},
        <String, dynamic>{'name': 'v0.2.42'},
        <String, dynamic>{'name': 'invalid'},
      ];

      final MPVersionCheckResult? versionCheckResult = summarizeNewerVersions(
        tags: tags,
        currentVersion: '0.2.40',
      );

      expect(versionCheckResult, isNotNull);
      expect(versionCheckResult!.latestStableTagName, 'v0.2.42');
      expect(versionCheckResult.latestStableVersion, '0.2.42');
      expect(versionCheckResult.newerVersionCount, 2);
    });
  });

  group('claimUpdateCheck', () {
    late SharedPreferencesWithCache prefs;
    final DateTime firstCheck = DateTime.utc(2026, 12, 5, 10);

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(
          allowList: <String>{MPSettingID.Internal_LastUpdateCheckMS.name},
        ),
      );
    });

    Future<bool> claim(DateTime now, {bool ignorePause = false}) {
      return claimUpdateCheck(prefs: prefs, now: now, ignorePause: ignorePause);
    }

    test('checks for new versions at most once every hour', () async {
      final bool first = await claim(firstCheck);
      final bool aMinuteLater = await claim(
        firstCheck.add(const Duration(minutes: 1)),
      );
      final bool almostAnHourLater = await claim(
        firstCheck.add(const Duration(minutes: 59, seconds: 59)),
      );
      final bool anHourLater = await claim(
        firstCheck.add(const Duration(hours: 1)),
      );

      expect(first, isTrue);
      expect(aMinuteLater, isFalse);
      expect(almostAnHourLater, isFalse);
      expect(anHourLater, isTrue);
    });

    test('ignoring the pause always checks', () async {
      await claim(firstCheck);

      final bool again = await claim(
        firstCheck.add(const Duration(minutes: 1)),
        ignorePause: true,
      );

      expect(again, isTrue);
    });
  });

  group('claimNewVersionReport', () {
    late SharedPreferencesWithCache prefs;
    final DateTime firstReport = DateTime.utc(2026, 12, 5, 10);
    final DateTime oneHourLater = firstReport.add(const Duration(hours: 1));

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(
          allowList: <String>{MPSettingID.Internal_LastNewVersionReportMS.name},
        ),
      );
    });

    Future<bool> claim(
      DateTime now, {
      int newerVersionCount = 1,
      bool ignorePause = false,
    }) {
      return claimNewVersionReport(
        prefs: prefs,
        now: now,
        newerVersionCount: newerVersionCount,
        ignorePause: ignorePause,
      );
    }

    test('reports a new version at most once every 24 hours', () async {
      final bool first = await claim(firstReport);
      final bool hourLater = await claim(oneHourLater);
      final bool almostADayLater = await claim(
        firstReport.add(const Duration(hours: 23, minutes: 59)),
      );
      final bool aDayLater = await claim(
        firstReport.add(const Duration(hours: 24)),
      );

      expect(first, isTrue);
      expect(hourLater, isFalse);
      expect(almostADayLater, isFalse);
      expect(aDayLater, isTrue);
    });

    test('three newer versions still respect the pause', () async {
      await claim(firstReport);

      expect(await claim(oneHourLater, newerVersionCount: 3), isFalse);
    });

    test('more than three newer versions are reported every time', () async {
      await claim(firstReport);

      expect(await claim(oneHourLater, newerVersionCount: 4), isTrue);
    });

    test('ignoring the pause always reports', () async {
      await claim(firstReport);

      expect(await claim(oneHourLater, ignorePause: true), isTrue);
    });
  });

  group('claimUpdateCheckFailureReport', () {
    late SharedPreferencesWithCache prefs;
    final DateTime firstFailure = DateTime.utc(2026, 12, 5, 10);

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(
          allowList: <String>{
            MPSettingID.Internal_LastUpdateCheckFailureReportMS.name,
          },
        ),
      );
    });

    Future<bool> claim(DateTime now, {bool ignorePause = false}) {
      return claimUpdateCheckFailureReport(
        prefs: prefs,
        now: now,
        ignorePause: ignorePause,
      );
    }

    test('reports a failure at most once every 24 hours', () async {
      final bool first = await claim(firstFailure);
      final bool oneHourLater = await claim(
        firstFailure.add(const Duration(hours: 1)),
      );
      final bool almostADayLater = await claim(
        firstFailure.add(const Duration(hours: 23, minutes: 59)),
      );
      final bool aDayLater = await claim(
        firstFailure.add(const Duration(hours: 24)),
      );

      expect(first, isTrue);
      expect(oneHourLater, isFalse);
      expect(almostADayLater, isFalse);
      expect(aDayLater, isTrue);
    });

    test('ignoring the pause always reports', () async {
      await claim(firstFailure);

      final bool again = await claim(
        firstFailure.add(const Duration(hours: 1)),
        ignorePause: true,
      );

      expect(again, isTrue);
    });
  });
}
