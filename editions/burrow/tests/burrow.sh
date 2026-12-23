#!/bin/bash
# Essais de Burrow, de l'ISO à la restauration d'Immich sur une installation neuve. À lancer en root, dans WSL ou Linux.
# Usage : GULOS_TEST_MDP=… editions/burrow/tests/burrow.sh <iso>      (compte test « test », mot de passe donné par l'appelant)
# Étapes : installation (Calamares sous cage, Secure Boot) ; boot.sh ; page web (web.sh) ; Immich installé, photo envoyée,
# sauvegarde sur un second disque ; installation neuve (couche qcow2 du disque propre) ; restauration ; photo retrouvée.
# Les commandes passent par un canal HTTP (canal.py, agent-vm.sh) car la VM n'a pas de SSH.
# Positions de souris calées sur 1280x800 (Calamares plein écran sous cage). La VM voit l'hôte en 10.0.2.2.
set -uo pipefail
iso=$(realpath "${1:?iso}"); mdp=${GULOS_TEST_MDP:?mot de passe de test}
ici=$(cd "$(dirname "$0")" && pwd); racine=$(cd "$ici/../../.." && pwd)
export GULOS_WORK=${GULOS_WORK:-/srv/gulos-work}; W=$GULOS_WORK/burrow-essai; mkdir -p "$W/canal"
vm() { bash "$racine/tests/vm.sh" "$@"; }
vmx() { "$ici/vmx.sh" "$W/canal" "$@"; }
OK=0; ok() { if "$@"; then echo "OK    $d"; else echo "ECHEC $d"; OK=1; fi; }

attendre_rapport() { for _ in $(seq 100); do grep -q GULOS-END "$GULOS_WORK/vm-$1/serial.log" 2>/dev/null && break; sleep 3; done; }
ouvrir_agent() { # <vm> : session sur tty2, puis l'agent (touches AZERTY de vm.sh : pas de | ni de _)
  vm act "$1" k:alt-f2 s:2 t:test k:ret s:2 "t:$mdp" k:ret s:3 t:curl k:spc t:-so k:spc t:a.sh k:spc t:http://10.0.2.2:8099/agent.sh k:ret s:3 \
    t:sudo k:spc t:sh k:spc t:a.sh k:ret s:7 "t:$mdp" k:ret s:3 > /dev/null
}

cp "$ici"/canal.py "$ici"/connexion.py "$ici"/immich_api.py "$W/"; cp "$ici/agent-vm.sh" "$W/canal/agent.sh"
rm -f "$W"/canal/[0-9]* "$W"/canal/out.* "$W"/canal/rc.* "$W/canal/.n"
pkill -f "canal.py $W/canal" 2>/dev/null; setsid python3 "$W/canal.py" "$W/canal" 8099 > /dev/null 2>&1 < /dev/null & trap 'pkill -f "canal.py $W/canal"' EXIT

# 1. Installation (GULOS_SANS_INSTALL=1 : reprend base.qcow2 d'un passage précédent)
n=bw-i
if [[ -z ${GULOS_SANS_INSTALL:-} ]]; then
vm stop $n 2>/dev/null; rm -rf "$GULOS_WORK/vm-$n"; mkdir -p "$GULOS_WORK/vm-$n"
vm start $n "$iso"; attendre_rapport $n
vm act $n c:1143,777 s:4 c:1143,777 s:4 c:1143,777 s:5 c:188,93 s:3 c:1143,777 s:6 \
  c:280,77 t:test s:1 c:280,189 t:burrow "c:280,245" "t:$mdp" "c:485,245" "t:$mdp" s:2 c:1143,777 s:5 c:1143,777 s:3 c:637,429 s:200 > /dev/null
d="installation terminée (barre latérale « Terminer » en couleur d'accent)"
vm act $n s:0 > /dev/null; sleep 150; vm act $n s:0 > /dev/null; cp "$GULOS_WORK/vm-$n/s.png" "$W/fin-installation.png"
echo "  capture : $W/fin-installation.png (à regarder : « Installation terminée »)"
vm stop $n; sleep 3
cp "$GULOS_WORK/vm-$n/disk.qcow2" "$W/base.qcow2"; cp "$GULOS_WORK/vm-$n/vars" "$W/base.vars"
fi
vm stop $n 2>/dev/null; sleep 3; rm -rf "$GULOS_WORK/vm-$n"; mkdir -p "$GULOS_WORK/vm-$n"
qemu-img create -q -f qcow2 -b "$W/base.qcow2" -F qcow2 "$GULOS_WORK/vm-$n/disk.qcow2"; cp "$W/base.vars" "$GULOS_WORK/vm-$n/vars"

# 2. Démarrage, page web
export VM_NET=",hostfwd=tcp:127.0.0.1:19090-:9090,hostfwd=tcp:127.0.0.1:12283-:2283"
[[ -f $W/sauv.qcow2 ]] || qemu-img create -q -f qcow2 "$W/sauv.qcow2" 6G
export VM_PLUS="-drive if=none,id=sv,format=qcow2,file=$W/sauv.qcow2 -device virtio-blk-pci,drive=sv,serial=SAUV"
vm start $n; attendre_rapport $n
d="installé : aucun service en échec, 9090 seul à l'écoute"
ok grep -qE '^failed=$' <(tr -d '\r' < "$GULOS_WORK/vm-$n/serial.log" | sed -n '/GULOS-BEGIN/,/GULOS-END/p')
ouvrir_agent $n
[[ -n ${GULOS_SANS_WEB:-} ]] || GULOS_TEST_MDP=$mdp "$ici/web.sh" "$W/canal" https://127.0.0.1:19090 test || OK=1

# 3. Immich, photo, sauvegarde
vmx 'gulo-service installer immich 2>&1 | tail -3'
photo=$racine/branding/editions/burrow/wallpaper-sans-logo.jpg
api() { python3 "$W/immich_api.py" http://127.0.0.1:12283 "$@"; }
courriel=essai@example.invalid; mdpi=$(head -c 12 /dev/urandom | base64 | tr -dc A-Za-z0-9)aB1
api inscrire $courriel "$mdpi"; id=$(api envoyer $courriel "$mdpi" "$photo"); sleep 5
vmx 'mkfs.ext4 -q -L SAUV /dev/disk/by-id/virtio-SAUV && mkdir -p /mnt/sauv && mount /dev/disk/by-id/virtio-SAUV /mnt/sauv && gulo-service sauvegarder immich --depot /mnt/sauv/depot 2>&1 | tail -4'
cle=$(vmx 'cat /etc/gulos/sauvegarde.cle'); vmx 'sync; umount /mnt/sauv' > /dev/null
vm stop $n; sleep 4

# 4. Installation neuve, restauration
b=bw-b; vm stop $b 2>/dev/null; rm -rf "$GULOS_WORK/vm-$b"; mkdir -p "$GULOS_WORK/vm-$b"
qemu-img create -q -f qcow2 -b "$W/base.qcow2" -F qcow2 "$GULOS_WORK/vm-$b/disk.qcow2"; cp "$W/base.vars" "$GULOS_WORK/vm-$b/vars"
rm -f "$W"/canal/[0-9]* "$W"/canal/out.* "$W"/canal/rc.* "$W/canal/.n"
vm start $b; attendre_rapport $b; ouvrir_agent $b
vmx "printf %s $cle > /root/cle.txt; mkdir -p /mnt/sauv; mount /dev/disk/by-id/virtio-SAUV /mnt/sauv; id svc-immich >/dev/null 2>&1 && echo DEJA-INSTALLE; gulo-service restaurer immich --depot /mnt/sauv/depot --cle /root/cle.txt 2>&1 | tail -2"
attendu=$(sha256sum "$photo" | cut -c1-64); recu=$(api empreinte $courriel "$mdpi" "$id")
d="photo retrouvée à l'identique sur l'installation neuve ($recu)"; ok test "$recu" = "$attendu"
vm stop $b
exit $OK
