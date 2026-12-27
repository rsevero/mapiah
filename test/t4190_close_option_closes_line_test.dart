// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_element_edit_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/constants/mp_constants.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/parts/th_position_part.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';
import 'package:mapiah/src/selectable/mp_selectable.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:path/path.dart' as p;

import 'th_test_aux.dart';

const double _tolerance = 1e-6;

void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();
  late TH2FileEditController controller;

  /// Loads a scrap with one line for each item of [lines], its line data, and
  /// selects them all.
  Future<void> loadLines(List<List<String>> lines) async {
    final String contents = <String>[
      'encoding UTF-8',
      'scrap s1',
      for (final List<String> lineData in lines) ...<String>[
        '  line wall',
        for (final String row in lineData) '    $row',
        '  endline',
      ],
      'endscrap',
      '',
    ].join('\n');

    mpLocator.mpGeneralController.reset();
    controller = mpLocator.mpGeneralController.getTH2FileEditController(
      filename: p.join('t4190', 'close.th2'),
      fileBytes: Uint8List.fromList(utf8.encode(contents)),
    );
    await controller.load();
    expect(controller.isBroken, isFalse);
    controller.selectionController.setSelectedElements(
      controller.th2File.getLines().toList(),
    );
  }

  void setClose(String choice) {
    controller.userInteractionController.prepareSetMultipleOptionChoice(
      optionType: THCommandOptionType.close,
      choice: choice,
    );
  }

  List<THLineSegment> segments([int lineIndex = 0]) => controller.th2File
      .getLines()
      .elementAt(lineIndex)
      .getLineSegments(controller.th2File);

  String written() => TH2FileWriter().serialize(
    controller.th2File,
    includeEmptyLines: true,
    useOriginalRepresentation: true,
  );

  void expectOffset(Offset actual, Offset expected) {
    expect((actual - expected).distance, lessThan(_tolerance));
  }

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
  });

  test('straight first and last segments get a straight segment', () async {
    await loadLines(<List<String>>[
      <String>['0.5 0', '30 0', '30 10 20 30 30 30', '0 30'],
    ]);
    setClose('on');

    expect(segments(), hasLength(5));
    expect(segments().last, isA<THStraightLineSegment>());
    expect(segments().last.endPoint, segments().first.endPoint);
    expect(written(), contains('  line wall -close on\n'));
    expect(written(), contains('    0 30\n    0.5 0\n  endline\n'));
  });

  test('curved first and last segments get a smooth Bézier curve', () async {
    await loadLines(<List<String>>[
      <String>['0 0', '0 10 10 20 20 20', '30 20 30 10 30 0'],
    ]);
    setClose('on');

    final THLineSegment closing = segments().last;

    expect(segments(), hasLength(4));
    expect(closing, isA<THBezierCurveLineSegment>());

    final THBezierCurveLineSegment curve = closing as THBezierCurveLineSegment;

    expectOffset(curve.controlPoint1.coordinates, const Offset(30, -10));
    expectOffset(curve.controlPoint2.coordinates, const Offset(0, -10));
    expectOffset(curve.endPoint.coordinates, Offset.zero);
  });

  test('the curve is smooth only on the side of a curved segment', () async {
    await loadLines(<List<String>>[
      <String>['0 0', '0 20', '10 20 30 10 30 0'],
      <String>['0 0', '0 10 10 20 30 20', '30 0'],
    ]);
    setClose('on');

    final THBezierCurveLineSegment straightFirst =
        segments(0).last as THBezierCurveLineSegment;
    final THBezierCurveLineSegment straightLast =
        segments(1).last as THBezierCurveLineSegment;

    expectOffset(
      straightFirst.controlPoint1.coordinates,
      const Offset(30, -10),
    );
    expectOffset(straightFirst.controlPoint2.coordinates, const Offset(10, 0));
    expectOffset(straightLast.controlPoint1.coordinates, const Offset(20, 0));
    expectOffset(straightLast.controlPoint2.coordinates, const Offset(0, -10));
  });

  test('control points on the line extremities are skipped', () async {
    await loadLines(<List<String>>[
      <String>['0 0', '0 0 0 20 20 20', '30 20 30 0 30 0'],
    ]);
    setClose('on');

    final THBezierCurveLineSegment curve =
        segments().last as THBezierCurveLineSegment;

    expectOffset(curve.controlPoint1.coordinates, const Offset(30, -10));
    expectOffset(curve.controlPoint2.coordinates, const Offset(0, -10));
  });

  test('a line already closed only gets the option', () async {
    await loadLines(<List<String>>[
      <String>['0 0', '30 0', '30 30', '0.0 0.0'],
    ]);
    setClose('on');

    expect(segments(), hasLength(4));
    expect(
      controller.th2File.getLines().first.hasOption(THCommandOptionType.close),
      isTrue,
    );
  });

  /// Mapiah drops these lines when loading a file, so they are built here.
  test('lines with less than two line points have no closing segment', () {
    final THStraightLineSegment lineStart = THStraightLineSegment(
      parentMPID: 1,
      endPoint: THPositionPart(coordinates: Offset.zero),
    );

    for (final List<THLineSegment> lineSegments in <List<THLineSegment>>[
      <THLineSegment>[],
      <THLineSegment>[lineStart],
    ]) {
      expect(
        MPElementEditAux.createClosingLineSegment(
          lineMPID: 1,
          lineSegments: lineSegments,
        ),
        isNull,
      );
    }
  });

  test('off, auto and unset add no line segment', () async {
    await loadLines(<List<String>>[
      <String>['0 0', '30 0', '30 30'],
    ]);

    for (final String choice in <String>['off', 'auto', mpUnsetOptionID]) {
      setClose(choice);
      expect(segments(), hasLength(3), reason: choice);
    }
  });

  test('undo and redo cover the option and the segments together', () async {
    await loadLines(<List<String>>[
      <String>['0 0', '30 0', '30 30'],
      <String>['0 0', '0 10 10 20 20 20', '30 20 30 10 30 0'],
    ]);

    final String before = written();

    setClose('on');

    final String after = written();

    expect(segments(0), hasLength(4));
    expect(segments(1), hasLength(4));

    controller.undo();
    expect(written(), before);
    expect(controller.hasUndo, isFalse);

    controller.redo();
    expect(written(), after);
  });

  group('toggleSelectedLinesCloseOption', () {
    const List<String> open = <String>['0 0', '30 0', '30 30'];
    const List<String> closed = <String>['0 0', '30 0', '30 30', '0 0'];

    void toggle() =>
        controller.elementEditController.toggleSelectedLinesCloseOption();

    test(
      'turns it on, closing the line, and then off, in undo steps',
      () async {
        await loadLines(<List<String>>[open]);

        final String before = written();

        toggle();
        expect(written(), contains('line wall -close on\n'));
        expect(segments(), hasLength(4));

        final String on = written();

        toggle();
        expect(written(), contains('line wall -close off\n'));
        expect(segments(), hasLength(4));

        controller.undo();
        expect(written(), on);
        controller.undo();
        expect(written(), before);
        expect(controller.hasUndo, isFalse);
      },
    );

    test('auto becomes on', () async {
      await loadLines(<List<String>>[open]);
      setClose('auto');
      toggle();
      expect(written(), contains('line wall -close on\n'));
      expect(segments(), hasLength(4));
    });

    test('a line already closed gets only the option', () async {
      await loadLines(<List<String>>[closed]);
      toggle();
      expect(written(), contains('line wall -close on\n'));
      expect(segments(), hasLength(4));
    });

    test('several lines get the same value, in one undo step', () async {
      await loadLines(<List<String>>[open, open]);

      final List<THLine> lines = controller.th2File.getLines().toList();

      controller.selectionController.setSelectedElements(<THLine>[lines.first]);
      toggle();
      controller.selectionController.setSelectedElements(
        controller.th2File.getLines().toList(),
      );

      final String mixed = written();

      toggle();
      expect('-close on'.allMatches(written()), hasLength(2));
      expect(segments(0), hasLength(4));
      expect(segments(1), hasLength(4));

      controller.undo();
      expect(written(), mixed);
      controller.redo();

      /// An undo or a redo clears the selection.
      controller.selectionController.setSelectedElements(
        controller.th2File.getLines().toList(),
      );
      toggle();
      expect('-close off'.allMatches(written()), hasLength(2));
    });

    test(
      'while editing the line, its new line point can be selected',
      () async {
        await loadLines(<List<String>>[open]);
        controller.stateController.setState(
          MPTH2FileEditStateType.editSingleLine,
        );
        controller.selectionController.updateSelectableEndAndControlPoints();
        toggle();

        expect(segments(), hasLength(4));
        expect(
          controller.selectionController.selectableEndControlPoints.any(
            (MPSelectableEndControlPoint point) =>
                point.element.mpID == segments().last.mpID,
          ),
          isTrue,
        );
      },
    );
  });

  group('new lines with -close on in the default options', () {
    const List<Offset> openShape = <Offset>[
      Offset(0, 0),
      Offset(100, 0),
      Offset(100, 100),
    ];

    setUp(() {
      mpLocator.mpGeneralController.reset();
      controller = mpLocator.mpGeneralController
          .getTH2FileEditControllerForNewFile(
            scrapTHID: 's1',
            scrapOptions: const [],
            encoding: 'utf-8',
          );
      controller.setCanvasScale(1);
      controller.defaultOptionsController.clearAll();
      controller.defaultOptionsController.setDefault(
        THElementType.line,
        THCloseCommandOption(
          parentMPID: -1,
          choice: THOptionChoicesOnOffAutoType.on,
        ),
      );
    });

    tearDown(() {
      controller.defaultOptionsController.clearAll();
    });

    void clickPoints(List<Offset> points) {
      controller.stateController.setState(MPTH2FileEditStateType.addLine);

      for (final Offset point in points) {
        controller.areaLineCreationController.addNewLineLineSegment(point);
      }
    }

    void drawFreehand(List<Offset> points) {
      controller.freehandLineCreationController.startStroke(points.first);
      points
          .sublist(1, points.length - 1)
          .forEach(
            controller.freehandLineCreationController.appendStrokeSample,
          );
      controller.freehandLineCreationController.finishStroke(points.last);
    }

    void expectClosed() {
      expect(
        segments().last.endPoint.coordinates,
        segments().first.endPoint.coordinates,
      );
    }

    test('the line is closed when its creation is finished', () {
      clickPoints(openShape);
      expect(segments(), hasLength(3));

      controller.areaLineCreationController.finalizeNewLineCreation();
      expect(segments(), hasLength(4));
      expectClosed();

      controller.undo();
      expect(segments(), hasLength(3));

      controller.redo();
      expect(segments(), hasLength(4));
    });

    test('the line is closed when the user changes to another tool', () {
      clickPoints(openShape);
      controller.stateController.setState(
        MPTH2FileEditStateType.selectEmptySelection,
      );

      expect(segments(), hasLength(4));
      expectClosed();
    });

    test('a line whose extremities coincide gets no line segment', () {
      clickPoints(<Offset>[...openShape, openShape.first]);
      controller.areaLineCreationController.finalizeNewLineCreation();

      expect(segments(), hasLength(4));
    });

    test('an undo while drawing only removes the last line point', () {
      clickPoints(openShape);

      final int undoCount = controller.undoCount;

      controller.undo();
      expect(segments(), hasLength(2));
      expect(controller.undoCount, undoCount - 1);

      controller.redo();
      expect(segments(), hasLength(3));
      expect(controller.undoCount, undoCount);
    });

    test('without the default option, the line stays open', () {
      controller.defaultOptionsController.clearAll();
      clickPoints(openShape);
      controller.areaLineCreationController.finalizeNewLineCreation();

      expect(segments(), hasLength(3));
    });

    test('a freehand line is closed, in one undo step', () {
      drawFreehand(openShape);

      expect(segments(), hasLength(4));
      expectClosed();

      controller.undo();
      expect(controller.th2File.getLines(), isEmpty);
    });

    test('a freehand line without the default option stays open', () {
      controller.defaultOptionsController.clearAll();
      drawFreehand(openShape);

      expect(segments(), hasLength(3));
    });
  });
}
