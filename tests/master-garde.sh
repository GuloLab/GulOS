#!/usr/bin/env bash
# Garde-fou des couches de la clé Master (editions/master/garde-couches) : démarrage refusé, avec un message, si la
# liste des couches manque ou si une couche manque, au lieu de tout fusionner ou de démarrer sans elle.
# Noyau et initrd de l'entrée Den de la clé, lancés directement (console série) ; quatre cas :
#   sans-module : pas de module=        inconnu : module=absent (aucune liste)
#   couche      : une couche listée manque (petit support d'essai)   chemin : une couche nommée ../x
# Usage (root) : tests/master-garde.sh <iso master>
set -uo pipefail
iso=$(readlink -f "${1:?usage : tests/master-garde.sh <iso master>}")
W=${GULOS_WORK:-/srv/gulos-work}/master-garde; rm -rf "$W"; mkdir -p "$W/petit/live" "$W/vide"
noyau=$(xorriso -indev "$iso" -find /live -name 'vmlinuz-*' 2> /dev/null | tr -d "'" | head -1)
xorriso -osirrox on -indev "$iso" -extract "$noyau" "$W/vmlinuz" -extract /live/initrd-den.img "$W/initrd" > /dev/null 2>&1
# Petit support : une vraie couche vide, une liste qui en cite une absente, une liste qui sort du dossier.
mksquashfs "$W/vide" "$W/petit/live/a.squashfs" -quiet -no-progress > /dev/null
printf 'a.squashfs\nabsente.squashfs\n' > "$W/petit/live/filesystem.couche.module"
printf '../a.squashfs\n' > "$W/petit/live/filesystem.chemin.module"
xorriso -outdev "$W/petit.iso" -map "$W/petit" / > /dev/null 2>&1

un() { # nom support module attendu
  local n=$1 sup=$2 arg=$3 att=$4 i
  timeout 150 qemu-system-x86_64 -enable-kvm -cpu host -m 2048 -smp 2 -display none -no-reboot \
    -kernel "$W/vmlinuz" -initrd "$W/initrd" -append "boot=live components $arg console=ttyS0" \
    -device qemu-xhci -drive "if=none,id=u,format=raw,snapshot=on,readonly=on,file=$sup" -device usb-storage,drive=u \
    -serial "file:$W/$n.log" -monitor none > /dev/null 2>&1 &
  local pid=$!
  for ((i = 0; i < 140; i++)); do grep -qa 'GulOS Master :' "$W/$n.log" 2> /dev/null && break; sleep 1; done
  kill "$pid" 2> /dev/null; wait "$pid" 2> /dev/null
  local l; l=$(tr -d '\r' < "$W/$n.log" | grep -a -m1 'GulOS Master :')
  if [[ $l == *"$att"* ]] && ! grep -qa 'Mounting "' "$W/$n.log"; then echo "  OK    $n : $l"; else
    echo "  ECHEC $n : ${l:-aucun message} (journal : $W/$n.log)"; return 1; fi
}
rc=0
un sans-module "$iso" "" "aucune édition choisie" || rc=1
un inconnu "$iso" module=absent "liste des couches introuvable" || rc=1
un couche "$W/petit.iso" module=couche "couche absente" || rc=1
un chemin "$W/petit.iso" module=chemin "nom de couche refusé" || rc=1
exit $rc
