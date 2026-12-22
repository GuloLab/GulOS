# Hunter : niveau de chaque paquet demandé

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
| calamares | A | retiré après installation | 2 | 12.6 / 5.0 | GPL-3+ | 3.3.14-1 |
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
| uuid-runtime | A | A | 2 | 0.0 / 0.1 | GPL-2+ | 2.41.5-0+deb13u1 |
| util-linux-extra | A | A | 2 | 1.4 / 0.5 | GPL-2+ | 2.41.5-0+deb13u1 |
| qt6-svg-plugins | A | A | 2 | 0.0 / 0.0 | LGPL-3 or GPL-2 | 6.8.2-3 |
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
| zip | A | A | 4 | 0.0 / 0.3 | non vérifiée | 3.0-15+deb13u1 |
| unzip | A | A | 4 | 0.0 / 0.2 | non vérifiée | 6.0-29+deb13u1 |
| locales | A | A | 2 | 0.0 / 4.9 | LGPL-2.1+ | 2.41-12+deb13u6 |
| keyboard-configuration | A | A | 2 | 0.0 / 0.0 | GPL-2 (relevé approché) | 1.242~deb13u1 |
| console-setup | A | A | 2 | 9.8 / 0.1 | GPL-2 (relevé approché) | 1.242~deb13u1 |
| ntfs-3g | A | A | 4 | 0.0 / 0.6 | GPL-2+ | 1:2022.10.3-5+deb13u3 |
| exfatprogs | A | A | 4 | 0.4 / 0.2 | GPL-2 (relevé approché) | 1.2.9-1+deb13u1 |
| curl | A | A | 4 | 0.0 / 0.3 | curl | 8.14.1-2+deb13u7 |
| ca-certificates | A | A | 4 | 0.0 / 0.2 | GPL-2 (relevé approché) | 20250419+deb13u1 |

## Commun aux bureaux

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| mesa-vulkan-drivers | A | A | 4 | 83.1 / 18.3 | MIT | 25.0.7-2+deb13u1 |
| va-driver-all | A | A | 4 | 20.9 / 0.0 | Expat | 2.22.0-3 |
| desktop-base | E | E | 8 | 23.1 / 10.6 | GPL-2+ | 13.0.4 |
| xdg-user-dirs | A | A | 4 | 0.4 / 0.1 | GPL-2 (relevé approché) | 0.18-2 |
| xdg-utils | A | A | 4 | 0.0 / 0.1 | Expat | 1.2.1-2 |
| libglib2.0-bin | A | A | 4 | 0.0 / 0.2 | LGPL-2.1+ | 2.84.4-3~deb13u5 |
| libnotify-bin | A | A | 4 | 0.1 / 0.0 | LGPL-2.1 (relevé approché) | 0.8.6-1 |
| at-spi2-core | A | A | 2 | 0.0 / 0.1 | LGPL-2+ | 2.56.2-1+deb13u2 |
| pkexec | A | A | 4 | 0.0 / 0.0 | LGPL-2.0+ and Expat | 126-2 |
| libmtp-runtime | A | A | 4 | 0.1 / 0.0 | LGPL-2+ | 1.1.22-1 |
| usbmuxd | A | A | 4 | 0.1 / 0.0 | GPL-2+ | 1.1.1-6+deb13u1 |
| papirus-icon-theme | A | A | 4 | 191.9 / 38.4 | GPL-3 | 20250501-1 |
| gtk-update-icon-cache | A | A | 4 | 0.0 / 0.1 | LGPL-2+ and LGPL-2.1+ and sun-permissive and lcs-telegraphics-permissi | 4.18.6+ds-2 |
| fonts-noto-core | A | A | 4 | 0.0 / 17.2 | OFL-1.1 | 20201225-2 |
| fonts-inter | A | A | 4 | 21.8 / 7.9 | OFL-1.1 and Apache-2.0 | 4.1+ds-1 |
| network-manager | A | A | 2 | 0.0 / 2.9 | GPL-2+ | 1.52.1-1 |
| network-manager-l10n | A | A | 2 | 8.7 / 2.4 | GPL-2+ | 1.52.1-1 |
| wpasupplicant | A | A | 2 | 4.0 / 1.7 | BSD-3-clause | 2:2.10-24+deb13u2 |
| wireless-regdb | A | A | 2 | 0.0 / 0.0 | ISC | 2026.09.03-1~deb13u1 |
| modemmanager | A | A | 2 | 4.8 / 1.4 | GPL-2.0+ | 1.24.0-1+deb13u1 |
| usb-modeswitch | A | A | 2 | 0.6 / 0.1 | GPL-2+ | 2.6.1-4+b2 |
| mobile-broadband-provider-info | A | A | 2 | 0.0 / 0.1 | public-domain | 20250613-2 |
| dnsmasq-base | A | A | 2 | 0.0 / 0.5 | GPL-2 or GPL-3 | 2.91-1+deb13u2 |
| libnss-mdns | A | A | 4 | 0.1 / 0.0 | LGPL-2+ | 0.15.1-4+b1 |
| pipewire-audio | A | A | 4 | 4.0 / 0.0 | Expat | 1.4.2-1 |
| rtkit | A | A | 4 | 0.1 / 0.0 | GPL-3+ | 0.13-5.1 |
| alsa-ucm-conf | A | A | 4 | 1.4 / 0.2 | BSD-3-clause | 1.2.14-1 |
| cups | A | A | 4 | 13.7 / 0.3 | Apache-2.0-with-GPL2-LGPL2-Exception | 2.4.10-3+deb13u2 |
| cups-browsed | A | A | 4 | 0.4 / 0.1 | GPL-2+ | 1.28.17-6+deb13u1 |
| cups-pk-helper | A | A | 4 | 0.5 / 0.1 | GPL-2+ | 0.2.6-2.1 |
| ipp-usb | A | A | 4 | 6.7 / 2.5 | BSD-2-clause | 0.9.23-2+b7 |
| avahi-daemon | A | A | 4 | 0.0 / 0.1 | GPL/GPL-2/LGPL-2.1 (relevé approché) | 0.8-16 |
| firefox-esr | A | A | 4 | 0.0 / 101.7 | MPL-2.0 | 153.9.0esr-1~deb13u1 |
| firefox-esr-l10n-fr | A | A | 4 | 0.6 / 0.3 | MPL-2.0 | 153.9.0esr-1~deb13u1 |
| gstreamer1.0-libav | A | A | 4 | 0.3 / 0.1 | LGPL-2+ | 1.26.2-1+deb13u1 |
| hunspell-fr | A | A | 4 | 0.0 / 0.0 | MPL-2.0 | 1:7.0-3 |
| flatpak | A | A | 4 | 0.0 / 3.0 | LGPL-2+ and LGPL-2.1+ | 1.16.6-1~deb13u4 |
| python3-yaml | A | A | 4 | 0.0 / 0.2 | non vérifiée | 6.0.2-1+b2 |
| python3-gi | A | A | 4 | 0.0 / 0.3 | LGPL-2.1+ | 3.50.0-4+b1 |
| gir1.2-gtk-3.0 | A | A | 4 | 0.0 / 0.3 | LGPL-2+ and LGPL-2.1+ and Expat | 3.24.49-3 |
| orca | A | A | 2 | 33.4 / 4.3 | LGPL-2.1+ | 48.1-1+deb13u2 |
| speech-dispatcher-espeak-ng | A | A | 2 | 25.4 / 0.0 | GPL-2+ | 0.12.0-5 |
| fonts-noto-color-emoji | A | A | 4 | 11.3 / 9.1 | Apache-2.0 | 2.051-0+deb13u1 |
| fwupd | C | C | 5 | 13.1 / 5.1 | LGPL-2.1-or-later | 2.0.20-1~deb13u1 |
| smartmontools | A | A | 4 | 0.0 / 0.8 | GPL-2+ | 7.4-3 |
| sane-airscan | A | A | 4 | 0.5 / 0.2 | GPL-2+ | 0.99.35-1 |
| bolt | C (A en attendant) | C (A en attendant) | 6 | 0.0 / 0.2 | LGPL-2.1+ | 0.9.8-1 |
| fprintd | C (A en attendant) | C (A en attendant) | 6 | 0.0 / 0.3 | GPL-2+ | 1.94.5-2 |
| libpam-fprintd | C (A en attendant) | C (A en attendant) | 6 | 0.1 / 0.0 | GPL-2+ | 1.94.5-2 |
| iio-sensor-proxy | C (A en attendant) | C (A en attendant) | 6 | 0.1 / 0.0 | GPL-2 | 3.7-3 |
| spice-vdagent | C (A en attendant) | C (A en attendant) | 6 | 0.2 / 0.1 | GPL-3+ | 0.22.1-4.1+deb13u1 |
| open-vm-tools-desktop | C (A en attendant) | C (A en attendant) | 6 | 4.2 / 0.2 | LGPL-2.1 | 2:12.5.0-2+deb13u1 |

## Bureau Plasma

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| plasma-desktop | A | A | 4 | 40.1 / 2.5 | GPL-2.0-or-later | 4:6.3.6-1 |
| kwin-wayland | A | A | 4 | 0.0 / 0.6 | GPL-2.0-or-later | 4:6.3.6-1+deb13u1 |
| sddm | A | A | 4 | 0.0 / 1.0 | GPL-2+ | 0.21.0+git20250502.4fe234b-2 |
| sddm-theme-breeze | A | A | 4 | 0.7 / 0.5 | GPL-2.0-or-later | 4:6.3.6-1 |
| systemsettings | A | A | 4 | 0.0 / 0.4 | GPL-2.0-or-later | 4:6.3.4-2 |
| xserver-xorg | A | A | 4 | 0.0 / 0.1 | GPL (relevé approché) | 1:7.7+24+deb13u1 |
| plasma-nm | A | A | 2 | 15.7 / 4.0 | LGPL-2.1-only_OR_LGPL-3.0-only_OR_LicenseRef-KDE-Accepted-LGPL | 4:6.3.4-2 |
| plasma-pa | A | A | 4 | 2.3 / 0.5 | LGPL-2.1-only OR LGPL-3.0-only OR LicenseRef-KDE-Accepted-LGPL | 4:6.3.4-1 |
| powerdevil | A | A | 4 | 7.2 / 0.4 | GPL-2.0-or-later | 4:6.3.6-1 |
| power-profiles-daemon | A | A | 4 | 0.2 / 0.1 | GPL-3 | 0.30-1.1 |
| bluedevil | A | A | 4 | 23.5 / 0.9 | GPL-2+ | 4:6.3.4-2 |
| kscreen | A | A | 4 | 1.7 / 0.6 | GPL-2+ | 4:6.3.6-1 |
| plasma-systemmonitor | A | A | 4 | 4.5 / 0.7 | GPL-2+3+KDEeV | 6.3.6-1 |
| print-manager | A | A | 4 | 3.5 / 1.0 | GPL-2.0-or-later | 6:6.3.5-1 |
| xdg-desktop-portal-kde | A | A | 4 | 4.6 / 0.7 | LGPL-2+ | 6.3.5-1 |
| libpam-kwallet5 | A | A | 4 | 0.1 / 0.0 | LGPL-2.1-or-later | 6.3.4-1 |
| kio-extras | A | A | 4 | 10.7 / 1.0 | LGPL-2.0-or-later | 4:25.04.3-1 |
| kdegraphics-thumbnailers | A | A | 4 | 0.2 / 0.1 | GPL-2+ | 4:25.04.0-1 |
| kde-config-gtk-style | A | A | 4 | 0.4 / 0.1 | GPL-2.0-only_OR_GPL-3.0-only_OR_LicenseRef-KDE-Accepted-GPL | 4:6.3.4-1 |
| breeze-gtk-theme | A | A | 4 | 1.7 / 0.3 | LGPL-2.1+ | 6.3.4-1 |
| dolphin | A | A | 4 | 15.3 / 1.3 | GPL-2+ | 4:25.04.3-1+deb13u1 |
| konsole | A | A | 4 | 10.4 / 2.4 | GPL-2.0-or-later | 4:25.04.2-1 |
| kate | A | A | 4 | 38.3 / 3.4 | LGPL-2.0-or-later | 4:25.04.3-2 |
| ark | A | A | 4 | 5.8 / 2.1 | GPL-2.0-or-later | 4:25.04.3-1+deb13u1 |
| kde-spectacle | A | A | 4 | 16.6 / 2.5 | LGPL-2+ | 4:6.3.5-2 |
| gwenview | A | A | 4 | 10.3 / 1.9 | GPL-2.0-or-later | 4:25.04.3-1 |
| okular | A | A | 4 | 14.2 / 1.4 | GPL-2.0-or-later | 4:25.04.2-1+deb13u2 |
| haruna | A | A | 4 | 7.6 / 1.0 | GPL-3.0-or-later | 1.4.0-2 |
| plasma-discover | A | A | 4 | 0.0 / 0.9 | GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL | 6.3.6-1 |
| plasma-discover-backend-flatpak | A | A | 4 | 0.7 / 0.3 | GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL | 6.3.6-1 |
| kcalc | A | A | 4 | 3.4 / 1.0 | GPL-2+ | 4:25.04.0-1 |
| partitionmanager | A | A | 4 | 7.2 / 2.9 | GPL-3+ | 24.12.3-1 |
| kinfocenter | A | A | 4 | 3.5 / 1.3 | GPL-2.0-or-later | 4:6.3.6-1 |
| kde-config-flatpak | A | A | 4 | 0.6 / 0.2 | GPL-2.0-or-later | 6.3.4-1 |
| 7zip | A | A | 4 | 0.0 / 2.9 | LGPL-2.1+ | 25.01+dfsg-1~deb13u2 |
| plasma-disks | A | A | 4 | 0.9 / 0.3 | GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL | 6.3.4-1 |
| plasma-thunderbolt | A | A | 4 | 0.7 / 0.2 | GPL-2-3-KDEeV | 6.3.4-1 |
| plasma-discover-backend-fwupd | C | C | 5 | 0.1 / 0.0 | GPL-2.0-only OR GPL-3.0-only OR LicenseRef-KDE-Accepted-GPL | 6.3.6-1 |

## Arsenal

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| guymager | A | A, domaine décochable | 4 | 1.2 / 0.3 | GPL-2 (relevé approché) | 0.8.13-2+b1 |
| ewf-tools | A | A, domaine décochable | 4 | 7.0 / 3.0 | LGPL-3+ | 20140816-1+b1 |
| dc3dd | A | A, domaine décochable | 4 | 0.5 / 0.2 | GPL-3+ | 7.3.1-3 |
| dcfldd | A | A, domaine décochable | 4 | 0.1 / 0.1 | GPL-2+ | 1.9.2-1 |
| gddrescue | A | A, domaine décochable | 4 | 0.5 / 0.2 | GPL-2+ | 1.29-1 |
| ddrescueview | A | A, domaine décochable | 4 | 6.2 / 1.0 | GPL-3.0+ | 0.4.5-2 |
| hashdeep | A | A, domaine décochable | 4 | 1.6 / 0.2 | public-domain | 4.4+git20170824+ds-1 |
| xmount | A | A, domaine décochable | 4 | 0.3 / 0.1 | GPL-3+ | 1.2.0+ds-1+b1 |
| afflib-tools | A | A, domaine décochable | 4 | 0.6 / 0.3 | public-domain | 3.7.21-1 |
| blktrace | A | A, domaine décochable | 4 | 1.1 / 0.7 | GPL-2+ | 1.3.0-0.2 |
| hdparm | A | A, domaine décochable | 4 | 0.0 / 0.1 | hdparm | 9.65+ds-1.1 |
| nvme-cli | A | A, domaine décochable | 4 | 2.1 / 0.9 | GPL-2+ | 2.13-2 |
| sg3-utils | A | A, domaine décochable | 4 | 3.8 / 1.2 | GPL (relevé approché) | 1.48-3~deb13u1 |
| lshw | A | A, domaine décochable | 4 | 1.0 / 0.3 | GPL (relevé approché) | 02.19.git.2021.06.19.996aaad9c7-2.1 |
| dmidecode | A | A, domaine décochable | 4 | 0.0 / 0.1 | GPL-2+ | 3.6-2 |
| ssdeep | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2+ | 2.14.1+git20180629.57fcfff-3+b2 |
| sleuthkit | A | A, domaine décochable | 4 | 14.6 / 0.6 | CPL-1.0 | 4.12.1+dfsg-3 |
| testdisk | A | A, domaine décochable | 4 | 1.5 / 0.6 | GPL-2 (relevé approché) | 7.2-0.1 |
| plaso | A | A, domaine décochable | 4 | 89.9 / 0.0 | Apache-2.0 | 20241006-3 |
| yara | A | A, domaine décochable | 4 | 0.1 / 0.0 | BSD-3-Clause | 4.5.2-1 |
| regripper | A | A, domaine décochable | 4 | 1.5 / 0.3 | Expat | 3.0~git20221205.d588019+dfsg-1.1 |
| reglookup | A | A, domaine décochable | 4 | 0.2 / 0.0 | GPL-3 | 1.0.1+svn296-1 |
| chntpw | A | A, domaine décochable | 4 | 0.5 / 0.3 | GPL-2/LGPL-2.1 (relevé approché) | 140201-1.2 |
| scalpel | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2+ | 1.60+git20240110.6960eb2-1 |
| foremost | A | A, domaine décochable | 4 | 0.1 / 0.0 | public-domain | 1.5.7-11+b2 |
| magicrescue | A | A, domaine décochable | 4 | 3.9 / 0.1 | GPL-2+ | 1.1.10+dfsg-2+b1 |
| recoverjpeg | A | A, domaine décochable | 4 | 0.4 / 0.0 | GPL-2 | 2.6.3-5 |
| rifiuti2 | A | A, domaine décochable | 4 | 0.1 / 0.1 | BSD-3-Clause | 0.8.2-1 |
| ext4magic | A | A, domaine décochable | 4 | 0.2 / 0.1 | GPL-2+ | 0.3.2-15 |
| extundelete | A | A, domaine décochable | 4 | 0.2 / 0.1 | GPL-2 | 0.2.4-3+b2 |
| dislocker | A | A, domaine décochable | 4 | 0.2 / 0.0 | GPL-2+ | 0.7.3+git20240607-3+b1 |
| sqlitebrowser | A | A, domaine décochable | 4 | 8.4 / 3.0 | GPL-3 (relevé approché) | 3.13.0-1+b1 |
| okteta | A | A, domaine décochable | 4 | 98.8 / 0.4 | LGPL-2.1+3+KDEeV | 5:0.26.21-1 |
| pst-utils | A | A, domaine décochable | 4 | 1.6 / 0.1 | GPL-2+ | 0.6.76-1.2 |
| undbx | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-3+ | 0.21-4 |
| apfsprogs | A | A, domaine décochable | 4 | 0.3 / 0.1 | GPL-2-only | 0.2.0-1 |
| mdadm | A | A, domaine décochable | 4 | 1.3 / 0.6 | GPL-2+ | 4.4-11+deb13u1 |
| lvm2 | A | A, domaine décochable | 4 | 7.5 / 1.4 | GPL-2.0 | 2.03.31-2 |
| xfsprogs | A | A, domaine décochable | 4 | 4.3 / 1.7 | GPL-2 | 6.13.0-2+deb13u1 |
| f2fs-tools | A | A, domaine décochable | 4 | 0.6 / 0.3 | GPL-2 | 1.16.0-1.1+b1 |
| libvshadow-utils | A | A, domaine décochable | 4 | 0.4 / 0.2 | LGPL-3.0+ | 20240504-1+b1 |
| libbde-utils | A | A, domaine décochable | 4 | 0.4 / 0.1 | LGPL-3.0+ | 20240502-1+b1 |
| libfsntfs-utils | A | A, domaine décochable | 4 | 1.6 / 0.7 | LGPL-3+ | 20240501-1+b1 |
| libfsapfs-utils | A | A, domaine décochable | 4 | 1.4 / 0.7 | LGPL-3.0+ | 20240429-1+b1 |
| libfvde-utils | A | A, domaine décochable | 4 | 0.5 / 0.2 | LGPL-3.0+ | 20240502-1+b1 |
| libluksde-utils | A | A, domaine décochable | 4 | 0.3 / 0.1 | LGPL-3.0+ | 20240503-1+b1 |
| libesedb-utils | A | A, domaine décochable | 4 | 0.8 / 0.3 | LGPL-3.0+ | 20240420-1 |
| libevtx-utils | A | A, domaine décochable | 4 | 1.6 / 0.6 | LGPL-3.0+ | 20240504-1+b1 |
| libevt-utils | A | A, domaine décochable | 4 | 1.1 / 0.3 | LGPL-3.0+ | 20200926-2 |
| libregf-utils | A | A, domaine décochable | 4 | 1.3 / 0.6 | LGPL-3.0+ | 20240421-1+b1 |
| liblnk-utils | A | A, domaine décochable | 4 | 0.9 / 0.3 | LGPL-3.0+ | 20240423-1 |
| libmsiecf-utils | A | A, domaine décochable | 4 | 0.1 / 0.0 | LGPL-3.0+ | 20181227-3 |
| libvhdi-utils | A | A, domaine décochable | 4 | 0.1 / 0.0 | LGPL-3+ | 20240509-2+b1 |
| libvmdk-utils | A | A, domaine décochable | 4 | 0.1 / 0.0 | LGPL-3+ | 20240510-1+b1 |
| libqcow-utils | A | A, domaine décochable | 4 | 0.1 / 0.1 | LGPL-3.0+ | 20240308-1+b1 |
| libfsxfs-utils | A | A, domaine décochable | 4 | 1.4 / 0.7 | LGPL-3.0+ | 20240501-1+b1 |
| libfsext-utils | A | A, domaine décochable | 4 | 1.4 / 0.7 | LGPL-3.0+ | 20240501-1+b1 |
| libfshfs-utils | A | A, domaine décochable | 4 | 1.4 / 0.7 | LGPL-3.0+ | 20240501-1+b1 |
| libscca-utils | A | A, domaine décochable | 4 | 0.1 / 0.0 | LGPL-3.0+ | 20200717-2 |
| aeskeyfind | A | A, domaine décochable | 4 | 0.0 / 0.0 | BSD-3-clause | 1:1.0-11 |
| rsakeyfind | A | A, domaine décochable | 4 | 0.0 / 0.0 | BSD-3-Clause | 1:1.0-8 |
| lynis | A | A, domaine décochable | 4 | 1.8 / 0.3 | GPL-3+ | 3.1.4-1 |
| unhide | A | A, domaine décochable | 4 | 0.2 / 0.1 | GPL-3+ | 20240510-2 |
| clamav | A | A, domaine décochable | 4 | 43.9 / 7.8 | GPL-2 | 1.4.6+dfsg-1~deb13u1 |
| rkhunter | A | A, domaine décochable | 4 | 1.1 / 0.3 | GPL-2+ | 1.4.6-13 |
| chkrootkit | A | A, domaine décochable | 4 | 1.0 / 0.3 | BSD-2-Clause | 0.58b-5+b8 |
| adb | A | A, domaine décochable | 4 | 0.8 / 0.3 | Apache-2.0 | 1:34.0.5-12 |
| fastboot | A | A, domaine décochable | 4 | 0.7 / 0.2 | Apache-2.0 | 1:34.0.5-12 |
| libimobiledevice-utils | A | A, domaine décochable | 4 | 0.6 / 0.2 | LGPL-2.1+ | 1.3.0+git20250228-2 |
| libplist-utils | A | A, domaine décochable | 4 | 0.0 / 0.0 | LGPL-2.1-or-later | 2.6.0-2+b1 |
| ifuse | A | A, domaine décochable | 4 | 0.1 / 0.0 | LGPL-2.1+ | 1.1.4-2 |
| ideviceinstaller | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2+ | 1.1.1+git20240518-1+b1 |
| apktool | A | A, domaine décochable | 4 | 82.4 / 0.2 | Apache-2.0 | 2.7.0+dfsg-7 |
| androguard | A | A, domaine décochable | 4 | 192.7 / 38.9 | Apache-2.0 | 3.4.0~a1-17 |
| heimdall-flash | A | A, domaine décochable | 4 | 0.2 / 0.1 | Expat | 2.1.0-1 |
| gdb | A | A, domaine décochable | 4 | 0.0 / 4.7 | GPL-3+ | 16.3-1 |
| edb-debugger | A | A, domaine décochable | 4 | 8.9 / 0.5 | GPL-2+ | 1.3.0-2.1+b2 |
| binwalk | A | A, domaine décochable | 4 | 0.7 / 0.0 | Expat | 2.4.3+dfsg1-2+deb13u1 |
| upx-ucl | A | A, domaine décochable | 4 | 2.7 / 0.8 | GPL-2+ with Special Exception for Compressed Executables | 4.2.4-1.1 |
| strace | A | A, domaine décochable | 4 | 3.1 / 1.4 | LGPL-2.1+ | 6.13+ds-1 |
| ltrace | A | A, domaine décochable | 4 | 0.4 / 0.2 | GPL (relevé approché) | 0.7.91~git20230705.8eabf68-4+b1 |
| readpe | A | A, domaine décochable | 4 | 1.4 / 0.3 | GPL-2+ with OpenSSL Exception | 0.84-2 |
| python3-pefile | A | A, domaine décochable | 4 | 0.0 / 0.1 | BSD-3-Clause | 2024.8.26-2.1 |
| python3-capstone | A | A, domaine décochable | 4 | 0.9 / 0.2 | BSD-3-clause | 5.0.7-1~deb13u1 |
| wabt | A | A, domaine décochable | 4 | 24.9 / 4.2 | Apache-2.0 | 1.0.36+dfsg+~cs1.0.36-2 |
| checksec | A | A, domaine décochable | 4 | 0.1 / 0.0 | BSD-3-Clause | 2.6.0-2 |
| nasm | A | A, domaine décochable | 4 | 3.4 / 0.5 | GPL-2 (relevé approché) | 2.16.03-1 |
| patchelf | A | A, domaine décochable | 4 | 0.3 / 0.1 | GPL-3.0+ | 0.18.0-1.4 |
| virt-manager | A | A, domaine décochable | 4 | 20.0 / 0.3 | GPL-2+ | 1:5.0.0-5+deb13u1 |
| qemu-system-x86 | A | A, domaine décochable | 4 | 0.0 / 12.3 | QEMU as a whole is released under the GNU General Public License versi | 1:10.0.13+ds-0+deb13u1 |
| libvirt-daemon-system | A | A, domaine décochable | 4 | 11.0 / 0.0 | LGPL-2.1+ | 11.3.0-3+deb13u3 |
| wireshark | A | A, domaine décochable | 4 | 11.5 / 5.0 | GPL-2+ | 4.4.19-0+deb13u1 |
| tshark | A | A, domaine décochable | 4 | 0.0 / 0.2 | GPL-2+ | 4.4.19-0+deb13u1 |
| tcpdump | A | A, domaine décochable | 4 | 1.4 / 0.5 | non vérifiée | 4.99.5-2 |
| tcpflow | A | A, domaine décochable | 4 | 0.9 / 0.3 | GPL-3 | 1.6.1-3+b1 |
| ngrep | A | A, domaine décochable | 4 | 0.1 / 0.0 | non vérifiée | 1.47+ds1-6 |
| suricata | A | A, domaine décochable | 4 | 29.8 / 3.7 | GPL-2 | 1:7.0.10-1+deb13u4 |
| ettercap-graphical | A | A, domaine décochable | 4 | 13.4 / 0.3 | GPL-2+-with-openssl-exception | 1:0.8.3.1-14 |
| dsniff | A | A, domaine décochable | 4 | 0.5 / 0.2 | BSD-3-Clause | 2.4b1+debian-34 |
| netsniff-ng | A | A, domaine décochable | 4 | 2.2 / 0.8 | GPL-2 | 0.6.9-1 |
| python3-scapy | A | A, domaine décochable | 4 | 0.0 / 2.2 | GPL-2 | 2.6.1+dfsg-1 |
| mtr-tiny | A | A, domaine décochable | 4 | 0.2 / 0.1 | GPL-2+ | 0.95-1.1+b1 |
| traceroute | A | A, domaine décochable | 4 | 0.0 / 0.1 | GPL-2+ | 1:2.1.6-1 |
| whois | A | A, domaine décochable | 4 | 0.4 / 0.1 | GPL-2 (relevé approché) | 5.6.3 |
| bind9-dnsutils | A | A, domaine décochable | 4 | 0.0 / 0.2 | MPL-2.0 and ISC and BSD-2-clause and BSD-3-clause | 1:9.20.30-1~deb13u1 |
| ncat | A | A, domaine décochable | 4 | 0.8 / 0.2 | nmap-GPL-2 | 7.95+dfsg-3 |
| socat | A | A, domaine décochable | 4 | 0.0 / 0.5 | GPL-2 with OpenSSL exception | 1.8.0.3-1+deb13u1 |
| p0f | A | A, domaine décochable | 4 | 0.2 / 0.1 | LGPL-2.1 | 3.09b-4 |
| ssldump | A | A, domaine décochable | 4 | 0.2 / 0.1 | SSLDUMP-LICENSE | 1.9-1 |
| tcpreplay | A | A, domaine décochable | 4 | 2.2 / 0.7 | GPL-3.0+ | 4.5.1-1 |
| proxychains4 | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2 | 4.17-3 |
| torsocks | A | A, domaine décochable | 4 | 0.4 / 0.0 | GPL-2+ | 2.5.0-1+deb13u1 |
| hping3 | A | A, domaine décochable | 4 | 0.3 / 0.1 | GPL-2 | 3.a2.ds2-10.1 |
| fping | A | A, domaine décochable | 4 | 0.1 / 0.0 | BSD-3-Clause-Standford-Variant | 5.1-1 |
| sslsplit | A | A, domaine décochable | 4 | 0.4 / 0.1 | BSD-2-Clause-un | 0.5.5-2.1+b1 |
| nmap | A | A, domaine décochable | 4 | 27.5 / 1.7 | nmap-GPL-2 | 7.95+dfsg-3 |
| ncrack | A | A, domaine décochable | 4 | 1.7 / 0.8 | GPL-2+ with nmap exception | 0.7+debian-6 |
| masscan | A | A, domaine décochable | 4 | 0.5 / 0.3 | AGPL-3 | 2:1.3.2+ds1-2 |
| python3-impacket | A | A, domaine décochable | 4 | 0.0 / 1.5 | Apache | 0.12.0-3 |
| smbclient | A | A, domaine décochable | 4 | 2.4 / 0.6 | GPL-3.0+ | 2:4.22.11+dfsg-0+deb13u3 |
| smbmap | A | A, domaine décochable | 4 | 0.2 / 0.0 | GPL-3 | 1.10.7-1 |
| ldap-utils | A | A, domaine décochable | 4 | 0.8 / 0.3 | OpenLDAP-2.8 | 2.6.10+dfsg-1 |
| arp-scan | A | A, domaine décochable | 4 | 1.6 / 0.5 | GPL-3+ | 1.10.0-2+b1 |
| netdiscover | A | A, domaine décochable | 4 | 3.2 / 0.7 | GPL-3+ | 0.11-3 |
| dnsrecon | A | A, domaine décochable | 4 | 3.0 / 0.6 | GPL-2 | 1.2.0-3 |
| dnsenum | A | A, domaine décochable | 4 | 2.4 / 0.0 | GPL-2+ | 1.3.2-1 |
| fierce | A | A, domaine décochable | 4 | 0.2 / 0.0 | GPL-3 | 1.6.0-1 |
| nbtscan | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2+ | 1.7.2-3 |
| onesixtyone | A | A, domaine décochable | 4 | 0.2 / 0.0 | GPL-2+ | 0.3.4-1 |
| snmp | A | A, domaine décochable | 4 | 8.5 / 0.2 | BSD-LIKE and BSD-3-clause | 5.9.4+dfsg-2+deb13u1 |
| krb5-user | A | A, domaine décochable | 4 | 1.2 / 0.1 | GPL-2 (relevé approché) | 1.21.3-5+deb13u2 |
| freerdp3-x11 | A | A, domaine décochable | 4 | 0.9 / 0.2 | Apache-2.0/LGPL-2.1 (relevé approché) | 3.15.0+dfsg-2.1+deb13u3 |
| remmina | A | A, domaine décochable | 4 | 6.2 / 0.3 | GPL-2+ with SSL exception | 1.4.39+dfsg-1+deb13u1 |
| ike-scan | A | A, domaine décochable | 4 | 4.4 / 1.3 | GPL-3+ with OpenSSL exception | 1.9.5-2 |
| sshuttle | A | A, domaine décochable | 4 | 6.3 / 0.2 | LGPL-2 | 1.3.1-1 |
| rlwrap | A | A, domaine décochable | 4 | 0.3 / 0.1 | GPL-2+ | 0.46.1-1+b1 |
| weevely | A | A, domaine décochable | 4 | 1.5 / 0.2 | GPL-3+ | 4.0.2-1 |
| samdump2 | A | A, domaine décochable | 4 | 0.0 / 0.0 | GPL-2 with OpenSSL exception | 3.0.0-8 |
| swaks | A | A, domaine décochable | 4 | 0.3 / 0.1 | GPL-2 (relevé approché) | 20240103.0-2 |
| sqlmap | A | A, domaine décochable | 4 | 11.2 / 6.4 | GPL-2+-custom | 1.9.6-1 |
| ffuf | A | A, domaine décochable | 4 | 9.6 / 3.6 | MIT | 2.1.0-1+b9 |
| gobuster | A | A, domaine décochable | 4 | 9.5 / 3.3 | Apache-2.0 | 3.6.0-1+b10 |
| dirb | A | A, domaine décochable | 4 | 1.5 / 0.3 | GPL-2+ | 2.22+dfsg-7 |
| dirsearch | A | A, domaine décochable | 4 | 4.9 / 0.1 | GPL-2+ | 0.4.3-1 |
| whatweb | A | A, domaine décochable | 4 | 20.5 / 3.8 | GPL-2.0+ | 0.5.5-1 |
| wfuzz | A | A, domaine décochable | 4 | 1.9 / 0.3 | GPL-2 | 3.1.0-6 |
| wafw00f | A | A, domaine décochable | 4 | 0.3 / 0.1 | BSD-3-clause | 2.3.1-1 |
| sublist3r | A | A, domaine décochable | 4 | 1.9 / 0.7 | GPL-2 | 1.1-4 |
| sslscan | A | A, domaine décochable | 4 | 0.2 / 0.1 | GPL-3.0+ with OpenSSL exception | 2.1.5-1 |
| testssl.sh | A | A, domaine décochable | 4 | 4.0 / 1.3 | GPL-2 | 3.2.1+dfsg-1 |
| cadaver | A | A, domaine décochable | 4 | 0.4 / 0.1 | GPL-2+ | 0.26+dfsg-2 |
| jq | A | A, domaine décochable | 4 | 1.3 / 0.1 | MIT | 1.7.1-6+deb13u4 |
| httpie | A | A, domaine décochable | 4 | 0.8 / 0.1 | BSD-3-clause | 3.2.4-3 |
| postgresql-client | A | A, domaine décochable | 4 | 11.2 / 0.0 | GPL-2+ | 17+278+deb13u1 |
| default-mysql-client | A | A, domaine décochable | 4 | 81.0 / 0.0 | GPL-2 (relevé approché) | 1.1.1 |
| redis-tools | A | A, domaine décochable | 4 | 7.2 / 1.6 | Licensed under your choice of (a) the Redis Source Available License 2 | 5:8.0.2-3+deb13u3 |
| hashcat | A | A, domaine décochable | 4 | 114.7 / 33.6 | Expat | 6.2.6+ds2-1 |
| john | A | A, domaine décochable | 4 | 20.7 / 0.3 | GPL-2 | 1.9.0-2 |
| hydra | A | A, domaine décochable | 4 | 8.9 / 0.3 | AGPL-3.0 with OpenSSL exception | 9.5-3 |
| medusa | A | A, domaine décochable | 4 | 1.2 / 0.3 | GPL-2 | 2.3-2 |
| crunch | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2 | 3.6-3 |
| cewl | A | A, domaine décochable | 4 | 4.5 / 0.0 | CC-BY-SA-2.0 or GPL-3+ | 6.2.1-1 |
| hashid | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-3+ | 3.1.4-5 |
| ophcrack | A | A, domaine décochable | 4 | 0.5 / 0.2 | GPL-2.0+ with OpenSSL exception | 3.8.0-3+b3 |
| fcrackzip | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2 | 1.0-12 |
| pdfcrack | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2+ | 0.20-1 |
| rarcrack | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2+ | 0.2+20240214~413ea3a-1 |
| bruteforce-luks | A | A, domaine décochable | 4 | 0.0 / 0.0 | GPL-3+ | 1.4.0-4 |
| bruteforce-salted-openssl | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-3+ with OpenSSL exception | 1.4.2-4+b1 |
| pocl-opencl-icd | A | A, domaine décochable | 4 | 0.0 / 0.0 | Expat | 6.0-6 |
| mesa-opencl-icd | A | A, domaine décochable | 4 | 0.0 / 32.0 | MIT | 25.0.7-2+deb13u1 |
| aircrack-ng | A | A, domaine décochable | 4 | 0.0 / 1.0 | GPL-2+ | 1:1.7+git20230807.4bf83f1a-2 |
| hcxtools | A | A, domaine décochable | 4 | 0.6 / 0.2 | MIT | 6.3.5-1 |
| hcxdumptool | A | A, domaine décochable | 4 | 0.1 / 0.1 | MIT | 6.3.5-1 |
| bettercap | A | A, domaine décochable | 4 | 30.5 / 9.6 | GPL-3 | 2.33.0-1+deb13u2 |
| reaver | A | A, domaine décochable | 4 | 0.0 / 0.3 | GPL-2 | 1.6.6-2+b1 |
| pixiewps | A | A, domaine décochable | 4 | 0.0 / 0.1 | GPL-3+ | 1.4.2-5 |
| wifite | A | A, domaine décochable | 4 | 2.5 / 1.0 | GPL-2.0 | 2.7.0-3 |
| cowpatty | A | A, domaine décochable | 4 | 0.1 / 0.0 | BSD-3-clause | 4.8-3+b2 |
| bully | A | A, domaine décochable | 4 | 0.7 / 0.1 | GPL-3+ | 1.4.00-2+b1 |
| hostapd | A | A, domaine décochable | 4 | 2.4 / 1.0 | BSD-3-clause | 2:2.10-24+deb13u2 |
| iw | A | A, domaine décochable | 4 | 0.0 / 0.1 | ISC | 6.9-1 |
| btscanner | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2 | 2.1-9 |
| ubertooth | A | A, domaine décochable | 4 | 0.6 / 0.1 | GPL-2+ | 2018.12.R1-5.3 |
| gqrx-sdr | A | A, domaine décochable | 4 | 45.1 / 0.8 | Apache-2.0/GPL-2/GPL-3 (relevé approché) | 2.17.6-2+b2 |
| rtl-sdr | A | A, domaine décochable | 4 | 0.3 / 0.1 | GPL-3+ | 2.0.2-2+b1 |
| rtl-433 | A | A, domaine décochable | 4 | 1.2 / 0.4 | GPL-2+ | 25.02-1+deb13u1 |
| hackrf | A | A, domaine décochable | 4 | 0.2 / 0.1 | GPL-2+ | 2024.02.1-3 |
| inspectrum | A | A, domaine décochable | 4 | 1.6 / 0.1 | GPL-3+ | 0.3.1-1+b1 |
| multimon-ng | A | A, domaine décochable | 4 | 0.1 / 0.1 | GPL-2.0+ | 1.3.1+dfsg-1 |
| mfoc | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2+ | 0.10.7+git20180724-2 |
| mfcuk | A | A, domaine décochable | 4 | 0.1 / 0.0 | GPL-2+ | 0.3.8+git20180720-2 |
| libnfc-bin | A | A, domaine décochable | 4 | 0.2 / 0.1 | LGPL-3 | 1.8.0-3.1+b1 |
| sherlock | A | A, domaine décochable | 4 | 50.7 / 0.0 | Expat | 0.15.0-1 |
| recon-ng | A | A, domaine décochable | 4 | 13.0 / 0.1 | GPL-3+ | 5.1.2-1.2 |
| libimage-exiftool-perl | A | A, domaine décochable | 4 | 0.0 / 7.1 | Artistic or GPL-1+ | 13.25+dfsg-1 |
| exiv2 | A | A, domaine décochable | 4 | 0.4 / 0.2 | GPL-2+ | 0.28.5+dfsg-1 |
| mat2 | A | A, domaine décochable | 4 | 0.3 / 0.1 | LGPL-3+ | 0.13.5-1.2 |
| instaloader | A | A, domaine décochable | 4 | 0.3 / 0.1 | MIT | 4.14.1+ds-1 |
| yt-dlp | A | A, domaine décochable | 4 | 11.9 / 3.0 | public-domain | 2025.04.30-1 |
| gallery-dl | A | A, domaine décochable | 4 | 2.3 / 0.6 | GPL-2.0 | 1.29.7-1 |
| ffmpeg | A | A, domaine décochable | 4 | 2.8 / 1.9 | LGPL-2.1+ | 7:7.1.6-0+deb13u1 |
| imagemagick | A | A, domaine décochable | 4 | 0.0 / 0.0 | ImageMagick | 8:7.1.1.43+dfsg1-1+deb13u15 |
| zbar-tools | A | A, domaine décochable | 4 | 0.4 / 0.0 | LGPL-2.1 (relevé approché) | 0.23.93-8 |
| tesseract-ocr | A | A, domaine décochable | 4 | 0.0 / 1.0 | Apache-2.0 | 5.5.0-1+b1 |
| tesseract-ocr-fra | A | A, domaine décochable | 4 | 1.1 / 0.5 | Apache-2.0 | 1:4.1.0-2 |
| ocrmypdf | A | A, domaine décochable | 4 | 10.5 / 0.2 | MPL-2.0 | 16.7.0+dfsg1-3 |
| steghide | A | A, domaine décochable | 4 | 0.5 / 0.2 | GPL-2+ | 0.5.1-15 |
| stegseek | A | A, domaine décochable | 4 | 0.4 / 0.2 | GPL-2+ | 0.6+git20210910.ff677b9-1 |
| stegsnow | A | A, domaine décochable | 4 | 0.1 / 0.0 | Apache-2.0 | 20130616-8 |
| outguess | A | A, domaine décochable | 4 | 0.2 / 0.1 | BSD-4-Clause | 1:0.4-2 |
| qgis | A | A, domaine décochable | 4 | 713.0 / 4.3 | GPL-2+ | 3.40.6+dfsg-1 |
| josm | A | A, domaine décochable | 4 | 33.8 / 17.3 | GPL-2+ | 0.0.svn19369+dfsg-2 |
| gpsbabel | A | A, domaine décochable | 4 | 2.6 / 1.0 | GPL-2+ | 1.10.0+ds-1 |
| httrack | A | A, domaine décochable | 4 | 0.8 / 0.0 | GPL (relevé approché) | 3.49.6-1 |
| urlwatch | A | A, domaine décochable | 4 | 0.9 / 0.2 | BSD-3-clause | 2.29-1 |
| graphviz | A | A, domaine décochable | 4 | 0.0 / 1.2 | EPL-1.0 | 2.42.4-3 |
| geoip-bin | A | A, domaine décochable | 4 | 0.6 / 0.1 | LGPL-2.1+ | 1.6.12-11.2~deb13u1 |
| mmdb-bin | A | A, domaine décochable | 4 | 0.1 / 0.0 | Apache-2.0 | 1.12.2-1 |
| cherrytree | A | A, domaine décochable | 4 | 14.9 / 4.1 | GPL-3.0+ | 1.2.0+dfsg-1 |
| zim | A | A, domaine décochable | 4 | 5.5 / 1.8 | GPL-2+ | 0.76.3-1 |
| gtkhash | A | A, domaine décochable | 4 | 0.5 / 0.2 | GPL-2+ | 1.5-3 |
| keepassxc | A | A, domaine décochable | 4 | 39.9 / 0.0 | GPL-2 or GPL-3 | 2.7.10+dfsg1-1 |
| flameshot | A | A, domaine décochable | 4 | 3.5 / 1.1 | GPL-3+ | 12.1.0+ds-2 |
| asciinema | A | A, domaine décochable | 4 | 0.2 / 0.1 | GPL-3+ | 2.4.0-1 |
| obs-studio | A | A, domaine décochable | 4 | 27.6 / 7.3 | GPL-2+ | 30.2.3+dfsg-3 |
| pandoc | A | A, domaine décochable | 4 | 199.2 / 36.8 | GPL-2+ | 3.1.11.1+ds-2 |
| weasyprint | A | A, domaine décochable | 4 | 2.2 / 0.3 | BSD-3-clause | 62.3-1 |
| pdfarranger | A | A, domaine décochable | 4 | 0.9 / 0.3 | GPL-3+ | 1.11.1-3 |
| xournalpp | A | A, domaine décochable | 4 | 7.9 / 2.3 | GPL-2+ | 1.2.6-1 |
| libreoffice-writer | A | A, domaine décochable | 4 | 45.8 / 12.2 | MPL-2.0 | 4:26.8.3.1-0+deb13u1 |
| libreoffice-calc | A | A, domaine décochable | 4 | 45.0 / 10.4 | MPL-2.0 | 4:26.8.3.1-0+deb13u1 |
| libreoffice-l10n-fr | A | A, domaine décochable | 4 | 4.5 / 1.1 | MPL-2.0 | 4:26.8.3.1-0+deb13u1 |
| libreoffice-kf6 | A | A, domaine décochable | 4 | 3.0 / 0.1 | MPL-2.0 | 4:26.8.3.1-0+deb13u1 |
| podman | A | A, domaine décochable | 4 | 0.0 / 30.1 | Apache-2.0 | 5.4.2+ds1-2+b2 |
| distrobox | A | A, domaine décochable | 4 | 0.8 / 0.3 | GPL-3.0 | 1.8.1.2-1 |
| bpftool | A | A, domaine décochable | 4 | 1.8 / 1.1 | GPL-2 | 7.8.0+7.3.4-1~bpo13+1 |

## Ajouts

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| maliit-keyboard | A | A | 2 | 254 installés | LGPL-3.0 | simulé sur Den |
| kde-style-breeze-qt5 | A | A | 4 | 0,6 installé | non vérifiée | aspect des applications Qt 5 |

## Outils recompilés (`tools/gulo-tools`)

Taille : Mo installés / Mo de `.deb`, du paquet principal chez Kali, sans ses dépendances.
État au 22 décembre : 14 construits sur 15. Un outil qui ne se compile pas ne peut pas être dans l'ISO.

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| bulk-extractor | A | A, domaine décochable | 4 | non mesuré | Boost-1.0 CPL-1.0 Expat GPL-2+ GPL-3 GPL-3 with Autoconf exception GPL-3+ with OpenSSL exception LGPL-2.1 LGPL-3+ Other Other-evil | construit |
| jadx | A | A, domaine décochable | 4 | 81 / 74.2 | Apache-2.0 | construit |
| radare2 | A | A, domaine décochable | 4 | 4 / 0.3 | Apache-2.0 Beerware BSD-2-clause BSD-3-clause BSD-4-clause BSD_LLVM Expat GPL-2+ GPL-2+ and Beerware GPL-3 GPL-3+ ISC LGPL-2+ LGPL-2.1+ LGPL-3 LGPL-3+ LGPL-3 and BSD-3-clause MIT MPL-1.1 MPL-1.1 or GPL-2+ public-domain RSA-License Unicode Zlib | construit |
| rizin | A | A, domaine décochable | 4 | 0 / 0.1 | Apache-2.0 BSD-2-clause BSD-3-clause CC0-1.0 CC0-1.0 or Apache-2.0 Expat GPL-2 GPL-2+ GPL-3+ ISC LGPL-3 LGPL-3+ public-domain | construit |
| rizin-cutter | A | A, domaine décochable | 4 | 11 / 2.1 | CC0-1.0 CC-BY-SA-3 GPL-3 ISC | construit |
| detect-it-easy | A | A, domaine décochable | 4 | 43 / 10.1 | Expat | construit |
| kismet | A | A, domaine décochable | 4 | 0 / 0.0 | BSD-3-clause BSD-4-clause GPL-2 GPL-2+ ISC MIT MIT-norepr | construit |
| responder | A | A, domaine décochable | 4 | 4 / 0.6 | GPL-2+ GPL-3+ | construit |
| certipy-ad | A | A, domaine décochable | 4 | 1 / 0.1 | Apache-2.0 BSD-2-clause MIT | construit |
| enum4linux-ng | A | A, domaine décochable | 4 | 0 / 0.0 | GPL-3.0+ | construit |
| bloodhound-ce-python | A | A, domaine décochable | 4 | 0 / 0.1 | Expat | construit |
| chisel | A | A, domaine décochable | 4 | 12 / 3.6 | Expat | construit |
| metasploit-framework | A | A, domaine décochable | 4 | 623 / 264.8 | Apache-2.0 Apple Artistic BSD-3-clause BSD-3-clause or Ruby BSD-4-clause GPL-2 GPL-2+ GPL-2+ and Artistic GPL-3+ LGPL-2.1 MIT Public-License Ruby | à recompiler sans les bibliothèques d'Oracle, propriétaires, que demande le paquet de Kali |
| zaproxy | A | A, domaine décochable | 4 | 289 / 228.2 | Apache-2.0 GPL-2+ | construit |
| proxmark3 | A | A, domaine décochable | 4 | 7 / 2.1 | AGPL-3+ Apache-2.0 BSD-2-clause BSD-3-clause Expat GPL-2 GPL-2+ GPL-3+ LGPL-2.1+ LGPL-3+ Other WTFPL-2 WTFPL-2 or Expat | construit |

## Outils pris chez leur éditeur

Versions, adresses et sommes : `packages/catalogue.yaml`. Taille : Mo à télécharger.

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| avml | absent | D | 1 | 8 | MIT | 0.21.0 |
| volatility3 | A | A | 4 | 12 | VSL-1.0 | 2.28.2 |
| velociraptor | absent | D | 1 | 31 | AGPL-3.0 | 0.77.6 |
| hayabusa | absent | D | 1 | 19 | RPL-1.5 | 4.5.2 |
| aleapp | absent | D | 1 | 89 | MIT | 2026.5.1 |
| ileapp | absent | D | 1 | 92 | MIT | 2026.5.1 |
| mvt | absent | D | 1 | 16 | MVT-1.1 | 2026.12.17 |
| capa | absent | D | 1 | 48 | Apache-2.0 | 10.0.0 |
| floss | absent | D | 1 | 44 | Apache-2.0 | 3.2.0 |
| oletools | absent | D | 1 | 7 | BSD-2-Clause | 0.60.2 |
| chainsaw | absent | D | 1 | 4 | GPL-3.0 | 2.18.1 |
| ghidra | absent | D | 1 | 569 | Apache-2.0 | 12.2 |
| netexec | absent | D | 1 | 76 | BSD-2-Clause | 1.5.0 |
| nuclei | absent | D | 1 | 47 | MIT | 3.11.1 |
| httpx | absent | D | 1 | 19 | MIT | 1.13.1 |
| subfinder | absent | D | 1 | 11 | MIT | 2.17.0 |
| feroxbuster | absent | D | 1 | 7 | MIT | 2.14.0 |
| amass | absent | D | 1 | 17 | Apache-2.0 | 5.1.3 |
| maigret | absent | D | 1 | 54 | MIT | 0.6.7 |
| phoneinfoga | absent | D | 1 | 10 | GPL-3.0 | 2.11.0 |
| single-file | absent | D | 1 | 112 | AGPL-3.0 | 2.38.2 |
| autopsy | absent | D, après essai concluant | 1 | 1251 | Apache-2.0 | 4.23.1, hors catalogue |
| SecLists | absent | D | 4, puis plafond | 559 | non vérifiée | hors catalogue : ni programme ni verrou Python |
| WPScan | absent | D | 1 | non mesuré | usage commercial restreint | hors catalogue : même raison |
| nikto | absent | D | 1 | non mesuré | bases non redistribuables | hors catalogue : même raison |
| Zeek | absent | D, après essai concluant | 1 | 13,5 | BSD-3-Clause | 9.0.2, paquet zeek-core du projet, hors catalogue |
| SpiderFoot | absent | D, après essai concluant | 1 | 37 | MIT | code de 2023, paquet de Trace Labs aux dépendances récentes, hors catalogue |
| GHunt | absent | D, après essai concluant | 1 | non mesuré | AGPL-3.0 | 2.3.4, roues PyPI, hors catalogue ; exige d'être connecté à un compte Google |
| Carbon14 | absent | D, après essai concluant | 1 | non mesuré | GPL-3.0 | 1.0.0, roues PyPI, hors catalogue |
| tlosint-maigret | absent | E | 1, doublon | 45 | MIT | 0.6.5 ; maigret 0.6.7 est déjà pris chez son éditeur |
| tlosint-metagoofil | absent | E | 1, abandonné | 4 | GPL-3.0 | projet d'origine archivé le 28 novembre 2026 |
| tlosint-whatsmyname | absent | E | 1, abandonné | 4 | MIT | sa liste de sites vient d'un projet archivé en novembre 2026 ; sherlock et maigret font ce travail |
| tlosint-meta, tlosint-config, dépôt apt.tracelabs.org | absent | E | 1 | non mesuré | GPL-3.0 | aucun dépôt tiers ajouté au système ; tlosint-config change Firefox et le bureau |
| mitmproxy | absent | D, après essai concluant | 1 | 102 | MIT | 12.3.2, archive de l'éditeur, hors catalogue |
| ligolo-ng | absent | D, après essai concluant | 1 | 8 | GPL-3.0 | 0.9.3, archive de l'éditeur, hors catalogue ; sa commande s'appelle « proxy », à renommer |
| BloodHound | absent | D, après essai concluant | 1 | 3, sans ses conteneurs | Apache-2.0 | lanceur bloodhound-cli 0.2.1, hors catalogue ; conteneurs à figer par empreinte |
| evil-winrm-py | absent | D, après essai concluant | 1 | non mesuré | MIT | 1.7.0, roues PyPI, hors catalogue ; à la place d'evil-winrm |
| evil-winrm | absent | E | 1, installation impossible | non mesuré | LGPL-3.0 | 4.1, publié seulement en paquets Ruby (gems) |
| theHarvester | absent | E | 1, installation impossible | non mesuré | GPL-2.0 | 4.11.1, publié seulement en code source ; le paquet PyPI du même nom date de 2019 |
| holehe | absent | E | 1, installation impossible | non mesuré | GPL-3.0 | 1.61 (2022) ; aucune roue publiée, dernier changement en 2024 |
