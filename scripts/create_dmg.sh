#!/usr/bin/env bash
# Packs a built macOS app into a DMG with appdmg: the app and an Applications
# link, with Mapiah's icon as the volume icon. Shared by the regular and the
# Multiwindow builds, in .github/workflows/macos.yml and codemagic.yaml.
#
# Usage: scripts/create_dmg.sh <app> <dmg> [title]
#   app    the built app, e.g. build/macos/Build/Products/Release/Mapiah.app
#   dmg    the DMG to write, e.g. build/macos/Mapiah-v1.6.0-macOS-universal.dmg
#   title  the volume's name (default: the app's name)
#
# Needs appdmg (npm install -g appdmg). The app isn't changed: anything added
# to it after Xcode signed it would break its signature.
set -euo pipefail

APP_PATH="${1:?Usage: create_dmg.sh <app> <dmg> [title]}"
DMG_PATH="${2:?Usage: create_dmg.sh <app> <dmg> [title]}"
TITLE="${3:-$(basename "$APP_PATH" .app)}"

if [ ! -d "$APP_PATH" ]; then
  echo "ERROR: Expected app not found at $APP_PATH"
  ls -la "$(dirname "$APP_PATH")" || true
  exit 1
fi
echo "Using app bundle: $APP_PATH"

EXE="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$APP_PATH/Contents/Info.plist")"
echo "== Architectures =="
ARCHS="$(lipo -archs "$APP_PATH/Contents/MacOS/$EXE")"
echo "$ARCHS"
# The DMG is published as universal, for Intel and Apple silicon Macs.
for arch in x86_64 arm64; do
  if [[ " $ARCHS " != *" $arch "* ]]; then
    echo "ERROR: The app isn't universal: it has no $arch code, only: $ARCHS"
    exit 1
  fi
done

# appdmg expects an .icns for the DMG/volume icon (PNG won't work reliably in
# Finder).
ICONSET_DIR="build/dmg_icon.iconset"
ICNS_PATH="build/dmg_icon.icns"
ICON_SRC="macos/Runner/Assets.xcassets/AppIcon.appiconset"
rm -rf "$ICONSET_DIR" "$ICNS_PATH"
mkdir -p "$ICONSET_DIR"

cp "$ICON_SRC/m-16x16.png" "$ICONSET_DIR/icon_16x16.png"
cp "$ICON_SRC/m-32x32.png" "$ICONSET_DIR/icon_16x16@2x.png"
cp "$ICON_SRC/m-32x32.png" "$ICONSET_DIR/icon_32x32.png"
cp "$ICON_SRC/m-64x64.png" "$ICONSET_DIR/icon_32x32@2x.png"
cp "$ICON_SRC/m-128x128.png" "$ICONSET_DIR/icon_128x128.png"
cp "$ICON_SRC/m-256x256.png" "$ICONSET_DIR/icon_128x128@2x.png"
cp "$ICON_SRC/m-256x256.png" "$ICONSET_DIR/icon_256x256.png"
cp "$ICON_SRC/m-512x512.png" "$ICONSET_DIR/icon_256x256@2x.png"
cp "$ICON_SRC/m-512x512.png" "$ICONSET_DIR/icon_512x512.png"
cp "$ICON_SRC/m-1024x1024.png" "$ICONSET_DIR/icon_512x512@2x.png"

iconutil -c icns "$ICONSET_DIR" -o "$ICNS_PATH"

# Xcode builds the app icon from macos/Runner/Assets.xcassets into Assets.car.
RESOURCES="$APP_PATH/Contents/Resources"
# Not piped into grep -q: it stops reading at the first match, which makes
# assetutil, and with pipefail the whole check, fail.
ASSETS_INFO="$(assetutil --info "$RESOURCES/Assets.car")"
if ! grep -Eq '"Name" *: *"AppIcon"' <<< "$ASSETS_INFO"; then
  echo "ERROR: The app icon is missing from $RESOURCES/Assets.car"
  exit 1
fi
echo "CFBundleIconFile=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIconFile' "$APP_PATH/Contents/Info.plist" 2>&1)"
echo "CFBundleIconName=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIconName' "$APP_PATH/Contents/Info.plist" 2>&1)"
codesign --verify --deep --strict --verbose=2 "$APP_PATH"

# appdmg reads its layout from a JSON file; the paths are the app's and the
# icon's, so one file per DMG. They are absolute, since appdmg resolves relative
# ones from the JSON file's folder, not from the current one.
SPEC="build/appdmg-$(basename "$DMG_PATH" .dmg).json"
python3 -I - "$SPEC" "$TITLE" "$ICNS_PATH" "$APP_PATH" <<'PYTHON'
import json, os, sys

spec, title, icon, app = sys.argv[1:]
json.dump(
    {
        "title": title,
        "icon": os.path.abspath(icon),
        "contents": [
            {"x": 130, "y": 220, "type": "file", "path": os.path.abspath(app)},
            {"x": 410, "y": 220, "type": "link", "path": "/Applications"},
        ],
    },
    open(spec, "w"),
    indent=2,
)
PYTHON

mkdir -p "$(dirname "$DMG_PATH")"
appdmg "$SPEC" "$DMG_PATH"
