<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Make Mapiah a proper Windows app

**Date:** 2026-12-25, completed on 2026-12-26
**Status:** study done, with recommendations. Nothing is decided: the user chooses the changes in the analysis of Linux, macOS and Windows together. No phase started.
**Final changes:** in `2026-12-26-platform-changes.md`, which joins the studies of the three systems. Where this study differs from it, that document wins, and its work plan replaces the phases below.

## Goal and scope
- How Mapiah on Windows compares with Microsoft's guidelines for keys, mouse, windows, dialogs, appearance, accessibility and installation.
- It is the Windows counterpart of `2026-12-24-macos-guidelines.md` and `2026-12-25-linux-guidelines.md`, and shares some of their work.
- Not a redesign: the drawing tools, panels and Material look stay. Copying Fluent controls or Mica is out of scope.
- Dark appearance is out of scope: it gets the separate plan of decision 8 of the macOS plan.
- Mapiah was read in the code and **not tried on Windows**. "Not found" means that a search of the code found nothing.

## Which guidelines
1. **Windows app design pages:** the current ones, on keys, menus, dialogs, title bars, color, settings and accessibility.
2. **Desktop guide** (_Win32 UX guide_): older, but the only one with detailed rules for choosing keys and for the mouse.
3. **Windows keyboard shortcuts page:** the keys users know from Windows and its own programs.

## What already follows them
- Ctrl is the main key. F1, Ctrl+A, C, X, V, Z, S, O and F have their usual meanings.
- **Ctrl+G, J, K, L, M and T are fine:** the desktop guide recommends these letters for a program's own commands. On macOS, G, J and M are a problem.
- The system's own title bar, so moving, snapping and the window menu should work as usual. The display is sharp at any scale, and the window's place is remembered.
- A second launch hands its files to the open Mapiah. `.th`, `.th2` and `.thconfig` are associated with it. The icon has 8 sizes.
- The mouse wheel zooms the drawing, as the desktop guide says for content that zooms instead of scrolling.

## What is wrong or missing today

### Keys
- **Ctrl+Alt shortcuts.** The desktop guide says "Don't use Ctrl+Alt combinations", because Windows treats AltGr as Ctrl+Alt in some languages. Mapiah has 7: save all, merge areas, direction ticks, loupe, map connection lines, and two of the simplify commands. On a Polish keyboard AltGr+S types "ś", so in the text editor it may save all the files instead. To be confirmed on Windows.
- **The Windows key works as a second Ctrl.** The guide reserves it for Windows. The Linux study left this open for Windows.
- **No key found for:** Ctrl+Y (redo), Ctrl+W and Ctrl+F4 (close the tab), Ctrl+Tab (next tab), Ctrl+N (new), F3 (find next), Ctrl+H (replace, in the text editor), Ctrl+0, Ctrl++ and Ctrl+- (zoom), F11 (full screen) and F6 (next pane).
- **Right-click menus from the keyboard:** no handling of Shift+F10 or the Menu key was found.
- **Alt with a letter** (Alt+M, Alt+K, Alt+I): the guide advises against it, as Alt opens menus by their underlined letter. Mapiah has no such letters, so nothing collides inside it.
- **Ctrl+[ and Ctrl+]:** the guide advises against brackets, as some keyboards need other keys to type them.
- **Other meanings in Windows:** Ctrl+P isn't _Print_, Ctrl+H hides elements, and F2 switches between canvas and text, where Windows renames.
- `MPShortcutAux` writes Alt+Ctrl, where Microsoft writes Ctrl+Alt.

### Mouse
- **Ctrl+wheel** pans vertically, where Windows programs zoom. The guide asks for this zoom in content that scrolls. In content the plain wheel zooms, as Mapiah's drawing, it is a habit of users rather than a rule.
- **Shift+click** adds to the selection of the drawing area, where Windows uses Ctrl+click. The project tree already uses Ctrl+click.
- **Scaling:** Ctrl keeps the proportions, where Windows uses Shift.

### Windows and dialogs
- The title bar turns dark with Windows, while Mapiah stays light.
- The title is always _Mapiah_, without the file's name.
- In the dialogs read, _Cancel_ comes before the action. Windows puts the action at the left and _Cancel_ last, at the right.
- Opened files aren't added to the list of recent files of the taskbar icon.

### Accessibility
- Contrast themes aren't followed.
- Few controls have names written for Narrator: about 10 places in the code. Many icon buttons have only a tooltip.
- Larger text wasn't tried.

### Installer
- It seems to install the 64-bit Mapiah in `Program Files (x86)`, as it doesn't turn on Inno Setup's 64-bit mode.
- It isn't signed, so SmartScreen may warn.

## Recommendations, to be decided by the user
1. **Replace the Ctrl+Alt keys.** Use the new ones on Linux too, so both keep the same keys, if the joint analysis agrees.
   - Save all: Ctrl+Shift+A.
   - Merge areas: Ctrl+Shift+M.
   - Direction ticks: Ctrl+Shift+R.
   - Loupe: F8.
   - Map connection lines: Ctrl+Shift+K.
   - Simplify, forcing Bézier curves: Ctrl+Shift+B.
   - Simplify interactively: Ctrl+Shift+I.
2. **Add the missing keys.** All are additions: Ctrl+Shift+Z still redoes, and Ctrl+H still hides elements in the drawing area. What Ctrl+N creates is still open, as in the Linux study.
3. **Ctrl+wheel zooms**, and Alt+wheel pans vertically. The plain wheel and Shift+wheel stay.
4. **Scaling:** Shift keeps the proportions, Alt scales from the center, Ctrl gives finer control. It matches decision 4 of the macOS plan.
5. **Ctrl+click also adds to the selection**, and Shift+click stays. On the border line of an area, Ctrl+click keeps its current use. _Replaced on 2026-12-28:_ only Ctrl+click adds, also on border lines. See _Mouse with keys_ in `2026-12-26-platform-changes.md`.
6. **Dialog buttons:** the action, then _Cancel_, only on Windows. macOS and Linux have the opposite order.
7. **Title bar:** follow Mapiah's own appearance, so light until the dark appearance plan is done. Show the active file's name.
8. **Installer:** use `Program Files`, after testing the update from an older version, which could otherwise leave two copies installed.
9. **The Windows key** stops being a second Ctrl, as Super on Linux.
10. **Keep** the keys with Alt and a letter, Ctrl+[ and Ctrl+], Ctrl+P, and F2: changing them would break habits for little gain.
11. **Not now:** signing, as it has a cost; a menu bar, to be decided once the macOS one exists; and the recent files of the taskbar icon.

## To settle in the joint analysis
- **Ctrl+Shift+M:** recommendation 1 gives it to _merge areas_, while decision 1 of the macOS plan gives ⇧⌘M to _mirror vertically_, and ⌥⇧⌘M to _merge areas_. The same letters would do different things on each system.
- **Dialog buttons:** the order of Windows is the opposite of the one already chosen for macOS and Linux.
- **Ctrl+wheel:** decision 2 of the macOS plan has ⌘+wheel pan vertically, against recommendation 3.
- **Alt+wheel:** some Linux window managers may take Alt with the mouse. To be tried, with Alt+drag and Alt+click.
- **Ctrl+click** to add to the selection: whether macOS (Command) and Linux get it too.

## Phases, if approved (each with tests, EN/PT texts and help, and changelog entry)
0. **Try on Windows:** AltGr in the text editor, Shift+F10, the dark title bar and the install folder. Only AltGr can change the order: if it blocks typing, its fix comes first, on its own.
1. **Keys:** recommendations 1, 2 and 9, with the main modifier helper of phase 1 of the macOS plan, and the order Ctrl+Alt+Shift in `MPShortcutAux`.
2. **Mouse:** recommendations 3 to 5, together with phase 3 of the macOS plan, which changes the same code.
3. **Keyboard access:** Shift+F10 and the Menu key open the right-click menu of the focused row, tab or selection. F6 moves between panes.
4. **Windows and dialogs:** recommendations 6 and 7, from the same list of dialogs as phase 6 of the macOS plan.
5. **Accessibility:** try Narrator, the contrast themes and 200% text. List what is found, then fix it.
6. **Installer:** recommendation 8, for Mapiah and Mapiah Multiwindow.
7. **Review:** missing texts, and a _New features_ entry with the keys that changed.

## Tests, release and languages
- Changed keys are tested on the three systems with `TargetPlatformVariant`. Phases 3 to 6 also need a real Windows computer.
- `flutter analyze` and `scripts/test_fast.sh` run in every phase.
- Phases 1 and 2 go out in the same release as the macOS key changes, so habits change only once.
- Version: MINOR is suggested, as files and settings stay the same. The user decides.
- Tooltips and help pages change. The French ones are their translator's.

## Sources, read on 2026-12-25 and checked again in part on 2026-12-26
- Windows app design: [keyboard accelerators](https://learn.microsoft.com/en-us/windows/apps/develop/input/keyboard-accelerators), [keyboard interactions](https://learn.microsoft.com/en-us/windows/apps/develop/input/keyboard-interactions), [access keys](https://learn.microsoft.com/en-us/windows/apps/develop/input/access-keys), [menus](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/menus), [dialogs](https://learn.microsoft.com/en-us/windows/apps/develop/ui/controls/dialogs-and-flyouts/dialogs), [title bar](https://learn.microsoft.com/en-us/windows/apps/develop/title-bar), [color](https://learn.microsoft.com/en-us/windows/apps/design/signature-experiences/color), [settings](https://learn.microsoft.com/en-us/windows/apps/design/app-settings/guidelines-for-app-settings) and [accessibility](https://learn.microsoft.com/en-us/windows/apps/design/accessibility/accessibility-overview).
- Desktop guide: [keyboard](https://learn.microsoft.com/en-us/windows/win32/uxguide/inter-keyboard), [mouse](https://learn.microsoft.com/en-us/windows/win32/uxguide/inter-mouse), [menus](https://learn.microsoft.com/en-us/windows/win32/uxguide/cmd-menus), [dialogs](https://learn.microsoft.com/en-us/windows/win32/uxguide/win-dialog-box) and [windows](https://learn.microsoft.com/en-us/windows/win32/uxguide/win-window-mgt).
- [Windows keyboard shortcuts](https://support.microsoft.com/en-us/windows/keyboard-shortcuts-in-windows-dcc61a57-8ff0-cffe-9796-cb9706c75eec).
