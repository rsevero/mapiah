// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/helpers/mp_line_path_painter.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_aut/mp_therion_aut_area_map.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_definition.dart';
import 'package:mapiah/src/painters/therion_skbb/mp_therion_skbb_area_map.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const int _imageSize = 200;
const double _half = 40;

/// The inner square, well inside the area's outline, whose pixels are
/// compared.
const int _innerFrom = 70;
const int _innerTo = 130;

Path _squareArea() => Path()
  ..moveTo(-_half, -_half)
  ..lineTo(_half, -_half)
  ..lineTo(_half, _half)
  ..lineTo(-_half, _half)
  ..close();

/// Paints [linePaint]'s area over a [background] canvas.
Future<ByteData> _render({
  required THLinePaint linePaint,
  required MPSymbolUnit symbolUnit,
  required Color background,
}) async {
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  final Canvas canvas = Canvas(recorder);
  final Path path = _squareArea();

  canvas
    ..drawColor(background, BlendMode.src)
    ..translate(_imageSize / 2, _imageSize / 2)
    ..scale(1, -1);
  MPLinePathPainter(
    path: path,
    vertices: const <Offset>[],
    lineSegments: const [],
    linePaint: linePaint,
    lineDecorator: null,
    lineDecoratorColor: null,
    symbolUnit: symbolUnit,
    dashScale: 1,
    isReversed: false,
    mpID: 0,
    showBorder: false,
    arrowHead: THOptionChoicesArrowPositionType.end,
  ).paintBase(canvas, path);

  final ui.Picture picture = recorder.endRecording();
  final ui.Image image = await picture.toImage(_imageSize, _imageSize);
  final ByteData pixels = (await image.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  ))!;

  image.dispose();
  picture.dispose();

  return pixels;
}

/// The inner pixels that are the same over black and over white: pixels the
/// area hides completely.
int _hiddenPixels(ByteData overBlack, ByteData overWhite) {
  int hidden = 0;

  for (int y = _innerFrom; y < _innerTo; y++) {
    for (int x = _innerFrom; x < _innerTo; x++) {
      final int i = (y * _imageSize + x) * 4;

      if ((overBlack.getUint8(i) == overWhite.getUint8(i)) &&
          (overBlack.getUint8(i + 1) == overWhite.getUint8(i + 1)) &&
          (overBlack.getUint8(i + 2) == overWhite.getUint8(i + 2))) {
        hidden++;
      }
    }
  }

  return hidden;
}

/// The inner pixels the area doesn't touch at all: black over black and
/// white over white.
int _untouchedPixels(ByteData overBlack, ByteData overWhite) {
  int untouched = 0;

  for (int y = _innerFrom; y < _innerTo; y++) {
    for (int x = _innerFrom; x < _innerTo; x++) {
      final int i = (y * _imageSize + x) * 4;

      if ((overBlack.getUint8(i) == 0) &&
          (overBlack.getUint8(i + 1) == 0) &&
          (overBlack.getUint8(i + 2) == 0) &&
          (overWhite.getUint8(i) == 255) &&
          (overWhite.getUint8(i + 1) == 255) &&
          (overWhite.getUint8(i + 2) == 255)) {
        untouched++;
      }
    }
  }

  return untouched;
}

/// For each visualization method with a symbol set of its own, the area
/// types that set draws itself, and whether Therion gives each one an
/// opaque background: a `thclean` of the whole area, a solid fill
/// (`a_water_SKBB`'s `thfill Path`, `col_water_bg`, SBE's orange) or an
/// erased background under each of its blocks.
const Map<MPTH2EditVisualizationMethod, Map<THAreaType, bool>>
_opaqueBackgrounds = <MPTH2EditVisualizationMethod, Map<THAreaType, bool>>{
  MPTH2EditVisualizationMethod.therionUIS: <THAreaType, bool>{
    THAreaType.water: true,
    THAreaType.sump: true,
    THAreaType.flowstone: true,
    THAreaType.moonmilk: true,
    THAreaType.debris: false,
    THAreaType.sand: false,
  },
  MPTH2EditVisualizationMethod.therionSKBB: <THAreaType, bool>{
    THAreaType.water: true,
    THAreaType.sump: true,
    THAreaType.blocks: true,
    THAreaType.clay: false,
    THAreaType.ice: false,
    THAreaType.snow: false,
    THAreaType.pebbles: false,
    THAreaType.debris: false,
  },
  MPTH2EditVisualizationMethod.therionAUT: <THAreaType, bool>{
    THAreaType.water: true,
    THAreaType.sump: true,
    THAreaType.ice: true,
    THAreaType.flowstone: true,
    THAreaType.debris: true,
    THAreaType.blocks: true,
    THAreaType.sand: false,
    THAreaType.clay: false,
    THAreaType.pebbles: false,
    THAreaType.snow: false,
  },
  MPTH2EditVisualizationMethod.therionASF: <THAreaType, bool>{
    THAreaType.flowstone: true,
  },
  MPTH2EditVisualizationMethod.therionSBE: <THAreaType, bool>{
    THAreaType.mudcrack: true,
    THAreaType.pillar: true,
    THAreaType.pillarWithCurtains: true,
    THAreaType.stalactite: true,
    THAreaType.stalactiteStalagmite: true,
    THAreaType.stalagmite: true,
  },
};

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  // Therion's area macros that `thclean` the whole area before filling it
  // (thArea.mp, uAUT.mp). The others draw their pattern straight over what
  // lies beneath, or clean only each of their own blocks.
  group('the background clean follows the Therion macros', () {
    test('no SKBB area cleans its background', () {
      for (final THAreaType areaType in THAreaType.values) {
        final MPTherionAreaPatternDefinition? definition =
            getTherionSKBBAreaPatternDefinition(areaType);

        if (definition == null) {
          continue;
        }

        expect(definition.cleanBeforeFill, isFalse, reason: '$areaType');
      }
    });

    test('only water, sump, ice and flowstone AUT areas clean their '
        'background', () {
      const Set<THAreaType> cleaned = <THAreaType>{
        THAreaType.water,
        THAreaType.sump,
        THAreaType.ice,
        THAreaType.flowstone,
      };

      for (final THAreaType areaType in THAreaType.values) {
        final MPTherionAreaPatternDefinition? definition =
            getTherionAUTAreaPatternDefinition(areaType);

        if (definition == null) {
          continue;
        }

        expect(
          definition.cleanBeforeFill,
          cleaned.contains(areaType),
          reason: '$areaType',
        );
      }
    });
  });

  group('no Therion area hides what lies beneath it', () {
    final MPLocator mpLocator = MPLocator();
    late TH2FileEditController controller;

    setUp(() async {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();

      final Directory directory = Directory.systemTemp.createTempSync(
        'mapiah_area_opacity_',
      );

      addTearDown(() => directory.deleteSync(recursive: true));

      final String path = p.join(directory.path, 'file.th2');

      File(path).writeAsStringSync('encoding utf-8\nscrap s1\nendscrap\n');
      controller = mpLocator.mpGeneralController.getTH2FileEditController(
        filename: path,
      );
      await controller.load();
      controller.updateScreenSize(
        const Size(_imageSize * 1.0, _imageSize * 1.0),
      );
      controller.setCanvasScale(1.0);
    });

    tearDown(() {
      mpLocator.mpSettingsController.resetEnum(
        MPSettingID.TH2Edit_VisualizationMethod,
      );
    });

    for (final MPTH2EditVisualizationMethod method
        in MPTH2EditVisualizationMethod.values) {
      test('under ${method.name}', () async {
        mpLocator.mpSettingsController.setEnum(
          MPSettingID.TH2Edit_VisualizationMethod,
          method,
        );

        final MPSymbolUnit symbolUnit = MPSymbolUnit(
          canvasScale: controller.canvasScale,
          devicePixelRatio: controller.devicePixelRatio,
          scrapLengthUnitsPerPoint: controller.scrapLengthUnitsPerPoint,
          scrapLengthUnitType: controller.scrapLengthUnitType,
        );
        final List<String> opaqueAreas = <String>[];

        for (final THAreaType areaType in THAreaType.values) {
          final THLinePaint linePaint = controller.visualController
              .getDefaultAreaPaint(areaType: areaType);
          final ByteData overBlack = await _render(
            linePaint: linePaint,
            symbolUnit: symbolUnit,
            background: const Color(0xFF000000),
          );
          final ByteData overWhite = await _render(
            linePaint: linePaint,
            symbolUnit: symbolUnit,
            background: const Color(0xFFFFFFFF),
          );
          final int hidden = _hiddenPixels(overBlack, overWhite);

          if (hidden > 0) {
            opaqueAreas.add('${areaType.name}: $hidden pixels');
          }
        }

        expect(opaqueAreas, isEmpty);
      });
    }

    // Therion's own backgrounds are opaque, but its default layout
    // (`transparency on`, `opacity 0.75`) draws them at 75%. Mapiah draws
    // every Therion area's fill, with or without a background, at the
    // _Area pattern opacity (%)_ setting. An area with no background of its own
    // leaves what lies between its pattern's marks untouched.
    for (final MapEntry<MPTH2EditVisualizationMethod, Map<THAreaType, bool>>
        methodEntry
        in _opaqueBackgrounds.entries) {
      test('under ${methodEntry.key.name} every area is drawn translucent '
          'and only areas with a Therion background have one', () async {
        mpLocator.mpSettingsController.setEnum(
          MPSettingID.TH2Edit_VisualizationMethod,
          methodEntry.key,
        );

        final MPSymbolUnit symbolUnit = MPSymbolUnit(
          canvasScale: controller.canvasScale,
          devicePixelRatio: controller.devicePixelRatio,
          scrapLengthUnitsPerPoint: controller.scrapLengthUnitsPerPoint,
          scrapLengthUnitType: controller.scrapLengthUnitType,
        );

        for (final MapEntry<THAreaType, bool> areaEntry
            in methodEntry.value.entries) {
          final THAreaType areaType = areaEntry.key;
          final bool hasBackground = areaEntry.value;
          final THLinePaint linePaint = controller.visualController
              .getDefaultAreaPaint(areaType: areaType);

          expect(
            linePaint.fillOpacity,
            mpLocator.mpSettingsController.areaPatternOpacity,
            reason: '$areaType',
          );

          final ByteData overBlack = await _render(
            linePaint: linePaint,
            symbolUnit: symbolUnit,
            background: const Color(0xFF000000),
          );
          final ByteData overWhite = await _render(
            linePaint: linePaint,
            symbolUnit: symbolUnit,
            background: const Color(0xFFFFFFFF),
          );

          if (hasBackground) {
            expect(
              _hiddenPixels(overBlack, overWhite),
              0,
              reason: '$areaType: its background lets what lies beneath show',
            );
          } else {
            expect(linePaint.cleanBeforeFill, isFalse, reason: '$areaType');
            expect(
              _untouchedPixels(overBlack, overWhite),
              greaterThan(0),
              reason: '$areaType: what lies beneath shows untouched',
            );
          }
        }
      });
    }
  });
}
