<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# TODO

## Version 1.0
[X] - Remove `libdartjni.so`, which needs Java and only the Android plugins use, from the AppImage and the Flatpak too, and its Windows version from the installer, if Mapiah works without it in the deb and the rpm. On Linux, do it in `linux/CMakeLists.txt` and drop the line that removes it in `packaging/linux/native/build_packages.sh`.
[X] - Mapiah Multiwindow as deb, rpm and AUR packages, installed next to Mapiah: its own package name (`mapiah-multiwindow`, and `mapiah-multiwindow-bin` in the AUR), folder, command, `.desktop` file and icons, without the file associations, which stay Mapiah's. It needs a small change in `linux/my_application.cc`, so desktops don't take its windows for Mapiah's, and the check for new versions must look for its own files. See section 8 of `docs/studies/2026-12-24-deb-rpm-aur-packages.md`.
[X] - Freehand drawing tool. [requested by Edvard]
[X] - Show shortcuts related to current state on status bar. [requested by Edvard]
[X] - Overlay dialogs should be draggable outside the main Mapiah Window.
[X] - Create text editor font settings
[X] - "Add line segments" (/ keyboard shortcut) has no button when editing line segments.
[X] - Create "unsaved-changes guard".
[X] - Create a "create THIDs for all elements" command.
[X] - Create a "Open recent projects" entry.
[X] - Create auto save for backup reasons.
[X] - Fix: when clicking on an file element of a th2 file not yet drawn, the file is not drawn.
[X] - Fix: button "New project" not working.
[X] - Implement = and + (Shift+=) as zoom in.
[X] - Implement - and _ (Shift+-) as zoom out.
[X] - Implement trackpad 2-finger drag to pan and pinch to zoom in/out.
[X] - Let the zoom percentage on the right bottom corner be editable by the user.
[X] - Update the Linux Flatter workflow.
[X] - Create th and th2 files inside an existing project.
[X] - th and thconfig files should also be detachable as the th2 ones.
[X] - Create a small window that remains over the drawing area with a zoomed in version of the drawing. This small window should have the cursor centered all the time.
[X] - Check if th2 files can load faster.
[X] - Make XVI files load faster: a 1.8 MB XVI file takes about 350 ms to parse.
[X] - Make the drawing faster on big th2 files: each frame of a file with about 74,000 elements takes about 0.5 s to draw, so its first view and every pan or zoom are slow.
[X] - Pan big th2 files faster at the zoom that fits the whole file: a frame of a file with about 74,000 elements and its xvi sketch still takes about 0.3 s, mostly GPU drawing (the xvi sketch about 80 ms, the line points about 40 ms). Draw the reused recording into an image (Picture.toImageSync) while the zoom and the drawing stay the same, so a pan only moves the image.
[X] - Pan big th2 files without pauses when the screen leaves the area drawn into the pan image: the whole image (the screen plus half a screen around it) is drawn again, which takes up to about 0.65 s on a file with about 74,000 elements. Split it into tiles (e.g. 1024 px) and draw only the new ones as the screen moves.
[X] - Merge every layer under the selected elements into a single pan image, instead of one image per layer, to save memory (about 54 MB per image on a 1193x712 screen at 2x): the images (XVI sketches, raster and SVG images), the non-selected scraps, the IDE bridge halos (with `--ide_bridge`) and the non-selected elements, in this order. The layers changing at different times is no problem: the image is made on a pan and nothing changes during a pan; a change after it throws the image away and the next pan makes it again. A change that arrives during a pan (an IDE bridge halo update, a raster image that finishes loading) does the same, without waiting for the pan to end. Whether it is made depends on the layers' recordings together (`mpCanvasRecordingRasterizeMinBytes`). Raster and SVG images must be drawn in canvas coordinates, with their loading out of their widgets, and the image operation's overlay (its handles) drawn above the image, not in it.
[X] - Check why the pre-commit hook is taking so long to run.
[X] - Check if settings page can appear faster.
[X] - Check if XVI image loading can be faster.
[X] - Parse XVI files off the UI thread: XVIFileParser.parse runs inside getXVIFile(), called from the widget build and bounding box code, so the parse (about 45 ms for a 1.8 MB file) freezes the UI. Run it in a background isolate (Isolate.run) and draw the XVI when it's ready; getXVIFile() callers (snap controller, bounding boxes, user interaction) must handle an XVI file that isn't loaded yet.
[X] - Draw XVI sketch lines faster: each segment is a separate canvas.drawLine (about 78,000 for a 1.8 MB file) and the painters are rebuilt on every pan or zoom. Draw each sketch line with one canvas.drawPoints(PointMode.polygon, ...) call or one Path per color: recording went from about 23 ms to about 4 ms in a benchmark.
[X] - Implement Bezier curve line segments editing by click and dragging on the line itself.
[X] - Create a shortcut that pans the view to show the other end of a line. Only available when a line, and only one line, is selected. Try to identify if one end of the selected line is on view. If it is, pan to center the other end. If no selected line end is visible, pan first to the start of the line. If both ends are visible, do nothing. If anything different than a single line is selected, do nothing. Create a FAB button for it too.
[X] - When a missing th2 file (a x-section) is included (input line uncommented), the error does not disappear from the project.
[X] - When there are th and th2 files in the project folder and its subfolders, they should appear on the project tree in a distinct way and there should be an easy way to include then in the project.
[X] - When the user clicks on a th file, the cursor should be at the top of the file.
[X] - Translate Mapiah to French: interface, help pages, installation instructions and user guide.
[X] - Keep an undo history for each `thconfig` and `.th` file, also after its tab closes, with _Undo_ and _Redo_ buttons on the toolbar of text tabs.
[X] - Create a find/replace option in text editor mode. Already there: Ctrl+F, or the magnifying glass of the text editor's toolbar, finds and replaces in the active file; Ctrl+Shift+F, or the magnifying glass at the top of the project tree, finds and replaces in all the project's files. In both, _Toggle replace_ shows the replace field.

## Version 2.0
[X] - Check if the use of Ctrl and Command in the macOS releases follows the usual macOS conventions: keyboard shortcuts, clicks and drags with them, and how the menus, tooltips and help pages show them. Done in steps 1 to 7 of `docs/plans/2026-12-26-platform-changes-work-plan.md`.
[X] - Open/edit/save thconfig files.
[X] - Run Therion using the opened thconfig file.
[X] - Equate stations of different surveys from the project tree.
[X] - Fix a station (its `fix` line, with a `cs` line before it) from the project tree.
[X] - Set the input and output coordinate systems (cs) of the project.
[X] - Show Therion output log while running Therion from Mapiah.
[X] - Show points, lines and areas using Therion symbology [requested by Marco Corvi]
[X] - Rename a station in the whole project: its data lines, `fix`, `equate`, `station`, `extend` and `mark` lines, and the station points (`-name`) of the drawings.
[X] - Rename a survey in the whole project: its `survey` line and every reference to it, such as the stations named `name@survey`, `equate` lines, `select`/`unselect` and the `-scrap`/`-survey` references in the drawings.
[X] - Join scraps, points and lines (Therion's `join` command) from the project tree and the canvas, and list, edit and remove the project's `join` lines.
[X] - Rename a scrap in the whole project: its `scrap` line and every reference to it, such as the `map` blocks that list it, `join` lines, `select`/`unselect` and the `-scrap` option of section points.
[X] - A project undo stack: one undo step for a project command that changes several files, such as _Rename station…_, _Rename survey…_ and _Rename scrap…_, holding each `.th` file's previous text and each `.th2` file's command, and working only while none of those files changed since. Each text file already keeps its own undo history, with each project command's steps sharing a group id (`docs/plans/2026-12-16-text-file-undo-history.md`). Done in `docs/plans/2026-12-26-project-undo.md`, after `docs/plans/2026-12-26-drawing-undo-history.md`, which keeps the undo history of `.th2` files when they are saved.
[X] - On the text editor: create some kind of indication of the righ most column the points where there are texts selected or changed (and not saved). The available vertical space on the screen always represents the whole file and small colored dashes are included pointing to the positiojn where there are selected or changed lines (each of the 2 cases with a different color). Its like zed and vscode do.
[X] - On the rename, fix and equate station dialogs check for oportunities of enter also jumping to the next field as the tab key does.
[X] - Fix "Mapiah's .th2 parser rejects -from, which Therion accepts".
[X] - When setting `-close on` for a line in Mapiah, if the line's start and end points don't coincide, add a line segment joining them. If the line's first and last segments are both straight, add a straight line segment. Otherwise, add a Bézier curve that connects smoothly to the first and last segments that are Bézier curves, and with a corner to a straight one.
[X] - Replace CocoaPods with Swift Package Manager in the macOS project.
[X] - Rename file used in project. Done in `docs/plans/2026-12-27-rename-project-file.md`.
[X] - Update the AUR packages, `mapiah-bin` and `mapiah-multiwindow-bin`, from the _Mapiah Linux_ workflow, once the first version was published by hand (2.0.0, see `packaging/README.md`). A job after the deb is published makes the package in an Arch Linux container, installs, starts and uninstalls it, and only then pushes it to the AUR; _Test only_ runs do all but the push. Keep it secure: an SSH key used for nothing else, in a GitHub environment that only release tags can use, given only to the step that pushes, and the AUR's host key written in the workflow.

## Version 2.1
[X] - Arm version for Linux: the deb, the rpm, the tar.xz and the Flatpak of Mapiah and of Mapiah Multiwindow are done. Still without one: the AppImages, as `appimage-builder` has no ARM release.
[X] - Create arm version for Windows.
[X] - Create a pure binary Linux release file.
[X] - Show where the project's files are: their full path in the project tree, _Copy path_ and _Open containing folder_ in the menus of the files and of the tabs, and the project tree by folder. [suggested by CaverBruce, #97]

## After version 2.1.0
[ ] - Raster images tracing.
[ ] - Linux Multiwindow release: go back to Mapiah's Flutter version (`MULTIWINDOW_FLUTTER` in `.github/workflows/linux.yml`) once a stable Flutter fixes flutter/flutter#198260.
[ ] - Move the GitHub workflows that use `macos-15-intel` (`macos-tests.yml`, `macos.yml` and `build-macos.yml`) to `macos-26-intel` before August 2027, starting with `macos-tests.yml`. GitHub deprecates its macOS 15 images on 2027-08-02 and removes them on 2027-11-29, see actions/runner-images#15456. First check that the problems reported with `macos-26-intel`, such as actions/runner-images#15596 (hangs in the middle of a job), are fixed.
[ ] - Monitor these Therion pull requests and adjust Mapiah when each one is merged, closed or changed. Check them with `gh pr view <number> -R therion/therion`, and see in which Therion release a merged one comes out:
  * [#833](https://github.com/therion/therion/pull/833), `endscrap` accepts every ID `scrap` does, such as `x.s`. Until then, Mapiah warns about these IDs on `endscrap` and leaves them out of the ones it writes (`THIDAux.isKeyword`, `TH2FileWarningKind.endscrapID`, `docs/plans/2026-12-25-rename-scrap.md`). Once released, decide from which Therion version on to write them, as older versions still stop at them, and update the warning, its texts and the help.
  * [#834](https://github.com/therion/therion/pull/834), scrap and map IDs with an apostrophe, such as `s'1`, no longer break Therion's SQL export. Until then, the exported file can't be loaded, with no error from Therion. Decide whether Mapiah should warn about these IDs, in _Rename scrap…_ for example, for the versions without the fix.
[ ] - Mouse pointers drawn by Mapiah, starting with the one to add a point. The trial, with the `native_mouse_cursor` package, is on the branch `feat_native_mouse_cursor_trial`. Still to do there: the tests by hand on Windows and macOS (section _Custom pointer when adding a point_ of its `docs/plans/2026-12-26-platform-changes-manual-tests-*.md`), the first macOS build with the package, and Mapiah Multiwindow, which keeps the system's pointers.
[ ] - Mouse pointers that show what Ctrl, Shift and Alt change in a click or drag, after the item above: `docs/plans/2026-12-27-modifier-mouse-pointers.md`.
[ ] - Linux: delete the old settings files, and those of Mapiah 1.3 and earlier, only when both new files exist and can be read, once few people still use the versions that read them. See decision 4 and step 8 of `docs/plans/2026-12-25-linux-guidelines.md`.
