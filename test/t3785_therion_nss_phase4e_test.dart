// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_default_symbol_set.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_symbol_registry.dart';
import 'package:mapiah/src/painters/therion_nss/mp_therion_nss_point_map.dart';
import 'package:mapiah/src/painters/therion_nss/mp_therion_point_symbols_nss.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';

import 'auxiliary/mp_symbol_golden_harness.dart';
import 'auxiliary/mp_tolerant_golden_file_comparator.dart';

void main() {
  // The goldens are made on Linux; on macOS a few scattered pixels are
  // anti-aliased differently, so a few differing pixels are accepted.
  useMPTolerantGoldenFileComparator('t3785_therion_nss_phase4e_test.dart');

  group('Therion NSS Phase 4E', () {
    final List<MPTherionPointSymbol> nssSymbols = MPTherionPointSymbol.values
        .where((MPTherionPointSymbol symbol) => symbol.name.endsWith('NSS'))
        .toList();

    /// The two NSS macros `thTrans.mp` doesn't make the default.
    const Set<THPointType> nonDefaultTypes = <THPointType>{
      THPointType.gradient,
      THPointType.lowEnd,
    };

    test('maps the 9 p_*_NSS macros', () {
      expect(nssSymbols.length, 9);
      expect(therionNSSPointSymbols.values.toSet(), nssSymbols.toSet());
    });

    test('NSS is thTrans.mp\'s default for all but low-end and gradient', () {
      for (final THPointType pointType in therionNSSPointSymbols.keys) {
        final MPTherionSymbolSet? defaultSet = getTherionDefaultPointSet(
          pointType: pointType,
          subtype: '',
        );

        if (nonDefaultTypes.contains(pointType)) {
          expect(
            defaultSet,
            isNot(MPTherionSymbolSet.nss),
            reason: '$pointType',
          );
        } else {
          expect(defaultSet, MPTherionSymbolSet.nss, reason: '$pointType');
        }
      }
    });

    test(
      'Therion (default), UIS, SKBB and NSS draw the default NSS symbols',
      () {
        for (final MPTherionSymbolSet? set in <MPTherionSymbolSet?>[
          null,
          MPTherionSymbolSet.uis,
          MPTherionSymbolSet.skbb,
          MPTherionSymbolSet.nss,
        ]) {
          for (final MapEntry<THPointType, MPTherionPointSymbol> entry
              in therionNSSPointSymbols.entries) {
            if (nonDefaultTypes.contains(entry.key)) {
              continue;
            }

            expect(
              getTherionPointSymbol(
                set: set,
                pointType: entry.key,
                subtype: '',
              ),
              entry.value,
              reason: '${entry.key} under $set',
            );
          }
        }
      },
    );

    test('AUT keeps its own breakdown-choke', () {
      expect(
        getTherionPointSymbol(
          set: MPTherionSymbolSet.aut,
          pointType: THPointType.breakdownChoke,
          subtype: '',
        ),
        isNot(MPTherionPointSymbol.breakdownChokeNSS),
      );
    });

    test('low-end and gradient are NSS only when NSS is the chosen set', () {
      for (final THPointType pointType in nonDefaultTypes) {
        expect(
          getTherionPointSymbol(
            set: MPTherionSymbolSet.nss,
            pointType: pointType,
            subtype: '',
          ),
          therionNSSPointSymbols[pointType],
        );

        for (final MPTherionSymbolSet? set in <MPTherionSymbolSet?>[
          null,
          ...MPTherionSymbolSet.values.where(
            (MPTherionSymbolSet set) => set != MPTherionSymbolSet.nss,
          ),
        ]) {
          expect(
            getTherionPointSymbol(set: set, pointType: pointType, subtype: ''),
            isNot(therionNSSPointSymbols[pointType]),
            reason: '$pointType under $set',
          );
        }
      }
    });

    test('point types NSS defines no macro for fall back to the default', () {
      for (final THPointType pointType in <THPointType>[
        THPointType.bedrock,
        THPointType.stalactite,
        THPointType.station,
      ]) {
        expect(
          getTherionPointSymbol(
            set: MPTherionSymbolSet.nss,
            pointType: pointType,
            subtype: '',
          ),
          getTherionPointSymbol(pointType: pointType, subtype: ''),
          reason: '$pointType',
        );
      }
    });

    test('every NSS symbol has a draw method and a border-only paint', () {
      for (final MPTherionPointSymbol symbol in nssSymbols) {
        expect(
          MPTherionPointSymbolsNSS.drawMethods.containsKey(symbol),
          isTrue,
          reason: '$symbol',
        );
        expect(getTherionPointDrawMethod(symbol), isNotNull);
        expect(mpTherionSymbolPaints[symbol]!.border, isNotNull);
        expect(mpTherionSymbolPaints[symbol]!.fill, isNull);
      }
    });

    testWidgets('renders every NSS point symbol', (WidgetTester tester) async {
      const double cellSize = 100;
      const double u = 60;
      final Paint borderPaint = Paint()
        ..color = const Color(0xFF000000)
        ..style = PaintingStyle.stroke;
      final List<MPSymbolGoldenEntry> entries = nssSymbols
          .map(
            (MPTherionPointSymbol symbol) => MPSymbolGoldenEntry(
              draw: (Canvas canvas, Offset center) {
                MPTherionPointSymbolsNSS.drawMethods[symbol]!(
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
        matchesGoldenFile('goldens/therion_nss_phase4e_point_symbols.png'),
      );
    });
  });
}
