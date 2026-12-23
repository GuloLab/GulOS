# Burrow : niveau de chaque paquet demandé

Validé le 22 décembre 2026. Lettres, règles et réserves : [README](README.md).

Taille : Mo installés / Mo de `.deb`, dépendances propres comprises. Preuve : version de l'arbre de construction du 22 décembre.

## Ajouts et déplacements

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| Images des services (Immich) | C | D, empreinte figée | 8 | non mesuré | non vérifiée | docs/burrow.md |

## Socle

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| live-boot | A | retiré après installation | 2 | 0.2 / 0.0 | GPL-3+ | 1:20250815~deb13u1 |
| live-config | A | retiré après installation | 2 | 0.1 / 0.0 | GPL-3+ | 11.0.5 |
| live-config-systemd | A | retiré après installation | 2 | 0.0 / 0.0 | GPL-3+ | 11.0.5 |
| live-tools | A | retiré après installation | 2 | 0.1 / 0.0 | GPL-3+ | 1:20240525 |
| user-setup | A | retiré après installation | 2 | 0.3 / 0.1 | GPL-2 (relevé approché) | 1.107 |
| sudo | A | A | 4 | 0.0 / 0.0 | ISC | 1.9.16p2-3+deb13u8 |
| calamares | A | retiré après installation | 2 | 123.1 / 25.7 | GPL-3+ | 3.3.14-1 |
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
| qt6-svg-plugins | A | A | 2 | 0.1 / 0.0 | LGPL-3 or GPL-2 | 6.8.2-3 |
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
| libnss-systemd | A | A | 4 | 0.0 / 0.0 | LGPL-2.1+ | 257.13-1~deb13u1 |
| bash-completion | A | A | 4 | 2.0 / 0.3 | GPL-2+ | 1:2.16.0-7 |
| zip | A | A | 4 | 0.6 / 0.2 | non vérifiée | 3.0-15+deb13u1 |
| unzip | A | A | 4 | 0.4 / 0.2 | non vérifiée | 6.0-29+deb13u1 |
| locales | A | A | 2 | 21.0 / 4.7 | LGPL-2.1+ | 2.41-12+deb13u6 |
| keyboard-configuration | A | A | 2 | 0.0 / 0.0 | GPL-2 (relevé approché) | 1.242~deb13u1 |
| console-setup | A | A | 2 | 9.8 / 6.7 | GPL-2 (relevé approché) | 1.242~deb13u1 |
| ntfs-3g | A | A | 4 | 2.0 / 0.6 | GPL-2+ | 1:2022.10.3-5+deb13u3 |
| exfatprogs | A | A | 4 | 0.4 / 0.1 | GPL-2 (relevé approché) | 1.2.9-1+deb13u1 |
| curl | A | A | 4 | 1.5 / 0.7 | curl | 8.14.1-2+deb13u7 |
| ca-certificates | A | A | 4 | 0.4 / 0.2 | GPL-2 (relevé approché) | 20250419+deb13u1 |

## Burrow

| Élément | Live | Installation | Règle | Taille | Licence | Preuve |
|---|---|---|---|---|---|---|
| cockpit | A | A | 4 | 13.1 / 5.4 | LGPL-2.1-or-later | 337-1+deb13u2 |
| cockpit-storaged | A | A | 4 | 8.2 / 2.7 | LGPL-2.1-or-later | 337-1+deb13u2 |
| cockpit-networkmanager | A | A | 4 | 0.9 / 0.9 | LGPL-2.1-or-later | 337-1+deb13u2 |
| cockpit-podman | A | A | 4 | 0.6 / 0.6 | LGPL-2.1 | 108-1 |
| cockpit-files | A | A | 4 | 0.4 / 0.4 | LGPL-2.1-or-later | 46-1~bpo13+1 |
| network-manager | A | A | 2 | 0.0 / 0.0 | GPL-2+ | 1.52.1-1 |
| polkitd | A | A | 4 | 0.7 / 0.2 | LGPL-2.0+ and Expat | 126-2 |
| dbus-user-session | A | A | 4 | 0.0 / 0.0 | GPL-2+ or AFL-2.1, and Expat and Tcl-BSDish | 1.16.6-0+deb13u1 |
| libpam-systemd | A | A | 4 | 0.0 / 0.0 | LGPL-2.1+ | 257.13-1~deb13u1 |
| podman | A | A | 4 | 0.0 / 0.0 | Apache-2.0 | 5.4.2+ds1-2+b2 |
| crun | A | A | 4 | 0.0 / 0.0 | GPL-2+ | 1.21-1 |
| netavark | A | A | 4 | 0.0 / 0.0 | Apache-2.0 | 1.14.0-2 |
| aardvark-dns | A | A | 4 | 2.8 / 0.8 | Apache-2.0 | 1.14.0-3 |
| passt | A | A | 4 | 0.7 / 0.2 | GPL-2+ | 0.0~git20250503.587980c-2+deb13u1 |
| uidmap | A | A | 4 | 0.3 / 0.2 | BSD-3-clause | 1:4.17.5-0+deb13u1 |
| catatonit | A | A | 4 | 0.8 / 0.3 | GPL-2+ | 0.2.1-2+b14 |
| restic | A | A | 4 | 24.8 / 8.1 | BSD-2-clause | 0.18.0-1+b4 |
| smartmontools | A | A | 4 | 2.4 / 0.6 | GPL-2+ | 7.4-3 |
| nut-client | C (A en attendant) | C (A en attendant) | 6 | 1.5 / 1.0 | GPL/GPL-2/GPL-3 (relevé approché) | 2.8.1-5+deb13u1 |
| wireguard-tools | A | A | 4 | 0.3 / 0.1 | GPL-2 | 1.0.20210914-3 |
| libpam-google-authenticator | A | A | 4 | 0.2 / 0.1 | Apache-2.0 (relevé approché) | 20191231-2.1 |
| libpam-u2f | A | A | 4 | 0.4 / 0.1 | BSD-2-clause | 1.4.0-1 |
| samba | B (A en attendant) | B (A en attendant) | 7 | 39.3 / 9.4 | GPL-3.0+ | 2:4.22.11+dfsg-0+deb13u3 |
| cage | A | A | 4 | 10.3 / 5.0 | Expat | 0.2.0-2 |
| qt6-wayland | A | A | 4 | 3.7 / 0.7 | LGPL-3 or GPL-2 | 6.8.2-4 |
| firefox-esr | A | A | 4 | 377.9 / 91.6 | MPL-2.0 | 153.9.0esr-1~deb13u1 |
| fonts-dejavu-core | A | A | 4 | 0.0 / 0.0 | bitstream-vera | 2.37-8 |
| fonts-inter | A | A | 4 | 21.8 / 4.6 | OFL-1.1 and Apache-2.0 | 4.1+ds-1 |
| fonts-dejavu-mono | A | A | 4 | 1.3 / non mesuré | bitstream-vera | 2.37-8 |
| xkb-data | A | A | 4 | 0.0 / 0.0 | non vérifiée | 2.42-1 |
