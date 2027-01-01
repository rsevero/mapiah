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

  /// With [main], the main modifier must be held too. The system may then
  /// report no character: list the keys that type it as well.
  const MPShortcutKeys.typed(
    String this.character, {
    this.isAltGrAllowed = false,
    this.main = false,
  }) : key = null,
       control = false,
       alt = false,
       shift = false;

  /// Whether [event] is this combination, with no other modifier. Shift is
  /// ignored for a typed [character], as many layouts need it.
  bool matches(KeyEvent event) {
    if ((character != null) && main) {
      return (event.character == character) &&
          MPInteractionAux.isMainModifierPressed() &&
          !MPInteractionAux.isAltPressed();
    }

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

  /// This combination for `Shortcuts`, also while held with [isRepeating].
  ShortcutActivator activator({required bool isRepeating}) {
    final bool isMeta = main && MPShortcutAux.isMetaMainModifier;

    if (character != null) {
      return CharacterActivator(
        character!,
        control: main && !isMeta,
        meta: isMeta,
        includeRepeats: isRepeating,
      );
    }

    return SingleActivator(
      key!,
      control: control || (main && !isMeta),
      meta: isMeta,
      alt: alt,
      shift: shift,
      includeRepeats: isRepeating,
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
  closeTab(
    <MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyW, main: true)],
    windowsKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.keyW, main: true),
      MPShortcutKeys(LogicalKeyboardKey.f4, main: true),
    ],
  ),
  help(
    <MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.f1)],
    macOSKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.f1),
      MPShortcutKeys.typed('?', main: true),
      MPShortcutKeys(LogicalKeyboardKey.question, main: true, shift: true),
      MPShortcutKeys(LogicalKeyboardKey.slash, main: true, shift: true),
    ],
  ),
  keyboardShortcuts(
    <MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyK, main: true)],
    linuxKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.keyK, main: true),
      MPShortcutKeys.typed('?', main: true),
      MPShortcutKeys(LogicalKeyboardKey.question, main: true, shift: true),
    ],
  ),
  newProject(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyN, main: true),
  ]),
  nextTab(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.tab, control: true),
  ], isRepeating: true),
  nextPane(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.f6)]),
  openContextMenu(
    <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.f10, shift: true),
      MPShortcutKeys(LogicalKeyboardKey.contextMenu),
    ],
    macOSKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.enter, control: true),
    ],
  ),
  openGeneratedFiles(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyO)]),

  /// macOS has its own keys, ⌃F2, for its menu bar.
  openMainMenu(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.f10),
  ], macOSKeys: <MPShortcutKeys>[]),
  openProject(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyO, main: true),
    MPShortcutKeys(LogicalKeyboardKey.keyO, main: true, shift: true),
  ]),
  openProjectAndRunTherion(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyT, main: true),
  ]),
  previousPane(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.f6, shift: true),
  ]),
  previousTab(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.tab, control: true, shift: true),
  ], isRepeating: true),
  quit(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyQ, main: true)]),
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
  settings(<MPShortcutKeys>[
    MPShortcutKeys.typed(',', main: true),
    MPShortcutKeys(LogicalKeyboardKey.comma, main: true),
  ]),

  /// macOS has its own keys, ⌃⌘F, in the _View_ menu.
  toggleFullScreen(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.f11),
  ], macOSKeys: <MPShortcutKeys>[]),

  /// Project tree by folder or by project structure.
  toggleProjectTreeView(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyB, main: true, shift: true),
  ]),
  toggleTextMode(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.f2)]),

  // The commands for the whole project.
  coordinateSystems(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyC, main: true, shift: true),
  ]),
  equateStations(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyE, main: true),
  ]),
  fixStation(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyD, main: true, shift: true),
  ]),

  /// On macOS, ⇧⌘J is [joinLines].
  join(
    <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.keyJ, main: true, shift: true),
    ],
    macOSKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.keyJ, main: true, alt: true),
    ],
  ),
  joins(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyK, main: true, shift: true),
  ]),

  /// For the file of the active tab.
  renameFile(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyN, main: true, shift: true),
  ]),
  renameScrap(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyP, main: true, shift: true),
  ]),
  renameStation(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyR, main: true, shift: true),
  ]),
  renameSurvey(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyY, main: true, shift: true),
  ]),

  // Shared by the drawing area and the text editors.
  close(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.escape)]),
  copy(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyC, main: true)]),
  cut(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyX, main: true)]),
  paste(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyV, main: true)]),
  redo(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyZ, main: true, shift: true),
    MPShortcutKeys(LogicalKeyboardKey.keyY, main: true),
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
  findNext(
    <MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.f3)],
    macOSKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.keyG, main: true),
    ],
    isRepeating: true,
  ),
  findPrevious(
    <MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.f3, shift: true)],
    macOSKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.keyG, main: true, shift: true),
    ],
    isRepeating: true,
  ),
  replace(
    <MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyH, main: true)],
    macOSKeys: <MPShortcutKeys>[
      MPShortcutKeys(LogicalKeyboardKey.keyF, main: true, alt: true),
    ],
  ),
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

  /// The brackets need AltGr on some keyboards, such as the French one, so
  /// the commands of the drawing order also have Page Up and Page Down.
  bringForward(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.bracketRight, main: true),
    MPShortcutKeys(LogicalKeyboardKey.braceRight, main: true),
    MPShortcutKeys(LogicalKeyboardKey.pageUp),
  ], isRepeating: true),
  bringToFront(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.bracketRight, main: true, shift: true),
    MPShortcutKeys(LogicalKeyboardKey.braceRight, main: true, shift: true),
    MPShortcutKeys(LogicalKeyboardKey.pageUp, shift: true),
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
    MPShortcutKeys(LogicalKeyboardKey.pageDown),
  ], isRepeating: true),
  sendToBack(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.bracketLeft, main: true, shift: true),
    MPShortcutKeys(LogicalKeyboardKey.braceLeft, main: true, shift: true),
    MPShortcutKeys(LogicalKeyboardKey.pageDown, shift: true),
  ]),
  simplifyLines(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyL, main: true),
  ]),
  simplifyLinesInteractively(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyI, main: true, shift: true),
  ]),
  simplifyLinesToBezier(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyB),
  ]),
  simplifyLinesToStraight(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyB, shift: true),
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
  toggleBorder(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyB, main: true),
  ]),
  toggleClose(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyC, shift: true),
  ]),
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
  toggleSnap(<MPShortcutKeys>[
    MPShortcutKeys(LogicalKeyboardKey.keyS, shift: true),
  ]),
  toggleVisibility(<MPShortcutKeys>[MPShortcutKeys(LogicalKeyboardKey.keyV)]),
  zoomIn(<MPShortcutKeys>[
    MPShortcutKeys.typed('='),
    MPShortcutKeys.typed('+'),
    MPShortcutKeys.typed('+', main: true),
    MPShortcutKeys(LogicalKeyboardKey.equal, main: true),
    MPShortcutKeys(LogicalKeyboardKey.equal, main: true, shift: true),
    MPShortcutKeys(LogicalKeyboardKey.add, main: true),
    MPShortcutKeys(LogicalKeyboardKey.numpadAdd, main: true),
  ], isRepeating: true),
  zoomOneToOne(<MPShortcutKeys>[
    MPShortcutKeys.typed('1'),
    MPShortcutKeys.typed('0', main: true),
    MPShortcutKeys(LogicalKeyboardKey.digit0, main: true),
    MPShortcutKeys(LogicalKeyboardKey.numpad0, main: true),
  ]),
  zoomOut(<MPShortcutKeys>[
    MPShortcutKeys.typed('-'),
    MPShortcutKeys.typed('_'),
    MPShortcutKeys.typed('-', main: true),
    MPShortcutKeys(LogicalKeyboardKey.minus, main: true),
    MPShortcutKeys(LogicalKeyboardKey.numpadSubtract, main: true),
  ], isRepeating: true),
  zoomToFile(<MPShortcutKeys>[MPShortcutKeys.typed('4')]),
  zoomToScrap(<MPShortcutKeys>[MPShortcutKeys.typed('3')]),
  zoomToSelection(<MPShortcutKeys>[MPShortcutKeys.typed('2')]),
  zoomToSelectionWindow(<MPShortcutKeys>[MPShortcutKeys.typed('5')]);

  final List<MPShortcutKeys> _defaultKeys;

  /// The keys on macOS, when they aren't the same with Command: macOS keeps
  /// those for itself.
  final List<MPShortcutKeys>? _macOSKeys;

  /// The keys on Linux and on Windows, when they aren't the same.
  final List<MPShortcutKeys>? _linuxKeys;
  final List<MPShortcutKeys>? _windowsKeys;

  /// Whether the command repeats while its keys are held.
  final bool isRepeating;

  const MPShortcut(
    List<MPShortcutKeys> keys, {
    List<MPShortcutKeys>? macOSKeys,
    List<MPShortcutKeys>? linuxKeys,
    List<MPShortcutKeys>? windowsKeys,
    this.isRepeating = false,
  }) : _defaultKeys = keys,
       _macOSKeys = macOSKeys,
       _linuxKeys = linuxKeys,
       _windowsKeys = windowsKeys;

  /// The keys on the system in use.
  List<MPShortcutKeys> get keys =>
      switch (defaultTargetPlatform) {
        TargetPlatform.macOS => _macOSKeys,
        TargetPlatform.linux => _linuxKeys,
        TargetPlatform.windows => _windowsKeys,
        _ => null,
      } ??
      _defaultKeys;

  /// Whether [event] is one of the [keys], with no other modifier.
  bool matches(KeyEvent event) =>
      keys.any((MPShortcutKeys keys) => keys.matches(event));

  /// [intent] on each of the [keys], for `Shortcuts`. Held keys of a command
  /// that doesn't repeat do nothing, but still count as used.
  Map<ShortcutActivator, Intent> intentsTo(
    Intent intent,
  ) => <ShortcutActivator, Intent>{
    for (final MPShortcutKeys keys in keys)
      keys.activator(isRepeating: isRepeating): intent,
    if (!isRepeating) MPHeldShortcutActivator(this): const DoNothingIntent(),
  };

  /// The keys shown: `Ctrl+Shift+A` on Linux and Windows, `⇧⌘A` on macOS.
  String get label => keys.first.label;

  /// [text] followed by the keys shown, if any, as in `Undo (Ctrl+Z)`.
  String tooltip(String text) => keys.isEmpty ? text : '$text ($label)';
}

/// The keys of [shortcut] while they are held, after the first press.
class MPHeldShortcutActivator implements ShortcutActivator {
  final MPShortcut shortcut;

  const MPHeldShortcutActivator(this.shortcut);

  @override
  Iterable<LogicalKeyboardKey>? get triggers => null;

  @override
  bool accepts(KeyEvent event, HardwareKeyboard state) =>
      (event is KeyRepeatEvent) && shortcut.matches(event);

  @override
  String debugDescribeKeys() => '${shortcut.name}, held';
}
