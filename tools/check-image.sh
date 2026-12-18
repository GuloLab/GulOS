#!/usr/bin/env bash
# Contrôle le contenu d'une image : aucun paquet interdit, aucun paquet Ubuntu hors liste blanche.
# Usage : tools/check-image.sh <racine du système> [debian|ubuntu]
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
sys=${1:?usage : tools/check-image.sh <racine> [noyau]}
kernel=${2:-debian}
fail=0

patterns() { [[ ! -f $1 ]] || grep -vE '^(#|$)' "$1"; }
installed() { dpkg-query --admindir="$sys/var/lib/dpkg" -W -f "$1"; }

bad=$(installed '${Package}\n' | grep -xE -f <(patterns "$root/packages/interdits.txt") || true)
if [[ -n $bad ]]; then echo "ECHEC paquets interdits : ${bad//$'\n'/ }"; fail=1; else echo "OK    aucun paquet interdit"; fi

# Une adresse @ubuntu.com ne suffit pas : des paquets Debian ont un mainteneur qui travaille chez Ubuntu.
ubuntu=$(installed '${Package}|${Version}|${Maintainer}\n' |
  grep -E '^[^|]*\|[^|]*ubuntu|\|Ubuntu |@lists\.ubuntu\.com' | cut -d'|' -f1 || true)
allowed=$root/kernels/$kernel/autorises.txt
[[ ! -f $allowed ]] || ubuntu=$(grep -vxE -f <(patterns "$allowed") <<< "$ubuntu" || true)
if [[ -n $ubuntu ]]; then echo "ECHEC paquets Ubuntu non autorisés : ${ubuntu//$'\n'/ }"; fail=1; else echo "OK    aucun paquet Ubuntu hors liste blanche"; fi
exit $fail
