<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Mapiah release

1. Update Mapiah version in `pubspec.yaml`.
2. Set the date of this release to today and create the `Highlights` section of the release in `CHANGELOG.md`, at its top, above `New features`, `Fixes` and `Infrastructure maintenance` (see the "Changelog" section of `AGENTS.md`), with the most important changes of the release. While doing it, check the version: the highlights show what kind of release this is. AI models filling or reviewing this section must do this check and, if the version doesn't fit, tell the user and suggest the right one, changing it only with the user's agreement. The rules, from the "Versioning" section of `AGENTS.md`: MAJOR when the release breaks what users or their files rely on, MINOR when it adds features without breaking anything, PATCH when it only fixes things. The most significant change since the last release decides: one feature among many fixes makes it a MINOR release. This work should not be done on a worktree. Do it on main.
3. Suggest at least 3 options or name/URLs for this release. This work should also me made on main, not on a worktree.
4. Update `TODO.md` with changes.
5. Update Flutter and Mapiah version in the action/workflow files with:
   1. dart --packages=scripts/no_packages.json scripts/update_flutter_and_mapiah_version.dart
   * Obs: This also regenerates the English and Portuguese user guide PDFs in the repository root. Google Chrome or Chromium is required (`google-chrome`, `google-chrome-stable`, `chromium` or `chromium-browser` on the `PATH`, or set `CHROME_BIN` to its executable). Include both PDFs in the release commit.
6. Commit the previous changes with the version as the message. The tag name is read from `pubspec.yaml`, the only place where the version is written:
   ```bash
   TAG="v$(sed -n 's/^version: *//p' pubspec.yaml)"
   git status
   git commit -a -m "$TAG"
   ```
   In fish, set the variable with:
   ```fish
   set TAG v(sed -n 's/^version: *//p' pubspec.yaml)
   git status
   git commit -a -m "$TAG"
   ```
7. Push the previous changes
8. Create a new tag with the new version (in the same shell, so `TAG` is still set):
   ```bash
   git tag -a "$TAG" -m "$TAG"
   git push origin "$TAG"
   ```
9.  After the new release has been created in GitHub:
   1. update the release title to include the version number and the name of the release;
   2. update the release description including the changelog for the release.

## Mapiah flatpak test release

1. Update Mapiah version in `pubspec.yaml` to some `-rcXX` version.
2. Update Flutter and Mapiah version in the action/workflow files with:
   1. dart --packages=scripts/no_packages.json scripts/update_flutter_and_mapiah_version.dart
   2. This also regenerates both user guide PDFs and requires Google Chrome or Chromium (or `CHROME_BIN`).
3. Commit the previous changes with the version as the message. The tag name is read from `pubspec.yaml`:
   ```bash
   TAG="v$(sed -n 's/^version: *//p' pubspec.yaml)"
   git commit -m "$TAG"
   ```
   In fish, set the variable with:
   ```fish
   set TAG v(sed -n 's/^version: *//p' pubspec.yaml)
   git commit -m "$TAG"
   ```
4. Push the previous changes
5. Create a new lightweight tag with the new version (in the same shell, so `TAG` is still set):
   ```bash
   git tag "$TAG"
   git push origin "$TAG"
   ```
6. At the _~/devel/io.github.rsevero.mapiah_ repo pull any changes from the remote main branch and create new branch:
      ```bash
      git co master
      git pull
      ```
7.  At the main Mapiah repo _~/devel/mapiah_ (from the repo root) generate the Flatpak build files and copy them to the Flathub repo:
   ```bash
   ./scripts/gen_and_copy_flathub.sh
   ```
8.  At the _~/devel/io.github.rsevero.mapiah_ repo:
   1. Test the new release Flatpak build locally with:
      ```bash
      flatpak run --command=flathub-build org.flatpak.Builder --install io.github.rsevero.mapiah.yml
      flatpak run --command=flatpak-builder-lint org.flatpak.Builder manifest io.github.rsevero.mapiah.yml
      flatpak run --command=flatpak-builder-lint org.flatpak.Builder repo repo
      ```
   2. Test the test release with:
       ```bash
       flatpak run io.github.rsevero.mapiah
      ```

## Mapiah macOS test build

Builds the macOS DMG without publishing anything: no tag, no GitHub release, and no version change needed.

1. Push the commit to test (any branch).
2. In Codemagic, _Start new build_ with the **Build MacOS test** workflow (`build-macos-test` in `codemagic.yaml`) on that branch. It runs the tests, builds the universal DMG and checks it exactly as the release build does.
3. Download the DMG from the build's artifacts. It's named `Mapiah-test-<commit>-macOS-universal.dmg`; to name it otherwise, set the environment variable `MAPIAH_TAG_PARAM` (e.g. `v1.3.0-rc1`) when starting the build.

Don't use the **Build MacOS** workflow for this: started by hand, it attaches the DMG to the newest `vX.Y.Z` GitHub release, creating it if needed.

## Mapiah Linux test build

Builds the AppImage and the Flatpak without publishing anything: no GitHub release, and the Flatpak repository at `flatpak.mapiah.org` stays as it is.

1. Push the commit to test (any branch).
2. In GitHub, **Actions → Mapiah Linux → Run workflow** on that branch, with _Test only_ ticked (the default). _Simulated tag for testing_ names the files (`v1.0.0-test` gives `Mapiah-1.0.0-test-linux-x86_64.AppImage`).
3. Download the run's artifacts:
   * `mapiah-appimage-<tag number>`: the AppImage and the user guides.
   * `org.mapiah.mapiah-x86_64`: the Flatpak bundle. Install it with `flatpak install --user org.mapiah.mapiah.flatpak`.
   * `mapiah-flatpak-repo-<tag number>` and `mapiah-flatpakref-<tag number>`: the Flatpak repository and its `.flatpakref`, as they would be deployed.

With _Test only_ unticked, the run publishes like a release: it creates (or adds to) the GitHub release of the simulated tag, which also creates that tag, and deploys the Flatpak repository to `flatpak.mapiah.org`, replacing the released one with the build of the chosen branch.
