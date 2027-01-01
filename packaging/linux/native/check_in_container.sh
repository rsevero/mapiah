#!/usr/bin/env bash
# Runs check_package.sh in a clean container of a distribution, for the
# _Mapiah Linux_ workflow. Run it from the root of the checkout, with the
# paths of the files relative to it.
#
# A distribution whose servers are unavailable says nothing about the
# packages, so it doesn't fail the check: after some attempts, this shows a
# warning, writes `unavailable=true` to the outputs of the step and ends
# without an error. Unavailable means that the image can't be downloaded, or
# that the repositories of the distribution can't be read before anything is
# installed. Any later failure is one of the check.
#
# Usage: check_in_container.sh <image> [--tarball <tar.xz>] <package> [<package>]
set -euo pipefail

USAGE='Usage: check_in_container.sh <image> [--tarball <tar.xz>] <package> [<package>]'
IMAGE="${1:?$USAGE}"
shift
: "${1:?$USAGE}"
# What check_package.sh ends with when it can't read the repositories.
UNAVAILABLE=75
# The seconds to wait before each attempt.
WAITS=(0 60 120 180)

ARGUMENTS=()
for argument in "$@"; do
  [[ "$argument" == --* ]] || argument="/work/$argument"
  ARGUMENTS+=("$argument")
done

for wait in "${WAITS[@]}"; do
  if [[ "$wait" -gt 0 ]]; then
    echo "$IMAGE is unavailable. Trying again in $wait seconds."
    sleep "$wait"
  fi
  docker pull --quiet "$IMAGE" || continue
  status=0
  docker run --rm -v "$PWD:/work:ro" "$IMAGE" \
    bash /work/packaging/linux/native/check_package.sh "${ARGUMENTS[@]}" || status=$?
  [[ "$status" -eq "$UNAVAILABLE" ]] || exit "$status"
done

echo "::warning title=Not checked on $IMAGE::The servers of $IMAGE are unavailable, so the packages were not checked on it."
echo 'unavailable=true' >> "${GITHUB_OUTPUT:-/dev/stdout}"
