# Kit : niveau de chaque paquet demandé

Validé le 22 décembre 2026. Lettres, règles et réserves : [README](README.md).

Taille : Mo installés, dépendances propres comprises / Mo compressés du seul paquet dans l'ISO (estimés, ±10 %).
Preuve : version présente dans l'arbre de construction du 22 décembre. Licence : fichier `copyright` du paquet.

## Socle

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| live-boot | A | retiré après installation | 2 | 0.2 / 0.0 | GPL-3+ | 1:20250815~deb13u1 |
| live-config | A | retiré après installation | 2 | 0.1 / 0.0 | GPL-3+ | 11.0.5 |
| live-config-systemd | A | retiré après installation | 2 | 0.0 / 0.0 | GPL-3+ | 11.0.5 |
| live-tools | A | retiré après installation | 2 | 0.1 / 0.0 | GPL-3+ | 1:20240525 |
| user-setup | A | retiré après installation | 2 | 0.3 / 0.0 | GPL-2 (relevé approché) | 1.107 |
| sudo | A | A | 4 | 0.0 / 2.9 | ISC | 1.9.16p2-3+deb13u8 |
| calamares | A | retiré après installation | 2 | 142.4 / 5.0 | GPL-3+ | 3.3.14-1 |
| grub-pc-bin | A | A | 2 | 3.2 / 1.3 | GPL-3+ | 2.12-9+deb13u4 |
| grub-efi-amd64-bin | A | A | 2 | 0.0 / 1.2 | GPL-3+ | 2.12-9+deb13u4 |
| grub-efi-amd64-signed | A | A | 2 | 0.0 / 5.0 | GPL-2 (relevé approché) | 1+2.12+9+deb13u4 |
| grub2-common | A | A | 2 | 0.0 / 0.7 | GPL-3+ | 2.12-9+deb13u4 |
| shim-signed | A | A | 2 | 0.0 / 0.3 | BSD-2-Clause | 1.51~1+deb13u1+16.1-2~deb13u1 |
| efibootmgr | A | A | 2 | 0.0 / 0.0 | GPL-2.0+ | 18-2 |
| mokutil | A | A | 2 | 0.0 / 0.0 | GPL-3+ with OpenSSL exception | 0.7.2-1 |
| os-prober | A | A | 2 | 0.0 / 0.0 | GPL-2 (relevé approché) | 1.83 |
| cryptsetup-initramfs | A | A | 2 | 0.0 / 0.0 | GPL-2+ with OpenSSL exception | 2:2.7.5-2 |
| btrfs-progs | A | A | 2 | 0.0 / 2.6 | GPL-2 | 6.14-1 |
| dosfstools | A | A | 2 | 0.0 / 0.2 | GPL-3+ | 4.2-1.2 |
| plymouth | A | A | 2 | 0.0 / 0.2 | GPL-2+ | 24.004.60-5 |
| plymouth-themes | A | A | 2 | 1.4 / 0.6 | GPL-2+ | 24.004.60-5 |
| squashfs-tools | A | A | 2 | 0.5 / 0.2 | GPL-2+ | 1:4.6.1-1 |
| zstd | A | A | 2 | 2.4 / 0.9 | BSD-3-clause or GPL-2 | 1.5.7+dfsg-1+deb13u1 |
| uuid-runtime | A | A | 2 | 0.2 / 0.1 | GPL-2+ | 2.41.5-0+deb13u1 |
| util-linux-extra | A | A | 2 | 1.4 / 0.5 | GPL-2+ | 2.41.5-0+deb13u1 |
| qt6-svg-plugins | A | A | 2 | 0.1 / 0.0 | LGPL-3 or GPL-2 | 6.8.2-3 |
| cryptsetup | A | A | 2 | 0.0 / 0.2 | GPL-2+ with OpenSSL exception | 2:2.7.5-2 |
| systemd-cryptsetup | A | A | 2 | 0.0 / 0.2 | LGPL-2.1+ | 257.13-1~deb13u1 |
| firmware-linux | A | A | 2 | 1.1 / 0.0 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-ath9k-htc | A | A | 2 | 0.2 / 0.1 | BSD-3-Clause-Clear | 1.4.0-110-ge888634+dfsg1-0.1 |
| firmware-carl9170 | A | A | 2 | 0.0 / 0.0 | GPL-2+ | 1.9.9-450-gad1c721+dfsg-0.1 |
| firmware-misc-nonfree | A | A | 2 | 0.0 / 8.7 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-iwlwifi | A | A | 2 | 207.5 / 77.9 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-realtek | A | A | 2 | 49.1 / 19.7 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-atheros | A | A | 2 | 127.8 / 53.2 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-mediatek | A | A | 2 | 74.4 / 35.5 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-brcm80211 | A | A | 2 | 18.8 / 10.7 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-sof-signed | A | A | 4 | 35.8 / 9.0 | Intel-SOF-Firmware-Release-Licence or NXP-SOF-Firmware-Release-Licence | 2025.01-1 |
| firmware-amd-graphics | A | B (A en attendant) | 6 | 0.0 / 30.4 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-intel-graphics | A | B (A en attendant) | 6 | 33.1 / 14.2 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-nvidia-graphics | A | B (A en attendant) | 6 | 160.1 / 100.7 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| intel-microcode | A | A | 4 | 22.7 / 13.7 | GPL-2 (relevé approché) | 3.20260925.1~deb13u1 |
| amd64-microcode | A | A | 4 | 0.7 / 0.3 | non vérifiée | 3.20250311.1 |
| snapper | A | A | 4 | 0.0 / 0.8 | GPL-2 | 0.10.6-1.2 |
| rsync | A | A | 4 | 0.0 / 0.5 | GPL-3+ | 3.5.0+ds1-0+deb13u2 |
| apparmor | A | A | 4 | 0.0 / 1.0 | GPL-2+ | 4.1.0-1 |
| nftables | A | A | 4 | 0.0 / 0.1 | GPL-2 | 1.1.3-1 |
| unattended-upgrades | A | A | 4 | 0.0 / 0.1 | GPL-2+ | 2.12 |
| systemd-zram-generator | A | A | 4 | 0.9 / 0.3 | MIT | 1.2.1-2 |
| systemd-timesyncd | A | A | 4 | 0.2 / 0.1 | LGPL-2.1+ | 257.13-1~deb13u1 |
| libnss-systemd | A | A | 4 | 0.5 / 0.3 | LGPL-2.1+ | 257.13-1~deb13u1 |
| bash-completion | A | A | 4 | 2.0 / 0.4 | GPL-2+ | 1:2.16.0-7 |
| zip | A | A | 4 | 0.6 / 0.3 | non vérifiée | 3.0-15+deb13u1 |
| unzip | A | A | 4 | 0.4 / 0.2 | non vérifiée | 6.0-29+deb13u1 |
| locales | A | A | 2 | 21.0 / 4.9 | LGPL-2.1+ | 2.41-12+deb13u6 |
| keyboard-configuration | A | A | 2 | 0.0 / 0.0 | GPL-2 (relevé approché) | 1.242~deb13u1 |
| console-setup | A | A | 2 | 9.8 / 0.1 | GPL-2 (relevé approché) | 1.242~deb13u1 |
| ntfs-3g | A | A | 4 | 1.9 / 0.6 | GPL-2+ | 1:2022.10.3-5+deb13u3 |
| exfatprogs | A | A | 4 | 0.4 / 0.2 | GPL-2 (relevé approché) | 1.2.9-1+deb13u1 |
| curl | A | A | 4 | 0.5 / 0.3 | curl | 8.14.1-2+deb13u7 |
| ca-certificates | A | A | 4 | 0.4 / 0.2 | GPL-2 (relevé approché) | 20250419+deb13u1 |

## Commun aux bureaux

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| mesa-vulkan-drivers | C | C | 8 | 83.1 / 18.3 | MIT | 25.0.7-2+deb13u1 |
| va-driver-all | A | A | 4 | 20.9 / 0.0 | Expat | 2.22.0-3 |
| desktop-base | E | E | 8 | 22.7 / 10.6 | GPL-2+ | 13.0.4 |
| xdg-user-dirs | A | A | 4 | 0.0 / 0.1 | GPL-2 (relevé approché) | 0.18-2 |
| xdg-utils | A | A | 4 | 0.4 / 0.1 | Expat | 1.2.1-2 |
| libglib2.0-bin | A | A | 4 | 10.4 / 0.2 | LGPL-2.1+ | 2.84.4-3~deb13u5 |
| libnotify-bin | A | A | 4 | 0.0 / 0.0 | LGPL-2.1 (relevé approché) | 0.8.6-1 |
| at-spi2-core | A | A | 2 | 0.0 / 0.1 | LGPL-2+ | 2.56.2-1+deb13u2 |
| pkexec | A | A | 4 | 0.1 / 0.0 | LGPL-2.0+ and Expat | 126-2 |
| libmtp-runtime | A | A | 4 | 0.1 / 0.0 | LGPL-2+ | 1.1.22-1 |
| usbmuxd | A | A | 4 | 0.1 / 0.0 | GPL-2+ | 1.1.1-6+deb13u1 |
| papirus-icon-theme | A | A | 4 | 0.0 / 38.4 | GPL-3 | 20250501-1 |
| gtk-update-icon-cache | A | A | 4 | 0.0 / 0.1 | LGPL-2+ and LGPL-2.1+ and sun-permissive and lcs-telegraphics-permissi | 4.18.6+ds-2 |
| fonts-noto-core | A | A | 4 | 0.0 / 17.2 | OFL-1.1 | 20201225-2 |
| fonts-inter | A | A | 4 | 21.8 / 7.9 | OFL-1.1 and Apache-2.0 | 4.1+ds-1 |
| network-manager | A | A | 2 | 0.0 / 2.9 | GPL-2+ | 1.52.1-1 |
| network-manager-l10n | A | A | 2 | 8.7 / 2.4 | GPL-2+ | 1.52.1-1 |
| wpasupplicant | A | A | 2 | 5.0 / 1.7 | BSD-3-clause | 2:2.10-24+deb13u2 |
| wireless-regdb | A | A | 2 | 0.0 / 0.0 | ISC | 2026.09.03-1~deb13u1 |
| modemmanager | A | A | 2 | 4.8 / 1.4 | GPL-2.0+ | 1.24.0-1+deb13u1 |
| usb-modeswitch | A | A | 2 | 0.6 / 0.1 | GPL-2+ | 2.6.1-4+b2 |
| mobile-broadband-provider-info | A | A | 2 | 0.5 / 0.1 | public-domain | 20250613-2 |
| dnsmasq-base | A | A | 2 | 1.3 / 0.5 | GPL-2 or GPL-3 | 2.91-1+deb13u2 |
| libnss-mdns | A | A | 4 | 0.1 / 0.0 | LGPL-2+ | 0.15.1-4+b1 |
| pipewire-audio | A | A | 4 | 16.7 / 0.0 | Expat | 1.4.2-1 |
| rtkit | A | A | 4 | 0.1 / 0.0 | GPL-3+ | 0.13-5.1 |
| alsa-ucm-conf | A | A | 4 | 1.4 / 0.2 | BSD-3-clause | 1.2.14-1 |
| cups | A | A | 4 | 17.3 / 0.3 | Apache-2.0-with-GPL2-LGPL2-Exception | 2.4.10-3+deb13u2 |
| cups-browsed | A | A | 4 | 0.4 / 0.1 | GPL-2+ | 1.28.17-6+deb13u1 |
| cups-pk-helper | A | A | 4 | 0.5 / 0.1 | GPL-2+ | 0.2.6-2.1 |
| ipp-usb | A | A | 4 | 6.7 / 2.5 | BSD-2-clause | 0.9.23-2+b7 |
| avahi-daemon | A | A | 4 | 0.0 / 0.1 | GPL/GPL-2/LGPL-2.1 (relevé approché) | 0.8-16 |
| firefox-esr | A | A | 4 | 0.0 / 101.7 | MPL-2.0 | 153.9.0esr-1~deb13u1 |
| firefox-esr-l10n-fr | A | A | 4 | 0.6 / 0.3 | MPL-2.0 | 153.9.0esr-1~deb13u1 |
| gstreamer1.0-libav | A | A | 4 | 0.3 / 0.1 | LGPL-2+ | 1.26.2-1+deb13u1 |
| hunspell-fr | A | A | 4 | 0.0 / 0.0 | MPL-2.0 | 1:7.0-3 |
| flatpak | A | A | 4 | 9.8 / 3.0 | LGPL-2+ and LGPL-2.1+ | 1.16.6-1~deb13u4 |
| python3-yaml | A | A | 4 | 0.6 / 0.2 | non vérifiée | 6.0.2-1+b2 |
| python3-gi | A | A | 4 | 0.0 / 0.3 | LGPL-2.1+ | 3.50.0-4+b1 |
| gir1.2-gtk-3.0 | A | A | 4 | 0.0 / 0.3 | LGPL-2+ and LGPL-2.1+ and Expat | 3.24.49-3 |
| orca | A | A | 2 | 32.4 / 4.3 | LGPL-2.1+ | 48.1-1+deb13u2 |
| speech-dispatcher-espeak-ng | A | A | 2 | 25.4 / 0.0 | GPL-2+ | 0.12.0-5 |
| fonts-noto-color-emoji | A | A | 4 | 11.3 / 9.1 | Apache-2.0 | 2.051-0+deb13u1 |
| fwupd | C | C | 5 | 15.5 / 5.1 | LGPL-2.1-or-later | 2.0.20-1~deb13u1 |
| smartmontools | C | C | 8 | 2.4 / 0.8 | GPL-2+ | 7.4-3 |
| sane-airscan | A | A | 4 | 0.5 / 0.2 | GPL-2+ | 0.99.35-1 |
| bolt | C (A en attendant) | C (A en attendant) | 6 | 0.5 / 0.2 | LGPL-2.1+ | 0.9.8-1 |
| fprintd | C (A en attendant) | C (A en attendant) | 6 | 0.0 / 0.3 | GPL-2+ | 1.94.5-2 |
| libpam-fprintd | C (A en attendant) | C (A en attendant) | 6 | 0.1 / 0.0 | GPL-2+ | 1.94.5-2 |
| iio-sensor-proxy | C (A en attendant) | C (A en attendant) | 6 | 0.1 / 0.0 | GPL-2 | 3.7-3 |
| spice-vdagent | C (A en attendant) | C (A en attendant) | 6 | 0.2 / 0.1 | GPL-3+ | 0.22.1-4.1+deb13u1 |
| open-vm-tools-desktop | C (A en attendant) | C (A en attendant) | 6 | 12.6 / 0.2 | LGPL-2.1 | 2:12.5.0-2+deb13u1 |

## Bureau Xfce

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| xserver-xorg | A | A | 4 | 25.4 / 0.1 | GPL (relevé approché) | 1:7.7+24+deb13u1 |
| x11-utils | A | A | 4 | 0.7 / 0.2 | non vérifiée | 7.7+7 |
| xfce4 | A | A | 4 | 65.1 / 0.0 | GPL (relevé approché) | 4.20.1 |
| xfce4-terminal | A | A | 4 | 55.3 / 0.8 | GPL-2/LGPL-2 (relevé approché) | 1.1.4-1 |
| xfce4-whiskermenu-plugin | A | A | 4 | 1.0 / 0.3 | GPL-2+ | 2.9.2-1 |
| xfce4-pulseaudio-plugin | A | A | 4 | 0.0 / 0.2 | GPL-2.0+ | 0.4.9-1 |
| xfce4-notifyd | A | A | 4 | 0.0 / 0.4 | GPL-2+ | 0.9.7-2 |
| xfce4-power-manager | A | A | 4 | 0.0 / 0.2 | GPL-2 (relevé approché) | 4.20.0-1 |
| xfce4-screenshooter | A | A | 4 | 1.0 / 0.3 | GFDL/GPL (relevé approché) | 1.11.1-1 |
| thunar-archive-plugin | A | A | 4 | 0.4 / 0.1 | LGPL-2+ | 0.5.3-1 |
| thunar-volman | A | A | 4 | 0.9 / 0.3 | GPL-2 (relevé approché) | 4.20.0-1 |
| engrampa | A | A | 4 | 22.5 / 0.4 | GFDL-1.2/GPL-2/LGPL-2 (relevé approché) | 1.26.2-5 |
| lightdm | A | A | 4 | 0.0 / 0.2 | GPL-2/GPL-3 (relevé approché) | 1.32.0-6+deb13u1 |
| lightdm-gtk-greeter | A | A | 4 | 0.0 / 0.2 | GPL-3 | 2.0.9-1 |
| mate-polkit | A | A | 4 | 0.0 / 0.0 | LGPL-2 (relevé approché) | 1.26.1-4+b1 |
| xdg-user-dirs-gtk | A | A | 4 | 0.4 / 0.1 | GPL (relevé approché) | 0.14-1 |
| gvfs-backends | A | A | 4 | 48.6 / 0.6 | LGPL-2+ | 1.57.2-2+deb13u1 |
| tumbler | A | A | 4 | 1.1 / 0.1 | GFDL/GPL (relevé approché) | 4.20.0-1 |
| xfce4-power-manager-plugins | A | A | 4 | 0.1 / 0.1 | GPL-2 (relevé approché) | 4.20.0-1 |
| light-locker | A | A | 4 | 0.9 / 0.3 | GPL/GPL-2 (relevé approché) | 1.8.0-3+b1 |
| gnome-keyring | A | A | 4 | 7.9 / 1.5 | GPL-2+ | 48.0-1 |
| libpam-gnome-keyring | A | A | 4 | 0.1 / 0.0 | GPL-2+ | 48.0-1 |
| xdg-desktop-portal-gtk | A | A | 4 | 3.0 / 0.2 | GPL-2+ and LGPL-2+ | 1.15.3-1 |
| arc-theme | A | A | 4 | 37.0 / 1.6 | GPL-3+ | 20221218-1 |
| network-manager-applet | A | A | 2 | 7.2 / 0.1 | GPL-2+ | 1.36.0-3+b1 |
| blueman | A | A | 4 | 29.9 / 1.5 | GPL-3+ | 2.4.4-1 |
| pavucontrol | A | A | 4 | 12.0 / 0.3 | GPL-2+ | 6.1-1 |
| system-config-printer | A | A | 4 | 7.4 / 0.2 | GPL-2+ | 1.5.18-4 |

## Applications de Kit

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| mousepad | A | A | 4 | 7.4 / 0.6 | GPL (relevé approché) | 0.6.3-1 |
| ristretto | A | A | 4 | 1.3 / 0.4 | GPL-2+ | 0.13.3-1 |
| evince | A | A | 4 | 20.7 / 0.3 | GFDL/GPL/GPL-2/LGPL-2 (relevé approché) | 48.1-3+deb13u1 |
| celluloid | A | A | 4 | 15.4 / 0.6 | GPL-3+ | 0.28-2 |
| galculator | A | A | 4 | 1.8 / 0.3 | GPL-2+ | 2.1.4-2 |
| gnome-disk-utility | A | A | 4 | 7.4 / 2.2 | GPL-2+ | 46.1-2+b1 |
| xfce4-taskmanager | A | A | 4 | 0.7 / 0.2 | GPL-2+ | 1.5.8-1 |
| heif-gdk-pixbuf | A | A | 4 | 0.0 / 0.0 | LGPL-3+ | 1.23.7-2~deb13u1 |
| onboard | A | A | 2 | 5.3 / 0.4 | non vérifiée | 1.4.1-10 |
