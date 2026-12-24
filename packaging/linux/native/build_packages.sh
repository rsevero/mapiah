#!/usr/bin/env bash
# Makes the deb and the rpm of Mapiah from one Linux release build, made
# without --dart-define=isAppImage or isFlatpak. See
# docs/plans/2026-12-24-deb-rpm-packages.md.
#
# Usage: build_packages.sh <bundle> <version> <output folder>
#   e.g. build_packages.sh build/linux/x64/release/bundle 1.8.0 build/packages
#
# Needs nfpm (install_nfpm.sh) and patchelf on the PATH. The bundle itself
# isn't changed.
set -euo pipefail

BUNDLE="$(realpath "${1:?Usage: build_packages.sh <bundle> <version> <output folder>}")"
export MAPIAH_VERSION="${2:?Missing version}"
mkdir -p "${3:?Missing output folder}"
OUTPUT="$(realpath "$3")"
HERE="$(dirname "$(realpath "$0")")"
ROOT="$(realpath "$HERE/../../..")"
APP_ID=org.mapiah.mapiah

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

install -Dm644 "$ROOT/packaging/linux/flatpak/$APP_ID.desktop" -t "$STAGE/share/applications"
install -Dm644 "$ROOT/packaging/linux/$APP_ID.metainfo.xml" -t "$STAGE/share/metainfo"
install -Dm644 "$ROOT/packaging/linux/$APP_ID.mime.xml" "$STAGE/share/mime/packages/$APP_ID.xml"
for size in 16 32 64 128 256 512; do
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
nfpm package --config "$HERE/nfpm.yaml" --packager deb \
  --target "$OUTPUT/Mapiah-$MAPIAH_VERSION-linux-amd64.deb"
printf 'rpm\n' > bundle/data/package
nfpm package --config "$HERE/nfpm.yaml" --packager rpm \
  --target "$OUTPUT/Mapiah-$MAPIAH_VERSION-linux-x86_64.rpm"
