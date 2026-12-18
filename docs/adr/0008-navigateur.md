# ADR 0008 : navigateur par défaut

**Statut :** accepté (2026-12-18), pour toutes les éditions sauf Ghost

**Décision.** Brave Origin, installé depuis le dépôt APT officiel de Brave. Firefox ESR reste dans l'ISO pour
le live et les installations sans réseau.

**Pourquoi Origin.** Version officielle sans Rewards, Wallet, Leo, VPN ni News, gratuite sous Linux.

**Pourquoi pas dans l'ISO.** Les conditions de Brave n'autorisent pas clairement la redistribution du binaire.
À revoir si Brave donne un accord écrit.

**Fonctionnement.**
- L'installateur lance `/usr/lib/gulos/install-browser`, avec 5 minutes au plus par téléchargement.
- En cas d'échec, l'installation continue et `gulos-navigateur.service` réessaie après le démarrage, toutes les
  15 minutes. Une fois Brave installé, le service ne fait plus rien : désinstaller Brave est définitif.
- Le dépôt Brave est épinglé : seuls `brave-origin` et `brave-keyring` peuvent en venir.
- Brave devient le navigateur par défaut dès qu'il est présent, Firefox l'est avant.
- Statistiques et services annexes sont coupés dans `/etc/brave/policies/`. Les suggestions de recherche
  le sont aussi, mais l'utilisateur peut les rétablir.

**Clé du dépôt.** Copie de `brave-browser-archive-keyring.gpg` du 2026-12-18, qui a validé la signature de
l'index. Empreinte utilisée : `DBF1 A116 C220 B8C7 164F 9823 0686 B784 2003 8257`.

**À vérifier dans une ISO.** Les règles appliquées (`brave://policy`), les connexions au démarrage et le message
de premier lancement d'Origin.
