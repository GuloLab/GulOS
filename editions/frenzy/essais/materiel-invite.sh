#!/usr/bin/env bash
# Dans la VM (lancé par materiel-vm.sh), en root : le noyau voit-il ce que l'accueil attend, et « gulo setup --liste » suit-il ?
set -u
liste() { local s; s=$(gulo setup --liste) || { echo "ERREUR gulo setup --liste : $s"; return 0; }; grep -E "^ +[* ] (piper|solaar) " <<< "$s" || true; }
ok=0; verdict() { if [[ $2 == "$3" ]]; then echo "OK   $1"; else echo "FAUX $1 (obtenu « $2 », attendu « $3 »)"; ok=1; fi; }
mapfile -t entrees < <(for d in /sys/class/input/input*/id; do echo "$(< $d/vendor):$(< $d/product)"; done | sort -u)
echo "entrées vues par le noyau : ${entrees[*]}"
echo "cartes PCI graphiques : $(for d in /sys/bus/pci/devices/*; do [[ $(< $d/class) == 0x03* ]] && echo "$(< $d/vendor)"; done | tr '\n' ' ')"
echo "USB : $(lsusb 2>/dev/null | cut -d' ' -f6- | tr '\n' ';')"

echo "--- 1. souris, clavier et tablette USB émulés par QEMU, aucun matériel de jeu"
verdict "ni Piper ni Solaar proposés" "$(liste)" ""

echo "--- 2. souris de jeu Razer 1532:0067 (entrée logicielle uinput, pas un périphérique USB)"
modprobe uinput
python3 - <<'PY' &
import fcntl, struct, time
f = open("/dev/uinput", "wb", buffering=0)
for req, v in ((0x40045564, 1), (0x40045564, 2), (0x40045565, 0x110), (0x40045566, 0), (0x40045566, 1)):
    fcntl.ioctl(f, req, v)
f.write(struct.pack("80sHHHHi" + "i" * 256, b"Faux Razer", 3, 0x1532, 0x0067, 1, 0, *[0] * 256))
fcntl.ioctl(f, 0x5501)
time.sleep(40)
PY
sleep 3
verdict "Piper proposé, pas Solaar" "$(liste | grep -oE '(piper|solaar|ERREUR)' | tr '\n' ' ')" "piper "

echo "--- 3. carte graphique : règle gpu sur le vrai /sys (QEMU : -vga std 1234 et ati-vga 1002)"
python3 - <<PY
import importlib.machinery, importlib.util
l = importlib.machinery.SourceFileLoader("setup", "/usr/lib/gulos/setup")
m = importlib.util.module_from_spec(importlib.util.spec_from_loader("setup", l)); l.exec_module(m)
attendu = {"1002": "$ATI" == "oui", "8086": False, "1234": True}
bad = 0
for v, a in attendu.items():
    r = m.materiel_vu({"gpu": [v]}); bad += r != a
    print("OK  " if r == a else "FAUX", "gpu", v, "vue" if r else "absente")
raise SystemExit(bad)
PY
ok=$((ok + $?))
echo "FIN-ESSAI code=$ok"
