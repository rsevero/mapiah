<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Changelog

## 1.8.0 - not yet released

* New features:
  * Mapiah for Linux is now also available as deb and rpm packages, on the release page. They add Mapiah to the applications menu and open `.th`, `.th2` and `.thconfig` files. See the [installation instructions](../auxiliary/install_instructions/installation.md#option-3-install-the-deb-or-rpm-package).
  * On Arch Linux and the distributions based on it, Mapiah can be installed from the AUR, with the `mapiah-bin` package. See the [installation instructions](../auxiliary/install_instructions/installation.md#option-4-install-from-the-aur-arch-linux).
  * In _About Mapiah_, the name of the release is now the link to its page, instead of being followed by the URL.
  * Help: _Equate stations_ and _Autocomplete_ are rewritten to be easier to read, with steps and shorter paragraphs, in English and Portuguese.
  * Help: the main page is rewritten in the same way, in English and Portuguese, with an index and a heading for each subject. It now says that Ctrl+O also opens `.th2` files, and that files given on the command line without an option are ignored when `--th2` is used.
  * Help: the first half of the drawing editor's page, from _Top bar_ to _Text mode_, is rewritten in the same way, in English and Portuguese, and the Portuguese page now has its sections in the order of the English one.
  * Help: the second half of the drawing editor's page, from _Edit window_ to _Zoom and panning_, is rewritten in the same way, in English and Portuguese. It also corrects what the page said about the selection window, clicks on area borders, the tolerance of _Simplify lines_ and the visibility of image grids, and explains how to finish a line.
  * Help: the settings page and the _Run Therion_ dialog's page are rewritten in the same way, in English and Portuguese. The settings page now has every setting, such as _Nudge factor_ and _Share anonymous usage data_, with its default value.
  * Help: the keyboard shortcuts of the drawing editor are grouped by subject, and include some that were missing, such as Enter to finish a line. The pages on telemetry, on Therion not found and on Flathub are shorter and clearer, in English and Portuguese.
  * _Help_ (F1) and _Keyboard Shortcuts_ (Ctrl+K) show the pages of the main page when no file is open, and those of the drawing editor otherwise. Until now, the main page's help couldn't be opened in Mapiah.
  * Fields for numbers with decimals accept a comma or a point, as in `0,5` and `0.5`: in the settings, _Fix station…_, the options of the elements and the size of an SVG image. The comma becomes a point as you type, since Therion needs a point in its files.
* Fixes:
  * English: the names of symbols and options and some commands now have a capital only in their first word, as the other texts do: _Water flow_, _Station names_, _Replace all_ and _Zoom options_, for example.
  * Some texts of the interface, in English and Portuguese, now use the terms of their glossaries, as the help pages do: _Configuration file_ instead of _THConfig file_, _line points_ instead of _end points_, _Edit line_ instead of _Node/line edit_, _Project tree width_, _File name_ and _ID_, among others.
  * With a drawing open, Ctrl+K opened _Keyboard Shortcuts_ twice, one over the other. On macOS, Command+K now opens it everywhere, not only from the drawing area. Added `t4176`.
  * Portuguese: the canvas is now always called _área de desenho_, in the interface and in the help pages, which used both that and _canvas_.
  * macOS: Ctrl+click on a row of the project tree or on a file tab opens its right-click menu, as in other macOS programs. To select several rows, use Command+click, which already did it. Added `t4179`.
  * A click on the row or the tab whose right-click menu is open now closes the menu, as a click elsewhere does. Added a test to `t4179`.
  * Adding an image now always zooms to the whole file, so the image is wholly shown. Only the top left corner of a big one showed, which was often blank, as if the image were missing. Added `t4178`.
  * Removing an image while it was being moved, scaled or rotated no longer shows _No element with index_ at each move of the mouse. Added a test to `t4178`.
  * In the text editors, the line numbers and the markers of the errors stay beside their lines after a line too long for the window, which takes several rows. They were too high, and going to a line, as from an error, stopped too early. Added tests to `t4147`.
* Infrastructure maintenance:
  * The macOS DMGs are made again. `scripts/create_dmg.sh` wrote relative paths in appdmg's layout file, which appdmg resolves from that file's folder, `build/`, so it never found the app: the _Build MacOS_ workflow of Codemagic failed for the `v1.7.0` tag. The paths are now absolute. Its check of the app icon no longer fails when the app has many assets, and `scripts/verify_dmg.sh` now also finds volumes with spaces in their names, such as _Mapiah Multiwindow_.
  * The Codemagic workflows _Test MacOS_ and _Test MacOS app_ run the tests with `scripts/test_fast.sh`, in parallel shards, one per processor, instead of a plain `flutter test`. The durations of the test files are kept in Codemagic's cache. The workflows that build keep the plain `flutter test`.
  * The macOS builds of Codemagic and GitHub ask Flutter for a universal app, since a future Flutter release will build only for Apple silicon by default. `scripts/create_dmg.sh` now fails when the app lacks the code for Intel or for Apple silicon Macs.
  * Removed the `open_file` package, which Mapiah no longer used. Its macOS plugin also gave deprecation warnings in each macOS build.
  * The _Build MacOS_ workflow of Codemagic publishes nothing when any of its steps failed. Codemagic runs the publishing script even then, so a DMG that failed its check would still have been published. The Multiwindow DMG, whose failure doesn't hold back Mapiah's, is now also published only when it passed its check.
  * Added a study of deb, rpm and AUR packages for Mapiah, `docs/studies/2026-12-24-deb-rpm-aur-packages.md`: what they need, the problems found in the current Linux build, and the work involved. Its first phase, deb and rpm files on the release page, has a plan: `docs/plans/2026-12-24-deb-rpm-packages.md`.
  * English glossary (`docs/english_glossary.md`), with one term for each concept in the English texts, and a plan to make all the help pages easier to read (`docs/plans/2026-12-23-help-pages-readability.md`).
  * The _Mapiah Linux_ workflow makes the deb and the rpm from one build, with nFPM (`packaging/linux/native/`), and publishes them only after installing, starting and uninstalling them on Debian, Ubuntu, Fedora, openSUSE and AlmaLinux. They tell Mapiah which package it is in a file, `data/package`, for the About dialog, the check for new versions and the telemetry, with the new build types `deb` and `rpm`. `create_test_vms.sh`, in the same folder, makes virtual machines with Ubuntu, AlmaLinux and openSUSE to try them by hand.
  * `scripts/update_flutter_and_mapiah_version.dart` writes the released version in the Linux metainfo file, which software centers show: it still said 0.2.5.
  * `packaging/linux/aur/` has the recipe of the AUR package `mapiah-bin`, which installs the deb of the release, and the script that fills it in for each version. Mapiah recognises the package in _About Mapiah_ and in the telemetry, with the new build type `aur`, and tells about a new version only once the AUR has it.
  * The Linux and Windows builds no longer have the library of the `jni` plugin (`libdartjni.so` and `dartjni.dll`), which only the Android plugins use and which needs Java. The builds of GitHub had it because its machines have Java. Added `t3655`.
  * Plan to make Mapiah follow Apple's guidelines on macOS (`docs/plans/2026-12-24-macos-guidelines.md`): Command as the main key instead of Ctrl, right clicks, the menu bar, windows, dialogs and accessibility.
