#!/usr/bin/env bash
# Publishes PKGBUILD and .SRCINFO, made by make_aur_package.sh, to the AUR.
# Does nothing when the AUR already has them, and refuses to replace a newer
# version. Used by .github/workflows/linux.yml.
#
# Usage, with the private SSH key, without a passphrase, in
# AUR_SSH_PRIVATE_KEY:
#   publish_aur_package.sh <package> <folder with the two files>
#   e.g. publish_aur_package.sh mapiah-bin aur-files
#
# AUR_URL replaces the AUR's address, for tests.
set -euo pipefail

PACKAGE="${1:?Usage: publish_aur_package.sh <package> <folder>}"
FILES="$(realpath "${2:?Missing folder with PKGBUILD and .SRCINFO}")"
: "${AUR_SSH_PRIVATE_KEY:?It must have the private SSH key of the AUR account}"
AUR_URL="${AUR_URL:-ssh://aur@aur.archlinux.org}"
# The AUR's host key. Its fingerprint is the one Arch Linux published in
# https://archlinux.org/news/aur-migration-new-ssh-hostkeys/
# SHA256:RFzBCUItH9LZS0cKB5UE6ceAYhBD5C8GeOBip8Z11+4
HOST_KEY='aur.archlinux.org ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEuBKrPzbawxA/k2g6NcyV5jmqwJ2s+zpgZGZ7tpLIcN'

# field <name> <.SRCINFO>
field() { sed -n "s/^[[:space:]]*$1 = //p" "$2" | head -n 1; }
# The package and its version, such as 2.0.0-1.
version_of() { echo "$(field pkgver "$1")-$(field pkgrel "$1")"; }

if [[ "$(field pkgbase "$FILES/.SRCINFO")" != "$PACKAGE" ]]; then
  echo "The files in $FILES aren't those of $PACKAGE" >&2
  exit 1
fi

umask 077
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
printf '%s\n' "$AUR_SSH_PRIVATE_KEY" > "$WORK/key"
unset AUR_SSH_PRIVATE_KEY
printf '%s\n' "$HOST_KEY" > "$WORK/known_hosts"
export GIT_SSH_COMMAND="ssh -F /dev/null -i '$WORK/key' -o IdentitiesOnly=yes -o BatchMode=yes -o StrictHostKeyChecking=yes -o HostKeyAlgorithms=ssh-ed25519 -o UserKnownHostsFile='$WORK/known_hosts'"

REPOSITORY="$WORK/repository"
git clone --quiet "$AUR_URL/$PACKAGE.git" "$REPOSITORY"
NEW="$(version_of "$FILES/.SRCINFO")"
if [[ -f "$REPOSITORY/.SRCINFO" ]]; then
  OLD="$(version_of "$REPOSITORY/.SRCINFO")"
  if [[ "$(printf '%s\n' "$OLD" "$NEW" | sort -V | tail -n 1)" != "$NEW" ]]; then
    echo "The AUR has $PACKAGE $OLD, newer than $NEW: not published" >&2
    exit 1
  fi
fi

install -m 644 "$FILES/PKGBUILD" "$FILES/.SRCINFO" "$REPOSITORY/"
cd "$REPOSITORY"
git add PKGBUILD .SRCINFO
if git diff --cached --quiet; then
  echo "The AUR already has $PACKAGE $NEW."
  exit 0
fi
git -c user.name='Mapiah developers' -c user.email='contact@mapiah.org' \
  -c commit.gpgSign=false commit --quiet -m "$(field pkgver .SRCINFO)"
git push --quiet origin HEAD:master
echo "Published $PACKAGE $NEW in the AUR."
