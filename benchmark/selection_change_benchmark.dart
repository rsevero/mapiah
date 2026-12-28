// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// Measures what selecting and deselecting an element costs, with the loupe
/// shown and without it: the frame that shows the change, the slowest frame
/// until the drawing is in images again, and the CPU time. Only for Linux: it
/// reads the CPU time in `/proc`. See
/// `docs/plans/2026-12-28-selection-keeps-canvas-images.md`. Read _Timing
/// Tests_ in `AGENTS.md` before running it, and don't touch its window
/// meanwhile:
///
/// `flutter build linux --release -t benchmark/selection_change_benchmark.dart`
/// `build/linux/x64/release/bundle/mapiah <drawing.th2>`
///
/// With `LIBGL_ALWAYS_SOFTWARE=1`, it measures a computer with no GPU. The
/// NVIDIA driver ignores it: with that driver, also set
/// `__EGL_VENDOR_LIBRARY_FILENAMES=/usr/share/glvnd/egl_vendor.d/50_mesa.json`,
/// and check with `nvidia-smi` that Mapiah isn't using the GPU.
library;

import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_zoom_to_fit_type.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const Duration _settleTime = Duration(seconds: 3);

/// In a release build, Flutter reports the frames about once per second.
const Duration _reportTime = Duration(seconds: 2);
const int _elementsCount = 10;
const int _repetitions = 3;

/// The time between changes: enough for the drawing to be in images again,
/// and too short for it, as in quick clicks.
const Map<String, Duration> _paces = <String, Duration>{
  'slow': Duration(seconds: 1),
  'quick': Duration(milliseconds: 150),
};

/// The kernel's clock ticks per second in `/proc/<pid>/stat`.
const int _ticksPerSecond = 100;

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
  await Future<void>.delayed(_settleTime);

  final THScrap scrap = controller.th2File.getScraps().reduce(
    (THScrap a, THScrap b) =>
        (a.childrenMPIDs.length >= b.childrenMPIDs.length) ? a : b,
  );

  controller.setActiveScrap(scrap.mpID);
  controller.zoomToFit(zoomFitToType: MPZoomToFitType.file);

  final List<THElement> elements = _elementsToSelect(controller, scrap);

  stdout.writeln(
    '${arguments.first}: ${scrap.childrenMPIDs.length} elements in the scrap, '
    '${elements.length} of them selected in turn',
  );

  for (int i = 0; i < _repetitions; i++) {
    for (final bool showLoupe in <bool>[true, false]) {
      locator.mpSettingsController.setBool(
        MPSettingID.TH2Edit_ShowLoupe,
        showLoupe,
      );
      for (final MapEntry<String, Duration> pace in _paces.entries) {
        await Future<void>.delayed(_settleTime);

        final String result = await _measure(controller, elements, pace.value);

        stdout.writeln(
          'loupe ${showLoupe ? 'on ' : 'off'}, ${pace.key} changes: $result',
        );
      }
    }
  }
  exit(0);
}

/// Points and lines spread over the scrap's list of elements.
List<THElement> _elementsToSelect(
  TH2FileEditController controller,
  THScrap scrap,
) {
  final List<THElement> candidates = <THElement>[
    for (final int mpID in scrap.childrenMPIDs)
      if (controller.th2File.elementByMPID(mpID) case final THElement element
          when (element is THPoint) || (element is THLine))
        element,
  ];

  if (candidates.length <= _elementsCount) {
    return candidates;
  }

  return <THElement>[
    for (int i = 0; i < _elementsCount; i++)
      candidates[(i * candidates.length) ~/ _elementsCount],
  ];
}

/// Selects and deselects each of [elements], one change each [pace].
Future<String> _measure(
  TH2FileEditController controller,
  List<THElement> elements,
  Duration pace,
) async {
  final List<FrameTiming> frames = <FrameTiming>[];

  /// When each change was made, in the clock of the [FrameTiming]s.
  final List<int> changeTimes = <int>[];

  void addFrames(List<FrameTiming> timings) => frames.addAll(timings);

  SchedulerBinding.instance.addTimingsCallback(addFrames);

  final double cpuBefore = _cpuMilliseconds();

  for (final THElement element in elements) {
    changeTimes.add(Timeline.now);
    controller.selectionController.setSelectedElements(<THElement>[
      element,
    ], setState: true);
    await Future<void>.delayed(pace);

    changeTimes.add(Timeline.now);
    controller.selectionController.deselectAllElements();
    await Future<void>.delayed(pace);
  }

  final int endTime = Timeline.now;
  final double cpu = _cpuMilliseconds() - cpuBefore;

  await Future<void>.delayed(_reportTime);
  SchedulerBinding.instance.removeTimingsCallback(addFrames);

  final List<double> delays = <double>[];
  final List<double> builds = <double>[];
  final List<double> rasters = <double>[];
  final List<double> slowest = <double>[];
  int framesCount = 0;

  for (int i = 0; i < changeTimes.length; i++) {
    final int start = changeTimes[i];
    final int end = (i + 1 < changeTimes.length) ? changeTimes[i + 1] : endTime;
    final List<FrameTiming> changeFrames = frames.where((FrameTiming frame) {
      final int buildStart = frame.timestampInMicroseconds(
        FramePhase.buildStart,
      );

      return (buildStart >= start) && (buildStart < end);
    }).toList();

    framesCount += changeFrames.length;

    if (changeFrames.isEmpty) {
      continue;
    }

    final FrameTiming first = changeFrames.first;

    delays.add(
      (first.timestampInMicroseconds(FramePhase.rasterFinish) - start) / 1000,
    );
    builds.add(first.buildDuration.inMicroseconds / 1000);
    rasters.add(first.rasterDuration.inMicroseconds / 1000);
    slowest.add(
      changeFrames
          .map(
            (FrameTiming frame) =>
                (frame.buildDuration + frame.rasterDuration).inMicroseconds /
                1000,
          )
          .reduce((double a, double b) => (a > b) ? a : b),
    );
  }

  return 'shown after ${_summary(delays)} '
      '(build ${_summary(builds)}, raster ${_summary(rasters)}), '
      'slowest frame ${_summary(slowest)}, '
      '${(framesCount / changeTimes.length).toStringAsFixed(1)} frames and '
      '${(cpu / changeTimes.length).toStringAsFixed(0)} ms of CPU per change, '
      '${changeTimes.length - delays.length} changes without a frame';
}

/// The CPU time used by all the threads of this process.
double _cpuMilliseconds() {
  final String stat = File('/proc/self/stat').readAsStringSync();
  final List<String> fields = stat
      .substring(stat.lastIndexOf(')') + 2)
      .split(' ');

  return (int.parse(fields[11]) + int.parse(fields[12])) *
      1000 /
      _ticksPerSecond;
}

String _summary(List<double> milliseconds) {
  if (milliseconds.isEmpty) {
    return 'none';
  }

  final List<double> sorted = List<double>.of(milliseconds)..sort();

  return '${sorted[sorted.length ~/ 2].toStringAsFixed(1)} ms '
      '[${sorted.first.toStringAsFixed(1)} to '
      '${sorted.last.toStringAsFixed(1)}]';
}
