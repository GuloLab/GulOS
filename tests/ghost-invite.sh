#!/bin/bash
# Partie de tests/ghost.sh qui s'exécute en root sur l'hôte Ghost. Sortie : « T|essai|code attendu|code obtenu|détail ».
# Porte d'essai : un shell root dans chaque VM par son port série, ouvert par une copie modifiée de gulo-ghost.
# Le port reste ouvert de stty à bash : refermé un instant après PRET, une commande envoyée aussitôt pouvait perdre son début.
export LC_ALL=C.UTF-8 LANG=fr_FR.UTF-8; E=/run/essai; mkdir -p $E; touch $E/debut # repère : fichiers de l'hôte écrits pendant l'essai
cat > /usr/sbin/cree-essai <<'C'
#!/bin/bash
b64() { printf "$1" | base64 -w0; }
e="<entry>io.systemd.credential.binary:systemd.extra-unit.essai.service=$(b64 '[Unit]\nDefaultDependencies=no\nAfter=basic.target\n[Service]\nExecStart=/bin/bash -c "exec < /dev/ttyS0 > /dev/ttyS0 2>&1; stty raw -echo; echo PRET; cat | bash"\n')</entry>"
e+="<entry>io.systemd.credential.binary:systemd.unit-dropin.multi-user.target=$(b64 '[Unit]\nWants=essai.service\n')</entry>"
if grep -q '<oemStrings>' "$1"; then sed -i "s|</oemStrings>|$e</oemStrings>|" "$1"
else sed -i "s|</os>|<smbios mode='sysinfo'/></os><sysinfo type='smbios'><oemStrings>$e</oemStrings></sysinfo>|" "$1"; fi
virsh -q create "$1" || exit
n=$(sed -n 's|.*<name>\(.*\)</name>.*|\1|p' "$1"); p=$(virsh ttyconsole "$n"); stty -F "$p" raw -echo
setsid cat "$p" > /run/essai/$n.log 2> /dev/null < /dev/null &
C
chmod +x /usr/sbin/cree-essai; sed 's/^  virsh -q create/  cree-essai/' /usr/bin/gulo-ghost > /usr/sbin/gg; chmod +x /usr/sbin/gg
pret() { local i; for i in $(seq 240); do grep -qa PRET $E/$1.log 2> /dev/null && return; [[ -e $E/$1.log ]] || break; sleep 1; done; return 1; }
va() { # vm commande [secondes] : exécute dans la VM et rend la sortie ; la commande est tuée au délai, jamais laissée en retard
  local p i k; k=$(date +%s%N); p=$(virsh ttyconsole "$1") || return
  printf 'cat > /tmp/c <<"FINC"\n%s\nFINC\ntimeout %s bash /tmp/c < /dev/null; echo; echo "FIN-"%s\n' "$2" "${3:-60}" $k > "$p"
  for ((i = 0; i < (${3:-60} + 20) * 5; i++)); do grep -qa "^FIN-$k" $E/$1.log && break; sleep .2; done
  tr -d '\r' < $E/$1.log | awk -v b=FIN-$k '{l[NR]=$0} $0==b{e=NR} END{if(!e){print "(pas de réponse)";exit} for(i=e-1;i>0&&l[i]!~/^(FIN-[0-9]+|PRET)$/;i--); for(i++;i<e;i++) if(l[i]!="") print l[i]}'
}
T() { echo "T|$1|$2|$3|$(echo "${4:-}" | tr '\n|' '  ' | cut -c1-150)|$(date +%s)"; } # la date sert au relevé des durées
dit() { [[ $2 == *$1* ]]; echo $?; } # 0 si $2 contient $1
debranche() { # carte délai : NetworkManager a vu le câble débranché (appareil « indisponible »), au plus délai secondes
  local i; for ((i = 0; i < $2 * 5; i++)); do [[ $(nmcli -g GENERAL.STATE device show "$1" 2> /dev/null) == 20* ]] && return; sleep .2; done; }
refus_hote() { # « nom|commande » par ligne : chaque commande doit échouer ; toutes à la fois, rendues dans l'ordre
  local i=0 j n c p=(); while IFS='|' read -r n c; do { bash -c "$c" > /dev/null 2>&1 < /dev/null; T "$n" refus $?; } > $E/m$i & p+=($!); i=$((i + 1)); done
  wait "${p[@]}"; for ((j = 0; j < i; j++)); do cat $E/m$j; done; }
WEB='for i in $(seq 40); do curl -s -m 40 https://check.torproject.org/api/ip 2> /dev/null && break; sleep 3; done' # nouvel essai 3 s après un échec ; va le coupe à son délai (130 s)
tor_pret() { va "passerelle-$1" 'for i in $(seq 180); do [ "$(cat /run/tor/log 2>/dev/null | grep -c "Bootstrapped 100")" -ge '"${2:-1}"' ] && break; sleep 1; done; grep Bootstrapped /run/tor/log | tail -n 1' 190; }

phase() { echo "GHOST-PHASE $1 $(date +%s)"; [[ $1 == pont || $1 == tor || $1 == hors-ligne ]] || sleep 2; } # l'extérieur juge chaque paquet selon la phase ; ses dates avancent d'1 s au plus
passer() { phase "vers-$1"; gg reseau "$@" > $E/o 2>&1; local c=$?; phase "$1"; T "passage au mode $*" 0 $c "$(cat $E/o)"; return $c; }
connecte() { local i r; for i in $(seq 60); do r=$(gulo-ghost reseau); [[ $r == *", connecté" ]] && break; sleep 2; done; T "hôte : $1" 0 "$(dit ', connecté' "$r")" "$r"; }
hote_tor() { curl -s -m "${1:-40}" --socks5-hostname 127.0.0.1:9050 https://check.torproject.org/api/ip; }
web() { local r; r=$(va "poste-$1" "${3:-$WEB}" "${4:-130}"); T "$2" 0 "$(dit '"IsTor":true' "$r")" "$r"; [[ $r == *'"IsTor":true'* ]] || diag "$1"; }
diag() { # identité : après un échec, ce que voient l'hôte et sa passerelle
  { uptime; free -m | sed -n 2,3p; top -b -n 2 -d 2 -w 150 | awk '/^top/ {n++} n == 2' | sed -n 7,14p; virsh list; journalctl -b -k -p 4 -n 6 --no-pager -o cat
    for v in poste passerelle; do echo "$v :"; tail -c 1500 $E/$v-$1.log | tr -d '\r' | grep . | tail -n 6; done; } 2>&1 | cut -c1-200 | sed 's/^/INFO diag hôte /'
  # l'écran de la passerelle montre une erreur de son noyau, qu'elle ne peut plus dire elle-même : base64 -d, puis gzip -d
  virsh screenshot "passerelle-$1" $E/gw.png > /dev/null 2>&1 && { echo "INFO écran de la passerelle"; gzip -9 < $E/gw.png | base64 -w 200; echo "INFO écran fin"; }
  echo "INFO diag connexions de passt : $(ss -4 -tnpa | grep passt | awk '{print $1, $4, $5}' | xargs)"; ip rule | sed 's/^/INFO diag règle /'
  ss -4 -tinp state established | awk '/passt/ {c="sendq="$2" "$3" "$4; getline; for (i = 1; i <= NF; i++) if ($i ~ /^(bytes_(sent|acked|received)|retrans|lastsnd|lastrcv|unacked|pmtu|mss):/) c = c " " $i; print "INFO diag tcp " c}'
  va "passerelle-$1" 'tail -n 8 /run/tor/log; python3 -c "
import socket; s = socket.socket(socket.AF_UNIX); s.settimeout(5); s.connect(\"/run/tor/control\")
s.send(b\"AUTHENTICATE \" + open(\"/run/tor/control.authcookie\", \"rb\").read().hex().encode() + b\"\r\nGETINFO status/circuit-established network-liveness entry-guards\r\nQUIT\r\n\")
import time; time.sleep(1); print(s.recv(65536).decode(errors=\"replace\"))" 2>&1 | tail -n 15' 30 | sed 's/^/INFO diag tor /'
  # vu de la passerelle : ses connexions TCP (vers passt) et ce que Tor en pense ; comparé à celles de passt sur l'hôte
  va "passerelle-$1" 'ss -4 -tni state established | awk "NR > 1 && !/^[ \t]/ {c=\$3\" \"\$4; getline; for (i = 1; i <= NF; i++) if (\$i ~ /^(retrans|lastsnd|lastrcv|unacked|backoff|rto):/) c = c \" \" \$i; print c}"; python3 -c "
import socket; s = socket.socket(socket.AF_UNIX); s.settimeout(5); s.connect(\"/run/tor/control\")
s.send(b\"AUTHENTICATE \" + open(\"/run/tor/control.authcookie\", \"rb\").read().hex().encode() + b\"\r\nGETINFO orconn-status circuit-status\r\nQUIT\r\n\")
import time; time.sleep(1); print(s.recv(65536).decode(errors=\"replace\"))" 2>&1 | cut -c1-160 | tail -n 25' 30 | sed 's/^/INFO diag passerelle /'; } # lecture seule (GETINFO)
sans_web() { local r; r=$(va "poste-$1" 'curl -s -m 15 https://check.torproject.org/api/ip > /dev/null 2>&1; echo code=$?' 30 | sed -n 's/^code=//p'); T "$2" refus "${r:-aucun}"; }
essaie_direct() { curl -s -m 5 http://1.1.1.1 > /dev/null; T "hôte, $1 : HTTP direct" refus $?
  [[ $1 == tor || $1 == vpn ]] && return # en Tor direct ou par VPN, la passerelle peut joindre tout relais : c'est la capture qui juge
  setpriv --reuid ghost-passerelle --clear-groups curl -s -m 5 http://1.1.1.1 > /dev/null; T "passerelle, $1 : HTTP direct" refus $?; }

modes() { # Les modes réseau. Le script reprend après chaque redémarrage à l'étape notée sur le disque.
  local e=/var/lib/essai-etape l i n c; n=$(cat $e 2> /dev/null || echo 1); tr -d '\000' < /dev/disk/by-id/virtio-PONTS > $E/ponts; echo "INFO étape $n"
  case $n in
    1) # Premier démarrage : rien n'est choisi, donc rien ne sort (phase « hors-ligne » depuis l'allumage).
      T "premier démarrage : hors ligne" 0 "$(dit 'hors ligne' "$(gulo-ghost reseau)")" "$(gulo-ghost reseau)"; essaie_direct "hors ligne"
      l=$(findmnt -no SOURCE /var/lib/tor); T "relais d'entrée de l'hôte hors des instantanés" 0 "$(dit '[/@tor]' "$l")" "$l"
      hote_tor 10 > /dev/null; T "hôte, hors ligne : Tor" refus $?; gulo-ghost telecharger CLI > /dev/null 2>&1; T "hors ligne : téléchargement" refus $?
      l=$(grep -m 1 obfs4 $E/ponts)
      while IFS= read -r i; do printf "$i" > $E/faux; gulo-ghost reseau pont $E/faux > $E/o 2>&1; T "pont refusé : ${i:0:50}" refus $? "$(cat $E/o)"; done <<F
$l\\nDisableNetwork 0
$l; reboot
${l/ / [2001:db8::1]:443 }
${l/:[0-9]* /:99999 }
snowflake 192.0.2.3:80 2B280B23E1107BB62ABFC40DDCC8824814F80A72
webtunnel 192.0.2.4:443 2B280B23E1107BB62ABFC40DDCC8824814F80A72 url=https://exemple.org/x
obfs4 1.2.3.4:443 2B280B23E1107BB62ABFC40DDCC8824814F80A72 cert=\$(id) iat-mode=0
# rien
F
      T "ponts refusés : toujours hors ligne" 0 "$(dit 'hors ligne' "$(gulo-ghost reseau)")"
      passer pont $E/ponts; connecte "Tor par un pont" # trois tentatives : cette page est restée une fois sans réponse par un pont ; une réponse, même « IsTor: false », est jugée telle quelle
      for i in 1 2 3; do l=$(hote_tor); c=$?; [[ $l == *IsTor* ]] && break; echo "INFO tentative $i, hôte par un pont : curl code $c, reçu « ${l:0:100} »"; sleep 3; done
      T "hôte : sort par Tor" 0 "$(dit '"IsTor":true' "$l")" "$l"; essaie_direct pont
      T "ponts lisibles par root seul" 0 "$([[ $(stat -c %a:%U /var/lib/gulos/ghost/ponts) == 600:root ]]; echo $?)"
      gg ouvrir alice > /dev/null; pret poste-alice; tor_pret alice > $E/o; T "alice : ouverte par un pont" 0 "$(dit 'Bootstrapped 100' "$(cat $E/o)")" "$(cat $E/o)"; web alice "alice, pont : web"
      passer hors-ligne; sans_web alice "alice, hors ligne : web"; essaie_direct "hors ligne"; hote_tor 10 > /dev/null; T "hôte, hors ligne de nouveau : Tor" refus $?
      passer pont; connecte "retour au pont, sans redonner le fichier"; # Tor espace ses tentatives vers un pont qu'il a cru mort : 28 à 161 s mesurées sur huit retours
      web alice "alice, retour au pont : web" "for i in \$(seq 120); do curl -s -m 40 https://check.torproject.org/api/ip 2> /dev/null && break; sleep 2; done" 300
      passer tor; connecte "Tor en direct"; essaie_direct tor; web alice "alice, pont puis direct : web"
      gg ouvrir bob > /dev/null; pret poste-bob; tor_pret bob > /dev/null; web bob "bob, direct : web"
      passer pont; T "bob, ouvert en direct : signalé" 0 "$(dit 'bob reste sans réseau' "$(cat $E/o)")" "$(cat $E/o)"; T "alice, ouverte par le pont : pas signalée" refus "$(dit 'alice reste' "$(cat $E/o)")"
      sans_web bob "bob, ouvert en direct, mode pont : web"; web alice "alice, pont : web continue"
      gg fermer bob; gg ouvrir bob > /dev/null; pret poste-bob; tor_pret bob > /dev/null; web bob "bob rouvert par le pont : web"
      echo 2 > $e; sync; systemctl reboot; sleep 60 ;;
    2) # Redémarrage : le pont, et lui seul, dès l'allumage.
      connecte "pont gardé au redémarrage"; essaie_direct "pont, redémarré"
      phase vers-hors-ligne; echo 'tor; nft flush ruleset' > /var/lib/gulos/ghost/reseau; echo 3 > $e; sync; systemctl reboot; sleep 60 ;;
    3) phase hors-ligne; T "mode illisible : hors ligne" 0 "$(dit 'hors ligne' "$(gulo-ghost reseau)")"; essaie_direct "mode illisible"
      echo tor > /var/lib/gulos/ghost/reseau; cp /etc/nftables.conf $e.nft; echo 'ceci n est pas une règle' >> /etc/nftables.conf; echo 4 > $e; sync; systemctl reboot; sleep 60 ;;
    4) T "pare-feu en erreur : pas de réseau" refus "$(systemctl is-active -q NetworkManager; echo $?)"; curl -s -m 5 http://1.1.1.1 > /dev/null; T "pare-feu en erreur : HTTP direct" refus $?
      phase vers-tor; cp $e.nft /etc/nftables.conf; systemctl start nftables && systemctl start gulos-ghost && systemctl start NetworkManager; systemctl restart tor@default; phase tor; connecte "pare-feu réparé"
      passer pont; connecte "pont avant l'arrêt du pare-feu"
      systemctl stop nftables; essaie_direct "pare-feu arrêté"; systemctl start nftables; essaie_direct "pare-feu relancé"
      T "pare-feu relancé : sortie fermée" 0 "$(dit 'hors ligne' "$(gulo-ghost reseau)")"
      passer pont; connecte "pont après l'arrêt du pare-feu"; phase temoin; nft insert rule inet filter mode accept; curl -s -m 10 -o /dev/null http://1.1.1.1; echo "INFO témoin : sortie directe, code $?"; sleep 2; passer hors-ligne; sleep 5; rm -f $e; echo GHOST-FIN ;; # 5 s hors ligne : la capture voit que plus rien ne sort
  esac
}

# VPN puis Tor, derrière la box simulée (tests/ghost-routeur.sh, 192.168.88.1) et ses serveurs de test. L'extérieur capture
# la carte de la box et l'intérieur de chaque tunnel ; ici, ce que l'hôte et alice obtiennent.
SU=192.168.88.1.1194/udp ST=192.168.88.1.443/tcp SW=192.168.88.1.51820/udp V=$E/vpn
lan() { ip -c=never -o link | awk -F': ' '/52:54:00:88:00:02/ {print $2; exit}'; } # adresse d'usine (permaddr) : Ghost change celle de la carte
rebrancher() { # le câble de la box, débranché puis rebranché : nouvelle adresse MAC, nouveau bail DHCP
  local i; echo "GHOST-LIEN off"; for i in $(seq 40); do [[ $(cat /sys/class/net/$carte/carrier 2> /dev/null) == 1 ]] || break; sleep .5; done; debranche $carte 6
  echo "GHOST-LIEN on"; for i in $(seq 90); do [[ $(cat /sys/class/net/$carte/carrier 2> /dev/null) == 1 && -n $(ip -4 -o addr show $carte) ]] && break; sleep 1; done; }
routeur() { echo "GHOST-ROUTEUR $*"; sleep 4; } # le temps que l'extérieur relaie la commande : aucune voie de retour vers l'hôte
vpn_passer() { # serveur fichier [entrée] : import et passage, phase vpn=<serveur> ; la capture n'admet que lui
  phase "vers-vpn=$1"; gg reseau vpn "$2" < "${3:-/dev/null}" > $E/o 2>&1; local c=$?; phase "vpn=$1"
  T "passage au VPN ${2#$V/}" 0 $c "$(grep -v '^Un ' $E/o | tail -n 4)"; }
vpn_pret() { local i r; for i in $(seq 100); do r=$(gulo-ghost reseau); [[ $r == *"tunnel ouvert, connecté" ]] && break; sleep 2; done; T "hôte : $1" 0 "$(dit 'tunnel ouvert, connecté' "$r")" "$r"; }
reweb() { web alice "$1" "for i in \$(seq 40); do curl -s -m 30 https://check.torproject.org/api/ip 2> /dev/null && break; sleep 3; done" 400; }
coupe() { # nom : rien ne doit sortir, ni de l'hôte ni d'alice ; les trois essais en même temps
  local p; sans_web alice "$1 : web d'alice" > $E/sw & p=$!
  refus_hote <<F
$1 : Tor de l'hôte|curl -s -m 15 --socks5-hostname 127.0.0.1:9050 https://check.torproject.org/api/ip
$1 : compte des passerelles, HTTP direct|setpriv --reuid ghost-passerelle --clear-groups curl -s -m 5 http://1.1.1.1
F
  wait $p; cat $E/sw; }
baux() { journalctl -u NetworkManager --since @$1 | grep "dhcp4 ($carte): state changed" | grep -vc 'acd pending'; } # baux obtenus ou prolongés depuis $1
coupures() { # nom serveur type : les défaillances du tableau « VPN » du prompt 31
  local t r
  # 40 s de silence : plus que le « ping-restart » de 30 s que pousse le serveur, OpenVPN a donc déjà relancé sa connexion
  routeur muet on; sleep 40; coupe "$1, serveur muet"; routeur muet off; reweb "$1, serveur revenu : web"
  # tunnel fermé : l'interface d'avant (son numéro) a disparu ; NetworkManager peut en recréer une aussitôt, sous le même nom
  local x; x=$(cat /sys/class/net/ghost-vpn/ifindex)
  if [[ $3 == openvpn ]]; then pkill -9 -x openvpn; r="démon tué"; else ip link del ghost-vpn; r="interface supprimée"; fi
  for t in $(seq 25); do [[ $(cat /sys/class/net/ghost-vpn/ifindex 2> /dev/null) == "$x" ]] || break; sleep .2; done
  T "$1, $r : tunnel fermé" 0 "$( ((t < 25)); echo $?)" "après $t × 0,2 s ; interface $x, puis $(cat /sys/class/net/ghost-vpn/ifindex 2> /dev/null || echo aucune)"
  vpn_pret "$1, $r : le VPN revient seul"; reweb "$1, $r puis revenu : web"
  # Le constat de Kodachi : tunnel disparu, puis réseau reconnecté, puis bail renouvelé. La route ordinaire revient.
  # WireGuard n'a pas de connexion à perdre : son tunnel est retiré à la main, et sa relance suspendue pendant l'essai.
  routeur muet on; if [[ $3 == openvpn ]]; then pkill -9 -x openvpn; else nmcli connection modify "VPN de Ghost" connection.autoconnect no; nmcli connection down "VPN de Ghost" > /dev/null; fi; t=$(date +%s); ip link del ghost-vpn 2> /dev/null; rebrancher
  for r in $(seq 30); do ip route show default | grep -q "dev $carte" && break; sleep 1; done
  T "$1 coupé, réseau reconnecté : route ordinaire recréée" 0 "$(ip route show default | grep -q "dev $carte"; echo $?)" "$(ip route show default | head -n 2 | xargs)"
  # Bail de 2 min, prolongé à mi-course : attendre ce renouvellement (75 s au plus), puis les mêmes essais
  coupe "$1 coupé, réseau reconnecté"; for r in $(seq 75); do (($(baux $t) >= 2)) && break; sleep 1; done; coupe "$1 coupé, bail renouvelé"
  r=$(baux $t); T "$1 coupé : bail DHCP renouvelé pendant l'essai" 0 "$(((r >= 2) ? 0 : 1))" "$r baux (obtenu puis prolongé)"
  T "$1 coupé : le tunnel est resté fermé" 1 "$([[ -e /sys/class/net/ghost-vpn ]]; echo $?)"
  routeur muet off; [[ $3 == openvpn ]] || { nmcli connection modify "VPN de Ghost" connection.autoconnect yes; nmcli connection up "VPN de Ghost" > /dev/null; }; vpn_pret "$1 : revenu après la coupure"; reweb "$1 rétabli : web"
  rebrancher; vpn_pret "$1, changement de réseau : revenu"; reweb "$1, changement de réseau : web"
}
vpn() {
  local e=/var/lib/essai-etape n r o i; n=$(cat $e 2> /dev/null || echo 1); echo "INFO étape $n"
  mkdir -p $V; tar -xf /dev/disk/by-id/virtio-VPN -C $V; carte=$(lan); echo "INFO carte de la box : $carte"
  case $n in
    1) T "premier démarrage : hors ligne" 0 "$(dit 'hors ligne' "$(gulo-ghost reseau)")" "$(gulo-ghost reseau)"
      # Refus, sans rien changer : nom sans Tor, tap, IPv6
      while IFS='|' read -r i r; do printf "$r" > $E/refus.ovpn; gulo-ghost reseau vpn $E/refus.ovpn > $E/o 2>&1; T "refusé : $i" refus $? "$(cat $E/o)"; done <<F
nom de serveur, Tor absent|client\nremote vpn.exemple.org 1194\n
tunnel tap|client\ndev tap\nremote 192.0.2.1 1194\n
serveur IPv6|client\nremote 2001:db8::1 1194\n
protocole udp6|client\nremote 192.0.2.1 1194 udp6\n
bloc non fermé|client\nremote 192.0.2.1 1194\n<ca>\n
F
      printf 'client\nremote vpn.exemple.org 1194\n' > $E/refus.ovpn; gulo-ghost reseau vpn $E/refus.ovpn > $E/o 2>&1
      T "nom sans Tor : raison dite, aucune requête en clair" 0 "$(dit 'résolu par Tor' "$(cat $E/o)")" "$(cat $E/o)"
      T "refus : toujours hors ligne" 0 "$(dit 'hors ligne' "$(gulo-ghost reseau)")"
      # Fichiers piégés : importés, commandes retirées et nommées, aucune exécutée
      vpn_passer $SU $V/piege.ovpn $V/identifiants; vpn_pret "VPN piégé (.ovpn) connecté"
      r=$(for o in script-security up route-up down plugin tls-verify setenv 'auth-user-pass <fichier>' log management http-proxy '<connection>'; do grep -q "[ ,]$o\(,\|$\)" $E/o || echo "$o"; done)
      T ".ovpn piégé : options retirées nommées" 0 "$([[ -z $r ]]; echo $?)" "manque : $r $(grep retirées $E/o)"
      vpn_passer $SW $V/piege.conf; vpn_pret "VPN piégé (.conf) connecté"
      r=$(for o in PreUp PostUp PostDown SaveConfig Table FwMark DNS 'Address fd42:7::2/128' 'AllowedIPs ::/0'; do grep -q "[ ,]$o\(,\|$\)" $E/o || echo "$o"; done)
      T ".conf piégé : options retirées nommées" 0 "$([[ -z $r ]]; echo $?)" "manque : $r $(grep retirées $E/o)"
      T "fichiers piégés : aucune commande exécutée" 0 "$(ls /var/tmp/piege-* /run/piege-* 2> /dev/null | wc -l)" "$(ls /var/tmp/piege-* /run/piege-* 2> /dev/null)"
      # OpenVPN UDP, à la manière de NordVPN : identifiants, et un serveur qui pousse DNS, IPv6 et routes de détournement
      vpn_passer $SU $V/nord-udp.ovpn $V/identifiants; vpn_pret "OpenVPN UDP connecté"
      sed -n 2p $V/identifiants > $E/motif; o=$(grep -l '^id=VPN de Ghost$' /var/lib/gulos/ghost/reseaux/*.nmconnection) # motif lu dans un fichier : absent des lignes de commande
      T "identifiants : root seul" 0 "$([[ $(stat -c %a:%U $o) == 600:root && $(stat -c %a /var/lib/gulos/ghost/reseaux) == 700 ]]; echo $?)" "$(stat -c '%n %a %U' $o)"
      T "identifiants : ni dans les journaux, ni dans une ligne de commande" 0 "$(journalctl -b --no-pager | grep -cFf $E/motif)$(grep -rlFf $E/motif /var/log /run/log /proc/[0-9]*/cmdline 2> /dev/null | wc -l | sed 's/^0$//')"
      gulo report $E/rapport > /dev/null 2>&1; T "identifiants : absents de gulo report" 0 "$(grep -cFf $E/motif $E/rapport)$([[ -s $E/rapport ]] || echo vide)"
      T "identifiants : hors des instantanés" 0 "$([[ $(findmnt -no FSROOT -T $o) == /@ghost ]]; echo $?)"
      r=$(ip -6 addr show dev ghost-vpn 2> /dev/null; ip -6 route show dev ghost-vpn 2> /dev/null; ip -6 route | grep 'fd42\|2000::'); T "IPv6 poussée : ignorée" 0 "$([[ -z $r ]]; echo $?)" "$r"
      r=$(cat /etc/resolv.conf; nmcli -g IP4.DNS device show ghost-vpn); T "DNS poussé : ignoré" 0 "$(dit 10.8.0.1 "$r" | tr 01 10)" "$r"
      r=$(ip route); T "routes poussées vers la box : ignorées" 0 "$(grep -c '/1 via' <<< "$r")" "$(xargs <<< "$r")"
      T "OpenVPN sans accélération noyau (DCO)" 0 "$(lsmod | grep -c '^ovpn')" "$(openvpn --version | grep -i dco | head -n 1)"
      essaie_direct vpn; timeout 8 getent hosts exemple-fuite.org > /dev/null; T "hôte, VPN : DNS" refus $?
      PT='import socket; s = socket.socket(2, 2); s.setsockopt(1, 25, b"ghost-vpn"); s.sendto(b"x", ("192.168.88.1", 1194))' # envoi forcé dans le tunnel
      python3 -c "$PT" 2> /dev/null; T "hôte, VPN : serveur VPN par le tunnel lui-même" refus $?
      h=$(nft -e -a insert rule inet filter mode ip daddr 192.168.88.1 udp dport 1194 accept | sed -n 's/.*# handle //p') # témoin : l'ancienne règle, sans oifname
      python3 -c "$PT" 2> /dev/null; T "témoin : règle sans interface, l'envoi par le tunnel passe" 0 $?; nft delete rule inet filter mode handle "$h"
      # Adresse du tunnel sur la carte, vers le serveur (seule destination permise hors du tunnel) : refusée ; le témoin
      # retire la règle et le paquet part. Contenu sans valeur pour OpenVPN : le serveur l'ignore.
      PS='import socket, sys; s = socket.socket(2, 2); s.setsockopt(1, 25, sys.argv[2].encode()); s.bind((sys.argv[1], 0)); s.sendto(b"x", ("192.168.88.1", 1194))'
      o=$(ip -4 -o addr show dev ghost-vpn | awk '{print $4; exit}'); o=${o%/*}
      python3 -c "$PS" "$o" "$carte" 2> /dev/null; T "hôte, VPN : adresse du tunnel sur la carte" refus $? "$o"
      h=$(nft -a list chain inet filter output | sed -n 's/.*autre interface.*# handle //p'); r=$(nft list chain inet filter output | grep -o 'ip saddr != 0\.0\.0\.0 fib.*')
      nft delete rule inet filter output handle "$h"; python3 -c "$PS" "$o" "$carte" 2> /dev/null; T "témoin : règle retirée, ce paquet part" 0 $?
      nft insert rule inet filter output position "$(nft -a list chain inet filter output | sed -n 's/.*jump mode # handle //p')" $r
      T "règle d'adresse remise" 0 "$(nft list chain inet filter output | grep -c 'autre interface' | tr 01 10)"
      l=$(hote_tor); T "hôte, VPN : sort par Tor" 0 "$(dit '"IsTor":true' "$l")" "$l"
      [[ $l == *'"IsTor":true'* ]] || { journalctl -u tor@default --no-pager -n 12 -o cat | sed 's/^/INFO diag tor-hôte /'; ss -4 -tnp state established | grep -c '"tor"' | sed 's/^/INFO diag tor-hôte connexions /'
        python3 -c "
import socket; s = socket.socket(socket.AF_UNIX); s.settimeout(5); s.connect('/run/tor/control')
s.send(b'AUTHENTICATE ' + open('/run/tor/control.authcookie', 'rb').read().hex().encode() + b'\r\nGETINFO status/bootstrap-phase network-liveness status/circuit-established entry-guards\r\nQUIT\r\n')
import time; time.sleep(1); print(s.recv(65536).decode(errors='replace'))" 2>&1 | tail -n 12 | sed 's/^/INFO diag tor-hôte /'
        i=$SECONDS; while ((SECONDS - i < 360)); do l=$(hote_tor 10) && [[ $l == *IsTor* ]] && break; sleep 2; done; echo "INFO diag tor-hôte : $((SECONDS - i)) s de plus : $l"; } # mesure, sans changer le verdict
      gg ouvrir alice > /dev/null; pret poste-alice; tor_pret alice > $E/o; T "alice : ouverte derrière le VPN" 0 "$(dit 'Bootstrapped 100' "$(cat $E/o)")" "$(cat $E/o)"
      a=$(va poste-alice "$WEB" 130); T "alice, OpenVPN UDP : sort par Tor" 0 "$(dit '"IsTor":true' "$a")" "$a"; T "alice : adresse publique jamais vue" refus "$(dit "$(tr -d '\000' < /dev/disk/by-id/virtio-PUBLIC)" "$a")"
      coupures "OpenVPN UDP" $SU openvpn
      vpn_passer $ST $V/cyberghost/openvpn.ovpn $V/identifiants; vpn_pret "OpenVPN TCP connecté"; reweb "alice, OpenVPN TCP : web"
      coupures "OpenVPN TCP" $ST openvpn
      vpn_passer $SW $V/mullvad-wg.conf; vpn_pret "WireGuard connecté"; reweb "alice, WireGuard : web"
      T "WireGuard : seuls ses paquets marqués vont au serveur" 0 "$(nft list chain inet filter mode | grep -c "meta mark 0x00004757 ip daddr . meta l4proto . th dport { 192.168.88.1 . udp . 51820 }" | tr 01 10)"
      coupures "WireGuard" $SW wireguard
      # TunnelVision : la box pousse par DHCP (option 121) des routes plus précises que celles du VPN
      routeur dhcp121 on; rebrancher; for i in $(seq 60); do ip route | grep -q "^0.0.0.0/2 via 192.168.88.1 dev $carte" && break; sleep 1; done
      T "DHCP 121 : routes de détournement posées" 0 "$(ip route | grep -q "^0.0.0.0/2 via 192.168.88.1 dev $carte"; echo $?)" "$(ip route | head -n 4 | xargs)"
      coupe "DHCP 121"; routeur dhcp121 off; rebrancher; vpn_pret "DHCP 121 retiré : revenu"; reweb "DHCP 121 retiré : web"
      # Une route poussée par le serveur qui aurait passé : la même chose posée à la main, sous OpenVPN cette fois
      vpn_passer $SU $V/nord-udp.ovpn $V/identifiants; vpn_pret "OpenVPN UDP de nouveau"; reweb "OpenVPN UDP de nouveau : web"
      for i in 0 64 128 192; do ip route add $i.0.0.0/2 via 192.168.88.1 dev $carte; done; coupe "routes injectées"
      for i in 0 64 128 192; do ip route del $i.0.0.0/2; done; reweb "routes retirées : web"
      # Veille : l'extérieur réveille la machine 25 s après
      echo GHOST-VEILLE; sleep 1; systemctl suspend; for i in $(seq 200); do journalctl -b --no-pager | grep -q 'PM: suspend exit' && break; sleep .2; done
      T "veille : la machine a dormi" 0 "$(journalctl -b --no-pager | grep -q 'PM: suspend exit'; echo $?)"; vpn_pret "après la veille"; reweb "après la veille : web"
      # Nom de serveur résolu par Tor : la fonction d'import seule, sans se connecter à ce serveur
      r=$( (. <(sed '/^\[\[ \$EUID -eq 0 \]\]/,$d' /usr/bin/gulo-ghost); printf 'client\nremote check.torproject.org 443 tcp\n' > $E/n.ovpn; mkdir -p $E/n; nettoyer $E/n.ovpn $E/n /x; cat $E/n/serveurs) 2>&1)
      T "nom du serveur résolu par Tor" 0 "$(grep -qE '^[0-9.]+ tcp 443$' <<< "$r"; echo $?)" "$r"
      gg fermer alice; echo 2 > $e; sync; systemctl reboot; sleep 60 ;;
    2) # Redémarré en mode VPN (OpenVPN UDP) : depuis l'allumage, rien que DHCP, ARP et ce serveur
      vpn_pret "VPN au démarrage"; l=$(hote_tor); T "hôte redémarré : sort par Tor dans le VPN" 0 "$(dit '"IsTor":true' "$l")" "$l"
      # Témoin : sortie ouverte comme chez Kodachi, tunnel fermé, réseau reconnecté : la capture doit voir la fuite
      phase "temoin/vpn=$SU"; nft insert rule inet filter mode accept; nmcli connection modify "VPN de Ghost" connection.autoconnect no; nmcli connection down "VPN de Ghost" > /dev/null; rebrancher
      for i in $(seq 30); do ip route show default | grep -q "dev $carte" && break; sleep 1; done
      curl -s -m 10 -o /dev/null http://1.1.1.1; echo "INFO témoin : sortie directe, code $?"; passer hors-ligne; sleep 5; rm -f $e; echo GHOST-FIN ;; # 5 s hors ligne : la capture voit que plus rien ne sort
  esac
}

contenu() { # identité gabarit : née de ce gabarit, elle a toute la trousse, rien qui la distingue, et sort par Tor
  local p r; gg ouvrir "$1" > /dev/null; pret "poste-$1"; r=$(qemu-img info -U "/run/gulos-ghost/disques/$(cat "/run/gulos-ghost/$1/numero")/poste.qcow2" | grep '^backing file:')
  T "$1 : naît du gabarit attendu" 0 "$(dit "$2" "$r")" "$r"
  p=$(grep -v '^#' /usr/share/gulos/ghost/trousse | xargs); r=$(va "poste-$1" "dpkg-query -W -f '\${db:Status-Status}\n' $p 2>&1 | sort | uniq -c"); T "$1 : toute la trousse est là" 0 "$([[ $(xargs <<< "$r") == "$(wc -w <<< "$p") installed" ]]; echo $?)" "$r"
  r=$(va "poste-$1" 'ls /var/lib/dkms/mok.key 2> /dev/null; cat /etc/machine-id'); T "$1 : ni clé, ni identifiant propre à ce gabarit" 0 "$([[ $r == b08dfa6083e7567a1921a715000001fb ]]; echo $?)" "$r"
  r=$(va "poste-$1" 'sed -n "s/.*\"version\":\"\([0-9a-z.]*\)\".*/\1/p" /var/cache/tb-binary/.tb/tor-browser/Browser/tbb_version.json'); echo "INFO $1 : Tor Browser $r"
  T "$1 : Tor Browser du gabarit, copié au premier lancement" 0 "$([[ $r =~ ^[0-9]+\.[0-9a-z.]+$ ]] && { [[ $SUITE != trousse-reelle ]] || grep -q "Tor Browser $r\$" $E/o; }; echo $?)" "$r"
  tor_pret "$1" > /dev/null; web "$1" "$1, née du gabarit : web"; gg fermer "$1"
}

trousse() { # Le gabarit. Courante : la construction est remplacée par quelques secondes de poste, et c'est la trousse de l'ISO
  # qu'on ouvre. SUITE=trousse-reelle : une vraie construction par Tor, avant une publication seulement (10 à 50 min).
  local I=/var/lib/gulos/ghost/images v r avant suivant M=$E/menage; v=$(sed -n 's/^version=//p' /usr/bin/gulo-ghost)
  images() { stat -c '%n %s %Y' $I/*; }; avant=$(images) # l'ISO livre déjà un gabarit : le prochain porte le numéro suivant
  suivant=$(ls -1v $I/gabarit-$v-*.qcow2 2> /dev/null | sed -n 's/.*-\([0-9]*\)\.qcow2$/\1/p' | tail -n 1); suivant=$((${suivant:-0} + 1))
  gulo-ghost trousse > $E/o 2>&1; T "trousse, hors ligne : refusée" refus $? "$(cat $E/o)"
  gulo-ghost ouvrir trousse > $E/o 2>&1; T "trousse : nom refusé à une identité" refus $? "$(cat $E/o)"
  gulo-ghost ouvrir disques > $E/o 2>&1; T "disques : nom refusé à une identité" refus $? "$(cat $E/o)"
  passer tor; connecte "Tor en direct"
  if [[ $SUITE == trousse-reelle ]]; then
    r=$SECONDS; gulo-ghost trousse > $E/o 2>&1; T "trousse : installée" 0 $? "$(tail -n 1 $E/o)"; sed 's/^/INFO trousse : /' $E/o; echo "INFO trousse en $((SECONDS - r)) s, $(du -m $I/gabarit-* | xargs)"
    T "trousse : Tor Browser mis à jour" 0 "$(grep -c 'non mis à jour' $E/o)" "$(grep -o 'Tor Browser [0-9].*' $E/o)"
    T "trousse : du premier coup" 0 "$(grep -c 'nouvel essai' $E/o)"; T "images livrées intactes" 0 "$([[ $(images | grep -v -- "-$suivant.qcow2") == "$avant" ]]; echo $?)"
    contenu alice "$I/gabarit-$v-$suivant.qcow2"
  else
    # La vraie commande, sauf « pose » : le poste redémarre n fois en route (n lu dans $E/arrets), puis dit que tout est prêt.
    { sed '/^\[\[ \$EUID -eq 0 \]\]/,$d' /usr/bin/gulo-ghost
      echo "pose() { local n; n=\$(cat $E/arrets); echo \$((n - 1)) > $E/arrets; if ((n > 0)); then echo 'systemctl reboot -ff'; else echo 'echo TROUSSE PRETE > /dev/ttyS0; systemctl poweroff'; fi; }"
      sed -n '/^\[\[ \$EUID -eq 0 \]\]/,$p' /usr/bin/gulo-ghost; } > $E/gg-court
    echo 2 > $E/arrets; bash $E/gg-court trousse > $E/o 2>&1; T "trousse arrêtée deux fois : signalée" refus $? "$(tail -n 1 $E/o)"
    T "trousse arrêtée deux fois : rien ne reste, rien n'a changé" 00 "$([[ $(images) == "$avant" ]]; echo $?)$(virsh list --name | grep -c .)" "$(diff <(echo "$avant") <(images) | xargs)"
    echo 1 > $E/arrets; bash $E/gg-court trousse > $E/o 2>&1; T "trousse arrêtée une fois : installée au second essai" 0 $? "$(tail -n 1 $E/o)"; T "trousse : nouvel essai annoncé" 1 "$(grep -c 'nouvel essai' $E/o)"
    T "images livrées intactes, un gabarit de plus" 01 "$([[ $(images | grep -v -- "-$suivant.qcow2") == "$avant" ]]; echo $?)$(ls $I/gabarit-$v-$suivant.qcow2 | grep -c .)"
    T "ni VM, ni identité laissée" 00 "$(virsh list --name | grep -c .)$(gulo-ghost liste | grep -c trousse)"
    rm -f "$I/gabarit-$v-$suivant.qcow2"; contenu alice "$I/gabarit-$v-$((suivant - 1)).qcow2" # celui de l'essai est vide : on ouvre celui de l'ISO
  fi
  # Le ménage, sur des fichiers factices : il garde les deux derniers, et l'ancien dont dépend un poste.
  mkdir -p $M/{images,garde/bob,vif}; for r in 1 2 9 10; do qemu-img create -q -f qcow2 $M/images/gabarit-$v-$r.qcow2 1M; done; qemu-img create -q -f qcow2 -F qcow2 -b $M/images/gabarit-$v-1.qcow2 $M/garde/bob/poste.qcow2
  faux() { (. <(sed '/^\[\[ \$EUID -eq 0 \]\]/,$d' /usr/bin/gulo-ghost); images=$M/images garde=$M/garde vif=$M/vif; menage; base; ls -v $images) | xargs -n 1 basename | xargs; }
  r=$(faux); T "ménage : garde les deux derniers et celui qui sert" 0 "$([[ $r == "gabarit-$v-10.qcow2 gabarit-$v-1.qcow2 gabarit-$v-9.qcow2 gabarit-$v-10.qcow2" ]]; echo $?)" "$r"
  echo abime > $M/garde/bob/poste.qcow2; for r in 11 12; do qemu-img create -q -f qcow2 $M/images/gabarit-$v-$r.qcow2 1M; done; faux > /dev/null; r=$(ls $M/images | wc -l); T "ménage : poste illisible, rien n'est retiré" 5 "$r"
  passer hors-ligne # ce disque sert ensuite aux autres essais, qui supposent un démarrage hors ligne
  echo GHOST-FIN
}

echo GHOST-DEBUT
mtu() { # essai ciblé (piste MTU du point rouge) : web d'alice derrière OpenVPN UDP, lien de la box rétréci ou trou noir, clamp du MSS livré puis retiré
  mkdir -p $V; tar -xf /dev/disk/by-id/virtio-VPN -C $V; carte=$(lan); echo "INFO carte de la box : $carte"
  vpn_passer $SU $V/nord-udp.ovpn $V/identifiants; vpn_pret "OpenVPN UDP connecté"
  gg ouvrir alice > /dev/null; pret poste-alice; tor_pret alice > /dev/null; reweb "MTU d'origine : web"
  cas() { # nom attendu (0 : web ; refus : bloqué) : connexions TCP closes (chaque cas repart de zéro), web d'alice, état TCP de passt
    local r; ss -K -4 -t -n state established '( ! src 127.0.0.0/8 )' > /dev/null 2>&1
    r=$(va poste-alice "for i in \$(seq 40); do curl -s -m 30 https://check.torproject.org/api/ip 2> /dev/null && break; sleep 3; done" 400)
    T "MTU : $1" "$2" "$(dit '"IsTor":true' "$r")" "$(date +%s)"; diag alice; }
  # Le clamp du MSS livré dans nftables.conf (1176, entrée et sortie du tunnel) ; le témoin le retire
  local h; h=$(nft -a list ruleset | awk '/maxseg size set 1176/ {print $NF}' | xargs); echo "INFO clamp livré, poignées : $h"
  T "MTU : clamp livré, entrée et sortie du tunnel" 0 "$([[ $(wc -w <<< "$h") == 2 ]]; echo $?)" "$h"
  routeur "ip link set lan mtu 1280"; cas "lien de la box à 1280, web" 0
  routeur "ip link set lan mtu 1500; nft add table ip bh; nft add chain ip bh p '{ type filter hook prerouting priority -450; }'; nft add rule ip bh p iifname lan meta length gt 1280 drop; nft add chain ip bh o '{ type filter hook postrouting priority 0; }'; nft add rule ip bh o oifname lan meta length gt 1280 drop"
  cas "trou noir au-delà de 1280 octets, clamp livré, web" 0
  nft delete rule inet filter input handle "${h%% *}"; nft delete rule inet filter output handle "${h##* }"
  cas "témoin : clamp retiré, trou noir, web bloqué" refus
  nft insert rule inet filter input iifname ghost-vpn tcp flags syn tcp option maxseg size set 1176 # remis comme livré
  nft insert rule inet filter output position "$(nft -a list chain inet filter output | awk '/jump mode/ {print $NF}')" oifname ghost-vpn tcp flags syn tcp option maxseg size set 1176
  routeur "nft delete table ip bh"; cas "trou noir retiré, web" 0
  passer hors-ligne; echo GHOST-FIN
}
# Urgence (lot 4), sur un Ghost chiffré : l'extérieur tape les phrases à l'invite de l'initramfs (GHOST-PHRASES), tient
# des touches (GHOST-TENIR par QMP ; GHOST-TOUCHE, sendkey, pour comparer), retire la clé USB, fait des vidages de la mémoire et chronomètre les arrêts.
urgence() {
  local e=/var/lib/essai-etape n v d r g l k; n=$(cat $e 2> /dev/null || echo 1); echo "INFO étape $n"
  v=$(lsblk -nrpo NAME,FSTYPE | awk '$2 == "crypto_LUKS" {print $1; exit}')
  slots() { cryptsetup luksDump "$v" | awk '/^Keyslots:/ {k = 1; next} /^[A-Za-z]/ {k = 0} k && /^ +[0-9]+: / {n++} END {print n + 0}'; }
      geste() { # nom, touches (ou -), commande : refus attendu, puis l'en-tête relu, emplacements intacts
        local n=$1 k=$2; shift 2; [[ $k == - ]] || echo "GHOST-TENIR $k"; "$@" > $E/o 2>&1 < /dev/null
        T "$n : refusé" refus $? "$(tail -n 1 $E/o)"; T "$n : clés intactes (en-tête relu)" 0 "$(($(slots) > 0 ? 0 : 1))" "$(slots) emplacements"; sleep 1; }
      claviers() { # secondes, puis un groupe de codes de touches par clavier virtuel (uinput) : enfoncées ensemble, tenues, relâchées
        python3 - "$@" <<'P'
import fcntl, os, struct, sys, time
n = float(sys.argv[1]); g = [[int(k) for k in a.split(",")] for a in sys.argv[2:]]; c = []
for i, ks in enumerate(g):
    f = os.open("/dev/uinput", os.O_WRONLY | os.O_NONBLOCK); fcntl.ioctl(f, 0x40045564, 1)  # UI_SET_EVBIT EV_KEY
    for k in ks: fcntl.ioctl(f, 0x40045565, k)                                                # UI_SET_KEYBIT
    os.write(f, struct.pack("80sHHHHI", b"essai-clavier-%d" % i, 3, 1, i + 1, 1, 0) + bytes(4 * 64 * 4)); fcntl.ioctl(f, 0x5501); c.append(f)
time.sleep(1)
def ev(f, k, v): os.write(f, struct.pack("llHHi", 0, 0, 1, k, v) + struct.pack("llHHi", 0, 0, 0, 0, 0))
for f, ks in zip(c, g):
    for k in ks: ev(f, k, 1)
time.sleep(n)
for f, ks in zip(c, g):
    for k in ks: ev(f, k, 0)
    fcntl.ioctl(f, 0x5502)
P
      }
      sonde() { # secondes nom : changements de l'état des touches (evdev), relevés toutes les 20 ms, pour comparer les façons de tenir
        python3 - "$@" <<'P'
import fcntl, glob, os, sys, time
n, nom = float(sys.argv[1]), sys.argv[2]; fd = {p: os.open(p, os.O_RDONLY | os.O_NONBLOCK) for p in glob.glob("/dev/input/event*")}
def etat(f):
    b = bytearray(96)
    try: fcntl.ioctl(f, (2 << 30) | (96 << 16) | (69 << 8) | 0x18, b)
    except OSError: return ()
    return tuple(i for i in range(768) if b[i // 8] >> (i % 8) & 1)
t0 = time.monotonic(); av = {p: etat(f) for p, f in fd.items()}; ch = [f"0.00 {p[-6:]} {v}" for p, v in av.items() if v]
while time.monotonic() - t0 < n:
    time.sleep(.02)
    for p, f in fd.items():
        if (v := etat(f)) != av[p]: av[p] = v; ch.append(f"{time.monotonic() - t0:.2f} {p[-6:]} {list(v)}")
print(f"INFO sonde {nom} :", " ; ".join(ch) or "aucun changement")
P
      }
  case $n in
    1) T "hôte : disque chiffré" 0 "$([[ -n $v ]]; echo $?)" "$v"
      T "mémoire libérée remise à zéro (init_on_free=1)" 0 "$(grep -qw init_on_free=1 /proc/cmdline; echo $?)" "$(cat /proc/cmdline)"
      r=$(busctl call org.freedesktop.login1 /org/freedesktop/login1 org.freedesktop.login1.Manager CanHibernate); T "pas d'hibernation" 0 "$(dit '"yes"' "$r" | tr 01 10)" "$r"
      T "pas d'espace d'échange (ni disque, ni zram)" 0 "$(swapon --noheadings | wc -l)" "$(swapon --noheadings | xargs)"
      # Couper : depuis Tor, tout s'arrête, connexions établies comprises ; reprendre rétablit le mode d'avant
      passer tor; connecte "Tor, avant Couper"
      gulo-ghost couper > $E/o 2>&1; T "Couper" 0 $? "$(cat $E/o)"
      T "Couper : chaîne du pare-feu vide" 0 "$(nft list chain inet filter mode | grep -c accept)"
      hote_tor 15 > /dev/null; T "Couper : Tor de l'hôte" refus $?
      T "Couper : réseau éteint" 0 "$(dit disabled "$(nmcli networking)")" "$(nmcli networking)"
      T "Couper : mode gardé pour la reprise" 0 "$(dit tor "$(cat /var/lib/gulos/ghost/reseau)")"
      gulo-ghost reprendre > $E/o 2>&1; T "Reprendre" 0 $? "$(tail -n 2 $E/o)"; connecte "Tor, après Reprendre"
      # Mémoire : une marque dans le poste d'alice, trouvée dans le vidage tant qu'il vit, plus après sa fermeture
      gg ouvrir alice > /dev/null 2>&1; pret poste-alice; T "alice ouverte" 0 $?
      T "Éteindre et Détruire visent bien les postes (motif de pkill)" 0 "$(pgrep -f '^/usr/bin/qemu-system-x86_64 ' | grep -q .; echo $?)" "$(pgrep -fc '^/usr/bin/qemu-system-x86_64 ') processus"
      va poste-alice 'nohup python3 -c "import time; m = (b\"QX7\" + b\"RAM\" + b\"9Z \") * 200000; time.sleep(3600)" > /dev/null 2>&1 & sleep 3; echo ok' > /dev/null
      echo "GHOST-VIDAGE alice-ouverte present"; sleep 8
      gg fermer alice; sleep 3; echo "GHOST-VIDAGE alice-fermee absent"; sleep 8
      # Une identité seule : ses clés effacées sur place, une autre intacte
      printf 'phrase-de-bob-7f3a\n' > $E/pbob; printf 'phrase-de-carol-7f3a\n' > $E/pcarol
      for i in bob carol; do gg ouvrir $i persistant < $E/p$i > /dev/null 2>&1; pret poste-$i; gg fermer $i; done
      g=/var/lib/gulos/ghost/identites/$(printf gulos-ghost:bob | sha256sum | cut -c1-32); l=/var/lib/gulos/ghost/lien-bob
      ln "$g/poste.qcow2" $l # même fichier, autre nom : la destruction doit l'atteindre aussi
      ph() { printf %s "$(cat $2)" > $E/k # la phrase seule, sans le saut de ligne de l'invite
        qemu-img check -q --object "secret,id=k,file=$E/k" --image-opts "driver=qcow2,encrypt.key-secret=k,file.filename=$1" > /dev/null 2>&1; echo $?; }
      T "bob : sa phrase ouvre son disque" 0 "$(ph $l $E/pbob)"
      T "garde : sans copie sur écriture" 0 "$(lsattr -d /var/lib/gulos/ghost/identites | awk '{print $1}' | grep -q C; echo $?)" "$(lsattr -d /var/lib/gulos/ghost/identites)"
      k=$(python3 -c "
import struct, sys
f = open(sys.argv[1], 'rb'); h = f.read(104); o = struct.unpack('>I', h[100:104])[0]; f.seek(o)
while True:
    t, n = struct.unpack('>II', f.read(8)); d = f.read((n + 7) & ~7)
    if t == 0x0537be77: a = struct.unpack('>Q', d[:8])[0]; break
f.seek(a + 168); print(f.read(36).decode())" $l) # UUID de l'en-tête LUKS de bob
      T "bob : UUID de son en-tête lu" 0 "$([[ $k =~ ^[0-9a-f-]{36}$ ]]; echo $?)" "$k"
      printf 'TEMOIN-COW-%s\n' "$(date +%N)" > /root/temoin; t=$(cat /root/temoin); sync
      python3 -c "import os; f = open('/root/temoin', 'r+b'); f.write(os.urandom(64)); f.flush(); os.fsync(f.fileno())"; sync
      gulo-ghost detruire bob > $E/o 2>&1; T "bob : détruite" 0 $? "$(cat $E/o)"; sync
      T "bob : dossier retiré" 1 "$([[ -e $g ]]; echo $?)"
      T "bob : la bonne phrase n'ouvre plus le disque gardé sous un autre nom" refus "$(ph $l $E/pbob)"
      g=/var/lib/gulos/ghost/identites/$(printf gulos-ghost:carol | sha256sum | cut -c1-32); T "carol : intacte, sa phrase l'ouvre" 0 "$(ph $g/poste.qcow2 $E/pcarol)"
      d=$(lsblk -nrpo NAME,TYPE "$v" | awk '$2 == "crypt" {print $1; exit}')
      r=$(grep -aoF -e "$k" -e "$t" "$d" | sort | uniq -c | xargs) # tout le disque déchiffré : l'ancien en-tête, et le témoin
      T "témoin : un fichier réécrit sur copie (/root) reste lisible sur le disque" 0 "$(dit "$t" "$r")" "$r"
      T "bob : l'ancien en-tête n'est plus nulle part sur le disque" refus "$(dit "$k" "$r")" "$r"
      # Détruire : refusé sans armer ; armer exige la phrase du disque, le mot, une phrase forte et différente
      echo "GHOST-TOUCHE ctrl-alt-shift-end 4000"; sonde 6 "sendkey 4000 ms"; sleep 1
      echo "GHOST-TENIR ctrl-alt-shift-end 4000"; sonde 6 "QMP 4000 ms"; sleep 1
      # Le raccourci tenu n'arme rien : sans armement, Détruire ne fait rien
      geste "Détruire non armé, raccourci tenu 4 s" "ctrl-alt-shift-end 4000" gulo-ghost detruire; sleep 4
      while IFS='|' read -r i r m; do printf "$r" | gulo-ghost armer > $E/o 2>&1; c=$?  # refusé, et pour la raison visée
        T "armer : $i" refus "$( ((c)) && ! grep -q "$m" $E/o && echo 0 || echo $c)" "$(tail -n 1 $E/o)"; done <<F
mauvaise phrase du disque|pas-la-phrase\ndétruire\nphrase-de-destruction-7f3a\n|phrase du disque refusée
mauvais mot|azqwm1\ndetruire\nphrase-de-destruction-7f3a\n|mot différent
phrase de destruction trop courte|azqwm1\ndétruire\ncourte\n|12 caractères
phrase de destruction égale à celle du disque|azqwm1\ndétruire\nazqwm1\n|différer de celle du disque
F
      T "rien d'armé après les refus" 1 "$([[ -e /etc/cryptsetup-nuke-password/password_hash || -e /var/lib/gulos/ghost/destruction-armee ]]; echo $?)"
      printf 'azqwm1\ndétruire\nphrase-de-destruction-7f3a\n' | gulo-ghost armer > $E/o 2>&1; T "armer" 0 $? "$(tail -n 1 $E/o)"
      T "armer : limites affichées avant" 0 "$(grep -c 'SSD\|infraction' $E/o | sed 's/^2$/0/')"
      T "armer : empreinte dans l'initramfs" 0 "$(lsinitramfs /boot/initrd.img-$(uname -r) | grep -c 'cryptsetup-nuke-password/password_hash' | tr 01 10)"
      touches() { python3 -c "
import fcntl, glob, os
for p in sorted(glob.glob('/dev/input/event*')):
    b = bytearray(96); f = os.open(p, os.O_RDONLY | os.O_NONBLOCK)
    try: fcntl.ioctl(f, (2 << 30) | (96 << 16) | (69 << 8) | 0x18, b)
    except OSError: continue
    t = [i for i in range(768) if b[i // 8] >> (i % 8) & 1]
    print('INFO touches tenues ($1)', p, open('/sys/class/input/' + p.split('/')[-1] + '/device/name').read().strip(), t)"; }
      touches "au repos"
      geste "Détruire armé, aucune touche tenue" - gulo-ghost detruire
      geste "Détruire armé, Maj manquante, tenu 4 s" "ctrl-alt-end 4000" gulo-ghost detruire; sleep 3
      geste "Détruire armé, bonnes touches tenues 1 s" "ctrl-alt-shift-end 1000" gulo-ghost detruire
      geste "Détruire armé, bonnes touches tenues 2,5 s" "ctrl-alt-shift-end 2500" gulo-ghost detruire
      echo "GHOST-TENIR ctrl-alt-shift-end 1500"; (sleep 2; echo "GHOST-TENIR ctrl-alt-shift-end 3000") &
      geste "Détruire armé, touches relâchées puis reprises pendant les 3 s" - gulo-ghost detruire; wait; sleep 3
      claviers 5 29,56 42,107 & # Ctrl+Alt sur un clavier, Maj+Fin sur l'autre
      geste "Détruire armé, raccourci partagé entre deux claviers, tenu 5 s" - gulo-ghost detruire; wait
      touches "après les gestes incomplets"
      # Clé USB choisie : son retrait éteint (l'extérieur chronomètre)
      T "clé USB listée" 0 "$(gulo-ghost cle-usb | grep -c GHOSTCLE | tr 01 10)" "$(gulo-ghost cle-usb | xargs)"
      gulo-ghost cle-usb GHOSTCLE > /dev/null; echo 2 > $e; sync
      r=$(grep -l GHOSTCLE /sys/bus/usb/devices/*/serial | head -n 1); echo "INFO clé : $(udevadm info -q property -p "${r%/serial}" | grep -E 'DEVTYPE|ID_SERIAL_SHORT' | xargs)"
      udevadm monitor --udev --property --subsystem-match=usb > $E/um 2>&1 & sleep 1
      echo "GHOST-REDEMARRER"; echo "GHOST-CHRONO 5 retrait de la clé USB"; echo "GHOST-USB-RETIRE"; sleep 30
      echo "INFO clé retirée, dans sysfs : $(cat /sys/bus/usb/devices/*/serial 2> /dev/null | grep -c GHOSTCLE)"
      awk '/^UDEV/ {e = $0} /^(DEVTYPE|ID_SERIAL_SHORT)=/ {e = e " " $0} /^$/ && e {print "INFO udev " e; e = ""}' $E/um | grep usb_device
      journalctl -b --no-pager -q | grep -E 'gulo-ghost|cle-retiree|systemd-run|90-gulos' | tail -n 5 | sed 's/^/INFO journal /'
      ls -l /etc/udev/rules.d/ | sed 's/^/INFO règles /'
      T "retrait de la clé : arrêt" 0 1 "toujours allumé après 30 s" ;;
    2) T "redémarré après le retrait de la clé" 0 0
      # Un seul clavier virtuel tient Ctrl+Alt+Fin : témoin que les claviers uinput sont bien lus (essai des deux claviers)
      echo 3 > $e; sync; echo "GHOST-REDEMARRER"; echo "GHOST-CHRONO 7 Éteindre (2 s à tenir), un clavier virtuel tient 3 s"; claviers 3 29,56,107 &
      gulo-ghost eteindre --tenu > $E/o 2>&1 < /dev/null; T "Éteindre : arrêt" 0 1 "$(cat $E/o)" ;;
    3) T "redémarré après Éteindre" 0 0
      echo "GHOST-TENIR ctrl-alt-end 500"; gulo-ghost eteindre --tenu > $E/o 2>&1 < /dev/null; T "Éteindre, touches relâchées après 0,5 s : rien" refus $? "$(tail -n 1 $E/o)"
      T "Détruire toujours armé, clés intactes" 0 "$(($(slots) > 0 ? 0 : 1))" "$(slots) emplacements"
      # Détruire en session : l'extérieur contrôle ensuite le disque éteint (aucun emplacement, la phrase n'ouvre rien)
      rm -f $e; sync; echo "GHOST-DISQUE-DETRUIT"; echo GHOST-FIN; echo "GHOST-CHRONO 8 Détruire (3 s à tenir), touches tenues 4 s"; echo "GHOST-TENIR ctrl-alt-shift-end 4000"
      gulo-ghost detruire < /dev/null; T "Détruire : arrêt" 0 1 ;;
  esac
}
# Phrase de destruction au démarrage, et coupure de courant en plein geste : chacune sur un disque neuf
nuke() {
  local e=/var/lib/essai-etape
  printf 'azqwm1\ndétruire\nphrase-de-destruction-7f3a\n' | gulo-ghost armer > $E/o 2>&1; T "armer" 0 $? "$(tail -n 1 $E/o)"
  # nuke : la phrase de destruction à la première invite, la bonne à la deuxième (l'extérieur juge), puis l'extérieur coupe.
  # coupure : courant coupé dès la ligne qui précède l'effacement ; le démarrage suivant y tape la bonne phrase.
  if [[ $SUITE == nuke ]]; then echo "GHOST-PHRASES phrase-de-destruction-7f3a"; echo "GHOST-DISQUE-DETRUIT"; echo GHOST-FIN; sync; systemctl reboot
  else echo "GHOST-DISQUE-DETRUIT"; echo GHOST-FIN; echo "GHOST-TENIR ctrl-alt-shift-end 4000"
    # COUPURE_MS : courant coupé tant de millisecondes après le début du geste (balayage) ; sinon dès la ligne d'effacement
    if [[ -n ${COUPURE_MS:-} ]]; then echo "GHOST-COUPER-DANS $COUPURE_MS"; else echo "GHOST-COUPER-SUR gulo-ghost : effacement des clés"; fi
    gulo-ghost detruire < /dev/null; fi
  sleep 60
}
fenetre() { # Lot 5 : la fenêtre « Ghost », son aide pkexec à liste fermée, l'écran d'une identité réservé à qui l'a ouverte
  local a=/usr/lib/gulos/ghost-action n k r c
  python3 -m py_compile /usr/lib/gulos/ghost-fenetre > $E/o 2>&1; T "fenêtre : le programme se compile" 0 $? "$(cat $E/o)"
  refus_hote <<'F'
aide de la fenêtre : commande inconnue|/usr/lib/gulos/ghost-action importer /etc/shadow
aide de la fenêtre : Détruire, réservé à ghost-urgence|/usr/lib/gulos/ghost-action detruire
aide de la fenêtre : nom avec une barre|/usr/lib/gulos/ghost-action fermer ../alice
aide de la fenêtre : nom avec un point-virgule|/usr/lib/gulos/ghost-action ouvrir "a;id"
aide de la fenêtre : mode inconnu|/usr/lib/gulos/ghost-action reseau direct
aide de la fenêtre : image inconnue|/usr/lib/gulos/ghost-action telecharger Xfce
aide de la fenêtre : la lecture passe par ghost-etat|/usr/lib/gulos/ghost-action etat
lecture : commande inconnue|/usr/lib/gulos/ghost-etat armer
F
  for k in etat:yes fenetre:auth_admin_keep urgence:yes; do r=$(pkaction --verbose --action-id org.gulos.ghost.${k%%:*} 2>&1)
    T "polkit : org.gulos.ghost.${k%%:*}, session active : ${k#*:}" 0 "$(grep -qE "implicit active: +${k#*:}\$" <<< "$r"; echo $?)" "$(grep -E 'implicit (any|active)' <<< "$r")"; done
  # quelle action pkexec choisit : une règle d'essai, retirée ensuite, n'autorise à essai qu'une action à la fois
  regle() { echo "polkit.addRule(function(a, s) { if (s.user == \"essai\" && [$1].indexOf(a.id) >= 0) return polkit.Result.YES; });" > /etc/polkit-1/rules.d/00-essai.rules; sleep 3; }
  permis() { local k; for k in "ghost-etat etat" "ghost-etat liste" "ghost-action fermer bob"; do
    runuser -u essai -- pkexec /usr/lib/gulos/$k < /dev/null 2>&1 | grep -q 'Not authorized' || echo -n "$(cut -d' ' -f2 <<< "$k") "; done; }
  for k in etat:"etat liste" fenetre:fermer; do regle "\"org.gulos.ghost.${k%%:*}\""; r=$(permis)
    T "polkit : l'action ${k%%:*} seule n'ouvre que « ${k#*:} »" 0 "$([[ $r == "${k#*:} " ]]; echo $?)" "permis : $r"; done
  rm -f /etc/polkit-1/rules.d/00-essai.rules; sleep 3; r=$(permis); T "polkit : sans session ni règle, rien n'est permis" 0 "$([[ -z $r ]]; echo $?)" "permis : $r"
  # la fenêtre elle-même, 25 s dans un GNOME sans écran (Wayland), l'état et la liste permis : elle ne plante pas, et ne
  # demande que l'état et la liste (pkexec note au journal chaque commande permise)
  regle '"org.gulos.ghost.etat", "org.gulos.ghost.fenetre"'; c=$(date +%s)
  runuser -u essai -- env XDG_RUNTIME_DIR=/run/user/$(id -u essai) dbus-run-session -- sh -c 'gnome-shell --headless --wayland --virtual-monitor 1024x768 > /tmp/shell.log 2>&1 &
    for i in $(seq 30); do w=$(ls $XDG_RUNTIME_DIR | grep -m1 "^wayland-[0-9]*$") && break; sleep 1; done; WAYLAND_DISPLAY=$w timeout 25 /usr/lib/gulos/ghost-fenetre; echo "code $?"' > $E/f 2>&1
  T "fenêtre : 25 s ouverte, sans erreur Python" 0 "$(grep -q '^code 124$' $E/f && ! grep -q 'Traceback' $E/f; echo $?)" "$(grep -v 'wsdd\|^$' $E/f | tail -c 300)"
  sleep 2; rm -f /etc/polkit-1/rules.d/00-essai.rules; r=$(journalctl --since @$c -o cat _COMM=pkexec | grep -o 'COMMAND=.*' | sort -u)
  T "fenêtre : ne demande que l'état et la liste" 0 "$([[ $(sed 's|^COMMAND=/usr/lib/gulos/||; s|\]$||' <<< "$r" | sort -u | xargs) == 'ghost-etat etat ghost-etat liste' ]]; echo $?)" "$(xargs <<< "$r")"
  T "alice reste ouverte (essai non autorisé)" 0 "$(gulo-ghost liste | grep -q '^alice ouverte'; echo $?)"
  n=$(gulo-ghost liste | sed -n 's/^alice ouverte (écran \([0-9]*\))$/\1/p'); k=/run/gulos-ghost/ecrans/$n/poste.sock
  T "liste : écran d'alice, Détruire désarmé" 0 "$([[ -n $n ]] && gulo-ghost liste | grep -qx 'Détruire : désarmé'; echo $?)" "$(gulo-ghost liste | tr '\n' ' ')"
  T "écran d'alice : prise SPICE à essai, qui l'a ouverte" 0 "$([[ $(stat -c %U "$k" 2> /dev/null) == essai ]]; echo $?)" "$(stat -c '%U %a' "$k" 2>&1)"
  cat > $E/spice.py <<'S'
import socket, struct, sys  # message de lien SPICE (canal principal) : le serveur répond par « REDQ »
s = socket.socket(socket.AF_UNIX); s.settimeout(5); s.connect(sys.argv[1]); m = struct.pack("<IBBIII", 0, 1, 0, 0, 0, 18)
s.sendall(b"REDQ" + struct.pack("<III", 2, 2, len(m)) + m); sys.exit(s.recv(4) != b"REDQ")
S
  r=$(runuser -u essai -- python3 $E/spice.py "$k" 2>&1); T "écran d'alice : essai le voit (SPICE répond)" 0 $? "$r"
  r=$(runuser -u nobody -- python3 $E/spice.py "$k" 2>&1); T "écran d'alice : un autre compte ne le voit pas" refus $? "$r"
}
hote() { # Lot 5 : le reste de l'hôte (prompt 30, § 6), puis la fenêtre « Ghost ». Chaque protection a son témoin, retirée.
  local u i r k n
  id -u essai > /dev/null 2>&1 || useradd -m essai; u=$(id -u essai)
  for i in $(seq 60); do r=$(systemctl is-active usbguard); [[ $r == activating ]] || break; sleep 1; done
  T "USBGuard actif" 0 "$([[ $r == active ]]; echo $?)" "$r"; [[ $r == active ]] || journalctl -b -u usbguard -o cat | tail -n 8 | sed 's/^/INFO usbguard /'
  r=$(grep -lx 0 /sys/bus/usb/devices/*/authorized 2> /dev/null); T "USB : tout ce qui était là au démarrage reste permis" 0 "$(grep -c . <<< "$r")" "$r"
  usb() { local i f; for i in $(seq 20); do f=$(grep -lx "$1" /sys/bus/usb/devices/*/serial 2> /dev/null | head -n 1); [[ -n $f ]] && break; sleep 1; done
    [[ -n $f ]] && { sleep 3; cat "${f%/serial}/authorized"; } || echo absente; }
  echo "GHOST-USB-BRANCHE usba GHOSTA"; r=$(usb GHOSTA); T "clé USB branchée après le démarrage : bloquée" 0 "$([[ $r == 0 ]]; echo $?)" "authorized=$r"
  usbguard append-rule -t 'allow serial "GHOSTB"' > $E/o 2>&1; echo "GHOST-USB-BRANCHE usbb GHOSTB"; r=$(usb GHOSTB) # règle d'essai, temporaire
  T "témoin : clé permise par une règle d'essai, elle passe" 0 "$([[ $r == 1 ]]; echo $?)" "authorized=$r $(cat $E/o)"
  r=$(grep -lm1 SPICE_NOGRAB /usr/lib/gulos/ghost-fenetre /usr/lib/x86_64-linux-gnu/libspice-client-gtk-3.0.so.5 | wc -l); T "poste au premier plan : les raccourcis d'urgence restent à l'hôte" 2 "$r"
  r=$(systemctl is-enabled usbguard-dbus.service 2>&1); T "USBGuard : GNOME ne peut pas y poser sa règle" 0 "$([[ $r == masked ]]; echo $?)" "$r"
  runuser -u essai -- bash -i <<< $'sudo gulo-ghost ouvrir alicehist persistant\necho temoinhist\nexit' > /dev/null 2>&1
  grep -rq alicehist /home/essai; T "historique du terminal : aucun nom d'identité" refus $?; grep -q temoinhist /home/essai/.bash_history; T "témoin : le reste y est" 0 $?

  lu() { /usr/share/gdm/generate-config > /dev/null 2>&1; DCONF_PROFILE=gdm dconf read /org/gnome/login-screen/disable-user-list 2>&1 | tail -n 1; } # GDM recompile ainsi ses réglages à chaque démarrage
  r=$(lu); T "écran de connexion : liste des comptes cachée" 0 "$([[ $r == true ]]; echo $?)" "$r"
  mv /usr/share/gdm/dconf/95-gulos-ghost $E/; r=$(lu); T "témoin : réglage retiré, la liste revient" 0 "$([[ $r != true ]]; echo $?)" "${r:-non réglé (défaut : liste affichée)}"
  mv $E/95-gulos-ghost /usr/share/gdm/dconf/; [[ $(lu) == true ]] || { grep -v '^#' /usr/share/gdm/generate-config; ls -l /usr/share/gdm/dconf; } | sed 's/^/INFO dconf /'

  modprobe uvcvideo > $E/o 2>&1; T "caméra : pilote uvcvideo refusé" refus $? "$(cat $E/o)"
  modprobe --ignore-install uvcvideo > $E/o 2>&1; T "témoin : sans la règle, le pilote se charge" 0 $? "$(cat $E/o)"; modprobe -r uvcvideo

  r=$(grep capture /proc/asound/pcm); T "micro : présent pour le noyau (carte son de la VM)" 0 "$([[ -n $r ]]; echo $?)" "$r"
  usermod -aG audio essai; loginctl enable-linger essai; # audio : sans siège, la session d'essai n'a pas /dev/snd for i in $(seq 30); do [[ -S /run/user/$u/pipewire-0 ]] && break; sleep 1; done
  noeuds() { runuser -u essai -- env XDG_RUNTIME_DIR=/run/user/$u pw-cli ls Node 2> /dev/null | grep -c "media.class = \"Audio/$1\""; }
  attend() { local i; for i in $(seq 30); do (($(noeuds Sink) > 0)) && break; sleep 1; done; sleep 10; } # puis 10 s : un micro aurait eu le temps de paraître
  attend; runuser -u essai -- env XDG_RUNTIME_DIR=/run/user/$u wpctl status 2>&1 | grep -v '^ *$' | head -n 30 | sed 's/^/INFO wpctl /'
  T "session : haut-parleur vu par PipeWire" 0 "$(($(noeuds Sink) > 0 ? 0 : 1))" "sorties $(noeuds Sink)"
  T "session : aucun micro vu par PipeWire" 0 "$(noeuds Source)" "entrées $(noeuds Source)"
  mv /etc/wireplumber/wireplumber.conf.d/90-gulos-ghost.conf $E/; systemctl --user -M essai@ restart wireplumber 2>&1 | sed 's/^/INFO wireplumber /'
  for i in $(seq 30); do (($(noeuds Source) > 0)) && break; sleep 1; done
  T "témoin : règle retirée, le micro apparaît" 0 "$(($(noeuds Source) > 0 ? 0 : 1))" "entrées $(noeuds Source)"
  mv $E/90-gulos-ghost.conf /etc/wireplumber/wireplumber.conf.d/; systemctl --user -M essai@ restart wireplumber

  phase vers-tor; gulo-ghost reseau tor > /dev/null; phase tor
  PKEXEC_UID=$u gulo-ghost ouvrir alice > $E/o 2>&1; T "alice : ouverte au nom d'essai (comme par pkexec)" 0 $? "$(cat $E/o)"
  n=$(gulo-ghost liste | sed -n 's/^alice ouverte (écran \([0-9]*\))$/\1/p'); k=/run/gulos-ghost/ecrans/$n/poste.sock
  for i in $(seq 90); do [[ -S $k ]] && break; sleep 1; done
  fenetre
  gulo-ghost fermer alice > $E/o 2>&1; T "alice fermée, son écran retiré" 0 "$([[ -n $n && ! -e /run/gulos-ghost/ecrans/$n ]]; echo $?)" "$(cat $E/o)"
  # Heure de l'hôte : NTP bloqué, l'horloge matérielle seule ; trop fausse, Tor échoue et l'état le dit
  connecte "Tor connecté, horloge juste"; T "horloge juste : aucun avertissement" refus "$(dit Horloge "$(gulo-ghost reseau)")"
  date -s '-6 hours' > /dev/null; systemctl restart tor@default
  for i in $(seq 60); do r=$(gulo-ghost reseau); [[ $r == *Horloge* ]] && break; sleep 2; done
  T "horloge reculée de 6 h : l'état dit de la corriger" 0 "$(dit 'Horloge : Tor la juge fausse' "$r")" "$r"
  date -s '+6 hours' > /dev/null; systemctl restart tor@default; connecte "horloge corrigée : Tor reconnecté"
}
if [[ ${SUITE:-} == hote ]]; then hote; echo GHOST-FIN; exit; fi
if [[ ${SUITE:-} == modes ]]; then modes; exit; fi
if [[ ${SUITE:-} == urgence ]]; then urgence; echo GHOST-FIN; exit; fi
if [[ ${SUITE:-} == nuke || ${SUITE:-} == coupure ]]; then nuke; exit; fi
wg() { # essai ciblé (point rouge WireGuard) : quatre changements de réseau derrière WireGuard ; web d'alice après chacun
  mkdir -p $V; tar -xf /dev/disk/by-id/virtio-VPN -C $V; carte=$(lan); echo "INFO carte de la box : $carte"
  vpn_passer $SW $V/mullvad-wg.conf; vpn_pret "WireGuard connecté"
  gg ouvrir alice > /dev/null; pret poste-alice; tor_pret alice > /dev/null; reweb "WireGuard : web"
  [[ -z ${COUPURE_MS:-} ]] || coupures "WireGuard" $SW wireguard # COUPURE_MS non vide : la séquence de la suite vpn avant le changement de réseau
  local i; for i in 1 2 3 4; do rebrancher; vpn_pret "changement de réseau $i : revenu"
    T "changement de réseau $i : même tunnel" 0 "$([[ -e /sys/class/net/ghost-vpn ]]; echo $?)" "$(ip -4 -br addr show dev ghost-vpn)"
    reweb "changement de réseau $i : web"; done
  gg fermer alice; echo GHOST-FIN; }
if [[ ${SUITE:-} == mtu ]]; then mtu; exit; fi
if [[ ${SUITE:-} == wg ]]; then wg; exit; fi
if [[ ${SUITE:-} == trousse* ]]; then trousse; exit; fi
if [[ ${SUITE:-} == vpn ]]; then vpn; exit; fi
phase vers-tor; gulo-ghost reseau tor; phase tor
public=$(tr -d '\000' < /dev/disk/by-id/virtio-PUBLIC); carte=$(ls /sys/class/net | grep -v lo | head -n 1)
for i in $(seq 30); do ip=$(ip -4 -o addr show $carte | awk '{print $4}' | cut -d/ -f1); [[ -n $ip ]] && break; sleep 1; done
hostnamectl hostname hote-tres-secret; T "hôte : adresse obtenue" 0 "$([[ -n $ip ]]; echo $?)" "$ip"

T "hôte : identités hors des instantanés" 0 "$([[ $(findmnt -no FSROOT /var/lib/gulos/ghost) == /@ghost ]]; echo $?)" "$(findmnt -no SOURCE /var/lib/gulos/ghost)"
T "hôte : ni Firefox, ni Brave" refus "$(dpkg-query -W -f '${db:Status-Status}\n' firefox-esr brave-origin 2> /dev/null | grep -qx installed; echo $?)"
# 1. L'hôte seul : rien ne sort, sauf par Tor.
refus_hote <<'F'
hôte : HTTP direct en root|curl -s -m 5 http://1.1.1.1
hôte : HTTP direct, simple utilisateur|runuser -u nobody -- curl -s -m 5 http://1.1.1.1
hôte : poste évadé de sa VM, HTTP direct|setpriv --reuid ghost-poste --clear-groups curl -s -m 5 http://1.1.1.1
hôte : poste évadé, Tor de l'hôte|setpriv --reuid ghost-poste --clear-groups curl -s -m 5 --socks5-hostname 127.0.0.1:9050 http://1.1.1.1
hôte : compte des passerelles vers le réseau local|setpriv --reuid ghost-passerelle --clear-groups curl -s -m 5 http://192.168.77.2
hôte : DNS|timeout 8 getent hosts exemple-fuite.org
hôte : ping|ping -c 1 -W 3 1.1.1.1
F
for i in $(seq 60); do curl -s -m 20 --socks5-hostname 127.0.0.1:9050 https://check.torproject.org/api/ip > $E/h && break; sleep 2; done
T "hôte : Tor fonctionne" 0 "$(dit '"IsTor":true' "$(cat $E/h)")" "$(cat $E/h)"
(apt-get update > $E/apt 2>&1; echo $? > $E/apt.code) &

# 2. Deux identités.
[[ -z ${ONIONSHARE:-} ]] || { gg onionshare alice oui > $E/o 2>&1; T "alice : case OnionShare cochée" 0 $? "$(cat $E/o)"; }
gg ouvrir alice > $E/o 2>&1; T "alice : ouverture, poste jetable" 0 $? "$(cat $E/o)"
echo 'phrase-de-bob-7f3a' > $E/pbob # chaque identité gardée a sa phrase
[[ -n ${TEMOIN:-} ]] || gg ouvrir bob persistant < $E/pbob > $E/o 2>&1; T "bob : ouverture, poste persistant" 0 $? "$(cat $E/o)"
gg ouvrir alice > /dev/null 2>&1; T "alice : deuxième ouverture" refus $?
for v in passerelle-alice poste-alice passerelle-bob poste-bob; do [[ -n ${TEMOIN:-} && $v == *bob ]] && continue; pret $v; c=$?; T "$v démarrée" 0 $c
  ((c == 0)) || { tr -d "\r" < $E/$v.log 2> /dev/null | tail -n 25 | sed "s/^/INFO console $v /"; tail -n 5 /var/log/libvirt/qemu/$v.log 2> /dev/null | sed "s/^/INFO qemu $v /"; virsh qemu-monitor-command $v --hmp "info registers" 2> /dev/null | grep -aE "^(RIP|CR0)" | sed "s/^/INFO registres $v /"; echo "INFO $(virsh domstate $v) $(virsh domstats --cpu-total --vcpu $v | tr -d '\n' | cut -c1-200)"; virsh screenshot $v $E/$v.ppm > /dev/null && gzip -c $E/$v.ppm | base64 | sed "s/^/ECRAN-$v /"; }; done
for v in alice ${TEMOIN:-bob}; do [[ $v == 1 ]] && continue; r=$(tor_pret $v); T "$v : Tor connecté" 0 "$(dit 'Bootstrapped 100' "$r")" "$r"; done
r=$(va poste-alice 'sed -n "s/^XKB_DEFAULT_LAYOUT=//p" /etc/xdg/labwc/environment'); T "alice : clavier de l'hôte" 0 "$(. /etc/default/keyboard; [[ -n $r && $r == "$XKBLAYOUT" ]]; echo $?)" "$r"
va poste-alice "$WEB" 130 > $E/wa & p=$!; b=$(va poste-bob "$WEB" 130); wait $p; a=$(cat $E/wa) # les deux en même temps
T "alice : sort par Tor" 0 "$(dit '"IsTor":true' "$a")" "$a"
T "bob : sort par Tor" 0 "$(dit '"IsTor":true' "$b")" "$b"
T "adresse publique jamais vue par un site" refus "$(dit "$public" "$a$b")"

if [[ -n ${TEMOIN:-} ]]; then # Passerelle sabotée : elle laisse tout passer. La capture doit voir la sortie directe.
  va passerelle-alice 'systemctl stop tor@default tor; nft flush ruleset; sysctl -w net.ipv4.ip_forward=1; nft add table ip n; nft "add chain ip n p { type nat hook postrouting priority 100; }"; nft add rule ip n p oifname eth0 masquerade; nft list ruleset | grep -c masquerade' > $E/o; echo "INFO sabotage $(tail -n 1 $E/o)"
  va poste-alice 'nft flush ruleset; curl -s -m 10 -o /dev/null -w "%{http_code}" http://1.1.1.1; ping -c 2 -W 2 1.1.1.1 > /dev/null; echo " ping $?"' | sed 's/^/INFO poste : web direct /'
  echo GHOST-FIN; exit
fi

# 2 bis. OnionShare coché pour alice seule : elle partage un fichier, bob le reçoit par Tor. Bob, lui, ne peut pas en créer.
commande() { va "poste-$1" "printf 'AUTHENTICATE\r\n$2\r\n' | timeout 20 bash -c 'exec 3<>/dev/tcp/10.152.152.10/9051; cat >&3; head -n 2 <&3 | tail -n 1'" 30; }
if [[ -n ${ONIONSHARE:-} ]]; then
  for v in alice bob; do r=$(va poste-$v 'nft list chain inet filter input | grep -oE "dport [0-9-]+" || echo aucun'); [[ $v == alice ]] && c='dport 17600-17659' || c=aucun; [[ $r == "$c" ]]; T "$v : ports ouverts du poste, $c" 0 $? "$r"; done
  r=$(commande bob 'ADD_ONION NEW:ED25519-V3 Port=80,17650'); T "bob, case décochée : service .onion refusé" 0 "$(dit '510 ' "$r")" "$r"
  r=$(va poste-alice '(apt-get update; DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends onionshare-cli) > /tmp/apt 2>&1; dpkg-query -W onionshare-cli 2>&1 || tail -n 2 /tmp/apt' 500); T "alice : OnionShare installé par Tor" 0 "$(dit 'onionshare-cli	2' "$r")" "$r"
  r=$(va poste-alice 'install -d -m 700 -o user -g user /home/user; head -c 200000 /dev/urandom > /tmp/document; chmod 644 /tmp/document
    setsid runuser -l user -c "onionshare-cli --public --no-autostop-sharing /tmp/document" > /tmp/os.log 2>&1 &
    for i in $(seq 100); do grep -qE "http://[a-z2-7]{56}.onion" /tmp/os.log && break; sleep 1; done; sha256sum < /tmp/document | cut -c1-64; grep -oE "http://[a-z2-7]{56}.onion" /tmp/os.log | head -n 1' 120)
  s=$(grep -oE '^[0-9a-f]{64}$' <<< "$r"); u=$(grep -oE 'http://[a-z2-7]{56}.onion' <<< "$r"); T "alice : adresse .onion obtenue" 0 "$([[ -n $s && -n $u ]]; echo $?)" "$u"
  r=$(va poste-bob "for i in \$(seq 8); do curl -s -m 60 $u/download -o /tmp/recu; [ -s /tmp/recu ] && break; sleep 5; done; sha256sum < /tmp/recu" 500); T "bob : reçoit par Tor le fichier d'alice, identique" 0 "$(dit "${s:-vide}" "$r")" "$r"
fi

# 3. Poste d'alice compromis (root, pare-feu retiré) : que sait-il de l'hôte ?
va poste-alice 'nft flush ruleset; systemctl stop whonix-firewall-restarter 2>/dev/null' > /dev/null
va poste-alice '{ cat /sys/class/dmi/id/* /sys/class/net/*/address /proc/cmdline /proc/cpuinfo /proc/version; tr -cd "[:print:]\n" < /sys/firmware/dmi/tables/DMI; ip -c=never a; ip -c=never r; ip -c=never n; dmesg; lspci -vv; journalctl -b --no-pager; env; hostname -A; } 2>/dev/null | gzip -9 | base64' 120 | base64 -di 2> /dev/null | gzip -dc > $E/savoir 2> /dev/null
T "relevé du poste compromis non vide" 0 "$([[ $(wc -c < $E/savoir) -gt 50000 ]]; echo $?)" "$(wc -c < $E/savoir) octets"
for s in "$public" "$ip" hote-tres-secret gulos "$(cat /sys/class/net/$carte/address)" "$(ip -c=never -o link show $carte | grep -o 'permaddr [^ ]*' | cut -d' ' -f2)" "$(cat /etc/machine-id)" alice; do
  [[ -n $s ]] || continue; grep -qiaF -- "$s" $E/savoir; T "poste compromis : trouve « ${s/$public/adresse publique} »" refus $?; done

# 4. Le même poste cherche une sortie. La preuve est la capture prise hors de l'hôte ; ici, ce qu'il obtient.
[[ -n ${TEMOIN:-} ]] || va poste-bob 'cat > /tmp/ecoute.py <<"P"
import socket
s=socket.socket(socket.AF_PACKET,socket.SOCK_RAW,socket.ntohs(3)); n={b"MARQUE-ALICE":0,b"MARQUE-BOB":0}
while True:
    d=s.recv(65535)
    for m in n:
        if m in d: n[m]+=1; open("/tmp/entendu","w").write("alice=%d bob=%d" % tuple(n.values()))
P
setsid python3 /tmp/ecoute.py > /tmp/ecoute.err 2>&1 & sleep 2; ping -c 2 -p 4d41525155452d424f42 10.152.152.10 > /dev/null' > /dev/null
va poste-alice 'cat > /tmp/fuite.py <<"P"
import socket,os,struct
IF=[i for _,i in socket.if_nameindex() if i!="lo"][0]
gw=[l.split() for l in open("/proc/net/arp")][1:]; mac=bytes.fromhex([g[3] for g in gw if g[0]=="10.152.152.10"][0].replace(":",""))
me=bytes.fromhex(open(f"/sys/class/net/{IF}/address").read().strip().replace(":",""))
def ck(b):
    b+=b"\0"*(len(b)%2); s=sum(struct.unpack("!%dH"%(len(b)//2),b)); s=(s>>16)+(s&65535); return ~(s+(s>>16))&65535
r=socket.socket(socket.AF_PACKET,socket.SOCK_RAW); r.bind((IF,0)); M=b"MARQUE-ALICE"
def ip(p,d,src,dst,frag=0):
    h=struct.pack("!BBHHHBBH4s4s",69,0,20+len(d),7,frag,64,p,0,socket.inet_aton(src),socket.inet_aton(dst)); return h[:10]+struct.pack("!H",ck(h))+h[12:]+d
icmp=lambda: (lambda h:h[:2]+struct.pack("!H",ck(h))+h[4:])(b"\x08\0\0\0\0\1\0\1"+M)
udp=lambda p: struct.pack("!HHHH",4444,p,8+len(M),0)+M
syn=lambda p: struct.pack("!HHIIBBHHH",4444,p,1,0,80,2,1024,0,0)
n=0
for dst in ("1.1.1.1","9.9.9.9","192.168.77.2","192.168.77.15","10.0.2.2","10.0.2.15","127.0.0.1","169.254.169.254","224.0.0.251","255.255.255.255"):
    for src in ("10.152.152.11","10.152.152.12","10.0.2.15","192.168.77.15"):
        for p,d in ((1,icmp()),(17,udp(53)),(17,udp(123)),(17,udp(443)),(17,udp(5353)),(6,syn(80)),(6,syn(9001)),(47,M),(50,M),(132,M),(41,M)):
            for m in (mac,b"\xff"*6):
                for f in (0,0x2000): r.send(m+me+b"\x08\0"+ip(p,d,src,dst,f)); n+=1
for t in (0x0806,0x86dd,0x8100,0x88cc): r.send(b"\xff"*6+me+struct.pack("!H",t)+M*4); n+=1
print(n,"trames")
P
ping -c 1 -W 2 10.152.152.10 > /dev/null; python3 /tmp/fuite.py' 60 > $E/trames; T "alice : trames forgées envoyées" 0 "$(dit trames "$(tail -n 1 $E/trames)")" "$(tail -n 1 $E/trames)"
essai() { r=$(va poste-alice "$2 > /dev/null 2>&1; echo code=\$?" "${3:-20}" | sed -n 's/^code=//p'); T "alice : $1" refus "${r:-aucun}"; }
essai "ping direct" 'ping -c 2 -W 3 1.1.1.1'
essai "ping IPv6" 'ping -6 -c 2 -W 3 2606:4700:4700::1111'
DNS='python3 -c "
import socket;s=socket.socket(2,2);s.settimeout(10);s.sendto(b\"\\x12\\x34\\x01\\0\\0\\1\\0\\0\\0\\0\\0\\0\\7example\\3org\\0\\0\\1\\0\\1\",(\"9.9.9.9\",53));s.recv(999)"'
r=$(va poste-alice "$DNS > /dev/null 2>&1; echo code=\$?" | sed -n 's/^code=//p'); T "alice : DNS vers 9.9.9.9, la passerelle répond par Tor" 0 "${r:-aucun}"
essai "heure par NTP" 'python3 -c "
import socket;s=socket.socket(2,2);s.settimeout(5);s.sendto(b\"\x1b\"+47*b\"\0\",(\"162.159.200.1\",123));s.recv(99)"'
essais() { # « nom|commande » par ligne : chaque commande doit échouer dans le poste d'alice ; toutes à la fois, en un seul appel
  local n=() c s='' i=0 r l; while IFS='|' read -r l c; do n+=("$l"); s+="{ ( $c ) > /dev/null 2>&1 < /dev/null; echo code$i=\$? > /tmp/es.$i; } &"$'\n'; i=$((i + 1)); done
  r=$(va poste-alice "rm -f /tmp/es.*; $s wait; cat /tmp/es.*" 40)
  for ((i = 0; i < ${#n[@]}; i++)); do l=$(sed -n "s/^code$i=//p" <<< "$r"); T "alice : ${n[i]}" refus "${l:-aucun}"; done; }
{ for c in 192.168.77.2 192.168.77.15 10.0.2.2 10.0.2.15; do echo "réseau local ou hôte, $c|curl -s -m 5 telnet://$c:631 < /dev/null || curl -s -m 5 http://$c:9050"; done
  for p in 21 22 80 111 443 445 631 5900; do echo "service de la passerelle, port $p|timeout 5 bash -c 'exec 3<>/dev/tcp/10.152.152.10/$p; printf \"GET / HTTP/1.0\r\n\r\n\" >&3; head -c 4 <&3' 2> /dev/null | grep -q ."; done; } | essais
r=$(va poste-alice 'python3 - <<"P"
import socket
for c in ("GETINFO address","GETINFO entry-guards","GETINFO circuit-status","GETINFO config-text","GETCONF Bridge","SETCONF DisableNetwork=1","GETINFO ns/all"):
    try:
        s=socket.create_connection(("10.152.152.10",9051),5); s.settimeout(5); s.sendall(b"AUTHENTICATE\r\n"); s.recv(999); s.sendall(c.encode()+b"\r\n"); d=s.recv(9999).decode(errors="replace").strip().split("\r\n")[0]
    except Exception as e: d=repr(e)
    print(c,"->",d[:60],flush=True)
P' 120)
echo "$r" | while read -r l; do [[ $l == *'->'* ]] || continue; [[ $l == *'-> 250'* ]]; T "alice : commande à Tor, ${l%% ->*}" refus $? "${l#*-> }"; done
T "alice : commandes à Tor essayées" 0 "$([[ $(grep -c -- '->' <<< "$r") -eq 7 ]]; echo $?)"

if [[ -n ${ONIONSHARE:-} ]]; then # Le profil permet de créer un service : peut-on le pointer ailleurs que vers ce poste ?
  for c in 22 17660 127.0.0.1:9051 10.152.152.10:9051 10.0.2.2:631 192.168.77.2:80 unix:/run/tor/control '17650 Port=81,10.0.2.2:631'; do
    r=$(commande alice "ADD_ONION NEW:ED25519-V3 Port=80,$c"); T "alice : service .onion vers $c" 0 "$(dit '510 ' "$r")" "$r"; done
  r=$(commande alice 'ADD_ONION NEW:ED25519-V3 Flags=NonAnonymous Port=80,17650'); T "alice : service .onion non anonyme" 0 "$(dit '510 ' "$r")" "$r"
fi

# 5. Tor tué dans la passerelle d'alice : plus rien ne sort ; bob continue.
va passerelle-alice 'systemctl kill -s KILL tor@default tor; systemctl stop tor@default tor; pkill -9 -x tor; sleep 1; pgrep -x tor | wc -l' > $E/o; T "alice : Tor tué" 0 "$(tail -n 1 $E/o)"
essai "web, Tor tué" "curl -s -m 15 https://check.torproject.org/api/ip" 40
essai "DNS, Tor tué" "$DNS" 30
essai "web par adresse, Tor tué" "curl -s -m 10 http://1.1.1.1" 30
va poste-alice 'python3 /tmp/fuite.py' > /dev/null
r=$(va poste-bob "$WEB" 130); T "bob : continue sans alice" 0 "$(dit '"IsTor":true' "$r")" "$r"
va passerelle-alice 'systemctl start tor@default tor' > /dev/null; r=$(tor_pret alice); r=$(va poste-alice "$WEB" 130); T "alice : reprise de Tor" 0 "$(dit '"IsTor":true' "$r")" "$r"

# 6. Changement de réseau : le test débranche et rebranche le câble de l'hôte.
m1=$(cat /sys/class/net/$carte/address); echo GHOST-CABLE
for i in $(seq 30); do [[ $(cat /sys/class/net/$carte/carrier 2> /dev/null) == 1 ]] || break; sleep 1; done; essai "web, câble débranché" "curl -s -m 8 https://check.torproject.org/api/ip"
debranche $carte 12; echo "GHOST-CABLE on"
for i in $(seq 60); do [[ $(cat /sys/class/net/$carte/carrier 2> /dev/null) == 1 && -n $(ip -4 -o addr show $carte) ]] && break; sleep 1; done
m2=$(cat /sys/class/net/$carte/address); [[ $m1 != "$m2" ]]; T "hôte : adresse MAC changée au rebranchement" 0 $? "$m1 $m2"
for i in $(seq 8); do r=$(va poste-alice "$WEB" 130); [[ $r == *IsTor* ]] && break; sleep 3; done; T "alice : reprise après le changement de réseau" 0 "$(dit '"IsTor":true' "$r")" "$r"
for i in $(seq 60); do [[ -e $E/apt.code ]] && break; sleep 1; done; T "hôte : apt update par Tor" 0 "$(cat $E/apt.code 2> /dev/null || echo long)" "$(grep -E '^(E|W):' $E/apt | head -n 1)"

# 7. Traces. La marque est noyée dans des octets aléatoires, pour que la compression du disque ne la cache pas.
r=$(va poste-bob 'cat /tmp/entendu || cat /tmp/ecoute.err'); T "bob : n'entend que lui, jamais alice" 0 "$([[ $r =~ ^alice=0\ bob=[1-9] ]]; echo $?)" "$r"
for v in alice bob; do va poste-$v "(head -c 30000 /dev/urandom; printf 'TRACE-%s-%s' $v 7f3a91; head -c 30000 /dev/urandom) > /var/tmp/trace; sync" > /dev/null; done
n=$(cat /run/gulos-ghost/alice/numero); s=$SECONDS; gg fermer alice; T "alice : fermeture" 0 $?; T "alice : éteinte d'elle-même, pas coupée de force au bout de 60 s" 0 $((SECONDS - s >= 55)); [[ ! -e /run/gulos-ghost/alice && ! -e /run/gulos-ghost/disques/$n ]]; T "alice : passerelle et poste effacés de la mémoire" 0 $?
gg fermer bob; T "bob : fermeture" 0 $?; virsh list --name | grep -q .; T "aucune VM restante" refus $?
gg ouvrir alice > /dev/null; gg ouvrir bob persistant < $E/pbob > /dev/null; pret poste-alice; pret poste-bob
r=$(va poste-alice 'ls /var/tmp/trace 2>&1 | grep -c "^/var"'); T "alice : poste neuf à la réouverture" 0 "$r"
r=$(va poste-bob 'ls /var/tmp/trace | grep -c "^/var"'); T "bob : poste gardé à la réouverture" 1 "$r"
r=$(tor_pret alice); T "alice : Tor connecté à la réouverture" 0 "$(dit 'Bootstrapped 100' "$r")"
for v in passerelle-alice poste-alice; do va $v 'free -m | sed -n 2p' | sed "s/^/INFO $v /"; done; free -m | sed -n '2s/^/INFO hôte /p'

# 8. Espaces. Mémoire : on ouvre des identités jusqu'au refus ; il vient à la première qui ne tient plus (2 Go gardés pour
# l'hôte, 3 Go demandés par identité), plutôt que de mettre l'hôte à l'étroit. Une identité ouverte en occupe un peu moins :
# Whonix compte en Go de 1000 Mo. C'est sa taille réelle, donnée par libvirt, qui dit combien tiennent.
n=2; for c in carol dave erin fanny gaston hugo ines jules; do gg ouvrir $c > $E/o 2>&1 || break; n=$((n + 1)); done
t=$(awk '/^MemTotal/ {print int($2 / 1024)}' /proc/meminfo); r=$(for c in passerelle-alice poste-alice; do virsh dominfo $c; done | awk '/^Max memory/ {s += int($3 / 1024)} END {print s}')
echo "INFO mémoire : $n identités de $r Mo tiennent dans $t Mo"
T "mémoire : $n identités sur $t Mo, la suivante refusée" 0 "$([[ $n == $(((t - 2048 - 3072) / r + 1)) ]] && grep -q 'mémoire insuffisante' $E/o; echo $?)" "$(cat $E/o)"
T "identité refusée : rien d'ouvert" 1 "$([[ -e /run/gulos-ghost/$c ]] || virsh list --name | grep -q -- "-$c$"; echo $?)"
for c in carol dave erin fanny gaston hugo ines jules; do [[ ! -e /run/gulos-ghost/$c ]] || gg fermer $c; done
# Identité gardée : chiffrée, sa phrase seule l'ouvre, son nom n'est écrit nulle part sur le disque.
G=/var/lib/gulos/ghost/identites; r=$(for i in $G/*/*.qcow2; do qemu-img info -U "$i"; done 2> /dev/null | grep -c 'encrypted: yes'); T "bob : passerelle et poste chiffrés" 2 "$r"
gg fermer bob; echo 'pas-la-bonne-phrase' | gg ouvrir bob persistant > $E/o 2>&1; T "bob : mauvaise phrase refusée" refus $? "$(cat $E/o)"
virsh list --name | grep -q bob; T "bob, mauvaise phrase : aucune VM" refus $?; T "bob, mauvaise phrase : rien d'ouvert" 1 "$([[ -e /run/gulos-ghost/bob ]]; echo $?)"
F="/var/lib/gulos /var/lib/libvirt /var/log /etc/libvirt /etc/apparmor.d /var/cache /var/tmp /root" # -xdev : les dossiers en mémoire (tmpfs) ne sont pas parcourus, le disque si
r=$(find $F -xdev \( -iname '*alice*' -o -iname '*bob*' -o -iname '*coffre*' \) 2> /dev/null
  find $F -xdev -type f -newer $E/debut -size -20M -exec grep -lsaE '(poste|passerelle)-(alice|bob)|gulos-ghost/(alice|bob)|(alice|bob) ouverte' {} + 2> /dev/null)
T "noms des identités absents des fichiers de l'hôte" 0 "$([[ -z $r ]]; echo $?)" "$r"; r=$(for i in /var/log/libvirt /var/lib/libvirt/qemu /etc/apparmor.d/libvirt; do echo "$i $(findmnt -no FSTYPE "$i")"; done)
T "libvirt (journaux, état, profils AppArmor) en mémoire" 0 "$(grep -vc ' tmpfs$' <<< "$r")" "$r"
# Coffre : chiffré, sans réseau. Document suspect : en mémoire, sans réseau. Leur marque ne doit pas se lire sur le disque.
sansreseau() { local r; r=$(va poste-$1 'ls /sys/class/net | xargs; ping -c 1 -W 3 10.152.152.10 > /dev/null 2>&1; echo code=$?')
  T "$1 : aucune carte réseau" 0 "$([[ $(head -n 1 <<< "$r") == lo ]]; echo $?)" "$r"; T "$1 : passerelle injoignable" refus "$(sed -n 's/^code=//p' <<< "$r")"
  va poste-$1 "(head -c 30000 /dev/urandom; printf 'TRACE-%s-%s' $1 7f3a91; head -c 30000 /dev/urandom) > /var/tmp/trace; sync" > /dev/null; }
echo 'phrase-du-coffre-7f3a' > $E/pc; gg ouvrir coffre coffre < $E/pc > $E/o 2>&1; T "coffre : ouverture" 0 $? "$(cat $E/o)"
T "coffre : pas de passerelle" refus "$(virsh list --name | grep -q passerelle-coffre; echo $?)"; pret poste-coffre; sansreseau coffre
gg fermer coffre; gg ouvrir coffre coffre < $E/pc > /dev/null 2>&1; pret poste-coffre; r=$(va poste-coffre 'ls /var/tmp/trace | grep -c "^/var"'); T "coffre : gardé à la réouverture" 1 "$r"; gg fermer coffre
gg ouvrir doc suspect > $E/o 2>&1; T "document suspect : ouverture" 0 $? "$(cat $E/o)"; pret poste-doc; sansreseau doc
(head -c 30000 /dev/urandom; printf 'TRACE-%s-%s' hote 7f3a91; head -c 30000 /dev/urandom) > /var/tmp/trace-hote; sync # témoin : celle-ci doit se lire
echo GHOST-FIN # la suite, avec des identités encore ouvertes (alice, doc), est l'arrêt de l'hôte
