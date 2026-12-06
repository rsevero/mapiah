// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/painters/helpers/mp_line_path_painter.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/helpers/mp_thclean.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_painter.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_definition.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_area_pattern_registry.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_default_symbol_set.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_pillar_sbe_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_pillar_with_curtains_sbe_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_stalactite_sbe_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_stalactite_stalagmite_sbe_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_stalagmite_sbe_area_painter.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_therion_sbe_area_shapes.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';

// The script is outside lib and therefore has no package import URI.
// ignore: always_use_package_imports
import '../scripts/generate_therion_sbe_area_shapes.dart';

import 'auxiliary/mp_symbol_golden_harness.dart';
import 'auxiliary/mp_tolerant_golden_file_comparator.dart';

/// MetaPost's `(-55,-40)..(50,-45)..(60,35)..(-10,50)..(-60,20)..cycle`, a
/// counterclockwise outline, with the control points `mpost` computes.
Path _counterclockwiseOutline() => Path()
  ..moveTo(-55, -40)
  ..cubicTo(-29.64572, -72.57507, 18.93828, -73.81456, 50, -45)
  ..cubicTo(73.44687, -23.2494, 80.02957, 11.86377, 60, 35)
  ..cubicTo(43.32869, 54.2571, 15.39735, 55.50494, -10, 50)
  ..cubicTo(-29.87796, 45.6914, -49.55421, 37.358, -60, 20)
  ..cubicTo(-71.30505, 1.21413, -68.56226, -22.57526, -55, -40)
  ..close();

/// The same outline, run clockwise.
Path _clockwiseOutline() => Path()
  ..moveTo(-55, -40)
  ..cubicTo(-68.56226, -22.57526, -71.30505, 1.21413, -60, 20)
  ..cubicTo(-49.55421, 37.358, -29.87796, 45.6914, -10, 50)
  ..cubicTo(15.39735, 55.50494, 43.32869, 54.2571, 60, 35)
  ..cubicTo(80.02957, 11.86377, 73.44687, -23.2494, 50, -45)
  ..cubicTo(18.93828, -73.81456, -29.64572, -72.57507, -55, -40)
  ..close();

void main() {
  final Map<THAreaType, Type> sbePainters = <THAreaType, Type>{
    THAreaType.pillar: MPPillarSBEAreaPainter,
    THAreaType.pillarWithCurtains: MPPillarWithCurtainsSBEAreaPainter,
    THAreaType.stalactite: MPStalactiteSBEAreaPainter,
    THAreaType.stalactiteStalagmite: MPStalactiteStalagmiteSBEAreaPainter,
    THAreaType.stalagmite: MPStalagmiteSBEAreaPainter,
  };

  group('Therion SBE Phase 4D areas', () {
    // The goldens were made on Linux. On macOS 6 scattered pixels of the
    // mudcrack pattern are anti-aliased differently, which failed the v1.1.0
    // macOS build, so a few differing pixels are accepted.
    useMPTolerantGoldenFileComparator(
      't3782_therion_sbe_phase4d_areas_test.dart',
    );

    test('covers the 6 area types SBE is the thTrans.mp default for', () {
      for (final THAreaType areaType in <THAreaType>[
        ...sbePainters.keys,
        THAreaType.mudcrack,
      ]) {
        expect(
          getTherionDefaultAreaSet(areaType),
          MPTherionSymbolSet.sbe,
          reason: '$areaType',
        );
      }
    });

    test('every visualization method paints the SBE areas', () {
      for (final MPTherionSymbolSet? set in <MPTherionSymbolSet?>[
        null,
        ...MPTherionSymbolSet.values,
      ]) {
        for (final MapEntry<THAreaType, Type> entry in sbePainters.entries) {
          final MPTherionAreaPatternDefinition? definition =
              getTherionAreaPatternDefinition(set: set, areaType: entry.key);

          expect(definition?.tileBuilder, isNull, reason: '${entry.key}');
          expect(
            definition?.painter.runtimeType,
            entry.value,
            reason: '${entry.key} under $set',
          );
        }

        final MPTherionAreaPatternDefinition? mudcrack =
            getTherionAreaPatternDefinition(
              set: set,
              areaType: THAreaType.mudcrack,
            );

        expect(mudcrack?.painter, isNull);
        expect(mudcrack?.tileBuilder, isNotNull, reason: 'mudcrack under $set');
        expect(mudcrack!.cleanBeforeFill, isTrue, reason: 'thclean Path');
      }
    });

    test('the mudcrack tile is the size of its picture', () {
      final ui.Image tile = getTherionAreaPatternDefinition(
        areaType: THAreaType.mudcrack,
      )!.tileBuilder!(const Color(0xFF000000));

      expect(tile.width, 150, reason: '1.5u wide');
      expect(tile.height, closeTo(149, 1));
    });

    test('tells a counterclockwise outline from a clockwise one', () {
      expect(
        MPSBELineWalker.walkersFor(
          _counterclockwiseOutline(),
          isReversed: false,
        ).single.isCounterclockwise,
        isTrue,
      );
      expect(
        MPSBELineWalker.walkersFor(
          _clockwiseOutline(),
          isReversed: false,
        ).single.isCounterclockwise,
        isFalse,
      );
    });

    test('the area painter replaces the fill and keeps the outline', () {
      final List<String> calls = <String>[];
      final THLinePaint linePaint = THLinePaint(
        primaryPaint: Paint()..style = PaintingStyle.stroke,
        fillPaint: Paint(),
        areaPainter: _RecordingAreaPainter(calls),
      );
      final ui.PictureRecorder recorder = ui.PictureRecorder();

      MPLinePathPainter(
        path: _counterclockwiseOutline(),
        vertices: const <Offset>[],
        lineSegments: const [],
        linePaint: linePaint,
        lineDecorator: null,
        lineDecoratorColor: null,
        symbolUnit: const MPSymbolUnit.preview(
          canvasValue: 24,
          oneMeterInLocalUnits: 1,
        ),
        dashScale: 1,
        isReversed: false,
        mpID: 0,
        showBorder: false,
        arrowHead: THOptionChoicesArrowPositionType.end,
      ).paintBase(Canvas(recorder), _counterclockwiseOutline());
      recorder.endRecording().dispose();

      expect(calls, <String>['paint u=24.0']);
      expect(linePaint.copyWith(makeAreaPainterNull: true).areaPainter, isNull);
      expect(linePaint.copyWith().areaPainter, isNotNull);
      expect(linePaint.copyWithCopiedPaints().areaPainter, isNotNull);
    });

    testWidgets('renders every SBE area', (WidgetTester tester) async {
      const double cellSize = 160;
      const MPSymbolUnit symbolUnit = MPSymbolUnit.preview(
        canvasValue: 24,
        oneMeterInLocalUnits: 1,
      );
      final ui.Image mudcrackTile = getTherionAreaPatternDefinition(
        areaType: THAreaType.mudcrack,
      )!.tileBuilder!(THPaint.thPaintTherionBorder.color);
      final double tileScale =
          symbolUnit.canvasValue / mpTherionAreaPatternTileUnitPixels;
      final List<void Function(Canvas)> cells = <void Function(Canvas)>[
        for (final MPTherionAreaPainter painter in <MPTherionAreaPainter>[
          const MPStalagmiteSBEAreaPainter(),
          const MPStalactiteSBEAreaPainter(),
          const MPStalactiteStalagmiteSBEAreaPainter(),
          const MPPillarSBEAreaPainter(),
          const MPPillarWithCurtainsSBEAreaPainter(),
        ])
          (Canvas canvas) => painter.paint(
            canvas: canvas,
            path: _counterclockwiseOutline(),
            symbolUnit: symbolUnit,
          ),
        (Canvas canvas) => const MPPillarWithCurtainsSBEAreaPainter().paint(
          canvas: canvas,
          path: _clockwiseOutline(),
          symbolUnit: symbolUnit,
        ),
        (Canvas canvas) {
          final Path outline = _counterclockwiseOutline();

          MPThClean.drawPath(
            canvas: canvas,
            path: outline,
            backgroundColor: THPaint.thPaintWhiteBackground.color,
          );
          canvas.drawPath(
            outline,
            Paint()
              ..shader = ui.ImageShader(
                mudcrackTile,
                ui.TileMode.repeated,
                ui.TileMode.repeated,
                Matrix4.diagonal3Values(tileScale, tileScale, 1).storage,
              )
              ..filterQuality = ui.FilterQuality.medium,
          );
        },
      ];
      final List<MPSymbolGoldenEntry> entries = cells
          .map(
            (void Function(Canvas) cell) => MPSymbolGoldenEntry(
              draw: (Canvas canvas, Offset center) {
                canvas
                  ..save()
                  ..translate(center.dx, center.dy)
                  // Mapiah's canvas uses Therion's Y-up coordinates.
                  ..scale(1, -1);
                cell(canvas);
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
        matchesGoldenFile('goldens/therion_sbe_phase4d_area_symbols.png'),
      );
    });
  });

  group('generate_therion_sbe_area_shapes', () {
    test('copies the curtain from uSBE.mp', () {
      const String source = '''
		SBE_Curtain := (0,-.4u){dir 180}..(0,0);
		SBE_Curtain := SBE_Curtain scaled (0.2 / 0.4);
''';

      expect(extractCurtainLines(source), <String>[
        'SBE_Curtain := (0,-.4u){dir 180}..(0,0);',
        'SBE_Curtain := SBE_Curtain scaled (0.2 / 0.4);',
      ]);
      expect(() => extractCurtainLines(''), throwsStateError);
    });

    test('draws the mudcrack picture and the curtain', () {
      final String source = buildAreaMetaPostSource(
        sbePath: '/x/uSBE.mp',
        curtainLines: <String>['SBE_Curtain := a;', 'SBE_Curtain := b;'],
      );

      expect(source, contains('input /x/uSBE.mp;'));
      expect(source, contains('beginfig(1); draw SBE_a_mudcrack_raw; endfig;'));
      expect(
        source,
        contains(
          'beginfig(2); path SBE_Curtain; SBE_Curtain := a; SBE_Curtain := b; '
          'pickup pencircle scaled 0; draw SBE_Curtain; endfig;',
        ),
      );
    });

    test('reads the bounding box in units of u', () {
      expect(
        parseBoundingBox(
          '<!-- Original BoundingBox: -750.000000 -500.000000 750.000000 '
          '500.000000 -->',
        ),
        <double>[-0.75, -0.5, 0.75, 0.5],
      );
    });

    test('the generated curtain hangs 0.2u below its top', () {
      expect(
        MPTherionSBEAreaShapes.curtain.getBounds().top,
        closeTo(-0.2, 1e-6),
      );
    });
  });
}

class _RecordingAreaPainter extends MPTherionAreaPainter {
  const _RecordingAreaPainter(this.calls);

  final List<String> calls;

  @override
  void paint({
    required Canvas canvas,
    required Path path,
    required MPSymbolUnit symbolUnit,
  }) {
    calls.add('paint u=${symbolUnit.canvasValue}');
  }
}
