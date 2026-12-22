// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_text_undo_history.dart';
import 'package:mapiah/src/controllers/th2_text_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';

import 'auxiliary/th2_text_edit_fake_owner.dart';
import 'th_test_aux.dart';

/// Step 4 of `docs/plans/2026-12-16-text-file-undo-history.md`: the text
/// history of a `.th2` text mode session.
void main() {
  THTestAux.ensureTestEnvironment();

  final MPLocator locator = MPLocator();
  final List<TH2TextEditController> controllers = <TH2TextEditController>[];

  setUp(() async {
    locator.appLocalizations = AppLocalizationsEn();
    await locator.mpSettingsController.initialized;
  });

  tearDown(() {
    for (final TH2TextEditController controller in controllers) {
      controller.dispose();
    }
    controllers.clear();
  });

  TH2TextEditController session(String content) {
    final TH2TextEditController controller = th2TextEditControllerWithSession(
      TH2TextEditFakeOwner(),
      content,
    );

    controllers.add(controller);

    return controller;
  }

  test('a command is a step apart from typing, undone and redone with its '
      'selection', () {
    final TH2TextEditController controller = session('scrap s\n');

    controller.setContent('scrap sx\n', cursorOffset: 8);
    controller.setContent(
      'scrap sx\nendscrap\n',
      cursorOffset: 18,
      undoMode: MPTextUndoMode.command,
      selectionBefore: (start: 8, end: 8),
    );

    final MPTextUndoResult undone = controller.undo()!;

    expect(controller.content, 'scrap sx\n');
    expect(undone.selection, (start: 8, end: 8));
    expect(controller.canRedo, isTrue);

    controller.undo();

    expect(controller.content, 'scrap s\n');
    expect(controller.canUndo, isFalse);
    expect(controller.hasTextEdits, isTrue);

    controller.redo();

    expect(controller.content, 'scrap sx\n');
  });

  test('each session starts with an empty history', () {
    final TH2TextEditController controller = session('scrap s\n');

    controller.setContent('scrap sx\n', cursorOffset: 8);

    expect(controller.canUndo, isTrue);

    controller.installBaseline(
      TH2TextEditBaseline(
        content: 'scrap sx\n',
        lineMap: th2EmptyTextLineMap(),
      ),
    );

    expect(controller.canUndo, isFalse);
    expect(controller.undo(), isNull);

    controller.setContent('scrap sxy\n', cursorOffset: 9);
    controller.endSession();

    expect(controller.canUndo, isFalse);
  });
}
