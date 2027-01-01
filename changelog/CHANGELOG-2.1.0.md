<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Changelog

## 2.1.0 - not yet released

* New features:
  * The project tree shows where the files are: resting the pointer on the name of a file shows its full path, as its tab already did. _Copy path_, in the right-click menu of the files of the tree and of the tabs, copies it. Added `t4288`. [suggested by CaverBruce, #97]
  * _Open containing folder_, in the same menus, opens the folder of the file in the system's file manager, with the file selected where the file manager can do it. Added `t4289`. [suggested by CaverBruce, #97]
  * The project tree can show the files by folder, each one in its folder on disk, instead of under the file that reads it. The new button at the top of the tree, or Ctrl+Shift+B (⇧⌘B on macOS), changes from one way to the other. Mapiah remembers the way chosen for each project, and the new _Show project tree_ setting is for the others. Added `t4290`, `t4291`, `t4292` and `t4293`. [#97]
  * The list of project errors, above the project tree, says which file each error is in. [#97]
  * Linux: each release also has a `.tar.xz` file with only the program, to extract anywhere and run without installing anything, for Mapiah and for Mapiah Multiwindow. The installation instructions, in English and Portuguese, explain how to use it.
  * Linux: Mapiah and Mapiah Multiwindow are also available for 64-bit ARM computers, such as the Raspberry Pi 5 with a 64-bit system, as a deb, an rpm, a tar.xz and a Flatpak. The installation instructions, in English and Portuguese, say which file to download.
* Fixes:
  * In Mapiah installed from the AUR, the new version dialog and _About Mapiah_ link to the package's page in the AUR, `mapiah-bin` or `mapiah-multiwindow-bin`, instead of the GitHub release page.
  * French: the texts that changed in 2.0.0 are translated: the _Write the scrap ID on endscrap_ setting, _Écrire l'ID du scrap sur endscrap_, with its help, the title of the dialog that runs Therion, _Lancer Therion_, and the buttons that undo or redo the rename of a file, _Annuler le changement de nom_ and _Rétablir le changement de nom_, which were in English. The telemetry page says that the date is the one of your computer, and how long Mapiah keeps the paths of the files. Added a test to `t4129`.
  * The help of the settings says that _Write the scrap ID on endscrap_ also affects what is saved in the files, not only _Keep junk lines_. In English and Portuguese.
  * The help of the scrap sketches says how to open the _Sketch_ option. The help, and the warning shown for an image scaled or rotated on the canvas, no longer say that Therion doesn't scale or rotate sketches: the _Sketch_ option just doesn't save the scale and rotation set in Mapiah. In English and Portuguese. [with CaverBruce, #96]
  * The English texts and help follow the terms of the Therion Book more closely: _Join lines at coinciding extremities_ is now _Join lines at coinciding ends_, and the message about splitting a line that limits an area calls it a _border line_. The help always says _canvas_, no longer also _drawing area_.
  * The help says what the root file of a project is: the file the project is opened from, a configuration file or a `.th` file. In English and Portuguese.
  * The help of the drawing editor follows the order of the work: images, scraps, selecting, and then points, lines and areas, each followed by its commands. The project text editor, the text mode and the broken files are now at the end. New sections explain how to draw points, with the names of the stations, freehand lines and areas. The help no longer says that Therion always draws the scraps in the order of the file. In English and Portuguese. [suggested by CaverBruce, #66]
  * The help of the drawing editor starts with the usual sequence of a drawing: image, scrap, points, lines and areas. In English and Portuguese. [suggested by CaverBruce, #95]
  * The _Draw_ menu of macOS and the help list _Add freehand line_ before _Add line_, as the buttons do. [#95]
  * The rows of a `lookup` that start with a range, such as `[400 420]`, or with a quoted value are no longer shown as syntax errors, in configuration files and in `.th` files. Added `t4284`. [reported by CaverBruce, #94]
  * Project tree: the scrollbar no longer covers the dots, badges and buttons at the end of the rows, which couldn't be hovered or clicked there. [with CaverBruce, #93]
  * Project tree: the dot of a file with unsaved changes has a tooltip, _Unsaved changes_, so it isn't mistaken for the red dot of a file with problems. The help explains both dots. In English and Portuguese. [with CaverBruce, #93]
  * Text editor: the last line of a file is no longer partly hidden by the bottom of the window. [with CaverBruce, #92]
  * Zoom loupe: on macOS, the loupe no longer jumps ahead of the pointer when it starts to be dragged by its grip.
* Infrastructure maintenance:
  * The _Mapiah Linux_ workflow makes the `.tar.xz` from the same build as the deb and the rpm, and starts it on each distribution before publishing it. Added tests to `t4180`.
  * The _Mapiah Linux_ workflow builds the deb, the rpm, the tar.xz and the Flatpak of Mapiah and of Mapiah Multiwindow for 64-bit ARM too, on ARM runners of GitHub, and checks all but the Flatpak on the same distributions. A failure there doesn't hold back the files for Intel and AMD. The check for new versions looks for the files of the computer's architecture. See `packaging/README.md`. Added tests to `t3650`, `t4174` and `t4180`.
  * The _Mapiah Linux_ workflow no longer holds back the deb, the rpm, the tar.xz and the AUR packages when the servers of a distribution are unavailable. After some attempts, it skips the check on that distribution with a warning. At least one distribution with the deb and one with the rpm must still be checked. See `packaging/README.md`. Added `t4295`.
  * The _Mapiah Linux_ workflow also starts Mapiah and Mapiah Multiwindow on AlmaLinux 10, which has no Xvfb, in the one of the runner. Before, it only installed them there. Added tests to `t4295`.
  * The tests run as Linux by default, on every computer, instead of as Android, Flutter's default, whose widgets have other sizes, keys and menus (`test/flutter_test_config.dart`). `coding-guidelines.md` says how to test what depends on the platform. Added `t4287`.
  * `MAPIAH_TEST_PLATFORM=windows` runs the tests as Windows instead of as Linux, and the workflows that run the tests on Windows do so. `MAPIAH_TEST_PLATFORM=macos` runs them as macOS, as the workflows that run them on macOS do. All the tests now pass as the three.
  * The English glossary (`docs/english_glossary.md`) was checked against the Therion Book, whose terms Mapiah now prefers. It says why where Mapiah uses another one.
  * The _Mapiah Linux_ workflow updates the AUR packages, `mapiah-bin` and `mapiah-multiwindow-bin`, at each release. It makes each one in a container of Arch Linux, installs, starts and uninstalls it, and pushes it to the AUR once the deb is published. _Test only_ runs do all but the push. The SSH key is in a GitHub environment that only release tags can use. See `packaging/README.md`. Added `t4283`.
  * `AGENTS.md`: the commits of the work on an issue always mention it, branches are brought up to date with a rebase when possible, and everything enters `main` with a merge commit. `scripts/task_finish.sh` now merges the task's branch with a merge commit, which mentions the issues of its commits, instead of fast-forwarding `main`.
  * `flutter analyze` no longer checks the test shards that `scripts/test_fast.sh` generates. Those left by an earlier run made it fail after a test file was renamed or removed.
