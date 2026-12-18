# ADR 0006 : installation sur disque

**Statut :** proposé

- **Identifiant EFI `debian`.** Le GRUB signé de Debian ne lit que `EFI/debian`, et le paquet grub
  déduit ce dossier du premier mot de `GRUB_DISTRIBUTOR`. D'où « Debian GulOS » dans le menu :
  un autre nom casserait Secure Boot.
- **`/boot` séparé et en clair (ext4, 1 Go).** Le GRUB de Debian n'ouvre pas LUKS2 avec argon2id. Aucune
  clé n'est placée dans l'initramfs. Conséquence pour la phase 2 : un instantané Btrfs de `/` ne
  contient pas le noyau, donc `gulo rollback` devra traiter `/boot`.
- **Btrfs par défaut**, sous-volumes `@`, `@home`, `@cache`, `@log` ; ext4 au choix.
- **`grub-pc` et `grub-efi-amd64` embarqués en `.deb`**, car ils s'excluent. L'installateur pose
  celui du firmware détecté, sans réseau.
- **Mesa reste celui de trixie dans Kit.** Seuls noyau et firmwares viennent des backports ; Mesa
  récent arrive avec Den et Frenzy.
