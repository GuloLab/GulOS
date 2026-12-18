# Versions relevées le 2026-12-18

Sources : API madison de Debian, fichiers `Release` et `Packages` des dépôts cités.

| Composant | trixie (13.8) | trixie-backports | sid |
|---|---|---|---|
| linux-image-amd64 | 6.12.117 | 7.3.4 | 7.3.9 |
| mesa-vulkan-drivers | 25.0.7 | 26.1.6 | 26.3.2 |
| nvidia-driver | 550.163.01 | 550.163.01 | 550.163.01 |
| gamescope | absent | 3.16.22 (contrib) | 3.16.24 |
| mangohud | 0.7.2 | absent | 0.8.4 |
| wine | 10.0 | absent | non relevé |
| live-build | 20250505+deb13u1 | absent | 20250814 |
| live-boot | 20250815 | absent | non relevé |
| calamares | 3.3.14 | absent | 3.4.3 |
| snapper | 0.10.6 | absent | 0.10.6 |
| distrobox | 1.8.1.2 | absent | 1.8.2.5 |
| tor | 0.4.9.15 | 0.4.9.18 | 0.4.9.18 |
| shim-signed | 1.51 (shim 16.1-2) | absent | 1.51 (shim 16.1-2) |
| sleuthkit | 4.12.1 | absent | 4.15.0 |
| autopsy | 2.24 (ancienne version) | absent | 2.24 |
| ewf-tools | 20140816 | absent | 20140816 |
| guymager | 0.8.13 | absent | non relevé |
| plaso | 20241006 | absent | non relevé |

Noyau retenu (ADR 0003) : celui de trixie-backports, pour toutes les éditions. Option réservée à Frenzy, Ubuntu
26.04 LTS : noyau 7.0.0-48 (base 7.0.14), shim 15.8, modules NVIDIA ouverts signés 620.73.04.

Introuvables sous ces noms : `grub-btrfs`, `scx-scheds`, `volatility3`, `heroic`, `winehq-stable`
(les deux derniers et `scx-scheds` cherchés dans trixie et backports au moins).

Dépôts tiers joignables : Parrot `echo`, Kicksecure `trixie`, Whonix `trixie`,
NVIDIA `debian13` (nvidia-open 620.70.10).
