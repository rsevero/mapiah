// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// Measures what selecting many elements with a selection window costs: from
/// nothing selected, in place of others, and clearing the selection. It times
/// apart the search of the enclosed elements, their copies, the whole change
/// of the selection, the build and raster of the frame that shows it, and the
/// wait between them, when the raster thread makes the images of the drawing.
/// Then, the frames of short pans and of moves of the loupe, once the drawing
/// is in images, and how long the canvas and the loupe take to be drawn after
/// the loupe is turned on, the images are shown again, or a zoom. It changes
/// nothing in the drawing. Read _Timing Tests_ in `AGENTS.md` before running
/// it, and don't touch its window meanwhile:
///
/// `flutter build windows --release -t benchmark/selection_window_benchmark.dart`
/// `build/windows/x64/runner/Release/mapiah.exe <drawing.th2> <results.txt> [loupe|drag]`
///
/// With `loupe`, it leaves out the big windows and those without images. With
/// `drag`, it only times the frames of the drags of a selection window.
///
/// It also runs on Linux and macOS. The results go to a file, as a Windows
/// program with a window has no output in the terminal.
library;

import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_selection_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_zoom_to_fit_type.dart';
import 'package:mapiah/src/elements/mixins/mp_bounding_box_mixin.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/pages/th2_file_tabs_page.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const Duration _settleTime = Duration(seconds: 3);

/// Before and after the moves timed: enough for the images they need, and for
/// the frames to be reported.
const Duration _movesSettleTime = Duration(milliseconds: 1500);

/// A change has ended when no frame was reported for this time: in a release
/// build, Flutter reports the frames about once per second.
const Duration _quietTime = Duration(milliseconds: 1500);
const Duration _pollTime = Duration(milliseconds: 50);
const Duration _maxChangeTime = Duration(seconds: 20);
const int _repetitions = 3;
const int _redrawRepetitions = 3;
const double _zoomFactor = 1.25;

/// The frames timed of the pans, and of the moves of the loupe.
const int _movesCount = 80;
const double _moveStep = 3.0;

/// The part of the screen's width and height the dragged selection windows
/// take.
const double _bigDrag = 0.9;
const double _smallDrag = 0.1;

/// The part of the width and height of each half of the drawing its selection
/// window takes.
const double _bigWindow = 1.0;
const double _smallWindow = 0.35;

typedef _Case = ({
  bool loupe,
  bool images,
  bool isOne,
  double size,
  String title,
});

const List<_Case> _cases = <_Case>[
  (
    loupe: false,
    images: true,
    isOne: false,
    size: _bigWindow,
    title: 'big windows',
  ),
  (
    loupe: false,
    images: true,
    isOne: false,
    size: _smallWindow,
    title: 'small windows',
  ),
  (
    loupe: false,
    images: true,
    isOne: true,
    size: _smallWindow,
    title: 'one element',
  ),
  (
    loupe: false,
    images: false,
    isOne: false,
    size: _smallWindow,
    title: 'small windows, no images',
  ),
  (
    loupe: true,
    images: true,
    isOne: true,
    size: _smallWindow,
    title: 'one element, loupe on',
  ),
  (
    loupe: true,
    images: true,
    isOne: false,
    size: _smallWindow,
    title: 'small windows, loupe on',
  ),
];

/// What was timed of the changes of one kind, in milliseconds.
class _Times {
  final List<double> search = <double>[];
  final List<double> copies = <double>[];
  final List<double> change = <double>[];
  final List<double> beforeBuild = <double>[];
  final List<double> build = <double>[];
  final List<double> beforeRaster = <double>[];
  final List<double> raster = <double>[];
  final List<double> shown = <double>[];
  final List<double> laterFrames = <double>[];
}

class _Change {
  final _Times times;
  final int start;

  _Change({required this.times, required this.start});
}

Future<void> main(List<String> arguments) async {
  WidgetsFlutterBinding.ensureInitialized();

  final IOSink results = File(arguments[1]).openWrite();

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
      .getTH2FileEditController(filename: File(arguments[0]).absolute.path);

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
  results.writeln(
    '${scrap.childrenMPIDs.length} elements in the scrap, canvas of '
    '${controller.screenSize.width} x ${controller.screenSize.height}, pixel ratio ${controller.devicePixelRatio}',
  );

  final Rect drawing = _boundingBox(controller, scrap);

  final bool isLoupeOnly = (arguments.length > 2) && (arguments[2] == 'loupe');

  if (!isLoupeOnly) {
    await _measureDrags(
      controller: controller,
      selected: _windows(drawing, _smallWindow).first,
      results: results,
    );
  }
  if ((arguments.length > 2) && (arguments[2] == 'drag')) {
    await results.close();
    exit(0);
  }

  await _measureRedraws(
    controller: controller,
    isLoupeOnly: isLoupeOnly,
    results: results,
  );

  for (final _Case test in _cases.where(
    (_Case test) =>
        !isLoupeOnly || (test.images && (test.size == _smallWindow)),
  )) {
    locator.mpSettingsController.setBool(
      MPSettingID.TH2Edit_ShowLoupe,
      test.loupe,
    );
    if (controller.showImages != test.images) {
      controller.setShowImages(test.images);
    }
    await Future<void>.delayed(_settleTime);
    await _measure(
      controller: controller,
      windows: _windows(drawing, test.size),
      isOne: test.isOne,
      title: test.title,
      results: results,
    );
    if ((test.size == _smallWindow) && !test.isOne) {
      await _measureMoves(
        controller: controller,
        title: 'pans, ${test.title}',
        move: (double step) =>
            controller.moveCanvasByScreenDelta(Offset(step, 0)),
        results: results,
      );
    }
    if (test.loupe && !test.isOne) {
      final Offset center = controller.screenSize.center(Offset.zero);
      double position = 0;

      await _measureMoves(
        controller: controller,
        title: 'moves of the loupe',
        move: (double step) {
          position += step;
          controller.performSetLoupeFocus(center + Offset(position, 0));
        },
        results: results,
      );
    }
  }

  await results.close();
  exit(0);
}

Rect _boundingBox(TH2FileEditController controller, THScrap scrap) => <Rect>[
  for (final int mpID in scrap.childrenMPIDs)
    if (controller.th2File.elementByMPID(mpID) case final THElement element
        when (element is THPoint) || (element is THLine))
      ?(element as MPBoundingBoxMixin).getBoundingBox(controller),
].reduce((Rect a, Rect b) => a.expandToInclude(b));

/// A window in the middle of the left half of [drawing] and another in the
/// middle of the right one.
List<Rect> _windows(Rect drawing, double size) => <Rect>[
  for (final double center in <double>[0.25, 0.75])
    Rect.fromCenter(
      center: Offset(
        drawing.left + (drawing.width * center),
        drawing.center.dy,
      ),
      width: drawing.width * size / 2,
      height: drawing.height * size,
    ).inflate(1),
];

Future<void> _measure({
  required TH2FileEditController controller,
  required List<Rect> windows,
  required bool isOne,
  required String title,
  required IOSink results,
}) async {
  final TH2FileEditSelectionController selection =
      controller.selectionController;
  final List<FrameTiming> frames = <FrameTiming>[];
  final List<_Change> changes = <_Change>[];
  final _Times fromNothing = _Times();
  final _Times replaced = _Times();
  final _Times cleared = _Times();
  final List<int> counts = <int>[];

  int lastReport = Timeline.now;

  void addFrames(List<FrameTiming> timings) {
    frames.addAll(timings);
    lastReport = Timeline.now;
  }

  Future<void> waitForFrames(int start) async {
    bool isEnded() {
      final int now = Timeline.now;

      return (now - start > _maxChangeTime.inMicroseconds) ||
          (frames.any(
                (FrameTiming frame) =>
                    frame.timestampInMicroseconds(FramePhase.buildStart) >=
                    start,
              ) &&
              (now - lastReport > _quietTime.inMicroseconds));
    }

    while (!isEnded()) {
      await Future<void>.delayed(_pollTime);
    }
  }

  Future<void> select(Rect window, _Times times) async {
    final int start = Timeline.now;
    final List<THElement> enclosed = selection.selectableElementsInsideWindow(
      window,
    );
    final List<THElement> elements = isOne
        ? <THElement>[enclosed.first]
        : enclosed;
    final int found = Timeline.now;

    selection.setSelectedElements(elements, setState: true);

    final int changed = Timeline.now;

    changes.add(_Change(times: times, start: start));
    times.search.add((found - start) / 1000);
    times.change.add((changed - found) / 1000);
    counts.add(elements.length);
    await waitForFrames(start);

    /// Apart from the change, which also makes them, once its frames ended.
    final int copiesStart = Timeline.now;

    for (final THElement element in elements) {
      switch (element) {
        case THPoint _:
          MPSelectedPoint(originalPoint: element);
        case THLine _:
          MPSelectedLine(
            originalLine: element,
            th2FileEditController: controller,
          );
      }
    }
    times.copies.add((Timeline.now - copiesStart) / 1000);
  }

  SchedulerBinding.instance.addTimingsCallback(addFrames);

  for (int i = 0; i < _repetitions; i++) {
    await select(windows.first, fromNothing);
    await select(windows.last, replaced);

    final int start = Timeline.now;

    selection.deselectAllElements();
    changes.add(_Change(times: cleared, start: start));
    cleared.change.add((Timeline.now - start) / 1000);
    await waitForFrames(start);
  }

  final int end = Timeline.now;

  SchedulerBinding.instance.removeTimingsCallback(addFrames);

  int changesWithoutFrame = 0;

  for (int i = 0; i < changes.length; i++) {
    final _Times times = changes[i].times;
    final int start = changes[i].start;
    final int nextStart = (i + 1 < changes.length) ? changes[i + 1].start : end;
    final List<FrameTiming> changeFrames = frames.where((FrameTiming frame) {
      final int buildStart = frame.timestampInMicroseconds(
        FramePhase.buildStart,
      );

      return (buildStart >= start) && (buildStart < nextStart);
    }).toList();

    if (changeFrames.isEmpty) {
      changesWithoutFrame++;
      continue;
    }

    final FrameTiming first = changeFrames.first;

    double between(FramePhase from, FramePhase to) =>
        (first.timestampInMicroseconds(to) -
            first.timestampInMicroseconds(from)) /
        1000;

    times.beforeBuild.add(
      (first.timestampInMicroseconds(FramePhase.buildStart) - start) / 1000,
    );
    times.beforeRaster.add(
      between(FramePhase.buildFinish, FramePhase.rasterStart),
    );
    times.build.add(first.buildDuration.inMicroseconds / 1000);
    times.raster.add(first.rasterDuration.inMicroseconds / 1000);
    times.shown.add(
      (first.timestampInMicroseconds(FramePhase.rasterFinish) - start) / 1000,
    );
    times.laterFrames.add(
      changeFrames
          .skip(1)
          .map(
            (FrameTiming frame) =>
                (frame.buildDuration + frame.rasterDuration).inMicroseconds /
                1000,
          )
          .fold(0.0, (double a, double b) => a + b),
    );
  }

  results.writeln(
    '\n$title: ${counts[0]} elements, then ${counts[1]} in their place '
    '($changesWithoutFrame changes without a frame)',
  );
  for (final (String name, _Times times) in <(String, _Times)>[
    ('from nothing', fromNothing),
    ('in place of others', replaced),
    ('cleared', cleared),
  ]) {
    results.writeln(
      '  $name: shown after ${_summary(times.shown)}\n'
      '    search ${_summary(times.search)}, '
      'change ${_summary(times.change)} '
      '(copies alone ${_summary(times.copies)})\n'
      '    first frame: starts after ${_summary(times.beforeBuild)}, '
      'build ${_summary(times.build)}, '
      'wait ${_summary(times.beforeRaster)}, '
      'raster ${_summary(times.raster)}\n'
      '    '
      'later frames together ${_summary(times.laterFrames)}',
    );
  }
  await results.flush();
}

/// Times each change that draws all again, apart from the others: until its
/// first frame is shown, and until the last one, which draws from the images
/// made meanwhile.
Future<void> _measureRedraws({
  required TH2FileEditController controller,
  required bool isLoupeOnly,
  required IOSink results,
}) async {
  final double scale = controller.canvasScale;

  void setLoupe(bool isShown) => MPLocator().mpSettingsController.setBool(
    MPSettingID.TH2Edit_ShowLoupe,
    isShown,
  );

  final List<
    ({String title, bool loupe, void Function() before, void Function() change})
  >
  redraws =
      <
        ({
          String title,
          bool loupe,
          void Function() before,
          void Function() change,
        })
      >[
        (
          title: 'loupe turned on',
          loupe: false,
          before: () {},
          change: () => setLoupe(true),
        ),
        for (final bool loupe in const <bool>[false, true]) ...[
          if (!isLoupeOnly)
            (
              title: 'images shown again, loupe ${loupe ? 'on' : 'off'}',
              loupe: loupe,
              before: () => controller.setShowImages(false),
              change: () => controller.setShowImages(true),
            ),
          (
            title: 'zoom, loupe ${loupe ? 'on' : 'off'}',
            loupe: loupe,
            before: () => controller.setCanvasScale(scale),
            change: () => controller.setCanvasScale(scale * _zoomFactor),
          ),
        ],
      ];
  final List<FrameTiming> frames = <FrameTiming>[];
  int lastReport = Timeline.now;

  void addFrames(List<FrameTiming> timings) {
    frames.addAll(timings);
    lastReport = Timeline.now;
  }

  Iterable<FrameTiming> framesFrom(int start) => frames.where(
    (FrameTiming frame) =>
        frame.timestampInMicroseconds(FramePhase.buildStart) >= start,
  );

  /// The images are made up to [mpCanvasTilesIdleDelay] after a frame, and
  /// one side of the ring around the screen in each frame.
  Future<void> waitForFrames(int start) async {
    while ((Timeline.now - start < _maxChangeTime.inMicroseconds) &&
        (framesFrom(start).isEmpty ||
            (Timeline.now - lastReport < _quietTime.inMicroseconds))) {
      await Future<void>.delayed(_pollTime);
    }
  }

  SchedulerBinding.instance.addTimingsCallback(addFrames);
  results.writeln();

  for (final redraw in redraws) {
    final List<double> shown = <double>[];
    final List<double> ended = <double>[];

    for (int i = 0; i < _redrawRepetitions; i++) {
      int start = Timeline.now;

      setLoupe(redraw.loupe);
      redraw.before();
      SchedulerBinding.instance.scheduleFrame();
      await waitForFrames(start);
      start = Timeline.now;
      redraw.change();
      SchedulerBinding.instance.scheduleFrame();
      await waitForFrames(start);

      final List<FrameTiming> timed = framesFrom(start).toList();

      if (timed.isNotEmpty) {
        double msToEndOf(FrameTiming frame) =>
            (frame.timestampInMicroseconds(FramePhase.rasterFinish) - start) /
            1000;

        shown.add(msToEndOf(timed.first));
        ended.add(msToEndOf(timed.last));
      }
    }
    results.writeln(
      '${redraw.title}: shown after ${_summary(shown)}, '
      'last frame after ${_summary(ended)}',
    );
    await results.flush();
  }
  SchedulerBinding.instance.removeTimingsCallback(addFrames);
  controller.setCanvasScale(scale);
  setLoupe(false);
}

/// Times the frames of the drag of a selection window, with nothing selected
/// and with the elements in [selected] already selected.
Future<void> _measureDrags({
  required TH2FileEditController controller,
  required Rect selected,
  required IOSink results,
}) async {
  final TH2FileEditSelectionController selection =
      controller.selectionController;
  final Size screenSize = controller.screenSize;

  for (final bool loupe in const <bool>[false, true]) {
    MPLocator().mpSettingsController.setBool(
      MPSettingID.TH2Edit_ShowLoupe,
      loupe,
    );
    for (final bool isSelected in const <bool>[false, true]) {
      if (isSelected) {
        selection.setSelectedElements(
          selection.selectableElementsInsideWindow(selected),
          setState: true,
        );
      }

      final int count = selection.mpSelectedElementsLogical.length;

      for (final double size in const <double>[_smallDrag, _bigDrag]) {
        final Offset start =
            screenSize.topLeft(Offset.zero) +
            (screenSize.bottomRight(Offset.zero) * ((1 - size) / 2));
        Offset end = start + (screenSize.bottomRight(Offset.zero) * size);

        await _measureMoves(
          controller: controller,
          title:
              'drag of a ${(size == _bigDrag) ? 'big' : 'small'} window, '
              '$count selected, loupe ${loupe ? 'on' : 'off'}',
          move: (double step) {
            end += Offset(step / 2, step / 4);
            controller.performSetLoupeFocus(end);
            selection.setSelectionWindowCanvasRect(
              point1: controller.offsetScreenToCanvas(start),
              point2: controller.offsetScreenToCanvas(end),
            );
          },
          results: results,
        );
        selection.clearSelectionWindow();
      }
      if (isSelected) {
        await _measureMoves(
          controller: controller,
          title: 'pans, $count selected, loupe ${loupe ? 'on' : 'off'}',
          move: (double step) =>
              controller.moveCanvasByScreenDelta(Offset(step, 0)),
          results: results,
        );
        selection.deselectAllElements();
      }
    }
  }
  MPLocator().mpSettingsController.setBool(
    MPSettingID.TH2Edit_ShowLoupe,
    false,
  );
}

/// Times the frames of [move], one step each frame, to one side and back.
Future<void> _measureMoves({
  required TH2FileEditController controller,
  required String title,
  required void Function(double step) move,
  required IOSink results,
}) async {
  final List<FrameTiming> frames = <FrameTiming>[];

  void addFrames(List<FrameTiming> timings) => frames.addAll(timings);

  await Future<void>.delayed(_movesSettleTime);

  /// The images this needs are made first.
  move(_moveStep);
  await Future<void>.delayed(_movesSettleTime);
  move(-_moveStep);
  await Future<void>.delayed(_movesSettleTime);
  SchedulerBinding.instance.addTimingsCallback(addFrames);

  final int start = Timeline.now;

  for (int i = 0; i < _movesCount; i++) {
    move((i < _movesCount ~/ 2) ? _moveStep : -_moveStep);
    SchedulerBinding.instance.scheduleFrame();
    await SchedulerBinding.instance.endOfFrame;
  }
  await Future<void>.delayed(_movesSettleTime);
  SchedulerBinding.instance.removeTimingsCallback(addFrames);

  double milliseconds(Duration duration) => duration.inMicroseconds / 1000;

  final List<FrameTiming> timed = frames
      .where(
        (FrameTiming frame) =>
            frame.timestampInMicroseconds(FramePhase.buildStart) >= start,
      )
      .toList();

  results.writeln(
    '\n$title: ${timed.length} frames, '
    'build ${_summary(<double>[for (final FrameTiming frame in timed) milliseconds(frame.buildDuration)])}, '
    'raster ${_summary(<double>[for (final FrameTiming frame in timed) milliseconds(frame.rasterDuration)])}',
  );
  await results.flush();
}

/// The median, the lowest and the highest.
String _summary(List<double> milliseconds) {
  if (milliseconds.isEmpty) {
    return 'none';
  }

  final List<double> sorted = List<double>.of(milliseconds)..sort();

  return '${sorted[sorted.length ~/ 2].toStringAsFixed(1)} ms '
      '[${sorted.first.toStringAsFixed(1)} to '
      '${sorted.last.toStringAsFixed(1)}]';
}
