#!/bin/bash
# Burrow, sans miroir : aucune commande ne perd les données d'un service sans l'avoir dit. En root, sur le disque installé
# laissé par burrow.sh (jamais modifié). Usage : editions/burrow/tests/donnees.sh <base.qcow2> [restaurer] [retour]
#   restaurer  dépôt absent, phrase fausse, accord non donné, dépôt abîmé : photo, phrase et Immich inchangés ; puis une vraie
#              restauration, qui garde l'ancienne phrase
#   retour     « gulo rollback » garde les photos ajoutées depuis l'instantané ; retour à un état d'avant Immich : réinstallé,
#              il les retrouve
# GARDE_PORT, API_PORT : ports de l'hôte, pour lancer les deux étapes en même temps, chacune avec son GULOS_WORK.
set -uo pipefail
base=$(realpath "${1:?base.qcow2}"); shift; etapes=${*:-restaurer retour}
ici=$(cd "$(dirname "$0")" && pwd); racine=$(cd "$ici/../../.." && pwd)
W=${GULOS_WORK:-/srv/gulos-work}/burrow-donnees; p=${API_PORT:-22284}; FWD=",hostfwd=tcp:127.0.0.1:$p-:2283"
api() { python3 "$ici/immich_api.py" "http://127.0.0.1:$p" "$@"; }
# Immich peut couper une connexion juste après avoir répondu au ping : jusqu'à 5 essais.
photo() { local e; for _ in 1 2 3 4 5; do e=$(api empreinte $courriel "$mdpi" "$1" 2> /dev/null) && break; sleep 10; done; echo "${e:-absente}"; }
port=${GARDE_PORT:-8462}; . "$ici/commun.sh"
n=donnees; couche $n; demarrer $n
d="agent d'essai joignable"; ok attendre_agent
courriel=essai@example.invalid; mdpi=$(head -c 12 /dev/urandom | base64 | tr -dc A-Za-z0-9)aB1
cp "$racine/branding/editions/burrow/wallpaper-sans-logo.jpg" "$W/1.jpg"; { cat "$W/1.jpg"; echo 2; } > "$W/2.jpg"
s1=$(sha256sum < "$W/1.jpg" | cut -c1-64) s2=$(sha256sum < "$W/2.jpg" | cut -c1-64)
redemarrer() { vmx 'systemd-run --on-active=2 systemctl reboot' > /dev/null 2>&1; sleep 25; attendre_agent; vmx 'timeout 300 systemctl is-system-running --wait' > /dev/null; }

d="/srv a son sous-volume, hors de l'état auquel on revient"
ok vmx '[ "$(findmnt -no FSROOT /srv)" = /@srv ]'
vmx 'for i in $(seq 60); do gulo list 2>/dev/null | grep -q . && break; sleep 5; done; gulo-service installer immich 2>&1 | tail -1'
api inscrire $courriel "$mdpi"; id1=$(api envoyer $courriel "$mdpi" "$W/1.jpg")
d="Immich installé, photo envoyée"; ok test "$(photo "$id1")" = "$s1"

for e in $etapes; do case $e in
restaurer)
  vmx 'head -c 60M /dev/urandom > /srv/burrow/immich/upload/gros; gulo-service sauvegarder immich 2>&1 | tail -3; gulo-service sauvegarder immich --depot /root/depot > /dev/null
    # Dépôt abîmé : un morceau des photos en moins, le premier fichier lu (secret de la base) restant lisible.
    cp -a /root/depot /root/abime
    for f in $(find /root/abime/data -type f -size +10M); do mv $f /root/morceau
      restic -r /root/abime --password-file /etc/gulos/sauvegarde.cle dump latest /srv/burrow/immich/.config/immich.env > /dev/null 2>&1 && break; mv /root/morceau $f; done
    printf fausse > /root/fausse; printf nouvelle > /root/nouvelle; restic -q -r /root/depot --password-file /etc/gulos/sauvegarde.cle key add --new-password-file /root/nouvelle; echo ajout > /srv/burrow/immich/upload/apres'
  etat() { vmx 'cat /srv/burrow/immich/upload/{gros,apres} /etc/gulos/sauvegarde.cle | sha256sum; ls -A /srv/burrow /etc/gulos; curl -fs http://127.0.0.1:2283/api/server/ping'; }
  avant=$(etat)
  refuse() { # <commande> : elle échoue, et rien n'a changé
    local r; r=$(vmx "$1 < /dev/null; echo rc=\$?"); echo "$r" | tail -4 | sed 's/^/      /'
    ! contient '^rc=0' "$r" && contient "Rien n'a été" "$r" && [[ $(etat) == "$avant" && $(photo "$id1") == "$s1" ]]
  }
  d="dépôt absent : refusé, rien n'a changé"; ok refuse 'gulo-service restaurer immich --depot /media/absent --cle /root/nouvelle --oui'
  d="phrase fausse : refusé, rien n'a changé"; ok refuse 'gulo-service restaurer immich --depot /root/depot --cle /root/fausse --oui'
  d="des données présentes, sans accord : refusé, rien n'a changé"; ok refuse 'gulo-service restaurer immich --depot /root/depot --cle /root/nouvelle'
  d="dépôt abîmé au milieu des photos : lu avant d'effacer, rien n'a changé"; ok vmx '[ -e /root/morceau ]'; ok refuse 'gulo-service restaurer immich --depot /root/abime --oui'
  d="bonne phrase et accord : sauvegarde rendue, ajout postérieur retiré, photo identique"
  vmx 'cp /etc/gulos/sauvegarde.cle /root/ancienne; echo oui | gulo-service restaurer immich --depot /root/depot --cle /root/nouvelle 2>&1 | tail -4'
  ok vmx '[ -s /srv/burrow/immich/upload/gros ] && [ ! -e /srv/burrow/immich/upload/apres ] && [ ! -e /srv/burrow/.restauration-immich ]'
  ok test "$(photo "$id1")" = "$s1"
  d="phrase remplacée, l'ancienne gardée ; les sauvegardes locales s'ouvrent avec la nouvelle"
  ok vmx 'cmp /etc/gulos/sauvegarde.cle /root/nouvelle && cmp /etc/gulos/sauvegarde.cle.* /root/ancienne && restic -r /srv/burrow/sauvegardes --password-file /root/nouvelle snapshots --compact && gulo-burrow sauvegarder'
  ;;
retour)
  d="instantané, puis seconde photo"
  k=$(vmx 'gulo-service sauvegarder immich > /dev/null 2>&1; snapper --no-dbus -c root create -p -d essai | tail -1; touch /etc/apres-instantane')
  id2=$(api envoyer $courriel "$mdpi" "$W/2.jpg"); ok test "$(photo "$id2")" = "$s2"
  vmx "gulo rollback -y $k" | sed 's/^/      /'; redemarrer
  d="retour au n° $k : le système est revenu, les deux photos sont là"
  ok vmx '[ ! -e /etc/apres-instantane ]'; ok test "$(photo "$id1") $(photo "$id2")" = "$s1 $s2"
  vmx 'gulo rollback -y 1' > /dev/null; redemarrer
  d="retour à un état d'avant Immich : la phrase manque, aucune autre n'est créée ; réinstallé, il retrouve les deux photos"
  ok vmx '! id svc-immich 2> /dev/null && gulo-service installer immich 2>&1 | tail -1 && ! gulo-service sauvegarder immich && [ ! -e /etc/gulos/sauvegarde.cle ]'
  ok test "$(photo "$id1") $(photo "$id2")" = "$s1 $s2"
  ;;
esac; done
arreter $n
exit $OK
