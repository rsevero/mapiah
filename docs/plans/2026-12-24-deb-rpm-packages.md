<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Phase 1: deb and rpm files on the release page

**Status:** in progress: steps 1 to 5 written on 2026-12-24, and tried by hand that day on Ubuntu 26.04, AlmaLinux 10.3 and openSUSE Tumbleweed; the merge is still to do. It is phase 1 of the [study of deb, rpm and AUR packages](../studies/2026-12-24-deb-rpm-aur-packages.md).

**Result:** each release also has `Mapiah-<version>-linux-amd64.deb` and `Mapiah-<version>-linux-x86_64.rpm`. No repository, AUR or Multiwindow yet.
**Where:** a new branch from `main`, `feat_deb_rpm_packages`, one commit per step, each with its tests, texts (EN/PT) and changelog entry. The study's branch is merged first (`ccm`).

## Steps
1. **Mapiah knows its package.**
   - The packager writes `data/package` (`deb` or `rpm`) in the bundle, so one build serves both. Mapiah reads it once at startup; a missing or unknown value means no package, as today.
   - Add `deb` and `rpm` to `MPBuildPackage`: About dialog, telemetry (new build types `deb` and `rpm`, decided by the user on 2026-12-24), and the new version notice, which waits for the right file.
   - Extend tests `t3650` and `t3654`; update the telemetry help page.
2. **Clean the bundle and build the packages.**
   - `packaging/linux/native/nfpm.yaml` and `build_packages.sh <bundle> <version>`, which also runs locally.
   - The script works on a copy: it removes `libdartjni.so`, sets the plugins' `RUNPATH` to `$ORIGIN` with `patchelf`, and writes `data/package`.
   - Files go in `/usr/lib/mapiah`, with a `/usr/bin/mapiah` link, the Flatpak's `.desktop` file, MIME types, metainfo, icons and license.
   - Dependencies as in section 5.1 of the study. The deb recommends `therion`.
   - nFPM is pinned to one version and its checksum is verified.
3. **Metainfo release.** `update_flutter_and_mapiah_version.dart` writes the current version and date in the metainfo file, now stuck at 0.2.5.
4. **CI.**
   - A `packages` job in `linux.yml`, separate so its failure doesn't hold back the AppImage or Flatpak. It builds on Ubuntu 22.04, without `isAppImage`.
   - An install check in containers: Ubuntu 22.04 and 26.04, Debian 12 and 13, Fedora, openSUSE Leap 16 and Tumbleweed, AlmaLinux 9 and 10. Each installs the package, looks for missing libraries with `ldd`, starts Mapiah under Xvfb for a few seconds (not on AlmaLinux 10, which has no Xvfb), and uninstalls it.
   - Files are published only if every check passes. A _Test only_ run keeps them as artifacts.
5. **Documents.** Installation instructions (EN/PT), the file associations and autosave texts of the home help page, both READMEs if needed, `release-targets.md`, `packaging/README.md` and the study. French pages are left to their translator, and I'll list the outdated ones.

## Checks before merging
- `flutter analyze`, `scripts/test_fast.sh`, and a _Test only_ run on GitHub. That run needs the branch pushed, so I'll ask you first.
- By hand, by you, in virtual machines: Ubuntu, Debian, Fedora, openSUSE and AlmaLinux. Open from the menu, double-click a `.th2`, run Therion, _Open in a new Mapiah window_, restart with settings kept, uninstall.

## Risks
- Removing `libdartjni.so` could break something at startup: the Xvfb check and the settings test cover it.
- openSUSE or RHEL is announced as supported only after your tests there pass.

**Time:** about 1 hour of my work, mostly tests and CI, plus your tests.
