// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/auxiliary/th2_file_contents_patch_aux.dart';
import 'package:mapiah/src/auxiliary/th2_packed_contents.dart';
import 'package:mapiah/src/commands/factories/mp_command_factory.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';
import 'package:mapiah/src/elements/th2_file.dart';

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const int _pointCount = 200;

final String _text = <String>[
  'encoding utf-8\n',
  '##XTHERION## xth_me_image_insert {0 1 1.0} {0 {}} "a.png" 0 {}\n',
  'scrap s1\n',
  for (int i = 0; i < _pointCount; i++) '  point $i 1 station -id p$i\n',
  '  line wall -id l1\n',
  '    0 0\n',
  '    10 0\n',
  '  endline\n',
  'endscrap\n',
].join();

/// A text edit of a drawing keeps only the elements it changed (step A5a of
/// `docs/plans/2026-12-26-drawing-undo-history.md`).
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();

  setUp(TH2TextModeTestAux.setUp);

  tearDown(() {
    locator.thProjectController.closeProject();
    locator.mpGeneralController.reset();
  });

  Map<dynamic, dynamic> elementsOf(Map<String, dynamic> contents) =>
      contents['elementByMPID'] as Map<dynamic, dynamic>;

  /// Changes the drawing through its text, one step per edit, and returns the
  /// text it ends as.
  Future<String> editText(
    TH2FileEditController controller,
    List<(String, String)> edits,
  ) async {
    final TH2TextEditController session = await TH2TextModeTestAux.enter(
      controller,
    );

    for (final (String from, String to) in edits) {
      expect(session.content, contains(from));
      expect(
        session.setContent(
          session.content.replaceFirst(from, to),
          undoMode: MPTextUndoMode.command,
        ),
        isTrue,
      );
    }

    await controller.leaveTextMode();
    expect(controller.editMode, TH2EditMode.canvas);

    return controller.serializeForTextMode().$1;
  }

  test('a patch takes the contents from one end to the other and back, and '
      'changes neither', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final Map<String, dynamic> before = controller.th2File.toMap();

    await editText(controller, <(String, String)>[
      ('point 3 1', 'point 3 9'),
      ('  point 7 1 station -id p7\n', ''),
      ('  line wall', '  point 1 1 label -id new\n  line wall'),
      ('    10 0\n', '    10 0\n    20 0\n'),
    ]);

    final Map<String, dynamic> after = controller.th2File.toMap();
    final TH2FileContentsPatch patch = TH2FileContentsPatchAux.between(
      before,
      after,
    );

    expect(
      TH2FileContentsPatchAux.apply(
        before,
        from: patch.before,
        to: patch.after,
      ),
      after,
    );
    expect(
      TH2FileContentsPatchAux.apply(after, from: patch.after, to: patch.before),
      before,
    );
    expect(before, isNot(after));
  });

  test('packed contents are unpacked as they were', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final Map<String, dynamic> contents = controller.th2File.toMap();
    final Map<String, dynamic> unpacked = TH2PackedContents(contents).unpack();

    expect(unpacked, contents);
    expect(TH2File.fromMap(unpacked).toMap(), contents);
  });

  test('contents that share their equal elements are the same', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final Map<String, dynamic> before = controller.th2File.toMap();

    await editText(controller, <(String, String)>[('point 3 1', 'point 3 9')]);

    final Map<String, dynamic> after = controller.th2File.toMap();
    final Map<String, dynamic> shared =
        TH2FileContentsPatchAux.sharingEqualElements(after, reference: before);
    final int p5 = controller.th2File.mpIDByTHID('p5')!;

    expect(shared, after);
    expect(elementsOf(shared)[p5], same(elementsOf(before)[p5]));
  });

  test('a text edit in the history keeps only what it changed and the '
      'images', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );

    await editText(controller, <(String, String)>[('point 3 1', 'point 3 9')]);

    final Map<String, dynamic> mapUndo =
        controller.undoRedoController.undosForTesting.single.mapUndo;

    /// The point, its scrap and the image.
    for (final String end in const <String>['before', 'after']) {
      expect(
        elementsOf((mapUndo[end] as TH2PackedContents).unpack()).values
            .map((dynamic element) => (element as Map)['elementType']),
        unorderedEquals(<String>[
          'point',
          'scrap',
          'xTherionImageInsertConfig',
        ]),
        reason: end,
      );
    }
  });

  test('undo and redo through text edits, changes on the canvas and split '
      'edits give each drawing back', () async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _text,
    );
    final List<Map<String, dynamic>> drawings = <Map<String, dynamic>>[
      controller.th2File.toMap(),
    ];

    void removePoint(String thID) {
      controller.execute(
        MPCommandFactory.removePointFromExisting(
          existingPointMPID: controller.th2File.mpIDByTHID(thID)!,
          th2File: controller.th2File,
        ),
      );
      drawings.add(controller.th2File.toMap());
    }

    Future<void> wait() async {
      await pumpEventQueue();

      while (controller.isOperationBusy) {
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
    }

    removePoint('p1');
    await editText(controller, <(String, String)>[
      ('point 3 1', 'point 3 9'),
      ('  point 7 1 station -id p7\n', ''),
      ('    10 0\n', '    10 0\n    20 0\n'),
    ]);
    drawings.add(controller.th2File.toMap());
    removePoint('p9');
    await editText(controller, <(String, String)>[
      ('point 5 1', 'point 5 9'),
      ('point 6 1', 'point 6 9'),
    ]);
    drawings.add(controller.th2File.toMap());

    /// The first round goes by the small steps, which splits the edits, and
    /// the next ones find the drawings of the middle too.
    for (int round = 0; round < 3; round++) {
      final List<Map<String, dynamic>> undone = <Map<String, dynamic>>[
        controller.th2File.toMap(),
      ];

      while (controller.hasUndo) {
        controller.requestUndo();
        await wait();
        undone.add(controller.th2File.toMap());
      }

      expect(undone, hasLength(8), reason: 'round $round');
      expect(undone, containsAllInOrder(drawings.reversed));

      for (final Map<String, dynamic> drawing in undone.reversed.skip(1)) {
        controller.requestRedo();
        await wait();
        expect(controller.th2File.toMap(), drawing, reason: 'round $round');
      }

      expect(controller.hasRedo, isFalse);
    }
  });
}
