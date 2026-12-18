# Reprise du développement

État au 18 décembre 2026, phase 1 (base et édition Kit). À lire avec [PROMPT.md](../PROMPT.md) et les [décisions](adr/).

## Préparer un autre PC

1. Windows : `wsl --install -d Debian --no-launch` en administrateur (fait sur un PC Intel sous 26H2, sans redémarrage), puis lancer les commandes avec `wsl -d Debian -u root`. Linux : Debian 13 directement, ou une VM.
2. Cloner le dépôt (privé, compte ShadowMazo).
3. `tools/setup-build-env.sh`, puis `./build.sh kit`. L'ISO arrive dans `out/`. Les ISO ne sont pas dans le dépôt.
4. `tests/boot.sh out/gulos-kit-0.1.0-debian-amd64.iso` vérifie le live en BIOS, UEFI et Secure Boot.
5. `tests/vm.sh` pilote une VM d'installation ; son mode d'emploi s'affiche sans argument. Toutes ses commandes ont été essayées.

- La construction se fait sur ext4, btrfs ou xfs, dans `/srv/gulos-work` par défaut, jamais sous `/mnt/c`.
- Miroir plus rapide, pour la construction seulement : `GULOS_MIRROR=http://debian.proxad.net/debian/ ./build.sh kit`.
- Vérifier `ls /dev/kvm`. Sans KVM, tout fonctionne mais lentement : environ 2 min par démarrage et 13 min par installation.
- KVM absent de WSL sur processeur AMD : bogue de Windows 24H2 (KB5127648, build 26100.9711), corrigé en 25H2 à partir du build 26200.10253.

## Ce qui est vérifié

Sous QEMU avec KVM, sur les ISO du 18 décembre. Celle de 21 h 09 correspond au code de `main` :

| Test | Résultat | ISO |
|---|---|---|
| Live de Kit, noyau Debian (BIOS, UEFI, Secure Boot) | Réussi, 40 s environ, 694 à 711 Mo de RAM | 21 h 09 |
| Installation en clair, en BIOS et en UEFI Secure Boot | Réussie, aucun service en échec, 717 à 737 Mo de RAM au repos (objectif : 700) | 21 h 09 |
| Installation chiffrée (LUKS2) sans réseau, en BIOS et en UEFI Secure Boot | Réussie, 718 à 783 Mo de RAM au repos ; clavier AZERTY au déverrouillage, mauvaise phrase refusée ; démarre aussi après régénération de l'initramfs et avec un firmware vierge | 21 h 09 |
| Menu GRUB du système installé | Nom GulOS, icônes et fond noir au chargement ; conservés après une mise à jour de GRUB | 21 h 09 |
| Mise à jour du noyau, de GRUB et de shim, retrait d'un noyau, retour au noyau précédent par le menu (BIOS et Secure Boot) | Réussis | 20 h 55 |
| Démarrage quand le firmware a perdu son entrée, Secure Boot | Réussi par le chargeur de secours signé | 20 h 55 |
| Habillage | Menu GRUB, chargement, connexion et bureau conformes ; fond sans logo présent dans les réglages du bureau | 19 h 54 |
| Icône du navigateur | Ouvre Firefox en live et hors ligne, puis Brave une fois installé | 19 h 32 |
| Brave au retour du réseau | Installé seul par `gulos-navigateur.service`, au plus 15 min après l'échec précédent | 19 h 32 |

Sous QEMU sans KVM, sur des ISO antérieures :

| Test | Résultat |
|---|---|
| Installation en clair avec réseau, Secure Boot | Réussie, Brave installé et réglages de confidentialité appliqués |
| Noyau Ubuntu, live et installation en clair | Réussis, avant l'ajout de Brave |

## À faire, dans l'ordre

1. Essayer sur du matériel réel : clé USB, Ventoy, carte NVIDIA, Wi-Fi et Bluetooth. L'icône Bluetooth n'apparaît que si un adaptateur est présent ; cela n'a été vérifié qu'avec un adaptateur virtuel.

Limites connues :

- Brave contacte `variations.brave.com` à chaque lancement. C'est voulu : le bloquer retirerait aussi des arrêts d'urgence et des protections ([ADR 0008](adr/0008-navigateur.md)).
- Sous Secure Boot, GRUB ne charge pas les polices du thème et affiche la sienne.
- La demande de phrase secrète est en anglais et affiche l'identifiant technique du disque.
- « Advanced options for… » et « UEFI Firmware Settings » restent en anglais dans le menu du système installé.
- Les installations faites avec une ISO antérieure à 20 h 55 ne sont pas corrigées : chargeur de secours refusé par Secure Boot, et panique possible après le retrait du noyau d'origine. Les réinstaller.

## Décisions en attente

- **Noyau :** recommandation, Debian pour Kit et les éditions générales, Ubuntu en option pour Frenzy. Le shim d'Ubuntu n'est signé que par l'autorité Microsoft de 2011, celui de Debian par celles de 2011 et 2023. Voir [ADR 0003](adr/0003-fraicheur-materielle.md). Une fois validée, mettre à jour les ADR 0003, 0004 et 0006 et `versions.md`.
- **Licences :** redistribution des binaires de Canonical et de Brave dans une ISO publique non établie. Voir [licenses.md](licenses.md).

## Règles du projet

- Aucune télémétrie, aucun paquet superflu : seul ce qui est demandé entre dans l'image (`packages/interdits.txt`, `tools/check-image.sh`).
- Brave par défaut partout, sauf Ghost (Tor Browser). Choix des applications à l'installation ou au premier lancement ; packs logiques pour les live.
- Ordre des éditions : Kit, Den, Frenzy, Hunter, Ghost, Master, puis Burrow. Un prompt spécialisé par édition dans [prompts/](prompts/).
- Habillage : `branding/scripts/generate_branding.py` régénère tout `branding/` (Python avec `numpy` et `pillow`). Ne pas committer pendant qu'il tourne.
