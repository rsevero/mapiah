// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:ui';

import 'package:flutter/widgets.dart'
    show Center, Directionality, TextDirection;
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/painters/helpers/mp_line_decorator.dart';
import 'package:mapiah/src/painters/helpers/mp_symbol_unit.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_default_symbol_set.dart';
import 'package:mapiah/src/painters/therion_common/mp_therion_line_registry.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_abyss_entrance_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_dripline_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_fault_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_joint_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_low_ceiling_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_pit_chimney_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_rimstone_dam_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_rimstone_pool_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_aux.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/therion_sbe/mp_walkway_sbe_line_decorator.dart';
import 'package:mapiah/src/painters/types/mp_therion_symbol_set.dart';

// The script is outside lib and therefore has no package import URI.
// ignore: always_use_package_imports
import '../scripts/generate_therion_sbe_line_curves.dart';

import 'auxiliary/mp_symbol_golden_harness.dart';
import 'auxiliary/mp_tolerant_golden_file_comparator.dart';

void main() {
  // The goldens are made on Linux; on macOS a few scattered pixels are
  // anti-aliased differently, so a few differing pixels are accepted.
  useMPTolerantGoldenFileComparator(
    't3781_therion_sbe_phase4d_lines_test.dart',
  );

  final Map<THLineType, MPLineDecorator> sbeDecorators =
      <THLineType, MPLineDecorator>{
        THLineType.abyssEntrance: const MPAbyssEntranceSBELineDecorator(),
        THLineType.dripline: const MPDriplineSBELineDecorator(),
        THLineType.fault: const MPFaultSBELineDecorator(),
        THLineType.joint: const MPJointSBELineDecorator(),
        THLineType.lowCeiling: const MPLowCeilingSBELineDecorator(),
        THLineType.pitChimney: const MPPitChimneySBELineDecorator(),
        THLineType.rimstoneDam: const MPRimstoneDamSBELineDecorator(),
        THLineType.rimstonePool: const MPRimstonePoolSBELineDecorator(),
        THLineType.walkway: const MPWalkwaySBELineDecorator(),
      };

  group('Therion SBE Phase 4D lines', () {
    test('covers the 9 line types SBE is the thTrans.mp default for', () {
      for (final THLineType lineType in sbeDecorators.keys) {
        expect(
          getTherionDefaultLineSet(lineType: lineType),
          MPTherionSymbolSet.sbe,
          reason: '$lineType',
        );
      }
    });

    test('every visualization method draws the SBE decorator', () {
      for (final MapEntry<THLineType, MPLineDecorator> entry
          in sbeDecorators.entries) {
        for (final MPTherionSymbolSet? set in <MPTherionSymbolSet?>[
          null,
          ...MPTherionSymbolSet.values,
        ]) {
          expect(
            getTherionLineDefinition(set: set, lineType: entry.key)?.decorator,
            isA<MPSBELineDecorator>().having(
              (MPSBELineDecorator decorator) => decorator.runtimeType,
              'type',
              entry.value.runtimeType,
            ),
            reason: '${entry.key} under $set',
          );
        }
      }
    });

    test('adjust_step divides a line as Therion does', () {
      expect(MPSBELineWalker.adjustStepCount(10, 0.5), 20);
      expect(MPSBELineWalker.adjustStepCount(10, 3), 3, reason: 'floor');
      expect(
        MPSBELineWalker.adjustStepCount(0.6, 0.5),
        2,
        reason: 'a step longer than half the line gives two elements',
      );
      expect(MPSBELineWalker.adjustStepCount(0, 0.5), 0);
    });

    test('a reversed line is walked from its end, pointing back', () {
      final Path path = Path()
        ..moveTo(0, 0)
        ..lineTo(10, 0);
      final MPSBELineWalker forward = MPSBELineWalker.walkersFor(
        path,
        isReversed: false,
      ).single;
      final MPSBELineWalker reversed = MPSBELineWalker.walkersFor(
        path,
        isReversed: true,
      ).single;

      expect(forward.sample(2)!.position, const Offset(2, 0));
      expect(forward.sample(2)!.left, const Offset(0, 1));
      expect(reversed.sample(2)!.position, const Offset(8, 0));
      expect(reversed.sample(2)!.direction, const Offset(-1, 0));
      expect(reversed.sample(2)!.left, const Offset(0, -1));
      expect(
        reversed.subpath(1, 3).getBounds(),
        const Rect.fromLTRB(7, 0, 9, 0),
      );
    });

    test('side ticks go to the left of the line, as in uSBE.mp', () {
      final Path ticks = Path();

      MPSBELineDecorator.addSideTick(
        ticks,
        const MPSBELineSample(Offset(5, 0), Offset(1, 0)),
        2,
      );

      expect(ticks.getBounds(), const Rect.fromLTRB(5, 0, 5, 2));
    });

    testWidgets('renders every SBE line', (WidgetTester tester) async {
      const double cellSize = 160;
      const MPSymbolUnit symbolUnit = MPSymbolUnit.preview(
        canvasValue: 24,
        oneMeterInLocalUnits: 1,
      );
      final Paint black = Paint()..color = const Color(0xFF000000);
      final List<MPSymbolGoldenEntry> entries = sbeDecorators.values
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
                  symbolUnit: symbolUnit,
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
        matchesGoldenFile('goldens/therion_sbe_phase4d_line_symbols.png'),
      );
    });
  });

  group('generate_therion_sbe_line_curves', () {
    test('draws each rimstone macro on a line one element long', () {
      final String source = buildLineMetaPostSource(sbePath: '/x/uSBE.mp');

      expect(source, contains('input /x/uSBE.mp;'));
      expect(
        source,
        contains('beginfig(1); l_rimstonedam_SBE((-0.45u, 0) -- (0.45u, 0));'),
      );
      expect(
        source,
        contains('beginfig(2); l_rimstonepool_SBE((-0.45u, 0) -- (0.45u, 0));'),
      );
      expect(source, contains('vardef adjust_step(expr len, s) = len enddef;'));
    });
  });
}
