#!/usr/bin/env bash
# Checks the deb or the rpm in a clean container of a distribution, as root:
# it installs, no library is missing, the file types and the menu entry are
# in place, Mapiah starts and keeps running, and it uninstalls. It changes the
# system it runs in: use it only in a container.
#
# Usage: check_package.sh <package>
set -euo pipefail

PACKAGE="$(realpath "${1:?Usage: check_package.sh <package>}")"
# How long Mapiah must keep running.
SECONDS_RUNNING=15
. /etc/os-release
echo "== $PRETTY_NAME: $(basename "$PACKAGE") =="

# DISPLAY_PACKAGES has only the virtual display and the software drivers: a
# library Mapiah needs must come with its package, or this check would hide
# that it is missing.
if command -v apt-get > /dev/null; then
  export DEBIAN_FRONTEND=noninteractive
  add() { apt-get install -y -qq --no-install-recommends "$@" > /dev/null; }
  remove() { apt-get remove -y -qq "$@" > /dev/null; }
  apt-get update -qq
  DISPLAY_PACKAGES=(xvfb libgl1-mesa-dri)
elif command -v zypper > /dev/null; then
  add() { zypper --non-interactive --no-gpg-checks install --no-recommends --allow-unsigned-rpm "$@" > /dev/null; }
  remove() { zypper --non-interactive remove "$@" > /dev/null; }
  DISPLAY_PACKAGES=(xorg-x11-server-Xvfb Mesa-dri findutils)
else
  add() { dnf install -y -q --nogpgcheck --setopt=install_weak_deps=False "$@" > /dev/null; }
  remove() { dnf remove -y -q "$@" > /dev/null; }
  DISPLAY_PACKAGES=(xorg-x11-server-Xvfb mesa-dri-drivers findutils)
fi

add "$PACKAGE"
echo "Installed."

[[ "$(readlink -f /usr/bin/mapiah)" == /usr/lib/mapiah/mapiah ]]
[[ -s /usr/share/applications/org.mapiah.mapiah.desktop ]]
for type in th th2 thconfig; do
  if [[ ! -s /usr/share/mime/text/x-therion-$type.xml ]]; then
    echo "The file type of .$type files isn't registered" >&2
    exit 1
  fi
done
if MISSING="$(ldd /usr/lib/mapiah/mapiah /usr/lib/mapiah/lib/*.so 2>&1 | grep -E 'not found')"; then
  echo "$MISSING" >&2
  exit 1
fi
echo "File types registered, no library missing."

if add "${DISPLAY_PACKAGES[@]}" 2> /dev/null; then
  HOME="$(mktemp -d)"
  export HOME LIBGL_ALWAYS_SOFTWARE=1 GDK_BACKEND=x11
  unset WAYLAND_DISPLAY XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME
  # Xvfb picks a free display and writes its number once it is ready.
  Xvfb -displayfd 3 -screen 0 1280x800x24 3> /tmp/display > /dev/null 2>&1 &
  DISPLAY_PROCESS=$!
  for _ in {1..20}; do
    [[ -s /tmp/display ]] && break
    sleep 0.5
  done
  DISPLAY=":$(cat /tmp/display)"
  export DISPLAY
  STATUS=0
  timeout "$SECONDS_RUNNING" mapiah > /tmp/mapiah.log 2>&1 || STATUS=$?
  kill "$DISPLAY_PROCESS"
  # 124: still running when the time was up. The files show that Mapiah's own
  # code ran, not just its window.
  FILES="$(find "$HOME" -path '*org.mapiah.mapiah*' | head -n 5)"
  if [[ "$STATUS" -ne 124 || -z "$FILES" ]] || grep -E 'Unhandled Exception|error while loading' /tmp/mapiah.log; then
    echo "Mapiah didn't start: status $STATUS" >&2
    cat /tmp/mapiah.log >&2
    exit 1
  fi
  echo "Started, and still running after $SECONDS_RUNNING seconds."
else
  # RHEL 10 and its clones have no Xvfb.
  echo "::warning::$PRETTY_NAME has no Xvfb: not started."
fi

remove mapiah
LEFT="$(find /usr -iname '*mapiah*')"
if [[ -n "$LEFT" ]]; then
  echo "Left after uninstalling:" >&2
  echo "$LEFT" >&2
  exit 1
fi
echo "Uninstalled."
