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

import 'auxiliary/mp_symbol_golden_harness.dart';
import 'auxiliary/mp_tolerant_golden_file_comparator.dart';

/// Golden images of every SKBB and AUT point symbol, line decorator and
/// area pattern, each drawn with the paint or color the registries give it,
/// so a change to how one of them looks is noticed.

const double _pointCellSize = 100;
const double _pointU = 60;
const double _lineCellSize = 160;
const double _areaCellSize = 180;
const int _columns = 8;

/// The line every decorator is drawn along, in Therion's Y-up coordinates:
/// a zigzag of straight segments, so the decorators that read the line's
/// vertices (`steps`, `fixed-ladder`, `slope`) get them as
/// [THLinePainterStraightLineSegment]s.
const List<Offset> _lineVertices = <Offset>[
  Offset(-65, -40),
  Offset(-20, 25),
  Offset(20, -25),
  Offset(65, 40),
];

const MPSymbolUnit _lineSymbolUnit = MPSymbolUnit.preview(
  canvasValue: 24,
  oneMeterInLocalUnits: 30,
);

/// The scale the area tiles, built at [mpTherionAreaPatternTileUnitPixels]
/// pixels per `u`, are drawn at: `u` is 40 pixels.
const double _areaTileScale = 0.4;

Future<void> _expectGolden(
  WidgetTester tester,
  List<MPSymbolGoldenEntry> entries,
  double cellSize,
  String goldenFile,
) async {
  await tester.binding.setSurfaceSize(
    MPSymbolGoldenHarness.sizeFor(
      entryCount: entries.length,
      cellSize: cellSize,
      columns: _columns,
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
          columns: _columns,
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
List<MPSymbolGoldenEntry> _pointEntries(String suffix) {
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
              scaleAware(canvas, center, _pointU, _pointU * 0.5, paint);
            } else {
              getTherionPointDrawMethod(symbol)!(
                canvas,
                center,
                _pointU,
                paint,
              );
            }
          },
        ),
      )
      .toList();
}

/// One entry per `(line type, subtype)` in [lines], drawn as [set] draws it.
List<MPSymbolGoldenEntry> _lineEntries(
  MPTherionSymbolSet set,
  List<(THLineType, String?)> lines,
) {
  final Path path = Path()
    ..moveTo(_lineVertices.first.dx, _lineVertices.first.dy);

  for (final Offset vertex in _lineVertices.skip(1)) {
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
      vertices: _lineVertices,
      symbolUnit: _lineSymbolUnit,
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
          symbolUnit: _lineSymbolUnit,
          isReversed: false,
          lineSegments: <THLinePainterLineSegment>[
            for (final Offset vertex in _lineVertices)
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
List<MPSymbolGoldenEntry> _areaEntries(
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
            Matrix4.diagonal3Values(_areaTileScale, _areaTileScale, 1).storage,
          );

        canvas.drawRect(
          Rect.fromCenter(center: center, width: 150, height: 150),
          paint,
        );
      },
    );
  }).toList();
}

void main() {
  // The goldens are made on Linux; on macOS a few scattered pixels are
  // anti-aliased differently, so a few differing pixels are accepted.
  useMPTolerantGoldenFileComparator('t3788_therion_skbb_aut_goldens_test.dart');

  test('every point symbol\'s fill paint fills', () {
    // A stroke paint here strokes the shape `strokeWidth` units of `u`
    // wide: `p_airdraught_AUT`'s arrowhead covered its neighbors.
    for (final MapEntry<MPTherionPointSymbol, MPTherionSymbolPaint> entry
        in mpTherionSymbolPaints.entries) {
      final Paint? fill = entry.value.fill;

      if (fill != null) {
        expect(fill.style, PaintingStyle.fill, reason: '${entry.key}');
      }
    }
  });

  group('Therion SKBB goldens', () {
    const List<(THLineType, String?)> lines = <(THLineType, String?)>[
      (THLineType.arrow, null),
      (THLineType.border, 'presumed'),
      (THLineType.border, 'temporary'),
      (THLineType.ceilingMeander, null),
      (THLineType.ceilingStep, null),
      (THLineType.chimney, null),
      (THLineType.fixedLadder, null),
      (THLineType.floorMeander, null),
      (THLineType.handrail, null),
      (THLineType.mapConnection, null),
      (THLineType.overhang, null),
      (THLineType.rope, null),
      (THLineType.ropeLadder, null),
      (THLineType.slope, null),
      (THLineType.steps, null),
      (THLineType.survey, 'cave'),
      (THLineType.survey, 'surface'),
      (THLineType.viaFerrata, null),
      (THLineType.wall, 'blocks'),
      (THLineType.wall, 'clay'),
      (THLineType.wall, 'debris'),
      (THLineType.wall, 'ice'),
      (THLineType.wall, 'pebbles'),
      (THLineType.wall, 'sand'),
      (THLineType.wall, 'unsurveyed'),
      (THLineType.waterFlow, 'conjectural'),
      (THLineType.waterFlow, 'intermittent'),
    ];
    const List<THAreaType> areaTypes = <THAreaType>[
      THAreaType.blocks,
      THAreaType.clay,
      THAreaType.debris,
      THAreaType.ice,
      THAreaType.pebbles,
      THAreaType.snow,
      THAreaType.sump,
      THAreaType.water,
    ];

    testWidgets('renders every SKBB point symbol', (WidgetTester tester) async {
      final List<MPSymbolGoldenEntry> entries = _pointEntries('SKBB');

      expect(entries.length, 19);
      await _expectGolden(
        tester,
        entries,
        _pointCellSize,
        'goldens/therion_skbb_phase4b_point_symbols.png',
      );
    });

    testWidgets('renders every SKBB line', (WidgetTester tester) async {
      await _expectGolden(
        tester,
        _lineEntries(MPTherionSymbolSet.skbb, lines),
        _lineCellSize,
        'goldens/therion_skbb_phase4b_line_symbols.png',
      );
    });

    testWidgets('renders every SKBB area pattern', (WidgetTester tester) async {
      await _expectGolden(
        tester,
        _areaEntries(MPTherionSymbolSet.skbb, areaTypes),
        _areaCellSize,
        'goldens/therion_skbb_phase4b_area_patterns.png',
      );
    });
  });

  group('Therion AUT goldens', () {
    // `overhang` (`l_pit_AUT`) and `wall:clay` (`l_wall_sand_AUT`) are
    // aliases, and `floor-step`, `contour`, `ceiling-step` and
    // `ceiling-meander` reuse the UIS decorators, which have goldens of
    // their own.
    const List<(THLineType, String?)> lines = <(THLineType, String?)>[
      (THLineType.flowstone, null),
      (THLineType.pit, null),
      (THLineType.survey, 'cave'),
      (THLineType.wall, 'blocks'),
      (THLineType.wall, 'debris'),
      (THLineType.wall, 'flowstone'),
      (THLineType.wall, 'ice'),
      (THLineType.wall, 'moonmilk'),
      (THLineType.wall, 'overlying'),
      (THLineType.wall, 'pebbles'),
      (THLineType.wall, 'pit'),
      (THLineType.wall, 'sand'),
      (THLineType.wall, 'underlying'),
    ];
    // `clay` reuses the `sand` tile.
    const List<THAreaType> areaTypes = <THAreaType>[
      THAreaType.blocks,
      THAreaType.debris,
      THAreaType.flowstone,
      THAreaType.ice,
      THAreaType.pebbles,
      THAreaType.sand,
      THAreaType.snow,
      THAreaType.sump,
      THAreaType.water,
    ];

    testWidgets('renders every AUT point symbol', (WidgetTester tester) async {
      final List<MPSymbolGoldenEntry> entries = _pointEntries('AUT');

      expect(entries.length, 23);
      await _expectGolden(
        tester,
        entries,
        _pointCellSize,
        'goldens/therion_aut_phase4c_point_symbols.png',
      );
    });

    testWidgets('renders every AUT line', (WidgetTester tester) async {
      await _expectGolden(
        tester,
        _lineEntries(MPTherionSymbolSet.aut, lines),
        _lineCellSize,
        'goldens/therion_aut_phase4c_line_symbols.png',
      );
    });

    testWidgets('renders every AUT area pattern', (WidgetTester tester) async {
      await _expectGolden(
        tester,
        _areaEntries(MPTherionSymbolSet.aut, areaTypes),
        _areaCellSize,
        'goldens/therion_aut_phase4c_area_patterns.png',
      );
    });
  });
}
