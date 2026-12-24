#!/usr/bin/env bash
# Hunter live ne change pas l'horloge matérielle de l'ordinateur examiné : editions/hunter/tests/horloge.sh <iso> [secondes]
# La VM démarre en 2020, réseau branché. L'horloge est lue de l'extérieur, dans QEMU, avant puis après l'attente (300 s).
set -uo pipefail
cd "$(dirname "$0")/../../.." || exit
iso=$(readlink -f "${1:?iso}") attente=${2:-300} n=hunter-horloge; d=${GULOS_WORK:-/srv/gulos-work}/vm-$n
rm -rf "$d"; mkdir -p "$d"
rtc() { { echo '{"execute":"qmp_capabilities"}{"execute":"qom-get","arguments":{"path":"/machine","property":"rtc-time"}}'; sleep 1; } |
  socat - "unix-connect:$d/qmp" | jq -r '.return | select(type == "object" and has("tm_year")) | "\(.tm_year + 1900)-\(.tm_mon + 1)-\(.tm_mday)"'; }
VM_PLUS="-rtc base=2020-01-01T12:00:00" bash tests/vm.sh start "$n" "$iso"
for ((i = 0; i < 120; i++)); do grep -qa GULOS-END "$d/serial.log" 2> /dev/null && break; sleep 3; done
if ((i == 120)); then
  bash tests/vm.sh act "$n" s:0 > /dev/null; bash tests/vm.sh stop "$n"
  echo "ÉCHEC : démarrage non terminé en 6 min, l'horloge n'est pas jugée (écran : $d/s.png)"; exit 1
fi
sleep "$attente"; r=$(rtc); trafic=$(cat "$d"/net-*.pcap | wc -c)
bash tests/vm.sh stop "$n"
echo "horloge matérielle après ${attente} s de session, réseau branché ($trafic octets échangés) : ${r:-illisible}"
[[ $r == 2020-1-1 && $trafic -gt 1000 ]] && echo RÉUSSI || { echo ÉCHEC; exit 1; }
