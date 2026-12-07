<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Therion Symbol Type Coverage

**Created:** 2026-07-28
**Updated:** 2026-12-06 (SBE points, lines and areas; all-sets showcase; ASF; BCRA; NSS; NZSS; UIS wall:presumed and wall:underlying), generated from the code: each Mapiah cell is what
`getTherionPointSymbol`, `getTherionLineDefinition` and
`getTherionAreaPatternDefinition` resolve to, not a hand assessment.

> **Keep these documents current.** Any work that adds, changes or removes a
> Therion symbol, decorator, area pattern, label or dispatch rule (code under
> `lib/src/painters/therion_*/` or the Therion branches of
> `MPVisualController`) updates, in the same commit:
> - [the coverage table](2026-07-28-therion-symbol-type-coverage.md): the cells
>   of every affected type, as `getTherionPointSymbol`,
>   `getTherionLineDefinition` and `getTherionAreaPatternDefinition` resolve
>   them, its "Updated" date, and its list of types still drawn as
>   placeholders;
> - [the roadmap](2026-07-15-therion-symbol-rendering-roadmap.md): its status
>   table and its known follow-ups;
> - the plan of the phase the work belongs to: its status line, sub-phase
>   headings and checklist ([Phase 2.5](2026-07-21-therion-symbol-rendering-phase2.5-labels.md),
>   [Phase 4](2026-08-24-therion-symbol-rendering-phase4-additional-symbol-sets.md),
>   [default dispatch](2026-08-25-therion-symbol-rendering-thtrans-default-dispatch.md)).

This inventory covers every user-facing point, line, and area type token in
Therion's `thtt_point_types`, `thtt_line_types`, and `thtt_area_types` tables,
plus the subtypes Mapiah dispatches on separately (`air-draught`,
`water-flow` and `station` points; `wall`, `water-flow`, `survey` and `border`
lines). It excludes only the internal `UNKNOWN` sentinels. The `pitch` line
token is included because Therion accepts it as an alias of `pit`.

Columns:

- **Sets defining it**: the sets that directly define a MetaPost macro for the
  type, including `let` aliases. `built-in label system` means that Therion
  renders the type through its C++/`p_label` path rather than a set-specific
  macro. Therion calls its Austrian set `AUT`; there is no `AUS` set.
- **`thTrans.mp` default**: the set whose macro Therion uses when the
  configuration has no `symbol-set` override, as transcribed in
  `lib/src/painters/therion_common/mp_therion_default_symbol_set.dart`.
- **TherionDefault, TherionUIS, TherionSKBB, TherionAUT, TherionBCRA, TherionNSS, TherionNZSS**: what Mapiah draws
  under each visualization method that can be chosen in the settings. A set
  name says whose symbol, decorator or pattern is drawn; `label` is the
  Phase 2.5 label renderer; `base stroke` is Mapiah's shared base line with
  no decorator, matching a plain Therion stroke; `—` is the ordinary Mapiah
  placeholder. TherionDefault follows `thTrans.mp`; the other six try their
  own set first, then `thTrans.mp`'s default, then UIS.
- **Showcases**: the `auxiliary/therion_showcase/therion_<set>_showcase.th2`
  files that use the type. `all` is `therion_all_showcase.th2`, which uses
  every type some set or the built-in label system defines.

The TherionSBE and TherionASF methods are hidden in the settings. SBE is
registered for its points, lines and areas, and ASF for its points and its
area.
TherionSBE and TherionASF draw the same as TherionDefault in any case, since
each is `thTrans.mp`'s default for every type it defines.

## Point types

| Therion type | Sets defining it | `thTrans.mp` default | TherionDefault | TherionUIS | TherionSKBB | TherionAUT | TherionBCRA | TherionNSS | TherionNZSS | Showcases |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `air-draught` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `air-draught:summer` | UIS | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, default, uis |
| `air-draught:winter` | UIS | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, default, uis |
| `altar` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `altitude` | built-in label system | — | label | label | label | label | label | label | label | all, default, uis |
| `anastomosis` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `anchor` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `aragonite` | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | all, nss |
| `archeo-excavation` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `archeo-material` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `audio` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `bat` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `bedrock` | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | all, asf |
| `blocks` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `bones` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `borehole` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `breakdown-choke` | NSS, AUT | NSS | NSS | NSS | NSS | AUT | NSS | NSS | NSS | all, aut, nss |
| `bridge` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `camp` | UIS, SKBB | SKBB | SKBB | UIS | SKBB | SKBB | SKBB | SKBB | SKBB | all, default, skbb, uis |
| `cave-pearl` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `clay` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `clay-choke` | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | all, aut |
| `clay-tree` | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | all, aut |
| `continuation` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `crystal` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `curtain` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `curtains` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `danger` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `date` | built-in label system | — | label | label | label | label | label | label | label | all, default, uis |
| `debris` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `dig` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `dimensions` | built-in label system | — | label | label | label | label | label | label | label | all, default, uis |
| `disc-pillar` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `disc-pillars` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `disc-stalactite` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `disc-stalactites` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `disc-stalagmite` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `disc-stalagmites` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `disk` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `electric-light` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `entrance` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `ex-voto` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `extra` | none (C++-handled) | — | — | — | — | — | — | — | — | — |
| `fixed-ladder` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `flowstone` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `flowstone-choke` | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | all, nss |
| `flute` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `gate` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `gradient` | UIS, BCRA, NSS, SKBB, AUT | SKBB | SKBB | UIS | SKBB | AUT | BCRA | NSS | SKBB | all, aut, bcra, default, nss, skbb, uis |
| `guano` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `gypsum` | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | all, nss |
| `gypsum-flower` | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | all, nss |
| `handrail` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `height` | built-in label system | — | label | label | label | label | label | label | label | all, default, uis |
| `helictite` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `helictites` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `human-bones` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `ice` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `ice-pillar` | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | all, aut |
| `ice-stalactite` | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | all, aut |
| `ice-stalagmite` | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | all, aut |
| `karren` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `label` | built-in label system | — | label | label | label | label | label | label | label | all, default, uis |
| `low-end` | UIS, NSS | UIS | UIS | UIS | UIS | UIS | UIS | NSS | UIS | all, default, nss, uis |
| `map-connection` | none (C++-handled) | — | — | — | — | — | — | — | — | — |
| `masonry` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `moonmilk` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `mud` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `mudcrack` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `nameplate` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all |
| `narrow-end` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `no-equipment` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `no-wheelchair` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `paleo-material` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `passage-height` | built-in label system | — | label | label | label | label | label | label | label | all, default, uis |
| `pebbles` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `pendant` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `photo` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `pillar` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `pillar-with-curtains` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `pillars` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `pillars-with-curtains` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `popcorn` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `raft` | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | all, nss |
| `raft-cone` | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | NSS | all, nss |
| `remark` | built-in label system | — | label | label | label | label | label | label | label | all, default, uis |
| `rimstone-dam` | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | all, asf |
| `rimstone-pool` | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | all, asf |
| `root` | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | all, asf |
| `rope` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `rope-ladder` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `sand` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `scallop` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `section` | none | — | — | — | — | — | — | — | — | — |
| `seed-germination` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `sink` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `snow` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `soda-straw` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `spring` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `stalactite` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `stalactite-stalagmite` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `stalactites` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `stalactites-stalagmites` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `stalagmite` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `stalagmites` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `station` | ASF, SKBB, AUT | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, asf, aut, skbb |
| `station-name` | built-in label system[^station-name] | — | — | — | — | — | — | — | — | all |
| `station:fixed` | AUT, ASF | ASF | ASF | ASF | ASF | AUT[^aut-station] | ASF | ASF | ASF | all, asf, aut |
| `station:natural` | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | all, asf |
| `station:painted` | AUT, SKBB | SKBB | SKBB | SKBB | SKBB | AUT[^aut-station] | SKBB | SKBB | SKBB | all, aut, skbb |
| `station:temporary` | AUT, SKBB, ASF | ASF | ASF | ASF | SKBB | AUT | ASF | ASF | ASF | all, asf, aut, skbb |
| `steps` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `traverse` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `tree-trunk` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `u` | universal/custom (`p_u`) | — | — | — | — | — | — | — | — | — |
| `vegetable-debris` | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | ASF | all, asf |
| `via-ferrata` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `volcano` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `walkway` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `wall-calcite` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `water` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `water-drip` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `water-flow` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `water-flow:intermittent` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `water-flow:paleo` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `water-flow:permanent` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all |
| `wheelchair` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |

## Line types

| Therion type | Sets defining it | `thTrans.mp` default | TherionDefault | TherionUIS | TherionSKBB | TherionAUT | TherionBCRA | TherionNSS | TherionNZSS | Showcases |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `abyss-entrance` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `arrow` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `border` | SKBB | — | — | — | — | — | — | — | — | all, asf, aut, default, sbe, skbb, uis |
| `border:invisible` | none | — | — | — | — | — | — | — | — | — |
| `border:presumed` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `border:temporary` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `border:visible` | SKBB | SKBB[^skbb-unported] | — | — | — | — | — | — | — | all, skbb |
| `ceiling-meander` | SKBB, UIS, NZSS, AUT | SKBB | SKBB | UIS | SKBB | UIS | SKBB | SKBB | UIS[^nzss-alias] | all, aut, default, nzss, skbb, uis |
| `ceiling-step` | SKBB, UIS, NZSS, AUT | SKBB | SKBB | UIS | SKBB | UIS | SKBB | SKBB | UIS[^nzss-alias] | all, aut, default, nzss, skbb, uis |
| `chimney` | SKBB, UIS, NZSS | UIS | UIS | UIS | SKBB | UIS | UIS | UIS | NZSS | all, default, nzss, skbb, uis |
| `contour` | UIS, SKBB, AUT | SKBB | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, aut, default, skbb, uis |
| `dripline` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `fault` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `fixed-ladder` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `floor-meander` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `floor-step` | UIS, AUT | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, aut, default, uis |
| `flowstone` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `gradient` | UIS, BCRA | UIS | UIS | UIS | UIS | UIS | BCRA | UIS | UIS | all, bcra, default, uis |
| `handrail` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `joint` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `label` | built-in label system | — | — | — | — | — | — | — | — | all |
| `low-ceiling` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `map-connection` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `moonmilk` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `overhang` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `pit` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `pit-chimney` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `pitch` | UIS (alias of `pit`) | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `rimstone-dam` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `rimstone-pool` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `rock-border` | UIS | UIS | base stroke | base stroke | base stroke | base stroke | base stroke | base stroke | base stroke | all, default, uis |
| `rock-edge` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, uis |
| `rope` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `rope-ladder` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `section` | SKBB | SKBB[^skbb-unported] | — | — | — | — | — | — | — | all, skbb |
| `slope` | SKBB, BCRA | SKBB | SKBB | SKBB | SKBB | SKBB | BCRA | SKBB | SKBB | all, bcra, skbb |
| `steps` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `survey` | SKBB, UIS, AUT | SKBB | SKBB | UIS | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, default, skbb, uis |
| `survey:cave` | UIS, AUT, SKBB | SKBB | SKBB | UIS | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `survey:surface` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `u` | universal/custom (`l_u`) | — | — | — | — | — | — | — | — | — |
| `via-ferrata` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `walkway` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `wall` | UIS, SKBB, NZSS, AUT | — | base stroke | base stroke | base stroke | base stroke | base stroke | base stroke | base stroke | all, asf, aut, bcra, default, nss, nzss, sbe, skbb, sm, uis |
| `wall:bedrock` | UIS | UIS | base stroke | base stroke | base stroke | base stroke | base stroke | base stroke | base stroke | all, default, uis |
| `wall:blocks` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `wall:clay` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT[^aut-wall-clay] | SKBB | SKBB | SKBB | all, aut, skbb |
| `wall:debris` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `wall:flowstone` | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | all, aut |
| `wall:ice` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `wall:invisible` | universal (`l_invisible`) | — | — | — | — | — | — | — | — | — |
| `wall:moonmilk` | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | all, aut |
| `wall:overlying` | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | all, aut |
| `wall:pebbles` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `wall:pit` | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | AUT | all, aut |
| `wall:presumed` | UIS, NZSS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | NZSS | all, default, nzss, uis |
| `wall:sand` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `wall:underlying` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `wall:unsurveyed` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `water-flow` | UIS, SKBB | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, skbb, uis |
| `water-flow:conjectural` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `water-flow:intermittent` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | all, skbb |
| `water-flow:permanent` | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all |

## Area types

| Therion type | Sets defining it | `thTrans.mp` default | TherionDefault | TherionUIS | TherionSKBB | TherionAUT | TherionBCRA | TherionNSS | TherionNZSS | Showcases |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `bedrock` | SKBB | SKBB[^skbb-bedrock] | — | — | — | — | — | — | — | all, skbb |
| `blocks` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `clay` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `debris` | UIS, SKBB, AUT | SKBB | SKBB | UIS | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, default, skbb, uis |
| `flowstone` | ASF, AUT | ASF | ASF | UIS | ASF | AUT | ASF | ASF | ASF | all, asf, aut, default, uis |
| `ice` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `moonmilk` | SKBB | SKBB | UIS | UIS | UIS | UIS | UIS | UIS | UIS | all, default, skbb, uis |
| `mudcrack` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `pebbles` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `pillar` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `pillar-with-curtains` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `pillars`[^mapiah-only-areas] | none | — | — | — | — | — | — | — | — | — |
| `pillars-with-curtains`[^mapiah-only-areas] | none | — | — | — | — | — | — | — | — | — |
| `sand` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | UIS | UIS | UIS | all, aut, default, uis |
| `snow` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | SKBB | SKBB | SKBB | all, aut, skbb |
| `stalactite` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `stalactite-stalagmite` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `stalagmite` | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | SBE | all, sbe |
| `sump` | UIS, SKBB, AUT | UIS | UIS | UIS | SKBB | AUT | UIS | UIS | UIS | all, aut, default, skbb, uis |
| `u` | universal/custom (`a_u`) | — | — | — | — | — | — | — | — | — |
| `water` | UIS, SKBB, AUT | UIS | UIS | UIS | SKBB | AUT | UIS | UIS | UIS | all, aut, default, skbb, uis |

## Still drawn as placeholders under TherionDefault

Types whose `thTrans.mp` default set has not been ported, so TherionDefault
(and every other method, unless noted in the table) shows the Mapiah
placeholder where Therion draws a symbol:

| Default set | Points | Lines | Areas |
| --- | --- | --- | --- |
| SKBB | — | 2: `border:visible`, `section` | — |

They are left until needed, as the roadmap's "Left until needed" list
records.

BCRA and NZSS own no `thTrans.mp` default: they only matter as `symbol-set`
overrides.

[^nzss-alias]: `thLine.mp` defines `l_ceilingmeander_NZSS` and
    `l_ceilingstep_NZSS` as `let` aliases of the UIS macros, so Mapiah's
    NZSS line map resolves them to the UIS decorators.
[^aut-station]: `uAUT.mp` aliases `p_station_painted_AUT` and
    `p_station_fixed_AUT` to `p_station_fixed_ASF`, so Mapiah's AUT point map
    resolves them to the ASF set's `MPTherionPointSymbol.stationFixedASF`.
[^station-name]: `THPointType.stationName` has no text-bearing option in
    Mapiah's data model, so `MPLabelTextAux.resolve` doesn't handle it and it
    keeps its placeholder.
[^aut-wall-clay]: `uAUT.mp` defines `l_wall_clay_AUT` as `l_wall_sand_AUT`, so
    Mapiah draws it with the AUT sand decorator.
[^skbb-unported]: `thTrans.mp`'s default is SKBB, but the SKBB line map
    doesn't port `l_border_visible_SKBB` or `l_section_SKBB`: they are left
    until needed.
[^skbb-bedrock]: `a_bedrock_SKBB` is a bare fill with no pattern, so the SKBB
    area map deliberately leaves it to the plain area fill.
[^mapiah-only-areas]: Mapiah has `pillars` and `pillars-with-curtains` area
    types that Therion's `thtt_area_types` lacks. Therion's `dimensions` area
    type, on the other hand, has no `THAreaType` member, so Mapiah parses it
    as unknown.
