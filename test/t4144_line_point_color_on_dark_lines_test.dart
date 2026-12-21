// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/th_line_painter.dart';
import 'package:mapiah/src/widgets/mixins/mp_line_painting_mixin.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const String _fixture = '''encoding utf-8
scrap s1
  line wall -id l1
    0 0
    10 0
    10 10
  endline
endscrap
''';

/// Logs the canvas calls a painter makes.
class _CallLogCanvas implements Canvas {
  final List<Invocation> calls = <Invocation>[];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation);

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
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4144.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.updateScreenSize(screenSize);
    controller.setCanvasScale(1.0);
    controller.centerCanvasOn(Offset.zero);
  });

  /// The color the line points of line `l1` are drawn with when the line
  /// itself is drawn in [lineColor].
  Color linePointColor(Color lineColor) {
    final THLine line = controller.th2File.elementByMPID(
      controller.th2File.mpIDByTHID('l1')!,
    ) as THLine;
    final THLinePainter original = _LinePainters()
        .getLinePainters(
          line: line,
          isLineSelected: false,
          showLineDirectionTicks: false,
          isFromActiveScrap: true,
          th2FileEditController: controller,
        )
        .single;
    final THLinePainter painter = THLinePainter(
      lineInfo: original.lineInfo,
      lineSegmentsMap: original.lineSegmentsMap,
      linePaint: THLinePaint(
        primaryPaint: Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = controller.lineThicknessOnCanvas,
      ),
      showLinePoints: true,
      th2FileEditController: controller,
    );
    final _CallLogCanvas canvas = _CallLogCanvas();

    painter.paint(canvas, screenSize);

    final Invocation pointsCall = canvas.calls.singleWhere(
      (Invocation call) =>
          call.memberName == #drawRawPoints &&
          call.positionalArguments[0] == ui.PointMode.points,
    );
    final Paint pointsPaint = pointsCall.positionalArguments[2];

    return pointsPaint.color;
  }

  test('line points on a black line use the dark line color', () {
    expect(linePointColor(Colors.black), mpLinePointOnDarkLinePaint.color);
  });

  test('line points on a dark gray line use the dark line color', () {
    expect(
      linePointColor(const Color(0xFF202020)),
      mpLinePointOnDarkLinePaint.color,
    );
  });

  test('line points on a light line keep the default color', () {
    expect(linePointColor(Colors.lightGreen), mpLinePointPaint.color);
  });

  test('the dark line color differs from the default one', () {
    expect(
      mpLinePointOnDarkLinePaint.color,
      isNot(equals(mpLinePointPaint.color)),
    );
  });
}
