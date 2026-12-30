# Burrow : système, page web, Immich

**Statut :** vague 1 du chantier, complétée en vague 4 (miroir, alertes, hors site, mises à jour, WireGuard). Écrit d'après [prompts/70-burrow.md](prompts/70-burrow.md) et
[71-burrow-logiciels.md](prompts/71-burrow-logiciels.md). Chaque ligne « essayé » renvoie à un essai rejouable dans
`editions/burrow/tests/`. Le reste est dit « construit, non essayé » ou « non fait ».

## Restaurer ses données, en cinq gestes

Sur le même serveur, ou sur un neuf après une panne ou un vol. Il faut le disque de sauvegarde et la **phrase de sauvegarde**, celle que
la page « Burrow » vous a proposé de noter. Sans elle, personne ne peut lire la copie.

1. **Serveur neuf seulement** : installez Burrow, connectez-vous à la page web, et créez le miroir si vous en voulez un. N'installez pas
   Immich : la restauration s'en charge.
2. Branchez le disque de sauvegarde. Dans la page web, ouvrez **Stockage** et montez-le. Retenez son dossier, par exemple `/media/sauvegarde`.
3. Dans la page « Burrow », ouvrez **« Restaurer Immich depuis une sauvegarde »**, copiez la première commande et collez-la dans le
   terminal. Remplacez `/media/…` par le dossier de la copie, celui donné à `gulo-burrow hors-site` :
   `sudo gulo-service restaurer immich --depot /media/sauvegarde/burrow`
4. Tapez la phrase quand la commande la demande. Il n'y a aucun fichier à créer : elle est enregistrée sur le nouveau serveur une fois
   la sauvegarde lue. Si Immich contient déjà des photos, la commande demande votre accord avant de les remplacer.
5. Attendez « Immich restauré », ouvrez Immich, puis relancez la copie de la nuit : `sudo gulo-burrow hors-site /media/sauvegarde/burrow`.

**Revenir à une date** (photo effacée par erreur) : `sudo gulo-service sauvegardes immich` liste les sauvegardes, puis
`sudo gulo-service restaurer immich --instantane <ID>` rend celle que vous choisissez. Ce qui a été ajouté depuis cette date est retiré :
téléchargez d'abord les photos récentes, ou restaurez, récupérez la photo effacée, puis restaurez la dernière sauvegarde.

## Essayé

ISO d'essai (`GULOS_ESSAI=1`, zstd 3) du 2026-12-21, sous QEMU/KVM. Rejouer : `GULOS_TEST_MDP=… editions/burrow/tests/burrow.sh <iso>`.

| Promesse | Essai | Résultat |
|---|---|---|
| Live démarre, sans service en échec | `tests/boot.sh` (BIOS, UEFI, Secure Boot) | 3 sur 3 ; 475 à 487 Mo de RAM ; seul 9090 écoute |
| S'installe (Secure Boot, disque chiffré non essayé) | Calamares sous cage, piloté à la souris | « Installation terminée » ; démarre, aucun service en échec, tty1 donne un terminal |
| Page web : un port, un seul compte, 2FA | `tests/web.sh` | 11 vérifications sur 11 |
| 9090 fermé en adresse publique, ouvert en privée | deux espaces de noms réseau dans la VM | `pub=000 prv=200` |
| Immich installé, photo envoyée, sauvegarde, restauration neuve | `burrow.sh` | Photo retrouvée, empreinte sha256 identique |

Non essayé : installation en BIOS, installation chiffrée, balayage depuis une vraie adresse publique, redémarrage d'Immich
après coupure franche, mise à jour d'Immich.

## Garde : miroir, alertes, hors site, mises à jour, WireGuard (vague 4)

Essayé dans une couche qcow2 du système installé par `burrow.sh`, avec les fichiers de l'arbre posés dedans (pas encore dans
une ISO installée). Rejouer, en root : `editions/burrow/tests/garde.sh <base.qcow2> [étapes]`. 

Passage complet du 2026-12-21 : **46 vérifications sur 46**, VM de 4 Go (UEFI, Secure Boot), en 50 min environ.
Rejoué le 2026-12-23 avec la page d'accueil, en deux moitiés simultanées (voir l'en-tête du script) : aucun échec, en 14 min.
Rejoué le 2026-12-24 sur le disque installé par l'ISO du jour, avec `donnees.sh` et `accueil.sh` : aucun échec.
Rejoué le 2026-12-28 avec la nuit manquée (`eteint`) et le remplacement d'un disque quand l'autre est presque plein : aucun échec
(38 et 22 vérifications).
Rejoué le même jour avec la restauration en cinq gestes et l'effacement des anciennes sauvegardes : `donnees.sh`, 26 vérifications sur 26 ;
`garde.sh`, étapes `miroir eteint hors compte restaure`, 24 sur 24, dont la restauration sur une autre machine, phrase tapée, en 74 s.

| Promesse | Essai (`garde.sh`, étape) | Résultat |
|---|---|---|
| Un disque du miroir arraché en marche : rien de perdu, service maintenu | `miroir` : D2 débranché à chaud (QEMU `device_del`) | Immich répond, photo identique (sha256) ; témoin de 200 Mo relu identique, écriture possible |
| La panne est signalée | `miroir` | `gulo-burrow etat` : « un disque manque », code 1 ; `gulos-veille` en échec |
| Disque remplacé, miroir reconstruit | `miroir` : D3 neuf branché à chaud, `gulo-burrow remplacer` | 1,5 s pour 1,4 Go ; scrub de 3,06 Gio « no errors found » ; témoin et photo identiques |
| Serveur éteint à l'heure de la nuit | `eteint` : coupure, dernier passage reculé de deux jours | Au démarrage suivant, Immich est sauvegardé ; aucune alerte |
| Redémarrage avec un disque mort | `degrade` : D2 absent au démarrage | Monté `degraded` après l'attente d'une minute ; Immich répond ; alerte écrite ; disque D4 : remplacé, état « OK » |
| Alerte SMART locale, rien envoyé | `smart` : `smartd -q onecheck -M test` sur disque ATA | Alerte dans `/var/log/gulos/alertes` et au journal (`crit`) ; `gulos-veille` en échec ; `10mail` non exécuté ; `vu` : vert |
| WireGuard : rien avant, accès par le tunnel seulement | `wg` : client dans un espace de noms d'adresse publique 192.0.2.2 | Avant : rien sur 51820, page web `000` ; activé : tunnel `200`, direct `000` ; désactivé : port fermé, tunnel `000` |
| Hors site chiffré, sur un autre disque seulement | `hors` : disque USB | Dossier du disque système refusé ; sauvegarde restic (tag immich, 17,9 Mio) ; disque débranché : « sauté » |
| Contrôle d'intégrité mensuel | `hors` : `gulo-burrow _verifier` | Scrub et `restic check` sans alerte |
| Restauration sur une autre machine | `restaure` : couche neuve + disque USB | 69 s, images comprises ; photo identique (sha256) |
| Mise à jour qui casse un service : retour seul | `maj` A : paquet qui masque Cockpit | Retour à l'instantané d'avant, redémarrage ; version 1, page web `200`, alerte |
| Mise à jour qui empêche de démarrer : retour seul, sans écran ni clavier | `maj` B : paquet qui remplace `init` par `/bin/false` | 3 démarrages seuls (nouvel état, entrée de retour, état rendu) ; version 1, page web `200`, alerte, `saved_entry=0` |
| Mise à jour saine avec redémarrage : gardée | `maj` C | Version 4, menu désarmé, aucune alerte |
| Paquets de contournement retirés | ISO d'essai, `tests/boot.sh` | Python 3 et `gtk-update-icon-cache` restent, tirés par Cockpit et Firefox ESR ; `desktop-base`, `libglib2.0-bin`, Papirus absents. BIOS, UEFI, Secure Boot : 25 vérifications sur 25, aucun service en échec, 477 à 495 Mo, seul 9090 écoute |

### Stockage en miroir : Btrfs RAID1

`gulo-burrow miroir <disque> <disque>` efface deux disques et y met `/srv/burrow` (données des services et sauvegarde
locale) en Btrfs RAID1, données et métadonnées. Choix, parmi Btrfs, ZFS et mdadm (prompt 70) : **Btrfs RAID1**, parce que
`btrfs-progs` est déjà dans le socle (mdadm serait un paquet de plus, ZFS un module hors de Debian, à signer pour Secure Boot)
et que les sommes de contrôle de Btrfs réparent un bloc abîmé depuis l'autre disque, ce que mdadm sous ext4 ne sait pas faire.
Le disque système reste seul (un instantané n'est pas une sauvegarde : il disparaît avec le disque).

- **Panne en marche** : rien à faire, tout reste lisible et inscriptible ; `gulo-burrow etat` et la page web le signalent.
- **Remplacement** : `gulo-burrow remplacer <nouveau disque>` trouve le disque absent, recopie depuis le restant, remet en
  double ce qui a été écrit en un exemplaire pendant la panne, remet les compteurs d'erreurs à zéro.
  Si le disque restant est presque plein, la copie directe (`btrfs replace`) manque de place : la commande ajoute alors le
  disque neuf, puis retire l'ancien.
- **Démarrage avec un disque mort** : `gulos-donnees.service` attend les deux disques une minute, puis monte avec un seul
  (`degraded`) et l'écrit dans les alertes. Il passe avant `systemd-logind`, qui lance les conteneurs des services.
- Non monté, `/srv/burrow` est immuable (`chattr +i`) : rien ne peut s'écrire sur le disque système à la place du miroir.
- Le miroir se crée **avant** d'installer un service (`/srv/burrow` doit être vide).

### Veille et alertes, sans rien envoyer

`gulos-veille.timer` lance `gulo-burrow etat` 3 min après le démarrage puis chaque heure : disque absent du miroir,
erreurs de lecture ou d'écriture, données en un seul exemplaire, SMART qui annonce une panne (`smartctl -H`), aucune
sauvegarde hors site réussie depuis 8 jours, alertes non lues. S'il y a quelque chose, `gulos-veille.service` est **en
échec** : la navigation de Cockpit marque « Services » d'un point rouge, et la page d'accueil dit ce qu'il y a. Les alertes vont aussi au journal (priorité `crit`) et dans `/var/log/gulos/alertes`,
hors du sous-volume système pour survivre à un retour arrière. `gulo-burrow vu` les efface une fois le problème réglé.

- **SMART** : `smartd` (Debian) appelle `/etc/smartmontools/run.d/50gulos`, qui écrit l'alerte. Le courriel de smartd
  (`10mail`) est désactivé par le crochet 0570. Debian ne lance pas `smartd` en machine virtuelle
  (`ConditionVirtualization=no`) : l'essai déclenche donc l'alerte par un passage unique (`smartd -q onecheck`, directive
  `-M test`) sur un disque ATA émulé.
- **Contrôle d'intégrité mensuel** (`gulos-mensuel.timer`) : `btrfs scrub` de `/` et du miroir, `restic check` d'un
  douzième des données de chaque dépôt (tout est relu en un an). Une erreur devient une alerte.

### Sauvegarde hors site (règle 3-2-1)

Trois copies : les données, la sauvegarde locale (`/srv/burrow/sauvegardes`), la copie hors site ; deux supports ; une
hors du domicile. `gulo-burrow hors-site <dossier>` désigne un dossier sur un **autre disque** (USB, partage monté) : un
dossier du disque système ou du miroir est refusé. Une première sauvegarde part tout de suite, puis chaque nuit
(`gulos-nuit.timer`, 04:00, ou au démarrage suivant si le serveur était éteint) : chaque service installé, ici puis hors site, par `gulo-service sauvegarder`. Disque débranché :
la nuit le saute et le dit ; au bout de 8 jours sans réussite, alerte. Même outil et même phrase que la sauvegarde locale
(restic, `/etc/gulos/sauvegarde.cle`, **à noter hors du serveur**). Aucun service commercial, aucun identifiant dans le dépôt.
SFTP n'est pas proposé : restic l'utilise par `ssh`, absent de Burrow (`openssh-client` serait un paquet de plus).

### Mise à jour vérifiée et retour arrière seul

La nuit, après la sauvegarde, `gulo-burrow maj` met à jour par `gulo update` (APT ; les instantanés sont ceux du socle,
snapper à chaque opération d'APT, ADR 0010). Contrôle ensuite : paquets en ordre, aucun service en échec, page web qui
répond. En défaut : `gulo rollback` vers l'instantané d'avant, redémarrage, alerte. Si un nouveau noyau (ou
`/run/reboot-required`) demande un redémarrage, le menu de démarrage est armé avant : `grub-reboot` démarre une fois le
nouvel état, et l'entrée « annuler la dernière mise à jour » devient celle par défaut (`GRUB_DEFAULT=saved`). Un système
qui panique redémarre seul (`panic=30`) et prend cette entrée, qui retire son propre choix puis fait le retour depuis
l'initramfs (mécanisme du socle). Un système qui démarre est contrôlé à la veille suivante : sain, le menu est désarmé ;
en défaut, retour et redémarrage. Système déjà en défaut avant : la mise à jour est reportée, avec une alerte. Après un
retour, les mises à jour sont en pause 7 jours (règle du socle). Sur Burrow, cette mise à jour de la nuit remplace celle du
socle (`apt-daily-upgrade.timer` désactivé par le crochet 0570). Heure : `systemctl edit gulos-nuit.timer`.

Limites : un système qui se fige sans paniquer (ni redémarrer) attend ; un chien de garde matériel le couvrirait, non fait.
Le noyau de l'entrée de retour est `/boot/gulos/vmlinuz` du socle, qui n'est rafraîchi que là où un gestionnaire
d'affichage tourne : sur Burrow, c'est le noyau de l'installation (demande au socle, voir le retour de la vague 4).

### WireGuard

`gulo-burrow wireguard activer` crée la clé du serveur (sur le serveur seulement), ouvre **51820/udp** à toute adresse et
démarre `wg-quick@wg0` (10.77.0.1/24). `ajouter <nom> <adresse publique>` affiche la configuration d'un appareil (sa clé
n'est gardée nulle part sur le serveur) ; par le tunnel, l'appareil a une adresse 10.77.0.x, donc privée, et ouvre la page
web comme sur le réseau local. `desactiver` arrête tout et referme le port. WireGuard ne répond à aucun paquet non signé :
un balayage depuis Internet ne voit pas le port.

## Page d'accueil dans Cockpit

La page « Burrow » (`/usr/share/cockpit/burrow/`) s'ouvre d'office après la connexion. Elle dit d'abord une phrase (« Tout va bien. »,
« À réparer : un disque manque. »), puis les disques, les sauvegardes et les services. Une donnée non lue donne « État inconnu. »,
jamais une bonne nouvelle. Français et anglais, clair et sombre, ordinateur et téléphone.

- **Lecture** : `gulo-burrow etat --json` (`/usr/lib/gulos/burrow-etat`), la même source que `gulo-burrow etat`. Elle n'écrit rien,
  ne réveille pas un disque en veille, et ne lance pas le contrôle d'après mise à jour, qui peut redémarrer le serveur. Relue
  toutes les 5 minutes, seulement si l'onglet est visible.
- **Actions** : `gulo-burrow action installer <service>` ou `sauvegarder`, dans l'unité `burrow-action.service`, hors de la session du
  navigateur : fermer l'onglet n'arrête rien. Une seule à la fois ; refusées pendant la sauvegarde de la nuit, qui attend de son
  côté la fin d'une action (6 h au plus). Suivi et sortie dans `/run/gulos/action*`. Miroir, remplacement d'un disque, copie hors
  site et restauration restent des commandes à copier dans le terminal : elles effacent un disque, ou demandent un dossier ou la phrase.
- **Droits** : tout passe par `sudo`, comme le reste de Cockpit. En « Accès limité », la page l'explique et se relit dès que les
  droits changent. Aucun port, aucun service permanent, aucun fichier d'un paquet Debian modifié. La phrase des sauvegardes n'est
  jamais affichée : la page donne la commande qui la montre.
- **Installation ratée** : `gulo-service installer` se défait seul s'il échoue avant le premier démarrage du service (réseau absent, par
  exemple). La même commande peut recommencer, et le miroir peut encore être créé.
- **Habillage** (`/usr/share/cockpit/branding/gulos-burrow/`) : couleurs écrites par le crochet 0520 du socle d'après `theme.conf` ;
  bannière et connexion liées aux fonds d'écran de l'édition ; Inter et DejaVu Sans Mono servies par le serveur. Seuls la
  connexion, la navigation et l'accueil sont habillés : les autres pages de Cockpit gardent leur dessin.

Rejouer, en root : `editions/burrow/tests/accueil.sh <base.qcow2>` (deux VM en parallèle, 2 min environ ; Firefox de l'édition, piloté
sans rien installer). Passage du 2026-12-28, avec le volet « Restaurer » : **41 vérifications sur 41**, sur le système installé depuis l'ISO, fichiers
de l'arbre posés dedans.

| Promesse | Essai | Résultat |
|---|---|---|
| Ouverte d'office après mot de passe et code | `page` | Oui ; aucune erreur dans la console, aucune requête hors du serveur |
| Accès limité | `page` | Expliqué ; les droits accordés dans Cockpit, la page se relit seule |
| États provoqués pour de vrai | `page` : miroir créé, disque arraché, alerte SMART d'essai, copie hors site vieille de 10 jours | Chacun affiché juste, avec la marche à suivre |
| Lire la page ne redémarre rien | `page` : mise à jour en attente de contrôle, page relue 4 fois | Marque intacte, même démarrage |
| Textes du système affichés en toutes lettres | `page` : modèle de disque et alerte contenant `<img … onerror=…>` | Affichés tels quels, rien d'exécuté |
| Clavier seul, contrastes, largeur | `page` | Bouton atteint, fenêtre ouverte puis fermée par Échap ; 4,5:1 au moins pour le texte ; aucun débordement à 1 280 et 390 px |
| Installation ratée | `immich` : registre injoignable | Dite ; ni compte, ni dossier, ni service en échec ; recommencée avec succès |
| Navigateur fermé pendant l'installation | `immich` | Immich installé, ouvert par le lien |
| Sauvegarde depuis la page | `immich` | Date affichée identique à celle de restic ; la phrase n'est ni dans la page, ni dans les journaux |
| Sauvegarde de la nuit pendant une installation | `immich` | Elle attend ; une nouvelle action est refusée |
| Une seule source de couleurs | `page` : `ACCENT` changé, crochet 0520 relancé | Page, navigation et connexion suivent |

Non essayé : lecteur d'écran, disque réel en panne ou en veille, Safari et téléphones réels, coupure de courant pendant une installation.
Une VM d'essai s'est figée une fois pendant une installation d'Immich (processeur plein, plus de réseau) ; cause non trouvée, pas
revu ensuite.

## Ce qui est construit

- **Pas de bureau** (`DESKTOP=none`). L'installateur (Calamares) tourne sous `cage` en live ; installé, `gulo-burrow ecran`
  ouvre la page d'administration en plein écran (cage et Firefox ESR), fermée ensuite. Aucun navigateur n'est installé par
  l'installateur (la séquence de Calamares est celle du socle, sans Brave ni gestionnaire d'affichage).
- **Installateur parlé** : un son annonce le menu de démarrage, « p » lance l'installateur en français avec Orca et
  eSpeak NG, « r » en anglais (« v » veut déjà dire « descendre » dans GRUB). Essayé en VM le 2026-12-22, Secure Boot
  actif, son enregistré : Orca s'annonce, puis parle à chaque appui sur Tab dans l'installateur.
- **Affichage minimal** (`nomodeset`) : `cage` n'a pas de carte graphique à ouvrir ; l'installateur dessine alors lui-même
  dans l'image de l'écran (`linuxfb`). Vu en VM le 2026-12-22, clavier AZERTY compris.
- **Page d'administration : Cockpit**, sur HTTPS, port 9090.
- **Services : `gulo-service`**, un compte système, un dossier de données, une sauvegarde et un port par service.
  Seul Immich a une fiche (`/usr/share/gulos/services/immich/`).
- **Sauvegarde : restic.** `borgbackup` est retiré de la liste (prompt 71 : n'en garder qu'un). Restic est le seul essayé.

## Ports

Le pare-feu (`/etc/nftables.conf` de Burrow) refuse tout en entrée sauf ce tableau, et seulement depuis des adresses privées
(10/8, 172.16/12, 192.168/16, 169.254/16, fc00::/7, fe80::/10).

| Port | Service | Quand | Pourquoi ce port |
|---|---|---|---|
| 9090/tcp | Cockpit (page d'administration) | Toujours | Prompt 71 § 1 : seule exception avant activation. Port par défaut de Cockpit |
| 2283/tcp | Immich | Après `gulo-service installer immich` | Port par défaut d'Immich ; le fichier `/etc/gulos/nft.d/immich.nft` n'existe qu'à ce moment |
| 51820/udp | WireGuard | Après `gulo-burrow wireguard activer`, jusqu'à `desactiver` | Port par défaut de WireGuard. **Seul port ouvert à toute adresse**, Internet compris (accès distant, prompt 70) ; WireGuard ne répond à aucun paquet non signé |

Aucun port n'est ouvert vers Internet tant que WireGuard n'est pas activé. Samba et NUT sont installés et arrêtés.

## Page web

- Cockpit écoute sur `*:9090` ; le pare-feu ne l'ouvre qu'aux adresses privées. HTTPS seulement (certificat auto-signé créé
  par Cockpit au premier démarrage : Firefox, sur l'écran du serveur, demande de l'accepter).
- **Aucun compte par défaut.** Le seul compte qui peut ouvrir la page est celui que l'installateur crée ; root est verrouillé.
  Aucun mot de passe ni secret n'est dans le dépôt ; les essais reçoivent le mot de passe de test par l'environnement.
- **Double authentification** : `/etc/pam.d/cockpit` exige le mot de passe puis un code à usage unique
  (`libpam-google-authenticator`). Sans secret enregistré, la connexion est refusée. Le secret s'enregistre à la console :
  `gulo-burrow 2fa` (annoncé par le message de connexion). Limiteur : 3 essais par 30 s, code utilisable une seule fois.
- Aucune clé de sécurité (`libpam-u2f`) n'est encore branchée : le paquet est installé, non essayé.

## Services (`gulo-service`)

`gulo-service liste | installer | sauvegarder | sauvegardes | restaurer | mettre-a-jour | retirer`. Un compte `svc-<service>` sans connexion, ses
conteneurs Podman sans droits d'administrateur (Quadlet), ses données dans `/srv/burrow/<service>`, son port ouvert au réseau
local seulement tant que le service est installé.

**À qui est le dossier du service** : root possède `/srv/burrow/<service>` et l'export de la base (`dump`) ; le compte possède
`upload`, `.local` et `.config`, et ce qui s'écrit dans `.config` l'est sous son identité. Un compte compromis ne peut donc pas
mettre un lien que root suivrait en écrivant la sauvegarde de la nuit. `gulo-service` remet ces droits avant chaque commande, y
compris sur un dossier créé par la première ISO 0.1.0, remplacée sous le même nom le 23 décembre 2026 au soir. S'il trouve un
lien à la place d'un de ces dossiers, il s'arrête sans rien toucher, et la sauvegarde de la nuit le signale. Essai :
`garde.sh`, étape `compte`.

**Immich** (fiche `/usr/share/gulos/services/immich/`) : serveur v4.0.1, PostgreSQL 19 avec VectorChord 1.5.0, Valkey 9, images
figées par empreinte `sha256`. Sans apprentissage automatique : `immich-machine-learning` n'est pas installé (1,5 Go de plus,
et une image de plus), donc ni recherche par contenu ni reconnaissance des visages.

| Image | Origine | Signature | Licence |
|---|---|---|---|
| `ghcr.io/immich-app/immich-server` | Projet Immich, GitHub | **Non vérifiée** : seule l'empreinte figée garantit l'identité | AGPL-3.0 |
| `ghcr.io/immich-app/postgres` | Projet Immich | **Non vérifiée** (empreinte figée) | PostgreSQL et pgvector : licence PostgreSQL ; VectorChord : AGPL-3.0 ou Elastic 2.0, au choix |
| `docker.io/valkey/valkey` | Projet Valkey, Docker Hub | **Non vérifiée** (empreinte figée) | BSD-3-Clause |

Licences lues le 29 décembre 2026 dans les dépôts officiels des projets, pas dans les images. GulOS ne redistribue pas ces images :
Burrow les télécharge à la demande.

**Sauvegarde** : restic (dépôt chiffré). La phrase est créée au premier usage dans `/etc/gulos/sauvegarde.cle` (root, 0600) et
**doit être notée hors du serveur**. La sauvegarde contient les photos, un export complet de la base et le secret de la base.
Chaque dépôt garde toutes les sauvegardes des 2 derniers jours, puis une par jour sur 7 jours, une par semaine sur 5 semaines et une par
mois sur 12 mois. Les autres sont effacées après chaque sauvegarde réussie. **Les ISO d'avant le 30 décembre 2026 gardaient tout** : à la première nuit
avec cette version, les états intermédiaires sont effacés. Une photo supprimée d'Immich depuis plus d'un an n'est donc plus récupérable.
**Restauration** : `gulo-service restaurer immich [--depot <dépôt>] [--instantane <ID>]` ([marche à suivre](#restaurer-ses-données-en-cinq-gestes)).
La phrase est demandée si celle du serveur n'ouvre pas le dépôt ; `--cle <fichier>` la donne sans question. Immich est installé d'abord s'il
manque. La sauvegarde est relue en entier à côté des données avant que rien ne soit effacé : dépôt absent, phrase fausse ou
fichier abîmé, tout reste en place, phrase comprise. Il faut donc la place des deux à la fois. Si Immich contient déjà des
données, la commande demande un accord (`--oui` le donne d'avance), car ce qui a été ajouté depuis la sauvegarde est perdu.
L'ancienne phrase reste dans `/etc/gulos/sauvegarde.cle.<date>`. Essai : `editions/burrow/tests/donnees.sh`, étapes `restaurer` et
`dates`.

**Mise à jour** : le paquet `gulos-burrow` porte les versions contrôlées par GulOS ([ADR 0012](adr/0012-depot-gulos.md)). Quand il en
annonce une nouvelle, la nuit suivante l'installe, après la sauvegarde ; à la main : `gulo-service mettre-a-jour immich`. Les
images sont téléchargées d'abord, puis le serveur s'arrête, une sauvegarde complète est faite, et la nouvelle version démarre. Si
elle ne répond pas en 15 minutes, l'ancienne revient avec la base d'avant, une alerte le dit, et cette version n'est pas réessayée
chaque nuit (`--encore` la réessaie). Essai : `donnees.sh`, étape `version`.

**Retour arrière** : `/srv` a son propre sous-volume (`@srv`), que `gulo rollback` et le retour automatique de la nuit ne touchent
pas. Après un retour à un état d'avant l'installation d'un service, le réinstaller lui rend ses données ; la phrase de la
sauvegarde, elle, est à reprendre de votre note. Essai : `donnees.sh`, étape `retour`.

**Serveur installé avec une ISO du 23 décembre 2026 ou d'avant, sans miroir** : `/srv/burrow` y fait partie du système, et un retour
arrière retire ce qui a été ajouté depuis. Pour passer à la bonne disposition : `gulo-burrow hors-site <dossier>` sur un disque
USB, noter la phrase, réinstaller avec une ISO plus récente, puis restaurer. `findmnt /srv` affiche `@srv` quand c'est fait.

## Non fait

Retrait avec export, ajout d'un conteneur Quadlet « hors catalogue », retrait et restauration d'un service
par un bouton de la page web (elle donne la commande de restauration à copier), les autres services du tableau du prompt 71, `borgbackup` (retiré), clés `libpam-u2f`,
UPS (`nut-client` installé, arrêté), Burrow comme cible de sauvegarde de Kit, Den, Frenzy, sauvegarde hors site par SFTP
(il faudrait `openssh-client`), restauration mensuelle complète (le contrôle mensuel relit un douzième des données),
chien de garde matériel, miroir du disque système, retrait d'un appareil WireGuard (à la main dans `wg0.conf`), test du
retour arrière automatique sur une ISO installée (essayé dans une couche du système installé, fichiers de l'arbre posés).
