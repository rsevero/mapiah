#!/usr/bin/env bash
# Downloads nFPM, which makes the deb and the rpm, into a folder.
#
# Usage: install_nfpm.sh <folder>
set -euo pipefail

VERSION=2.49.2
case "$(uname -m)" in
  x86_64)
    ARCH=x86_64
    SHA256=494554fc9105c0bcea5c5e8e6cb9b4ac155ff5b22f27501c9e9e8d8803ca1c15
    ;;
  aarch64)
    ARCH=arm64
    SHA256=c8fbda66464c76d0dff238ac6edbca5d818c14b333a10611f7dd9a492b7cefde
    ;;
  *)
    echo "No nFPM for $(uname -m)" >&2
    exit 1
    ;;
esac
FOLDER="${1:?Usage: install_nfpm.sh <folder>}"

DOWNLOAD="$(mktemp -d)"
trap 'rm -rf "$DOWNLOAD"' EXIT
curl -fsSL -o "$DOWNLOAD/nfpm.tar.gz" \
  "https://github.com/goreleaser/nfpm/releases/download/v$VERSION/nfpm_${VERSION}_Linux_$ARCH.tar.gz"
echo "$SHA256  $DOWNLOAD/nfpm.tar.gz" | sha256sum --check --quiet
tar -xzf "$DOWNLOAD/nfpm.tar.gz" -C "$DOWNLOAD" nfpm
install -Dm755 "$DOWNLOAD/nfpm" -t "$FOLDER"
