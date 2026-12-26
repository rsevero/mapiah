<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Work plan: follow the guidelines of Linux, macOS and Windows

**Date:** 2026-12-26
**Status:** proposed, waiting for the user's approval. Nothing is implemented.
**What to build:** [the platform changes](2026-12-26-platform-changes.md). This plan only gives the order and the tests, and repeats none of its tables.
**Changelog:** the entries go in `changelog/CHANGELOG-1.8.0.md`; all its current ones are already done.

## Part A: keys and mouse, in one release
One branch, `feat_platform_keys`, one commit per step. It is merged only when complete, so `main` never has half of the new keys.

1. **Keys used.** `onKeyDownEvent` and its overrides say whether they used the key, and `MPListenerWidget` tells the system. Today only the arrows count as used. Repeated keys too.
   - Test: a key used by the drawing area doesn't reach the window's shortcuts; an unused one, such as Ctrl+Shift+F, still does.
2. **Main modifier.** One helper in `MPInteractionAux`, used by the 27 files that read Ctrl or Meta. The pairs of Ctrl and Meta shortcuts become one, with `MPShortcutAux.primary`.
   - Includes the places that accept only Ctrl today, except Ctrl+Space (step 4).
   - Single letters still refuse *both* keys: otherwise Super+A would create an area on Linux.
3. **One list of shortcuts.** For each command, its keys on each system. Handlers, tooltips and menus read it, so the key shown is always the key that works.
   - The keys leave the tooltips' texts (about 40 messages), in the order Ctrl, Alt, Shift or ⌃⌥⇧⌘.
   - Help and shortcut pages show the keys of the system in use, converted when displayed. The PDF guide keeps Ctrl, with a list of the macOS keys.
4. **Keys that are replaced:** the 12 of the table. The old ones stop working.
5. **Keys that are added,** in four commits: tabs, project, settings and quit; zoom and full screen; find and replace in text; panes, main menu and right-click menu.
   - `+`, `-`, `0`, `,` and `?` go by character, for the French and ABNT2 layouts.
6. **Mouse:** adding to the selection, the three scale keys, and Control as right button on macOS for the whole press.
7. **Review:** missing texts, the _New features_ entry, the note that Ctrl and Meta are the same, and the Ctrl and Command item of `TODO.md`.
8. **Your session on each system:** the list in _What to check before the release_, with `scripts/task_run.sh feat_platform_keys release`. Then the merge.

## Part B: independent changes, one branch each, in any release
In the order I suggest:

9. **Dialogs:** one widget decides order, place, default button, Return and Esc (⌘. on macOS). Then every window of the table moves to it. Tests check order and default on each system.
10. **Title:** file name and unsaved mark. The Multiwindow build already shows the file name, so both share the code. Then the light title bar on Windows, and recent files on Linux and macOS.
11. **Linux desktop files:** menu entry, icons, metainfo and AppImage, validated in the _Mapiah Linux_ workflow. No Dart code.
12. **Small ones:** `--help`, `--version` and unknown options; `…` in the three texts.
13. **Windows installer:** `Program Files`, for both builds. You try an update from 1.7.0 before the merge.
14. **Linux settings folders:** decision 4 of the Linux study, with its tests. Both builds in the same release. The old files are deleted in a later release.
15. **Accessibility:** first your trial with the screen readers, then a list, then the fixes.
16. **macOS menu bar and ⌘\`:** a detailed plan of its own first. It reuses the list of step 3.

## In every step
- Changed keys, gestures and buttons are tested on the three systems with `TargetPlatformVariant`. About 11 test files use Meta today and will need changes.
- `flutter analyze` and `scripts/test_fast.sh`; texts and help in English and Portuguese; changelog entry.
- Mapiah Multiwindow too: its separate option windows pass keys on by their own code.

## Risks
- **French:** step 3 must also take the keys out of `intl_fr.arb`, or they show twice. That needs Tristan's agreement before the merge. The French help pages become outdated; I'll list them.
- **Step 1** changes who gets each key, so it goes alone and first.
- **A key that a system keeps for itself** gets another one in the list of step 3, or the help explains it.

## For you to decide
1. **What 1.8.0 waits for.** I suggest part A and steps 9 to 12, leaving 13 to 16 for later. 1.8.0 is already a MINOR version, so the number stays right.
2. **Tristan:** do you ask, or do I write the message for you to send?
