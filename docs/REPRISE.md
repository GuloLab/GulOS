# Reprise du développement

État au 18 décembre 2026, phase 1 (base et édition Kit). À lire avec [PROMPT.md](../PROMPT.md) et les [décisions](adr/).

## Préparer un autre PC

1. Windows : `wsl --install -d Debian --no-launch` en administrateur (fait sur un PC Intel sous 26H2, sans redémarrage), puis lancer les commandes avec `wsl -d Debian -u root`. Linux : Debian 13 directement, ou une VM.
2. Cloner le dépôt (privé, compte ShadowMazo).
3. `tools/setup-build-env.sh`, puis `./build.sh kit`. L'ISO arrive dans `out/`. Les ISO ne sont pas dans le dépôt.
4. `tests/boot.sh out/gulos-kit-0.1.0-debian-amd64.iso` vérifie le live en BIOS, UEFI et Secure Boot.
5. `tests/vm.sh` pilote une VM d'installation ; son mode d'emploi s'affiche sans argument. Toutes ses commandes ont été essayées, sauf `install` avec `luks`.

- La construction se fait sur ext4, btrfs ou xfs, dans `/srv/gulos-work` par défaut, jamais sous `/mnt/c`.
- Miroir plus rapide, pour la construction seulement : `GULOS_MIRROR=http://debian.proxad.net/debian/ ./build.sh kit`.
- Vérifier `ls /dev/kvm`. Sans KVM, tout fonctionne mais lentement : environ 2 min par démarrage et 13 min par installation.
- KVM absent de WSL sur processeur AMD : bogue de Windows 24H2 (KB5127648, build 26100.9711), corrigé en 25H2 à partir du build 26200.10253.

## Ce qui est vérifié

Sous QEMU avec KVM, sur l'ISO du 18 décembre à 19 h 54 ou, si c'est précisé, sur celle de 19 h 32 :

| Test | Résultat |
|---|---|
| Live de Kit, noyau Debian (BIOS, UEFI, Secure Boot) | Réussi, 40 s environ, 1 031 à 1 048 Mo de RAM |
| Installation en clair sans réseau, Secure Boot | Réussie, aucun service en échec, 1 130 Mo de RAM |
| Icône du navigateur | Ouvre Firefox en live et hors ligne, puis Brave une fois installé (ISO de 19 h 32) |
| Brave au retour du réseau | Installé seul par `gulos-navigateur.service`, à l'essai suivant, au plus 15 min après l'échec précédent (ISO de 19 h 32) |
| Habillage | Menu GRUB, chargement, connexion et bureau conformes ; fond sans logo présent dans les réglages du bureau |

Sous QEMU sans KVM, sur des ISO antérieures :

| Test | Résultat |
|---|---|
| Installation en clair avec réseau, Secure Boot | Réussie, Brave installé et réglages de confidentialité appliqués |
| Installation chiffrée (LUKS) | Réussie, avant l'ajout de Brave |
| Noyau Ubuntu, live et installation en clair | Réussis, avant l'ajout de Brave |

## À faire, dans l'ordre

1. Installer en BIOS, puis tester une mise à jour du noyau, de GRUB et de shim, et le retour au noyau précédent. `tests/vm.sh` ne démarre qu'en UEFI : lui ajouter un mode BIOS.
2. Réduire la RAM (objectif 700 Mo). `blueman-applet` et `nm-applet` occupent environ 100 Mo chacun. Comprendre aussi pourquoi le live dépasse 1 Go, alors que les mesures sans KVM donnaient 710 à 735 Mo.
3. Finir GRUB sur le système installé : il s'affiche « Debian GulOS GNU/Linux », les options avancées et le micrologiciel UEFI n'ont pas d'icône, et le fond de Debian apparaît pendant le chargement du noyau.
4. Limiter `variations.brave.com`, que Brave contacte au premier lancement.
5. Essayer sur du matériel réel : clé USB, Ventoy, carte NVIDIA.

Limite connue : sous Secure Boot, GRUB ne charge pas les polices du thème et affiche la sienne.

## Décisions en attente

- **Noyau :** recommandation, Debian pour Kit et les éditions générales, Ubuntu en option pour Frenzy. Le shim d'Ubuntu n'est signé que par l'autorité Microsoft de 2011, celui de Debian par celles de 2011 et 2023. Voir [ADR 0003](adr/0003-fraicheur-materielle.md). Une fois validée, mettre à jour les ADR 0003, 0004 et 0006 et `versions.md`.
- **Licences :** redistribution des binaires de Canonical et de Brave dans une ISO publique non établie. Voir [licenses.md](licenses.md).

## Règles du projet

- Aucune télémétrie, aucun paquet superflu : seul ce qui est demandé entre dans l'image (`packages/interdits.txt`, `tools/check-image.sh`).
- Brave par défaut partout, sauf Ghost (Tor Browser). Choix des applications à l'installation ou au premier lancement ; packs logiques pour les live.
- Ordre des éditions : Kit, Den, Frenzy, Hunter, Ghost, Master, puis Burrow. Un prompt spécialisé par édition dans [prompts/](prompts/).
- Habillage : `branding/scripts/generate_branding.py` régénère tout `branding/` (Python avec `numpy` et `pillow`). Ne pas committer pendant qu'il tourne.
