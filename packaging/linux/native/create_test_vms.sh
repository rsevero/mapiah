#!/usr/bin/env bash
# Creates virtual machines with a desktop to try the deb and the rpm by hand:
# Ubuntu 26.04 (GNOME), AlmaLinux 10 (GNOME) and openSUSE Tumbleweed (KDE
# Plasma). Each starts from its distribution's cloud image; cloud-init then
# installs the desktop, copies the packages and sample files to
# /home/mapiah/mapiah-test, and restarts. User and password: mapiah.
#
# Usage:
#   create_test_vms.sh create <folder with the packages> [ubuntu|almalinux|opensuse]...
#   create_test_vms.sh status
#   create_test_vms.sh remove [ubuntu|almalinux|opensuse]...
#
# Without names, create and remove act on the three. The images are kept in
# ~/temp/mapiah-vms (MAPIAH_VMS_FOLDER to change it). The disks go in libvirt's
# storage pool "default", or in the ones named by MAPIAH_VMS_DISK_POOL and
# MAPIAH_VMS_ISO_POOL. Needs libvirt, virt-install, qemu-img, xorriso, and
# an UEFI firmware (edk2-ovmf). Only touches virtual machines and disks named
# mapiah-test-*.
set -euo pipefail

export LIBVIRT_DEFAULT_URI=qemu:///system
FOLDER="${MAPIAH_VMS_FOLDER:-$HOME/temp/mapiah-vms}"
DISK_POOL="${MAPIAH_VMS_DISK_POOL:-default}"
ISO_POOL="${MAPIAH_VMS_ISO_POOL:-default}"
DISK_SIZE=30G
MEMORY=4096
CPUS=4
ROOT="$(realpath "$(dirname "$(realpath "$0")")/../../..")"
SAMPLES="$ROOT/auxiliary/line_options_testing"
ALL=(ubuntu almalinux opensuse)

usage() {
  sed -n '8,11p' "$0" | sed 's/^# *//' >&2
  exit 1
}

# Sets IMAGE_URL, CHECKSUM_URL, OS and PACKAGE for a distribution.
describe() {
  case "$1" in
    ubuntu)
      IMAGE_URL=https://cloud-images.ubuntu.com/releases/26.04/release/ubuntu-26.04-server-cloudimg-amd64.img
      CHECKSUM_URL=https://cloud-images.ubuntu.com/releases/26.04/release/SHA256SUMS
      OS=ubuntu26.04
      PACKAGE=deb
      ;;
    almalinux)
      IMAGE_URL=https://repo.almalinux.org/almalinux/10/cloud/x86_64/images/AlmaLinux-10-GenericCloud-latest.x86_64.qcow2
      CHECKSUM_URL=https://repo.almalinux.org/almalinux/10/cloud/x86_64/images/CHECKSUM
      OS=almalinux10
      PACKAGE=rpm
      ;;
    opensuse)
      IMAGE_URL=https://download.opensuse.org/tumbleweed/appliances/openSUSE-Tumbleweed-Minimal-VM.x86_64-Cloud.qcow2
      CHECKSUM_URL=$IMAGE_URL.sha256
      OS=opensusetumbleweed
      PACKAGE=rpm
      ;;
    *)
      usage
      ;;
  esac
}

# The commands that install the desktop and the guest agents, which share the
# clipboard and let libvirt talk to the system, one per line.
desktop_commands() {
  case "$1" in
    ubuntu)
      # The cloud image's kernel lacks the drivers of a desktop.
      echo 'apt-get update'
      echo 'DEBIAN_FRONTEND=noninteractive apt-get install -y linux-generic ubuntu-desktop-minimal spice-vdagent qemu-guest-agent therion'
      ;;
    almalinux)
      echo 'dnf -y group install workstation-product-environment'
      echo 'dnf -y install spice-vdagent qemu-guest-agent'
      ;;
    opensuse)
      echo 'zypper --non-interactive --gpg-auto-import-keys refresh'
      # The image's kernel, kernel-default-base, lacks the drivers of a desktop.
      echo 'zypper --non-interactive install --force-resolution kernel-default'
      # The image is set up to leave out what is only recommended, such as the
      # login screen.
      echo 'zypper --non-interactive install --recommends --type pattern kde'
      echo 'zypper --non-interactive install plasma6-login-manager spice-vdagent qemu-guest-agent'
      ;;
  esac
}

download_image() {
  local image="$FOLDER/$(basename "$IMAGE_URL")"
  local expected
  # Some of these files list several images, and some name another file.
  expected="$(curl -fsSL "$CHECKSUM_URL" | grep -E "[ *]$(basename "$IMAGE_URL")\$" | grep -oE '[0-9a-f]{64}' | head -n 1 || true)"
  if [[ -z "$expected" ]]; then
    echo "No checksum found for $(basename "$IMAGE_URL")" >&2
    return 1
  fi
  if [[ ! -f "$image" ]] || ! echo "$expected  $image" | sha256sum --check --quiet > /dev/null 2>&1; then
    echo "Downloading $(basename "$image")..." >&2
    curl -fL --progress-bar -o "$image.part" "$IMAGE_URL"
    echo "$expected  $image.part" | sha256sum --check --quiet >&2
    mv "$image.part" "$image"
  fi
  echo "$image"
}

# Copies a file into the storage pool, as a volume.
upload() {
  local file="$1" pool="$2" volume="$3" format="$4"
  virsh vol-create-as "$pool" "$volume" "$(stat -c %s "$file")" --format "$format" > /dev/null
  virsh vol-upload --pool "$pool" "$volume" "$file" > /dev/null
}

create() {
  local name="$1" vm="mapiah-test-$1" image packages seed
  if virsh dominfo "$vm" > /dev/null 2>&1; then
    echo "$vm already exists: remove it first." >&2
    return 1
  fi
  describe "$name"
  # Mapiah's and, when it is there, Mapiah Multiwindow's.
  mapfile -t packages < <(find "$PACKAGES" -maxdepth 1 -name "*.$PACKAGE")
  if [[ ${#packages[@]} -eq 0 ]]; then
    echo "No .$PACKAGE file in $PACKAGES" >&2
    return 1
  fi
  image="$(download_image)"

  seed="$FOLDER/seed-$name"
  rm -rf "$seed" "$seed.iso"
  mkdir -p "$seed/files"
  cp "${packages[@]}" "$SAMPLES"/line_options_testing.th* "$seed/files/"
  printf 'instance-id: %s\nlocal-hostname: %s\n' "$vm" "$vm" > "$seed/meta-data"
  {
    echo '#cloud-config'
    echo 'users:'
    echo '  - name: mapiah'
    echo '    gecos: Mapiah'
    echo '    shell: /bin/bash'
    # openSUSE's sudo would ask for the password of root, who has none.
    echo '    sudo: ALL=(ALL) NOPASSWD:ALL'
    echo '    lock_passwd: false'
    echo '    plain_text_passwd: mapiah'
    echo 'ssh_pwauth: false'
    echo 'runcmd:'
    echo '  - mkdir -p /mnt/seed /home/mapiah/mapiah-test'
    echo '  - mount -o ro /dev/disk/by-label/CIDATA /mnt/seed'
    echo '  - cp /mnt/seed/files/* /home/mapiah/mapiah-test/'
    echo '  - chown -R mapiah /home/mapiah/mapiah-test'
    echo '  - umount /mnt/seed'
    # In quotes: YAML would read a command with ": " as a setting, and
    # cloud-init would then run none.
    desktop_commands "$name" | sed "s/.*/  - '&'/"
    echo '  - systemctl set-default graphical.target'
    echo 'power_state:'
    echo '  mode: reboot'
  } > "$seed/user-data"
  xorriso -as mkisofs -quiet -volid CIDATA -joliet -joliet-long -rock \
    -output "$seed.iso" "$seed" 2> /dev/null

  upload "$image" "$DISK_POOL" "$vm.qcow2" qcow2
  virsh vol-resize --pool "$DISK_POOL" "$vm.qcow2" "$DISK_SIZE" > /dev/null
  upload "$seed.iso" "$ISO_POOL" "$vm-seed.iso" raw

  virt-install --name "$vm" --osinfo "$OS" --import --noautoconsole \
    --memory "$MEMORY" --vcpus "$CPUS" --cpu host-passthrough --boot uefi \
    --disk "vol=$DISK_POOL/$vm.qcow2,bus=virtio" \
    --disk "vol=$ISO_POOL/$vm-seed.iso,device=cdrom" \
    --network network=default --graphics spice --video virtio \
    ${VIRT_INSTALL_EXTRA:-}
  echo "$vm is installing its desktop. It restarts when it is done."
}

remove() {
  local vm="mapiah-test-$1" disks disk
  describe "$1"
  if ! virsh dominfo "$vm" > /dev/null 2>&1; then
    echo "$vm doesn't exist."
    return
  fi
  # Its own disks, wherever they are now.
  disks="$(virsh domblklist "$vm" | grep -oE "/.*/$vm(-seed\.iso|\.qcow2)\$" || true)"
  virsh destroy "$vm" > /dev/null 2>&1 || true
  virsh undefine "$vm" --nvram > /dev/null
  while read -r disk; do
    [[ -z "$disk" ]] || virsh vol-delete "$disk" > /dev/null
  done <<< "$disks"
  echo "$vm removed."
}

COMMAND="${1:-}"
shift || true
case "$COMMAND" in
  create)
    PACKAGES="$(realpath "${1:?Missing folder with the packages}")"
    shift
    mkdir -p "$FOLDER"
    [[ $# -gt 0 ]] || set -- "${ALL[@]}"
    for name in "$@"; do create "$name"; done
    ;;
  status)
    virsh list --all | grep -E '^ *Id|mapiah-test-' || true
    ;;
  remove)
    [[ $# -gt 0 ]] || set -- "${ALL[@]}"
    for name in "$@"; do remove "$name"; done
    ;;
  *)
    usage
    ;;
esac
