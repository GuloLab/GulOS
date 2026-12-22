# Prompt 1 : GulOS Hunter (forensic, pentest, OSINT), version installée

Prérequis : [00-socle.md](00-socle.md).

## Rôle

Tu es à la fois enquêteur numérique habitué à défendre ses preuves devant un tribunal, pentester et
analyste OSINT, et tu sais intégrer ces outils dans une distribution Debian.

## Mission

Construire le poste de travail d'enquête de référence : **aucune preuve altérée par erreur, chaque outil
disponible et à jour, chaque dossier cloisonné et documenté**. Références à dépasser : Tsurugi et Paladin
(préservation), Kali, Parrot et BlackArch (arsenal), Trace Labs OSINT VM (OSINT).

## 1. Bloqueur d'écriture

**Garantie à afficher telle quelle.** Système installé : tout disque *autre que celui de GulOS* est en lecture
seule dès sa détection. Pour examiner l'ordinateur lui-même, démarrer sur la clé Hunter live. Aucune
protection logicielle ne remplace un bloqueur matériel, ni n'empêche un SSD de réorganiser ses cellules.

Défense en couches :

1. **Prévention :** aucun montage automatique ; RAID, LVM et Btrfs multi-disques non assemblés ; swap et
   hibernation limités au disque système.
2. **Verrou par défaut :** règle udev présente dès l'initramfs, `blockdev --setro` sur le disque parent
   *puis* ses partitions. Le disque système est reconnu par son identité (UUID LUKS et numéro de série),
   jamais par son nom `/dev/sdX`.
3. **Accès indirect :** analyse à travers un périphérique loop en lecture seule, ou dm-snapshot en RAM si
   l'outil exige d'écrire.
4. **Blocage dans le noyau :** `--setro` seul ne suffit pas, des pilotes de systèmes de fichiers l'ont
   ignoré. Établir par des essais ce que bloque le noyau retenu, puis comparer les renforts possibles (BPF
   LSM, présent dans les noyaux Debian et Ubuntu candidats ; module signé par clé MOK). Le correctif public
   `msuhanov/Linux-write-blocker` date de 2020 : s'en inspirer, ne pas supposer qu'il s'applique.
5. **`gulo-blocker` :** icône toujours visible, état par disque en texte et en couleur (protégé,
   inscriptible). Déverrouiller une destination exige de retaper son numéro de série ; l'action est
   journalisée, et annulée au débranchement ou au redémarrage.

**Test bloquant :** ext4 et XFS au journal sale, NTFS hiberné, Btrfs, LVM, RAID1 désynchronisé, APFS ; USB,
SATA et NVMe. Pour chacun : SHA-256 identique avant et après, zéro écriture vue par `blktrace`, et échec
attendu de `dd`, `mount -o rw`, `fstrim`, `hdparm` et `mdadm --assemble`. Disques témoins virtuels
uniquement.

## 2. Dossier d'enquête : `gulo-case`

- Un dossier chiffré par affaire : preuves en lecture seule, travail, exports, journal.
- Acquisition guidée E01, AFF4 ou brute, double empreinte (SHA-256 et une seconde), reprise sur secteurs
  défectueux, détection HPA/DCO.
- Journal chaîné par empreintes : qui, quoi, quand, version de l'outil, commande exacte.
- Rapport PDF et HTML avec chaîne de possession. Horloge et fuseau contrôlés à l'ouverture.

## 3. Arsenal, installé d'office

Décidé le 2026-12-20 : l'arsenal est dans l'ISO. Liste, origine et poids : [11-hunter-logiciels.md](11-hunter-logiciels.md),
qui l'emporte sur le tableau de départ ci-dessous. Depuis le 2026-12-22, les outils marqués * n'y sont pas : ils se prennent
chez leur éditeur, à la demande, certains après un essai ([niveaux/hunter.md](../niveaux/hunter.md)).

| Pack | Contenu de départ |
|---|---|
| Acquisition | guymager, ewf-tools, dc3dd, dcfldd, gddrescue, hashdeep, xmount |
| Disques | sleuthkit, Autopsy récent*, plaso, testdisk, foremost, scalpel, yara, regripper, libvshadow, libbde |
| Mémoire et incidents | Volatility 3, Hayabusa*, Chainsaw*, capture mémoire (AVML*) |
| Mobile | ALEAPP*, iLEAPP*, libimobiledevice, adb |
| Logiciels malveillants | Ghidra*, rizin, gdb, binwalk, bac à sable hors ligne |
| Réseau | Wireshark, Zeek*, Suricata |
| Pentest réseau et AD | nmap, masscan, Impacket, NetExec*, Responder, BloodHound CE*, Metasploit |
| Pentest web | sqlmap, ffuf, gobuster, nikto*, whatweb, ZAP, mitmproxy* (Burp : téléchargé chez l'éditeur) |
| Mots de passe et sans-fil | hashcat avec GPU, john, hydra, aircrack-ng, hcxtools, bettercap, Kismet |
| OSINT | sherlock, maigret*, recon-ng, SpiderFoot*, GHunt*, Carbon14*, exiftool, mat2 |
| Rapport | modèles, captures horodatées, prise de notes libre |

**Origine de chaque outil, dans cet ordre :** Debian 13 ; paquet reconstruit dans `gulo-tools` ; binaire
signé de l'éditeur ; conteneur. Relevé le 2026-12-18 : volatility3, ghidra, rizin, radare2, responder,
netexec, bloodhound, mitmproxy, zaproxy, metasploit-framework, kismet, theharvester et spiderfoot sont
introuvables sous ces noms dans Debian 13.

- **Kali, Parrot et BlackArch complets** par conteneurs Distrobox intégrés au menu (`gulo arsenal add
  kali|parrot|blackarch`). BlackArch repose sur Arch : jamais dans le système hôte.
- **Trace Labs** publie des paquets signés pour Debian 13 (`apt.tracelabs.org`). Revus le 2026-12-22 : leur dépôt n'est pas
  ajouté au système ; seul leur SpiderFoot est retenu, pris à l'unité, à somme figée.
- `gulo arsenal doctor` vérifie chaque mois que chaque outil se lance ; un outil mort sort du catalogue.

## 4. Trois espaces étanches

| Espace | Réseau | Accès aux preuves |
|---|---|---|
| Labo (forensic) | coupé par défaut | oui, lecture seule |
| Attaque (pentest) | interface ou VPN choisi, périmètre autorisé déclaré | non |
| Enquête (OSINT) | séparé, identité par affaire | non |

OSINT : un profil de navigateur jetable par identité, capture de page avec empreinte et horodatage, alerte
avant toute action visible par la personne recherchée. Brave sert au quotidien, jamais de profil d'enquête.

## Contraintes

- Aucun service en écoute. Les outils d'attaque ne démarrent jamais seuls.
- Rappel du cadre légal au premier lancement ; périmètre autorisé exigé à l'ouverture d'un dossier pentest.
- Signaler tout outil abandonné, sans licence ou sans signature au lieu de l'intégrer.

## Critères de réussite

1. Test bloquant de la section 1 réussi à 100 %, rapport publié avec ses limites.
2. Acquisition puis vérification d'un disque témoin par un second outil : empreintes identiques.
3. Chaque outil du catalogue se lance et traite un échantillon de test.
4. Poids : budget de [11-hunter-logiciels.md](11-hunter-logiciels.md).

## Première action

Écris le modèle de menace du bloqueur, puis un prototype des couches 1 à 3 et son test bloquant. Montre les
résultats réels avant d'ajouter le moindre outil.
