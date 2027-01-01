<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# AGENTS.md

Project overview, commands, and architecture. See `coding-guidelines.md` for detailed coding rules.

## Project Overview

Mapiah: Flutter GUI for [Therion](https://therion.speleo.sk/) cave mapping. Reads/writes `.th2` files, provides interactive canvas editor for survey elements (points/lines/areas).

**Tech stack**: Flutter (Linux/macOS/Windows), MobX for state, PetitParser for grammar parsing.

## Commands

```bash
flutter run -d linux              # Run app
scripts/test_fast.sh               # All tests, fast (see Fast Test Runs)
flutter test                       # All tests, one process per test file
flutter test test/t1200_...        # Single test
flutter build linux                # Build for Linux
flutter analyze                    # Static analysis
# Main checkout: do not run build_runner; the watch instance regenerates MobX.
# In a worktree: dart run build_runner build --delete-conflicting-outputs (see Parallel Work)
flutter gen-l10n                   # Generate localizations after .arb edits
```

**Run in background**: whenever a process can be started in the background (e.g. the `run_in_background` option of the Bash tool), start it that way instead of in the foreground. This includes `flutter test`, `scripts/test_fast.sh`, `flutter build`, `flutter analyze`, `flutter run`, `task_finish.sh` and any other command or task where running in the background is offered.

### Fast Test Runs

`scripts/test_fast.sh [shards] [flutter test args...]` runs all the tests in about half the time of `flutter test`. Use it, not `flutter test`, to run the whole suite locally; `task_finish.sh` uses it too. The GitHub workflows that only run the tests, `windows-tests.yml` and `macos-tests.yml`, use it too, with the durations of their earlier runs kept in GitHub's cache, and so do Codemagic's _Test MacOS_, _Test MacOS app_, _Build MacOS test_ and _Build MacOS_, which builds the release, with Codemagic's cache. GitHub's release and build workflows that run the tests, `macos.yml`, `build-macos.yml`, `windows.yml`, `build-windows.yml` and `build-linux.yml`, use it as well, since their tests took too long. No workflow runs the plain `flutter test` any more, except the `build-*.yml` ones for old commits. It runs each test file in a process of its own and so also catches a test that passes only because of state an earlier file of its shard left behind: run it by hand to look for such tests.
* It combines the `test/*_test.dart` files into shards (`test/all_tests_shard_<n>.dart`, generated on each run, not committed), each compiled and run once, all at the same time: one shard per processor by default, under `nice`.
* It records how long each test file took in `.git/test_fast_durations.json`, shared by the main checkout and every worktree (only on a run that passed, with no extra `flutter test` args), and spreads the files so the shards take about the same time; a test file without a duration yet counts as an average one.
* `TEST_FAST_REPORT=<path>` writes the JSON report of the run to `<path>`, relative to the checkout's root, instead of `.dart_tool/test_fast/last_run.json`, as the workflows do for their test report.
* `MAPIAH_TEST_PLATFORM=windows` (or `macos`) runs the tests as that platform instead of as Linux, their default on every computer, as the workflows of each system do: `windows-tests.yml`, `windows.yml` and `build-windows.yml` for Windows, and `macos-tests.yml`, `macos.yml`, `build-macos.yml` and the ones of Codemagic for macOS. It also works with `flutter test`. All the tests pass as the three platforms.
* The test files of a shard share one process, so before each file its shard resets the state a fresh process starts with: settings, the project and its operations, tabs (`MPGeneralController.reset()`), the unincluded files scan, the loaded assets, and the test surface and view (in a `(reset the test surface)` test of its own). `scripts/test_fast_shards.dart` writes this reset.
* A test that passes on its own or with `flutter test` but fails with `scripts/test_fast.sh` depends on state an earlier file left behind: an earlier test changes shared state it doesn't reset, such as a controller, a static or the test binding. Reset that state in the reset of `scripts/test_fast_shards.dart` (or in the test that changes it), rather than run the suite with `flutter test` instead.

### After a Failure in the Full Tests

When some tests fail in a run of all the tests, what to run after the fix depends on what the fix can affect:
* **Only the failed tests**, such as an updated golden image, an expected value or text, or other code inside those test files: run only the affected tests, with `flutter test <test files>`. Don't run all the tests again. The affected tests are the failed ones and any other that uses what was changed, such as the same golden image.
* **Anything else**, such as code in `lib/`, assets, or helpers, fixtures or `scripts/test_fast_shards.dart` that other tests use: run all the tests again.
* A test that failed only with `scripts/test_fast.sh` and passes on its own also needs all the tests again: running it alone doesn't show that it is fixed.
* Change a golden image or an expected value only when the new result is the intended one, never just to make the test pass.
* `scripts/task_finish.sh` follows this rule by itself, also with `check`: commit the fix and run it again. It runs all the tests whenever it can't tell that only the failed ones are affected.

### Timing Tests

A timing test is any run whose purpose is to measure how long something takes: benchmarks, before and after comparisons, profiling. Other processes change its results, so run it only on a computer that is free enough, and only after the user says it is:

1. Finish your own builds and other background work first, including the build of what will be measured.
2. Check the current CPU load. On Linux, `vmstat 5 2` shows it in its last line: `id` is the percentage of idle CPU, and `r` the number of processes running or waiting for a processor. `top -b -d 5 -n 2 | grep -A 8 '^ *PID' | tail -8` shows the processes that use the most CPU (the first sample of `top` shows 0% for all of them, so it takes two).
3. Ask the user if the computer is ready for the timing tests. Tell them the current load, the processes that use the most CPU, if any, and about how long the tests will take. Ask even when the load is low, since the user may be about to use the computer or know of other agents about to start something.
4. Start only after the user confirms. If the load is high, recommend waiting.

* One confirmation covers one round of timing tests. Check the load again before a later round, and ask again.
* Check the load again right after the tests. If it went up because of other processes, say so and don't present the timings as reliable.
* Alternate the versions being compared, repeat each one several times, and report the median and the spread.
* This is not for the usual test runs, such as `scripts/test_fast.sh`, which don't need to ask.

## Architecture Summary

### State Management: MobX

Controllers in lib/src/controllers/ use @observable/@action. In the main checkout, the build_runner watch regenerates `.g.dart` files after modifications; do not run `build_runner` there. The watch doesn't see worktrees: see Parallel Work.

### Key Controllers

* TH2FileEditController — Main editing orchestration
* MPUndoRedoController — Undo/redo queue
* MPSettingsController — Persistent settings
* MPGeneralController — App-wide state (open files)
* MPVisualController — Zoom, pan, viewport

### Interaction Flow (3 method types)

1. prepare*() — Creates+executes MPCommand (data changes)
2. apply*() (@action) — Called by commands, modifies THFile
3. perform*() (@action) — UI state changes only (no command)

### Command Pattern (Undo/Redo)

lib/src/commands/ — Each data-altering action extends MPCommand:
* _actualExecute() — Performs action
* _createUndo() — Inverse command

MPMultipleElementsCommand wraps multiple commands into one undoable unit.

### Data Model (lib/src/elements/)

* THFile — Root container, holds elements by MPID (internal integer ID)
* THScrap — Sketch container
* THPoint / THLine / THArea — Editable elements
* THLineSegment, THBezierCurveLineSegment, THStraightLineSegment — Line variants
* Two ID systems: MPID (runtime) + thID (Therion string ID from file)
* Mixins: THIsParentMixin (children), THHasOptionsMixin (attributes)

### File Parsing (lib/src/mp_file_read_write/)

* th_grammar.dart / th_file_parser.dart — PetitParser for .th2
* xvi_file_parser.dart — Single-pass parser for .xvi files (no grammar)
* th_file_writer.dart — Preserves original formatting, only changed lines modified

### State Machine (lib/src/state_machine/mp_th2_file_edit_state_machine/)

Editing modes:
* MPTh2FileEditStateSelectEmptySelection — Default, no selection
* MPTh2FileEditStateSelectNonEmptySelection — Elements selected
* MPTh2FileEditStateAddPoint/Line/Area — Adding new elements
* MPTh2FileEditStateEditSingleLine — Editing individual line nodes
* MPTh2FileEditStateMovingElements — Dragging selected elements

### Pages (lib/src/pages/)

* th2_file_tabs_page.dart — Root project workspace with tabbed canvas/text editors
* mp_settings_page.dart — Settings

### Dialgos

* Bottom buttons that should always stay visible, even when the content scrolls, use MPDialogBottomWidget for consistent styling.

### Localization

.arb editable files in lib/l10n/ and generated files in lib/src/generated/i18n/ → Run flutter gen-l10n → Access via mpLocator.appLocalizations

New `.arb` entries can go anywhere in the file: the pre-commit hook sorts `intl_en.arb`, `intl_fr.arb` and `intl_pt.arb` by key (`scripts/sort_arb_files.dart`) and regenerates the localizations whenever an `.arb` file is staged, so don't spend effort placing them in alphabetical order.

English and Portuguese always have every message. Any other language, such as French (`intl_fr.arb`), may lag behind them: a message missing in it is shown in English, and its tests (`t4129` for French) only check the messages that exist.

**English glossary**: the English texts, `intl_en.arb` and the English help pages, follow `docs/english_glossary.md`: its rules, and its term for each concept. A new or changed term, or an exception, is written there first, in the same change.

**Translation glossaries**: every language Mapiah is translated into has a glossary in `docs/`, `docs/<language>_translation_glossary.md`, like `docs/french_translation_glossary.md` and `docs/portuguese_translation_glossary.md`. A new language gets its glossary together with its first translations.
* Each translation is the responsibility of its translator, listed with the language and its glossary in the _Translations_ section of `README.md`. A new language gets its row there together with its glossary. Changes to a language's terms or glossary are the translator's decision: propose them, don't impose them.
* The glossary is authoritative: the language's `.arb` file and help pages use the glossary's term for each concept, and follow its rules.
* A new term, a changed term and every exception to the glossary (a text that deliberately uses another term, or breaks one of its rules) are written in the glossary first, clearly stated, in the same change. A changed term is then changed everywhere at once.

### Translated READMEs

`README.md` is the complete, authoritative one. A translated README, `README.<language>.md` at the repository's root, like `README.pt.md`, is a short landing page that links to the user guide and installation instructions in its language.
* It is the responsibility of its language's translator and follows the language's glossary, as the help pages do. Change only those of the languages the user you work for is responsible for, and tell the user which others are now outdated. A language can go without one.
* Leave out what changes often: version announcements, installation commands, the translators table and the contributing steps. Installation details go only in `auxiliary/install_instructions/`, not in any README.
* Every README has the same line of languages under its title, each with its own name and only the ones that exist, with the page's own language in bold and without a link. A new translated README is added to the line in all of them; this change is allowed in every language.

### Help Pages

The help pages (`assets/help/<language>/`) are for users, who should find what they need at a glance. When writing or changing one, make it easy to read:
* Optimise if possible, for skill levels from beginner to expert: perhaps by starting sections with a brief overview, followed by more detail.
* One subject per paragraph: put different subjects in separate paragraphs instead of one long one.
* Short, simple sentences, one idea in each. Split a sentence that chains several clauses, exceptions or parentheses.
* Identify any missing facts that a user needs.
* Use consistent terminology and phrasing throughout.
* Use a numbered list for instructions with more than one step: one action per step, in the order the user does them. Keep explanations and exceptions out of the steps; put them instead in a paragraph before or after the list.
* Simplify the instructions themselves: leave out steps and details the user doesn’t need.
* When adding to an existing paragraph would make it long or mix subjects, split or rewrite it instead of appending to it.
* Simplifying never drops or changes a fact the user needs.
* Keep the same structure in every language.
* Change only the help pages of the languages the user you work for is responsible for, as listed in the _Translations_ section of `README.md`, besides the English ones. Never change those of any other language, not even to follow a change made in English: its translator does that. Tell the user which pages of other languages are now outdated.

### Service Locator

MPLocator (global mpLocator) provides:
* Controllers (mpGeneralController, mpSettingsController)
* mpLog (logger)
* appLocalizations
* mpNavigatorKey

### Naming Conventions

* TH* — Therion data structures
* MP* — Mapiah infrastructure
* .g.dart — Generated, do not edit
* Test files: numeric prefix for ordering (e.g., t1200_commands_MPAddAreaCommand_test.dart)

### Prompt Abbreviations

* cc: Update the unreleased version's changelog file (see Changelog) + prepare commit on the task's branch, inside the task's worktree (see Parallel Work). Always asks for confirmation of commit message before actually commiting. The branch and worktree stay: further changes the user asks for afterwards go on the same branch, in the same worktree, until ccm.
* ccm: Like cc, then merges the branch into main, removes the worktree and deletes the branch (see Parallel Work, "Finishing"). Only ccm ends a task's branch and worktree.
* Commit messages should include Co-Authored-By/Signed-off-by (first Co-Authored-By: and then finish with Signed-off-by:) when appliable.
* When the work is for an issue, every commit message mentions it, with a `Refs #<issue>` line before the `Co-Authored-By:` one. This includes follow-up commits, such as fixes, tests and documentation, and merge commits.
* Name the AI agent in a single line, the `Co-Authored-By:` one: don't add another line that also names it, such as `Assisted_By:` or `Assisted-By:`, even when the agent's own instructions ask for one.
* hpcc: Update help pages (EN/PT) + keyboard shortcuts + cc above

### Parallel Work: Branches and Worktrees

Several agents may work on different issues at the same time. Each one works in its own branch **and** its own worktree, so no agent ever changes another agent's files, index or checked-out branch.

**The main checkout** (`/home/rodrigo/devel/mapiah`) belongs to the user:
* It always stays on `main`. Never run `git switch`/`git checkout <branch>` there.
* Never edit, stage, commit, stash, reset or clean files there. Uncommitted changes in it are the user's or another agent's work in progress.
* The only git command an agent runs there is the final `git merge` of "Finishing".
* Read-only tasks (questions, reviews, analysis) can run from it, without a worktree.
* Exception: when the user explicitly says to work directly in the main checkout (typically for a trivial change while no other agent is working), edit, stage and commit there on `main`, without a branch or worktree. The user decides this, since an agent can't reliably tell whether other agents are working. The permission covers only that task.

**Starting a task that changes files**, before editing anything:

First check whether this conversation already has an active branch and worktree: one created earlier in it and not yet finished by ccm. If so, keep working there, even after a cc, for every further change the user asks for; don't create another. Create a new branch and worktree only when there is none active.

To create one, run `scripts/task_start.sh <branch>` from the main checkout. It does steps 2 and 4 below, after checking the name and that the branch doesn't exist yet. The manual steps are:
1. Pick a branch name: `<type>_<issue>_<slug>` (type: `feat`, `fix`, `docs`, `refactor`, `test`), e.g. `fix_46_xtherion_image_format`. Without an issue: `<type>_<slug>`. Check it doesn't exist yet (`git branch --list <name>`).
2. Create the worktree from the current `main`: `git worktree add -b <branch> ../mapiah-worktrees/<branch> main`.
3. Work only inside that worktree: use its absolute path for every file edit and run every command there (`git -C <worktree> …`, or `cd` into it).
4. Run `flutter pub get` in it once.

**Inside a worktree:**
* The build_runner watch only covers the main checkout. After changing MobX-annotated code (`@observable`, `@action`, `@computed`, `@readonly`), run `dart run build_runner build --delete-conflicting-outputs` in the worktree, and commit the regenerated `.g.dart` files.
* `flutter gen-l10n`, `flutter analyze` and `flutter test` run in the worktree, on its code.
* The user tries a task's version with `scripts/task_run.sh <branch> [run|release|test|analyze] [flutter args...]` (no arguments lists the task worktrees). `release` builds the release version, starts it and returns when it closes; `flutter run --release` doesn't return by itself. When a task is ready for the user to check, give the exact command.
* Touch only your own branch and worktree. Never switch, reset, rebase, delete or force-update another agent's branch, and never remove another worktree. When `git worktree list` or `git branch` shows something you didn't create, leave it alone.

**Committing (cc):**
* Run `git status` in the worktree first. Stage the task's files by path. `git add -A` is fine only when `git status` shows nothing but the task's files.
* Ask authorization for staging and committing in the same step, after showing the complete commit message and the command to see the commit's changes (see "When commiting" at the end of this file).
* After the commit, the branch and worktree stay active: further changes the user asks for are made and committed there too, until ccm finishes them.

**Rebase or merge:**
* To bring `main`, or another branch, into a branch, prefer `git rebase`. Use `git merge` there only when a rebase would do harm, such as on a branch with the commits of a contributor's pull request, whose original commit ids must be kept.
* To bring a branch into `main`, what to use depends on who wrote its commits:
  * **Only the user's own commits**, including those an agent made for the user: whenever possible, rebase the branch on `main` and fast-forward `main` to it, without a merge commit: `git merge --ff-only` for a task's branch, `gh pr merge --rebase` for the user's own pull request. Use a merge commit only when the branch can't be rebased.
  * **Any commit of another contributor**, such as a pull request, or a task's branch with a pull request's commits and our fixes: always use a merge commit, to keep the contributor's original commits and their ids: `git merge --no-ff` for a task's branch, `gh pr merge --merge` for a pull request. Never rebase these branches.
  * Never squash into `main`.

**Finishing (ccm)**, after the commit:

Run `scripts/task_finish.sh <branch>`. It does steps 1 to 4 below and stops on any rebase conflict, leaving the rebase in progress: resolve it as in step 1, run `git rebase --continue` in the worktree and run the script again. It runs the tests with `scripts/test_fast.sh` (see Fast Test Runs). It skips `flutter analyze` and `flutter test` when they already passed on the branch's current commit: to run them after a rebase without merging, use `scripts/task_finish.sh <branch> check`, which records the pass, not `flutter analyze`/`flutter test` by hand. The manual steps are:
1. Bring the branch up to date: `git -C <worktree> rebase main`. When the branch can't be rebased (see "Rebase or merge"), run `git -C <worktree> merge main` before the script, which then has nothing to rebase and so runs no checks: when step 2 asks for them, run `scripts/task_finish.sh <branch> check` first. On a conflict:
   * `changelog/CHANGELOG-X.Y.Z.md` and `CHANGELOG.md`: keep both entries. When both sides created the same file, keep one heading and one of each section, with the entries of both. When `main` released the version the branch's entries are in, move them to the next version's file.
   * `TODO.md`: keep both sides' changes: the items either side added, and an item marked done (`[X]`) on either side stays done. If both sides rewrote the same item differently, stop and ask.
   * Generated files (`lib/src/generated/i18n/*`, `*.g.dart`): first resolve the conflicts in their sources (`.arb` files: keep both sides' entries; MobX-annotated code), then regenerate with `flutter gen-l10n` or `dart run build_runner build --delete-conflicting-outputs` and stage the regenerated files instead of merging them by hand.
   * Anything else: stop and ask.
2. Run `flutter analyze` and `flutter test` in the worktree again if the rebase brought in new commits, unless the branch's changes are doc-only, or the new commits' changes are (see "For every prompt"): either way, the code they check is the code already checked.
   * A conflict in doc-only files, such as `changelog/CHANGELOG-X.Y.Z.md` or `TODO.md`, is not by itself a reason to run them again: resolving it changes nothing they read. Run them only when this step asks for it anyway.
3. Merge: first check that the branch still contains all of `main`, with `git -C <worktree> merge-base --is-ancestor main HEAD`. If it doesn't, `main` moved (another agent merged first): go back to step 1. Then run, in the main checkout (see "Rebase or merge"):
   * When all the branch's commits are the user's own: `git -C /home/rodrigo/devel/mapiah merge --ff-only <branch>`.
   * When it has commits of another contributor: `git -C /home/rodrigo/devel/mapiah merge --no-ff <branch>`, with the `Refs #<issue>` lines of the branch's commits in the merge's message.

   The script tells them apart by comparing the author's email of each commit with git's `user.email`, and never rebases a branch with commits of others. If the merge fails because of the user's uncommitted changes in the main checkout, stop and ask. Never use `--force` or `reset` to get past it.
4. Clean up: `git worktree remove ../mapiah-worktrees/<branch>`, then `git branch -d <branch>`. If either refuses (uncommitted or unmerged work), stop and ask. Never use `--force` or `-D`.
* Never push unless asked.
* Push over HTTPS: `GIT_TERMINAL_PROMPT=0 git push https://github.com/rsevero/mapiah.git main`, then `git fetch origin` to update `origin/main`. git uses the `gh` login as its credential helper for github.com, so this needs no prompt. Don't run `git push origin`: the push URL of `origin` is SSH, whose key needs a passphrase an agent can't type.

### Canvas Orientation

Therion and Flutter Y-axes are opposite. Mapiah uses Therion's convention (Y increases upwards) for intuitive mapping to .th2 files: `TH2FileEditController.transformCanvas` ends with `canvas.scale(1, -1)`, so elements are painted on a Y-up canvas. Code that draws upright content on it (point symbols, labels, images) cancels that reflection locally. All canvas transformations account for this.

### Coding Rules Summary

Full rules in coding-guidelines.md. Critical rules:
* Explicit types, final by default
* No magic numbers → use mp_constants.dart
* All user strings → AppLocalizations (no hardcoding)
* No all-caps in UI text
* Update help pages (EN/PT) + keyboard shortcuts (alphabetical order)
* URLs → MPURLTextWidget
* Formatting handled automatically on commit: never run "dart format". The pre-commit hook does it; install it once per clone with `git config core.hooksPath auxiliary/git-hooks` (see auxiliary/git-hooks/PRE-COMMIT-HOOK.md).
* Each feature/bugfix gets its own branch and worktree (see Parallel Work).
* Tests must also pass on Windows: see "Test-Specific Rules" in coding-guidelines.md.
* Therion symbol work (`lib/src/painters/therion_*/` or the Therion dispatch in `MPVisualController`): update the Therion symbol docs in `docs/plans/` in the same commit, as each of them says in its "Keep these documents current" note.
* Plans for new features (`docs/plans/`): each step writes its own texts with its code: user strings (EN/PT), help pages (EN/PT), keyboard shortcuts and its changelog entry. The plan's last step, for documentation and messages, only reviews them and adds what is still missing, such as the feature's _New features_ entry once it is usable.

### For every prompt:

1. Run 'flutter analyze' (in the task's worktree when there is one), except for doc-only changes (see below)
2. Summarize diffs

**Doc-only changes** skip `flutter analyze` and `flutter test`, since neither reads them. A change is doc-only when every changed file is a Markdown file outside `assets/`: `AGENTS.md`, `CHANGELOG.md`, `changelog/**`, `coding-guidelines.md`, `docs/**`, and so on. The help pages and keyboard shortcut pages in `assets/help/` are not doc-only: the app bundles them and tests check their contents, so changes to them still run both.

### Ending a turn (the beep)

The user's Stop hook (`~/.claude/hooks/stop-beep.sh`) beeps whenever a turn ends, so a beep should mean "done" or "your decision is needed":
* End a turn normally, without the marker, only when the task is finished or the user must decide or answer something.
* When a turn ends only to wait for background work (tests, builds, `task_finish.sh` merges) or only presents interim text, end the message with this exact line, alone, as its last line:

  `⏳ Waiting for background work.`

  The hook stays silent when the last line of the message is exactly that. Don't add it to a message that reports the finished task or asks the user something.

### Changelog

From 1.7.0 on, each release has its own changelog file, `changelog/CHANGELOG-X.Y.Z.md`. All the changelog files are in the `changelog/` folder; only the index, `CHANGELOG.md`, is at the repository's root:
* Every new entry goes in the unreleased version's file, never in `CHANGELOG.md`.
* `CHANGELOG.md` is the index of the releases, newest first: for each one, its heading and a link to its file, with no entries. Keep it: _About Mapiah_ links to it, and `scripts/update_flutter_and_mapiah_version.dart` reads the release's name and URL from its first heading.
* A release's heading is the same line in both files: `## X.Y.Z - not yet released`, and `## X.Y.Z - YYYY-MM-DD - The [Name](URL) release` once released. The name and the URL are optional: `## X.Y.Z - YYYY-MM-DD - The [Name] release` without a URL, and `## X.Y.Z - YYYY-MM-DD` without a name. Change it in both at the same time.
* The first entry after a release creates the next version's file, with the license lines and `# Changelog` title of the previous one, and adds the version to the top of `CHANGELOG.md`.
* When the unreleased version changes, rename its file with `git mv` and update its heading and its link.
* Releases up to 1.6.0 stay as they are: those from 1.0.0 to 1.6.0 in `CHANGELOG-1.0-1.6.md`, and older ones in `CHANGELOG-0.2.md`, `CHANGELOG-0.3.md` and `CHANGELOG-0.4.md`, all in `changelog/` and listed under _Earlier releases_, always the last section of `CHANGELOG.md`.

The GitHub release page doesn't repeat the full changelog: it has the release's version, name, URL and highlights, and a link to its changelog file. The _Mapiah Linux_ workflow writes them from the changelog file, with `scripts/publish_release_notes.dart` (step 8 of the release steps in `packaging/README.md`).

Every release, from 1.1.0 on, splits its entries into these 3 sections, in this order:
* `New features`: new things and visible behavior changes and improvements for users, such as new tools, commands, settings, symbols or supported Therion syntax.
* `Fixes`: bug, crash, translation and wrong-behavior fixes. An entry here doesn't start with "Fixed:", since the section already says so.
* `Infrastructure maintenance`: what users don't see: build, packaging, CI, scripts, tests, dependency upgrades, and documentation for developers and AI agents (`AGENTS.md`, `docs/`, plans).

Put each new entry in its section while the release is still unreleased. Leave out a section with no entries.

At release time, a 4th section, `Highlights`, is created at the top of the release, above the other 3, with the most important changes of the release in short (step 2 of the release steps in `packaging/README.md`). An unreleased version doesn't have it.

The highlights are written for all users, most of whom read nothing else about the release, so they must be succinct and easy to read:
* Only what matters to many users, the most important first: a few items, not one per entry of the other sections. Group related entries in one item.
* Each item is one or two short sentences, in plain words, that say what users can now do or what no longer goes wrong, not how it was done.
* No code, class, test, plan or file names of Mapiah's source, and nothing from `Infrastructure maintenance` unless users notice it.
* Write them anew instead of copying the entries, whose details stay in the other sections.

Don't change the sections of releases before 1.1.0: they keep their old layout, such as their `Changes` section.

### Versioning

Release tags are `vX.Y.Z` (`MAJOR.MINOR.PATCH`), the same number as `version:` in `pubspec.yaml` and the heading and file name of its changelog (`changelog/CHANGELOG-X.Y.Z.md`). Mapiah follows semantic versioning, where "compatibility" means what users and their files rely on:
* **MAJOR (X)**: breaks something users rely on. Examples: `.th2` or other files are written in a way older Therion versions or earlier Mapiah behavior can't read the same way, saved settings or data are not carried over, a workflow is removed or changed so much that users must relearn it, support for an operating system is dropped. Rare; may also mark a deliberate milestone, as 1.0.0 did. Resets MINOR and PATCH to 0.
* **MINOR (Y)**: new things that break nothing. Examples: new tools, commands, panels or settings, newly supported Therion syntax, new symbols or visualization methods, new languages, visible behavior improvements. Resets PATCH to 0.
* **PATCH (Z)**: fixes only. Examples: bug and crash fixes, translation fixes, build and packaging fixes, dependency and Flutter upgrades with no visible change. Users should be able to take a patch release without thinking about it.
* Pre-releases add `-rcN`, e.g. `v1.1.0-rc1` before `v1.1.0`.

The version is decided by the most significant change since the last release: one feature among many fixes makes it a MINOR release.

**AI models must check the version**: at release time, when creating the `Highlights` section of the release in its changelog file (step 2 of the release steps in `packaging/README.md`), and also whenever you add a changelog entry or prepare or discuss a release, compare the unreleased version in `CHANGELOG.md` and its file's name (and `pubspec.yaml` and the tag, when they are being set) with the changes since the last release, using the rules above. If the version is wrong for them (e.g. a PATCH bump for a release that adds a feature, or a MINOR bump for one that breaks compatibility), tell the user and suggest the right version. Don't change it without the user's agreement.

### Release Targets

See release-targets.md — Linux (AppImage/Flatpak), macOS, Windows (no web/Flathub).

When commiting:
* When presenting a commit message, show the complete message before actually asking for permission so I can see it all.
* Every time a commit message is presented for approval, including a revised one, also present the command that shows the changes of the files in that commit, ready to paste, in its own code block:
  * Use the absolute path of the checkout (the task's worktree, when there is one) and list the commit's files, and only them: `git -C <checkout> diff HEAD -- <files>`.
  * `git diff` leaves out new files not yet staged. When the commit has any, put `git -C <checkout> add -N <new files> && ` before it: this only makes them visible to `git diff`, without staging their contents.
* Ask for authorization for staging and for the commit at the same step (see Parallel Work, "Committing").

See coding-guidelines.md for detailed coding rules.

See release-targets.md for release.
