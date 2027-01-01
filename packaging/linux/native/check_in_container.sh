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
# When the host has Xvfb, its display is offered to the container, for the
# distributions that have no Xvfb (see start_display in check_package.sh).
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

DISPLAY_ARGUMENTS=()
if command -v Xvfb > /dev/null; then
  # Xvfb picks a free display and writes its number once it is ready. Without
  # MIT-SHM, as the container doesn't share the memory of the host, and with
  # -ac, as its user isn't the one of the host.
  exec 3< <(exec Xvfb -displayfd 1 -ac -extension MIT-SHM -screen 0 1280x800x24 2> /dev/null)
  DISPLAY_PROCESS=$!
  trap 'kill "$DISPLAY_PROCESS" 2> /dev/null || true' EXIT
  if read -r -t 10 -u 3 number; then
    # Not in /tmp/.X11-unix, where the Xvfb of the container puts its own.
    DISPLAY_ARGUMENTS=(-v "/tmp/.X11-unix/X$number:/host-display")
  else
    echo "::warning::The Xvfb of the host didn't start."
  fi
fi

for wait in "${WAITS[@]}"; do
  if [[ "$wait" -gt 0 ]]; then
    echo "$IMAGE is unavailable. Trying again in $wait seconds."
    sleep "$wait"
  fi
  docker pull --quiet "$IMAGE" || continue
  status=0
  docker run --rm -v "$PWD:/work:ro" "${DISPLAY_ARGUMENTS[@]}" "$IMAGE" \
    bash /work/packaging/linux/native/check_package.sh "${ARGUMENTS[@]}" || status=$?
  [[ "$status" -eq "$UNAVAILABLE" ]] || exit "$status"
done

echo "::warning title=Not checked on $IMAGE::The servers of $IMAGE are unavailable, so the packages were not checked on it."
echo 'unavailable=true' >> "${GITHUB_OUTPUT:-/dev/stdout}"
