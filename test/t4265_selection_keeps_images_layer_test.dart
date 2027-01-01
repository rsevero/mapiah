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
import 'package:mapiah/src/painters/helpers/mp_base_layers_painters_aux.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/painters/types/mp_magnified_area.dart';
import 'package:mapiah/src/widgets/mp_base_layers_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const Size _screenSize = Size(800, 600);

/// How different a channel of a pixel may be: two images over each other are
/// rounded once more than a single one.
const int _maxRoundingDifference = 1;

/// The edges in the images made again are smoothed slightly differently, as in
/// `t4262`: up to this difference, in this part of the channels.
const int _maxSmoothingDifference = 48;
const double _maxSmoothedPart = 0.002;

/// The images and the inactive scraps are in images of their own, which a
/// change of only the selection keeps.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });

  /// Two scraps of lines over each other, the first one active.
  Future<TH2FileEditController> openDrawing() async {
    final StringBuffer content = StringBuffer('encoding utf-8\n');

    for (final String scrap in const <String>['s1', 's2']) {
      content.write('scrap $scrap\n');
      for (int i = 0; i < 300; i++) {
        final int x = ((i % 20) * 38) - 380 + ((scrap == 's2') ? 9 : 0);
        final int y = ((i ~/ 20) * 38) - 280;

        content.write(
          '  line wall\n    $x $y\n    ${x + 25} ${y + 30}\n  endline\n',
        );
      }
      content.write('endscrap\n');
    }

    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: p.join(Directory.systemTemp.path, 'mapiah-t4265.th2'),
          fileBytes: Uint8List.fromList(utf8.encode(content.toString())),
        );

    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.devicePixelRatio = 1.0;
    controller.updateScreenSize(_screenSize);
    controller.setCanvasScale(1.0);
    controller.centerCanvasOn(Offset.zero);
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);

    return controller;
  }

  /// The painters shown, bottom first.
  List<THElementsPainter> paintersOf(WidgetTester tester, Key key) => tester
      .widgetList<CustomPaint>(
        find.descendant(
          of: find.byKey(key),
          matching: find.byType(CustomPaint),
        ),
      )
      .map((CustomPaint paint) => paint.painter)
      .whereType<THElementsPainter>()
      .toList();

  Future<Uint8List> pixels(List<THElementsPainter> painters) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);

    for (final THElementsPainter painter in painters) {
      canvas.save();
      painter.paint(canvas, _screenSize);
      canvas.restore();
    }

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

  /// A single painter with all the layers, built from nothing.
  THElementsPainter freshPainter(TH2FileEditController controller) =>
      THElementsPainter(
        painters: MPBaseLayersPaintersAux(th2FileEditController: controller)
            .painters(ideBridgeController: null, onImageLoading: (_, _) {}),
        th2FileEditController: controller,
        reuseRecording: true,
        rasterizeRecording: true,
      );

  testWidgets('a change of the selection keeps the images of the inactive '
      'scraps, on the canvas and in the loupe, and draws the same', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = (await tester.runAsync(
      openDrawing,
    ))!;
    final ValueNotifier<MPMagnifiedArea> area = ValueNotifier<MPMagnifiedArea>(
      MPLoupeAux.magnifiedArea(focus: const Offset(400, 300), magnification: 4),
    );
    const Key canvasKey = ValueKey<String>('canvas');
    const Key loupeKey = ValueKey<String>('loupe');

    addTearDown(area.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: <Widget>[
            MPBaseLayersWidget(
              key: canvasKey,
              th2FileEditController: controller,
            ),
            MPBaseLayersWidget(
              key: loupeKey,
              th2FileEditController: controller,
              magnifiedArea: area,
            ),
          ],
        ),
      ),
    );

    Future<void> makeTiles() async {
      await tester.pump(mpCanvasTilesIdleDelay);
      await tester.pump();
    }

    await makeTiles();

    final Map<Key, THElementsPainter> below = <Key, THElementsPainter>{};
    final Map<Key, List<ui.Image>> images = <Key, List<ui.Image>>{};

    for (final Key key in const <Key>[canvasKey, loupeKey]) {
      final List<THElementsPainter> painters = paintersOf(tester, key);

      expect(painters, hasLength(2));
      below[key] = painters.first;
      images[key] = painters.first.debugTiles.values.toList();
      expect(images[key], isNotEmpty);
    }
    expect(below[canvasKey]!.recording, same(below[loupeKey]!.recording));
    expect(below[canvasKey]!.recording.debugRecordsCount, 1);

    final List<THElement> lines = controller.th2File
        .getLines()
        .where(controller.isFromActiveScrap)
        .toList();

    for (final List<THElement> selected in <List<THElement>>[
      lines.sublist(0, 100),
      lines.sublist(150, 250),
      <THElement>[],
    ]) {
      controller.selectionController.setSelectedElements(
        selected,
        setState: true,
      );
      controller.triggerSelectedListChanged();
      await makeTiles();

      for (final Key key in const <Key>[canvasKey, loupeKey]) {
        final THElementsPainter painter = paintersOf(tester, key).first;

        expect(painter, same(below[key]));
        for (final ui.Image image in images[key]!) {
          expect(painter.debugTiles.values.any(image.isCloneOf), isTrue);
        }
      }
      expect(below[canvasKey]!.recording.debugRecordsCount, 1);

      await tester.runAsync(() async {
        final Uint8List drawn = await pixels(paintersOf(tester, canvasKey));
        final List<THElementsPainter> single = <THElementsPainter>[
          freshPainter(controller),
        ];

        /// The first paint has no images yet: its edges are smoothed slightly
        /// differently.
        await pixels(single);

        final Uint8List fresh = await pixels(single);

        expect(single.single.debugTileCount, greaterThan(0));
        single.single.releaseRecording();

        int mostDifferent = 0;
        int smoothed = 0;

        for (int i = 0; i < drawn.length; i++) {
          final int difference = (drawn[i] - fresh[i]).abs();

          mostDifferent = (difference > mostDifferent)
              ? difference
              : mostDifferent;
          if (difference > _maxRoundingDifference) {
            smoothed++;
          }
        }
        expect(drawn.any((int value) => value != 0), isTrue);
        expect(mostDifferent, lessThanOrEqualTo(_maxSmoothingDifference));
        expect(smoothed, lessThanOrEqualTo(drawn.length * _maxSmoothedPart));
      });
    }

    /// Any other change makes them again, and releases the old ones.
    final THElementsPainter old = below[canvasKey]!;

    controller.setActiveScrap(controller.th2File.mpIDByTHID('s2')!);
    await makeTiles();
    expect(paintersOf(tester, canvasKey), hasLength(2));
    expect(paintersOf(tester, canvasKey).first, isNot(same(old)));
    expect(old.debugTileCount, 0);

    /// With nothing under the active scrap, there is no painter for it.
    final THElementsPainter last = paintersOf(tester, canvasKey).first;

    controller.hideElementController.toggleScrapVisibility(
      controller.th2File.mpIDByTHID('s1')!,
    );
    controller.triggerAllElementsRedraw();
    await makeTiles();
    expect(paintersOf(tester, canvasKey), hasLength(1));
    expect(last.debugTileCount, 0);
    expect(last.recording.debugIsReleased, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
