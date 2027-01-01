<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Update available

There are newer versions of Mapiah, but not on Flathub. This version, from Flathub, is no longer updated.

To change to the current version, run these commands in a terminal:

```
# Remove this version of Mapiah.
flatpak remove io.github.rsevero.mapiah
# Install the latest Flatpak version of Mapiah from the official repository.
flatpak install --user --from https://flatpak.mapiah.org/org.mapiah.mapiah.flatpakref
```

See also the page of [Mapiah on Flathub](https://flathub.org/apps/details/io.github.rsevero.mapiah).

## Why Mapiah left Flathub

* **Size**: Flathub required Mapiah to include Therion and all it needs. The package grew from about 14 MB to over 950 MB.
* **Speed**: the included Therion is much slower than one installed on your computer.
* **Work**: each new version took a long time to build, with many manual steps.
