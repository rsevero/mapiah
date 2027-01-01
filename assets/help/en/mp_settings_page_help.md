<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
In this page you change how Mapiah works. The settings are in groups, such as _Main_ and _TH2 edit_.

<!-- keys-note -->

_Note: on macOS, use Command (⌘) wherever "Ctrl" is shown below. A few shortcuts have other keys there: the help inside Mapiah shows them._

<!-- /keys-note -->

## Index
- [Index](#index)
- [Using settings](#using-settings)
  - [Resetting a single setting](#resetting-a-single-setting)
  - [Buttons](#buttons)
  - [Fields with up and down buttons](#fields-with-up-and-down-buttons)
  - [Numbers with decimals](#numbers-with-decimals)
  - [Where the settings are](#where-the-settings-are)
- [Main section](#main-section)
  - [Auto save backup interval (minutes)](#auto-save-backup-interval-minutes)
  - [Language](#language)
  - [Recent projects/files](#recent-projectsfiles)
  - [Share anonymous usage data](#share-anonymous-usage-data)
- [Project tree section](#project-tree-section)
  - [Project tree width](#project-tree-width)
  - [Show project tree](#show-project-tree)
- [Text editor section](#text-editor-section)
  - [Autocomplete](#autocomplete)
  - [Autocomplete adds block ends](#autocomplete-adds-block-ends)
  - [Font](#font)
  - [Font size](#font-size)
- [TH2 edit section](#th2-edit-section)
  - [Area pattern opacity (%)](#area-pattern-opacity-)
  - [Area symbol unit](#area-symbol-unit)
  - [Enable element transforms](#enable-element-transforms)
  - [Enable snap](#enable-snap)
  - [Enable special border for ID set](#enable-special-border-for-id-set)
  - [Enable special border for slope line without l-size](#enable-special-border-for-slope-line-without-l-size)
  - [Enable special border for visibility off](#enable-special-border-for-visibility-off)
  - [Expand scraps of selected elements in the project tree](#expand-scraps-of-selected-elements-in-the-project-tree)
  - [Keep junk lines](#keep-junk-lines)
  - [Line symbol unit](#line-symbol-unit)
  - [Line thickness](#line-thickness)
  - [Loupe magnification](#loupe-magnification)
  - [Mouse button that pans the drawing](#mouse-button-that-pans-the-drawing)
  - [New line creation method](#new-line-creation-method)
  - [Nudge factor](#nudge-factor)
  - [Open files with warnings in text mode](#open-files-with-warnings-in-text-mode)
  - [Point radius](#point-radius)
  - [Point symbol unit](#point-symbol-unit)
  - [Selection tolerance](#selection-tolerance)
  - [Show direction ticks on non-selected lines](#show-direction-ticks-on-non-selected-lines)
  - [Show last used PLA type buttons](#show-last-used-pla-type-buttons)
  - [Show line points](#show-line-points)
  - [Show loupe](#show-loupe)
  - [Snap angle](#snap-angle)
  - [Two-finger drag speed](#two-finger-drag-speed)
  - [Visualization method](#visualization-method)
  - [Write the scrap ID on endscrap](#write-the-scrap-id-on-endscrap)
- [Therion section](#therion-section)
  - [Debug log 1](#debug-log-1)
  - [Therion executable path](#therion-executable-path)
  - [Therion run parameters](#therion-run-parameters)

## Using settings

1. Change the settings you want.
2. Click _Save & close_, or _Apply_ to keep the page open.

Nothing changes until you do step 2.

### Resetting a single setting

Click the reset button (↺) at the right of a setting to go back to its default value. Save or apply it afterwards.

### Buttons

* _Save & close_: applies the changes and closes the page. If a value isn't valid, the page stays open and shows which one.
* _Apply_: applies the changes and keeps the page open.
* _Cancel_, or Esc: drops the changes and closes the page.
* _Reset all settings_: puts the default value in every setting. Save or apply it afterwards.

### Fields with up and down buttons

Some numbers can be changed in steps of one. Type the number, or use the buttons, the up and down arrow keys or the mouse wheel. The keys and the wheel only work after you click the field.

### Numbers with decimals

Type a comma or a point, as in 0,5 or 0.5. Mapiah changes the comma to a point as you type.

### Where the settings are

On Linux, Mapiah keeps two files. `settings.json` has what you choose in this page and the default options of the elements. `state.json` has what Mapiah remembers by itself, such as the recent projects and the place of the window.

| System | Place |
|---|---|
| Linux (native and AppImage) | `~/.config/org.mapiah.mapiah/settings.json` and `~/.local/state/org.mapiah.mapiah/state.json` |
| Linux (Flatpak) | The same files, in `~/.var/app/org.mapiah.mapiah/config/org.mapiah.mapiah` and `~/.var/app/org.mapiah.mapiah/.local/state/org.mapiah.mapiah` |
| macOS | The preferences `org.mapiah.mapiah`, in `~/Library/Preferences` |
| Windows | `%APPDATA%\Mapiah developers\Mapiah\shared_preferences.json` |

On Linux, `XDG_CONFIG_HOME` and `XDG_STATE_HOME` replace `~/.config` and `~/.local/state` when they are set.

Up to version 1.7.0, everything was in `~/.local/share/org.mapiah.mapiah/shared_preferences.json` on Linux. Mapiah copies your settings from there the first time you open a newer version. It keeps the old file, so an older Mapiah still works, but later changes don't reach it.

## Main section

### Auto save backup interval (minutes)

How often Mapiah backs up the files with unsaved changes. If Mapiah or the computer stops unexpectedly, you can recover your work.

From 0 to 60 minutes. The default is 2, and 0 turns backups off.

* Backups never change your files. They go to a folder of Mapiah's own.
* Only files that changed since their last backup are backed up. If you are dragging something on the canvas, the backup waits.
* The backup of a file is deleted when you save the file, undo or drop its changes, or close its tab or project.
* All backups are deleted when you quit Mapiah normally, or set this to 0.

To know where the backups are and how they are recovered, see _Crash recovery_ in the help of the main page.

### Language

The language of Mapiah. _System_, the default, uses the language of your computer.

Pages that are already open change only when you open them again.

### Recent projects/files

How many projects and files Mapiah keeps in the list of recent ones. From 1 to 20. The default is 5.

If you lower it, the oldest ones leave the list. Raising it again doesn't bring them back.

### Share anonymous usage data

Turn it on to send anonymous data about how you use Mapiah, to help improve it. It never includes personal information or the contents of your files.

To see what is collected, click _Review telemetry details and consent_, below the setting.

## Project tree section

### Project tree width

The width of the project tree, in pixels, from 180 to 560. The default is 240. A new value is used the next time you open Mapiah.

It is easier to drag the edge of the project tree. The width is then saved here.

### Show project tree

How the project tree shows the files:

* _By project structure_: each file is under the one that reads it. This is the default.
* _By folder_: each file is in its folder on disk.

A project for which you chose the way in the project tree itself (Ctrl+Shift+B) keeps that choice.

## Text editor section

These settings are for the text of configuration files, `.th` files and `.th2` files.

### Autocomplete

When the list of suggestions opens:

* _Automatic_ (the default): while you type, and with Ctrl+Space<!-- macos: ⌥Esc -->.
* _Only with Ctrl+Space<!-- macos: ⌥Esc -->_.
* _Off_: never.

See _Autocomplete_ in the help of the drawing editor.

### Autocomplete adds block ends

When you choose a word that opens a block, such as `survey`, the `endsurvey` that closes it is added too. It is on by default.

Turn it off to insert only the word. It can't be changed while _Autocomplete_ is _Off_.

### Font

The font of the text. The default, _Noto Sans Mono (built in)_, comes with Mapiah. The line numbers always use it.

Choose a font in the list, or type its name. Typing also shortens the list. A sample of the font is below the field.

The list has the monospaced fonts that Mapiah finds on your computer. You can type the name of any installed font, even if it isn't in the list.

A warning appears in two cases, but you can use the font anyway:

* **The font wasn't found**: _Noto Sans Mono_ is used instead.
* **The font isn't monospaced**: columns and indentation won't line up.

### Font size

The size of the text and of the line numbers, in pixels. From 6 to 48. The default is 13.

## TH2 edit section

These settings are for the drawing editor. Only _Keep junk lines_ and _Write the scrap ID on endscrap_ affect what is saved in your files.

### Area pattern opacity (%)

How much the fill of the areas hides what is under it. At 0 the fill is invisible, and at 100 it hides everything. The default is 35.

* The fill is all that is inside the outline of the area: its pattern, its background and the shapes drawn in it.
* The outline isn't affected.
* Selected areas aren't affected: they are filled with a transparent green.
* It has no effect with the _Mapiah placeholder_ visualization method.

### Area symbol unit

The size of the patterns that fill the areas, in pixels. The default is 20. Increase it to make the patterns larger.

It is the size of Therion's unit `u`. It has no effect with the _Mapiah placeholder_ visualization method.

Points and lines have units of their own: _Point symbol unit_ and _Line symbol unit_.

### Enable element transforms

Lets you scale, rotate and mirror the selected elements with the mouse and the keyboard. It is off by default.

See _Scale, rotate and mirror elements_ in the help of the drawing editor.

### Enable snap

Makes what you draw or move jump to nearby targets, such as a station or a line point. It is on by default.

When it is off, nothing snaps, in any file. The targets you chose are kept. Shift+S, in the drawing editor, also changes it.

See _Snap_ in the help of the drawing editor.

### Enable special border for ID set

Draws a special border around the elements that have an ID. It is on by default.

### Enable special border for slope line without l-size

Draws a special border around the slope lines without any `l-size`, for you to see which ones still need it. It is on by default.

### Enable special border for visibility off

Draws a special border around the elements with `visibility off`, which don't appear on the map. It is on by default.

### Expand scraps of selected elements in the project tree

When you select an element on the canvas, its scrap expands in the project tree to show it. It is on by default.

When it is off, a collapsed scrap stays collapsed. An icon in its row shows that it has selected elements. To expand it, click its arrow or press Shift+K.

### Keep junk lines

Junk lines are parts of a `.th2` file that add nothing to the drawing:

* lines with fewer than two line points;
* areas without a border;
* repeated line points: consecutive line points at the same place.

When this setting is off, the default, Mapiah deletes them when it reads a file. The file itself changes only when you save it.

When it is on, Mapiah keeps their text in the file, at the same place. Turn it on if you don't want Mapiah to change parts of the file you didn't touch, for example when you use git.

A change to this setting applies to the files you open afterwards. In a file that is already open, it applies only when you change its text in text mode.

### Line symbol unit

The size of the symbols along the lines, such as the ticks of pits, in pixels. The default is 40. Increase it to make the symbols larger.

It is the size of Therion's unit `u`. It has no effect with the _Mapiah placeholder_ visualization method.

Points and areas have units of their own: _Point symbol unit_ and _Area symbol unit_.

### Line thickness

How thick lines are drawn, in pixels. The default is 2.

### Loupe magnification

How many times larger the loupe shows the drawing. From 2 to 10. The default is 4.

It is relative to the zoom of the canvas. At 4, the loupe always shows the drawing 4 times as large as the canvas does.

### Mouse button that pans the drawing

The mouse button you drag to pan: _Right button_ (the default) or _Middle button_. The other one doesn't pan.

Clicking with the right button, without dragging, works the same with both.

### New line creation method

How dragging makes a curve while you draw a line:

* _Mapiah quadratic_ (the default): the pointer is the only control point of the curve.
* _xTherion cubic smooth_: works as in XTherion. The pointer is the control point of the next line segment, and the current one mirrors it.

For the keys you can use with each one, see _Drawing lines_ in the help of the drawing editor.

### Nudge factor

How far the arrow keys move what is selected, in units of the drawing. The default is 2. With Shift, it is ten times as far.

### Open files with warnings in text mode

Opens a `.th2` file in text mode when it has lines that Therion reads in another way. Markers show these lines. It is off by default.

It happens once each time the file is loaded. When you leave text mode, the drawing appears as usual.

### Point radius

How large points are drawn, in pixels. The default is 7.

### Point symbol unit

The size of the symbols of the points and of the text of the labels, in pixels. The default is 25. Increase it to make them larger.

It is the size of Therion's unit `u`. It has no effect with the _Mapiah placeholder_ visualization method.

Lines and areas have units of their own: _Line symbol unit_ and _Area symbol unit_.

### Selection tolerance

How close to an element you must click to select it, in pixels. The default is 7. Increase it to make elements easier to click.

### Show direction ticks on non-selected lines

Shows the direction ticks of all the lines of the active scrap. When it is off, the default, only the selected lines have them.

You can also press D on the canvas.

### Show last used PLA type buttons

Shows buttons on the canvas with the types of point, line and area you used last. Click one to add an element of that type. It is on by default.

### Show line points

Shows each line point as a dot, 4 times as wide as the line. The dots are black, or lighter on dark lines. It is on by default.

The dots appear on all the lines, also those of inactive scraps.

### Show loupe

Shows the loupe, which enlarges the drawing around the pointer. It is on by default.

You can also press Z on the canvas.

* The pointer is always at the center of the loupe, marked with a small cross.
* When the pointer leaves the canvas, the loupe keeps showing the last place. Before the pointer first gets there, it shows the middle of the canvas.
* If you move the loupe, it keeps its place in all the files, even after you restart Mapiah.
* The loupe doesn't appear in text mode, or when the canvas is too small for it.

To move it, see _Loupe_ in the help of the drawing editor.

### Snap angle

The step of the angles, in degrees, when you hold a key to keep the direction. The default is 15, and 0 turns it off.

It is used when you:

* rotate an image or the selected elements with Ctrl;
* draw a line with Shift, to place a line point or a control point.

### Two-finger drag speed

How far the drawing moves when you drag with two fingers on a trackpad. From 0.1 to 10. At 1, the default, the drawing follows your fingers. At 2, it moves twice as far, and at 0.5, half as far.

It also changes how far the drawing goes after a quick flick on macOS. The mouse isn't affected.

### Visualization method

How the symbols of points, lines and areas are drawn:

* _Therion (default)_: the symbols Therion uses when the layout has no `symbol-set`.
* _Therion AUT_, _Therion BCRA_, _Therion NSS_, _Therion NZSS_, _Therion SKBB_ and _Therion UIS_: the symbols Therion uses with that `symbol-set`. Types without a symbol in the set use the default one.
* _Mapiah placeholder_: simple shapes, instead of the symbols of Therion.

The sets are the Austrian (AUT), British (BCRA), American (NSS), New Zealand (NZSS), Slovak (SKBB) and international (UIS) ones.

Therion's SBE and ASF sets aren't in the list, since they would look the same as _Therion (default)_.

### Write the scrap ID on endscrap

Adds the ID of a scrap to its `endscrap` line, as in `endscrap s1`, when Mapiah creates, pastes, duplicates or renames the scrap. It is on by default. Turn it off to have only `endscrap`.

The ID there is only informative. Mapiah leaves it out when Therion doesn't accept it on `endscrap`, as with `x.s`.

Changing this setting doesn't change the scraps already in your files. When you rename a scrap whose `endscrap` already has an ID, that ID is always updated, since Therion refuses one that isn't the scrap's.

Mapiah 1.7.0 and earlier can't open drawings with an ID on `endscrap`. Turn this setting off if you share files with someone who uses them.

## Therion section

### Debug log 1

Records more details of how Mapiah starts and runs Therion, for when you report a problem. It is off by default.

### Therion executable path

Where Therion is on your computer. Mapiah needs it to run Therion.

Click the field and choose the Therion program.

### Therion run parameters

Options for Therion's command line, used every time it runs. For example, `-d` is for debugging, and `-q` shows less output. Separate them with spaces. By default there are none.

You can also change them in the _Run Therion_ dialog, or with the `--therion_run_parameters` option when you start Mapiah.
