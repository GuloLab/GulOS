#!/bin/bash
# Essais de garde de Burrow sur un système déjà installé (base.qcow2 laissé par burrow.sh), à lancer en root sous
# flock /srv/gulos-work/lourd.lock. Usage : editions/burrow/tests/garde.sh <base.qcow2> [étapes]
# Étapes (toutes par défaut, dans l'ordre) :
#   miroir   Btrfs RAID1 sur deux disques ; Immich dessus ; un disque retiré à chaud : photo lisible, Immich répond,
#            alerte ; disque neuf branché à chaud, remplacer, contrôle d'intégrité propre
#   eteint   serveur éteint à l'heure de la nuit : elle part au démarrage, Immich est sauvegardé, sans alerte (après miroir)
#   smart    alerte SMART de essai (smartd -M test) : journal, gulos-veille en échec (carte « Santé » de la page web)
#   wg       WireGuard : rien n'écoute avant ; activé, un client d'une adresse publique ouvre la page web par le tunnel et
#            pas sans ; désactivé, plus rien
#   hors     sauvegarde hors site sur un disque USB ; refus d'un dossier du disque système ; disque absent signalé
#   compte   compte svc-immich supposé compromis : il pose dans son dossier des liens vers des fichiers de root ; sauvegarder,
#            retirer et installer n'y touchent pas, y compris sur un dossier laissé par l'ancien script
#   maj      mises à jour d'un dépôt d'essai : une qui casse la page web (retour seul), une qui empêche de démarrer (retour
#            seul par le menu de démarrage), une saine avec redémarrage (gardée)
#   degrade  démarrage avec un disque du miroir en moins, puis remplacement
#   restaure restauration d'Immich depuis le disque USB sur une autre machine (couche neuve), photo identique
# Les fichiers de l'édition (includes.chroot de l'arbre) sont posés dans une couche qcow2 de la base, sans la modifier,
# avec un agent root d'essai (canal HTTP, port 8461) : ni mot de passe ni SSH. La VM voit l'hôte en 10.0.2.2.
# En deux moitiés simultanées : « miroir eteint hors compte degrade restaure », et « smart wg maj » avec un autre GULOS_WORK, GARDE_PORT=8462 et FWD=
# (vide : pas de port redirigé).
set -uo pipefail
base=$(realpath "${1:?base.qcow2}"); shift; etapes=${*:-miroir eteint smart wg hors compte maj degrade restaure}
ici=$(cd "$(dirname "$0")" && pwd); racine=$(cd "$ici/../../.." && pwd)
W=${GULOS_WORK:-/srv/gulos-work}/burrow-garde
api() { python3 "$ici/immich_api.py" http://127.0.0.1:22283 "$@"; }
port=${GARDE_PORT:-8461}; . "$ici/commun.sh"
n=garde-a
if [[ ! -f $W/vm-$n/disk.qcow2 || $etapes == miroir* ]]; then rm -f "$W"/{d1,d2,d3,d4,usb,smart}.qcow2 "$W/second"; couche $n; fi
mapfile -t opt < <(disques); demarrer $n "${opt[@]}"
d="agent d'essai joignable"; ok attendre_agent
edition_a_jour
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
eteint)
  # Coupure de courant (quit), puis dernier passage de la minuterie reculé de deux jours : ce que systemd lit au démarrage.
  vmx 'gulo-burrow vu; echo "APT::Periodic::Unattended-Upgrade \"0\";" > /etc/apt/apt.conf.d/99gulos-pause; touch -d "2 days ago" /var/lib/systemd/timers/stamp-gulos-nuit.timer; sync' > /dev/null
  arreter $n; mapfile -t opt < <(disques); demarrer $n "${opt[@]}"; d="après coupure : agent joignable"; ok attendre_agent
  d="nuit manquée : rattrapée au démarrage, Immich sauvegardé, aucune alerte"
  r=$(vmx 'for i in $(seq 120); do [ -n "$(systemctl show -p ExecMainExitTimestamp --value gulos-nuit.service)" ] && break; sleep 3; done
    systemctl show -p Result -p ExecMainExitTimestamp gulos-nuit.service; journalctl -b -u gulos-nuit.service -o cat --no-pager | tail -n 20; echo "alertes=[$(cat /var/log/gulos/alertes 2> /dev/null)]"; rm -f /etc/apt/apt.conf.d/99gulos-pause')
  echo "$r" | sed 's/^/      /'; ok contient 'Result=success' "$r"; ok contient 'immich' "$r"; ok contient 'alertes=\[\]' "$r"; ok contient 'ExecMainExitTimestamp=.' "$r"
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
  depot() { # <version> : paquet burrow-essai publié dans le dépôt d'essai (seule source APT de la VM qui réponde)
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
  d="dépôt d'essai, celui de GulOS disparu, instantanés actifs, burrow-essai 1 installé"
  ok vmx 'mkdir -p /root/apt; [ -e /root/apt/sources.list ] || mv /etc/apt/sources.list /etc/apt/sources.list.d/* /root/apt/ 2>/dev/null; echo "deb [trusted=yes] http://10.0.2.2:'$port'/depot ./" > /etc/apt/sources.list
    sed "s|^URIs:.*|URIs: http://10.0.2.2:'$port'/absent|" /root/apt/gulos.sources > /etc/apt/sources.list.d/gulos.sources # le dépôt de GulOS a disparu
    for i in $(seq 60); do gulo list >/dev/null 2>&1 && break; sleep 5; done; update-grub 2>/dev/null; /usr/lib/gulos/apt-lire -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq burrow-essai >/dev/null && '"$version"' | grep -qx 1'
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
  vmx 'mv /root/apt/sources.list /etc/apt/; mv /root/apt/* /etc/apt/sources.list.d/; true' > /dev/null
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
  mon $n "drive_add 0 $(disque d5)"; mon $n "device_add virtio-blk-pci,drive=d5,id=v5,serial=D5,bus=rp3"; sleep 5
  d="disque encore là, nommé : remplacé, miroir complet"
  r=$(vmx "gulo-burrow remplacer $(par_id virtio-D5) $(par_id virtio-D4) --oui; echo rc=\$?; btrfs scrub start -B /srv/burrow | grep -i error; gulo-burrow etat")
  echo d5 > "$W/second"
  echo "$r" | sed 's/^/      /'; ok contient 'rc=0' "$r"; ok contient 'no errors found' "$r"; ok contient '^OK ' "$r"
  ;;
compte)
  vmx 'gulo-service installer immich 2>&1 | tail -1'
  # Dans la VM : la cible est hors du dossier du service, à root ; les liens sont posés par le compte lui-même.
  piege='D=/srv/burrow/immich C=/root/cible; rm -rf $C; mkdir -p $C/systemd; for f in immich.sql.gz immich.env systemd/a; do echo intact > $C/$f; done
    compte() { (cd / && runuser -u svc-immich -- sh -c "cd $D; $1") 2> /dev/null; }
    pieger() { compte "mv $1 $1.vrai && ln -s $C$2 $1"; }
    defaire() { for i in dump .config/immich.env .config/containers; do [ ! -L $D/$i ] || { rm $D/$i; mv $D/$i.vrai $D/$i; }; done; }
    intact() { [ "$(cat $C/immich.sql.gz $C/immich.env $C/systemd/a | tr -d "\0" | sort -u)" = intact ] && [ "$(stat -c %U $C/* | sort -u)" = root ] || { echo "CIBLE TOUCHÉE :"; ls -lR $C; false; }; }
    sauver() { gulo-service sauvegarder immich --depot /root/depot-compte 2>&1 | tail -2; }
    set -o pipefail'
  d="compte compromis : dump ne se remplace pas par un lien, la sauvegarde passe"
  ok vmx "$piege"'; ! pieger dump && [ ! -L $D/dump ] && sauver && intact'
  d="compte compromis : liens dans .config ; ni sauvegarder, ni retirer, ni installer n'atteignent la cible"
  ok vmx "$piege"'; pieger .config/immich.env /immich.env && pieger .config/containers && { sauver; gulo-service retirer immich garder; gulo-service installer immich; intact; }'
  d="liens de .config retirés : réinstallé, Immich répond"
  ok vmx "$piege"'; defaire; gulo-service retirer immich garder; gulo-service installer immich 2>&1 | tail -1 && curl -fs http://127.0.0.1:2283/api/server/ping && echo'
  d="dossier de l'ancien script, lien déjà posé : sauvegarde refusée, cible intacte"
  ok vmx "$piege"'; chown svc-immich: $D; pieger dump && ! sauver && intact'
  d="lien retiré : la sauvegarde repasse, le dossier et dump sont à root"
  ok vmx "$piege"'; defaire; sauver && intact && [ "$(stat -c %U:%a $D $D/dump | tr "\n" " ")" = "root:750 root:700 " ] && curl -fs http://127.0.0.1:2283/api/server/ping && echo'
  ;;
restaure)
  arreter $n; n=garde-b; couche $n
  demarrer $n -drive "$(disque usb)" -device usb-storage,drive=usb,serial=USB1; attendre_agent
  read -r courriel mdpi < "$W/immich.txt"; id=$(sed -n 2p "$W/immich.txt")
  photo=$racine/branding/editions/burrow/wallpaper-sans-logo.jpg; attendu=$(sha256sum "$photo" | cut -c1-64)
  d="autre machine : Immich restauré depuis le disque hors site, par la commande de la page, phrase tapée"
  t0=$SECONDS
  ok vmx "set -o pipefail; mkdir -p /mnt/hors; mount $(par_id usb-QEMU_QEMU_HARDDISK_USB1-0:0) /mnt/hors && echo '$(cat "$W/cle.txt")' | script -qec 'gulo-service restaurer immich --depot /mnt/hors/burrow' /dev/null | tail -2"
  echo "      restauration : $((SECONDS - t0)) s, images comprises"
  # Immich peut couper une connexion juste après avoir répondu au ping (redémarrage de ses tâches) : jusqu'à 5 essais.
  for i in 1 2 3 4 5; do e=$(api empreinte $courriel "$mdpi" "$id" 2> "$W/api.err") && break; echo "      essai $i : $(tail -n 1 "$W/api.err")"; sleep 15; done
  d="photo retrouvée à l'identique"; ok test "$e" = "$attendu"
  ;;
esac; done
[[ -n ${GARDE_GARDER:-} ]] || arreter $n  # GARDE_GARDER=1 : VM laissée allumée (mise au point)
exit $OK
