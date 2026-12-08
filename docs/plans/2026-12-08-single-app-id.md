<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# One Application ID: `org.mapiah.mapiah`

**Date:** 2026-12-08
**Status:** Phase 1 implemented on 2026-12-08 (test `t4042`): `mpApplicationID` and `mpLegacyApplicationID` in `mp_constants.dart`, `APPLICATION_ID` changed, `MPSettingsMigrationAux` (`lib/src/auxiliary/mp_settings_migration_aux.dart`) called from `main.dart` before the settings controller is created, `xdg_directories` a direct dependency. Its manual check (settings survive the upgrade on a native build, the AppImage and the Flatpak) is left for phase 5. Phase 2 implemented on 2026-12-08: `PRODUCT_BUNDLE_IDENTIFIER` is `org.mapiah.mapiah` in `AppInfo.xcconfig` and `org.mapiah.mapiah.RunnerTests` in `project.pbxproj`, checked by `t4042`; the macOS workflows didn't name the old ID; a macOS build is checked by hand in phase 5. Phase 3 implemented on 2026-12-08: on a release build of this branch, checked on KDE Plasma (Wayland session), the window reports the Wayland app ID `org.mapiah.mapiah` (`WAYLAND_DEBUG=1`: `xdg_toplevel.set_app_id`) and, through XWayland (`GDK_BACKEND=x11`), `WM_CLASS = "org.mapiah.mapiah", "Org.mapiah.mapiah"` (`xprop`); both `.desktop` files now say `StartupWMClass=Org.mapiah.mapiah`, checked by `t4042`. Checked on the bare release bundle, not yet on an installed AppImage or Flatpak; that, and whether the dock shows the icon, is left for phase 5. Phase 4 implemented on 2026-12-08: the Flathub packaging, script, icon, release steps and code are gone, as decisions 5 and 6 say; also removed `mpHelpPageFlathubDisabled` and `mpMapiahVersionFlathubURLPrefix`, used only by the Flathub dialog or by nothing, and the `!mpIsFlathub` check of the Therion run dialog, always true, now runs unconditionally; `t4042` checks that the `flathub_disabled.md` pages stay. `scripts/generate_user_guides.dart` keeps `flathub_disabled.md` in the user guides, since the page is still useful to users of the old Flathub build. The `flathub` remote in the Linux workflows stays: it is where the Flatpak build gets its runtime and SDK, not the Flathub build. Phase 5 is still to do. All decisions confirmed on 2026-12-08: drop `io.github.rsevero.mapiah` and the Flathub build, which is over; on macOS change the bundle ID without migrating settings (decision 3). Checked against `main` at `c9246b39`. To be implemented **before phase 1 of the auto save plan** ([2026-12-08-auto-save-backups.md](2026-12-08-auto-save-backups.md)), so its backup folders use the final ID from the start.

## 1. Goal

Mapiah has one application ID everywhere it has one: **`org.mapiah.mapiah`**, the ID of its Flatpak (flatpak.mapiah.org) and AppImage. The old `io.github.rsevero.mapiah`, left over from the abandoned Flathub build, stays only where it names that old Flathub package, for users who still have to remove it.

Users keep their settings: changing the ID moves where settings are stored, so Mapiah carries them over once.

## 2. What exists today

| Place | ID today | What it controls |
|---|---|---|
| `linux/CMakeLists.txt:10` `APPLICATION_ID`, used by `linux/my_application.cc:104` (`g_set_prgname`) and `:107` (the GTK `application-id`) | `io.github.rsevero.mapiah` | The Linux settings folder (below), the Wayland app ID and the X11 window class (`WM_CLASS`). |
| Linux settings | `~/.local/share/io.github.rsevero.mapiah/shared_preferences.json`; in the Flatpak `~/.var/app/org.mapiah.mapiah/data/io.github.rsevero.mapiah/shared_preferences.json` | `MPSettingsController` (`SharedPreferencesWithCache`, `mp_settings_controller.dart:216`) stores every setting there, window placement and recent projects included. `shared_preferences_linux` puts it in `path_provider_linux`'s `getApplicationSupportPath()`: `$XDG_DATA_HOME` joined to the GTK application ID; if that folder doesn't exist it tries a folder named after the **executable** (`mapiah`), never an older ID. |
| `macos/Runner/Configs/AppInfo.xcconfig:11` `PRODUCT_BUNDLE_IDENTIFIER`; `RunnerTests` in `macos/Runner.xcodeproj/project.pbxproj:481`, `:496`, `:511` | `io.github.rsevero.mapiah` (`.RunnerTests`) | The bundle ID. The app is **sandboxed** (`com.apple.security.app-sandbox` in both entitlements files) and **ad-hoc signed** (`.github/workflows/macos.yml:17`), so its settings live in its container: `~/Library/Containers/io.github.rsevero.mapiah/Data/Library/Preferences/io.github.rsevero.mapiah.plist`. A new bundle ID gets a new, empty container, and the sandbox doesn't let one app read another's container. |
| Flatpak manifest `packaging/linux/flatpak/built-locally/org.mapiah.mapiah.yml`, AppImage (`AppImageBuilder.yml:54`), both `.desktop` files (`packaging/linux/flatpak/org.mapiah.mapiah.desktop`, `packaging/linux/appimage/org.mapiah.mapiah.desktop`), `packaging/linux/org.mapiah.mapiah.metainfo.xml` | `org.mapiah.mapiah` | Already the target ID. Both `.desktop` files have `StartupWMClass=Mapiah`, which matches neither the current window class nor the new one. |
| Windows | none | Uses `CompanyName`/`ProductName` from `windows/runner/Runner.rc`. Not affected. |
| Flathub leftovers | `io.github.rsevero.mapiah` | `packaging/linux/flatpak/built-on-flathub/` (manifest, patch, README), `scripts/gen_and_copy_flathub.sh`, `packaging/linux/io.github.rsevero.mapiah.desktop`, `packaging/linux/io.github.rsevero.mapiah.metainfo.xml`, the Flathub steps in `packaging/README.md:56-74`, `.gitignore:22`, `assets/icons/io.github.rsevero.mapiah.png` (listed in `pubspec.yaml:115`, used only by `packaging/linux/appimage/mapiah_appimage_instructions.md:19`). `packaging/linux/flatpak/built-on-flathub/README.md:7` and `packaging/windows/README.md:13` name an `org.mapiah.Mapiah.metainfo.xml` that doesn't exist. |
| Flathub code | — | `mpIsFlathub` (`mp_constants.dart:29`, a `--dart-define` no current build sets), used by `MPDialogAux` (`:487`, `_showFlathubUpdateDialog`, `:585`) and `mp_therion_run_dialog_widget.dart:124`; `mpMapiahFlathubAppID` (`mp_constants.dart:836`, unused); Flathub update dialog strings in the `.arb` files. |
| Must stay | `io.github.rsevero.mapiah` | `assets/help/{en,pt}/flathub_disabled.md`: **old Flathub installs download these pages from GitHub's `main` branch** (`https://raw.githubusercontent.com/rsevero/mapiah/main/assets/help/<locale>/flathub_disabled.md`, `mp_dialog_aux.dart:623`) to tell users to move to flatpak.mapiah.org, so they must stay at that path with their `flatpak remove io.github.rsevero.mapiah` line. Also the removal commands in `README.md:55` and `auxiliary/install_instructions/{installation,instalacao}.md`, and the history in `CHANGELOG-0.2.md` and `auxiliary/flatpak-repo-migration-to-mapiah-org.md`. |

## 3. Decisions

1. **The ID is `org.mapiah.mapiah`** on Linux (`APPLICATION_ID`) and macOS (bundle ID), matching the Flatpak, the AppImage, the `.desktop` files and the metainfo. A constant `mpApplicationID = 'org.mapiah.mapiah'` in `mp_constants.dart` (the auto save plan needs it too), with a test that it matches `APPLICATION_ID` and `PRODUCT_BUNDLE_IDENTIFIER`.
2. **Linux settings are carried over once**, at startup, before `SharedPreferencesWithCache.create`:
   * old file: `<data home>/io.github.rsevero.mapiah/shared_preferences.json`; new file: `<data home>/org.mapiah.mapiah/shared_preferences.json`, where `<data home>` is `xdg_directories`' `dataHome` (inside the Flatpak it is the sandbox's, so the Flatpak is covered by the same code);
   * only when the new file doesn't exist and the old one does: create the new folder, copy the file (temporary file, then rename), log it;
   * the old file is **kept**, so going back to an older Mapiah still finds its settings. It is never read again by the new version, so the two copies drift apart after that; that's acceptable for a downgrade;
   * a copy that fails is logged and Mapiah starts with default settings, as it would on a first run, rather than refusing to start.
3. **macOS: the bundle ID changes without a settings migration** (confirmed on 2026-12-08). Mapiah can't copy the settings itself: the new bundle ID's sandbox can't read the old container. Migrating through a temporary-exception entitlement was considered and dropped, with no spike.
   * **Why it isn't a MAJOR change:** the macOS release wasn't working at all until recently, so it has no users with settings to lose in practice. The Versioning rule in `AGENTS.md` ("saved settings or data are not carried over") is about what users rely on, and no macOS user relies on these settings yet. 1.4.0 stays a MINOR release.
   * `PRODUCT_BUNDLE_IDENTIFIER` in `macos/Runner/Configs/AppInfo.xcconfig` becomes `org.mapiah.mapiah`, and `RunnerTests` becomes `org.mapiah.mapiah.RunnerTests` in `project.pbxproj`.
   * Whoever did run a macOS build starts with default settings once, and macOS asks again for any folder access it had granted. The old container (`~/Library/Containers/io.github.rsevero.mapiah/`) stays on disk; the changelog entry says it can be deleted.
4. **Desktop integration is checked, not guessed.** The new ID should make the running window match the `org.mapiah.mapiah.desktop` files (correct icon and grouping in the dock or taskbar, especially on Wayland). On the AppImage and the Flatpak, on X11 and Wayland, check what the window reports (`xprop WM_CLASS` on X11; the compositor's app ID on Wayland) and set `StartupWMClass` in both `.desktop` files to the X11 class actually reported, instead of today's `Mapiah`.
5. **Flathub leftovers are removed** (the Flathub build is over): `packaging/linux/flatpak/built-on-flathub/`, `scripts/gen_and_copy_flathub.sh`, `packaging/linux/io.github.rsevero.mapiah.desktop`, `packaging/linux/io.github.rsevero.mapiah.metainfo.xml`, the Flathub steps of `packaging/README.md`, the `.gitignore` line, and `assets/icons/io.github.rsevero.mapiah.png` (from `pubspec.yaml` too; the AppImage instructions use `m-512x512.png`, as `AppImageBuilder.yml` already does). The wrong `org.mapiah.Mapiah.metainfo.xml` references are fixed.
6. **Flathub code is removed**: `mpIsFlathub` and its branches (`_showFlathubUpdateDialog`; the `!mpIsFlathub` check in `mp_therion_run_dialog_widget.dart` becomes unconditional; the doc comment in `mp_linux_therion_runner.dart`), `mpMapiahFlathubAppID`, and the strings only the Flathub dialog uses. The Flatpak keeps working through its own flag, `mpIsFlatpak` (`mp_constants.dart:33`, set by the Flatpak build and checked in `mp_therion_runner.dart:325` to pick `MPFlatpakTherionRunner`), which doesn't depend on `mpIsFlathub`. This removes no behavior from any current build.
7. **What stays**: the `flathub_disabled.md` help pages (EN and PT) at their path, and the `flatpak remove io.github.rsevero.mapiah` instructions in `README.md` and the install instructions (section 2, last row).

## 4. Phases

Each phase is one commit (or more) with its tests and its own documentation (`CHANGELOG.md` entries, help pages where needed, this plan's **Status**), passes `flutter analyze` and the whole suite, and leaves Mapiah working.

| Phase | What | Documentation it finishes |
|---|---|---|
| 1. Linux ID and settings migration | `mpApplicationID`; `APPLICATION_ID` → `org.mapiah.mapiah`; `MPSettingsMigrationAux.migrateLinuxSettings({required Directory dataHome})` called before the settings are created (decision 2); `xdg_directories` as a direct dependency. | `CHANGELOG.md` **New features** (or **Fixes**, if phase 3 confirms the icon fix): "On Linux, Mapiah now identifies itself as `org.mapiah.mapiah`, like its Flatpak and AppImage, and moves its settings to the matching folder the first time it starts." |
| 2. macOS | Decision 3: the new bundle ID in `AppInfo.xcconfig` and `project.pbxproj`; check that the macOS workflows (`.github/workflows/macos.yml`, `macos-tests.yml`) don't name the old ID. | `CHANGELOG.md` **New features**: "On macOS, Mapiah's bundle ID is now `org.mapiah.mapiah`. Settings from earlier macOS builds aren't carried over; the old folder `~/Library/Containers/io.github.rsevero.mapiah/` can be deleted." |
| 3. Desktop integration | Decision 4: check the window class and app ID on the AppImage and the Flatpak, X11 and Wayland; fix `StartupWMClass`. | `CHANGELOG.md` **Fixes** if the dock icon or grouping was wrong and now isn't. |
| 4. Flathub removal | Decisions 5 and 6. | `CHANGELOG.md` **Infrastructure maintenance**: Flathub packaging, script and code removed; `packaging/README.md` and `release-targets.md` consistent with it. |
| 5. Check and complete | No new code. Checklist below. | Whatever the checks find missing. |

Phases 1 and 4 don't depend on each other. Phase 3 needs phase 1. The auto save plan's phase 1 waits for this plan's phases 1 and 2.

**Phase 5 checklist:**

* `git grep io.github.rsevero.mapiah` lists only what decision 7 keeps, plus history (`CHANGELOG*.md`, `docs/plans/`, `auxiliary/flatpak-repo-migration-to-mapiah-org.md`).
* Upgrading keeps the settings, checked by hand: a native Linux build, the AppImage and the Flatpak, each started once with an older version (settings changed, recent projects filled) and then with the new one. On macOS, the new build starts cleanly with default settings.
* The dock or taskbar shows Mapiah's icon for the AppImage and the Flatpak on X11 and Wayland.
* **The auto save plan is updated to the final ID.** First bring in the pending auto save plan update on branch `docs_auto_save_flatpak_check` (commit `4989ccbf`: the Flatpak check on a build with host access, and the Flatpak's `org.mapiah.mapiah` sandbox folder), rebased on `main`; then change its folders to `~/.local/state/org.mapiah.mapiah/Autosave/`, `~/.var/app/org.mapiah.mapiah/.local/state/org.mapiah.mapiah/Autosave/` in the Flatpak and `~/Library/Containers/org.mapiah.mapiah/Data/Library/Application Support/org.mapiah.mapiah/Autosave/` on macOS, and its `mpApplicationID` to this plan's constant.
* `CHANGELOG.md` entries from phases 1 to 4 read as one coherent set; the version is still right (a carried-over settings move on Linux, and a macOS release with no users yet, aren't breaking changes, so 1.4.0 stays a MINOR release).
* Set this plan's **Status** to implemented.

## 5. Tests

Write each test first and see it fail.

* **`mpApplicationID`** equals `APPLICATION_ID` in `linux/CMakeLists.txt` and `PRODUCT_BUNDLE_IDENTIFIER` in `macos/Runner/Configs/AppInfo.xcconfig` (both read as text by the test).
* **Linux migration** (temp folders as data home): old file only → new file created with the same bytes, old file kept; both present → nothing changes; neither → nothing created; new folder exists but empty → file copied; an unreadable old file → logged, no new file, no exception; the copy goes through a temporary file (no partial new file after a simulated failure).
* **Flathub removal**: the existing update dialog tests still pass without the Flathub branch; no test refers to `mpIsFlathub`.
* Run `flutter analyze` and the whole suite in every phase.

## 6. Risks

* **A settings copy in the wrong place**: `shared_preferences_linux` decides the folder through `path_provider_linux`, which takes the ID from the running GTK application. The migration computes the same path from `mpApplicationID`; the phase 1 manual check (settings survive the upgrade) is what proves they agree.
* **Downgrade after upgrade**: the old version reads the old file, unchanged since the migration. Settings changed in the new version don't go back; acceptable.
* **A macOS user after all**: anyone who used a recent macOS build loses their settings once (decision 3). The changelog entry says so.
* **Old Flathub installs**: they keep fetching `flathub_disabled.md` from `main`; deleting or moving those pages would leave their users without the move notice. Decision 7 keeps them, and phase 5's grep makes sure nothing removed them.
