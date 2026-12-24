# ADR 0006 : installation sur disque

**Statut :** accepté pour l'identifiant EFI (2026-12-18) ; le reste proposé

- **Identifiant EFI `debian`.** Le GRUB signé de Debian ne lit que `EFI/debian`, et le paquet grub
  déduit ce dossier du premier mot de `GRUB_DISTRIBUTOR` : un autre nom casserait Secure Boot. La variable vaut donc
  « Debian GulOS », sauf pendant l'écriture du menu, qui affiche le nom de l'édition (« GulOS Kit »).
  Seule l'option Ubuntu de Frenzy utiliserait `EFI/ubuntu` (`kernels/ubuntu/kernel.conf`).
- **`/boot` séparé et en clair (ext4, 1 Go).** Le GRUB de Debian n'ouvre pas LUKS2 avec argon2id. Aucune
  clé n'est placée dans l'initramfs. Conséquence pour la phase 2 : un instantané Btrfs de `/` ne
  contient pas le noyau, donc `gulo rollback` traite `/boot` à part ([ADR 0010](0010-retour-arriere.md)).
- **Btrfs par défaut**, sous-volumes `@`, `@home`, `@cache`, `@log`, `@srv`, `@snapshots` ; ext4 au choix.
- **`grub-pc` et `grub-efi-amd64` embarqués en `.deb`**, car ils s'excluent. L'installateur pose
  celui du firmware détecté, sans réseau.
- **Mesa reste celui de trixie dans Kit.** Seuls noyau et firmwares viennent des backports ; Mesa
  récent arrive avec Den et Frenzy.
