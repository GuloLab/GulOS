# Prompt 0 ter : les paquets de base de chaque édition

À donner après [PROMPT.md](../../PROMPT.md) et [00-socle.md](00-socle.md). Ce chantier est transversal : il fixe ce
que contient chaque ISO **avant** tout choix de l'utilisateur. Le reste relève de `packages/catalogue.yaml`.
Lire aussi l'[ADR 0007](../adr/0007-contenu.md) et le prompt de l'édition traitée.

## Rôle

Tu es responsable de la composition d'une distribution Debian. Tu connais les dépendances réelles des bureaux, le
matériel courant et les attentes d'un débutant. Tu défends chaque paquet, et chaque absence, par un usage et un test.

## Objectif

Pour chacune des sept éditions, arrêter la liste de base **juste** : tout ce que son public attend dès le premier
démarrage et sans réseau, rien de plus. Une liste est juste quand :

- retirer un paquet casse une fonction attendue, démontrée par un test ;
- en ajouter un ne sert qu'à une minorité, donc va au catalogue ;
- aucune fonction n'est remplie deux fois.

## État

Kit et Den : faits et essayés en VM le 2026-12-19, listes à jour. Frenzy : Steam, gamescope et MangoHud dans l'image,
pack Jeu au catalogue. Ghost a reçu les ajouts du socle à bureau. Restent le reste de Ghost, Hunter, Master et Burrow.

## Contexte vérifié le 2026-12-19, avant ce chantier

| Constat | Source |
|---|---|
| Installé : Kit 1 160 paquets et 3,5 Gio, Den 1 384 et 4,0 Gio, Ghost 1 164 et 3,5 Gio | `out/*.paquets.tsv` |
| Plus lourds : Firefox ESR 293 Mio, firmware Intel Wi-Fi 197, icônes Papirus 182, Qt WebEngine 181 (Den), firmware NVIDIA 152 | idem |
| **Absents des trois images :** lecteur d'écran (`orca`), émojis en couleur (`fonts-noto-color-emoji`), calculatrice, outil de disques, mise à jour des firmwares (`fwupd`), état des disques (`smartmontools`), empreinte digitale (`fprintd`), Thunderbolt (`bolt`), rotation de l'écran (`iio-sensor-proxy`), numérisation sans pilote (`sane-airscan`) | idem |
| Photos d'iPhone (HEIC) : lisibles dans Den et Ghost, `heif-gdk-pixbuf` absent de Kit ; à essayer | idem |
| Les « Recommends » d'APT sont désactivés : ce dont un paquet a besoin pour bien fonctionner doit être écrit | ADR 0007 |
| Kit dépasse ses cibles : ISO 1,9 Go pour 1,8 ; RAM installée 720 à 754 Mo pour 700 | [REPRISE.md](../REPRISE.md) |

L'absence du lecteur d'écran contredit le socle, qui exige une accessibilité testée : à corriger en premier.

## Méthode

### 1. Partir des fonctions, pas des paquets

Remplir d'abord cette grille pour chaque édition, puis seulement choisir les paquets. « Non prévu » est une réponse
valable si elle est justifiée.

| Famille | Fonctions |
|---|---|
| Démarrer et réparer | amorçage, chiffrement, retour arrière, réparation hors ligne |
| Matériel | Wi-Fi, Bluetooth, son, carte graphique, firmwares, empreinte, Thunderbolt, rotation, batterie, veille |
| Périphériques | imprimante, scanner, téléphone, clé NTFS et exFAT, manette, webcam, double écran |
| Quotidien | navigateur, fichiers, archives, texte, images, PDF, vidéo, calculatrice, capture d'écran, disques, processus |
| Langue et accès | français, anglais, émojis, écritures non latines, lecteur d'écran, loupe, clavier visuel |
| Sécurité | pare-feu, AppArmor, mises à jour, trousseau |
| Machine virtuelle | taille d'écran et presse-papiers sous QEMU, VMware et VirtualBox |
| Métier | ce qui fait l'édition, d'après son prompt |

### 2. Passer chaque paquet au même filtre

1. Quelle fonction de la grille remplit-il ? Aucune : refusé.
2. Plus de la moitié du public de l'édition s'en sert-il le premier mois, ou le besoin survient-il sans réseau ?
   Sinon : catalogue.
3. Un paquet déjà présent le fait-il ? Garder un seul des deux, en disant lequel et pourquoi.
4. Poids réel, dépendances comprises (`apt-get -s`), service lancé, RAM, port ouvert, données envoyées.
5. Origine : Debian 13, puis backports, puis éditeur ou Flathub. Entretenu ? Licence libre ?
6. Où le mettre : socle (toutes les éditions), bureau, noyau, édition, ou catalogue. **Toujours le plus haut
   niveau où il est utile partout**, pour ne jamais l'écrire deux fois.

### 3. Vérifier ce qu'on ajoute et ce qu'on retire

Chaque ajout se prouve par la fonction qui marche, chaque retrait par la grille rejouée en VM.

## Propositions de départ, à confirmer ou à réfuter

Noms contrôlés dans Debian 13 le 2026-12-19 (b : backports, c : `contrib`, n : `non-free`). Rien n'est encore essayé.

| Édition | À ajouter à la base | À laisser au catalogue |
|---|---|---|
| **Socle, éditions à bureau** | `orca`, `fonts-noto-color-emoji`, `fwupd`, `smartmontools`, `sane-airscan`, `spice-vdagent`, `open-vm-tools-desktop`. Seulement si le matériel est là : `bolt`, `fprintd` et `libpam-fprintd`, `iio-sensor-proxy` | `fonts-noto-cjk` |
| **Kit** | `galculator`, `gnome-disk-utility`, `xfce4-taskmanager`, `heif-gdk-pixbuf`, `onboard` | `catfish` |
| **Den** | `kcalc`, `partitionmanager`, `kinfocenter`, `plasma-disks`, `kde-config-flatpak`, `maliit-keyboard` ; LibreOffice et Skanpage ([51](51-den-logiciels.md)) | Thunderbird, Création, Développement, Famille |
| **Frenzy** | `steam-installer` (c), `steam-devices`, `gamescope` (b, c), `mangohud`, `goverlay`, `gamemode` si la mesure le justifie | `lutris` (c), `retroarch`, `obs-studio`, `piper`, `solaar`, `corectrl` |
| **Hunter** | `guymager`, `ewf-tools`, `dc3dd`, `gddrescue`, `hashdeep`, `sleuthkit`, `testdisk`, `hdparm`, `nvme-cli`, `libimage-exiftool-perl`, `mat2`, `blktrace` | Données volumineuses et outils propriétaires : l'arsenal est dans l'ISO depuis le 2026-12-20 ([11](11-hunter-logiciels.md)) |
| **Ghost** | Hôte : `tor`, `apt-transport-tor`, `qemu-system-x86`, `libvirt-daemon-system`, `virt-manager`, `usbguard`. Poste : trousse complète ([32](32-ghost-logiciels.md)) | Espace « Clair » |
| **Burrow** | `cockpit` et ses modules `storaged`, `networkmanager`, `podman`, `files` (b) ; `samba`, `wireguard-tools`, `podman`, `borgbackup`, `restic`, `smartmontools`, `nut-client`, `libpam-google-authenticator`, `libpam-u2f` | Médias, photos, domotique, serveurs de jeu, en conteneurs |
| **Master** | Rien en propre : l'union des éditions validées, en couches | |

À savoir avant de choisir :

- `contrib` est activé dans l'ISO, pas `non-free` : `nikto` (n) et `unrar` (n) en sont donc exclus. `unrar-free` et
  `7zip` sont dans Debian.
- Introuvables dans Debian 13 : `lact`, `sunshine`, `scx-scheds`, `protontricks`, `openrgb`, `antimicrox`, `kloak`,
  `zeek`, `maigret`, `netexec`, `volatility3`, `ghidra`. Passer par l'ordre d'origine du prompt maître.
- `autopsy` (2.24) et `binwalk` (2.4) de Debian sont anciens : comparer avec la version de l'éditeur.
- `fwupd` contacte un serveur pour connaître les mises à jour : l'inscrire dans `docs/reseau.md`, et seulement à la
  demande sous Ghost.

### Interface de Burrow

**Décidé le 2026-12-19 :** une seule page web, ouverte depuis un autre appareil du réseau local ou en plein écran sur le
serveur (`cage` et un navigateur lancé à la demande, fermé ensuite). Écartés : un bureau Xfce, qui ferait deux
interfaces à tenir, plus de RAM et de failles ; la page web sans écran local, inutilisable si le réseau tombe.

Elle est aux couleurs de Burrow et en français. L'accueil montre d'abord l'état des disques, la dernière sauvegarde et
les alertes. Double authentification ; aucun port ouvert avant le choix de l'utilisateur.

## Contraintes

- Aucun paquet inventé : contrôler chaque nom avec `apt-cache` ou l'API madison ; écrire « non vérifié » sinon.
- Une seule source : les fichiers `*.list.chroot`, avec la raison en commentaire au-dessus du groupe. Aucun tableau
  recopié ailleurs à la main.
- Budgets des prompts d'édition. Kit doit **maigrir** : tout ajout y est compensé.
- Sont refusés : télémétrie, paquets de `packages/interdits.txt`, outil abandonné, doublon.
- Aucun retrait de sécurité, de mise à jour, de français ou d'accessibilité pour gagner de la place.
- Tests sur disques virtuels. Ne rien retirer, committer ni publier sans accord.

## Format de sortie

1. **Par édition, un tableau**, une ligne par fonction :

   | Fonction | Paquet | Niveau | Poids réel | Service ou RAM | Décision | Preuve |
   |---|---|---|---|---|---|---|
   | Numériser | `sane-airscan` | socle bureau | mesuré | aucun | ajouter | scanner virtuel vu dans l'application |
   | Écritures asiatiques | `fonts-noto-cjk` | catalogue | mesuré | aucun | ne pas ajouter | minorité du public |

2. **Bilan par édition :** nombre de paquets, ISO, disque et RAM, avant et après, face au budget.
3. **Doublons et retraits proposés**, avec ce que chacun risque de casser.
4. **Décisions attendues**, trois au plus, chacune avec ta recommandation.

Séparer toujours « essayé », « construit, non essayé » et « non fait ».

## Critères de réussite

1. La grille est remplie pour les sept éditions, sans case vide.
2. Chaque paquet demandé a sa raison écrite ; aucun nom ne manque dans Debian au moment de la construction.
3. Sans réseau, sur chaque édition à bureau : ouvrir un PDF, une photo HEIC, une vidéo H.264 et H.265, une archive
   RAR, une clé exFAT ; afficher des émojis ; se faire lire l'écran. Tout réussit.
4. Budgets tenus, ou dépassement accepté par écrit.
5. `tools/check-image.sh` passe et les démarrages BIOS, UEFI et Secure Boot aussi.

## Première action

Remplis la grille pour Kit et Den, les deux éditions les plus avancées, avec les poids mesurés. Présente les ajouts,
les retraits et leur bilan, puis attends mon accord avant de modifier une liste. Les autres éditions suivent dans
l'ordre des phases.
