// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda

/// Measures how long the search of what is under the mouse pointer takes with
/// the Select tool, over an empty place, which is the worst case. See
/// `docs/plans/2026-12-28-select-tool-hover-pointer.md`. Read _Timing Tests_
/// in `AGENTS.md` before running it:
///
/// `flutter build linux --release -t benchmark/select_tool_hover_benchmark.dart`
/// `build/linux/x64/release/bundle/mapiah <drawing.th2>`
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';

const int _generatedElementsPerType = 5000;
const int _generatedColumns = 100;
const double _generatedSpacing = 40.0;
const int _rounds = 15;
const int _movesPerRound = 200;
const List<double> _zooms = <double>[1.01, 1.0];
const Size _screenSize = Size(1600, 900);

Future<void> main(List<String> arguments) async {
  WidgetsFlutterBinding.ensureInitialized();
  MPLocator().appLocalizations = AppLocalizationsEn();

  for (final String path in arguments) {
    await _measure(path, File(path).readAsBytesSync());
  }
  await _measure('generated.th2', utf8.encode(_generatedDrawing()));

  exit(0);
}

/// Points and lines of 10 Bézier curves each, in a grid.
String _generatedDrawing() {
  final StringBuffer drawing = StringBuffer('encoding utf-8\nscrap s1\n');

  for (int i = 0; i < _generatedElementsPerType; i++) {
    final double x = (i % _generatedColumns) * _generatedSpacing;
    final double y = (i ~/ _generatedColumns) * _generatedSpacing;

    drawing.writeln('point $x $y station');
    drawing.writeln('line wall');
    drawing.writeln('${x + 5} ${y + 10}');
    for (int j = 0; j < 10; j++) {
      final double start = x + 5 + (j * 2);

      drawing.writeln(
        '${start + 0.5} ${y + 12} ${start + 1.5} ${y + 8} '
        '${start + 2} ${y + 10}',
      );
    }
    drawing.writeln('endline');
  }
  drawing.writeln('endscrap');

  return drawing.toString();
}

Future<void> _measure(String name, Uint8List bytes) async {
  final TH2FileEditController controller = MPLocator().mpGeneralController
      .getTH2FileEditController(filename: name, fileBytes: bytes);

  await controller.load();
  controller.updateScreenSize(_screenSize);

  final THScrap scrap = controller.th2File.getScraps().reduce(
    (THScrap a, THScrap b) =>
        (a.childrenMPIDs.length >= b.childrenMPIDs.length) ? a : b,
  );

  controller.setActiveScrap(scrap.mpID);
  controller.setCanvasScale(1.0);
  controller.centerCanvasOn(scrap.getBoundingBox(controller)!.center);

  final Offset emptyPlace = _emptyPlace(controller);
  final List<double> moves = <double>[];
  final List<double> movesAfterZoom = <double>[];

  for (int round = 0; round < _rounds; round++) {
    controller.setCanvasScale(_zooms[round % _zooms.length]);
    movesAfterZoom.add(_microseconds(controller, emptyPlace, 1));
    moves.add(_microseconds(controller, emptyPlace, _movesPerRound));
  }

  stdout.writeln(
    '$name: ${scrap.childrenMPIDs.length} elements in the scrap\n'
    '  one move: ${_summary(moves)}\n'
    '  first move after a zoom: ${_summary(movesAfterZoom)}',
  );
}

/// A place of the screen with nothing under it at both zooms measured.
Offset _emptyPlace(TH2FileEditController controller) {
  for (double y = 0; y < _screenSize.height; y += 5) {
    for (double x = 0; x < _screenSize.width; x += 5) {
      final Offset place = Offset(x, y);

      if (_zooms.every((double zoom) {
        controller.setCanvasScale(zoom);

        return !controller.selectionController.isOverSelectableElement(place);
      })) {
        return place;
      }
    }
  }

  throw StateError('There is no empty place on the screen.');
}

double _microseconds(
  TH2FileEditController controller,
  Offset place,
  int moves,
) {
  final Stopwatch stopwatch = Stopwatch()..start();

  for (int i = 0; i < moves; i++) {
    controller.selectionController.isOverSelectableElement(place);
  }

  return stopwatch.elapsedMicroseconds / moves;
}

String _summary(List<double> microseconds) {
  final List<double> sorted = List<double>.of(microseconds)..sort();

  return 'median ${sorted[sorted.length ~/ 2].toStringAsFixed(1)} µs, '
      'from ${sorted.first.toStringAsFixed(1)} '
      'to ${sorted.last.toStringAsFixed(1)} µs';
}
