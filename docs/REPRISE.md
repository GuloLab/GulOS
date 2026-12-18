# Reprise du développement

État au 18 décembre 2026, phase 1 (base et édition Kit). À lire avec [PROMPT.md](../PROMPT.md) et les [décisions](adr/).

## Préparer un autre PC

1. Windows : installer WSL2 avec Debian 13. Linux : Debian 13 directement, ou une VM.
2. Cloner le dépôt (privé, compte ShadowMazo).
3. `tools/setup-build-env.sh`, puis `./build.sh kit`. L'ISO arrive dans `out/`. Les ISO ne sont pas dans le dépôt.
4. `tests/boot.sh out/gulos-kit-0.1.0-debian-amd64.iso` vérifie le live en BIOS, UEFI et Secure Boot.
5. `tests/vm.sh` pilote une VM d'installation ; son mode d'emploi s'affiche sans argument. Il réunit les scripts utilisés jusqu'ici ; seuls `start`, `act` et `stop` ont été essayés sous cette forme.

- La construction se fait sur ext4, btrfs ou xfs, dans `/srv/gulos-work` par défaut, jamais sous `/mnt/c`.
- Miroir plus rapide, pour la construction seulement : `GULOS_MIRROR=http://debian.proxad.net/debian/ ./build.sh kit`.
- Vérifier `ls /dev/kvm`. Sans KVM, tout fonctionne mais lentement : environ 2 min par démarrage et 13 min par installation.
- KVM absent de WSL sur processeur AMD : bogue de Windows 24H2 (KB5127648, build 26100.9711), corrigé en 25H2 à partir du build 26200.10253.

## Ce qui est vérifié, sous QEMU sans KVM

| Test | Résultat |
|---|---|
| Live de Kit avec Brave, noyau Debian (BIOS, UEFI, Secure Boot) | Réussi, 710 à 735 Mo de RAM |
| Installation en clair avec réseau, Secure Boot | Réussie, compte administrateur, aucun service en échec, 1 029 Mo de RAM |
| Brave Origin | Installé pendant l'installation, navigateur par défaut, réglages de confidentialité appliqués |
| Installation chiffrée (LUKS) | Réussie, sur une ISO antérieure à Brave |
| Noyau Ubuntu, live et installation en clair | Réussis, sur une ISO antérieure à Brave |

L'ISO testée date du 18 décembre à 12 h 58. Elle ne contient ni l'habillage « Lames d'Obsidienne & Aurore Boréale », ni le fond d'écran sans logo : **aucun des deux n'a encore été construit ni testé dans une ISO.**

## À faire, dans l'ordre

1. **Corriger l'icône du navigateur dans le panneau : elle n'ouvre rien.** `x-www-browser` fonctionne depuis un terminal. Piste non vérifiée : `NoDisplay=true` dans `editions/kit/config/includes.chroot/usr/share/applications/gulos-navigateur.desktop`.
2. Reconstruire Kit et contrôler le nouvel habillage : menu GRUB du live et du système installé, chargement, connexion, bureau. Vérifier que le fond sans logo apparaît dans les réglages du bureau.
3. Installer sans réseau : Firefox doit rester utilisable, puis `gulos-navigateur.service` doit installer Brave au retour du réseau.
4. Installer en BIOS, puis tester une mise à jour du noyau, de GRUB et de shim, et le retour au noyau précédent.
5. Réduire la RAM du système installé (objectif 700 Mo). `blueman-applet` et `nm-applet` prennent environ 100 Mo chacun.
6. Limiter `variations.brave.com`, que Brave contacte au premier lancement.
7. Essayer sur du matériel réel : clé USB, Ventoy, carte NVIDIA.

## Décisions en attente

- **Noyau :** recommandation, Debian pour Kit et les éditions générales, Ubuntu en option pour Frenzy. Le shim d'Ubuntu n'est signé que par l'autorité Microsoft de 2011, celui de Debian par celles de 2011 et 2023. Voir [ADR 0003](adr/0003-fraicheur-materielle.md). Une fois validée, mettre à jour les ADR 0003, 0004 et 0006 et `versions.md`.
- **Licences :** redistribution des binaires de Canonical et de Brave dans une ISO publique non établie. Voir [licenses.md](licenses.md).

## Règles du projet

- Aucune télémétrie, aucun paquet superflu : seul ce qui est demandé entre dans l'image (`packages/interdits.txt`, `tools/check-image.sh`).
- Brave par défaut partout, sauf Ghost (Tor Browser). Choix des applications à l'installation ou au premier lancement ; packs logiques pour les live.
- Ordre des éditions : Kit, Den, Frenzy, Hunter, Ghost, Master, puis Burrow. Un prompt spécialisé par édition dans [prompts/](prompts/).
- Habillage : `branding/scripts/generate_branding.py` régénère tout `branding/`. Ne pas committer pendant qu'il tourne.
