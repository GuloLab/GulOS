#!/bin/bash
# Page web de Burrow, dans une VM installée dont l'agent tourne (agent-vm.sh) et dont le port 9090 est redirigé vers l'hôte.
# Usage : GULOS_TEST_MDP=… tests/web.sh <dossier du canal> <url, ex. https://127.0.0.1:19090> <compte>
# Prouve : un seul port à l'écoute ; aucun compte hors celui de l'installation ; mot de passe + code obligatoires ; refusé sans
# secret enregistré ; port 9090 fermé depuis une adresse publique et ouvert depuis une adresse privée.
set -uo pipefail
can=${1:?canal} url=${2:?url} cpt=${3:?compte} mdp=${GULOS_TEST_MDP:?mot de passe de test}
ici=$(cd "$(dirname "$0")" && pwd); fail=0
vm() { "$ici/vmx.sh" "$can" "$@"; }
con() { python3 "$ici/connexion.py" "$url" "$cpt" "$@"; }
ok() { if "$@"; then echo "  OK    $desc"; else echo "  ECHEC $desc"; fail=1; fi; }
refuse() { ! "$@" > /dev/null; }

desc="seul le port 9090 écoute"; ok test "$(vm 'ss -Hltn | awk "{print \$4}" | sort -u')" = '*:9090'
desc="root verrouillé, aucun autre compte avec mot de passe que $cpt"
ok test "$(vm 'awk -F: "\$2 !~ /^[!*]/ {print \$1}" /etc/shadow')" = "$cpt"
desc="Samba arrêté et inactif"; ok test "$(vm 'systemctl is-active smbd nmbd | sort -u | tr "\n" " "')" = 'inactive '

desc="sans secret enregistré : refus même avec le bon mot de passe et un code"
vm "rm -f /home/$cpt/.google_authenticator" > /dev/null
ok refuse con "$mdp" 123456
sleep 31
cle=$(vm "runuser -l $cpt -c 'gulo-burrow 2fa </dev/null' 2>&1 | sed -n 's/^Your new secret key is: //p'")
desc="gulo-burrow 2fa enregistre un secret"; ok test -n "$cle"
desc="mot de passe seul : le code est demandé, pas de session"; ok test "$(con "$mdp" 2>&1 | tail -1)" = 'ARRET : second facteur demandé'
# Le limiteur du module (3 essais par 30 s) : une pause entre les cas évite de mélanger ses refus avec ceux qu'on veut voir.
sleep 31; desc="mauvais code refusé"; ok refuse con "$mdp" 000000
sleep 31; desc="mot de passe + bon code : session ouverte"; ok con "$mdp" "totp:$cle" > /dev/null
sleep 31; c=$(python3 "$ici/connexion.py" --code "$cle")
desc="code valable une fois : accepté puis refusé s'il est rejoué"; ok con "$mdp" "$c" > /dev/null; ok refuse con "$mdp" "$c"
sleep 31; desc="mauvais mot de passe + bon code : refusé"; ok refuse con mauvais "totp:$cle"

# Deux « réseaux » dans la VM : l'un en 203.0.113.0/24 (adresse publique de documentation), l'autre en 192.168.99.0/24.
desc="9090 : refusé depuis une adresse publique, ouvert depuis une adresse privée"
r=$(vm 'set -e
for p in pub:203.0.113 prv:192.168.99; do z=${p%:*}; a=${p#*:}
  ip netns add $z; ip link add v$z type veth peer name w$z; ip link set w$z netns $z
  ip addr add $a.1/24 dev v$z; ip link set v$z up
  ip -n $z addr add $a.2/24 dev w$z; ip -n $z link set w$z up
done
echo pub=$(ip netns exec pub curl -sk -m 6 -o /dev/null -w "%{http_code}" https://203.0.113.1:9090/ || true)
echo prv=$(ip netns exec prv curl -sk -m 6 -o /dev/null -w "%{http_code}" https://192.168.99.1:9090/ || true)
ip netns del pub; ip netns del prv')
echo "        $(echo $r)"
ok test "$r" = $'pub=000\nprv=200'
exit $fail
