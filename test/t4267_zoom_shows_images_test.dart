// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
import 'package:mapiah/src/widgets/mp_base_layers_widget.dart';
import 'package:mapiah/src/widgets/mp_selected_elements_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

const Size _screenSize = Size(800, 600);

const double _zoomFactor = 1.3;

/// Enough lines on the screen for the sharp drawing to take about 12 pieces.
const int _severalPiecesCount =
    12 * mpCanvasPieceMaxWeight ~/ mpElementDrawingWeight;

/// How far, in pixels, a scaled image may draw something from where it is.
const int _maxShift = 3;

/// While a zoom lasts, the images of a big drawing are drawn scaled, and the
/// drawing is only drawn again, once, after the zoom.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  const Key layersKey = ValueKey<String>('layers');
  const Key selectedKey = ValueKey<String>('selected');
  late TH2FileEditController controller;

  Future<void> open(int count) async {
    final StringBuffer content = StringBuffer('encoding utf-8\nscrap s1\n');

    for (int i = 0; i < count; i++) {
      final int x = ((i % 20) * 38) - 380;
      final int y = (((i ~/ 20) % 20) * 28) - 280;

      content.write(
        '  line wall\n    $x $y\n    ${x + 25} ${y + 20}\n  endline\n',
      );
    }
    content.write('endscrap\n');

    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4267.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(content.toString())),
    );
    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.devicePixelRatio = 1.0;
    controller.updateScreenSize(_screenSize);
    controller.setCanvasScale(1.0);
    controller.centerCanvasOn(Offset.zero);
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);
  }

  /// With the images of a drawing of [count] lines made, if it has any.
  Future<void> pumpLayers(WidgetTester tester, {int count = 400}) async {
    await tester.runAsync(() => open(count));
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: <Widget>[
            MPBaseLayersWidget(
              key: layersKey,
              th2FileEditController: controller,
            ),
            MPSelectedElementsWidget(
              key: selectedKey,
              th2FileEditController: controller,
            ),
          ],
        ),
      ),
    );
    await tester.pump(mpCanvasTilesIdleDelay);
    await tester.pump();
  }

  THElementsPainter painterOf(WidgetTester tester, Key key) => tester
      .widgetList<CustomPaint>(
        find.descendant(
          of: find.byKey(key),
          matching: find.byType(CustomPaint),
        ),
      )
      .map((CustomPaint paint) => paint.painter)
      .whereType<THElementsPainter>()
      .single;

  /// Draws a frame without waiting: `tester.pump` only returns once all the
  /// pieces of the sharp drawing are made.
  void drawFrame(WidgetTester tester) {
    tester.binding.handleBeginFrame(null);
    tester.binding.handleDrawFrame();
  }

  /// Ends the zoom, and draws the frame that starts the sharp drawing.
  void startPieces(WidgetTester tester) {
    unawaited(tester.binding.delayed(mpCanvasZoomEndDelay));
    drawFrame(tester);
    expect(painterOf(tester, layersKey).debugIsMakingTiles, isTrue);
  }

  /// Ends the zoom, and waits for the images of the sharp drawing, made in
  /// pieces outside the test's clock.
  Future<void> pumpSharp(WidgetTester tester, List<Key> keys) async {
    await tester.pump(mpCanvasZoomEndDelay);
    await tester.pump();
    for (int i = 0; i < 500; i++) {
      if (!keys.any((Key key) => painterOf(tester, key).debugIsMakingTiles)) {
        break;
      }
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }
    for (final Key key in keys) {
      expect(painterOf(tester, key).debugIsMakingTiles, isFalse);
    }
    await tester.pump();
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

  testWidgets('a zoom draws the images scaled, and the drawing only once '
      'after it', (WidgetTester tester) async {
    await pumpLayers(tester);

    final THElementsPainter painter = painterOf(tester, layersKey);
    final int prepared = controller.baseLayersRecordingAux.debugRecordingsCount;
    final List<ui.Image> images = painter.debugTiles.values.toList();

    expect(images, isNotEmpty);

    /// Each step comes before the time after which the zoom ends.
    for (int step = 1; step <= 3; step++) {
      controller.setCanvasScale(1 + ((_zoomFactor - 1) * step / 3));
      await tester.pump(mpCanvasZoomEndDelay ~/ 2);
      expect(painterOf(tester, layersKey), same(painter));
      expect(painter.debugTiles.values, images);
    }
    expect(painter.recording.debugRecordsCount, 1);
    expect(controller.baseLayersRecordingAux.debugRecordingsCount, prepared);

    late final Uint8List scaled;

    await tester.runAsync(() async => scaled = await pixels(painter));

    await pumpSharp(tester, <Key>[layersKey]);

    final THElementsPainter sharp = painterOf(tester, layersKey);

    expect(sharp, isNot(same(painter)));
    expect(painter.debugTileCount, 0);
    expect(sharp.debugTileCount, greaterThan(0));
    expect(
      controller.baseLayersRecordingAux.debugRecordingsCount,
      prepared + 1,
    );

    /// Both draw the same things at the same places.
    late final Uint8List drawn;

    await tester.runAsync(() async => drawn = await pixels(sharp));

    final int width = _screenSize.width.toInt();
    final int height = _screenSize.height.toInt();
    int found = 0;
    int missing = 0;

    bool isDrawnNear(int x, int y) {
      for (int dy = -_maxShift; dy <= _maxShift; dy++) {
        for (int dx = -_maxShift; dx <= _maxShift; dx++) {
          if (scaled[(((y + dy) * width + x + dx) * 4) + 3] != 0) {
            return true;
          }
        }
      }

      return false;
    }

    for (int y = _maxShift; y < height - _maxShift; y++) {
      for (int x = _maxShift; x < width - _maxShift; x++) {
        if (drawn[((y * width + x) * 4) + 3] == 0) {
          continue;
        }
        found++;
        if (!isDrawnNear(x, y)) {
          missing++;
        }
      }
    }
    expect(found, greaterThan(0));
    expect(missing, 0);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a zoom while the sharp images are made cancels them and keeps '
      'showing the ones of before', (WidgetTester tester) async {
    await pumpLayers(tester, count: _severalPiecesCount);

    final THElementsPainter painter = painterOf(tester, layersKey);
    final List<ui.Image> images = painter.debugTiles.values.toList();

    controller.setCanvasScale(_zoomFactor);
    await tester.pump();
    startPieces(tester);

    final THElementsPainter cancelled = painterOf(tester, layersKey);

    expect(cancelled, isNot(same(painter)));
    expect(painter.debugTiles.values, images);

    controller.setCanvasScale(_zoomFactor * _zoomFactor);
    drawFrame(tester);
    expect(painterOf(tester, layersKey), same(cancelled));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump();
    expect(cancelled.debugTileCount, 0);
    expect(painter.debugTiles.values, images);

    await pumpSharp(tester, <Key>[layersKey]);

    final THElementsPainter sharp = painterOf(tester, layersKey);

    expect(sharp, isNot(same(cancelled)));
    expect(sharp.debugTileCount, greaterThan(0));
    expect(painter.debugTileCount, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the pieces of the sharp drawing are shown while the others are '
      'made', (WidgetTester tester) async {
    await pumpLayers(tester, count: _severalPiecesCount);

    final THElementsPainter painter = painterOf(tester, layersKey);

    controller.setCanvasScale(_zoomFactor);
    await tester.pump();
    startPieces(tester);

    final THElementsPainter making = painterOf(tester, layersKey);

    /// `expect` can't be called while a pump goes on: checked after it.
    final List<(bool, int, bool)> shown = <(bool, int, bool)>[];

    expect(making.debugIsShowingPieces, isFalse);
    making.piecesNotifier!.addListener(() {
      shown.add((
        making.debugIsShowingPieces,
        making.debugTileCount,
        painter.debugTileCount > 0,
      ));
    });
    await pumpSharp(tester, <Key>[layersKey]);
    expect(shown, isNotEmpty);
    expect(shown, everyElement((true, 0, true)));
    expect(making.debugIsShowingPieces, isFalse);
    expect(making.debugTileCount, greaterThan(0));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a change of the drawing, or closing it, while the sharp images '
      'are made cancels them', (WidgetTester tester) async {
    await pumpLayers(tester, count: _severalPiecesCount);

    final THElementsPainter painter = painterOf(tester, layersKey);

    Future<THElementsPainter> startSharp(double scale) async {
      controller.setCanvasScale(scale);
      await tester.pump();
      startPieces(tester);

      return painterOf(tester, layersKey);
    }

    Future<void> waitPieces() async {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
    }

    final THElementsPainter making = await startSharp(_zoomFactor);

    controller.triggerAllElementsRedraw();
    drawFrame(tester);
    expect(painterOf(tester, layersKey), isNot(same(making)));
    expect(painterOf(tester, layersKey).debugIsMakingTiles, isFalse);
    expect(painter.debugTileCount, 0);
    await waitPieces();
    expect(making.debugTileCount, 0);

    await tester.pump(mpCanvasTilesIdleDelay);
    await tester.pump();

    final THElementsPainter closed = await startSharp(1);

    await tester.pumpWidget(const SizedBox.shrink());
    await waitPieces();
    expect(closed.debugTileCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a change of the drawing ends the zoom', (
    WidgetTester tester,
  ) async {
    await pumpLayers(tester);

    final THElementsPainter painter = painterOf(tester, layersKey);

    controller.setCanvasScale(_zoomFactor);
    await tester.pump();
    expect(painterOf(tester, layersKey), same(painter));

    controller.triggerAllElementsRedraw();
    await tester.pump();
    expect(painterOf(tester, layersKey), isNot(same(painter)));

    /// Also with both in the same frame, as in an edit that also zooms.
    await tester.pump(mpCanvasTilesIdleDelay);
    await tester.pump();

    final THElementsPainter changed = painterOf(tester, layersKey);

    expect(changed.debugTileCount, greaterThan(0));
    controller.setCanvasScale(1);
    controller.selectionController.setSelectedElements(<THElement>[
      controller.th2File.getLines().first,
    ], setState: true);
    controller.triggerSelectedListChanged();
    await tester.pump();
    expect(painterOf(tester, layersKey), isNot(same(changed)));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a big selection is also shown scaled', (
    WidgetTester tester,
  ) async {
    await pumpLayers(tester);
    controller.selectionController.setSelectedElements(
      controller.th2File.getLines().take(300).toList(),
      setState: true,
    );
    controller.triggerSelectedListChanged();
    await tester.pump();
    await tester.pump(mpCanvasTilesIdleDelay);
    await tester.pump();

    final THElementsPainter painter = painterOf(tester, selectedKey);

    expect(painter.debugTileCount, greaterThan(0));
    controller.setCanvasScale(_zoomFactor);
    await tester.pump();
    expect(painterOf(tester, selectedKey), same(painter));
    await pumpSharp(tester, <Key>[layersKey, selectedKey]);
    expect(painterOf(tester, selectedKey), isNot(same(painter)));
    expect(painterOf(tester, selectedKey).debugTileCount, greaterThan(0));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a small drawing, without images, is drawn at each step', (
    WidgetTester tester,
  ) async {
    await pumpLayers(tester, count: 3);

    final THElementsPainter painter = painterOf(tester, layersKey);

    expect(painter.debugTileCount, 0);
    controller.setCanvasScale(_zoomFactor);
    await tester.pump();
    expect(painterOf(tester, layersKey), isNot(same(painter)));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a zoom also shows the images kept from before a change of the '
      'selection', (WidgetTester tester) async {
    await pumpLayers(tester);
    controller.selectionController.setSelectedElements(<THElement>[
      controller.th2File.getLines().first,
    ], setState: true);
    controller.triggerSelectedListChanged();
    await tester.pump();

    final THElementsPainter painter = painterOf(tester, layersKey);

    expect(painter.debugTileCount, greaterThan(0));
    expect(painter.recording.debugRecordsCount, 0);
    controller.setCanvasScale(_zoomFactor);
    await tester.pump();
    expect(painterOf(tester, layersKey), same(painter));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the loupe has images of a small drawing too, but a zoom draws '
      'them again', (WidgetTester tester) async {
    await tester.runAsync(() => open(3));

    final ValueNotifier<MPMagnifiedArea> area = ValueNotifier<MPMagnifiedArea>(
      MPMagnifiedArea(
        screenRect: Rect.fromCenter(
          center: _screenSize.center(Offset.zero),
          width: 50,
          height: 50,
        ),
        magnification: 4,
      ),
    );

    addTearDown(area.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: MPBaseLayersWidget(
          key: layersKey,
          th2FileEditController: controller,
          magnifiedArea: area,
        ),
      ),
    );

    final THElementsPainter painter = painterOf(tester, layersKey);

    expect(painter.debugTileCount, greaterThan(0));
    controller.setCanvasScale(_zoomFactor);
    await tester.pump();
    expect(painterOf(tester, layersKey), isNot(same(painter)));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'the mouse wheel over the drawing shows the images scaled, on the '
    'canvas and in the loupe',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 720);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.runAsync(() async {
        await mpLocator.mpSettingsController.initialized;
        await open(400);
      });
      mpLocator.mpGeneralController.addFileTab(controller.th2File.filename);
      await tester.pumpWidget(
        buildTH2FileTabsPageTestApp(th2FileEditController: controller),
      );
      await tester.pumpAndSettle();

      final int mpID = controller.th2FileMPID;
      final Offset position =
          tester.getTopLeft(find.byKey(ValueKey('MPListenerWidget|$mpID'))) +
          const Offset(500, 200);
      final TestPointer pointer = TestPointer(1, PointerDeviceKind.mouse);

      await tester.sendEventToBinding(pointer.hover(position));
      await tester.pump();
      await tester.pump(mpCanvasTilesIdleDelay);
      await tester.pump();

      final List<Key> keys = <Key>[
        ValueKey<String>('MPBaseLayersWidget|$mpID'),
        ValueKey<String>('loupe|MPBaseLayersWidget|$mpID'),
      ];
      final List<THElementsPainter> painters = <THElementsPainter>[
        for (final Key key in keys) painterOf(tester, key),
      ];

      expect(
        painters.map((THElementsPainter painter) => painter.debugTileCount),
        everyElement(greaterThan(0)),
      );

      for (final double delta in const <double>[-100, -100, 100, 100, 100]) {
        final double scale = controller.canvasScale;

        await tester.sendEventToBinding(pointer.scroll(Offset(0, delta)));
        await tester.pump(mpCanvasZoomEndDelay ~/ 2);
        expect(controller.canvasScale, isNot(scale));
        for (int i = 0; i < keys.length; i++) {
          expect(painterOf(tester, keys[i]), same(painters[i]));
        }
      }

      await pumpSharp(tester, keys);
      for (int i = 0; i < keys.length; i++) {
        expect(painterOf(tester, keys[i]), isNot(same(painters[i])));
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    },
  );
}
