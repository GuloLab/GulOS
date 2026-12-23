#!/bin/bash
# Page d'accueil de Burrow dans Cockpit, sur un système déjà installé (base.qcow2 laissé par burrow.sh), à lancer en root sous
# flock /srv/gulos-work/lourd.lock. Usage : editions/burrow/tests/accueil.sh <base.qcow2> [page] [immich]
#   page     ouverture d'office, accès limité, premier démarrage, clavier, miroir, textes piégés, alertes, copie en retard, mise
#            à jour à contrôler, disque arraché, couleurs
#   immich   installation ratée puis réussie navigateur fermé, lien, sauvegarde et sa date
# Les deux parties tournent en même temps, chacune dans sa VM ; disques virtuels seulement. Captures dans le dossier du canal.
set -uo pipefail
base=$(realpath "${1:?base.qcow2}"); shift; parties=${*:-page immich}
ici=$(cd "$(dirname "$0")" && pwd); racine=$(cd "$ici/../../.." && pwd)
W=${GULOS_WORK:-/srv/gulos-work}/burrow-accueil-essai; port=8464 FWD=; . "$ici/commun.sh"
rm -f "$W"/*.qcow2

for p in $parties; do
  n=accueil-$p; couche $n; mkdir -p "$W/canal/$n"
  cp "$ici/accueil.py" "$ici/connexion.py" "$W/canal/$n/"; cp "$racine/base/config/hooks/normal/0520-theme.hook.chroot" "$W/canal/$n/0520"
  o=()
  [[ $p != page ]] || o=(-drive "$(disque d1)" -device virtio-blk-pci,drive=d1,serial=D1,bus=rp1 -drive "$(disque d2)" -device virtio-blk-pci,drive=d2,serial=D2,bus=rp2
    -drive "$(disque usb 8G)" -device usb-storage,drive=usb,serial=USB1
    -drive "$(disque smart 1G)" -device "ide-hd,drive=smart,bus=ide.2,serial=SMART1,model=<img src=x onerror=alert(1)>")
  demarrer $n "${o[@]}"
done
for p in $parties; do (
  n=accueil-$p; attendre_agent || { echo "ECHEC $p : VM muette"; exit 1; }
  vmx "for f in accueil.py connexion.py; do curl -fsO http://10.0.2.2:$port/$n/\$f; done; timeout 1100 python3 accueil.py $p http://10.0.2.2:$port/$n 2>&1"
) > "$W/$p.log" & done
for j in $(jobs -p | tail -n "$(wc -w <<< "$parties")"); do wait "$j" || OK=1; done
for p in $parties; do echo "== $p"; cat "$W/$p.log"; [[ -n ${GARDE_GARDER:-} ]] || arreter accueil-$p; done
echo "Captures : $W/canal/accueil-*/*.png"
exit $OK
