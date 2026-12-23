#!/usr/bin/env bash
# Télécharge une ISO de GulOS dans le dossier courant, réunit ses morceaux et vérifie sa somme (Linux, macOS).
#   bash telecharger.sh [kit|den|frenzy|hunter|ghost|master|burrow|master-cle]
set -eu
url=${GULOS_URL:-https://github.com/GuloLab/GulOS/releases/download/v0.1.0}
e=${1:-}
[ -n "$e" ] || { PS3="Édition à télécharger : "; select e in kit den frenzy hunter ghost master burrow master-cle; do [ -z "$e" ] || break; done; }
case $e in
  kit|den|frenzy|burrow) n=0 ;;
  hunter|ghost|master) n=2 ;;
  master-cle) n=4 ;;
  *) echo "Édition inconnue : $e"; exit 1 ;;
esac
f=gulos-$e-0.1.0-debian-amd64.iso
prendre() { # reprend un téléchargement coupé ; le nom définitif n'est donné qu'à un fichier complet
  [ -e "$1" ] || { echo "$1"; curl -fL --retry 5 --retry-delay 3 -C - -o "$1.part" "$url/$1" && mv "$1.part" "$1"; } ||
    { echo "Téléchargement interrompu. Relancez la même commande : il reprendra où il s'est arrêté."; exit 1; }; }
curl -fsSL --retry 5 -o SHA256SUMS "$url/SHA256SUMS" || { echo "Pas de réponse du site. Vérifiez la connexion."; exit 1; }
if [ "$n" = 0 ]; then prendre "$f"
elif [ ! -e "$f" ]; then
  for i in $(seq "$n"); do prendre "$f.00$i"; done
  echo "Réunion des morceaux..."; cat "$f".00[1-"$n"] > "$f.part"; mv "$f.part" "$f"
fi
echo "Vérification..."
s=$(if command -v sha256sum > /dev/null; then sha256sum "$f"; else shasum -a 256 "$f"; fi | cut -c1-64)
grep -qxF "$s  $f" SHA256SUMS || { echo "FICHIER ABÎMÉ : ne l'utilisez pas. Effacez $f*, puis relancez."; exit 1; }
[ "$n" = 0 ] || rm -f "$f".00[1-"$n"]
echo "Terminé, somme conforme : $f"
