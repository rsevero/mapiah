// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/auxiliary/th_line_paint.dart';
import 'package:mapiah/src/controllers/mp_visual_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/th_area_type.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th_test_aux.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });

  Future<TH2FileEditController> loadController(String filename) async {
    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(filename: THTestAux.testPath(filename));

    await controller.load();
    controller.updateScreenSize(const Size(800, 600));

    return controller;
  }

  /// Every paint whose stroke width follows the zoom level of the file of
  /// [controller].
  Map<String, Paint> zoomPaints(TH2FileEditController controller) {
    final MPVisualController visual = controller.visualController;
    final THLine line = controller.th2File.getLines().first;
    final THLinePaint wallPaint = visual.getUnselectedLinePaint(
      lineType: THLineType.wall,
      lineIsTHInvisible: true,
      lineHasID: true,
      lineIsSlopeWithoutLSize: true,
      isFromActiveScrap: true,
    );

    return <String, Paint>{
      'XVI grid': visual.getXVIGridLinePaint().primaryPaint!,
      'XVI shot': visual.getXVIShotLinePaint().primaryPaint!,
      'wall': wallPaint.primaryPaint!,
      for (int i = 0; i < wallPaint.highlightBorders.length; i++)
        'highlight border $i': wallPaint.highlightBorders[i],
      'rock border': visual
          .getUnselectedLinePaint(
            lineType: THLineType.rockBorder,
            isFromActiveScrap: true,
          )
          .primaryPaint!,
      'default line': visual.getDefaultLinePaint(line).primaryPaint!,
      'new line': visual.getNewLinePaint().primaryPaint!,
      'edit line': visual.getEditLinePaint().primaryPaint!,
      'direction tick': visual
          .getLineDirectionTickPaint(line: line, reverse: false)
          .primaryPaint!,
      'area': visual
          .getUnselectedAreaPaint(
            areaType: THAreaType.water,
            isFromActiveScrap: true,
          )
          .primaryPaint!,
      'control line': visual.getControlLinePaint(),
      'control point line': visual.getControlPointLinePaint(),
      'control point': visual.getUnselectedControlPointPaint().border!,
      'end point': visual.getUnselectedStraightEndPointPaint().border!,
      'line segment mark': visual.getLineSegmentMarkPointPaint().border!,
      'selection window': controller.selectionWindowBorderPaintComplete,
      'selection handle': controller.selectionHandlePaint,
    };
  }

  Map<String, double> strokeWidths(Map<String, Paint> paints) {
    return paints.map(
      (String name, Paint paint) =>
          MapEntry<String, double>(name, paint.strokeWidth),
    );
  }

  test('a file keeps its stroke widths when another one, at another zoom '
      'level, is drawn', () async {
    final TH2FileEditController first = await loadController(
      '2026-02-17-001-slope_straight_line.th2',
    );
    final TH2FileEditController second = await loadController(
      '2026-03-13-001-lines.th2',
    );

    for (int i = 0; i < 5; i++) {
      second.zoomIn();
    }

    expect(second.canvasScale, isNot(first.canvasScale));

    final Map<String, Paint> firstPaints = zoomPaints(first);
    final Map<String, double> firstWidths = strokeWidths(firstPaints);
    final Map<String, double> secondWidths = strokeWidths(zoomPaints(second));

    expect(strokeWidths(firstPaints), firstWidths);

    /// Each file's widths follow its own zoom level.
    for (final String name in firstWidths.keys) {
      expect(secondWidths[name], isNot(firstWidths[name]), reason: name);
    }
  });
}
