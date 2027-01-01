<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# The menu bar of macOS

**Status:** approved by the user on 2026-12-27.

**Goal:** on macOS, Mapiah's commands are in the menu bar, translated, with their keys, and disabled when they don't apply. It is step 17 of the [work plan of the platform changes](2026-12-26-platform-changes-work-plan.md). Windows and Linux get no menu bar.

## Today
- The menu bar comes from `MainMenu.xib`, and `MainMenuMultiWindow.xib` in Mapiah Multiwindow. It is the one Flutter gives every program, in English.
- _Settings_ has no action there, there is no _File_ menu, and _Edit_ has commands Mapiah doesn't have, such as _Substitutions_ and _Speech_.

## How Flutter treats it
Read in the source of the Flutter version Mapiah uses. Only a real Mac can confirm it.
- Dart sends the whole menu bar with `PlatformMenuDelegate.setMenus`, which replaces the one of the xib. There is one for the whole program, also with several windows.
- **Keys:** Mapiah's window gets a key first. The menu bar gets it only when nothing in Mapiah used it. So no key acts twice, and the handlers of today stay.
- **A key that Mapiah ignores reaches the menu bar.** With a dialog open, ⌘S would save the file behind it. So the commands must be disabled while a dialog is open.
- **Keys without ⌘, ⌃ or ⌥**, such as A for _Add area_, would act from the menu bar with the focus in the project tree.
- The items that Flutter takes from the xib, such as _Hide Mapiah_, keep the xib's English text.
- Flutter doesn't tell macOS which menus are _Window_ and _Help_. Without that, macOS adds no list of windows and no search field.

## Decisions
1. **Made in Dart**, for both builds, by one controller that isn't a widget. It follows the active window. The xib files stay only for what shows before Dart starts.
2. **Every command has its name and its key from the lists that already exist**: `MPShortcut` and the `.arb` files. Only the names of the menus, and of what macOS does itself, are new texts.
3. **Keys in the menus:** every command shows its keys, with ⌘, ⌃ or ⌥ if it has such ones (changed by the user on 2026-12-30: before, the commands with a single letter showed none). Those without ⌘, ⌃ or ⌥, other than the function keys, are only shown: `MapiahMainMenu`, in `AppDelegate.swift`, doesn't act on them, so they stay with the drawing area. The menus Flutter makes are moved to it each time they are sent.
4. **Disabled, not hidden:** a command that doesn't apply is gray. While a dialog or the settings are open, all of them are, except quitting and what macOS does itself, such as hiding and minimizing.
5. **_Edit_ acts where the focus is:** in a text, on the text; otherwise, on the drawing.
6. **What macOS does itself** (hide, minimize, zoom, bring all to front) gets Mapiah's own translated items, through the channel `org.mapiah.mapiah/desktop`. _Services_ stays Flutter's.
7. **⌘\`** is a key of macOS itself, which goes through the windows of a program. Mapiah uses it for nothing, so it should already work in Mapiah Multiwindow. It is first tried on a Mac, and gets code only if it fails.
8. **The buttons of the window stay as they are.** The menu bar is one more way to reach the commands.

## The menus
| Menu | Items |
| --- | --- |
| **Mapiah** | About Mapiah · Settings… ⌘, · Services · Hide Mapiah ⌘H, Hide others ⌥⌘H, Show all · Quit Mapiah ⌘Q |
| **File** | New project… ⌘N · Open… ⌘O, Open and run Therion… ⌘T, Open recent ▸ · Close tab ⌘W, Close project · Save ⌘S, Save as… ⇧⌘S, Save all ⇧⌘E |
| **Edit** | Undo ⌘Z, Redo ⇧⌘Z · Cut ⌘X, Copy ⌘C, Paste ⌘V, Duplicate ⌘D, Delete, Select all ⌘A · Find ⌘F, Find next ⌘G, Find previous ⇧⌘G, Replace ⌥⌘F, Search in files ⇧⌘F · Toggle comment ⌘/, Autocomplete ⌥Esc |
| **View** | Zoom in ⌘+, Zoom out ⌘-, Zoom 1:1 ⌘0, Zoom to ▸ (selection, window, scrap, file) · Pan to the other end of the line · Show or hide ▸ (hidden elements, images, grids, direction ticks, loupe) · Text mode F2 · Full screen ⌃⌘F |
| **Draw** | Select · Add point, line, freehand line, area, image, scrap · Next scrap ⌥K, Change image ⌥I |
| **Element** | Options, Edit line · Reverse, Smooth, Close, Visibility, Border · Join lines ⇧⌘J, Split lines, Add line segments, Simplify lines ▸, Convert ▸, Create map connection lines · Merge areas ⇧⌘A · Mirror ▸ · Order ▸ (⌘], ⌘[, ⇧⌘], ⇧⌘[) |
| **Project** | Run Therion · Rename station… ⇧⌘R, survey… ⇧⌘Y, scrap… ⇧⌘P · Equate stations… ⌘E, Fix station… ⇧⌘D, Join… ⌥⌘J, Joins… ⇧⌘K, Coordinate systems… ⇧⌘C |
| **Window** | Minimize ⌘M, Zoom · Next tab ⌃⇥, Previous tab ⌃⇧⇥ · Bring all to front · the list of windows, made by macOS |
| **Help** | the search field, made by macOS · Mapiah help ⌘?, Keyboard shortcuts ⌘K |

- _Close_ in _Element_ is the option of step 18 of the work plan, and came with it.
- _Open recent_ lists the files Mapiah remembers, with _Clear list_. The menu of the Dock icon keeps the list of macOS.
- The exact names are those of the tooltips and menus of today, without their keys.

## Steps
Each has its tests, texts in English and Portuguese, help and changelog entry.

1. **Commands apart from keys** (done)**:** the handlers of the drawing area go from "this key was pressed" to "this command was asked for", with the key only choosing the command. Each state also says whether a command applies. Nothing changes for users. Tests: the existing ones of the keys, and one that every command that applies does the same by its key and by its name.
2. **The menu bar and its controller** (done)**:** the _Mapiah_, _File_, _Window_ and _Help_ menus, and the items of macOS in `AppDelegate.swift`. The controller, `MPMenuBarController`, sends the menus again only when a text or a state changed, and never while a menu is open.
   - It makes them shortly after each frame, as every change that enables a command draws one, and not all of those changes can be observed.
   - It asks the window's navigator whether a dialog or a page is open, so no observer was needed.
   - _View_ already has _Full screen_, which the old menu bar had.
   - In _Open recent_, a file that is gone isn't disabled, as looking for it on a slow drive after each frame could freeze Mapiah. Choosing it shows the error of opening it.
3. **_Edit_, _View_ and _Project_** (done)**.**
   - _Edit_ acts on the text field with the focus. With none, it acts on the text or the drawing of the active tab: see `MPEditCommandAux`.
   - _Project_ also has _Joins…_, which this plan had left out.
   - _Generated files_ isn't in _Project_: only the _Run Therion_ dialog has it, and the menus are disabled while a dialog is open.
4. **_Draw_ and _Element_** (done)**.**
   - _Element_ also has _Add line segments between selected line segments_, beside _Split at selected line points_.
   - _Create map connection lines_ is disabled without a section point selected.
5. **Several windows** (done)**:** the commands act on the active window of Mapiah Multiwindow, also when an option window with its own native window has the focus.
   - Such a window, when it gets the focus, makes the window of its file the active one.
   - ⌘W in it, or Ctrl+W, closes it, and not the tab of its file.
   - _Full screen_ acts on the window with the files, never on an option window. _Minimize_ and _Zoom_ act on the one with the focus, as macOS does.
6. **Review** (done)**:** missing texts, the help pages, the list of shortcuts, and the checks in [Tests by hand](2026-12-26-platform-changes-manual-tests-macos.md).
   - _View_ also has the command that pans to the other end of a line.
   - The commands left out on purpose, such as those that only move the focus, are listed in `t4213`. A new command of `MPShortcut` must go in a menu or in that list.
   - _Project_ also has _Undo_ and _Redo_ of the last project command that changed several files, as the project's row does.

Tests run on every system, as the menus are plain data: which items there are, their keys, and when each is disabled. No two items may have the same key.

## What only a Mac can show
- The menus appear, in the language of Mapiah, and change with it.
- No command acts twice, by its key or by its item. Try ⌘Z, ⌘C, ⌘S and ⌘W, in the drawing, in a text and with a dialog open.
- ⌘? opens the help of Mapiah, and not the search field of the _Help_ menu.
- ⌃F2 reaches the menu bar, and ⌘\` goes through the windows of Mapiah Multiwindow.
- The list of windows and the search field are there.
- The items show the keys of a single letter, and those don't act with the focus in the project tree or in a text.
- A menu that is open stays open while Therion runs or a file is saved.
