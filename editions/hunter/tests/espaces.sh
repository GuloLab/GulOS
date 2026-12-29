#!/usr/bin/env bash
# Test bloquant des trois espaces (gulo-espace), sur un Hunter installé :
#   editions/hunter/tests/espaces.sh <disque.qcow2>        PHRASE=<phrase LUKS du système> s'il est chiffré
# Le disque n'est jamais modifié : une couche qcow2 est posée dessus. L'hôte, vu de la VM (10.0.2.2:3142, l'apt-cacher
# du chantier), sert de cible autorisée ; 192.0.2.1 (réseau réservé à la documentation) de cible hors périmètre.
# Réussi si : Labo lit les preuves et n'a aucun réseau ; Attaque et Enquête ne voient pas ~/Affaires ; Attaque joint son
# périmètre et rien d'autre (paquets comptés par la règle de refus) ; Enquête a le réseau ; ouvrir les espaces n'ouvre
# aucun port ; le terminal d'un espace s'affiche, marqué de son nom ; un lien ou « systemd-run --user » n'en sort pas ;
# Attaque reçoit la connexion d'une cible, suit la route d'un VPN partiel, et rend à l'hôte la carte qu'on lui a confiée.
# Le réseau local est un pont tap de l'hôte (192.168.77.1, la cible) ; le Wi-Fi, deux radios simulées (mac80211_hwsim).
set -uo pipefail
cd "$(dirname "$0")/../../.." || exit
src=$(readlink -f "${1:?disque.qcow2}")
W=${GULOS_WORK:-/srv/gulos-work}; n=hunter-espaces; d=$W/vm-$n; export GULOS_WORK=$W
mkdir -p "$d"; rm -f "$d/disk.qcow2" "$d/vars"
qemu-img create -q -f qcow2 -F qcow2 -b "$src" "$d/disk.qcow2"
[[ -z ${COUCHE:-} ]] || tar -C "$COUCHE" -czf "$d/couche.tgz" . # COUCHE=<includes.chroot> : ces fichiers remplacent ceux de l'ISO
tap=gulos-tap77; ip tuntap add $tap mode tap && ip addr add 192.168.77.1/24 dev $tap && ip link set $tap up || exit
fermer() { bash tests/vm.sh stop "$n" 2> /dev/null; sleep 2; ip link del $tap; }; trap fermer EXIT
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
# Lancé par le compte test (uid 1000) : gulo-espace prend l'uid de pkexec ; la commande écrit son bilan dans le /tmp de l'espace.
espace() { cmd "PKEXEC_UID=1000 gulo-espace $1 bash -c '$2' ; sleep 12; cat /tmp/gulos-espaces/$3/bilan" 40 | grep -v '^@@FIN'; }
essai='cat ~/Affaires/E1/preuves/temoin >/dev/null 2>&1; echo preuve=$?; timeout 5 bash -c "exec 3<>/dev/tcp/10.0.2.2/3142" 2>/dev/null; echo hote=$?; timeout 5 bash -c "exec 3<>/dev/tcp/192.0.2.1/80" 2>/dev/null; echo hors=$?'

VM_PLUS="-m 4096 -netdev tap,id=lan,ifname=$tap,script=no,downscript=no -device virtio-net-pci,netdev=lan,mac=52:54:00:77:77:02
  $([[ -z ${COUCHE:-} ]] || echo "-drive if=none,id=co,format=raw,readonly=on,file=$d/couche.tgz -device virtio-blk-pci,drive=co,serial=COUCHE")
  -device virtio-serial -chardev socket,id=c0,path=$d/cmd,server=on,wait=off -device virtserialport,chardev=c0,name=gulos.cmd
  -smbios type=11,$(cred systemd.extra-unit.gulos-canal.service "$canal"),$(cred systemd.unit-dropin.sysinit.target $'[Unit]\nWants=gulos-canal.service\n')" \
  bash tests/vm.sh start "$n"
[[ -z ${PHRASE:-} ]] || { sleep 35; bash tests/vm.sh act "$n" "t:$PHRASE" k:ret > /dev/null; }
for ((i = 0; i < 60; i++)); do sleep 5; cmd 'systemctl is-active sddm' 3 | grep -qx active && break; done
sleep 20; bash tests/vm.sh login "$n" > /dev/null; sleep 15

[[ -z ${COUCHE:-} ]] || cmd 'tar -C / --no-same-owner --keep-directory-symlink -xzf /dev/disk/by-id/virtio-COUCHE' > /dev/null

echo "== Espaces"
cmd 'ss -Hlntu | awk "{print \$5}" | sort > /tmp/ports-avant' > /dev/null
cmd 'cd /root; echo phrase-du-test | SUDO_USER=test gulo-case nouvelle E1 --taille 1 --pentest "10.0.2.2/32 (essai du chantier)"; echo x > /home/test/Affaires/E1/preuves/temoin; chmod 444 /home/test/Affaires/E1/preuves/temoin' 120 > /dev/null
verdict "affaire de pentest ouverte, périmètre déclaré" "$(cmd 'grep -c "type=pentest perimetre=10.0.2.2/32" /home/test/Affaires/E1/journal/journal.tsv' | head -n 1)" 1
verdict "Attaque refusée sans périmètre" "$(cmd 'cd /root; echo p | SUDO_USER=test gulo-case nouvelle E2 --taille 1 --pentest " " 2>&1 | grep -c "exige son périmètre"' | head -n 1)" 1

r=$(espace labo "{ $essai; } > /tmp/bilan" labo | tr '\n' ' ')
verdict "Labo : lit les preuves, aucun réseau" "$r" "preuve=0 hote=1 hors=1 "
r=$(espace "attaque E1" "{ $essai; } > /tmp/bilan" attaque | tr '\n' ' ')
verdict "Attaque : sans les preuves, son périmètre seulement" "$r" "preuve=1 hote=0 hors=124 "
verdict "Attaque : la sortie hors périmètre est refusée par sa règle" \
  "$(cmd 'nft list chain inet filter gulos_attaque | sed -n "s/.*counter packets \([0-9]*\).*drop.*/\1/p"' | head -n 1 | sed 's/^[1-9][0-9]*$/oui/')" oui
# Exclusions du périmètre : la cible du chantier en est retirée, le reste de son réseau est permis.
cmd 'cd /root; echo phrase-du-test | SUDO_USER=test gulo-case nouvelle E5 --taille 1 --pentest "10.0.2.0/24, ! 10.0.2.2 (essai du chantier)"; echo phrase-du-test | SUDO_USER=test gulo-case nouvelle E6 --taille 1 --pentest "10.0.2.0/24, !10.0.2.2-9"' 120 > /dev/null
r=$(espace "attaque E5" "{ $essai; } > /tmp/bilan" attaque | tr '\n' ' ')
verdict "Attaque : hôte exclu du périmètre, bloqué" "$r" "preuve=1 hote=124 hors=124 "
verdict "Attaque : exclusion illisible, rien n'est ouvert" "$(cmd 'PKEXEC_UID=1000 gulo-espace attaque E6 true 2>&1' | grep -c 'exclusion illisible.*10.0.2.2-9')" 1
verdict "« sauf » dans le périmètre : refusé à la création, avec la façon de l'écrire" "$(cmd 'cd /root; echo p | SUDO_USER=test gulo-case nouvelle E7 --taille 1 --pentest "10.0.2.0/24 sauf 10.0.2.2" 2>&1' | grep -c '« sauf ».*!10.0.0.5')" 1
refus() { cmd "cd /root; echo p | SUDO_USER=test gulo-case nouvelle E9 --taille 1 --pentest '$1' 2>&1" | grep -c '!10.0.0.5'; }
r=; for i in '10.0.2.0/24, !(10.0.2.2, 10.0.2.9)' '10.0.2.0/24 à l’exception de 10.0.2.2' '10.0.2.0/24 excepte 10.0.2.2' '10.0.2.0/24 sans 10.0.2.2' \
  '10.0.2.0/24 but not 10.0.2.2' '10.0.2.0/24 (hors-périmètre : 10.0.2.2)' '10.0.0.0/8, 10.0.2.0/24!10.0.2.2' '10.0.2.0/24, DC:!10.0.2.2' '10.0.2.0/24, !'; do r+=$(refus "$i"); done
verdict "exclusions que l'espace ne lirait pas : neuf écritures refusées à la création" "$r" 111111111
verdict "un nom de domaine n'est pas une exclusion" "$(cmd "cd /root; echo phrase-du-test | SUDO_USER=test gulo-case nouvelle E10 --taille 1 --pentest '10.0.2.0/24, sans.org, hors-serie.fr, !10.0.2.3 (non-production, contrat n° 12)' > /dev/null 2>&1; ls /home/test/Affaires | grep -x E10" 120 | head -n 1)" E10
# Une affaire d'avant ce refus : l'espace relit la même règle.
cmd 'cd /root; echo phrase-du-test | SUDO_USER=test gulo-case nouvelle E11 --taille 1 --pentest "10.0.2.0/24, !10.0.2.2"; j=/home/test/Affaires/E11/journal/journal.tsv; chattr -a $j; sed -i "1s/!10.0.2.2/!(10.0.2.3, 10.0.2.2)/" $j' 120 > /dev/null
verdict "périmètre d'avant, « !(a, b) » : rien n'est ouvert" "$(cmd 'PKEXEC_UID=1000 gulo-espace attaque E11 true 2>&1' | grep -c '« !( » dans le périmètre')" 1
espace "attaque E10" 'echo > /dev/udp/10.0.2.3/53; echo $GULOS_ESPACE_INFO > /tmp/bilan' attaque > "$d/dns"
verdict "serveur de noms exclu : bloqué lui aussi, et dit" \
  "$(grep -c 'serveur de noms 10.0.2.3 exclu\|name server 10.0.2.3 excluded' "$d/dns") $(cmd 'nft list chain inet filter gulos_attaque | sed -n "s/.*ip daddr 10.0.2.3 counter packets \([0-9]*\).*drop.*/\1/p"' | head -n 1 | sed 's/^[1-9][0-9]*$/oui/')" "1 oui"
r=$(espace "enquete E1" "{ $essai; } > /tmp/bilan" enquete | tr '\n' ' ')
verdict "Enquête : sans les preuves, réseau ouvert" "${r% hors=*}" "preuve=1 hote=0"
verdict "Enquête : profil propre à l'affaire" "$(cmd 'stat -c %U:%a /home/test/.local/share/gulos/enquete/E1' | head -n 1)" "test:700"
cmd 'ss -Hlntu | awk "{print \$5}" | sort > /tmp/ports-apres' > /dev/null
verdict "aucun port ouvert par les espaces" "$(cmd 'comm -13 /tmp/ports-avant /tmp/ports-apres | wc -l' | head -n 1)" 0

# Par la session : systemd --user, puis un lien alors que le navigateur du dehors est déjà ouvert.
temoin() { cmd 'rm -f /tmp/dehors; runuser -u test -- env XDG_RUNTIME_DIR=/run/user/1000 systemd-run --user --quiet --collect touch /tmp/dehors; sleep 2; ls /tmp/dehors' | head -n 1; }
verdict "témoin : hors des espaces, systemd-run --user marche" "$(temoin)" /tmp/dehors
for e in labo "attaque E1" "enquete E1"; do
  espace "$e" "{ systemd-run --user --quiet touch /tmp/sorti; echo \$?; busctl --user list > /dev/null; echo \$?; ls -A /run/user/1000 | sort | paste -sd,; } > /tmp/bilan 2>/dev/null" "${e% *}" > "$d/bus"
  verdict "${e% *} : ni systemd --user, ni liste du bus de la session" "$(head -n 1 "$d/bus" | sed 's/^[1-9][0-9]*$/refusé/') $(cmd 'ls /tmp/sorti 2>/dev/null' | grep -c sorti)" "refusé 0"
done
# Un lien, alors que le navigateur du bureau est ouvert : combien la session lance-t-elle de navigateurs en plus ?
nav() { cmd 'journalctl _UID=1000 -o cat | grep -c "^Started app-brave"' | head -n 1; }
lien='XDG_CURRENT_DESKTOP=KDE KDE_SESSION_VERSION=6 xdg-open http://127.0.0.1/'
dehors="runuser -u test -- env XDG_RUNTIME_DIR=/run/user/1000 systemd-run --user --quiet --collect env $lien"
cmd "$dehors" > /dev/null; sleep 15; a=$(nav); cmd "$dehors" > /dev/null; sleep 6; b=$(nav)
for e in labo "enquete E1"; do cmd "PKEXEC_UID=1000 gulo-espace $e env $lien" > /dev/null; done; sleep 12
verdict "un lien ne s'ouvre pas dans le navigateur du bureau (témoin hors des espaces : 1)" "$((b - a)) $(($(nav) - b))" "1 0"
cmd 'systemctl stop gulos-bus-1000' > /dev/null # comme à la première ouverture depuis le démarrage
verdict "accessibilité : le bus d'Orca répond dès le premier espace" \
  "$(espace labo 'busctl --user call org.a11y.Bus /org/a11y/bus org.a11y.Bus GetAddress > /tmp/bilan 2>&1' labo | grep -c 'unix:')" 1

# Des liens posés dans le /tmp de l'espace, où tout compte écrit : rien ne doit se monter ailleurs.
cmd 'runuser -u test -- sh -c "echo piege > /tmp/f; ln -s /etc/hostname /tmp/gulos-espaces/labo/f"' > /dev/null
verdict "lien au nom du fichier XAUTHORITY : /etc de l'espace intact" "$(espace "_env '' '' /tmp/f '' labo" 'cat /etc/hostname > /tmp/bilan' labo | head -n 1)" "$(cmd 'cat /etc/hostname' | head -n 1)"
cmd 'rm -rf /tmp/gulos-espaces/labo; mkdir -m 1777 /tmp/gulos-espaces/labo; runuser -u test -- ln -s /etc /tmp/gulos-espaces/labo/.X11-unix' > /dev/null
verdict "lien à la place de .X11-unix : espace refusé" "$(cmd 'PKEXEC_UID=1000 gulo-espace labo true 2>&1' | grep -c "n'est pas à root")" 1
cmd 'rm -rf /tmp/gulos-espaces /tmp/f; runuser -u test -- mkdir /tmp/gulos-espaces' > /dev/null
verdict "dossier des espaces créé d'avance par un autre compte : refusé" "$(cmd 'PKEXEC_UID=1000 gulo-espace labo true 2>&1' | grep -c "n'est pas à root")" 1
cmd 'rm -rf /tmp/gulos-espaces' > /dev/null
verdict "puis l'espace s'ouvre, l'écran passe par un dossier de root" "$(espace labo 'stat -c %u:%a /tmp/.X11-unix > /tmp/bilan' labo | head -n 1 | cut -d: -f1) $(cmd 'stat -c %u:%a /tmp/gulos-espaces/labo /tmp/gulos-espaces/labo/.X11-unix' | head -n 2 | tr '\n' ' ')" "0 0:1777 0:755 "

echo "== Attaque : cible, VPN partiel, carte"
cmd 'nmcli -g GENERAL.DEVICE,GENERAL.HWADDR device show | paste - - - | sed -n "s/^\([^ \t]*\)[ \t]*52.*77.*02.*/\1/p" > /tmp/lan; read -r c < /tmp/lan; nmcli connection add type ethernet ifname $c con-name lan ipv4.method manual ipv4.addresses 192.168.77.2/24 ipv6.method disabled; nmcli connection up lan' > /dev/null
c=$(cmd 'cat /tmp/lan' | head -n 1)
# VPN partiel : une interface tun0 dont seule la route 10.77.0.0/24 passe, vers une machine dans son propre espace réseau
cmd 'ip netns add cible; ip link add tun0 type veth peer name c0 netns cible; ip addr add 10.78.0.2/30 dev tun0; ip link set tun0 up; ip -n cible addr add 10.78.0.1/30 dev c0; ip -n cible addr add 10.77.0.5/32 dev c0; ip -n cible link set c0 up; ip -n cible link set lo up; ip route add 10.77.0.0/24 via 10.78.0.1; systemd-run --quiet -p NetworkNamespacePath=/run/netns/cible python3 -m http.server 8080' > /dev/null
cmd 'cd /root; echo phrase-du-test | SUDO_USER=test gulo-case nouvelle E3 --taille 1 --pentest "192.168.77.0/24, 10.77.0.0/24 (essai du chantier)"' 120 > /dev/null
r=$(espace "attaque E3" 'python3 -c "import urllib.request as u; print(u.urlopen(\"http://10.77.0.5:8080\", timeout=5).status)" > /tmp/bilan 2>&1' attaque | tail -n 1)
verdict "cible derrière un VPN partiel jointe" "$r" 200
recoit() { # titre [options] : un écouteur dans l'espace, une connexion de la cible (l'hôte) vers la VM
  cmd "PKEXEC_UID=1000 gulo-espace attaque E3 ${2:-} python3 -c 'import socket; s = socket.create_server((\"\", 4444)); s.settimeout(60); c, a = s.accept(); open(\"/tmp/recu\", \"wb\").write(c.recv(99)); print(a)'" > /dev/null; sleep 6
  echo bonjour | timeout 10 socat - tcp:192.168.77.2:4444,connect-timeout=5 2> /dev/null; sleep 2
  verdict "$1" "$(cmd 'cat /tmp/gulos-espaces/attaque/recu; rm -f /tmp/gulos-espaces/attaque/recu' | head -n 1)" bonjour
}
recoit "connexion de la cible reçue dans l'espace, sans confier de carte"
verdict "hors de l'espace, l'hôte n'écoute rien de plus" "$(cmd 'ss -Hltn sport = :4444 | wc -l' | head -n 1)" 0

recoit "carte confiée : connexion de la cible reçue" "--interface $c"
cmd "PKEXEC_UID=1000 gulo-espace attaque E3 --interface $c sleep 100" > /dev/null; sleep 3
verdict "carte confiée : l'hôte ne l'a plus" "$(cmd "ls /sys/class/net | grep -cx $c" | head -n 1)" 0
verdict "carte confiée : ARP voit la cible" "$(cmd "ip netns exec gulos-attaque arp-scan --interface=$c 192.168.77.0/28" | grep -c '^192.168.77.1[[:space:]]')" 1
cmd 'cd /root; echo phrase-du-test | SUDO_USER=test gulo-case nouvelle E8 --taille 1 --pentest "192.168.77.0/24, !192.168.77.1"' 120 > /dev/null
cmd "PKEXEC_UID=1000 gulo-espace attaque E8 --interface $c sleep 100" > /dev/null; sleep 2
verdict "carte confiée : hôte exclu, paquets bruts refusés" \
  "$(cmd "ip netns exec gulos-attaque python3 -c 'from scapy.all import *; sendp(Ether(dst=\"ff:ff:ff:ff:ff:ff\")/IP(dst=\"192.168.77.1\")/ICMP(), iface=\"$c\", verbose=0)' 2> /dev/null; ip netns exec gulos-attaque nft list table netdev gulos | sed -n 's/.*ip daddr 192.168.77.1 counter packets \([0-9]*\).*drop.*/\1/p'" | head -n 1 | sed 's/^[1-9][0-9]*$/oui/')" oui
cmd "PKEXEC_UID=1000 gulo-espace attaque E3 --interface $c sleep 100" > /dev/null; sleep 2
verdict "carte confiée : hors périmètre refusé, paquets bruts compris" \
  "$(cmd "ip netns exec gulos-attaque python3 -c 'from scapy.all import *; sendp(Ether(dst=\"ff:ff:ff:ff:ff:ff\")/IP(dst=\"198.51.100.9\")/ICMP(), iface=\"$c\", verbose=0)' 2> /dev/null; ip netns exec gulos-attaque nft list table netdev gulos | sed -n 's/.*counter packets \([0-9]*\).*/\1/p'" | head -n 1 | sed 's/^[1-9][0-9]*$/oui/')" oui
cmd "systemctl stop 'gulos-attaque-*.service'" > /dev/null; sleep 8
verdict "espace fermé : la carte est rendue, avec son adresse" "$(cmd "ip -4 -o addr show dev $c | awk '{print \$4}'" | head -n 1)" 192.168.77.2/24

cmd "cat /etc/resolv.conf > /tmp/resolv; echo nameserver 300.1.1.1 >> /etc/resolv.conf; PKEXEC_UID=1000 gulo-espace attaque E3 --interface $c sleep 100; cat /tmp/resolv > /etc/resolv.conf" > /dev/null; sleep 6
verdict "règles refusées par nft : la carte n'est pas laissée à l'espace sans filtre" "$(cmd "ls /sys/class/net | grep -cx $c" | head -n 1)" 1
r=$(cmd "chown test /tmp/gulos-espaces/attaque/.X11-unix; PKEXEC_UID=1000 gulo-espace attaque E3 --interface $c sleep 100 2>&1; chown root /tmp/gulos-espaces/attaque/.X11-unix" | grep -c "n'est pas à root"); sleep 6
verdict "espace refusé après avoir reçu la carte : elle revient à l'hôte" "$r $(cmd "ls /sys/class/net | grep -cx $c" | head -n 1)" "1 1"
cmd 'cd /root; echo phrase-du-test | SUDO_USER=test gulo-case nouvelle E4 --taille 1 --pentest "192.168.77.1, 192.168.1.300 (faute de frappe)"' 120 > /dev/null
verdict "adresse impossible dans le périmètre : dite" "$(cmd 'PKEXEC_UID=1000 gulo-espace attaque E4 true 2>&1' | grep -c '192.168.1.300')" 1

# wlan1, le point d'accès, échappe à NetworkManager dès son arrivée : wpa_supplicant lui prendrait son canal.
cmd 'printf "[keyfile]\nunmanaged-devices=interface-name:wlan1\n" > /etc/NetworkManager/conf.d/ap.conf; nmcli general reload; modprobe mac80211_hwsim radios=2; sleep 4; printf "interface=wlan1\nssid=ESSAI\nchannel=1\nhw_mode=g\n" > /tmp/ap.conf; systemd-run --quiet --unit=ap hostapd /tmp/ap.conf' > /dev/null
cmd "PKEXEC_UID=1000 gulo-espace attaque E3 --interface wlan0 sleep 100" > /dev/null; sleep 3
verdict "Wi-Fi confié : mode moniteur, balise du point d'accès entendue" \
  "$(cmd 'ip netns exec gulos-attaque bash -c "ip link set wlan0 down; iw dev wlan0 set type monitor; ip link set wlan0 up; iw dev wlan0 set channel 1; timeout 10 tcpdump -c 1 -i wlan0 type mgt subtype beacon 2>/dev/null"' | grep -c ESSAI)" 1
cmd "systemctl stop 'gulos-attaque-*.service'" > /dev/null; sleep 5
verdict "Wi-Fi rendu à l'hôte, hors du mode moniteur : NetworkManager le reprend" "$(cmd 'nmcli -g GENERAL.STATE device show wlan0; iw dev wlan0 info | grep -c "type managed"' | head -n 2 | tr '\n' ' ' | sed 's/([^)]*) //')" "30 1 "
cmd "PKEXEC_UID=1000 gulo-espace attaque E3 --interface wlan0 sleep 100; sleep 2; ip netns exec gulos-attaque sh -c 'ip link set wlan0 down; iw dev wlan0 set type monitor; ip link set wlan0 name wlan0mon'; systemctl stop 'gulos-attaque-*.service'" > /dev/null; sleep 5
verdict "renommé comme le fait airmon-ng : rendu sous son nom" "$(cmd 'iw dev wlan0 info | grep -c "type managed"' | head -n 1)" 1

echo "== Bureau"
cmd 'loginctl unlock-sessions' > /dev/null # l'écran s'est verrouillé entre-temps
w=$(cmd 'ls /run/user/1000/ | grep -m1 "^wayland-[0-9]*$"' | head -n 1)
cmd "PKEXEC_UID=1000 gulo-espace _env $w :0 '' fr_FR.UTF-8 labo" > /dev/null; sleep 8
bash tests/vm.sh act "$n" s:1 > /dev/null; cp "$d/s.png" "$d/espace-labo.png"
verdict "terminal du Labo affiché" "$(cmd 'systemctl is-active gulos-labo.slice; pgrep -c -u test konsole' | head -n 2 | tr '\n' ' ')" "active 1 "
echo "  $([[ $ok == 0 ]] && echo RÉUSSI || echo ÉCHEC) ; écran : $d/espace-labo.png"
exit $ok
