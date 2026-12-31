<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Changelog

## 2.0.1 - not yet released

* Fixes:
  * In Mapiah installed from the AUR, the new version dialog and _About Mapiah_ link to the package's page in the AUR, `mapiah-bin` or `mapiah-multiwindow-bin`, instead of the GitHub release page.
* Infrastructure maintenance:
  * The _Mapiah Linux_ workflow updates the AUR packages, `mapiah-bin` and `mapiah-multiwindow-bin`, at each release. It makes each one in a container of Arch Linux, installs, starts and uninstalls it, and pushes it to the AUR once the deb is published. _Test only_ runs do all but the push. The SSH key is in a GitHub environment that only release tags can use. See `packaging/README.md`. Added `t4283`.
