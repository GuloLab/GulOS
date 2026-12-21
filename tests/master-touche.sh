#!/usr/bin/env bash
# Choisit une entrée du menu GRUB de la clé Master par sa touche, une seule fois : on attend que le menu soit dessiné
# (première image d'écran riche, son fond fait plusieurs centaines de Ko), puis la touche part. Une touche répétée
# finirait dans le bureau démarré, la recherche de GNOME par exemple.
# Usage : tests/master-touche.sh <socket du moniteur QEMU> <touche> ; code 1 si le menu n'apparaît pas en 90 s.
set -uo pipefail
mon=${1:?socket} touche=${2:?touche} img=$(mktemp --suffix=.png)
for ((i = 0; i < 180; i++)); do
  echo "screendump $img -f png" | socat - "unix-connect:$mon" > /dev/null 2>&1; sleep .5
  if [[ $(stat -c %s "$img" 2> /dev/null || echo 0) -gt 100000 ]]; then
    echo "sendkey $touche" | socat - "unix-connect:$mon" > /dev/null 2>&1; rm -f "$img"; exit 0
  fi
done
rm -f "$img"; exit 1
