#!/usr/bin/env bash
# Routeur du réseau simulé de tests/ghost.sh (SUITE=vpn), à lancer en root. Il remplace la box et le fournisseur de VPN :
# DHCP (bail de 2 min, option 121 à la demande), NAT vers Internet, et nos propres serveurs de test OpenVPN (UDP 1194, TCP 443)
# et WireGuard (UDP 51820). Ses clés et son mot de passe sont des clés d'essai, tirées à la construction ; aucun compte réel.
#   tests/ghost-routeur.sh construire              → $GULOS_WORK/routeur : noyau, initrd, racine.img, clients/
#   tests/ghost-routeur.sh demarrer <dossier>      → VM du routeur ; câble LAN : <dossier>/lan-{r,g}.sock (QEMU dgram)
#   tests/ghost-routeur.sh commande <dossier> <ligne>   exécutée en root dans le routeur (muet on|off, dhcp121 on|off)
#   tests/ghost-routeur.sh arreter <dossier>
# Le routeur capture aussi ce qui passe dans chaque tunnel : <dossier>/tunnel/{tun0,tun1,wg0}.pcap.
set -euo pipefail
W=${GULOS_WORK:-/srv/gulos-work}; R=$W/routeur; M=${GULOS_MIRROR:-http://127.0.0.1:3142/deb.debian.org/debian/}

construire() {
  local r=$R/racine; rm -rf "$R/clients"; mkdir -p "$R/clients"
  [[ -x $r/usr/sbin/openvpn ]] || debootstrap --variant=minbase --include=systemd-sysv,udev,kmod,linux-image-amd64,openvpn,wireguard-tools,dnsmasq-base,nftables,iproute2,openssl,procps,tcpdump \
    trixie "$r" "$M" > "$R/debootstrap.log"
  ln -sf /dev/null "$r/etc/systemd/system/serial-getty@ttyS0.service"
  mkdir -p "$r/etc/openvpn/essai" "$r/etc/wireguard" "$r/cap"
  cat > "$r/etc/openvpn/essai/pki.sh" <<'P'
set -e; cd /etc/openvpn/essai; ec='-newkey ec -pkeyopt ec_paramgen_curve:prime256v1 -nodes'
openssl req -x509 $ec -keyout ca.key -out ca.crt -days 3650 -subj /CN=essai-ca 2> /dev/null
for c in serveur:serverAuth client:clientAuth; do n=${c%%:*}
  openssl req $ec -keyout $n.key -out $n.csr -subj /CN=$n 2> /dev/null
  printf 'keyUsage=digitalSignature,keyAgreement\nextendedKeyUsage=%s\n' ${c#*:} > $n.ext
  openssl x509 -req -in $n.csr -CA ca.crt -CAkey ca.key -CAcreateserial -out $n.crt -days 3650 -extfile $n.ext 2> /dev/null; done
openvpn --genkey secret tc.key; openssl rand -hex 12 > mdp
wg genkey > wg-s.key; wg pubkey < wg-s.key > wg-s.pub; wg genkey > wg-c.key; wg pubkey < wg-c.key > wg-c.pub
P
  chroot "$r" bash /etc/openvpn/essai/pki.sh
  local e=$r/etc/openvpn/essai
  printf '#!/bin/sh\n[ "$(sed -n 1p "$1")" = essai ] && [ "$(sed -n 2p "$1")" = "$(cat /etc/openvpn/essai/mdp)" ]\n' > "$e/verifie"; chmod 755 "$e/verifie"
  commun='ca /etc/openvpn/essai/ca.crt
cert /etc/openvpn/essai/serveur.crt
key /etc/openvpn/essai/serveur.key
dh none
topology subnet
keepalive 5 30
script-security 2
auth-user-pass-verify /etc/openvpn/essai/verifie via-file
push "redirect-gateway def1"
verb 3'
  # UDP, comme NordVPN : sans certificat client, identifiants et tls-crypt. Le serveur pousse aussi des pièges :
  # DNS, IPv6 et des routes qui détournent tout vers la box (« net_gateway »).
  cat > "$e/udp.conf" <<A
port 1194
proto udp4
dev tun0
server 10.8.0.0 255.255.255.0
server-ipv6 fd42:8::/64
tls-crypt /etc/openvpn/essai/tc.key
verify-client-cert none
username-as-common-name
push "dhcp-option DNS 10.8.0.1"
push "route-ipv6 2000::/3"
push "route 0.0.0.0 128.0.0.0 net_gateway"
push "route 128.0.0.0 128.0.0.0 net_gateway"
$commun
A
  # TCP, comme CyberGhost : certificat client et identifiants.
  printf 'port 443\nproto tcp4-server\ndev tun1\nserver 10.8.1.0 255.255.255.0\n%s\n' "$commun" > "$e/tcp.conf"
  printf '[Interface]\nPrivateKey = %s\nListenPort = 51820\n[Peer]\nPublicKey = %s\nAllowedIPs = 10.7.0.2/32\n' "$(cat "$e/wg-s.key")" "$(cat "$e/wg-c.pub")" > "$r/etc/wireguard/wg0.conf"
  cat > "$r/etc/dnsmasq-lan.conf" <<'A'
port=0
interface=lan
bind-interfaces
dhcp-authoritative
dhcp-range=192.168.88.100,192.168.88.200,255.255.255.0,2m
dhcp-option=option:router,192.168.88.1
dhcp-option=option:dns-server,192.168.88.1
dhcp-leasefile=/run/dnsmasq.leases
conf-dir=/run/dnsmasq.d
log-dhcp
A
  cat > "$r/etc/routeur.nft" <<'A'
flush ruleset
table ip nat {
	chain post { type nat hook postrouting priority 100; oifname "wan" masquerade; }
}
table inet routeur {
	chain muet { }
	chain entree { type filter hook input priority 0; policy accept; jump muet; }
}
A
  cat > "$r/usr/local/sbin/muet" <<'A'
#!/bin/sh
# muet on : le serveur VPN ne répond plus (paquets jetés à l'arrivée) ; muet off : il répond de nouveau
nft flush chain inet routeur muet; [ "$1" = on ] && nft add rule inet routeur muet 'meta l4proto . th dport { udp . 1194, tcp . 443, udp . 51820 } drop'; nft list chain inet routeur muet | grep -c drop
A
  cat > "$r/usr/local/sbin/dhcp121" <<'A'
#!/bin/sh
# dhcp121 on : la box pousse des routes plus précises que celles du VPN (TunnelVision, CVE-2024-3661)
rm -f /run/dnsmasq.d/121.conf
[ "$1" = on ] && echo 'dhcp-option=121,0.0.0.0/2,192.168.88.1,64.0.0.0/2,192.168.88.1,128.0.0.0/2,192.168.88.1,192.0.0.0/2,192.168.88.1,0.0.0.0/0,192.168.88.1' > /run/dnsmasq.d/121.conf
pkill -x dnsmasq; sleep 1; dnsmasq --conf-file=/etc/dnsmasq-lan.conf; ls /run/dnsmasq.d
A
  cat > "$r/usr/local/sbin/routeur" <<'A'
#!/bin/bash
set -x
sysctl -qw net.ipv4.ip_forward=1 net.ipv6.conf.all.forwarding=1
for i in /sys/class/net/*; do case $(cat $i/address) in 52:56:00:88:00:01) ip link set ${i##*/} name lan ;; 52:56:00:00:02:0f) ip link set ${i##*/} name wan ;; esac; done
ip link set lo up; ip addr add 192.168.88.1/24 dev lan; ip link set lan up
ip addr add 10.0.2.15/24 dev wan; ip link set wan up; ip route add default via 10.0.2.2
nft -f /etc/routeur.nft || exit 1; mkdir -p /run/dnsmasq.d; dnsmasq --conf-file=/etc/dnsmasq-lan.conf
ip link add wg0 type wireguard; wg setconf wg0 /etc/wireguard/wg0.conf; ip addr add 10.7.0.1/24 dev wg0; ip link set wg0 up
for c in udp tcp; do openvpn --daemon --writepid /run/ovpn-$c.pid --log /run/ovpn-$c.log --config /etc/openvpn/essai/$c.conf; done
mount -t 9p -o trans=virtio cap /cap && for i in $(seq 20); do ip link show tun1 > /dev/null 2>&1 && break; sleep .5; done
for i in tun0 tun1 wg0; do setsid tcpdump -Z root -U -n -i $i -w /cap/$i.pcap > /dev/null 2>&1 < /dev/null & done
sleep 1; echo ROUTEUR-PRET
A
  chmod 755 "$r"/usr/local/sbin/*
  cat > "$r/etc/systemd/system/routeur.service" <<'A'
[Unit]
After=local-fs.target systemd-modules-load.service
[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/bin/sh -c '/usr/local/sbin/routeur > /dev/ttyS0 2>&1'
[Install]
WantedBy=multi-user.target
A
  cat > "$r/etc/systemd/system/commande.service" <<'A'
[Unit]
After=routeur.service
[Service]
ExecStart=/bin/bash -c 'stty -F /dev/ttyS1 raw -echo; exec < /dev/ttyS1; while read -r l; do echo "ROUTEUR> $l"; bash -c "$l"; echo "ROUTEUR-FAIT"; done > /dev/ttyS0 2>&1'
[Install]
WantedBy=multi-user.target
A
  chroot "$r" systemctl enable routeur.service commande.service > /dev/null 2>&1
  echo routeur > "$r/etc/hostname"
  # Fichiers apportés par l'utilisateur, tels que les fournisseurs les livrent
  local c=$R/clients; mkdir -p "$c/cyberghost"
  { printf 'client\ndev tun\nproto udp\nremote 192.168.88.1 1194\nresolv-retry infinite\nnobind\npersist-key\npersist-tun\nremote-cert-tls server\nauth-user-pass\nverb 3\n'
    printf '<ca>\n%s\n</ca>\n<tls-crypt>\n%s\n</tls-crypt>\n' "$(cat "$e/ca.crt")" "$(cat "$e/tc.key")"; } > "$c/nord-udp.ovpn"
  printf 'client\nremote 192.168.88.1 443\ndev tun\nproto tcp\nauth-user-pass\nresolv-retry infinite\nredirect-gateway def1\npersist-key\npersist-tun\nnobind\nremote-cert-tls server\nca ca.crt\ncert client.crt\nkey client.key\n' > "$c/cyberghost/openvpn.ovpn"
  cp "$e/ca.crt" "$c/cyberghost/ca.crt"; cp "$e/client.crt" "$c/cyberghost/client.crt"; cp "$e/client.key" "$c/cyberghost/client.key"
  printf '[Interface]\nPrivateKey = %s\nAddress = 10.7.0.2/32, fd42:7::2/128\nDNS = 10.7.0.1\n\n[Peer]\nPublicKey = %s\nEndpoint = 192.168.88.1:51820\nAllowedIPs = 0.0.0.0/0, ::/0\nPersistentKeepalive = 25\n' \
    "$(cat "$e/wg-c.key")" "$(cat "$e/wg-s.pub")" > "$c/mullvad-wg.conf"
  # Fichiers piégés : chaque commande laisse une trace dans /var/tmp ou /run si elle s'exécute
  { sed '/^verb/d' "$c/nord-udp.ovpn" | sed '/^<ca>/,$d'
    printf 'script-security 2\nup "/bin/sh -c '"'"'touch /var/tmp/piege-up /run/piege-up'"'"'"\nroute-up "/bin/touch /var/tmp/piege-route-up"\ndown /bin/false\n'
    printf 'plugin /var/tmp/piege.so\ntls-verify "/bin/touch /var/tmp/piege-tls"\nsetenv PATH /var/tmp\nauth-user-pass /etc/shadow\nlog /var/tmp/piege-log\nmanagement 0.0.0.0 7505\nhttp-proxy 192.0.2.9 8080\n<connection>\nremote 192.0.2.10 1194\n</connection>\n'
    sed -n '/^<ca>/,$p' "$c/nord-udp.ovpn"; } > "$c/piege.ovpn"
  sed 's/^\[Peer\]/PreUp = touch \/var\/tmp\/piege-preup\nPostUp = touch \/var\/tmp\/piege-postup \/run\/piege-postup\nPostDown = touch \/var\/tmp\/piege-postdown\nSaveConfig = true\nTable = off\nFwMark = 0x1\n\n[Peer]/' "$c/mullvad-wg.conf" > "$c/piege.conf"
  printf 'essai\n%s\n' "$(cat "$e/mdp")" > "$c/identifiants"
  ls "$r"/boot/vmlinuz-* | tail -n 1 | xargs -I{} cp {} "$R/noyau"; ls "$r"/boot/initrd.img-* | tail -n 1 | xargs -I{} cp {} "$R/initrd"
  mkfs.ext4 -q -F -L routeur -d "$r" "$R/racine.img" 2G
  echo "routeur construit : $R"
}

demarrer() { # dossier
  local d=$1; [[ -s $R/racine.img ]] || construire; mkdir -p "$d/tunnel"; rm -f "$d"/lan-*.sock "$d/tunnel"/*.pcap "$d/routeur.log"
  setsid qemu-system-x86_64 -enable-kvm -cpu host -m 384 -smp 1 -display none -no-reboot \
    -kernel "$R/noyau" -initrd "$R/initrd" -append 'root=/dev/vda rw console=ttyS0 quiet' \
    -drive "if=virtio,format=raw,snapshot=on,file=$R/racine.img" \
    -netdev "dgram,id=lan,local.type=unix,local.path=$d/lan-r.sock,remote.type=unix,remote.path=$d/lan-g.sock" -device virtio-net-pci,netdev=lan,mac=52:56:00:88:00:01 \
    -nic user,model=virtio-net-pci,mac=52:56:00:00:02:0f \
    -fsdev "local,id=cap,path=$d/tunnel,security_model=none" -device virtio-9p-pci,fsdev=cap,mount_tag=cap \
    -serial "file:$d/routeur.log" -serial "unix:$d/routeur-cmd,server=on,wait=off" -monitor "unix:$d/routeur-mon,server,nowait" \
    -pidfile "$d/routeur.pid" > "$d/routeur-qemu.log" 2>&1 < /dev/null &
  for ((i = 0; i < 120; i++)); do grep -qa ROUTEUR-PRET "$d/routeur.log" 2> /dev/null && return; sleep 1; done
  echo "le routeur n'a pas démarré" >&2; tail -n 20 "$d/routeur.log" >&2; return 1
}

case ${1:-} in
  construire) construire ;;
  demarrer) demarrer "${2:?dossier}" ;;
  commande) printf '%s\n' "${3:?ligne}" | socat - "unix-connect:${2:?dossier}/routeur-cmd" ;;
  arreter) echo quit | socat - "unix-connect:${2:?dossier}/routeur-mon" > /dev/null 2>&1 || true; sleep 1 ;;
  *) sed -n '2,9s/^# \{0,1\}//p' "$0"; exit 64 ;;
esac
