// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';

import 'auxiliary/mp_symbol_golden_harness.dart';
import 'auxiliary/mp_therion_set_golden_aux.dart';
import 'auxiliary/mp_tolerant_golden_file_comparator.dart';

/// Golden images of every SKBB and AUT point symbol, line decorator and
/// area pattern, each drawn with the paint or color the registries give it,
/// so a change to how one of them looks is noticed.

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
      final List<MPSymbolGoldenEntry> entries = mpGoldenPointEntries('SKBB');

      expect(entries.length, 19);
      await mpExpectSymbolGolden(
        tester,
        entries,
        mpGoldenPointCellSize,
        'goldens/therion_skbb_phase4b_point_symbols.png',
      );
    });

    testWidgets('renders every SKBB line', (WidgetTester tester) async {
      await mpExpectSymbolGolden(
        tester,
        mpGoldenLineEntries(MPTherionSymbolSet.skbb, lines),
        mpGoldenLineCellSize,
        'goldens/therion_skbb_phase4b_line_symbols.png',
      );
    });

    testWidgets('renders every SKBB area pattern', (WidgetTester tester) async {
      await mpExpectSymbolGolden(
        tester,
        mpGoldenAreaEntries(MPTherionSymbolSet.skbb, areaTypes),
        mpGoldenAreaCellSize,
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
      final List<MPSymbolGoldenEntry> entries = mpGoldenPointEntries('AUT');

      expect(entries.length, 23);
      await mpExpectSymbolGolden(
        tester,
        entries,
        mpGoldenPointCellSize,
        'goldens/therion_aut_phase4c_point_symbols.png',
      );
    });

    testWidgets('renders every AUT line', (WidgetTester tester) async {
      await mpExpectSymbolGolden(
        tester,
        mpGoldenLineEntries(MPTherionSymbolSet.aut, lines),
        mpGoldenLineCellSize,
        'goldens/therion_aut_phase4c_line_symbols.png',
      );
    });

    testWidgets('renders every AUT area pattern', (WidgetTester tester) async {
      await mpExpectSymbolGolden(
        tester,
        mpGoldenAreaEntries(MPTherionSymbolSet.aut, areaTypes),
        mpGoldenAreaCellSize,
        'goldens/therion_aut_phase4c_area_patterns.png',
      );
    });
  });
}
