// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_loupe_aux.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/types/mp_canvas_recording.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
import 'package:mapiah/src/widgets/mp_base_layers_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const Size _screenSize = Size(400, 300);
const double _magnification = 4.0;

/// Draws squares of many colors all around the canvas origin: enough of them
/// for a recording that is drawn into tiles.
class _SquaresPainter extends CustomPainter {
  int paintCount = 0;

  @override
  void paint(Canvas canvas, Size size) {
    paintCount++;

    for (int x = -1000; x <= 1000; x += 11) {
      for (int y = -1000; y <= 1000; y += 13) {
        canvas.drawRect(
          Rect.fromLTWH(x.toDouble(), y.toDouble(), 5, 4),
          Paint()
            ..color = Color(0xFF000000 | ((x * 7919 + y * 104729) & 0xFFFFFF)),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The images the zoom loupe keeps of the drawing, and the release of the
/// images of the files that aren't shown.
void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  Future<TH2FileEditController> openDrawing() async {
    final StringBuffer content = StringBuffer('encoding utf-8\nscrap s1\n');

    for (int i = 0; i < 400; i++) {
      content.write(
        '  line wall\n    ${i % 90} 5\n    7 ${i % 70}\n  endline\n',
      );
    }
    content.write('endscrap\n');

    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: p.join(Directory.systemTemp.path, 'mapiah-t4256.th2'),
          fileBytes: Uint8List.fromList(utf8.encode(content.toString())),
        );

    await controller.load();
    controller.devicePixelRatio = 1.0;
    controller.updateScreenSize(_screenSize);
    controller.setCanvasScale(2.0);
    controller.centerCanvasOn(Offset.zero);

    return controller;
  }

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });

  MPMagnifiedArea areaAt(Offset focus) =>
      MPLoupeAux.magnifiedArea(focus: focus, magnification: _magnification);

  /// The loupe's pixels, with its view centered on [focus].
  Future<Uint8List> loupePixels(THElementsPainter painter, Offset focus) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    canvas.transform(
      MPLoupeAux.contentTransform(
        focus: focus,
        magnification: _magnification,
      ).storage,
    );
    painter.paint(canvas, _screenSize);

    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(
      mpLoupeSize.toInt(),
      mpLoupeSize.toInt(),
    );
    final ByteData bytes = (await image.toByteData())!;

    image.dispose();
    picture.dispose();

    return bytes.buffer.asUint8List();
  }

  test('the loupe draws the same pixels from its images as from the '
      'recording, also at the edges of the screen', () async {
    final TH2FileEditController controller = await openDrawing();
    final ValueNotifier<MPMagnifiedArea> area = ValueNotifier<MPMagnifiedArea>(
      areaAt(const Offset(200, 150)),
    );
    final THElementsPainter painter = THElementsPainter(
      painters: <CustomPainter>[_SquaresPainter()],
      th2FileEditController: controller,
      reuseRecording: true,
      rasterizeRecording: true,
      magnifiedArea: area,
    );
    final THElementsPainter reference = THElementsPainter(
      painters: <CustomPainter>[_SquaresPainter()],
      th2FileEditController: controller,
      reuseRecording: true,
    );

    await loupePixels(painter, const Offset(200, 150));

    for (final Offset focus in const <Offset>[
      Offset(200, 150),
      Offset(213, 141),
      Offset.zero,
      Offset(399, 299),
    ]) {
      area.value = areaAt(focus);

      final Uint8List pixels = await loupePixels(painter, focus);

      expect(painter.debugTileCount, greaterThan(0));
      expect(pixels.any((int value) => value != 0), isTrue);
      expect(pixels, await loupePixels(reference, focus));
    }
  });

  test('the loupe keeps few images, and moves of the mouse do not record the '
      'drawing again', () async {
    final TH2FileEditController controller = await openDrawing();
    const int maxTiles = 40;
    final _SquaresPainter squares = _SquaresPainter();
    final ValueNotifier<MPMagnifiedArea> area = ValueNotifier<MPMagnifiedArea>(
      areaAt(Offset.zero),
    );
    final THElementsPainter painter = THElementsPainter(
      painters: <CustomPainter>[squares],
      th2FileEditController: controller,
      reuseRecording: true,
      rasterizeRecording: true,
      maxTiles: maxTiles,
      magnifiedArea: area,
    );

    await loupePixels(painter, Offset.zero);

    int mostTiles = 0;

    for (double y = 0; y < _screenSize.height; y += 60) {
      for (double x = 0; x < _screenSize.width; x += 40) {
        area.value = areaAt(Offset(x, y));
        await loupePixels(painter, Offset(x, y));
        mostTiles = (painter.debugTileCount > mostTiles)
            ? painter.debugTileCount
            : mostTiles;
      }
    }

    expect(mostTiles, greaterThan(9));
    expect(mostTiles, lessThanOrEqualTo(maxTiles));

    /// Only what reaches the images it doesn't have yet.
    expect(painter.recording.debugRecordsCount, 0);

    /// A small move needs no other image.
    final int before = squares.paintCount;

    area.value = areaAt(const Offset(361, 241));
    await loupePixels(painter, const Offset(361, 241));
    expect(squares.paintCount, before);
  });

  testWidgets('the canvas and the loupe build and record the drawing once '
      'for both, at each change', (WidgetTester tester) async {
    final TH2FileEditController controller = (await tester.runAsync(
      openDrawing,
    ))!;
    final ValueNotifier<MPMagnifiedArea> area = ValueNotifier<MPMagnifiedArea>(
      areaAt(const Offset(200, 150)),
    );

    addTearDown(area.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: <Widget>[
            MPBaseLayersWidget(th2FileEditController: controller),
            MPBaseLayersWidget(
              th2FileEditController: controller,
              magnifiedArea: area,
            ),
          ],
        ),
      ),
    );

    List<THElementsPainter> painters() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((CustomPaint paint) => paint.painter)
        .whereType<THElementsPainter>()
        .toList();

    MPCanvasRecording sharedRecording() {
      final List<THElementsPainter> both = painters();

      expect(both, hasLength(2));
      expect(both.last.recording, same(both.first.recording));

      return both.first.recording;
    }

    Future<void> makeTiles() async {
      await tester.pump(mpCanvasTilesIdleDelay);
      await tester.pump();
      for (final THElementsPainter painter in painters()) {
        expect(painter.debugTileCount, greaterThan(0));
      }
    }

    MPCanvasRecording recording = sharedRecording();

    await makeTiles();
    expect(recording.debugRecordsCount, 1);

    /// At the corner, the loupe needs tiles beyond the screen.
    area.value = areaAt(const Offset(399, 299));
    await tester.pump();
    expect(recording.debugRecordsCount, 1);

    controller.selectionController.setSelectedElements(<THElement>[
      controller.th2File.getLines().first,
    ], setState: true);
    await tester.pump();
    expect(recording.debugIsReleased, isTrue);
    expect(sharedRecording(), isNot(same(recording)));
    recording = sharedRecording();
    await makeTiles();

    /// Only what reaches the images that change is recorded, apart.
    expect(recording.debugRecordsCount, 0);

    /// During a zoom both keep it, and after it they share a new one.
    controller.setCanvasScale(3.0);
    await tester.pump();
    expect(sharedRecording(), same(recording));
    await makeTiles();
    expect(recording.debugIsReleased, isTrue);
    recording = sharedRecording();

    /// The drawing after a zoom is made in pieces, not recorded whole.
    expect(recording.debugRecordsCount, 0);

    await tester.pumpWidget(const SizedBox.shrink());
    expect(recording.debugIsReleased, isTrue);
  });

  testWidgets('a file that is not shown releases its images, and draws again '
      'when shown', (WidgetTester tester) async {
    final TH2FileEditController controller = (await tester.runAsync(
      openDrawing,
    ))!;

    Widget tabs(int index) => MaterialApp(
      home: IndexedStack(
        index: index,
        children: <Widget>[
          MPBaseLayersWidget(th2FileEditController: controller),
          const SizedBox.expand(),
        ],
      ),
    );

    Iterable<THElementsPainter> painters() => tester
        .widgetList<CustomPaint>(find.byType(CustomPaint, skipOffstage: false))
        .map((CustomPaint paint) => paint.painter)
        .whereType<THElementsPainter>();

    Future<void> showTab(int index) async {
      await tester.pumpWidget(tabs(index));
      await tester.pump(mpCanvasTilesIdleDelay);
      await tester.pump();
    }

    await showTab(0);

    final THElementsPainter shown = painters().single;

    expect(shown.debugTileCount, greaterThan(0));

    await showTab(1);
    expect(painters(), isEmpty);
    expect(shown.debugTileCount, 0);

    await showTab(0);
    expect(painters().single.debugTileCount, greaterThan(0));
  });
}
