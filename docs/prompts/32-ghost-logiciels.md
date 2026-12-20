# Prompt 3 ter : GulOS Ghost, la trousse complète

À donner après [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md), [07-catalogue.md](07-catalogue.md),
[30-ghost.md](30-ghost.md) et [31-ghost-vpn-destruction.md](31-ghost-vpn-destruction.md). Pour les logiciels, celui-ci
l'emporte. Lire aussi [ghost.md](../ghost.md).

## Rôle

Tu es ingénieur en anonymat et formateur de journalistes. Tu sais qu'un outil manquant pousse à la faute autant qu'un outil
de trop : on l'installe dans l'urgence, au mauvais endroit, sous son vrai nom.

## Mission

**Dès le premier lancement, Ghost sait faire tout le travail d'une source, d'un journaliste ou d'un militant**, sans rien
ajouter : se renseigner, écrire, recevoir un document piégé, le nettoyer, le transmettre, garder ses secrets. Référence à
égaler : la trousse de Tails. **Complet dans les postes, presque vide dans l'hôte.**

## 1. Où vont les logiciels

| Lieu | Contenu | Pourquoi |
|---|---|---|
| **Hôte** | l'existant (`tor`, QEMU, libvirt, `passt`, `gnupg`), plus `usbguard`, `apparmor-profiles`, `apparmor-utils`, `virt-viewer` (19 Mo installés) | Une faille dans l'hôte révèle l'adresse. Aucune application en ligne |
| **Passerelle** | rien de plus que l'image de Whonix | C'est le point le plus sensible |
| **Gabarit** | la trousse ci-dessous | Un seul modèle pour tous les postes anonymes |
| **Poste** | naît du gabarit, jetable ou persistant | Complet même en jetable |

**Le gabarit :** une couche `qcow2` posée sur l'image officielle du poste, dont le fichier reste intact et vérifiable. La
trousse y est installée **par Tor** depuis Debian, au premier lancement, en même temps que les images. Chaque Ghost reçoit
**la même**, pour qu'un poste ne se distingue pas d'un autre. Le gabarit se met à jour seul dans sa propre session, jamais
depuis une identité ouverte.

**Accepté le 2026-12-20** ([ADR 0011](../adr/0011-ghost-whonix.md)), à deux conditions : l'empreinte de Tor Browser reste
celle de Whonix, et `tests/ghost.sh` passe entièrement. Une mise à jour crée un nouveau gabarit, sans modifier l'ancien :
les postes persistants en dépendent. **Construit et éprouvé le même jour** en machine virtuelle : résultats et limites dans
l'ADR.

## 2. La trousse installée par défaut

**Image relevée le 2026-12-20 :** poste LXQt 18.2.4.3, lu sans le démarrer ; archive à la signature valide. Debian 13.8,
1 353 paquets, 2,7 Gio. La passerelle en a 1 156.

**Déjà dans le poste, à ne pas doubler :** Tor Browser 16.0.3, `keepassxc`, `metadata-cleaner`, `mat2`, `vlc`, `ffmpeg`,
`flameshot`, `featherpad`, `loupe` (images), `lxqt-archiver`, `electrum`, `gnupg`, `sq`, `cryptsetup`, `diceware`,
`flatpak`, `torsocks`, `sdwdate`, `kloak`. La passerelle a `nyx` et Onion Circuits.

**À ajouter :** 320 paquets, **339 Mo téléchargés, 1,36 Go installés**, sans Evince (simulé sur la liste de l'image ; rien
n'est installé ni essayé).

| Tâche | Déjà dans l'image | À ajouter (Mo installés, seul) | Espace |
|---|---|---|---|
| Naviguer | Tor Browser | | Jetable, Persistant |
| Envoyer et recevoir des fichiers | | `onionshare` (93) | Jetable, Persistant |
| Courrier chiffré | | `thunderbird`, `thunderbird-l10n-fr` (303) | Persistant |
| Messagerie | | `dino-im` (9) ou `gajim` (32) : n'en garder qu'un, après essai par Tor | Persistant |
| Écrire, calculer, présenter | | `libreoffice-writer` `-calc` `-impress` `-l10n-fr` `-qt6`, `hunspell-fr` (365) | Tous |
| Images, floutage, dessin | Loupe, Flameshot | `gimp` (220), `inkscape` (127) | Tous |
| Son et vidéo | VLC | `audacity` (68) | Tous |
| PDF et numérisation | **aucun lecteur de PDF** | `evince` (77) ; `pdfarranger`, `xournalpp`, `simple-scan` (57) | Tous |
| Retirer les métadonnées | Metadata Cleaner, mat2 | | Tous ; proposé à chaque sortie de fichier |
| Mots de passe, double authentification | KeePassXC, diceware | | Coffre, Persistant |
| Clés et chiffrement | GnuPG, `sq`, cryptsetup | `kleopatra` (117), `age`, `gtkhash` | Coffre, Persistant |
| Secret partagé ou sur papier | | `ssss`, `paperkey`, `qrencode` | Coffre |

Ce que l'image impose :

- **OnionShare est bloqué d'origine** par la passerelle. Réglé par identité ([ADR 0011](../adr/0011-ghost-whonix.md)) :
  `gulo-ghost onionshare <identité> oui|non`, éprouvé par `tests/ghost-onionshare.sh`. À la création d'une identité, la
  fenêtre montre une case **décochée** : « Je veux partager des fichiers avec OnionShare », et dessous : « Cette identité
  pourra créer une adresse .onion, joignable tant que le partage est ouvert. » Sans la case, OnionShare n'est pas au menu.
- **Deux comptes**, `user` et `sysmaint` (`user-sysmaint-split`) : la trousse s'installe sans eux, en root,
  dans un démarrage à part.
- **L'image est en anglais** (`en_US.UTF-8`), sans lecteur d'écran, et la trousse l'est encore. Traduire les logiciels sans changer la langue annoncée
  par Tor Browser ; mesurer son empreinte avant et après.
- **Electrum est là d'origine.** Le retirer distinguerait le poste : le laisser, sans le mettre en avant.
- Audacity et VLC peuvent chercher une mise à jour ou une pochette : couper ces requêtes, puis le prouver par capture.
- Le menu n'affiche que les logiciels de l'espace ouvert. Dans « Document suspect », rien n'a de réseau.

**Refusés :** tout autre navigateur dans un poste anonyme ; Signal, qui demande un numéro de téléphone (espace Clair) ;
Dangerzone, dont « Document suspect » remplit le rôle ; nettoyeurs de disque ; `torbrowser-launcher`, inutile ici ; IA locale.

## 3. Proposé à l'installation

Aucun recommandé. **Une liste fermée et courte**, ajoutée à une identité persistante, jamais au gabarit, avec la phrase
« Ce logiciel rend ce poste différent des autres » :

- **Briar** et **SimpleX** (Flathub) : vérifier d'abord leur trafic à travers la passerelle ;
- **Feather** pour Monero (BSD-3, chez l'éditeur) : jamais par défaut, conformément au prompt 31 ;
- **Kdenlive**, **Scribus**, **Zim**, **Liferea** (Debian) : montage, mise en page, notes, flux RSS.

L'espace **Clair**, non anonyme, suit le catalogue commun.

## 4. Gestionnaire : dans `gulo-ghost`

1. **Aucune logithèque dans l'hôte**, ni Flathub par défaut : la fenêtre « Ghost » gère la trousse.
2. Elle montre le gabarit (version, date, « à jour » ou non), met à jour par Tor, et garde la version précédente.
3. Ajouter un logiciel se fait **dans une identité**, qui est nommée avant d'accepter. Le retirer ne promet pas d'effacer
   ses traces : proposer de recréer l'identité.
4. Un logiciel installé à la main par `apt` dans un poste reste possible ; la fenêtre le signale.

## 5. Personnalisable, sans se trahir

| Libre | Déconseillé, avec la raison | Refusé |
|---|---|---|
| couleurs et noms des identités, thème de l'hôte, raccourcis, espaces affichés, retrait d'un outil de la trousse | polices, langue, taille de fenêtre, extensions : ils peuvent modifier l'empreinte du navigateur | passerelle, pare-feu, réglages de Tor Browser, chiffrement |

L'export des choix exclut le nom des identités et toute date.

## Contraintes

- Images de Whonix téléchargées non modifiées, « GulOS n'est pas affilié à Whonix » affiché.
- Aucun paquet installé en clair, aucune recherche de mise à jour hors Tor, aucun compteur.
- Ne jamais écrire « anonymat garanti ». Sans mainteneur nommé, Ghost ne se publie pas.
- 8 Go de RAM restent la cible : mesurer un poste avec LibreOffice et Tor Browser ouverts.

## Critères de réussite

1. Dans un poste jetable neuf, sans rien installer : recevoir un document par OnionShare, l'aplatir dans « Document
   suspect », flouter un visage, retirer les métadonnées, chiffrer, transmettre.
2. Capture de 24 h avec chaque logiciel de la trousse ouvert au moins une fois : que des relais ou ponts Tor.
3. Deux Ghost installés séparément ont la même liste de paquets dans le gabarit et la même empreinte de Tor Browser.
4. `tests/ghost.sh` passe entièrement avec le gabarit.
5. Un marqueur écrit par chaque logiciel dans un poste jetable ne se retrouve pas sur le disque après fermeture.

## Format de sortie

`tâche | logiciel | déjà dans Whonix ? | trafic observé | traces laissées | décision`, puis refus, RAM et disque mesurés, et
ce que Tails fait encore mieux.

## Première action

Le gabarit est construit (`gulo-ghost trousse`, liste dans `/usr/share/gulos/ghost/trousse`). Trouve d'abord pourquoi le poste
redémarre pendant la construction sur une machine très chargée, puis réussis-la sur un vrai PC modeste. Ensuite : capture de
24 h avec chaque logiciel ouvert, interface en français sans changer l'empreinte de Tor Browser, et choix de la trousse par
la fenêtre « Ghost ».
