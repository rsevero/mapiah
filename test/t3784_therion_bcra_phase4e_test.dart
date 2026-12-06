// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/elements/types/th_point_type.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/th_line_painter_line_segment.dart';
import 'package:mapiah/src/painters/therion_bcra/mp_gradient_bcra_line_decorator.dart';
import 'package:mapiah/src/painters/therion_bcra/mp_slope_bcra_line_decorator.dart';
import 'package:mapiah/src/painters/therion_bcra/mp_therion_point_symbols_bcra.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_line_registry.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_slope_walker.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_symbol_registry.dart';
import 'package:mapiah/src/painters/therion_uis/mp_therion_symbol_paints.dart';
import 'package:mapiah/src/painters/types/mp_therion_point_symbol.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';

import 'auxiliary/mp_symbol_golden_harness.dart';
import 'auxiliary/mp_tolerant_golden_file_comparator.dart';

void main() {
  // The goldens are made on Linux; on macOS a few scattered pixels are
  // anti-aliased differently, so a few differing pixels are accepted.
  useMPTolerantGoldenFileComparator('t3784_therion_bcra_phase4e_test.dart');

  group('Therion BCRA Phase 4E', () {
    final List<MPTherionPointSymbol> bcraSymbols = MPTherionPointSymbol.values
        .where((MPTherionPointSymbol symbol) => symbol.name.endsWith('BCRA'))
        .toList();

    test('BCRA draws p_gradient_BCRA only when it is the chosen set', () {
      expect(bcraSymbols, <MPTherionPointSymbol>[
        MPTherionPointSymbol.gradientBCRA,
      ]);
      expect(
        getTherionPointSymbol(
          set: MPTherionSymbolSet.bcra,
          pointType: THPointType.gradient,
          subtype: '',
        ),
        MPTherionPointSymbol.gradientBCRA,
      );

      for (final MPTherionSymbolSet? set in <MPTherionSymbolSet?>[
        null,
        ...MPTherionSymbolSet.values.where(
          (MPTherionSymbolSet set) => set != MPTherionSymbolSet.bcra,
        ),
      ]) {
        expect(
          getTherionPointSymbol(
            set: set,
            pointType: THPointType.gradient,
            subtype: '',
          ),
          isNot(MPTherionPointSymbol.gradientBCRA),
          reason: 'gradient under $set',
        );
      }
    });

    test('point types BCRA defines no macro for fall back to the default', () {
      for (final THPointType pointType in <THPointType>[
        THPointType.bedrock,
        THPointType.stalactite,
        THPointType.entrance,
      ]) {
        expect(
          getTherionPointSymbol(
            set: MPTherionSymbolSet.bcra,
            pointType: pointType,
            subtype: '',
          ),
          getTherionPointSymbol(pointType: pointType, subtype: ''),
          reason: '$pointType',
        );
      }
    });

    test('the BCRA point symbol has a draw method and a border-only paint', () {
      for (final MPTherionPointSymbol symbol in bcraSymbols) {
        expect(
          MPTherionPointSymbolsBCRA.drawMethods.containsKey(symbol),
          isTrue,
          reason: '$symbol',
        );
        expect(getTherionPointDrawMethod(symbol), isNotNull);
        expect(mpTherionSymbolPaints[symbol]!.border, isNotNull);
        expect(mpTherionSymbolPaints[symbol]!.fill, isNull);
      }
    });

    test('BCRA draws l_gradient_BCRA and l_slope_BCRA only when chosen', () {
      expect(
        getTherionLineDefinition(
          set: MPTherionSymbolSet.bcra,
          lineType: THLineType.gradient,
        )?.decorator,
        isA<MPGradientBCRALineDecorator>(),
      );
      expect(
        getTherionLineDefinition(
          set: MPTherionSymbolSet.bcra,
          lineType: THLineType.slope,
        )?.decorator,
        isA<MPSlopeBCRALineDecorator>(),
      );

      for (final MPTherionSymbolSet? set in <MPTherionSymbolSet?>[
        null,
        ...MPTherionSymbolSet.values.where(
          (MPTherionSymbolSet set) => set != MPTherionSymbolSet.bcra,
        ),
      ]) {
        expect(
          getTherionLineDefinition(
            set: set,
            lineType: THLineType.gradient,
          )?.decorator,
          isNot(isA<MPGradientBCRALineDecorator>()),
          reason: 'gradient under $set',
        );
        expect(
          getTherionLineDefinition(
            set: set,
            lineType: THLineType.slope,
          )?.decorator,
          isNot(isA<MPSlopeBCRALineDecorator>()),
          reason: 'slope under $set',
        );
      }
    });

    test('line types BCRA defines no macro for fall back to the default', () {
      for (final THLineType lineType in <THLineType>[
        THLineType.contour,
        THLineType.chimney,
        THLineType.rope,
      ]) {
        expect(
          getTherionLineDefinition(
            set: MPTherionSymbolSet.bcra,
            lineType: lineType,
          )?.decorator.runtimeType,
          getTherionLineDefinition(lineType: lineType)?.decorator.runtimeType,
          reason: '$lineType',
        );
      }
    });

    test('l_gradient_BCRA fills one arrow per segment, from u/3 past its '
        'start to u/3 before its end', () {
      const List<Offset> vertices = <Offset>[
        Offset(0, 0),
        Offset(3, 0),
        Offset(3, 3),
      ];
      final Rect bounds = MPGradientBCRALineDecorator.arrowsFor(
        vertices: vertices,
        u: 1,
      ).getBounds();

      expect(bounds.left, closeTo(1 / 3, 1e-6));
      expect(bounds.top, closeTo(-0.25, 1e-6));
      expect(bounds.right, closeTo(3.25, 1e-6));
      expect(bounds.bottom, closeTo(8 / 3, 1e-6));

      final Path forward = MPGradientBCRALineDecorator.arrowsFor(
        vertices: vertices,
        u: 1,
      );
      final Path backward = MPGradientBCRALineDecorator.arrowsFor(
        vertices: vertices.reversed.toList(),
        u: 1,
      );

      // Each arrow's wide base is at its segment's start.
      expect(forward.contains(const Offset(0.4, 0.2)), isTrue);
      expect(forward.contains(const Offset(2.6, 0.2)), isFalse);
      expect(backward.contains(const Offset(2.6, 0.2)), isTrue);
      expect(backward.contains(const Offset(0.4, 0.2)), isFalse);
    });

    test('the slope walker places marks as l_slope_SKBB and l_slope_BCRA '
        'do', () {
      final MPTherionSlopeSamples samples = MPTherionSlopeWalker.walk(
        path: Path()
          ..moveTo(0, 0)
          ..lineTo(10, 0),
        u: 1,
        isReversed: false,
        lineSegments: <THLinePainterLineSegment>[
          THLinePainterStraightLineSegment(x: 0, y: 0, lSize: 2),
          THLinePainterStraightLineSegment(x: 10, y: 0, lSize: 2),
        ],
      )!;

      // Offset .3u, 9.4u left, six 1.4u-ish steps, two marks per step.
      expect(samples.step, closeTo(9.4 / 12, 1e-9));
      expect(samples.samples.length, 13);
      expect(samples.samples.first.isShort, isFalse);
      expect(samples.samples[1].isShort, isTrue);
      expect(samples.samples[1].position.dx, closeTo(0.3 + (9.4 / 12), 1e-6));
      expect(samples.samples[1].direction.dx, closeTo(0, 1e-9));
      expect(samples.samples[1].direction.dy, closeTo(1, 1e-9));
      expect(samples.samples[1].length, closeTo(2, 1e-9));
    });

    test('l_slope_BCRA fills a triangle at every other mark only', () {
      final MPTherionSlopeSamples samples = MPTherionSlopeWalker.walk(
        path: Path()
          ..moveTo(0, 0)
          ..lineTo(10, 0),
        u: 1,
        isReversed: false,
        lineSegments: <THLinePainterLineSegment>[
          THLinePainterStraightLineSegment(x: 0, y: 0, lSize: 2),
          THLinePainterStraightLineSegment(x: 10, y: 0, lSize: 2),
        ],
      )!;
      final double step = 9.4 / 12;
      final Path triangles = MPSlopeBCRALineDecorator.trianglesFor(samples);
      final Rect bounds = triangles.getBounds();

      // The first triangle is on the second mark, the last on the 12th; the
      // base is mojkrok/2.5 to each side of the line.
      expect(bounds.left, closeTo(0.3 + step - (step / 2.5), 1e-6));
      expect(bounds.right, closeTo(0.3 + (11 * step) + (step / 2.5), 1e-6));
      expect(bounds.top, closeTo(0, 1e-6));
      expect(bounds.bottom, closeTo(2, 1e-6));
      expect(triangles.contains(Offset(0.3 + step, 0.1)), isTrue);
      expect(triangles.contains(Offset(0.3 + (2 * step), 0.1)), isFalse);
    });

    testWidgets('renders every BCRA symbol', (WidgetTester tester) async {
      const double cellSize = 160;
      const double u = 24;
      final Paint black = Paint()..color = const Color(0xFF000000);
      final List<THLinePainterLineSegment> lineSegments =
          <THLinePainterLineSegment>[
            THLinePainterStraightLineSegment(x: -65, y: -40, lSize: 30),
            THLinePainterStraightLineSegment(x: 0, y: 10),
            THLinePainterStraightLineSegment(x: 65, y: -20, lSize: 15),
          ];
      final Path linePath = Path()
        ..moveTo(-65, -40)
        ..lineTo(0, 10)
        ..lineTo(65, -20);

      MPSymbolGoldenEntry lineEntry(MPLineDecorator decorator) =>
          MPSymbolGoldenEntry(
            draw: (Canvas canvas, Offset center) {
              canvas
                ..save()
                ..translate(center.dx, center.dy)
                // Line paths use Therion's Y-up coordinates.
                ..scale(1, -1);
              decorator.decorate(
                canvas: canvas,
                path: linePath,
                color: black,
                symbolUnit: const MPSymbolUnit.preview(
                  canvasValue: u,
                  oneMeterInLocalUnits: 1,
                ),
                isReversed: false,
                lineSegments: lineSegments,
              );
              canvas.restore();
            },
          );

      final List<MPSymbolGoldenEntry> entries = <MPSymbolGoldenEntry>[
        for (final MPTherionPointSymbol symbol in bcraSymbols)
          MPSymbolGoldenEntry(
            draw: (Canvas canvas, Offset center) {
              MPTherionPointSymbolsBCRA.drawMethods[symbol]!(
                canvas,
                center,
                2.5 * u,
                MPTherionSymbolPaint(border: black),
              );
            },
          ),
        lineEntry(const MPGradientBCRALineDecorator()),
        lineEntry(const MPSlopeBCRALineDecorator()),
      ];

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
        matchesGoldenFile('goldens/therion_bcra_phase4e_symbols.png'),
      );
    });
  });
}
