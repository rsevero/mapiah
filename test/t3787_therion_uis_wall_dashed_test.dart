// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_line_registry.dart';
import 'package:mapiah/src/painters/therion_nzss/mp_wall_presumed_nzss_line_decorator.dart';
import 'package:mapiah/src/painters/therion_uis/mp_wall_presumed_line_decorator.dart';
import 'package:mapiah/src/painters/therion_uis/mp_wall_underlying_line_decorator.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';

/// Records the strokes a decorator draws.
class _RecordingCanvas implements Canvas {
  final List<(Path, Paint)> strokes = <(Path, Paint)>[];

  @override
  void drawPath(Path path, Paint paint) {
    strokes.add((path, paint));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  const MPSymbolUnit symbolUnit = MPSymbolUnit.preview(
    canvasValue: 10,
    oneMeterInLocalUnits: 1,
  );

  /// The dashes [decorator] draws along a straight line 10u long.
  List<PathMetric> dashesOf(MPLineDecorator decorator, {double? penWidth}) {
    final _RecordingCanvas canvas = _RecordingCanvas();

    decorator.decorate(
      canvas: canvas,
      path: Path()
        ..moveTo(0, 0)
        ..lineTo(100, 0),
      color: Paint()..color = const Color(0xFF000000),
      symbolUnit: symbolUnit,
      isReversed: false,
    );

    expect(canvas.strokes.length, 1);

    final Paint pen = canvas.strokes.single.$2;

    expect(pen.strokeWidth, closeTo(mpTherionPenA * 10, 1e-6));
    expect(pen.strokeCap, StrokeCap.round);

    return canvas.strokes.single.$1.computeMetrics().toList();
  }

  group('UIS wall:presumed and wall:underlying', () {
    test('Therion (default) and the sets without their own macro draw the '
        'UIS dashed walls', () {
      for (final MPTherionSymbolSet? set in <MPTherionSymbolSet?>[
        null,
        MPTherionSymbolSet.uis,
        MPTherionSymbolSet.skbb,
        MPTherionSymbolSet.sbe,
        MPTherionSymbolSet.bcra,
        MPTherionSymbolSet.nss,
        MPTherionSymbolSet.asf,
      ]) {
        expect(
          getTherionLineDefinition(
            set: set,
            lineType: THLineType.wall,
            subtype: 'presumed',
          )?.decorator,
          isA<MPWallPresumedLineDecorator>(),
          reason: 'wall:presumed under $set',
        );
        expect(
          getTherionLineDefinition(
            set: set,
            lineType: THLineType.wall,
            subtype: 'underlying',
          )?.decorator,
          isA<MPWallUnderlyingLineDecorator>(),
          reason: 'wall:underlying under $set',
        );
      }
    });

    test('NZSS keeps its own wall:presumed and AUT its own underlying', () {
      expect(
        getTherionLineDefinition(
          set: MPTherionSymbolSet.nzss,
          lineType: THLineType.wall,
          subtype: 'presumed',
        )?.decorator,
        isA<MPWallPresumedNZSSLineDecorator>(),
      );
      expect(
        getTherionLineDefinition(
          set: MPTherionSymbolSet.aut,
          lineType: THLineType.wall,
          subtype: 'underlying',
        )?.decorator,
        isNot(isA<MPWallUnderlyingLineDecorator>()),
      );
    });

    test('bare and bedrock walls keep the plain base stroke', () {
      for (final String? subtype in <String?>[null, 'bedrock']) {
        expect(
          getTherionLineDefinition(lineType: THLineType.wall, subtype: subtype),
          isNull,
          reason: 'wall:$subtype',
        );
      }
    });

    test('wall:presumed: PenA dashes 0.5u long, 0.5u apart', () {
      // `dashed evenly scaled (2*optical_zoom)`: `evenly` is 3bp, `0.25u`
      // at Therion's default scale, so a 1u period, and a line 10u long
      // gets 10 dashes.
      final List<PathMetric> dashes = dashesOf(
        const MPWallPresumedLineDecorator(),
      );

      expect(dashes.length, 10);
      expect(dashes.first.length, closeTo(5, 1e-6));
    });

    test('wall:underlying: PenA dashes 0.25u long, 0.25u apart', () {
      // `dashed evenly scaled optical_zoom`: a 0.5u period, so a line 10u
      // long gets 20 dashes.
      final List<PathMetric> dashes = dashesOf(
        const MPWallUnderlyingLineDecorator(),
      );

      expect(dashes.length, 20);
      expect(dashes.first.length, closeTo(2.5, 1e-6));
    });
  });
}
