#!/usr/bin/env bash
# Checks the deb, the rpm or the Arch Linux package made for the AUR (see
# packaging/linux/aur/check_aur_package.sh) in a clean container of a distribution, as root:
# it installs, no library is missing, the file types and the menu entry are
# in place, Mapiah starts and keeps running, and it uninstalls. It changes the
# system it runs in: use it only in a container.
#
# Given two packages, Mapiah's and Mapiah Multiwindow's, checks only that they
# install next to each other, and that each one still starts once the other is
# uninstalled. Check each on its own first.
#
# With --tarball, also extracts the tar.xz and checks that it starts. This is
# done while the package is installed, as the package brings the libraries of
# the system that the tar.xz needs too.
#
# It first reads the repositories of the distribution, and ends with status 75
# if it can't: they are unavailable, and nothing was checked.
#
# Usage: check_package.sh [--tarball <tar.xz>] <package> [<package>]
set -euo pipefail

TARBALL=
if [[ "${1:-}" == --tarball ]]; then
  TARBALL="$(realpath "${2:?Missing tar.xz}")"
  shift 2
fi
FIRST="$(realpath "${1:?Usage: check_package.sh [--tarball <tar.xz>] <package> [<package>]}")"
SECOND="${2:+$(realpath "$2")}"
# How long Mapiah must keep running.
SECONDS_RUNNING=15
# The status for unavailable repositories, which check_in_container.sh knows.
UNAVAILABLE=75
# The socket of the display of the host, if check_in_container.sh offers it.
HOST_DISPLAY=/host-display
. /etc/os-release
echo "== $PRETTY_NAME: $(basename "$FIRST")${SECOND:+ and $(basename "$SECOND")} =="

# DISPLAY_PACKAGES has only the virtual display and the software drivers: a
# library Mapiah needs must come with its package, or this check would hide
# that it is missing. Xvfb comes first: start_display installs only the others
# when the distribution doesn't have it. TAR_PACKAGES has what extracts a tar.xz.
#
# refresh only reads the repositories, apart from installing: the package
# managers end with the same status for a server that fails and for a package
# that can't be installed.
if command -v apt-get > /dev/null; then
  export DEBIAN_FRONTEND=noninteractive
  add() { apt-get install -y -qq --no-install-recommends "$@" > /dev/null; }
  remove() { apt-get remove -y -qq "$@" > /dev/null; }
  # By default, apt-get only warns about a repository it can't read.
  refresh() { apt-get update -qq -o APT::Update::Error-Mode=any; }
  DISPLAY_PACKAGES=(xvfb libgl1-mesa-dri)
  TAR_PACKAGES=(tar xz-utils)
elif command -v pacman > /dev/null; then
  # Files are installed with -U, and packages of the distribution with -S. The
  # names of the AUR packages end in -bin.
  add() {
    if [[ -f "$1" ]]; then
      pacman -U --noconfirm "$@" > /dev/null
    else
      pacman -S --noconfirm --needed "$@" > /dev/null
    fi
  }
  remove() { pacman -R --noconfirm "$1-bin" > /dev/null; }
  # check_aur_package.sh has already done it.
  refresh() { :; }
  DISPLAY_PACKAGES=(xorg-server-xvfb mesa)
  TAR_PACKAGES=(tar xz)
elif command -v zypper > /dev/null; then
  add() { zypper --non-interactive --no-gpg-checks install --no-recommends --allow-unsigned-rpm "$@" > /dev/null; }
  remove() { zypper --non-interactive remove "$@" > /dev/null; }
  refresh() { zypper --non-interactive --no-gpg-checks refresh > /dev/null; }
  DISPLAY_PACKAGES=(xorg-x11-server-Xvfb Mesa-dri findutils)
  TAR_PACKAGES=(tar xz)
else
  add() { dnf install -y -q --nogpgcheck --setopt=install_weak_deps=False "$@" > /dev/null; }
  remove() { dnf remove -y -q "$@" > /dev/null; }
  refresh() { dnf makecache -q > /dev/null; }
  DISPLAY_PACKAGES=(xorg-x11-server-Xvfb mesa-dri-drivers findutils)
  TAR_PACKAGES=(tar xz)
fi

# The name of the package in a file, which is also its command and its folder.
name_of() {
  case "$(basename "$1")" in
    Mapiah-multiwindow-* | mapiah-multiwindow-bin-*) echo mapiah-multiwindow ;;
    *) echo mapiah ;;
  esac
}

app_id_of() {
  case "$1" in
    mapiah-multiwindow) echo org.mapiah.mapiah_multiwindow ;;
    *) echo org.mapiah.mapiah ;;
  esac
}

check_files() {
  local name="$1" type missing
  [[ "$(readlink -f "/usr/bin/$name")" == "/usr/lib/$name/mapiah" ]]
  [[ -s "/usr/share/applications/$(app_id_of "$name").desktop" ]]
  for type in th th2 thconfig; do
    # Mapiah Multiwindow leaves the file types to Mapiah.
    if [[ "$name" == mapiah && ! -s /usr/share/mime/text/x-therion-$type.xml ]]; then
      echo "The file type of .$type files isn't registered" >&2
      exit 1
    fi
  done
  if missing="$(ldd "/usr/lib/$name/mapiah" "/usr/lib/$name"/lib/*.so 2>&1 | grep -E 'not found')"; then
    echo "$missing" >&2
    exit 1
  fi
  echo "$name: files in place, no library missing."
}

# Whether there is a display to start Mapiah in: empty until it is known.
HAS_DISPLAY=
start_display() {
  export LIBGL_ALWAYS_SOFTWARE=1 GDK_BACKEND=x11
  unset WAYLAND_DISPLAY XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME
  if ! add "${DISPLAY_PACKAGES[@]}" 2> /dev/null; then
    # RHEL 10 and its clones have no Xvfb: use the one of the host.
    if [[ ! -S "$HOST_DISPLAY" ]]; then
      echo "::warning::$PRETTY_NAME has no Xvfb, nor has the host: not started."
      HAS_DISPLAY=false
      return
    fi
    add "${DISPLAY_PACKAGES[@]:1}"
    mkdir -p /tmp/.X11-unix
    ln -s "$HOST_DISPLAY" /tmp/.X11-unix/X99
    export DISPLAY=:99
    HAS_DISPLAY=true
    echo "$PRETTY_NAME has no Xvfb: using the one of the host."
    return
  fi
  HAS_DISPLAY=true
  # Xvfb picks a free display and writes its number once it is ready.
  Xvfb -displayfd 3 -screen 0 1280x800x24 3> /tmp/display > /dev/null 2>&1 &
  DISPLAY_PROCESS=$!
  trap 'kill "$DISPLAY_PROCESS"' EXIT
  for _ in {1..20}; do
    [[ -s /tmp/display ]] && break
    sleep 0.5
  done
  DISPLAY=":$(cat /tmp/display)"
  export DISPLAY
}

check_start() {
  local name="$1" status=0 files
  [[ -n "$HAS_DISPLAY" ]] || start_display
  [[ "$HAS_DISPLAY" == true ]] || return 0
  HOME="$(mktemp -d)"
  export HOME
  timeout "$SECONDS_RUNNING" "$name" > /tmp/mapiah.log 2>&1 || status=$?
  # 124: still running when the time was up. The files show that Mapiah's own
  # code ran, not just its window.
  files="$(find "$HOME" -path '*org.mapiah.mapiah*' | head -n 5)"
  if [[ "$status" -ne 124 || -z "$files" ]] || grep -E 'Unhandled Exception|error while loading' /tmp/mapiah.log; then
    echo "$name didn't start: status $status" >&2
    cat /tmp/mapiah.log >&2
    exit 1
  fi
  echo "$name: started, and still running after $SECONDS_RUNNING seconds."
}

check_tarball() {
  local folder missing
  add "${TAR_PACKAGES[@]}"
  folder="$(mktemp -d)"
  tar -xJf "$TARBALL" -C "$folder"
  folder="$folder/$(basename "$TARBALL" .tar.xz)"
  [[ "$(cat "$folder/data/package")" == tarball ]]
  [[ -s "$folder/LICENSE.md" ]]
  if missing="$(ldd "$folder/mapiah" "$folder"/lib/*.so 2>&1 | grep -E 'not found')"; then
    echo "$missing" >&2
    exit 1
  fi
  echo "$(basename "$TARBALL"): extracted, no library missing."
  check_start "$folder/mapiah"
}

check_nothing_left() {
  local left
  left="$(find /usr -iname '*mapiah*')"
  if [[ -n "$left" ]]; then
    echo "Left after uninstalling:" >&2
    echo "$left" >&2
    exit 1
  fi
  echo "Uninstalled, nothing left."
}

# Uninstalls the first of the two packages and checks the other.
check_other_stays() {
  remove "$(name_of "$1")"
  echo "$(name_of "$1") uninstalled."
  check_files "$(name_of "$2")"
  check_start "$(name_of "$2")"
}

if ! refresh; then
  echo "The repositories of $PRETTY_NAME are unavailable: nothing checked." >&2
  exit "$UNAVAILABLE"
fi
add "$FIRST"
echo "Installed."
if [[ -z "$SECOND" ]]; then
  check_files "$(name_of "$FIRST")"
  check_start "$(name_of "$FIRST")"
  [[ -z "$TARBALL" ]] || check_tarball
  remove "$(name_of "$FIRST")"
else
  add "$SECOND"
  check_files "$(name_of "$FIRST")"
  check_files "$(name_of "$SECOND")"
  check_other_stays "$FIRST" "$SECOND"
  add "$FIRST"
  check_other_stays "$SECOND" "$FIRST"
  remove "$(name_of "$FIRST")"
fi
check_nothing_left
