<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Therion Symbol Type Coverage

**Created:** 2026-07-28
**Updated:** 2026-12-05 (SBE points), generated from the code: each Mapiah cell is what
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
- **TherionDefault, TherionUIS, TherionSKBB, TherionAUT**: what Mapiah draws
  under each visualization method that can be chosen in the settings. A set
  name says whose symbol, decorator or pattern is drawn; `label` is the
  Phase 2.5 label renderer; `base stroke` is Mapiah's shared base line with
  no decorator, matching a plain Therion stroke; `—` is the ordinary Mapiah
  placeholder. TherionDefault follows `thTrans.mp`; the other three try their
  own set first, then `thTrans.mp`'s default, then UIS.
- **Showcases**: the `auxiliary/therion_showcase/therion_<set>_showcase.th2`
  files that use the type.

The TherionSBE, TherionBCRA, TherionNSS, TherionNZSS and TherionASF methods
are hidden in the settings. SBE is registered for its points only; the other
four sets aren't registered yet, so they would draw exactly what
TherionDefault draws. TherionSBE draws the same as TherionDefault in any case,
since SBE is `thTrans.mp`'s default for every type it defines.

## Point types

| Therion type | Sets defining it | `thTrans.mp` default | TherionDefault | TherionUIS | TherionSKBB | TherionAUT | Showcases |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `air-draught` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `air-draught:summer` | UIS | UIS | UIS | UIS | UIS | AUT | default, uis |
| `air-draught:winter` | UIS | UIS | UIS | UIS | UIS | AUT | default, uis |
| `altar` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `altitude` | built-in label system | — | label | label | label | label | default, uis |
| `anastomosis` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `anchor` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `aragonite` | NSS | NSS | — | — | — | — | nss |
| `archeo-excavation` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `archeo-material` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `audio` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `bat` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `bedrock` | ASF | ASF | — | — | — | — | asf |
| `blocks` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `bones` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `borehole` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `breakdown-choke` | NSS, AUT | NSS | — | — | — | AUT | aut, nss |
| `bridge` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `camp` | UIS, SKBB | SKBB | SKBB | UIS | SKBB | SKBB | default, skbb, uis |
| `cave-pearl` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `clay` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `clay-choke` | AUT | AUT | AUT | AUT | AUT | AUT | aut |
| `clay-tree` | AUT | AUT | AUT | AUT | AUT | AUT | aut |
| `continuation` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `crystal` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `curtain` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `curtains` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `danger` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `date` | built-in label system | — | label | label | label | label | default, uis |
| `debris` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `dig` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `dimensions` | built-in label system | — | label | label | label | label | default, uis |
| `disc-pillar` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `disc-pillars` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `disc-stalactite` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `disc-stalactites` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `disc-stalagmite` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `disc-stalagmites` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `disk` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `electric-light` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `entrance` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `ex-voto` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `extra` | none (C++-handled) | — | — | — | — | — | — |
| `fixed-ladder` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `flowstone` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `flowstone-choke` | NSS | NSS | — | — | — | — | nss |
| `flute` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `gate` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `gradient` | UIS, BCRA, NSS, SKBB, AUT | SKBB | SKBB | UIS | SKBB | AUT | aut, bcra, default, nss, skbb, uis |
| `guano` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `gypsum` | NSS | NSS | — | — | — | — | nss |
| `gypsum-flower` | NSS | NSS | — | — | — | — | nss |
| `handrail` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `height` | built-in label system | — | label | label | label | label | default, uis |
| `helictite` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `helictites` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `human-bones` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `ice` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `ice-pillar` | AUT | AUT | AUT | AUT | AUT | AUT | aut |
| `ice-stalactite` | AUT | AUT | AUT | AUT | AUT | AUT | aut |
| `ice-stalagmite` | AUT | AUT | AUT | AUT | AUT | AUT | aut |
| `karren` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `label` | built-in label system | — | label | label | label | label | default, uis |
| `low-end` | UIS, NSS | UIS | UIS | UIS | UIS | UIS | default, nss, uis |
| `map-connection` | none (C++-handled) | — | — | — | — | — | — |
| `masonry` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `moonmilk` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `mud` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `mudcrack` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `name-plate` | SBE | SBE | SBE | SBE | SBE | SBE | — |
| `narrow-end` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `no-equipment` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `no-wheelchair` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `paleo-material` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `passage-height` | built-in label system | — | label | label | label | label | default, uis |
| `pebbles` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `pendant` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `photo` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `pillar` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `pillar-with-curtains` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `pillars` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `pillars-with-curtains` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `popcorn` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `raft` | NSS | NSS | — | — | — | — | nss |
| `raft-cone` | NSS | NSS | — | — | — | — | nss |
| `remark` | built-in label system | — | label | label | label | label | default, uis |
| `rimstone-dam` | ASF | ASF | — | — | — | — | asf |
| `rimstone-pool` | ASF | ASF | — | — | — | — | asf |
| `root` | ASF | ASF | — | — | — | — | asf |
| `rope` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `rope-ladder` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `sand` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `scallop` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `section` | none | — | — | — | — | — | — |
| `seed-germination` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `sink` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `snow` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `soda-straw` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `spring` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `stalactite` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `stalactite-stalagmite` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `stalactites` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `stalactites-stalagmites` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `stalagmite` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `stalagmites` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `station` | ASF, SKBB, AUT | SKBB | SKBB | SKBB | SKBB | SKBB | asf, aut, skbb |
| `station-name` | built-in label system[^station-name] | — | — | — | — | — | — |
| `station:fixed` | AUT, ASF | ASF[^asf-station] | — | — | — | AUT[^aut-station] | asf, aut |
| `station:natural` | ASF | ASF[^asf-station] | — | — | — | — | asf |
| `station:painted` | AUT, SKBB | SKBB | SKBB | SKBB | SKBB | AUT[^aut-station] | aut, skbb |
| `station:temporary` | AUT, SKBB, ASF | ASF[^asf-station] | — | — | SKBB | AUT | asf, aut, skbb |
| `steps` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `traverse` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `tree-trunk` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `u` | universal/custom (`p_u`) | — | — | — | — | — | — |
| `vegetable-debris` | ASF | ASF | — | — | — | — | asf |
| `via-ferrata` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `volcano` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `walkway` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `wall-calcite` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `water` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `water-drip` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |
| `water-flow` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `water-flow:intermittent` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `water-flow:paleo` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `water-flow:permanent` | UIS | UIS | UIS | UIS | UIS | UIS | — |
| `wheelchair` | SBE | SBE | SBE | SBE | SBE | SBE | sbe |

## Line types

| Therion type | Sets defining it | `thTrans.mp` default | TherionDefault | TherionUIS | TherionSKBB | TherionAUT | Showcases |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `abyss-entrance` | SBE | SBE | — | — | — | — | sbe |
| `arrow` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `border` | SKBB | — | — | — | — | — | asf, aut, default, sbe, skbb, uis |
| `border:invisible` | none | — | — | — | — | — | — |
| `border:presumed` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `border:temporary` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `border:visible` | SKBB | SKBB[^skbb-unported] | — | — | — | — | skbb |
| `ceiling-meander` | SKBB, UIS, NZSS, AUT | SKBB | SKBB | UIS | SKBB | UIS | aut, default, nzss, skbb, uis |
| `ceiling-step` | SKBB, UIS, NZSS, AUT | SKBB | SKBB | UIS | SKBB | UIS | aut, default, nzss, skbb, uis |
| `chimney` | SKBB, UIS, NZSS | UIS | UIS | UIS | SKBB | UIS | default, nzss, skbb, uis |
| `contour` | UIS, SKBB, AUT | SKBB | UIS | UIS | UIS | UIS | aut, default, skbb, uis |
| `dripline` | SBE | SBE | — | — | — | — | sbe |
| `fault` | SBE | SBE | — | — | — | — | sbe |
| `fixed-ladder` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `floor-meander` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `floor-step` | UIS, AUT | UIS | UIS | UIS | UIS | UIS | aut, default, uis |
| `flowstone` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `gradient` | UIS, BCRA | UIS | UIS | UIS | UIS | UIS | bcra, default, uis |
| `handrail` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `joint` | SBE | SBE | — | — | — | — | sbe |
| `label` | built-in label system | — | — | — | — | — | — |
| `low-ceiling` | SBE | SBE | — | — | — | — | sbe |
| `map-connection` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `moonmilk` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `overhang` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `pit` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `pit-chimney` | SBE | SBE | — | — | — | — | sbe |
| `pitch` | UIS (alias of `pit`) | UIS | UIS | UIS | UIS | UIS | default, uis |
| `rimstone-dam` | SBE | SBE | — | — | — | — | sbe |
| `rimstone-pool` | SBE | SBE | — | — | — | — | sbe |
| `rock-border` | UIS | UIS | base stroke | base stroke | base stroke | base stroke | default, uis |
| `rock-edge` | UIS | UIS | UIS | UIS | UIS | UIS | default, uis |
| `rope` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `rope-ladder` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `section` | SKBB | SKBB[^skbb-unported] | — | — | — | — | skbb |
| `slope` | SKBB, BCRA | SKBB | SKBB | SKBB | SKBB | SKBB | bcra, skbb |
| `steps` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `survey` | SKBB, UIS, AUT | SKBB | SKBB | UIS | SKBB | AUT | aut, default, skbb, uis |
| `survey:cave` | UIS, AUT, SKBB | SKBB | SKBB | UIS | SKBB | AUT | aut, skbb |
| `survey:surface` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `u` | universal/custom (`l_u`) | — | — | — | — | — | — |
| `via-ferrata` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `walkway` | SBE | SBE | — | — | — | — | sbe |
| `wall` | UIS, SKBB, NZSS, AUT | — | base stroke | base stroke | base stroke | base stroke | asf, aut, bcra, default, nss, nzss, sbe, skbb, sm, uis |
| `wall:bedrock` | UIS | UIS | base stroke | base stroke | base stroke | base stroke | default, uis |
| `wall:blocks` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `wall:clay` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT[^aut-wall-clay] | aut, skbb |
| `wall:debris` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `wall:flowstone` | AUT | AUT | AUT | AUT | AUT | AUT | aut |
| `wall:ice` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `wall:invisible` | universal (`l_invisible`) | — | — | — | — | — | — |
| `wall:moonmilk` | AUT | AUT | AUT | AUT | AUT | AUT | aut |
| `wall:overlying` | AUT | AUT | AUT | AUT | AUT | AUT | aut |
| `wall:pebbles` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `wall:pit` | AUT | AUT | AUT | AUT | AUT | AUT | aut |
| `wall:presumed` | UIS, NZSS | UIS | base stroke | base stroke | base stroke | base stroke | default, nzss, uis |
| `wall:sand` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `wall:underlying` | UIS, AUT | UIS | base stroke | base stroke | base stroke | AUT | aut, default, uis |
| `wall:unsurveyed` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `water-flow` | UIS, SKBB | UIS | UIS | UIS | UIS | UIS | default, skbb, uis |
| `water-flow:conjectural` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `water-flow:intermittent` | SKBB | SKBB | SKBB | SKBB | SKBB | SKBB | skbb |
| `water-flow:permanent` | UIS | UIS | UIS | UIS | UIS | UIS | — |

## Area types

| Therion type | Sets defining it | `thTrans.mp` default | TherionDefault | TherionUIS | TherionSKBB | TherionAUT | Showcases |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `bedrock` | SKBB | SKBB[^skbb-bedrock] | — | — | — | — | skbb |
| `blocks` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `clay` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `debris` | UIS, SKBB, AUT | SKBB | SKBB | UIS | SKBB | AUT | aut, default, skbb, uis |
| `flowstone` | ASF, AUT | ASF | UIS | UIS | UIS | AUT | asf, aut, default, uis |
| `ice` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `moonmilk` | SKBB | SKBB | UIS | UIS | UIS | UIS | default, skbb, uis |
| `mudcrack` | SBE | SBE | — | — | — | — | sbe |
| `pebbles` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `pillar` | SBE | SBE | — | — | — | — | sbe |
| `pillar-with-curtains` | SBE | SBE | — | — | — | — | sbe |
| `pillars`[^mapiah-only-areas] | none | — | — | — | — | — | — |
| `pillars-with-curtains`[^mapiah-only-areas] | none | — | — | — | — | — | — |
| `sand` | UIS, AUT | UIS | UIS | UIS | UIS | AUT | aut, default, uis |
| `snow` | SKBB, AUT | SKBB | SKBB | SKBB | SKBB | AUT | aut, skbb |
| `stalactite` | SBE | SBE | — | — | — | — | sbe |
| `stalactite-stalagmite` | SBE | SBE | — | — | — | — | sbe |
| `stalagmite` | SBE | SBE | — | — | — | — | sbe |
| `sump` | UIS, SKBB, AUT | UIS | UIS | UIS | SKBB | AUT | aut, default, skbb, uis |
| `u` | universal/custom (`a_u`) | — | — | — | — | — | — |
| `water` | UIS, SKBB, AUT | UIS | UIS | UIS | SKBB | AUT | aut, default, skbb, uis |

## Still drawn as placeholders under TherionDefault

Types whose `thTrans.mp` default set has not been ported, so TherionDefault
(and every other method, unless noted in the table) shows the Mapiah
placeholder where Therion draws a symbol:

| Default set | Points | Lines | Areas |
| --- | --- | --- | --- |
| SBE | — | 9: `abyss-entrance`, `dripline`, `fault`, `joint`, `low-ceiling`, `pit-chimney`, `rimstone-dam`, `rimstone-pool`, `walkway` | 6: `mudcrack`, `pillar`, `pillar-with-curtains`, `stalactite`, `stalactite-stalagmite`, `stalagmite` |
| NSS | 7: `aragonite`, `breakdown-choke`, `flowstone-choke`, `gypsum`, `gypsum-flower`, `raft`, `raft-cone` | — | — |
| ASF | 8: `bedrock`, `rimstone-dam`, `rimstone-pool`, `root`, `vegetable-debris`, `station:fixed`, `station:natural`, `station:temporary` | — | — |
| SKBB | — | 2: `border:visible`, `section` | — |

BCRA and NZSS own no `thTrans.mp` default: they only matter as `symbol-set`
overrides.

[^aut-station]: `uAUT.mp` aliases `p_station_painted_AUT` and
    `p_station_fixed_AUT` to `p_station_fixed_ASF`, which Mapiah ports as
    `MPTherionPointSymbol.stationFixedASF` inside the AUT set.
[^asf-station]: The `p_station_fixed_ASF` drawing exists in Mapiah (see the
    previous note), but ASF has no registry entry, so the `thTrans.mp` default
    step can't reach it and these subtypes fall to the placeholder under
    TherionDefault and TherionUIS. Registering ASF, even with only its station
    symbols, would fix `station:fixed`.
[^station-name]: `THPointType.stationName` has no text-bearing option in
    Mapiah's data model, so `MPLabelTextAux.resolve` doesn't handle it and it
    keeps its placeholder.
[^aut-wall-clay]: `uAUT.mp` defines `l_wall_clay_AUT` as `l_wall_sand_AUT`, so
    Mapiah draws it with the AUT sand decorator.
[^skbb-unported]: `thTrans.mp`'s default is SKBB, but the SKBB line map
    doesn't port `l_border_visible_SKBB` or `l_section_SKBB` yet.
[^skbb-bedrock]: `a_bedrock_SKBB` is a bare fill with no pattern, so the SKBB
    area map deliberately leaves it to the plain area fill.
[^mapiah-only-areas]: Mapiah has `pillars` and `pillars-with-curtains` area
    types that Therion's `thtt_area_types` lacks. Therion's `dimensions` area
    type, on the other hand, has no `THAreaType` member, so Mapiah parses it
    as unknown.
