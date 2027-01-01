<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Release Targets

Mapiah is released on:
- Linux (AppImage, only for x86_64)
- Linux (deb and rpm, for x86_64 and 64-bit ARM, from one build for each — see `packaging/linux/native/`)
- Linux (tar.xz with only the program, for x86_64 and 64-bit ARM, from the same builds as the deb and the rpm)
- Linux (AUR package `mapiah-bin`, which installs the deb, only for x86_64 — see `packaging/linux/aur/`)
- Linux (Flatpak, for x86_64 and 64-bit ARM — built by GitHub Action)
- macOS (DMG — built by Codemagic)
- Windows (installers for x64 and 64-bit ARM, built by GitHub Action)

Each release also has the experimental **Mapiah Multiwindow** build (`--flavor multiwindow`, see `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`), which installs next to Mapiah. On Linux, its deb, rpm, tar.xz and Flatpak are also for 64-bit ARM, with the same names as Mapiah's after `Mapiah-multiwindow-`:
- Linux: `Mapiah-multiwindow-<version>-linux-x86_64.AppImage`, and the Flatpak `org.mapiah.mapiah_multiwindow`, in the same repository as Mapiah's
- Linux: `Mapiah-multiwindow-<version>-linux-amd64.deb` and `Mapiah-multiwindow-<version>-linux-x86_64.rpm`, and the AUR package `mapiah-multiwindow-bin`, without the file associations, which stay Mapiah's
- Linux: `Mapiah-multiwindow-<version>-linux-x86_64.tar.xz`
- macOS: `Mapiah-multiwindow-<tag>-macOS-universal.dmg`, with `Mapiah Multiwindow.app`
- Windows: `Mapiah-multiwindow-<tag>-windows-x64.exe` and `Mapiah-multiwindow-<tag>-windows-arm64.exe`, its own installers, without the file associations, which stay Mapiah's

**Not supported**: web, Linux/Flathub
