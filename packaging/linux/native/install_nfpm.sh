#!/usr/bin/env bash
# Downloads nFPM, which makes the deb and the rpm, into a folder.
#
# Usage: install_nfpm.sh <folder>
set -euo pipefail

VERSION=2.49.2
SHA256=494554fc9105c0bcea5c5e8e6cb9b4ac155ff5b22f27501c9e9e8d8803ca1c15
FOLDER="${1:?Usage: install_nfpm.sh <folder>}"

DOWNLOAD="$(mktemp -d)"
trap 'rm -rf "$DOWNLOAD"' EXIT
curl -fsSL -o "$DOWNLOAD/nfpm.tar.gz" \
  "https://github.com/goreleaser/nfpm/releases/download/v$VERSION/nfpm_${VERSION}_Linux_x86_64.tar.gz"
echo "$SHA256  $DOWNLOAD/nfpm.tar.gz" | sha256sum --check --quiet
tar -xzf "$DOWNLOAD/nfpm.tar.gz" -C "$DOWNLOAD" nfpm
install -Dm755 "$DOWNLOAD/nfpm" -t "$FOLDER"
