#!/usr/bin/env bash
# Installe les outils de construction et de test dans Debian 13.
set -euo pipefail
[[ $EUID -eq 0 ]] || exec sudo "$0" "$@"
apt-get update -q
DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
  live-build debootstrap squashfs-tools xorriso mtools dosfstools librsvg2-bin \
  apt-utils qemu-system-x86 qemu-utils ovmf swtpm socat ca-certificates shellcheck squashfuse gpg python3 xz-utils
