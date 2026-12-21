// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String _fixture = '''encoding utf-8
scrap s1
endscrap
''';

/// Logs the canvas calls a painter makes.
class _CallLogCanvas implements Canvas {
  final List<Invocation> calls = <Invocation>[];

  Iterable<Invocation> callsTo(Symbol memberName) =>
      calls.where((Invocation call) => call.memberName == memberName);

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation);

    return null;
  }
}

/// Draws a red square around the canvas origin and, when [isHeavy], enough
/// rectangles far away from it to make its recording heavier than
/// [mpCanvasRecordingRasterizeMinBytes] (fully transparent ones would be
/// dropped from the recording).
class _SquarePainter extends CustomPainter {
  final bool isHeavy;
  int paintCount = 0;

  _SquarePainter({required this.isHeavy});

  @override
  void paint(Canvas canvas, Size size) {
    paintCount++;

    if (isHeavy) {
      final Paint farPaint = Paint()..color = const Color(0xFF0000FF);

      for (int i = 0; i < 60000; i++) {
        canvas.drawRect(
          Rect.fromLTWH(100000 + i.toDouble(), 100000, 1, 1),
          farPaint,
        );
      }
    }

    canvas.drawRect(
      const Rect.fromLTRB(-20, -10, 30, 40),
      Paint()..color = const Color(0xFFFF0000),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  const Size screenSize = Size(400, 300);
  late TH2FileEditController controller;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4149.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.devicePixelRatio = 1.0;
    controller.updateScreenSize(screenSize);
    controller.setCanvasScale(2.0);
    controller.centerCanvasOn(Offset.zero);
  });

  THElementsPainter elementsPainter(
    CustomPainter painter, {
    bool rasterizeRecording = true,
  }) {
    return THElementsPainter(
      painters: <CustomPainter>[painter],
      th2FileEditController: controller,
      reuseRecording: true,
      rasterizeRecording: rasterizeRecording,
    );
  }

  /// Which of a picture or an image [painter] draws on this paint.
  String drawnKind(THElementsPainter painter, {Size size = screenSize}) {
    final _CallLogCanvas canvas = _CallLogCanvas();

    painter.paint(canvas, size);

    final bool drewPicture = canvas.callsTo(#drawPicture).isNotEmpty;
    final bool drewImage = canvas.callsTo(#drawImage).isNotEmpty;

    expect(drewPicture && drewImage, isFalse);

    return drewImage ? 'image' : (drewPicture ? 'picture' : 'nothing');
  }

  Future<Uint8List> screenPixels(THElementsPainter painter) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();

    painter.paint(Canvas(recorder), screenSize);

    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = picture.toImageSync(
      screenSize.width.toInt(),
      screenSize.height.toInt(),
    );
    final ByteData bytes = (await image.toByteData())!;

    image.dispose();
    picture.dispose();

    return bytes.buffer.asUint8List();
  }

  test('a heavy recording is drawn into an image on the first pan after it '
      'was recorded, not on the recording paint, and again after a zoom', () {
    final _SquarePainter square = _SquarePainter(isHeavy: true);
    final THElementsPainter painter = elementsPainter(square);

    expect(drawnKind(painter), 'picture');

    controller.moveCanvasByScreenDelta(const Offset(10, 0));
    expect(drawnKind(painter), 'image');

    controller.moveCanvasByScreenDelta(const Offset(10, 0));
    expect(drawnKind(painter), 'image');
    expect(square.paintCount, 1);

    controller.setCanvasScale(4.0);
    expect(drawnKind(painter), 'picture');
    expect(square.paintCount, 2);

    controller.moveCanvasByScreenDelta(const Offset(10, 0));
    expect(drawnKind(painter), 'image');
    expect(square.paintCount, 2);
  });

  test('a light recording, or a painter without rasterizeRecording, is '
      'never drawn into an image', () {
    final THElementsPainter light = elementsPainter(
      _SquarePainter(isHeavy: false),
    );
    final THElementsPainter notRasterized = elementsPainter(
      _SquarePainter(isHeavy: true),
      rasterizeRecording: false,
    );

    for (int i = 0; i < 3; i++) {
      expect(drawnKind(light), 'picture');
      expect(drawnKind(notRasterized), 'picture');
      controller.moveCanvasByScreenDelta(const Offset(10, 0));
    }
  });

  test('the image draws the same pixels as the recording', () async {
    controller.moveCanvasByScreenDelta(const Offset(37, -23));

    final THElementsPainter painter = elementsPainter(
      _SquarePainter(isHeavy: true),
    );
    final THElementsPainter reference = elementsPainter(
      _SquarePainter(isHeavy: true),
      rasterizeRecording: false,
    );

    /// Records both, then pans so [painter] draws its image.
    expect(drawnKind(painter), 'picture');
    expect(drawnKind(reference), 'picture');
    controller.moveCanvasByScreenDelta(const Offset(-15, 8));

    final Uint8List referencePixels = await screenPixels(reference);
    final Uint8List imagePixels = await screenPixels(painter);

    expect(drawnKind(painter), 'image');

    /// The red square is on the screen.
    int redPixels = 0;

    for (int i = 0; i < referencePixels.length; i += 4) {
      if (referencePixels[i] == 0xFF) {
        redPixels++;
      }
    }

    expect(redPixels, 50 * 50 * 2 * 2);
    expect(imagePixels, referencePixels);
  });

  test('the image is at most mpCanvasRecordingImageMaxDimension pixels wide '
      'and high, with a smaller margin when needed, and is not made when '
      'the screen alone is larger', () {
    void checkImageSize(Size screen, double pixelRatio) {
      controller.devicePixelRatio = pixelRatio;
      controller.updateScreenSize(screen);

      final THElementsPainter painter = elementsPainter(
        _SquarePainter(isHeavy: true),
      );

      expect(drawnKind(painter, size: screen), 'picture');
      controller.moveCanvasByScreenDelta(const Offset(10, 0));

      final _CallLogCanvas canvas = _CallLogCanvas();

      painter.paint(canvas, screen);

      final ui.Image image = canvas
          .callsTo(#drawImage)
          .single
          .positionalArguments[0];

      expect(
        image.width,
        lessThanOrEqualTo(mpCanvasRecordingImageMaxDimension),
      );
      expect(
        image.height,
        lessThanOrEqualTo(mpCanvasRecordingImageMaxDimension),
      );
      expect(image.width, greaterThanOrEqualTo(screen.width * pixelRatio));
      expect(image.height, greaterThanOrEqualTo(screen.height * pixelRatio));
    }

    checkImageSize(const Size(1000, 600), 2.0);
    checkImageSize(const Size(3000, 1000), 2.0);

    controller.devicePixelRatio = 3.0;
    controller.updateScreenSize(const Size(3000, 1000));

    /// 3000 x 3 = 9000 pixels: the screen alone is wider than the limit.
    final THElementsPainter tooBig = elementsPainter(
      _SquarePainter(isHeavy: true),
    );

    const Size tooBigScreen = Size(3000, 1000);

    expect(drawnKind(tooBig, size: tooBigScreen), 'picture');
    controller.moveCanvasByScreenDelta(const Offset(10, 0));
    expect(drawnKind(tooBig, size: tooBigScreen), 'picture');
  });
}
