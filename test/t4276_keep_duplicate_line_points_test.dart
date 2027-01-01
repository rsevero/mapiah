// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:collection';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/th2_text_line_map.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/mp_th2_edit_visualization_method.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/elements/types/th_line_type.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/painters/th_line_painter.dart';
import 'package:mapiah/src/widgets/mixins/mp_line_painting_mixin.dart';
import 'package:material_ui/material_ui.dart';

import 'th2_text_apply_test_aux.dart';
import 'th2_text_line_map_test_aux.dart';
import 'th_test_aux.dart';

class _LinePainters with MPLinePaintingMixin {}

String _fileOf(String points, {String type = 'wall'}) =>
    'encoding utf-8\n'
    'scrap s1\n'
    '  line $type\n'
    '$points'
    '  endline\n'
    'endscrap\n';

/// Name, points of the line, and how many of them the drawing has.
const List<(String, String, int)> _cases = <(String, String, int)>[
  ('one', '    0 0\n    9  9\n    9 9   # same\n    20 0\n', 3),
  ('first and last', '    0 0\n    0 0\n    9 9\n    9 9\n', 2),
  ('three times', '    0 0\n    9 9\n   9 9\n  9 9\n    20 0\n', 3),
  ('curves', '    0 0\n    1 1 2 2 9 9\n     1 1 2 2 9 9\n    20 0\n', 3),
  (
    'before a point with options',
    '    0 0\n    9 9\n   9 9\n  9 9\n      smooth off\n    20 0\n',
    3,
  ),
  ('after a comment', '    0 0\n    9 9\n    # c\n    20 0\n    20 0\n', 3),

  /// Both points stay in the drawing.
  (
    'after a point with options',
    '    0 0\n    9 9\n      smooth off\n    9 9\n    20 0\n',
    4,
  ),
  (
    'a comment between them',
    '    0 0\n    9 9\n    # here\n    9 9\n   9 9\n    20 0\n',
    5,
  ),
  ('a blank line between them', '    0 0\n    9 9\n\n    9 9\n', 3),
  (
    'both with options',
    '    0 0\n    9 9\n      smooth off\n    9 9\n      smooth off\n',
    3,
  ),
];

/// A repeated line point stays in the file next to the point it repeats, and
/// follows it when it is changed.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator mpLocator = MPLocator();

  setUp(() async {
    mpLocator.appLocalizations = AppLocalizationsEn();
    await mpLocator.mpSettingsController.initialized;
    mpLocator.mpGeneralController.reset();
    mpLocator.mpSettingsController.setBool(
      MPSettingID.TH2Edit_KeepJunkLines,
      true,
    );
  });

  tearDown(() {
    mpLocator.mpSettingsController.resetBool(MPSettingID.TH2Edit_KeepJunkLines);
    mpLocator.mpGeneralController.reset();
  });

  String saved(TH2FileEditController controller) =>
      TH2TextLineMapTestAux.asSaved(controller.th2File);

  List<THLineSegment> pointsOf(TH2FileEditController controller) =>
      controller.th2File.getLines().single.getLineSegments(controller.th2File);

  for (final (String name, String points, int pointCount) in _cases) {
    for (final String ending in <String>['\n', '\r\n']) {
      final String endingName = (ending == '\n') ? 'LF' : 'CRLF';

      test('$name, $endingName: written back as they were', () async {
        final String contents = _fileOf(points).replaceAll('\n', ending);
        final TH2TextParsed parsed = await TH2TextLineMapTestAux.parseText(
          contents,
        );
        final THLine line = parsed.file.getLines().single;

        expect(parsed.isSuccessful, isTrue, reason: parsed.errors.join('\n'));
        expect(line.getLineSegmentMPIDs(parsed.file), hasLength(pointCount));
        expect(TH2TextLineMapTestAux.asSaved(parsed.file), contents);

        final TH2TextLineMap parserMap = parsed.parserMap;
        final (_, TH2TextLineMap writerMap) =
            TH2TextLineMapTestAux.asSavedWithLineMap(parsed.file);

        expect(parserMap.removedLines, isEmpty);
        expect(
          <int?>[
            for (int i = 0; i < parserMap.lineCount; i++)
              parserMap.ownerOfLine(i),
          ],
          <int?>[
            for (int i = 0; i < writerMap.lineCount; i++)
              writerMap.ownerOfLine(i),
          ],
        );
      });
    }
  }

  test('two equal points alone are kept as text', () async {
    final String contents = _fileOf('    9 9\n    # c\n    9 9\n');
    final TH2TextParsed parsed = await TH2TextLineMapTestAux.parseText(
      contents,
    );

    expect(parsed.file.getLines(), isEmpty);
    expect(TH2TextLineMapTestAux.asSaved(parsed.file), contents);
  });

  test('moving the point takes its duplicate away, and undo gives it '
      'back', () async {
    final String contents = _fileOf('    0 0\n    9 9\n   9 9\n    20 0\n');
    final TH2FileEditController controller = await TH2TextApplyTestAux.load(
      contents,
    );
    final THLineSegment moved = pointsOf(controller)[1];

    controller.execute(
      MPCommandFactory.moveLineSegmentsFromDeltaOnCanvas(
        fromElementsMap: LinkedHashMap<int, THLineSegment>.of(
          <int, THLineSegment>{moved.mpID: moved},
        ),
        deltaOnCanvas: const Offset(1, 0),
        decimalPositions: 0,
      ),
    );
    expect(saved(controller), _fileOf('    0 0\n    10 9\n    20 0\n'));

    controller.undo();
    expect(saved(controller), contents);
  });

  test('deleting the point deletes its duplicate, and undo gives it '
      'back', () async {
    final String contents = _fileOf('    0 0\n    9 9\n   9 9\n    20 0\n');
    final TH2FileEditController controller = await TH2TextApplyTestAux.load(
      contents,
    );

    controller.execute(
      MPCommandFactory.removeLineSegmentFromExisting(
        toRemoveLineSegmentMPID: pointsOf(controller)[1].mpID,
        th2File: controller.th2File,
      ),
    );
    expect(saved(controller), _fileOf('    0 0\n    20 0\n'));

    controller.undo();
    expect(saved(controller), contents);
  });

  group('a line drawn with both points', () {
    void paintAll(TH2FileEditController controller) {
      controller.updateScreenSize(const Size(800, 600));
      controller.setCanvasScale(1.0);

      final List<THLinePainter> painters = <THLinePainter>[
        for (final bool isSelected in <bool>[false, true])
          ..._LinePainters().getLinePainters(
            line: controller.th2File.getLines().single,
            isLineSelected: isSelected,
            showLineDirectionTicks: true,
            isFromActiveScrap: true,
            th2FileEditController: controller,
          ),
      ];

      for (final THLinePainter painter in painters) {
        final ui.PictureRecorder recorder = ui.PictureRecorder();

        painter.paint(Canvas(recorder), const Size(800, 600));
        recorder.endRecording().dispose();
      }
    }

    tearDown(
      () => mpLocator.mpSettingsController.resetEnum(
        MPSettingID.TH2Edit_VisualizationMethod,
      ),
    );

    for (final (String name, String points) in <(String, String)>[
      ('at the start', '0 0\n# c\n0 0\n9 9\n20 0\n'),
      ('in the middle', '0 0\n9 9\n# c\n9 9\n20 0\n'),
      ('at the end', '0 0\n9 9\n20 0\n# c\n20 0\n'),
      ('of a curve', '0 0\n9 9 9 9 9 9\n# c\n9 9 9 9 9 9\n20 0\n'),
      ('alone', '9 9\nsmooth off\n9 9\nsmooth off\n'),
      (
        'many times at the start',
        '${'0 0\nsmooth off\n' * 6}9 9\n20 0\n30 0\n40 0\n50 0\n60 0\n',
      ),
    ]) {
      test('$name, of any type and symbol set', () async {
        for (final THLineType type in THLineType.values) {
          final TH2FileEditController controller =
              await TH2TextApplyTestAux.load(
                _fileOf(points, type: type.toFileString()),
                filename: '/tmp/t4276_${name}_${type.name}.th2',
              );

          for (final MPTH2EditVisualizationMethod method
              in MPTH2EditVisualizationMethod.values) {
            mpLocator.mpSettingsController.setEnum(
              MPSettingID.TH2Edit_VisualizationMethod,
              method,
            );
            expect(
              () => paintAll(controller),
              returnsNormally,
              reason: '$type, $method',
            );
          }
        }
      });
    }
  });
}
