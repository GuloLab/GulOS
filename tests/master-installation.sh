#!/usr/bin/env bash
# Clé Master : l'entrée par défaut (Kit) installe son édition depuis ses couches (couche kit-installation), puis le
# système installé démarre et se dit GulOS Kit, sans service en échec. Déroulé de tests/vm.sh install, inchangé.
# Usage (root) : tests/master-installation.sh <iso master>
set -uo pipefail
cd "$(dirname "$0")/.." || exit
iso=$(readlink -f "${1:?usage : tests/master-installation.sh <iso master>}")
v=master-inst d=${GULOS_WORK:-/srv/gulos-work}/vm-master-inst
# Entrée par défaut : Kit, sous Xfce ; les positions de l'installateur suivent ce bureau, pas celui de Master installé.
VM_BUREAU=xfce bash tests/vm.sh install "$v" "$iso"
bash tests/vm.sh fin "$v" || { bash tests/vm.sh stop "$v"; echo "ROUGE : installateur non terminé (écran : $d/s.png)"; exit 1; }
bash tests/vm.sh stop "$v"; sleep 3
bash tests/vm.sh start "$v"
# Le système installé n'ouvre pas de session seul : rapport après connexion du compte test (écran de connexion
# affiché en moins de 145 s au premier essai, d'où 180 s d'attente).
bash tests/vm.sh act "$v" s:180
r=$(bash tests/vm.sh login "$v")
bash tests/vm.sh stop "$v"
echo "$r" | grep -E '^(os|live|failed|kernel_complet)='
if echo "$r" | grep -q '^os=GulOS Kit' && echo "$r" | grep -q '^live=non' && echo "$r" | grep -q '^failed=$'; then
  echo "vert : Kit installé depuis les couches de la clé"
else echo "ROUGE"; exit 1; fi
