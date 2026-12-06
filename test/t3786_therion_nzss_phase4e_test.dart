// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui';

import 'package:flutter/widgets.dart'
    show Center, Directionality, TextDirection;
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_line_definition.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_line_registry.dart';
import 'package:mapiah/src/painters/therion_nzss/mp_chimney_nzss_line_decorator.dart';
import 'package:mapiah/src/painters/therion_nzss/mp_therion_nzss_line_map.dart';
import 'package:mapiah/src/painters/therion_nzss/mp_wall_presumed_nzss_line_decorator.dart';
import 'package:mapiah/src/painters/therion_uis/mp_ceiling_meander_line_decorator.dart';
import 'package:mapiah/src/painters/therion_uis/mp_ceiling_step_line_decorator.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';

import 'auxiliary/mp_symbol_golden_harness.dart';
import 'auxiliary/mp_tolerant_golden_file_comparator.dart';

/// Records the strokes a decorator draws, with their pen widths.
class _RecordingCanvas implements Canvas {
  final List<(Path, double)> strokes = <(Path, double)>[];

  @override
  void drawPath(Path path, Paint paint) {
    strokes.add((path, paint.strokeWidth));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  // The goldens are made on Linux; on macOS a few scattered pixels are
  // anti-aliased differently, so a few differing pixels are accepted.
  useMPTolerantGoldenFileComparator('t3786_therion_nzss_phase4e_test.dart');

  const MPSymbolUnit symbolUnit = MPSymbolUnit.preview(
    canvasValue: 10,
    oneMeterInLocalUnits: 1,
  );
  final Paint black = Paint()..color = const Color(0xFF000000);

  group('Therion NZSS Phase 4E', () {
    test('NZSS draws its 4 lines only when it is the chosen set', () {
      final Map<(THLineType, String?), Type> expected =
          <(THLineType, String?), Type>{
            (THLineType.ceilingMeander, null): MPCeilingMeanderLineDecorator,
            (THLineType.ceilingStep, null): MPCeilingStepLineDecorator,
            (THLineType.chimney, null): MPChimneyNZSSLineDecorator,
            (THLineType.wall, 'presumed'): MPWallPresumedNZSSLineDecorator,
          };

      for (final MapEntry<(THLineType, String?), Type> entry
          in expected.entries) {
        final (THLineType lineType, String? subtype) = entry.key;

        expect(
          getTherionLineDefinition(
            set: MPTherionSymbolSet.nzss,
            lineType: lineType,
            subtype: subtype,
          )?.decorator.runtimeType,
          entry.value,
          reason: '$lineType:$subtype',
        );
      }

      for (final MPTherionSymbolSet? set in <MPTherionSymbolSet?>[
        null,
        ...MPTherionSymbolSet.values.where(
          (MPTherionSymbolSet set) => set != MPTherionSymbolSet.nzss,
        ),
      ]) {
        expect(
          getTherionLineDefinition(
            set: set,
            lineType: THLineType.chimney,
          )?.decorator,
          isNot(isA<MPChimneyNZSSLineDecorator>()),
          reason: 'chimney under $set',
        );
        expect(
          getTherionLineDefinition(
            set: set,
            lineType: THLineType.wall,
            subtype: 'presumed',
          )?.decorator,
          isNot(isA<MPWallPresumedNZSSLineDecorator>()),
          reason: 'wall:presumed under $set',
        );
      }
    });

    test('other wall subtypes and line types fall back to the default', () {
      for (final (THLineType, String?) line in <(THLineType, String?)>[
        (THLineType.wall, null),
        (THLineType.wall, 'sand'),
        (THLineType.wall, 'bedrock'),
        (THLineType.pit, null),
        (THLineType.slope, null),
      ]) {
        final (THLineType lineType, String? subtype) = line;
        final MPTherionLineDefinition? fallback = getTherionLineDefinition(
          lineType: lineType,
          subtype: subtype,
        );

        expect(
          getTherionLineDefinition(
            set: MPTherionSymbolSet.nzss,
            lineType: lineType,
            subtype: subtype,
          )?.decorator.runtimeType,
          fallback?.decorator.runtimeType,
          reason: '$lineType:$subtype',
        );
      }

      expect(getTherionNZSSLineDefinition(lineType: THLineType.wall), isNull);
    });

    test('chimney: a dot every 0.25u, ends included, then a PenB line', () {
      // 10u long: adjust_step gives 40 elements, so 41 dots.
      final _RecordingCanvas canvas = _RecordingCanvas();

      const MPChimneyNZSSLineDecorator().decorate(
        canvas: canvas,
        path: Path()
          ..moveTo(0, 0)
          ..lineTo(100, 0),
        color: black,
        symbolUnit: symbolUnit,
        isReversed: false,
      );

      expect(canvas.strokes.length, 2);

      final (Path dots, double dotPen) = canvas.strokes[0];
      final (Path line, double linePen) = canvas.strokes[1];

      expect(dotPen, closeTo(0.5, 1e-6));
      expect(linePen, closeTo(0.7, 1e-6));
      expect(dots.computeMetrics().length, 41);

      // The first dot is 0.2u ahead of the start and 0.2u to its right:
      // below the line, in Y-up coordinates.
      final Rect firstDot = dots
          .computeMetrics()
          .first
          .extractPath(0, 1)
          .getBounds();

      expect(firstDot.left, closeTo(2, 1e-6));
      expect(firstDot.top, closeTo(-2.1, 1e-6));
      expect(line.getBounds().width, closeTo(100, 1e-6));
    });

    test('chimney dots move to the other side with -reverse on', () {
      final _RecordingCanvas canvas = _RecordingCanvas();

      const MPChimneyNZSSLineDecorator().decorate(
        canvas: canvas,
        path: Path()
          ..moveTo(0, 0)
          ..lineTo(100, 0),
        color: black,
        symbolUnit: symbolUnit,
        isReversed: true,
      );

      final Rect dots = canvas.strokes[0].$1.getBounds();

      expect(dots.top, greaterThan(0));
    });

    test('wall:presumed: PenA dashes and PenC Vs every 1.5u', () {
      // 15u long: adjust_step gives 10 elements.
      final _RecordingCanvas canvas = _RecordingCanvas();

      const MPWallPresumedNZSSLineDecorator().decorate(
        canvas: canvas,
        path: Path()
          ..moveTo(0, 0)
          ..lineTo(150, 0),
        color: black,
        symbolUnit: symbolUnit,
        isReversed: false,
      );

      final (Path dashes, double dashPen) = canvas.strokes[0];
      final (Path vs, double vPen) = canvas.strokes[1];

      expect(dashPen, closeTo(1, 1e-6));
      expect(vPen, closeTo(0.5, 1e-6));
      expect(dashes.computeMetrics().length, 10);
      expect(vs.computeMetrics().length, 10);

      final Rect firstDash = dashes
          .computeMetrics()
          .first
          .extractPath(0, double.infinity)
          .getBounds();

      expect(firstDash.left, closeTo(3, 1e-6));
      expect(firstDash.right, closeTo(12, 1e-6));

      // The first V: apex at the element's middle, arms 0.4u to the right.
      final Rect firstV = vs
          .computeMetrics()
          .first
          .extractPath(0, double.infinity)
          .getBounds();

      expect(firstV.left, closeTo(5.5, 1e-6));
      expect(firstV.right, closeTo(9.5, 1e-6));
      expect(firstV.top, closeTo(-4, 1e-6));
      expect(firstV.bottom, closeTo(0, 1e-6));
    });

    testWidgets('renders the NZSS chimney and wall:presumed lines', (
      WidgetTester tester,
    ) async {
      const double cellSize = 160;
      const MPSymbolUnit goldenUnit = MPSymbolUnit.preview(
        canvasValue: 24,
        oneMeterInLocalUnits: 1,
      );
      final List<MPSymbolGoldenEntry> entries =
          const <MPLineDecorator>[
                MPChimneyNZSSLineDecorator(),
                MPWallPresumedNZSSLineDecorator(),
              ]
              .map(
                (MPLineDecorator decorator) => MPSymbolGoldenEntry(
                  draw: (Canvas canvas, Offset center) {
                    canvas
                      ..save()
                      ..translate(center.dx, center.dy)
                      // Line paths use Therion's Y-up coordinates.
                      ..scale(1, -1);
                    decorator.decorate(
                      canvas: canvas,
                      path: Path()
                        ..moveTo(-65, -40)
                        ..cubicTo(-20, 50, 20, -50, 65, 40),
                      color: black,
                      symbolUnit: goldenUnit,
                      isReversed: false,
                    );
                    canvas.restore();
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
        matchesGoldenFile('goldens/therion_nzss_phase4e_line_symbols.png'),
      );
    });
  });
}
