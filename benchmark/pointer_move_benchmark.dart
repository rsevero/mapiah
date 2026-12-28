// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// Measures how much CPU each thread uses while the mouse pointer moves over a
/// drawing without stopping, with the loupe shown and without it. Only for
/// Linux: it reads the times of the threads in `/proc`. Read _Timing Tests_ in
/// `AGENTS.md` before running it, and don't move the mouse meanwhile:
///
/// `flutter build linux --release -t benchmark/pointer_move_benchmark.dart`
/// `build/linux/x64/release/bundle/mapiah <drawing.th2>`
library;

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/scheduler.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const Duration _measureTime = Duration(seconds: 6);
const Duration _settleTime = Duration(seconds: 2);
const Duration _moveInterval = Duration(milliseconds: 4);
const int _repetitions = 3;

/// The kernel's clock ticks per second in `/proc/<pid>/stat`.
const int _ticksPerSecond = 100;
const int _pointerDevice = 4242;

Future<void> main(List<String> arguments) async {
  WidgetsFlutterBinding.ensureInitialized();

  /// The settings the user has saved are neither read nor changed.
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.empty();

  final MPLocator locator = MPLocator();

  locator.appLocalizations = AppLocalizationsEn();
  await locator.mpSettingsController.initialized;
  locator.mpSettingsController.setBool(
    MPSettingID.Main_TelemetryConsent,
    false,
  );

  final TH2FileEditController controller = locator.mpGeneralController
      .getTH2FileEditController(filename: File(arguments.first).absolute.path);

  await controller.load();
  locator.mpGeneralController.addFileTab(controller.th2File.filename);
  runApp(
    const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: TH2FileTabsPage(),
    ),
  );
  await Future<void>.delayed(_settleTime * 2);

  for (int i = 0; i < _repetitions; i++) {
    for (final bool showLoupe in <bool>[true, false]) {
      locator.mpSettingsController.setBool(
        MPSettingID.TH2Edit_ShowLoupe,
        showLoupe,
      );
      await Future<void>.delayed(_settleTime);
      stdout.writeln('loupe ${showLoupe ? 'on ' : 'off'}: ${await _measure()}');
    }
  }
  exit(0);
}

/// Moves the pointer in circles around the middle of the window and returns
/// the frames per second and the CPU use of the busiest threads.
Future<String> _measure() async {
  final Size size =
      WidgetsBinding.instance.platformDispatcher.views.first.physicalSize /
      WidgetsBinding.instance.platformDispatcher.views.first.devicePixelRatio;
  final Offset center = size.center(Offset.zero);
  final double radius = size.shortestSide / 4;
  final Map<String, int> before = _threadTicks();
  final Stopwatch stopwatch = Stopwatch()..start();
  int frames = 0;
  bool isMeasuring = true;

  void countFrame(List<FrameTiming> timings) => frames += timings.length;

  SchedulerBinding.instance.addTimingsCallback(countFrame);
  while (isMeasuring) {
    final double angle = stopwatch.elapsedMilliseconds / 700;

    GestureBinding.instance.handlePointerEvent(
      PointerHoverEvent(
        device: _pointerDevice,
        kind: PointerDeviceKind.mouse,
        position:
            center + (Offset(math.cos(angle), math.sin(angle * 1.3)) * radius),
      ),
    );
    await Future<void>.delayed(_moveInterval);
    isMeasuring = stopwatch.elapsed < _measureTime;
  }

  final double seconds = stopwatch.elapsedMilliseconds / 1000;
  final Map<String, int> after = _threadTicks();

  SchedulerBinding.instance.removeTimingsCallback(countFrame);

  final List<(String, double)> uses = <(String, double)>[
    for (final MapEntry<String, int> thread in after.entries)
      (
        thread.key,
        ((thread.value - (before[thread.key] ?? 0)) * 100) /
            (_ticksPerSecond * seconds),
      ),
  ]..sort(((String, double) a, (String, double) b) => b.$2.compareTo(a.$2));
  final double total = uses.fold(
    0,
    (double sum, (String, double) use) => sum + use.$2,
  );

  /// The graphics memory, where `nvidia-smi` can tell it.
  String gpuMemory = '';

  try {
    final ProcessResult smi = await Process.run('nvidia-smi', <String>[
      'pmon',
      '-c',
      '1',
      '-s',
      'm',
    ]);

    for (final String line in (smi.stdout as String).split('\n')) {
      final List<String> columns = line.trim().split(RegExp(r'\s+'));

      if ((columns.length > 3) && (columns[1] == '$pid')) {
        gpuMemory = ', graphics memory ${columns[3]} MB';
      }
    }
  } on ProcessException {
    // Without nvidia-smi, only the main memory is reported.
  }

  final int residentMB = ProcessInfo.currentRss ~/ (1024 * 1024);

  return 'memory $residentMB MB$gpuMemory, ${(frames / seconds).toStringAsFixed(0)} frames/s, total '
      '${total.toStringAsFixed(0)}% of a core: ${uses.take(5).map(((String, double) use) => '${use.$1} ${use.$2.toStringAsFixed(0)}%').join(', ')}';
}

/// The CPU ticks used by each thread, by its name and ID.
Map<String, int> _threadTicks() {
  final Map<String, int> ticks = <String, int>{};

  for (final FileSystemEntity thread in Directory(
    '/proc/self/task',
  ).listSync()) {
    try {
      final String stat = File('${thread.path}/stat').readAsStringSync();
      final int nameEnd = stat.lastIndexOf(')');
      final String name = stat.substring(stat.indexOf('(') + 1, nameEnd);
      final List<String> fields = stat.substring(nameEnd + 2).split(' ');

      ticks['$name/${thread.path.split('/').last}'] =
          int.parse(fields[11]) + int.parse(fields[12]);
    } on FileSystemException {
      // The thread ended after it was listed: it has nothing to report.
      continue;
    }
  }

  return ticks;
}
