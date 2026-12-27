#!/usr/bin/env bash
# Master installé : installe l'ISO (tests/vm.sh install, compte test), redémarre sur le disque avec un témoin vierge,
# puis un script lancé en root au démarrage vérifie, ligne par ligne sur le port série :
#   - un compte par profil (den, frenzy, hunter), dossier personnel en 0700, hors de sudo ;
#   - lecture croisée : chaque compte lit son dossier, aucun ne lit ni ne liste celui d'un autre (compte test compris) ;
#   - polkit : un profil se voit refuser les volumes ouverts par un autre ; le compte test n'est pas visé par la règle ;
#   - aucun bloqueur automatique : le témoin s'écrit, ni service ni règle udev du bloqueur ;
#   - les logiciels de Den, de Frenzy et l'arsenal de Hunter sont installés, et « gulo setup » en propose d'autres.
# Usage (root) : tests/master-profils.sh <iso master installé> [sans-installation]
set -uo pipefail
cd "$(dirname "$0")/.." || exit
iso=$(readlink -f "${1:?usage : tests/master-profils.sh <iso> [sans-installation]}")
v=master-installe d=${GULOS_WORK:-/srv/gulos-work}/vm-master-installe
if [[ ${2:-} != sans-installation ]]; then
  bash tests/vm.sh install "$v" "$iso"
  bash tests/vm.sh fin "$v" || { bash tests/vm.sh stop "$v"; echo "ROUGE : installateur non terminé ($d/s.png)"; exit 1; }
  bash tests/vm.sh stop "$v"; sleep 3
fi
cat > "$d/script" <<'SONDE'
o() { echo "P|$1|$2" > /dev/ttyS0; }
r() { l=$1; shift; if "$@" > /dev/null 2>&1; then o ok "$l"; else o ECHEC "$l"; fi; }
non() { ! "$@"; }
mode() { [ "$(stat -c %a:%U "/home/$1")" = "700:$1" ]; }
lit() { runuser -u "$1" -- cat "/home/$2/secret" | grep -qx "secret-$2"; }
ouvre() { runuser -u "$1" -- cat "/home/$2/secret" || runuser -u "$1" -- ls "/home/$2"; }
pk() { runuser -u "$1" -- sh -c "pkcheck --action-id org.freedesktop.udisks2.$2 --process \$\$"; echo $?; }
. /etc/os-release; o os "$PRETTY_NAME"
admin=$(getent passwd 1000 | cut -d: -f1)
for p in den frenzy hunter $admin; do
  r "$p : compte" id "$p"
  r "$p : dossier 0700" mode "$p"
  runuser -u "$p" -- sh -c "echo secret-$p > /home/$p/secret"
  r "$p lit son dossier" lit "$p" "$p"
done
for a in den frenzy hunter $admin; do for b in den frenzy hunter $admin; do
  [ "$a" = "$b" ] || r "$a ne lit pas /home/$b" non ouvre "$a" "$b"
done; done
for p in den frenzy hunter; do
  r "$p hors de sudo" non sh -c "id -nG $p | grep -qw sudo"
  for x in filesystem-unmount-others filesystem-mount-other-user encrypted-lock-others; do
    r "$p : $x refusé" [ "$(pk "$p" "$x")" = 1 ]
  done
done
r "$admin : filesystem-unmount-others non visé (mot de passe)" [ "$(pk "$admin" filesystem-unmount-others)" = 2 ]
t=/dev/disk/by-id/virtio-TEMOIN
r "témoin en écriture" [ "$(blockdev --getro $t)" = 0 ]
r "témoin écrit" dd if=/dev/urandom of=$t bs=4096 count=1 oflag=direct conv=notrunc
r "aucun service du bloqueur" non systemctl cat gulos-bloqueur.service
r "aucune règle udev du bloqueur" non ls /usr/lib/udev/rules.d/01-gulos-blocker.rules /usr/lib/udev/rules.d/61-gulos-blocker.rules
r "gulo-blocker dit qu'il n'y a pas de bloqueur" sh -c 'gulo-blocker liste | grep -q "^bloqueur.absent"'
export SUDO_USER=$admin; echo essai | gulo-case nouvelle essai --taille 1; gulo-case rapport essai
r "rapport d'enquête : aucun bloqueur annoncé" grep -q "Aucun bloqueur logiciel sur ce système" /home/$admin/Affaires/essai/exports/rapport-essai-*.html
r "rapport d'enquête : aucune protection inventée" non grep -q "est en lecture seule dès" /home/$admin/Affaires/essai/exports/rapport-essai-*.html
r "« Compléter GulOS » : catalogue des trois éditions" sh -c 'l=$(gulo setup --liste); for a in thunderbird heroic nmap; do echo "$l" | grep -qw "$a" || exit 1; done'
r "profil hunter : gulo-case renvoie au compte d'administration" sh -c 'env -u SUDO_USER runuser -u hunter -- gulo-case liste 2>&1 | grep -q administration'
r "Den : LibreOffice, Skanpage" dpkg-query -W libreoffice-impress skanpage
r "Frenzy : MangoHud, Gamescope, Steam" dpkg-query -W mangohud gamescope steam-installer
r "Hunter : arsenal" dpkg-query -W guymager sleuthkit nmap wireshark
o FIN fin
SONDE
truncate -s 1M "$d/script"
truncate -s 64M "$d/temoin.img"; avant=$(sha256sum < "$d/temoin.img")
cred() { echo "value=io.systemd.credential.binary:$1=$(printf %s "$2" | base64 -w0)"; }
unite='[Unit]
Description=Sonde des profils (tests/master-profils.sh)
[Service]
ExecStart=/bin/sh /dev/disk/by-id/virtio-SCRIPT
'
VM_PLUS="-m 4096 -drive if=none,id=t,format=raw,file=$d/temoin.img -device virtio-blk-pci,drive=t,serial=TEMOIN
  -drive if=none,id=s,format=raw,readonly=on,file=$d/script -device virtio-blk-pci,drive=s,serial=SCRIPT
  -smbios type=11,$(cred systemd.extra-unit.gulos-sonde.service "$unite"),$(cred systemd.unit-dropin.graphical.target $'[Unit]\nWants=gulos-sonde.service\n')" \
  bash tests/vm.sh start "$v"
for ((i = 0; i < 300; i++)); do grep -qa '^P|FIN' "$d/serial.log" 2> /dev/null && break; sleep 2; done
bash tests/vm.sh stop "$v"
l=$(tr -d '\r' < "$d/serial.log" | grep -a '^P|')
echo "$l"
[[ $(sha256sum < "$d/temoin.img") != "$avant" ]] || l+=$'\nP|ECHEC|témoin inchangé'
if grep -q '^P|os|GulOS Master' <<< "$l" && grep -q '^P|FIN' <<< "$l" && ! grep -q '^P|ECHEC' <<< "$l"; then
  echo "vert : $(grep -c '^P|ok' <<< "$l") vérifications"
else echo "ROUGE"; exit 1; fi
