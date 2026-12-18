#!/usr/bin/env bash
# Vérifie que la machine peut construire et tester une ISO GulOS.
# GULOS_WORK : dossier de construction (défaut : /srv/gulos-work). Code 1 si un point bloque.
set -uo pipefail
work=${GULOS_WORK:-/srv/gulos-work}
fail=0
ok()   { echo "OK    $*"; }
warn() { echo "AVERT $*"; }
ko()   { echo "ECHEC $*"; fail=1; }

if [[ -r /etc/os-release ]] && ( . /etc/os-release; [[ ${ID:-} == debian && ${VERSION_ID:-} == 13 ]] ); then
  ok "Debian 13"
else
  ko "système : Debian 13 requis"
fi

for c in lb debootstrap mksquashfs xorriso qemu-system-x86_64 qemu-img swtpm rsvg-convert socat; do
  if command -v "$c" >/dev/null 2>&1 || [[ -x /usr/sbin/$c ]]; then ok "$c"; else ko "commande absente : $c"; fi
done
[[ -d /usr/share/OVMF ]] && ok "firmware OVMF" || ko "firmware OVMF absent (paquet ovmf)"

if [[ -r /dev/kvm && -w /dev/kvm ]]; then ok "KVM"; else warn "KVM inaccessible : tests QEMU très lents"; fi

# Le dossier peut ne pas exister encore : on teste le premier parent existant.
d=$work; while [[ ! -d $d ]]; do d=$(dirname "$d"); done
fs=$(stat -f -c %T "$d" 2>/dev/null || echo inconnu)
case $fs in
  ext2/ext3|btrfs|xfs) ok "système de fichiers $fs pour $work" ;;
  *) ko "$work est sur « $fs » : il faut ext4, btrfs ou xfs (pas /mnt/c ni /mnt/p)" ;;
esac
free=$(df -Pk "$d" | awk 'NR==2 {print int($4/1048576)}')
if (( free >= 100 )); then ok "$free Go libres"; else ko "$free Go libres, 100 requis"; fi

exit $fail
