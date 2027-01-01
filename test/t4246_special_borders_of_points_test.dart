// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_paints.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/th_point_painter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String _fixture = '''encoding utf-8
scrap s1
  point 0 0 stalactite -id a -visibility off
  point 50 0 label -id b -visibility off -text x
  point 90 0 label -text y
endscrap
''';

/// Logs the paints of the special borders a painter draws, as they are when
/// each one is drawn.
class _BorderPaintsCanvas implements Canvas {
  final List<Paint> borders = <Paint>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    for (final Object? argument in invocation.positionalArguments) {
      if ((argument is Paint) &&
          ((argument.color ==
                  THPaint.thPaintSpecialBorderVisibilityOff.color) ||
              (argument.color == THPaint.thPaintSpecialBorderIDSet.color))) {
        borders.add(Paint.from(argument));
      }
    }

    return null;
  }
}

void main() {
  final bool isEnvironmentReady = THTestAux.ensureTestEnvironment();

  if (!isEnvironmentReady) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  const Size screenSize = Size(800, 600);
  late TH2FileEditController controller;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    await mpLocator.mpSettingsController.initialized;
    for (final MPSettingID setting in <MPSettingID>[
      MPSettingID.TH2Edit_EnableSpecialBorderForIDSet,
      MPSettingID.TH2Edit_EnableSpecialBorderForVisibilityOff,
    ]) {
      mpLocator.mpSettingsController.setBool(setting, true);
    }
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4246.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.updateScreenSize(screenSize);
    controller.setCanvasScale(1.0);
    controller.centerCanvasOn(Offset.zero);
  });

  tearDown(() {
    mpLocator.mpSettingsController.setEnum(
      MPSettingID.TH2Edit_VisualizationMethod,
      MPTH2EditVisualizationMethod.mapiahPlaceholder,
    );
  });

  THPointPainter painterOf(
    int pointIndex,
    MPTH2EditVisualizationMethod visualizationMethod,
  ) {
    mpLocator.mpSettingsController.setEnum(
      MPSettingID.TH2Edit_VisualizationMethod,
      visualizationMethod,
    );

    final THPoint point = controller.th2File.getPoints().elementAt(pointIndex);

    return THPointPainter(
      position: point.position.coordinates,
      pointPaint: controller.visualController.getUnselectedPointPaint(
        point: point,
        isFromActiveScrap: true,
      ),
      th2FileEditController: controller,
    );
  }

  List<Paint> bordersPaintedBy(THPointPainter painter) {
    final _BorderPaintsCanvas canvas = _BorderPaintsCanvas();

    painter.paint(canvas, screenSize);

    return canvas.borders;
  }

  for (final MPTH2EditVisualizationMethod visualizationMethod
      in <MPTH2EditVisualizationMethod>[
        MPTH2EditVisualizationMethod.mapiahPlaceholder,
        MPTH2EditVisualizationMethod.therionDefault,
      ]) {
    test('painting a point again does not widen its borders '
        '(${visualizationMethod.name})', () {
      final THPointPainter painter = painterOf(0, visualizationMethod);
      final List<double> firstWidths = <double>[
        for (final Paint border in bordersPaintedBy(painter))
          border.strokeWidth,
      ];

      expect(firstWidths, isNotEmpty);
      expect(firstWidths.first, greaterThan(firstWidths.last));
      expect(<double>[
        for (final Paint border in bordersPaintedBy(painter))
          border.strokeWidth,
      ], firstWidths);
    });
  }

  test('a label has its borders around its anchor, the widest first', () {
    final THPointPainter painter = painterOf(
      1,
      MPTH2EditVisualizationMethod.therionDefault,
    );

    expect(painter.pointPaint.labelPaint, isNotNull);

    final List<Paint> borders = bordersPaintedBy(painter);

    expect(borders.map((Paint border) => border.color), <Color>[
      THPaint.thPaintSpecialBorderIDSet.color,
      THPaint.thPaintSpecialBorderVisibilityOff.color,
    ]);
    expect(borders.first.strokeWidth, greaterThan(borders.last.strokeWidth));
  });

  test('a label with nothing to warn about has no border', () {
    final THPointPainter painter = painterOf(
      2,
      MPTH2EditVisualizationMethod.therionDefault,
    );

    expect(painter.pointPaint.labelPaint, isNotNull);
    expect(bordersPaintedBy(painter), isEmpty);
  });
}
