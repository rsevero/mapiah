<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Changelog

## 1.8.0 - not yet released

* New features:
  * In _About Mapiah_, the name of the release is now the link to its page, instead of being followed by the URL.
* Infrastructure maintenance:
  * The macOS DMGs are made again. `scripts/create_dmg.sh` wrote relative paths in appdmg's layout file, which appdmg resolves from that file's folder, `build/`, so it never found the app: the _Build MacOS_ workflow of Codemagic failed for the `v1.7.0` tag. The paths are now absolute. Its check of the app icon no longer fails when the app has many assets, and `scripts/verify_dmg.sh` now also finds volumes with spaces in their names, such as _Mapiah Multiwindow_.
  * The Codemagic workflows _Test MacOS_ and _Test MacOS app_ run the tests with `scripts/test_fast.sh`, in parallel shards, one per processor, instead of a plain `flutter test`. The durations of the test files are kept in Codemagic's cache. The workflows that build keep the plain `flutter test`.
  * The macOS builds of Codemagic and GitHub ask Flutter for a universal app, since a future Flutter release will build only for Apple silicon by default. `scripts/create_dmg.sh` now fails when the app lacks the code for Intel or for Apple silicon Macs.
  * Removed the `open_file` package, which Mapiah no longer used. Its macOS plugin also gave deprecation warnings in each macOS build.
  * The _Build MacOS_ workflow of Codemagic publishes nothing when any of its steps failed. Codemagic runs the publishing script even then, so a DMG that failed its check would still have been published. The Multiwindow DMG, whose failure doesn't hold back Mapiah's, is now also published only when it passed its check.
  * Added a study of deb, rpm and AUR packages for Mapiah, `docs/studies/2026-12-24-deb-rpm-aur-packages.md`: what they need, the problems found in the current Linux build, and the work involved. Its first phase, deb and rpm files on the release page, has a plan: `docs/plans/2026-12-24-deb-rpm-packages.md`.
