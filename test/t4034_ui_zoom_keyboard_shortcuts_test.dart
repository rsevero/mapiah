// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  Future<TH2FileEditController> openFile(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final String testFilename = THTestAux.testPath('2025-10-07-002-point.th2');
    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(filename: testFilename);

    await tester.runAsync(() async {
      await controller.load();
    });

    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();

    controller.zoomOneToOne();
    await tester.pump();

    return controller;
  }

  Future<void> pressKey(
    WidgetTester tester,
    LogicalKeyboardKey key, {
    LogicalKeyboardKey? modifier,
    String? character,
  }) async {
    if (modifier != null) {
      await tester.sendKeyDownEvent(modifier);
    }
    await tester.sendKeyDownEvent(key, character: character);
    await tester.pump();
    await tester.sendKeyUpEvent(key);
    if (modifier != null) {
      await tester.sendKeyUpEvent(modifier);
    }
    await tester.pump();
  }

  group('UI: zoom keyboard shortcuts', () {
    setUp(() {
      mpLocator.appLocalizations = AppLocalizationsEn();
      mpLocator.mpGeneralController.reset();
    });

    final Map<String, (LogicalKeyboardKey, LogicalKeyboardKey?, String)>
    zoomInKeys = {
      '=': (LogicalKeyboardKey.equal, null, '='),
      '+ (Shift+=)': (
        LogicalKeyboardKey.equal,
        LogicalKeyboardKey.shiftLeft,
        '+',
      ),
    };

    for (final MapEntry<
          String,
          (LogicalKeyboardKey, LogicalKeyboardKey?, String)
        >
        entry
        in zoomInKeys.entries) {
      testWidgets('${entry.key} zooms in', (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final double initialScale = controller.canvasScale;

        await pressKey(
          tester,
          entry.value.$1,
          modifier: entry.value.$2,
          character: entry.value.$3,
        );

        expect(controller.canvasScale, greaterThan(initialScale));
      });
    }

    final Map<String, (LogicalKeyboardKey, LogicalKeyboardKey?, String)>
    zoomOutKeys = {
      '-': (LogicalKeyboardKey.minus, null, '-'),
      '_ (Shift+-)': (
        LogicalKeyboardKey.minus,
        LogicalKeyboardKey.shiftLeft,
        '_',
      ),
    };

    for (final MapEntry<
          String,
          (LogicalKeyboardKey, LogicalKeyboardKey?, String)
        >
        entry
        in zoomOutKeys.entries) {
      testWidgets('${entry.key} zooms out', (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);
        final double initialScale = controller.canvasScale;

        await pressKey(
          tester,
          entry.value.$1,
          modifier: entry.value.$2,
          character: entry.value.$3,
        );

        expect(controller.canvasScale, lessThan(initialScale));
      });
    }

    /// Null is the one that isn't the main modifier, which depends on the
    /// platform, known only once a test runs.
    final Map<String, LogicalKeyboardKey?> blockingModifiers = {
      'Alt': LogicalKeyboardKey.altLeft,
      'Right Alt': LogicalKeyboardKey.altRight,
      'The other modifier': null,
    };

    final Map<String, (LogicalKeyboardKey, String)> zoomKeys = {
      '=': (LogicalKeyboardKey.equal, '='),
      '+': (LogicalKeyboardKey.equal, '+'),
      '-': (LogicalKeyboardKey.minus, '-'),
      '_': (LogicalKeyboardKey.minus, '_'),
    };

    for (final MapEntry<String, LogicalKeyboardKey?> modifierEntry
        in blockingModifiers.entries) {
      for (final MapEntry<String, (LogicalKeyboardKey, String)> keyEntry
          in zoomKeys.entries) {
        testWidgets('${modifierEntry.key}+${keyEntry.key} does not zoom', (
          WidgetTester tester,
        ) async {
          final TH2FileEditController controller = await openFile(tester);
          final double initialScale = controller.canvasScale;

          await pressKey(
            tester,
            keyEntry.value.$1,
            modifier: modifierEntry.value ?? MPShortcutTestAux.otherModifier,
            character: keyEntry.value.$2,
          );

          expect(controller.canvasScale, initialScale);
        });
      }
    }

    testWidgets('the main modifier zooms with +, =, - and 0', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);
      final double initialScale = controller.canvasScale;

      for (final (LogicalKeyboardKey key, String? character, Matcher scale)
          in <(LogicalKeyboardKey, String?, Matcher)>[
            /// Some systems tell the character with Ctrl held, others don't.
            (LogicalKeyboardKey.equal, null, greaterThan(initialScale)),
            (LogicalKeyboardKey.equal, '+', greaterThan(initialScale)),
            (LogicalKeyboardKey.numpadAdd, null, greaterThan(initialScale)),
            (LogicalKeyboardKey.minus, null, lessThan(initialScale)),
            (LogicalKeyboardKey.minus, '-', lessThan(initialScale)),
          ]) {
        await pressKey(
          tester,
          key,
          modifier: MPShortcutTestAux.mainModifier,
          character: character,
        );
        expect(controller.canvasScale, scale, reason: '$key $character');

        await pressKey(
          tester,
          LogicalKeyboardKey.digit0,
          modifier: MPShortcutTestAux.mainModifier,
        );
        expect(controller.canvasScale, initialScale);
      }
    }, variant: TargetPlatformVariant.desktop());

    testWidgets('a single = press zooms in only one step', (
      WidgetTester tester,
    ) async {
      final TH2FileEditController controller = await openFile(tester);

      controller.zoomIn();
      final double oneStepScale = controller.canvasScale;

      controller.zoomOneToOne();
      await tester.pump();

      await pressKey(tester, LogicalKeyboardKey.equal, character: '=');

      expect(controller.canvasScale, oneStepScale);
    });
  });
}
