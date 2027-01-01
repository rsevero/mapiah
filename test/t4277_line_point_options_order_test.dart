// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/commands/mp_command.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/elements/command_options/th_command_option.dart';
import 'package:mapiah/src/elements/th2_file.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/mp_file_read_write/th2_file_writer.dart';
import 'package:mapiah/src/selectable/mp_selectable.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _smoothAltitude = '      smooth off\n      altitude 1520\n';

/// A line whose points have options that aren't in alphabetical order, each
/// written in its own way.
const String _text =
    'encoding utf-8\n'
    'scrap s1\n'
    '  line wall -id w1\n'
    '    0 0\n'
    '    10 0\n'
    '$_smoothAltitude'
    '    20 0\n'
    '      orientation  45\n'
    '\tl-size 30\n'
    '    30 0\n'
    '      orientation 90\n'
    '      smooth off\n'
    '      l-size 40\n'
    '    40 0\n'
    '  endline\n'
    'endscrap\n';

void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();

  setUp(TH2TextModeTestAux.setUp);

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  List<int> savedBytes(TH2File th2File) => TH2FileWriter().toBytes(
    th2File,
    includeEmptyLines: true,
    useOriginalRepresentation: true,
  );

  String saved(TH2FileEditController controller) =>
      utf8.decode(savedBytes(controller.th2File));

  THLine firstLine(TH2FileEditController controller) =>
      controller.th2File.getLines().first;

  THLineSegment linePoint(TH2FileEditController controller, int index) =>
      firstLine(controller).getLineSegments(controller.th2File)[index];

  group('reading and writing', () {
    for (final String lineEnding in <String>['\n', '\r\n']) {
      final String name = (lineEnding == '\n') ? 'LF' : 'CRLF';
      final String text = _text.replaceAll('\n', lineEnding);

      test('keep the bytes of the file, $name', () async {
        final TH2FileEditController controller = await TH2TextModeTestAux.open(
          text,
        );

        expect(savedBytes(controller.th2File), utf8.encode(text));
      });

      test('keep the bytes through maps and JSON, $name', () async {
        final TH2FileEditController controller = await TH2TextModeTestAux.open(
          text,
        );
        final TH2File copy = TH2File.fromMap(controller.th2File.toMap());

        expect(savedBytes(copy), utf8.encode(text));

        final THLineSegment segment = linePoint(controller, 3);
        final THLineSegment segmentCopy = THLineSegment.fromMap(
          jsonDecode(jsonEncode(segment.toMap())) as Map<String, dynamic>,
        );

        expect(segmentCopy.optionsMap.keys, <THCommandOptionType>[
          THCommandOptionType.orientation,
          THCommandOptionType.smooth,
          THCommandOptionType.lSize,
        ]);
      });
    }

    test('keep the order without the original representation', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _text,
      );

      expect(
        TH2FileWriter().serialize(controller.th2File),
        _text
            .replaceFirst('utf-8', 'UTF-8')
            .replaceFirst('orientation  45', 'orientation 45')
            .replaceFirst('\tl-size', '      l-size'),
      );
    });
  });

  group('editing', () {
    test('a changed option stays in its place', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _text,
      );

      controller.execute(
        MPSetOptionToElementCommand(
          toOption: THSmoothCommandOption(
            parentMPID: linePoint(controller, 3).mpID,
            choice: THOptionChoicesOnOffAutoType.on,
          ),
        ),
      );
      expect(
        saved(controller),
        _text.replaceFirst(
          'orientation 90\n      smooth off',
          'orientation 90\n      smooth on',
        ),
      );

      controller.undo();
      expect(saved(controller), _text);
    });

    test('a new option goes after the others', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _text,
      );

      controller.execute(
        MPSetOptionToElementCommand(
          toOption: THAdjustCommandOption(
            parentMPID: linePoint(controller, 1).mpID,
            choice: THOptionChoicesAdjustType.horizontal,
          ),
        ),
      );

      final String changed = _text.replaceFirst(
        _smoothAltitude,
        '$_smoothAltitude      adjust horizontal\n',
      );

      expect(saved(controller), changed);
      controller.undo();
      expect(saved(controller), _text);
      controller.redo();
      expect(saved(controller), changed);
    });

    test('moving the line keeps the order', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _text,
      );
      final THLine line = firstLine(controller);

      controller.execute(
        MPMoveLineCommand.fromDeltaOnCanvas(
          lineMPID: line.mpID,
          deltaOnCanvas: const Offset(0, 5),
          fromLineSegmentsMap: line.getLineSegmentsMap(controller.th2File),
        ),
      );
      expect(saved(controller), _text.replaceAll('0 0\n', '0 5\n'));

      controller.undo();
      expect(saved(controller), _text);
    });

    test('splitting and joining lines keep the order', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _text,
      );
      final TH2File th2File = controller.th2File;
      final THLine line = firstLine(controller);
      final int splitMPID = linePoint(controller, 2).mpID;

      controller.setActiveScrap(th2File.getScraps().first.mpID);
      controller.selectionController.addSelectedElement(line);
      controller.stateController.setState(
        MPTH2FileEditStateType.editSingleLine,
      );
      controller.selectionController.updateSelectableEndAndControlPoints();
      controller.selectionController
          .getMPSelectableEndControlPoints()
          .whereType<MPSelectableEndControlPoint>()
          .where((point) => point.element.mpID == splitMPID)
          .forEach(controller.selectionController.addSelectedEndControlPoint);
      controller.splitMergeController.prepareSplitLineAtSelectedEndPoints();

      expect(th2File.getLines(), hasLength(2));
      expect(
        saved(controller),
        _text
            .replaceFirst('w1', 'w1-1')
            .replaceFirst(
              '\tl-size 30\n',
              '\tl-size 30\n  endline\n  line wall -id w1-2\n    20 0\n',
            ),
      );

      controller.splitMergeController.prepareJoinLinesAtCoincidingExtremities();

      expect(th2File.getLines(), hasLength(1));
      expect(saved(controller), _text.replaceFirst('w1', 'w1-1'));

      controller.undo();
      controller.undo();
      expect(saved(controller), _text);
    });

    test('text mode swaps two options, and undo swaps them back', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _text,
      );
      final String swapped = _text.replaceFirst(
        _smoothAltitude,
        '      altitude 1520\n      smooth off\n',
      );

      await TH2TextModeTestAux.enter(controller);
      TH2TextModeTestAux.edit(controller, swapped);
      await controller.leaveTextMode();

      expect(saved(controller), swapped);
      controller.undo();
      expect(saved(controller), _text);
      controller.redo();
      expect(saved(controller), swapped);
    });
  });

  group('undoing a removal puts the option back in its place', () {
    /// The third line point has `orientation`, `smooth` and `l-size`.
    for (final (THCommandOptionType type, String line)
        in <(THCommandOptionType, String)>[
          (THCommandOptionType.orientation, '      orientation 90\n'),
          (THCommandOptionType.smooth, '      smooth off\n      l-size 40\n'),
          (THCommandOptionType.lSize, '      l-size 40\n'),
        ]) {
      test(type.name, () async {
        final TH2FileEditController controller = await TH2TextModeTestAux.open(
          _text,
        );
        final String removed = _text.replaceFirst(
          line,
          (type == THCommandOptionType.smooth) ? '      l-size 40\n' : '',
        );

        controller.execute(
          MPCommandFactory.removeOptionFromElements(
            optionType: type,
            parentMPIDs: <int>[linePoint(controller, 3).mpID],
            th2File: controller.th2File,
          ),
        );
        expect(saved(controller), removed);

        for (int i = 0; i < 2; i++) {
          controller.undo();
          expect(savedBytes(controller.th2File), utf8.encode(_text));
          controller.redo();
          expect(saved(controller), removed);
        }
      });
    }

    test('several removals', () async {
      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _text,
      );
      final List<String> steps = <String>[saved(controller)];

      for (final THCommandOptionType type in <THCommandOptionType>[
        THCommandOptionType.smooth,
        THCommandOptionType.orientation,
        THCommandOptionType.lSize,
      ]) {
        controller.execute(
          MPCommandFactory.removeOptionFromElements(
            optionType: type,
            parentMPIDs: <int>[linePoint(controller, 3).mpID],
            th2File: controller.th2File,
          ),
        );
        steps.add(saved(controller));
      }

      for (final String step in steps.reversed.skip(1)) {
        controller.undo();
        expect(saved(controller), step);
      }
      expect(savedBytes(controller.th2File), utf8.encode(_text));
    });
  });
}
