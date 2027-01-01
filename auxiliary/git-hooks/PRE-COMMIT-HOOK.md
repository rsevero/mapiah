<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->

# Pre-Commit Hook Documentation

## Overview

The pre-commit hook (`auxiliary/git-hooks/pre-commit`) automatically processes Dart and Markdown files before commits. It ensures consistency in file formatting and licensing headers across the repository.

## Installation

Git doesn't run hooks stored in the repository by itself: each clone must be
told where they are, once. From the repository root, run:

```bash
git config core.hooksPath auxiliary/git-hooks
```

Git then runs the hook straight from `auxiliary/git-hooks/`, so changes to it
apply at once, with no copy to update. The setting also covers every worktree
of the clone.

> **Windows note**: Git runs the hook with the bash that comes with Git for
> Windows, so commits from PowerShell or cmd.exe also run it.

### Verify Installation

```bash
git config core.hooksPath
# Should show: auxiliary/git-hooks
```

Every commit then prints `Running pre-commit hook...`.

## What It Does

The pre-commit hook automatically performs the following steps **in order**:

### 0. Check for Partly Staged Files

**What**: Stops the commit, before changing anything, when a file the hook would stage again also has unstaged changes

**Why**: The hook stages whole files (step 5). Without this check, changes deliberately left out of the commit, for instance with `git add -p`, would silently go into it.

**Checks**: The staged Dart and Markdown files. When any ARB file is staged, also `intl_en.arb`, `intl_fr.arb` and `intl_pt.arb`, since step 3 stages the three of them.

### 1. Add SPDX License Headers to Dart Files

**What**: Adds SPDX identifier and copyright headers to any Dart files (`.dart`) being committed

**Format**:
```dart
// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
```

**Special Handling**: For executable scripts with a shebang (`#!/...`), the shebang remains on line 1, and the headers are added after it.

**Skips**:
- Files that already have an SPDX identifier
- Auto-generated files: `*.g.dart` (MobX boilerplate) and any file under a `generated/` directory

### 2. Add SPDX License Headers to Markdown Files

**What**: Adds SPDX identifier and copyright headers to any Markdown files (`.md`) being committed

**Format**:
```html
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
```

**Skips**: Files that already have an SPDX identifier

### 3. Sort ARB Localization Files

**What**: Runs `scripts/sort_arb_files.dart` when any `.arb` file is staged, with `dart --packages=<empty package config>` instead of `dart run`. The script only uses `dart:` libraries; `dart run` inside the project would run the build hooks of its dependencies, which compile native code and took about a minute on the first commit of a new worktree.

**Effect**:
- Sorts all entries in `lib/l10n/intl_en.arb`, `lib/l10n/intl_fr.arb` and `lib/l10n/intl_pt.arb` alphabetically by key
- `@@locale` is always kept first; each `@key` metadata block stays immediately after its entry
- Runs `flutter gen-l10n` to regenerate the localization Dart files (only if files changed)
- Re-stages the sorted ARB files and the regenerated files in `lib/src/generated/i18n/`

### 4. Format Dart Code

**What**: Runs `dart format` on all modified Dart files

**Effect**:
- Applies consistent indentation, spacing, and line wrapping
- Fixes common formatting issues
- Ensures compliance with Dart style guide

### 5. Re-stage Modified Files

**What**: Automatically stages all modified files after formatting

**Effect**: Headers and formatting changes are included in your commit without manual re-staging

## Usage

Simply commit as normal:

```bash
git add file.dart
git commit -m "Fix: something"
```

The hook runs automatically. You'll see output like:

```
Running pre-commit hook...
Added SPDX headers to: lib/src/new_file.dart
```

## Error Handling

The hook uses `set -e`, which means it **stops and fails** if any step errors:

- If adding headers fails, the commit stops
- If `dart format` fails, the commit stops
- **The commit is NOT created** until all steps succeed

### Common Issues

**Issue**: `Commit stopped: these files have unstaged changes`
- **Solution**: To include all the changes, stage the listed files with `git add` and commit again. To commit only what is staged, run `git stash push --keep-index`, commit, and then run `git stash pop`

**Issue**: Commit fails with formatting errors
- **Solution**: Fix the formatting issues that `dart format` reports and try again

**Issue**: Permission denied on hook
- **Solution**: Make it executable: `chmod +x auxiliary/git-hooks/pre-commit` (Linux/macOS)

**Issue**: Hook not running (no `Running pre-commit hook...` line on commit)
- **Solution**: Install it: `git config core.hooksPath auxiliary/git-hooks` (see Installation)

## Disabling the Hook (Not Recommended)

If you need to commit without the hook for testing purposes:

```bash
git commit --no-verify
```

**Note**: Using `--no-verify` skips all git hooks. Files without proper headers will be committed.

## Files Affected

The hook processes only:
- Staged Dart files (`.dart`)
- Staged Markdown files (`.md`)
- Staged ARB localization files (`.arb`)
- Files with status: Added (A), Copied (C), or Modified (M)

## Examples

### Example 1: New Dart File

**Before hook**:
```dart
import 'package:flutter/material.dart';

void main() {
  print('Hello');
}
```

**After hook** (automatically):
```dart
// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'package:flutter/material.dart';

void main() {
  print('Hello');
}
```

### Example 2: Script with Shebang

**Before hook**:
```dart
#!/usr/bin/env dart
import 'dart:io';

void main() {
  print('Running script');
}
```

**After hook** (automatically):
```dart
#!/usr/bin/env dart
// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2023- Mapiah Ltda
import 'dart:io';

void main() {
  print('Running script');
}
```

### Example 3: Markdown File

**Before hook**:
```markdown
# My Documentation

This is a documentation file.
```

**After hook** (automatically):
```markdown
<!-- SPDX-License-Identifier: GPL-3.0-or-later -->
<!-- Copyright (C) 2023- Mapiah Ltda -->
# My Documentation

This is a documentation file.
```

## Notes

- The hook runs automatically before **every commit**
- Headers are only added to staged files (not to unstaged files)
- If a file already has an SPDX header, the hook skips it (no duplicates)
- The hook is very fast for most commits
- Output is logged to console so you can see what it's doing
