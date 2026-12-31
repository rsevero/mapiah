<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Study: deb, rpm and AUR packages for Mapiah

**Date:** 2026-12-24, on Mapiah 1.7.0 (Flutter 3.50.4)
**Status:** phase 1 is done ([plan](../plans/2026-12-24-deb-rpm-packages.md)). Phase 2 is prepared in `packaging/linux/aur/`, published by hand in the AUR for 2.0.0, and updated by the _Mapiah Linux_ workflow from the next release on. The rest is as studied, before any of it was made. The first decisions are in section 8.

## 1. Summary

It is possible, and the packages themselves are the small part. As a test, one configuration file of about 30 lines turned the 1.7.0 Linux build into a deb, an rpm and an Arch package in a few seconds, each of 17 to 18 MB (the AppImage has 58 MB). They were not installed or run.

The real work is around the packages: a few changes in Mapiah, testing on each distribution, and, if users should get updates through `apt` or `dnf`, a signed repository to maintain.

| Goal | Work | Recommendation |
|---|---|---|
| deb and rpm files on the GitHub release page | Small | Do it first |
| AUR package `mapiah-bin` | Small; needs an AUR account, which we have | Do it next |
| Own `apt` and `dnf` repository, with updates | Medium, plus a signing key to look after | Only if users ask for it |
| rpm on Fedora COPR | Medium | Alternative to an own `dnf` repository |
| Debian's official archive | Large, for a Debian packager | Not now; more realistic than before (section 6) |
| Fedora's official repositories | Very large | No. Fedora users are served by our rpm instead |

## 2. What we already have

* The `.desktop` file, MIME types, metainfo and icons. The Flatpak's `.desktop` file (`Exec=mapiah %F`) works unchanged for all three formats.
* `linux.yml`, which builds on Ubuntu 22.04 and publishes to the GitHub release. Its AppImage job took under 5 minutes for 1.7.0.
* A relocatable bundle: Mapiah finds its files next to its real executable. It can live in `/usr/lib/mapiah`, with a link in `/usr/bin/mapiah`.
* Code that already handles a build of no package: Therion runs directly, and _Open in a new Mapiah window_ starts the same executable.

### Which distributions would work

The published 1.7.0 build needs glibc 2.34, libstdc++ of GCC 11 (`GLIBCXX_3.4.29`) and GTK 3. By those versions it should run on Ubuntu 22.04, Debian 12, RHEL 9 and anything newer, such as current Fedora, openSUSE and Arch. Ubuntu 20.04 and Debian 11 are too old.

Only x86_64 is built today. ARM would be separate work for every format.

## 3. Problems found in the current build

These apply to all three formats.

1. **The AppImage's bundle can't be reused.** It is compiled with `isAppImage=true`. Outside an AppImage, _Open in a new Mapiah window_ would then do nothing, and the About dialog and telemetry would say AppImage. The packages need a `flutter build linux --release` of their own.
2. **`libdartjni.so` needs Java.** The `jni` package, which comes in only through Android plugins (`path_provider_android`, `shared_preferences_android`), puts this library in the Linux bundle. It needs `libjvm.so`, so tools that detect dependencies, such as `rpmbuild` and `dpkg-shlibdeps`, would ask for Java or fail. The Linux code doesn't appear to use it. Leave it out of the packages, and check that Mapiah still starts and saves settings.
3. **Build paths inside the plugins.** The libraries of `url_launcher` and `window_size` keep a `RUNPATH` to the build machine (`/home/runner/work/…`). It is harmless in practice, but package checkers complain and it is bad hygiene. Fix it with `patchelf --set-rpath '$ORIGIN'`.
4. **The metainfo file is outdated.** Its only release is 0.2.5, of 2025-06-21. Software centers show this for installed packages. The release script should update it.

Problems 3 and 4 affect the current AppImage or Flatpak too, so fixing them is useful anyway.

## 4. Changes in Mapiah

**Package type.** Mapiah learns its package from compile-time flags. With flags, deb, rpm and Arch would need three builds. Instead, build once and have the packager write a small file in the bundle, such as `data/package` with `deb`, `rpm` or `aur`, read at startup.

This changes:

* `MPBuildPackage` and `MPBuildDescription.currentPackage`, for the About dialog;
* `releaseAssetNameForPackage`, so the new version notice waits for the right file;
* `_getBuildType` in the telemetry controller, the telemetry help page with the new build types `deb` and `rpm`;
* the tests `t3650` and `t3654`.

**New version notice.** Without this change, Mapiah would announce a version as soon as it is on GitHub, even if the AUR or a repository doesn't have it yet. The Flatpak solved the same problem with a version file in its repository.

**Living next to other packages:**

* The Flatpak and the native packages use the same `.desktop` file name, so a desktop normally shows only one of them. Document that users should install one.
* The AppImage and the native packages share settings and autosave folders.
* Mapiah Multiwindow comes later (section 8, decision 4). It uses the same application ID and doubles the files to build and test.

## 5. The formats

### 5.1 deb and rpm files

**Tool: [nFPM](https://nfpm.goreleaser.com/)**, one program that makes deb, rpm and Arch packages from one YAML file. It doesn't detect dependencies, so they are listed by hand, which suits a list this short and avoids problem 2. The alternative, native `debian/` and `.spec` files, is more work and only pays off for official repositories or COPR.

| | deb | rpm |
|---|---|---|
| Needs | `libgtk-3-0t64 \| libgtk-3-0`, `libstdc++6 (>= 11)`, `libc6 (>= 2.34)` | `libgtk-3.so.0()(64bit)`, `libstdc++.so.6(GLIBCXX_3.4.29)(64bit)`, `libc.so.6(GLIBC_2.34)(64bit)` |
| Recommends | `therion` | nothing: Fedora's repositories don't have Therion |

* GTK has two names because Debian 13 and Ubuntu 24.04 renamed it.
* Both also need the OpenGL libraries EGL, GL and GLES, which Mapiah loads only while running, so `ldd` doesn't show them. The first check on GitHub found this: without GLES, Mapiah stopped at startup.
* The rpm asks for libraries, not package names, because the names differ: openSUSE has no `libstdc++` package, only `libstdc++6`. The repositories of openSUSE Tumbleweed, Leap 16.0 and 15.6, and AlmaLinux 9 and 10 (compatible with RHEL) have all three libraries.
* `fc-list`, from fontconfig, is used to list fonts. Mapiah works without it, so it can be a recommendation.
* Therion should never be a hard dependency: many users compile their own.
* The menu, MIME and icon caches are normally refreshed by the distribution itself. Confirm this in the install tests before adding scripts.

With only files on the release page, users update by downloading the new file, as with the AppImage.

### 5.2 AUR

**`mapiah-bin`**, which repackages our published deb, is the practical choice. AUR rules require the `-bin` suffix for prebuilt programs whose source is available. It is a `PKGBUILD` of about 40 lines and a generated `.SRCINFO`. It should disable stripping (`options=('!strip')`), as `libapp.so` is not an ordinary library.

A **`mapiah`** package compiled by the user is possible but fragile. Mapiah follows new Flutter versions within days, and the AUR is behind: `flutter` is at 3.41.2 and marked outdated, and `flutter-bin` at 3.50.3. It would have to download the exact Flutter version itself.

**The account.** We have one (section 8), which matters: after malware attacks in 2026, the AUR closed the registration of new accounts. The latest reports found say it is still closed, with no date, while existing accounts can create and update packages. The AUR's own pages couldn't be read for this study, so check this.

No package with Mapiah in its name existed in the AUR on 2026-12-24, so `mapiah` and `mapiah-bin` are free. Debian (12 to unstable) and Ubuntu (22.04, 24.04 and 26.04) have none either.

If the account can't be used, keep the `PKGBUILD` in our repository and attach nFPM's Arch package to the release, for `pacman -U`.

Each release needs a new version and checksum pushed to the AUR. CI can do it with an SSH key. Since attackers have targeted the AUR, that key should be used for nothing else.

### 5.3 Repositories, for automatic updates

| Option | For | Against |
|---|---|---|
| **Own repository on GitHub Pages**, such as `packages.mapiah.org` | Reuses our build; serves both `apt` and `dnf` | A GPG key to protect for years. Needs a second GitHub repository: ours already publishes `flatpak.mapiah.org`, and each deploy replaces the whole site |
| **[COPR](https://docs.copr.fedorainfracloud.org/user_documentation.html)** | Free, signs the packages, keeps the latest build of each package | rpm only. Needs a `.spec` and a Fedora account. Building from source needs network access turned on, to download Flutter |
| **openSUSE Build Service** | Builds for several distributions | No network in builds, so Flutter and every Dart package must be uploaded with the source |
| **Launchpad PPA** | Familiar to Ubuntu users | Ubuntu only, accepts only source, and reportedly no network in builds |

The own repository is the best fit. At 17 to 18 MB per file, GitHub Pages' limits (1 GB per site, 100 GB a month) are enough if only the last few versions are kept. The 100 GB are about 5,500 downloads a month.

COPR's terms ask for a Fedora-approved license, which the GPL is, and don't require following Fedora's packaging guidelines. They don't mention prebuilt programs, so ask before uploading our build there.

## 6. Official distribution repositories

**Debian** is closer than expected: Flutter itself is now packaged, and version 3.50.1 reached Debian testing on 2026-12-06. Mapiah Multiwindow is already built with 3.50.1, so the version is not a problem today. Still:

* everything must be built from source without network, and Mapiah has about 100 Dart dependencies, each to be packaged or included in an accepted way;
* Mapiah often requires very recent Flutter and Dart versions;
* a Debian developer must sponsor it, and a stable Debian would keep an old Mapiah for years.

This is a job for someone from Debian. The Debian Flutter maintainers and whoever maintains `therion` there are the people to ask.

**Fedora**: this is only about being in Fedora's own repositories, where `dnf install mapiah` works without adding anything. Our rpm from phase 1 is meant to work on Fedora, and COPR is open to us too.

The official repositories require building from source with what Fedora already has, and Fedora has no Flutter. Someone would first have to package and maintain Flutter, its engine and Mapiah's Dart dependencies there. Fedora doesn't have Therion either.

## 7. Amount of work

The agent times cover writing and running things, and assume the work is given to an AI agent such as the one that wrote this study. They are estimates. The user's part is given as tasks, since there is no data to estimate its time.

| Phase | What is written | Agent | User |
|---|---|---|---|
| **1. deb and rpm on the release page** | nFPM file, a packing action and a job in `linux.yml`, package type in Mapiah, tests, fixes of section 3, installation instructions and help pages (EN/PT) | About 1 hour, mostly waiting for tests and a few CI runs of about 5 minutes | Review. Install and try on real desktops (list below) |
| **2. AUR** | `PKGBUILD`, `.SRCINFO`, an update step in CI, instructions | About 20 minutes | Create the SSH key, publish the first version, answer comments there |
| **3. `apt` and `dnf` repository** | Signing, repository generation, a second GitHub repository's workflow, version file, instructions | 1 to 2 hours, mostly CI runs | Create and back up the GPG key, set up DNS and secrets, test an update between two versions |

**To try by hand for each package:** install, start from the menu, open a `.th2` by double-clicking, run Therion, _Open in a new Mapiah window_, settings kept after a restart, update from an earlier version, uninstall. The minimum is Ubuntu 22.04, the latest Ubuntu LTS, Debian 13, Fedora, Arch, openSUSE and RHEL.

* **In CI:** containers of each distribution, on every release, check that the package installs and no library is missing.
* **By hand:** virtual machines, for the desktop part. AlmaLinux can stand in for RHEL without a subscription.

**After that, for every release:** phase 1 adds one CI job and nothing by hand. Phase 2 adds a check that the AUR was updated. Phase 3 adds a key that must never be lost or leaked. All three add support questions and new distribution versions to test, a couple of times a year.

## 8. Recommendation

1. Do phase 1. It has the best return: native packages for most Linux users, with no new accounts, keys or servers.
2. Do phase 2, with the existing AUR account.
3. Wait for requests before phase 3. The Flatpak already gives automatic updates on every distribution.

### Decisions of the user (2026-12-24)

1. There is an AUR account, so phase 2 can go ahead.
2. deb and rpm files without automatic updates are fine as a first step.
3. The packages should be tested on openSUSE and RHEL. Announce them as supported only after those tests pass.
4. Mapiah Multiwindow should be included, but can come in a second step, after Mapiah's own packages work. It needs its own package name, folder, command, `.desktop` file and icons, no file associations, and a small change in `linux/my_application.cc`, so desktops don't take its windows for Mapiah's. Done for 1.8.0, for the deb, the rpm and the AUR.

## 9. How this was checked

* **Measured:** the bundle inside the published `Mapiah-1.7.0-linux-x86_64.AppImage` (libraries, `RUNPATH`, glibc and libstdc++ versions). Test packages made from it with nFPM 2.49.2, without `libdartjni.so`: deb 17.5 MB, rpm 18.1 MB, Arch 17.3 MB. The trial rpm asked for `libstdc++` by package name, so it wouldn't install on openSUSE; section 5.1 has the right dependencies.
* **Not tested:** installing or running those packages, and the fixes of section 3. The list of distributions comes from library versions, not from trials.
* **Less certain:** the AUR registration state, and the build rules of openSUSE's service, Launchpad and Fedora, come partly from search results, as several official pages blocked automated reading. Check them before relying on them.

### Sources

* Debian: [Flutter](https://tracker.debian.org/pkg/flutter), [Flutter engine](https://tracker.debian.org/pkg/flutter-engine), [GTK 3](https://packages.debian.org/search?keywords=libgtk-3-0), [Therion](https://packages.debian.org/search?keywords=therion)
* Ubuntu: [GTK 3](https://packages.ubuntu.com/search?keywords=libgtk-3-0), [Launchpad PPAs](https://documentation.ubuntu.com/launchpad/user/reference/packaging/ppas/ppa)
* Fedora: [search for Therion](https://packages.fedoraproject.org/search?query=therion), [search for Flutter](https://packages.fedoraproject.org/search?query=flutter), [COPR documentation](https://docs.copr.fedorainfracloud.org/user_documentation.html)
* AUR: [submission guidelines](https://wiki.archlinux.org/title/AUR_submission_guidelines), [flutter](https://aur.archlinux.org/packages/flutter), [flutter-bin](https://aur.archlinux.org/packages/flutter-bin), [LWN on the 2026 attacks](https://lwn.net/Articles/1086489/), [report on closed registration](https://pbxscience.com/arch-linux-aur-sign-ups-stay-closed-reopening-when-its-ready/)
* openSUSE: [network access in builds](https://lists.opensuse.org/archives/list/buildservice@lists.opensuse.org/thread/X3XE7FRRB6FXU53IUGGZWJUDKNZFCC4N)
* Tools and hosting: [nFPM configuration](https://nfpm.goreleaser.com/docs/configuration/), [GitHub Pages limits](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits)
