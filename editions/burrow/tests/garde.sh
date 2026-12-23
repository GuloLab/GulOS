#!/bin/bash
# Essais de garde de Burrow sur un système déjà installé (base.qcow2 laissé par burrow.sh), à lancer en root sous
# flock /srv/gulos-work/lourd.lock. Usage : editions/burrow/tests/garde.sh <base.qcow2> [étapes]
# Étapes (toutes par défaut, dans l'ordre) :
#   miroir   Btrfs RAID1 sur deux disques ; Immich dessus ; un disque retiré à chaud : photo lisible, Immich répond,
#            alerte ; disque neuf branché à chaud, remplacer, contrôle d'intégrité propre
#   smart    alerte SMART de essai (smartd -M test) : journal, gulos-veille en échec (carte « Santé » de la page web)
#   wg       WireGuard : rien n'écoute avant ; activé, un client d'une adresse publique ouvre la page web par le tunnel et
#            pas sans ; désactivé, plus rien
#   hors     sauvegarde hors site sur un disque USB ; refus d'un dossier du disque système ; disque absent signalé
#   maj      mises à jour d'un dépôt d'essai : une qui casse la page web (retour seul), une qui empêche de démarrer (retour
#            seul par le menu de démarrage), une saine avec redémarrage (gardée)
#   degrade  démarrage avec un disque du miroir en moins, puis remplacement
#   restaure restauration d'Immich depuis le disque USB sur une autre machine (couche neuve), photo identique
# Les fichiers de l'édition (includes.chroot de l'arbre) sont posés dans une couche qcow2 de la base, sans la modifier,
# avec un agent root d'essai (canal HTTP, port 8461) : ni mot de passe ni SSH. La VM voit l'hôte en 10.0.2.2.
set -uo pipefail
base=$(realpath "${1:?base.qcow2}"); shift; etapes=${*:-miroir smart wg hors maj degrade restaure}
ici=$(cd "$(dirname "$0")" && pwd); racine=$(cd "$ici/../../.." && pwd)
W=${GULOS_WORK:-/srv/gulos-work}/burrow-garde; mkdir -p "$W/canal"
OK=0; ok() { if "$@"; then echo "OK    $d"; else echo "ECHEC $d"; OK=1; fi; }
vmx() { mkdir -p "$W/canal/$n"; VMX_DELAI=${VMX_DELAI:-1200} "$ici/vmx.sh" "$W/canal/$n" "$@"; }  # un canal par VM
mon() { echo "$2" | socat - "unix-connect:$W/vm-$1/mon" > /dev/null; sleep 1; }
api() { python3 "$ici/immich_api.py" http://127.0.0.1:22283 "$@"; }
attendre_agent() { for _ in $(seq 120); do VMX_DELAI=5 vmx true > /dev/null 2>&1 && return 0; done; return 1; }
contient() { grep -q -- "$1" <<< "$2"; }

couche() { # <nom> : couche neuve de la base, fichiers de l'édition, agent d'essai
  local v=$W/vm-$1 nbd i m=$W/m
  rm -rf "$v"; mkdir -p "$v" "$m"
  # Agent neuf : il repart de la commande 1. Ensuite, son compteur survit aux redémarrages, celui de l'hôte aussi.
  rm -rf "$W/canal/$1"
  qemu-img create -q -f qcow2 -b "$base" -F qcow2 "$v/disk.qcow2"; cp "${base%.qcow2}.vars" "$v/vars"
  modprobe nbd max_part=16
  for i in $(seq 15 -1 0); do [[ -e /sys/block/nbd$i/pid ]] || { nbd=/dev/nbd$i; break; }; done
  qemu-nbd -c "$nbd" "$v/disk.qcow2"; sleep 2; partprobe "$nbd" 2> /dev/null || true; sleep 1
  mount -o subvol=@ "${nbd}p3" "$m"
  ( cd "$racine/editions/burrow/config/includes.chroot" && find . -type f ) | while read -r i; do
    install -D -m 644 "$racine/editions/burrow/config/includes.chroot/$i" "$m/$i"; done
  chmod 755 "$m"/usr/bin/gulo-burrow "$m"/usr/bin/gulo-service "$m"/etc/grub.d/42_burrow "$m"/etc/smartmontools/run.d/50gulos
  cat > "$m/usr/local/sbin/garde-agent" << 'A'
#!/bin/sh
# Essai seulement : exécute en root les commandes déposées par l'hôte. Le compteur est dans /var/log (@log), qui ne
# revient pas en arrière avec le système : un redémarrage ou un retour arrière ne rejoue aucune commande.
H=http://10.0.2.2:8461/@NOM@; e=/var/log/garde-agent.n; cd /root
n=$(cat $e 2> /dev/null || echo 1)
while :; do
  if curl -fs -o c.sh "$H/$n.sh"; then
    echo $((n + 1)) > $e; sync
    bash c.sh > out 2>&1; echo $? > rc
    curl -s -T out "$H/out.$n"; curl -s -T rc "$H/rc.$n"; n=$((n + 1))
  else sleep 2; fi
done
A
  sed -i "s/@NOM@/$1/" "$m/usr/local/sbin/garde-agent"; chmod 755 "$m/usr/local/sbin/garde-agent"
  printf '[Unit]\nAfter=network-online.target\nWants=network-online.target\n[Service]\nExecStart=/usr/local/sbin/garde-agent\nRestart=always\n[Install]\nWantedBy=multi-user.target\n' \
    > "$m/etc/systemd/system/garde-agent.service"
  # Ce que fait le crochet 0570 de l'édition
  systemctl --root="$m" -q enable garde-agent.service gulos-veille.timer gulos-nuit.timer gulos-mensuel.timer gulos-donnees.service
  systemctl --root="$m" -q disable apt-daily-upgrade.timer
  chmod -x "$m/etc/smartmontools/run.d/10mail"
  rm -f "$m/var/log/garde-agent.n"
  sync; umount -R "$m"; qemu-nbd -d "$nbd" > /dev/null
}

disque() { [[ -f $W/$1.qcow2 ]] || qemu-img create -q -f qcow2 "$W/$1.qcow2" "${2:-6G}"; echo "if=none,id=$1,format=qcow2,file=$W/$1.qcow2"; }
demarrer() { # <nom> [options QEMU] : 4 Go, UEFI et Secure Boot, ports PCIe branchables à chaud (rp1 à rp3)
  local v=$W/vm-$1; shift
  setsid qemu-system-x86_64 -enable-kvm -cpu host -machine q35,smm=on -smp 4 -m 4096 \
    -global driver=cfi.pflash01,property=secure,value=on \
    -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.secboot.fd -drive "if=pflash,format=raw,file=$v/vars" \
    -device pcie-root-port,id=rp1,chassis=1,slot=1 -device pcie-root-port,id=rp2,chassis=2,slot=2 \
    -device pcie-root-port,id=rp3,chassis=3,slot=3 -device qemu-xhci \
    -drive "if=none,id=hd,format=qcow2,file=$v/disk.qcow2" -device virtio-blk-pci,drive=hd,serial=GULOS-VM,bootindex=1 \
    -vga std -display none -nic user,id=n0,model=virtio-net-pci,hostfwd=tcp:127.0.0.1:22283-:2283 \
    -serial "file:$v/serial.log" -monitor "unix:$v/mon,server,nowait" "$@" > "$v/qemu.log" 2>&1 < /dev/null &
  sleep 3
}
arreter() { mon "$1" quit 2> /dev/null; sleep 3; }
# Disques : D1 et D2 (miroir), D3 et D4 (remplaçants), USB (hors site), SMART (disque ATA, qui répond à SMART)
disques() { # [sans D2]
  local o=(-drive "$(disque d1)" -device virtio-blk-pci,drive=d1,id=v1,serial=D1,bus=rp1
    -drive "$(disque usb)" -device usb-storage,drive=usb,serial=USB1 -drive "$(disque smart 1G)" -device ide-hd,drive=smart,bus=ide.2,serial=SMART1)
  local s; s=$(cat "$W/second" 2> /dev/null || echo d2)  # second disque du miroir, après remplacements
  [[ ${1:-} == sans-d2 ]] || o+=(-drive "$(disque $s)" -device virtio-blk-pci,drive=$s,id=v2,serial=${s^^},bus=rp2)
  printf '%s\n' "${o[@]}"
}
par_id() { echo "/dev/disk/by-id/$1"; }

cp "$ici/canal.py" "$W/"; pkill -f "canal.py $W/canal" 2> /dev/null; fuser -k 8461/tcp 2> /dev/null; sleep 1
setsid python3 "$W/canal.py" "$W/canal" 8461 > /dev/null 2>&1 < /dev/null & trap 'pkill -f "canal.py $W/canal"' EXIT
n=garde-a
if [[ ! -f $W/vm-$n/disk.qcow2 || $etapes == miroir* ]]; then rm -f "$W"/{d1,d2,d3,d4,usb,smart}.qcow2 "$W/second"; couche $n; fi
mapfile -t opt < <(disques); demarrer $n "${opt[@]}"
d="agent d'essai joignable"; ok attendre_agent
# Fichiers de l'édition à jour dans la VM (une couche reprise d'un passage précédent garde sinon les anciens)
tar -C "$racine/editions/burrow/config/includes.chroot" -cf "$W/canal/edition.tar" --owner=0 --group=0 --mode=go-w .
vmx 'curl -fs -o /root/e.tar http://10.0.2.2:8461/edition.tar && tar -C / --no-overwrite-dir -xf /root/e.tar && tar -tf /root/e.tar | grep -v /$ | (cd / && xargs chmod 644) && chmod 755 /usr/bin/gulo-burrow /usr/bin/gulo-service /etc/grub.d/42_burrow /etc/smartmontools/run.d/50gulos && systemctl daemon-reload' > /dev/null
v1=$(par_id virtio-D1) v2=$(par_id virtio-D2)

for e in $etapes; do case $e in
miroir)
  d="avant tout : aucun service en échec, rien sur 51820, gulo-burrow etat sans alerte"
  ok vmx 'timeout 300 systemctl is-system-running --wait; [ -z "$(systemctl --failed --no-legend)" ] && ! ss -Hlun | grep -q 51820 && gulo-burrow etat'
  d="miroir créé (Btrfs RAID1, données et métadonnées)"
  r=$(vmx "gulo-burrow miroir $v1 $v2 --oui && btrfs filesystem df /srv/burrow && findmnt -no SOURCE,OPTIONS /srv/burrow")
  echo "$r" | sed 's/^/      /'; ok contient 'Data, RAID1' "$r"
  d="Immich installé sur le miroir"
  ok vmx 'gulo-service installer immich 2>&1 | tail -2; [ "$(df --output=source /srv/burrow/immich | tail -1)" = "$(df --output=source /srv/burrow | tail -1)" ] && findmnt -T /srv/burrow/immich -no TARGET | grep -qx /srv/burrow'
  photo=$racine/branding/editions/burrow/wallpaper-sans-logo.jpg; attendu=$(sha256sum "$photo" | cut -c1-64)
  courriel=essai@example.invalid; mdpi=$(head -c 12 /dev/urandom | base64 | tr -dc A-Za-z0-9)aB1
  printf '%s %s\n' "$courriel" "$mdpi" > "$W/immich.txt"
  api inscrire $courriel "$mdpi"; id=$(api envoyer $courriel "$mdpi" "$photo"); echo "$id" >> "$W/immich.txt"
  vmx 'dd if=/dev/urandom of=/srv/burrow/temoin bs=1M count=200 status=none; sync; sha256sum /srv/burrow/temoin | cut -c1-64 > /root/temoin.sha'
  # Panne : D2 arraché en marche (débranchement à chaud du port PCIe)
  mon $n "device_del v2"; sleep 8
  d="D2 retiré à chaud : la VM ne le voit plus"; ok vmx "! test -b $v2"
  d="disque retiré : Immich répond, la photo est identique"; ok test "$(api empreinte $courriel "$mdpi" "$id")" = "$attendu"
  d="disque retiré : témoin de 200 Mo relu à l'identique, écriture possible"
  ok vmx 'echo 3 > /proc/sys/vm/drop_caches; [ "$(sha256sum /srv/burrow/temoin | cut -c1-64)" = "$(cat /root/temoin.sha)" ] && echo écrit > /srv/burrow/pendant-panne && sync'
  d="disque retiré : gulo-burrow etat le signale, gulos-veille en échec"
  r=$(vmx 'gulo-burrow etat; echo "rc=$?"; systemctl start gulos-veille.service; systemctl is-failed gulos-veille.service')
  echo "$r" | sed 's/^/      /'; ok contient 'un disque manque' "$r"; ok contient '^failed' "$r"
  # Remplacement : D3 neuf branché à chaud
  mon $n "drive_add 0 $(disque d3)"; mon $n "device_add virtio-blk-pci,drive=d3,id=v3,serial=D3,bus=rp3"; sleep 5
  d="D3 neuf branché à chaud, remplacer : miroir complet, sans erreur"
  r=$(vmx "time gulo-burrow remplacer $(par_id virtio-D3) --oui; btrfs filesystem show /srv/burrow; btrfs filesystem df /srv/burrow; btrfs scrub start -B /srv/burrow; gulo-burrow etat")
  echo "$r" | sed 's/^/      /'; ok contient 'no errors found' "$r"; ok contient '^OK ' "$r"
  d="après remplacement : témoin et photo identiques"
  ok vmx '[ "$(sha256sum /srv/burrow/temoin | cut -c1-64)" = "$(cat /root/temoin.sha)" ] && [ -f /srv/burrow/pendant-panne ]'
  echo d3 > "$W/second"
  ok test "$(api empreinte $courriel "$mdpi" "$id")" = "$attendu"
  ;;
smart)
  # smartd est activé, mais Debian ne le lance pas en machine virtuelle (ConditionVirtualization=no) : l'alerte est
  # donc provoquée par un passage unique de smartd (-q onecheck) avec la directive de test -M test.
  d="smartd activé ; disque ATA lisible par SMART"
  ok vmx 'systemctl is-enabled -q smartmontools.service && smartctl -H /dev/disk/by-id/ata-QEMU_HARDDISK_SMART1 | grep -q PASSED'
  d="alerte SMART d'essai : notée, au journal en « crit », gulos-veille en échec ; rien n'est envoyé"
  r=$(vmx 'gulo-burrow vu >/dev/null; printf "%s -m root -M test -M exec /usr/share/smartmontools/smartd-runner\n" $(readlink -f /dev/disk/by-id/ata-QEMU_HARDDISK_SMART1) > /root/smartd-essai.conf
    smartd -c /root/smartd-essai.conf -q onecheck; sleep 3; cat /var/log/gulos/alertes; journalctl -t gulo-burrow -p crit --no-pager -n 3 -o cat
    systemctl is-failed gulos-veille.service; systemctl --failed --no-legend --plain')
  echo "$r" | sed 's/^/      /'; ok contient 'SMART : ' "$r"; ok contient '^failed' "$r"
  d="alerte lue (gulo-burrow vu) : gulos-veille de nouveau vert"
  ok vmx 'gulo-burrow vu && systemctl start gulos-veille.service && ! systemctl is-failed -q gulos-veille.service'
  ;;
wg)
  # Client dans un espace de noms réseau, d'une adresse publique (192.0.2.0/24 : documentation, non routée)
  cl='ip netns add cl; ip link add ve0 type veth peer name ve1; ip link set ve1 netns cl; ip addr add 192.0.2.1/24 dev ve0; ip link set ve0 up
    ip -n cl addr add 192.0.2.2/24 dev ve1; ip -n cl link set ve1 up; ip -n cl link set lo up'
  d="avant activation : rien sur 51820, aucune règle, page web fermée à l adresse publique"
  ok vmx "$cl"'; ! ss -Hlun | grep -q 51820 && ! nft list ruleset | grep -q 51820 && [ "$(ip netns exec cl curl -sk -m 5 -o /dev/null -w %{http_code} https://192.0.2.1:9090/)" = 000 ]'
  d="activé : 51820/udp ouvert ; client public : page web par le tunnel (200), pas sans (000)"
  r=$(vmx 'gulo-burrow wireguard activer && gulo-burrow wireguard ajouter essai$(date +%s) 192.0.2.1 > /root/cl.conf; a=$(awk "/^Address/ {print \$3}" /root/cl.conf); sed -i "/^Address/d; /^#/d" /root/cl.conf
    ip -n cl link add wgc type wireguard && ip netns exec cl wg setconf wgc /root/cl.conf && ip -n cl addr add $a dev wgc && ip -n cl link set wgc up && ip -n cl route add 10.77.0.1/32 dev wgc
    ss -Hlun | grep 51820; echo "tunnel=$(ip netns exec cl curl -sk -m 10 -o /dev/null -w %{http_code} https://10.77.0.1:9090/)"
    echo "direct=$(ip netns exec cl curl -sk -m 5 -o /dev/null -w %{http_code} https://192.0.2.1:9090/)"')
  echo "$r" | sed 's/^/      /'; ok contient 'tunnel=200' "$r"; ok contient 'direct=000' "$r"
  d="désactivé : rien sur 51820, aucune règle, tunnel coupé"
  r=$(vmx 'gulo-burrow wireguard desactiver && ! ss -Hlun | grep -q 51820 && ! nft list ruleset | grep -q 51820 && [ "$(ip netns exec cl curl -sk -m 5 -o /dev/null -w %{http_code} https://10.77.0.1:9090/)" = 000 ] && echo FERME; ip netns del cl; ip link del ve0 2>/dev/null')
  ok contient FERME "$r"
  ;;
hors)
  u=$(par_id usb-QEMU_QEMU_HARDDISK_USB1-0:0)
  d="dossier du disque système refusé comme cible hors site"; ok vmx '! gulo-burrow hors-site /root/pas-ailleurs'
  d="hors site sur le disque USB : sauvegarde chiffrée faite tout de suite"
  r=$(vmx "mkfs.ext4 -q -F -L HORS $u && mkdir -p /mnt/hors && mount $u /mnt/hors && gulo-burrow hors-site /mnt/hors/burrow 2>&1 | tail -4
    restic -r /mnt/hors/burrow --password-file /etc/gulos/sauvegarde.cle snapshots --compact; ls /var/lib/gulos/hors-site.ok")
  echo "$r" | sed 's/^/      /'; ok contient 'immich' "$r"; ok contient 'hors-site.ok' "$r"
  d="contrôle mensuel (btrfs scrub, restic check) : sans alerte"
  ok vmx 'gulo-burrow vu >/dev/null; gulo-burrow _verifier && [ ! -s /var/log/gulos/alertes ] && btrfs scrub status /srv/burrow | grep -q "no errors"'
  d="disque débranché : la nuit le saute et le dit"
  r=$(vmx 'cp /etc/gulos/sauvegarde.cle /root/cle.txt; sync; umount /mnt/hors; gulo-burrow sauvegarder 2>&1 | tail -3')
  echo "$r" | sed 's/^/      /'; ok contient 'absent' "$r"
  vmx 'cat /root/cle.txt' > "$W/cle.txt"
  ;;
maj)
  depot() { # <version> : paquet burrow-essai publié dans le dépôt d'essai (seule source APT de la VM)
    local t=$W/deb r=$W/canal/depot post
    rm -rf "$t" "$r"; mkdir -p "$t/DEBIAN" "$r"
    printf 'Package: burrow-essai\nVersion: %s\nArchitecture: all\nMaintainer: essai <essai@example.invalid>\nDescription: essai de gulo-burrow maj\n' "$1" > "$t/DEBIAN/control"
    case $1 in
      1) post=true ;;
      2) post='systemctl mask cockpit.socket; systemctl stop cockpit.socket cockpit.service' ;;  # casse la page web
      3) post='ln -sf /bin/false /usr/sbin/init; touch /run/reboot-required' ;;               # ne démarre plus
      4) post='touch /run/reboot-required' ;;                                                  # saine, redémarrage
    esac
    printf '#!/bin/sh\n[ "$1" = configure ] || exit 0\n%s\n' "$post" > "$t/DEBIAN/postinst"; chmod 755 "$t/DEBIAN/postinst"
    dpkg-deb -b "$t" "$r/burrow-essai_$1_all.deb" > /dev/null; (cd "$r" && apt-ftparchive packages . > Packages)
  }
  version='dpkg-query -W -f "\${Version}" burrow-essai'
  nuit() { vmx 'rm -f /etc/apt/apt.conf.d/99gulos-pause; systemd-run --collect --unit=essai-nuit gulo-burrow maj > /dev/null; echo lancé'; }
  depot 1
  d="dépôt d'essai seul, instantanés actifs, burrow-essai 1 installé"
  ok vmx 'mkdir -p /root/apt; [ -e /root/apt/sources.list ] || mv /etc/apt/sources.list /etc/apt/sources.list.d/*.list /root/apt/ 2>/dev/null; echo "deb [trusted=yes] http://10.0.2.2:8461/depot ./" > /etc/apt/sources.list
    for i in $(seq 60); do gulo list >/dev/null 2>&1 && break; sleep 5; done; update-grub 2>/dev/null; apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq burrow-essai >/dev/null && '"$version"' | grep -qx 1'
  # A : la mise à jour casse la page web
  depot 2; nuit; sleep 30; attendre_agent
  d="A. page web cassée par la mise à jour : retour seul, burrow-essai 1, page web répond, alerte notée"
  r=$(vmx 'timeout 300 systemctl is-system-running --wait; '"$version"'; echo; curl -sk -o /dev/null -w "web=%{http_code}\n" https://127.0.0.1:9090/; cat /var/log/gulos/alertes')
  echo "$r" | sed 's/^/      /'; ok contient '^1$' "$r"; ok contient 'web=200' "$r"; ok contient 'Mise à jour annulée' "$r"
  # B : la mise à jour empêche de démarrer (init remplacé) et demande un redémarrage
  # Trois démarrages attendus : le nouvel état (init absent : panique, panic=30), l'entrée de retour, l'état rendu
  demarrages() { grep -ac "BdsDxe: starting" "$W/vm-$n/serial.log"; }
  vmx 'gulo-burrow vu' > /dev/null; depot 3; avant=$(demarrages); nuit
  for _ in $(seq 200); do (($(demarrages) >= avant + 3)) && break; sleep 3; done
  d="B. trois démarrages sans clavier ($(($(demarrages) - avant)) : nouvel état qui panique, entrée de retour, état rendu)"
  ok test $(($(demarrages) - avant)) -ge 3
  attendre_agent
  d="B. système qui ne démarre plus : panique, entrée de retour prise seule, burrow-essai 1, page web répond"
  r=$(vmx 'sleep 200; '"$version"'; echo; curl -sk -o /dev/null -w "web=%{http_code}\n" https://127.0.0.1:9090/; cat /var/log/gulos/alertes; grub-editenv list; ls /var/log/gulos/')
  echo "$r" | sed 's/^/      /'; ok contient '^1$' "$r"; ok contient 'web=200' "$r"; ok contient 'ne démarrait pas' "$r"; ok contient 'saved_entry=0' "$r"
  # C : mise à jour saine qui demande un redémarrage : gardée
  vmx 'gulo-burrow vu' > /dev/null; depot 4; nuit; sleep 60; attendre_agent
  d="C. mise à jour saine avec redémarrage : gardée (burrow-essai 4), menu désarmé, aucune alerte"
  r=$(vmx 'sleep 200; '"$version"'; echo; grub-editenv list; [ -e /boot/grub/burrow.cfg ] || [ -e /var/log/gulos/maj ] || echo DESARME; cat /var/log/gulos/alertes 2>/dev/null')
  echo "$r" | sed 's/^/      /'; ok contient '^4$' "$r"; ok contient 'saved_entry=0' "$r"; ok contient DESARME "$r"; ok test "$(grep -c 'annulée' <<< "$r")" = 0
  vmx 'mv /root/apt/sources.list /etc/apt/ 2>/dev/null; true' > /dev/null
  ;;
degrade)
  arreter $n; mapfile -t opt < <(disques sans-d2); demarrer $n "${opt[@]}"; attendre_agent
  d="démarrage avec un disque du miroir en moins : monté, Immich répond, alerte"
  r=$(vmx 'timeout 300 systemctl is-system-running --wait; findmnt -no OPTIONS /srv/burrow; btrfs filesystem show /srv/burrow; cat /var/log/gulos/alertes; for i in $(seq 60); do curl -fs http://127.0.0.1:2283/api/server/ping && break; sleep 3; done')
  echo "$r" | sed 's/^/      /'; ok contient 'degraded' "$r"; ok contient 'un disque en moins' "$r"; ok contient 'pong' "$r"
  mon $n "drive_add 0 $(disque d4)"; mon $n "device_add virtio-blk-pci,drive=d4,id=v4,serial=D4,bus=rp2"; sleep 5
  d="disque neuf : remplacer, miroir complet"
  r=$(vmx "gulo-burrow remplacer $(par_id virtio-D4) --oui && gulo-burrow vu >/dev/null; btrfs scrub start -B /srv/burrow | grep -i error; gulo-burrow etat")
  echo d4 > "$W/second"
  echo "$r" | sed 's/^/      /'; ok contient '^OK ' "$r"
  ;;
restaure)
  arreter $n; n=garde-b; couche $n
  demarrer $n -drive "$(disque usb)" -device usb-storage,drive=usb,serial=USB1; attendre_agent
  read -r courriel mdpi < "$W/immich.txt"; id=$(sed -n 2p "$W/immich.txt")
  photo=$racine/branding/editions/burrow/wallpaper-sans-logo.jpg; attendu=$(sha256sum "$photo" | cut -c1-64)
  d="autre machine : Immich restauré depuis le disque hors site"
  t0=$SECONDS
  ok vmx "printf %s $(cat "$W/cle.txt") > /root/cle.txt; set -o pipefail; mkdir -p /mnt/hors; mount $(par_id usb-QEMU_QEMU_HARDDISK_USB1-0:0) /mnt/hors && gulo-service restaurer immich --depot /mnt/hors/burrow --cle /root/cle.txt 2>&1 | tail -2"
  echo "      restauration : $((SECONDS - t0)) s, images comprises"
  # Immich peut couper une connexion juste après avoir répondu au ping (redémarrage de ses tâches) : jusqu'à 5 essais.
  for i in 1 2 3 4 5; do e=$(api empreinte $courriel "$mdpi" "$id" 2> "$W/api.err") && break; echo "      essai $i : $(tail -n 1 "$W/api.err")"; sleep 15; done
  d="photo retrouvée à l'identique"; ok test "$e" = "$attendu"
  ;;
esac; done
[[ -n ${GARDE_GARDER:-} ]] || arreter $n  # GARDE_GARDER=1 : VM laissée allumée (mise au point)
exit $OK
