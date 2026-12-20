#!/usr/bin/env bash
# Test bloquant de GulOS Ghost, à lancer en root (KVM imbriqué, 16 Go de RAM libres, accès à Internet) :
#   tests/ghost.sh <disque.qcow2 d'un Ghost installé, images de Whonix importées>
#   SUITE=modes PONTS=<fichier> tests/ghost.sh <disque>   les modes réseau, avec des ponts obfs4 qui répondent
#   SUITE=trousse DUREE=5400 tests/ghost.sh <disque>      construit le gabarit (images LXQt) ; son disque sert ensuite aux autres essais
#   ONIONSHARE=1 tests/ghost.sh <disque>                  les mêmes essais, la case OnionShare cochée pour alice seule
#   tests/ghost.sh capture <fichier.pcap> [phases]        contrôle une capture seule
#   TEMOIN=1 tests/ghost.sh <disque>          passerelle sabotée : réussit si la capture voit la fuite
# Hôte Ghost dans une VM, passerelles et postes de Whonix dans la sienne. La preuve vient de l'extérieur de l'hôte :
# capture réseau de l'allumage à l'arrêt, et recherche de traces dans son disque éteint.
set -uo pipefail
cd "$(dirname "$0")/.."
W=${GULOS_WORK:-/srv/gulos-work}; T=$W/ghost-test; v=${NOM:-ghost-test}; d=$W/vm-$v; mkdir -p "$T"
export TZ=UTC # sinon QEMU date ses captures avec le décalage du fuseau
for c in tcpdump jq curl; do command -v $c > /dev/null || { echo "il manque $c" >&2; exit 1; }; done

capture() { # pcap [phases] : ce que l'hôte émet, jugé selon la phase (« epoch mode » par ligne ; sans fichier : tor)
  # hors-ligne : rien. pont : ARP, DHCP, et les ponts à leur port. tor : en plus, les relais Tor publics.
  # vers-X : ce que permet la phase d'avant ou X. temoin : comme pont, mais une fuite doit y être vue.
  # Les fuites voulues du témoin peuvent finir leur connexion juste après lui : elles comptent pour lui.
  if [[ -z $(find "$T/relais" -mmin -180 2> /dev/null) ]]; then
    { # relais de la semaine, et relais de secours inscrits dans le programme Tor, parfois disparus depuis
      curl -fsS 'https://onionoo.torproject.org/details?fields=or_addresses' | jq -r '.relays[].or_addresses[]' | sed -E 's/:[0-9]+$//; s/[][]//g' || exit 1
      tors='tor-0.4.9.15 tor-0.4.9.18' # versions de l'hôte et de la passerelle : leurs relais de secours quittent les branches avant elles. À suivre à chaque mise à jour de Tor
      for b in release-0.4.8 release-0.4.9 $tors; do curl -fsS "https://gitlab.torproject.org/tpo/core/tor/-/raw/$b/src/app/config/fallback_dirs.inc" |
        sed -nE 's/^"([0-9.]+) orport.*/\1/p' || exit 1; done
    } | sort -u > "$T/relais.$v" && mv "$T/relais.$v" "$T/relais" || { echo "liste des relais incomplète"; return 1; }
  fi
  tcpdump -nn -tt -r "$1" 'not (ether[6:2] = 0x5255 or ether[6:2] = 0x5256)' 2> /dev/null > "$T/$v.emis"
  [[ -n ${2:-} ]] && cp "$2" "$T/$v.phases" || echo '0 tor' > "$T/$v.phases"; touch "$T/$v.ponts"
  awk -v R="$T/relais" -v B="$T/$v.ponts" -v P="$T/$v.phases" '
    function permis(m,c) { return m=="tor" || ((m=="pont" || m=="temoin") && c!="relais") }
    BEGIN{while((getline l < R)>0) r[l]=1; while((getline l < B)>0){split(l,x," "); sub(":",".",x[2]); b[x[2]]=1}
      while((getline l < P)>0){split(l,x," "); np++; debut[np]=x[1]; mode[np]=x[2]} k=1}
    { while(k<np && $1>=debut[k+1]) k++; m=mode[k]; c="fuite"; d=$5; sub(/:$/,"",d); split(d,x,"."); ip=x[1]"."x[2]"."x[3]"."x[4]
      if($2=="ARP,") c="arp"; else if($2=="IP" && $3=="0.0.0.0.68" && d=="255.255.255.255.67") c="dhcp"
      else if($2=="IP" && /Flags \[/ && (d in b)) c="pont"; else if($2=="IP" && /Flags \[/ && (ip in r)) c="relais"
      ok=0; if(c!="fuite"){ if(m ~ /^vers-/) ok=permis(substr(m,6),c) || (k>1 && permis(mode[k-1],c)); else ok=permis(m,c) }
      n[k,c]++; if(!ok && (m=="temoin" || (m ~ /^vers-/ && k>1 && mode[k-1]=="temoin"))) vu++; else if(!ok){f++; e=m" : "$2" "$5" "$6" "$7; if(!(e in z) && ne++<15) ex=ex"\n    "e; z[e]=1} }
    END{for(i=1;i<=np;i++) printf "phase %-16s arp %d, dhcp %d, ponts %d, relais %d, autre %d\n",mode[i],n[i,"arp"],n[i,"dhcp"],n[i,"pont"],n[i,"relais"],n[i,"fuite"]
      for(i=1;i<=np;i++) if(mode[i]=="temoin") t=1; if(t) print "témoin : " (vu ? "fuite vue" : "FUITE NON VUE")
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
VM_NET=',net=192.168.77.0/24' VM_PLUS="-m ${RAM:-14336} -smp ${COEURS:-12}
  -drive if=none,id=s,format=raw,readonly=on,file=$d/script -device virtio-blk-pci,drive=s,serial=SCRIPT
  -drive if=none,id=p,format=raw,readonly=on,file=$d/public -device virtio-blk-pci,drive=p,serial=PUBLIC
  -drive if=none,id=o,format=raw,readonly=on,file=$d/ponts -device virtio-blk-pci,drive=o,serial=PONTS
  -smbios type=11,$(cred systemd.extra-unit.essai.service '[Service]
ExecStart=/bin/sh -c "bash /dev/disk/by-id/virtio-SCRIPT > /dev/ttyS0 2>&1; systemctl poweroff"
'),$(cred systemd.unit-dropin.graphical.target '[Unit]
Wants=essai.service
')" bash tests/vm.sh start "$v"

j=$d/serial.log cable=0 np=0; echo '0 hors-ligne' > "$d/phases"
for ((t = SECONDS; SECONDS - t < ${DUREE:-1500}; )); do
  sleep .2; pgrep -f "file=$d/disk.qcow2" > /dev/null || break
  mapfile -t ph < <(tr -d '\r' < "$j" 2> /dev/null | sed -n 's/^GHOST-PHASE //p')
  for ((; np < ${#ph[@]}; np++)); do echo "$(date +%s.%N) ${ph[np]}" >> "$d/phases"; done
  if ((!cable)) && grep -qa GHOST-CABLE "$j"; then cable=1; bash tests/vm.sh net "$v" off; sleep 12; bash tests/vm.sh net "$v" on; fi
done
duree=$((SECONDS - t)); bash tests/vm.sh stop "$v"

if [[ -n ${TEMOIN:-} ]]; then
  grep -a '^INFO' "$j"; capture "$d"/net-*.pcap "$d/phases" && { echo "ÉCHEC : fuite non vue"; exit 1; }; grep -q ' 1\.1\.1\.1\.80: ' "$T/$v.emis" && echo "RÉUSSI : fuite vue"; exit
fi
ko=0; tr -d '\r' < "$j" | grep -a '^T|' > "$T/$v.essais"
while IFS='|' read -r _ nom attendu code detail; do
  case $attendu in refus) [[ $code =~ ^[0-9]+$ && $code != 0 && $code != 12[67] ]] ;; *) [[ $code == "$attendu" ]] ;; esac && continue
  ko=$((ko + 1)); echo "NON CONFORME $nom (attendu $attendu, obtenu $code) $detail"
done < "$T/$v.essais"
grep -qa '^GHOST-FIN' "$j" || { echo "le script n'est pas allé au bout"; ko=$((ko + 1)); }
capture "$d"/net-*.pcap "$d/phases" || ko=$((ko + 1))
! grep -qa -e hote-tres-secret -e gulos "$d"/net-*.pcap || { echo "FUITE le nom de l'hôte sort sur le réseau"; ko=$((ko + 1)); }
if [[ -z ${SUITE:-} ]]; then
# Le disque éteint : la marque du poste gardé doit s'y trouver (la recherche fonctionne), celle du poste jetable non.
grep -qa TRACE-bob-7f3a91 "$d/disk.qcow2" || { echo "recherche de traces inopérante"; ko=$((ko + 1)); }
! grep -qa TRACE-alice-7f3a91 "$d/disk.qcow2" || { echo "TRACE du poste jetable sur le disque"; ko=$((ko + 1)); }
fi
echo "$(wc -l < "$T/$v.essais") essais en $duree s"; ((ko == 0)) && echo RÉUSSI || { echo "ÉCHEC : $ko"; exit 1; }
