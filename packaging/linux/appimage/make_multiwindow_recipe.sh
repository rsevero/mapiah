#!/usr/bin/env bash
# Writes AppImageBuilder-multiwindow.yml, the appimage-builder recipe of the
# experimental Mapiah Multiwindow build, from AppImageBuilder.yml, so the two
# recipes can't drift apart. The Multiwindow one:
#   * packs the Multiwindow bundle (build/linux/x64/multiwindow/release/bundle,
#     from `flutter build linux --release --flavor multiwindow`);
#   * is named Mapiah-multiwindow, so appimage-builder writes
#     Mapiah-multiwindow-<version>-x86_64.AppImage;
#   * shows "Mapiah Multiwindow" in the menus and software centers (the name in
#     the .desktop and metainfo files).
# Each change must apply exactly once: if AppImageBuilder.yml changes so one
# doesn't, this fails instead of writing a wrong recipe.
#
# Usage, from the repository root, after setting the version in
# AppImageBuilder.yml: packaging/linux/appimage/make_multiwindow_recipe.sh
# See docs/plans/2026-12-11-detachable-tabs-phase3a-multiwindow-build.md.
set -euo pipefail

SOURCE="AppImageBuilder.yml"
TARGET="AppImageBuilder-multiwindow.yml"

BUNDLE_FROM='  cp -r build/linux/x64/release/bundle AppDir'
BUNDLE_TO='  cp -r build/linux/x64/multiwindow/release/bundle AppDir'
NAME_FROM='    name: Mapiah'
NAME_TO='    name: Mapiah-multiwindow'
DESKTOP_FROM='  cp packaging/linux/appimage/org.mapiah.mapiah.desktop AppDir/usr/share/applications'
DESKTOP_TO="  sed 's/^Name=Mapiah\$/Name=Mapiah Multiwindow/' packaging/linux/appimage/org.mapiah.mapiah.desktop > AppDir/usr/share/applications/org.mapiah.mapiah.desktop"
METAINFO_FROM='  cp packaging/linux/org.mapiah.mapiah.metainfo.xml AppDir/usr/share/metainfo'
METAINFO_TO="  sed 's|<name>Mapiah</name>|<name>Mapiah Multiwindow</name>|' packaging/linux/org.mapiah.mapiah.metainfo.xml > AppDir/usr/share/metainfo/org.mapiah.mapiah.metainfo.xml"

python3 -I - "$SOURCE" "$TARGET" \
  "$BUNDLE_FROM" "$BUNDLE_TO" \
  "$NAME_FROM" "$NAME_TO" \
  "$DESKTOP_FROM" "$DESKTOP_TO" \
  "$METAINFO_FROM" "$METAINFO_TO" <<'PYTHON'
import sys

source, target, *pairs = sys.argv[1:]
lines = open(source, encoding="utf-8").read().split("\n")

for old, new in zip(pairs[0::2], pairs[1::2]):
    found = [i for i, line in enumerate(lines) if line == old]
    if len(found) != 1:
        sys.exit(f"{source}: expected 1 line {old!r}, found {len(found)}")
    lines[found[0]] = new

open(target, "w", encoding="utf-8").write("\n".join(lines))
print(f"Wrote {target}")
PYTHON
