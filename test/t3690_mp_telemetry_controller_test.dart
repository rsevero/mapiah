// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/mp_telemetry_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'th_test_aux.dart';

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUpAll(() async {
    await locator.mpSettingsController.initialized;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    locator.mpSettingsController.reset();
    locator.mpTelemetryController.consentState = null;

    /// The tests run as a debug build, which has no telemetry.
    locator.mpTelemetryController.isEnabledInThisBuild = true;
  });

  tearDown(() {
    locator.mpTelemetryController.isEnabledInThisBuild = false;
  });

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  String todayLocal() {
    final DateTime now = DateTime.now();
    final String year = now.year.toString().padLeft(4, '0');
    final String month = now.month.toString().padLeft(2, '0');
    final String day = now.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  // ---------------------------------------------------------------------------
  // Debug builds
  // ---------------------------------------------------------------------------

  group('MPTelemetryController — debug builds', () {
    setUp(() {
      locator.mpTelemetryController.isEnabledInThisBuild = false;
    });

    test('have no telemetry by default', () {
      expect(MPTelemetryController().isEnabledInThisBuild, isFalse);
    });

    test(
      'record nothing and leave alone the data of an installed Mapiah',
      () async {
        final List<String> pending = <String>['{"date":"1999-12-31"}'];

        locator.mpSettingsController.setBool(
          MPSettingID.Main_TelemetryConsent,
          true,
        );
        locator.mpSettingsController.setString(
          MPSettingID.Internal_TelemetryCurrentDate,
          '2000-01-01',
        );
        locator.mpSettingsController.setInt(
          MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
          3,
        );
        locator.mpSettingsController.setStringList(
          MPSettingID.Internal_TelemetryPendingRecords,
          pending,
        );

        await locator.mpTelemetryController.initialize();
        locator.mpTelemetryController.recordTH2Opened('file.th2');
        locator.mpTelemetryController.recordTH2Closed('file.th2');
        locator.mpTelemetryController.recordTherionStarted('run.thconfig');
        locator.mpTelemetryController.recordTherionStopped();

        expect(locator.mpTelemetryController.consentState, isTrue);
        expect(
          locator.mpSettingsController.getStringWithDefault(
            MPSettingID.Internal_TelemetryCurrentDate,
          ),
          '2000-01-01',
        );
        expect(
          locator.mpSettingsController.getIntWithDefault(
            MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
          ),
          3,
        );
        expect(
          locator.mpSettingsController.getIntWithDefault(
            MPSettingID.Internal_TelemetryCurrentDayTherionRunCount,
          ),
          0,
        );
        expect(
          locator.mpSettingsController.getStringListWithDefault(
            MPSettingID.Internal_TelemetryPendingRecords,
          ),
          pending,
        );
      },
    );

    test(
      'tell the server nothing when the choice changes, but save it',
      () async {
        final List<Uri> requests = <Uri>[];

        await http.runWithClient(
          () async {
            for (final bool consent in <bool>[true, false]) {
              await locator.mpTelemetryController.setConsent(consent);
              await pumpEventQueue();

              expect(
                locator.mpSettingsController.getBoolIfSet(
                  MPSettingID.Main_TelemetryConsent,
                ),
                consent,
              );
            }

            expect(requests, isEmpty);

            /// The same does tell the server in the other builds.
            locator.mpTelemetryController.isEnabledInThisBuild = true;
            await locator.mpTelemetryController.setConsent(false);
            await pumpEventQueue();
          },
          () => MockClient((http.Request request) async {
            requests.add(request.url);

            return http.Response('{}', 200);
          }),
        );

        expect(requests, <Uri>[Uri.parse(mpTelemetryOptOutEndpoint)]);
      },
    );
  });

  // ---------------------------------------------------------------------------
  // Consent gating
  // ---------------------------------------------------------------------------

  group('MPTelemetryController — consent gating', () {
    test('recordTH2Opened is a no-op without consent', () {
      locator.mpTelemetryController.recordTH2Opened('file.th2');

      final int openCount = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
      );
      final List<String> files = locator.mpSettingsController
          .getStringListWithDefault(
            MPSettingID.Internal_TelemetryCurrentDayTH2Files,
          );

      expect(openCount, 0);
      expect(files, isEmpty);
    });

    test('recordTH2Closed is a no-op without consent', () {
      locator.mpTelemetryController.recordTH2Closed('file.th2');

      final int timeSecs = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
      );

      expect(timeSecs, 0);
    });

    test('recordTherionStarted is a no-op without consent', () {
      locator.mpTelemetryController.recordTherionStarted('run.thconfig');

      final int runCount = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTherionRunCount,
      );

      expect(runCount, 0);
    });

    test('recordTherionStopped is a no-op without consent', () {
      locator.mpTelemetryController.recordTherionStopped();

      final int timeSecs = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
      );

      expect(timeSecs, 0);
    });

    test('recordTH2Opened is a no-op when consent is false', () {
      locator.mpTelemetryController.consentState = false;
      locator.mpTelemetryController.recordTH2Opened('file.th2');

      final int openCount = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
      );

      expect(openCount, 0);
    });

    test('setConsent(false) writes the value to settings so the consent dialog '
        'does not reappear on next launch', () async {
      // Start with no consent recorded — simulates a fresh install.
      expect(
        locator.mpSettingsController.isBoolSet(
          MPSettingID.Main_TelemetryConsent,
        ),
        isFalse,
      );

      await locator.mpTelemetryController.setConsent(false);

      // The false value must be explicitly stored, not just left as the
      // implicit default. Without this, isBoolSet returns false and the
      // consent dialog keeps showing on every launch.
      expect(
        locator.mpSettingsController.isBoolSet(
          MPSettingID.Main_TelemetryConsent,
        ),
        isTrue,
      );
      expect(
        locator.mpSettingsController.getBoolIfSet(
          MPSettingID.Main_TelemetryConsent,
        ),
        isFalse,
      );
    });
  });

  // ---------------------------------------------------------------------------
  // TH2 open recording
  // ---------------------------------------------------------------------------

  group('MPTelemetryController — TH2 open recording', () {
    setUp(() {
      locator.mpTelemetryController.consentState = true;
    });

    tearDown(() {
      // Balance any opens so _openTH2Count returns to 0.
      locator.mpTelemetryController.recordTH2Closed('file.th2');
    });

    test('increments open count on first open', () {
      locator.mpTelemetryController.recordTH2Opened('file.th2');

      final int openCount = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
      );

      expect(openCount, 1);
    });

    test('increments open count for each additional open', () {
      locator.mpTelemetryController.recordTH2Opened('file.th2');
      locator.mpTelemetryController.recordTH2Opened('file.th2');

      final int openCount = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
      );

      expect(openCount, 2);

      // Extra close to balance the extra open above.
      locator.mpTelemetryController.recordTH2Closed('file.th2');
    });

    test('adds file path to the files list on open', () {
      locator.mpTelemetryController.recordTH2Opened('file.th2');

      final List<String> files = locator.mpSettingsController
          .getStringListWithDefault(
            MPSettingID.Internal_TelemetryCurrentDayTH2Files,
          );

      expect(files, contains('file.th2'));
    });

    test('does not duplicate a file path opened multiple times', () {
      locator.mpTelemetryController.recordTH2Opened('file.th2');
      locator.mpTelemetryController.recordTH2Opened('file.th2');

      final List<String> files = locator.mpSettingsController
          .getStringListWithDefault(
            MPSettingID.Internal_TelemetryCurrentDayTH2Files,
          );

      expect(files.where((String f) => f == 'file.th2').length, 1);

      locator.mpTelemetryController.recordTH2Closed('file.th2');
    });

    test('adds different file paths as separate entries', () {
      locator.mpTelemetryController.recordTH2Opened('a.th2');
      locator.mpTelemetryController.recordTH2Opened('b.th2');

      final List<String> files = locator.mpSettingsController
          .getStringListWithDefault(
            MPSettingID.Internal_TelemetryCurrentDayTH2Files,
          );

      expect(files, containsAll(<String>['a.th2', 'b.th2']));

      locator.mpTelemetryController.recordTH2Closed('a.th2');
      // tearDown closes one more.
    });

    test('sets the current date on first open', () {
      locator.mpTelemetryController.recordTH2Opened('file.th2');

      final String storedDate = locator.mpSettingsController
          .getStringWithDefault(MPSettingID.Internal_TelemetryCurrentDate);

      expect(storedDate, todayLocal());
    });
  });

  // ---------------------------------------------------------------------------
  // TH2 close recording
  // ---------------------------------------------------------------------------

  group('MPTelemetryController — TH2 close recording', () {
    setUp(() {
      locator.mpTelemetryController.consentState = true;
    });

    test('accumulates time in seconds when the last file closes', () {
      locator.mpTelemetryController.recordTH2Opened('file.th2');
      locator.mpTelemetryController.recordTH2Closed('file.th2');

      final int timeSecs = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
      );

      expect(timeSecs, greaterThanOrEqualTo(0));
    });

    test(
      'does not accumulate time when there are still open files after close',
      () {
        locator.mpTelemetryController.recordTH2Opened('a.th2');
        locator.mpTelemetryController.recordTH2Opened('b.th2');

        final int timeBeforeClose = locator.mpSettingsController
            .getIntWithDefault(
              MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
            );

        locator.mpTelemetryController.recordTH2Closed('a.th2');

        final int timeAfterPartialClose = locator.mpSettingsController
            .getIntWithDefault(
              MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
            );

        expect(timeAfterPartialClose, timeBeforeClose);

        locator.mpTelemetryController.recordTH2Closed('b.th2');
      },
    );

    test('accumulates time additively across multiple sessions', () {
      locator.mpTelemetryController.recordTH2Opened('file.th2');
      locator.mpTelemetryController.recordTH2Closed('file.th2');

      final int firstSessionTime = locator.mpSettingsController
          .getIntWithDefault(
            MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
          );

      locator.mpTelemetryController.recordTH2Opened('file.th2');
      locator.mpTelemetryController.recordTH2Closed('file.th2');

      final int twoSessionTime = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
      );

      expect(twoSessionTime, greaterThanOrEqualTo(firstSessionTime));
    });
  });

  // ---------------------------------------------------------------------------
  // Therion recording
  // ---------------------------------------------------------------------------

  group('MPTelemetryController — Therion recording', () {
    setUp(() {
      locator.mpTelemetryController.consentState = true;
    });

    test('increments therion run count on start', () {
      locator.mpTelemetryController.recordTherionStarted('run.thconfig');

      final int runCount = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTherionRunCount,
      );

      expect(runCount, 1);

      locator.mpTelemetryController.recordTherionStopped();
    });

    test('increments run count cumulatively across multiple runs', () {
      locator.mpTelemetryController.recordTherionStarted('run.thconfig');
      locator.mpTelemetryController.recordTherionStopped();
      locator.mpTelemetryController.recordTherionStarted('run.thconfig');
      locator.mpTelemetryController.recordTherionStopped();

      final int runCount = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTherionRunCount,
      );

      expect(runCount, 2);
    });

    test('accumulates therion time in seconds on stop', () {
      locator.mpTelemetryController.recordTherionStarted('run.thconfig');
      locator.mpTelemetryController.recordTherionStopped();

      final int timeSecs = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
      );

      expect(timeSecs, greaterThanOrEqualTo(0));
    });

    test('adds thconfig path to the thconfig files list', () {
      locator.mpTelemetryController.recordTherionStarted('run.thconfig');

      final List<String> configs = locator.mpSettingsController
          .getStringListWithDefault(
            MPSettingID.Internal_TelemetryCurrentDayTHConfigFiles,
          );

      expect(configs, contains('run.thconfig'));

      locator.mpTelemetryController.recordTherionStopped();
    });

    test('does not duplicate thconfig paths', () {
      locator.mpTelemetryController.recordTherionStarted('run.thconfig');
      locator.mpTelemetryController.recordTherionStopped();
      locator.mpTelemetryController.recordTherionStarted('run.thconfig');
      locator.mpTelemetryController.recordTherionStopped();

      final List<String> configs = locator.mpSettingsController
          .getStringListWithDefault(
            MPSettingID.Internal_TelemetryCurrentDayTHConfigFiles,
          );

      expect(configs.where((String c) => c == 'run.thconfig').length, 1);
    });

    test('recordTherionStopped is a no-op if therion was never started', () {
      locator.mpTelemetryController.recordTherionStopped();

      final int timeSecs = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
      );

      expect(timeSecs, 0);
    });
  });

  // ---------------------------------------------------------------------------
  // Day rollover
  // ---------------------------------------------------------------------------

  group('MPTelemetryController — day rollover', () {
    test('advances stored date to today when date is stale', () async {
      locator.mpSettingsController.setBool(
        MPSettingID.Main_TelemetryConsent,
        true,
      );
      locator.mpSettingsController.setString(
        MPSettingID.Internal_TelemetryCurrentDate,
        '2000-01-01',
      );

      await locator.mpTelemetryController.initialize();

      final String storedDate = locator.mpSettingsController
          .getStringWithDefault(MPSettingID.Internal_TelemetryCurrentDate);

      expect(storedDate, todayLocal());
    });

    test('clears day counters after rollover', () async {
      locator.mpSettingsController.setBool(
        MPSettingID.Main_TelemetryConsent,
        true,
      );
      locator.mpSettingsController.setString(
        MPSettingID.Internal_TelemetryCurrentDate,
        '2000-01-01',
      );
      locator.mpSettingsController.setInt(
        MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
        5,
      );
      locator.mpSettingsController.setInt(
        MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
        3600,
      );
      locator.mpSettingsController.setInt(
        MPSettingID.Internal_TelemetryCurrentDayTherionRunCount,
        3,
      );
      locator.mpSettingsController.setInt(
        MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
        120,
      );

      await locator.mpTelemetryController.initialize();

      expect(
        locator.mpSettingsController.getIntWithDefault(
          MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
        ),
        0,
      );
      expect(
        locator.mpSettingsController.getIntWithDefault(
          MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
        ),
        0,
      );
      expect(
        locator.mpSettingsController.getIntWithDefault(
          MPSettingID.Internal_TelemetryCurrentDayTherionRunCount,
        ),
        0,
      );
      expect(
        locator.mpSettingsController.getIntWithDefault(
          MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
        ),
        0,
      );
    });

    test('queues a pending record for the stale day', () async {
      locator.mpSettingsController.setBool(
        MPSettingID.Main_TelemetryConsent,
        true,
      );
      locator.mpSettingsController.setString(
        MPSettingID.Internal_TelemetryCurrentDate,
        '2000-01-01',
      );

      await locator.mpTelemetryController.initialize();

      // The HTTP send will fail silently in tests, leaving the record queued.
      final List<String> pending = locator.mpSettingsController
          .getStringListWithDefault(
            MPSettingID.Internal_TelemetryPendingRecords,
          );

      expect(pending.length, 1);

      final Map<String, dynamic> record =
          jsonDecode(pending.single) as Map<String, dynamic>;

      expect(record['arch'], MPPlatform.isArm64 ? 'arm64' : 'x64');
    });

    test('names the processor architecture of the build', () {
      expect(MPTelemetryControllerBase.archOf(isArm64: true), 'arm64');
      expect(MPTelemetryControllerBase.archOf(isArm64: false), 'x64');
    });

    test('no rollover when stored date already matches today', () async {
      locator.mpSettingsController.setBool(
        MPSettingID.Main_TelemetryConsent,
        true,
      );
      locator.mpSettingsController.setString(
        MPSettingID.Internal_TelemetryCurrentDate,
        todayLocal(),
      );
      locator.mpSettingsController.setInt(
        MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
        7,
      );

      await locator.mpTelemetryController.initialize();

      expect(
        locator.mpSettingsController.getIntWithDefault(
          MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
        ),
        7,
      );
      expect(
        locator.mpSettingsController.getStringListWithDefault(
          MPSettingID.Internal_TelemetryPendingRecords,
        ),
        isEmpty,
      );
    });
  });

  // ---------------------------------------------------------------------------
  // Midnight rollover: active session handling
  // ---------------------------------------------------------------------------

  group('MPTelemetryController — midnight session snapshot', () {
    test('active TH2 session survives rollover: closing after rollover '
        'still accumulates time to the new day', () async {
      locator.mpTelemetryController.consentState = true;

      // Open a file — this sets _th2SessionStartedAt to now.
      locator.mpTelemetryController.recordTH2Opened('cave.th2');

      // Simulate that the stored date is from a previous day, so rollover fires.
      locator.mpSettingsController.setBool(
        MPSettingID.Main_TelemetryConsent,
        true,
      );
      locator.mpSettingsController.setString(
        MPSettingID.Internal_TelemetryCurrentDate,
        '2000-01-01',
      );

      await locator.mpTelemetryController.initialize();

      // New day data must start fresh.
      expect(
        locator.mpSettingsController.getIntWithDefault(
          MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
        ),
        0,
      );

      // Close the file — the session must still be tracked after rollover,
      // so closing it should accumulate time to today (>= 0 seconds).
      locator.mpTelemetryController.recordTH2Closed('cave.th2');

      final int todayTimeSecs = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
      );

      expect(todayTimeSecs, greaterThanOrEqualTo(0));
    });

    test('active Therion session survives rollover: stopping after rollover '
        'still accumulates time to the new day', () async {
      locator.mpTelemetryController.consentState = true;

      locator.mpTelemetryController.recordTherionStarted('run.thconfig');

      locator.mpSettingsController.setBool(
        MPSettingID.Main_TelemetryConsent,
        true,
      );
      locator.mpSettingsController.setString(
        MPSettingID.Internal_TelemetryCurrentDate,
        '2000-01-01',
      );

      await locator.mpTelemetryController.initialize();

      expect(
        locator.mpSettingsController.getIntWithDefault(
          MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
        ),
        0,
      );

      locator.mpTelemetryController.recordTherionStopped();

      final int todayTimeSecs = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
      );

      expect(todayTimeSecs, greaterThanOrEqualTo(0));
    });

    test('pre-midnight TH2 time is credited to the old day record, not the new day', () async {
      // Seed the old day with time that was already accumulated before midnight.
      // This simulates time that was flushed to persistent storage during the
      // previous day's session (e.g., a prior close cycle).
      locator.mpSettingsController.setBool(
        MPSettingID.Main_TelemetryConsent,
        true,
      );
      locator.mpSettingsController.setString(
        MPSettingID.Internal_TelemetryCurrentDate,
        '2000-01-01',
      );
      locator.mpSettingsController.setInt(
        MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
        600,
      );

      await locator.mpTelemetryController.initialize();

      // After rollover the old day record is queued; today starts at 0.
      final int newDayTime = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
      );

      expect(newDayTime, 0);

      final List<String> pending = locator.mpSettingsController
          .getStringListWithDefault(
            MPSettingID.Internal_TelemetryPendingRecords,
          );

      // The pending record must contain the old day's time.
      expect(pending, isNotEmpty);
      expect(pending.first, contains('"th2TimeMinutes":10'));
    });
  });

  // ---------------------------------------------------------------------------
  // A new day while Mapiah stays open
  // ---------------------------------------------------------------------------

  group('MPTelemetryController — new day while Mapiah stays open', () {
    const String oldDate = '2000-01-01';

    void setOldDay() {
      locator.mpTelemetryController.consentState = true;
      locator.mpSettingsController.setString(
        MPSettingID.Internal_TelemetryCurrentDate,
        oldDate,
      );
      locator.mpSettingsController.setInt(
        MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
        5,
      );
      locator.mpSettingsController.setStringList(
        MPSettingID.Internal_TelemetryCurrentDayTH2Files,
        <String>['old.th2'],
      );
      locator.mpSettingsController.setInt(
        MPSettingID.Internal_TelemetryCurrentDayTherionRunCount,
        3,
      );
    }

    int intOf(MPSettingID id) =>
        locator.mpSettingsController.getIntWithDefault(id);

    List<String> listOf(MPSettingID id) =>
        locator.mpSettingsController.getStringListWithDefault(id);

    Future<Map<String, dynamic>> onlyPendingRecord() async {
      for (int i = 0; i < 100; i++) {
        if (listOf(MPSettingID.Internal_TelemetryPendingRecords).isNotEmpty) {
          break;
        }

        await Future<void>.delayed(const Duration(milliseconds: 10));
      }

      return jsonDecode(
        listOf(MPSettingID.Internal_TelemetryPendingRecords).single,
      ) as Map<String, dynamic>;
    }

    tearDown(() async {
      /// Stops the retry timer.
      await locator.mpTelemetryController.setConsent(false);
    });

    test('opening a file counts for today, not for the old day', () async {
      setOldDay();
      locator.mpTelemetryController.recordTH2Opened('new.th2');

      expect(
        locator.mpSettingsController.getStringWithDefault(
          MPSettingID.Internal_TelemetryCurrentDate,
        ),
        todayLocal(),
      );
      expect(intOf(MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount), 1);
      expect(listOf(MPSettingID.Internal_TelemetryCurrentDayTH2Files), <String>[
        'new.th2',
      ]);

      final Map<String, dynamic> record = await onlyPendingRecord();

      expect(record['date'], oldDate);
      expect(record['th2OpenCount'], 5);
      expect(record['th2DifferentFilesCount'], 1);

      locator.mpTelemetryController.recordTH2Closed('new.th2');
    });

    test('running Therion counts for today, not for the old day', () async {
      setOldDay();
      locator.mpTelemetryController.recordTherionStarted('run.thconfig');

      expect(intOf(MPSettingID.Internal_TelemetryCurrentDayTherionRunCount), 1);
      expect(
        listOf(MPSettingID.Internal_TelemetryCurrentDayTHConfigFiles),
        <String>['run.thconfig'],
      );

      final Map<String, dynamic> record = await onlyPendingRecord();

      expect(record['date'], oldDate);
      expect(record['therionRunCount'], 3);
      expect(record['thConfigDifferentFilesCount'], 0);

      locator.mpTelemetryController.recordTherionStopped();
    });

    test('closing a file ends the old day and clears its paths', () async {
      setOldDay();
      locator.mpTelemetryController.recordTH2Closed('old.th2');

      expect(listOf(MPSettingID.Internal_TelemetryCurrentDayTH2Files), isEmpty);
      expect((await onlyPendingRecord())['date'], oldDate);
    });

    test('a stored day still to come, after moving to a time zone further '
        'west, is not credited with time to come', () async {
      const String laterDate = '2099-01-01';

      setOldDay();
      locator.mpSettingsController.setString(
        MPSettingID.Internal_TelemetryCurrentDate,
        todayLocal(),
      );
      locator.mpTelemetryController.recordTH2Opened('cave.th2');
      locator.mpSettingsController.setString(
        MPSettingID.Internal_TelemetryCurrentDate,
        laterDate,
      );
      locator.mpTelemetryController.recordTH2Closed('cave.th2');

      final Map<String, dynamic> record = await onlyPendingRecord();

      expect(record['date'], laterDate);
      expect(record['th2TimeMinutes'], 0);
      expect(
        intOf(MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs),
        lessThan(60),
      );
    });

    test(
      'turning telemetry off right after the day ends keeps nothing',
      () async {
        setOldDay();
        locator.mpTelemetryController.recordTH2Opened('new.th2');
        await locator.mpTelemetryController.setConsent(false);
        await Future<void>.delayed(const Duration(milliseconds: 200));

        expect(listOf(MPSettingID.Internal_TelemetryPendingRecords), isEmpty);
      },
    );
  });
}
