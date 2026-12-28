<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Work plan: follow the guidelines of Linux, macOS and Windows

**Date:** 2026-12-26
**Status:** the user made the decisions on 2026-12-26. All the steps are done, in the branch `feat_platform_keys`, except step 9, the user's own tests, and step 16, accessibility, which the user postponed indefinitely on 2026-12-27.
**What to build:** [the platform changes](2026-12-26-platform-changes.md). This plan only gives the order and the tests, and repeats none of its tables.
**Changelog:** the entries go in `changelog/CHANGELOG-2.0.0.md`; all its current ones are already done.

## Part A: keys and mouse
One branch, `feat_platform_keys`, one commit per step. It is merged only when complete, so `main` never has half of the new keys.

1. **Keys used (done).** `onKeyDownEvent` and its overrides say whether they used the key, and `MPListenerWidget` tells the system. Today only the arrows count as used. Repeated keys too.
   - Test: a key used by the drawing area doesn't reach the window's shortcuts; an unused one, such as Ctrl+Shift+F, still does.
2. **Main modifier (done).** One helper in `MPInteractionAux`, used by the 27 files that read Ctrl or Meta. The pairs of Ctrl and Meta shortcuts become one, with `MPShortcutAux.primary`.
   - Includes the places that accept only Ctrl today, except Ctrl+Space (step 4).
   - Single letters still refuse *both* keys: otherwise Super+A would create an area on Linux.
   - **Exact modifiers** (asked by the user on 2026-12-26): a key acts only with its own modifiers. If Ctrl+A does something, Ctrl+Alt+A and Ctrl+Shift+A don't do it. `t4189` tries every key of the drawing area with every combination; the new and replaced keys of steps 4 and 5 are added to its table.
3. **One list of shortcuts (done).** For each command, its keys on each system, and whether it repeats while held. Handlers, tooltips and menus read it, so the key shown is always the key that works.
   - The keys leave the tooltips' texts (about 40 messages), in the order Ctrl, Alt, Shift or ⌃⌥⇧⌘.
   - The list is `MPShortcut`. On macOS, a help page gives keys that aren't the same with ⌘ in a comment: `Ctrl+Space<!-- macos: ⌥Esc -->`. Steps 4 and 5 use both.
   - Help and shortcut pages show the keys of the system in use, converted when displayed. The PDF guide keeps Ctrl, with a list of the macOS keys.
4. **Keys that are replaced (done):** the 12 of the table. The old ones stop working.
5. **Keys that are added (done),** in four commits: tabs, project, settings and quit (done); zoom and full screen (done); find and replace in text (done); panes, main menu and right-click menu (done). F6 leaves out the option windows that Mapiah Multiwindow shows in windows of their own.
   - `+`, `-`, `0`, `,` and `?` go by character, for the French and ABNT2 layouts.
6. **Keys that repeat while held (done):** those of _Keys that repeat_ in the platform changes. No timer of our own: the system says when a key repeats.
   - The window's and the text editors' shortcuts repeat by default in Flutter: those not in the list stop doing it.
   - In the drawing area, a repetition waits until the last one is on the screen, so in a big drawing they don't go on after the key is released.
   - A held key that doesn't repeat still counts as used, so it isn't passed on to the system.
   - Tests: one press held undoes several changes; Backspace held while drawing a line stops at its first point and deletes nothing else; Ctrl+S, Ctrl+T, F2 and paste act once.
7. **Mouse (done):** adding to the selection, the three scale keys, and Control as right button on macOS for the whole press. While editing a line, only Shift+click adds line points to the selection, not Ctrl+click (decided by the user on 2026-12-26). **Replaced by the user on 2026-12-28:** only Ctrl adds to the selection, everywhere, and Shift chooses between an area and its border lines. See _Mouse with keys_ in `2026-12-26-platform-changes.md`.
8. **Review (done):** missing texts, the _New features_ entry, and the Ctrl and Command item of `TODO.md`.
9. **Your session on each system:** the short lists of [Linux](2026-12-26-platform-changes-manual-tests-linux.md), [Windows](2026-12-26-platform-changes-manual-tests-windows.md) and [macOS](2026-12-26-platform-changes-manual-tests-macos.md), in this order. Then the merge.

## Part B: independent changes, one branch each
The user decided on 2026-12-26 to go on in the branch `feat_platform_keys`, without merging it into `main` yet.

In this order:

10. **Dialogs (done):** one widget decides order, place, default button, Return and Esc (⌘. on macOS): `MPDialogButtonsWidget`, inside of `MPDialogKeysWidget`. Every window of the table uses it. Tests check order and default on each system.
11. **Title:** file name and unsaved mark. The Multiwindow build already shows the file name, so both share the code. Then the light title bar on Windows, and recent files on Linux and macOS. **Done.**
   - `MPWindowTitleAux` makes the titles of both builds. The Multiwindow build keeps its own words after the file name, also on macOS, as they tell the main window from the others.
   - A file changed without a tab, as by a project command, counts as the main window's.
   - `MPDesktopAux` tells the runners of the recent files and of the dot of macOS. The recent files are the ones Mapiah remembers itself.
   - Until step 17, macOS shows the recent files only in the menu of the Dock icon, as there is no _Open Recent_ menu yet.
12. **Linux desktop files:** menu entry, icons, metainfo and AppImage, validated in the _Mapiah Linux_ workflow. No Dart code. **Done.**
   - The original drawing of the icon isn't in the repository: it is a picture made with a marker, not a vector drawing. So there is a 48×48 icon, but no SVG or symbolic one.
   - The recipe of the AppImage didn't name its icon, so appimage-builder looked for its own default name, `application-vnd.appimage`.
   - The notes of the release are its highlights, only in English, as the changelog is.
13. **Small ones:** `--help`, `--version` and unknown options; `…` in the three texts. **Done.**
   - `--help` and `--version` always run on their own and open no window, except on macOS, where an empty one may show for an instant.
   - The terminal has the language of the system, as the settings aren't read yet. The older error messages are still only in English.
   - An unknown option doesn't stop Mapiah, so the files still open. When they go to a Mapiah already running, only its log names the option.
14. **Windows installer:** `Program Files`, for both builds. You try an update from 1.7.0 before the merge. **Done.**
   - A 64-bit installer looks for an earlier installation only among the 64-bit ones. So ours removes the 32-bit one itself, with its own uninstaller, after closing Mapiah.
   - A folder that the user chose for the older version is kept.
   - `packaging/windows/test_update.ps1` tests the update of both builds in the Windows workflow, run as _Test only_.
15. **Linux settings folders:** decision 4 of the Linux study, with its tests. Both builds in the same release. The old files are deleted in a release after 2.0.0, as that study says. **Done.**
   - `MPLinuxSettingsStore` is the store, and `MPSettingsMigrationAux.openLinuxSettings` opens its two files and makes the missing ones.
   - A settings file that isn't valid JSON is renamed with `.broken` at the end, and the old settings are used again.
16. **Accessibility** (postponed indefinitely by the user on 2026-12-27; 2.0.0 doesn't wait for it)**:** first your trial with the screen readers, then a list, then the fixes.
17. **macOS menu bar and ⌘\`:** [a detailed plan of its own](2026-12-27-macos-menu-bar.md) first. It reuses the list of step 3. **Done,** except for what only a Mac can show.
18. **Key that toggles `-close` of lines** (asked by the user on 2026-12-26, done): switches the _Close_ option of the selected lines between on and off, as R does with _Reverse_.
   - Key: **Shift+C** on every system, confirmed by the user on 2026-12-26. It is free, and C alone is the selection tool.
   - Turning it on goes through the same code as the options window (`feff8159`, in `main`), so it also adds the line segment that closes the line, undone together with the option. Turning it off keeps that line segment, as the options window does.
   - Lines without the option, or with `auto`, become `on`. With several lines selected, all get the same value, in one undo step.
   - It works with lines selected and while editing a single line, with a button beside the one of _Reverse_.
   - Tests: on, off, `auto`, several lines, a line already closed, and undo; its key goes in the table of `t4189`.
19. **Other keys for Ctrl+[ and Ctrl+]** (asked by the user on 2026-12-27, done): a decision first, then the code. They bring forward and send backward, and with Shift bring to front and send to back.
   - **The problem:** the French keyboard types `[` and `]` only with AltGr, or with Option on a Mac, and so do others, such as the German and the Spanish ones. Since the keys became strict, Ctrl with AltGr held is probably refused, so there these keys may not work at all, instead of only being hard to type.
   - **Not the Polish case:** there the problem was the opposite, AltGr running commands with Ctrl+Alt while typing. Step 4 solved it by leaving Ctrl+Alt.
   - **First,** find which keyboards need AltGr or Option for them, and try them.
   - **Then choose together** between a second pair of keys on every system, with the brackets kept, and a new pair that replaces them. Accepting AltGr is a weaker choice: it asks for three or four keys at once.
   - A new pair must be free on the three systems, typed without AltGr on the common keyboards, and comfortable to hold, as bring forward and send backward repeat.
   - It changes the drawing area, the menu _Element → Order_ of macOS, tooltips, help, the list of shortcuts and the table of `t4189`.
   - **Chosen with the user on 2026-12-27:** Page Up brings forward and Page Down sends backward, and with Shift they bring to front and send to back, on every system. The brackets stay, and tooltips and menus still show them. In an option window, Page Up and Page Down scroll it.
   - Ctrl+[ and Ctrl+] weren't tried on such a keyboard.

## Version
2.0.0, decided by the user on 2026-12-26. It is a MAJOR version because of part A, as users must relearn keys and gestures. Files stay the same and settings are carried over.

**It waits for all the changes:** it is released only when parts A and B are both complete, without step 16.

## In every step
- Changed keys, gestures and buttons are tested on the three systems with `TargetPlatformVariant`. About 11 test files use Meta today and will need changes.
- `flutter analyze` and `scripts/test_fast.sh`; texts and help in English and Portuguese; changelog entry.
- Mapiah Multiwindow too: its separate option windows pass keys on by their own code.

## Risks
- **French:** step 3 must also take the keys out of `intl_fr.arb`, or they show twice. Only the keys are taken out, and no word of the translation changes, so it isn't asked of the translator (decided by the user on 2026-12-26). The French help pages aren't touched, and become outdated.
- **Step 1** changes who gets each key, so it goes alone and first.
- **A key that a system keeps for itself** gets another one in the list of step 3, or the help explains it.
