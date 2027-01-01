// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_locator.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut.dart';
import 'package:mapiah/src/controllers/th2_file_edit_controller.dart';
import 'package:mapiah/src/controllers/th_text_editor_controller.dart';
import 'package:mapiah/src/elements/th_element.dart';
import 'package:mapiah/src/generated/i18n/app_localizations.dart';
import 'package:mapiah/src/generated/i18n/app_localizations_en.dart';
import 'package:mapiah/src/state_machine/mp_th2_file_edit_state_machine/mp_th2_file_edit_state.dart';
import 'package:mapiah/src/widgets/th_text_editor_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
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

enum _Modifier { main, other, alt, shift }

const Set<_Modifier> _none = <_Modifier>{};
const Set<_Modifier> _main = <_Modifier>{_Modifier.main};
const Set<_Modifier> _other = <_Modifier>{_Modifier.other};
const Set<_Modifier> _alt = <_Modifier>{_Modifier.alt};
const Set<_Modifier> _shift = <_Modifier>{_Modifier.shift};
const Set<_Modifier> _mainAlt = <_Modifier>{_Modifier.main, _Modifier.alt};
const Set<_Modifier> _mainShift = <_Modifier>{_Modifier.main, _Modifier.shift};
const Set<_Modifier> _altShift = <_Modifier>{_Modifier.alt, _Modifier.shift};
bool get _isMacOS => defaultTargetPlatform == TargetPlatform.macOS;

/// The modifiers each key of the drawing area has a use with, in any state.
/// With any others it must do nothing. macOS keeps some keys for itself. A key absent here has no use.
Map<LogicalKeyboardKey, List<Set<_Modifier>>>
get _uses => <LogicalKeyboardKey, List<Set<_Modifier>>>{
  LogicalKeyboardKey.keyA: <Set<_Modifier>>[_none, _main, _mainShift],
  LogicalKeyboardKey.keyB: <Set<_Modifier>>[_none, _main, _shift],
  LogicalKeyboardKey.keyC: <Set<_Modifier>>[_none, _main, _shift],
  LogicalKeyboardKey.keyD: <Set<_Modifier>>[_none, _main],
  LogicalKeyboardKey.keyE: <Set<_Modifier>>[_none],
  LogicalKeyboardKey.keyF: <Set<_Modifier>>[_none],
  LogicalKeyboardKey.keyG: <Set<_Modifier>>[_isMacOS ? _mainAlt : _main],
  LogicalKeyboardKey.keyH: <Set<_Modifier>>[
    _none,
    _isMacOS ? _mainShift : _main,
  ],
  LogicalKeyboardKey.keyI: <Set<_Modifier>>[_none, _main, _alt, _mainShift],
  LogicalKeyboardKey.keyJ: <Set<_Modifier>>[
    _none,
    _isMacOS ? _mainShift : _main,
    _shift,
  ],
  LogicalKeyboardKey.keyK: <Set<_Modifier>>[_none, _alt, _shift, _altShift],
  LogicalKeyboardKey.keyL: <Set<_Modifier>>[_none, _main, _shift],
  LogicalKeyboardKey.keyM: <Set<_Modifier>>[
    _none,
    _isMacOS ? _mainShift : _main,
    _alt,
  ],
  LogicalKeyboardKey.keyN: <Set<_Modifier>>[_none],
  LogicalKeyboardKey.keyO: <Set<_Modifier>>[_none],
  LogicalKeyboardKey.keyP: <Set<_Modifier>>[_none, _main],
  LogicalKeyboardKey.keyQ: <Set<_Modifier>>[],
  LogicalKeyboardKey.keyR: <Set<_Modifier>>[_none],
  LogicalKeyboardKey.keyS: <Set<_Modifier>>[_none, _shift],
  LogicalKeyboardKey.keyT: <Set<_Modifier>>[_none],
  LogicalKeyboardKey.keyU: <Set<_Modifier>>[_shift],
  LogicalKeyboardKey.keyV: <Set<_Modifier>>[_none, _main],
  LogicalKeyboardKey.keyW: <Set<_Modifier>>[],
  LogicalKeyboardKey.keyX: <Set<_Modifier>>[_main, _mainShift],
  LogicalKeyboardKey.keyY: <Set<_Modifier>>[_main],
  LogicalKeyboardKey.keyZ: <Set<_Modifier>>[_none, _main, _mainShift],
  LogicalKeyboardKey.bracketLeft: <Set<_Modifier>>[_main, _mainShift],
  LogicalKeyboardKey.bracketRight: <Set<_Modifier>>[_main, _mainShift],
  LogicalKeyboardKey.pageUp: <Set<_Modifier>>[_none, _shift],
  LogicalKeyboardKey.pageDown: <Set<_Modifier>>[_none, _shift],
  LogicalKeyboardKey.arrowUp: <Set<_Modifier>>[_none, _alt, _shift, _altShift],
  LogicalKeyboardKey.backspace: <Set<_Modifier>>[_none],
  LogicalKeyboardKey.delete: <Set<_Modifier>>[_none],
  LogicalKeyboardKey.enter: <Set<_Modifier>>[_none, if (_isMacOS) _other],
  LogicalKeyboardKey.f6: <Set<_Modifier>>[],
  LogicalKeyboardKey.f10: <Set<_Modifier>>[if (!_isMacOS) _shift],
  LogicalKeyboardKey.contextMenu: <Set<_Modifier>>[if (!_isMacOS) _none],
  LogicalKeyboardKey.escape: <Set<_Modifier>>[_none],

  /// Matched by the typed character, which may need Shift.
  LogicalKeyboardKey.digit0: <Set<_Modifier>>[_main, _mainShift],
  LogicalKeyboardKey.digit1: <Set<_Modifier>>[_none, _shift],
  LogicalKeyboardKey.digit2: <Set<_Modifier>>[_none, _shift],
  LogicalKeyboardKey.digit3: <Set<_Modifier>>[_none, _shift],
  LogicalKeyboardKey.digit4: <Set<_Modifier>>[_none, _shift],
  LogicalKeyboardKey.digit5: <Set<_Modifier>>[_none, _shift],
  LogicalKeyboardKey.equal: <Set<_Modifier>>[_none, _shift, _main, _mainShift],
  LogicalKeyboardKey.minus: <Set<_Modifier>>[_none, _shift, _main, _mainShift],
  LogicalKeyboardKey.slash: <Set<_Modifier>>[_none, _shift],
};

/// Every combination of modifiers.
final List<Set<_Modifier>> _combinations = <Set<_Modifier>>[
  for (int bits = 0; bits < (1 << _Modifier.values.length); bits++)
    <_Modifier>{
      for (final _Modifier modifier in _Modifier.values)
        if ((bits & (1 << modifier.index)) != 0) modifier,
    },
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  PathProviderPlatform.instance = _FakePathProviderPlatform();

  final MPLocator mpLocator = MPLocator();

  setUp(() {
    mpLocator.appLocalizations = AppLocalizationsEn();
    mpLocator.mpGeneralController.reset();
  });

  tearDown(() {
    MPInteractionAux.debugPressedKeysOverride = null;
  });

  void hold(Set<_Modifier> modifiers) {
    MPInteractionAux.debugPressedKeysOverride = <LogicalKeyboardKey>{
      for (final _Modifier modifier in modifiers)
        switch (modifier) {
          _Modifier.main => MPShortcutTestAux.mainModifier,
          _Modifier.other => MPShortcutTestAux.otherModifier,
          _Modifier.alt => LogicalKeyboardKey.altLeft,
          _Modifier.shift => LogicalKeyboardKey.shiftLeft,
        },
    };
  }

  bool press(
    TH2FileEditController controller,
    LogicalKeyboardKey key, {
    String? character,
  }) {
    final KeyDownEvent event = KeyDownEvent(
      physicalKey: PhysicalKeyboardKey.keyA,
      logicalKey: key,
      character: character,
      timeStamp: Duration.zero,
    );
    final bool isUsed = controller.stateController.onKeyDownEvent(event);

    controller.stateController.onKeyUpEvent(
      KeyUpEvent(
        physicalKey: PhysicalKeyboardKey.keyA,
        logicalKey: key,
        timeStamp: Duration.zero,
      ),
    );

    return isUsed;
  }

  Future<TH2FileEditController> openFile(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final TH2FileEditController controller = mpLocator.mpGeneralController
        .getTH2FileEditController(
          filename: THTestAux.testPath('2025-10-14-001-area_with_2_lines.th2'),
        );

    await tester.runAsync(controller.load);
    await tester.pumpWidget(
      buildTH2FileTabsPageTestApp(th2FileEditController: controller),
    );
    await tester.pumpAndSettle();

    return controller;
  }

  for (final MPTH2FileEditStateType stateType in <MPTH2FileEditStateType>[
    MPTH2FileEditStateType.selectEmptySelection,
    MPTH2FileEditStateType.selectNonEmptySelection,
    MPTH2FileEditStateType.editSingleLine,
    MPTH2FileEditStateType.elementRotate,
    MPTH2FileEditStateType.addArea,
    MPTH2FileEditStateType.addFreehandLine,
    MPTH2FileEditStateType.addLine,
    MPTH2FileEditStateType.addPoint,
  ]) {
    testWidgets(
      '${stateType.name}: a key does nothing with modifiers it has no use with',
      (WidgetTester tester) async {
        final TH2FileEditController controller = await openFile(tester);

        if (<MPTH2FileEditStateType>{
          MPTH2FileEditStateType.selectNonEmptySelection,
          MPTH2FileEditStateType.editSingleLine,
          MPTH2FileEditStateType.elementRotate,
        }.contains(stateType)) {
          controller.selectionController.setSelectedElements(<THElement>[
            controller.th2File.getLines().first,
          ]);
        }
        controller.stateController.setState(stateType);
        await tester.pumpAndSettle();
        expect(controller.stateController.state.type, stateType);

        for (final MapEntry<LogicalKeyboardKey, List<Set<_Modifier>>> entry
            in _uses.entries) {
          for (final Set<_Modifier> modifiers in _combinations) {
            if (entry.value.any(
              (Set<_Modifier> use) => setEquals(use, modifiers),
            )) {
              continue;
            }

            /// Option types another character on macOS, never the key's own.
            final String? character =
                ((defaultTargetPlatform == TargetPlatform.macOS) &&
                    modifiers.contains(_Modifier.alt))
                ? null
                : entry.key.keyLabel;

            hold(modifiers);
            expect(
              press(controller, entry.key, character: character),
              isFalse,
              reason: '${entry.key.keyLabel} with $modifiers',
            );
            expect(
              controller.stateController.state.type,
              stateType,
              reason: '${entry.key.keyLabel} with $modifiers',
            );
          }
        }

        MPInteractionAux.debugPressedKeysOverride = null;
        await tester.pumpAndSettle();
      },
      variant: TargetPlatformVariant.desktop(),
    );
  }

  testWidgets('AltGr, which some layouts need to type a /, is allowed', (
    WidgetTester tester,
  ) async {
    final TH2FileEditController controller = await openFile(tester);

    /// On macOS, Option is AltGr, and Control never types.
    final bool isMacOS = defaultTargetPlatform == TargetPlatform.macOS;

    for (final (Set<LogicalKeyboardKey> keys, bool isUsed)
        in <(Set<LogicalKeyboardKey>, bool)>[
          (<LogicalKeyboardKey>{LogicalKeyboardKey.altGraph}, true),
          (<LogicalKeyboardKey>{LogicalKeyboardKey.altLeft}, isMacOS),

          /// Windows reports AltGr as Ctrl and the right Alt.
          (
            <LogicalKeyboardKey>{
              LogicalKeyboardKey.controlLeft,
              LogicalKeyboardKey.altRight,
            },
            !isMacOS,
          ),
          (
            <LogicalKeyboardKey>{
              LogicalKeyboardKey.controlLeft,
              LogicalKeyboardKey.altLeft,
            },
            false,
          ),
        ]) {
      controller.selectionController.setSelectedElements(<THElement>[
        controller.th2File.getLines().first,
      ]);
      controller.stateController.setState(
        MPTH2FileEditStateType.editSingleLine,
      );
      MPInteractionAux.debugPressedKeysOverride = keys;
      expect(
        press(controller, LogicalKeyboardKey.keyQ, character: '/'),
        isUsed,
        reason: '$keys',
      );
    }
    MPInteractionAux.debugPressedKeysOverride = null;
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.desktop());

  testWidgets('text editor: Tab and Esc do nothing with Ctrl or Alt', (
    WidgetTester tester,
  ) async {
    const String text = 'survey cave\nendsurvey\n';
    final Directory directory = Directory.systemTemp.createTempSync('t4189_');
    final String filePath = p.join(directory.path, 'cave.th');
    final THTextEditorController controller = THTextEditorController(
      projectController: mpLocator.thProjectController,
    );

    addTearDown(() {
      controller.dispose();
      directory.deleteSync(recursive: true);
    });
    File(filePath).writeAsStringSync(text);
    await controller.loadFile(filePath);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: THTextEditorWidget(controller: controller)),
      ),
    );
    await tester.tap(
      find.byKey(const ValueKey('THTextEditorWidget|TextField')),
    );
    await tester.pump(const Duration(seconds: 1));

    for (final LogicalKeyboardKey modifier in <LogicalKeyboardKey>[
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.controlLeft,
    ]) {
      await tester.sendKeyDownEvent(modifier);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(modifier);
      await tester.pump(const Duration(seconds: 1));
      expect(controller.content, text, reason: '$modifier');
    }

    /// Ctrl+F opens the find bar, which only a plain Esc closes, with the
    /// focus in the text.
    final Finder findField = find.byKey(
      const ValueKey('THTextEditorWidget|FindField'),
    );

    await MPShortcutTestAux.press(tester, MPShortcut.find);
    await tester.pumpAndSettle();
    expect(findField, findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('THTextEditorWidget|TextField')),
    );
    await tester.pump(const Duration(seconds: 1));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(findField, findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(findField, findsNothing);
  });
}
