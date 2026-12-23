#!/usr/bin/env bash
# Clé Master : le bloqueur d'écriture de Hunter n'agit que dans l'entrée Hunter. Chaque entrée démarre (touche du menu
# GRUB) avec un disque témoin vierge ; un script y tente une écriture directe et rapporte l'état du bloqueur.
# Réussi si Hunter refuse l'écriture, garde le témoin intact et se dit « actif », et si les autres entrées écrivent.
# Usage (root) : tests/master-bloqueur.sh <iso> [entrée...]
set -uo pipefail
cd "$(dirname "$0")/.." || exit
iso=$(readlink -f "${1:?usage : tests/master-bloqueur.sh <iso> [entrée...]}"); shift
[[ $# -gt 0 ]] || set -- kit den frenzy hunter ghost
W=${GULOS_WORK:-/srv/gulos-work}
declare -A touche=([kit]=k [den]=d [frenzy]=f [hunter]=h [ghost]=g) nom=([kit]=Kit [den]=Den [frenzy]=Frenzy [hunter]=Hunter [ghost]=Ghost)
sonde='p=/dev/disk/by-id/virtio-TEMOIN
. /etc/os-release
b=absent; command -v gulo-blocker > /dev/null && b=$(gulo-blocker liste | head -1 | cut -f2)
dd if=/dev/urandom of=$p bs=4096 count=1 oflag=direct conv=notrunc 2> /dev/null; e=$?
echo "M|$PRETTY_NAME|ro=$(blockdev --getro $p)|bloqueur=$b|ecriture=$e|" > /dev/ttyS0'
unite='[Unit]
Description=Sonde du bloqueur (tests/master-bloqueur.sh)
[Service]
ExecStart=/bin/sh /dev/disk/by-id/virtio-SCRIPT
'
cred() { echo "value=io.systemd.credential.binary:$1=$(printf %s "$2" | base64 -w0)"; }
rc=0
for e in "$@"; do
  v=master-bq-$e d=$W/vm-master-bq-$e
  rm -rf "$d"; mkdir -p "$d"
  printf '%s\n' "$sonde" > "$d/script"; truncate -s 1M "$d/script"
  truncate -s 64M "$d/temoin.img"; avant=$(sha256sum < "$d/temoin.img")
  VM_PLUS="-m 4096 -drive if=none,id=t,format=raw,file=$d/temoin.img -device virtio-blk-pci,drive=t,serial=TEMOIN
    -drive if=none,id=s,format=raw,readonly=on,file=$d/script -device virtio-blk-pci,drive=s,serial=SCRIPT
    -smbios type=11,$(cred systemd.extra-unit.gulos-sonde.service "$unite"),$(cred systemd.unit-dropin.graphical.target $'[Unit]\nWants=gulos-sonde.service\n')" \
    bash tests/vm.sh start "$v" "$iso"
  bash tests/master-touche.sh "$d/mon" "${touche[$e]}" || echo "$e : menu GRUB non vu"
  for ((i = 0; i < 300; i++)); do grep -qa $'^\r*M|' "$d/serial.log" 2> /dev/null && break; sleep 1; done
  bash tests/vm.sh stop "$v"; sleep 2
  l=$(tr -d '\r' < "$d/serial.log" | grep -a '^M|' | head -1)
  intact=oui; [[ $(sha256sum < "$d/temoin.img") == "$avant" ]] || intact=non
  if [[ $e == hunter ]]; then attendu="|GulOS Hunter*|ro=1|bloqueur=actif|ecriture=[1-9]*" ti=oui
  else attendu="|GulOS ${nom[$e]}*|ro=0|bloqueur=absent|ecriture=0|" ti=non; fi
  if [[ $l == M$attendu && $intact == "$ti" ]]; then r=vert; else r=ROUGE; rc=1; fi
  echo "$e : $r ; ${l:-aucun rapport} ; témoin intact : $intact"
done
exit $rc
