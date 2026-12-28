// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_loupe_aux.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/helpers/mp_base_layers_painters_aux.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobx/mobx.dart' as mobx;
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const Size _screenSize = Size(1600, 1200);

/// The edges of the same drawing are smoothed slightly differently in tiles
/// made in blocks of other sizes, as pans also do: up to this difference in
/// a color channel, of 255, and in this part of the channels. An element that
/// is missing, or left behind, differs much more.
const int _maxSmoothingDifference = 48;
const double _maxSmoothedPart = 0.002;

bool sameDrawing(Uint8List a, Uint8List b) {
  int smoothed = 0;

  for (int i = 0; i < a.length; i++) {
    final int difference = (a[i] - b[i]).abs();

    if (difference > _maxSmoothingDifference) {
      return false;
    }
    if (difference > 0) {
      smoothed++;
    }
  }

  return (a.length == b.length) && (smoothed <= a.length * _maxSmoothedPart);
}

/// Drags the selection by [delta] from [start], in canvas coordinates, as the
/// mouse does.
void dragSelection(
  TH2FileEditController controller, {
  required Offset start,
  required Offset delta,
}) {
  controller.stateController.onPrimaryButtonPointerDown(
    PointerDownEvent(
      position: controller.offsetCanvasToScreen(start),
      buttons: kPrimaryButton,
    ),
  );
  for (final double part in const <double>[0.05, 0.5, 1.0]) {
    controller.stateController.onPrimaryButtonDragUpdate(
      PointerMoveEvent(
        position: controller.offsetCanvasToScreen(start + (delta * part)),
        buttons: kPrimaryButton,
      ),
    );
  }
  controller.stateController.onPrimaryButtonDragEnd(
    PointerUpEvent(position: controller.offsetCanvasToScreen(start + delta)),
  );
}

extension on THElement {
  Offset startOf(TH2FileEditController controller) => (this as THLine)
      .getLineSegments(controller.th2File)
      .first
      .endPoint
      .coordinates;
}

/// A selection change only makes again the tiles around the elements that
/// change, and draws the same as from nothing.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  late TH2FileEditController controller;
  late MPCanvasRecording recording;
  final List<THElementsPainter> used = <THElementsPainter>[];

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    mpLocator.mpSettingsController.setEnum(
      MPSettingID.TH2Edit_VisualizationMethod,
      MPTH2EditVisualizationMethod.therionUIS,
    );

    const List<String> points = <String>['stalactite', 'station', 'blocks'];
    const List<String> lines = <String>['wall', 'pit', 'floor-step'];
    final StringBuffer content = StringBuffer('encoding utf-8\nscrap s1\n');
    int i = 0;

    for (int x = -760; x <= 760; x += 95) {
      for (int y = -560; y <= 560; y += 112) {
        content.write('  point $x $y ${points[i % 3]}\n');
        content.write(
          '  line ${lines[i % 3]}\n    $x $y\n'
          '    ${x + 20} ${y + 60} ${x + 50} ${y - 30} ${x + 70} ${y + 40}\n'
          '  endline\n',
        );
        i++;
      }
    }
    content.write(
      '  point -500 300 label -align right -text "A label with a text much '
      'longer than the usual margin of the drawing, over many tiles of it"\n'
      '  line border -id b1 -close on\n    -200 -200\n    200 -200\n'
      '    0 100\n    -200 -200\n  endline\n'
      '  area water\n    b1\n  endarea\nendscrap\n',
    );

    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4262.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(content.toString())),
    );
    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.devicePixelRatio = 1.0;
    controller.updateScreenSize(_screenSize);
    controller.setCanvasScale(1.0);
    controller.centerCanvasOn(Offset.zero);
    addTearDown(
      mobx.autorun((_) {
        recording = controller.baseLayersRecordingAux.recording;
      }).call,
    );
  });

  tearDown(() {
    for (final THElementsPainter painter in used) {
      painter.releaseRecording();
    }
    used.clear();
    mpLocator.mpSettingsController.resetEnum(
      MPSettingID.TH2Edit_VisualizationMethod,
    );
  });

  THElementsPainter painterOf(
    MPCanvasRecording recording, {
    ValueListenable<MPMagnifiedArea>? magnifiedArea,
  }) {
    final THElementsPainter painter = THElementsPainter(
      painters: recording.painters,
      recording: recording,
      th2FileEditController: controller,
      reuseRecording: true,
      rasterizeRecording: true,
      magnifiedArea: magnifiedArea,
    );

    used.add(painter);

    return painter;
  }

  Future<Uint8List> pixels(THElementsPainter painter) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();

    painter.paint(Canvas(recorder), _screenSize);

    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(
      _screenSize.width.toInt(),
      _screenSize.height.toInt(),
    );
    final ByteData bytes = (await image.toByteData())!;

    image.dispose();
    picture.dispose();

    return bytes.buffer.asUint8List();
  }

  /// The pixels of the drawing as it is now, from painters built from
  /// nothing, also in tiles.
  Future<Uint8List> freshPixels({
    ValueListenable<MPMagnifiedArea>? magnifiedArea,
  }) async {
    final THElementsPainter painter = painterOf(
      MPCanvasRecording(
        painters: MPBaseLayersPaintersAux(th2FileEditController: controller)
            .painters(ideBridgeController: null, onImageLoading: (_, _) {}),
      ),
      magnifiedArea: magnifiedArea,
    );

    await pixels(painter);

    return pixels(painter);
  }

  /// The painter that replaces [old], as Flutter does it.
  THElementsPainter replace(THElementsPainter old) {
    final THElementsPainter painter = painterOf(
      recording,
      magnifiedArea: old.magnifiedArea,
    );

    expect(painter.shouldRepaint(old), isTrue);
    expect(old.debugTileCount, 0);

    return painter;
  }

  Future<THElementsPainter> withTiles() async {
    final THElementsPainter painter = painterOf(recording);

    await pixels(painter);
    await pixels(painter);
    expect(painter.debugTileCount, greaterThan(12));

    return painter;
  }

  THElement label() => controller.th2File.getPoints().last;

  test('selecting and deselecting draws the same as from nothing, without '
      'recording the whole drawing', () async {
    THElementsPainter painter = await withTiles();
    final List<THElement> lines = controller.th2File.getLines().toList();
    final List<THElement> elements = <THElement>[
      controller.th2File.getPoints().first,
      controller.th2File.getPoints().elementAt(90),
      lines.first,
      lines[50],
      lines.last,
      label(),
      controller.th2File.getAreas().single,
    ];

    for (final THElement element in elements) {
      controller.selectionController.setSelectedElements(<THElement>[
        element,
      ], setState: true);
      painter = replace(painter);
      expect(sameDrawing(await pixels(painter), await freshPixels()), isTrue);
      expect(recording.debugRecordsCount, 0);
    }

    controller.selectionController.deselectAllElements();
    painter = replace(painter);
    expect(sameDrawing(await pixels(painter), await freshPixels()), isTrue);
    expect(recording.debugRecordsCount, 0);
  });

  test('the images far from the element are the same ones, and those of a '
      'long label are not', () async {
    THElementsPainter painter = await withTiles();

    Future<int> keptTiles(THElement element) async {
      final Set<ui.Image> before = Set<ui.Image>.identity()
        ..addAll(painter.debugTiles.values);

      controller.selectionController.setSelectedElements(<THElement>[element]);
      painter = replace(painter);
      await pixels(painter);

      return painter.debugTiles.values.where(before.contains).length;
    }

    final int all = painter.debugTileCount;
    final int keptWithPoint = await keptTiles(
      controller.th2File.getPoints().first,
    );

    expect(keptWithPoint, greaterThanOrEqualTo(all - 9));
    expect(keptWithPoint, lessThan(all));

    controller.selectionController.deselectAllElements();
    painter = replace(painter);
    await pixels(painter);
    expect(await keptTiles(label()), lessThan(keptWithPoint));
  });

  test('a pan and a zoom after a selection change draw the same as from '
      'nothing', () async {
    THElementsPainter painter = await withTiles();

    controller.selectionController.setSelectedElements(<THElement>[label()]);
    painter = replace(painter);
    await pixels(painter);

    for (final Offset delta in const <Offset>[
      Offset(300, 0),
      Offset(700, -400),
      Offset(-1500, 900),
    ]) {
      controller.moveCanvasByScreenDelta(delta);
      expect(sameDrawing(await pixels(painter), await freshPixels()), isTrue);
    }

    /// The first frame after a zoom has no tiles.
    controller.setCanvasScale(1.7);
    painter = replace(painter);
    await pixels(painter);
    await pixels(painter);
    controller.selectionController.deselectAllElements();
    painter = replace(painter);
    expect(sameDrawing(await pixels(painter), await freshPixels()), isTrue);
  });

  test('dragging the selected elements draws the same as from nothing, without '
      'recording the whole drawing', () async {
    THElementsPainter painter = await withTiles();
    final List<THElement> lines = controller.th2File.getLines().toList();

    for (final (THElement element, Offset start) in <(THElement, Offset)>[
      (lines.first, lines.first.startOf(controller)),
      (controller.th2File.getAreas().single, const Offset(-200, -200)),
    ]) {
      controller.selectionController.setSelectedElements(<THElement>[
        element,
      ], setState: true);
      painter = replace(painter);
      await pixels(painter);

      final MPCanvasRecording before = recording;

      dragSelection(controller, start: start, delta: const Offset(60, 45));

      /// The border lines of a selected area are drawn under it.
      if (element is THArea) {
        expect(recording, isNot(same(before)));
        painter = replace(painter);
      } else {
        expect(recording, same(before));
      }
      expect(sameDrawing(await pixels(painter), await freshPixels()), isTrue);

      controller.selectionController.deselectAllElements();
      painter = replace(painter);
      expect(sameDrawing(await pixels(painter), await freshPixels()), isTrue);
      expect(recording.debugRecordsCount, 0);
    }
  });

  test('the loupe also keeps its images', () async {
    final ValueNotifier<MPMagnifiedArea> area = ValueNotifier<MPMagnifiedArea>(
      MPLoupeAux.magnifiedArea(focus: const Offset(800, 600), magnification: 4),
    );

    addTearDown(area.dispose);

    THElementsPainter painter = painterOf(recording, magnifiedArea: area);

    await pixels(painter);
    await pixels(painter);

    final Set<ui.Image> before = Set<ui.Image>.identity()
      ..addAll(painter.debugTiles.values);

    /// Far from the loupe, then under it.
    for (final (THElement element, bool isKept) in <(THElement, bool)>[
      (controller.th2File.getPoints().first, true),
      (controller.th2File.getAreas().single, false),
    ]) {
      controller.selectionController.setSelectedElements(<THElement>[element]);
      painter = replace(painter);

      final Uint8List drawn = await pixels(painter);

      expect(painter.debugTiles.values.every(before.contains), isKept);

      final Uint8List fresh = await freshPixels(magnifiedArea: area);

      expect(sameDrawing(drawn, fresh), isTrue);
    }
  });

  test('a change of anything else keeps no image', () async {
    THElementsPainter painter = await withTiles();

    mobx.runInAction(() {
      controller.triggerNonSelectedElementsRedraw();
      controller.selectionController.setSelectedElements(<THElement>[label()]);
    });
    painter = replace(painter);
    expect(painter.debugTileCount, 0);
    expect(recording.change, isNull);
  });
}
