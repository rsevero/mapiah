<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# Coding Guidelines

All code (app, scripts, tests) must follow these rules.

## General Guidelines (23 rules)

1. **Explicit types** — All variables must have explicit type definitions. Avoid `var` when type isn't obvious.

2. **Prefer `final`** — Declare variables as `final` whenever possible.

3. **Empty lines** — Put empty line between `final` declarations, and between `final`s and regular code.

4. **Break down complexity** — Avoid complex single-step calculations. Use intermediate variables with descriptive names.

5. **Parenthesize complex conditions** — Wrap multi-element comparisons in parentheses.

6. **No one-liner conditionals** — Always use curly braces `{}` around conditional blocks.

7. **Named parameters preferred** — Allow positional only for ≤2 parameters of different types.

8. **Run `flutter analyze`** — After generating or modifying code.

9. **Update the changelog** — For every commit, add entry at end of appropriate section of the unreleased version's file, `changelog/CHANGELOG-X.Y.Z.md` (see "Changelog" in `AGENTS.md`).

10. **Commit signature** — Include `Signed-off-by: Name <email>` (last line) and `Co-Authored-By: AI_MODEL <email>`, the only line that names the AI agent.

11. **Stage by path on commit** — Run `git status` in the task's worktree and stage the task's files by path, so no file is forgotten and no other agent's work is included. `git add -A` is fine only when `git status` shows nothing but the task's files (see AGENTS.md, Parallel Work).

12. **`build_runner`: watch in the main checkout, manual in worktrees** — In the main checkout the watch instance is already running, so don't run `build_runner` there. The watch doesn't see worktrees: after changing MobX-annotated code in one, run `dart run build_runner build --delete-conflicting-outputs` there and commit the regenerated `.g.dart` files (see AGENTS.md, Parallel Work).

13. **Update TODO.md** — Check if any completed items should be marked done.

14. **Keep it linear** — No deep nesting. Code reads top to bottom. One level deep where possible.

15. **Bound every loop** — Explicit, enforced maximum iterations. Define ceiling and fallback behavior.

16. **One function, one job** — ≤60 lines, describable in one sentence without "and". Include docstring.

17. **State assumptions** — Use assertions for preconditions and postconditions.

18. **Never swallow errors** — Every error logged, raised, or explicitly returned.

19. **Narrow your state** — Scope locally, pass dependencies explicitly.

20. **Surface side effects** — I/O, mutations, network calls obvious at call site. Separate pure computation from effects.

21. **One layer of magic** — Prefer linear composition over deep indirection.

22. **Warnings are errors** — Zero compiler warnings. Run analysis on every change.

23. **Tests first** — Write tests before or alongside implementation. Cover edge cases and failure modes.

24. **Don´t create default constructors equal to forCWJM constructors** - the default ones should try to receive parameters in a way that is more intuitive for the user. For example, for a THDoublePart parameter, it should accept a double and then use the default THDoublePart constructor to create the THDoublePart instance. Check other default command constructors for details.

## App-Specific Rules

- **Localizations**: Use `mpLocator.appLocalizations`. Exception: `MapiahHome` uses `AppLocalizations.of(context)`.
- **No magic numbers**: Define constants in `lib/src/constants/mp_constants.dart`
- **No duplicated code**: Extract reusable logic
- **Separate UI from business logic**: Use MobX controllers
- **All user strings localized**: Via `AppLocalizations` — edit `.arb` files, run `flutter gen-l10n`
- **No all-caps in UI text**
- **Update help pages** (`assets/help/`) for new features (EN + PT, markdown)
- **Update keyboard shortcuts** (`assets/help/`), keep alphabetical order
- **Suggest tests** for new features (numeric prefix, descriptive name, `_test.dart`). Each test file has a numeric prefix of its own: a new one takes the number after the highest in `test/` at the time it is committed, rechecked after a rebase, as another branch may have taken it meanwhile
- **URLs**: Prefer `MPURLTextWidget`
- **Don't worry about formatting** — Automatic on commit

## Script-Specific Rules

- Avoid duplicated code
- No all-caps in user-facing text

## Test-Specific Rules

Follow all General Guidelines, plus these, so tests also pass on Windows (checked on release tags by `.github/workflows/windows.yml` and by hand by `.github/workflows/windows-tests.yml`):

* Build paths with `package:path` (`p.join`, `p.joinAll`, `Directory.systemTemp`), not hardcoded `/tmp/...` strings. When comparing with a canonical path, canonicalize the expected one too (`THProjectPathResolver.canonicalize`). Find file paths among widget texts with `p.isAbsolute`, not `startsWith('/')`.
* A file with no line ending to keep (new, empty, only blank lines, one unterminated line) is saved with the platform's default: build the expected text with `MPDirectoryAux.getDefaultLineEnding()`, not a literal `\n`. Fixtures are checked out with LF everywhere (`.gitattributes`), so their expected output keeps `\n`.
* The tests run as Linux on every computer, not as Android, Flutter's default (`mpTestDefaultPlatform`, in `test/flutter_test_config.dart`), unless `MAPIAH_TEST_PLATFORM` names another one. They must pass as Windows and as macOS too: `MAPIAH_TEST_PLATFORM=windows scripts/test_fast.sh`, and the same with `macos`. Press the main modifier with `MPShortcutTestAux.mainModifier`, Command on macOS and Ctrl elsewhere, or all the keys of a command with `MPShortcutTestAux.press()`. This changes only Flutter's `defaultTargetPlatform`, not `Platform.isLinux` and the others. Test what depends on the platform, such as keys, menus, sizes and density, on all of Mapiah's platforms with `variant: TargetPlatformVariant.desktop()`, or on one with `TargetPlatformVariant.only(...)`.
* Delete temporary folders with `THTestAux.deleteTempDirectory`, not `deleteSync`. On Windows a folder can't be deleted while a file in it is still open, and a widget test leaves one open when it starts a real file read, such as loading a `.th2` file by expanding or clicking its project tree row, and ends before the read finishes: inside the fake clock of `testWidgets` the read stalls with its file open. Let every read a widget test starts finish before the test ends, for example with `settleTH2Loads` or `settleTH2Load` (`test/th2_element_tree_test_aux.dart`). On Linux, `deleteTempDirectory` fails listing the folder's files still open (from `/proc/self/fd`), so such a test fails there too, not only on Windows.
* The scan of an open project's folder for the files the project doesn't include runs in the test's own isolate, in one synchronous call (`test/flutter_test_config.dart` sets `THProjectUnincludedFilesControllerBase.defaultScanner`), so it can't be listing a test's temporary folder when the test deletes it. A test that sets the controller's `scanner` itself keeps that guarantee only with a scanner that lists synchronously too, or by waiting with `scansFinished` before the folder is deleted.
* Golden tests whose image includes text only match on the platform that made them (Linux): skip them elsewhere with `skip: !Platform.isLinux`.
* A golden without text that differs only in anti-aliasing on another platform (such as a pixel or two on macOS): accept the differing pixels with a tolerant comparator, as `t3952` does (0.005%, three pixels), instead of skipping it, so it still runs everywhere.
