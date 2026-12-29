#!/usr/bin/env bash
# VM de test pour l'installation (UEFI et Secure Boot, ou BIOS ; disque virtuel de 40 Go), à lancer en root.
#   tests/vm.sh install <nom> <iso> [luks] [hors] [bios]  efface la VM <nom>, démarre l'ISO, déroule l'installateur
#   tests/vm.sh fin <nom>                           attend l'étape « Terminer » de l'installateur
#   tests/vm.sh start <nom> [iso] [hors]            démarre sur le disque, ou sur l'ISO ; hors = câble débranché
#   tests/vm.sh login <nom>                         ouvre la session test et affiche le rapport de gulos-selftest
#   tests/vm.sh act <nom> <action...>               c:x,y clic, D:x,y double-clic, k:touche, t:texte, s:secondes
#   tests/vm.sh net <nom> on|off                    branche ou débranche le câble réseau
#   tests/vm.sh stop <nom>
# « bios » se choisit à l'installation et vaut ensuite pour toute la vie de la VM.
# « install » crée le compte test / testgulos ; avec luks, la phrase secrète est azqwm1 (touches propres à l'AZERTY).
# VM_PLUS : options QEMU en plus (sans espace dans les chemins).
# VM_NET : réglages du réseau simulé, par exemple « ,net=192.168.77.0/24 ».
# VM_BUREAU : kde ou xfce, pour les positions de l'installateur (d'office : le bureau de l'édition de l'ISO).
# Écran : <dossier de la VM>/s.png ; trafic : net-*.pcap. Positions calées sur un écran de 1280x800.
set -uo pipefail
cmd=${1:-} n=${2:-}
[[ $cmd =~ ^(install|fin|start|login|act|net|stop)$ && $n =~ ^[a-z0-9-]+$ ]] || { sed -n '2,15s/^# \{0,1\}//p' "$0"; exit 64; }
shift 2
d=${GULOS_WORK:-/srv/gulos-work}/vm-$n; mkdir -p "$d"

mon() { echo "$1" | socat - "unix-connect:$d/mon" > /dev/null 2>&1; sleep 0.15; }
shot() { mon "screendump $d/s.png -f png"; sleep 1; stat -c %s "$d/s.png" 2>/dev/null || echo 0; }

click() { # x y nombre ; coordonnées absolues via QMP, la souris relative dérive
  { echo '{"execute":"qmp_capabilities"}'; sleep .2
    echo '{"execute":"input-send-event","arguments":{"events":[{"type":"abs","data":{"axis":"x","value":'$(($1 * 32767 / 1280))'}},{"type":"abs","data":{"axis":"y","value":'$(($2 * 32767 / 800))'}}]}}'; sleep .5
    for ((b = 0; b < $3; b++)); do for v in true false; do
      echo '{"execute":"input-send-event","arguments":{"events":[{"type":"btn","data":{"down":'$v',"button":"left"}}]}}'; sleep .12
    done; done; sleep .3
  } | socat - "unix-connect:$d/qmp" | grep -i error
}

key() { # QEMU envoie des touches physiques (QWERTY) ; l'invité est en AZERTY
  local c=$1 maj=
  [[ $c != [[:upper:]] ]] || { maj=shift-; c=${c,,}; }
  case $c in
    a) c=q ;; q) c=a ;; z) c=w ;; w) c=z ;; m) c=semicolon ;; [0-9]) c=shift-$c ;;
    -) c=6 ;; .) c=shift-comma ;; /) c=shift-dot ;; :) c=dot ;; ' ') c=spc ;;
  esac
  mon "sendkey $maj$c"
}

act() {
  local a v i
  for a in "$@"; do
    v=${a#*:}
    case $a in
      k:*) mon "sendkey $v" ;;
      s:*) sleep "$v" ;;
      c:*) click "${v%,*}" "${v#*,}" 1 ;;
      D:*) click "${v%,*}" "${v#*,}" 2 ;;
      t:*) for ((i = 0; i < ${#v}; i++)); do key "${v:i:1}"; done ;;
    esac
  done
}

start() { # [iso] [hors] [bios]
  local iso='' cable=on a fw=() accel=(-accel tcg,thread=multi -cpu max) usb=()
  for a in "$@"; do case $a in hors) cable=off ;; bios) touch "$d/bios" ;; *) iso=$a ;; esac; done
  [[ ! -w /dev/kvm ]] || accel=(-enable-kvm -cpu host)
  [[ -z $iso ]] || usb=(-drive "if=none,id=usb,format=raw,snapshot=on,file=$iso" -device usb-storage,drive=usb,bootindex=1)
  [[ -f $d/disk.qcow2 ]] || qemu-img create -q -f qcow2 "$d/disk.qcow2" 40G
  if [[ ! -f $d/bios ]]; then
    [[ -f $d/vars ]] || cp /usr/share/OVMF/OVMF_VARS_4M.ms.fd "$d/vars"
    fw=(-global driver=cfi.pflash01,property=secure,value=on
      -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.secboot.fd
      -drive "if=pflash,format=raw,file=$d/vars")
  fi
  rm -f "$d/serial.log"
  setsid qemu-system-x86_64 "${accel[@]}" -machine q35,smm=on -smp 8 -m 6144 \
    "${fw[@]}" -device qemu-xhci -device usb-tablet "${usb[@]}" \
    -drive "if=none,id=hd,format=qcow2,file=$d/disk.qcow2" -device virtio-blk-pci,drive=hd,serial=GULOS-VM,bootindex=2 \
    -vga std -display none -nic "user,id=n0,model=virtio-net-pci${VM_NET:-}" \
    -object "filter-dump,id=f0,netdev=n0,file=$d/net-$(date +%H%M%S).pcap" \
    -serial "file:$d/serial.log" -monitor "unix:$d/mon,server,nowait" -qmp "unix:$d/qmp,server,nowait" \
    -smbios type=11,value=io.systemd.credential:gulos.selftest=1 ${VM_PLUS:-} > "$d/qemu.log" 2>&1 < /dev/null &
  sleep 3
  [[ $cable == on ]] || mon "set_link n0 off"
  # Hunter démarre d'office réseau coupé : ici, l'entrée ordinaire. MENU=r garde celle d'office.
  [[ ${iso##*/} != gulos-hunter-* ]] || bash "$(dirname "$0")/master-touche.sh" "$d/mon" "${MENU:-f}"
}

report() { # secondes
  local i
  for ((i = 0; i < $1; i += 3)); do grep -q GULOS-END "$d/serial.log" 2>/dev/null && break; sleep 3; done
  tr -d '\r' < "$d/serial.log" | sed -n '/GULOS-BEGIN/,/GULOS-END/p'
}

bureau() { # kde ou xfce : le bureau de l'édition de l'ISO (gulos-<édition>-…), ou VM_BUREAU
  local e=${1##*/}; e=${e#gulos-}; e=${e%%-*}
  [[ -z ${VM_BUREAU:-} ]] || { echo "$VM_BUREAU"; return; }
  [[ $(sed -n 's/^DESKTOP="\(.*\)"/\1/p' "$(dirname "$0")/../editions/$e/edition.conf" 2>/dev/null) == kde ]] && echo kde || echo xfce
}

page() { # iso fichier : l'installateur de l'ISO a-t-il ce réglage, donc cette page ? (lecture seule)
  local m s r=1; m=$(mktemp -d)
  if mount -o loop,ro "$1" "$m" 2>/dev/null; then
    # Toutes les squashfs : la clé Master range le système en couches (live/<couche>.squashfs).
    for s in "$m"/live/*.squashfs; do
      unsquashfs -l "$s" "etc/calamares/modules/$2" 2>/dev/null | grep -q "$2" && { r=0; break; }
    done
    umount "$m"
  fi
  rmdir "$m"; return $r
}

disque_calme() { # secondes : le disque système n'a rien lu ni écrit depuis au moins ce temps (QMP, idle_time_ns)
  { echo '{"execute":"qmp_capabilities"}'; sleep .2; echo '{"execute":"query-blockstats"}'; sleep .5; } |
    socat - "unix-connect:$d/qmp" | python3 -c '
import json, sys
for l in sys.stdin:
    r = json.loads(l).get("return")
    if isinstance(r, list):
        s = [b["stats"] for b in r if b.get("device") == "hd"]
        sys.exit(0 if s and s[0].get("idle_time_ns", 0) >= int(sys.argv[1]) * 10**9 else 1)
sys.exit(1)' "$1"
}

case $cmd in
  start) start "$@" ;;
  act) act "$@"; shot ;;
  net) mon "set_link n0 ${1:?on ou off}" ;;
  stop) mon quit ;;
  login) # attendre d'abord que l'écran de connexion soit affiché (act <nom> s:0, puis s.png)
    act c:371,389 s:1 t:testgulos s:1 k:ret; report 90; shot ;;
  install)
    iso=${1:?iso manquante}; shift; luks=0 opts=()
    for a in "$@"; do case $a in luks) luks=1 ;; hors|bios) opts+=("$a") ;; esac; done
    rm -f "$d/disk.qcow2" "$d/vars" "$d/bios"
    # Plasma : icône en haut à gauche (double-clic) ; boutons de l'installateur placés autrement.
    # En BIOS, le résumé a une ligne de moins (pas de partition EFI) : le bouton « Installer » remonte de 16 pixels.
    if [[ $(bureau "$iso") == kde ]]; then icone=D:57,42 installer=c:988,$([[ " $* " == *" bios "* ]] && echo 715 || echo 731) maintenant=c:638,436
    else icone=D:60,370 installer=c:1011,741 maintenant=c:806,429; fi
    start "$iso" "${opts[@]}"; report 700 | grep -E '^(os|failed)='; sleep 30
    # Hunter live : tous les disques sont protégés, l'installateur demande d'abord le numéro de série de celui à ouvrir.
    if [[ ${iso##*/} == gulos-hunter-* ]]; then act "$icone" s:15 t:GULOS-VM k:ret; else act "$icone"; fi
    act s:45 c:1011,691 s:6 c:1011,691 s:6 c:1011,691 s:8 c:338,181 s:4
    # En BIOS, le choix du disque de GRUB décale la page de 31 pixels.
    if ((luks)); then
      y=505; [[ ! -f $d/bios ]] || y=474
      act "c:338,$y" s:3 "c:573,$y" t:azqwm1 "c:792,$y" t:azqwm1 s:3
    fi
    act c:1011,691 s:8 c:430,161 t:test s:2 c:430,341 t:testgulos c:637,341 t:testgulos s:3
    act c:1011,691 s:8
    # Page « Applications » (packagechooser, un choix fait d'avance), dans les ISO qui l'ont.
    ! page "$iso" packagechooser-departs.conf || act c:1011,691 s:8
    # Page « Outils » de Hunter et de Master : tous les domaines cochés, rien à changer.
    ! page "$iso" netinstall-domaines.conf || act c:1011,691 s:8
    act "$installer" s:5 "$maintenant" s:20; shot ;;
  fin) # Une ISO récente écrit GULOS-INSTALLATION-FINIE sur le port série (shellprocess@fin) : seul signe sûr.
    # Plus ancienne : la ligne « Terminer » prend la couleur d'accent au point 145,465, et le disque ne travaille plus
    # depuis 30 s (sous Plasma, ce point s'allume avant la fin).
    for ((t = SECONDS; SECONDS - t < 1800; )); do
      sleep 5
      grep -aq GULOS-INSTALLATION-FINIE "$d/serial.log" 2>/dev/null && { echo "terminé"; exit 0; }
      mon "screendump $d/f.ppm"; sleep 1
      z=$(stat -c %s "$d/f.ppm" 2>/dev/null || echo 0); ((z > 3000000)) || continue
      read -r r g b < <(od -An -tu1 -j $((z - 1280 * 800 * 3 + (465 * 1280 + 145) * 3)) -N3 "$d/f.ppm")
      # Moins de 1 Go écrit : rien n'est installé, l'installateur attend encore un clic.
      ((r > 140 || g > 140 || b > 140)) && (($(stat -c %b "$d/disk.qcow2") > 2097152)) && disque_calme 30 && { echo "terminé (écran)"; exit 0; }
    done
    echo "délai dépassé" >&2; exit 1 ;;
esac
