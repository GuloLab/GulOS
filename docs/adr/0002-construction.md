# ADR 0002 : construction par live-build dans WSL2

**Statut :** proposé

**Décision.** `live-build` dans une distribution WSL2 Debian 13, dossier de travail sur ext4.

**Pourquoi.** live-build gère Secure Boot (`--uefi-secure-boot`), BIOS et UEFI. WSL2 évite Docker
et donne accès à KVM par virtualisation imbriquée (à confirmer après installation).

**État de la machine (2026-12-18).** Threadripper PRO 5945WX, 128 Go de RAM, 434 Go libres sur C:,
3,4 To sur E:. Virtualisation activée. WSL2, Docker et QEMU sont absents : **rien n'est
constructible aujourd'hui.** L'installation de WSL demande les droits administrateur.

**Limite.** Le dépôt peut rester sur P:, mais pas la construction : NTFS ne conserve ni
propriétaires, ni périphériques, ni droits Unix. `tools/check-env.sh` le refuse.

**Alternative.** Une VM Debian 13 sous Hyper-V : plus lourde, utile si KVM échoue dans WSL2.
