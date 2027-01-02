# Hunter : bloqueur d'écriture

Répond à la première action de [prompts/10-hunter.md](prompts/10-hunter.md) : modèle de menace, prototype des couches 1
à 4, test bloquant. Aucun outil d'enquête n'est ajouté avant ce résultat.

## Garantie

> Système installé : tout disque autre que celui de GulOS est en lecture seule dès sa détection. Pour examiner
> l'ordinateur lui-même, démarrer sur la clé Hunter live. Aucune protection logicielle ne remplace un bloqueur
> matériel, ni n'empêche un SSD de réorganiser ses cellules.

## Modèle de menace

**À protéger :** chaque octet d'un disque qui n'est pas celui de GulOS, du branchement au débranchement.

**Adversaire :** l'erreur, pas la malveillance. Un enquêteur pressé, un bureau trop serviable, un outil qui « répare »
sans le dire. Quelqu'un qui est administrateur et veut écrire y arrivera toujours.

| D'où vient l'écriture | Exemple | Réponse |
|---|---|---|
| Le système, sans action | montage automatique, RAID ou LVM réassemblé, swap, reprise d'hibernation | couches 1 et 2 |
| Un montage « en lecture seule » | ext4, XFS et Btrfs rejouent leur journal même avec `ro` | couche 2 |
| Une commande mal tapée | `dd`, `mkfs`, `wipefs`, `fsck -y` sur le mauvais disque | couche 2 |
| Un périphérique posé sur la preuve | volume LVM, dm, RAID : le noyau laisse passer leurs écritures | couche 2, étendue aux périphériques empilés |
| Une commande envoyée droit au disque | `hdparm`, `sg_dd`, `nvme` : l'état « lecture seule » ne les concerne pas | couche 4 |
| Un disque qui se fait passer pour celui de GulOS | clone du disque système branché comme preuve | série **et** UUID exigés ; sans quoi, verrouillé |
| Un disque rebranché après avoir été déverrouillé | même nom `/dev/sdb`, autre disque | déverrouillage lié au branchement, pas au nom |

**Hors de portée :** micrologiciel du disque (ramasse-miettes d'un SSD, compteurs SMART, secteurs réalloués) ;
démarrage de l'ordinateur suspect sur son propre disque ; administrateur malveillant ; noyau compromis ; écriture
entre l'apparition du disque et la première règle udev (aucun programme ne le connaît encore, seule la table des
partitions est lue) ; matériel branché avant le démarrage de Hunter et touché par le micrologiciel du PC.

## Prototype

- `gulo-blocker` : un script, appelé par udev dès l'initramfs. Tout est verrouillé d'abord, le disque système est
  reconnu ensuite : un échec laisse donc le disque fermé.
- `01-gulos-blocker.rules` verrouille ; `61-gulos-blocker.rules` reconnaît le disque de GulOS et écarte RAID, LVM,
  Btrfs et systemd des autres.
- `/etc/gulos/bloqueur.conf` : série et UUID du disque système, relevés à l'installation. Absent en live : tout est
  verrouillé, la clé de démarrage comprise.
- `bloqueur.bpf.c`, chargé par `gulos-bloqueur.service` : programme BPF LSM qui refuse toute commande directe au disque
  hors d'une liste de lectures (identité, SMART, HPA et DCO). Il vaut pour tous les disques, celui de GulOS et un
  disque déverrouillé compris : pour un effacement sécurisé par `hdparm` ou `nvme format`, démarrer avec
  `gulos.blocker=0`. Il refuse aussi d'assembler un RAID sur de vrais disques : l'assembler sur des copies.
- `gulo-blocker vue` : périphérique loop en lecture seule. `gulo-blocker copie` : dm-snapshot dont les écritures restent
  en mémoire.
- Installation depuis le live : le disque à installer s'ouvre en retapant son numéro de série.
- **Réseau coupé** : les deux premières entrées du menu live (française et anglaise, touche `r`) démarrent sans NetworkManager, modem ni Bluetooth.
  Rien ne sort du PC examiné. Pour retrouver le réseau, redémarrer sur l'entrée ordinaire.
- Hunter ne s'annonce pas non plus sur le réseau : mDNS (`avahi-daemon`) et la recherche d'imprimantes (`cups-browsed`) sont arrêtés. Pour
  imprimer : `sudo systemctl enable --now avahi-daemon cups-browsed`. Master garde ces services, que Den utilise.
- Secours : `gulos.blocker=0` dans la ligne du noyau désactive tout, et `gulo-blocker etat` le dit.
- Couche 5, `org.gulos.bloqueur` : applet de la barre de Plasma, toujours visible (bouclier vert, rouge dès qu'un disque
  est inscriptible ou que le bloqueur est coupé). Elle lit `gulo-blocker liste`, donc `/sys/block/*/ro`, toutes les
  2 s, et affiche chaque disque en texte et en couleur. « Déverrouiller… » demande de retaper la série ; le bouton
  reste grisé tant qu'elle diffère, puis polkit demande le mot de passe à chaque fois (`org.gulos.bloqueur`, sans
  mémoire). `gulo-blocker` inscrit au journal qui a ouvert ou refermé quel disque, par `sudo` comme par `pkexec`.
  Couleurs du thème de Plasma : elles suivent le clair et le sombre.

## Test bloquant

`tests/bloqueur.sh` démarre une VM par bus (USB branché à chaud, SATA, NVMe) avec neuf disques témoins virtuels, puis
tente d'y écrire par tous les moyens ci-dessus. La preuve vient de l'extérieur de la VM : SHA-256 des fichiers avant et
après, et compteurs d'écritures de QEMU. `blktrace` la recoupe de l'intérieur.

| Passe du 2026-12-20, 27 disques | Essais conformes | Disques modifiés |
|---|---|---|
| Couches 1 à 3 seules | échec | 27 : `hdparm`, `sg_*` et `nvme` passent ; `mdadm --assemble` aboutit |
| Témoin, bloqueur coupé | échec, voulu | 27 : montages, réparations, `dd`, `wipefs`, `fstrim` et les autres aboutissent |
| Couches 1 à 4, système installé | 420 sur 420 | 0, et 0 écriture reçue |
| Idem sous Secure Boot | 420 sur 420 | 0, et 0 écriture reçue |
| ISO finale, live | 423 sur 423 | 0, et 0 écriture reçue |
| ISO finale, installée chiffrée, sous Secure Boot | 423 sur 423 | 0, et 0 écriture reçue |

Passe du 2026-12-29, ISO reconstruite avec les finitions, en live, puis installée sous Secure Boot : 429 sur 429 les deux fois, dont les commandes brutes vers une carte SD ou une
mémoire eMMC, désormais refusées. Et si le disque du système tarde au démarrage, l'initramfs n'assemble plus les RAID branchés.

Le bus USB de l'ISO finale a été rejoué six fois de plus en live : 129 sur 129 à chaque passe.

Deux passes live, sur des ISO antérieures, ont eu chacune un essai non conforme en USB ; aucun disque n'a été modifié :

- copie en mémoire impossible à refermer, car encore lue par un autre programme : corrigé, la fermeture réessaie ;
- preuve NTFS « occupée » au montage, une fois : **cause non trouvée**, jamais revu en neuf passes live suivantes. Le test
  signale désormais tout montage fait par un autre programme que lui ; il n'en a vu aucun.

Les essais « conformes » comprennent des lectures qui doivent rester possibles : preuve relue sans rejouer le journal,
identité, SMART, HPA, copie en mémoire écrite puis refermée.

Essayé aussi, hors de ce test : clone du disque système présent au démarrage (verrouillé, intact, jamais monté à la place
de l'original) ; mauvaise série refusée ; disque déverrouillé puis rebranché (de nouveau fermé) ; RAID assemblé et écrit
sur des copies ; installation depuis le live, série retapée.

## Limites

- Disques **virtuels** seulement. Vrais boîtiers USB, SSD, cartes mémoire et disques à secteurs défectueux : non essayés.
- Sous Secure Boot, `blktrace` est interdit par le noyau : la preuve y repose sur les empreintes et les compteurs de QEMU.
- APFS n'a pas de pilote dans le noyau : seules les écritures brutes y sont essayées.
- Programmes 32 bits et `io_uring` : refusés par le programme, sans essai dédié.
- `/dev/sgX` ne s'ouvre qu'en lecture : les outils qui l'exigent en écriture échouent, même pour lire. Utiliser `/dev/sdX`.
- Le micrologiciel des disques ne se met pas à jour depuis Hunter (`fwupd`) : la couche 4 refuse ces commandes.
- Un administrateur peut retirer le bloqueur : il protège de l'erreur, pas de l'intention.
- Sans numéro de série, un clone du disque de GulOS n'est pas distingué de l'original.

### Couche 5 : icône et fenêtre de déverrouillage

`tests/bloqueur-icone.sh <disque.qcow2>` démarre un Hunter installé, ouvre la session, branche un disque témoin USB à
chaud, puis passe par l'icône comme un enquêteur : clics, série tapée au clavier, mot de passe. L'état est relu en
root dans la VM, et la couleur de l'icône sur l'écran (étapes en images dans le dossier de la VM).

| Passe du 2026-12-21, Hunter installé chiffré + couche de la branche | Résultat |
|---|---|
| Icône visible et verte à l'ouverture de session (compte existant, applet ajoutée seule) | conforme |
| Témoin branché : protégé ; série fausse : reste protégé, bouton grisé | conforme |
| Bonne série et mot de passe : inscriptible, icône rouge, journal « déverrouillé : sda, série TEMOIN01, par test » | conforme |
| Débranché puis rebranché : protégé, icône verte ; déverrouillé puis redémarré : protégé | conforme |
| Empreinte du témoin | inchangée |
| `tests/bloqueur.sh` rejoué sur la même couche (initramfs régénéré) | 423 essais conformes sur 423 |

## Dossier d'affaire : `gulo-case`

`gulo-case nouvelle <affaire> [--sur <dossier>] [--taille Go] [--pentest <périmètre>]` crée `~/Affaires/<affaire>.luks` (LUKS2, fichier
creux) et l'ouvre sur `~/Affaires/<affaire>` : `preuves/`, `travail/`, `notes/`, `exports/`, `journal/`. Puis
`ouvrir`, `fermer`, `acquerir <affaire> <disque> [e01|brut]`, `lancer <affaire> <outil...>`, `note`, `verifier`,
`rapport`, `liste`. Rappel du cadre légal à la première affaire ; horloge relevée (écart avec l'horloge matérielle) à
chaque ouverture.

- **Sur un disque branché** (`--sur <dossier>`) : le conteneur est écrit sur ce disque, et `~/Affaires/<affaire>.luks` devient un
  lien. C'est le seul moyen d'acquérir un disque entier en live, où `~/Affaires` est en mémoire vive et disparaît à l'arrêt ;
  sans `--sur`, le live le dit et ne prend que la moitié de la mémoire libre. Hunter protège tout disque branché, celui-ci
  compris : le déverrouiller (icône du bloqueur, ou `sudo gulo-blocker deverrouiller <série>`), puis le monter. Sans
  `--taille`, le conteneur peut prendre tout le disque, moins 1 Go. FAT32 est refusé (4 Go au plus par fichier) ; exFAT
  convient, mais la place y est prise d'un coup. Disque monté ailleurs : `gulo-case ouvrir <affaire> --sur <dossier>`.
- **Journal** `journal/journal.tsv` : une ligne par action (date, compte, outil et version, commande), chaînée par
  l'empreinte SHA-256 de la ligne précédente ; `chattr +a` : en ajout seul, même pour root. `verifier` refait la
  chaîne et l'empreinte de chaque preuve.
- **Acquisition** : identité du disque, HPA et DCO (`hdparm`), lecture seule vérifiée ; image brute par `dc3dd`
  (SHA-256 et SHA-1) ou E01 par `ewfacquire` (vérifiée par `ewfverify`) ; disque relu par `sha256sum` ; preuve en
  `0444` et `chattr +i`. Un secteur illisible n'arrête pas l'acquisition : il est remis à zéro et compté
  (`secteurs_illisibles=`). `dc3dd` ne remet à zéro que le secteur ; `ewfacquire` remet à zéro le bloc de 64 Kio qui
  le contient (128 secteurs pour un seul illisible, `-g` n'y change rien) : sur un disque abîmé, préférer `brut`.
- **Rapport** : `exports/rapport-<affaire>-<date>.html`, puis PDF par `weasyprint` : preuves, empreintes, chaîne de
  possession (le journal). Il dit si chaque disque était en lecture seule à l'acquisition, et si ce système a un bloqueur :
  Master installé n'en a pas.
- **Dossier reçu d'un tiers** : ses fichiers sont lus comme du texte et contrôlés champ par champ ; un champ qui n'a pas la forme
  attendue est signalé. Un dossier dont `preuves/`, `journal/` ou `exports/` est un lien n'est pas ouvert.
- **Heure de l'ordinateur examiné** : en live, Hunter ne prend pas l'heure sur le réseau, car le noyau la recopierait dans
  l'horloge matérielle. Si cette horloge est fausse, l'heure du live l'est aussi et des sites en HTTPS peuvent être refusés :
  `sudo date -s "2026-12-24 10:00"` corrige la session sans toucher l'horloge matérielle (`timedatectl`, lui, l'écrirait).
  Essai : `editions/hunter/tests/horloge.sh <iso>`.
- AFF4 n'est pas dans Debian : E01 et brut seulement.
- **Acquisition interrompue** (disque qui lâche, câble débranché, dossier plein) : ce qui a été lu est gardé sous son numéro, en lecture
  seule, avec un fichier `P001.partielle` et sans empreintes ; le rapport la montre comme partielle. La suivante prend un autre numéro :
  rien n'est jamais écrasé.

`editions/hunter/tests/case.sh <disque.qcow2>` démarre un Hunter installé avec deux témoins SATA de 64 Mo de données
aléatoires, dont l'un a un secteur illisible à chaque lecture (QEMU `blkdebug`). L'empreinte attendue est calculée par
l'hôte ; les écritures reçues sont comptées par QEMU.

Passe du 2026-12-24, sur l'ISO du jour installée en clair : 30 vérifications sur 30, dont le dossier reçu d'un tiers ; espaces
9 sur 9 ; bloqueur en live 423 sur 423 ; `horloge.sh`, trois passages sur trois.

Passe du 2026-12-29, avec `--sur` : 38 vérifications sur 38 (disque protégé, FAT32 et mémoire vive refusés, disque absent dit,
dossier rouvert depuis un autre point de montage). En live, 6 Go de mémoire : disque de 7 Go acquis vers un second disque, image
identique, aucune écriture reçue par le témoin. Rejoué le même jour après les finitions : 42 sur 42, dont l'acquisition coupée en
route, gardée comme partielle, et la numérotation qui ne réutilise aucun numéro.

| Passe du 2026-12-21, Hunter installé chiffré + couche de la branche | Résultat |
|---|---|
| Dossier chiffré créé, ouvert, horloge relevée ; refermé ; phrase fausse refusée | conforme |
| Images brute et E01 du témoin sain : empreinte de l'hôte ; disque relu identique ; HPA et DCO relevés | conforme |
| Témoin abîmé, brut : image complète, secteur noté, remis à zéro, le reste identique | conforme |
| Témoin abîmé, E01 : acquisition menée au bout, secteurs notés | conforme |
| `lancer` : outil, version et commande au journal ; `verifier` : chaîne et 4 preuves intactes | conforme |
| Preuve immuable et journal en ajout seul : root lui-même est refusé tant qu'il n'ôte pas l'attribut (`chattr`) ; une retouche faite ainsi est détectée par la chaîne d'empreintes, elle n'est pas empêchée | conforme |
| Rapport HTML et PDF | conforme |
| Témoins : écritures reçues (QEMU) ; empreintes | 0 ; inchangées |

## Arsenal

240 paquets de Debian 13 (`main` seulement, vérifié sur l'index de trixie), un domaine par ligne dans
`editions/hunter/config/package-lists/hunter.list.chroot`. Aucun ne démarre seul : le crochet `0570-arsenal` désactive
les services, sockets et minuteries que ces paquets activent (suricata, mises à jour de ClamAV, libvirt, podman,
surveillance mdadm et LVM, chkrootkit, lynis…) ; chacun se lance à la demande. Pour une VM d'analyse :
`sudo systemctl start libvirtd`, puis virt-manager. Disque qcow2, BIOS et UEFI
essayés le 27 décembre 2026 sur Hunter installé, en ligne de commande (`virt-install`). `gulo-arsenal doctor [outil...]` passe
16 outils sur un échantillon fabriqué sur place, sans réseau. Le john de Debian est la version de base (md5crypt,
bcrypt, DES… pas raw-md5) ; hashcat calcule en OpenCL sur le processeur (pocl) sans carte graphique.

**Capturer sans `sudo`.** Le compte créé à l'installation, comme celui de la session live, est dans les groupes `wireshark` et
`tcpdump` : Wireshark et Kismet écoutent les cartes sans droits d'administrateur. Un compte ajouté plus tard :
`sudo usermod -aG wireshark,tcpdump <compte>`, puis rouvrir la session.

**Suricata et ClamAV : leurs bases ne sont pas dans l'ISO.** Sans elles, Suricata n'alerte sur rien et ClamAV ne trouve rien. À
charger avant l'intervention : `sudo suricata-update`, puis `sudo suricata -r capture.pcap -l <dossier>` ; `sudo freshclam`.
`gulo arsenal liste` finit par la date de chaque base.

**Retirés le 29 décembre 2026 :** radare2 (rizin et Cutter font le même travail, et la version reprise de Kali porte une faille
connue), extundelete (ext4magic et TestDisk restent), sublist3r (ses sources en ligne ne répondent plus ; dnsrecon reste).

**Volatility 3 et les mémoires de Windows : à préparer avant l'intervention.** Pour lire l'image mémoire d'un Windows, Volatility a
besoin des symboles de sa version exacte. Il va les chercher en ligne chez Microsoft : sur place, sans réseau, `vol` ne liste
aucun processus. « Compléter GulOS » propose « Volatility 3, symboles Windows » (840 Mo), le lot publié par l'éditeur ; il
s'installe avec Volatility et sert hors ligne. Faire une première analyse avant de partir : elle parcourt tout le lot (3 min dans une
VM), les suivantes prennent quelques secondes. **Ce lot s'arrête à octobre 2019 : il ne couvre ni Windows 11, ni les versions de
Windows 10 sorties depuis.** Pour celles-là, analyser une fois, en ligne, une image de la même version (`vol -f image.raw
windows.pslist`) : Volatility garde les symboles téléchargés dans `~/.cache/volatility3`. En live, ce qui est installé
disparaît à l'arrêt : partir d'un Hunter installé.

| Passe du 2026-12-21, Hunter installé chiffré + couche + arsenal installé par apt | Résultat |
|---|---|
| `gulo-arsenal doctor`, compte test | 13 sur 13 |
| Unités activées en plus après le crochet | `machines.target`, `system-xfs_scrub.slice` (ni service ni minuterie) |
| Services en marche et ports en écoute en plus, au redémarrage | aucun |
| Disque occupé ; mémoire au repos sans session | +4 071 Mo (3 405 → 7 476) ; ~700 Mo, inchangée |

Taille de l'ISO publiée : 3,55 Go (budget 5 Go). Retrait de dix outils un à un (`apt-get -s remove`) :
nmap, wireshark, sleuthkit, hashcat, john, gdb, binwalk, yara et sqlmap n'emportent aucun autre outil de la liste ;
aircrack-ng emporte wifite et bully, qui en dépendent.

## Trois espaces : `gulo-espace`

Même compte et même bureau ; chaque espace est une unité `systemd-run` (lancée par pkexec, `auth_admin_keep`) dont le
réseau et la vue des fichiers sont imposés par le noyau. Ce qui s'y lance les garde, y compris par `sudo`. **Exceptions** : ce qu'un
service du système démarre à votre place tourne hors de l'espace, avec le réseau de l'ordinateur. C'est le cas d'un `sudo systemctl
start`, d'un `sudo systemd-run`, et surtout **des VM de libvirt** (virt-manager, `virsh`), même lancées depuis le Labo : pour
analyser un programme suspect, retirer la carte réseau de la VM, ou la mettre sur un réseau isolé.

Du bureau, un espace ne voit que l'écran, le son, l'accessibilité (Orca) et les notifications : le reste du bus de session est
filtré (`xdg-dbus-proxy`). Un programme de l'espace ne peut donc pas faire ouvrir un lien ou un fichier par une application du
bureau. Conséquence : un lien cliqué dans le Labo ne s'ouvre pas dans le navigateur déjà ouvert, et c'est voulu.


- **Labo** (vert) : `PrivateNetwork=yes`, réseau coupé ; lit les preuves.
- **Attaque** (rouge) : `gulo-espace attaque <affaire>`, affaire de pentest seulement ; espace réseau `gulos-attaque`
  dont la sortie (chaîne `inet filter gulos_attaque`) n'autorise que le DNS et les adresses du périmètre déclaré à la
  création de l'affaire, le reste est compté puis refusé. **Hôte exclu par le contrat :** un « ! » devant son adresse,
  `--pentest "10.0.0.0/24, !10.0.0.5"` ; il est bloqué avant tout le reste, serveur de noms compris : si c'est lui, aucun nom ne
  se résout plus dans l'espace, qui le dit. Un « ! » par adresse : `!(a, b)` et une exclusion écrite en toutes lettres (« sauf »,
  « hors », « sans », « not »…) sont refusés à la création, et une exclusion illisible n'ouvre rien ; `~/Affaires` inaccessible.
  Deux façons de sortir :
  - **d'office**, à travers l'ordinateur, par la route de chaque cible : un VPN déjà connecté (`tun0`, `wg0`) est donc suivi. Une
    cible du périmètre qui se connecte à l'ordinateur (`nc -l`, retour de Metasploit) arrive dans l'espace, qui affiche
    l'adresse à lui donner. ARP, DHCP et le Wi-Fi brut n'y passent pas ;
  - **avec une carte** : `gulo-espace attaque <affaire> --interface <carte>` (menu : « Hunter : Attaque, avec une carte réseau »).
    La carte quitte l'ordinateur pour l'espace : `arp-scan`, `responder`, mode moniteur et injection Wi-Fi marchent. Le périmètre
    reste filtré à la sortie de la carte, paquets fabriqués compris ; ARP et trames Wi-Fi brutes, qui n'ont pas d'adresse IP,
    passent. L'ordinateur perd cette connexion pendant ce temps ; la carte lui revient quand la dernière fenêtre d'Attaque se ferme.
    Le nom des cibles se résout alors par cette carte. L'adresse est reprise telle quelle : si le bail expire, `sudo dhcpcd <carte>`.
- **Enquête** (violet) : espace réseau `gulos-enquete`, sortie libre ; profil de navigateur propre à l'affaire
  (`~/.local/share/gulos/enquete/<affaire>`, alias `navigateur`) ; `~/Affaires` inaccessible ; rappel sur les traces
  visibles par la personne recherchée et sur les données personnelles.

Sans commande, un terminal Konsole titré et coloré à l'espace (menu : « Hunter : Labo », « Hunter : Attaque », « Hunter : Attaque, avec une carte réseau », « Hunter : Enquête » ; depuis le menu, Attaque et Enquête prennent la seule affaire ouverte qui convient).
`gulo-espace etat` dit ce qui est ouvert et le périmètre d'Attaque.

`editions/hunter/tests/espaces.sh <disque.qcow2>` : l'hôte (10.0.2.2:3142) sert de cible autorisée, 192.0.2.1 de cible
hors périmètre.

| Passe du 2026-12-21, Hunter installé chiffré + couche + arsenal | Résultat |
|---|---|
| Affaire de pentest : périmètre au journal ; sans périmètre, refusée | conforme |
| Labo : lit les preuves ; hôte et extérieur injoignables | conforme |
| Attaque : preuves illisibles ; périmètre joint ; hors périmètre bloqué, compté par la règle de refus | conforme |
| Enquête : preuves illisibles ; réseau ouvert ; profil `test:700` | conforme |
| Ports en écoute en plus ; terminal du Labo affiché, marqué | aucun ; conforme |

| Passe du 2026-12-29, Hunter installé + fichiers de la branche : 33 essais conformes sur 33 | Résultat |
|---|---|
| Carte Ethernet confiée : `arp-scan` voit le réseau local ; hors périmètre, bloqué, paquets fabriqués par scapy compris ; carte rendue à la fermeture | conforme |
| Carte Wi-Fi simulée (`mac80211_hwsim`) : mode moniteur, balise d'un point d'accès entendue ; à la fermeture, elle revient en mode ordinaire, sous son nom même si l'outil l'a renommée | conforme |
| Cible du périmètre qui se connecte à l'ordinateur : elle arrive dans l'espace, avec ou sans carte confiée ; cible derrière une route partielle, comme celle d'un VPN (interface `tun0` simulée), jointe | conforme |
| Dans un espace, `systemd-run --user` et ouverture d'un lien dans le navigateur du bureau (témoins hors des espaces : les deux marchent) | refusés |
| Lien ou dossier posé d'avance par un autre programme dans le `/tmp` d'un espace | sans effet, ou ouverture refusée |
| Règles refusées par nftables, ou espace refusé après avoir reçu la carte | la carte revient à l'ordinateur |
| Adresse impossible dans le périmètre (`192.168.1.300`) | ignorée, et dite dans le terminal de l'espace |
| Depuis le menu : choix de la carte, mot de passe, terminal, retour de la connexion (vu à l'écran, à part) | conforme |

Rejoué le même jour avec les exclusions du périmètre : 41 sur 41. Une adresse exclue (`!192.168.1.10`) reste injoignable, avec ou
sans carte confiée ; une exclusion illisible empêche l'ouverture de l'espace.

Non essayé : une vraie carte Wi-Fi, l'injection sur un vrai réseau, un vrai VPN de client.

Écart avec le prompt 11 (§ 2) : un compte système par espace y était recommandé. Ici, même compte, avec des espaces de
noms : la session Wayland reste utilisable, et le confinement réseau et fichiers tient quand même pour tout ce qui est
lancé dans l'espace, sudo compris. Le menu propre à chaque espace n'est pas fait : les outils se lancent depuis le
terminal de l'espace.

## ISO d'essai, preuve finale

Construite depuis `chantier/hunter` après fusion de `main` (661c793), `GULOS_ESSAI=1` (SquashFS en zstd 3) :
3 945 613 312 octets, sous le budget de 5 Go et sous 4 Gio (clé FAT32 possible). Avec xz, l'ISO publiée sera plus petite.

| Passe du 2026-12-21 | Résultat |
|---|---|
| `tests/boot.sh`, BIOS, UEFI, UEFI + Secure Boot | démarrage complet, session, aucun service en échec ; ~1,3 Go de RAM au rapport |
| Live, 4 Go, câble débranché : bloqueur | `actif`, témoin SATA protégé (`ro=1`), icône verte dans la barre |
| Live : unités de l'arsenal activées ; ports en plus (hors avahi et cups) | aucune ; aucun |
| Live : `gulo-arsenal doctor` | 13 sur 13 |
| Live, hors ligne : affaire créée, témoin acquis (empreinte de l'hôte), chronologie (`fls`, `mactime`), rapport HTML et PDF, affaire refermée | conforme ; témoin inchangé |
| Live : mémoire utilisée, session ouverte | 1 540 Mo sur 3 876 |
| `tests/bloqueur.sh` sur l'ISO, arsenal complet | 423 essais conformes sur 423 (USB 129, SATA 156, NVMe 138) |

## Ranger l'arsenal

La liste des paquets est découpée en 14 domaines par des lignes `#@ domaine espace | titre | title`, dans
`package-lists/hunter.list.chroot` et `tools/gulo-tools/paquets`. Le menu et les commandes les lisent : un outil ajouté
sous un domaine apparaît partout.

| Commande | Effet |
|---|---|
| Menu « Hunter : Enquête », « Labo », « Attaque » | Un sous-menu par domaine ; un outil en ligne de commande ouvre un terminal de son espace, avec son mode d'emploi. Rien ne se lance seul |
| `gulo arsenal liste [mots]` | Les outils par domaine, avec leur version |
| `gulo arsenal geler <affaire>` | Retient les versions de l'arsenal pendant l'affaire (`apt-mark hold`) ; la liste et son empreinte vont au dossier |
| `gulo arsenal degeler <affaire>` | Rend les paquets, sauf ceux que l'utilisateur retenait déjà |
| `gulo arsenal retirer <domaine>`, `remettre <domaine>` | Un domaine en un geste. Les outils d'acquisition, de chiffrement et de rapport restent |

À l'installation, la page « Outils » liste les mêmes domaines, tous cochés : un domaine décoché est retiré du système
installé par `gulo arsenal retirer`, sans réseau. `remettre` reprend dans le dépôt de GulOS
ceux que Debian n'a pas (`gulo-tools`). Essayée le 2026-12-22 avec « Mobile » et « Sans-fil et radio » décochés : leurs outils sont absents, leurs
entrées de menu aussi, le reste de l'arsenal est là et aucun service n'est en échec. L'installation a duré 11 min (machine
chargée).

`gulo-bloodhound` (menu « Hunter : Attaque ») ouvre BloodHound le temps d'une fenêtre. Au premier lancement, il télécharge
560 Mo : BloodHound, PostgreSQL et Neo4j, chez leurs éditeurs, figés par empreinte et lancés par Podman sous votre compte.
Il tourne hors de l'espace Attaque, qui ne laisse sortir que vers le périmètre autorisé. Seul ce PC y accède (127.0.0.1:8080). Les données importées restent hors du dossier d'affaire ; `gulo-bloodhound effacer`
les retire. Il demande un Hunter installé, pas une session live.

ZAP enverrait des statistiques à son éditeur au premier lancement : GulOS coupe cet envoi. Il cherche encore ses mises à
jour et ses nouvelles (`cfu.zaproxy.org`, `news.zaproxy.org`).

Les signatures de ClamAV ne sont pas dans l'ISO : `sudo freshclam` les télécharge avant la première analyse.

Un arsenal gelé ne reçoit plus de correctifs de sécurité : dégeler dès l'affaire close.

`gulo-tools` : les outils absents de Debian sont compilés depuis les sources signées de Kali et de Parrot par
`tools/gulo-tools/construire`, sans ajouter leurs dépôts au système ([ADR 0003](adr/0003-fraicheur-materielle.md)). Leurs sources exactes sont
réunies dans `hunter-sources.tar`, publié à côté de l'ISO. Leurs nouvelles
versions viennent du dépôt de GulOS ([ADR 0012](adr/0012-depot-gulos.md)) ; `gulo update` met aussi à jour les outils pris chez leur
éditeur, à la version que GulOS a contrôlée. Un arsenal gelé ne bouge pas.

**Metasploit** est recompilé sans `ruby-oci8`, qui demande les bibliothèques propriétaires d'Oracle. Seuls les modules qui
ouvrent une session SQL chez Oracle s'arrêtent alors, en disant `Failed to load the OCI library`. Ses 223 bibliothèques Ruby
viennent de rubygems.org, à la version et à l'empreinte fixées par `tools/gulo-tools/metasploit-framework.gems`. `msfconsole`
marche sans base de données ; pour garder hôtes et résultats, `sudo msfdb init` démarre PostgreSQL, qui n'écoute que
l'ordinateur et ne démarre pas seul (`sudo msfdb start` après un redémarrage). Dans l'espace Attaque, `msfconsole` ne joint
pas cette base. Essayé le 31 décembre 2026 dans un Hunter live, sur la machine elle-même : console et base avec le compte
ordinaire, balayage de ports, charge fabriquée par `msfvenom`, session Meterpreter ouverte puis fermée.
Dans l'ISO depuis le 2 janvier 2027. Sur un Hunter installé avant, `gulo update` puis `gulo arsenal remettre pentest` l'installent (révision 5 du dépôt,
essayé le 31 décembre : 17 outils sur 17, PostgreSQL éteint, entrée ajoutée au menu).

## Non fait

Déverrouillage par l'icône, espaces : essayés sur un Hunter installé (couche), pas en live. Installation de cette ISO
non refaite (les essais installés reposent sur un Hunter installé plus une couche de la branche).
