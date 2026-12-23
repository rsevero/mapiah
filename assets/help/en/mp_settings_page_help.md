<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
This page allows you to configure Mapiah's settings. Settings are grouped into sections displayed as cards.

_Note: Mapiah treats the Ctrl and Meta (Command on macOS) keys as interchangeable. Shortcut mentions below use "Ctrl" for brevity._

## Index
- [Index](#index)
- [Using settings](#using-settings)
  - [Resetting a single setting](#resetting-a-single-setting)
  - [Buttons](#buttons)
- [Main section](#main-section)
  - [Auto save backup interval (minutes)](#auto-save-backup-interval-minutes)
  - [Language](#language)
  - [Recent projects/files](#recent-projectsfiles)
- [Text editor section](#text-editor-section)
  - [Autocomplete](#autocomplete)
  - [Autocomplete adds block ends](#autocomplete-adds-block-ends)
  - [Font](#font)
  - [Font size](#font-size)
- [TH2 edit section](#th2-edit-section)
  - [Area pattern opacity (%)](#area-pattern-opacity-)
  - [Area symbol unit](#area-symbol-unit)
  - [Enable element transforms](#enable-element-transforms)
  - [Enable special border for ID set](#enable-special-border-for-id-set)
  - [Enable special border for slope line without l-size](#enable-special-border-for-slope-line-without-l-size)
  - [Enable special border for visibility off](#enable-special-border-for-visibility-off)
  - [Expand scraps of selected elements in the project tree](#expand-scraps-of-selected-elements-in-the-project-tree)
  - [Line symbol unit](#line-symbol-unit)
  - [Line thickness](#line-thickness)
  - [Loupe magnification](#loupe-magnification)
  - [Mouse button that pans the drawing](#mouse-button-that-pans-the-drawing)
  - [New line creation method](#new-line-creation-method)
  - [Open files with warnings in text mode](#open-files-with-warnings-in-text-mode)
  - [Point radius](#point-radius)
  - [Point symbol unit](#point-symbol-unit)
  - [Selection tolerance](#selection-tolerance)
  - [Show direction ticks on non-selected lines](#show-direction-ticks-on-non-selected-lines)
  - [Show line points](#show-line-points)
  - [Show loupe](#show-loupe)
  - [Snap angle](#snap-angle)
  - [Two-finger drag speed](#two-finger-drag-speed)
  - [Visualization method](#visualization-method)
- [Therion section](#therion-section)
  - [Debug log 1](#debug-log-1)
  - [Therion executable path](#therion-executable-path)
  - [Therion run parameters](#therion-run-parameters)

## Using settings

Changes made on the settings page are not applied immediately. They are held as draft values until you explicitly save or apply them.

### Resetting a single setting
Each setting has a reset button (↺) on its right side. Clicking it reverts that setting to its default value in the draft, without saving.

### Buttons
* **Save & Close**: applies all draft changes and closes the settings page. If any field contains an invalid value, the save is blocked and the invalid fields are highlighted.
* **Apply**: applies all draft changes but keeps the settings page open.
* **Cancel**: discards all draft changes and closes the settings page.
* **Reset all settings**: reverts all settings to their default values in the draft, without saving.

## Main section

### Auto save backup interval (minutes)
How often Mapiah backs up the files with unsaved changes, from 0 to 60 minutes; the default is 2, and 0 turns backups off. The field is a spin box, like _Recent projects/files_: type the number, or step it by one with its up and down buttons, or, while the field has focus, with the up and down arrow keys or the mouse wheel. The buttons stop at the ends of the range. Each backup holds the unsaved work of one file, so that work isn't lost if Mapiah or the computer stops unexpectedly (a crash, a power cut). Backups go to a folder of Mapiah's own and never over your files: only Save writes your files. See **Crash recovery** in the Mapiah home help for where that folder is and how the backups are recovered. Mapiah backs up only files that changed since their last backup, and waits for a drag on the drawing to end first. A file's backup is deleted when the file is saved, when its changes are undone or dropped, and when its tab or project is closed; all of them are deleted when Mapiah quits normally or when this setting is set to 0.

### Language
Selects the language used throughout the app interface. The default option follows the system locale. Changing this setting takes effect after applying and reopening any currently open pages.

### Recent projects/files
How many projects and files the recent projects/files list keeps, from 1 to 20; the default is 5. The field is a spin box: type the number, or step it by one with its up and down buttons, or, while the field has focus, with the up and down arrow keys or the mouse wheel. Lowering it drops the oldest entries from the list when the settings are applied; raising it again doesn't bring them back. See **Recent projects/files** in the Mapiah home help.

## Text editor section

### Autocomplete
When the autocomplete list of the `.th` and `thconfig` text editors opens: _Automatic_ (the default), while you type and with _Ctrl+Space_; _Only with Ctrl+Space_; or _Off_, never. See **Project text editor** in the help of the TH2 file edit page.

### Autocomplete adds block ends
When on (the default), choosing a word that opens a block, such as `survey`, `scrap`, `line` or `layout`, from the autocomplete list also adds the `end…` that closes it below, such as `endsurvey`. Turn it off to insert only the word. It can't be changed while _Autocomplete_ is _Off_.

### Font
Chooses the font of the file text in the text editors used for `.th`, `thconfig` and `.th2` files. Line numbers and the rest of Mapiah keep the built-in font. The default is _Noto Sans Mono (built in)_, the font that comes with Mapiah.

The field is a dropdown you can also type in. Its arrow lists the monospaced fonts installed on the computer that Mapiah can find, and typing narrows the list: on Linux, the ones the system reports, and on every platform, common ones such as _Consolas_, _Menlo_, _DejaVu Sans Mono_ or _JetBrains Mono_ when they are installed. You can also type the name of any installed font, even one the list doesn't show. A line below the field shows sample text in the chosen font and size.

A warning appears below the field, without stopping you from applying the choice, when:
* the font wasn't found: the editor then uses _Noto Sans Mono_;
* the font isn't monospaced: editing works, but columns and indentation won't line up.

The change takes effect in open editors as soon as it is applied.

### Font size
Controls the font size (in pixels) of the text editors used for `.th`, `thconfig` and `.th2` files, and of their line numbers. The default is `13`. Values are limited to the range from `6` to `48`. The change takes effect in open editors as soon as it is applied.

## TH2 edit section

### Area pattern opacity (%)
How opaque the fill of each area is under a Therion visualization method, from 0 to 100 percent; the default is 35. The fill is everything inside the area's outline: its pattern, the background some areas erase under their pattern (such as water and sump) and the shapes some areas are painted with (such as SBE's stalagmites and pillars). Below 100, what lies beneath the area, such as other areas, lines and images, shows through it. The outline itself is always drawn opaque. The field is a spin box, like _Recent projects/files_. Doesn't affect the **Mapiah placeholder** visualization method, whose areas are always faintly colored, nor selected areas, which are filled with a transparent green. This is a display-only setting and does not affect the data stored in the TH2 file.

### Area symbol unit
Controls the size (in pixels) of `u` in Therion's area patterns and area fills, such as UIS water, SKBB clay and SBE mudcrack and pillar. It's separate from **Point symbol unit** and **Line symbol unit**, so area fills can stay fine-grained while points and lines stay readable. Only affects the canvas when a Therion visualization method is selected. This is a display-only setting and does not affect the data stored in the TH2 file. The default is 20 pixels.

### Enable element transforms
When enabled, selected elements gain scale, rotate, and mirror actions in selection mode. Selection handles can be dragged to scale, clicking the selected elements enters rotation mode, and _H_ / _V_ mirror the current selection. The default is disabled (`false`).

### Enable special border for ID set
When enabled (default), elements with THID/ID set are painted with a dedicated special border on the canvas. Disable this if you prefer those elements to use only their normal symbol styling.

### Enable special border for slope line without l-size
When enabled (default), slope lines whose line segments do not define any `l-size` are painted with a dedicated special border on the canvas. This can help you spot slope lines that still need `l-size` information.

### Enable special border for visibility off
When enabled (default), elements with `visibility off` are painted with a dedicated special border on the canvas. Disable this if you prefer invisible elements not to receive extra visual emphasis while editing.

### Expand scraps of selected elements in the project tree
When enabled (default), selecting a point, line or area on the canvas expands its scrap in the project tree, so the element's row shows.

When disabled, a collapsed scrap stays collapsed. A selection icon on its row marks that it contains selected elements. You can still expand it with its arrow or with _Shift+K_.

### Line symbol unit
Controls the size (in pixels) of `u` in Therion's line symbols, such as the ticks of pits and walls and SBE's walkway. Points use **Point symbol unit** and area fills **Area symbol unit**, so each can be sized on its own. Only affects the canvas when a Therion visualization method (not **Mapiah placeholder**) is selected. This is a display-only setting and does not affect the data stored in the TH2 file. The default is 40 pixels.

### Line thickness
Controls the visual thickness (in pixels) of lines drawn on the canvas. This is a display-only setting and does not affect the data stored in the TH2 file.

### Loupe magnification
How much the loupe (see **Show loupe**) magnifies the drawing, relative to the current zoom: at 4, the loupe shows the drawing 4 times bigger than the drawing area does, whatever the zoom. From 2 to 10; the default is 4.

### Mouse button that pans the drawing
Chooses which mouse button pans the drawing when dragged: **Right button** (default) or **Middle button**. The other button then doesn't pan. A right click without dragging works as before, whichever button pans.

### New line creation method
Controls the behavior when creating a new line segment by clicking and dragging:
* **Mapiah quadratic**: the drag position is used as the single control point of a quadratic Bézier curve approximation. Hold _Shift_ while dragging to constrain that control point to the nearest multiple of the configured snap angle relative to the shared node.
* **xTherion cubic smooth**: the drag position becomes the next segment's future control point; the current segment's other control point is mirrored around the shared endpoint. Hold _Ctrl_ while dragging to lock the mirrored control point at a fixed distance, hold _Shift_ while dragging to constrain that future control point to the nearest multiple of the configured snap angle relative to the shared node, hold _Shift_ while setting a node to constrain it to the nearest multiple of the configured snap angle relative to the previous node, and hold _Alt_ after starting the drag to redefine only the next segment's future control point. In this mode, _Shift_ can also be combined with _Alt_. It tries to reproduce XTherion behaviour.

While drawing with either method, the last created node can also be nudged with _Arrow_, _Shift+Arrow_, _Alt+Arrow_, and _Alt+Shift+Arrow_.

### Open files with warnings in text mode
When enabled, a TH2 file with warnings (lines Therion reads differently than Mapiah, see the TH2 file edit help) opens in text mode, where warning markers show those lines, instead of as a drawing. It happens once each time the file is loaded: leaving text mode shows the drawing as usual. The default is disabled (`false`).

### Point radius
Controls the visual radius (in pixels) of points drawn on the canvas. This is a display-only setting and does not affect the data stored in the TH2 file.

### Point symbol unit
Controls the size (in pixels) of `u` in Therion's point symbols and in the text of Therion labels. Lines use **Line symbol unit** and area fills **Area symbol unit**, so each can be sized on its own. Only affects the canvas when a Therion visualization method (not **Mapiah placeholder**) is selected. This is a display-only setting and does not affect the data stored in the TH2 file. The default is 25 pixels.

### Selection tolerance
Controls how close the mouse cursor must be to an element (in pixels) for it to be considered clicked and selected. Increasing this value makes elements easier to click.

### Show direction ticks on non-selected lines
When enabled, direction ticks are drawn on all lines in the active scrap, regardless of selection. When disabled (default), only selected lines show direction ticks. Can also be toggled with **Ctrl+Alt+R**.

### Show line points
When enabled (default), every line point is drawn as a black circle whose diameter is 1.5 times the configured line thickness. The points remain visible on selected and non-selected lines, including lines in inactive scraps. Disable this setting to draw lines without these persistent points.

### Show loupe
When enabled (default), a loupe shows in the bottom left corner of the drawing area, above the scale bar, whenever the drawing is shown: a small window with the drawing magnified around the mouse cursor, which is always at its center, marked with a small crosshair. It follows the cursor, also while dragging. Before the mouse first comes over the drawing area, it shows the middle of the drawing area; when the mouse leaves the drawing area, it keeps showing where the cursor last was. The loupe itself stays in place while the cursor moves. To move it, drag the tab on its top edge: it can go anywhere over the drawing area, and it keeps that place in every file and after a restart. Double-click the tab to put it back in the corner. Clicks and drags over the loupe act on the drawing under it. The loupe doesn't show in text mode or when the drawing area is too small for it. Can also be toggled with **Ctrl+Alt+Z**. See **Loupe magnification** for how much it magnifies.

### Snap angle
Controls the angular increment (in degrees) used when snapping image rotation and new-line drawing constraints. While rotating an image, hold _Ctrl_ to snap the angle to multiples of this value. While drawing a line, hold _Shift_ to constrain a new node or a dragged control point to multiples of this value. Set it to `0` to disable snapping even while the modifier is held.

### Two-finger drag speed
How far a two-finger drag on a trackpad moves the drawing, as a multiplier of the fingers' movement: at `1`, the default, the drawing follows the fingers; `0.5` moves it half as far and `2` twice as far. Values are limited to the range from `0.1` to `10`. It also scales the drawing's movement after a quick flick on macOS. It doesn't change the mouse buttons or the mouse wheel.

### Visualization method
Selects how TH2 point, line, and area symbols are drawn. **Therion (default)** renders exactly what a real Therion run without a `symbol-set` layout option produces (Therion's own `thTrans.mp` default translation table) and is the default for new installs and setting resets. **Therion UIS**, **Therion SKBB**, **Therion AUT**, **Therion BCRA**, **Therion NSS** and **Therion NZSS** are Mapiah's equivalents of Therion's `symbol-set` layout option with that set (UIS, the Slovak SKBB, the Austrian AUT, the British BCRA, the American NSS and the New Zealand NZSS): each draws the chosen set's symbol wherever that set defines one, leaving `thTrans.mp`'s default in force everywhere else. Symbol sets whose symbols **Therion (default)** already draws everywhere, such as SBE and ASF, aren't offered, since they would look the same. **Mapiah placeholder** preserves the existing geometric rendering instead of any Therion symbol set.

## Therion section

### Debug log 1
When enabled, Mapiah shows extra Therion startup and run diagnostics. The default is disabled (`false`).

### Therion executable path
The full path to the Therion executable on your system. Required for the _Run Therion_ feature to work. Click the folder icon or tap the field to open a file picker and navigate to the Therion binary.

### Therion run parameters
Optional extra command-line options passed to Therion on every run (e.g. `-d` for debug mode, `-q` for quiet mode). Multiple options can be entered space-separated. The value is also editable directly in the Run Therion dialog and can be preset via the `--therion_run_parameters` Mapiah command-line argument. Default is empty (no extra options).
