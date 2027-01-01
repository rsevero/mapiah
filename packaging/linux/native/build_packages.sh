#!/usr/bin/env bash
# Makes the deb, the rpm and the tar.xz of Mapiah from one Linux release build, made
# without --dart-define=isAppImage or isFlatpak. See
# docs/plans/2026-12-24-deb-rpm-packages.md.
#
# With --multiwindow, makes those of the experimental Mapiah Multiwindow, from
# a build with `--flavor multiwindow`. They install next to Mapiah's, so their
# folder, command, menu entry and icons have names of their own, and they
# leave the Therion file types to Mapiah.
#
# The tar.xz has only the program, to extract anywhere and run: no menu entry,
# icons or file types.
#
# Usage: build_packages.sh [--multiwindow] <bundle> <version> <output folder>
#   e.g. build_packages.sh build/linux/x64/release/bundle 1.8.0 build/packages
#
# Needs nfpm (install_nfpm.sh) and patchelf on the PATH. The bundle itself
# isn't changed. The packages are for the architecture of the computer that
# makes them, the only one Flutter builds for there.
set -euo pipefail

# The names of the architecture in a deb, which nFPM also takes, and in an
# rpm and the tar.xz.
case "$(uname -m)" in
  x86_64)
    DEB_ARCH=amd64
    RPM_ARCH=x86_64
    ;;
  aarch64)
    DEB_ARCH=arm64
    RPM_ARCH=aarch64
    ;;
  *)
    echo "No packages for $(uname -m)" >&2
    exit 1
    ;;
esac

# NAME is the package, its folder in /usr/lib and its command.
NAME=mapiah
APP_ID=org.mapiah.mapiah
FILE_PREFIX=Mapiah-
SUMMARY='User friendly Therion map editor'
DESCRIPTION='Mapiah is a graphical interface for cave mapping with Therion.'
MULTIWINDOW=false
if [[ "${1:-}" == --multiwindow ]]; then
  shift
  MULTIWINDOW=true
  NAME=mapiah-multiwindow
  APP_ID=org.mapiah.mapiah_multiwindow
  FILE_PREFIX=Mapiah-multiwindow-
  SUMMARY='User friendly Therion map editor, with several windows (experimental)'
  DESCRIPTION='Experimental version of Mapiah that shows file tabs in windows of their own.'
fi

BUNDLE="$(realpath "${1:?Usage: build_packages.sh [--multiwindow] <bundle> <version> <output folder>}")"
export MAPIAH_VERSION="${2:?Missing version}"
mkdir -p "${3:?Missing output folder}"
OUTPUT="$(realpath "$3")"
HERE="$(dirname "$(realpath "$0")")"
ROOT="$(realpath "$HERE/../../..")"
# The files both are made from.
SOURCE_DESKTOP="$ROOT/packaging/linux/flatpak/org.mapiah.mapiah.desktop"
SOURCE_METAINFO="$ROOT/packaging/linux/org.mapiah.mapiah.metainfo.xml"
SOURCE_MIME="$ROOT/packaging/linux/org.mapiah.mapiah.mime.xml"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp -r "$BUNDLE" "$STAGE/bundle"

# It needs Java's libjvm.so, which the packages don't ask for.
if [[ -e "$STAGE/bundle/lib/libdartjni.so" ]]; then
  echo "The build has libdartjni.so: see linux/CMakeLists.txt" >&2
  exit 1
fi

# The plugins look for their libraries in the folder where they were built.
for library in "$STAGE"/bundle/lib/*_plugin.so; do
  patchelf --set-rpath '$ORIGIN' "$library"
done
for file in "$STAGE/bundle/mapiah" "$STAGE"/bundle/lib/*.so; do
  RUN_PATH="$(patchelf --print-rpath "$file")"
  if [[ -n "$RUN_PATH" && "$RUN_PATH" != '$ORIGIN' && "$RUN_PATH" != '$ORIGIN/lib' ]]; then
    echo "$(basename "$file") looks for libraries in $RUN_PATH" >&2
    exit 1
  fi
done

DESKTOP="$STAGE/share/applications/$APP_ID.desktop"
METAINFO="$STAGE/share/metainfo/$APP_ID.metainfo.xml"
install -Dm644 "$SOURCE_DESKTOP" "$DESKTOP"
install -Dm644 "$SOURCE_METAINFO" "$METAINFO"
sed -e "s/@ARCH@/$DEB_ARCH/" -e "s/@NAME@/$NAME/g" -e "s/@APP_ID@/$APP_ID/g" -e "s/@SUMMARY@/$SUMMARY/" \
  -e "s/@DESCRIPTION@/$DESCRIPTION/" "$HERE/nfpm.yaml" > "$STAGE/nfpm.yaml"
if [[ "$MULTIWINDOW" == true ]]; then
  # The same changes as in make_multiwindow_manifest.sh, for the Flatpak, and
  # the command.
  sed -i -e 's/^Name=Mapiah$/Name=Mapiah Multiwindow/' \
    -e 's/^Exec=mapiah /Exec=mapiah-multiwindow /' \
    -e 's/rg\.mapiah\.mapiah$/&_multiwindow/' -e '/^MimeType=/d' "$DESKTOP"
  sed -i -e 's/org\.mapiah\.mapiah/&_multiwindow/g' \
    -e 's|<name>Mapiah</name>|<name>Mapiah Multiwindow</name>|' \
    -e '/<provides>/,/<\/provides>/d' "$METAINFO"
  sed -i '/share\/mime\//d' "$STAGE/nfpm.yaml"
  # A changed source file must not give Mapiah Multiwindow Mapiah's names.
  for line in 'Name=Mapiah Multiwindow' 'Exec=mapiah-multiwindow %F' \
    "Icon=$APP_ID" "StartupWMClass=${APP_ID^}"; do
    if ! grep -qxF "$line" "$DESKTOP"; then
      echo "$(basename "$SOURCE_DESKTOP") changed: '$line' is missing" >&2
      exit 1
    fi
  done
else
  install -Dm644 "$SOURCE_MIME" "$STAGE/share/mime/packages/$APP_ID.xml"
fi
for size in 16 32 48 64 128 256 512; do
  install -Dm644 "$ROOT/assets/icons/m-${size}x$size.png" \
    "$STAGE/share/icons/hicolor/${size}x$size/apps/$APP_ID.png"
done
install -Dm644 "$HERE/copyright" "$ROOT/LICENSE.md" -t "$STAGE"
find "$STAGE/bundle" -type d -exec chmod 755 {} +
find "$STAGE/bundle" -type f -exec chmod 644 {} +
chmod 755 "$STAGE/bundle/mapiah"

cd "$STAGE"
# Mapiah's check for new versions looks for these names on the release page,
# and Mapiah reads data/package: keep them in step with
# mpMapiahReleaseAsset* and mpLinuxPackageMarker* in
# lib/src/constants/mp_constants.dart.
printf 'deb\n' > bundle/data/package
nfpm package --config nfpm.yaml --packager deb \
  --target "$OUTPUT/$FILE_PREFIX$MAPIAH_VERSION-linux-$DEB_ARCH.deb"
printf 'rpm\n' > bundle/data/package
nfpm package --config nfpm.yaml --packager rpm \
  --target "$OUTPUT/$FILE_PREFIX$MAPIAH_VERSION-linux-$RPM_ARCH.rpm"

# Everything in one folder, named after the file.
printf 'tarball\n' > bundle/data/package
cp LICENSE.md bundle/
TARBALL_FOLDER="$FILE_PREFIX$MAPIAH_VERSION-linux-$RPM_ARCH"
mv bundle "$TARBALL_FOLDER"
tar --owner=0 --group=0 --numeric-owner \
  -cJf "$OUTPUT/$FILE_PREFIX$MAPIAH_VERSION-linux-$RPM_ARCH.tar.xz" "$TARBALL_FOLDER"
