<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Apply the new help page rules to all the help pages

**Date:** 2026-12-23
**Status:** in progress. Approved by the user on 2026-12-23; phase 1 written.

Branch `docs_help_pages_readability`, with its own worktree.

## Scope
- The 10 pages in `assets/help/en/` and their 10 Portuguese versions, about 24,400 and 26,400 words.
- French pages stay untouched: they are Tristan Carel's. Each phase lists the French pages it makes outdated.
- Text only: no change to the app. App problems found on the way are reported, not fixed here.

## What is wrong today (English pages)
- 57 paragraphs or list items have over 80 words: 24 in `mapiah_home_help`, 26 in `th2_file_edit_page_help`, 7 in `mp_settings_page_help`. The longest has 466.
- _Project workflow_ holds about 20 subjects under one heading, and its page has no index.
- Only the drawing editor page has numbered steps; the other pages explain procedures in prose.
- Small errors: _Passage outlines_ is missing from the drawing editor's index, and the link from the Run Therion page to the main page has no `.md` or anchor, so it probably doesn't work.

## Before phase 1
- Done: the `AGENTS.md` edit is the branch's first commit, with two small grammar fixes.
- The same edit is still uncommitted in the main checkout and will block the final merge. It has to be discarded there first, by the user or with the user's agreement.

## Phases (one commit each, English and Portuguese together)
1. **Glossary and plan**: create `docs/english_glossary.md` and add this plan to `docs/plans/`.
   - Same layout as the other two: writing rules, then the terms of surveying and Therion, then those of Mapiah.
   - Columns: the term to use, what it means, and the words not to use for it.
   - You decide the doubtful terms, such as canvas or drawing area, "ID" or "id", end point, endpoint or extremity, "configuration file" or "THConfig".
   - `AGENTS.md` gets a line saying that English help pages and texts follow it. The Portuguese and French glossaries are checked against its terms; French differences are only reported.
   - App texts (`intl_en.arb`) that break it are listed below, not changed here.
2. **Pilot**: _Equate stations…_ and _Autocomplete_, the two longest texts. You approve the style before the rest.
3. **Main page**: a heading per subject (opening, recent, new project, adding, including, removing, equate, coordinate systems, fix, join), and an index.
4. **Drawing editor, first half**: from _Top bar_ to _Text mode_.
5. **Drawing editor, second half**: from _Edit window_ to _Zoom and panning_, and the index.
6. **Settings and Run Therion**: what each setting does first, details after.
7. **Short pages**: both shortcut pages, telemetry, consent, no Therion, Flathub. Mostly a wording check.
8. **Final review**: same terms on every page and as in the app, links, English/Portuguese structure, changelog entry, list of outdated French pages.

## How each section is rewritten
- Overview in one or two sentences, then numbered steps, then details and exceptions for experts.
- First list the section's facts, then check each one is in the new text. Doubtful or missing facts are checked in the code, never guessed.
- Button and menu names are copied from the `.arb` files; both languages follow their glossaries.
- Existing headings keep their names, so links and tests keep working. 80 words is a warning sign, not a limit.

## Checks
- A new test for English and Portuguese: every internal link and index entry has its heading, and both languages have the same heading levels.
- `flutter analyze` and `scripts/test_fast.sh` in each phase. You read the pages in the app with `scripts/task_run.sh docs_help_pages_readability`.

## App texts that break the English glossary
Found in phase 1. Changing them is a separate decision.
- `mapiahTherionRunTHConfigFileLabel`: "THConfig file", for "Configuration file".
- `mpOverlayWindowPutBack`: "Put back in the drawing area", for "canvas".
- `mpSettingsSettingProjectTreeSidebarWidth`: "Project tree sidebar width", for "Project tree width".
- `mpSketchFilenameLabel`: "Filename", for "File name".
- `projectTreeIncludeScrapClashMessage` and `projectTreeIncludeScrapClashTitle`: "ids", for "IDs".
- `th2FileEditPageHelpDialogTitle` and `th2FileEditPageSaveAsDialogTitle`: "TH2 file", for "`.th2` file".

## Terms missing from the translation glossaries
- Portuguese: extremity (the app uses _extremidade_), configuration file (_arquivo de configuração_) and ID. The help pages use both _canvas_ and _área de desenho_, and both _ID_ and _id_. The terms are added in phase 2, if the user agrees.
- French: configuration file and ID have no row. _End point_ and _extremity_ are close: _point d'extrémité_ and _extrémité_. Only reported to its translator.
