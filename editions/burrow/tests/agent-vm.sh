#!/bin/sh
# Côté VM (root) : exécute les commandes déposées par l'essai. Usage : curl -so a.sh http://10.0.2.2:8099/agent.sh ; sudo sh a.sh
H=http://10.0.2.2:8099; n=1; cd /tmp
while :; do
  if curl -fs -o "c.$n.sh" "$H/$n.sh"; then
    sh "c.$n.sh" > "out.$n" 2>&1; echo $? > "rc.$n"
    curl -s -T "out.$n" "$H/out.$n"; curl -s -T "rc.$n" "$H/rc.$n"; n=$((n+1))
  else sleep 2; fi
done
