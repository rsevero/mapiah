// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/auxiliary/th_point_paint.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter.dart';
import 'package:mapiah/src/widgets/mixins/mp_line_painting_mixin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

class _LinePaintingHelper with MPLinePaintingMixin {}

const String _contents =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 0 0 continuation -id c1\n'
    '  point 0 0 label -text "Selected" -id lab1\n'
    '  point 0 0 water-flow -subtype permanent -id wf1\n'
    '  line pit -id pit1\n'
    '    -40 0\n'
    '    40 0\n'
    '  endline\n'
    '  line border -id border1 -close on\n'
    '    -40 -40\n'
    '    40 -40\n'
    '    40 40\n'
    '    -40 40\n'
    '    -40 -40\n'
    '  endline\n'
    '  area water -id water1\n'
    '    border1\n'
    '  endarea\n'
    '  line border -id border2 -close on\n'
    '    -40 -40\n'
    '    40 -40\n'
    '    40 40\n'
    '    -40 40\n'
    '    -40 -40\n'
    '  endline\n'
    '  area blocks -id blocks1\n'
    '    border2\n'
    '  endarea\n'
    'endscrap\n';

const int _imageSize = 200;

/// Whether [r], [g], [b] lie on the selection tint, from the selection green
/// to white: greener than they are red or blue, or white.
bool _isSelectionTint(int r, int g, int b) {
  final bool isWhite = (r > 235) && (g > 235) && (b > 235);
  final bool isGreen = (g > r + 20) && (g > b + 20);

  return isWhite || isGreen;
}

/// The opaque pixels of [pixels] that are not on the selection tint.
List<String> _offTintPixels(ByteData pixels) {
  final List<String> offTint = <String>[];

  for (int i = 0; i < pixels.lengthInBytes; i += 4) {
    final int r = pixels.getUint8(i);
    final int g = pixels.getUint8(i + 1);
    final int b = pixels.getUint8(i + 2);
    final int a = pixels.getUint8(i + 3);

    if ((a >= 200) && !_isSelectionTint(r, g, b)) {
      offTint.add('($r, $g, $b, $a)');
    }
  }

  return offTint;
}

int _opaqueCount(ByteData pixels) {
  int count = 0;

  for (int i = 3; i < pixels.lengthInBytes; i += 4) {
    if (pixels.getUint8(i) >= 200) {
      count++;
    }
  }

  return count;
}

Future<ByteData> _render(void Function(Canvas canvas) draw) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);

  canvas.translate(_imageSize / 2, _imageSize / 2);
  // The canvas is Y-up, as the editor's is.
  canvas.scale(1, -1);
  draw(canvas);

  final ui.Picture picture = recorder.endRecording();
  final ui.Image image = await picture.toImage(_imageSize, _imageSize);
  final ByteData pixels = (await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  ))!;

  image.dispose();
  picture.dispose();

  return pixels;
}

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  late TH2FileEditController controller;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();

    final Directory directory = Directory.systemTemp.createTempSync(
      'mapiah_selected_green_',
    );

    addTearDown(() => directory.deleteSync(recursive: true));

    final String path = p.join(directory.path, 'file.th2');

    File(path).writeAsStringSync(_contents);
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: path,
    );
    await controller.load();
    controller.updateScreenSize(const Size(_imageSize * 1.0, _imageSize * 1.0));
    controller.setCanvasScale(1.0);
    // Line point markers are black on purpose and aren't part of the line.
    mpLocator.mpSettingsController.setBool(
      MPSettingID.TH2Edit_ShowLinePoints,
      false,
    );
  });

  tearDown(() {
    mpLocator.mpSettingsController.resetBool(
      MPSettingID.TH2Edit_ShowLinePoints,
    );
    mpLocator.mpSettingsController.resetEnum(
      MPSettingID.TH2Edit_VisualizationMethod,
    );
  });

  MPSymbolUnit symbolUnit() => MPSymbolUnit(
    canvasScale: controller.canvasScale,
    devicePixelRatio: controller.devicePixelRatio,
    scrapLengthUnitsPerPoint: controller.scrapLengthUnitsPerPoint,
    scrapLengthUnitType: controller.scrapLengthUnitType,
  );

  Future<ByteData> renderSelectedPoint(String thID) {
    final THPoint point = controller.th2File.elementByTHID(thID) as THPoint;
    final THPointPaint pointPaint = controller.visualController
        .getSelectedPointPaint(point);

    return _render(
      (Canvas canvas) => MPInteractionAux.drawPoint(
        canvas: canvas,
        position: Offset.zero,
        pointPaint: pointPaint,
        symbolUnit: symbolUnit(),
      ),
    );
  }

  for (final MPTH2EditVisualizationMethod method
      in <MPTH2EditVisualizationMethod>[
        MPTH2EditVisualizationMethod.therionDefault,
        MPTH2EditVisualizationMethod.therionUIS,
        MPTH2EditVisualizationMethod.mapiahPlaceholder,
      ]) {
    group('under ${method.name}', () {
      setUp(() {
        mpLocator.mpSettingsController.setEnum(
          MPSettingID.TH2Edit_VisualizationMethod,
          method,
        );
      });

      for (final String thID in <String>['c1', 'lab1', 'wf1']) {
        test('the selected point $thID is drawn in green', () async {
          final ByteData pixels = await renderSelectedPoint(thID);

          expect(_opaqueCount(pixels), greaterThan(0));
          expect(_offTintPixels(pixels), isEmpty);
        });
      }

      test('a selected decorated line is drawn in green', () async {
        final THLine line = controller.th2File.elementByTHID('pit1') as THLine;
        final List<THLinePainter> painters = _LinePaintingHelper()
            .getLinePainters(
              line: line,
              isLineSelected: true,
              showLineDirectionTicks: false,
              isFromActiveScrap: true,
              th2FileEditController: controller,
            );

        if (method != MPTH2EditVisualizationMethod.mapiahPlaceholder) {
          expect(painters.first.lineDecorator, isNotNull);
        }

        final ByteData pixels = await _render((Canvas canvas) {
          for (final THLinePainter painter in painters) {
            painter.paint(
              canvas,
              const Size(_imageSize * 1.0, _imageSize * 1.0),
            );
          }
        });

        expect(_opaqueCount(pixels), greaterThan(0));
        expect(_offTintPixels(pixels), isEmpty);
      });

      // Therion areas whose pattern cleans the background first (water,
      // blocks) must not keep that clean once selected: the selected fill
      // is a transparent green that lets what lies beneath show through.
      for (final String borderID in <String>['border1', 'border2']) {
        test('a selected area ($borderID) is filled with a transparent '
            'green', () async {
          final THLine line =
              controller.th2File.elementByTHID(borderID) as THLine;
          final List<THLinePainter> painters = _LinePaintingHelper()
              .getLinePainters(
                line: line,
                isLineSelected: true,
                showLineDirectionTicks: false,
                isFromActiveScrap: true,
                th2FileEditController: controller,
              );
          final ByteData pixels = await _render((Canvas canvas) {
            for (final THLinePainter painter in painters) {
              painter.paint(
                canvas,
                const Size(_imageSize * 1.0, _imageSize * 1.0),
              );
            }
          });
          const int center =
              ((_imageSize ~/ 2) * _imageSize + _imageSize ~/ 2) * 4;
          final int r = pixels.getUint8(center);
          final int g = pixels.getUint8(center + 1);
          final int b = pixels.getUint8(center + 2);
          final int a = pixels.getUint8(center + 3);

          expect(a, greaterThan(mpAreaFillTransparency));
          expect(a, lessThan(200));
          expect(_isSelectionTint(r, g, b), isTrue);
        });
      }
    });
  }
}
