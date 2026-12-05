<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Therion symbol-set showcases

This directory contains one `.th2` drawing and one `.thconfig` export for each
Therion symbol set:

- ASF
- AUT
- BCRA
- NSS
- NZSS
- SBE
- SKBB
- SM
- UIS

Each configuration sources only its matching `.th` survey, which in turn
inputs only that symbol set's `.th2` fixture. This keeps every generated PDF
isolated from the other showcase symbol sets. Run Therion from this directory,
passing the configuration for the symbol set to inspect:

```sh
therion therion_uis_showcase.thconfig
```

`therion_all_showcase` gathers in one map every point, line and area type
or subtype that any of these sets defines, plus the types drawn by Therion's
built-in label system. Its configuration has no `symbol-set` override, so
each type is drawn with the set Therion's `thTrans.mp` picks as its default.
Its `.th2` lists the few types it leaves out and why.

Generated PDFs are ignored by Git. The SM configuration demonstrates its
special grid and scale-bar symbols through layout directives. SKBB's
`dimensions` area symbol is generated from survey dimensions rather than an
ordinary TH2 area, so it is not represented as an area block in its fixture.
