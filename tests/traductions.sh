#!/bin/bash
# Textes de démarrage traduits par GulOS, sur les fichiers actuels de Debian : si Debian change une phrase, l'essai le dit.
# Sans root ; télécharge trois paquets. Usage : tests/traductions.sh
set -uo pipefail
racine=$(cd "$(dirname "$0")/.." && pwd); c=$racine/base/config/includes.chroot; t=$(mktemp -d); trap 'rm -rf "$t"' EXIT; ko=0
verdict() { if [[ $2 == "$3" ]]; then echo "OK    $1"; else echo "ECHEC $1 (attendu « $3 », obtenu « $2 »)"; ko=1; fi; }
(cd "$t" && apt-get download -q grub-common cryptsetup cryptsetup-initramfs > /dev/null) || { echo "ECHEC téléchargement des paquets de Debian"; exit 1; }
for d in "$t"/*.deb; do dpkg-deb -x "$d" "$t/debian"; done
langue() { mkdir -p "$t/locale"; echo "LANG=$1" > "$t/locale/locale"; }
ici() { sed -e "s|/etc/default/locale|$t/locale/locale|g" -e "s|/usr/share/gulos/grub.d|$t/x|" "$c/$1" > "$t/script-$(basename "$1")"; }

ici usr/share/initramfs-tools/hooks/gulos-invite
invite() { # <langue> <nombre de disques>
  langue "$1"; rm -rf "$t/i"; mkdir -p "$t/i/lib/cryptsetup" "$t/i/scripts/local-top" "$t/i/cryptroot"
  cp "$t/debian/usr/lib/cryptsetup/functions" "$t/i/lib/cryptsetup/"; cp "$t/debian/usr/share/initramfs-tools/scripts/local-top/cryptroot" "$t/i/scripts/local-top/"
  seq "$2" > "$t/i/cryptroot/crypttab"; DESTDIR=$t/i sh "$t/script-gulos-invite"
  sh -n "$t/i/lib/cryptsetup/functions" && sh -n "$t/i/scripts/local-top/cryptroot" && sed -n 's/^ *keyscriptarg="\([^$].*\)"$/\1/p' "$t/i/lib/cryptsetup/functions"
}
verdict "phrase secrète en français" "$(invite fr_FR.UTF-8 1)" "Phrase secrète du disque : "
verdict "messages d'échec, d'ouverture et d'abandon" "$(grep -cE 'message "(Phrase secrète refusée|Disque ouvert|Trop d.essais)\.' "$t/i/scripts/local-top/cryptroot")" 3
verdict "« cryptsetup: » retiré de l'écran de démarrage" "$(grep -c 'text="cryptsetup' "$t/i/lib/cryptsetup/functions")" 0
verdict "deux disques : chacun est nommé" "$(invite fr_FR.UTF-8 2)" 'Phrase secrète du disque $CRYPTTAB_NAME : '
verdict "phrase secrète en anglais" "$(invite en_US.UTF-8 1)" "Disk passphrase: "

ici usr/lib/gulos/grub-icones; mkdir "$t/x"; printf '#!/bin/sh\ncat "%s/menu"\n' "$t" > "$t/x/10_menu"; chmod +x "$t/x/10_menu"
g=$t/debian/etc/grub.d
verdict "phrases de GRUB toujours là" "$(for m in 'Advanced options for %s' '%s, with Linux %s"' 'Loading Linux %s ...' 'Loading initial ramdisk ...'; do grep -cF "\"$m" "$g/10_linux"; done | xargs) $(grep -c 'LABEL="UEFI Firmware Settings"' "$g/30_uefi-firmware")" "1 1 1 1 1"
cat > "$t/menu" << 'M'
menuentry 'GulOS Kit GNU/Linux' --class gulos $menuentry_id_option 'gnulinux-simple-U' {
submenu 'Advanced options for GulOS Kit GNU/Linux' $menuentry_id_option 'gnulinux-advanced-U' {
	menuentry 'GulOS Kit GNU/Linux, with Linux 7.3.8' --class gulos $menuentry_id_option 'gnulinux-7.3.8-advanced-U' {
		echo	'Loading Linux 7.3.8 ...'
		linux	/vmlinuz-7.3.8 root=UUID=U ro quiet
		echo	'Loading initial ramdisk ...'
	menuentry 'GulOS Kit GNU/Linux, with Linux 7.3.8 (recovery mode)' --class gulos $menuentry_id_option 'gnulinux-7.3.8-recovery-U' {
		menuentry 'UEFI Firmware Settings' $menuentry_id_option 'uefi-firmware' {
M
menu() { langue "$1"; GRUB_ACTUAL_DEFAULT=$2 sh -c ". $t/script-grub-icones" 10_menu; } # <langue> <entrée par défaut>
s=$(menu fr_FR.UTF-8 0)
verdict "menu français : plus aucun texte anglais" "$(grep -cE 'Advanced|with Linux|recovery mode|Firmware|Loading' <<< "$s")" 0
verdict "menu français : titres" "$(grep -oE "'(Options avancées pour GulOS Kit GNU/Linux|GulOS Kit GNU/Linux, avec Linux 7.3.8( \(mode de dépannage\))?|Réglages du micrologiciel \(UEFI\))'" <<< "$s" | wc -l)" 4
verdict "identifiants et commandes intacts" "$(grep -oE "gnulinux-[^']*|uefi-firmware'|linux	.*" <<< "$s" | md5sum)" "$(grep -oE "gnulinux-[^']*|uefi-firmware'|linux	.*" "$t/menu" | md5sum)"
verdict "menu anglais, ou entrée choisie par son titre : rien de traduit" "$(menu en_US.UTF-8 0 | grep -c 'with Linux') $(menu fr_FR.UTF-8 'GulOS Kit GNU/Linux, with Linux 7.3.8' | grep -c 'with Linux')" "2 2"
ici usr/bin/gulo; langue fr_FR.UTF-8; g() { LC_ALL=C bash "$t/script-gulo" "$1" 2>&1 | head -1; }
verdict "gulo : langue du système s'il l'appelle, sinon celle de l'utilisateur" "$(g _essai) $(g help)" "Usage : gulo <commande> Usage: gulo <command>"
verdict "action de Thunar en français" "$(python3 -c 'import sys, xml.etree.ElementTree as e; print(e.parse(sys.argv[1]).find("action/name[@{http://www.w3.org/XML/1998/namespace}lang=\"fr\"]").text)' "$racine/desktops/xfce/config/includes.chroot/etc/xdg/Thunar/uca.xml")" "Ouvrir un terminal ici"
exit $ko
