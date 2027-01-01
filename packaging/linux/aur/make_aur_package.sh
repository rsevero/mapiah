#!/usr/bin/env bash
# Makes the files of the AUR package mapiah-bin, PKGBUILD and .SRCINFO, which
# installs the deb of a release. With --multiwindow, makes those of
# mapiah-multiwindow-bin, the experimental Mapiah Multiwindow, which installs
# next to it.
#
# Usage: make_aur_package.sh [--multiwindow] <version> <output folder> [deb] [release]
#   e.g. make_aur_package.sh 1.8.0 ~/devel/aur/mapiah-bin
#        make_aur_package.sh --multiwindow 1.8.0 ~/devel/aur/mapiah-multiwindow-bin
#
# Without a deb, it downloads the one of the GitHub release, to read its
# checksum. With one, it uses that file instead: for trying the package before
# a release, with `makepkg` in the output folder. <release> is Arch's pkgrel,
# 1 by default: raise it to change the package of the same Mapiah version.
#
# Needs makepkg, so it runs on Arch Linux and the distributions based on it.
set -euo pipefail

NAME=mapiah
FILE_PREFIX=Mapiah-
DESCRIPTION='User friendly graphical interface for cave mapping with Therion'
if [[ "${1:-}" == --multiwindow ]]; then
  shift
  NAME=mapiah-multiwindow
  FILE_PREFIX=Mapiah-multiwindow-
  DESCRIPTION+=', with several windows (experimental)'
fi

VERSION="${1:?Usage: make_aur_package.sh [--multiwindow] <version> <output folder> [deb] [release]}"
OUTPUT="${2:?Missing output folder}"
DEB="${3:-}"
RELEASE="${4:-1}"
if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "The version must be like 1.8.0: $VERSION" >&2
  exit 1
fi

HERE="$(dirname "$(realpath "$0")")"
DEB_NAME="$FILE_PREFIX$VERSION-linux-amd64.deb"
mkdir -p "$OUTPUT"

if [[ -n "$DEB" ]]; then
  # makepkg uses a file already there instead of downloading it.
  cp "$DEB" "$OUTPUT/$DEB_NAME"
else
  curl -fL --progress-bar -o "$OUTPUT/$DEB_NAME" \
    "https://github.com/rsevero/mapiah/releases/download/v$VERSION/$DEB_NAME"
fi
SHA256="$(sha256sum "$OUTPUT/$DEB_NAME" | cut -d ' ' -f 1)"

sed -e "s/@VERSION@/$VERSION/" -e "s/@RELEASE@/$RELEASE/" -e "s/@SHA256@/$SHA256/" \
  -e "s/@NAME@/$NAME/g" -e "s/@FILE_PREFIX@/$FILE_PREFIX/" -e "s/@DESCRIPTION@/$DESCRIPTION/" \
  "$HERE/PKGBUILD.in" > "$OUTPUT/PKGBUILD"
cd "$OUTPUT"
makepkg --printsrcinfo > .SRCINFO
echo "PKGBUILD and .SRCINFO of $NAME-bin $VERSION-$RELEASE are in $PWD"
