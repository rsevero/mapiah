// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/types/mp_setting_type.dart';
import 'package:mapiah/src/controllers/types/th2_edit_mode.dart';

import 'th2_text_mode_test_aux.dart';
import 'th_test_aux.dart';

/// Therion reads `-align TOP` as an unknown value: a warning.
const String _withWarning =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 2 label -text "a" -align TOP\n'
    'endscrap\n';

const String _withoutWarning =
    'encoding utf-8\n'
    'scrap s1\n'
    '  point 1 2 label -text "a" -align top\n'
    'endscrap\n';

void main() {
  if (!THTestAux.ensureTestEnvironment()) {
    throw StateError('The test environment could not be initialized.');
  }

  final MPLocator locator = MPLocator();

  setUp(() async {
    await TH2TextModeTestAux.setUp();
    addTearDown(
      () => locator.mpSettingsController.resetBool(
        MPSettingID.TH2Edit_OpenFilesWithWarningsInTextMode,
      ),
    );
  });

  group('opening a .th2 file with warnings', () {
    test('opens as a drawing by default', () async {
      expect(
        locator.mpSettingsController.getBoolWithDefault(
          MPSettingID.TH2Edit_OpenFilesWithWarningsInTextMode,
        ),
        isFalse,
      );

      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _withWarning,
      );

      await controller.enterTextModeIfOpenedWithWarnings();

      expect(controller.editMode, TH2EditMode.canvas);
    });

    test('opens in text mode when the setting is on', () async {
      locator.mpSettingsController.setBool(
        MPSettingID.TH2Edit_OpenFilesWithWarningsInTextMode,
        true,
      );

      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _withWarning,
      );

      await controller.enterTextModeIfOpenedWithWarnings();

      expect(controller.editMode, TH2EditMode.text);
    });

    test('a file without warnings opens as a drawing', () async {
      locator.mpSettingsController.setBool(
        MPSettingID.TH2Edit_OpenFilesWithWarningsInTextMode,
        true,
      );

      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _withoutWarning,
      );

      await controller.enterTextModeIfOpenedWithWarnings();

      expect(controller.editMode, TH2EditMode.canvas);
    });

    test('goes to text mode only once per load', () async {
      locator.mpSettingsController.setBool(
        MPSettingID.TH2Edit_OpenFilesWithWarningsInTextMode,
        true,
      );

      final TH2FileEditController controller = await TH2TextModeTestAux.open(
        _withWarning,
      );

      await controller.enterTextModeIfOpenedWithWarnings();
      expect(controller.editMode, TH2EditMode.text);

      await controller.leaveTextMode();
      expect(controller.editMode, TH2EditMode.canvas);

      await controller.enterTextModeIfOpenedWithWarnings();
      expect(controller.editMode, TH2EditMode.canvas);
    });
  });
}
