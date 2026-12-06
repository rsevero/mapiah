// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_default_symbol_set.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_symbol_registry.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_therion_point_symbols_sbe.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_therion_sbe_point_map.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';

// The script is outside lib and therefore has no package import URI.
// ignore: always_use_package_imports
import '../scripts/generate_therion_sbe_point_symbols.dart';

import 'auxiliary/mp_symbol_golden_harness.dart';
import 'auxiliary/mp_tolerant_golden_file_comparator.dart';

void main() {
  // The goldens are made on Linux; on macOS a few scattered pixels are
  // anti-aliased differently, so a few differing pixels are accepted.
  useMPTolerantGoldenFileComparator(
    't3779_therion_sbe_phase4d_points_test.dart',
  );

  group('Therion SBE Phase 4D points', () {
    final List<MPTherionPointSymbol> sbeSymbols = MPTherionPointSymbol.values
        .where((MPTherionPointSymbol symbol) => symbol.name.endsWith('SBE'))
        .toList();

    test('maps the 23 point types SBE is the thTrans.mp default for', () {
      expect(therionSBEPointSymbols.length, 23);
      expect(therionSBEPointSymbols.values.toSet(), sbeSymbols.toSet());

      for (final THPointType pointType in therionSBEPointSymbols.keys) {
        expect(
          getTherionDefaultPointSet(pointType: pointType, subtype: ''),
          MPTherionSymbolSet.sbe,
          reason: '$pointType',
        );
      }
    });

    test('every visualization method draws the SBE symbol', () {
      for (final MapEntry<THPointType, MPTherionPointSymbol> entry
          in therionSBEPointSymbols.entries) {
        for (final MPTherionSymbolSet? set in <MPTherionSymbolSet?>[
          null,
          ...MPTherionSymbolSet.values,
        ]) {
          expect(
            getTherionPointSymbol(set: set, pointType: entry.key, subtype: ''),
            entry.value,
            reason: '${entry.key} under $set',
          );
        }
      }
    });

    test('SBE symbol-set override falls back for types SBE lacks', () {
      expect(
        getTherionPointSymbol(
          set: MPTherionSymbolSet.sbe,
          pointType: THPointType.stalactite,
          subtype: '',
        ),
        MPTherionPointSymbol.stalactiteUIS,
      );
    });

    test('every SBE symbol has a draw method and a border-only paint', () {
      for (final MPTherionPointSymbol symbol in sbeSymbols) {
        expect(
          MPTherionPointSymbolsSBE.drawMethods.containsKey(symbol),
          isTrue,
          reason: '$symbol',
        );
        expect(getTherionPointDrawMethod(symbol), isNotNull);
        expect(mpTherionSymbolPaints[symbol]!.border, isNotNull);
        expect(mpTherionSymbolPaints[symbol]!.fill, isNull);
      }
    });

    testWidgets('renders every SBE point symbol', (WidgetTester tester) async {
      const double cellSize = 100;
      const double u = 60;
      final Paint borderPaint = Paint()
        ..color = const Color(0xFF000000)
        ..style = PaintingStyle.stroke;
      final List<MPSymbolGoldenEntry> entries = sbeSymbols
          .map(
            (MPTherionPointSymbol symbol) => MPSymbolGoldenEntry(
              draw: (Canvas canvas, Offset center) {
                MPTherionPointSymbolsSBE.drawMethods[symbol]!(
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
        matchesGoldenFile('goldens/therion_sbe_phase4d_point_symbols.png'),
      );
    });
  });

  group('generate_therion_sbe_point_symbols', () {
    const String svg = '''
<svg version="1.1" xmlns="http://www.w3.org/2000/svg">
<!-- Original BoundingBox: -500.000000 -400.000000 500.000000 400.000000 -->
  <path d="M0.000000 0.000000L1000.000000 0.000000L1000.000000 800.000000Z" style="fill: rgb(0.000000%,0.000000%,0.000000%);stroke: none;"></path>
  <path d="M500.000000 400.000000C600.000000 400.000000,700.000000 500.000000,800.000000 600.000000" style="stroke:rgb(100.000000%,0.000000%,0.000000%); stroke-width: 30.000000;stroke-linecap: round;stroke-miterlimit: 10.000000;fill: none;"></path>
</svg>
''';

    test('converts SVG paths to u units with Y pointing down', () {
      final List<SbeShape> shapes = parseMetaPostSvg(svg);

      expect(shapes.length, 2);

      final SbeShape fill = shapes[0];

      expect(fill.kind, SbeShapeKind.fill);
      expect(fill.color, isNull, reason: 'black is the symbol color');
      expect(fill.commands.map((SbePathCommand c) => c.command).join(), 'MLLZ');
      expect(fill.commands[0].coordinates, <double>[-0.5, -0.4]);
      expect(fill.commands[2].coordinates, <double>[0.5, 0.4]);

      final SbeShape stroke = shapes[1];

      expect(stroke.kind, SbeShapeKind.stroke);
      expect(stroke.color, 0xFFFF0000);
      expect(stroke.width, 0.03);
      expect(stroke.cap, 'round');
      expect(stroke.join, 'miter', reason: 'SVG omits the default join');
      expect(stroke.commands[0].coordinates, <double>[0, 0]);
      expect(stroke.commands[1].coordinates, <double>[
        0.1,
        0,
        0.2,
        0.1,
        0.3,
        0.2,
      ]);
    });

    test('rejects uSBE.mp point macros it does not know', () {
      final String source = <String>[
        for (final String macro in sbePointMacros.keys)
          'def p_${macro}_SBE(expr pos, theta, sc, al) =',
      ].join('\n');

      expect(() => checkMacros(source), returnsNormally);
      expect(
        () => checkMacros('$source\ndef p_newsymbol_SBE(expr pos) ='),
        throwsStateError,
      );
    });

    test('calls each macro in its own figure', () {
      final String source = buildMetaPostSource(
        sbePath: '/x/uSBE.mp',
        macros: <String>['altar', 'bat'],
      );

      expect(source, contains('input /x/uSBE.mp;'));
      expect(
        source,
        contains('beginfig(1); p_altar_SBE(origin, 0, 1, (0, 0));'),
      );
      expect(source, contains('beginfig(2); p_bat_SBE(origin, 0, 1, (0, 0));'));
    });
  });
}
