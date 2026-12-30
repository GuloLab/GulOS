#!/bin/bash
# Burrow, sans miroir : aucune commande ne perd les données d'un service sans l'avoir dit. En root, sur le disque installé
# laissé par burrow.sh (jamais modifié). Usage : editions/burrow/tests/donnees.sh <base.qcow2> [restaurer] [dates] [retour] [version]
#   restaurer  dépôt absent, phrase fausse, accord non donné, dépôt abîmé : photo, phrase et Immich inchangés ; puis une vraie
#              restauration, qui garde l'ancienne phrase
#   dates      photo effacée puis sauvegardée : rendue par la sauvegarde d'avant ; quarante sauvegardes datées sur 400 jours : les
#              anciennes s'effacent, une mensuelle se restaure ; phrase notée tapée au clavier
#   retour     « gulo rollback » garde les photos ajoutées depuis l'instantané ; retour à un état d'avant Immich : réinstallé,
#              il les retrouve
#   version    Immich 4.0.0 installé, puis mis à jour à la version de la fiche ; une version qui ne répond pas, puis une base
#              abîmée par elle : l'ancienne revient seule, avec ses photos, et n'est pas réessayée chaque nuit
# GARDE_PORT, API_PORT : ports de l'hôte, pour lancer les deux étapes en même temps, chacune avec son GULOS_WORK.
set -uo pipefail
base=$(realpath "${1:?base.qcow2}"); shift; etapes=${*:-restaurer dates retour version}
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
dates)
  vmx 'cat > /root/r << "F"
export RESTIC_REPOSITORY=/srv/burrow/sauvegardes RESTIC_PASSWORD_FILE=/etc/gulos/sauvegarde.cle RESTIC_CACHE_DIR=/var/cache/restic
ids() { restic snapshots --json --tag immich | python3 -c "import json, sys; [print(s[\"short_id\"], s[\"time\"][:10]) for s in sorted(json.load(sys.stdin), key=lambda s: s[\"time\"])]"; }
F'
  id2=$(api envoyer $courriel "$mdpi" "$W/2.jpg"); vmx 'gulo-service sauvegarder immich > /dev/null 2>&1'
  i=$(vmx '. /root/r; ids | tail -n 1 | cut -d" " -f1'); api effacer $courriel "$mdpi" "$id2"; sleep 10
  d="photo effacée, puis deux sauvegardes : absente"; vmx 'gulo-service sauvegarder immich; gulo-service sauvegarder immich' > /dev/null 2>&1
  ok test "$(photo "$id2")" = absente
  d="la sauvegarde d'avant ($i) est dans la liste, et rend la photo"
  ok contient "^$i " "$(vmx 'gulo-service sauvegardes immich')"
  vmx "gulo-service restaurer immich --instantane $i --oui 2>&1 | tail -n 2" | sed 's/^/      /'; ok test "$(photo "$id1") $(photo "$id2")" = "$s1 $s2"
  d="identifiant inconnu : refusé, rien n'a changé"; ok contient "Rien n'a été" "$(vmx 'gulo-service restaurer immich --instantane 0123abcd --oui')"; ok test "$(photo "$id2")" = "$s2"

  d="quarante sauvegardes datées, de 1 à 400 jours : les anciennes sont effacées, le dépôt est sain"
  vmx '. /root/r; for j in $(seq 400 -20 20) $(seq 19 -1 1); do echo $j > /srv/burrow/immich/upload/age
      restic backup -q --time "$(date -d "-$j days" "+%F %T")" --tag immich /srv/burrow/immich/{upload,dump,.config/immich.env}; done; echo 0 > /srv/burrow/immich/upload/age
    ids | wc -l; gulo-service sauvegarder immich > /dev/null 2>&1; ids; restic check -q && echo SAIN' > "$W/ids"
  sed 's/^/      /' "$W/ids"; k=$(grep -c '^[0-9a-f]* 20' "$W/ids"); ok test "$(($(head -n 1 "$W/ids") >= 40)) $((k >= 15 && k <= 28)) $(tail -n 1 "$W/ids")" = "1 1 SAIN"
  d="aucune alerte ; la plus ancienne, une mensuelle, se restaure"; ok vmx '[ ! -s /var/log/gulos/alertes ]'
  a=$(vmx ". /root/r; i=\$(ids | head -n 1 | cut -d' ' -f1); gulo-service restaurer immich --instantane \$i --oui > /dev/null 2>&1; cat /srv/burrow/immich/upload/age"); echo "      rendue : il y a $a jours"
  ok test "$((a >= 300))" = 1; ok test "$(photo "$id1")" = "$s1"
  d="puis la dernière"; vmx 'gulo-service restaurer immich --oui > /dev/null 2>&1'; ok test "$(vmx 'cat /srv/burrow/immich/upload/age')" = 0

  d="disque d'un autre serveur : la phrase notée se tape, fausse puis bonne ; elle ne reste pas dans /run"
  vmx 'cp -a /srv/burrow/sauvegardes /root/autre; printf notee > /root/notee; restic -q -r /root/autre --password-file /etc/gulos/sauvegarde.cle key passwd --new-password-file /root/notee'
  r=$(vmx "printf 'fausse\nno tee\noui\n' | script -qec 'gulo-service restaurer immich --depot /root/autre' /dev/null"); tail -n 4 <<< "$r" | sed 's/^/      /'
  ok contient "Cette phrase n'ouvre pas" "$r"; ok contient 'Immich restauré depuis /root/autre' "$r"
  ok vmx 'cmp /etc/gulos/sauvegarde.cle /root/notee && [ ! -e /run/gulos-phrase ]'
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
  d="phrase reprise d'un instantané, comme le dit le message : la sauvegarde repasse"
  ok vmx 'cp -p "$(ls -t /.snapshots/*/snapshot/etc/gulos/sauvegarde.cle | head -n 1)" /etc/gulos/ && gulo-service sauvegarder immich > /dev/null 2>&1'
  ;;
version)
  f=/usr/share/gulos/services/immich/immich-server.container
  # Repart de l'avant-dernière version, comme un serveur installé avec une ISO plus ancienne.
  vmx "cp $f /root/fiche; gulo-service retirer immich effacer
    sed -i 's|^Image=.*|Image=ghcr.io/immich-app/immich-server:v4.0.0@sha256:88829492f94adbfd74200408039fb0be870ebeff1c374976a55a8bfdc7f90ed0|' $f
    gulo-service installer immich 2>&1 | tail -1" | sed 's/^/      /'
  api inscrire $courriel "$mdpi"; id1=$(api envoyer $courriel "$mdpi" "$W/1.jpg")
  sert() { vmx 'curl -fs http://127.0.0.1:2283/api/server/version' | python3 -c 'import json, sys; v = json.load(sys.stdin); print(v["major"], v["minor"], v["patch"], sep=",")'; }
  d="Immich 4.0.0 installé, photo envoyée"; ok test "$(sert) $(photo "$id1")" = "4,0,0 $s1"
  voulue=$(vmx "sed -n 's/.*immich-server:v\([0-9.]*\)@.*/\1/p' /root/fiche" | tr . ,)
  r=$(vmx "cp /root/fiche $f; gulo-service mettre-a-jour immich; echo rc=\$?"); sed 's/^/      /' <<< "$r"
  d="mis à jour en ${voulue//,/.}, photo identique"; ok test "$(sert) $(photo "$id1")" = "$voulue $s1"
  d="déjà à jour : rien n'est relancé"; ok contient 'est à jour' "$(vmx 'gulo-service mettre-a-jour immich')"
  id2=$(api envoyer $courriel "$mdpi" "$W/2.jpg")
  essai() { # <texte sed> : la fiche, changée ainsi, puis la mise à jour
    r=$(vmx "sed '$1' /root/fiche > $f; ATTENTE=20 gulo-service mettre-a-jour immich; echo rc=\$?"); sed 's/^/      /' <<< "$r"; }
  essai 's|:v[0-9.]*@.*|:v9.9.8@sha256:'"$(printf '0%.0s' {1..64})"'|'
  d="image introuvable : rien n'a changé"; ok contient "rien n'a changé" "$r"; ok test "$(sert) $(photo "$id2")" = "$voulue $s2"
  # Serveur qui s'arrête aussitôt, et réglage de la base changé : elle est refaite deux fois à partir de la sauvegarde.
  vmx "sed -i 's|^ShmSize=.*|ShmSize=129m|' ${f/server/db}"
  essai 's|:v[0-9.]*@|:v9.9.9@|; s|^PublishPort=.*|&\nExec=false|'
  d="version qui ne répond pas : l'ancienne revient, avec les deux photos"; ok contient 'rc=1' "$r"
  ok test "$(sert) $(photo "$id1") $(photo "$id2")" = "$voulue $s1 $s2"
  d="pas réessayée chaque nuit"; ok contient "n'a pas marché ici" "$(vmx 'gulo-service mettre-a-jour immich')"
  d="fiche plus ancienne que les données (retour arrière du système) : laissée"
  vmx "sed -i 's|:v[0-9.]*@|:v3.0.0@|' $f"; ok contient 'est plus récent' "$(vmx 'gulo-service mettre-a-jour immich')"
  ;;
esac; done
arreter $n
exit $OK
