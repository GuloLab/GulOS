#!/usr/bin/env bash
# Essais de Kit installé (en root, après tests/vm.sh install kit-x <iso>) :
#   mesure.sh x                          RAM au repos, 3 passes, 2 min après la session (ram-invite.sh)
#   mesure.sh x logitheque-invite.sh     RAM fenêtre ouverte/fermée, logithèque à la demande, mises à jour sans elle ;
#                                        pendant l'attente, lancer gulo-logitheque par Alt+F2 puis suivre les dialogues.
# Résultats : $OUT/m-x.out (défaut /tmp).

export GULOS_WORK=${GULOS_WORK:-/srv/gulos-work}
D=$(cd "$(dirname "$0")" && pwd); V=$D/../../../tests/vm.sh; OUT=${OUT:-/tmp}
vm=kit-$1; d=$GULOS_WORK/vm-$vm; sc=${2:-$D/ram-invite.sh}
case $sc in /*) ;; *) sc=$D/$sc ;; esac; cp "$sc" $d/script
unit=$'[Service]\nExecStart=/bin/sh -c "bash /dev/disk/by-id/virtio-SCRIPT > /dev/ttyS0 2>&1"\n'
dropin=$'[Unit]\nWants=essai.service\n'
export VM_PLUS="-drive if=none,id=s,format=raw,readonly=on,file=$d/script -device virtio-blk-pci,drive=s,serial=SCRIPT -smbios type=11,value=io.systemd.credential.binary:systemd.extra-unit.essai.service=$(printf %s "$unit" | base64 -w0),value=io.systemd.credential.binary:systemd.unit-dropin.graphical.target=$(printf %s "$dropin" | base64 -w0)"
bash $V start $vm
sleep 75
bash $V act $vm s:0 >/dev/null; cp $d/s.png $OUT/m-$1-greeter.png
bash $V login $vm > $OUT/m-$1.report 2>&1
cp $d/s.png $OUT/m-$1-bureau.png
for ((i = 0; i < 300; i++)); do grep -aq FIN-MESURE $d/serial.log && break; sleep 3; done
tr -d '\0\r' < $d/serial.log | sed -n '/SESSION-OUVERTE/,/FIN-MESURE/p' > $OUT/m-$1.out
bash $V stop $vm
echo "mesure $vm finie ($(wc -l < $OUT/m-$1.out) lignes)"
