# Prompt 1 bis : GulOS Hunter, l'arsenal installé d'office

À donner après [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md), [07-catalogue.md](07-catalogue.md) et
[10-hunter.md](10-hunter.md). Pour les logiciels, celui-ci l'emporte. Lire aussi [hunter.md](../hunter.md).

## Rôle

Tu es enquêteur numérique, pentester et analyste OSINT, et tu empaquettes ces outils pour Debian. Tu sais qu'un outil
absent le jour de l'intervention ne vaut rien, et qu'un outil non vérifié vaut encore moins.

## Mission

**Hunter est complet au premier démarrage, sans réseau, en live comme installé.** Référence à dépasser : Tsurugi, Kali et
la VM de Trace Labs, pour les usages, pas pour le nombre d'outils. Un outil entre s'il répond à une tâche réelle, se lance
et traite un échantillon connu.

## 1. Installé par défaut

### Depuis Debian 13

Noms contrôlés et poids simulés le 2026-12-20 (`apt-get -s`, sans « Recommends »). **Rien n'est encore installé ni essayé.**

| Domaine | Paquets | Téléchargé / installé, seul |
|---|---|---|
| **Acquisition** | guymager ewf-tools dc3dd dcfldd gddrescue ddrescueview hashdeep xmount afflib-tools blktrace hdparm nvme-cli sg3-utils lshw dmidecode ssdeep | 16 / 58 Mo |
| **Disques et fichiers** | sleuthkit testdisk plaso yara regripper reglookup chntpw scalpel foremost magicrescue recoverjpeg rifiuti2 ext4magic extundelete dislocker sqlitebrowser okteta pst-utils undbx apfsprogs mdadm lvm2 xfsprogs f2fs-tools, et les outils libyal : libvshadow libbde libfsntfs libfsapfs libfvde libluksde libesedb libevtx libevt libregf liblnk libmsiecf libvhdi libvmdk libqcow libfsxfs libfsext libfshfs libscca (suffixe `-utils`) | 93 / 398 Mo |
| **Mémoire et incidents** | aeskeyfind rsakeyfind lynis unhide clamav rkhunter chkrootkit | 20 / 87 Mo |
| **Mobile** | adb fastboot libimobiledevice-utils libplist-utils ifuse ideviceinstaller apktool androguard heimdall-flash | 204 / 755 Mo |
| **Logiciels malveillants** | gdb edb-debugger binwalk upx-ucl strace ltrace readpe python3-pefile python3-capstone wabt checksec nasm patchelf virt-manager qemu-system-x86 libvirt-daemon-system | 51 / 268 Mo |
| **Réseau** | wireshark tshark tcpdump tcpflow ngrep suricata ettercap-graphical dsniff netsniff-ng python3-scapy mtr-tiny traceroute whois bind9-dnsutils ncat socat p0f ssldump tcpreplay proxychains4 torsocks hping3 fping sslsplit | 48 / 228 Mo |
| **Pentest réseau et AD** | nmap ncrack masscan python3-impacket smbclient smbmap ldap-utils arp-scan netdiscover dnsrecon dnsenum fierce nbtscan onesixtyone snmp krb5-user freerdp3-x11 remmina ike-scan sshuttle rlwrap weevely samdump2 swaks | 33 / 132 Mo |
| **Pentest web** | sqlmap ffuf gobuster dirb dirsearch whatweb wfuzz wafw00f sublist3r sslscan testssl.sh cadaver jq httpie postgresql-client default-mysql-client redis-tools | 41 / 236 Mo |
| **Mots de passe** | hashcat john hydra medusa crunch cewl hashid ophcrack fcrackzip pdfcrack rarcrack bruteforce-luks bruteforce-salted-openssl pocl-opencl-icd mesa-opencl-icd | 183 / 966 Mo |
| **Sans-fil et radio** | aircrack-ng hcxtools hcxdumptool bettercap reaver pixiewps wifite cowpatty bully hostapd iw btscanner ubertooth gqrx-sdr rtl-sdr rtl-433 hackrf inspectrum multimon-ng mfoc mfcuk libnfc-bin | 66 / 312 Mo |
| **OSINT et médias** | sherlock recon-ng libimage-exiftool-perl exiv2 mat2 instaloader yt-dlp gallery-dl ffmpeg imagemagick zbar-tools tesseract-ocr tesseract-ocr-fra ocrmypdf steghide stegseek stegsnow outguess qgis josm gpsbabel httrack urlwatch graphviz geoip-bin mmdb-bin | 376 / 1 440 Mo |
| **Dossier et rapport** | cherrytree zim gtkhash keepassxc flameshot asciinema obs-studio pandoc weasyprint pdfarranger xournalpp libreoffice-writer libreoffice-calc libreoffice-l10n-fr libreoffice-kf6 cryptsetup podman distrobox | 245 / 1 014 Mo |
| **Le tout, dépendances communes comptées une fois** | 1 268 paquets de plus | **1 079 / 4 550 Mo** |

L'ISO passerait donc d'environ 2,2 à 3,3 Go, avant les outils ci-dessous. Le métapaquet `forensics-full` de Debian
ajouterait 323 paquets et 439 Mo : s'en servir pour repérer un manque, pas l'installer, car il dépend de tout son contenu
et retirer un outil retirerait le lot.

### Absents de Debian 13

Version et licence relevées sur GitHub le 2026-12-20. Ordre d'origine du prompt maître : paquet reconstruit, binaire signé
de l'éditeur, conteneur. Vérifier la signature ou l'empreinte de chaque archive, et la figer.

| Domaine | Outils |
|---|---|
| **Disques** | Autopsy 4.23.1, bulk_extractor 2.2.0 (licence à lire) |
| **Mémoire et incidents** | Volatility 3 2.28.2 (licence propre, redistribution à vérifier), AVML 0.22.0 (MIT), Hayabusa 4.5.2 (à lire), Chainsaw 2.18.1 (GPL-3), Velociraptor 0.77.5 (à lire) |
| **Mobile** | ALEAPP et iLEAPP 2026.5.1 (MIT), MVT 2026.12.17 (licence restrictive, à lire), jadx 1.5.7 (Apache-2) |
| **Logiciels malveillants** | Ghidra 12.2 (Apache-2), rizin 0.9.1 et Cutter 2.5.0 (LGPL-3, GPL-3), capa 10.0.0 et FLOSS 3.2.0 (Apache-2), Detect It Easy (MIT), oletools 0.60.2 (à lire, dernière version en 2024) |
| **Réseau** | Zeek 9.0.2 (à lire), mitmproxy 12.3.2 (MIT) |
| **Pentest AD** | NetExec 1.5.1 (BSD-2), Responder (GPL-3), Certipy 5.1.0 (MIT), evil-winrm 4.1 (LGPL-3), enum4linux-ng 1.3.10 (GPL-3), BloodHound CE 9.11.2 (Apache-2, conteneur), Chisel 1.13.1 (MIT), Ligolo-ng 0.9.3 (GPL-3), Metasploit (à lire) |
| **Pentest web** | ZAP 2.17.1 (Apache-2), nuclei 3.11.1, httpx 1.13.1, subfinder 2.17.0 et feroxbuster 2.14.0 (MIT), amass 5.1.3 (à lire), SecLists 2026.2 (MIT, poids à mesurer) |
| **Radio** | Kismet (à lire), client Proxmark3 4.23346 (GPL-3) |
| **OSINT** | maigret 0.6.7 (MIT), theHarvester 4.11.1 (GPL-2), paquets Trace Labs 2026.10, SingleFile 1.48.0 (AGPL-3) pour archiver une page |

**Où va chaque outil** (décidé le 22 décembre 2026, détail et raisons dans [niveaux/hunter.md](../niveaux/hunter.md)) :

- **Dans l'ISO :** Volatility 3, et les 15 outils recompilés par `gulo-tools` (liste dans `tools/gulo-tools/paquets`), dès
  qu'ils se construisent. Metasploit se recompile sans les bibliothèques d'Oracle, propriétaires.
- **Chez l'éditeur, à la demande, par `gulo setup` :** AVML, Hayabusa, Velociraptor, ALEAPP, iLEAPP, MVT, capa, FLOSS,
  oletools, maigret, SingleFile, PhoneInfoga ; et onze outils dont les sources prennent des bibliothèques sur le réseau à la
  compilation, que `gulo-tools` fait sans réseau : Ghidra, Chainsaw, NetExec, Nuclei, httpx, Subfinder, feroxbuster, Amass,
  mitmproxy, ligolo-ng, evil-winrm-py. Les versions figées dans `packages/catalogue.yaml` l'emportent sur ce tableau.
- **Chez l'éditeur, au premier lancement :** BloodHound, par `gulo-bloodhound` (Podman, images figées par empreinte).
- **Chez l'éditeur aussi, mais pas encore proposés :** Autopsy, Zeek, SpiderFoot, GHunt et Carbon14, après un essai
  concluant ; SecLists, quand `gulo setup` saura l'installer.

**Pas par défaut, avec la raison :**

- **holehe** (dernier changement en 2024) : refusé. `gulo setup` n'installe un outil Python que depuis des roues, et la sienne
  manque. À revoir si une version installable paraît.
- **evil-winrm** (seulement en gems Ruby) et **theHarvester** (seulement en code source) : refusés. evil-winrm-py remplace le
  premier. Le paquet PyPI « theHarvester » date de 2019 : ne pas l'utiliser.
- **SpiderFoot** (plus de changement depuis 2023) : pris dans le paquet de Trace Labs, dont les dépendances sont récentes.
- **Autres paquets de Trace Labs** : refusés. Leur maigret est en retard sur le nôtre ; metagoofil et la liste de sites de
  WhatsMyName sont archivés ; `tlosint-config` change Firefox et le bureau.
- **PhoneInfoga** (2.11.0, 2024, plus entretenu par son auteur) : chez l'éditeur, à la demande.
- **WPScan** (usage commercial restreint) et **nikto** (bases non redistribuables) : jamais dans l'ISO ; chez l'éditeur, quand
  `gulo setup` saura les installer.
- **Burp Suite, Maltego, Obsidian** : propriétaires, téléchargés chez l'éditeur à la demande.
- **Attaque par saturation, hameçonnage de masse, centres de commande à distance** : ni installés ni proposés par GulOS.

## 2. Trois espaces, un seul jeu de paquets

Tout installer ne doit pas tout mélanger. Recommandation de départ : les paquets sont installés une fois, et chaque espace
est **un compte système et un espace réseau à part**, ouvert par une icône et une couleur.

| Espace | Voit dans son menu | Réseau | Lit les preuves |
|---|---|---|---|
| **Labo** | acquisition, disques, mémoire, mobile, logiciels malveillants, rapport | coupé | oui |
| **Attaque** | réseau, pentest, mots de passe, sans-fil | interface ou VPN choisi, périmètre déclaré | non |
| **Enquête** | OSINT, cartes, capture de pages | séparé, une identité par affaire | non |

Un échantillon malveillant ne s'exécute que dans une VM sans réseau. Aucun service installé ne démarre seul : contrôler au
moins `suricata`, `clamav`, `libvirt`, `tor` et `hostapd`. Le bloqueur d'écriture garde la priorité sur tout paquet :
`mdadm`, `lvm2` et `virt-manager` sont dans la liste, donc rejouer `tests/bloqueur.sh`.

## 3. Proposé à l'installation

- Aucun recommandé : tout l'essentiel est là. La page commence par **une question**, « Quel est ton métier ? » (forensic,
  pentest, OSINT, tout), qui règle le menu et l'accueil **sans rien retirer**.
- Au choix : données volumineuses (listes de mots, cartes, échantillons `forensics-samples-all`, 212 Mo), pilotes de calcul
  NVIDIA et AMD pour hashcat, Tor Browser, navigateurs d'enquête, puis le catalogue commun.
- `gulo arsenal add kali|parrot|blackarch` : la distribution entière dans un conteneur, pour l'outil rare.

## 4. Gestionnaire : `gulo arsenal`

Une fenêtre et une commande, qui s'appuient sur APT et `gulo setup` ; Discover reste pour les applications ordinaires.

1. Liste par domaine et par espace : version, origine, licence, dernier essai réussi, recherche par tâche (« lire un
   registre Windows ») autant que par nom.
2. `gulo arsenal doctor` lance chaque outil sur un échantillon connu et note le résultat.
3. **`gulo arsenal geler <affaire>`** : inscrit au dossier les versions exactes et refuse leur mise à jour tant que
   l'affaire est ouverte. Les correctifs de sécurité du système continuent.
4. Les règles (YARA, Sigma, ClamAV, nuclei) ont une version et une date, comme les outils.
5. Retirer un domaine entier en un geste, le remettre de même.

## 5. Personnalisable

Profil de métier modifiable à tout moment, favoris, outils ajoutés par l'utilisateur dans `gulo-tools` local, modèle de
rapport à son en-tête, export de la liste pour équiper toute une équipe à l'identique.
**Noyau protégé, en plus du socle :** bloqueur d'écriture, son test, journal des affaires.

## Contraintes

- Aucun dépôt Kali, Parrot ou sid dans l'hôte. Trace Labs non plus : ses paquets sont
  pris un à un, à somme figée.
- Les outils hors Debian vivent chacun dans leur dossier, sans toucher au Python du système.
- Rappel du cadre légal au premier lancement ; périmètre autorisé exigé avant l'espace Attaque ; pour l'OSINT, rappel sur
  les données personnelles.
- Budget : ISO de 5 Go au plus et 14 Go installés, à confirmer par la mesure ; il remplace les 8 Go de `10-hunter.md`.
  Au-delà de 4 Gio, vérifier le fichier SquashFS, les clés en FAT32, Ventoy et la RAM du live.
- Écrire « non vérifié » pour toute licence non lue. Ni commit ni publication sans accord.

## Critères de réussite

1. Sans réseau, en live puis installé : acquérir un disque témoin, en tirer une chronologie, lire une image mémoire,
   désassembler un binaire, cartographier un réseau virtuel, casser une empreinte connue, produire le rapport.
2. `gulo arsenal doctor` : 100 % des outils installés traitent leur échantillon ; un échec retire l'outil ou l'écrit.
3. `tests/bloqueur.sh` toujours à 423 sur 423 avec l'arsenal complet.
4. Aucun port en écoute au repos ; depuis Attaque et Enquête, la lecture d'une preuve échoue.
5. Retirer dix outils un à un n'en emporte aucun autre.

## Format de sortie

`outil | domaine | espace | origine et version | licence | poids | échantillon et résultat`, puis refus, services coupés,
poids réel de l'ISO, et ce que Kali ou Tsurugi font encore mieux.

## Première action

Construis un Hunter d'essai avec **la seule liste Debian** ci-dessus. Mesure l'ISO, le disque et la RAM, liste les services
lancés, rejoue le bloqueur et lance `doctor` sur dix outils. Rends les résultats et attends l'accord avant `gulo-tools`.
