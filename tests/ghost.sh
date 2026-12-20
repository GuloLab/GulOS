#!/usr/bin/env bash
# Test bloquant de GulOS Ghost, à lancer en root (KVM imbriqué, 16 Go de RAM libres, accès à Internet) :
#   tests/ghost.sh <disque.qcow2 d'un Ghost installé, images de Whonix importées>
#   tests/ghost.sh capture <fichier.pcap>     contrôle une capture seule : chaque paquet émis doit viser un relais Tor
#   TEMOIN=1 tests/ghost.sh <disque>          passerelle sabotée : réussit si la capture voit la fuite
# Hôte Ghost dans une VM, passerelles et postes de Whonix dans la sienne. La preuve vient de l'extérieur de l'hôte :
# capture réseau de l'allumage à l'arrêt, et recherche de traces dans son disque éteint.
set -uo pipefail
cd "$(dirname "$0")/.."
W=${GULOS_WORK:-/srv/gulos-work}; T=$W/ghost-test; v=${NOM:-ghost-test}; d=$W/vm-$v; mkdir -p "$T"
for c in tcpdump jq curl; do command -v $c > /dev/null || { echo "il manque $c" >&2; exit 1; }; done

capture() { # Ce que l'hôte émet (52:55 et 52:56 sont les adresses du réseau simulé de QEMU) : ARP, DHCP sans nom, et TCP vers des relais Tor publics. Tout le reste est une fuite.
  if [[ -z $(find "$T/relais" -mmin -180 2> /dev/null) ]]; then
    { # relais de la semaine, et relais de secours inscrits dans le programme Tor, parfois disparus depuis
      curl -fsS 'https://onionoo.torproject.org/details?fields=or_addresses' | jq -r '.relays[].or_addresses[]' | sed -E 's/:[0-9]+$//; s/[][]//g' || exit 1
      for b in 0.4.8 0.4.9; do curl -fsS "https://gitlab.torproject.org/tpo/core/tor/-/raw/release-$b/src/app/config/fallback_dirs.inc" |
        sed -nE 's/^"([0-9.]+) orport.*/\1/p' || exit 1; done
    } | sort -u > "$T/relais.$v" && mv "$T/relais.$v" "$T/relais" || { echo "liste des relais incomplète"; return 1; }
  fi
  tcpdump -nn -tt -r "$1" 'not (ether[6:2] = 0x5255 or ether[6:2] = 0x5256)' 2> /dev/null > "$T/$v.emis"
  awk -v R="$T/relais" 'BEGIN{while((getline l < R)>0) r[l]=1}
    $2=="ARP,"{a++; next} $2=="IP" && $3=="0.0.0.0.68" && $5 ~ /^255\.255\.255\.255\.67:/{h++; next}
    {split($5,x,"."); ip=x[1]"."x[2]"."x[3]"."x[4]; sub(/:$/,"",ip)}
    $2=="IP" && /Flags \[/ && (ip in r){t++; vu[ip]=1; next}
    {f++; c=$2" "$5" "$6" "$7; if(!(c in z) && n++<15) ex=ex"\n    "c; z[c]=1}
    END{for(i in vu) m++; printf "capture : %d paquets vers %d relais Tor, %d ARP, %d DHCP, %d fuites%s\n",t,m,a,h,f,ex; exit !(t>0 && f==0)}' "$T/$v.emis"
}
[[ ${1:-} != capture ]] || { capture "$2"; exit; }

src=$(readlink -f "${1:?qcow2 d\'un Ghost installé}"); bash tests/vm.sh stop "$v"; sleep 1; rm -rf "$d"; mkdir -p "$d"
cp /usr/share/OVMF/OVMF_VARS_4M.fd "$d/vars"; qemu-img create -q -f qcow2 -F qcow2 -b "$src" "$d/disk.qcow2"
{ echo "TEMOIN=${TEMOIN:-}"; tr -d '\r' < tests/ghost-invite.sh; } > "$d/script"; printf 'exit\n' >> "$d/script"; truncate -s 1M "$d/script"
public=$(curl -fsS https://check.torproject.org/api/ip | jq -r .IP); [[ -n $public ]] || exit 1
printf %s "$public" > "$d/public"; truncate -s 1M "$d/public"
cred() { echo "value=io.systemd.credential.binary:$1=$(printf %s "$2" | base64 -w0)"; }
VM_NET=',net=192.168.77.0/24' VM_PLUS="-m ${RAM:-14336} -smp ${COEURS:-12}
  -drive if=none,id=s,format=raw,readonly=on,file=$d/script -device virtio-blk-pci,drive=s,serial=SCRIPT
  -drive if=none,id=p,format=raw,readonly=on,file=$d/public -device virtio-blk-pci,drive=p,serial=PUBLIC
  -smbios type=11,$(cred systemd.extra-unit.essai.service '[Service]
ExecStart=/bin/sh -c "bash /dev/disk/by-id/virtio-SCRIPT > /dev/ttyS0 2>&1; systemctl poweroff"
'),$(cred systemd.unit-dropin.graphical.target '[Unit]
Wants=essai.service
')" bash tests/vm.sh start "$v"

j=$d/serial.log cable=0
for ((t = SECONDS; SECONDS - t < ${DUREE:-1200}; )); do
  sleep 1; pgrep -f "file=$d/disk.qcow2" > /dev/null || break
  if ((!cable)) && grep -qa GHOST-CABLE "$j"; then cable=1; bash tests/vm.sh net "$v" off; sleep 12; bash tests/vm.sh net "$v" on; fi
done
duree=$((SECONDS - t)); bash tests/vm.sh stop "$v"

if [[ -n ${TEMOIN:-} ]]; then
  grep -a '^INFO' "$j"; capture "$d"/net-*.pcap && { echo "ÉCHEC : fuite non vue"; exit 1; }; grep -q ' 1\.1\.1\.1\.80: ' "$T/$v.emis" && echo "RÉUSSI : fuite vue"; exit
fi
ko=0; tr -d '\r' < "$j" | grep -a '^T|' > "$T/$v.essais"
while IFS='|' read -r _ nom attendu code detail; do
  case $attendu in refus) [[ $code =~ ^[0-9]+$ && $code != 0 && $code != 12[67] ]] ;; *) [[ $code == "$attendu" ]] ;; esac && continue
  ko=$((ko + 1)); echo "NON CONFORME $nom (attendu $attendu, obtenu $code) $detail"
done < "$T/$v.essais"
grep -qa '^GHOST-FIN' "$j" || { echo "le script n'est pas allé au bout"; ko=$((ko + 1)); }
capture "$d"/net-*.pcap || ko=$((ko + 1))
! grep -qa -e hote-tres-secret -e gulos "$d"/net-*.pcap || { echo "FUITE le nom de l'hôte sort sur le réseau"; ko=$((ko + 1)); }
# Le disque éteint : la marque du poste gardé doit s'y trouver (la recherche fonctionne), celle du poste jetable non.
grep -qa TRACE-bob-7f3a91 "$d/disk.qcow2" || { echo "recherche de traces inopérante"; ko=$((ko + 1)); }
! grep -qa TRACE-alice-7f3a91 "$d/disk.qcow2" || { echo "TRACE du poste jetable sur le disque"; ko=$((ko + 1)); }
echo "$(wc -l < "$T/$v.essais") essais en $duree s"; ((ko == 0)) && echo RÉUSSI || { echo "ÉCHEC : $ko"; exit 1; }
