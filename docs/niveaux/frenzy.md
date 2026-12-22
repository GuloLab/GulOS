# Frenzy : niveau de chaque paquet demandé

Validé le 22 décembre 2026. Lettres, règles et réserves : [README](README.md).

Taille : Mo installés / Mo de `.deb`, dépendances propres comprises. Preuve : version de l'arbre de construction du 22 décembre.

## Ajouts et déplacements

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| maliit-keyboard | A | A | 2 | 254 / 63 | LGPL-3.0 | simulé sur Den ; était en C |
| pilote NVIDIA | absent | absent de cette version | 6 | non mesuré | non vérifiée | décision du 22 décembre : pilote libre seul, essai du dépôt de NVIDIA sur une vraie carte d'abord |
| Heroic, ProtonPlus, Lutris | C | C | 5 | catalogue | catalogue | accueil.yaml |

## Socle

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| live-boot | A | retiré après installation | 2 | 0.2 / 0.0 | GPL-3+ | 1:20250815~deb13u1 |
| live-config | A | retiré après installation | 2 | 0.1 / 0.0 | GPL-3+ | 11.0.5 |
| live-config-systemd | A | retiré après installation | 2 | 0.0 / 0.0 | GPL-3+ | 11.0.5 |
| live-tools | A | retiré après installation | 2 | 0.1 / 0.0 | GPL-3+ | 1:20240525 |
| user-setup | A | retiré après installation | 2 | 0.3 / 0.1 | GPL-2 (relevé approché) | 1.107 |
| sudo | A | A | 4 | 0.0 / 0.0 | ISC | 1.9.16p2-3+deb13u8 |
| calamares | A | retiré après installation | 2 | 12.6 / 4.5 | GPL-3+ | 3.3.14-1 |
| grub-pc-bin | A | A | 2 | 3.2 / 1.0 | GPL-3+ | 2.12-9+deb13u4 |
| grub-efi-amd64-bin | A | A | 2 | 0.0 / 0.0 | GPL-3+ | 2.12-9+deb13u4 |
| grub-efi-amd64-signed | A | A | 2 | 0.0 / 0.0 | GPL-2 (relevé approché) | 1+2.12+9+deb13u4 |
| grub2-common | A | A | 2 | 0.0 / 0.0 | GPL-3+ | 2.12-9+deb13u4 |
| shim-signed | A | A | 2 | 0.0 / 0.0 | BSD-2-Clause | 1.51~1+deb13u1+16.1-2~deb13u1 |
| efibootmgr | A | A | 2 | 0.0 / 0.0 | GPL-2.0+ | 18-2 |
| mokutil | A | A | 2 | 0.0 / 0.0 | GPL-3+ with OpenSSL exception | 0.7.2-1 |
| os-prober | A | A | 2 | 0.0 / 0.0 | GPL-2 (relevé approché) | 1.83 |
| cryptsetup-initramfs | A | A | 2 | 0.0 / 0.0 | GPL-2+ with OpenSSL exception | 2:2.7.5-2 |
| btrfs-progs | A | A | 2 | 0.0 / 0.0 | GPL-2 | 6.14-1 |
| dosfstools | A | A | 2 | 0.0 / 0.0 | GPL-3+ | 4.2-1.2 |
| plymouth | A | A | 2 | 0.0 / 0.0 | GPL-2+ | 24.004.60-5 |
| plymouth-themes | A | A | 2 | 1.4 / 0.9 | GPL-2+ | 24.004.60-5 |
| squashfs-tools | A | A | 2 | 0.5 / 0.2 | GPL-2+ | 1:4.6.1-1 |
| zstd | A | A | 2 | 2.4 / 0.8 | BSD-3-clause or GPL-2 | 1.5.7+dfsg-1+deb13u1 |
| uuid-runtime | A | A | 2 | 0.2 / 0.1 | GPL-2+ | 2.41.5-0+deb13u1 |
| util-linux-extra | A | A | 2 | 1.4 / 0.3 | GPL-2+ | 2.41.5-0+deb13u1 |
| qt6-svg-plugins | A | A | 2 | 0.0 / 0.0 | LGPL-3 or GPL-2 | 6.8.2-3 |
| cryptsetup | A | A | 2 | 0.0 / 0.0 | GPL-2+ with OpenSSL exception | 2:2.7.5-2 |
| systemd-cryptsetup | A | A | 2 | 0.0 / 0.0 | LGPL-2.1+ | 257.13-1~deb13u1 |
| firmware-linux | A | A | 2 | 1.1 / 0.2 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-ath9k-htc | A | A | 2 | 0.2 / 0.0 | BSD-3-Clause-Clear | 1.4.0-110-ge888634+dfsg1-0.1 |
| firmware-carl9170 | A | A | 2 | 0.0 / 0.0 | GPL-2+ | 1.9.9-450-gad1c721+dfsg-0.1 |
| firmware-misc-nonfree | A | A | 2 | 0.0 / 0.0 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-iwlwifi | A | A | 2 | 207.5 / 26.7 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-realtek | A | A | 2 | 49.1 / 4.3 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-atheros | A | A | 2 | 127.8 / 39.8 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-mediatek | A | A | 2 | 74.4 / 34.8 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-brcm80211 | A | A | 2 | 18.8 / 5.4 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-sof-signed | A | A | 4 | 35.8 / 1.4 | Intel-SOF-Firmware-Release-Licence or NXP-SOF-Firmware-Release-Licence | 2025.01-1 |
| firmware-amd-graphics | A | B (A en attendant) | 6 | 0.0 / 0.0 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-intel-graphics | A | B (A en attendant) | 6 | 33.1 / 8.1 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| firmware-nvidia-graphics | A | B (A en attendant) | 6 | 160.1 / 104.2 | Apache-2.0/CC0-1.0/GPL-2/GPL-3/MPL-1.1 (relevé approché) | 20261019-1~bpo13+1 |
| intel-microcode | A | A | 4 | 22.7 / 13.1 | GPL-2 (relevé approché) | 3.20260925.1~deb13u1 |
| amd64-microcode | A | A | 4 | 0.7 / 0.3 | non vérifiée | 3.20250311.1 |
| snapper | A | A | 4 | 0.0 / 0.0 | GPL-2 | 0.10.6-1.2 |
| rsync | A | A | 4 | 0.0 / 0.0 | GPL-3+ | 3.5.0+ds1-0+deb13u2 |
| apparmor | A | A | 4 | 0.0 / 0.0 | GPL-2+ | 4.1.0-1 |
| nftables | A | A | 4 | 0.0 / 0.0 | GPL-2 | 1.1.3-1 |
| unattended-upgrades | A | A | 4 | 0.0 / 0.0 | GPL-2+ | 2.12 |
| systemd-zram-generator | A | A | 4 | 0.9 / 0.3 | MIT | 1.2.1-2 |
| systemd-timesyncd | A | A | 4 | 0.2 / 0.1 | LGPL-2.1+ | 257.13-1~deb13u1 |
| libnss-systemd | A | A | 4 | 0.5 / 0.2 | LGPL-2.1+ | 257.13-1~deb13u1 |
| bash-completion | A | A | 4 | 2.0 / 0.3 | GPL-2+ | 1:2.16.0-7 |
| zip | A | A | 4 | 0.6 / 0.2 | non vérifiée | 3.0-15+deb13u1 |
| unzip | A | A | 4 | 0.4 / 0.2 | non vérifiée | 6.0-29+deb13u1 |
| locales | A | A | 2 | 21.0 / 4.7 | LGPL-2.1+ | 2.41-12+deb13u6 |
| keyboard-configuration | A | A | 2 | 0.0 / 0.0 | GPL-2 (relevé approché) | 1.242~deb13u1 |
| console-setup | A | A | 2 | 9.8 / 6.7 | GPL-2 (relevé approché) | 1.242~deb13u1 |
| ntfs-3g | A | A | 4 | 1.9 / 0.6 | GPL-2+ | 1:2022.10.3-5+deb13u3 |
| exfatprogs | A | A | 4 | 0.4 / 0.1 | GPL-2 (relevé approché) | 1.2.9-1+deb13u1 |
| curl | A | A | 4 | 0.0 / 0.0 | curl | 8.14.1-2+deb13u7 |
| ca-certificates | A | A | 4 | 0.0 / 0.0 | GPL-2 (relevé approché) | 20250419+deb13u1 |

## Commun aux bureaux

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| mesa-vulkan-drivers | A | A | 4 | 134.8 / 19.7 | MIT | 26.1.6-1~bpo13+1 |
| va-driver-all | A | A | 4 | 20.9 / 3.9 | Expat | 2.22.0-3 |
| desktop-base | E | E | 8 | 23.1 / 10.2 | GPL-2+ | 13.0.4 |
| xdg-user-dirs | A | A | 4 | 0.0 / 0.0 | GPL-2 (relevé approché) | 0.18-2 |
| xdg-utils | A | A | 4 | 0.4 / 0.1 | Expat | 1.2.1-2 |
| libglib2.0-bin | A | A | 4 | 0.0 / 0.0 | LGPL-2.1+ | 2.84.4-3~deb13u5 |
| libnotify-bin | A | A | 4 | 0.1 / 0.0 | LGPL-2.1 (relevé approché) | 0.8.6-1 |
| at-spi2-core | A | A | 2 | 0.0 / 0.0 | LGPL-2+ | 2.56.2-1+deb13u2 |
| pkexec | A | A | 4 | 0.0 / 0.0 | LGPL-2.0+ and Expat | 126-2 |
| libmtp-runtime | A | A | 4 | 0.1 / 0.0 | LGPL-2+ | 1.1.22-1 |
| usbmuxd | A | A | 4 | 0.1 / 0.0 | GPL-2+ | 1.1.1-6+deb13u1 |
| papirus-icon-theme | A | A | 4 | 191.9 / 22.6 | GPL-3 | 20250501-1 |
| gtk-update-icon-cache | A | A | 4 | 0.0 / 0.0 | LGPL-2+ and LGPL-2.1+ and sun-permissive and lcs-telegraphics-permissi | 4.18.6+ds-2 |
| fonts-noto-core | A | A | 4 | 0.0 / 0.0 | OFL-1.1 | 20201225-2 |
| fonts-inter | A | A | 4 | 21.8 / 4.6 | OFL-1.1 and Apache-2.0 | 4.1+ds-1 |
| network-manager | A | A | 2 | 0.0 / 0.0 | GPL-2+ | 1.52.1-1 |
| network-manager-l10n | A | A | 2 | 8.7 / 1.2 | GPL-2+ | 1.52.1-1 |
| wpasupplicant | A | A | 2 | 4.1 / 1.4 | BSD-3-clause | 2:2.10-24+deb13u2 |
| wireless-regdb | A | A | 2 | 0.0 / 0.0 | ISC | 2026.09.03-1~deb13u1 |
| modemmanager | A | A | 2 | 4.8 / 1.1 | GPL-2.0+ | 1.24.0-1+deb13u1 |
| usb-modeswitch | A | A | 2 | 0.6 / 0.2 | GPL-2+ | 2.6.1-4+b2 |
| mobile-broadband-provider-info | A | A | 2 | 0.0 / 0.0 | public-domain | 20250613-2 |
| dnsmasq-base | A | A | 2 | 1.3 / 0.6 | GPL-2 or GPL-3 | 2.91-1+deb13u2 |
| libnss-mdns | A | A | 4 | 0.1 / 0.0 | LGPL-2+ | 0.15.1-4+b1 |
| pipewire-audio | A | A | 4 | 4.7 / 1.2 | Expat | 1.4.2-1 |
| rtkit | A | A | 4 | 0.1 / 0.0 | GPL-3+ | 0.13-5.1 |
| alsa-ucm-conf | A | A | 4 | 1.4 / 0.1 | BSD-3-clause | 1.2.14-1 |
| cups | A | A | 4 | 17.3 / 3.7 | Apache-2.0-with-GPL2-LGPL2-Exception | 2.4.10-3+deb13u2 |
| cups-browsed | A | A | 4 | 0.4 / 0.1 | GPL-2+ | 1.28.17-6+deb13u1 |
| cups-pk-helper | A | A | 4 | 0.5 / 0.1 | GPL-2+ | 0.2.6-2.1 |
| ipp-usb | A | A | 4 | 6.7 / 2.2 | BSD-2-clause | 0.9.23-2+b7 |
| avahi-daemon | A | A | 4 | 0.0 / 0.0 | GPL/GPL-2/LGPL-2.1 (relevé approché) | 0.8-16 |
| firefox-esr | A | A | 4 | 0.0 / 0.0 | MPL-2.0 | 153.9.0esr-1~deb13u1 |
| firefox-esr-l10n-fr | A | A | 4 | 0.6 / 0.4 | MPL-2.0 | 153.9.0esr-1~deb13u1 |
| gstreamer1.0-libav | A | A | 4 | 0.3 / 0.1 | LGPL-2+ | 1.26.2-1+deb13u1 |
| hunspell-fr | A | A | 4 | 4.8 / 0.9 | MPL-2.0 | 1:7.0-3 |
| flatpak | A | A | 4 | 0.0 / 0.0 | LGPL-2+ and LGPL-2.1+ | 1.16.6-1~deb13u4 |
| python3-yaml | A | A | 4 | 0.6 / 0.1 | non vérifiée | 6.0.2-1+b2 |
| python3-gi | A | A | 4 | 0.0 / 0.0 | LGPL-2.1+ | 3.50.0-4+b1 |
| gir1.2-gtk-3.0 | A | A | 4 | 0.0 / 0.0 | LGPL-2+ and LGPL-2.1+ and Expat | 3.24.49-3 |
| orca | A | A | 2 | 35.3 / 5.5 | LGPL-2.1+ | 48.1-1+deb13u2 |
| speech-dispatcher-espeak-ng | A | A | 2 | 25.4 / 8.9 | GPL-2+ | 0.12.0-5 |
| fonts-noto-color-emoji | A | A | 4 | 11.3 / 10.1 | Apache-2.0 | 2.051-0+deb13u1 |
| fwupd | C | C | 5 | 13.3 / 5.0 | LGPL-2.1-or-later | 2.0.20-1~deb13u1 |
| smartmontools | B (A en attendant) | B (A en attendant) | 7 | 0.0 / 0.0 | GPL-2+ | 7.4-3 |
| sane-airscan | A | A | 4 | 0.5 / 0.1 | GPL-2+ | 0.99.35-1 |
| bolt | C (A en attendant) | C (A en attendant) | 6 | 0.0 / 0.0 | LGPL-2.1+ | 0.9.8-1 |
| fprintd | C (A en attendant) | C (A en attendant) | 6 | 0.0 / 0.0 | GPL-2+ | 1.94.5-2 |
| libpam-fprintd | C (A en attendant) | C (A en attendant) | 6 | 0.1 / 0.0 | GPL-2+ | 1.94.5-2 |
| iio-sensor-proxy | C (A en attendant) | C (A en attendant) | 6 | 0.1 / 0.0 | GPL-2 | 3.7-3 |
| spice-vdagent | C (A en attendant) | C (A en attendant) | 6 | 0.2 / 0.1 | GPL-3+ | 0.22.1-4.1+deb13u1 |
| open-vm-tools-desktop | C (A en attendant) | C (A en attendant) | 6 | 11.7 / 2.2 | LGPL-2.1 | 2:12.5.0-2+deb13u1 |

## Bureau Plasma

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| plasma-desktop | A | A | 4 | 40.1 / 17.6 | GPL-2.0-or-later | 4:6.3.6-1 |
| kwin-wayland | A | A | 4 | 0.0 / 0.0 | GPL-2.0-or-later | 4:6.3.6-1+deb13u1 |
| sddm | A | A | 4 | 0.0 / 0.0 | GPL-2+ | 0.21.0+git20250502.4fe234b-2 |
| sddm-theme-breeze | A | A | 4 | 0.7 / 0.6 | GPL-2.0-or-later | 4:6.3.6-1 |
| systemsettings | A | A | 4 | 0.0 / 0.0 | GPL-2.0-or-later | 4:6.3.4-2 |
| xserver-xorg | A | A | 4 | 0.0 / 0.0 | GPL (relevé approché) | 1:7.7+24+deb13u1 |
| plasma-nm | A | A | 2 | 15.9 / 2.7 | LGPL-2.1-only_OR_LGPL-3.0-only_OR_LicenseRef-KDE-Accepted-LGPL | 4:6.3.4-2 |
| plasma-pa | A | A | 4 | 2.3 / 0.4 | LGPL-2.1-only OR LGPL-3.0-only OR LicenseRef-KDE-Accepted-LGPL | 4:6.3.4-1 |
| powerdevil | A | A | 4 | 7.6 / 1.9 | GPL-2.0-or-later | 4:6.3.6-1 |
| power-profiles-daemon | A | A | 4 | 0.2 / 0.1 | GPL-3 | 0.30-1.1 |
| bluedevil | A | A | 4 | 27.1 / 6.1 | GPL-2+ | 4:6.3.4-2 |
| kscreen | A | A | 4 | 1.7 / 0.3 | GPL-2+ | 4:6.3.6-1 |
| plasma-systemmonitor | A | A | 4 | 4.9 / 0.9 | GPL-2+3+KDEeV | 6.3.6-1 |
| print-manager | A | A | 4 | 3.5 / 0.6 | GPL-2.0-or-later | 6:6.3.5-1 |
| xdg-desktop-portal-kde | A | A | 4 | 4.6 / 0.9 | LGPL-2+ | 6.3.5-1 |
| libpam-kwallet5 | A | A | 4 | 2.0 / 0.5 | LGPL-2.1-or-later | 6.3.4-1 |
| kio-extras | A | A | 4 | 90.3 / 16.4 | LGPL-2.0-or-later | 4:25.04.3-1 |
| kdegraphics-thumbnailers | A | A | 4 | 0.2 / 0.0 | GPL-2+ | 4:25.04.0-1 |
| kde-config-gtk-style | A | A | 4 | 0.4 / 0.1 | GPL-2.0-only_OR_GPL-3.0-only_OR_LicenseRef-KDE-Accepted-GPL | 4:6.3.4-1 |
| breeze-gtk-theme | A | A | 4 | 1.7 / 0.2 | LGPL-2.1+ | 6.3.4-1 |
| dolphin | A | A | 4 | 15.3 / 2.5 | GPL-2+ | 4:25.04.3-1+deb13u1 |
| konsole | A | A | 4 | 10.4 / 2.1 | GPL-2.0-or-later | 4:25.04.2-1 |
| kate | A | A | 4 | 38.3 / 10.4 | LGPL-2.0-or-later | 4:25.04.3-2 |
| ark | A | A | 4 | 5.8 / 1.4 | GPL-2.0-or-later | 4:25.04.3-1+deb13u1 |
| kde-spectacle | A | A | 4 | 17.1 / 5.0 | LGPL-2+ | 4:6.3.5-2 |
| gwenview | A | A | 4 | 15.7 / 3.7 | GPL-2.0-or-later | 4:25.04.3-1 |
| okular | A | A | 4 | 14.2 / 2.6 | GPL-2.0-or-later | 4:25.04.2-1+deb13u2 |
| haruna | A | A | 4 | 11.5 / 3.3 | GPL-3.0-or-later | 1.4.0-2 |
| plasma-discover | A | A | 4 | 0.0 / 0.0 | GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL | 6.3.6-1 |
| plasma-discover-backend-flatpak | A | A | 4 | 0.7 / 0.2 | GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL | 6.3.6-1 |
| kcalc | A | A | 4 | 3.4 / 0.7 | GPL-2+ | 4:25.04.0-1 |
| partitionmanager | A | A | 4 | 7.2 / 2.4 | GPL-3+ | 24.12.3-1 |
| kinfocenter | A | A | 4 | 3.5 / 0.9 | GPL-2.0-or-later | 4:6.3.6-1 |
| kde-config-flatpak | A | A | 4 | 0.6 / 0.1 | GPL-2.0-or-later | 6.3.4-1 |
| 7zip | A | A | 4 | 7.2 / 1.6 | LGPL-2.1+ | 25.01+dfsg-1~deb13u2 |
| plasma-disks | B (A en attendant) | B (A en attendant) | 7 | 0.9 / 0.2 | GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL | 6.3.4-1 |
| plasma-thunderbolt | C (A en attendant) | C (A en attendant) | 6 | 0.7 / 0.1 | GPL-2-3-KDEeV | 6.3.4-1 |
| plasma-discover-backend-fwupd | C | C | 5 | 0.1 / 0.0 | GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL | 6.3.6-1 |

## Frenzy

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| mangohud | A | A | 4 | 10.5 / 1.7 | MIT | 0.7.2-2 |
| mangohud:i386 | A | A | 4 | 11.3 / 1.8 | MIT | 0.7.2-2 |
| vkmark | B (A en attendant) | B (A en attendant) | 7 | 17.2 / 4.5 | LGPL-2.1+ | 2025.01-1 |
| vulkan-tools | B (A en attendant) | B (A en attendant) | 7 | 1.6 / 0.3 | Apache-2.0 | 1.4.304.0+dfsg1-1 |
| steam-installer | A | A | 4 | 52.4 / 10.2 | CC0-1.0/LGPL-3 (relevé approché) | 1:1.0.0.83~ds-3 |
| steam-devices | A | A | 4 | 0.1 / 0.0 | CC0-1.0/LGPL-3 (relevé approché) | 1:1.0.0.83~ds-3 |
| mesa-vulkan-drivers:i386 | A | A | 4 | 136.5 / 20.4 | MIT | 26.1.6-1~bpo13+1 |
| libgl1-mesa-dri:i386 | A | A | 4 | 0.0 / 0.0 | MIT | 26.1.6-1~bpo13+1 |
| gamescope | A | A | 4 | 6.9 / 1.8 | BSD-2-Clause | 3.16.22+ds-1~bpo13+1 |
| gamemode | A | A | 4 | 0.2 / 0.0 | BSD-3-clause | 1.8.2-2 |
| libgamemode0:i386 | A | A | 4 | 0.0 / 0.0 | BSD-3-clause | 1.8.2-2 |
| libgamemodeauto0:i386 | A | A | 4 | 0.0 / 0.0 | BSD-3-clause | 1.8.2-2 |
