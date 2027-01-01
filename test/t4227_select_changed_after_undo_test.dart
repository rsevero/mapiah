// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/mp_end_control_point_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/selectable/mp_selectable.dart';
import 'package:mapiah/src/selected/mp_selected_element.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _fixture =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point -150 0 station -id p1 -name 1\n'
    '  point -150 100 station -id p2 -name 2\n'
    '  line wall -id l1\n'
    '    -50 -100\n'
    '    -50 100\n'
    '  endline\n'
    '  line border -id b1 -close on\n'
    '    50 -80\n'
    '    170 -80\n'
    '    170 80\n'
    '    50 -80\n'
    '  endline\n'
    '  line wall -id c1\n'
    '    0 200\n'
    '    10 210 20 210 30 200\n'
    '    40 190 50 190 60 200\n'
    '    70 210 80 210 90 200\n'
    '  endline\n'
    '  area water -id a1\n'
    '    b1\n'
    '  endarea\n'
    'endscrap\n'
    'scrap s2\n'
    '  point 0 0 station -id p3 -name 3\n'
    'endscrap\n';

const Offset _delta = Offset(10, 20);

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator mpLocator = MPLocator();
  late TH2FileEditController controller;

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join(Directory.systemTemp.path, 'mapiah-t4227.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(_fixture)),
    );
    await controller.load();
    controller.updateScreenSize(const Size(800, 600));
    controller.setActiveScrap(controller.th2File.mpIDByTHID('s1')!);
  });

  int mpIDOf(String thID) => controller.th2File.mpIDByTHID(thID)!;

  void select(List<String> thIDs) {
    controller.selectionController.setSelectedElements(<THElement>[
      for (final String thID in thIDs) controller.th2File.elementByTHID(thID),
    ], setState: true);
  }

  Set<int> selected() =>
      controller.selectionController.mpSelectedElementsLogical.keys.toSet();

  MPTH2FileEditStateType stateType() => controller.stateController.state.type;

  /// Moves the selected elements, as a drag does.
  void moveSelected() {
    controller.execute(
      MPCommandFactory.moveElementsFromDeltaOnCanvas(
        mpSelectedElements:
            controller.selectionController.mpSelectedElementsLogical.values,
        deltaOnCanvas: _delta,
      ),
    );
  }

  Offset positionOf(String thID) =>
      (controller.th2File.elementByTHID(thID) as THPoint).position.coordinates;

  test('undo and redo keep the selected point they move', () {
    select(<String>['p1']);

    final Offset start = positionOf('p1');

    moveSelected();

    final Offset end = positionOf('p1');

    expect(end, isNot(start));

    controller.undo();

    expect(positionOf('p1'), start);
    expect(selected(), <int>{mpIDOf('p1')});
    expect(stateType(), MPTH2FileEditStateType.selectNonEmptySelection);

    final MPSelectedPoint selectedPoint =
        controller.selectionController.mpSelectedElementsLogical[mpIDOf('p1')]!
            as MPSelectedPoint;

    expect(selectedPoint.originalPointClone.position.coordinates, start);

    controller.redo();

    expect(positionOf('p1'), end);
    expect(selected(), <int>{mpIDOf('p1')});
  });

  test('undo keeps several selected elements, a line and an area included', () {
    for (final List<String> thIDs in <List<String>>[
      <String>['p1', 'l1'],
      <String>['a1'],
    ]) {
      select(thIDs);
      moveSelected();
      controller.undo();

      expect(selected(), thIDs.map(mpIDOf).toSet());
    }
  });

  test('undo selects only what it changed', () {
    select(<String>['p1']);
    moveSelected();
    select(<String>['p1', 'p2']);
    controller.undo();

    expect(selected(), <int>{mpIDOf('p1')});
  });

  test('undo selects the elements it changed that were not selected', () {
    select(<String>['p1', 'p2']);
    moveSelected();
    select(<String>['p1']);
    controller.undo();

    expect(selected(), <int>{mpIDOf('p1'), mpIDOf('p2')});
    expect(stateType(), MPTH2FileEditStateType.selectNonEmptySelection);
  });

  test('undo and redo select elements with nothing selected before', () {
    select(<String>['p1']);
    moveSelected();
    controller.selectionController.deselectAllElements();
    controller.undo();

    expect(selected(), <int>{mpIDOf('p1')});

    controller.selectionController.deselectAllElements();
    controller.redo();

    expect(selected(), <int>{mpIDOf('p1')});
  });

  test('undo selects the elements it brings back, and redo nothing', () {
    select(<String>['p1', 'l1']);
    controller.selectionController.removeSelected();
    controller.undo();

    expect(selected(), <int>{mpIDOf('p1'), mpIDOf('l1')});

    controller.redo();

    expect(selected(), isEmpty);
    expect(stateType(), MPTH2FileEditStateType.selectEmptySelection);
  });

  test('undo activates the scrap of what it changed', () {
    final int scrap1MPID = mpIDOf('s1');

    select(<String>['p1']);
    moveSelected();
    controller.setActiveScrap(mpIDOf('s2'));
    controller.undo();

    expect(controller.activeScrapID, scrap1MPID);
    expect(selected(), <int>{mpIDOf('p1')});
  });

  test('undo does not select a hidden element', () {
    select(<String>['p1']);
    moveSelected();
    controller.hideElementController.performHideSelectedOrClearHidden();
    controller.undo();

    expect(selected(), isEmpty);
  });

  test('undo and redo of a text edit select what changed', () async {
    /// Text mode needs a file on disk. The closed line of the fixture has two
    /// equal points, which reading the text can take for new ones.
    controller = await TH2TextModeTestAux.open(_fixture);

    final TH2TextEditController session = await TH2TextModeTestAux.enter(
      controller,
    );

    session.setContent(
      session.content.replaceFirst('-150 100 station', '-150 120 station'),
      undoMode: MPTextUndoMode.command,
    );
    await controller.leaveTextMode();
    expect(controller.editMode, TH2EditMode.canvas);
    controller.selectionController.deselectAllElements();
    await controller.stepTextHistoryOnCanvas(redo: false);

    expect(positionOf('p2'), const Offset(-150, 100));
    expect(selected(), <int>{mpIDOf('p2')});

    controller.selectionController.deselectAllElements();
    await controller.stepTextHistoryOnCanvas(redo: true);

    expect(positionOf('p2'), const Offset(-150, 120));
    expect(selected(), <int>{mpIDOf('p2')});
  });

  test('undo clears the selection when it removes the selected element', () {
    final THPoint newPoint = THPoint.fromString(
      parentMPID: controller.activeScrapID,
      pointTypeString: 'station',
      pointDataList: <String>['0', '0'],
    );

    controller.execute(MPAddPointCommand(newPoint: newPoint, posCommand: null));
    controller.selectionController.setSelectedElements(<THElement>[
      newPoint,
    ], setState: true);
    controller.undo();

    expect(controller.th2File.hasElementByMPID(newPoint.mpID), isFalse);
    expect(selected(), isEmpty);
    expect(stateType(), MPTH2FileEditStateType.selectEmptySelection);
  });

  test('undo while editing a line goes on editing it, with its points', () {
    select(<String>['l1']);
    controller.stateController.setState(MPTH2FileEditStateType.editSingleLine);
    controller.selectionController.selectAllEndPoints();

    final Set<int> points = controller
        .selectionController
        .selectedEndControlPoints
        .keys
        .toSet();

    expect(points, hasLength(2));

    moveSelected();
    controller.undo();

    expect(stateType(), MPTH2FileEditStateType.editSingleLine);
    expect(selected(), <int>{mpIDOf('l1')});
    expect(
      controller.selectionController.selectedEndControlPoints.keys.toSet(),
      points,
    );
  });

  group('while editing a line, undo and redo select', () {
    List<THLineSegment> segments() =>
        (controller.th2File.elementByTHID('c1') as THLine).getLineSegments(
          controller.th2File,
        );

    Map<int, MPEndControlPointType> points() =>
        controller.selectionController.selectedEndControlPoints.map(
          (int mpID, point) =>
              MapEntry<int, MPEndControlPointType>(mpID, point.type),
        );

    Map<int, MPEndControlPointType> endPoints(List<int> indexes) =>
        <int, MPEndControlPointType>{
          for (final int index in indexes)
            segments()[index].mpID: segments()[index] is THStraightLineSegment
                ? MPEndControlPointType.endPointStraight
                : MPEndControlPointType.endPointBezierCurve,
        };

    void selectEndPoint(int index) => controller.selectionController
        .setSelectedEndPoints(<THLineSegment>[segments()[index]]);

    THPositionPart moved(THPositionPart position) =>
        position.copyWith(coordinates: position.coordinates + _delta);

    /// Changes line segments, as the drag of a point does.
    void change(Map<int, THLineSegment> newSegments) {
      controller.execute(
        MPCommandFactory.moveLineSegments(
          fromLineSegmentsMap: <int, THLineSegment>{
            for (final int index in newSegments.keys)
              segments()[index].mpID: segments()[index].copyWith(),
          },
          toLineSegmentsMap: <int, THLineSegment>{
            for (final THLineSegment lineSegment in newSegments.values)
              lineSegment.mpID: lineSegment,
          },
        ),
      );
    }

    /// The end point takes the control points at its sides with it.
    void moveEndPoint(int index) {
      final THBezierCurveLineSegment current =
          segments()[index] as THBezierCurveLineSegment;
      final THBezierCurveLineSegment next =
          segments()[index + 1] as THBezierCurveLineSegment;

      selectEndPoint(index);
      change(<int, THLineSegment>{
        index: current.copyWith(
          controlPoint2: moved(current.controlPoint2),
          endPoint: moved(current.endPoint),
        ),
        index + 1: next.copyWith(controlPoint1: moved(next.controlPoint1)),
      });
    }

    setUp(() {
      select(<String>['c1']);
      controller.stateController.setState(
        MPTH2FileEditStateType.editSingleLine,
      );
    });

    test('each point they move, one after the other', () {
      moveEndPoint(1);
      moveEndPoint(2);

      controller.undo();
      expect(points(), endPoints(<int>[2]));
      controller.undo();
      expect(points(), endPoints(<int>[1]));
      controller.redo();
      expect(points(), endPoints(<int>[1]));
      controller.redo();
      expect(points(), endPoints(<int>[2]));
      expect(stateType(), MPTH2FileEditStateType.editSingleLine);
    });

    test('the control point they move', () {
      final THBezierCurveLineSegment current =
          segments()[2] as THBezierCurveLineSegment;

      change(<int, THLineSegment>{
        2: current.copyWith(controlPoint2: moved(current.controlPoint2)),
      });
      selectEndPoint(0);
      controller.undo();

      expect(points(), <int, MPEndControlPointType>{
        current.mpID: MPEndControlPointType.controlPoint2,
      });
      expect(
        controller.selectionController.getMPSelectableEndControlPoints().any(
          (point) =>
              (point.lineSegment.mpID == current.mpID) &&
              (point.type == MPEndControlPointType.controlPoint2),
        ),
        isTrue,
      );
    });

    test('of two control points moved, the one that was selected', () {
      final THBezierCurveLineSegment current =
          segments()[1] as THBezierCurveLineSegment;
      final THBezierCurveLineSegment next =
          segments()[2] as THBezierCurveLineSegment;

      change(<int, THLineSegment>{
        1: current.copyWith(controlPoint2: moved(current.controlPoint2)),
        2: next.copyWith(controlPoint1: moved(next.controlPoint1)),
      });
      controller.selectionController.setSelectedEndControlPoint(
        MPSelectableEndControlPoint(
          lineSegment: segments()[2],
          position: Offset.zero,
          type: MPEndControlPointType.controlPoint1,
          th2fileEditController: controller,
        ),
      );
      controller.undo();

      expect(points(), <int, MPEndControlPointType>{
        next.mpID: MPEndControlPointType.controlPoint1,
      });
    });

    test('the point they bring back, and none for one they take out', () {
      selectEndPoint(1);

      final int removedMPID = segments()[1].mpID;

      controller.elementEditController.applyRemoveSelectedLineSegments();
      expect(controller.th2File.hasElementByMPID(removedMPID), isFalse);
      controller.selectionController.clearSelectedEndControlPoints();

      controller.undo();
      expect(points().keys, <int>[removedMPID]);
      controller.redo();
      expect(points(), isEmpty);
    });

    test('the same points when only an option of the line changed', () {
      selectEndPoint(1);
      controller.elementEditController.toggleSelectedLinesReverseOption();

      final Map<int, MPEndControlPointType> before = points();

      controller.undo();
      expect(points(), before);
    });
  });
}
