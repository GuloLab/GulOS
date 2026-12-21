#!/usr/bin/env bash
# Démarre une ISO en live sous QEMU et vérifie le rapport de gulos-selftest.
# Usage : tests/boot.sh <iso> [bios|uefi|uefi-sb ...] ; sans mode, les trois en parallèle.
set -uo pipefail
iso=${1:?usage : tests/boot.sh <iso> [modes]}; shift
modes=("$@"); [[ ${#modes[@]} -gt 0 ]] || modes=(bios uefi uefi-sb)
out=$(mktemp -d /tmp/gulos-boot.XXXXXX)
# Sans KVM, QEMU émule le processeur : compter plusieurs minutes par démarrage.
if [[ -w /dev/kvm ]]; then accel=(-enable-kvm -cpu host); limit=300; else accel=(-accel tcg,thread=multi -cpu max); limit=1200; fi
limit=${GULOS_BOOT_TIMEOUT:-$limit}

run() {
  local mode=$1 dir=$out/$1 fw=() fail=0 pid
  mkdir "$dir"
  case $mode in
    bios) ;;
    uefi) cp /usr/share/OVMF/OVMF_VARS_4M.fd "$dir/vars"
      fw=(-drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.fd) ;;
    uefi-sb) cp /usr/share/OVMF/OVMF_VARS_4M.ms.fd "$dir/vars"
      fw=(-global driver=cfi.pflash01,property=secure,value=on
        -drive if=pflash,format=raw,readonly=on,file=/usr/share/OVMF/OVMF_CODE_4M.secboot.fd) ;;
    *) echo "mode inconnu : $mode"; return 1 ;;
  esac
  [[ $mode == bios ]] || fw+=(-drive "if=pflash,format=raw,file=$dir/vars")

  # L'ISO est présentée comme une clé USB, le cas réel ; snapshot=on interdit d'y écrire.
  qemu-system-x86_64 "${accel[@]}" -machine q35,smm=on -smp 4 -m 4096 "${fw[@]}" \
    -device qemu-xhci -drive "if=none,id=usb,format=raw,snapshot=on,file=$iso" \
    -device usb-storage,drive=usb,bootindex=1 -vga virtio -display none \
    -nic user,model=virtio-net-pci -serial "file:$dir/serial.log" \
    -monitor "unix:$dir/mon,server,nowait" \
    -smbios type=11,value=io.systemd.credential:gulos.selftest=1 2> "$dir/qemu.log" &
  pid=$!
  for ((i = 0; i < limit; i++)); do
    grep -q GULOS-END "$dir/serial.log" 2>/dev/null && break
    kill -0 "$pid" 2>/dev/null || break
    sleep 1
  done
  # Le bureau peut finir de se dessiner bien après le rapport. Une image unie (écran noir) ou
  # partielle se compresse en quelques Ko, notre fond d'écran en dépasse 60.
  for ((j = 0; j < 36; j++)); do
    echo "screendump $dir/ecran.png -f png" | socat - "unix-connect:$dir/mon" >/dev/null 2>&1; sleep 1
    [[ $(stat -c %s "$dir/ecran.png" 2>/dev/null || echo 0) -gt 60000 ]] && break
    sleep 4
  done
  kill "$pid" 2>/dev/null; wait "$pid" 2>/dev/null

  tr -d '\r' < "$dir/serial.log" | sed -n '/GULOS-BEGIN/,/GULOS-END/p' > "$dir/rapport"
  want() { grep -qE "$1" "$dir/rapport" && echo "  OK    $2" || { echo "  ECHEC $2"; fail=1; }; }
  echo "== $mode (${i}s)"
  want GULOS-END "démarrage complet"
  want '^live=oui' "mode live"
  want '^session=oui' "session ouverte"
  if [[ $(stat -c %s "$dir/ecran.png" 2>/dev/null || echo 0) -gt 60000 ]]; then echo "  OK    image à l'écran"; else echo "  ECHEC écran noir ou uni"; fail=1; fi
  want '^os=GulOS' "identité GulOS"
  want '^failed=$' "aucun service en échec"
  want '^nft=[2-9]' "pare-feu actif"  # 2 : entrée et transit fermés ; Ghost ferme aussi la sortie (3)
  if [[ $mode == bios ]]; then want '^firmware=bios' "BIOS"; else want '^firmware=uefi' "UEFI"; fi
  [[ $mode != uefi-sb ]] || want '^secureboot=SecureBoot enabled' "Secure Boot actif"
  grep -E '^(os|kernel|CONFIG_|ram_mo|failed|listen)' "$dir/rapport" | sed 's/^/  /'
  return $fail
}

pids=(); for m in "${modes[@]}"; do run "$m" > "$out/$m.txt" 2>&1 & pids+=($!); done
rc=0; for p in "${pids[@]}"; do wait "$p" || rc=1; done
for m in "${modes[@]}"; do cat "$out/$m.txt"; done
echo "Captures et journaux : $out"
exit $rc
