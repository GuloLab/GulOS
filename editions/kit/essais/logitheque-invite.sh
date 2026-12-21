for i in $(seq 900); do pgrep -u 1000 -x xfce4-panel >/dev/null && break; sleep 1; done
echo "SESSION-OUVERTE"; sleep 110
m3() { for k in 1 2 3; do echo "   ram_mo=$(free -m | awk '/^Mem:/ {print $3}')"; sleep 12; done; }
echo "-- RAM, fenêtre gulo setup ouverte"; m3
echo "CAPTURE-FENETRE"; sleep 75
pkill -u 1000 -f 'gulos/setup'; sleep 15
echo "-- RAM, fenêtre gulo setup fermée"; m3
u() { free -m | awk '/^Mem:/ {print $3}'; }
etat() { echo "-- $1 : ram_mo=$(u)"; dpkg-query -W -f='${db:Status-Abbrev} ${Package}\n' gnome-software packagekit 2>&1 | sed 's/^/   dpkg /'
  echo "   processus: $(pgrep -a -f 'gnome-software|packagekitd' | grep -v pgrep | cut -c1-80 | tr '\n' ';')"
  echo "   unités: $(systemctl list-units --all --no-legend 'packagekit*' 'gnome-software*' | awk '{print $1,$3}' | tr '\n' ';')"
  echo "   autostart: $(grep -h -E '^(Hidden|OnlyShowIn)=' /etc/xdg/autostart/org.gnome.Software.desktop 2>&1 | tr '\n' ' ')"; }
etat "AVANT le geste"
R="runuser -u test -- env DISPLAY=:0 XAUTHORITY=/home/test/.Xauthority XDG_RUNTIME_DIR=/run/user/1000 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus"
: # lancement à la main (alt+F2)
echo "PRET"
for i in $(seq 600); do [ -x /usr/bin/gnome-software ] && [ -z "$(pgrep -x apt-get)$(pgrep -x dpkg)" ] && break; sleep 2; done
echo "INSTALLE apres $((i*2)) s"; sleep 45
etat "APRES le geste, logithèque ouverte"
pkill -u 1000 -x gnome-software; sleep 60
etat "APRES fermeture de la logithèque (60 s)"
echo "   menu: $(grep -h '^NoDisplay' /usr/share/applications/gulos-logitheque.desktop)"
echo "== mises à jour de sécurité sans la logithèque (logithèque installée, fermée)"
systemctl list-timers 'apt-daily*' --no-legend | cut -c1-140
( for i in $(seq 120); do echo "   suivi: helper=$(systemctl is-active unattended-upgrades) upgrade=$(systemctl is-active apt-daily-upgrade) inhibiteur=$(systemd-inhibit --list --no-legend 2>&1 | grep -c Unattended)"; sleep 0.25; done | uniq -c ) &
systemctl start apt-daily.service; systemctl start apt-daily-upgrade.service
wait
tail -3 /var/log/unattended-upgrades/unattended-upgrades.log | cut -c1-160
echo FIN-MESURE
