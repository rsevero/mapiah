// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_numeric_aux.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_parser.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'th_test_aux.dart';

class FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = FakePathProviderPlatform();
  final MPLocator mpLocator = MPLocator();

  group('Bezier curve drag in single line edit', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
      MPInteractionAux.debugPressedKeysOverride = null;
    });

    tearDown(() {
      MPInteractionAux.debugPressedKeysOverride = null;
    });

    Future<TH2FileEditController> loadController(String filename) async {
      final TH2FileParser parser = TH2FileParser();
      final String path = THTestAux.testPath(filename);
      final (_, isSuccessful, errors) = await parser.parse(
        path,
        forceNewController: true,
      );

      expect(isSuccessful, isTrue, reason: 'Parser errors: $errors');

      final TH2FileEditController controller = mpLocator.mpGeneralController
          .getTH2FileEditController(filename: path);

      controller.setActiveScrap(controller.th2File.getScraps().first.mpID);

      return controller;
    }

    void prepareSingleLineState(TH2FileEditController controller, THLine line) {
      controller.selectionController.setSelectedElements(<THElement>[line]);
      controller.stateController.setState(
        MPTH2FileEditStateType.editSingleLine,
      );
    }

    List<THLineSegment> lineSegments(
      TH2FileEditController controller,
      int lineMPID,
    ) {
      return controller.th2File
          .lineByMPID(lineMPID)
          .getLineSegments(controller.th2File);
    }

    List<Offset> bezierControlPoints(
      THLineSegment previous,
      THBezierCurveLineSegment segment,
    ) {
      return <Offset>[
        previous.endPoint.coordinates,
        segment.controlPoint1.coordinates,
        segment.controlPoint2.coordinates,
        segment.endPoint.coordinates,
      ];
    }

    Future<void> drag({
      required TH2FileEditController controller,
      required Offset startCanvas,
      required Offset endCanvas,
    }) async {
      final Offset firstMoveCanvas = startCanvas + const Offset(0.5, 0.0);

      await controller.stateController.onPrimaryButtonPointerDown(
        PointerDownEvent(
          position: controller.offsetCanvasToScreen(startCanvas),
          buttons: kPrimaryButton,
        ),
      );
      // The state controller doesn't wait for the state's pointer down
      // handling, which looks for clicked points and curves asynchronously.
      await Future<void>.delayed(Duration.zero);
      controller.stateController.onPrimaryButtonDragUpdate(
        PointerMoveEvent(
          position: controller.offsetCanvasToScreen(firstMoveCanvas),
          buttons: kPrimaryButton,
        ),
      );
      controller.stateController.onPrimaryButtonDragUpdate(
        PointerMoveEvent(
          position: controller.offsetCanvasToScreen(endCanvas),
          buttons: kPrimaryButton,
        ),
      );
      controller.stateController.onPrimaryButtonDragEnd(
        PointerUpEvent(position: controller.offsetCanvasToScreen(endCanvas)),
      );
    }

    test('dragging a Bezier segment bends it through the cursor', () async {
      final TH2FileEditController controller = await loadController(
        '2025-10-27-002-bezier_line.th2',
      );
      final THLine line = controller.th2File.getLines().first;

      prepareSingleLineState(controller, line);

      final List<THLineSegment> segments = lineSegments(controller, line.mpID);
      final THLineSegment previous = segments[1];
      final THBezierCurveLineSegment segment =
          segments[2] as THBezierCurveLineSegment;
      final List<Offset> originalControlPoints = bezierControlPoints(
        previous,
        segment,
      );
      const double grabT = 0.4;
      const Offset delta = Offset(6.0, -9.0);
      final Offset startCanvas = MPNumericAux.deCasteljau(
        originalControlPoints,
        grabT,
      );

      await drag(
        controller: controller,
        startCanvas: startCanvas,
        endCanvas: startCanvas + delta,
      );

      expect(
        controller.stateController.state.type,
        MPTH2FileEditStateType.editSingleLine,
      );

      final List<THLineSegment> newSegments = lineSegments(
        controller,
        line.mpID,
      );
      final THBezierCurveLineSegment newSegment =
          newSegments[2] as THBezierCurveLineSegment;
      final List<Offset> newControlPoints = bezierControlPoints(
        newSegments[1],
        newSegment,
      );
      final Offset movedCurvePoint = MPNumericAux.deCasteljau(
        newControlPoints,
        grabT,
      );

      expect(newControlPoints.first, originalControlPoints.first);
      expect(newControlPoints.last, originalControlPoints.last);
      expect(movedCurvePoint.dx, closeTo(startCanvas.dx + delta.dx, 0.01));
      expect(movedCurvePoint.dy, closeTo(startCanvas.dy + delta.dy, 0.01));

      // The dragged segment's end points are selected afterwards.
      expect(
        controller.selectionController.selectedEndControlPoints.keys.toSet(),
        <int>{previous.mpID, segment.mpID},
      );

      // The whole drag is undone in one step.
      controller.undo();

      final List<THLineSegment> undoneSegments = lineSegments(
        controller,
        line.mpID,
      );
      final THBezierCurveLineSegment undoneSegment =
          undoneSegments[2] as THBezierCurveLineSegment;

      expect(
        undoneSegment.controlPoint1.coordinates,
        segment.controlPoint1.coordinates,
      );
      expect(
        undoneSegment.controlPoint2.coordinates,
        segment.controlPoint2.coordinates,
      );
    });

    test('smooth junctions keep the adjacent control points aligned', () async {
      final TH2FileEditController controller = await loadController(
        '2025-10-12-001-bezier_and_straight_line.th2',
      );
      final THLine line = controller.th2File.getLines().first;

      prepareSingleLineState(controller, line);

      final List<THLineSegment> segments = lineSegments(controller, line.mpID);
      final THBezierCurveLineSegment previous =
          segments[3] as THBezierCurveLineSegment;
      final THBezierCurveLineSegment segment =
          segments[4] as THBezierCurveLineSegment;
      final THBezierCurveLineSegment next =
          segments[5] as THBezierCurveLineSegment;
      final Offset startJunction = previous.endPoint.coordinates;
      final Offset endJunction = segment.endPoint.coordinates;
      final double previousHandleLength =
          (previous.controlPoint2.coordinates - startJunction).distance;
      final double nextHandleLength =
          (next.controlPoint1.coordinates - endJunction).distance;
      final Offset startCanvas = MPNumericAux.deCasteljau(
        bezierControlPoints(previous, segment),
        0.5,
      );

      await drag(
        controller: controller,
        startCanvas: startCanvas,
        endCanvas: startCanvas + const Offset(10.0, 15.0),
      );

      final List<THLineSegment> newSegments = lineSegments(
        controller,
        line.mpID,
      );
      final THBezierCurveLineSegment newPrevious =
          newSegments[3] as THBezierCurveLineSegment;
      final THBezierCurveLineSegment newSegment =
          newSegments[4] as THBezierCurveLineSegment;
      final THBezierCurveLineSegment newNext =
          newSegments[5] as THBezierCurveLineSegment;

      expect(
        newSegment.controlPoint1.coordinates,
        isNot(segment.controlPoint1.coordinates),
      );
      expect(
        newSegment.controlPoint2.coordinates,
        isNot(segment.controlPoint2.coordinates),
      );

      void expectAligned({
        required Offset junction,
        required Offset handle,
        required Offset mirroredHandle,
        required double mirroredHandleLength,
      }) {
        final Offset direction = handle - junction;
        final Offset mirroredDirection = mirroredHandle - junction;
        final double cross =
            (direction.dx * mirroredDirection.dy) -
            (direction.dy * mirroredDirection.dx);
        final double dot =
            (direction.dx * mirroredDirection.dx) +
            (direction.dy * mirroredDirection.dy);

        expect(
          cross / (direction.distance * mirroredDirection.distance),
          closeTo(0.0, 1e-6),
        );
        expect(dot, lessThan(0.0));
        expect(mirroredDirection.distance, closeTo(mirroredHandleLength, 1e-6));
      }

      expectAligned(
        junction: startJunction,
        handle: newSegment.controlPoint1.coordinates,
        mirroredHandle: newPrevious.controlPoint2.coordinates,
        mirroredHandleLength: previousHandleLength,
      );
      expectAligned(
        junction: endJunction,
        handle: newSegment.controlPoint2.coordinates,
        mirroredHandle: newNext.controlPoint1.coordinates,
        mirroredHandleLength: nextHandleLength,
      );

      controller.undo();

      final List<THLineSegment> undoneSegments = lineSegments(
        controller,
        line.mpID,
      );

      expect(
        (undoneSegments[3] as THBezierCurveLineSegment)
            .controlPoint2
            .coordinates,
        previous.controlPoint2.coordinates,
      );
      expect(
        (undoneSegments[5] as THBezierCurveLineSegment)
            .controlPoint1
            .coordinates,
        next.controlPoint1.coordinates,
      );
    });

    test(
      'dragging a straight segment still draws a selection window',
      () async {
        final TH2FileEditController controller = await loadController(
          '2025-10-12-001-bezier_and_straight_line.th2',
        );
        final THLine line = controller.th2File.getLines().first;

        prepareSingleLineState(controller, line);

        final List<THLineSegment> segments = lineSegments(
          controller,
          line.mpID,
        );
        final Offset startCanvas =
            (segments[0].endPoint.coordinates +
                segments[1].endPoint.coordinates) /
            2.0;
        final Offset endCanvas = startCanvas + const Offset(10.0, 10.0);

        await controller.stateController.onPrimaryButtonPointerDown(
          PointerDownEvent(
            position: controller.offsetCanvasToScreen(startCanvas),
            buttons: kPrimaryButton,
          ),
        );
        // The state controller doesn't wait for the state's pointer down
        // handling, which looks for clicked points and curves asynchronously.
        await Future<void>.delayed(Duration.zero);
        controller.stateController.onPrimaryButtonDragUpdate(
          PointerMoveEvent(
            position: controller.offsetCanvasToScreen(endCanvas),
            buttons: kPrimaryButton,
          ),
        );

        expect(
          controller.stateController.state.type,
          MPTH2FileEditStateType.editSingleLine,
        );

        controller.stateController.onPrimaryButtonDragEnd(
          PointerUpEvent(position: controller.offsetCanvasToScreen(endCanvas)),
        );

        expect(
          lineSegments(controller, line.mpID)[1].endPoint.coordinates,
          segments[1].endPoint.coordinates,
        );
      },
    );
  });
}
