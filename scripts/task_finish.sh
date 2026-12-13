#!/usr/bin/env bash
# Finishes a task after its commit: rebases its branch on main, runs
# flutter analyze and flutter test again when the rebase brought in new
# commits (unless the branch's changes or the new commits' changes are
# doc-only), fast-forwards main and removes the worktree and branch.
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

# Whether flutter analyze and flutter test already passed on HEAD. The
# worktree is clean here, so HEAD is exactly the code they checked.
checks_passed_on_head() {
  [[ -e "${CHECKS_PASSED}" ]] &&
    [[ "$(cat "${CHECKS_PASSED}")" == "$(git -C "${WORKTREE}" rev-parse HEAD)" ]]
}

run_checks() {
  echo "== flutter analyze =="
  (cd "${WORKTREE}" && flutter analyze)

  if [[ -x "${WORKTREE}/scripts/test_fast.sh" ]]; then
    echo "== flutter test (scripts/test_fast.sh) =="
    (cd "${WORKTREE}" && scripts/test_fast.sh)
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
    if [[ "${file}" != *.md ]] || [[ "${file}" == assets/* ]]; then
      return 1
    fi
  done < <(git -C "${WORKTREE}" diff --name-only "$1...$2")

  return 0
}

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

echo "== Fast-forward main =="
if ! git -C "${MAIN_CHECKOUT}" merge --ff-only "${BRANCH}"; then
  echo "Fast-forward failed. If main moved, run this script again. If the main checkout has uncommitted changes in the way, ask the user." >&2
  exit 1
fi

echo "== Remove worktree and branch =="
git -C "${MAIN_CHECKOUT}" worktree remove "${WORKTREE}"
git -C "${MAIN_CHECKOUT}" branch -d "${BRANCH}"

echo "Done: ${BRANCH} merged into main."
