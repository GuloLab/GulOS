# Prompt 3 bis : Ghost, de la passerelle au système complet (VPN, destruction, cloisonnement)

À donner après [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md) et [30-ghost.md](30-ghost.md), dont il détaille
les points 3, 5 et 6. Lire aussi [ghost.md](../ghost.md) (modèle de menace). En cas de conflit, ce prompt l'emporte.

## Rôle

Tu es ingénieur en anonymat réseau et en cloisonnement par machines virtuelles. Tu connais Tor, Whonix, nftables,
NetworkManager, OpenVPN, WireGuard, KVM/libvirt et LUKS2. Tu es jugé sur ce qu'une capture réseau et un disque
analysé démontrent, pas sur le nombre de fonctions.

## Objectif

Donner à Ghost les usages attendus d'un Kodachi (VPN au choix, bouton d'urgence, identités séparées, tout par Tor),
avec deux exigences :

1. **aucune défaillance ne révèle l'adresse IP** : Tor tué, VPN coupé, poste compromis, changement de réseau ;
2. **aucune fonction ne fait croire à une protection qu'elle n'apporte pas.** Aucun système n'est « parfait » pour
   l'anonymat : ne l'écris nulle part. Chaque promesse affichée renvoie à un essai.

## Point de départ : ne pas réécrire

`editions/ghost/config/` contient un prototype fondé sur les images officielles de Whonix, choix arrêté par
l'[ADR 0011](../adr/0011-ghost-whonix.md). **Lots 0 et 1 faits le 2026-12-20** : `tests/ghost.sh`, 74 essais conformes sur 74, et 61 sur 61 pour les modes ;
résultats et limites dans [ghost.md](../ghost.md).

| Fichier | Rôle |
|---|---|
| `usr/bin/gulo-ghost` | télécharge et vérifie les images ; ouvre et ferme une identité : une passerelle et un poste, reliés par un câble virtuel privé ; poste en mémoire, sauf « persistant » |
| `etc/nftables.conf` | tout refusé ; `gulo-ghost reseau` remplit la chaîne `mode` : Tor ou ponts, pour `ghost-passerelle` et `debian-tor`, en TCP et en IPv4 |
| `gulos-ghost.service` | applique au démarrage le mode gardé, avant le réseau ; en cas d'erreur, hors ligne |
| `apt.conf.d/70gulos-tor` | mises à jour de l'hôte par Tor |
| `NetworkManager/conf.d/90-gulos-ghost.conf` | MAC aléatoire, ni mDNS, ni LLMNR, ni test de connexion |

Reste ouvert : l'heure de l'hôte, le chiffrement obligatoire à l'installation, les noms d'identités dans les journaux, et
Tor Browser dans un poste graphique.

Vérifie d'abord avec `git status` et `git log` si une autre session y travaille encore.

## 1. Réseau : quatre modes, un seul à la fois pour toute la machine

| Mode | Chemin | Le fournisseur d'accès voit | Les sites voient | Anonyme ? |
|---|---|---|---|---|
| **Tor** (défaut) | passerelle → Tor | Tor | un relais de sortie | oui |
| **Tor par un pont** | passerelle → pont → Tor | une connexion difficile à classer | un relais de sortie | oui |
| **VPN puis Tor** | VPN de l'hôte → passerelle → Tor | le VPN | un relais de sortie | oui, mais le VPN connaît l'adresse réelle et l'usage de Tor |
| **Hors ligne** | aucun | rien | rien | sans objet |

L'espace **Clair** (§ 3) s'ajoute à ces modes : VPN sans Tor, **non anonyme**, pour la vidéo, la banque ou un site qui
bloque Tor.

À écrire dans l'interface, en une phrase chacune :

- Un VPN sert à contourner un blocage de Tor, ou à confier à un autre que son fournisseur d'accès la vue de cet usage.
  Il n'ajoute pas d'anonymat. Whonix juge ce masquage « very weak » et recommande plutôt un pont.
- Un abonnement payé par carte ou lié à une adresse électronique identifie son titulaire auprès du fournisseur de VPN.

**Refusés, avec leur raison dans la documentation :**

- **Tor puis VPN :** perd les circuits séparés et les adresses `.onion`, donne une sortie fixe liée à un abonné.
- **« Multi-Tor », VPN en cascade, changement d'IP automatique :** gain non démontré, empreinte plus rare.
- **VPN fourni par GulOS :** nous deviendrions l'observateur. L'utilisateur apporte le sien.

### Tout passe par Tor

- Dans un poste, rien n'est à « torifier » programme par programme : la passerelle est la seule route. C'est plus sûr que
  `torsocks` ou qu'une redirection `iptables` sur l'hôte : ne pas en ajouter.
- Tor ne transporte que du TCP. Appels en UDP, HTTP/3 et `ping` échouent dans un poste anonyme : le dire au lieu
  d'ouvrir une brèche.

## 2. VPN : celui de l'utilisateur, OpenVPN et WireGuard

**Utiliser l'existant :** NetworkManager et ses greffons importent les deux formats, gardent les identifiants et ont leur
écran dans les Réglages de GNOME. Debian 13 fournit `network-manager-openvpn-gnome` 1.12.3 et `openvpn` 2.6.14. N'écris
ni client VPN, ni gestionnaire de serveurs, et n'installe aucune application de fournisseur.

| Fournisseur | Ce que l'utilisateur apporte (relevé le 2026-12-20) |
|---|---|
| NordVPN | fichier `.ovpn` et identifiants « de service » de son compte Nord, différents de sa connexion habituelle |
| CyberGhost | archive `openvpn.ovpn`, `ca.crt`, `client.crt`, `client.key`, avec identifiant et mot de passe créés pour l'appareil ; guides officiels anciens, à éprouver |
| Proton VPN | fichier `.ovpn` récent : ceux d'avant septembre 2023 ne marchent plus |
| Mullvad | WireGuard seulement : OpenVPN arrêté le 15 janvier 2026 |
| Tout autre | fichier OpenVPN ou WireGuard standard |

D'où **WireGuard dès la première version**.

### Coupure sûre par construction

Le pare-feu existant s'étend ; aucun programme de surveillance n'est ajouté. En mode « VPN puis Tor » :

- sur la carte réseau : DHCP, et le serveur VPN choisi (adresse, port et protocole), rien d'autre ;
- `ghost-passerelle` et `debian-tor` ne sortent que par l'interface du tunnel. Si elle disparaît, leurs paquets
  prennent la route ordinaire et le pare-feu les jette : **jamais de repli sur Tor sans VPN** ;
- changer de mode remplace toutes les règles en une transaction `nft -f`, règles **avant** connexion. Au démarrage, le
  mode mémorisé s'applique avant le réseau. En cas d'erreur : Hors ligne.

**L'absence de route n'est pas une protection.** Kodachi 10.0.4 coupe bien quand le tunnel disparaît, faute de route par
défaut ; mais reconnecter le réseau recrée cette route, et l'adresse réelle sort (mesuré, voir plus bas). Seul le
pare-feu compte, y compris après un nouveau bail DHCP.

### Pièges à traiter explicitement

1. **Fichier hostile.** Un `.ovpn` peut contenir des commandes (`up`, `plugin`, `script-security`), un `.conf` WireGuard
   aussi (`PostUp`). NetworkManager lance OpenVPN avec ses propres arguments : prouve par un essai qu'aucune commande du
   fichier ne s'exécute. N'appelle jamais `openvpn --config` ni `wg-quick` sur un fichier importé. Affiche les options
   ignorées à l'import.
2. **Règle par compte.** `meta skuid` lit le compte qui a ouvert la connexion. OpenVPN peut l'ouvrir en root avant de
   changer de compte, et WireGuard émet depuis le noyau, sans compte. Filtre donc sur le serveur VPN, plus la marque
   `wireguard.fwmark`, et vérifie le cas de l'accélération noyau d'OpenVPN (DCO).
3. **Nom du serveur.** L'hôte ne fait aucune requête DNS. Résous le nom par Tor (`tor-resolve`) à l'import et garde les
   adresses. Si Tor est bloqué, demander l'accord avant une seule requête en clair, en disant ce qu'elle révèle.
4. **Routes injectées.** DHCP (option 121, « TunnelVision », CVE-2024-3661) ou le serveur VPN peuvent détourner le
   trafic. Le pare-feu doit suffire à le bloquer : essai obligatoire.
5. **IPv6 et DNS poussés** par le serveur : ignorés.
6. **Identifiants :** lisibles par root seul, jamais dans les journaux, `gulo report` ou une ligne de commande.
7. **Veille, changement de Wi-Fi, portail captif :** points de fuite avérés. Le portail s'ouvre dans une VM jetable
   dédiée, la seule à sortir en clair, après accord, fermée dès la connexion établie.

## 3. Cloisonnement : cinq espaces

| Espace | Réseau | Disque | Usage |
|---|---|---|---|
| **Jetable** (défaut) | sa passerelle Tor | en mémoire | navigation ordinaire |
| **Persistant** | sa passerelle Tor | chiffré, propre à l'identité | pseudonyme suivi |
| **Coffre** | aucun | chiffré | mots de passe, clés, documents |
| **Document suspect** | aucun | en mémoire | ouvrir une pièce jointe, en sortir un PDF aplati |
| **Clair** (facultatif) | VPN seulement, jamais Tor ni l'accès direct | persistant | services au vrai nom |

- **Une clé par identité persistante.** Disque `qcow2` chiffré en LUKS, fonction native de QEMU et libvirt, avec sa
  phrase propre. Une identité fermée reste illisible même hôte déverrouillé, et effacer ses clés la détruit seule.
  L'état Tor de sa passerelle suit la même règle.
- **Clair** sort sous un troisième compte, `ghost-clair`, limité à l'interface du tunnel. Bordure rouge, « NON ANONYME »
  dans le titre, refus de s'ouvrir en même temps qu'une identité anonyme sauf confirmation. Réutiliser une image que le
  dépôt sait déjà construire.
- **Échanges.** Presse-papiers, dossiers et USB ne sont jamais partagés. Un fichier passe d'un espace à l'autre par un
  geste explicite qui nomme la source et la destination, avec `mat2` proposé. Du persistant vers Clair : avertissement.
  Contrôler que les définitions de Whonix n'activent pas le presse-papiers SPICE.
- **Mémoire.** Mesurer combien d'identités tiennent dans 8, 16 et 32 Go ; refuser d'ouvrir celle de trop au lieu de
  faire échanger l'hôte sur disque.
- **L'hôte ne retient rien :** noms d'identités, heures d'ouverture et journaux de libvirt en mémoire seulement.

## 4. Urgence : trois gestes, du réversible au définitif

| Geste | Effet | Déclencheur | Réversible |
|---|---|---|---|
| **Couper** | pare-feu fermé, réseau coupé, écran verrouillé | raccourci, icône | oui |
| **Éteindre** | postes tués, clés perdues, arrêt forcé en moins de 5 s | raccourci maintenu 2 s, ou retrait d'une clé USB choisie | données jetables perdues |
| **Détruire** | clés LUKS du disque effacées, puis arrêt forcé | voir ci-dessous | **non** |

**Détruire :**

- **Désactivé par défaut.** L'armer demande la phrase de passe et la saisie d'un mot. Ensuite : raccourci dédié, puis
  confirmation de 3 s au clavier. Jamais par le réseau, ni par le retrait d'une clé USB, ni par minuterie.
- **Au démarrage :** une phrase de destruction à la place de la phrase de passe, avec `cryptsetup-nuke-password` 8
  (Debian 13). Le schéma de GulOS s'y prête : `/boot` en clair, phrase demandée par l'initramfs.
- **En session :** `cryptsetup erase` sur le bon volume, contrôle qu'aucun emplacement de clé ne reste, arrêt forcé. La
  clé reste en mémoire tant que la machine est allumée : l'arrêt fait partie du geste.
- **Une identité seule :** `gulo-ghost detruire <identité>` efface ses clés, sans toucher au reste.
- **Ne pas écraser le disque :** lent et inutile une fois les clés perdues.

**Limites à afficher avant d'armer :**

- un SSD peut garder une ancienne copie de la zone de clés ; `cryptsetup erase` ne le contrôle pas ;
- toute sauvegarde d'en-tête LUKS, ou copie du disque faite avant, avec la phrase de passe, annule la destruction ;
- l'empreinte de la phrase de destruction est dans `/boot`, en clair : un examen montre que la fonction est armée et peut
  tenter de deviner la phrase. Elle doit donc être forte et différente de toutes les autres ;
- détruire des données visées par une enquête, ou devant quelqu'un qui contraint, peut aggraver la situation et constituer
  une infraction selon le pays. L'afficher sans donner de conseil juridique.

**Mémoire :** `init_on_free=1`, pas de swap, pas d'hibernation. Mesurer ce qui reste après arrêt dans un vidage de la VM
avant d'écrire « RAM effacée ».

## 5. Reste de l'hôte

Seulement ce que `30-ghost.md` prévoit déjà au § 6. État des paquets : `usbguard` est dans Debian 13 ; `kloak` et
`sdwdate` n'y sont pas. Pour ces deux-là, comparer le dépôt de Kicksecure, épinglé à ces seuls paquets, et l'absence de la
fonction. Pour l'heure de l'hôte, chercher d'abord plus simple : l'horloge matérielle, et une correction demandée à
l'utilisateur si Tor la juge fausse.

## 6. Interface

- **Une seule fenêtre**, « Ghost », pour un débutant : état du réseau en une phrase, liste des identités en couleur,
  « Nouvelle identité jetable », bouton Urgence. Reprendre la technique de la fenêtre de `gulo setup`.
- Elle n'appelle que `gulo-ghost` : tout doit d'abord marcher en ligne de commande. Les droits passent par une action
  polkit étroite, jamais par un `sudo` général.
- **L'état affiché est mesuré**, jamais supposé : « Protégé » exige un circuit Tor établi et les bonnes règles chargées.
- Premier lancement, trois questions : comment se connecter, quelle image télécharger, armer ou non l'urgence.

## Constats sur Kodachi 10.0.4

Relevés le 2026-12-20 en VM, session live, réglages par défaut, une seule passe par essai.

| Essai | Résultat | Conséquence pour Ghost |
|---|---|---|
| Démarrage, avant tout choix et avant d'accepter les conditions | une vingtaine de services joints en direct : le projet, cours de cryptomonnaies, test de connexion, actualités | zéro paquet, DHCP compris, avant le choix du mode |
| VPN WireGuard, interface supprimée | plus rien ne sort | au moins aussi bien |
| **Même cas, puis réseau reconnecté** | **l'adresse réelle sort** : sortie en `policy accept`, aucune règle de blocage | **essai bloquant du lot 2** |
| Tout par Tor (nftables), Tor tué, réseau reconnecté | plus rien ne sort : sortie en `policy drop` | même principe pour le VPN |
| `.ovpn` avec `up` et `script-security` | options retirées à l'import, avec leur nom affiché | même message |
| « Destroy » sur un disque virtuel LUKS2 | 16 premiers Mio à zéro, VM éteinte en 2 s | viser 2 s, contrôler la zone des clés après coup |

- **À reprendre :** import d'un fichier quelconque, options retirées nommées à l'écran, mot à taper avant de détruire.
- **À ne pas reprendre :** destruction programmée, « score de sécurité », bureau qui consulte des sites, serveurs VPN du
  projet, et tout dans un seul système : sa session live devient root sans mot de passe, donc un programme compromis
  peut retirer le pare-feu.
- **Non essayés :** vrai compte de fournisseur, Tor par-dessus le VPN, phrase de destruction au démarrage, effacement de
  la RAM, surveillance réseau facultative, écrans payants.

## Ce qui n'est pas demandé

Version live de Ghost, mélange de sites dans un même poste, nettoyeurs de disque, IA locale, portefeuille de
cryptomonnaie, tableau de « score de sécurité », code ou éléments de Kodachi : sa licence n'est pas libre. S'inspirer de
ses usages, jamais de ses fichiers.

## Déroulement : un lot à la fois

Un lot commence quand l'essai bloquant du précédent est vert. S'arrêter à la fin de chaque lot.

| Lot | Livrable | Essai bloquant |
|---|---|---|
| **0** (fait) | prototype éprouvé et corrigé, `tests/ghost.sh` | Tor tué, réseau changé, poste root : la capture ne montre que des relais Tor |
| **1** (fait) | modes Tor, pont, Hors ligne, `SUITE=modes tests/ghost.sh` | mêmes captures, par mode et pendant chaque changement de mode ; aucun paquet avant le premier choix |
| **2** | VPN puis Tor | **VPN coupé puis réseau reconnecté : rien ne sort**, pour OpenVPN et WireGuard ; puis le reste du tableau « VPN » ci-dessous |
| **3** | cinq espaces, clés par identité | un poste root ne voit ni l'hôte, ni les autres identités, ni l'adresse |
| **4** | Couper, Éteindre, Détruire | tableau « Destruction » ci-dessous |
| **5** | hôte durci, interface, documentation | un débutant ouvre une identité par VPN en moins de 10 min, sans aide |

### Essais

Capture prise **hors de la machine testée** (QEMU, `filter-dump`), jamais depuis l'hôte Ghost. Chaque essai doit aussi
savoir échouer : retire la règle visée et montre que la fuite est détectée.

| Domaine | Cas |
|---|---|
| **VPN** | serveurs OpenVPN (UDP et TCP) et WireGuard locaux ; démon tué par `kill -9` ; interface supprimée, **puis réseau reconnecté et bail DHCP renouvelé** ; serveur muet ; veille ; changement de réseau ; démarrage ; option DHCP 121 ; IPv6 et DNS poussés ; `.ovpn` et `.conf` avec commande piégée. Attendu : seul le serveur VPN apparaît, et plus rien quand il tombe |
| **Cloisonnement** | depuis un poste root : recherche de l'adresse, de la MAC, du nom d'hôte, des autres postes ; balayage des ports internes ; usurpation d'adresse |
| **Traces** | marqueur unique écrit dans un poste jetable, fermeture, redémarrage : recherche sur le disque déverrouillé, **instantanés, journaux et espace libre compris** |
| **Destruction** | phrase de destruction, geste en session, coupure de courant en plein geste : la bonne phrase n'ouvre plus rien. Geste incomplet ou non armé : rien n'est détruit |

## Contraintes

- **Disques virtuels uniquement. Aucune commande de destruction hors d'une VM**, même pour un essai de syntaxe.
- Images de Whonix non modifiées ; « GulOS n'est pas affilié à Whonix » reste affiché.
- Vérifie à la source chaque paquet, option et procédure de fournisseur ; écris « non vérifié » sinon.
- Un essai avec un vrai compte NordVPN ou CyberGhost se fait par le responsable du projet : prépare la procédure et ne
  demande jamais d'identifiants.
- Le plus petit code qui tient la promesse : étendre `gulo-ghost` et `nftables.conf` avant de créer un service.
- Ni commit, ni publication, ni contact externe sans accord. **Sans mainteneur nommé, Ghost ne se publie pas.**

## Format de sortie, à chaque lot

1. Livré, avec les fichiers.
2. Commandes pour construire et rejouer les essais.
3. `promesse | essai | résultat réel`, échecs compris.
4. Fuites trouvées, cause et correction.
5. Ce que Tails, Whonix ou Kodachi font encore mieux, sans l'atténuer.
6. Une décision attendue au plus, avec une recommandation.

Séparer toujours « testé », « construit, non testé » et « non fait ».

## Première action

Lis `docs/ghost.md`, `git log` et `git status`, puis reprends au premier lot dont l'essai bloquant n'est pas vert. Rends
les captures résumées et attends l'accord avant le lot suivant.

## Sources

[Whonix : tunnels](https://www.whonix.org/wiki/Tunnels/Introduction),
[VPN avant Tor](https://www.whonix.org/wiki/Tunnels/Connecting_to_a_VPN_before_Tor),
[Kodachi](https://www.kodachi.cloud/) et [sa licence](https://github.com/WMAL/kodachios),
[NordVPN, OpenVPN manuel](https://support.nordvpn.com/hc/en-us/articles/20164827795345-How-to-set-up-a-manual-connection-on-Linux-using-OpenVPN),
[CyberGhost, OpenVPN sous Debian](https://support.cyberghostvpn.com/hc/en-us/articles/213190009-How-to-Set-Up-OpenVPN-on-Linux-Debian-via-Terminal),
[Mullvad, fin d'OpenVPN](https://mullvad.net/en/blog/removing-openvpn-15th-january-2026),
[Proton VPN, anciens fichiers](https://www.techradar.com/vpn/vpn-services/proton-vpn-kills-off-legacy-openvpn-configs-in-push-for-better-security),
[cryptsetup-nuke-password](https://sources.debian.org/src/cryptsetup-nuke-password/9/README.md).
Versions des paquets : API madison de Debian, 2026-12-20.
