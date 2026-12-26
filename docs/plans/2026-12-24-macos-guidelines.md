<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Make Mapiah a proper macOS app

**Date:** 2026-12-24
**Status:** approved by the user on 2026-12-24; no phase started. Phase 1 is next, and doesn't need a Mac. It includes the `TODO.md` item on Ctrl and Command.
**Final changes:** in `2026-12-26-platform-changes.md`, which joins the studies of the three systems. Where this study differs from it, that document wins, and its work plan replaces the phases below.

## Goal and scope
- On macOS, Mapiah follows Apple's Human Interface Guidelines for keys, clicks, menus, windows, dialogs and accessibility.
- Linux and Windows keep their keys and behavior, except for what `2026-12-25-linux-guidelines.md` changes on Linux.
- Dark appearance and signing are out of scope: see decisions 7 and 8.
- Not a redesign: the drawing tools, panels and Material look stay. Copying Apple's controls or Liquid Glass is out of scope.
- Sources, read on 2026-12-24: the guidelines on keyboards, pointing devices, context menus, the menu bar, windows, settings, alerts, file management, dark mode and accessibility, and Apple's Mac keyboard shortcuts page.

## What is wrong today (read in the code, not tried on a Mac)
- Control works as a second Command, against "avoid using the Control key as a modifier".
- ⌘H, ⌘M and ⌥⌘M run Mapiah commands instead of hiding and minimizing. ⌘G and ⌘J also have standard meanings.
- The menu bar has none of Mapiah's commands. _Preferences…_ (⌘,) has no action, there is no _File_ menu, and no ⌘W or ⌘N was found.
- Ctrl+click is a right click only in the project tree and the file tabs.
- Tooltips and help show Ctrl. There is no dark appearance.
- The app isn't signed with a Developer ID or notarized, so macOS blocks its first launch.

## Decisions (made by the user on 2026-12-24)
1. New keys, macOS only: hide elements ⇧⌘H, mirror vertically ⇧⌘M, merge areas ⌥⇧⌘M, grids ⌥⌘G, join lines ⇧⌘J. ⌘G and ⇧⌘G then find next and previous in the text editor.
2. Kept, as Mapiah has no command with Apple's meaning: ⌘P, ⌘T, ⌘I, ⌘[ and ⌘].
3. Autocomplete: ⌥Esc instead of ⌃Space, which switches input sources.
4. Dragging a scale handle: Shift keeps the proportions, Option scales from the center, Command gives finer control. All three change.
5. Other drags with Ctrl (one direction, rotation steps, mirrored control point): Command, as Shift is already taken there.
6. ⌘W closes the active tab, and the window when it has no tabs.
7. No signing or notarization for now, as it needs a paid Apple Developer account. macOS keeps blocking the first launch, so the installation instructions must keep explaining how to open Mapiah.
8. Dark appearance gets a separate plan, for Linux, macOS and Windows, as it is a lot of work. Phase 9 adds it to `TODO.md` if that plan doesn't exist by then.

⌘H, ⌘M and ⌥⌘M go to macOS and ⌘, opens the settings, whatever they do today, so nothing has to be tried on a Mac before starting.

## Phases (one or more commits each, with tests, EN/PT texts and help, and changelog entry)
1. **One place that decides the main modifier:** a helper in `MPInteractionAux`, Command on macOS, Ctrl or Meta elsewhere as today. On Linux, phase 2 of `2026-12-25-linux-guidelines.md` then makes it only Ctrl. Move the Ctrl/Meta checks of the state machine, controllers and widgets to it. Some seem to check only Ctrl (setting an option on types that don't support it, panning with the wheel, creating areas and lines): check each, so Command works there.
2. **Keys:** decisions 1 and 3; Control stops being a second Command, so ⌃A, ⌃E and ⌃K edit text; vertical panning becomes ⌘+wheel; **⌘? opens the help**, like F1, which stays. It matches the character `?`, so it works on French and Portuguese keyboards.
   - Then check on a Mac: ⌘H hides and ⌘M minimizes, in the drawing area and while typing in a text field; ⌃A, ⌃E and ⌃K edit text; and ⌥Esc opens the autocomplete list. ⌥Esc is the only real unknown, as macOS uses it for word completion in some programs: if it doesn't reach Mapiah, choose another key.
3. **Mouse:** a press with Control is a right button press everywhere, for the whole gesture, so a drag follows the pan button setting. Border lines are selected with ⌘+click. Then decisions 4 and 5.
4. **Menu bar:** _Mapiah_ (About, Settings… ⌘,), _File_ (New, Open, Open recent, Close, Save, Save as, Save all), _Edit_, _View_, menus for Mapiah's own commands, _Window_ and _Help_. Translated, with their shortcuts, disabled when they don't apply. Remove standard items that do nothing. Both the normal and the Multiwindow builds. It is the biggest phase, with a detailed plan of its own first.
5. **Windows and files:** decision 6; ⌘` between windows; the file name in the window's title and the unsaved dot on its close button; full screen; opened files in macOS's _Open Recent_.
6. **Dialogs:** default button at the right with Return, _Cancel_ to its left with Esc and ⌘., and verbs instead of _OK_ or _Yes_ in questions. List every dialog first; button order changes on macOS and Linux, not on Windows (decision 2 of `2026-12-25-linux-guidelines.md`).
7. **Accessibility:** try VoiceOver and Full Keyboard Access, respect _Reduce motion_, and check the smallest texts (10 pt) and controls (20 pt). List what is found, then fix it.
8. **Show the right keys:** take "Ctrl" out of the tooltips' texts (about 30 messages) and add the key with `MPShortcutAux`, in Apple's order ⌃⌥⇧⌘. On macOS the help pages and shortcut lists show macOS keys; the PDF guide keeps Ctrl, with a list of the macOS ones.
9. **Review:** missing texts, a _New features_ entry telling Mac users what changed, and the `TODO.md` item marked done.

## Order, tests and release
- Phases 1 to 3 and 8 go out in the same release, since they change habits: one change, clearly explained. The others can each go in any release.
- Each changed key is tested on macOS, Linux and Windows with `TargetPlatformVariant`. `flutter analyze` and `scripts/test_fast.sh` run in every phase.
- Phases 2 to 8 also need someone with a real Mac: tests can't show what the system does.
- Version: files and settings don't change, so MINOR is suggested. Changing Mac users' keys could justify MAJOR; the user decides.
- French texts and help are Tristan's: phase 8 changes messages in `intl_fr.arb`, which needs their agreement, and most phases make French help pages outdated.
