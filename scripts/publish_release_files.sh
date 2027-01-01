#!/usr/bin/env bash
# Uploads files to the GitHub release of a tag, creating the release when it
# doesn't exist yet. Several workflow jobs publish to the same release, each
# when it finishes, so another one may create it at the same time.
#
# Usage, with GH_TOKEN set: scripts/publish_release_files.sh <tag> <file>...
set -euo pipefail

TAG="$1"
shift

if ! gh release view "$TAG" > /dev/null 2>&1; then
  gh release create "$TAG" --title "Mapiah $TAG" --notes "Release $TAG" ||
    echo "Release creation failed (likely created meanwhile by another job); continuing to upload."
fi

gh release upload "$TAG" --clobber "$@"
