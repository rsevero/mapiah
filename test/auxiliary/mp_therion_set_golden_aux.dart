// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_definition.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_registry.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_line_definition.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_line_registry.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_symbol_registry.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';

import 'mp_symbol_golden_harness.dart';

/// Draws a Therion symbol set's point symbols, line decorators and area
/// patterns for golden images, each with the paint or color the registries
/// give it, as the app draws them.

const double mpGoldenPointCellSize = 100;
const double mpGoldenPointU = 60;
const double mpGoldenLineCellSize = 160;
const double mpGoldenAreaCellSize = 180;
const int mpGoldenColumns = 8;

/// The line every decorator is drawn along, in Therion's Y-up coordinates:
/// a zigzag of straight segments, so the decorators that read the line's
/// vertices (`steps`, `fixed-ladder`, `slope`) get them as
/// [THLinePainterStraightLineSegment]s.
const List<Offset> mpGoldenLineVertices = <Offset>[
  Offset(-65, -40),
  Offset(-20, 25),
  Offset(20, -25),
  Offset(65, 40),
];

const MPSymbolUnit mpGoldenLineSymbolUnit = MPSymbolUnit.preview(
  canvasValue: 24,
  oneMeterInLocalUnits: 30,
);

/// The scale the area tiles, built at [mpTherionAreaPatternTileUnitPixels]
/// pixels per `u`, are drawn at: `u` is 40 pixels.
const double mpGoldenAreaTileScale = 0.4;

Future<void> mpExpectSymbolGolden(
  WidgetTester tester,
  List<MPSymbolGoldenEntry> entries,
  double cellSize,
  String goldenFile,
) async {
  await tester.binding.setSurfaceSize(
    MPSymbolGoldenHarness.sizeFor(
      entryCount: entries.length,
      cellSize: cellSize,
      columns: mpGoldenColumns,
    ),
  );
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: MPSymbolGoldenHarness(
          entries: entries,
          cellSize: cellSize,
          columns: mpGoldenColumns,
        ),
      ),
    ),
  );

  await expectLater(
    find.byType(MPSymbolGoldenHarness),
    matchesGoldenFile(goldenFile),
  );
}

/// Every point symbol of the set named [suffix], in declaration order.
List<MPSymbolGoldenEntry> mpGoldenPointEntries(String suffix) {
  return MPTherionPointSymbol.values
      .where((MPTherionPointSymbol symbol) => symbol.name.endsWith(suffix))
      .map(
        (MPTherionPointSymbol symbol) => MPSymbolGoldenEntry(
          draw: (Canvas canvas, Offset center) {
            final MPTherionSymbolPaint paint = mpTherionSymbolPaints[symbol]!;
            final MPTherionScaleAwarePointDrawMethod? scaleAware =
                getTherionScaleAwarePointDrawMethod(symbol);

            if (scaleAware != null) {
              // `p_handrail_SKBB` is sized in meters: 0.5 m here.
              scaleAware(
                canvas,
                center,
                mpGoldenPointU,
                mpGoldenPointU * 0.5,
                paint,
              );
            } else {
              getTherionPointDrawMethod(symbol)!(
                canvas,
                center,
                mpGoldenPointU,
                paint,
              );
            }
          },
        ),
      )
      .toList();
}

/// One entry per `(line type, subtype)` in [lines], drawn as [set] draws it.
List<MPSymbolGoldenEntry> mpGoldenLineEntries(
  MPTherionSymbolSet set,
  List<(THLineType, String?)> lines,
) {
  final Path path = Path()
    ..moveTo(mpGoldenLineVertices.first.dx, mpGoldenLineVertices.first.dy);

  for (final Offset vertex in mpGoldenLineVertices.skip(1)) {
    path.lineTo(vertex.dx, vertex.dy);
  }

  return lines.map(((THLineType, String?) line) {
    final (THLineType lineType, String? subtype) = line;
    final MPTherionLineDefinition definition = getTherionLineDefinition(
      set: set,
      lineType: lineType,
      subtype: subtype,
    )!;

    // As `MPLinePathPainter` does: the decorator may first rebuild the
    // path it draws along (`l_survey_cave_SKBB` keeps only stubs).
    final Path basePath = definition.decorator.buildBasePath(
      path: path,
      vertices: mpGoldenLineVertices,
      symbolUnit: mpGoldenLineSymbolUnit,
    );

    return MPSymbolGoldenEntry(
      draw: (Canvas canvas, Offset center) {
        canvas
          ..save()
          ..translate(center.dx, center.dy)
          // Line paths use Therion's Y-up coordinates.
          ..scale(1, -1);
        definition.decorator.decorate(
          canvas: canvas,
          path: basePath,
          color: definition.color,
          symbolUnit: mpGoldenLineSymbolUnit,
          isReversed: false,
          lineSegments: <THLinePainterLineSegment>[
            for (final Offset vertex in mpGoldenLineVertices)
              THLinePainterStraightLineSegment(x: vertex.dx, y: vertex.dy),
          ],
        );
        canvas.restore();
      },
    );
  }).toList();
}

/// One entry per area type in [areaTypes]: its tile under [set], repeated
/// over a square.
List<MPSymbolGoldenEntry> mpGoldenAreaEntries(
  MPTherionSymbolSet set,
  List<THAreaType> areaTypes,
) {
  return areaTypes.map((THAreaType areaType) {
    final MPTherionAreaPatternDefinition definition =
        getTherionAreaPatternDefinition(set: set, areaType: areaType)!;

    return MPSymbolGoldenEntry(
      draw: (Canvas canvas, Offset center) {
        final ui.Image tile = definition.tileBuilder!(definition.color);
        final Paint paint = Paint()
          ..shader = ImageShader(
            tile,
            TileMode.repeated,
            TileMode.repeated,
            Matrix4.diagonal3Values(
              mpGoldenAreaTileScale,
              mpGoldenAreaTileScale,
              1,
            ).storage,
          )
          // As the app draws area tiles: mipmapped.
          ..filterQuality = FilterQuality.medium;

        // As the app draws areas: in Therion's Y-up coordinates, which flip
        // the tile.
        canvas
          ..save()
          ..translate(center.dx, center.dy)
          ..scale(1, -1)
          ..drawRect(
            Rect.fromCenter(center: Offset.zero, width: 150, height: 150),
            paint,
          )
          ..restore();
      },
    );
  }).toList();
}
