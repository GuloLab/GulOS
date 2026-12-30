# Fonctions communes à garde.sh et accueil.sh (à charger, pas à lancer). Attend : base (qcow2), W (dossier de travail), port (canal),
# ici, racine. n : nom de la VM visée par vmx. FWD : redirections de ports de QEMU (par défaut Immich, 22283 sur l'hôte).
mkdir -p "$W/canal"
OK=0; ok() { if "$@"; then echo "OK    $d"; else echo "ECHEC $d"; OK=1; fi; }
vmx() { mkdir -p "$W/canal/$n"; VMX_DELAI=${VMX_DELAI:-1200} "$ici/vmx.sh" "$W/canal/$n" "$@"; }  # un canal par VM
mon() { echo "$2" | socat - "unix-connect:$W/vm-$1/mon" > /dev/null; sleep 1; }
attendre_agent() { for _ in $(seq 120); do VMX_DELAI=5 vmx true > /dev/null 2>&1 && return 0; done; return 1; }
contient() { grep -q -- "$1" <<< "$2"; }

couche() { # <nom> : couche neuve de la base, fichiers de l'édition, agent d'essai
  local v=$W/vm-$1 nbd i m=$W/m
  rm -rf "$v"; mkdir -p "$v" "$m"
  # Agent neuf : il repart de la commande 1. Ensuite, son compteur survit aux redémarrages, celui de l'hôte aussi.
  rm -rf "$W/canal/$1"
  qemu-img create -q -f qcow2 -b "$base" -F qcow2 "$v/disk.qcow2"; cp "${base%.qcow2}.vars" "$v/vars"
  modprobe nbd max_part=16
  exec 8> /run/lock/gulos-nbd; flock 8 # deux essais lancés ensemble prendraient le même
  for i in $(seq 15 -1 0); do [[ -e /sys/block/nbd$i/pid ]] || { nbd=/dev/nbd$i; break; }; done
  qemu-nbd -c "$nbd" "$v/disk.qcow2"; sleep 2; flock -u 8; partprobe "$nbd" 2> /dev/null || true; sleep 1
  mount -o subvol=@ "${nbd}p3" "$m"
  ( cd "$racine/editions/burrow/config/includes.chroot" && find . -type f ) | while read -r i; do
    install -D -m 644 "$racine/editions/burrow/config/includes.chroot/$i" "$m/$i"; done
  chmod 755 "$m"/usr/bin/gulo-burrow "$m"/usr/bin/gulo-service "$m"/usr/lib/gulos/burrow-etat "$m"/etc/grub.d/42_burrow "$m"/etc/smartmontools/run.d/50gulos
  cat > "$m/usr/local/sbin/garde-agent" << 'A'
#!/bin/sh
# Essai seulement : exécute en root les commandes déposées par l'hôte. Le compteur est dans /var/log (@log), qui ne
# revient pas en arrière avec le système : un redémarrage ou un retour arrière ne rejoue aucune commande.
H=http://10.0.2.2:@PORT@/@NOM@; e=/var/log/garde-agent.n; cd /root
n=$(cat $e 2> /dev/null || echo 1)
while :; do
  if curl -fs -o c.sh "$H/$n.sh"; then
    echo $((n + 1)) > $e; sync
    bash c.sh > out 2>&1; echo $? > rc
    curl -s -T out "$H/out.$n"; curl -s -T rc "$H/rc.$n"; n=$((n + 1))
  else sleep 2; fi
done
A
  sed -i "s/@PORT@/$port/; s/@NOM@/$1/" "$m/usr/local/sbin/garde-agent"; chmod 755 "$m/usr/local/sbin/garde-agent"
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
    -vga std -display none -nic "user,id=n0,model=virtio-net-pci${FWD-,hostfwd=tcp:127.0.0.1:22283-:2283}" \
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

edition_a_jour() { # fichiers de l'édition et outils communs qu'elle appelle, dans la VM (une couche reprise d'un passage précédent garde sinon les anciens)
  tar -C "$racine/editions/burrow/config/includes.chroot" -cf "$W/canal/edition.tar" --owner=0 --group=0 --mode=go-w . \
    -C "$racine/base/config/includes.chroot" usr/bin/gulo usr/lib/gulos/apt-lire
  vmx "curl -fs -o /root/e.tar http://10.0.2.2:$port/edition.tar"' && tar -C / --no-overwrite-dir -xf /root/e.tar && tar -tf /root/e.tar | grep -v /$ | (cd / && xargs chmod 644) && chmod 755 /usr/bin/gulo /usr/lib/gulos/apt-lire /usr/bin/gulo-burrow /usr/bin/gulo-service /usr/lib/gulos/burrow-etat /etc/grub.d/42_burrow /etc/smartmontools/run.d/50gulos && systemctl daemon-reload' > /dev/null
}

cp "$ici/canal.py" "$W/"; pkill -f "canal.py $W/canal" 2> /dev/null; fuser -k $port/tcp 2> /dev/null; sleep 1
setsid python3 "$W/canal.py" "$W/canal" $port > /dev/null 2>&1 < /dev/null & trap 'pkill -f "canal.py $W/canal"' EXIT
