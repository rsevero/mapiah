<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Apply the new help page rules to all the help pages

**Date:** 2026-12-23
**Status:** done. Approved by the user on 2026-12-23; all 10 phases done.

Branch `docs_help_pages_readability`, with its own worktree.

## Scope
- The 10 pages in `assets/help/en/` and their 10 Portuguese versions, about 24,400 and 26,400 words.
- French pages stay untouched: they are Tristan Carel's. Each phase lists the French pages it makes outdated.
- Text only, except phases 8 and 9, added by the user on 2026-12-24. Other app problems found on the way are reported, not fixed here.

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
2. **Pilot**: _Equate stations…_ and _Autocomplete_, the two longest texts. You approve the style before the rest. Done, approved by the user on 2026-12-24.
3. **Main page**: a heading per subject (opening, recent, new project, adding, including, removing, equate, coordinate systems, fix, join), and an index. Done.
4. **Drawing editor, first half**: from _Top bar_ to _Text mode_. The Portuguese sections of the whole page were put in the English order. Done.
5. **Drawing editor, second half**: from _Edit window_ to _Zoom and panning_, and the index. Done.
6. **Settings and Run Therion**: what each setting does first, details after. Done.
7. **Short pages**: both shortcut pages, telemetry, consent, no Therion, Flathub. The drawing editor's shortcuts are now in groups, each in alphabetical order, instead of one table of about 100 rows. Done.
8. **Show the main page's help in the app**: _Help_ and F1 open it when no file is open, and the drawing editor's page otherwise. It changes the app, with its own tests, help texts and changelog entry. _Keyboard Shortcuts_ (Ctrl+K) does the same with `keyboard_shortcuts_main` and `keyboard_shortcuts_edit`, and Command+K works everywhere on macOS, not only on the canvas. Done.
9. **Decimal comma in the number fields**: every field for a number with decimals accepts a comma or a point, as in `0,5` and `0.5`, in every language: the settings, _Fix station_, the element options and the azimuth picker. Files are still written with a point, as Therion needs. With its own tests and changelog entry. The Portuguese settings page then loses its warning about the comma, in _Velocidade do arrasto com dois dedos_. A formatter, `MPDecimalSeparatorFormatter`, changes the comma to a point as it is typed or pasted, so the fields' text never has one. Done.
10. **Final review**: same terms on every page and as in the app, links, English/Portuguese structure, changelog entry, list of outdated French pages. The entries of the changelog moved from 1.7.0, released on 2026-12-24 without this work, to 1.8.0. Done.

## How each section is rewritten
- Overview in one or two sentences, then numbered steps, then details and exceptions for experts.
- First list the section's facts, then check each one is in the new text. Doubtful or missing facts are checked in the code, never guessed.
- Button and menu names are copied from the `.arb` files; both languages follow their glossaries.
- Existing headings keep their names, so links and tests keep working. 80 words is a warning sign, not a limit.

## Checks
- A new test for English and Portuguese: every internal link and index entry has its heading, and both languages have the same heading levels.
- `flutter analyze` and `scripts/test_fast.sh` in each phase. You read the pages in the app with `scripts/task_run.sh docs_help_pages_readability`.

## App problems found
- Fixed in phase 8: nothing in the app opens the main page's help (`mapiah_home_help`) or its shortcuts (`keyboard_shortcuts_main`): the _Help_ button and F1 always show the drawing editor's page, since the start page and the editor were unified. Both pages are only in the PDF guide.
- Fixed in phase 8: outside the canvas, _Keyboard Shortcuts_ opens with Ctrl+K but not with Command+K (`MPWorkspaceWindowWidget`), although the pages say that both keys are interchangeable. Found in phase 7.
- Fixed in phase 8: with a drawing open, Ctrl+K opened the shortcuts twice, one over the other, since the canvas and the window both responded to it.

## App texts that break the English glossary
Found in phase 1. Changed on 2026-12-24, in English and Portuguese, with others of the same kind, in the branch `fix_english_glossary_texts`. The 91 labels with capitals in every word, such as _Zoom Options_, became sentence case on the same day, in the branch `fix_english_sentence_case`.
- `mapiahTherionRunTHConfigFileLabel`: "THConfig file", for "Configuration file".
- `mpSettingsSettingProjectTreeSidebarWidth`: "Project tree sidebar width", for "Project tree width".
- `mpSketchFilenameLabel`: "Filename", for "File name".
- `projectTreeIncludeScrapClashMessage` and `projectTreeIncludeScrapClashTitle`: "ids", for "IDs".
- `th2FileEditPageHelpDialogTitle` and `th2FileEditPageSaveAsDialogTitle`: "TH2 file", for "`.th2` file".

## Terms missing from the translation glossaries
- Portuguese: extremity, configuration file and ID were added in phase 2. By the user's decision, _canvas_ is now _área de desenho_, changed in all the Portuguese texts in the same phase. The pages now use only _ID_.

## Outdated French pages
For their translator, Tristan Carel. All 10 pages are outdated: they keep the old structure and texts. The interface also lacks `mapiahHomeHelpDialogTitle` in French.

These pages also have mistakes corrected in English and Portuguese:
- `keyboard_shortcuts_main`: Ctrl+N and Ctrl+Maj+N don't create a file; there is no such shortcut.
- `mapiah_home_help`: Ctrl+O opens `.th` and `.th2` files too, not only projects.
- `th2_file_edit_page_help`: the selection window selects only what is entirely inside it, and the tolerance of the simplification starts at 1 screen pixel, not 1.5.
- `mp_settings_page_help`: the circle of a line point is 4 times as wide as the line, not 1.5.
- `run_therion_help`: the link to the main page's help doesn't work, and `Therion_RunParameters` is an internal name.
- `mapiah_home_help` and `th2_file_edit_page_help`: Help (F1) and Ctrl+K now show different pages with and without a file open.

## Terms missing from the French glossary
- French: configuration file and ID have no row. _End point_ and _extremity_ are close: _point d'extrémité_ and _extrémité_. Only reported to its translator.
