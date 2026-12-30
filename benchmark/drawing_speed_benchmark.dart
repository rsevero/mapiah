// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// Measures how long the usual actions on a drawing take, to compare versions
/// of Mapiah: selecting one or many elements, replacing and clearing the
/// selection, zooming, turning the loupe on, and the frames of pans, of moves
/// of the mouse, of the drag of a selection window and of the drag of the
/// selection, with the wait after releasing it. All of it without the loupe,
/// and then with it. Read _Timing Tests_ in `AGENTS.md` before running it, and
/// don't touch its window meanwhile:
///
/// `flutter build windows --release -t benchmark/drawing_speed_benchmark.dart`
/// `build/windows/x64/runner/Release/mapiah.exe <drawing.th2> <results.txt>`
///
/// A third argument, `move`, only times the drag of the selection, and `zoom`
/// only zooms: one step, with each frame's stages, and steps in a row, as with
/// the mouse wheel, with real events of it over the drawing. `wheel` only does
/// that with the loupe off, and also turns the wheel again after a pause, while
/// the sharp drawing is made.
///
/// It moves elements, but only in memory: it never saves the drawing. For the
/// steps of a selection, see `selection_window_benchmark.dart`.
library;

import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/gestures.dart';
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
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/widgets/mp_listener_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const Duration _settleTime = Duration(seconds: 3);

/// In a release build, Flutter reports the frames about once per second.
const Duration _quietTime = Duration(milliseconds: 1250);

/// A big drawing takes seconds to be drawn again after a zoom, with no frame
/// meanwhile.
const Duration _zoomQuietTime = Duration(milliseconds: 4500);
const Duration _pollTime = Duration(milliseconds: 50);
const Duration _maxChangeTime = Duration(seconds: 40);
const int _repetitions = 3;
const int _movesCount = 40;
const double _moveStep = 3.0;
const double _zoomFactor = 1.25;
const int _zoomStepsCount = 6;
const Duration _zoomStepTime = Duration(milliseconds: 100);

/// The pauses, in milliseconds, before the wheel is turned again.
const List<int> _wheelPauses = <int>[400, 1200];

/// The part of the drawing's height, and of each half of its width, that the
/// elements selected together are in.
const double _windowSize = 0.35;
const double _dragWindowSize = 0.9;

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
  locator.mpSettingsController.setBool(MPSettingID.TH2Edit_ShowLoupe, false);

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
  await Future<void>.delayed(_settleTime);

  final _Benchmark benchmark = _Benchmark(
    controller: controller,
    scrap: scrap,
    results: results,
    only: (arguments.length > 2) ? arguments[2] : null,
  );

  await benchmark.run();
  await results.close();
  exit(0);
}

class _Benchmark {
  final TH2FileEditController controller;
  final TH2FileEditSelectionController selection;
  final THScrap scrap;
  final IOSink results;
  final String? only;
  final List<FrameTiming> _frames = <FrameTiming>[];
  int _lastReport = 0;

  _Benchmark({
    required this.controller,
    required this.scrap,
    required this.results,
    required this.only,
  }) : selection = controller.selectionController;

  double _sizeOf(THElement element) =>
      (element as MPBoundingBoxMixin).getBoundingBox(controller)!.longestSide;

  Future<void> run() async {
    final List<THElement> elements = <THElement>[
      for (final int mpID in scrap.childrenMPIDs)
        if (controller.th2File.elementByMPID(mpID) case final THElement element
            when (element is THPoint) || (element is THLine))
          element,
    ]..sort((THElement a, THElement b) => _sizeOf(a).compareTo(_sizeOf(b)));
    final Rect drawing = elements
        .map(
          (THElement element) =>
              (element as MPBoundingBoxMixin).getBoundingBox(controller)!,
        )
        .reduce((Rect a, Rect b) => a.expandToInclude(b));
    final List<List<THElement>> many = <List<THElement>>[
      for (final double center in const <double>[0.25, 0.75])
        selection.selectableElementsInsideWindow(
          Rect.fromCenter(
            center: Offset(
              drawing.left + (drawing.width * center),
              drawing.center.dy,
            ),
            width: drawing.width * _windowSize / 2,
            height: drawing.height * _windowSize,
          ).inflate(1),
        ),
    ];

    /// Without enough elements in a window, as in a light drawing.
    if (many.any((List<THElement> found) => found.length < 2)) {
      many
        ..clear()
        ..add(elements.sublist(0, elements.length ~/ 2))
        ..add(elements.sublist(elements.length ~/ 2));
    }

    final THElement one = elements.whereType<THLine>().elementAt(
      elements.whereType<THLine>().length ~/ 2,
    );

    results.writeln(
      '${elements.length} elements, ${many.first.length} then '
      '${many.last.length} selected, canvas of ${controller.screenSize.width} '
      'x ${controller.screenSize.height}',
    );
    SchedulerBinding.instance.addTimingsCallback((List<FrameTiming> timings) {
      _frames.addAll(timings);
      _lastReport = Timeline.now;
    });

    final double scale = controller.canvasScale;

    for (final bool loupe in const <bool>[false, true]) {
      final String suffix = loupe ? ', loupe on' : '';

      if (only == 'wheel') {
        if (!loupe) {
          await _change(
            'zoom',
            before: () => controller.setCanvasScale(scale),
            change: _turnWheel,
            writesFrames: true,
            quietTime: _zoomQuietTime,
          );
          await _zoomSteps('zoom of $_zoomStepsCount steps', scale);
          for (final int pause in _wheelPauses) {
            await _pausedZoomStep(pause, scale);
          }
        }

        continue;
      }
      if (only == 'zoom') {
        _setLoupe(loupe);
        await _zooms(scale, suffix);

        continue;
      }
      if (only == 'move') {
        _setLoupe(loupe);
        await Future<void>.delayed(_settleTime);
        await _moveSelection(many.first, suffix);
        selection.deselectAllElements();
        await _settle();

        continue;
      }

      if (loupe) {
        await _change(
          'loupe turned on',
          before: () => _setLoupe(false),
          change: () => _setLoupe(true),
        );
      }
      _setLoupe(loupe);
      await Future<void>.delayed(_settleTime);
      await _change(
        'one selected$suffix',
        before: selection.deselectAllElements,
        change: () => _select(<THElement>[one]),
      );
      await _change(
        'one cleared$suffix',
        before: () => _select(<THElement>[one]),
        change: selection.deselectAllElements,
      );
      await _change(
        'many selected$suffix',
        before: selection.deselectAllElements,
        change: () => _select(many.first),
      );
      await _change(
        'many replaced$suffix',
        before: () => _select(many.first),
        change: () => _select(many.last),
      );
      await _change(
        'many cleared$suffix',
        before: () => _select(many.first),
        change: selection.deselectAllElements,
      );
      await _change(
        'zoom$suffix',
        before: () => controller.setCanvasScale(scale),
        change: () => controller.setCanvasScale(scale * _zoomFactor),
        quietTime: _zoomQuietTime,
      );
      controller.setCanvasScale(scale);
      await _settle();
      await _moves(
        'mouse moves$suffix',
        (int i) => controller
          ..performSetMousePosition(_positionAt(i))
          ..performSetLoupeFocus(_positionAt(i)),
      );
      for (final bool isSelected in const <bool>[false, true]) {
        final String title = isSelected ? ', many selected$suffix' : suffix;

        if (isSelected) {
          _select(many.first);
        }
        await _settle();
        await _moves(
          'pan$title',
          (int i) => controller.moveCanvasByScreenDelta(
            Offset((i < _movesCount ~/ 2) ? _moveStep : -_moveStep, 0),
          ),
        );
        await _moves('drag of a selection window$title', _dragWindow);
        selection.clearSelectionWindow();
      }
      await _moveSelection(many.first, suffix);
      selection.deselectAllElements();
      await _settle();
    }
  }

  Future<void> _zooms(double scale, String suffix) async {
    for (final bool isSketchShown in const <bool>[true, false]) {
      final String title = '$suffix${isSketchShown ? '' : ', no images'}';

      controller
        ..setShowImages(isSketchShown)
        ..setCanvasScale(scale);
      await Future<void>.delayed(_settleTime);
      await _change(
        'zoom$title',
        before: () => controller.setCanvasScale(scale),
        change: () => controller.setCanvasScale(scale * _zoomFactor),
        writesFrames: true,
        quietTime: _zoomQuietTime,
      );
      await _zoomSteps('zoom of $_zoomStepsCount steps$title', scale);
    }
    controller.setShowImages(true);
  }

  /// Where the mouse pointer is while the wheel is turned, in the window.
  Offset get _wheelPosition {
    Offset? position;

    void visit(Element element) {
      if (element.widget is MPListenerWidget) {
        final RenderBox box = element.renderObject! as RenderBox;

        position = box.localToGlobal(box.size.center(Offset.zero));
      } else {
        element.visitChildren(visit);
      }
    }

    WidgetsBinding.instance.rootElement!.visitChildren(visit);

    return position!;
  }

  /// Turns the mouse wheel one step, to zoom in.
  void _turnWheel() {
    final Offset position = _wheelPosition;

    GestureBinding.instance
      ..handlePointerEvent(
        PointerHoverEvent(position: position, kind: PointerDeviceKind.mouse),
      )
      ..handlePointerEvent(
        PointerScrollEvent(
          position: position,
          scrollDelta: const Offset(0, -100),
        ),
      );
  }

  /// Zooms in steps, each [_zoomStepTime] after the one before it.
  Future<void> _zoomSteps(String title, double scale) async {
    final List<double> shown = <double>[];
    final List<double> ended = <double>[];

    for (int i = 0; i < _repetitions; i++) {
      controller.setCanvasScale(scale);
      SchedulerBinding.instance.scheduleFrame();
      await _waitForFrames(Timeline.now, quietTime: _zoomQuietTime);

      final int start = Timeline.now;

      for (int step = 1; step <= _zoomStepsCount; step++) {
        _turnWheel();
        await Future<void>.delayed(_zoomStepTime);
      }
      await _waitForFrames(start, quietTime: _zoomQuietTime);
      _addTimes(start, shown, ended);
    }
    _write(title, shown);
    _write('$title, all ended', ended);
    await results.flush();
  }

  /// Turns the wheel, and again [pause] milliseconds later. The wait of the
  /// second step counts from when it was due: what keeps Mapiah busy also
  /// delays the event.
  Future<void> _pausedZoomStep(int pause, double scale) async {
    final List<double> shown = <double>[];
    final List<double> ended = <double>[];

    for (int i = 0; i < _repetitions; i++) {
      controller.setCanvasScale(scale);
      SchedulerBinding.instance.scheduleFrame();
      await _waitForFrames(Timeline.now, quietTime: _zoomQuietTime);

      final int due = Timeline.now + (pause * 1000);

      _turnWheel();
      await Future<void>.delayed(Duration(milliseconds: pause));

      final int turned = Timeline.now;

      _turnWheel();
      await _waitForFrames(turned, quietTime: _zoomQuietTime);

      final List<FrameTiming> timed = _framesFrom(turned);

      if (timed.isNotEmpty) {
        double msToEndOf(FrameTiming frame) =>
            (frame.timestampInMicroseconds(FramePhase.rasterFinish) - due) /
            1000;

        shown.add(msToEndOf(timed.first));
        ended.add(msToEndOf(timed.last));
      }
    }
    _write('step after a pause of $pause ms', shown);
    _write('step after a pause of $pause ms, all ended', ended);
    await results.flush();
  }

  /// The stages of each frame from [start] on: when it began, its build, the
  /// wait for its images and its drawing.
  void _writeFrames(int start) {
    String ms(int from, int to) => ((to - from) / 1000).toStringAsFixed(0);

    for (final FrameTiming frame in _framesFrom(start)) {
      int at(FramePhase phase) => frame.timestampInMicroseconds(phase);

      results.writeln(
        '  frame at ${ms(start, at(FramePhase.buildStart))}: '
        'build ${ms(at(FramePhase.buildStart), at(FramePhase.buildFinish))}, '
        'wait ${ms(at(FramePhase.buildFinish), at(FramePhase.rasterStart))}, '
        'raster ${ms(at(FramePhase.rasterStart), at(FramePhase.rasterFinish))}',
      );
    }
  }

  void _setLoupe(bool isShown) => MPLocator().mpSettingsController.setBool(
    MPSettingID.TH2Edit_ShowLoupe,
    isShown,
  );

  void _select(List<THElement> elements) =>
      selection.setSelectedElements(elements, setState: true);

  Future<void> _settle() => Future<void>.delayed(_quietTime);

  Offset _positionAt(int step) =>
      controller.screenSize.center(Offset.zero) +
      Offset(step * _moveStep, step * _moveStep / 2);

  void _dragWindow(int step) {
    final Offset size = controller.screenSize.bottomRight(Offset.zero);
    final Offset start = size * ((1 - _dragWindowSize) / 2);
    final Offset end = (size * _dragWindowSize) + Offset(step.toDouble(), 0);

    controller.performSetLoupeFocus(end);
    selection.setSelectionWindowCanvasRect(
      point1: controller.offsetScreenToCanvas(start),
      point2: controller.offsetScreenToCanvas(end),
    );
  }

  List<FrameTiming> _framesFrom(int start) => _frames
      .where(
        (FrameTiming frame) =>
            frame.timestampInMicroseconds(FramePhase.buildStart) >= start,
      )
      .toList();

  Future<void> _waitForFrames(
    int start, {
    Duration quietTime = _quietTime,
  }) async {
    while ((Timeline.now - start < _maxChangeTime.inMicroseconds) &&
        (_framesFrom(start).isEmpty ||
            (Timeline.now - _lastReport < quietTime.inMicroseconds))) {
      await Future<void>.delayed(_pollTime);
    }
  }

  /// Times [change]: until it is shown, and until its last frame.
  Future<void> _change(
    String title, {
    required void Function() before,
    required void Function() change,
    bool writesFrames = false,
    Duration quietTime = _quietTime,
  }) async {
    final List<double> shown = <double>[];
    final List<double> ended = <double>[];

    for (int i = 0; i < _repetitions; i++) {
      before();
      SchedulerBinding.instance.scheduleFrame();
      await _waitForFrames(Timeline.now, quietTime: quietTime);

      final int start = Timeline.now;

      change();
      SchedulerBinding.instance.scheduleFrame();
      await _waitForFrames(start, quietTime: quietTime);
      _addTimes(start, shown, ended);
      if (writesFrames) {
        _writeFrames(start);
      }
    }
    _write(title, shown);
    _write('$title, all ended', ended);
    await results.flush();
  }

  void _addTimes(int start, List<double> shown, List<double> ended) {
    final List<FrameTiming> timed = _framesFrom(start);

    if (timed.isEmpty) {
      return;
    }

    double msToEndOf(FrameTiming frame) =>
        (frame.timestampInMicroseconds(FramePhase.rasterFinish) - start) / 1000;

    shown.add(msToEndOf(timed.first));
    ended.add(msToEndOf(timed.last));
  }

  /// The time per frame of [move], from the start to the end of all of them,
  /// so it also counts what makes a frame wait.
  Future<void> _moves(String title, void Function(int step) move) async {
    /// The images it needs are made first.
    move(0);
    await _settle();
    move(_movesCount - 1);
    await _settle();

    final List<double> perFrame = <double>[];

    for (int repetition = 0; repetition < _repetitions; repetition++) {
      perFrame.add(await _timeFrames(move));
    }
    _write('$title, per frame', perFrame);
    await results.flush();
  }

  Future<double> _timeFrames(void Function(int step) move) async {
    final int start = Timeline.now;

    for (int i = 0; i < _movesCount; i++) {
      move(i);
      SchedulerBinding.instance.scheduleFrame();
      await SchedulerBinding.instance.endOfFrame;
    }
    await _waitForFrames(start);

    final List<FrameTiming> timed = _framesFrom(start)
        .take(_movesCount)
        .toList();

    return (timed.last.timestampInMicroseconds(FramePhase.rasterFinish) -
            start) /
        1000 /
        timed.length;
  }

  /// Drags [elements] as the mouse does, and times the wait after releasing.
  Future<void> _moveSelection(List<THElement> elements, String suffix) async {
    final List<double> perFrame = <double>[];
    final List<double> shown = <double>[];
    final List<double> ended = <double>[];
    final List<double> events = <double>[];
    final List<double> builds = <double>[];
    final List<double> rasters = <double>[];
    final List<double> releases = <double>[];
    double direction = 1;

    double ms(Duration duration) => duration.inMicroseconds / 1000;

    for (int i = 0; i < _repetitions; i++) {
      _select(elements);
      await _settle();

      final Offset start = _startDrag(
        elements.firstWhere(
          (THElement element) => (element is THPoint) || (element is THLine),
        ),
      );

      Offset at(int step) => start + Offset(direction * step, direction * step);

      final int dragged = Timeline.now;

      perFrame.add(
        await _timeFrames((int step) {
          final Stopwatch watch = Stopwatch()..start();

          controller.performSetLoupeFocus(at(step));
          controller.stateController.onPrimaryButtonDragUpdate(
            PointerMoveEvent(position: at(step), buttons: kPrimaryButton),
          );
          events.add(ms(watch.elapsed));
        }),
      );
      for (final FrameTiming frame in _framesFrom(dragged)) {
        builds.add(ms(frame.buildDuration));
        rasters.add(ms(frame.rasterDuration));
      }

      final int released = Timeline.now;

      controller.stateController.onPrimaryButtonDragEnd(
        PointerUpEvent(position: at(_movesCount)),
      );
      releases.add((Timeline.now - released) / 1000);
      SchedulerBinding.instance.scheduleFrame();
      await _waitForFrames(released);
      _addTimes(released, shown, ended);
      if (i == 0) {
        _writeFrames(released);
      }
      direction = -direction;
    }
    _write('drag of many selected$suffix, per frame', perFrame);
    _write('  its mouse event', events);
    _write('  its build', builds);
    _write('  its raster', rasters);
    _write('release after the drag$suffix', shown);
    _write('  its mouse event', releases);
    _write('release after the drag$suffix, all ended', ended);
    await results.flush();
  }

  /// Starts moving the selection from [element], as after pressing the mouse
  /// button on it. The press itself isn't sent: in a dense drawing it finds
  /// other elements too.
  Offset _startDrag(THElement element) {
    final Offset start = switch (element) {
      THPoint _ => element.position.coordinates,
      THLine _ =>
        element.getLineSegments(controller.th2File).first.endPoint.coordinates,
      _ => throw ArgumentError.value(element, 'element'),
    };

    selection.setDragStartCoordinatesFromCanvasCoordinates(start);
    controller.stateController.setState(MPTH2FileEditStateType.movingElements);

    return controller.offsetCanvasToScreen(start);
  }

  /// The median, the lowest and the highest.
  void _write(String title, List<double> milliseconds) {
    final List<double> sorted = List<double>.of(milliseconds)..sort();

    results.writeln(
      '$title | '
      '${sorted.isEmpty ? 'none' : '${sorted[sorted.length ~/ 2].toStringAsFixed(1)} | '
                '${sorted.first.toStringAsFixed(1)} to '
                '${sorted.last.toStringAsFixed(1)}'}',
    );
  }
}
