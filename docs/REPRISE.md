# Reprise du développement

État au 22 décembre 2026 : les sept éditions (Kit, Den, Frenzy, Hunter, Ghost, Master, Burrow) se construisent et passent leurs essais en machine virtuelle ; la clé live de Master réunit Kit, Den, Frenzy, Hunter et Ghost. Rien n'est encore essayé sur du matériel réel. À lire avec [PROMPT.md](../PROMPT.md) et les [décisions](adr/).

## Préparer un autre PC

1. Windows : `wsl --install -d Debian --no-launch` en administrateur (fait sur un PC Intel sous 26H2, sans redémarrage), puis lancer les commandes avec `wsl -d Debian -u root`. Linux : Debian 13 directement, ou une VM.
2. Cloner le dépôt `GuloLab/GulOS` (privé ; ShadowMazo y est collaborateur).
3. `tools/setup-build-env.sh`, puis `./build.sh kit`. L'ISO arrive dans `out/`. Les ISO ne sont pas dans le dépôt.
4. `tests/boot.sh out/gulos-kit-0.1.0-debian-amd64.iso` vérifie le live en BIOS, UEFI et Secure Boot.
5. `tests/vm.sh` pilote une VM d'installation ; son mode d'emploi s'affiche sans argument. Toutes ses commandes ont été essayées.
6. Clé de Master : `./build.sh` des cinq éditions, puis `tools/master-assemble <dossier> kit=… den=… frenzy=… hunter=… ghost=…` ([master.md](master.md)). Un dossier déjà utilisé avec d'autres ISO est refusé : le vider.
7. Sous Windows, `tests/virtualbox.ps1 -Iso <iso>` refait les vérifications de `boot.sh` sous VirtualBox (BIOS, UEFI, Secure Boot).

- La construction se fait sur ext4, btrfs ou xfs, dans `/srv/gulos-work` par défaut, jamais sous `/mnt/c`.
- Miroir plus rapide, pour la construction seulement : `GULOS_MIRROR=http://debian.proxad.net/debian/ ./build.sh kit`.
- Vérifier `ls /dev/kvm`. Sans KVM, tout fonctionne mais lentement : environ 2 min par démarrage et 13 min par installation.
- KVM absent de WSL sur processeur AMD : bogue de Windows 24H2 (KB5127648, build 26100.9711), corrigé en 25H2 à partir du build 26200.10253.

## ISO finales du 22 décembre

Construites depuis main (acb1c32, fonds d'écran multi-résolutions compris), en zstd 19 :

| ISO | Taille |
|---|---|
| Kit | 1 798 Mio |
| Den | 2 231 Mio |
| Frenzy | 2 258 Mio |
| Hunter | 3 384 Mio |
| Ghost | 1 816 Mio |
| Burrow | 1 472 Mio |
| Master (installation, profils) | 3 541 Mio |
| Clé de Master (5 éditions en couches) | 5 863 Mio, contre 11 486 Mio pour les ISO séparées |

| Test | Résultat |
|---|---|
| `tests/boot.sh` sur les 7 ISO (BIOS, UEFI, Secure Boot, sous QEMU) | 25 vérifications sur 25 pour chacune, aucun service en échec |
| Clé de Master : `master-boot.sh` (5 éditions × 3 firmwares) | 125 vérifications sur 125 |
| Clé de Master : `master-garde.sh`, `master-bloqueur.sh` | 4 sur 4 ; bloqueur actif dans Hunter seulement, disque témoin intact |
| Clé de Master : `master-installation.sh` | Kit installé depuis les couches de la clé, aucun service en échec |
| Clé de Master : assemblage | chaque empilement comparé fichier par fichier à l'ISO de son édition : aucune différence |
| Master installé : `master-profils.sh` | 44 vérifications : comptes Den, Frenzy et Hunter séparés (dossiers en 0700, hors sudo), polkit refuse aux profils les volumes des autres comptes |
| VirtualBox 7.2 sous Windows (`tests/virtualbox.ps1`, mêmes vérifications que `boot.sh`) | Kit, Frenzy, Hunter, Burrow et Master : BIOS, UEFI et Secure Boot réussis. Den : BIOS bloqué une fois, machine chargée, puis réussi 2 fois sur 2 au repos. Ghost : USBGuard échouait sans contrôleur USB, corrigé en chargeant `usbcore` au démarrage , puis BIOS, UEFI et Secure Boot réussis sans service en échec. Les blocages restants (Den en BIOS, Ghost et Kit en Secure Boot) sont intermittents : ils surviennent quand la machine est chargée, avec VirtualBox passant par Hyper-V. |

Frenzy : Mesa 26.1.6 des rétroportages, `preempt=full`, NTSYNC et GameMode, mises à jour retenues pendant une partie. Den : Kup réglé d'avance, Vorta sans publicité pour BorgBase ; Vorta et Kup s'installent depuis le catalogue.

## Essais antérieurs (18 au 20 décembre)

Sous QEMU avec KVM, sur les ISO des 18 et 19 décembre. Les ISO de 12 h et 12 h 50 sont celles des couches de bureau (entre les deux, seule la sélection dans Thunar change) ; celle de Kit à 1 h 44 les précède :

| Test | Résultat | ISO |
|---|---|---|
| Live de Kit, noyau Debian (BIOS, UEFI, Secure Boot) | Réussi, 40 s environ, 688 à 702 Mo de RAM | 1 h 44 |
| Installation en clair, en BIOS et en UEFI Secure Boot | Réussie, aucun service en échec, 742 à 744 Mo de RAM au repos (objectif : 700) | 1 h 44 |
| Installation chiffrée (LUKS2) sans réseau, en BIOS et en UEFI Secure Boot | Réussie, 718 à 783 Mo de RAM au repos ; clavier AZERTY au déverrouillage, mauvaise phrase refusée ; démarre aussi après régénération de l'initramfs et avec un firmware vierge | 21 h 09 ; refaite sous Secure Boot à 0 h 22 |
| Menu GRUB du système installé | Nom GulOS, icônes et fond noir au chargement ; conservés après une mise à jour de GRUB | 21 h 09 |
| Mise à jour du noyau, de GRUB et de shim, retrait d'un noyau, retour au noyau précédent par le menu (BIOS et Secure Boot) | Réussis | 20 h 55 |
| Démarrage quand le firmware a perdu son entrée, Secure Boot | Réussi par le chargeur de secours signé | 20 h 55 |
| Kit avec les couches de bureau : live (BIOS, UEFI, Secure Boot), installation sans réseau en BIOS et Secure Boot | Réussi, aucun service en échec ; 716 à 725 Mo de RAM en live, 720 à 754 Mo installé (735 Mo en ligne, Brave présent) ; mêmes paquets qu'avant, moins `hunspell-en-us` | live 18 h 07 ; installation en ligne 12 h 50, les autres 12 h |
| Den sous Plasma, construction d'essai : live (trois firmwares), installation Secure Boot | Réussi, aucun service en échec ; 1 265 à 1 280 Mo en live, 1 269 Mo installé, Brave présent | live 18 h 07 ; installation 13 h 08 |
| Ghost sous GNOME, construction d'essai : live (trois firmwares), installation Secure Boot | Réussi, aucun service en échec ; 1 119 à 1 238 Mo en live, 1 134 Mo installé, Brave présent et en tête du dock | live 18 h 07 ; installation 13 h 08, dock corrigé ensuite en VM |
| `gulo update` puis `gulo rollback`, dans un Den installé sous Secure Boot | Réussis : le paquet mis à jour revient à sa version d'avant | 18 h 32 |
| Den installé, noyau et bibliothèque C supprimés, puis retour par le menu de démarrage : disque chiffré sous Secure Boot, et BIOS | Réussis ; dossier personnel conservé, aucun service en échec | 19 h 05 |
| Live de Kit, Den et Ghost avec `gulo` (BIOS, UEFI, Secure Boot) | Réussis : 726 à 766, 1 225 à 1 275 et 1 176 à 1 185 Mo de RAM | 19 h 05 |
| Couleurs des 6 éditions sous Xfce, Plasma et GNOME, en clair et en sombre | 36 combinaisons vues à l'écran (fichiers, menu), et 18 écrans de connexion | 12 h |
| Thèmes clair et sombre de Kit | Connexion, menus, fichiers, terminal, logithèque, Firefox et installateur suivent la palette ; bascule par le bouton de la barre, conservée après redémarrage | 1 h 44 |
| Habillage | Carcajou entier en grand, première tête en petit ; menu GRUB, chargement, installateur, connexion et bureau conformes | 0 h 22 |
| Icône du navigateur | Ouvre Firefox en live et hors ligne, puis Brave une fois installé | 19 h 32 |
| Brave au retour du réseau | Installé seul par `gulos-navigateur.service`, au plus 15 min après l'échec précédent | 19 h 32 |

Nouvelles listes de paquets de Kit et Den ([prompts/06-paquets.md](prompts/06-paquets.md)), nouvelles planches et `gulo setup`, ISO de 20 h 34 et 21 h 07 (la seconde ajoute seulement l'ouverture des photos HEIC sous Kit) :

| Test | Résultat |
|---|---|
| Live de Kit, Den et Ghost (BIOS, UEFI, Secure Boot) | Réussi, aucun service en échec ; 697 à 728, 1 268 à 1 288 et 1 042 à 1 116 Mo de RAM |
| Installation des trois éditions sous Secure Boot, en ligne | Réussie, aucun service en échec ; Kit 783 Mo de RAM à l'ouverture de session (objectif : 700), Den 1 323, Ghost 1 007 |
| PDF, photo HEIC, vidéo H.265, émojis, système exFAT | Réussis sur les trois éditions, sans `gstreamer1.0-plugins-bad` |
| Lecteur d'écran | Orca parle en français sur les trois bureaux (son enregistré dans la VM) ; la lecture d'une fenêtre n'a pas été essayée |
| Evince et Disques aux couleurs de GulOS | Réussi ; il manquait au thème la variante `gtk-dark.css` que cherche libhandy |
| `gulo setup` | Essayé dans Den : Kup, Timekpr et Signal installés ; fenêtre vue aussi sous Kit |
| Logo et nom agrandis dans GRUB, icône de l'édition comme image de compte | Vus sur les trois éditions installées |

Frenzy et Den, ISO du 20 décembre à 1 h 09 ; les installations viennent de celles de la veille au soir, où seul Lutris diffère :

| Test | Résultat |
|---|---|
| Live de Frenzy (BIOS, UEFI, Secure Boot) | Réussi, aucun service en échec ; 1 242 à 1 309 Mo de RAM ; 1 533 paquets, ISO de 2,34 Go |
| Installation de Frenzy sous Secure Boot, en ligne | Réussie en 165 s, aucun service en échec, 1 330 Mo de RAM ; gamescope, MangoHud 32 bits et Steam présents |
| Steam | S'installe et s'ouvre jusqu'à l'écran de connexion ; aucun jeu lancé |
| Pack Jeu par `gulo setup` | Les neuf applications s'installent et s'ouvrent ; aucun jeu lancé. gamescope refuse la carte graphique de la VM : à essayer sur un vrai PC |
| `gulo-bench` | 30 passes complètes en live ; chiffres sans valeur en VM |
| Écran noir au démarrage de Plasma | Corrigé : 10 démarrages bloqués sur 172 sans le correctif, 0 sur 201 avec |
| Den corrigé : live (trois firmwares), installation Secure Boot, écran de connexion sans toucher au clavier | Réussis |
| Hunter, test bloquant du bloqueur d'écriture : live, puis installé chiffré sous Secure Boot | Réussi : 423 essais conformes sur 423 dans chaque cas, 27 disques témoins virtuels intacts ([hunter.md](hunter.md)) |

Sous QEMU sans KVM, sur des ISO antérieures :

| Test | Résultat |
|---|---|
| Installation en clair avec réseau, Secure Boot | Réussie, Brave installé et réglages de confidentialité appliqués |
| Noyau Ubuntu, live et installation en clair | Réussis, avant l'ajout de Brave |

## À faire, dans l'ordre

1. Matériel réel, depuis une clé USB (et Ventoy) : vraie carte graphique (gamescope, Steam et Wine avec un vrai jeu, NVIDIA), Wi-Fi, Bluetooth, empreinte, Thunderbolt, scanner. Mesurer la référence de `gulo-bench` pour Frenzy ([frenzy.md](frenzy.md)).
2. Den : essai réel d'une sauvegarde et de sa restauration avec Kup, puis Vorta ([den.md](den.md)).
3. Ghost : essai avec un vrai compte VPN par le responsable du projet, selon la procédure du [prompt 31](prompts/31-ghost-vpn-destruction.md) ([ghost.md](ghost.md)).
4. Rejouer sur les ISO finales ce qui ne l'a pas été : suites de Ghost (`tests/ghost*.sh`) et de Burrow, installations chiffrée (LUKS) et en BIOS, démarrage `toram`.
5. Hunter : rejouer `tests/bloqueur.sh` après tout changement du noyau, d'udev ou du bloqueur ([hunter.md](hunter.md)).

Limites connues :

- Brave contacte `variations.brave.com` à chaque lancement. C'est voulu : le bloquer retirerait aussi des arrêts d'urgence et des protections ([ADR 0008](adr/0008-navigateur.md)).
- Sous Secure Boot, GRUB ne charge pas les polices du thème et affiche la sienne.
- La demande de phrase secrète est en anglais et affiche l'identifiant technique du disque.
- « Advanced options for… » et « UEFI Firmware Settings » restent en anglais dans le menu du système installé.
- Konsole prend le mode courant à son lancement : une fenêtre déjà ouverte garde ses couleurs. La zone de texte des éditeurs GTK 4 garde ses couleurs neutres.
- Dans l'installateur, la taille des partitions est peu lisible sous leur nom : Calamares l'écrit en gris fixe. Le résumé la répète en clair.
- « Toggle log » (installateur) et « Open Terminal Here » (Thunar) restent en anglais.
- `tests/vm.sh install` et `login` ne connaissent que l'écran de Xfce : sous Plasma et GNOME, cliquer avec `act`.
- Les installations faites avec une ISO antérieure à 20 h 55 ne sont pas corrigées : chargeur de secours refusé par Secure Boot, et panique possible après le retrait du noyau d'origine. Les réinstaller.
- `fwupd` ne cherche rien de lui-même (crochet `0540-firmwares`) : la recherche se lance depuis la logithèque de Den ou par `fwupdmgr refresh`. Aucune mise à jour de micrologiciel n'a été essayée.
- Haruna (Den) a affiché un quadrillage noir sur une vidéo, en VM sans carte graphique : à revoir sur du matériel réel.
- Le pare-feu refuse toute connexion entrante sauf mDNS : KDE Connect (catalogue de Den) ne peut sans doute pas être joint. Non essayé ; ouvrir un port demande une décision.
- Plasma et Frenzy installés avant le 19 décembre à 22 h 48 : écran noir possible au démarrage, qu'un changement de console (Ctrl+Alt+F2 puis F1) débloque. Corrigé par `sddm.service.d/gulos.conf`.
- Archives RAR : aucune solution retenue. Den n'a pas de clavier visuel.
- Sous VirtualBox, le menu GRUB affiche une boîte noire à la place du texte des entrées ; le démarrage se fait quand même. Sur un PC où tourne WSL2, VirtualBox passe par Hyper-V et devient lent : machine chargée (construction, autre VM, copie), des démarrages restent bloqués sur l'animation de démarrage, processeurs occupés, plus de 10 minutes (Den en BIOS, Kit et Ghost sous Secure Boot). Non reproduit machine au repos.
- `gulo profile` et l'interface graphique de `gulo` ne sont pas écrits. Les installations antérieures à `gulo` n'ont pas de sous-volume `@snapshots` : les réinstaller.

## Décisions en attente

- **Hunter :** dépôt `gulo-tools` pour les outils absents de Debian.
- **Ghost :** un mainteneur nommé. Sans lui, Ghost ne se publie pas.
- **Den :** Mesa des rétroportages, comme Frenzy ? L'[ADR 0003](adr/0003-fraicheur-materielle.md) le dit seulement proposé.
- **Master :** les profils Den, Frenzy et Hunter prennent le mot de passe du compte créé à l'installation. Imposer un changement à la première connexion si plusieurs personnes s'en servent ?
- **Second bureau sur un système installé :** proposition dans l'[ADR 0009](adr/0009-bureaux-et-couleurs.md), rien n'est écrit.
- **Licences :** redistribution des binaires de Canonical et de Brave dans une ISO publique non établie. Voir [licenses.md](licenses.md).

## Règles du projet

- Aucune télémétrie, aucun paquet superflu : seul ce qui est demandé entre dans l'image (`packages/interdits.txt`, `tools/check-image.sh`).
- Brave par défaut partout, sauf Ghost (Tor Browser). Choix des applications à l'installation ou au premier lancement ; packs logiques pour les live.
- Ordre des éditions : Kit, Den, Frenzy, Hunter, Ghost, Master, puis Burrow. Un prompt spécialisé par édition dans [prompts/](prompts/).
- Bureaux et couleurs : une couche par bureau dans `desktops/`, une seule source de couleurs ([ADR 0009](adr/0009-bureaux-et-couleurs.md)).
- Habillage : `branding/scripts/generate_branding.py` régénère tout `branding/` (Python avec `numpy` et `pillow`). Ne pas committer pendant qu'il tourne.
