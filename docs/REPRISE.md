# Reprise du développement

État au 2 janvier 2027 : les sept éditions (Kit, Den, Frenzy, Hunter, Ghost, Master, Burrow) se construisent et passent leurs essais en machine virtuelle ; la clé live de Master réunit Kit, Den, Frenzy, Hunter et Ghost. Rien n'est encore essayé sur du matériel réel. À lire avec [PROMPT.md](../PROMPT.md) et les [décisions](adr/).

## Préparer un autre PC

1. Windows : `wsl --install -d Debian --no-launch` en administrateur (fait sur un PC Intel sous 26H2, sans redémarrage), puis lancer les commandes avec `wsl -d Debian -u root`. Linux : Debian 13 directement, ou une VM.
2. Cloner le dépôt `GuloLab/GulOS` (public).
3. `tools/setup-build-env.sh`, puis `./build.sh kit`. L'ISO arrive dans `out/`. Les ISO ne sont pas dans le dépôt.
4. `tests/boot.sh out/gulos-kit-0.1.0-debian-amd64.iso` vérifie le live en BIOS, UEFI et Secure Boot.
5. `tests/vm.sh` pilote une VM d'installation ; son mode d'emploi s'affiche sans argument. Toutes ses commandes ont été essayées.
6. Clé de Master : `./build.sh` des cinq éditions, puis `tools/master-assemble <dossier> kit=… den=… frenzy=… hunter=… ghost=…` ([master.md](master.md)). Un dossier déjà utilisé avec d'autres ISO est refusé : le vider.
7. Sous Windows, `tests/virtualbox.ps1 -Iso <iso>` refait les vérifications de `boot.sh` sous VirtualBox (BIOS, UEFI, Secure Boot).

- La construction se fait sur ext4, btrfs ou xfs, dans `/srv/gulos-work` par défaut, jamais sous `/mnt/c`.
- Miroir plus rapide, pour la construction seulement : `GULOS_MIRROR=http://debian.proxad.net/debian/ ./build.sh kit`.
- Vérifier `ls /dev/kvm`. Sans KVM, tout fonctionne mais lentement : environ 2 min par démarrage et 13 min par installation.
- KVM absent de WSL sur processeur AMD : bogue de Windows 24H2 (KB5127648, build 26100.9711), corrigé en 25H2 à partir du build 26200.10253.

## ISO finales du 22 décembre (soir)

Refaites depuis le classement ISO ou téléchargement ([niveaux/](niveaux/README.md)), en zstd 19, blocs de 1 Mio, un seul initrd :

| ISO | Taille | Avant (matin) | Paquets |
|---|---|---|---|
| Kit | 1 424 Mio | 1 798 | 1 152 |
| Den | 1 967 Mio | 2 231 | 1 577 |
| Frenzy (pilote libre seul, sans NVIDIA) | 1 939 Mio | 2 258 | 1 566 |
| Hunter | 3 361 Mio | 3 384 | 2 785 |
| Ghost (images Whonix et trousse comprises ; refait le 23, plafond 5 Go) | 3 887 Mio | 1 816 | 1 230 |
| Burrow | 1 207 Mio | 1 472 | 740 |
| Master (installation, profils) | 3 524 Mio | 3 541 | 2 935 |
| Clé de Master (5 éditions en couches ; refaite le 23 avec ce Ghost) | 7 305 Mio, contre 12 579 pour les ISO séparées | 5 863 | – |

Sessions live : compte `GulOS`, mot de passe égal au nom de l'édition en minuscules (`kit`, `den`, `frenzy`, `hunter`, `ghost`, `burrow`, `master`).

Sous QEMU avec KVM :

| Test | Résultat |
|---|---|
| Contenu des 7 ISO : chaque fichier de paquet comparé à sa somme MD5 | Conforme ; seuls écarts, les fichiers que GulOS remplace exprès |
| `tests/boot.sh` sur les 7 ISO (BIOS, UEFI, Secure Boot) | Réussi, aucun service en échec |
| Installation en clair (UEFI et BIOS) et chiffrée (LUKS2) de Kit, Den, Frenzy, Hunter et Master | Réussies, aucun service en échec. Ghost, en UEFI seulement : en clair 13 min, chiffrée 11 min 30, aucun paquet réseau émis. Depuis le 31 décembre, l'installateur saute le vide des images de Whonix : chiffrée, environ 2 min au lieu de 6 sur le même PC ; dans l'ISO depuis le 2 janvier 2027 |
| RAM à l'ouverture de session | Installé : Kit 686 Mo (objectif : 700), Den 1 263 à 1 371, Frenzy 1 395 à 1 430, Hunter 1 238 à 1 336 ; en live : Ghost 826 à 838, Burrow 504 à 515 |
| Affichage minimal au menu de démarrage | Bureau atteint et aucun service en échec sur Kit, Den, Frenzy, Hunter et Master |
| Burrow : installateur parlé, services (`burrow.sh`), garde et restauration sur une autre machine (`garde.sh`) | Réussis |
| Master installé : `master-profils.sh` | 44 vérifications sur 44 |
| Hunter : bloqueur d'écriture en live et installé, dossier d'enquête, espaces, outils | Bloqueur : 423 essais sur 423 en live, puis autant une fois installé ; dossier d'enquête 23 sur 23 ; espaces 9 sur 9 ; `gulo arsenal doctor`, 17 outils sur 17. Passés sur l'ISO d'avant le correctif de l'affichage minimal, dont le noyau, udev et le bloqueur sont identiques |
| Clé de Master : assemblage | 789 834 fichiers comparés aux ISO des éditions, aucune différence |
| Clé de Master : `master-boot.sh`, `master-garde.sh`, `master-installation.sh`, `master-bloqueur.sh` | Démarrage : 5 éditions, 3 modes chacune, 155 vérifications sur 155 ; garde 4 sur 4 ; Kit installé depuis la clé ; bloqueur actif dans Hunter seulement, disque témoin intact |
| Ghost : suites de `tests/ghost.sh` | Sur l'ISO du 23, installée en clair : défaut 92 sur 92, hôte 40, trousse 17, WireGuard 15, VPN 123, MTU 9, OnionShare 108, tous conformes, 0 fuite ; le témoin voit bien la fuite provoquée. Modes : 60 sur 61 au premier passage (page de vérification de Tor sans réponse par un pont, un seul essai, cause non relevée), puis 61 sur 61 sans rien changer ; 0 fuite aux deux. L'essai fait depuis trois tentatives et note l'erreur de chacune : 61 sur 61, à la première tentative. Vraie construction de la trousse par Tor : 14 sur 14, sur le Ghost du 22 avec le `gulo-ghost` du 23 |
| Ghost installé chiffré : urgence, mot de passe de destruction, coupure de courant | 58 essais sur 58, 3 sur 3, 3 sur 3 |

**Refaites le 24 décembre : Burrow, Hunter, Master et la clé de Master** (données des services de Burrow à part du système, horloge et dossiers
reçus dans Hunter, rapport d'enquête de Master). Essais rejoués sur ces ISO, aucun échec : `boot.sh` ; Burrow : `burrow.sh`, `garde.sh`, `donnees.sh`,
`accueil.sh` (37 sur 37) ; Hunter : bloqueur 423 sur 423 en live, dossier d'enquête 30 sur 30, espaces 9 sur 9, `horloge.sh` ; Master : 47 sur 47 ;
clé : 789 835 fichiers comparés, démarrage 155 sur 155, garde 4 sur 4, Kit installé, bloqueur actif dans Hunter seulement. Ne pas lancer plus de quatre
VM pendant une construction : une installation pilotée à la souris a alors manqué un clic.

**Refaites le 2 janvier 2027 : Ghost, Hunter et la clé de Master**, avec la révision 5 du paquet. Les cinq autres ISO restent celles du 30 décembre.
Aucun échec : Ghost et Hunter démarrés en BIOS, UEFI et Secure Boot ; Ghost installé chiffré, suite principale 93, hôte 44, urgence 58, destruction 3,
trousse 19, VPN 123, ponts et modes réseau 61, 0 fuite ; Hunter installé sous Secure Boot, bloqueur 429 sur 429 en live puis installé, dossiers 42 sur 42, espaces 41 sur 41,
Metasploit ; clé, 155 au démarrage, garde 4 sur 4, bloqueur actif dans Hunter seulement, et installation des cinq éditions depuis la clé ([master.md](master.md)).

**Refaites le 30 décembre : les sept ISO et la clé de Master**, publiées, avec la clé de signature et le dépôt des mises à jour. Aucun échec :
`boot.sh` sur les sept ; installation de Kit, Den, Frenzy et Hunter sous Secure Boot ; Hunter, bloqueur 429 sur 429 en live puis installé, dossiers
42 sur 42, espaces 41 sur 41 ; Ghost installé chiffré, urgence 58, destruction 3, hôte 44, trousse 19, 0 fuite ; Burrow, garde 41 sur 41 et 22 sur 22,
données 39 sur 39, page d'accueil 41 sur 41 ; Master, 49 vérifications ; clé, 155 au démarrage, garde 4 sur 4, bloqueur actif dans Hunter seulement.
Si le dépôt des mises à jour disparaît, Brave et `gulo update` continuent à partir de la révision 2 du paquet (`0.1.0-2`, [ADR 0012](adr/0012-depot-gulos.md)). Ces ISO portent la révision 1, qui s'arrête : ne jamais retirer la version `depot`.
`tests/bloqueur.sh` compte désormais la carte SD ; `CHIFFRE=1` lance toute suite de Ghost sur un disque chiffré.

VirtualBox (`tests/virtualbox.ps1`) n'a pas été rejoué sur ces ISO. Sur celles du matin, les sept démarraient en BIOS, UEFI et Secure Boot, avec des blocages intermittents quand la machine était chargée.

« Affichage minimal » restait figé sur l'animation de démarrage dans les éditions sous Plasma (10 démarrages d'essai sur 10 avec `tests/vm.sh`). Plymouth laissait la console en mode graphique, le noyau refusait d'en changer et Xorg attendait sans fin. `sddm.service.d/gulos.conf` remet la console en mode texte avant SDDM. Den, Frenzy, Hunter, Master et la clé ont été refaits avec ce correctif.

### Mémoire abîmée pendant la construction

Le 22 décembre, des données ont changé en mémoire sur le PC de construction : panique du noyau de WSL, fichiers mal extraits, deux octets remplacés par `08 00` dans la copie en cache d'une ISO intacte sur le disque, et une passerelle Whonix dont le noyau s'est arrêté 16 s après son démarrage (`__kmalloc_node`, pointeur illisible). La cause n'est pas établie. WSL (6.18.58) et ses VM imbriquées sont suspects, sans preuve ; Windows n'a signalé aucune erreur de mémoire, mais MemTest86 n'a pas été passé. En attendant :

- relire tout fichier à livrer directement sur le disque (`dd iflag=direct … | sha256sum`), aucune VM de Ghost en marche ;
- ne pas assembler la clé pendant une suite de Ghost : une copie de `whonix.squashfs` y a été abîmée, puis refaite ;
- une suite de Ghost rouge parce qu'une passerelle ne répond pas : lire son écran dans le journal de l'essai (« INFO écran de la passerelle »), puis rejouer la suite ;
- sous WSL, couper l'échange (`swapoff -a`) et le déplacement de pages (`vm.compaction_proactiveness=0`, `transparent_hugepage/defrag=never`, `khugepaged` à l'arrêt) avant les suites de Ghost.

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

1. Matériel réel, depuis une clé USB (et Ventoy), avec la [fiche d'essai](essai-pc.md) : vraie carte graphique (gamescope, Steam et Wine avec un vrai jeu, NVIDIA), Wi-Fi, Bluetooth, empreinte, Thunderbolt, scanner. Mesurer la référence de `gulo-bench` pour Frenzy ([frenzy.md](frenzy.md)).
2. Ghost : essai avec un vrai compte VPN par le responsable du projet, selon la procédure du [prompt 31](prompts/31-ghost-vpn-destruction.md) ([ghost.md](ghost.md)).
3. À la prochaine reconstruction : dans Hunter et Master, `gulo-arsenal doctor` trouve aussi `john` et `mkfs.ext4` et dit « retiré » pour un outil parti avec son domaine (dans les ISO du 22 décembre, lancer `gulo arsenal doctor`, et lire « ÉCHEC » comme « absent » pour ces outils-là) ; `outil-editeur` annonce maintenant une coupure de réseau pour ce qu'elle est (corrigé dans les sources et dans les ISO de Den, Frenzy, Hunter, Ghost, Master et de la clé ; celles de Kit et Burrow parlent encore d'une somme fausse, sans rien installer). Refuser aussi, dans `tools/gulo-tools/construire`, un index Kali ou Parrot périmé. `gulo-bloodhound` vouvoie alors que le reste de GulOS tutoie.
4. Metasploit se recompile sans Oracle et marche dans Hunter ([hunter.md](hunter.md)) ; il est dans l'ISO depuis le 2 janvier 2027. Autres outils de Hunter pas encore proposés : [11-hunter-logiciels.md](prompts/11-hunter-logiciels.md).
5. Hunter : rejouer `tests/bloqueur.sh` après tout changement du noyau, d'udev ou du bloqueur ([hunter.md](hunter.md)).
6. Phase 7, publication ([publication.md](publication.md)) : l'inventaire, les sommes et la signature ont leur outil, et chaque demande de fusion passe des contrôles automatiques. La clé de signature et le dépôt des mises à jour sont en service depuis le 30 décembre 2026. Restent la construction automatique des ISO et la reconstruction comparée.

Limites connues :

- **Mises à jour de GulOS** : elles viennent d'un dépôt signé ([ADR 0012](adr/0012-depot-gulos.md)), que seules les ISO du 30 décembre 2026 et après connaissent ([plus anciennes](reparer.md#6-gulos-installé-avant-le-30-décembre-2026)). L'installateur, la marque et ce que produisent les crochets de construction restent ceux de l'ISO.
- **Frenzy, promis et pas écrits :** session Salon, `gulo game`, `gulo-game-check` et `gulo-gpu`. Ils attendent du matériel réel. Pas de pilote NVIDIA non plus, seulement le pilote libre ([frenzy.md](frenzy.md)).
- **Den, promis et pas écrits :** l'assistant de reprise depuis Windows et le choix de la disposition du bureau au premier lancement. La reprise se fait à la main ([den.md](den.md#venir-de-windows)).
- Ghost réserve 2 Go à l'hôte : 1 identité dans 8 Go de RAM, 4 dans 16 Go, 9 dans 32 Go. Il n'y a pas d'affichage minimal ([ghost.md](ghost.md)).
- Brave contacte `variations.brave.com` à chaque lancement. C'est voulu : le bloquer retirerait aussi des arrêts d'urgence et des protections ([ADR 0008](adr/0008-navigateur.md)).
- Sous Secure Boot, GRUB ne charge pas les polices du thème et affiche la sienne.
- Plasma, en sombre : dans les ISO de Den, de Frenzy et de Master, du 30 décembre, les icônes des catégories du menu et une partie de celles de la barre sont gris foncé, peu lisibles. Corrigé à partir de la révision 3 du paquet.
- Konsole prend le mode courant à son lancement : une fenêtre déjà ouverte garde ses couleurs. La zone de texte des éditeurs GTK 4 garde ses couleurs neutres.
- Dans l'installateur, la taille des partitions est peu lisible sous leur nom : Calamares l'écrit en gris fixe. Le résumé la répète en clair.
- « Toggle log » (installateur) reste en anglais. Le menu de démarrage, la demande de phrase secrète et l'action de Thunar sont en français à partir de la révision 3 du paquet (`tests/traductions.sh`) ; les ISO du 30 décembre les ont encore en anglais.
- `tests/vm.sh install` connaît Xfce et Plasma ; `login` ouvre aussi Den, Frenzy, Hunter et Master. Sous GNOME (Ghost), cliquer avec `act`.
- Les installations faites avec une ISO antérieure à 20 h 55 ne sont pas corrigées : chargeur de secours refusé par Secure Boot, et panique possible après le retrait du noyau d'origine. Les réinstaller.
- Mémoire : Kit s'installe et tourne avec 2 Go et un disque de 16 Go (essayé le 27 décembre). Avec 1 Go, le live s'arrête sur une panique du noyau (`Initramfs unpacking failed`) ; l'installateur refuse sous 1,7 Go (`requiredRam` de `welcome.conf`). Les autres éditions n'ont pas été essayées sous 4 Go.
- Réseau : tout ce que GulOS contacte est dans [reseau.md](reseau.md). La capture de 24 heures demandée par le [socle](prompts/00-socle.md) est faite sur Ghost, en Tor direct : 23 h 46 au repos jusqu'au 1er janvier 2027, 0 fuite sur 43 392 paquets ([ghost.md](ghost.md)). Elle n'est pas faite sur les autres éditions.
- `fwupd` ne cherche rien de lui-même (crochet `0540-firmwares`) : la recherche se lance depuis la logithèque de Den ou par `fwupdmgr refresh`. Aucune mise à jour de micrologiciel n'a été essayée.
- Haruna (Den) a affiché un quadrillage noir sur une vidéo, en VM sans carte graphique : à revoir sur du matériel réel.
- Le pare-feu refuse toute connexion entrante sauf mDNS : KDE Connect (catalogue de Den) ne peut sans doute pas être joint. Non essayé ; ouvrir un port demande une décision.
- Plasma et Frenzy installés avant le 19 décembre à 22 h 48 : écran noir possible au démarrage, qu'un changement de console (Ctrl+Alt+F2 puis F1) débloque. Corrigé par `sddm.service.d/gulos.conf`.
- Archives RAR : « Archives RAR (unar) » dans « Compléter GulOS », pas dans les ISO. Clavier visuel : Maliit est livré sous Plasma, à activer dans les réglages du clavier virtuel.
- Sous VirtualBox, le menu GRUB affiche une boîte noire à la place du texte des entrées ; le démarrage se fait quand même. Sur un PC où tourne WSL2, VirtualBox passe par Hyper-V et devient lent : machine chargée (construction, autre VM, copie), des démarrages restent bloqués sur l'animation de démarrage, processeurs occupés, plus de 10 minutes (Den en BIOS, Kit et Ghost sous Secure Boot). Non reproduit machine au repos.
- `gulo profile` n'est pas écrit : il dépend de l'[ADR 0009](adr/0009-bureaux-et-couleurs.md). Les installations antérieures à `gulo` n'ont pas de sous-volume `@snapshots` : les réinstaller.

## Décisions en attente

- **Ghost :** un mainteneur nommé. La préversion 0.1.0 est sortie sans lui, par décision du responsable du projet, et le dit.
- **Second bureau sur un système installé :** proposition dans l'[ADR 0009](adr/0009-bureaux-et-couleurs.md), rien n'est écrit.
- **Licences :** la trousse de Ghost, image de Whonix modifiée, suit leur politique de marque telle que lue ; Whonix n'a pas été consulté. Les 16 paquets de micrologiciels non libres sont redistribuables sous conditions, dont un rappel des lois d'exportation sur la page de téléchargement. Les ISO ne contiennent aucun binaire de Canonical ni de Brave. Voir [licenses.md](licenses.md).

## Règles du projet

- Aucune télémétrie, aucun paquet superflu : seul ce qui est demandé entre dans l'image (`packages/interdits.txt`, `tools/check-image.sh`).
- Brave par défaut partout, sauf Ghost (Tor Browser). Choix des applications à l'installation ou au premier lancement ; packs logiques pour les live.
- Ordre des éditions : Kit, Den, Frenzy, Hunter, Ghost, Master, puis Burrow. Un prompt spécialisé par édition dans [prompts/](prompts/).
- Bureaux et couleurs : une couche par bureau dans `desktops/`, une seule source de couleurs ([ADR 0009](adr/0009-bureaux-et-couleurs.md)).
- Habillage : `branding/scripts/generate_branding.py` régénère tout `branding/` (Python avec `numpy` et `pillow`). Ne pas committer pendant qu'il tourne.
