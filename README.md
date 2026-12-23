<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Mapiah

[Free software](https://www.gnu.org/philosophy/free-sw.en.html) graphical interface for [Therion](https://therion.speleo.sk/) cave mapping written in [Flutter](https://flutter.dev/).

> **Mapiah now runs on macOS.** Version 1.4.0, _the macOS release_, is the first Mapiah release tested successfully on macOS, as a universal app for Apple silicon and Intel Macs. Mapiah is now available, and tested, on Linux, macOS and Windows. See [MacOS](#macos) for how to install it.

## Main objectives
User-friendly interface to the powerful Therion mapping software.

As an intended side effect, it aims to completely replace xTherion, the venerable but ostensibly ancient Therion graphical interface.

Also create a thriving community of users and developers to make it as powerful and user friendly as such community needs and creates.

## Interesting characteristics
* Visually distinguish all point, line, and area types supported by Therion.
* Graphical interface for editing all supported options of points, lines, and areas supported by Therion.
* Multiple mouse and keyboard pan and zoom options.
* On save, original file lines are only changed if an actual edit modified them, which facilitates version control management.
* Uses Therion as the source of truth regarding supported features; i.e., if Therion supports it, Mapiah should support it as well.
  * As a secondary effect, tries to update and detail the Therion Book so it better reflects Therion features.
* Equivalent versions for Linux, MacOS and Windows.
* Unlimited undo/redo.
* Redos available after some undos and new actions merged in the undo queue.

## Current status
With the release of version 0.3.0, Mapiah is considered to have reached "real editing" full capabilities.

Mapiah is in fast development stage, but it is already usable for real mapping work. It is being used by the author and some other people to map real caves, and it is already being used in some caving courses.

If you have TH2 files you want to edit and want to give Mapiah a try, please do. If you find any issue, please report it as a [Mapiah Issue](https://github.com/rsevero/mapiah/issues).

Linux AppImage and Flatpak and Windows versions are being used regularly. The macOS version was tested successfully on a real Mac for the first time in version 1.4.0.

## User documentation

The installation instructions, complete help pages, and keyboard shortcut sheets are available as PDFs in the repository root: [View the English user guide](https://cdn.jsdelivr.net/gh/rsevero/mapiah@main/Mapiah-User-Guide-en.pdf), [view the French user guide](https://cdn.jsdelivr.net/gh/rsevero/mapiah@main/Mapiah-Guide_utilisateur-fr.pdf) and [view the Portuguese user guide](https://cdn.jsdelivr.net/gh/rsevero/mapiah@main/Mapiah-Guia_do_usuario-pt.pdf). Each release also includes the three PDFs as downloadable assets.

Release maintainers regenerate them before tagging by running `dart --packages=scripts/no_packages.json scripts/update_flutter_and_mapiah_version.dart` as described in `packaging/README.md` (requires Google Chrome); the AppImage release workflow regenerates and uploads them to the GitHub release.

## Installation

### Linux

#### AppImage
Available at [Mapiah releases](https://github.com/rsevero/mapiah/releases).

#### Flatpak
Mapiah Flatpak version moved back to manual Flatpak distribution.

This was necessary because running Therion from a Flathub distributed package is a nightmare. I am sorry from the trouble. I really hope this issue is definitely solved now.

To remove Flathub packages:

```bash
flatpak remove io.github.rsevero.mapiah
```

To install flatpak version:

```bash
flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah.flatpakref
```

If you have already installed the non-Flathub version, you can update it with:

```bash
flatpak update org.mapiah.mapiah
```

##### Install from Mapiah GitHub Pages Flatpak repo
You can install using the `.flatpakref` link below:
`https://flatpak.mapiah.org/org.mapiah.mapiah.flatpakref`

If that URL returns `404`, wait a few minutes and try again. New releases can take a short time to appear on GitHub Pages.

```bash
# Option 1: install directly from the generated flatpakref
flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah.flatpakref
```

```bash
# Option 2: add the generated repository and install from it
flatpak remote-add --user --if-not-exists mapiah https://flatpak.mapiah.org/index.flatpakrepo
flatpak install --user mapiah org.mapiah.mapiah
```

##### Mapiah Multiwindow
The experimental Mapiah Multiwindow, from version 1.7.0 on, shows file tabs in windows of their own. It installs next to Mapiah:

```bash
flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah_multiwindow.flatpakref
```

#### Other formats
If someone is interested in creating Linux packages in other formats like arch, deb, rpm, snap or other package and is interested in my help, please contact me at rsev AT pm.me.

### MacOS
Available at [Mapiah releases](https://github.com/rsevero/mapiah/releases), as a universal DMG for Apple silicon and Intel Macs. Requires macOS 12 (Monterey) or later. Supported and tested on macOS since version 1.4.0.

As Mapiah has no Apple compatible signing yet its necessary to allow special permission to run Mapiah in MacOS: [Open Any Way](https://support.apple.com/en-us/102445#openanyway)

### Windows
Available at [Mapiah releases](https://github.com/rsevero/mapiah/releases).

Apparently Microsoft Defender is keen on flagging unknown executables as having some kind of malware. Sometimes as [Bearfoos.A!ml](https://answers.microsoft.com/en-us/windows/forum/all/bearfoosaml-false-alarm/37707c6a-8222-44ad-a604-d75918dfb519), sometimes as [Trojan:Win32/Wacatac.B!ml](https://github.com/flutter/flutter/issues/118430). Maybe others.

If you want to be extra sure, you can check Mapiah's setup exe file with some online virus scanner service before installing it.

## Reporting bugs

As is probably the case in all Free Software projects, the developers of Mapiah aim to produce completely bug-free software. As it happens in all software, they fail.

Please register bugs and enhancement suggestions as a [Mapiah Issue](https://github.com/rsevero/mapiah/issues).

When reporting bugs, please consider the following advice, which tries to make everybody happier:

* Check if the behavior you are identifying as a bug is actually a bug. For applicable types of issues, remember that Mapiah treats Therion as the 'source of truth.'
* If applicable, check if the Therion Book clearly defines the behavior you are expecting. If not, please consider submitting an update for the Therion Book.
* Remember that it is almost impossible for a developer to fix an issue the developer can't reproduce or at least see. To help with that, you can (should?):
  * Provide detailed steps explaining how to reproduce the bug;
  * Provide minimal files necessary to reproduce the bug;
  * Provide videos showing the bug (especially recommended for interaction-related issues);
  * Any other info that might help the developers visualize the issue you are reporting.

If you have some free time and want to see the above recommendations more extensively described, read [How to Report Bugs Effectively](https://www.chiark.greenend.org.uk/~sgtatham/bugs.html). I read it a few decades ago and am still impacted.

## Changelog and Roadmap

[Changelog](https://github.com/rsevero/mapiah/blob/main/CHANGELOG.md)

[Roadmap](https://github.com/rsevero/mapiah/blob/main/ROADMAP.md)

## Name origin

_Mapiah_ comes from the (Brazilian) Portuguese word _mapear_.

In Portuguese, _Let's go mapping?_ is _Vamos mapear?_

In Brazil, it is usually pronounced as _Vâmu mapiá?_

As the internet doesn't deal well with accents, _mapiá_ became _mapiah_.

## Translations

Mapiah is written in English. Each translation is the responsibility of its translator, who decides its terms, recorded in the language's translation glossary.

| Language | Translator | Glossary |
|---|---|---|
| French | Tristan Carel | [French translation glossary](docs/french_translation_glossary.md) |
| Portuguese (Brazilian) | Rodrigo Severo | [Portuguese translation glossary](docs/portuguese_translation_glossary.md) |

To translate Mapiah into another language, or to help with an existing translation, open an issue or a pull request.

## Meta

Rodrigo Severo – rsev AT pm.me

Distributed under the GNU GPL 3 license. See [LICENSE](https://github.com/rsevero/mapiah/blob/main/LICENSE.md) for more information.

[https://github.com/rsevero/mapiah](https://github.com/rsevero/mapiah)

## Contributing

1. Fork it (<https://github.com/rsevero/mapiah/fork>)
2. Create your feature branch (`git checkout -b feature/fooBar`)
3. Commit your changes (`git commit -am 'Add some fooBar'`)
4. Push to the branch (`git push origin feature/fooBar`)
5. Create a new Pull Request
