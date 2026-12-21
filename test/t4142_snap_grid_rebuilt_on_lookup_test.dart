// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_file_edit_snap_controller.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';

import 'th_test_aux.dart';

/// The snap targets grid depends on the zoom, but is only read when a snap
/// target is looked up: a zoom step must not rebuild it, as rebuilding it
/// for a big file at each step of a pinch zoom makes the zoom slow.
void main() {
  THTestAux.ensureTestEnvironment();
  final MPLocator mpLocator = MPLocator();

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });

  /// Loads the file as the app does, which installs the controller's
  /// reactions to zoom changes.
  Future<TH2FileEditController> loadController() async {
    final String path = THTestAux.testPath(
      '2026-03-18-002-two_scraps_with_point_line_area.th2',
    );
    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(filename: path);

    await controller.load();

    final List<THScrap> scraps = controller.th2File.getScraps().toList();

    controller.setActiveScrap(scraps.last.mpID);
    controller.setCanvasScale(1);

    return controller;
  }

  test('zoom steps do not rebuild the snap targets grid', () async {
    final TH2FileEditController controller = await loadController();
    final TH2FileEditSnapController snapController = controller.snapController;
    const Offset pointPosition = Offset(200, 200);

    snapController.setSnapTargets(pointTarget: MPSnapPointTarget.point);
    snapController.setSnapPointToInactiveScraps(true);
    expect(
      snapController
          .getCanvasSnapedPositionFromCanvasOffset(pointPosition)
          ?.coordinates,
      pointPosition,
    );

    final int buildCountBeforeZoom = snapController.snapTargetsGridBuildCount;

    controller.setCanvasScale(2);
    controller.setCanvasScale(4);
    controller.setCanvasScale(8);

    expect(snapController.snapTargetsGridBuildCount, buildCountBeforeZoom);

    /// The next lookup builds the grid once, at the new zoom, and still
    /// finds the target.
    const Offset nearPointPosition = Offset(200.5, 199.5);
    final THPositionPart? target = snapController
        .getCanvasSnapedPositionFromCanvasOffset(nearPointPosition);

    expect(target?.coordinates, pointPosition);
    expect(snapController.snapTargetsGridBuildCount, buildCountBeforeZoom + 1);

    snapController.getCanvasSnapedPositionFromCanvasOffset(nearPointPosition);

    expect(snapController.snapTargetsGridBuildCount, buildCountBeforeZoom + 1);
  });

  test(
    'a target outside the snap distance at the new zoom is not found',
    () async {
      final TH2FileEditController controller = await loadController();
      final TH2FileEditSnapController snapController =
          controller.snapController;
      const Offset pointPosition = Offset(200, 200);

      snapController.setSnapTargets(pointTarget: MPSnapPointTarget.point);
      snapController.setSnapPointToInactiveScraps(true);

      /// 3 canvas units away: within the snap distance at zoom 1, outside it
      /// once zoomed in a lot.
      const Offset offsetPosition = Offset(203, 200);

      expect(
        snapController
            .getCanvasSnapedPositionFromCanvasOffset(offsetPosition)
            ?.coordinates,
        pointPosition,
      );

      controller.setCanvasScale(100);

      expect(
        snapController.getCanvasSnapedPositionFromCanvasOffset(offsetPosition),
        isNull,
      );
    },
  );
}
