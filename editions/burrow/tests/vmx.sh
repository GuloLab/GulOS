#!/bin/bash
# Côté hôte : vmx.sh <dossier du canal> <commande...> ; affiche la sortie de la VM et sort avec le code de la commande.
# Les commandes sont numérotées (compteur .n du dossier) : l'agent de la VM les lit dans l'ordre.
d=$1; shift
n=$(( $(cat "$d/.n" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$d/.n"
printf '%s\n' "$*" > "$d/$n.sh.tmp"; mv "$d/$n.sh.tmp" "$d/$n.sh"
for ((i = 0; i < ${VMX_DELAI:-900}; i++)); do [[ -f $d/rc.$n ]] && break; sleep 1; done
[[ -f $d/rc.$n ]] || { echo "pas de réponse de la VM"; exit 255; }
cat "$d/out.$n"; exit "$(cat "$d/rc.$n")"
