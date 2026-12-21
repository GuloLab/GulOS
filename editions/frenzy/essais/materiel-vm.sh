#!/usr/bin/env bash
# Essai du matériel détecté, en VM : tests/… n'est pas utilisé, ceci est propre à Frenzy.
# Usage : materiel-vm.sh <iso> ; en root. Démarre l'ISO en live avec des périphériques USB QEMU, lance materiel-invite.sh.
set -uo pipefail
iso=${1:?iso}; d=${GULOS_WORK:-/srv/gulos-work/frenzy-agent}/vm-materiel; rm -rf "$d"; mkdir -p "$d"
{ echo "ATI=$([[ ${VM_GPU:-} == *ati-vga* ]] && echo oui || echo non)"
  # GULOS_SETUP_ESSAI=<fichier> : essai d'un « gulo setup » plus récent que celui de l'ISO, sans reconstruire
  [[ -z ${GULOS_SETUP_ESSAI:-} ]] || echo 'tr -d "\0" < /dev/disk/by-id/virtio-SETUP > /usr/lib/gulos/setup'
  cat "$(dirname "$0")/materiel-invite.sh"; } > "$d/script"
extra=(); [[ -z ${GULOS_SETUP_ESSAI:-} ]] || extra=(-drive if=none,id=u,format=raw,readonly=on,file="$GULOS_SETUP_ESSAI" -device virtio-blk-pci,drive=u,serial=SETUP)
unit=$'[Service]\nExecStart=/bin/sh -c "bash /dev/disk/by-id/virtio-SCRIPT > /dev/ttyS0 2>&1; systemctl poweroff"\n'
dropin=$'[Unit]\nWants=essai.service\n'
cp /usr/share/OVMF/OVMF_VARS_4M.fd "$d/vars"
timeout 400 qemu-system-x86_64 -enable-kvm -cpu host -machine q35,smm=on -smp 4 -m 4096 \
  -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd -drive if=pflash,format=raw,file="$d/vars" \
  -device qemu-xhci \
  -drive if=none,id=usb,format=raw,snapshot=on,file="$iso" -device usb-storage,drive=usb,bootindex=1 \
  ${VM_USB:--device usb-mouse -device usb-kbd -device usb-tablet} \
  -vga std ${VM_GPU:-} -display none -nic user,model=virtio-net-pci \
  -drive if=none,id=s,format=raw,readonly=on,file="$d/script" -device virtio-blk-pci,drive=s,serial=SCRIPT \
  "${extra[@]}" -serial file:"$d/serial.log" \
  -smbios type=11,value=io.systemd.credential:gulos.selftest=1 \
  -smbios "type=11,value=io.systemd.credential.binary:systemd.extra-unit.essai.service=$(printf %s "$unit" | base64 -w0),value=io.systemd.credential.binary:systemd.unit-dropin.graphical.target=$(printf %s "$dropin" | base64 -w0)" \
  2> "$d/qemu.log"
tr -d '\0' < "$d/serial.log" | grep -a -A40 'entrées vues' | sed 's/\r$//'
grep -aq 'FIN-ESSAI code=0' "$d/serial.log"
