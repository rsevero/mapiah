#!/usr/bin/env bash
# Makes the files of the AUR package mapiah-bin, PKGBUILD and .SRCINFO, which
# installs the deb of a release.
#
# Usage: make_aur_package.sh <version> <output folder> [deb] [release]
#   e.g. make_aur_package.sh 1.8.0 ~/devel/aur/mapiah-bin
#
# Without a deb, it downloads the one of the GitHub release, to read its
# checksum. With one, it uses that file instead: for trying the package before
# a release, with `makepkg` in the output folder. <release> is Arch's pkgrel,
# 1 by default: raise it to change the package of the same Mapiah version.
#
# Needs makepkg, so it runs on Arch Linux and the distributions based on it.
set -euo pipefail

VERSION="${1:?Usage: make_aur_package.sh <version> <output folder> [deb] [release]}"
OUTPUT="${2:?Missing output folder}"
DEB="${3:-}"
RELEASE="${4:-1}"
if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "The version must be like 1.8.0: $VERSION" >&2
  exit 1
fi

HERE="$(dirname "$(realpath "$0")")"
NAME="Mapiah-$VERSION-linux-amd64.deb"
mkdir -p "$OUTPUT"

if [[ -n "$DEB" ]]; then
  # makepkg uses a file already there instead of downloading it.
  cp "$DEB" "$OUTPUT/$NAME"
else
  curl -fL --progress-bar -o "$OUTPUT/$NAME" \
    "https://github.com/rsevero/mapiah/releases/download/v$VERSION/$NAME"
fi
SHA256="$(sha256sum "$OUTPUT/$NAME" | cut -d ' ' -f 1)"

sed -e "s/@VERSION@/$VERSION/" -e "s/@RELEASE@/$RELEASE/" -e "s/@SHA256@/$SHA256/" \
  "$HERE/PKGBUILD.in" > "$OUTPUT/PKGBUILD"
cd "$OUTPUT"
makepkg --printsrcinfo > .SRCINFO
echo "PKGBUILD and .SRCINFO of mapiah-bin $VERSION-$RELEASE are in $PWD"
