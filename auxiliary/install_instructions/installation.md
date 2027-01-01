<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Installation instructions
## Table of contents
- [Installation instructions](#installation-instructions)
  - [Table of contents](#table-of-contents)
  - [Introduction](#introduction)
  - [Linux](#linux)
    - [Installing Therion on Linux](#installing-therion-on-linux)
    - [Installing Mapiah on Linux](#installing-mapiah-on-linux)
      - [Option 1: Install Mapiah via AppImage](#option-1-install-mapiah-via-appimage)
      - [Option 2: Install Mapiah via Flatpak](#option-2-install-mapiah-via-flatpak)
      - [Option 3: Install the deb or rpm package](#option-3-install-the-deb-or-rpm-package)
      - [Option 4: Install from the AUR (Arch Linux)](#option-4-install-from-the-aur-arch-linux)
      - [Option 5: Extract the tar.xz file](#option-5-extract-the-tarxz-file)
      - [Mapiah Multiwindow (experimental)](#mapiah-multiwindow-experimental)
  - [macOS](#macos)
    - [Installing Therion on macOS](#installing-therion-on-macos)
    - [Installing Mapiah on macOS](#installing-mapiah-on-macos)
  - [Windows](#windows)
    - [Installing Therion on Windows](#installing-therion-on-windows)
    - [Installing Mapiah on Windows](#installing-mapiah-on-windows)
  - [First run of Therion (test)](#first-run-of-therion-test)
  - [Updating Mapiah](#updating-mapiah)

## Introduction
This document provides detailed instructions for installing Mapiah on the three supported operating systems: Linux, macOS, and Windows.

Since Mapiah is software intended to make working with Therion more user-friendly, the first step is to install Therion on your system. The second step is to install Mapiah itself.

## Linux
### Installing Therion on Linux
Therion packages for several Linux distributions: [Debian GNU/Linux](http://packages.debian.org/testing/science/therion), [Arch Linux](https://aur.archlinux.org/packages/therion/), [Ubuntu](https://packages.ubuntu.com/search?keywords=therion), [Fedora](https://copr.fedorainfracloud.org/coprs/jmbegley/therion/).

After installing Therion, test the installation as described in the "First run of Therion (test)" section below.

### Installing Mapiah on Linux
There are several ways to install Mapiah on Linux, all with the same functionality:
* **AppImage:** a single file that runs without installing anything. Only for 64-bit Intel and AMD computers.
* **Flatpak:** updates with your other Flatpaks, usually with small downloads.
* **deb or rpm:** a package for your distribution, from version 2.0.0 on.
* **AUR:** a package for Arch Linux, from version 2.0.0 on. Only for 64-bit Intel and AMD computers.
* **tar.xz:** a folder with the program, to extract anywhere, from version 2.1.0 on.

On 64-bit ARM computers, such as a Raspberry Pi 5 with a 64-bit system, use the Flatpak, the deb, the rpm or the tar.xz, from version 2.1.0 on. To find out which kind your computer is, run `uname -m`: it shows `x86_64` for Intel and AMD, and `aarch64` for ARM.

#### Option 1: Install Mapiah via AppImage
1. Find the latest available Mapiah version on the [Mapiah releases page](https://github.com/rsevero/mapiah/releases).
2. Download the corresponding `.AppImage` file.
3. Make the downloaded file executable, for example:
   ```bash
   chmod +x Mapiah-<version>.AppImage
   ```
4. Run Mapiah:
   ```bash
   ./Mapiah-<version>-linux-x86_64.AppImage
   ```
5. In Mapiah, open the `cave.th2` file from Therion's sample data (see the "First run of Therion (test)" section below).

    _Note:_ If your Linux installation does not support `.AppImage` files, look up how to enable AppImage support for your specific distribution.

#### Option 2: Install Mapiah via Flatpak
1. If you have the old Flathub package installed, remove it:
```bash
flatpak remove io.github.rsevero.mapiah
```
2. Install Flatpak on your system if it is not already available. Instructions are available at: https://flatpak.org/setup/
3. Install Mapiah from the Mapiah Flatpak repository:
```bash
flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah.flatpakref
```
4. Update it with:
```bash
flatpak update org.mapiah.mapiah
```

If the address in step 3 returns a `404` error, wait a few minutes and try again: new releases can take a short time to appear.

Instead of step 3, you can add the Mapiah repository and install from it:
```bash
flatpak remote-add --user --if-not-exists mapiah https://flatpak.mapiah.org/index.flatpakrepo
flatpak install --user mapiah org.mapiah.mapiah
```

#### Option 3: Install the deb or rpm package
These packages install Mapiah like any other program of your distribution, on 64-bit Intel, AMD and ARM computers. They don't update themselves: to update, install the new version's file the same way.

| Package | Distributions |
|---|---|
| `.deb` | Debian 12, Ubuntu 22.04, and later versions |
| `.rpm` | Fedora, RHEL 9, openSUSE Leap 16.0, and later versions |

1. If you have the Mapiah Flatpak installed, remove it, so your menu doesn't mix the two:
   ```bash
   flatpak uninstall org.mapiah.mapiah
   ```
2. Download the `.deb` or `.rpm` file for your computer from the [Mapiah releases page](https://github.com/rsevero/mapiah/releases):

   | Computer | `.deb` | `.rpm` |
   |---|---|---|
   | Intel and AMD | `…-linux-amd64.deb` | `…-linux-x86_64.rpm` |
   | ARM, from version 2.1.0 on | `…-linux-arm64.deb` | `…-linux-aarch64.rpm` |
3. In the folder of the downloaded file, install it with the command of your distribution. These are for Intel and AMD; on ARM, use the name of the file you downloaded:
   * Debian and Ubuntu:
     ```bash
     sudo apt install ./Mapiah-<version>-linux-amd64.deb
     ```
   * Fedora and RHEL:
     ```bash
     sudo dnf install ./Mapiah-<version>-linux-x86_64.rpm
     ```
   * openSUSE:
     ```bash
     sudo zypper install --allow-unsigned-rpm ./Mapiah-<version>-linux-x86_64.rpm
     ```
4. Open Mapiah from the menu of applications, or with the command `mapiah`.

#### Option 4: Install from the AUR (Arch Linux)
On Arch Linux and the distributions based on it, such as EndeavourOS and CachyOS, install the [`mapiah-bin`](https://aur.archlinux.org/packages/mapiah-bin) package, from version 2.0.0 on. It is for 64-bit Intel and AMD computers.

If you have the Mapiah Flatpak installed, remove it first, so your menu doesn't mix the two:
```bash
flatpak uninstall org.mapiah.mapiah
```

With an AUR helper, such as `yay`, install Mapiah with:
```bash
yay -S mapiah-bin
```

Without one:
1. Install the tools to make packages:
   ```bash
   sudo pacman -S --needed base-devel git
   ```
2. Download the recipe of the package:
   ```bash
   git clone https://aur.archlinux.org/mapiah-bin.git
   ```
3. Make the package and install it:
   ```bash
   cd mapiah-bin
   makepkg -si
   ```

Your AUR helper updates Mapiah together with your other AUR packages. Without one, run `git pull` in the `mapiah-bin` folder and repeat step 3.

#### Option 5: Extract the tar.xz file
This file has only the program, for 64-bit Intel, AMD and ARM computers. Use it when the other options don't suit you, such as on a computer where you can't install packages.

It needs GTK 3 and OpenGL, which most desktops already have, and a distribution at least as recent as those of [option 3](#option-3-install-the-deb-or-rpm-package).

1. Download the `.tar.xz` file for your computer from the [Mapiah releases page](https://github.com/rsevero/mapiah/releases): `…-linux-x86_64.tar.xz` for Intel and AMD, or `…-linux-aarch64.tar.xz` for ARM. On ARM, use `aarch64` instead of `x86_64` in the next steps.
2. In the folder of the downloaded file, extract it:
   ```bash
   tar -xf Mapiah-<version>-linux-x86_64.tar.xz
   ```
3. Run Mapiah:
   ```bash
   ./Mapiah-<version>-linux-x86_64/mapiah
   ```

Mapiah isn't added to the menu of applications, and double-clicking a Therion file doesn't open it. Under Wayland, its window may have a generic icon.

To update, extract the new version's file and delete the old folder. Your settings are kept elsewhere, so they stay.

#### Mapiah Multiwindow (experimental)
The experimental Mapiah Multiwindow, from version 1.7.0 on, shows file tabs in windows of their own. It installs next to Mapiah. Opening several windows needs a Wayland session: under X11 it works with a single window, like Mapiah. On 64-bit ARM computers with Linux, it is available from version 2.1.0 on, as a Flatpak, a deb, an rpm or a tar.xz.

Double-clicking a Therion file still opens Mapiah, not Mapiah Multiwindow.

* **Flatpak:**
  ```bash
  flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah_multiwindow.flatpakref
  ```
* **deb or rpm**, from version 2.0.0 on: follow [option 3](#option-3-install-the-deb-or-rpm-package) with the file whose name starts with `Mapiah-multiwindow-`. In step 1, the Flatpak to remove is `org.mapiah.mapiah_multiwindow`. The command that opens it is `mapiah-multiwindow`.
* **AUR**, from version 2.0.0 on: follow [option 4](#option-4-install-from-the-aur-arch-linux) with the package `mapiah-multiwindow-bin`. The Flatpak to remove is `org.mapiah.mapiah_multiwindow`.
* **tar.xz**, from version 2.1.0 on: follow [option 5](#option-5-extract-the-tarxz-file) with the file whose name starts with `Mapiah-multiwindow-`.

Installed as a deb, an rpm, a tar.xz or from the AUR, Mapiah Multiwindow shares its settings with Mapiah installed in the same way.

## macOS
### Installing Therion on macOS
To install Therion on macOS, follow the instructions below (adapted from the [homebrew-therion](https://github.com/ladislavb/homebrew-therion) repository page).

Please open the Terminal app and follow these instructions:
1. Install the command line tools:
> xcode-select --install
2. Install Homebrew - http://brew.sh/
> /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
>
Test the installation with:
> brew update
> brew doctor
3. Install XQuartz
If your macOS does not include the X11 server (10.12 Sierra+), install it with:
> brew install --cask xquartz
4. Install MacTeX
> brew install --cask mactex
5. Install tcl-tk and bwidget
> brew install tcl-tk bwidget
6. Install Therion
> brew tap ladislavb/homebrew-therion
> brew install therion
7. Copy Loch to /Applications
Loch is installed at `<prefix>/opt/therion/loch.app/`. If you have an older Loch version installed in Applications, remove it and copy the new version with:
> cp -R <prefix>/opt/therion/loch.app /Applications/loch.app
>
Replace `<prefix>` with `/usr/local` for Intel macOS or `/opt/homebrew` for Apple Silicon.

After a successful installation, you should be able to:

    start XTherion by typing the `xtherion` command in Terminal
    run the Therion compiler by typing the `therion` command in Terminal
    start the Loch viewer from Launchpad

### Installing Mapiah on macOS
Mapiah requires macOS 12 (Monterey) or later.

1. Find the latest available Mapiah version on the [Mapiah releases page](https://github.com/rsevero/mapiah/releases).
2. Download the corresponding `.dmg` file.
3. Open the downloaded `.dmg` file and drag the Mapiah icon to the Applications folder.
4. Run Mapiah from the Applications folder.
5. In Mapiah, open the `cave.th2` file from Therion's sample data (see the "First run of Therion (test)" section below).

Mapiah isn't signed with an Apple certificate yet, so macOS blocks it the first time. To allow it, follow Apple's instructions: [Open Anyway](https://support.apple.com/en-us/102445#openanyway).

## Windows
### Installing Therion on Windows
Download the Therion installer for Windows from the [Therion downloads page](https://therion.speleo.sk/download.php) and follow the installer's instructions.

### Installing Mapiah on Windows
1. Find the latest available Mapiah version on the [Mapiah releases page](https://github.com/rsevero/mapiah/releases).
2. Download the `.exe` file for your computer:

   | Computer | File |
   |---|---|
   | Intel and AMD | `…-windows-x64.exe` |
   | ARM, such as those with a Snapdragon processor, from version 2.1.0 on | `…-windows-arm64.exe` |
3. Run the downloaded `.exe` and follow the installer's instructions.
4. After installation, start Mapiah from the Start menu.
5. In Mapiah, open the `cave.th2` file from Therion's sample data (see the "First run of Therion (test)" section below).

To find out which kind your computer is, open **Settings → System → About** and look at _System type_.

On ARM computers with Windows 11, the file for Intel and AMD also works, but more slowly. If you have it installed, the installer for ARM replaces it and keeps your settings.

Mapiah for ARM needs the Microsoft Visual C++ runtime. If your computer doesn't have it, the installer downloads it from Microsoft, so it needs an internet connection. Without one, install [the runtime](https://aka.ms/vc14/vc_redist.arm64.exe) yourself.

Microsoft Defender sometimes flags unknown programs as malware, for example as [Bearfoos.A!ml](https://answers.microsoft.com/en-us/windows/forum/all/bearfoosaml-false-alarm/37707c6a-8222-44ad-a604-d75918dfb519) or [Trojan:Win32/Wacatac.B!ml](https://github.com/flutter/flutter/issues/118430).

If you want to be extra sure, check Mapiah's installer with an online virus scanner before running it.

## First run of Therion (test)
After installing Therion, you can test it with the [sample data](https://therion.speleo.sk/downloads/demo.zip) available on the Therion website:
1. Download the sample data from the Therion website and unzip it somewhere on your disk.
2. Run XTherion (on Unix and macOS, type `xtherion` on the command line; on Windows, there is a shortcut in the Start menu).
3. Open the `thconfig` file from the sample data directory.
4. Press `F9` or click `compile` in the menu to run Therion on the data — you will see some messages from Therion, MetaPost, and TeX.
5. PDF maps and a 3D model will be created in the sample data directory.

## Updating Mapiah
To update Mapiah, follow the same installation instructions for your operating system, downloading the latest available version from the [Mapiah releases page](https://github.com/rsevero/mapiah/releases).

On Windows, the installer replaces the older version and keeps your settings. If Mapiah was pinned to the taskbar in a version before 2.0.0, pin it again.
