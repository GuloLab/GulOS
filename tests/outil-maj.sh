#!/usr/bin/env bash
# Mise à jour des outils pris chez leur éditeur (outil-editeur maj) : réussie, en échec, gelée ; données liées à un outil. Demande root et le réseau (10 Mo).
#   tests/outil-maj.sh
# Tout se passe dans un espace de montage à part : /opt, /usr/local et /var/lib de la machine ne changent pas.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1
[[ -n ${DANS:-} ]] || exec env DANS=1 unshare -m "$0"
for d in /opt /usr/local /var/lib; do mount -t tmpfs tmpfs $d; done
mkdir -p /usr/local/bin; t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; rates=0
outil=desktops/commun/config/includes.chroot/usr/lib/gulos/outil-editeur o=/opt/gulos/outils/avml
export GULOS_CATALOGUE=$t/catalogue.yaml
dit() { if eval "$2"; then echo "OK    $1"; else echo "ECHEC $1"; rates=1; fi; }
maj() { python3 $outil maj > "$t/sortie" 2>&1; }

cp packages/catalogue.yaml "$t/"; v=$(python3 -c 'import sys,yaml
print(next(a["version"] for p in yaml.safe_load(open(sys.argv[1], encoding="utf-8"))["packs"] for a in p["applications"] if a["id"] == "avml"))' "$GULOS_CATALOGUE")
python3 $outil installer avml > /dev/null 2>&1
dit "installé : $v" '[[ $(cat $o/version) == "$v" && -x /usr/local/bin/avml ]]'
maj; dit "à jour : rien à faire" '[[ ! -s $t/sortie ]]'

echo 0.1 > $o/version; echo ancien > $o/temoin
mkdir -p /var/lib/gulos/arsenal/gels/affaire; maj
dit "arsenal gelé : rien ne bouge" '[[ $(cat $o/version) == 0.1 && -e $o/temoin ]] && grep -q "gelées.*avml" "$t/sortie"'
rm -r /var/lib/gulos/arsenal/gels

somme=$(python3 -c 'import sys,yaml
print(next(a["sha256"] for p in yaml.safe_load(open(sys.argv[1], encoding="utf-8"))["packs"] for a in p["applications"] if a["id"] == "avml"))' "$GULOS_CATALOGUE")
sed -i "s/$somme/${somme//[0-9]/0}/" "$GULOS_CATALOGUE"; maj
dit "somme fausse : l'ancien reste, commande comprise" '[[ $(cat $o/version) == 0.1 && -e $o/temoin && -x /usr/local/bin/avml ]] && ! ls -d /opt/gulos/outils/.*.avant 2>/dev/null'
cp packages/catalogue.yaml "$t/"; maj
dit "mise à jour : $v, sans reste de l'ancien" '[[ $(cat $o/version) == "$v" && ! -e $o/temoin && -x /usr/local/bin/avml ]] && ! ls -d /opt/gulos/outils/.*.avant 2>/dev/null'

# Données d'un autre outil (« pour », « dans ») : vues par lui tant qu'elles sont installées, jamais un lien mort
h=/opt/gulos/outils/hote/lib/python3.13/site-packages/hote/donnees; mkdir -p $h
python3 - "$GULOS_CATALOGUE" <<'P'
import sys, yaml
c = yaml.safe_load(open(sys.argv[1], encoding="utf-8")); l = next(p["applications"] for p in c["packs"] if any(a["id"] == "avml" for a in p["applications"]))
a = {k: v for k, v in next(a for a in l if a["id"] == "avml").items() if k != "commandes"}
l.append(a | {"id": "donnees-essai", "pour": "hote", "dans": "hote/donnees"}); yaml.safe_dump(c, open(sys.argv[1], "w", encoding="utf-8"), allow_unicode=True)
P
python3 $outil installer donnees-essai > /dev/null 2>&1
dit "données installées : vues par l'outil" '[[ $(find -L $h -type f | wc -l) == 1 ]]'
sed -i "s/$somme/${somme//[0-9]/0}/" "$GULOS_CATALOGUE"; python3 $outil installer donnees-essai > /dev/null 2>&1
dit "réinstallation ratée : aucun lien mort" '[[ -z $(ls -A $h) ]]'
exit $rates
