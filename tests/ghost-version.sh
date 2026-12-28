#!/usr/bin/env bash
# gulo-ghost et les versions de Whonix, sur des images vides : ./tests/ghost-version.sh (une seconde, sans root ; demande qemu-img).
# La version suivie avance avec le paquet gulos-ghost ; les images posées servent jusqu'à « telecharger », jamais en arrière, et
# les anciennes ne partent que lorsque plus rien ne s'appuie dessus.
set -euo pipefail
export LANG=fr_FR.UTF-8 LC_ALL= # gulo-ghost parle la langue du système ; ses messages français sont lus ici
g=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/editions/ghost/config/includes.chroot/usr/bin/gulo-ghost
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; I=$t/images; mkdir -p "$I" "$t/garde/"{alice,bob} "$t/vif"
ko=0; verdict() { if [[ $2 == "$3" ]]; then echo "OK    $1"; else echo "ECHEC $1 (attendu $3, obtenu $2)"; ko=1; fi; }
suivie() { # version : les fonctions de gulo-ghost, comme si le paquet suivait cette version-là
  sed -e '/^\[\[ \$EUID -eq 0 \]\]/,$d' -e "s|^version=.*|version=$1|; s|^images=.*|images=$I|; s|^garde=.*|garde=$t/garde|; s|^vif=.*|vif=$t/vif|" "$g" > "$t/fonctions"; }
appel() { bash -c '. "$1"; shift; eval "$*"' x "$t/fonctions" "$@" 2>&1 || true; }
image() { local f; for f in Gateway Workstation; do qemu-img create -q -f qcow2 "$I/$f-$1.qcow2" 1M; done; }
couche() { qemu-img create -q -f qcow2 -F qcow2 -b "$1" "$2"; }

suivie 18.2.4.10
verdict "aucune image : la version suivie" "$(appel 'echo $version')" 18.2.4.10
image 18.2.4.9; couche "$I/Workstation-18.2.4.9.qcow2" "$I/gabarit-18.2.4.9-1.qcow2"
verdict "paquet en avance : les images posées servent encore" "$(appel 'echo $version; base')" "18.2.4.9
$I/gabarit-18.2.4.9-1.qcow2"
verdict "« telecharger » et « importer » visent la version suivie" "$(appel 'avancer; absentes; echo $version $source')" "18.2.4.10 https://download.whonix.org/libvirt/18.2.4.10"
couche "$I/Gateway-18.2.4.9.qcow2" "$t/garde/alice/passerelle.qcow2"
image 18.2.4.10; for n in 1 2; do couche "$I/Workstation-18.2.4.10.qcow2" "$I/gabarit-18.2.4.10-$n.qcow2"; done
verdict "images plus récentes posées : elles servent" "$(appel 'echo $version')" 18.2.4.10
verdict "jamais remplacées" "$(appel 'avancer; absentes' | grep -c 'sont déjà là')" 1
appel menage > /dev/null
verdict "ménage : l'ancienne passerelle sert à une identité, elle reste" "$(cd "$I" && ls -v | xargs)" \
  "Gateway-18.2.4.9.qcow2 Gateway-18.2.4.10.qcow2 Workstation-18.2.4.10.qcow2 gabarit-18.2.4.10-1.qcow2 gabarit-18.2.4.10-2.qcow2"
echo abime > "$t/garde/bob/poste.qcow2"; rm "$t/garde/alice/passerelle.qcow2"; appel menage > /dev/null
verdict "identité illisible : rien n'est retiré" "$(ls "$I" | wc -l)" 5
rm "$t/garde/bob/poste.qcow2"; appel menage > /dev/null
verdict "plus personne ne s'en sert : retirée" "$(ls "$I" | grep -c 18.2.4.9 || true)" 0
suivie 18.2.4.9
verdict "GulOS revenu en arrière : les images restent, pas de retour" "$(appel 'echo $version; avancer' | xargs)" \
  "18.2.4.10 gulo-ghost : les images posées (18.2.4.10) sont plus récentes que celles que ce GulOS connaît (18.2.4.9)"
exit $ko
