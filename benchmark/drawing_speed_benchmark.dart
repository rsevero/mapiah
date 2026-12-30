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
/// A third argument, `move`, only times the drag of the selection.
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
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

const Duration _settleTime = Duration(seconds: 3);

/// In a release build, Flutter reports the frames about once per second.
const Duration _quietTime = Duration(milliseconds: 1250);
const Duration _pollTime = Duration(milliseconds: 50);
const Duration _maxChangeTime = Duration(seconds: 40);
const int _repetitions = 3;
const int _movesCount = 40;
const double _moveStep = 3.0;
const double _zoomFactor = 1.25;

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
    isMoveOnly: (arguments.length > 2) && (arguments[2] == 'move'),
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
  final bool isMoveOnly;
  final List<FrameTiming> _frames = <FrameTiming>[];
  int _lastReport = 0;

  _Benchmark({
    required this.controller,
    required this.scrap,
    required this.results,
    required this.isMoveOnly,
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

      if (isMoveOnly) {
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

  Future<void> _waitForFrames(int start) async {
    while ((Timeline.now - start < _maxChangeTime.inMicroseconds) &&
        (_framesFrom(start).isEmpty ||
            (Timeline.now - _lastReport < _quietTime.inMicroseconds))) {
      await Future<void>.delayed(_pollTime);
    }
  }

  /// Times [change]: until it is shown, and until its last frame.
  Future<void> _change(
    String title, {
    required void Function() before,
    required void Function() change,
  }) async {
    final List<double> shown = <double>[];
    final List<double> ended = <double>[];

    for (int i = 0; i < _repetitions; i++) {
      before();
      SchedulerBinding.instance.scheduleFrame();
      await _waitForFrames(Timeline.now);

      final int start = Timeline.now;

      change();
      SchedulerBinding.instance.scheduleFrame();
      await _waitForFrames(start);
      _addTimes(start, shown, ended);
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
    double direction = 1;

    for (int i = 0; i < _repetitions; i++) {
      _select(elements);
      await _settle();

      final Offset start = _startDrag(
        elements.firstWhere(
          (THElement element) => (element is THPoint) || (element is THLine),
        ),
      );

      Offset at(int step) => start + Offset(direction * step, direction * step);

      perFrame.add(
        await _timeFrames((int step) {
          controller.performSetLoupeFocus(at(step));
          controller.stateController.onPrimaryButtonDragUpdate(
            PointerMoveEvent(position: at(step), buttons: kPrimaryButton),
          );
        }),
      );

      final int released = Timeline.now;

      controller.stateController.onPrimaryButtonDragEnd(
        PointerUpEvent(position: at(_movesCount)),
      );
      SchedulerBinding.instance.scheduleFrame();
      await _waitForFrames(released);
      _addTimes(released, shown, ended);
      direction = -direction;
    }
    _write('drag of many selected$suffix, per frame', perFrame);
    _write('release after the drag$suffix', shown);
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
