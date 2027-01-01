<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Release Targets

Mapiah is released on:
- Linux (AppImage)
- Linux (deb and rpm, from one build — see `packaging/linux/native/`)
- Linux (tar.xz with only the program, from the same build as the deb and the rpm)
- Linux (AUR package `mapiah-bin`, which installs the deb — see `packaging/linux/aur/`)
- Linux (Flatpak — built by GitHub Action)
- macOS (DMG — built by Codemagic)
- Windows

Each release also has the experimental **Mapiah Multiwindow** build (`--flavor multiwindow`, see `docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md`), which installs next to Mapiah:
- Linux: `Mapiah-multiwindow-<version>-linux-x86_64.AppImage`, and the Flatpak `org.mapiah.mapiah_multiwindow`, in the same repository as Mapiah's
- Linux: `Mapiah-multiwindow-<version>-linux-amd64.deb` and `Mapiah-multiwindow-<version>-linux-x86_64.rpm`, and the AUR package `mapiah-multiwindow-bin`, without the file associations, which stay Mapiah's
- Linux: `Mapiah-multiwindow-<version>-linux-x86_64.tar.xz`
- macOS: `Mapiah-multiwindow-<tag>-macOS-universal.dmg`, with `Mapiah Multiwindow.app`
- Windows: `Mapiah-multiwindow-<tag>-windows-x64.exe`, its own installer, without the file associations, which stay Mapiah's

**Not supported**: web, Linux/Flathub
