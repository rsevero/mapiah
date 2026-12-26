#!/usr/bin/env bash
# Runs, tests or analyzes a task's worktree version of Mapiah, so the user
# can try an agent's work before it is merged. See AGENTS.md, "Parallel Work".
#
# Usage:
#   task_run.sh                                  Lists the task worktrees.
#   task_run.sh <branch> [run|release|test|analyze] [flutter args...]
#
# The action defaults to run, which starts the desktop app for the current
# platform. release builds the release version, starts it without flutter and
# returns when it closes, which `flutter run --release` doesn't: with no debug
# connection, it never knows that the app closed. For Mapiah Multiwindow:
# `task_run.sh <branch> release --flavor multiwindow`.
#
# Extra arguments go to flutter, e.g.
# `task_run.sh fix_46_xtherion_image_format test test/t3917_th2_file_tabs_page_run_therion_buttons_test.dart`.
set -euo pipefail

MAIN_CHECKOUT="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
WORKTREES_DIR="$(dirname "${MAIN_CHECKOUT}")/mapiah-worktrees"

if [[ $# -eq 0 ]]; then
  git -C "${MAIN_CHECKOUT}" worktree list | grep -F "${WORKTREES_DIR}/" || echo "No task worktrees."
  exit 0
fi

BRANCH="$1"
ACTION="${2:-run}"
shift $(($# < 2 ? $# : 2))

WORKTREE="${WORKTREES_DIR}/${BRANCH}"

if [[ ! -d "${WORKTREE}" ]]; then
  echo "Worktree '${WORKTREE}' not found. Task worktrees:" >&2
  git -C "${MAIN_CHECKOUT}" worktree list | grep -F "${WORKTREES_DIR}/" >&2 || echo "None." >&2
  exit 1
fi

case "$(uname -s)" in
  Darwin) PLATFORM=macos ;;
  MINGW* | MSYS* | CYGWIN*) PLATFORM=windows ;;
  *) PLATFORM=linux ;;
esac

# Prints the path of the release executable that `flutter build` makes with the
# given arguments, relative to the worktree.
release_executable() {
  local flavor=""
  local arch=x64

  while [[ $# -gt 0 ]]; do
    case "$1" in
      --flavor=*) flavor="${1#--flavor=}" ;;
      --flavor)
        flavor="${2:-}"
        shift $(($# < 2 ? 0 : 1))
        ;;
    esac
    shift
  done

  case "$(uname -m)" in
    aarch64 | arm64) arch=arm64 ;;
  esac

  case "${PLATFORM}" in
    macos)
      local app=Mapiah
      if [[ "${flavor}" == multiwindow ]]; then
        app="Mapiah Multiwindow"
      fi
      echo "build/macos/Build/Products/Release${flavor:+-${flavor}}/${app}.app/Contents/MacOS/${app}"
      ;;
    windows)
      echo "build/windows/${arch}/${flavor:+${flavor}/}runner/Release/mapiah.exe"
      ;;
    linux)
      echo "build/linux/${arch}/${flavor:+${flavor}/}release/bundle/mapiah"
      ;;
  esac
}

cd "${WORKTREE}"

echo "== ${BRANCH} at $(git log -1 --format='%h %s') =="
if [[ -n "$(git status --porcelain)" ]]; then
  echo "(with uncommitted changes)"
fi

if [[ ! -d .dart_tool ]]; then
  flutter pub get
fi

case "${ACTION}" in
  run)
    flutter run -d "${PLATFORM}" "$@"
    ;;
  release)
    flutter build "${PLATFORM}" --release "$@"
    EXECUTABLE="$(release_executable "$@")"
    if [[ ! -x "${EXECUTABLE}" ]]; then
      echo "Built executable '${WORKTREE}/${EXECUTABLE}' not found." >&2
      exit 1
    fi
    echo "Starting ${EXECUTABLE}"
    "./${EXECUTABLE}"
    ;;
  test)
    flutter test "$@"
    ;;
  analyze)
    flutter analyze "$@"
    ;;
  *)
    echo "Unknown action '${ACTION}'. Use run, release, test or analyze." >&2
    exit 1
    ;;
esac
