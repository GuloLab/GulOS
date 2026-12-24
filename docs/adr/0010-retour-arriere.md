# ADR 0010 : instantanés et retour arrière

**Statut :** accepté (2026-12-19)

**Décision.** `snapper` prend les instantanés, `gulo` y ajoute `/boot`, le retour arrière et l'entrée du menu de
démarrage. Réservé aux installations en Btrfs, choix par défaut de l'installateur.

- **Quand.** Le paquet Debian de `snapper` encadre déjà chaque opération d'APT, donc aussi la logithèque et les
  mises à jour automatiques. Pas d'instantané horaire ni au démarrage. Les dix derniers sont gardés.
- **`/boot`.** Il est sur une partition à part ([ADR 0006](0006-installation.md)). Avant chaque instantané, `gulo`
  le recopie dans `/var/lib/gulos/boot` : chaque état contient ainsi le noyau qui va avec ses modules.
- **Retour.** Une copie de l'instantané prend la place de `@` par un échange atomique. L'état quitté devient un
  instantané : le retour s'annule de la même façon. `@home`, `@srv` (données des services de Burrow), `@log` et `@cache` ne changent pas.
- **Système qui ne démarre plus.** `/boot/gulos` garde le noyau du dernier démarrage réussi. Le menu « Revenir à un
  état précédent » le lance, et l'initramfs fait le retour depuis l'instantané choisi, avant tout démarrage du
  système. Les noyaux restent ceux que Debian signe : rien ne change pour Secure Boot.
  La racine reste montée pendant le retour, sinon Debian referme le disque chiffré.
- **Programme d'amorçage.** Ni la partition EFI ni les modules de GRUB ne reviennent en arrière : ils doivent
  rester de la même version l'un que l'autre.
- **Mises à jour automatiques.** Elles sont en pause 7 jours après un retour, sinon celle de la nuit referait ce qui
  vient d'être annulé. `gulo doctor` le signale ; `gulo update` les relance.

**Écarté.** `snapper rollback` change le sous-volume par défaut, que `rootflags=subvol=@` ignore. `grub-btrfs`
n'est pas dans Debian et lit les noyaux dans l'instantané, ce que GRUB ne peut pas faire sur un disque chiffré.

**Limites.** Les bases de données et les applications Flatpak communes à tous les comptes (`/var/lib`) reviennent
en arrière avec le système. Un instantané n'est pas une sauvegarde : il disparaît avec le disque.
