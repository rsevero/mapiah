<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Manual Checks per Platform: Auto Save Backups and One Application ID

**Date:** 2026-12-09
**Status:** To do. Fill in the result tables in [section 8](#8-results) as the checks are done; when every row passes (or its failure is fixed and checked again), set this Status to done and record it in the Status of both plans below.

## 1. Goal

Two features merged into `main` for 1.4.0 have checks the test suite can't do, because they need a real desktop, a real crash, an installed package or another operating system:

* **Auto save backups**, `docs/plans/2026-12-08-auto-save-backups.md`: backups of files with unsaved changes in each platform's folder for application state, and their recovery at the next start after a crash (phase 4 checklist, _Manual checks per platform_ and _Flatpak_).
* **One application ID, `org.mapiah.mapiah`**, `docs/plans/2026-12-08-single-app-id.md`: the settings move on Linux, the new macOS bundle ID, and the desktop entries matching the window (phase 5 checklist).

This document lists, for each platform and package, what to build or install, what to do and what must happen. It replaces nothing in the two plans: their decisions stay the reference; this is the checklist to run.

## 2. Builds to check

The three _Mapiah <platform> build_ workflows (`build-linux.yml`, `build-macos.yml`, `build-windows.yml`, see _Mapiah builds of any commit_ in `packaging/README.md`) build any pushed commit, branch or tag and publish nothing; left empty, they build the latest commit on `main`. Leave _Use workflow from_ on `main`.

Every check runs on a build of `main` at or after commit `71ff9b7f` (the end of the auto save work), which already includes the single application ID work (`4d2d5dd9` to `9928ce5e`) and the Flatpak's host access (`87a44aed`).

| Platform / package | How to get it |
|---|---|
| Linux, native | `flutter build linux` in a checkout of `main`, then run `build/linux/x64/release/bundle/mapiah`. For a task branch: `scripts/task_run.sh <branch> run`. Or _Actions > Mapiah Linux build > Run workflow_ (`build-linux.yml`): download `mapiah-linux-x64-<commit>`, extract its `.tar.gz` and run `./mapiah` in its folder. |
| Linux, AppImage | _Actions > Mapiah Linux > Run workflow_ on `main`, with **Test only** checked (the default): download the `mapiah-appimage-<version>` artifact. Nothing is published. |
| Linux, Flatpak | The same _Mapiah Linux_ run: download the `org.mapiah.mapiah-x86_64` artifact (the bundle `org.mapiah.mapiah.flatpak`) and install it with `flatpak install --user org.mapiah.mapiah.flatpak`. Or build it locally, as `packaging/linux/flatpak/built-locally/README.md` says. Either way it is built from `packaging/linux/flatpak/built-locally/org.mapiah.mapiah.yml`, with `--filesystem=host`. |
| macOS | _Actions > Mapiah macOS build > Run workflow_ (`build-macos.yml`): download `mapiah-macos-universal-<commit>` and unzip the `Mapiah.app` inside. Or _Actions > Mapiah macOS release > Run workflow_ on `main` for the DMG (`mapiah-macos` artifact), to also check the installer. The app is only ad-hoc signed: on first launch, Gatekeeper refuses it until it is opened with right-click > _Open_ (or `xattr -dr com.apple.quarantine /Applications/Mapiah.app`). |
| Windows | _Actions > Mapiah Windows build > Run workflow_ (`build-windows.yml`): download `mapiah-windows-x64-<commit>`, unzip it anywhere and run `mapiah.exe`. Or `flutter build windows` on a Windows machine with Flutter, then run `build\windows\x64\runner\Release\mapiah.exe`. **Don't** start _Mapiah Windows release_ (`windows.yml`) by hand with a test tag: its publish step then creates or updates a real GitHub release named after that tag. The Windows **tests** have their own safe workflow (check W5). |

Keep an older Mapiah at hand for the upgrade checks (L1, A1, F1): the last release, 1.3.0: the AppImage from the GitHub releases page, the Flatpak from flatpak.mapiah.org, or a native build of tag `v1.3.0`.

## 3. Where things are

**Settings file** (single application ID plan, decision 2):

| Package | Before 1.4.0 | From 1.4.0 |
|---|---|---|
| Linux native and AppImage | `~/.local/share/io.github.rsevero.mapiah/shared_preferences.json` | `~/.local/share/org.mapiah.mapiah/shared_preferences.json` |
| Linux Flatpak | `~/.var/app/org.mapiah.mapiah/data/io.github.rsevero.mapiah/shared_preferences.json` | `~/.var/app/org.mapiah.mapiah/data/org.mapiah.mapiah/shared_preferences.json` |
| macOS | inside `~/Library/Containers/io.github.rsevero.mapiah/` | inside `~/Library/Containers/org.mapiah.mapiah/` (not migrated: decision 3) |
| Windows | `%APPDATA%\Mapiah developers\Mapiah\` | unchanged: Windows never used the ID |

(`$XDG_DATA_HOME` replaces `~/.local/share` when it is set.)

**Autosave folder** (auto save plan, decision 3):

| Package | Folder |
|---|---|
| Linux native and AppImage | `~/.local/state/org.mapiah.mapiah/Autosave/` (`$XDG_STATE_HOME/org.mapiah.mapiah/Autosave/` when set) |
| Linux Flatpak | `~/.var/app/org.mapiah.mapiah/.local/state/org.mapiah.mapiah/Autosave/` |
| macOS | `~/Library/Containers/org.mapiah.mapiah/Data/Library/Application Support/org.mapiah.mapiah/Autosave/` |
| Windows | `%LOCALAPPDATA%\Mapiah developers\Mapiah\Autosave\` |

Inside it, each running Mapiah has a session folder `<start time ms>-<pid>/` holding `session.lock`, `session.json` and, per backed-up file, `<n>.backup` and `<n>.json`.

**Killing Mapiah without a normal quit** (simulates a crash or a power cut):

| Platform | Command |
|---|---|
| Linux native, AppImage | `pkill -9 -x mapiah` (check with `pgrep -a mapiah` that it matches only Mapiah) |
| Linux Flatpak | `flatpak kill org.mapiah.mapiah` |
| macOS | `pkill -9 -x Mapiah`, or Activity Monitor > _Force Quit_ |
| Windows | `taskkill /F /IM mapiah.exe`, or Task Manager > _End task_ |

A power cut can also be simulated by switching a virtual machine off.

## 4. Common auto save checks

Run these on every platform and package (sections 5 to 7 say which). Before starting, set **Settings > Main > Auto save backup interval (minutes)** to **1**, so a backup is taken within a minute. Use a copy of a real project, never the only copy.

| # | Do | Must happen |
|---|---|---|
| C1 | Start Mapiah with no project. | The Autosave folder of section 3 exists and holds one session folder with `session.lock` and `session.json`. Nothing appears anywhere else (not next to your files, not in Documents, not in a cache folder). |
| C2 | Open a project, edit a `.th2` file on the canvas (move a point), don't save, wait a minute. | The session folder holds `1.backup` and `1.json`; `session.json` names the project's `thconfig`. The `.th2` file itself is unchanged on disk. |
| C3 | Also edit the project's `thconfig` in its text tab, and create a new `.th2` file and draw in it; don't save; wait a minute. | One more backup per file. `n.json` of the new file has an empty original path. |
| C4 | Kill Mapiah (section 3), then start it again. | Before anything else opens, _Recover unsaved work_ lists the project's files and the new file, each with its folder (or _New file_) and backup time, and only two buttons: _Recover_ and _Discard_. Escape doesn't close it. |
| C5 | Click _Recover_. | The project reopens; the `.th2` file opens in text mode with the edit in it, marked unsaved; the `thconfig` tab shows the edit, unsaved; the new file comes back as an unsaved new file. Nothing was written to your files. Leaving text mode applies the edit to the drawing. The old session folder is gone; the new session holds backups of the recovered files. |
| C6 | Save every file, then quit normally (window close button, confirming if asked). | The Autosave folder holds no session folder. |
| C7 | Edit a file, wait for its backup, kill Mapiah, start it, click _Discard_ and confirm. | The edits are gone, the files are as on disk, and the old session folder is deleted. The _Discard_ confirmation's _Cancel_ goes back to the dialog. |
| C8 | Edit a file, wait for its backup, then save it. Edit another and undo back to the saved state. Edit a third and close its tab, discarding the changes. | Each file's backup is deleted when it is saved, undone back to the saved state, or closed. |
| C9 | Edit a file, wait for its backup, then set the interval to **0** and apply. | All of this session's backups are deleted, and no new ones appear. Set it back to 1 afterwards. |
| C10 | Start two Mapiah windows at once (two processes). Edit a file in each, wait for the backups, then kill only the first and start a third Mapiah. | The third offers only the first one's backups. The second, still running, keeps its session folder and is never offered. Quitting the second normally removes its folder. |
| C11 | Kill two Mapiah windows that had **different** projects open, with backups in each, then start Mapiah. | The dialog offers the project with the most recent backup and notes that other projects' backups are kept. After answering, the next start offers the other project. |
| C12 | With a backup of a project's `thconfig`, kill Mapiah, rename the project's `thconfig` away, start Mapiah. | The dialog warns that the project's main file no longer exists. _Recover_ writes `thconfig.recovered-<yyyyMMdd-HHmmss>` next to the original folder and a message lists it; the project's `.th2` files open as standalone files. A file already there under that name is never overwritten (`-2` is added). |
| C13 | With backups of a project, kill Mapiah, then start it with **another** project on the command line. | The recovered project opens, not the command-line one, and a message names the project that wasn't opened. |
| C14 | Open a large `.th2` file (thousands of elements), set the interval to 1, and keep dragging elements and panning around the minute mark. | No visible stutter during the drag; the backup is taken right after the pointer is released. |
| C15 | Edit a `.th2` file that has a non-UTF-8 encoding (e.g. `encoding iso8859-1`) and accented text, back it up, kill Mapiah, recover. | The recovered text shows the accents correctly, and saving writes the file in its original encoding and line endings. |

## 5. Linux

Run on both an X11 and a Wayland session where possible (KDE Plasma and GNOME, if both are at hand).

### 5.1 Native build

| # | Do | Must happen |
|---|---|---|
| L1 | Settings upgrade: with an older Mapiah (before 1.4.0), change some settings (language, a canvas setting, the recent projects count), open a couple of projects so they appear in the recent list, move and resize the window, quit. Move `~/.local/share/org.mapiah.mapiah/shared_preferences.json` away if a 1.4.0 build ever ran (on the developer machine it already exists). Start the new build. | `~/.local/share/org.mapiah.mapiah/shared_preferences.json` now exists, and the language, the changed settings, the recent projects and the window placement are as the older version left them. The old file is still in `~/.local/share/io.github.rsevero.mapiah/`. Starting again doesn't copy it again: a setting changed in the new version stays changed. |
| L2 | The common checks C1 to C15. | As section 4 says, with the Linux native folder of section 3. |
| L3 | Desktop integration: install the AppImage's desktop entry (or a copy of `packaging/linux/appimage/org.mapiah.mapiah.desktop` pointing at the native binary) and start Mapiah from the application menu. | The taskbar or dock shows Mapiah's icon, not a generic one, and groups the window with its launcher entry; pinning it to the taskbar and starting it from there doesn't open a second, separate taskbar entry. |

### 5.2 AppImage

| # | Do | Must happen |
|---|---|---|
| A1 | As L1, with the older AppImage and then the new one. | As L1: the AppImage uses the same folders as the native build. |
| A2 | The common checks C1, C2, C4, C5 and C6 at least. | As section 4, with the Linux native folder. |
| A3 | Integrate the AppImage into the desktop (AppImageLauncher, Gear Lever, or by hand) and start it from the menu, on X11 and on Wayland. | As L3. |

### 5.3 Flatpak

| # | Do | Must happen |
|---|---|---|
| F1 | As L1, with the older Flatpak from flatpak.mapiah.org and then the new bundle installed over it. | `~/.var/app/org.mapiah.mapiah/data/org.mapiah.mapiah/shared_preferences.json` now exists with the settings, recent projects and window placement of the older version; the old file stays in `.../data/io.github.rsevero.mapiah/`. |
| F2 | Check the permissions: `flatpak info --show-permissions org.mapiah.mapiah`. | `filesystems=host;` (not `home`), as commit `87a44aed` set. |
| F3 | The common checks C1 to C13. | As section 4, with the Flatpak folder of section 3. The backups must be inside `~/.var/app/org.mapiah.mapiah/`, **not** in the host's `~/.local/state/org.mapiah.mapiah/`, even though host access would allow writing there. Check with `flatpak run --command=sh org.mapiah.mapiah -c 'echo $XDG_STATE_HOME'`: it must point into `~/.var/app/org.mapiah.mapiah/`. |
| F4 | Run the native (or AppImage) Mapiah and the Flatpak at the same time, with backups in both; kill both; start the Flatpak, answer its dialog; start the native one. | Each offers only its own backups: the Flatpak never shows the native one's and the other way round (separate folders). |
| F5 | Put a project on a USB drive (under `/run/media/<user>/` or `/media/`) or a disk under `/mnt`, edit it, back it up, kill the Flatpak, start it, _Recover_. | The project and its files outside the home folder reopen and recover. |
| F6 | Start the Flatpak from the application menu, on X11 and on Wayland. | As L3: Mapiah's icon in the taskbar, grouped with its launcher. |

## 6. macOS

| # | Do | Must happen |
|---|---|---|
| M1 | Install the DMG's app (get past Gatekeeper as section 2 says) and start it. | It starts with default settings and no error. Settings of an earlier macOS build are not carried over (single application ID plan, decision 3): this is expected, and the old `~/Library/Containers/io.github.rsevero.mapiah/` folder may be deleted. macOS asks again for access to folders. |
| M2 | Change a setting, quit, start again. | The setting is kept, in `~/Library/Containers/org.mapiah.mapiah/`. |
| M3 | The common checks C1 to C15, killing with `pkill -9 -x Mapiah` or _Force Quit_. | As section 4, with the macOS folder of section 3. |
| M4 | Start two Mapiah processes (`open -n /Applications/Mapiah.app` twice) and run C10. | As C10: macOS's per-process file locks keep each running session apart. |
| M5 | Quit with Cmd+Q and from the Dock menu, with unsaved changes, confirming the unsaved-changes guard. | Each normal quit leaves no session folder. |

## 7. Windows

| # | Do | Must happen |
|---|---|---|
| W1 | Start the build. | The Autosave folder is under **Local** AppData, `%LOCALAPPDATA%\Mapiah developers\Mapiah\Autosave\`, not under Roaming (`%APPDATA%`). |
| W2 | The common checks C1 to C15, killing with `taskkill /F /IM mapiah.exe` or Task Manager's _End task_. | As section 4, with the Windows folder of section 3. Recovered text files keep their CRLF line endings when saved. |
| W3 | Run C10 with two Mapiah processes. | As C10: on Windows the lock is checked against another process, as on the other platforms. |
| W4 | With a session running, try to delete its `session.lock` in Explorer. | Windows refuses (the file is locked); after a normal quit the whole session folder is gone. |
| W5 | Run the tests on Windows: _Actions > Mapiah Windows tests > Run workflow_ on `main` (`windows-tests.yml`, safe: it publishes nothing), or tick _Run the tests before building_ when starting _Mapiah Windows build_ for W1 to W4, or `flutter test` on a Windows machine. | All tests pass, in particular `t4044`'s crash test with the helper process (`test/auxiliary/autosave_lock_holder.dart`), `t4043` (the Local AppData folder) and `t4042`. On failure, download the `windows-test-failures` artifact. |

## 8. Results

Write the date, the system (distribution and version, desktop, session type) and pass or fail with a note for each row. A failure becomes a fix on its own branch, then the row is checked again.

| Check | Date | System | Result |
|---|---|---|---|
| L1 | | | |
| L2 (C1–C15) | | | |
| L3 | | | |
| A1 | | | |
| A2 | | | |
| A3 | | | |
| F1 | | | |
| F2 | | | |
| F3 (C1–C13) | | | |
| F4 | | | |
| F5 | | | |
| F6 | | | |
| M1 | | | |
| M2 | | | |
| M3 (C1–C15) | | | |
| M4 | | | |
| M5 | | | |
| W1 | | | |
| W2 (C1–C15) | | | |
| W3 | | | |
| W4 | | | |
| W5 | | | |

## 9. When everything passes

* Set this document's **Status** to done.
* In `docs/plans/2026-12-08-auto-save-backups.md` and `docs/plans/2026-12-08-single-app-id.md`, replace "still to be done by hand" in the **Status** with the date the manual checks passed and a pointer to this document.
* These checks are also worth repeating on the 1.4.0 release candidates (`v1.4.0-rcN`), on the published packages rather than local builds.
