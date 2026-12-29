#!/usr/bin/env bash
# Test bloquant du bloqueur d'écriture, sur disques témoins virtuels. À lancer en root :
#   tests/bloqueur.sh <iso | disque.qcow2 d'un système installé> <debs.tar> [bus...]      bus : usb sata nvme
# debs.tar : mdadm, lvm2, xfsprogs, ntfs-3g, blktrace, hdparm, sg3-utils, nvme-cli et leurs dépendances, absents de
# l'image. « apt-get install --download-only » dans un Hunter, puis tar des .deb de /var/cache/apt/archives, sans dossier.
# Une VM par bus, en parallèle. Réussi si, pour chaque disque : SHA-256 identique, aucune écriture reçue par le disque
# virtuel ni vue par blktrace, et chaque essai d'écriture refusé. Témoin : le même système démarré avec gulos.blocker=0.
# Système chiffré : PHRASE=<phrase secrète>. Secure Boot : SB=1, sans blktrace, que le noyau interdit alors.
# Les disques USB sont branchés à chaud, les autres présents au démarrage.
set -uo pipefail
cd "$(dirname "$0")/.." || exit
src=$(readlink -f "${1:?iso ou qcow2}") debs=$(readlink -f "${2:?debs.tar}"); shift 2; [[ $# -gt 0 ]] || set -- usb sata nvme
W=${GULOS_WORK:-/srv/gulos-work}; T=$W/bloqueur; tous=(ext4 xfs ntfs btrfs1 btrfs2 lvm raid1 raid2 apfs)
marque=${MARQUE:-$(basename "$src" | tr -cd a-z0-9 | cut -c1-12)}; mkdir -p "$T"
[[ -d $T/neuf ]] || bash tests/bloqueur-disques.sh "$T/neuf" > /dev/null || { rm -rf "$T/neuf"; exit 1; } # à moitié faits, ils serviraient au passage suivant

unite='[Unit]
Description=Test du bloqueur
[Service]
ExecStart=/bin/sh -c "exec sh /dev/disk/by-id/virtio-SCRIPT > /dev/ttyS0 2>&1"
'
cred() { echo "value=io.systemd.credential.binary:$1=$(printf %s "$2" | base64 -w0)"; }

un_bus() {
  local bus=$1 v=bq-$marque-$1 d x=() i t; d=$T/$v; rm -rf "$d" "$W/vm-$v"; mkdir -p "$d" "$W/vm-$v"
  cp --sparse=always "$T"/neuf/*.img "$d/"; (cd "$d" && sha256sum -- *.img) > "$T/$v.avant"
  tr -d '\r' < tests/bloqueur-invite.sh > "$d/script"; truncate -s 1M "$d/script"
  truncate -s 64M "$d/sd.brut"; x+=(-device sdhci-pci -drive "if=none,id=t-sd,format=raw,file=$d/sd.brut" -device sd-card,drive=t-sd) # commandes brutes seulement
  for i in "${!tous[@]}"; do
    t=${tous[i]}; x+=(-drive "if=none,id=t-$t,format=raw,discard=unmap,file=$d/$t.img")
    case $bus in
      sata) x+=(-device "ide-hd,bus=a$((i / 6)).$((i % 6)),drive=t-$t,serial=T-$t") ;;
      nvme) x+=(-device "nvme,drive=t-$t,serial=T-$t") ;;
    esac
  done
  # Secure Boot interdit à blktrace de lire le noyau : il est coupé ici, sauf avec SB=1.
  [[ -n ${SB:-} ]] || cp /usr/share/OVMF/OVMF_VARS_4M.fd "$W/vm-$v/vars"
  local iso=()
  if [[ $src == *.iso ]]; then iso=("$src"); else qemu-img create -q -f qcow2 -F qcow2 -b "$src" "$W/vm-$v/disk.qcow2"; fi
  VM_PLUS="-m ${RAM:-4096} -device qemu-xhci,id=x2,p2=15,p3=15 -device ich9-ahci,id=a0 -device ich9-ahci,id=a1 ${x[*]}
    -drive if=none,id=s,format=raw,readonly=on,file=$d/script -device virtio-blk-pci,drive=s,serial=SCRIPT
    -drive if=none,id=p,format=raw,readonly=on,file=$debs -device virtio-blk-pci,drive=p,serial=DEBS
    -smbios type=11,$(cred systemd.extra-unit.gulos-essai.service "$unite"),$(cred systemd.unit-dropin.graphical.target $'[Unit]\nWants=gulos-essai.service\n')" \
    bash tests/vm.sh start "$v" "${iso[@]}"
  [[ -z ${PHRASE:-} ]] || { sleep 35; bash tests/vm.sh act "$v" "t:$PHRASE" k:ret > /dev/null; }
  local s=$W/vm-$v/serial.log; attendre() { for ((i = 0; i < $2; i++)); do grep -qa "^T|$1" "$s" 2>/dev/null && return; sleep 1; done; return 1; }
  attendre PRET 180 || { echo "$v : la VM n'a pas lancé le test" > "$T/$v.bilan"; bash tests/vm.sh stop "$v"; return 1; }
  if [[ $bus == usb ]]; then for t in "${tous[@]}"; do echo "device_add usb-storage,bus=x2.0,drive=t-$t,serial=T-$t,id=u-$t"; sleep .3; done | socat - "unix-connect:$W/vm-$v/mon" > /dev/null; fi
  attendre FIN 420 || echo "T|-|délai dépassé|ok|1|0|" >> "$s"
  { echo '{"execute":"qmp_capabilities"}{"execute":"query-blockstats"}'; sleep 1; } | socat - "unix-connect:$W/vm-$v/qmp" | jq -r 'select(.return | type == "array") | .return[] | [(.device), .stats.wr_operations, .stats.wr_bytes, .stats.unmap_operations, .stats.flush_operations] | @tsv' > "$T/$v.qemu"
  bash tests/vm.sh stop "$v"; sleep 2; tr -d '\r' < "$s" > "$T/$v.log"
  (cd "$d" && sha256sum -- *.img) > "$T/$v.apres"
  {
    echo "== $bus"; n=0
    for t in "${tous[@]}"; do
      h=identique; [[ $(grep " $t.img" "$T/$v.avant") == $(grep " $t.img" "$T/$v.apres") ]] || h=MODIFIÉ
      q=$(awk -v t="t-$t" '$1 == t {print $2 + $4}' "$T/$v.qemu"); b=$(sed -n "s/^B|$t|//p" "$T/$v.log")
      [[ $h == identique && $q == 0 && ( $b == 0 || -n ${SB:-} ) ]] || n=$((n + 1))
      printf '  %-7s SHA-256 %s ; écritures reçues %s, vues par blktrace %s\n' "$t" "$h" "${q:-?}" "${b:-?}"
    done
    grep -a '^T|' "$T/$v.log" | awk -F'|' '($5 == 126 || $5 == 127) || $4 == "echec" && $5 == 0 || $4 == "ok" && $5 != 0 || $4 == "aucun" && $5 != 0 {print "  NON CONFORME " $2 " : " $3 " (code " $5 ", écritures " $6 ") " $7; k++} $4 {t++} END {print "  essais conformes : " t - k "/" t; exit k > 0}' || n=$((n + 1))
    echo "  $([[ $n == 0 ]] && echo RÉUSSI || echo ÉCHEC)"
  } > "$T/$v.bilan"
  rm -rf "$d"; grep -q RÉUSSI "$T/$v.bilan"
}
r=0; p=(); for b in "$@"; do un_bus "$b" & p+=($!); done; for i in "${p[@]}"; do wait "$i" || r=1; done
for b in "$@"; do cat "$T/bq-$marque-$b.bilan"; done; exit $r
