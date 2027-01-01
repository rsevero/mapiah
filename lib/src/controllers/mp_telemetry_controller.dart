// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:mapiah/src/auxiliary/mp_build_description.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_platform.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mobx/mobx.dart';
import 'package:package_info_plus/package_info_plus.dart';

part 'mp_telemetry_controller.g.dart';

class MPTelemetryController = MPTelemetryControllerBase
    with _$MPTelemetryController;

abstract class MPTelemetryControllerBase with Store {
  @observable
  bool? consentState;

  /// Whether this build records and sends telemetry. Debug builds don't, so the
  /// work of Mapiah's developers isn't counted as use. They only save the
  /// user's choice, and leave alone the data of an installed Mapiah, which
  /// shares its settings with them.
  @visibleForTesting
  bool isEnabledInThisBuild = !kDebugMode || mpDebugTelemetryInDebugBuilds;

  // In-memory state — not persisted.
  Timer? _retryTimer;
  int _openTH2Count = 0;
  DateTime? _th2SessionStartedAt;
  DateTime? _therionStartedAt;
  bool _isSending = false;

  bool get _isActive => isEnabledInThisBuild && (consentState == true);

  Future<void> initialize() async {
    final MPLocator locator = MPLocator();
    final bool? consent = locator.mpSettingsController.getBoolIfSet(
      MPSettingID.Main_TelemetryConsent,
    );

    consentState = consent;

    if (mpDebugTelemetryVerbose) {
      locator.mpLog.d('[Telemetry] initialize: consentState=$consentState');
    }

    if (_isActive) {
      await _tryRolloverAndSend();
      _startRetryTimerIfNeeded();
    }
  }

  @action
  Future<void> setConsent(bool value) async {
    final MPLocator locator = MPLocator();

    consentState = value;
    locator.mpSettingsController.setBool(
      MPSettingID.Main_TelemetryConsent,
      value,
    );

    if (mpDebugTelemetryVerbose) {
      locator.mpLog.d('[Telemetry] setConsent: value=$value');
    }

    if (!value) {
      _cancelRetryTimer();
      _clearLocalData();

      if (isEnabledInThisBuild) {
        unawaited(_sendOptOut());
      }
    } else if (isEnabledInThisBuild) {
      unawaited(_sendOptIn());
      await _tryRolloverAndSend();
      _startRetryTimerIfNeeded();
    }
  }

  void recordTH2Opened(String filePath) {
    if (!_isActive) {
      return;
    }

    final MPLocator locator = MPLocator();

    _startNewDayIfNeeded(locator);
    _openTH2Count++;

    if (_openTH2Count == 1) {
      _th2SessionStartedAt = DateTime.now().toUtc();
    }

    if (mpDebugTelemetryVerbose) {
      locator.mpLog.d(
        '[Telemetry] recordTH2Opened: file=$filePath openCount=$_openTH2Count',
      );
    }

    final int currentCount = locator.mpSettingsController.getIntWithDefault(
      MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
    );

    locator.mpSettingsController.setInt(
      MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
      currentCount + 1,
    );

    final List<String> currentFiles = locator.mpSettingsController
        .getStringListWithDefault(
          MPSettingID.Internal_TelemetryCurrentDayTH2Files,
        );

    if (!currentFiles.contains(filePath)) {
      locator.mpSettingsController.setStringList(
        MPSettingID.Internal_TelemetryCurrentDayTH2Files,
        List<String>.from(currentFiles)..add(filePath),
      );
    }
  }

  void recordTH2Closed(String filePath) {
    if (!_isActive) {
      return;
    }

    final MPLocator locator = MPLocator();

    _startNewDayIfNeeded(locator);

    if (_openTH2Count > 0) {
      _openTH2Count--;
    }

    if ((_openTH2Count == 0) && (_th2SessionStartedAt != null)) {
      final int elapsedSecs = DateTime.now()
          .toUtc()
          .difference(_th2SessionStartedAt!)
          .inSeconds;

      _th2SessionStartedAt = null;

      final int currentSecs = locator.mpSettingsController.getIntWithDefault(
        MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
      );

      locator.mpSettingsController.setInt(
        MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
        currentSecs + elapsedSecs,
      );

      if (mpDebugTelemetryVerbose) {
        locator.mpLog.d(
          '[Telemetry] recordTH2Closed: file=$filePath elapsed=${elapsedSecs}s totalSecs=${currentSecs + elapsedSecs}',
        );
      }
    } else {
      if (mpDebugTelemetryVerbose) {
        locator.mpLog.d(
          '[Telemetry] recordTH2Closed: file=$filePath openCount=$_openTH2Count (session still active)',
        );
      }
    }
  }

  void recordTHConfigOpened(String thConfigPath) {
    if (!_isActive) {
      return;
    }

    final MPLocator locator = MPLocator();

    _startNewDayIfNeeded(locator);

    final List<String> currentFiles = locator.mpSettingsController
        .getStringListWithDefault(
          MPSettingID.Internal_TelemetryCurrentDayTHConfigFiles,
        );

    if (!currentFiles.contains(thConfigPath)) {
      locator.mpSettingsController.setStringList(
        MPSettingID.Internal_TelemetryCurrentDayTHConfigFiles,
        List<String>.from(currentFiles)..add(thConfigPath),
      );
    }
  }

  void recordTherionStarted(String thConfigPath) {
    if (!_isActive) {
      return;
    }

    final MPLocator locator = MPLocator();

    _startNewDayIfNeeded(locator);
    _therionStartedAt = DateTime.now().toUtc();

    final int currentCount = locator.mpSettingsController.getIntWithDefault(
      MPSettingID.Internal_TelemetryCurrentDayTherionRunCount,
    );

    locator.mpSettingsController.setInt(
      MPSettingID.Internal_TelemetryCurrentDayTherionRunCount,
      currentCount + 1,
    );

    if (mpDebugTelemetryVerbose) {
      locator.mpLog.d(
        '[Telemetry] recordTherionStarted: config=$thConfigPath runCount=${currentCount + 1}',
      );
    }

    recordTHConfigOpened(thConfigPath);
  }

  void recordTherionStopped() {
    if (!_isActive || (_therionStartedAt == null)) {
      return;
    }

    final MPLocator locator = MPLocator();

    _startNewDayIfNeeded(locator);

    final int elapsedSecs = DateTime.now()
        .toUtc()
        .difference(_therionStartedAt!)
        .inSeconds;

    _therionStartedAt = null;

    final int currentSecs = locator.mpSettingsController.getIntWithDefault(
      MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
    );

    locator.mpSettingsController.setInt(
      MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
      currentSecs + elapsedSecs,
    );

    if (mpDebugTelemetryVerbose) {
      locator.mpLog.d(
        '[Telemetry] recordTherionStopped: elapsed=${elapsedSecs}s totalSecs=${currentSecs + elapsedSecs}',
      );
    }
  }

  Future<void> _tryRolloverAndSend() async {
    if (!_isActive) {
      return;
    }

    final MPLocator locator = MPLocator();
    final Map<String, dynamic>? endedDay = _rollOverDay(locator);

    if (endedDay != null) {
      await _queueRecord(endedDay, locator);
    }

    await _sendPendingRecords(locator);
  }

  /// Ends the stored day if it is over, before something of today is recorded,
  /// so it isn't counted in the day that ended.
  void _startNewDayIfNeeded(MPLocator locator) {
    final Map<String, dynamic>? endedDay = _rollOverDay(locator);

    if (endedDay != null) {
      unawaited(_queueAndSend(endedDay, locator));
    }
  }

  Future<void> _queueAndSend(
    Map<String, dynamic> endedDay,
    MPLocator locator,
  ) async {
    await _queueRecord(endedDay, locator);
    await _sendPendingRecords(locator);

    if (_isActive) {
      _startRetryTimerIfNeeded();
    }
  }

  /// Makes today the current day, in local time, so a record is a day of the
  /// user. When another day was stored, clears its data and returns its usage;
  /// otherwise returns null.
  ///
  /// It is synchronous so nothing can be recorded between reading the data of
  /// the day that ended and clearing it.
  Map<String, dynamic>? _rollOverDay(MPLocator locator) {
    final String today = mpDebugTelemetryOverrideDate.isNotEmpty
        ? mpDebugTelemetryOverrideDate
        : _dateString(DateTime.now());
    final String storedDate = locator.mpSettingsController.getStringWithDefault(
      MPSettingID.Internal_TelemetryCurrentDate,
    );

    if (storedDate == today) {
      return null;
    }

    Map<String, dynamic>? endedDay;

    if (storedDate.isNotEmpty) {
      if (mpDebugTelemetryVerbose) {
        locator.mpLog.d('[Telemetry] Rolling over $storedDate → $today');
      }

      _splitActiveSessions(storedDate, locator);
      endedDay = _usageOfCurrentDay(storedDate, locator);
      _clearCurrentDayData(locator);
    }

    locator.mpSettingsController.setString(
      MPSettingID.Internal_TelemetryCurrentDate,
      today,
    );

    return endedDay;
  }

  /// Credits to [storedDate] the time of the active sessions up to its end,
  /// and makes them start again today, so the rest counts for today.
  void _splitActiveSessions(String storedDate, MPLocator locator) {
    final DateTime now = DateTime.now();
    final DateTime todayStart = DateTime(now.year, now.month, now.day);
    final DateTime? storedDayStart = DateTime.tryParse(storedDate);
    final DateTime storedDayEnd = (storedDayStart == null)
        ? todayStart
        : DateTime(
            storedDayStart.year,
            storedDayStart.month,
            storedDayStart.day + 1,
          );

    /// The stored day may not be over yet: the local date goes back when the
    /// computer moves to a time zone further west.
    final DateTime creditEnd = storedDayEnd.isBefore(now) ? storedDayEnd : now;
    final DateTime restart = creditEnd.isAfter(todayStart)
        ? creditEnd
        : todayStart;

    DateTime? split(DateTime? startedAt, MPSettingID timeID) {
      if (startedAt == null) {
        return null;
      }

      if (startedAt.isBefore(creditEnd)) {
        locator.mpSettingsController.setInt(
          timeID,
          locator.mpSettingsController.getIntWithDefault(timeID) +
              creditEnd.difference(startedAt).inSeconds,
        );
      }

      return startedAt.isBefore(restart) ? restart.toUtc() : startedAt;
    }

    _th2SessionStartedAt = split(
      _th2SessionStartedAt,
      MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
    );
    _therionStartedAt = split(
      _therionStartedAt,
      MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
    );
  }

  /// Adds to the records waiting to be sent the one of a day that ended.
  Future<void> _queueRecord(
    Map<String, dynamic> endedDay,
    MPLocator locator,
  ) async {
    final String encoded = jsonEncode(await _buildAggregatedRecord(endedDay));

    /// The user may have turned telemetry off meanwhile, which deletes all the
    /// data.
    if (!_isActive) {
      return;
    }

    if (mpDebugTelemetryVerbose) {
      locator.mpLog.d('[Telemetry] Aggregated record: $encoded');
    }

    final List<String> pending = locator.mpSettingsController
        .getStringListWithDefault(MPSettingID.Internal_TelemetryPendingRecords);

    locator.mpSettingsController.setStringList(
      MPSettingID.Internal_TelemetryPendingRecords,
      List<String>.from(pending)..add(encoded),
    );
  }

  Future<void> _sendPendingRecords(MPLocator locator) async {
    /// The same records must not be sent twice.
    if (_isSending) {
      return;
    }

    final List<String> pending = locator.mpSettingsController
        .getStringListWithDefault(MPSettingID.Internal_TelemetryPendingRecords);

    if (pending.isEmpty) {
      if (mpDebugTelemetryVerbose) {
        locator.mpLog.d('[Telemetry] _sendPendingRecords: nothing to send.');
      }

      return;
    }

    final List<dynamic> records = pending
        .map((String s) => jsonDecode(s))
        .toList();
    final String body = jsonEncode(<String, dynamic>{'records': records});

    if (mpDebugTelemetryLogOnly) {
      locator.mpLog.d(
        '[Telemetry DEBUG] Would POST to $mpTelemetrySubmitEndpoint:\n$body',
      );
      locator.mpSettingsController.setStringList(
        MPSettingID.Internal_TelemetryPendingRecords,
        const <String>[],
      );
      _cancelRetryTimer();

      return;
    }

    if (mpDebugTelemetryVerbose) {
      locator.mpLog.d(
        '[Telemetry] POSTing ${pending.length} record(s) to $mpTelemetrySubmitEndpoint',
      );
    }

    _isSending = true;

    try {
      final http.Response response = await http
          .post(
            Uri.parse(mpTelemetrySubmitEndpoint),
            headers: <String, String>{
              HttpHeaders.contentTypeHeader: 'application/json',
              mpHttpHeaderAcceptEncoding: mpHttpHeaderAcceptEncodingGzip,
            },
            body: body,
          )
          .timeout(Duration(seconds: mpTelemetryHttpTimeoutSeconds));

      if (mpDebugTelemetryVerbose) {
        locator.mpLog.d('[Telemetry] POST response: ${response.statusCode}');
      }

      if (response.statusCode == mpHttpStatusOk) {
        /// Records queued while sending are kept for the next attempt.
        final List<String> unsent = locator.mpSettingsController
            .getStringListWithDefault(
              MPSettingID.Internal_TelemetryPendingRecords,
            )
            .where((String record) => !pending.contains(record))
            .toList();

        locator.mpSettingsController.setStringList(
          MPSettingID.Internal_TelemetryPendingRecords,
          unsent,
        );

        if (unsent.isEmpty) {
          _cancelRetryTimer();
        }

        if (mpDebugTelemetryVerbose) {
          locator.mpLog.d('[Telemetry] Records sent and cleared.');
        }
      }
    } on Object catch (e) {
      if (mpDebugTelemetryVerbose) {
        locator.mpLog.d('[Telemetry] POST failed: $e');
      }
      // Silently ignore — retry timer will handle the next attempt.
    } finally {
      _isSending = false;
    }
  }

  Future<void> _sendOptIn() async {
    if (mpDebugTelemetryLogOnly) {
      MPLocator().mpLog.d(
        '[Telemetry DEBUG] Would POST to $mpTelemetryOptInEndpoint: {}',
      );

      return;
    }

    if (mpDebugTelemetryVerbose) {
      MPLocator().mpLog.d(
        '[Telemetry] POSTing opt-in to $mpTelemetryOptInEndpoint',
      );
    }

    try {
      final http.Response response = await http
          .post(
            Uri.parse(mpTelemetryOptInEndpoint),
            headers: <String, String>{
              HttpHeaders.contentTypeHeader: 'application/json',
            },
            body: '{}',
          )
          .timeout(Duration(seconds: mpTelemetryHttpTimeoutSeconds));

      if (mpDebugTelemetryVerbose) {
        MPLocator().mpLog.d(
          '[Telemetry] opt-in response: ${response.statusCode}',
        );
      }
    } on Object catch (e) {
      if (mpDebugTelemetryVerbose) {
        MPLocator().mpLog.d('[Telemetry] opt-in POST failed: $e');
      }
      // Silently ignore — opt-in notification is best-effort.
    }
  }

  Future<void> _sendOptOut() async {
    if (mpDebugTelemetryLogOnly) {
      MPLocator().mpLog.d(
        '[Telemetry DEBUG] Would POST to $mpTelemetryOptOutEndpoint: {}',
      );

      return;
    }

    if (mpDebugTelemetryVerbose) {
      MPLocator().mpLog.d(
        '[Telemetry] POSTing opt-out to $mpTelemetryOptOutEndpoint',
      );
    }

    try {
      final http.Response response = await http
          .post(
            Uri.parse(mpTelemetryOptOutEndpoint),
            headers: <String, String>{
              HttpHeaders.contentTypeHeader: 'application/json',
            },
            body: '{}',
          )
          .timeout(Duration(seconds: mpTelemetryHttpTimeoutSeconds));

      if (mpDebugTelemetryVerbose) {
        MPLocator().mpLog.d(
          '[Telemetry] opt-out response: ${response.statusCode}',
        );
      }
    } on Object catch (e) {
      if (mpDebugTelemetryVerbose) {
        MPLocator().mpLog.d('[Telemetry] opt-out POST failed: $e');
      }
      // Silently ignore — opt-out is best-effort.
    }
  }

  void _clearCurrentDayData(MPLocator locator) {
    locator.mpSettingsController.setStringList(
      MPSettingID.Internal_TelemetryCurrentDayTH2Files,
      const <String>[],
    );
    locator.mpSettingsController.setInt(
      MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
      0,
    );
    locator.mpSettingsController.setInt(
      MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
      0,
    );
    locator.mpSettingsController.setStringList(
      MPSettingID.Internal_TelemetryCurrentDayTHConfigFiles,
      const <String>[],
    );
    locator.mpSettingsController.setInt(
      MPSettingID.Internal_TelemetryCurrentDayTherionRunCount,
      0,
    );
    locator.mpSettingsController.setInt(
      MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
      0,
    );
  }

  void _clearLocalData() {
    final MPLocator locator = MPLocator();

    locator.mpSettingsController.setStringList(
      MPSettingID.Internal_TelemetryPendingRecords,
      const <String>[],
    );
    locator.mpSettingsController.setString(
      MPSettingID.Internal_TelemetryCurrentDate,
      '',
    );
    _clearCurrentDayData(locator);
  }

  void _startRetryTimerIfNeeded() {
    final MPLocator locator = MPLocator();
    final List<String> pending = locator.mpSettingsController
        .getStringListWithDefault(MPSettingID.Internal_TelemetryPendingRecords);

    if (pending.isEmpty || (_retryTimer != null)) {
      if (mpDebugTelemetryVerbose) {
        locator.mpLog.d(
          '[Telemetry] _startRetryTimerIfNeeded: skipped '
          '(pending=${pending.length}, timerActive=${_retryTimer != null})',
        );
      }

      return;
    }

    if (mpDebugTelemetryVerbose) {
      locator.mpLog.d(
        '[Telemetry] Starting retry timer (${pending.length} pending record(s), interval=${mpTelemetryRetryIntervalMinutes}min)',
      );
    }

    _retryTimer = Timer.periodic(
      Duration(minutes: mpTelemetryRetryIntervalMinutes),
      (_) => _tryRolloverAndSend(),
    );
  }

  void _cancelRetryTimer() {
    if (mpDebugTelemetryVerbose && (_retryTimer != null)) {
      MPLocator().mpLog.d('[Telemetry] Retry timer cancelled.');
    }

    _retryTimer?.cancel();
    _retryTimer = null;
  }

  /// The usage recorded for [date], the current day: the part of its record
  /// that is read from the settings.
  Map<String, dynamic> _usageOfCurrentDay(String date, MPLocator locator) {
    final List<String> th2Files = locator.mpSettingsController
        .getStringListWithDefault(
          MPSettingID.Internal_TelemetryCurrentDayTH2Files,
        );
    final int th2OpenCount = locator.mpSettingsController.getIntWithDefault(
      MPSettingID.Internal_TelemetryCurrentDayTH2OpenCount,
    );
    final int th2TimeSecs = locator.mpSettingsController.getIntWithDefault(
      MPSettingID.Internal_TelemetryCurrentDayTH2TimeSecs,
    );
    final List<String> thConfigFiles = locator.mpSettingsController
        .getStringListWithDefault(
          MPSettingID.Internal_TelemetryCurrentDayTHConfigFiles,
        );
    final int therionRunCount = locator.mpSettingsController.getIntWithDefault(
      MPSettingID.Internal_TelemetryCurrentDayTherionRunCount,
    );
    final int therionTimeSecs = locator.mpSettingsController.getIntWithDefault(
      MPSettingID.Internal_TelemetryCurrentDayTherionTimeSecs,
    );

    return <String, dynamic>{
      'date': date,
      'th2DifferentFilesCount': th2Files.length,
      'th2OpenCount': th2OpenCount,
      'th2TimeMinutes': th2TimeSecs ~/ 60,
      'thConfigDifferentFilesCount': thConfigFiles.length,
      'therionRunCount': therionRunCount,
      'therionTimeSecs': therionTimeSecs,
    };
  }

  Future<Map<String, dynamic>> _buildAggregatedRecord(
    Map<String, dynamic> usage,
  ) async {
    final Map<String, String> osInfo = await _gatherOSInfo();
    final String mapiahVersion = await _getMapiahVersion();

    final Map<String, dynamic> record = <String, dynamic>{
      ...usage,
      'osType': osInfo['osType']!,
      'osVersion': osInfo['osVersion']!,
      'arch': archOf(isArm64: MPPlatform.isArm64),
      'mapiahVersion': mapiahVersion,
      'buildType': buildTypeOf(MPBuildDescription.currentPackage),
    };

    if (osInfo.containsKey('linuxDistro')) {
      record['linuxDistro'] = osInfo['linuxDistro']!;
    }

    if (osInfo.containsKey('windowManager')) {
      record['windowManager'] = osInfo['windowManager']!;
    }

    return record;
  }

  /// The processor architecture sent for a build of Mapiah, which is for
  /// 64-bit ARM computers when [isArm64] and for Intel and AMD ones otherwise.
  @visibleForTesting
  static String archOf({required bool isArm64}) {
    return isArm64 ? mpTelemetryArchArm64 : mpTelemetryArchX64;
  }

  /// The build type sent for a build made for [package].
  @visibleForTesting
  static String buildTypeOf(MPBuildPackage? package) {
    return switch (package) {
      MPBuildPackage.appImage => mpTelemetryBuildTypeAppImage,
      MPBuildPackage.aur => mpTelemetryBuildTypeAur,
      MPBuildPackage.deb => mpTelemetryBuildTypeDeb,
      MPBuildPackage.flatpak => mpTelemetryBuildTypeFlatpak,
      MPBuildPackage.rpm => mpTelemetryBuildTypeRpm,
      MPBuildPackage.tarball => mpTelemetryBuildTypeTarball,
      MPBuildPackage.macOSDmg ||
      MPBuildPackage.windowsInstaller ||
      null => mpTelemetryBuildTypeOther,
    };
  }

  Future<String> _getMapiahVersion() async {
    try {
      final PackageInfo info = await PackageInfo.fromPlatform();

      return info.version;
    } on Object {
      return 'unknown';
    }
  }

  Future<Map<String, String>> _gatherOSInfo() async {
    final Map<String, String> info = <String, String>{};

    info['osType'] = MPPlatform.operatingSystem;
    info['osVersion'] = MPPlatform.operatingSystemVersion;

    if (MPPlatform.isLinux) {
      final String? distro = await _readLinuxDistro();

      if (distro != null) {
        info['linuxDistro'] = distro;
      }

      final String? wm = _readLinuxWindowManager();

      if (wm != null) {
        info['windowManager'] = wm;
      }
    }

    return info;
  }

  Future<String?> _readLinuxDistro() async {
    try {
      final File osRelease = File('/etc/os-release');

      if (!osRelease.existsSync()) {
        return null;
      }

      final String content = await osRelease.readAsString();

      for (final String line in content.split('\n')) {
        if (line.startsWith('PRETTY_NAME=')) {
          final String value = line.substring('PRETTY_NAME='.length).trim();

          return value.replaceAll('"', '');
        }
      }
    } on Object {
      // Ignore — best effort.
    }

    return null;
  }

  String? _readLinuxWindowManager() {
    final String? wm =
        MPPlatform.environment['XDG_CURRENT_DESKTOP'] ??
        MPPlatform.environment['DESKTOP_SESSION'];

    if ((wm == null) || wm.isEmpty) {
      return null;
    }

    return wm;
  }

  String _dateString(DateTime date) {
    final String year = date.year.toString().padLeft(4, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }
}
