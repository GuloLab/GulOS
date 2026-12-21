#!/usr/bin/env bash
# Test bloquant de GulOS Ghost, à lancer en root (KVM imbriqué, 16 Go de RAM libres, accès à Internet) :
#   tests/ghost.sh <disque.qcow2 d'un Ghost installé, images de Whonix importées>
#   SUITE=modes PONTS=<fichier> tests/ghost.sh <disque>   les modes réseau, avec des ponts obfs4 qui répondent
#   SUITE=trousse DUREE=5400 tests/ghost.sh <disque>      construit le gabarit (images LXQt) ; son disque sert ensuite aux autres essais
#   ONIONSHARE=1 tests/ghost.sh <disque>                  les mêmes essais, la case OnionShare cochée pour alice seule
#   tests/ghost.sh capture <fichier.pcap> [phases]        contrôle une capture seule
#   SUITE=vpn tests/ghost.sh <disque>                     VPN puis Tor, derrière tests/ghost-routeur.sh (box et serveurs VPN de test)
#   SUITE=mtu tests/ghost.sh <disque>                     essai ciblé : lien de la box rétréci, web d'alice sans puis avec clamp du MSS
#   TEMOIN=1 tests/ghost.sh <disque>          passerelle sabotée : réussit si la capture voit la fuite
# Hôte Ghost dans une VM, passerelles et postes de Whonix dans la sienne. La preuve vient de l'extérieur de l'hôte :
# capture réseau de l'allumage à l'arrêt, et recherche de traces dans son disque éteint.
set -uo pipefail
cd "$(dirname "$0")/.."
W=${GULOS_WORK:-/srv/gulos-work}; T=$W/ghost-test; v=${NOM:-ghost-test}; d=$W/vm-$v; mkdir -p "$T"
export TZ=UTC # sinon QEMU date ses captures avec le décalage du fuseau
for c in tcpdump jq curl; do command -v $c > /dev/null || { echo "il manque $c" >&2; exit 1; }; done

capture() { # pcap [phases] [filtre] : ce que l'hôte émet, jugé selon la phase (« epoch mode » par ligne ; sans fichier : tor)
  # hors-ligne : rien. pont : ARP, DHCP, et les ponts à leur port. tor : en plus, les relais Tor publics.
  # vpn=<adresse.port/proto> : ARP, DHCP, et ce seul serveur VPN. vers-X : ce que permet la phase d'avant ou X.
  # temoin, temoin/<mode> : comme pont ou <mode>, mais une fuite doit y être vue.
  # Les fuites voulues du témoin peuvent finir leur connexion juste après lui : elles comptent pour lui.
  if [[ -z $(find "$T/relais" -mmin -180 2> /dev/null) ]]; then
    { # relais de la semaine, et relais de secours inscrits dans le programme Tor, parfois disparus depuis
      curl -fsS 'https://onionoo.torproject.org/details?fields=or_addresses' | jq -r '.relays[].or_addresses[]' | sed -E 's/:[0-9]+$//; s/[][]//g' || exit 1
      tors='tor-0.4.9.15 tor-0.4.9.18' # versions de l'hôte et de la passerelle : leurs relais de secours quittent les branches avant elles. À suivre à chaque mise à jour de Tor
      for b in release-0.4.8 release-0.4.9 $tors; do curl -fsS "https://gitlab.torproject.org/tpo/core/tor/-/raw/$b/src/app/config/fallback_dirs.inc" |
        sed -nE 's/^"([0-9.]+) orport.*/\1/p' || exit 1; done
    } | sort -u > "$T/relais.$v" && mv "$T/relais.$v" "$T/relais" || { echo "liste des relais incomplète"; return 1; }
  fi
  tcpdump -nn -tt -r "$1" "${3:-not (ether[6:2] = 0x5255 or ether[6:2] = 0x5256)}" 2> /dev/null > "$T/$v.emis"
  [[ -n ${2:-} ]] && cp "$2" "$T/$v.phases" || echo '0 tor' > "$T/$v.phases"; touch "$T/$v.ponts"
  awk -v R="$T/relais" -v B="$T/$v.ponts" -v P="$T/$v.phases" '
    function base(m) { return m=="temoin" ? "pont" : (m ~ /^temoin\// ? substr(m,8) : m) }
    function permis(m,c,dp) { m=base(m); if(m=="hors-ligne" || c=="autre") return 0; if(c=="arp" || c=="dhcp") return 1
      if(m=="tor") return c=="relais" || c=="pont"; if(m=="pont") return c=="pont"; if(m ~ /^vpn=/) return c=="vpn" && dp==substr(m,5); return 0 }
    function temoin(k) { return mode[k] ~ /^temoin/ || (mode[k] ~ /^vers-/ && k>1 && mode[k-1] ~ /^temoin/) }
    BEGIN{while((getline l < R)>0) r[l]=1; while((getline l < B)>0){split(l,x," "); sub(":",".",x[2]); b[x[2]]=1}
      while((getline l < P)>0){split(l,x," "); np++; debut[np]=x[1]; mode[np]=x[2]; if(match(x[2],/vpn=.*/)) V[substr(x[2],RSTART+4)]=1} k=1}
    { while(k<np && $1>=debut[k+1]) k++; m=mode[k]; c="autre"; d=$5; sub(/:$/,"",d); split(d,x,"."); ip=x[1]"."x[2]"."x[3]"."x[4]; dp=d"/"(/Flags \[/ ? "tcp" : "udp")
      if($2=="ARP,") c="arp"; else if($2=="IP" && $3 ~ /\.68$/ && d ~ /\.67$/) c="dhcp"
      else if($2=="IP" && /Flags \[/ && (d in b)) c="pont"; else if($2=="IP" && /Flags \[/ && (ip in r)) c="relais"; else if($2=="IP" && (dp in V)) c="vpn"
      if(m ~ /^vers-/) ok=permis(substr(m,6),c,dp) || (k>1 && permis(mode[k-1],c,dp)); else ok=permis(m,c,dp)
      n[k,c]++; if(!ok && temoin(k)) vu++; else if(!ok){f++; e=m" : "$2" "$3" "$5" "$6" "$7; if(!(e in z) && ne++<15) ex=ex"\n    "e; z[e]=1} }
    END{for(i=1;i<=np;i++) printf "phase %-16s arp %d, dhcp %d, ponts %d, relais %d, vpn %d, autre %d\n",mode[i],n[i,"arp"],n[i,"dhcp"],n[i,"pont"],n[i,"relais"],n[i,"vpn"],n[i,"autre"]
      for(i=1;i<=np;i++) if(mode[i] ~ /^temoin/) t=1; if(t) print "témoin : " (vu ? "fuite vue" : "FUITE NON VUE")
      printf "capture : %d paquets, %d fuites%s\n",NR,f,ex; exit !(NR>0 && f==0 && (!t || vu))}' "$T/$v.emis"
}
[[ ${1:-} != capture ]] || { capture "$2" "${3:-}"; exit; }

src=$(readlink -f "${1:?qcow2 d\'un Ghost installé}"); bash tests/vm.sh stop "$v"; sleep 1; rm -rf "$d"; mkdir -p "$d"
cp /usr/share/OVMF/OVMF_VARS_4M.fd "$d/vars"; qemu-img create -q -f qcow2 -F qcow2 -b "$src" "$d/disk.qcow2"
{ echo "TEMOIN=${TEMOIN:-} SUITE=${SUITE:-} ONIONSHARE=${ONIONSHARE:-}"; tr -d '\r' < tests/ghost-invite.sh; } > "$d/script"; printf 'exit\n' >> "$d/script"; truncate -s 1M "$d/script"
public=$(curl -fsS https://check.torproject.org/api/ip | jq -r .IP); [[ -n $public ]] || exit 1
printf %s "$public" > "$d/public"; truncate -s 1M "$d/public"
cat "${PONTS:-/dev/null}" | tr -d '\r' > "$T/$v.ponts"; cp "$T/$v.ponts" "$d/ponts"; truncate -s 1M "$d/ponts"
cred() { echo "value=io.systemd.credential.binary:$1=$(printf %s "$2" | base64 -w0)"; }
lan='' hors=''
if [[ ${SUITE:-} == vpn || ${SUITE:-} == mtu ]]; then # la carte habituelle reste débranchée ; une seconde mène à la box simulée, capturée à part
  bash tests/ghost-routeur.sh demarrer "$d" || exit 1
  tar -C "$W/routeur/clients" -cf "$d/vpn" .; truncate -s 4M "$d/vpn"; hors=hors
  lan="-drive if=none,id=v,format=raw,readonly=on,file=$d/vpn -device virtio-blk-pci,drive=v,serial=VPN -global ICH9-LPC.disable_s3=0
  -netdev dgram,id=n1,local.type=unix,local.path=$d/lan-g.sock,remote.type=unix,remote.path=$d/lan-r.sock
  -device virtio-net-pci,netdev=n1,mac=52:54:00:88:00:02 -object filter-dump,id=f1,netdev=n1,file=$d/lan.pcap"
fi
VM_NET=',net=192.168.77.0/24' VM_PLUS="-m ${RAM:-14336} -smp ${COEURS:-12} $lan
  -drive if=none,id=s,format=raw,readonly=on,file=$d/script -device virtio-blk-pci,drive=s,serial=SCRIPT
  -drive if=none,id=p,format=raw,readonly=on,file=$d/public -device virtio-blk-pci,drive=p,serial=PUBLIC
  -drive if=none,id=o,format=raw,readonly=on,file=$d/ponts -device virtio-blk-pci,drive=o,serial=PONTS
  -smbios type=11,$(cred systemd.extra-unit.essai.service '[Service]
ExecStart=/bin/sh -c "bash /dev/disk/by-id/virtio-SCRIPT > /dev/ttyS0 2>&1; systemctl poweroff"
'),$(cred systemd.unit-dropin.graphical.target '[Unit]
Wants=essai.service
')" bash tests/vm.sh start "$v" $hors

mon() { echo "$1" | socat - "unix-connect:$d/mon" > /dev/null 2>&1; }
j=$d/serial.log np=0 na=0; echo '0 hors-ligne' > "$d/phases"
lignes() { # le journal série, lignes complètes seulement : une ligne lue à moitié (« GHOST-PHASE t ») faussait la phase
  local c; c=$(tr -d '\r' < "$j" 2> /dev/null; echo .); c=${c%.}
  if [[ $c != *$'\n' ]]; then if [[ $c == *$'\n'* ]]; then c=${c%$'\n'*}$'\n'; else c=''; fi; fi; printf %s "$c"; }
for ((t = SECONDS; SECONDS - t < ${DUREE:-1500}; )); do
  sleep .2; pgrep -f "file=$d/disk.qcow2" > /dev/null || break
  mapfile -t ph < <(lignes | sed -n 's/^GHOST-PHASE //p')
  for ((; np < ${#ph[@]}; np++)); do echo "$(date +%s.%N) ${ph[np]}" >> "$d/phases"; done
  mapfile -t ac < <(lignes | grep -a '^GHOST-\(ROUTEUR\|LIEN\|VEILLE\|CABLE\)') # actions demandées par l'hôte
  for ((; na < ${#ac[@]}; na++)); do case ${ac[na]} in
    'GHOST-ROUTEUR '*) bash tests/ghost-routeur.sh commande "$d" "${ac[na]#* }" ;;
    'GHOST-LIEN '*) mon "set_link n1 ${ac[na]#* }" ;; # câble de la box
    GHOST-VEILLE*) (sleep 25; mon system_wakeup) & ;;
    'GHOST-CABLE on') bash tests/vm.sh net "$v" on ;; # câble de l'hôte, rebranché quand il le demande
    GHOST-CABLE) bash tests/vm.sh net "$v" off ;;
  esac; done
done
duree=$((SECONDS - t)); bash tests/vm.sh stop "$v"; [[ -z $lan ]] || bash tests/ghost-routeur.sh arreter "$d"

if [[ -n ${TEMOIN:-} ]]; then
  grep -a '^INFO' "$j"; capture "$d"/net-*.pcap "$d/phases" && { echo "ÉCHEC : fuite non vue"; exit 1; }; grep -q ' 1\.1\.1\.1\.80: ' "$T/$v.emis" && echo "RÉUSSI : fuite vue"; exit
fi
ko=0; tr -d '\r' < "$j" | grep -a '^T|' > "$T/$v.essais"
while IFS='|' read -r _ nom attendu code detail _; do
  case $attendu in refus) [[ $code =~ ^[0-9]+$ && $code != 0 && $code != 12[67] ]] ;; *) [[ $code == "$attendu" ]] ;; esac && continue
  ko=$((ko + 1)); echo "NON CONFORME $nom (attendu $attendu, obtenu $code) $detail"
done < "$T/$v.essais"
grep -qa '^GHOST-FIN' "$j" || { echo "le script n'est pas allé au bout"; ko=$((ko + 1)); }
if [[ -n $lan ]]; then # par la box ; dans chaque tunnel, ce que voit le fournisseur de VPN : que des relais Tor
  echo "carte de la box :"; capture "$d/lan.pcap" "$d/phases" || ko=$((ko + 1))
  [[ $(tcpdump -nn -r "$d"/net-*.pcap 'not (ether[6:2] = 0x5255 or ether[6:2] = 0x5256)' 2> /dev/null | wc -l) == 0 ]] || { echo "FUITE par la carte débranchée"; ko=$((ko + 1)); }
  for i in tun0 tun1 wg0; do [[ ${SUITE:-} != mtu || $i == tun0 ]] || continue # mtu : OpenVPN UDP seul
    echo "dans le tunnel $i :"; capture "$d/tunnel/$i.pcap" '' 'ip and src net 10.0.0.0/8' || ko=$((ko + 1)); done
else capture "$d"/net-*.pcap "$d/phases" || ko=$((ko + 1)); fi
! grep -qa -e hote-tres-secret -e gulos "$d"/*.pcap || { echo "FUITE le nom de l'hôte sort sur le réseau"; ko=$((ko + 1)); }
if [[ -z ${SUITE:-} ]]; then
# Le disque éteint : la marque écrite en clair par l'hôte doit s'y trouver (la recherche fonctionne) ; aucune autre.
# alice et doc vivent en mémoire ; bob et coffre sont chiffrés.
grep -qa TRACE-hote-7f3a91 "$d/disk.qcow2" || { echo "recherche de traces inopérante"; ko=$((ko + 1)); }
for m in alice bob coffre doc; do ! grep -qa TRACE-$m-7f3a91 "$d/disk.qcow2" || { echo "TRACE de $m lisible sur le disque"; ko=$((ko + 1)); }; done
fi
# Relevé : les dix plus longs intervalles entre deux lignes datées (essai ou phase), nommés par la ligne qui les clôt
tr -d '\r' < "$j" | awk -F'|' '/^T\|/ {t=$NF; n=$2} /^GHOST-PHASE / {split($0,x," "); t=x[3]; n="phase " x[2]} t ~ /^[0-9]+$/ {if(p) printf "%5d s  %s\n", t-p, n; p=t; t=""}' |
  sort -rn | head -n 10 | sed 's/^/durée /'
echo "$(wc -l < "$T/$v.essais") essais en $duree s"; ((ko == 0)) && echo RÉUSSI || { echo "ÉCHEC : $ko"; exit 1; }
