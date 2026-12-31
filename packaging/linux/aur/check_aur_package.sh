#!/usr/bin/env bash
# Makes an AUR package from a deb and checks it in a clean container of Arch
# Linux, as root: it installs, starts and uninstalls (see
# packaging/linux/native/check_package.sh). Then it writes the two files to
# publish, PKGBUILD and .SRCINFO, to the output folder. It changes the system
# it runs in: use it only in a container of the image archlinux:base-devel.
#
# Usage: check_aur_package.sh [--multiwindow] <version> <deb> <output folder>
set -euo pipefail

USAGE='Usage: check_aur_package.sh [--multiwindow] <version> <deb> <output folder>'
OPTIONS=()
if [[ "${1:-}" == --multiwindow ]]; then
  OPTIONS=(--multiwindow)
  shift
fi
VERSION="${1:?$USAGE}"
DEB="$(realpath "${2:?$USAGE}")"
OUTPUT="$(realpath "${3:?$USAGE}")"
HERE="$(dirname "$(realpath "$0")")"

pacman -Syu --noconfirm > /dev/null

# makepkg refuses to run as root.
useradd --create-home builder
BUILD=/home/builder/package
as_builder() { runuser -u builder -- "$@"; }
as_builder "$HERE/make_aur_package.sh" "${OPTIONS[@]}" "$VERSION" "$BUILD" "$DEB"
# --nodeps: the package is only repacked here. Installing it below brings what
# it depends on.
as_builder env --chdir="$BUILD" PKGEXT=.pkg.tar.zst makepkg --nodeps

"$HERE/../native/check_package.sh" "$BUILD"/*.pkg.tar.zst

cp "$BUILD/PKGBUILD" "$BUILD/.SRCINFO" "$OUTPUT/"
