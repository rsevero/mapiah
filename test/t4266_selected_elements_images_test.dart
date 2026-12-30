// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/th_elements_painter.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/widgets/mp_selected_elements_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const Size _screenSize = Size(800, 600);

/// As in `t4262`: the edges in images are smoothed slightly differently. More of
/// them differ here, as the drawing it is compared with has no images.
const int _maxSmoothingDifference = 64;
const double _maxSmoothedPart = 0.02;

/// A big selection is drawn into images, so that the frames of a pan or of the
/// drag of a selection window don't draw all of it again.
void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  const Key canvasKey = ValueKey<String>('canvas');
  const Key loupeKey = ValueKey<String>('loupe');
  late TH2FileEditController controller;

  Future<void> open() async {
    final StringBuffer content = StringBuffer('encoding utf-8\nscrap s1\n');

    for (int i = 0; i < 400; i++) {
      final int x = ((i % 20) * 38) - 380;
      final int y = ((i ~/ 20) * 28) - 280;

      content.write(
        '  line wall\n    $x $y\n    ${x + 25} ${y + 20}\n  endline\n',
      );
    }
    content.write('endscrap\n');

    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4266.th2'),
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

  Future<void> pumpLayers(WidgetTester tester) async {
    await tester.runAsync(open);
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: <Widget>[
            MPSelectedElementsWidget(
              key: canvasKey,
              th2FileEditController: controller,
            ),
            MPSelectedElementsWidget(
              key: loupeKey,
              th2FileEditController: controller,
              isInLoupe: true,
            ),
          ],
        ),
      ),
    );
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

  Future<void> select(WidgetTester tester, int count) async {
    controller.selectionController.setSelectedElements(
      controller.th2File.getLines().take(count).toList(),
      setState: true,
    );
    controller.triggerSelectedListChanged();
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

  testWidgets('a big selection is drawn into images that a pan keeps, and '
      'draws the same', (WidgetTester tester) async {
    await pumpLayers(tester);
    await select(tester, 300);

    final THElementsPainter painter = painterOf(tester, canvasKey);

    expect(painter.debugTileCount, 0);
    await tester.pump(mpCanvasTilesIdleDelay);
    await tester.pump();
    expect(painterOf(tester, canvasKey), same(painter));
    expect(painter.debugTileCount, greaterThan(0));
    expect(painter.recording.debugRecordsCount, 1);

    /// The loupe draws them without images, and a pan keeps its recording.
    final THElementsPainter loupePainter = painterOf(tester, loupeKey);

    expect(loupePainter.rasterizeRecording, isFalse);

    final List<ui.Image> images = painter.debugTiles.values.toList();

    controller.moveCanvasByScreenDelta(const Offset(12, 7));
    await tester.pump();
    expect(painterOf(tester, canvasKey), same(painter));
    expect(painterOf(tester, loupeKey), same(loupePainter));
    expect(loupePainter.recording.debugRecordsCount, 1);
    expect(loupePainter.debugTileCount, 0);
    expect(painter.recording.debugRecordsCount, 1);
    for (final ui.Image image in images) {
      expect(painter.debugTiles.values.any(image.isCloneOf), isTrue);
    }

    await tester.runAsync(() async {
      final Uint8List drawn = await pixels(painter);
      final Uint8List direct = await pixels(painterOf(tester, loupeKey));
      int mostDifferent = 0;
      int smoothed = 0;

      for (int i = 0; i < drawn.length; i++) {
        final int difference = (drawn[i] - direct[i]).abs();

        mostDifferent = (difference > mostDifferent)
            ? difference
            : mostDifferent;
        if (difference > 1) {
          smoothed++;
        }
      }
      expect(drawn.any((int value) => value != 0), isTrue);
      expect(mostDifferent, lessThanOrEqualTo(_maxSmoothingDifference));
      expect(smoothed, lessThanOrEqualTo(drawn.length * _maxSmoothedPart));
    });

    /// Another selection releases them.
    await select(tester, 200);
    expect(painterOf(tester, canvasKey), isNot(same(painter)));
    expect(painter.debugTileCount, 0);
    expect(painter.recording.debugIsReleased, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a small selection has no images', (WidgetTester tester) async {
    await pumpLayers(tester);
    await select(tester, 1);
    await tester.pump(mpCanvasTilesIdleDelay);
    await tester.pump();
    expect(painterOf(tester, canvasKey).debugTileCount, 0);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('while the selection is being moved, no images are made', (
    WidgetTester tester,
  ) async {
    await pumpLayers(tester);
    await select(tester, 300);
    controller.stateController.setState(MPTH2FileEditStateType.movingElements);
    controller.triggerSelectedElementsRedraw();
    await tester.pump();

    final THElementsPainter painter = painterOf(tester, canvasKey);

    await tester.pump(mpCanvasTilesIdleDelay * 2);
    await tester.pump();
    expect(painter.debugTileCount, 0);

    controller.stateController.setState(
      MPTH2FileEditStateType.selectNonEmptySelection,
    );
    await tester.pump();
    await tester.pump(mpCanvasTilesIdleDelay);
    await tester.pump();
    expect(painterOf(tester, canvasKey).debugTileCount, greaterThan(0));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
