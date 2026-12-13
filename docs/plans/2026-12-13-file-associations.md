<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# File associations: `.th`, `.th2` and `.thconfig` open in Mapiah

**Status:** Phase 1 implemented on 2026-12-13 (tests `t4081` and `t4053`), except its manual checks (section 5) and a first macOS build. Phase 2 not started. Decisions 10 and 11 confirmed by the user on 2026-12-13.

## 1. Goal

Double-clicking a `.th`, `.th2` or `.thconfig` file in the file manager (Linux), Explorer (Windows) or Finder (macOS) opens it in Mapiah, and Mapiah is offered as the default app for these files.

## 2. Current state

* `main.dart` accepts a positional path. `TH2FileTabsPage._runStartupFileActions` opens it by `MPOpenFileAux.kindOf`: a `.th2` file opens as a canvas tab; a `.th` or any other file opens as a project, through `MPDialogAux.runTherionAndOpenProjectInBackground`, which runs Therion for a `thconfig`. Only the first positional path is used.
* No platform declares the file types: neither the `.desktop` files, the Inno Setup script nor `Info.plist`.
* macOS doesn't pass files opened in Finder as arguments. It sends them to `NSApplicationDelegate.application(_:open:)`, which `AppDelegate.swift` doesn't implement.

## 3. Decisions

1. **Linux MIME types:** `text/x-therion-th`, `text/x-therion-th2` and `text/x-therion-thconfig`, each a sub-class of `text/plain`, so text editors are still offered. Defined in `packaging/linux/org.mapiah.mapiah.mime.xml`, installed as `share/mime/packages/org.mapiah.mapiah.xml`. Flatpak only exports MIME files named after the app ID. The `thconfig` type also matches a file named just `thconfig`, Therion's default config file name.
2. **Linux `.desktop` files:** both list the 3 types in `MimeType=` and pass the files with `%F` (`Exec=mapiah %F`, `Exec=AppRun %F`). `%F` hands all selected files to one process instead of starting one process per file.
3. **Linux metainfo:** `<provides><mediatype>` lists the 3 types, so software centers show them.
4. **AppImage:** the image bundles the MIME file and the `.desktop` file. Registering them is left to an AppImage integrator (AppImageLauncher, Gear Lever), as an AppImage can't register itself.
5. **Several files at startup:** every positional path is used. Each `.th2` file opens as a tab. The first file of any other kind opens as a project (decisions 10 and 11). Any further project files are skipped and logged, since only one project can be open. `MPOpenFileAux.startupFilesFrom` makes the split.
6. **Windows:** the installer registers one ProgID per extension (`Mapiah.th`, `Mapiah.th2`, `Mapiah.thconfig`). Each gets a description, the Mapiah icon and `shell\open\command = "{app}\mapiah.exe" "%1"`. The extension key's default value is set to it and its `OpenWithProgids` lists it. `Applications\mapiah.exe\SupportedTypes` lists the 3 extensions, and `ChangesAssociations=yes` refreshes Explorer. Root `HKA`: machine-wide for an admin install, per user otherwise. Uninstall removes all of it. Windows 10/11 don't let an installer override a default the user already chose (`UserChoice`). Mapiah is then one of the offered apps, and the user confirms it once.
7. **macOS types:** `Info.plist` exports the UTIs `org.mapiah.therion-th`, `org.mapiah.therion-th2` and `org.mapiah.therion-thconfig`, each conforming to `public.plain-text`. It declares them in `CFBundleDocumentTypes` with role `Editor` and `LSHandlerRank` `Owner`.
8. **macOS file events:** `AppDelegate` implements `application(_:open:)` and keeps the paths until Dart is ready. The method channel `org.mapiah.mapiah/open_files`, registered in `MainFlutterWindow`, has 2 methods:
   * `takePendingFiles` (Dart → native): returns the paths that arrived before Dart asked, and from then on the native side sends new ones at once;
   * `openFiles` (native → Dart): paths that arrived while Mapiah runs.

   At startup, `_runStartupFileActions` adds the pending paths to the positional ones (decision 5). Paths that arrive later open as from the "open project" picker: a `.th2` file opens as a tab; any other file first asks about the open project's unsaved changes, then opens as a project (decisions 10 and 11). `MPSystemOpenFilesAux` (Dart) wraps the channel.
9. **Linux and Windows, Mapiah already running:** in phase 1, a second Mapiah process starts. Phase 2 makes it hand the files to the running one.
10. **A `.th` opens silently:** a `.th` file given without a flag, or sent by macOS, opens as a project without the "Therion needs a configuration file" message, as from the project picker.
11. **No Therion run:** a `thconfig` file given without a flag, or sent by macOS, only opens the project; Therion doesn't run. This changes the command line too, since a file manager's launch can't be told apart from a positional argument. `--thconfig` still runs Therion.
12. **Files of the open project:** a `.th` or `thconfig` file macOS sends while Mapiah runs that belongs to the open project (`THProjectController.isProjectFile`) doesn't replace the project: it opens in a text tab, as from the project tree. The project's own root leaves the project as it is. Only files outside the project go on to decision 8's handling. Before this, such a file closed the project and opened itself as a new one, after the unsaved changes question. Phase 2 extends this to Linux and Windows.

## 4. Phases

### Phase 1: the associations

* Linux: MIME XML, both `.desktop` files, metainfo, Flatpak manifest, `AppImageBuilder.yml`.
* Windows: `[Registry]` and `ChangesAssociations` in `packaging/windows/mapiah.iss`.
* macOS: `Info.plist`, `AppDelegate.swift`, `MainFlutterWindow.swift`, `MPSystemOpenFilesAux`.
* Startup: several positional paths (decision 5).
* Tests: `t4081`, the packaging files agree with each other and with the 3 extensions, `startupFilesFrom`, `MPSystemOpenFilesAux` with a mocked channel; `t4053`, decisions 10 and 11 at startup and for files sent while Mapiah runs, and decision 12.
* Manual checks: see section 5.

### Phase 2: single instance (Linux and Windows)

When Mapiah is already running, a newly launched process passes its paths to the running one and exits. The running one opens them as in decision 8 and brings its window to the front. Options to evaluate: a lock file plus a local socket in the settings folder (one implementation for both platforms), DBus activation (`DBusActivatable=true`) on Linux, a named pipe or a package such as `windows_single_instance` on Windows. Flatpak sandboxing must allow the chosen channel between 2 instances of the same app.

## 5. Manual checks (phase 1)

Checked on 2026-12-13 on Linux, without installing: the MIME file, in a scratch MIME database (`update-mime-database`), gives `text/x-therion-th`, `-th2` and `-thconfig` for `a.th`, `b.th2`, `c.thconfig` and `thconfig` (`xdg-mime query filetype`). `desktop-file-validate` and `appstreamcli validate` accept the `.desktop` and metainfo files.

Still to check by hand, for each package: install it, then in the file manager, Explorer or Finder:
1. Each of `.th`, `.th2`, `.thconfig` shows Mapiah under "Open with", and Mapiah is the default (Windows: after confirming it once, if another app was the default).
2. Double-clicking a `.th2` file opens it in a canvas tab. Double-clicking a `.thconfig` file opens the project without running Therion. Double-clicking a `.th` file opens it as a project, with no message.
3. Selecting 2 `.th2` files and opening them opens both tabs in one Mapiah.
4. macOS only: with Mapiah running, double-clicking a `.th2` file opens it in the running Mapiah. A `.th` file of the open project opens in a text tab, and the open project's `thconfig` changes nothing. Opening another project's `.thconfig` file first asks about unsaved changes, if there are any.
5. Uninstalling (Windows, Flatpak) removes the associations.

| Package | Result |
|---|---|
| Linux Flatpak | |
| Linux AppImage (through Gear Lever or AppImageLauncher) | |
| Windows installer | |
| macOS (first build compiles the new `AppDelegate.swift`) | |

## Keep this document current

Update the status line and the decisions when a phase lands or a decision changes.
