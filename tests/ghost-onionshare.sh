#!/usr/bin/env bash
# OnionShare dans Ghost (ADR 0011), à lancer en root (KVM, 6 Go de RAM libres, Internet) : tests/ghost-onionshare.sh
# Deux VM Whonix en ligne de commande, définies par le vrai gulo-ghost et reliées comme dans Ghost, sans l'hôte Ghost.
# Deux suites à la fois : une identité qui n'a rien choisi ; une autre qui dit oui, partage un fichier, puis dit non.
set -u
[[ ${1:-} ]] || { cd "$(dirname "$0")/.."; B=${GULOS_WORK:-/srv/gulos-work}/ghost-onionshare; rm -rf "$B"; mkdir -p "$B"
  "$BASH" tests/ghost-onionshare.sh jamais 47001 > "$B/jamais.txt" 2>&1 & "$BASH" tests/ghost-onionshare.sh choisi 47011 > "$B/choisi.txt" 2>&1; wait
  cat "$B"/*.txt; n=$(grep -c '^ok' "$B"/*.txt | awk -F: '{s+=$2}END{print s}'); grep -q '^NON CONFORME' "$B"/*.txt || [[ $n != 17 ]] && { echo "ÉCHEC, $n sur 17"; exit 1; }; echo "RÉUSSI, 17 sur 17"; exit; }
suite=$1 p=$2; cd "$(dirname "$0")/.."; W=${GULOS_WORK:-/srv/gulos-work}/whonix/CLI B=${GULOS_WORK:-/srv/gulos-work}/ghost-onionshare/$suite
mkdir -p "$B"/{g,d,images}; tr -d '\r' < editions/ghost/config/includes.chroot/usr/bin/gulo-ghost | sed '/^\[\[ \$EUID -eq 0 \]\]/,$d' > "$B/fonctions"; cd "$B" || exit
version=$(sed -n 's/^version=//p' fonctions)
for r in Gateway Workstation; do cp "$W/Whonix-$r.xml" images/; qemu-img create -q -f qcow2 -F qcow2 -b "$W/Whonix-$r-CLI-$version.Intel_AMD64.qcow2" $r.qcow2 || exit 1; done

T() { if [[ $3 == $2 ]]; then echo "ok   $suite : $1"; else echo "NON CONFORME $suite : $1, obtenu « ${3:0:200} »"; fi; }
def() ( . ./fonctions; set +eE; images=$B/images g=$B/g d=$B/d n=7; id() { echo 1000; }; definir "$1" essai /x.qcow2 x 0 )
b64() { printf "$1" | base64 -w0; }
porte="io.systemd.credential.binary:systemd.extra-unit.essai.service=$(b64 '[Unit]\nDefaultDependencies=no\nAfter=basic.target\n[Service]\nExecStart=/bin/bash -c "stty -F /dev/ttyS0 raw -echo; echo PRET > /dev/ttyS0; cat /dev/ttyS0 | bash > /dev/ttyS0 2>&1"\n')
io.systemd.credential.binary:systemd.unit-dropin.multi-user.target=$(b64 '[Unit]\nWants=essai.service\n')"
lancer() { # rôle réseau... : seuls les réglages transmis par gulo-ghost sont repris de sa définition
  local r=$1 a=() e; shift; def $r > d/$r.xml
  while read -r e; do a+=(-smbios "type=11,value=$e"); done < <(grep -o '<entry>[^<]*' d/$r.xml | sed 's/<entry>//'; echo "$porte")
  qemu-system-x86_64 -enable-kvm -cpu host -machine q35 -smp 2 -m $([[ $r == Gateway ]] && echo 1024 || echo 2048) -drive if=virtio,file=$r.qcow2 "$@" "${a[@]}" \
    -display none -chardev socket,id=s,path=$r.sock,server=on,wait=off,logfile=$r.log -serial chardev:s -pidfile $r.pid -daemonize
}
cable() { echo "-netdev dgram,id=i,local.type=inet,local.host=127.0.0.1,local.port=$1,remote.type=inet,remote.host=127.0.0.1,remote.port=$2 -device virtio-net-pci,netdev=i"; }
va() { # rôle commande [secondes]
  python3 - "$1.sock" "$2" "${3:-60}" <<'P'
import socket,sys,time
p,c,t=sys.argv[1],sys.argv[2],int(sys.argv[3]); k="FIN-%d"%time.time_ns(); b=b""; f=time.time()+t+15
s=socket.socket(socket.AF_UNIX); s.connect(p); s.settimeout(2)
s.sendall(('cat > /tmp/c <<"FINC"\n%s\nFINC\ntimeout %d bash /tmp/c < /dev/null 2>&1; echo; echo "FIN-"%s\n'%(c,t,k[4:])).encode())
while k.encode() not in b and time.time()<f:
    try: b+=s.recv(65536)
    except socket.timeout: pass
print(b.decode(errors="replace").replace("\r","").split(k)[0].strip())
P
}
arret() { local r i; for r in Workstation Gateway; do [[ -s $r.pid ]] || continue; i=$(cat $r.pid); va $r 'systemctl poweroff' 1 > /dev/null 2>&1
  timeout 30 tail --pid="$i" -f /dev/null; kill "$i" 2> /dev/null; rm -f $r.pid; done; }
trap arret EXIT
monter() { local r i; echo 'DisableNetwork 0' > d/torrc; rm -f ./*.log
  lancer Gateway -netdev user,id=e -device virtio-net-pci,netdev=e $(cable $p $((p + 1))); lancer Workstation $(cable $((p + 1)) $p)
  for r in Gateway Workstation; do for i in $(seq 120); do grep -qa PRET $r.log && break; sleep 1; done; done
  T "Tor connecté" '*100%*' "$(va Gateway 'for i in $(seq 120); do grep -qs "Bootstrapped 100" /run/tor/log && break; sleep 1; done; grep -s Bootstrapped /run/tor/log | tail -n 1' 125)"; }
commande() { va Workstation "printf 'AUTHENTICATE\r\n$1\r\n' | timeout 20 bash -c 'exec 3<>/dev/tcp/10.152.152.10/9051; cat >&3; head -n 2 <&3 | tail -n 1'"; }
ports() { va Workstation 'nft list chain inet filter input | grep -oE "dport [0-9-]+" || echo aucun'; }
ferme() { T "créer un service .onion : refusé" '510*' "$(commande 'ADD_ONION NEW:ED25519-V3 Port=80,17650')"; T "poste : aucun port ouvert" aucun "$(ports)"; }

if [[ $suite == jamais ]]; then T "OnionShare : rien n'est transmis au poste" 0 "$(def Workstation | sed -n 's/.*tmpfiles\.extra=\([^<]*\).*/\1/p' | base64 -d | grep -c onionshare)"; monter; ferme; exit; fi
echo oui > g/onionshare; monter
T "poste : les ports du profil, et eux seuls" 'dport 17600-17659' "$(ports)"
T "créer un service .onion : permis" '250-ServiceID=*' "$(commande 'ADD_ONION NEW:ED25519-V3 Port=80,17650')"
for c in 'ADD_ONION NEW:ED25519-V3 Port=80,22' 'GETINFO address' 'GETINFO circuit-status' 'GETCONF Bridge' 'SETCONF DisableNetwork=1'; do T "toujours refusé : $c" '510*' "$(commande "$c")"; done
T "onionshare-cli installé par Tor" '*onionshare-cli 2*' "$(va Workstation '(apt-get update; DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends onionshare-cli) > /tmp/apt 2>&1; dpkg-query -W -f "\${Package} \${Version}" onionshare-cli' 400)"
va Workstation 'install -d -m 700 -o user -g user /home/user; head -c 200000 /dev/urandom > /tmp/document; chmod 644 /tmp/document
  setsid runuser -l user -c "onionshare-cli --public --no-autostop-sharing /tmp/document" > /tmp/os.log 2>&1 &
  for i in $(seq 100); do grep -qE "http://[a-z2-7]{56}.onion" /tmp/os.log && break; sleep 1; done' 110 > /dev/null
T "fichier partagé, retéléchargé par Tor, identique" '*identique' "$(va Workstation 'u=$(grep -oE "http://[a-z2-7]{56}.onion" /tmp/os.log | head -n 1)
  for i in $(seq 8); do curl -s -m 60 --socks5-hostname 10.152.152.10:9050 "$u/download" -o /tmp/recu; cmp -s /tmp/document /tmp/recu && { echo identique; exit; }; sleep 5; done; tail -n 3 /tmp/os.log' 300)"
arret; echo non > g/onionshare; monter; ferme
