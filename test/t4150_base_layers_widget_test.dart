// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/helpers/mp_base_layers_painters_aux.dart';
import 'package:mapiah/src/painters/mp_raster_image_painter.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/th_point_painter.dart';
import 'package:mapiah/src/painters/th_scrap_background_painter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

const String _fixture = '''encoding utf-8
scrap s1
  point 10 10 station -name p1
endscrap
scrap s2
  point 20 20 station -name p2
endscrap
''';

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  const Size screenSize = Size(800, 600);
  final String imagePath = THTestAux.testPath('jpg/2025-10-07-001.jpg');

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });

  Future<TH2FileEditController> openFixture() async {
    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: p.join(Directory.systemTemp.path, 'mapiah-t4150.th2'),
          fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
        );

    await controller.load();
    expect(controller.isBroken, isFalse);

    return controller;
  }

  MPRuntimeRasterImageInsertConfigMixin addImage(
    TH2FileEditController controller,
  ) {
    controller.execute(
      MPCommandFactory.addImageInsertConfig(
        imageFilename: imagePath,
        th2FileEditController: controller,
      ),
    );

    return controller.th2File.getImages().single.asRasterImage!;
  }

  List<CustomPainter> basePainters(TH2FileEditController controller) {
    return MPBaseLayersPaintersAux(th2FileEditController: controller)
        .painters(ideBridgeController: null, onImageLoading: (_, _) {});
  }

  test('the layers are painted bottom first: images, inactive scraps, then '
      "the active scrap's elements", () async {
    final TH2FileEditController controller = await openFixture();
    final MPRuntimeRasterImageInsertConfigMixin image = addImage(controller);

    await image.getRasterImageFrameInfo(controller);
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s2')!);

    final List<CustomPainter> painters = basePainters(controller);
    final List<String> layers = painters
        .map(
          (CustomPainter painter) => switch (painter) {
            MPRasterImagePainter() => 'image',
            THScrapBackgroundPainter() => 'inactive scrap',
            THPointPainter(position: Offset(dx: 10)) => 'inactive point',
            THPointPainter(position: Offset(dx: 20)) => 'active point',
            _ => painter.runtimeType.toString(),
          },
        )
        .toList();

    expect(layers, <String>[
      'image',
      'inactive scrap',
      'inactive point',
      'active point',
    ]);
  });

  test(
    'a raster image is drawn where its bounding box is on the screen',
    () async {
      final TH2FileEditController controller = await openFixture();
      final MPRuntimeRasterImageInsertConfigMixin image = addImage(controller);

      await image.getRasterImageFrameInfo(controller);
      controller.devicePixelRatio = 1.0;
      controller.updateScreenSize(screenSize);

      /// The whole image on the screen, with room around it.
      final Rect imageBox = image.getBoundingBox(controller)!;

      final double widthScale = screenSize.width / imageBox.width;
      final double heightScale = screenSize.height / imageBox.height;

      controller.setCanvasScale(
        ((widthScale < heightScale) ? widthScale : heightScale) / 3,
      );
      controller.centerCanvasOn(imageBox.center);

      final List<CustomPainter> painters = basePainters(controller)
          .whereType<MPRasterImagePainter>()
          .cast<CustomPainter>()
          .toList();
      final THElementsPainter painter = THElementsPainter(
        painters: painters,
        th2FileEditController: controller,
      );
      final ui.PictureRecorder recorder = ui.PictureRecorder();

      painter.paint(Canvas(recorder), screenSize);

      final ui.Picture picture = recorder.endRecording();
      final ui.Image screen = picture.toImageSync(
        screenSize.width.toInt(),
        screenSize.height.toInt(),
      );
      final ByteData bytes = (await screen.toByteData())!;

      screen.dispose();
      picture.dispose();

      /// The screen pixels the image covers.
      int left = screenSize.width.toInt();
      int top = screenSize.height.toInt();
      int right = -1;
      int bottom = -1;

      for (int y = 0; y < screenSize.height; y++) {
        for (int x = 0; x < screenSize.width; x++) {
          final int alpha = bytes.getUint8(
            ((y * screenSize.width.toInt()) + x) * 4 + 3,
          );

          if (alpha > 0) {
            left = (x < left) ? x : left;
            right = (x > right) ? x : right;
            top = (y < top) ? y : top;
            bottom = (y > bottom) ? y : bottom;
          }
        }
      }

      final Rect expected = Rect.fromPoints(
        controller.offsetCanvasToScreen(imageBox.topLeft),
        controller.offsetCanvasToScreen(imageBox.bottomRight),
      );

      expect((Offset.zero & screenSize).contains(expected.topLeft), isTrue);
      expect((Offset.zero & screenSize).contains(expected.bottomRight), isTrue);

      expect(left.toDouble(), closeTo(expected.left, 2));
      expect(right + 1.0, closeTo(expected.right, 2));
      expect(top.toDouble(), closeTo(expected.top, 2));
      expect(bottom + 1.0, closeTo(expected.bottom, 2));
    },
  );

  testWidgets('the layers leave out a raster image until it has loaded, then '
      'draw it', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final TH2FileEditController controller = (await tester.runAsync(
      openFixture,
    ))!;
    final MPRuntimeRasterImageInsertConfigMixin image = addImage(controller);
    final int mpID = controller.th2FileMPID;

    Iterable<MPRasterImagePainter> rasterPainters() =>
        (tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byKey(ValueKey('MPBaseLayersWidget|$mpID')),
                        matching: find.byType(CustomPaint),
                      ),
                    )
                    .painter!
                as THElementsPainter)
            .painters
            .whereType<MPRasterImagePainter>();

    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pump();

    expect(image.decodedRasterImage, isNull);
    expect(rasterPainters(), isEmpty);

    await tester.runAsync(() async {
      await image.getRasterImageFrameInfo(controller);

      /// Lets the widget's own wait for the loading end too.
      await Future<void>.delayed(Duration.zero);
    });
    await tester.pump();

    expect(rasterPainters(), hasLength(1));
  });
}
