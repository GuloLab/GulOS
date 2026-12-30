#!/usr/bin/env bash
# Essai du paquet des mises à jour et du dépôt signé, sans root ni réseau : ./tests/depot.sh (quelques secondes).
# Le même dépôt, lu par le vrai APT dans une racine à part, avec des clés jetables.
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
t=$(mktemp -d); export GNUPGHOME=$t/gpg; mkdir -m 700 "$GNUPGHOME"
trap 'gpgconf --kill all; rm -rf "$t"' EXIT
ko=0
verdict() { if [[ $2 == "$3" ]]; then echo "OK    $1"; else echo "ECHEC $1 (attendu $3, obtenu $2)"; ko=1; fi; }
cle() { gpg --batch --quiet --passphrase '' --quick-generate-key "$1" ed25519 sign 1y 2> /dev/null; }
cle bonne@example.org; cle autre@example.org; gpg --armor --export bonne@example.org > "$t/cle.asc"

# --- Le paquet : ce qu'il pose, ce qu'il laisse
S=$t/systeme; mkdir -p "$S"/var/lib/dpkg/{info,updates}; touch "$S"/var/lib/dpkg/{status,available}
paquet() { # révision ; compose « kit » depuis $t/arbre, avec sa propre révision
  mkdir -p "$t/src/tools" "$t/src/packages"; cp "$root/VERSION" "$t/src/"; cp "$root/tools/paquet-gulos" "$t/src/tools/"
  cp -r "$root/packages/gulos" "$t/src/packages/"; echo "$1" > "$t/src/packages/gulos/revision"
  GULOS_CLE=$t/cle.asc GULOS_DEPOT=file:$t/depot bash "$t/src/tools/paquet-gulos" "$t/arbre" kit "$t"
}
pose() { DPKG_COLORS=never dpkg --root="$S" --force-not-root --force-script-chrootless --log=/dev/null -i "$1" > "$t/sortie" 2>&1 || { cat "$t/sortie"; exit 1; }; }
version=$(tr -d '[:space:]' < "$root/VERSION")
mkdir -p "$t"/arbre/{usr/{bin,local/bin,lib/live/config},etc/calamares,boot}; cd "$t/arbre"
echo gulo1 > usr/bin/gulo; chmod 755 usr/bin/gulo; echo local1 > usr/local/bin/konsole; echo x > usr/lib/live/config/0031; echo x > etc/calamares/settings.conf; echo x > boot/x
for f in suivi change retire abandonne; do echo "$f 1" > etc/$f.conf; done; ln -s /dev/null etc/masque.service
paquet 1; deb=$t/gulos-kit_$version-1_all.deb
verdict "ce qui sert au live ou à l'installateur n'y est pas" "$(dpkg-deb -c "$deb" | grep -cE 'calamares|live|\./boot' || true)" 0
verdict "rien hors de /usr" "$(dpkg-deb -c "$deb" | awk '{ print $6 }' | grep -vcE '^\./(usr/.*)?$' || true)" 0

mkdir -p "$S/etc"; echo "ancien" > "$S/etc/suivi.conf" # un GulOS installé avant ce paquet
pose "$deb"
verdict "réglage posé, l'ancien gardé à côté" "$(cat "$S/etc/suivi.conf" "$S/var/lib/gulos/reglages-avant/etc/suivi.conf" | xargs)" "suivi 1 ancien"
verdict "lien posé" "$(readlink "$S/etc/masque.service")" /dev/null
verdict "source et clé du dépôt" "$([[ -s $S/etc/apt/sources.list.d/gulos.sources && -s $S/usr/share/keyrings/gulos.gpg ]] && echo oui)" oui
echo "à moi" > "$S/etc/change.conf"; rm "$S/etc/retire.conf"
echo gulo2 > usr/bin/gulo; echo local2 > usr/local/bin/konsole; rm etc/abandonne.conf; echo "neuf 2" > etc/neuf.conf
for f in suivi change retire; do echo "$f 2" > etc/$f.conf; done
paquet 2; deb2=$t/gulos-kit_$version-2_all.deb; pose "$deb2"
verdict "commande et réglages suivent la nouvelle version" "$(cat "$S"/usr/bin/gulo "$S"/usr/local/bin/konsole "$S"/etc/{suivi,neuf}.conf | xargs)" "gulo2 local2 suivi 2 neuf 2"
verdict "réglage changé par l'utilisateur : gardé, et dit" "$(cat "$S/etc/change.conf") $(grep -c 'change.conf a été changé' "$t/sortie")" "à moi 1"
verdict "réglage retiré par l'utilisateur : pas remis" "$([[ -e $S/etc/retire.conf ]] && echo remis || echo absent)" absent
verdict "réglage que GulOS ne livre plus : retiré" "$([[ -e $S/etc/abandonne.conf ]] && echo reste || echo absent)" absent
verdict "aucun reste" "$(find "$S/etc" "$S/var/lib/gulos" "$S/usr" -name '*gulos-neuf*' -o -name 'reglages.*' | wc -l)" 0
# Dans l'image, les crochets de construction ont pu changer un réglage : rien n'est réécrit.
rm -rf "$S"; mkdir -p "$S"/var/lib/dpkg/{info,updates} "$S/etc"; touch "$S"/var/lib/dpkg/{status,available}; echo crochet > "$S/etc/suivi.conf"
GULOS_IMAGE=1 pose "$deb2"
verdict "construction de l'image : réglages laissés aux crochets" "$(cat "$S/etc/suivi.conf") $([[ -e $S/etc/neuf.conf ]] && echo posé || echo laissé)" "crochet laissé"

# --- Le dépôt
D=$t/depot; mkdir "$D"
petit() { # nom version : un paquet vide
  mkdir -p "$t/p/DEBIAN"; printf 'Package: %s\nVersion: %s\nArchitecture: all\nMaintainer: GuloLab <gulolab@gulolab.fr>\nDescription: essai\n' "$1" "$2" > "$t/p/DEBIAN/control"
  dpkg-deb --root-owner-group -b "$t/p" "$3/$1_$2_all.deb" > /dev/null
}
cp "$deb" "$D/"; petit outil '1:2.0~rc1+dfsg-0kali1' "$D"
"$root/tools/publier" depot "$D" bonne@example.org > /dev/null 2>&1
verdict "noms que GitHub ne change pas" "$(ls "$D" | grep -c '[^A-Za-z0-9._-]' || true) $(ls "$D" | grep outil)" "0 outil_1.2.0.rc1.dfsg-0kali1_all.deb"
A=$t/apt; mkdir -p "$A"/{etc/{sources.list.d,preferences.d,apt.conf.d,trusted.gpg.d},state/lists/partial,cache/archives/partial}; touch "$A/status"
sed "s|/usr/share/keyrings/gulos.gpg|$D/gulos.gpg|; s|^URIs: .*|URIs: file:$D|" "$D/gulos.sources" > "$A/etc/sources.list.d/gulos.sources"
cp "$root/packages/gulos/gulos.pref" "$A/etc/preferences.d/"
apt_() { local c=$1; shift; "$c" -o Dir::Etc="$A/etc" -o Dir::State="$A/state" -o Dir::State::status="$A/status" -o Dir::Cache="$A/cache" -o APT::Architecture=amd64 \
  -o APT::Architectures::=amd64 -o Dir::Log="$A" -o APT::Update::Error-Mode=any -o APT::Sandbox::User="$(id -un)" "$@"; }
lit() { rm -rf "$A/state/lists"; mkdir -p "$A/state/lists/partial"; if apt_ apt-get update > "$t/sortie" 2>&1; then echo accepté; else echo refusé; fi; }
verdict "dépôt lu par APT" "$(lit) $(grep -c '^W:' "$t/sortie" || true)" "accepté 0"
verdict "APT y trouve les paquets, sans priorité sur Debian" "$(apt_ apt-cache policy gulos-kit | awk '/Candidate|Candidat/ { print $NF } / 100 / { p = 100 } END { print p }' | xargs)" "$version-1 100"
verdict "téléchargement et contrôle" "$(cd "$t" && apt_ apt-get download outil > /dev/null 2>&1 && ls | grep -c '^outil')" 1
cp -r "$D" "$t/bon"
printf 'X' >> "$D"/outil_*.deb; rm -f "$t"/outil_*.deb "$A"/cache/archives/*.deb
verdict "paquet modifié dans le dépôt" "$(cd "$t" && apt_ apt-get download outil > /dev/null 2>&1 && echo accepté || echo refusé)" refusé
xz -dc "$D/Packages.xz" | sed 's/^Version: 1:2.0/Version: 1:3.0/' | xz > "$t/x"; cp "$t/x" "$D/Packages.xz"
verdict "index modifié" "$(lit)" refusé
rm -r "$D"; cp -r "$t/bon" "$D"; sed -i 's/^Suite: .*/Suite: autre/' "$D/InRelease"
verdict "InRelease modifié" "$(lit)" refusé
rm -r "$D"; cp -r "$t/bon" "$D"; cp "$D/gulos.gpg" "$t/g"; "$root/tools/publier" depot "$D" autre@example.org > /dev/null 2>&1; cp "$t/g" "$D/gulos.gpg"
verdict "dépôt signé par une autre clé" "$(lit)" refusé
# Dépôt disparu : ce qui passe par apt-lire continue, avec un avertissement ; un autre dépôt en panne reste une erreur.
rm -r "$D"; cp -r "$t/bon" "$t/autre"; cp -r "$t/bon" "$D"; sed -i "s|$D/gulos.gpg|$t/g|" "$A/etc/sources.list.d/gulos.sources"
sed "s|file:$D|file:$t/autre|" "$A/etc/sources.list.d/gulos.sources" > "$A/etc/sources.list.d/autre.sources"
printf 'Dir::Etc "%s";\nDir::State "%s";\nDir::State::status "%s";\nDir::Cache "%s";\nDir::Log "%s";\nAPT::Architecture "amd64";\nAPT::Architectures { "amd64"; };\nAPT::Sandbox::User "%s";\n' \
  "$A/etc" "$A/state" "$A/status" "$A/cache" "$A" "$(id -un)" > "$A/conf"
apt_lire() { LANG=fr_FR.UTF-8 LC_ALL='' APT_CONFIG=$A/conf sh "$root/base/config/includes.chroot/usr/lib/gulos/apt-lire" -q > "$t/sortie" 2>&1 && echo "continue $(grep -c '^Dépôt de GulOS injoignable' "$t/sortie")" || echo arrêt; }
verdict "tout répond : aucun avertissement" "$(apt_lire)" "continue 0"
mv "$D" "$t/absent"
verdict "le même dépôt absent arrête bien APT" "$(APT_CONFIG=$A/conf apt-get update > /dev/null 2>&1 && echo continue || echo arrêt)" arrêt
verdict "dépôt de GulOS absent : averti, le reste continue" "$(apt_lire)" "continue 1"
verdict "un paquet qu'il annonçait n'est plus proposé, les autres oui" "$(APT_CONFIG=$A/conf apt-cache policy outil | grep -c "file:$D") $(APT_CONFIG=$A/conf apt-cache policy outil | grep -c "file:$t/autre")" "0 1"
mv "$t/autre" "$t/perdu"; verdict "un autre dépôt absent aussi : erreur" "$(apt_lire)" arrêt
mv "$t/absent" "$D"; verdict "un autre dépôt absent, GulOS présent : erreur" "$(apt_lire)" arrêt
rm "$A/etc/sources.list.d/autre.sources"
petit outil 9 "$D"
verdict "deux versions d'un paquet : pas de dépôt" "$("$root/tools/publier" depot "$D" bonne@example.org > /dev/null 2>&1 && echo accepté || echo refusé)" refusé
exit $ko
