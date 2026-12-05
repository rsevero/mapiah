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

  group('fetchReleasesSummaryRespectingCheckPause', () {
    late SharedPreferencesWithCache prefs;
    final DateTime firstAttempt = DateTime.utc(2026, 12, 5, 10);
    final DateTime oneHourLater = firstAttempt.add(const Duration(hours: 1));
    final List<dynamic> summary = <dynamic>[
      <String, dynamic>{'name': 'v0.2.42'},
    ];

    setUp(() async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      prefs = await SharedPreferencesWithCache.create(
        cacheOptions: SharedPreferencesWithCacheOptions(
          allowList: <String>{
            MPSettingID.Internal_LastNewVersionCheckMS.name,
            MPSettingID.Internal_LastCheckNumberOfNewerVersions.name,
            MPSettingID.Internal_LastUpdateCheckFailureReportMS.name,
          },
        ),
      );
    });

    Future<MPReleasesSummaryFetch> attempt({
      required DateTime now,
      required List<dynamic>? answer,
      required List<int> fetchCalls,
    }) {
      return fetchReleasesSummaryRespectingCheckPause(
        prefs: prefs,
        now: now,
        ignoreCheckPause: false,
        fetchReleasesSummary: () async {
          fetchCalls.add(1);
          return answer;
        },
      );
    }

    test('a check without answer does not pause the next check', () async {
      final List<int> fetchCalls = <int>[];

      final MPReleasesSummaryFetch failed = await attempt(
        now: firstAttempt,
        answer: null,
        fetchCalls: fetchCalls,
      );
      final MPReleasesSummaryFetch retried = await attempt(
        now: oneHourLater,
        answer: summary,
        fetchCalls: fetchCalls,
      );

      expect(failed.status, MPReleasesSummaryFetchStatus.noAnswer);
      expect(retried.status, MPReleasesSummaryFetchStatus.fetched);
      expect(retried.summary, summary);
      expect(fetchCalls.length, 2);
    });

    test(
      'a check with an empty summary does not pause the next check',
      () async {
        final List<int> fetchCalls = <int>[];

        final MPReleasesSummaryFetch failed = await attempt(
          now: firstAttempt,
          answer: <dynamic>[],
          fetchCalls: fetchCalls,
        );
        final MPReleasesSummaryFetch retried = await attempt(
          now: oneHourLater,
          answer: summary,
          fetchCalls: fetchCalls,
        );

        expect(failed.status, MPReleasesSummaryFetchStatus.emptySummary);
        expect(retried.status, MPReleasesSummaryFetchStatus.fetched);
        expect(fetchCalls.length, 2);
      },
    );

    test('a successful check pauses checks for 24 hours', () async {
      final List<int> fetchCalls = <int>[];

      await attempt(now: firstAttempt, answer: summary, fetchCalls: fetchCalls);
      final MPReleasesSummaryFetch paused = await attempt(
        now: oneHourLater,
        answer: summary,
        fetchCalls: fetchCalls,
      );
      final MPReleasesSummaryFetch afterPause = await attempt(
        now: firstAttempt.add(const Duration(hours: 25)),
        answer: summary,
        fetchCalls: fetchCalls,
      );

      expect(paused.status, MPReleasesSummaryFetchStatus.skipped);
      expect(afterPause.status, MPReleasesSummaryFetchStatus.fetched);
      expect(fetchCalls.length, 2);
    });

    test('many newer versions ignore the pause', () async {
      final List<int> fetchCalls = <int>[];

      await attempt(now: firstAttempt, answer: summary, fetchCalls: fetchCalls);
      await prefs.setInt(
        MPSettingID.Internal_LastCheckNumberOfNewerVersions.name,
        4,
      );
      final MPReleasesSummaryFetch next = await attempt(
        now: oneHourLater,
        answer: summary,
        fetchCalls: fetchCalls,
      );

      expect(next.status, MPReleasesSummaryFetchStatus.fetched);
      expect(fetchCalls.length, 2);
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
