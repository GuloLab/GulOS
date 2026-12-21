# Exécuté en root dans la VM (unité essai.service), après l'ouverture de session de l'utilisateur 1000.
for i in $(seq 900); do pgrep -u 1000 -x xfce4-panel >/dev/null && break; sleep 1; done
echo "SESSION-OUVERTE"
sleep "${DELAI:-120}"
pss() { # Pss cumulé par programme, en Mo (partage des bibliothèques réparti)
  for d in /proc/[0-9]*; do
    n=$(cat $d/comm 2>/dev/null) || continue
    awk -v n="$n" '/^Pss:/ {s += $2} END {if (s) printf "%d %s\n", s, n}' $d/smaps_rollup 2>/dev/null
  done | awk '{s[$2] += $1; c[$2]++} END {for (k in s) printf "%d %s x%d\n", s[k] / 1024, k, c[k]}' | sort -rn | head -${TOP:-22}
}
for p in 1 2 3; do
  echo "== passe $p"
  echo "ram_mo=$(free -m | awk '/^Mem:/ {print $3}')"
  free -m | sed -n 1,3p
  pss | sed 's/^/pss /'
  [ "$p" = 1 ] && { systemctl list-units --type=service --state=running --no-legend | awk '{print "svc " $1}'
    ps -eo user,comm --no-headers | sort | uniq -c | sort -rn | awk '$1>0 {print "proc " $0}' | head -80; }
  sleep "${ECART:-30}"
done
${APRES:-true}
echo FIN-MESURE
