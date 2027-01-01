// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_project_tree_ui_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'mp_shortcut_test_aux.dart';
import 'th2_file_tabs_page_test_aux.dart';
import 'th_test_aux.dart';

class _FakePathProviderPlatform extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    return '/tmp';
  }
}

/// The main modifier is Command on macOS and Ctrl on Linux and Windows. The
/// other of the two is left to the system.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  Future<TH2FileEditController> openFile(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: THTestAux.testPath('2025-10-07-002-point.th2'),
        );

    await tester.runAsync(controller.load);
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();

    return controller;
  }

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });

  tearDown(() {
    MPInteractionAux.debugPressedKeysOverride = null;
    mpLocator.mpGeneralController.mainWindow.showTree();
  });

  testWidgets('only the main modifier, alone, counts as it', (
    WidgetTester tester,
  ) async {
    final LogicalKeyboardKey main = MPShortcutTestAux.mainModifier;
    final LogicalKeyboardKey other = MPShortcutTestAux.otherModifier;

    for (final (Set<LogicalKeyboardKey> keys, bool isMain, bool isEither)
        in <(Set<LogicalKeyboardKey>, bool, bool)>[
          (<LogicalKeyboardKey>{}, false, false),
          (<LogicalKeyboardKey>{main}, true, true),
          (<LogicalKeyboardKey>{other}, false, true),
          (<LogicalKeyboardKey>{main, other}, false, true),
        ]) {
      MPInteractionAux.debugPressedKeysOverride = keys;
      expect(MPInteractionAux.isMainModifierPressed(), isMain);
      expect(MPInteractionAux.isCtrlOrMetaPressed(), isEither);
    }
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('the other modifier runs nothing, not even a plain letter', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester);

    await tester.sendKeyDownEvent(MPShortcutTestAux.otherModifier);
    for (final LogicalKeyboardKey key in <LogicalKeyboardKey>[
      LogicalKeyboardKey.keyA,
      LogicalKeyboardKey.keyI,
      LogicalKeyboardKey.keyL,
      LogicalKeyboardKey.keyP,
    ]) {
      expect(await tester.sendKeyDownEvent(key), isFalse, reason: '$key');
      await tester.sendKeyUpEvent(key);
    }
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyUpEvent(MPShortcutTestAux.otherModifier);
    await tester.pumpAndSettle();

    expect(
      controller.stateController.state.type,
      MPTH2FileEditStateType.selectEmptySelection,
    );
    expect(
      mpLocator.mpGeneralController.mainWindow.sidebarMode,
      THProjectSidebarMode.tree,
    );
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('the wheel pans vertically with the main modifier only', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester);

    void scroll() {
      controller.stateController.onTertiaryButtonScroll(
        const PointerScrollEvent(
          position: Offset(400, 300),
          scrollDelta: Offset(0, 20),
        ),
      );
    }

    final double initialScale = controller.canvasScale;
    final Offset initialTranslation = controller.canvasTranslation;

    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{
      MPShortcutTestAux.mainModifier,
    };
    scroll();
    expect(controller.canvasScale, initialScale);
    expect(controller.canvasTranslation, isNot(initialTranslation));

    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{
      MPShortcutTestAux.otherModifier,
    };
    scroll();
    expect(controller.canvasScale, isNot(initialScale));
    MPInteractionAux.debugPressedKeysOverride = null;
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.desktop());
}
