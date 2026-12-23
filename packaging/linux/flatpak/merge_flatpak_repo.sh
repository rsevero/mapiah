#!/usr/bin/env bash
# Copies the Flatpaks of an OSTree repository into another one, so one
# repository serves both. Run `flatpak build-update-repo` on it afterwards.
#
# Usage: merge_flatpak_repo.sh <source repository> <target repository>
set -euo pipefail

SOURCE="$1"
TARGET="$2"

mapfile -t REFS < <(cd "$SOURCE/refs/heads" && find app runtime -type f 2> /dev/null | sort)

if [[ "${#REFS[@]}" -eq 0 ]]; then
  echo "$SOURCE has no Flatpak" >&2
  exit 1
fi

flatpak build-commit-from --no-update-summary --src-repo="$SOURCE" "$TARGET" "${REFS[@]}"
