// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_pan_mouse_button.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

const String _file =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 2 station\n'
    'endscrap\n';

const Offset _delta = Offset(10, 20);

PointerMoveEvent _move(int buttons) {
  return PointerMoveEvent(
    kind: PointerDeviceKind.mouse,
    buttons: buttons,
    position: const Offset(100, 100),
    delta: _delta,
  );
}

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    addTearDown(
      () => locator.mpSettingsController.resetEnum(
        MPSettingID.TH2Edit_PanMouseButton,
      ),
    );
  });

  Future<TH2FileEditController> open() async {
    final TH2FileEditController controller = await TH2TextModeTestAux.open(
      _file,
    );

    controller.setCanvasScale(1);

    return controller;
  }

  group('the mouse button that pans the drawing', () {
    test('is the right button by default', () {
      expect(
        locator.mpSettingsController.getEnumWithDefault(
          MPSettingID.TH2Edit_PanMouseButton,
        ),
        MPPanMouseButton.right,
      );
    });

    test(
      'by default, the right button pans and the middle one does not',
      () async {
        final TH2FileEditController controller = await open();
        final Offset start = controller.canvasTranslation;

        controller.stateController.onTertiaryButtonDragUpdate(
          _move(kTertiaryButton),
        );

        expect(controller.canvasTranslation, start);

        controller.stateController.onSecondaryButtonDragUpdate(
          _move(kSecondaryButton),
        );

        expect(controller.canvasTranslation, start + _delta);
      },
    );

    test(
      'set to middle, the middle button pans and the right one does not',
      () async {
        locator.mpSettingsController.setEnum(
          MPSettingID.TH2Edit_PanMouseButton,
          MPPanMouseButton.middle,
        );

        final TH2FileEditController controller = await open();
        final Offset start = controller.canvasTranslation;

        controller.stateController.onSecondaryButtonDragUpdate(
          _move(kSecondaryButton),
        );

        expect(controller.canvasTranslation, start);

        controller.stateController.onTertiaryButtonDragUpdate(
          _move(kTertiaryButton),
        );

        expect(controller.canvasTranslation, start + _delta);
      },
    );
  });
}
