#!/usr/bin/env bash
# Clé Master : chaque entrée du menu passe tests/boot.sh, inchangé. La touche de l'entrée est envoyée au menu GRUB par le
# moniteur de chaque VM que lance boot.sh, puis le système démarré doit porter le nom de l'entrée (ligne os=).
# Usage (root) : tests/master-boot.sh <iso> [entrée...] ; MODES="bios uefi uefi-sb" par défaut (trois VM de 4 Go).
set -uo pipefail
cd "$(dirname "$0")/.." || exit
iso=$(readlink -f "${1:?usage : tests/master-boot.sh <iso> [entrée...]}"); shift
[[ $# -gt 0 ]] || set -- kit den frenzy hunter ghost
declare -A touche=([kit]=k [den]=d [frenzy]=f [hunter]=h [ghost]=g) nom=([kit]=Kit [den]=Den [frenzy]=Frenzy [hunter]=Hunter [ghost]=Ghost)
modes=(${MODES:-bios uefi uefi-sb})
rc=0 bilan=()
for e in "$@"; do
  [[ -n ${touche[$e]:-} ]] || { echo "entrée inconnue : $e"; exit 64; }
  avant=$(ls -d /tmp/gulos-boot.* 2> /dev/null | sort)
  bash tests/boot.sh "$iso" "${modes[@]}" > "/tmp/master-boot-$e.txt" 2>&1 &
  pid=$!
  # Une touche par VM, dès que son menu GRUB est dessiné (tests/master-touche.sh).
  vus=()
  for ((i = 0; i < 60 && ${#vus[@]} < ${#modes[@]}; i++)); do
    for s in $(comm -13 <(echo "$avant") <(ls -d /tmp/gulos-boot.* 2> /dev/null | sort) | sed 's|$|/*/mon|'); do
      [[ -S $s && " ${vus[*]} " != *" $s "* ]] || continue
      vus+=("$s"); bash tests/master-touche.sh "$s" "${touche[$e]}" &
    done
    sleep .5
  done
  wait "$pid"; r=$?
  n=$(grep -c "^  os=GulOS ${nom[$e]}" "/tmp/master-boot-$e.txt")
  m=$(grep -c '^== ' "/tmp/master-boot-$e.txt")
  echo "##### $e"; cat "/tmp/master-boot-$e.txt"
  if ((r == 0 && n == m)); then bilan+=("$e : vert ($m modes)"); else bilan+=("$e : ROUGE (boot.sh $r, édition reconnue $n/$m)"); rc=1; fi
done
printf '%s\n' "" "Bilan :" "${bilan[@]}"
exit $rc
