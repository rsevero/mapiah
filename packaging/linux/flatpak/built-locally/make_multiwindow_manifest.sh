#!/usr/bin/env bash
# Writes org.mapiah.mapiah_multiwindow.yml, the Flatpak manifest of the
# experimental Mapiah Multiwindow build, from org.mapiah.mapiah.yml, so the
# two manifests can't drift apart. The Multiwindow one:
#   * has an app ID of its own, so both Flatpaks can be installed together;
#   * builds the `multiwindow` flavor, with the Flutter version given;
#   * shows "Mapiah Multiwindow" in the menus;
#   * leaves the Therion file types to Mapiah.
# Each change must apply to the expected number of lines: if the manifest
# changes so one doesn't, this fails instead of writing a wrong manifest.
#
# Usage: make_multiwindow_manifest.sh <flutter version>
# See docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md.
set -euo pipefail

FLUTTER="$1"
cd "$(dirname "$0")"

SOURCE="org.mapiah.mapiah.yml"
TARGET="org.mapiah.mapiah_multiwindow.yml"
ID="org.mapiah.mapiah_multiwindow"

TEMP="$(mktemp)"
trap 'rm -f "$TEMP"' EXIT
cp "$SOURCE" "$TEMP"

# change <expected lines> <basic regular expression> <sed command for them>
change() {
  local found
  found="$(grep -c -e "$2" "$TEMP" || true)"

  if [[ "$found" != "$1" ]]; then
    echo "$SOURCE: expected $1 line(s) with '$2', found $found" >&2
    exit 1
  fi

  sed -i "\\#$2#$3" "$TEMP"
}

METAINFO="mkdir -p /app/share/metainfo \\&\\& sed -e 's/org\\\\.mapiah\\\\.mapiah/\\&_multiwindow/g' -e 's|<name>Mapiah</name>|<name>Mapiah Multiwindow</name>|' -e '/<provides>/,/<\\\\/provides>/d' packaging/linux/org.mapiah.mapiah.metainfo.xml > /app/share/metainfo/$ID.metainfo.xml"
DESKTOP="mkdir -p /app/share/applications \\&\\& sed -e 's/^Name=Mapiah\$/Name=Mapiah Multiwindow/' -e 's/rg\\\\.mapiah\\\\.mapiah/\\&_multiwindow/' -e '/^MimeType=/d' packaging/linux/flatpak/org.mapiah.mapiah.desktop > /app/share/applications/$ID.desktop"

change 1 '^app-id: org\.mapiah\.mapiah$' "s#org.*#$ID#"
change 2 'BUNDLE_PATH: build/linux/[a-z0-9]*/release/bundle$' 's#/release/#/multiwindow/release/#'
change 1 '- flutter build linux --release ' 's#--release #--release --flavor multiwindow #'
change 1 '- install .*\.metainfo\.xml ' "s~- install.*~- $METAINFO~"
change 1 '- install .*\.desktop ' "s~- install.*~- $DESKTOP~"
change 1 '- install .*\.mime\.xml ' 'd'
change 6 '- install .*/apps/org\.mapiah\.mapiah\.png$' "s#org\\.mapiah\\.mapiah\\.png\$#$ID.png#"
change 1 '^        tag: [0-9.]*$' "s#tag: .*#tag: $FLUTTER#"

{
  echo "# Written by make_multiwindow_manifest.sh from $SOURCE: don't edit."
  cat "$TEMP"
} > "$TARGET"
echo "Wrote $TARGET"
