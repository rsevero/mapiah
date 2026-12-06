// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/painters/therion_asf/mp_therion_asf_point_map.dart';
import 'package:mapiah/src/painters/therion_asf/mp_therion_point_symbols_asf.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_definition.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_registry.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_default_symbol_set.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_symbol_registry.dart';
import 'package:mapiah/src/painters/therion_uis/mp_area_pattern_tiles.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';

import 'auxiliary/mp_symbol_golden_harness.dart';
import 'auxiliary/mp_tolerant_golden_file_comparator.dart';

void main() {
  // The goldens are made on Linux; on macOS a few scattered pixels are
  // anti-aliased differently, so a few differing pixels are accepted.
  useMPTolerantGoldenFileComparator('t3783_therion_asf_phase4e_test.dart');

  group('Therion ASF Phase 4E', () {
    final List<MPTherionPointSymbol> asfSymbols = MPTherionPointSymbol.values
        .where((MPTherionPointSymbol symbol) => symbol.name.endsWith('ASF'))
        .toList();
    const Map<String, MPTherionPointSymbol> stationSubtypes =
        <String, MPTherionPointSymbol>{
          'fixed': MPTherionPointSymbol.stationFixedASF,
          'natural': MPTherionPointSymbol.stationNaturalASF,
          'temporary': MPTherionPointSymbol.stationTemporaryASF,
        };

    test('maps the 8 point types and subtypes ASF is the default for', () {
      expect(asfSymbols.length, 8);
      expect(<MPTherionPointSymbol>{
        ...therionASFPointSymbols.values,
        ...stationSubtypes.values,
      }, asfSymbols.toSet());

      for (final THPointType pointType in therionASFPointSymbols.keys) {
        expect(
          getTherionDefaultPointSet(pointType: pointType, subtype: ''),
          MPTherionSymbolSet.asf,
          reason: '$pointType',
        );
      }

      for (final String subtype in stationSubtypes.keys) {
        expect(
          getTherionDefaultPointSet(
            pointType: THPointType.station,
            subtype: subtype,
          ),
          MPTherionSymbolSet.asf,
          reason: 'station:$subtype',
        );
      }
    });

    test('Therion (default) and Therion UIS draw the ASF symbols', () {
      for (final MPTherionSymbolSet? set in <MPTherionSymbolSet?>[
        null,
        MPTherionSymbolSet.uis,
        MPTherionSymbolSet.asf,
      ]) {
        for (final MapEntry<THPointType, MPTherionPointSymbol> entry
            in therionASFPointSymbols.entries) {
          expect(
            getTherionPointSymbol(set: set, pointType: entry.key, subtype: ''),
            entry.value,
            reason: '${entry.key} under $set',
          );
        }

        for (final MapEntry<String, MPTherionPointSymbol> entry
            in stationSubtypes.entries) {
          expect(
            getTherionPointSymbol(
              set: set,
              pointType: THPointType.station,
              subtype: entry.key,
            ),
            entry.value,
            reason: 'station:${entry.key} under $set',
          );
        }
      }
    });

    test('bare and painted stations keep their SKBB symbol under ASF', () {
      for (final String subtype in <String>['', 'painted']) {
        expect(
          getTherionASFPointSymbol(
            pointType: THPointType.station,
            subtype: subtype,
          ),
          isNull,
        );
        expect(
          getTherionPointSymbol(
            set: MPTherionSymbolSet.asf,
            pointType: THPointType.station,
            subtype: subtype,
          ),
          getTherionPointSymbol(
            pointType: THPointType.station,
            subtype: subtype,
          ),
          reason: 'station:$subtype',
        );
      }
    });

    test('AUT still reaches p_station_fixed_ASF', () {
      for (final String subtype in <String>['fixed', 'painted']) {
        expect(
          getTherionPointSymbol(
            set: MPTherionSymbolSet.aut,
            pointType: THPointType.station,
            subtype: subtype,
          ),
          MPTherionPointSymbol.stationFixedASF,
        );
      }
    });

    test('every ASF symbol has a draw method and a border-only paint', () {
      for (final MPTherionPointSymbol symbol in asfSymbols) {
        expect(
          MPTherionPointSymbolsASF.drawMethods.containsKey(symbol),
          isTrue,
          reason: '$symbol',
        );
        expect(getTherionPointDrawMethod(symbol), isNotNull);
        expect(mpTherionSymbolPaints[symbol]!.border, isNotNull);
        expect(mpTherionSymbolPaints[symbol]!.fill, isNull);
      }
    });

    test('flowstone areas use pattern_flowstone_ASF under every method', () {
      for (final MPTherionSymbolSet? set in <MPTherionSymbolSet?>[
        null,
        MPTherionSymbolSet.asf,
      ]) {
        final MPTherionAreaPatternDefinition? definition =
            getTherionAreaPatternDefinition(
              set: set,
              areaType: THAreaType.flowstone,
            );

        expect(
          definition?.tileBuilder,
          MPTherionAreaPatternTilesUIS.buildFlowstoneTile,
          reason: 'flowstone under $set',
        );
        expect(definition!.cleanBeforeFill, isTrue, reason: 'thclean Path');
      }
    });

    testWidgets('renders every ASF point symbol', (WidgetTester tester) async {
      const double cellSize = 100;
      const double u = 60;
      final Paint borderPaint = Paint()
        ..color = const Color(0xFF000000)
        ..style = PaintingStyle.stroke;
      final List<MPSymbolGoldenEntry> entries = asfSymbols
          .map(
            (MPTherionPointSymbol symbol) => MPSymbolGoldenEntry(
              draw: (Canvas canvas, Offset center) {
                MPTherionPointSymbolsASF.drawMethods[symbol]!(
                  canvas,
                  center,
                  u,
                  MPTherionSymbolPaint(border: borderPaint),
                );
              },
            ),
          )
          .toList();

      await tester.binding.setSurfaceSize(
        Size(cellSize * entries.length, cellSize),
      );
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: MPSymbolGoldenHarness(entries: entries, cellSize: cellSize),
          ),
        ),
      );

      await expectLater(
        find.byType(MPSymbolGoldenHarness),
        matchesGoldenFile('goldens/therion_asf_phase4e_point_symbols.png'),
      );
    });
  });
}
