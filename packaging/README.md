<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Mapiah release

1. Update Mapiah version in `pubspec.yaml`.
2. Set the date of this release to today in its heading, in both `changelog/CHANGELOG-X.Y.Z.md` (the changelog file of this release) and `CHANGELOG.md` (the index of the releases), and create the `Highlights` section in `changelog/CHANGELOG-X.Y.Z.md`, at its top, above `New features`, `Fixes` and `Infrastructure maintenance` (see the "Changelog" section of `AGENTS.md`), with the most important changes of the release. The highlights are for all users and are also shown on the GitHub release page: keep them succinct and easy to read, as the "Changelog" section of `AGENTS.md` says. While doing it, check the version: the highlights show what kind of release this is. AI models filling or reviewing this section must do this check and, if the version doesn't fit, tell the user and suggest the right one, changing it only with the user's agreement. The rules, from the "Versioning" section of `AGENTS.md`: MAJOR when the release breaks what users or their files rely on, MINOR when it adds features without breaking anything, PATCH when it only fixes things. The most significant change since the last release decides: one feature among many fixes makes it a MINOR release. This work should not be done on a worktree. Do it on main.
3. Suggest at least 3 options or name/URLs for this release. The chosen one goes in the release's heading, in both `changelog/CHANGELOG-X.Y.Z.md` and `CHANGELOG.md`: the script of step 5 reads it from `CHANGELOG.md`. Both are optional: the heading ends with ` - The [Name] release` without a URL, and with the date without a name. This work should also me made on main, not on a worktree.
4. Update `TODO.md` with changes.
5. Update Flutter and Mapiah version in the action/workflow files with:
   1. dart --packages=scripts/no_packages.json scripts/update_flutter_and_mapiah_version.dart
   * If the above script is run by AI, it should show the user the output of the script.
   * This also writes the release's highlights, in English, in the Linux metainfo file, `packaging/linux/org.mapiah.mapiah.metainfo.xml`: software centers show them as what is new.
   * If this release moves to a new Flutter version, check the experimental Mapiah Multiwindow build before releasing: it relies on Flutter's experimental multi-window API, which can change in any Flutter release. Run `scripts/test_multiwindow.sh`, build it (`flutter build <platform> --flavor multiwindow`) and go through the manual checklist of `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md` (section 4). If it fails, release anyway: the release workflows publish Mapiah's files without the Multiwindow ones when a Multiwindow step fails, with a warning in the run.
   * On Linux, Mapiah Multiwindow has a Flutter version of its own, `MULTIWINDOW_FLUTTER` in `.github/workflows/linux.yml`, which the script doesn't change: it stays at 3.50.1 until a stable Flutter fixes the black windows with NVIDIA's driver ([flutter/flutter#198260](https://github.com/flutter/flutter/issues/198260)). Its jobs may fail without holding back Mapiah: the run is then marked as failed, and the Flatpak repository goes without Mapiah Multiwindow until the next release.
   * Obs: This also regenerates the English, French and Portuguese user guide PDFs in the repository root. Google Chrome or Chromium is required (`google-chrome`, `google-chrome-stable`, `chromium` or `chromium-browser` on the `PATH`, or set `CHROME_BIN` to its executable). Include the three PDFs in the release commit.
6. Check the title and the description that the GitHub release will have (see step 8). This only shows them, and fails if the date or the highlights of the release are missing in its changelog file:
   ```bash
   dart --packages=scripts/no_packages.json scripts/publish_release_notes.dart --print
   ```
   * If the above script is run by AI, it should show the user the output of the script.
   Then commit the previous changes with the version as the message. The tag name is read from `pubspec.yaml`, the only place where the version is written:
   ```bash
   TAG="v$(sed -n 's/^version: *//p' pubspec.yaml)"
   git status
   git commit -a -m "$TAG"
   git push
   ```
   In fish, set the variable with:
   ```fish
   set TAG v(sed -n 's/^version: *//p' pubspec.yaml)
   git status
   git commit -a -m "$TAG"
   git push
   ```
7. Create a new tag with the new version (in the same shell, so `TAG` is still set):
   ```bash
   git tag -a "$TAG" -m "$TAG"
   git push origin "$TAG"
   ```
8. Check the title and the description of the release on GitHub. The _Mapiah Linux_ workflow writes them from `changelog/CHANGELOG-X.Y.Z.md`, with `scripts/publish_release_notes.dart`, once it has published the AppImage. Until then, the release has a provisional title and description.
   * The title is `Mapiah vX.Y.Z - The Name release`, or `Mapiah vX.Y.Z` for a release without a name.
   * The description is the top of the changelog file, up to the end of the highlights, and a link to the whole file, as it is in the release's tag:
      ```markdown
      ## X.Y.Z - YYYY-MM-DD - The [Name](URL) release

      _The sentence below the heading in the changelog file, if there is one._

      * Highlights:
        * ...

      The full changelog for version [X.Y.Z](https://github.com/rsevero/mapiah/blob/vX.Y.Z/changelog/CHANGELOG-X.Y.Z.md).
      ```
   * If the job _Write the title and the description of the release_ failed or was skipped, run it again, or write them from your computer, with `gh` logged in, once the release exists. Without a tag, the script uses the version in `pubspec.yaml`:
      ```bash
      dart --packages=scripts/no_packages.json scripts/publish_release_notes.dart vX.Y.Z
      ```
   * To correct the description, change the changelog file and run the same command. It replaces the whole title and description, including anything written by hand on GitHub.
   * If a Multiwindow file is missing (see step 5), say so by hand at the end of the description.
9. Check that the AUR has the new version of [`mapiah-bin`](https://aur.archlinux.org/packages/mapiah-bin) and [`mapiah-multiwindow-bin`](https://aur.archlinux.org/packages/mapiah-multiwindow-bin): the _Mapiah Linux_ workflow publishes them after the debs. If a job of theirs failed, run it again or publish the package by hand (see [below](#the-aur-package)). Until then, Mapiah installed from the AUR doesn't tell about the new version.

## Mapiah flatpak test release

1. Update Mapiah version in `pubspec.yaml` to some `-rcXX` version.
2. Update Flutter and Mapiah version in the action/workflow files with:
   1. dart --packages=scripts/no_packages.json scripts/update_flutter_and_mapiah_version.dart
   2. This also regenerates the three user guide PDFs and requires Google Chrome or Chromium (or `CHROME_BIN`).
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
## Mapiah macOS test build

Builds the macOS DMG without publishing anything: no tag, no GitHub release, and no version change needed.

1. Push the commit to test (any branch).
2. In Codemagic, _Start new build_ with the **Build MacOS test** workflow (`build-macos-test` in `codemagic.yaml`) on that branch. It runs the tests, builds the universal DMG and checks it exactly as the release build does.
3. Download the DMG from the build's artifacts. It's named `Mapiah-test-<commit>-macOS-universal.dmg`, next to the experimental Multiwindow build's `Mapiah-multiwindow-test-<commit>-macOS-universal.dmg`; to name them otherwise, set the environment variable `MAPIAH_TAG_PARAM` (e.g. `v1.3.0-rc1`) when starting the build.

For only one of the apps, without tests or a DMG, use one of these workflows instead:

* **Build MacOS app test** (`build-macos-app-test`): the regular Mapiah.
* **Build MacOS Multiwindow test** (`build-macos-multiwindow-test`): the experimental Multiwindow build.

For only the tests, use **Test MacOS app** (`test-macos-app`) for the whole test suite, **Test MacOS Multiwindow** (`test-macos-multiwindow`) for the few tests that need the Multiwindow build, or **Test MacOS** (`test-macos`) for both.

The two builds of only one app use far fewer build minutes, and make the same zips as the **Mapiah macOS build** workflow of GitHub (see [below](#mapiah-builds-of-any-commit)), for when GitHub has no macOS runner available.

Don't use the **Build MacOS** workflow for this: started by hand, it attaches the DMG to the newest `vX.Y.Z` GitHub release, creating it if needed.

## Mapiah Linux test build

Builds the AppImages, the deb, the rpm, the tar.xz, the AUR packages and the Flatpaks without publishing anything: no GitHub release, nothing pushed to the AUR, and the Flatpak repository at `flatpak.mapiah.org` stays as it is.

1. Push the commit to test (any branch).
2. In GitHub, **Actions → Mapiah Linux → Run workflow** on that branch, with _Test only_ ticked (the default). _Simulated tag for testing_ names the files (`v1.0.0-test` gives `Mapiah-1.0.0-test-linux-x86_64.AppImage`).
3. Download the run's artifacts:
   * `mapiah-appimage-<tag number>`: the AppImage and the user guides.
   * `mapiah-deb-rpm`: the deb, the rpm and the tar.xz. Unlike the released ones, they never ask about telemetry at startup, and send none, so they can be tried on several distributions.
   * `mapiah-deb-rpm-arm64`: the same for 64-bit ARM computers.
   * `mapiah-multiwindow-deb-rpm`: the same for the experimental Multiwindow build, `Mapiah-multiwindow-…`.
   * `mapiah-multiwindow-deb-rpm-arm64`: the same for 64-bit ARM computers.
   * `mapiah-aur` and `mapiah-multiwindow-aur`: the `PKGBUILD` and `.SRCINFO` of the AUR packages. Their checksum is that of this run's deb, so they are only to look at.
   * `mapiah-multiwindow-appimage-<tag number>`: the experimental Multiwindow build's AppImage (`Mapiah-multiwindow-…`).
   * `org.mapiah.mapiah-x86_64`: the Flatpak bundle. Install it with `flatpak install --user org.mapiah.mapiah.flatpak`.
   * `org.mapiah.mapiah-aarch64`: the same for 64-bit ARM computers.
   * `org.mapiah.mapiah_multiwindow-x86_64`: the Multiwindow build's Flatpak bundle, installed the same way next to Mapiah's.
   * `org.mapiah.mapiah_multiwindow-aarch64`: the same for 64-bit ARM computers.
   * `mapiah-flatpak-repo-<tag number>` and `mapiah-flatpakref-<tag number>`: the Flatpak repository, with all the Flatpaks, and their `.flatpakref` files, as they would be deployed.

With _Test only_ unticked, the run publishes like a release: it creates (or adds to) the GitHub release of the simulated tag, which also creates that tag, and deploys the Flatpak repository to `flatpak.mapiah.org`, replacing the released one with the build of the chosen branch. It never pushes to the AUR: only a pushed release tag does.

### The deb, the rpm and the tar.xz

The three are made from one build by `packaging/linux/native/build_packages.sh`, the deb and the rpm with [nFPM](https://nfpm.goreleaser.com). The tar.xz has only the program, in one folder, without a menu entry, icons or file types. The workflow then installs, starts and uninstalls them in a container of each distribution, with `packaging/linux/native/check_package.sh`, and publishes them only if no check fails. In the same container, with the libraries the package brought, it extracts and starts the tar.xz. AlmaLinux stands in for RHEL. AlmaLinux 10 has no Xvfb, so there Mapiah starts in the Xvfb of the runner, outside the container.

Those of Mapiah Multiwindow are made by the same script, with `--multiwindow`, in jobs of their own with `MULTIWINDOW_FLUTTER`. They are checked alone and next to Mapiah's, so they are published only when Mapiah's could be built too. The virtual display of the check is X11, where Mapiah Multiwindow has a single window: try its several windows by hand, under Wayland.

Those for 64-bit ARM, of Mapiah and of Mapiah Multiwindow, are made and checked with the same steps, on ARM runners of GitHub. They are published on their own: a failure there doesn't hold back those for Intel and AMD, nor the other way round. The checks use a virtual display with software drawing, so try a release on a real ARM computer too, such as a Raspberry Pi 5 with a 64-bit system.

If a check fails, the release goes out without the deb, the rpm and the tar.xz of that architecture. After fixing the cause, run the failed jobs again.

A distribution whose servers are unavailable doesn't hold back the release. The check tries for some minutes to download its image and read its repositories. If it can't, the job passes with the warning _Not checked on …_, shown in the summary of the run. Once the repositories were read, any failure is one of the check, even if a server caused it: run the failed jobs again.

At least one distribution with the deb and one with the rpm must be checked. Otherwise the job _Confirm the checks of the packages_ fails and nothing of that architecture is published. Run **all** the jobs again later: the checks that were skipped passed, so _Re-run failed jobs_ leaves them out.

To make them by hand, with `patchelf` installed:

```bash
flutter build linux --release
packaging/linux/native/install_nfpm.sh ~/.local/bin
packaging/linux/native/build_packages.sh build/linux/x64/release/bundle <version> build/packages
```

On an ARM computer, the folders start with `build/linux/arm64` instead of `build/linux/x64`. The packages are always for the architecture of the computer that makes them.

For Mapiah Multiwindow, build with `--flavor multiwindow`, and give `build_packages.sh` `--multiwindow` and the folder `build/linux/x64/multiwindow/release/bundle`.

A package made this way needs at least the glibc version of the computer that built it, though it asks only for that of Ubuntu 22.04: use it for tests on the same distribution.

To try them by hand, `packaging/linux/native/create_test_vms.sh create <folder with the packages>` makes virtual machines with Ubuntu 26.04 (GNOME), AlmaLinux 10 (GNOME) and openSUSE Tumbleweed (KDE Plasma), each with the packages of the folder and a sample project. The comment at the top of the script says how to use it and what it needs. AlmaLinux 10 is worth trying before a release, since the workflow doesn't start Mapiah there.

### The Flatpaks for ARM

The Flatpaks for 64-bit ARM go into the same repository, and Flatpak picks the one for the user's computer. If its job fails, the release goes out without it, with a warning in the run, and the repository has no Mapiah for ARM until the next deploy. Mapiah on ARM then tells about no new version: it reads `mapiah_version_aarch64.json`, which is written only with that Flatpak. Mapiah Multiwindow does the same with `mapiah_multiwindow_version_aarch64.json`.

### The AUR package

`mapiah-bin` installs the deb of the release, and `mapiah-multiwindow-bin` that of Mapiah Multiwindow. For each one, the AUR has only its recipe, `PKGBUILD`, and a summary of it, `.SRCINFO`, in a git repository of its own. Both are made from `packaging/linux/aur/PKGBUILD.in`: change that file, not the ones in the AUR.

The _Mapiah Linux_ workflow updates both at each release. For each package:

1. A job makes it from the deb of the run in a container of Arch Linux, and installs, starts and uninstalls it there, with `packaging/linux/aur/check_aur_package.sh`. _Test only_ runs do this too.
2. Once the deb is on the release page, another job pushes the two files to the AUR, with `packaging/linux/aur/publish_aur_package.sh`. It does nothing if the AUR already has them, and refuses to replace a newer version.

#### The SSH key of the workflow

The workflow has an SSH key of its own, used for nothing else. The private key is the secret `AUR_SSH_PRIVATE_KEY` of the GitHub environment `aur`, which only tags matching `v[0-9]*` can use. Only the step that pushes gets it.

To create the key, or replace it:

1. Make a new one, without a passphrase:
   ```bash
   ssh-keygen -t ed25519 -N "" -C mapiah-github-workflow -f ~/.ssh/id_ed25519_aur_workflow
   ```
2. Add the contents of `~/.ssh/id_ed25519_aur_workflow.pub` to the SSH keys of the AUR account that maintains the packages, one key per line. When replacing a key, remove the old line.
3. Store the private key in GitHub:
   ```bash
   gh secret set AUR_SSH_PRIVATE_KEY --env aur --repo rsevero/mapiah < ~/.ssh/id_ed25519_aur_workflow
   ```
4. Delete both files: a lost key is replaced, not recovered.

If the key leaks, remove it from the AUR account first.

The AUR's host key is written in `publish_aur_package.sh`. If the AUR changes it, the push fails: compare the new one with the fingerprints Arch Linux publishes before changing it there.

#### By hand

This needs Arch Linux, or a distribution based on it, and the AUR account that maintains the package.

1. Get the package's repository, the first time only. The AUR gives it empty if the package doesn't exist yet. Keep its branch as `master`, the only one the AUR accepts, and set the name and email of its commits, which the AUR shows publicly:
   ```bash
   git clone ssh://aur@aur.archlinux.org/mapiah-bin.git ~/devel/aur/mapiah-bin
   git -C ~/devel/aur/mapiah-bin config user.name "Mapiah developers"
   git -C ~/devel/aur/mapiah-bin config user.email "contact@mapiah.org"
   ```
2. Make the files for the released version:
   ```bash
   packaging/linux/aur/make_aur_package.sh <version> ~/devel/aur/mapiah-bin
   ```
3. Make the package, install it and try it:
   ```bash
   cd ~/devel/aur/mapiah-bin
   makepkg -si
   ```
4. Publish only the two files:
   ```bash
   git add PKGBUILD .SRCINFO
   git commit -m "<version>"
   git push origin HEAD:master
   ```

For `mapiah-multiwindow-bin`, do the same steps with its name in place of `mapiah-bin`, and `make_aur_package.sh --multiwindow` in step 2.

To change the package without a new version of Mapiah, give the script a higher release: `make_aur_package.sh <version> ~/devel/aur/mapiah-bin "" 2`.

To try it before a release, give the script a deb, such as one of a _Test only_ run, and another folder. The version must have only numbers: `make_aur_package.sh 1.0.0 /tmp/mapiah-bin <deb>`.

## Mapiah Windows test build

Builds the Windows installers, for Intel and AMD and for 64-bit ARM, without publishing anything.

1. Push the commit to test (any branch).
2. In GitHub, **Actions → Mapiah Windows release → Run workflow** on that branch, with _Test only_ ticked (the default).
3. Download the run's artifacts, `mapiah-windows-installers`, for Intel and AMD, and `mapiah-windows-arm64-installers`, for 64-bit ARM. Each has Mapiah's installer and the experimental Multiwindow build's (`Mapiah-multiwindow-…`). GitHub keeps them for 14 days. The files are named after the version in `pubspec.yaml`, not after _Simulated tag for testing_.

The run fails when the tests fail or an installer is missing.

With _Test only_ unticked, the run publishes like a release: it uploads the installers to the GitHub release of the simulated tag, creating the release and the tag when they don't exist. The simulated tag must then be `v` and the version in `pubspec.yaml`, or the installers aren't found.

### The installers for ARM

Flutter builds only for the architecture of the computer it runs on, so those for 64-bit ARM are made in a job of their own, on an ARM runner of GitHub. The job installs each one, checks that all its programs and libraries are for ARM, starts Mapiah and uninstalls it, with `packaging/windows/check_arm64_installer.ps1`. It also checks that the installer gets the Visual C++ runtime when it is missing. The whole test suite runs only on Intel and AMD; the tests of the Multiwindow build run on both.

Mapiah needs the Microsoft Visual C++ runtime. The [GPL](https://www.gnu.org/licenses/gpl-faq.html#WindowsRuntimeAndGPL) doesn't allow Mapiah to bring its DLLs, so the installer for ARM downloads Microsoft's own installer of it, from Microsoft, when it is missing or too old. Never add those DLLs to an installer.

They are published after those for Intel and AMD, so failing tests stop them too. A failure in the ARM job doesn't hold back the others: the release then goes out without the installers for ARM. After fixing the cause, run the failed jobs again.

To make one by hand, on a Windows computer with ARM and Inno Setup:

```
flutter build windows --release --dart-define=isWindowsInstaller=true
ISCC /DArm64 /DRuntimeMinor=<number> "/DBuildDir=<repository>\build\windows\arm64\runner\Release" "/O<output folder>" packaging\windows\mapiah.iss
```

`<number>` is the minor version of the Visual C++ tools that built Mapiah, such as 44 for 14.44.

For Mapiah Multiwindow, build with `--flavor multiwindow`, and give ISCC `/DMultiWindow` too and the folder `build\windows\arm64\multiwindow\runner\Release`.

## Mapiah builds of any commit

Three workflows build the app of a chosen commit, without packaging an installer or publishing anything, and optionally run the tests first, to try a commit on a platform you don't have at hand:

| Workflow | Runner | Artifact | Contents |
|---|---|---|---|
| **Mapiah Linux build** (`build-linux.yml`) | `ubuntu-22.04` | `mapiah-linux-x64-<commit>` | `mapiah-linux-x64-<commit>.tar.gz`: the release bundle. Extract it and run `./mapiah` in its folder. |
| **Mapiah macOS build** (`build-macos.yml`) | `macos-15-intel` | `mapiah-macos-universal-<commit>` | `mapiah-macos-universal-<commit>.zip`: the universal `Mapiah.app`, only ad-hoc signed. After unzipping, run `xattr -dr com.apple.quarantine Mapiah.app` before opening it. |
| **Mapiah Windows build** (`build-windows.yml`) | `windows-latest`, or `windows-11-arm` for _arm64_ | `mapiah-windows-x64-<commit>` or `mapiah-windows-arm64-<commit>` | The release folder. Unzip it anywhere and run `mapiah.exe`. Pick the computers it is for in the _architecture_ option. |

1. Push the commit to build (any branch).
2. In GitHub, **Actions → Mapiah <platform> build → Run workflow**. In _Commit SHA, branch or tag to build_, give a commit SHA (full or abbreviated), a branch name or a tag. Left empty, it builds the latest commit on `main`. Leave _Use workflow from_ on `main`: the workflow checks out the commit you give, whatever branch it is on. Tick _Run the tests before building_ to run the test suite first (off by default); failing tests then stop the build, and the run keeps a `<platform>-build-test-failures` artifact with the results and the images of failed goldens.
3. Download the artifact from the run page. The run's summary names the commit it built. GitHub deletes the artifact after 14 days (`retention-days` in the workflow).

The Linux and macOS artifacts are archives inside the artifact's zip: a workflow artifact loses executable bits and symbolic links, which the app needs.
