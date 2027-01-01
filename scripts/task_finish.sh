#!/usr/bin/env bash
# Finishes a task after its commit: rebases its branch on main, runs
# flutter analyze and flutter test again when the rebase brought in new
# commits (unless the branch's changes or the new commits' changes are
# doc-only), brings it into main and removes the worktree and branch.
# main is fast-forwarded to a branch with only the user's own commits. A
# branch with commits of another contributor is never rebased, and enters main
# with a merge commit, which keeps the ids of those commits.
# See AGENTS.md, "Parallel Work", "Finishing (ccm)".
#
# Stops on any rebase conflict, leaving the rebase in progress. Resolve it
# (see AGENTS.md), run `git rebase --continue` and run this script again.
#
# Runs the tests with scripts/test_fast.sh, a faster equivalent of
# flutter test, when the worktree has it.
#
# Skips flutter analyze and flutter test when they already passed on the
# branch's current commit, as recorded by an earlier run of this script or
# by `task_finish.sh <branch> check`, which runs them without merging.
#
# When the tests failed in the previous run and the fix can affect only the
# failed tests, runs only the affected ones instead of all of them (see
# AGENTS.md, "After a Failure in the Full Tests").
#
# Usage:
#   task_finish.sh <branch>          Rebases, checks if needed, merges.
#   task_finish.sh <branch> check    Only runs flutter analyze and flutter
#                                    test on the committed worktree and
#                                    records that they passed.
set -euo pipefail

USAGE="Usage: task_finish.sh <branch> [check]"
BRANCH="${1:?${USAGE}}"
MODE="${2:-finish}"

if [[ "${MODE}" != "finish" ]] && [[ "${MODE}" != "check" ]]; then
  echo "${USAGE}" >&2
  exit 1
fi

MAIN_CHECKOUT="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
WORKTREE="$(dirname "${MAIN_CHECKOUT}")/mapiah-worktrees/${BRANCH}"

if [[ ! -d "${WORKTREE}" ]]; then
  echo "Worktree '${WORKTREE}' not found." >&2
  exit 1
fi

if [[ -n "$(git -C "${WORKTREE}" status --porcelain)" ]]; then
  echo "Worktree '${WORKTREE}' has uncommitted changes or a rebase in progress:" >&2
  git -C "${WORKTREE}" status --short >&2
  exit 1
fi

GIT_DIR="$(git -C "${WORKTREE}" rev-parse --path-format=absolute --git-dir)"

# Marks that the rebase brought in new commits, so flutter analyze and
# flutter test still run when this script is run again after a rebase
# conflict or a failed check.
NEEDS_CHECKS="${GIT_DIR}/task_finish_needs_checks"

# Holds the commit on which flutter analyze and flutter test last passed.
CHECKS_PASSED="${GIT_DIR}/task_finish_checks_passed"

# Holds the commit on which the full tests last failed, in its first line, and
# the test files that failed, one in each of the others. Exists only when a fix
# to those files may need only them to run again.
TESTS_FAILED="${GIT_DIR}/task_finish_tests_failed"

# With more failed test files than this, the cause is hardly in the tests, and
# running each one on its own takes too long.
MAX_FAILED_TEST_FILES=10

# Whether flutter analyze and flutter test already passed on HEAD. The
# worktree is clean here, so HEAD is exactly the code they checked.
checks_passed_on_head() {
  [[ -e "${CHECKS_PASSED}" ]] &&
    [[ "$(cat "${CHECKS_PASSED}")" == "$(git -C "${WORKTREE}" rev-parse HEAD)" ]]
}

# Whether the file is a Markdown file outside assets/ (see AGENTS.md,
# "Doc-only changes").
is_doc_file() {
  [[ "$1" == *.md ]] && [[ "$1" != assets/* ]]
}

# Prints the test files, not the generated shards, that contain the text.
test_files_with() {
  git -C "${WORKTREE}" grep -lF -e "$1" -- 'test/*.dart' || true
}

# Prints the test files to run instead of all of them. Fails when all are
# needed: no recorded failure, or a change since it that can affect other
# tests, such as the ones a rebase brings in.
affected_tests() {
  local failed_commit failed_files changed_files file users affected

  [[ -s "${TESTS_FAILED}" ]] || return 1
  failed_commit="$(head -n 1 "${TESTS_FAILED}")"
  failed_files="$(tail -n +2 "${TESTS_FAILED}")"
  [[ -n "${failed_files}" ]] || return 1
  changed_files="$(git -C "${WORKTREE}" -c core.quotePath=false diff \
    --no-renames --name-only "${failed_commit}" HEAD 2>/dev/null)" || return 1
  affected="${failed_files}"

  while IFS= read -r file; do
    if [[ -z "${file}" ]] || is_doc_file "${file}"; then
      continue
    elif [[ "${file}" == test/goldens/*.png ]]; then
      # A golden image whose name no test has in full, such as one built from
      # parts, may be used by any test.
      users="$(test_files_with "${file##*/}")"
      [[ -n "${users}" ]] || return 1
      affected="${affected}"$'\n'"${users}"
    elif grep -qxF -e "${file}" <<<"${failed_files}"; then
      # Another test file may import it.
      users="$(test_files_with "${file##*/}" | grep -vxF -e "${file}" || true)"
      [[ -z "${users}" ]] || return 1
    else
      return 1
    fi
  done <<<"${changed_files}"

  while IFS= read -r file; do
    [[ "${file}" == test/*_test.dart ]] && [[ -f "${WORKTREE}/${file}" ]] || return 1
  done <<<"${affected}"

  sort -u <<<"${affected}"
}

# Records the test files that failed in the full tests, unless the report
# doesn't tell them, they are too many, or one passes on its own: that one
# depends on what other tests left behind, so only the full tests show that it
# is fixed.
record_failed_tests() {
  local failed_files file

  if ! failed_files="$(cd "${WORKTREE}" &&
    dart scripts/test_fast_shards.dart failed .dart_tool/test_fast/last_run.json)" ||
    [[ -z "${failed_files}" ]] ||
    (( $(wc -l <<<"${failed_files}") > MAX_FAILED_TEST_FILES )); then
    echo "== After the fix, all the tests will run again ==" >&2
    return 0
  fi

  echo "== Run each failed test file on its own ==" >&2
  while IFS= read -r file; do
    if (cd "${WORKTREE}" && flutter test "${file}" </dev/null); then
      echo "== ${file} passes on its own: after the fix, all the tests will run again ==" >&2
      return 0
    fi
  done <<<"${failed_files}"

  {
    git -C "${WORKTREE}" rev-parse HEAD
    echo "${failed_files}"
  } >"${TESTS_FAILED}"
  echo "== Failed test files ==" >&2
  echo "${failed_files}" >&2
  echo "If the fix can affect only them, only the affected tests will run again." >&2
}

run_checks() {
  local affected file
  local affected_files=()

  echo "== flutter analyze =="
  (cd "${WORKTREE}" && flutter analyze)

  if affected="$(affected_tests)"; then
    while IFS= read -r file; do
      affected_files+=("${file}")
    done <<<"${affected}"
    echo "== flutter test, only the tests affected by the fix =="
    printf '%s\n' "${affected_files[@]}"
    (cd "${WORKTREE}" && flutter test "${affected_files[@]}")
    git -C "${WORKTREE}" rev-parse HEAD >"${CHECKS_PASSED}"
    rm -f "${TESTS_FAILED}"
    return 0
  fi

  rm -f "${TESTS_FAILED}"

  if [[ -x "${WORKTREE}/scripts/test_fast.sh" ]]; then
    echo "== flutter test (scripts/test_fast.sh) =="
    # Without TEST_FAST_REPORT, the report is where record_failed_tests reads it.
    if ! (cd "${WORKTREE}" && env -u TEST_FAST_REPORT scripts/test_fast.sh); then
      record_failed_tests
      exit 1
    fi
  else
    echo "== flutter test =="
    (cd "${WORKTREE}" && flutter test)
  fi

  git -C "${WORKTREE}" rev-parse HEAD >"${CHECKS_PASSED}"
}

if [[ "${MODE}" == "check" ]]; then
  if checks_passed_on_head; then
    echo "== flutter analyze and flutter test already passed on $(git -C "${WORKTREE}" rev-parse --short HEAD) =="
  else
    run_checks
  fi
  exit 0
fi

MAIN_TIP="$(git -C "${MAIN_CHECKOUT}" rev-parse main)"
BASE="$(git -C "${WORKTREE}" merge-base HEAD main)"

# Whether every file changed between the two given commits is a Markdown
# file outside assets/ (see AGENTS.md, "Doc-only changes").
is_doc_only_range() {
  local file

  while IFS= read -r file; do
    if ! is_doc_file "${file}"; then
      return 1
    fi
  done < <(git -C "${WORKTREE}" diff --name-only "$1...$2")

  return 0
}

# The authors of the branch's commits that are not the user's own.
USER_EMAIL="$(git -C "${WORKTREE}" config user.email)"
OTHER_AUTHORS="$(git -C "${WORKTREE}" log --no-merges --format=%ae main..HEAD |
  { grep -vixF -e "${USER_EMAIL}" || true; } | sort -u)"

if [[ "${BASE}" != "${MAIN_TIP}" ]] && [[ -n "${OTHER_AUTHORS}" ]]; then
  echo "${BRANCH} has commits of other contributors, so it can't be rebased. Run 'git merge main' in ${WORKTREE} and run this script again (see AGENTS.md, \"Rebase or merge\")." >&2
  exit 1
fi

if [[ "${BASE}" != "${MAIN_TIP}" ]]; then
  if is_doc_only_range "${BASE}" "${MAIN_TIP}"; then
    echo "== The new commits on main are doc-only: flutter analyze and flutter test are not needed for them =="
  else
    touch "${NEEDS_CHECKS}"
  fi
  echo "== Rebase ${BRANCH} on main =="
  if ! git -C "${WORKTREE}" rebase main; then
    echo "Rebase stopped on a conflict. Resolve it (see AGENTS.md), run 'git rebase --continue' in ${WORKTREE} and run this script again." >&2
    exit 1
  fi
fi

if [[ -e "${NEEDS_CHECKS}" ]] && is_doc_only_range main HEAD; then
  echo "== Doc-only changes: skipping flutter analyze and flutter test =="
  rm "${NEEDS_CHECKS}"
fi

if [[ -e "${NEEDS_CHECKS}" ]] && checks_passed_on_head; then
  echo "== flutter analyze and flutter test already passed on $(git -C "${WORKTREE}" rev-parse --short HEAD): skipping them =="
  rm "${NEEDS_CHECKS}"
fi

if [[ -e "${NEEDS_CHECKS}" ]]; then
  run_checks
  rm "${NEEDS_CHECKS}"
fi

echo "== Merge ${BRANCH} into main =="
# A merge commit would also accept a main that moved during the checks, whose
# new commits were not checked together with the branch's.
if ! git -C "${WORKTREE}" merge-base --is-ancestor main HEAD; then
  echo "main moved. Run this script again." >&2
  exit 1
fi

# The issues that the branch's commits mention, as "Refs #<issue>" lines, for
# the merge commit.
ISSUE_REFS="$(git -C "${WORKTREE}" log --format=%B main..HEAD |
  { grep -E '^(Refs|Fixes|Closes) #[0-9]+' || true; } |
  { grep -oE '#[0-9]+' || true; } | sort -u | sed 's/^/Refs /')"
MERGE_MESSAGE=(-m "Merge branch '${BRANCH}'")
if [[ -n "${ISSUE_REFS}" ]]; then
  MERGE_MESSAGE+=(-m "${ISSUE_REFS}")
fi

if [[ -n "${OTHER_AUTHORS}" ]]; then
  MERGE_OPTIONS=(--no-ff "${MERGE_MESSAGE[@]}")
else
  MERGE_OPTIONS=(--ff-only)
fi

if ! git -C "${MAIN_CHECKOUT}" merge "${MERGE_OPTIONS[@]}" "${BRANCH}"; then
  echo "Merge failed. If the main checkout has uncommitted changes in the way, ask the user." >&2
  exit 1
fi

echo "== Remove worktree and branch =="
git -C "${MAIN_CHECKOUT}" worktree remove "${WORKTREE}"
git -C "${MAIN_CHECKOUT}" branch -d "${BRANCH}"

echo "Done: ${BRANCH} merged into main."
