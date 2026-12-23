#!/usr/bin/env bash
# Test bloquant de la couche 5 du bloqueur : icône de la barre et fenêtre de déverrouillage, sur un Hunter installé.
#   tests/bloqueur-icone.sh <disque.qcow2>        PHRASE=<phrase LUKS> si le système est chiffré
# Le disque n'est jamais modifié : une couche qcow2 est posée dessus. Un disque témoin USB est branché à chaud.
# Réussi si : l'icône est visible et verte ; le témoin est protégé ; une série fausse ne l'ouvre pas ; la bonne, retapée
# dans la fenêtre puis confirmée par le mot de passe, le rend inscriptible, l'icône passe au rouge et le journal le
# note ; débranché puis rebranché, il est de nouveau protégé ; déverrouillé, il l'est encore après un redémarrage ;
# son empreinte n'a pas changé. Écrans : $GULOS_WORK/vm-bq-icone/etape-*.png, calés sur un écran de 1280x800.
# Session : le compte test de tests/vm.sh install.
set -uo pipefail
cd "$(dirname "$0")/.." || exit
src=$(readlink -f "${1:?disque.qcow2}")
W=${GULOS_WORK:-/srv/gulos-work}; n=bq-icone; d=$W/vm-$n; export GULOS_WORK=$W
mkdir -p "$d"; rm -f "$d/disk.qcow2" "$d/vars" "$d"/etape-*.png
qemu-img create -q -f qcow2 -F qcow2 -b "$src" "$d/disk.qcow2"
rm -f "$d/temoin.img"; truncate -s 64M "$d/temoin.img"; mkfs.ext4 -q -L TEMOIN "$d/temoin.img"
avant=$(sha256sum < "$d/temoin.img")

# Canal de commande root, propre à cette VM d'essai : une ligne envoyée, la sortie revient suivie de @@FIN <code>.
canal='[Unit]
Description=Canal du test
DefaultDependencies=no
Requires=dev-virtio\x2dports-gulos.cmd.device
After=dev-virtio\x2dports-gulos.cmd.device
[Service]
ExecStart=/bin/bash -c "exec 3<>/dev/virtio-ports/gulos.cmd; while :; do while read -r l <&3; do bash -c \"$$l\" >&3 2>&1 </dev/null; echo @@FIN $$? >&3; done; sleep 1; done"
'
cred() { echo "value=io.systemd.credential.binary:$1=$(printf %s "$2" | base64 -w0)"; }
cmd() { # commande root dans la VM ; sa sortie, jusqu'à @@FIN <code> compris, ou rien après le délai
  local l vu='' k=$BASHPID-$RANDOM # marque de cette commande : ce qui la précède répond, trop tard, à une autre
  coproc C { timeout "${2:-20}" socat - "unix-connect:$d/cmd" 2>/dev/null; }
  printf 'echo @@DEBUT %s; %s\n' "$k" "$1" >&"${C[1]}"
  while IFS= read -r l <&"${C[0]}"; do
    [[ $l == "@@DEBUT $k" ]] && { vu=1; continue; }
    [[ $vu ]] || continue
    printf '%s\n' "$l"; [[ $l == @@FIN* ]] && break
  done
  kill "${C_PID:-}" 2>/dev/null; wait "${C_PID:-}" 2>/dev/null; true
}
mon() { echo "$1" | socat - "unix-connect:$d/mon" > /dev/null; sleep .3; }
act() { bash tests/vm.sh act "$n" "$@" > /dev/null; }
ecran() { act s:1; cp "$d/s.png" "$d/etape-$1.png"; }
icone() { # vert|rouge : abscisse de l'icône du bloqueur dans la barre ; rien si elle n'y est pas
  local f=$d/i.ppm h
  mon "screendump $f"; sleep 1; h=$(($(stat -c %s "$f") - 1280 * 800 * 3))
  for y in $(seq 762 780); do od -An -tu1 -v -w3 -j $((h + (y * 1280 + 900) * 3)) -N $((340 * 3)) "$f"; done |
    awk -v c="$1" '{x = (NR - 1) % 340 + 900}
      c == "vert" && $2 > 170 && $1 < 130 && $3 < 140 {s += x; k++}
      c == "rouge" && $1 > 180 && $2 < 120 && $3 < 130 {s += x; k++}
      END {if (k > 8) print int(s / k)}'
}
attendre_session() {
  local i
  for ((i = 0; i < 60; i++)); do sleep 5; cmd 'systemctl is-active sddm' 3 | grep -qx active && break; done
  sleep 20; bash tests/vm.sh login "$n" > /dev/null; sleep 20
}
etat() { cmd "gulo-blocker liste | awk -F'\t' '\$4 == \"TEMOIN01\" {print \$5}'" | head -n 1; }
brancher() { mon "drive_add 0 if=none,id=t$1,format=raw,file=$d/temoin.img"; mon "device_add usb-storage,bus=x2.0,drive=t$1,serial=TEMOIN01,id=u$1"; sleep 6; }
ok=0
verdict() { if [[ $2 == "$3" ]]; then echo "  OK     $1"; else echo "  ECHEC  $1 (attendu $3, obtenu ${2:-rien})"; ok=1; fi; }

VM_PLUS="-m 4096 -device qemu-xhci,id=x2,p2=15,p3=15
  -device virtio-serial -chardev socket,id=c0,path=$d/cmd,server=on,wait=off -device virtserialport,chardev=c0,name=gulos.cmd
  -smbios type=11,$(cred systemd.extra-unit.gulos-canal.service "$canal"),$(cred systemd.unit-dropin.sysinit.target $'[Unit]\nWants=gulos-canal.service\n')" \
  bash tests/vm.sh start "$n"
phrase() { [[ -z ${PHRASE:-} ]] || { sleep 35; act "t:$PHRASE" k:ret; }; }
phrase; attendre_session

echo "== Icône et fenêtre de déverrouillage"
x=$(icone vert); ecran 1-session; verdict "icône visible et verte" "${x:+oui}" oui
brancher 1; verdict "témoin branché : protégé" "$(etat)" protege
x=$(icone vert); act "c:${x:-1000},771" s:3; ecran 2-fenetre
act c:1216,357 s:1 t:TEMOIN02 k:ret s:3; ecran 3-serie-fausse
verdict "série fausse : reste protégé" "$(etat)" protege
act k:backspace t:1 k:ret s:4; ecran 4-mot-de-passe
act t:testgulos k:ret s:5
verdict "bonne série et mot de passe : inscriptible" "$(etat)" inscriptible
verdict "journal : qui et quoi" "$(cmd "journalctl -t gulo-blocker -b --no-pager | grep -c 'déverrouillé : .*, série TEMOIN01, par test'" | head -n 1)" 1
act "c:${x:-1000},771" s:3; ecran 5-inscriptible; verdict "icône rouge" "$(icone rouge | sed 's/.\+/oui/')" oui
act k:esc s:1
mon "device_del u1"; sleep 4; brancher 2
verdict "débranché puis rebranché : protégé" "$(etat)" protege
verdict "icône de nouveau verte" "$(icone vert | sed 's/.\+/oui/')" oui
cmd 'gulo-blocker deverrouiller TEMOIN01' > /dev/null
verdict "déverrouillé avant le redémarrage" "$(etat)" inscriptible
cmd 'systemctl reboot' 3 > /dev/null; sleep 10; phrase; attendre_session
verdict "après le redémarrage : protégé" "$(etat)" protege
ecran 6-apres-redemarrage
bash tests/vm.sh stop "$n"; sleep 3
verdict "empreinte du témoin inchangée" "$(sha256sum < "$d/temoin.img")" "$avant"
echo "  $([[ $ok == 0 ]] && echo RÉUSSI || echo ÉCHEC) ; écrans dans $d"
exit $ok
