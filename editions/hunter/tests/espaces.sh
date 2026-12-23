#!/usr/bin/env bash
# Test bloquant des trois espaces (gulo-espace), sur un Hunter installé :
#   editions/hunter/tests/espaces.sh <disque.qcow2>        PHRASE=<phrase LUKS du système> s'il est chiffré
# Le disque n'est jamais modifié : une couche qcow2 est posée dessus. L'hôte, vu de la VM (10.0.2.2:3142, l'apt-cacher
# du chantier), sert de cible autorisée ; 192.0.2.1 (réseau réservé à la documentation) de cible hors périmètre.
# Réussi si : Labo lit les preuves et n'a aucun réseau ; Attaque et Enquête ne voient pas ~/Affaires ; Attaque joint son
# périmètre et rien d'autre (paquets comptés par la règle de refus) ; Enquête a le réseau ; ouvrir les espaces n'ouvre
# aucun port ; le terminal d'un espace s'affiche, marqué de son nom.
set -uo pipefail
cd "$(dirname "$0")/../../.." || exit
src=$(readlink -f "${1:?disque.qcow2}")
W=${GULOS_WORK:-/srv/gulos-work}; n=hunter-espaces; d=$W/vm-$n; export GULOS_WORK=$W
mkdir -p "$d"; rm -f "$d/disk.qcow2" "$d/vars"
qemu-img create -q -f qcow2 -F qcow2 -b "$src" "$d/disk.qcow2"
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
  coproc C { timeout "${2:-60}" socat - "unix-connect:$d/cmd" 2>/dev/null; }
  printf 'echo @@DEBUT %s; %s\n' "$k" "$1" >&"${C[1]}"
  while IFS= read -r l <&"${C[0]}"; do
    [[ $l == "@@DEBUT $k" ]] && { vu=1; continue; }
    [[ $vu ]] || continue
    printf '%s\n' "$l"; [[ $l == @@FIN* ]] && break
  done
  kill "${C_PID:-}" 2>/dev/null; wait "${C_PID:-}" 2>/dev/null; true
}
ok=0
verdict() { if [[ $2 == "$3" ]]; then echo "  OK     $1"; else echo "  ECHEC  $1 (attendu $3, obtenu ${2:-rien})"; ok=1; fi; }
# Lancé par le compte test (uid 1000) : gulo-espace prend l'uid de pkexec ; la commande écrit son bilan dans /tmp.
espace() { cmd "PKEXEC_UID=1000 gulo-espace $1 bash -c '$2' ; sleep 12; cat /tmp/bilan-$3" 40 | grep -v '^@@FIN'; }
essai='cat ~/Affaires/E1/preuves/temoin >/dev/null 2>&1; echo preuve=$?; timeout 5 bash -c "exec 3<>/dev/tcp/10.0.2.2/3142" 2>/dev/null; echo hote=$?; timeout 5 bash -c "exec 3<>/dev/tcp/192.0.2.1/80" 2>/dev/null; echo hors=$?'

VM_PLUS="-m 4096 -device virtio-serial -chardev socket,id=c0,path=$d/cmd,server=on,wait=off -device virtserialport,chardev=c0,name=gulos.cmd
  -smbios type=11,$(cred systemd.extra-unit.gulos-canal.service "$canal"),$(cred systemd.unit-dropin.sysinit.target $'[Unit]\nWants=gulos-canal.service\n')" \
  bash tests/vm.sh start "$n"
[[ -z ${PHRASE:-} ]] || { sleep 35; bash tests/vm.sh act "$n" "t:$PHRASE" k:ret > /dev/null; }
for ((i = 0; i < 60; i++)); do sleep 5; cmd 'systemctl is-active sddm' 3 | grep -qx active && break; done
sleep 20; bash tests/vm.sh login "$n" > /dev/null; sleep 15

echo "== Espaces"
cmd 'ss -Hlntu | awk "{print \$5}" | sort > /tmp/ports-avant' > /dev/null
cmd 'cd /root; echo phrase-du-test | SUDO_USER=test gulo-case nouvelle E1 --taille 1 --pentest "10.0.2.2/32 (essai du chantier)"; echo x > /home/test/Affaires/E1/preuves/temoin; chmod 444 /home/test/Affaires/E1/preuves/temoin' 120 > /dev/null
verdict "affaire de pentest ouverte, périmètre déclaré" "$(cmd 'grep -c "type=pentest perimetre=10.0.2.2/32" /home/test/Affaires/E1/journal/journal.tsv' | head -n 1)" 1
verdict "Attaque refusée sans périmètre" "$(cmd 'cd /root; echo p | SUDO_USER=test gulo-case nouvelle E2 --taille 1 --pentest " " 2>&1 | grep -c "exige son périmètre"' | head -n 1)" 1

r=$(espace labo "{ $essai; } > /tmp/bilan-labo" labo | tr '\n' ' ')
verdict "Labo : lit les preuves, aucun réseau" "$r" "preuve=0 hote=1 hors=1 "
r=$(espace "attaque E1" "{ $essai; } > /tmp/bilan-attaque" attaque | tr '\n' ' ')
verdict "Attaque : sans les preuves, son périmètre seulement" "$r" "preuve=1 hote=0 hors=124 "
verdict "Attaque : la sortie hors périmètre est refusée par sa règle" \
  "$(cmd 'nft list chain inet filter gulos_attaque | sed -n "s/.*counter packets \([0-9]*\).*drop.*/\1/p"' | head -n 1 | sed 's/^[1-9][0-9]*$/oui/')" oui
r=$(espace "enquete E1" "{ $essai; } > /tmp/bilan-enquete" enquete | tr '\n' ' ')
verdict "Enquête : sans les preuves, réseau ouvert" "${r% hors=*}" "preuve=1 hote=0"
verdict "Enquête : profil propre à l'affaire" "$(cmd 'stat -c %U:%a /home/test/.local/share/gulos/enquete/E1' | head -n 1)" "test:700"
cmd 'ss -Hlntu | awk "{print \$5}" | sort > /tmp/ports-apres' > /dev/null
verdict "aucun port ouvert par les espaces" "$(cmd 'comm -13 /tmp/ports-avant /tmp/ports-apres | wc -l' | head -n 1)" 0

w=$(cmd 'ls /run/user/1000/ | grep -m1 "^wayland-[0-9]*$"' | head -n 1)
cmd "PKEXEC_UID=1000 gulo-espace _env $w :0 '' fr_FR.UTF-8 labo" > /dev/null; sleep 8
bash tests/vm.sh act "$n" s:1 > /dev/null; cp "$d/s.png" "$d/espace-labo.png"
verdict "terminal du Labo affiché" "$(cmd 'systemctl is-active gulos-labo.slice; pgrep -c -u test konsole' | head -n 2 | tr '\n' ' ')" "active 1 "
bash tests/vm.sh stop "$n"
echo "  $([[ $ok == 0 ]] && echo RÉUSSI || echo ÉCHEC) ; écran : $d/espace-labo.png"
exit $ok
