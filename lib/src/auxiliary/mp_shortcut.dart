// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mapiah/src/auxiliary/mp_interaction_aux.dart';
import 'package:mapiah/src/auxiliary/mp_shortcut_aux.dart';

/// One key combination of an [MPShortcut].
class MPShortcutKeys {
  /// The key pressed, or null when [character] decides.
  final LogicalKeyboardKey? key;

  /// The character typed, in whatever key the keyboard layout has it.
  final String? character;

  /// Whether AltGr, or Option on macOS, may be held to type [character].
  final bool isAltGrAllowed;

  /// The main modifier: Command on macOS and Ctrl elsewhere.
  final bool main;

  /// The Control key itself, also on macOS.
  final bool control;
  final bool alt;
  final bool shift;

  const MPShortcutKeys(
    LogicalKeyboardKey this.key, {
    this.main = false,
    this.control = false,
    this.alt = false,
    this.shift = false,
  }) : character = null,
       isAltGrAllowed = false;

  const MPShortcutKeys.typed(
    String this.character, {
    this.isAltGrAllowed = false,
  }) : key = null,
       main = false,
       control = false,
       alt = false,
       shift = false;

  /// Whether [event] is this combination, with no other modifier. Shift is
  /// ignored for a typed [character], as many layouts need it.
  bool matches(KeyEvent event) {
    if (character != null) {
      return (event.character == character) &&
          (isAltGrAllowed
              ? !MPInteractionAux.isNonTypingModifierPressed()
              : (!MPInteractionAux.isCtrlOrMetaPressed() &&
                    !MPInteractionAux.isAltPressed()));
    }

    final bool isMeta = main && MPShortcutAux.isMetaMainModifier;
    final bool isControl = control || (main && !isMeta);

    return (event.logicalKey == key) &&
        (MPInteractionAux.isCtrlPressed() == isControl) &&
        (MPInteractionAux.isMetaPressed() == isMeta) &&
        (MPInteractionAux.isAltPressed() == alt) &&
        (MPInteractionAux.isShiftPressed() == shift);
  }

  /// This combination for `CallbackShortcuts` and `Shortcuts`.
  ShortcutActivator get activator {
    if (character != null) {
      return CharacterActivator(character!);
    }

    final bool isMeta = main && MPShortcutAux.isMetaMainModifier;

    return SingleActivator(
      key!,
      control: control || (main && !isMeta),
      meta: isMeta,
      alt: alt,
      shift: shift,
    );
  }

  /// This combination as the tooltips and menus show it.
  String get label => MPShortcutAux.label(this);
}

/// The commands with a keyboard shortcut and their keys on each system.
///
/// It is the only place that says which keys do what: the handlers match
/// them, and the tooltips and menus show them, so the keys shown are always
/// the ones that work. The first keys of a command are the ones shown.
enum MPShortcut {
  // The window.
  help(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.f1)]),
  keyboardShortcuts(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyK, main: true),
  ]),
  openGeneratedFiles(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyO)]),
  openProject(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyO, main: true),
    MPShortcutKeys(LogicalKeyboardKey.keyO, main: true, shift: true),
  ]),
  openProjectAndRunTherion(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyT, main: true),
  ]),
  runTherion(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyT)]),
  save(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyS, main: true)]),
  saveAll(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyE, main: true, shift: true),
  ]),
  saveAs(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyS, main: true, shift: true),
  ]),
  searchInFiles(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyF, main: true, shift: true),
  ]),
  toggleTextMode(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.f2)]),

  // Shared by the drawing area and the text editors.
  close(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.escape)]),
  copy(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyC, main: true)]),
  cut(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyX, main: true)]),
  paste(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyV, main: true)]),
  redo(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyZ, main: true, shift: true),
  ], isRepeating: true),
  selectAll(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyA, main: true),
  ]),
  undo(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyZ, main: true),
  ], isRepeating: true),

  // The text editors.
  autocomplete(
    <MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.space, control: true)],
    macOSKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.escape, alt: true),
    ],
  ),
  find(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyF, main: true)]),
  toggleComment(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.slash, main: true),
    MPShortcutKeys(LogicalKeyboardKey.numpadDivide, main: true),
  ]),

  // The drawing area.
  addArea(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyA)]),
  addFreehandLine(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyF)]),
  addImage(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyI)]),
  addLine(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyL)]),
  addLinePoints(<MPShortcutKeys>[
    MPShortcutKeys.typed('/', isAltGrAllowed: true),
  ]),
  addPoint(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyP)]),
  addScrap(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyK)]),
  bringForward(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.bracketRight, main: true),
    MPShortcutKeys(LogicalKeyboardKey.braceRight, main: true),
  ], isRepeating: true),
  bringToFront(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.bracketRight, main: true, shift: true),
    MPShortcutKeys(LogicalKeyboardKey.braceRight, main: true, shift: true),
  ]),
  changeImage(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyI, alt: true),
  ]),
  convertToBezier(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyJ)]),
  convertToStraight(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyJ, shift: true),
  ]),
  createMapConnectionLines(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyM),
  ]),
  duplicate(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyD, main: true),
  ]),
  editLine(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyN)]),
  joinLines(
    <MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyJ, main: true)],
    macOSKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.keyJ, main: true, shift: true),
    ],
  ),
  lastSegmentToCurve(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyU, shift: true),
  ]),
  lastSegmentToStraight(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyL, shift: true),
  ]),
  mergeAreas(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyA, main: true, shift: true),
  ]),
  mirrorHorizontally(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyM, alt: true),
  ]),
  mirrorHorizontallyWhileRotating(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyH),
  ]),
  mirrorVertically(
    <MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyM, main: true)],
    macOSKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.keyM, main: true, shift: true),
    ],
  ),
  mirrorVerticallyWhileRotating(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyV),
  ]),
  nextScrap(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyK, alt: true),
  ]),
  openOptions(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyO)]),
  panToOtherLineEnd(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyE)]),
  remove(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.delete),
    MPShortcutKeys(LogicalKeyboardKey.backspace),
  ]),
  selectTool(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyC)]),
  sendBackward(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.bracketLeft, main: true),
    MPShortcutKeys(LogicalKeyboardKey.braceLeft, main: true),
  ], isRepeating: true),
  sendToBack(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.bracketLeft, main: true, shift: true),
    MPShortcutKeys(LogicalKeyboardKey.braceLeft, main: true, shift: true),
  ]),
  simplifyLines(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyL, main: true),
  ]),
  simplifyLinesInteractively(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyI, main: true, shift: true),
  ]),
  simplifyLinesToBezier(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyB, main: true, shift: true),
  ]),
  simplifyLinesToStraight(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyL, main: true, shift: true),
  ]),
  splitLineAtPoints(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyP, main: true),
  ]),
  splitLinesAtCrossings(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyX, main: true, shift: true),
  ]),
  toggleActiveScrapExpanded(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyK, shift: true),
  ]),
  toggleAllScrapsExpanded(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyK, alt: true, shift: true),
  ]),
  toggleBorder(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyB)]),
  toggleDirectionTicks(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyD),
  ]),
  toggleGrids(
    <MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyG, main: true)],
    macOSKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.keyG, main: true, alt: true),
    ],
  ),
  toggleHidden(
    <MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyH, main: true)],
    macOSKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.keyH, main: true, shift: true),
    ],
  ),
  toggleImages(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyI, main: true),
  ]),
  toggleLoupe(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyZ)]),
  toggleReverse(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyR)]),
  toggleSmooth(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyS)]),
  toggleVisibility(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyV)]),
  zoomIn(<MPShortcutKeys>[
    MPShortcutKeys.typed('='),
    MPShortcutKeys.typed('+'),
  ], isRepeating: true),
  zoomOneToOne(<MPShortcutKeys>[MPShortcutKeys.typed('1')]),
  zoomOut(<MPShortcutKeys>[
    MPShortcutKeys.typed('-'),
    MPShortcutKeys.typed('_'),
  ], isRepeating: true),
  zoomToFile(<MPShortcutKeys>[MPShortcutKeys.typed('4')]),
  zoomToScrap(<MPShortcutKeys>[MPShortcutKeys.typed('3')]),
  zoomToSelection(<MPShortcutKeys>[MPShortcutKeys.typed('2')]),
  zoomToSelectionWindow(<MPShortcutKeys>[MPShortcutKeys.typed('5')]);

  final List<MPShortcutKeys> _defaultKeys;

  /// The keys on macOS, when they aren't the same with Command: macOS keeps
  /// those for itself.
  final List<MPShortcutKeys>? _macOSKeys;

  /// Whether the command repeats while its keys are held.
  final bool isRepeating;

  const MPShortcut(
    List<MPShortcutKeys> keys, {
    List<MPShortcutKeys>? macOSKeys,
    this.isRepeating = false,
  }) : _defaultKeys = keys,
       _macOSKeys = macOSKeys;

  /// The keys on the system in use.
  List<MPShortcutKeys> get keys =>
      (defaultTargetPlatform == TargetPlatform.macOS)
      ? (_macOSKeys ?? _defaultKeys)
      : _defaultKeys;

  /// Whether [event] is one of the [keys], with no other modifier.
  bool matches(KeyEvent event) =>
      keys.any((MPShortcutKeys keys) => keys.matches(event));

  /// [callback] on each of the [keys], for `CallbackShortcuts`.
  Map<ShortcutActivator, VoidCallback> bindingsTo(VoidCallback callback) =>
      <ShortcutActivator, VoidCallback>{
        for (final MPShortcutKeys keys in keys) keys.activator: callback,
      };

  /// [intent] on each of the [keys], for `Shortcuts`.
  Map<ShortcutActivator, Intent> intentsTo(Intent intent) =>
      <ShortcutActivator, Intent>{
        for (final MPShortcutKeys keys in keys) keys.activator: intent,
      };

  /// The keys shown: `Ctrl+Shift+A` on Linux and Windows, `⇧⌘A` on macOS.
  String get label => keys.first.label;

  /// [text] followed by the keys shown, as in `Undo (Ctrl+Z)`.
  String tooltip(String text) => '$text ($label)';
}
