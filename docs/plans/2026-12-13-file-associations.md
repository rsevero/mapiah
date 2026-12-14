<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# File associations: `.th`, `.th2` and `.thconfig` open in Mapiah

**Status:** Phase 1 implemented on 2026-12-13 (tests `t4081` and `t4053`), except its manual checks (section 5) and a first macOS build. Phase 2 in progress (section 6): steps 1 to 3 implemented on 2026-12-13: the Dart side (test `t4082`), Linux (`linux/main.cc`, `linux/my_application.cc`) and Windows (`windows/runner/single_instance.cpp`, `main.cpp`, `flutter_window.cpp`). Linux checked by hand on a release build (section 6.6); the Windows code compiles without warnings in a release build (the _Mapiah Windows build_ workflow, run 49162429826, on 2026-12-13), but hasn't run on Windows yet. Phase 2 is the full version, with a question when the double-clicked file is another project, chosen by the user on 2026-12-13, as were decisions 18 and 24. Decisions 10 and 11 confirmed by the user on 2026-12-13.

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
9. **Linux and Windows, Mapiah already running:** in phase 1, a second Mapiah process starts. Phase 2 makes it hand the files to the running one (section 6).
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

### Phase 2: one Mapiah at a time

See section 6.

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

## 6. Phase 2: one Mapiah at a time

### 6.1 Goal

While Mapiah runs, opening a file from the file manager, Explorer, Finder or the command line sends it to the running Mapiah instead of starting another one. Starting Mapiah without a file, as from the application menu, still starts a second Mapiah, as today. The running Mapiah opens it in a way that suits the open project, and asks when the file is another project. A second Mapiah, with a project of its own, is still possible, but only when asked for.

Why: a second Mapiah has no link to the first. If both have the same file open, each overwrites the other's changes on save. Each double-click also adds another window.

### 6.2 What the running Mapiah does with a file

The same rules on the 3 platforms, for the files a launch sends (decision 13). They extend decisions 8, 10, 11 and 12:

| File | Running Mapiah has no project | The file belongs to the open project | Anything else |
|---|---|---|---|
| `.th2` | Opens in a canvas tab | Opens in a canvas tab, or brings its tab to the front | Opens in a canvas tab, outside the project |
| `.th` or `thconfig` that is the open project's root | — | Nothing changes: the window comes to the front | — |
| Other `.th` or `thconfig` file of the open project | — | Opens in a text tab, or brings its tab to the front | — |
| `.th` or `thconfig` file outside the open project | Opens as the project (decisions 10 and 11) | — | **Asks** (decision 15) |

In every case, the running Mapiah's main window comes to the front (decision 19).

### 6.3 Decisions

13. **Each platform's own mechanism, then one channel to Dart.** The handover happens in native code, before Flutter starts in the new process. The new process exits before it shows a window, and before the Dart engine starts. The running Mapiah's native side sends what it received to Dart over the phase 1 channel `org.mapiah.mapiah/open_files`, which then serves all 3 platforms. A new method, `openCommandLine`, carries `{cwd, arguments}`: the new process's working directory and its arguments, unparsed. `openFiles` (macOS) stays as it is. `takePendingFiles` returns the command lines received before Dart was ready, as well as macOS's files. `MPSystemOpenFilesAux.isSupported` becomes true on all 3 platforms. This is simpler than one Dart implementation with a lock file and a loopback socket: there's no token to protect the socket, no window flash and no Flatpak network dependency, and on Linux the window activation comes for free (decision 19).
14. **Command lines are parsed as at startup.** The argument parsing moves from `main()` to `MPCommandLineAux.parse(arguments, cwd)`, used both by `main()` and for received command lines. Relative paths resolve against the sender's `cwd`, not the running Mapiah's. Positional files follow section 6.2. `--th2` files open in tabs. `--thconfig` opens its project, after the question when another project is open, and runs Therion, as at startup. `--therion_run_parameters` sets its setting, as at startup.
15. **The question.** When a `.th` or `thconfig` file outside the open project arrives while a project is open, a dialog asks:
    * Title: _Open another project?_
    * Text: _Mapiah has the project {open project} open. What do you want to do with {new project}?_
    * Buttons: _Replace the open project_ (asks about the open project's unsaved changes first, as _Close project_ does), _Open in a new Mapiah window_ (decision 16), _Cancel_.

    `Esc` is _Cancel_. The dialog's bottom buttons use `MPDialogBottomWidget`. Its texts are in the `.arb` files (EN and PT). The help pages (EN and PT) describe the dialog and decision 18. With several such files in one launch, only the first is asked about; the others are skipped and logged, as at startup (decision 5).
16. **_Open in a new Mapiah window_ starts a second Mapiah** with `--new_instance` and the file. `--new_instance` skips the handover (decision 17), so the new Mapiah opens the file itself. It is started detached, so either Mapiah can quit first:
    * Linux, AppImage: the `.AppImage` file named by the `APPIMAGE` environment variable. `Platform.resolvedExecutable` lives inside the AppImage's mount, which goes away when the first Mapiah quits.
    * Linux, Flatpak: `flatpak-spawn` (the Flatpak portal's `Spawn`), which starts a new sandbox of the same app. A child process in the same sandbox would die when the first Mapiah quits. Checked on 2026-12-13 (section 6.6.1): the new sandbox opens the project with the same `--filesystem=host` access, and outlives the first Mapiah.
    * Linux, native build, and Windows: `Platform.resolvedExecutable`.
    * macOS: the button isn't shown. A second copy of a sandboxed app can't read the file without the security-scoped access Finder gave the first one, and Mac apps are expected to run once. On macOS the dialog offers _Replace the open project_ and _Cancel_ only.
17. **Who is "the running Mapiah".** The first Mapiah of the user's session that was started without `--new_instance` or `--ide_bridge`, with or without files (decision 18). `--ide_bridge` (`docs/ide_bridge_protocol.md`) counts as `--new_instance`: the IDE's link belongs to the Mapiah it started. A Mapiah started with `--new_instance` neither receives nor sends files, so it never takes another Mapiah's place. When the first Mapiah quits, the next launch takes its place. Only release builds take part: debug and profile builds (`flutter run`, `scripts/task_run.sh`) always run on their own, so a development build never sends its files to an installed Mapiah, or the other way around.
18. **A launch without files runs on its own, as today.** Starting Mapiah from the application menu, the Start menu or a terminal without arguments starts a second Mapiah when one already runs; only a launch with arguments (files or flags) is sent to the running Mapiah. This keeps today's easy way to get a second Mapiah, so no _New Mapiah window_ menu entry is needed on any platform. A launch without files still becomes the running Mapiah (decision 17) when no other Mapiah is running, so that files double-clicked afterwards go to it. A second Mapiah started this way neither sends nor receives files. If the running Mapiah quits while such a second Mapiah stays open, the next launch with files becomes the running Mapiah and starts a new window instead of using the one left open: an accepted limit.
19. **Bringing the window to the front.**
    * Linux: `GApplication` passes the launcher's startup notification ID (X11) and activation token (Wayland's xdg-activation) to the running Mapiah with the command line. `gtk_window_present` on the main window, in the `command-line` handler, uses them. Without them, a Wayland compositor only marks the window as wanting attention.
    * Windows: Windows only lets the foreground process give the foreground away. The new process, which Explorer just started and so holds that right, calls `AllowSetForegroundWindow` with the running Mapiah's process ID before it sends the command line. The running Mapiah then calls `SetForegroundWindow` (restoring the window first if it is minimized).
    * macOS: already done by the system.
20. **Linux: `GApplication`'s own uniqueness.** `my_application.cc` creates its `GtkApplication` with `G_APPLICATION_NON_UNIQUE`, which turns this off. Release builds use `G_APPLICATION_HANDLES_COMMAND_LINE` instead, without `NON_UNIQUE`. A second launch then finds the running Mapiah's DBus name, `org.mapiah.mapiah` on the session bus, and `GApplication` sends it the command line and the working directory, then exits. In the running Mapiah, the `command-line` signal sends `openCommandLine` to Dart (or keeps it until Dart asks, as on macOS) and presents the window. The first launch handles its own command line in `activate`, as today. `main.cc` reads `--new_instance` before creating the application and then keeps `NON_UNIQUE`. A launch without arguments (decision 18) registers without `NON_UNIQUE` too, so it owns the name when it is the first; when `g_application_get_is_remote` says another Mapiah owns it, `main.cc` drops that application and runs a new one with `NON_UNIQUE` instead of sending anything. Without a session bus, `GApplication` runs the launch on its own, as today. Flatpak lets an app own the DBus names under its own ID, so the Flatpak needs no new permission. The AppImage, the Flatpak and a native install of the same release share the name: whichever runs first receives the files of the others. That's fine, since all are the same Mapiah.
21. **Windows: a named mutex and `WM_COPYDATA`.** In `windows/runner/main.cpp`, before the Flutter engine starts, a release build creates the mutex `Local\org.mapiah.mapiah`, scoped to the user's session. If it was created, this Mapiah is the running one and its main window gets the property below. If it already existed and the launch has no arguments (decision 18), Mapiah starts on its own, without the property. If it already existed and the launch has arguments:
    * find the running Mapiah's main window: the top-level window that has the window property `org.mapiah.mapiah.main`, which the main window sets on itself when created. The Flutter window class name is shared by every Flutter app, so it can't be used;
    * send it `WM_COPYDATA`, with `dwData` `0x4D50434C` (`MPCL`) and the working directory and each argument in UTF-8, each ending with a NUL byte, after `AllowSetForegroundWindow` (decision 19). Paths can't hold a NUL, so nothing needs escaping;
    * exit.

    If the window isn't found, because the first Mapiah is still starting, retry every 100 ms for up to 5 s, then start on its own. In the running Mapiah, `FlutterWindow::MessageHandler` handles `WM_COPYDATA`: it sends `openCommandLine` to Dart (or keeps it until Dart asks) and brings the window to the front. This also gives Explorer's multi-file open (one process per file with `"%1"`) a single Mapiah.
22. **macOS** needs no new mechanism: the system already sends files to the running Mapiah (decision 8). Phase 2 adds the question (decision 15, without the new window button), and command lines from a terminal (`open -a Mapiah --args …` or the binary) keep starting a new Mapiah, as macOS does for any app started from its binary.
23. **Files that don't exist** (a deleted file still in the file manager's recent list) are logged and skipped, with a snack bar naming them, instead of opening an empty tab.

### 6.4 Steps

1. **Dart side:** `MPCommandLineAux.parse` (moved from `main()`), `openCommandLine` in `MPSystemOpenFilesAux`, the section 6.2 rules in one place, `MPOpenFileAux.actionFor(path, project)`, used by both `openSystemFiles` and received command lines, and the question dialog with its strings and help pages. Works with macOS right away.
2. **Linux:** decisions 18 to 20 in `linux/main.cc` and `linux/my_application.cc`, and `--new_instance` for the AppImage and the Flatpak (decision 16).
3. **Windows:** decisions 18, 19 and 21 in `windows/runner/` (`main.cpp`, `flutter_window.cpp`, `win32_window.cpp`).
4. **Manual checks** (section 6.6) on each platform and package.

Each step is a commit of its own, with tests, and leaves Mapiah working: before step 2 or 3, its platform keeps phase 1's behavior.

### 6.5 Tests

* `MPCommandLineAux.parse`: every flag, relative paths against `cwd`, `--new_instance`, the errors `main()` gives today.
* `MPOpenFileAux.actionFor`: every cell of the section 6.2 table, with paths that differ only by `..` or `.`. Paths are compared after `THProjectPathResolver.canonicalize`, which normalizes them but doesn't resolve symbolic links or case; a file reached through a link or with a different case counts as another file, as it does in the project tree.
* `MPSystemOpenFilesAux`: `openCommandLine` and `takePendingFiles` with command lines, through a mocked channel, as `t4081` does.
* Widget tests: the question (each button; `Esc`; no _Open in a new Mapiah window_ on macOS; unsaved changes asked after _Replace the open project_); a received command line opening each kind of file, with and without a project; `--thconfig` received runs Therion after the question.
* Starting the second Mapiah (decision 16): the executable and arguments for each package, through an injected process starter.
* The native code (C++ on Linux and Windows) has no unit tests; section 6.6 checks it.

### 6.6 Manual checks (phase 2)

For each package, Linux on both X11 and Wayland:
1. With Mapiah running and minimized or behind another window, double-click a `.th2` file: it opens in the running Mapiah, which comes to the front; no second Mapiah starts.
2. With a project open, double-click one of its `.th` files: it opens in a text tab. Double-click its `thconfig`: nothing changes, and the window comes to the front.
3. With a project open, double-click another project's `thconfig`: the question appears. Check each button. _Open in a new Mapiah window_ starts a second Mapiah with that project; quit the first one and check that the second keeps running (AppImage, Flatpak). Then double-click a `.th2` file: it goes to the first Mapiah, not the second.
4. Select 3 `.th2` files in the file manager or Explorer and open them: one Mapiah, 3 tabs.
5. Launch Mapiah from the application menu or the Start menu while it runs: a second Mapiah starts, as today. Then double-click a `.th2` file: it goes to the first Mapiah. Quit both, start Mapiah from the menu, then double-click a `.th2` file: it goes to that Mapiah.
6. `flutter run` while an installed Mapiah runs: the development build starts on its own.
7. Double-click 2 files quickly, one right after the other, with no Mapiah running: one Mapiah opens both (Windows: decision 21's retry).

| Package | Result |
|---|---|
| Linux native build, X11 | |
| Linux native build, Wayland | |
| Linux Flatpak | Check 3, and check 2 with a `.th` file, on Wayland, through `gio launch` (section 6.6.1) |
| Linux AppImage | |
| Windows installer | |
| macOS (the question only) | |

### 6.6.1 Checked on 2026-12-13

Linux, native release build, KDE Plasma on Wayland:
* With no session bus display (`dbus-run-session`, no `DISPLAY`) and a stand-in for the running Mapiah owning `org.mapiah.mapiah`: a launch with files sends its arguments and working directory and exits with code 0, without opening a display; `XDG_ACTIVATION_TOKEN` arrives as `desktop-startup-id`; a launch with `--new_instance`, and one without arguments, run on their own. `GApplication` passes Mapiah's own flags, such as `--thconfig`, through untouched.
* On the desktop: `mapiah cave/cave.thconfig` opens the project; then, from another folder, `mapiah loose.th2 ../cave/cave.th` exits in about 30 ms and the running Mapiah opens `loose.th2` (the relative path taken from the sender's folder) in a canvas tab and `cave.th` in a text tab, keeping the project; `mapiah other/other.thconfig` shows the _Open another project?_ question in the running Mapiah. _Open in a new Mapiah window_ starts a second Mapiah with `--new_instance` and `other.thconfig` (clicked by the user). A `.th2` sent next goes to the first Mapiah, the only owner of the bus name. Quitting the first leaves the second running and frees the name.
* Not yet seen: the running Mapiah coming to the front. Launched from a terminal, which gives no activation token, KWin's focus stealing prevention keeps it behind, as expected; a double-click in the file manager gives a token. To check with the installed packages (section 6.6, check 1).

Linux, Flatpak built from `packaging/linux/flatpak/built-locally/org.mapiah.mapiah.yml` at `6d510b39`, installed as a `test` branch, KDE Plasma on Wayland. Files were sent with `gio launch` on the exported `.desktop` file, whose `Exec` line (`flatpak run … --file-forwarding … @@ %F @@`) is what a file manager runs:
* `loose.th2` and the open project's `cave.th` together: the second sandbox hands them over and quits; `loose.th2` opens in a canvas tab and `cave.th` in a text tab, keeping the project. With `--filesystem=host`, file forwarding passes the real paths, not document portal ones (`/run/user/…/doc/…`), so `cave.th` is still recognized as a file of the project.
* `other.thconfig`: the question appears in the running Mapiah. _Open in a new Mapiah window_ (clicked by the user) starts, through the portal, a second sandbox running `/app/bin/mapiah --new_instance other.thconfig`, which opens that project. Quitting the first Mapiah, `flatpak-spawn` included, leaves the second running and frees the bus name.
* Not yet seen: the window coming to the front, as for the native build.

### 6.7 Not in phase 2

24. **No _Remember my choice_ in the question** (decision 15): it always asks. It can come later, as a setting, if the question turns out to be tiresome.

## Keep this document current

Update the status line and the decisions when a phase lands or a decision changes.
