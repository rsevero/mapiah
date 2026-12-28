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
import 'package:mapiah/src/painters/th_line_painter.dart';
import 'package:mapiah/src/widgets/mixins/mp_line_painting_mixin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String _fixture = '''encoding utf-8
scrap s1
  line slope
    0 0
    100 0
    100 100
  endline
  line pit -id p1 -visibility off
    0 200
    100 200
  endline
  line pit
    0 300
    100 300
  endline
endscrap
''';

/// Logs the paint of each path a painter draws.
class _PathPaintsCanvas implements Canvas {
  final List<Paint> paints = <Paint>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    if (invocation.memberName == #drawPath) {
      paints.add(Paint.from(invocation.positionalArguments[1] as Paint));
    }

    return null;
  }
}

class _LinePainters with MPLinePaintingMixin {}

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
    for (final MPSettingID setting in <MPSettingID>[
      MPSettingID.TH2Edit_EnableSpecialBorderForIDSet,
      MPSettingID.TH2Edit_EnableSpecialBorderForSlopeLineWithoutLSize,
      MPSettingID.TH2Edit_EnableSpecialBorderForVisibilityOff,
    ]) {
      mpLocator.mpSettingsController.setBool(setting, true);
    }
    mpLocator.mpSettingsController.setEnum(
      MPSettingID.TH2Edit_VisualizationMethod,
      MPTH2EditVisualizationMethod.therionDefault,
    );
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4243.th2'),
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

  THLinePainter painterOf(int lineIndex, {bool isSelected = false}) {
    final THLine line = controller.th2File.getLines().elementAt(lineIndex);
    final THLinePainter painter = _LinePainters()
        .getLinePainters(
          line: line,
          isLineSelected: isSelected,
          showLineDirectionTicks: false,
          isFromActiveScrap: true,
          th2FileEditController: controller,
        )
        .single;

    expect(painter.lineDecorator, isNotNull);

    return painter;
  }

  List<Paint> paintedBy(THLinePainter painter) {
    final _PathPaintsCanvas canvas = _PathPaintsCanvas();

    painter.paint(canvas, screenSize);

    return canvas.paints;
  }

  test('a slope without l-size has its border under its ticks', () {
    final List<Paint> paints = paintedBy(painterOf(0));

    expect(paints.length, greaterThan(1));
    expect(
      paints.first.color,
      THPaint.thPaintSpecialBorderSlopeWithoutLSize.color,
    );
    expect(
      paints.skip(1).map((Paint paint) => paint.color),
      everyElement(THPaint.thPaintTherionBorder.color),
    );
  });

  test('ID and visibility off borders are drawn, the widest first', () {
    final List<Paint> paints = paintedBy(painterOf(1));

    expect(paints[0].color, THPaint.thPaintSpecialBorderIDSet.color);
    expect(paints[1].color, THPaint.thPaintSpecialBorderVisibilityOff.color);
    expect(paints[0].strokeWidth, greaterThan(paints[1].strokeWidth));
  });

  test('lines with nothing to warn about, or selected, have no border', () {
    final Set<Color> borderColors = <Color>{
      THPaint.thPaintSpecialBorderVisibilityOff.color,
      THPaint.thPaintSpecialBorderIDSet.color,
      THPaint.thPaintSpecialBorderSlopeWithoutLSize.color,
    };

    for (final THLinePainter painter in <THLinePainter>[
      painterOf(2),
      painterOf(0, isSelected: true),
      painterOf(1, isSelected: true),
    ]) {
      expect(
        paintedBy(painter)
            .where((Paint paint) => borderColors.contains(paint.color)),
        isEmpty,
      );
    }
  });

  test('painting again does not widen the borders', () {
    final THLinePainter painter = painterOf(1);
    final double firstWidth = paintedBy(painter).first.strokeWidth;

    expect(paintedBy(painter).first.strokeWidth, firstWidth);
  });
}
