#!/usr/bin/env bash
# Runs every test/*_test.dart file faster than a plain "flutter test" does, by
# combining them into a few shards (test/all_tests_shard_<n>.dart) that run in
# parallel: each shard is compiled and started once, instead of once per test
# file.
#
# Usage: scripts/test_fast.sh [shards] [flutter test args...]
#   shards  how many shards to split the test files into and run at once
#           (default: one per processor).
#
# The tests run under "nice", so they use every processor without slowing
# down the rest of the machine.
#
# The shards are generated again on each run, so they always match the test
# files, and are not committed (.gitignore). Their names don't end in
# _test.dart, so a plain "flutter test" doesn't run them as well.
#
# Each run stores how long each test file took in test_fast_durations.json,
# in the git folder the main checkout and its worktrees share (.git/), so
# every checkout, a new worktree too, uses the durations of the latest runs in
# any of them to spread the files so the shards take about the same time. A
# test file without a duration yet counts as an average one. A run with flutter test args
# (such as --name) may run only part of each file, and a failed run may have
# stopped early or waited for timeouts, so neither stores them.
#
# The tests of all the files of a shard share one process, so before each file
# its shard resets the shared state a fresh process starts with.
#
# TEST_FAST_REPORT, when set, is where the JSON report of the run goes,
# relative to the checkout's root, instead of
# .dart_tool/test_fast/last_run.json: the CI workflows use it for their test
# report. It is relative because flutter, a native program on Windows, doesn't
# understand the /c/... paths of Git Bash inside its json:<path> argument.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPORT="${TEST_FAST_REPORT:-.dart_tool/test_fast/last_run.json}"

# Outside a git checkout, the durations stay in the checkout's .dart_tool/.
if GIT_COMMON_DIR="$(git -C "${ROOT}" rev-parse --path-format=absolute --git-common-dir 2>/dev/null)"; then
  DURATIONS="${GIT_COMMON_DIR}/test_fast_durations.json"
else
  DURATIONS="${ROOT}/.dart_tool/test_fast/durations.json"
fi

# getconf on Linux and macOS, nproc or NUMBER_OF_PROCESSORS in Git Bash on
# Windows.
SHARDS="$(getconf _NPROCESSORS_ONLN 2>/dev/null || nproc 2>/dev/null ||
  echo "${NUMBER_OF_PROCESSORS:-1}")"
if [[ $# -gt 0 && "$1" =~ ^[0-9]+$ ]]; then
  SHARDS="$1"
  shift
fi
if (( SHARDS < 1 )); then
  SHARDS=1
fi

cd "${ROOT}"

# A read loop, not mapfile, which the bash of macOS doesn't have.
SHARD_FILES=()
while IFS= read -r shard_file; do
  SHARD_FILES+=("${shard_file}")
done < <(dart scripts/test_fast_shards.dart generate "${SHARDS}" "${DURATIONS}")

mkdir -p "$(dirname "${REPORT}")"
rm -f "${REPORT}"

# Git Bash on Windows may lack nice.
NICE=()
if command -v nice >/dev/null 2>&1; then
  NICE=(nice)
fi

STATUS=0
${NICE[@]+"${NICE[@]}"} flutter test --concurrency="${SHARDS}" --file-reporter "json:${REPORT}" \
  "$@" "${SHARD_FILES[@]}" || STATUS=$?

if [[ $# -eq 0 && "${STATUS}" -eq 0 ]]; then
  dart scripts/test_fast_shards.dart record "${REPORT}" "${DURATIONS}"
fi

exit "${STATUS}"
