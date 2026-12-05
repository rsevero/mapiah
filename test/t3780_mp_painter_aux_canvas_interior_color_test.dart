// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_painter_aux.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('MPPainterAux.canvasInteriorColor', () {
    test('the placeholder method follows the theme', () {
      expect(
        MPPainterAux.canvasInteriorColor(
          Brightness.light,
          MPTH2EditVisualizationMethod.mapiahPlaceholder,
        ),
        Colors.white,
      );
      expect(
        MPPainterAux.canvasInteriorColor(
          Brightness.dark,
          MPTH2EditVisualizationMethod.mapiahPlaceholder,
        ),
        Colors.black,
      );
    });

    test('every Therion method keeps a white canvas, in dark mode too', () {
      for (final MPTH2EditVisualizationMethod method
          in MPTH2EditVisualizationMethod.values) {
        if (method == MPTH2EditVisualizationMethod.mapiahPlaceholder) {
          continue;
        }

        for (final Brightness brightness in Brightness.values) {
          expect(
            MPPainterAux.canvasInteriorColor(brightness, method),
            Colors.white,
            reason: '$method, $brightness',
          );
        }
      }
    });
  });
}
