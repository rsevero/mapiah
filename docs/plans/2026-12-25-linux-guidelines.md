<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Make Mapiah a proper Linux app

**Date:** 2026-12-25
**Status:** study done. The user made the 4 decisions on 2026-12-25, and held the other proposals for a later analysis of all the platforms. No phase started.
**Final changes:** in `2026-12-26-platform-changes.md`, which joins the studies of the three systems. Where this study differs from it, that document wins, and its work plan replaces the phases below.

## Goal and scope
- On Linux, Mapiah follows the freedesktop.org specifications, which every desktop shares, and the guidelines of GNOME and KDE where they fit.
- It is the Linux counterpart of `2026-12-24-macos-guidelines.md`, and shares some of its work.
- Not a redesign: the drawing tools, panels and Material look stay. Copying GTK's or KDE's controls is out of scope.
- Dark appearance is out of scope: it gets the separate plan of decision 8 of the macOS plan.
- Flathub is not a target. Its quality guidelines are used only as advice for the texts software centers show.

## Which guidelines
Linux has no single guideline, as Apple's is for macOS. In order of weight:
1. **freedesktop.org specifications**: desktop entry 1.5, menu 1.1, base directory 0.8, icon theme 0.13, shared MIME info 0.21, AppStream and the desktop portals.
2. **GNOME Human Interface Guidelines**: the only one with a full table of standard keys.
3. **KDE Human Interface Guidelines**: no table of keys, and no rule found on the order of dialog buttons.
4. **Packaging**: Flatpak's sandbox permissions, AppImage's documentation and Flathub's quality guidelines.

Where GNOME and KDE disagree, Mapiah keeps what it does today, unless a decision below says otherwise; the held proposals come back to some of these:
- **Menus:** GNOME wants one main menu in the header bar. KDE wants a menu bar when there are more than about 15 commands.
- **Tooltips:** GNOME capitalizes each word, KDE only the first one.
- **Icons:** KDE asks for the icons of the system's theme. Mapiah's drawing tools need their own.

## What already follows them (read in the code)
- One application ID, `org.mapiah.mapiah`, for the `.desktop` file, the metainfo file, the icons and the windows.
- `desktop-file-validate` finds nothing in the two `.desktop` files. `appstreamcli validate` accepts the metainfo file, with one remark: its first paragraph is too short.
- File types with their own MIME types, and files opened in the running Mapiah, whose window comes to the front.
- A header bar on GNOME and the desktop's own title bar elsewhere.
- File dialogs and web links go through the desktop portals.
- Auto save backups are in `XDG_STATE_HOME`. The window's placement is remembered.
- The Flatpak uses Wayland, with X11 only as a fallback, as Flatpak asks.
- The wheel zooms the drawing, which is GNOME's rule for views that are dragged to pan.

## What is wrong or missing today (read in the code, not tried on each desktop)

### Keys
- **Super works as a second Ctrl.** GNOME and KDE both reserve it for the system.
- **No key found for:** Ctrl+Q (quit), Ctrl+W (close the tab), Ctrl+, (settings), Ctrl+? (keyboard shortcuts), Ctrl+N (new), F10 (main menu), and Shift+F10 or the Menu key (right-click menu).
- **Zoom** is `+`, `-` and `1`. GNOME's Ctrl++, Ctrl+- and Ctrl+0 aren't documented in Mapiah.
- **Other meanings in GNOME:** Ctrl+H (replace), Ctrl+L (location), Ctrl+M (send) and Ctrl+P (print). Of these, only _replace_ exists in Mapiah, inside Ctrl+F.
- **Alt in shortcuts** (Alt+M, Alt+K, Alt+I): GNOME advises against it, as Alt opens menus by their underlined letter. Mapiah has no such letters, so nothing collides inside it.
- **Alt+drag and Alt+click**: some window managers may take them to move windows. To be tried.

### Windows and dialogs
- The window's title is always _Mapiah_. KDE asks for a title that describes the content, without the file's path.
- No full screen command was found.
- Opened files aren't added to the desktop's list of recent files.
- Dialogs: GNOME wants _Cancel_ first, a verb instead of _OK_, Esc to cancel, and no default button for what can't be undone. The few dialogs read put _Cancel_ first, but _OK_ is used. About 27 files have dialogs, so they need a list.

### Accessibility
- Flutter passes the desktop's text size, high contrast and _reduce animations_ to the app. No code of Mapiah reads the last two, and its theme has no high contrast version.
- Flutter takes those three from GNOME's settings, not from the shared `org.freedesktop.appearance` ones. Whether they work on KDE must be tried.
- Mapiah has 53 `IconButton`s, many named only by a tooltip. An open Flutter issue, flutter/flutter#196369, says the Orca screen reader gets no name for those.
- Other open Flutter issues: values and hints are lost (#194638) and dialogs aren't announced (#194045).
- The drawing itself can't be read by a screen reader. That is accepted, as for any drawing program.

### Desktop integration
- **`.desktop` files:** only the category `Graphics`, with no `Keywords`, `GenericName` or translations. Searching for "cave", "survey" or "xTherion" in the applications menu doesn't find Mapiah by a keyword.
- **Icons:** there is no 48×48 one, the minimum the specification asks for, and no SVG or symbolic one.
- **Metainfo file:**
  - The summary has 46 characters, and Flathub advises 35 at most.
  - The home page is GitHub, while the deb and the rpm say `https://mapiah.org`.
  - The links to the help, the translations and how to contribute are missing.
  - The release has no notes, and there are no translations.
- **AppImage:** the recipe doesn't include the metainfo file. It names Mapiah's icons `application-vnd.appimage`, while the `.desktop` file asks for `org.mapiah.mapiah`. It isn't signed.
- **Settings** are in `XDG_DATA_HOME`. By the specification they belong in `XDG_CONFIG_HOME`, and recent projects and the window's placement in `XDG_STATE_HOME`.
- **Flatpak:** it can read and write all the user's files (`--filesystem=host`), which Flatpak asks to avoid where possible.
- **Command line:** there is no `--help` or `--version`, and an unknown option is ignored without a message. This is a common convention, not one of the guidelines read.

## Decisions
Made by the user on 2026-12-25.
1. **Super** stops being a second Ctrl on Linux.
2. **Dialogs:** the same order on Linux as on macOS, _Cancel_ to the left of the default button. Phase 6 of the macOS plan covers both.
3. **Category:** `Science;Geoscience;Maps;` instead of `Graphics;`, as the deb's section is already `science`. This moves Mapiah in the menus of current users. With both `Science` and `Graphics`, it may show twice.
4. **The settings move to the folders of the specification, and users keep the ones they have.** In detail, proposed:
   - What the user chooses goes to `$XDG_CONFIG_HOME/org.mapiah.mapiah/settings.json`, by default in `~/.config`. This includes the default options of points, lines and areas, although their names start with `Internal_`.
   - What Mapiah remembers by itself goes to `$XDG_STATE_HOME/org.mapiah.mapiah/state.json`, by default in `~/.local/state`, next to the auto save backups: the other `Internal_` settings, such as the recent projects, the window's placement, the loupe's position, and the dates and counts of the update check and the telemetry.
   - At startup, each of the two files that doesn't exist is made from the old settings: those in `$XDG_DATA_HOME/org.mapiah.mapiah/`, or, without them, those of Mapiah 1.3 and earlier in `$XDG_DATA_HOME/io.github.rsevero.mapiah/`.
   - The old file is kept for now, unchanged, so an older Mapiah still finds its settings, also when it is installed next to the new one. Later changes don't reach it.
   - A later release deletes it, and the one of Mapiah 1.3 and earlier, only when both new files exist and can be read. Until then, deleting the new files doesn't reset Mapiah: the next start copies the old settings again.
   - If the copy fails, Mapiah uses the old settings for that session and tries again at the next start. It never starts with the default ones while the old ones can be read.

## Held for a later analysis of all the platforms
These proposals were not decided. They wait for an analysis of Linux, macOS and Windows together, to be done later. Until then, Mapiah keeps what it does today, and no phase below includes them.
- **New keys**, added to the existing ones: Ctrl+Q (quit, asking about unsaved changes first), Ctrl+W (close the tab, as decision 6 of the macOS plan), Ctrl+, (settings), Ctrl+? (keyboard shortcuts), F10 (_More actions_ menu), F11 (full screen), Shift+F10 and the Menu key (right-click menu), and Ctrl++, Ctrl+- and Ctrl+0 (zoom).
- **Ctrl+N:** whether it creates a project, a file or a scrap.
- **Keys with another meaning in GNOME:** whether Ctrl+H, Ctrl+L, Ctrl+M, Ctrl+P and those with Alt stay. Proposed: yes, as changing them would break habits for little gain.
- **Capitals:** whether texts keep a capital only in the first word, as `docs/english_glossary.md` says, against GNOME's rule for buttons and menus. Proposed: yes.
- **Command line:** `--help`, `--version`, and a message for unknown options.
- **Packages:** whether the Flatpak keeps its access to all files, and whether the AppImage is signed. Proposed: yes, as a project's files refer to each other by path and Therion runs outside the sandbox; and not for now.

## Phases (one or more commits each, with tests, EN/PT texts and help, and changelog entry)
1. **Desktop files, icons and metainfo:** needs no change in Mapiah's code.
   - `.desktop` files: decision 3, `Keywords`, `GenericName`, and EN/PT texts.
   - Icons: 48×48, and an SVG and a symbolic one if the original drawing exists. All the packages install them.
   - Metainfo file: shorter summary, the right home page, the missing links, PT texts, and notes for each release, written by `scripts/update_flutter_and_mapiah_version.dart` or by hand in the release steps.
   - AppImage: include the metainfo file, and check which icon the finished AppImage has.
   - Check both kinds of file in the _Mapiah Linux_ workflow with `desktop-file-validate` and `appstreamcli validate`.
   - Mapiah Multiwindow's files are made from Mapiah's with `sed`: check them too.
2. **Main modifier:** decision 1. It uses the helper of phase 1 of the macOS plan, so that phase goes first. The helper then means only Ctrl on Linux.
3. **Windows:** the active file's name in the title, with a mark for unsaved changes, on the header bar and on the title bar; opened files in the desktop's recent files. The specification of recent files wasn't read: read it first.
4. **Dialogs:** decision 2, together with phase 6 of the macOS plan, from one list of dialogs. Three dots become `…` in the two texts that have them.
5. **Accessibility:** try Orca, using only the keyboard, large text and high contrast, on GNOME and KDE. List what is found, then fix it. Known already: names for the icon buttons, a high contrast theme, and no animations when the desktop asks for none.
6. **Settings folders:** decision 4. It depends on no other phase.
   - The `shared_preferences` package always writes in `XDG_DATA_HOME` on Linux, with no option for another folder. Mapiah gets a small store of its own for Linux, an implementation of `SharedPreferencesAsyncPlatform` that sends each setting to its file. It is set before `mpSettingsController` is created, so the rest of the code doesn't change. macOS and Windows keep the package's store.
   - The store writes a temporary file and renames it, so a crash while saving can't leave a broken file. The package writes over the file itself.
   - `MPSettingsMigrationAux` changes from copying one file to making the two, and keeps doing it before the settings are first read.
   - As the specification says, an empty or relative `XDG_CONFIG_HOME` or `XDG_STATE_HOME` is ignored, as `MPDirectoryAux.autosaveBaseFor` does.
   - Mapiah and Mapiah Multiwindow share their settings today, and must keep doing so: both change in the same release.
   - Tests: a new user; settings from the last release; settings from 1.3; only one of the new files present; a copy that fails; an old file that can't be read as JSON; every `MPSettingID` assigned to one of the two files, and every value the same after the move.
   - By hand: update from the last release with the AppImage, the deb and the Flatpak, whose folders are inside `~/.var/app/org.mapiah.mapiah/`.
7. **Review:** missing texts and a _New features_ entry telling Linux users what changed, including where the settings are now.
8. **Delete the old settings files:** the last part of decision 4, in a later release, chosen by the user once few people still use the versions that read them. Tests: both new files fine, one missing, and one that can't be read; the old files are deleted only in the first case.

## What to try on real desktops
Run on GNOME and KDE Plasma, on Wayland, and on one X11 desktop, such as Xfce. `packaging/linux/native/create_test_vms.sh` makes virtual machines with GNOME and KDE.
- Alt+drag and Alt+click reach the drawing. If not, say so in the help.
- Accents typed with dead keys and with IBus or Fcitx. Flutter has open issues about these.
- Fractional scaling, such as 125% and 150%.
- The title set by Mapiah also changes in GNOME's header bar.
- Esc cancels a drag in progress, as GNOME asks.
- The text size, high contrast and reduced animations of KDE reach Mapiah.

## Order, tests and release
- Phase 1 can go first, alone: it is the cheapest and helps new users find Mapiah.
- Phase 2 changes keys, so it can go with phases 1 to 3 and 8 of the macOS plan, as one change explained once.
- The main modifier is tested on Linux, macOS and Windows with `TargetPlatformVariant`, so the other two don't change by accident.
- The keyboard shortcut pages now say that Ctrl and Meta are the same: phase 2 corrects them.
- `flutter analyze` and `scripts/test_fast.sh` run in every phase, except in changes to Markdown files only.
- Version: MINOR, as the settings are carried over and users' files don't change. Losing Super as Ctrl is a small change of habits. After going back to an older Mapiah, users find the settings they had before the move.
- French texts and help are their translator's: most phases make French help pages outdated.

## Outside this plan
- Windows also takes the Windows key as Ctrl. The same fix would apply there; it needs its own decision.
- Flutter still uses GTK 3 on Linux. Moving to GTK 4 depends on Flutter.

## Sources, read on 2026-12-25
- freedesktop.org: [desktop entry](https://specifications.freedesktop.org/desktop-entry/latest/), [menu](https://specifications.freedesktop.org/menu/latest/), [base directory](https://specifications.freedesktop.org/basedir/latest/), [icon theme](https://specifications.freedesktop.org/icon-theme/latest/), [shared MIME info](https://specifications.freedesktop.org/shared-mime-info/latest/), [AppStream](https://www.freedesktop.org/software/appstream/docs/sect-Metadata-Application.html) and [portals](https://flatpak.github.io/xdg-desktop-portal/docs/).
- GNOME: [guidelines](https://developer.gnome.org/hig/) and [standard keys](https://developer.gnome.org/hig/reference/keyboard.html). KDE: [guidelines](https://develop.kde.org/hig/).
- Packaging: [Flatpak permissions](https://docs.flatpak.org/en/latest/sandbox-permissions.html), [Flathub quality guidelines](https://docs.flathub.org/docs/for-app-authors/metainfo-guidelines/quality-guidelines) and [AppImage](https://docs.appimage.org/).
- Flutter 3.50.4's Linux code, `engine/src/flutter/shell/platform/linux/`, and its issues on GitHub, of which only the titles and states were read.
- Not read: the specification of recent files, and Flathub's main page on metainfo files, whose addresses gave an error.
