// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';

import 'auxiliary/mp_symbol_golden_harness.dart';
import 'auxiliary/mp_therion_set_golden_aux.dart';
import 'auxiliary/mp_tolerant_golden_file_comparator.dart';

/// Golden images of every UIS point symbol, line decorator and area
/// pattern, laid out like the SKBB and AUT ones in `t3788`, so they can be
/// compared with MetaPost's own rendering of the real macros side by side.
void main() {
  // The goldens are made on Linux; on macOS a few scattered pixels are
  // anti-aliased differently, so a few differing pixels are accepted.
  useMPTolerantGoldenFileComparator('t3789_therion_uis_goldens_test.dart');

  group('Therion UIS goldens', () {
    const List<(THLineType, String?)> lines = <(THLineType, String?)>[
      (THLineType.ceilingMeander, null),
      (THLineType.ceilingStep, null),
      (THLineType.chimney, null),
      (THLineType.contour, null),
      (THLineType.floorStep, null),
      (THLineType.flowstone, null),
      (THLineType.gradient, null),
      (THLineType.moonmilk, null),
      (THLineType.pit, null),
      (THLineType.rockEdge, null),
      (THLineType.survey, 'cave'),
      (THLineType.wall, 'presumed'),
      (THLineType.wall, 'underlying'),
      (THLineType.waterFlow, 'permanent'),
    ];
    const List<THAreaType> areaTypes = <THAreaType>[
      THAreaType.debris,
      THAreaType.flowstone,
      THAreaType.moonmilk,
      THAreaType.sand,
      THAreaType.sump,
      THAreaType.water,
    ];

    testWidgets('renders every UIS point symbol', (WidgetTester tester) async {
      final List<MPSymbolGoldenEntry> entries = mpGoldenPointEntries('UIS');

      expect(entries.length, 53);
      await mpExpectSymbolGolden(
        tester,
        entries,
        mpGoldenPointCellSize,
        'goldens/therion_uis_all_point_symbols.png',
      );
    });

    testWidgets('renders every UIS line', (WidgetTester tester) async {
      await mpExpectSymbolGolden(
        tester,
        mpGoldenLineEntries(MPTherionSymbolSet.uis, lines),
        mpGoldenLineCellSize,
        'goldens/therion_uis_all_line_symbols.png',
      );
    });

    testWidgets('renders every UIS area pattern', (WidgetTester tester) async {
      await mpExpectSymbolGolden(
        tester,
        mpGoldenAreaEntries(MPTherionSymbolSet.uis, areaTypes),
        mpGoldenAreaCellSize,
        'goldens/therion_uis_all_area_patterns.png',
      );
    });
  });
}
