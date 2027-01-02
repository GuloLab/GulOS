# Ghost installé : modèle de menace et choix de la base

Répond à la première action de [prompts/30-ghost.md](prompts/30-ghost.md). **Choix du 20 décembre 2026 : intégrer les
images officielles de Whonix** ([ADR 0011](adr/0011-ghost-whonix.md)). Un prototype en ligne de commande existe, voir
plus bas. « Non trouvé » veut dire cherché sans résultat.

## Promesse

> Ghost installé cache l'adresse IP, même si une application est compromise. Il ne cache pas que Ghost est installé, et
> l'ordinateur garde des traces. Tant qu'aucun audit externe n'a eu lieu, toute personne dont la sécurité physique
> dépend de l'anonymat doit utiliser Tails.

Ghost est publié en préversion depuis le 23 décembre 2026, par décision du responsable du projet, **sans mainteneur
désigné** pour suivre les avis de Tor, Whonix et Debian : une correction de sécurité peut donc tarder.

**La passerelle, donc son Tor, ne change qu'avec une nouvelle version de Whonix** (ici 18.2.4.3, Tor 0.4.9.18), alors que Tor
publie une version de sécurité toutes les 2 à 5 semaines. Quand GulOS a contrôlé une version de Whonix, la fenêtre « Ghost »
propose de la télécharger. Une identité persistante déjà créée garde son ancienne passerelle : en créer une nouvelle.
Détail : [ce qui se met à jour](#ce-qui-se-met-à-jour).

## Modèle de menace

**À protéger**, dans l'ordre : l'adresse IP réelle ; le lien entre deux identités ; le contenu du disque, machine
éteinte ; les traces d'un poste jetable.

| Adversaire | Ce qu'il peut faire | Réponse prévue | Protégé ? |
|---|---|---|---|
| Site visité, service en ligne | voir l'adresse, l'empreinte du navigateur | Tor, Tor Browser non modifié | Oui, sauf si l'utilisateur se nomme |
| Fournisseur d'accès, réseau local | voir les connexions, l'adresse MAC, le nom d'hôte | Tor, pont, MAC aléatoire, nom banal | Contenu et destinations : oui. Usage de Tor : seulement réduit par un pont |
| Application compromise, même root dans son poste | chercher l'IP, la MAC, le nom d'hôte, sortir sans Tor | poste en VM, seule route : la passerelle | Oui, tant que la VM tient |
| Poste compromis contre un autre poste | usurper son adresse interne, le relier à lui | une passerelle et un câble virtuel par identité | Oui, tant que la VM tient |
| Erreur de l'utilisateur | ouvrir un lien dans le mauvais espace, déplacer un fichier | hôte sans navigateur, couleurs, rien de partagé par défaut | En partie |
| Voleur, saisie, machine éteinte | lire le disque | LUKS2 argon2id, pas d'hibernation | Oui, si la phrase est forte |
| Saisie, machine allumée | lire la mémoire | verrouillage, extinction d'urgence, RAM effacée | En partie |

**Hors de portée :**

- adversaire qui observe les deux bouts du réseau Tor, ou tout le réseau ;
- évasion de machine virtuelle, faille du noyau ou de KVM, canaux cachés entre VM sur le même processeur ;
- matériel ou micrologiciel piégé, accès physique répété, caméra dans la pièce ;
- ce que l'utilisateur révèle : compte à son nom, style d'écriture, métadonnées, horaires ;
- personne qui contraint à donner la phrase de passe : la présence de Ghost sur le disque est visible.

## Intégrer Whonix ou construire

| | A. Intégrer les images KVM officielles | B. Construire passerelle et postes |
|---|---|---|
| Ce que nous écrivons | hôte, téléchargement vérifié, postes jetables, interface | tout ce qui précède, plus pare-feu, isolation des circuits, heure, durcissement |
| Relecture du point le plus sensible | des années d'usage public | personne d'autre que nous |
| Correctifs | publiés par Whonix ; la passerelle suit ses versions, une fois contrôlées par GulOS | à nous, sans délai, pour toujours |
| Base | 18.2.4.3, Debian 13 comme GulOS | Debian 13 |
| Soutien | page KVM dite « stable », mais « community support only » : un contributeur, sans aide promise des développeurs | aucun |
| Empreinte | Tor Browser identique à celui des autres utilisateurs de Whonix | à prouver |
| Dépendance | forte : si Whonix s'arrête ou abandonne KVM, il faut passer à B | aucune |
| Taille | image 920 Mio (texte) ou 1,8 Gio (LXQt) | moins, sans doute |
| Reproductible | non | à notre charge |

Une variante, recompiler Whonix avec leur outil (`derivative-maker`, hôte Debian 13, 30 Go de disque, 4 Go de RAM),
cumule les défauts : il faudrait changer de nom, et leurs signatures ne vaudraient plus.

### Licence, marque, signatures

- **Nom.** « Whonix » ne peut figurer dans le nom d'un produit, ni son logo dans le nôtre. Dire la compatibilité avec
  exactitude est permis. Il faut écrire que GulOS n'est pas affilié à Whonix. « GulOS Ghost » convient.
- **Licence** jointe aux images : AGPL-3+ avec des clauses de garantie et de marque. Elle permet de redistribuer des
  copies non modifiées, en donnant accès aux sources et sans droit sur le nom. Exécuter le programme ne demande pas de
  l'accepter. Leur page d'installation demande pourtant à l'utilisateur de la lire : Ghost la garde à côté des images.
- **Dans l'ISO depuis le 2026-12-22 :** passerelle en texte, poste LXQt et trousse, dans `live/whonix.squashfs`, préparés par
  `tools/ghost-images` après contrôle des signatures. Une identité s'ouvre donc sans rien télécharger. En
  live, elles restent à cette version ; installées, voir [ce qui se met à jour](#ce-qui-se-met-à-jour). La trousse est une image
  modifiée, signalée comme telle à côté d'elle. Essayé dans l'ISO du 2026-12-22 (résultats dans [REPRISE.md](REPRISE.md)).
- **Signatures** OpenPGP et signify, avec sommes SHA-512. La clé publique serait livrée dans l'ISO et l'image refusée sans
  signature valide.

### Ce que Whonix ne donne pas sous KVM

| Manque | Conséquence |
|---|---|
| Postes jetables | Non trouvés hors de Qubes. À écrire : disque de base en lecture seule, écritures en RAM, swap à clé jetable |
| Postes isolés entre eux | Leurs fichiers relient une passerelle à un seul poste. Une identité = une passerelle et un poste, sans réseau commun : essayé, voir le prototype |
| Amnésie | Leur mode live le dit : seul, il n'efface pas les traces sur l'hôte |
| Hôte durci | À faire ; les paquets de Kicksecure existent pour Debian 13 |

### Coût pour l'utilisateur

- 8 Go de RAM conseillés : 2 pour l'hôte, 2 pour la passerelle, 4 pour un poste. Une passerelle par identité en demande
  1 Go de plus, 0,5 Go étant réellement utilisé.
- Les images sont dans l'ISO. Un nouveau téléchargement, 1 à 2 Go, passe par Tor : fait en clair, il apprendrait au
  fournisseur d'accès que la machine utilise Whonix.

### Ce qui se met à jour

| Partie | Sur un Ghost installé |
|---|---|
| Hôte : Debian, noyau, Tor de l'hôte | Oui, par Tor, dès qu'un mode réseau est choisi |
| Postes : système et logiciels de la trousse | Oui, à la demande : `sudo gulo-ghost trousse`. Les prochains postes jetables en profitent, pas un poste déjà gardé |
| Tor Browser | Oui, avec la trousse : `sudo gulo-ghost trousse`, ou le bouton de la fenêtre (10 à 50 min). L'outil de Whonix contrôle sa signature. Sans cela, chaque poste jetable repart de la version de l'image (16.0.3). Dans un poste gardé, il se met à jour lui-même |
| Passerelles : Whonix et son Tor | À chaque version de Whonix contrôlée par GulOS, à la demande : bouton de la fenêtre « Ghost », ou `sudo gulo-ghost telecharger` (1 à 2 Go par Tor). **Pas** celle d'une identité persistante déjà créée |
| `gulo-ghost`, sa fenêtre, le pare-feu, Détruire | Oui, par Tor, avec l'hôte : paquet `gulos-ghost` ([ADR 0012](adr/0012-depot-gulos.md)) |

`gulo-ghost telecharger` ne prend que la version contrôlée par GulOS, jamais une plus ancienne, et s'arrête si ses images sont
déjà là. Les remplacer rendrait illisibles les identités gardées, dont les disques s'appuient dessus : la nouvelle version se pose
à côté, et l'ancienne part quand plus rien ne s'en sert. `importer` refuse de même, ainsi que toute archive d'une autre version.
Essai : `tests/ghost-version.sh`.

## Recommandation : A, intégrer

La passerelle est l'endroit où une erreur révèle une adresse IP sans que personne ne le voie. Celle de Whonix est
relue et corrigée par d'autres ; la nôtre ne le serait pas. Notre travail porterait sur ce qui manque : hôte, postes jetables,
séparation des identités, interface.

Ce choix tient à trois conditions :

1. images officielles **non modifiées**, vérifiées par signature ; nos réglages restent dans l'hôte, sauf la trousse des
   postes, posée au-dessus de l'image (ADR 0011) ;
2. un essai bloquant avant toute interface : poste compromis (root), Tor tué, changement de réseau, et capture en sortie
   de machine qui ne montre que des relais Tor ;
3. une personne nommée suit les avis de Tor, Whonix et Debian, avec un délai écrit. Cette
   condition n'est pas remplie : la préversion 0.1.0 est sortie sans elle, et le dit.

**Ce qui ferait changer d'avis :** l'essai bloquant échoue, l'isolation entre postes est impossible sous KVM, ou Whonix
abandonne KVM.

## Prototype

`gulo-ghost`, en ligne de commande, et la fenêtre « Ghost » qui l'appelle : `reseau`, `telecharger`, `importer`, `ouvrir`, `fermer`, `liste`,
`couper`, `reprendre`, `eteindre`, `cle-usb`, `armer`, `desarmer`, `detruire`.
Les deux parlent français ou anglais, selon la langue de la session (limites de Détruire comprises) ; les mots des commandes restent en
français. Pour armer Détruire, « détruire » et « destroy » sont acceptés.

- **Images intactes.** Signature OpenPGP exigée, avec la clé de Whonix livrée dans l'ISO et le nom du fichier signé : une
  archive modifiée, ou une ancienne version renommée, est refusée. De leurs définitions de VM ne changent que le disque,
  les ports du câble, le compte, la RAM de la passerelle (1 Go au lieu de 2) et les processeurs : un pour la passerelle,
  deux pour le poste au lieu d'un, chacun sur des cœurs à part tant que la machine en a assez.
- **Tor activé depuis l'hôte.** Les images attendent un choix au premier démarrage. L'hôte le transmet par un mécanisme
  prévu par systemd : connexion directe, ou ponts de l'utilisateur.
- **Une passerelle par identité.** Plusieurs identités utilisent donc plusieurs relais d'entrée. Celle d'une identité
  persistante est gardée, chiffrée : Tor choisit ses relais d'entrée pour des mois, et en changer à chaque session
  affaiblirait l'anonymat. Celle d'une identité jetable vit en mémoire, comme son poste (voir « Cinq espaces »).
- **Poste jetable par défaut.** Ses écritures restent en mémoire vive et disparaissent à la fermeture.
- **Deux comptes système.** Seul celui des passerelles peut sortir. Un programme échappé d'un poste reste bloqué par le
  pare-feu de l'hôte.
- **Pare-feu de l'hôte.** Rien n'entre ; ne sort que ce que permet le mode réseau. Ni UDP ni IPv6.
- **Rien dans les instantanés.** Images et identités ont leur sous-volume, que snapper ne photographie pas : sinon, une
  identité supprimée y survivrait.
- **Hôte sans application en ligne** : ni Firefox, ni Brave, ni logithèque.
- **Hôte discret.** Adresse MAC aléatoire à chaque connexion, nom d'hôte tu, mises à jour par Tor.

### Modes réseau

Un seul à la fois, pour toute la machine. **Rien ne sort avant le premier choix**, pas même une demande d'adresse.

| Commande | Le fournisseur d'accès voit | Ce que le pare-feu laisse sortir |
|---|---|---|
| `gulo-ghost reseau hors-ligne` (au départ) | rien | rien |
| `gulo-ghost reseau tor` | que vous utilisez Tor | DHCP ; le TCP de Tor, vers toute adresse publique |
| `gulo-ghost reseau pont <fichier>` | une connexion difficile à classer | DHCP ; les ponts du fichier, à leur port, et rien d'autre |
| `gulo-ghost reseau vpn [fichier]` | le VPN | DHCP ; le serveur VPN choisi (adresse, port, protocole) ; Tor seulement dans le tunnel |

- **Les règles passent avant la connexion**, remplacées d'un coup. Au démarrage, le mode gardé s'applique avant le
  réseau. Mode illisible, pont invalide, erreur du pare-feu : hors ligne. Arrêter le service du pare-feu coupe le réseau.
- **L'état affiché est mesuré** : règles chargées dans le noyau, circuit établi selon Tor. « En veille » : environ une heure sans
  aucune demande, Tor ferme de lui-même ses liaisons ; il se réveille à la première, sans rien faire de plus. Choisir un
  mode de réseau redémarre Tor, donc le réveille aussi.
- **Ponts obfs4 en IPv4**, dix au plus, lus par root seul. Chaque ligne est contrôlée en entier, car elle finit dans la
  configuration de Tor et du pare-feu. GulOS n'en fournit aucun : à demander sur
  [bridges.torproject.org](https://bridges.torproject.org), depuis un autre appareil ou un autre réseau.
- **Refusés :** Snowflake, qui sort en UDP vers des adresses changeantes ; WebTunnel et meek, qui passent par un nom de
  domaine, alors que l'hôte ne fait aucune requête DNS.
- **Identité déjà ouverte.** Sa passerelle garde les réglages de son ouverture. Ouverte en direct, elle perd le réseau au
  passage en mode pont, sans fuite : la commande dit de la rouvrir. Ouverte par un pont, elle continue par ce pont même
  en mode direct.
- Les relais d'entrée de l'hôte et les ponts sont hors des instantanés, comme les identités.

### VPN puis Tor

Le VPN de l'hôte porte tout Tor : celui de l'hôte et ceux des passerelles. Le poste ne voit aucune différence.

> Un VPN sert à contourner un blocage de Tor, ou à confier à un autre que votre fournisseur d'accès la vue de cet usage.
> Il n'ajoute pas d'anonymat : Whonix juge ce masquage « very weak » et recommande plutôt un pont.
> Un abonnement payé par carte ou lié à une adresse électronique identifie son titulaire auprès du fournisseur de VPN.

`gulo-ghost reseau vpn <fichier>` affiche ces phrases à chaque passage en mode VPN.

- **Le VPN de l'utilisateur, par NetworkManager.** Fichier OpenVPN (`.ovpn`, certificats à côté ou dans le fichier) ou
  WireGuard (`.conf`). Greffon `network-manager-openvpn-gnome` 1.12.3 et `openvpn` 2.6.14 de Debian 13 ; WireGuard est
  natif. Ghost n'écrit ni client, ni liste de serveurs, et n'installe aucune application de fournisseur.
- **Fichier réécrit avant d'être lu.** Ghost ne garde que les options qu'il connaît. Commandes (`up`, `plugin`,
  `script-security`, `PostUp`…), proxy, journal, port de gestion, DNS, IPv6 et options inconnues sont retirés, et leur
  nom affiché. Ni `openvpn --config` ni `wg-quick` ne lisent jamais le fichier : NetworkManager lance OpenVPN avec ses
  propres arguments.
- **Pare-feu, pas routage.** En mode VPN, la carte ne laisse sortir que DHCP et le serveur choisi ; les comptes de Tor ne
  sortent que par l'interface `ghost-vpn`. Si le tunnel disparaît, leurs paquets prennent la route ordinaire et sont
  jetés, même après un nouveau bail DHCP. WireGuard : seuls ses paquets chiffrés, marqués `0x4757`, vont au serveur.
  OpenVPN peut ouvrir sa connexion en root puis changer de compte : la règle porte sur le serveur, pas sur le compte.
  Le serveur n'est jamais joint par le tunnel lui-même : pendant une veille, sans route vers la box, OpenVPN s'y
  emboîtait, et le serveur d'essai renvoyait ses paquets en boucle dans le tunnel (passe vpn3, 119 549 paquets en 28 s).
- **Ni DNS, ni IPv6, ni routes du serveur.** OpenVPN : tout passe dans le tunnel par deux routes /1 posées par Ghost.
  Une route plus précise, poussée par la box (option DHCP 121, « TunnelVision ») ou par le serveur, coupe la connexion
  sans rien laisser sortir.
- **Nom du serveur résolu par Tor** à l'import (`tor-resolve`) : l'hôte ne fait aucune requête DNS. Sans Tor, l'import
  est refusé, avec la raison ; Ghost ne fait aucune requête en clair.
- **Identifiants** demandés sur l'entrée standard, jamais en argument. Ils restent dans le profil de NetworkManager,
  lisible par root seul, dans `/var/lib/gulos/ghost/reseaux`, hors des instantanés, comme les profils Wi-Fi.
- **Reconnexion.** NetworkManager ne relance pas seul un VPN OpenVPN : son « dispatcher » appelle `gulo-ghost relance`
  quand le réseau revient ou que le VPN tombe. Le pare-feu ne dépend pas de cette relance. Quand le tunnel revient avec
  une autre adresse (autre serveur, autre VPN), les connexions restées sur l'ancienne sont closes (`ss -K`) : sans cela,
  Tor, dans les passerelles ouvertes, les attendait un quart d'heure (constaté en passant d'OpenVPN à WireGuard).
- **MSS fixé à 1176 dans le tunnel**, dans les deux sens (`nftables.conf`). Un chemin qui jette les paquets de plus de
  1280 octets sans prévenir (trou noir de MTU) bloquait le web derrière OpenVPN, même avec `maxseg size set rt mtu`, qui
  voit 1500. Surcoût mesuré : 100 octets ; 1176 laisse au pire 1276 octets dehors. Essai `SUITE=mtu` : vert avec le clamp,
  rouge en témoin sans. Ce n'est pas l'explication du rouge WireGuard des passes vpn (aucun lien sous 1500 n'y est simulé).

**Refusés :**

- **Tor puis VPN :** perd les circuits séparés et les adresses `.onion`, et donne une sortie fixe liée à un abonné.
- **« Multi-Tor », VPN en cascade, changement d'adresse automatique :** gain non démontré, empreinte plus rare.
- **VPN fourni par GulOS :** nous deviendrions l'observateur. L'utilisateur apporte le sien.
- **Tunnel `tap`, serveur en IPv6 :** l'hôte n'a ni l'un ni l'autre.

| Fournisseur | Ce que l'utilisateur apporte (sources du prompt 31 ; non revérifié depuis) | Essayé ? |
|---|---|---|
| NordVPN | fichier `.ovpn` et identifiants « de service », différents de sa connexion habituelle | non : serveur de test du même type (UDP, `tls-crypt`, identifiants) |
| CyberGhost | `openvpn.ovpn`, `ca.crt`, `client.crt`, `client.key`, identifiant et mot de passe de l'appareil | non : serveur de test du même type (TCP, certificat client, identifiants) |
| Proton VPN | fichier `.ovpn` récent | non |
| Mullvad | WireGuard seulement | non : serveur WireGuard de test |
| Tout autre | fichier OpenVPN ou WireGuard standard | |

**Essai avec un vrai compte, à faire par le responsable du projet** (Ghost ne demande ni ne garde d'identifiant hors de la
machine) :

1. Ghost installé, mode `tor` ou `pont` connecté. Télécharger le fichier du fournisseur depuis un autre appareil, le
   copier sur l'hôte.
2. `gulo-ghost reseau vpn <fichier>`, puis taper l'identifiant et le mot de passe demandés. Noter les options retirées.
3. `gulo-ghost reseau` doit dire « VPN puis Tor, tunnel ouvert, connecté ». Ouvrir une identité : Tor Browser affiche
   un relais de sortie, jamais l'adresse du VPN.
4. Débrancher le câble ou couper le Wi-Fi 30 s, le rebrancher : le VPN revient seul.
5. Sur un autre appareil du même réseau, capturer le trafic de l'hôte (ou sur la box) pendant ces étapes : seule
   l'adresse du serveur VPN doit apparaître, avec DHCP et ARP.
6. `gulo-ghost reseau hors-ligne`, puis supprimer le profil : `nmcli connection delete "VPN de Ghost"`.

### Cinq espaces

`gulo-ghost ouvrir <nom> [jetable|persistant|coffre|suspect]`. La phrase de passe se lit sur l'entrée standard.

| Espace | Réseau | Disque | Ce que l'hôte garde |
|---|---|---|---|
| **Jetable** (défaut) | sa passerelle Tor | passerelle et poste en mémoire | rien |
| **Persistant** | sa passerelle Tor | passerelle et poste chiffrés, phrase propre à l'identité | deux fichiers chiffrés |
| **Coffre** | aucune carte réseau | poste chiffré | un fichier chiffré |
| **Document suspect** | aucune carte réseau | poste en mémoire | rien |
| **Clair** | non fait : reporté après le lot 5 (image et compte `ghost-clair` à décider) | | |

- **Une clé par identité.** Couche `qcow2` chiffrée en LUKS par QEMU, au-dessus de l'image de Whonix intacte. libvirt
  reçoit la phrase dans un secret éphémère et privé, oublié dès que QEMU l'a : une identité fermée reste illisible, même
  l'hôte déverrouillé. Une mauvaise phrase est refusée avant que rien ne démarre.
- **Aucun nom sur le disque.** Le dossier d'une identité gardée porte une empreinte de son nom ; les disques jetables, un
  numéro. Restent en mémoire (tmpfs posés par `gulo-ghost demarrage`) : les journaux, l'état et les profils AppArmor
  des VM de libvirt (`/var/log/libvirt`, `/var/lib/libvirt/qemu`, `/etc/apparmor.d/libvirt`), et le journal de systemd
  (`Storage=volatile`). Limite : qui devine un nom peut vérifier qu'il existe.
- **Échanges.** Les définitions de Whonix n'activent ni le presse-papiers SPICE ni le transfert de fichiers ; Ghost
  refuse d'ouvrir une VM si elles le faisaient. Aucun dossier ni périphérique USB partagé. Le passage d'un fichier d'un
  espace à l'autre, avec `mat2`, n'est pas encore fait.
- **Mémoire.** Ghost garde 2 Go pour l'hôte et compte ce que libvirt a promis aux VM ouvertes ; l'identité qui ne tient
  plus est refusée, avec la raison, plutôt que de mettre l'hôte à l'étroit (il n'a pas d'espace d'échange). Une
  identité compte 3 Go, un coffre ou un document suspect 2 Go. Calculé sur la mémoire que voit le système (un peu moins
  que la barrette) : 1 identité dans 8 Go, 4 dans 16 Go, 9 dans 32 Go. Avec 1 Go de réserve, deux identités dans 8 Go
  répondaient encore, mais il ne restait que 0,6 Go à l'hôte avant l'ouverture de sa session de bureau (mesuré en VM).
- **Fermeture.** Fermer une identité prend 7 s, arrêter l'hôte avec deux identités ouvertes 8 s (mesuré en VM). `kloak`,
  qui masque le rythme de frappe, accapare la touche d'alimentation du poste : l'ordre d'arrêt passe donc par `acpid`. Sans
  cela, le poste l'ignorait et finissait coupé de force au bout de 60 s, identités gardées comprises.
- **Lenteurs.** Les statistiques mémoire du noyau de Debian (`damon_stat`) sont coupées au démarrage : dans une VM, elles
  faisaient passer la réponse d'un poste de 0,25 s à plusieurs minutes. Effet non mesuré sur du matériel réel.

### Urgence : Couper, Éteindre, Détruire

| Geste | Commande | Raccourci (GNOME) | Effet | Réversible |
|---|---|---|---|---|
| **Couper** | `gulo-ghost couper`, puis `reprendre` | Ctrl+Alt+X | chaîne du pare-feu vidée (connexions établies comprises), réseau éteint, sessions verrouillées | oui |
| **Éteindre** | `gulo-ghost eteindre [--tenu]` | Ctrl+Alt+Fin, tenu 2 s ; ou retrait de la clé USB choisie pour la session (`gulo-ghost cle-usb <série>`, clé branchée) | postes tués, arrêt immédiat par le noyau (sysrq), sans rien écrire | données jetables perdues |
| **Détruire** | `gulo-ghost armer`, puis `detruire` | Ctrl+Alt+Maj+Fin, tenu 3 s | clés LUKS du disque effacées (`cryptsetup erase`), emplacements recomptés, arrêt immédiat | **non** |
| Une identité | `gulo-ghost detruire <identité>` | — | en-tête de chiffrement de ses disques réécrit sur place, dossier retiré | non |

- **Touches tenues, lues au noyau.** Les durées se mesurent sur l'état du clavier que donne le noyau (evdev), pas sur le
  bureau : il faut les touches exactes du raccourci, sur un même clavier, sans relâcher ; relâcher trop tôt annule, et un
  programme de la session ne peut pas simuler l'appui (`/dev/uinput` est à root). Un premier essai acceptait n'importe
  quelle touche vue enfoncée : un geste de 1 s a détruit le disque de la VM d'essai. D'où les essais de gestes incomplets.
  Les raccourcis passent par `pkexec` et une action polkit qui ne lance que `/usr/lib/gulos/ghost-urgence` et ses trois
  gestes.
- **Poste au premier plan, plein écran compris** : ces raccourcis restent à l'hôte, la visionneuse ne saisit pas le clavier. Essayé à
  l'écran le 29 décembre 2026 : Couper agit, Éteindre tenu arrête l'ordinateur en 2,2 s, relâché après 0,7 s il ne fait rien. Avant
  cette date, GNOME proposait de neutraliser les raccourcis à l'ouverture d'un poste : répondre « Refuser ».
- **Détruire est désarmé par défaut.** Armer demande la phrase du disque, le mot « détruire » et une phrase de destruction
  de 12 caractères au moins, différente de celle du disque ; les limites ci-dessous s'affichent avant. Jamais par le
  réseau, une clé USB ou une minuterie.
- **Au démarrage**, la phrase de destruction tapée à la place de celle du disque efface ses clés
  (`cryptsetup-nuke-password` 8, Debian 13, vérifié dans son paquet : l'invite compare l'empreinte et lance
  `cryptsetup --batch-mode erase`).
- **Une identité seule** : ses disques vivent dans un dossier sans copie sur écriture (btrfs `+C`), pour que la réécriture
  de l'en-tête ne laisse pas l'ancien dans l'espace libre. Identités créées avant ce réglage : non couvertes.
- **Mémoire** : `init_on_free=1` (en live comme installé), ni espace d'échange ni hibernation ; le zram du socle est retiré
  (`/etc/systemd/zram-generator.conf` sans section), selon le prompt 31 (« pas de swap »).
- **Clé USB** : au retrait, udev ne donne plus le numéro de série (constaté) ; à chaque retrait d'un périphérique USB,
  `gulo-ghost` regarde si la clé choisie est encore branchée. Le choix vaut jusqu'au prochain démarrage (`/run`) : une
  clé absente au démarrage ne peut pas éteindre la machine au premier retrait d'une souris.
- **Essais** (`SUITE=urgence`, `nuke`, `coupure` de `tests/ghost.sh`, sur un Ghost chiffré installé en VM ; passes urg6
  et nuke3) :
  - testé : Couper puis Reprendre ; vidage de la mémoire de l'hôte (la marque d'alice trouvée 199 706 fois tant qu'elle
    vit, 0 fois après sa fermeture) ; armer refusé pour chacun des quatre motifs ; gestes incomplets refusés, en-tête
    relu intact après chacun (aucune touche, Maj manquante, 1 s, 2,5 s, relâchées puis reprises, raccourci partagé entre
    deux claviers) ; non armé, raccourci tenu 4 s : rien ; Détruire tenu 3 s : plus aucun emplacement de clé, arrêt
    3,3 s après le début du geste, la bonne phrase refusée au démarrage suivant ; phrase de destruction au démarrage :
    même résultat ; retrait de la clé USB : arrêt en 1,2 s ; Éteindre tenu 2 s : arrêt en 3,3 s ; une identité détruite,
    l'autre intacte, l'ancien en-tête introuvable sur le disque ;
  - coupure de courant pendant Détruire, à six instants (3,0 à 3,75 s après le début du geste) : jamais d'état
    intermédiaire (coupé avant l'effacement, le disque s'ouvre ; après, plus rien). L'effacement lui-même dure quelques
    millisecondes : aucune coupure n'est tombée dedans ;
  - construit, non testé : les raccourcis de GNOME et leur chaîne `pkexec` / polkit (aucune session ouverte pendant les
    essais : les gestes y passent par `gulo-ghost`) ; un vrai SSD.
- **Limites affichées avant d'armer** : un SSD peut garder une ancienne copie de la zone des clés ; une sauvegarde de
  l'en-tête ou une copie du disque faite avant annule la destruction ; l'empreinte de la phrase de destruction est dans
  `/boot`, en clair ; détruire des données visées par une enquête, ou sous la contrainte, peut aggraver la situation et
  constituer une infraction selon le pays (pas de conseil juridique).

### Fenêtre « Ghost » et reste de l'hôte

- **Une fenêtre**, lancée à l'ouverture de session : l'état du réseau en une phrase, relu toutes les 5 s ; les identités
  ouvertes, chacune d'une couleur, avec « Voir » et « Fermer » ; « Nouvelle identité jetable » ; « Identité gardée… » (persistante ou
  coffre, avec sa phrase) ; la mise à jour des logiciels des identités ; le choix du réseau
  (fichier de ponts ou de VPN, identifiant et mot de passe s'il en faut) ; le bouton Urgence. Au premier lancement,
  l'absence d'audit et le renvoi vers Tails (l'installateur les affiche aussi, sur sa deuxième page), puis trois questions : la connexion, l'image à télécharger, armer ou non Détruire, après les limites.
- **« Protégé » est mesuré** : affiché seulement si `gulo-ghost reseau` trouve les règles du mode chargées dans le noyau
  et un circuit établi selon Tor, sur une connexion encore ouverte à un relais : sans elle, le drapeau de Tor reste
  levé un moment après un changement de tunnel. Tor en veille compte aussi, si l'ordinateur a un réseau et si le tunnel n'est
  pas fermé.
- **Droits étroits.** La fenêtre ne lance que deux programmes, par pkexec : `ghost-etat` (lire l'état et la liste, sans
  mot de passe dans la session active) et `ghost-action` (tout le reste, mot de passe de l'administrateur gardé quelques
  minutes). Chacun n'accepte qu'une liste fermée et ne passe que des noms vérifiés à `gulo-ghost`. Un seul programme
  pour les deux, distingués par leur premier argument, laissait pkexec choisir la mauvaise action : vu à l'essai. Les fichiers de ponts ou de VPN sont lus
  par l'utilisateur et transmis à root sur l'entrée standard : root n'ouvre aucun chemin donné par l'utilisateur.
  Couper, Éteindre et Détruire restent ceux des raccourcis (`ghost-urgence`) : la fenêtre les explique, elle ne tient
  pas les touches à votre place.
- **Document suspect : en ligne de commande seulement** (`gulo-ghost ouvrir <nom> suspect`). Rien ne permet encore d'y faire entrer un fichier
  depuis l'hôte sans ouvrir un partage ; la fenêtre ne le propose donc pas.
- **En live**, une identité gardée est refusée : tout y est en mémoire, elle disparaîtrait à l'arrêt.
- **Sans virtualisation** (VT-x ou AMD-V absente ou coupée dans le BIOS), aucun poste ne démarre : l'installateur le dit sur sa deuxième
  page, et `gulo-ghost ouvrir` s'arrête avec la marche à suivre.
- **Portail captif** (hôtel, gare, train) : impossible de s'y identifier. L'hôte n'a pas de navigateur et son pare-feu ne laisse sortir que
  Tor ; un navigateur « le temps du portail » verrait passer l'identité que Ghost protège. Utiliser le partage de connexion d'un téléphone.
- **Écran d'une identité** : une prise locale (SPICE, fichier Unix), donnée au compte qui a ouvert l'identité ; aucun
  port réseau. `remote-viewer` l'affiche.
- **USBGuard** : ce qui est branché au démarrage reste permis, clavier compris ; ce qui est branché ensuite est bloqué.
  Une clé USB s'utilise donc en la branchant avant d'allumer. GNOME poserait sa propre règle, qui permet tout tant que la
  session est ouverte : la passerelle D-Bus par laquelle il passe est masquée (`usbguard-dbus.service`).
- **Historique du terminal** : les commandes qui contiennent `gulo-ghost`, donc les noms d'identités, n'y sont pas écrites
  (`HISTIGNORE`). Un nom tapé dans une autre commande, ou dans un fichier, reste sur le disque.
- **Micro et caméra** : aucun micro dans la session (règle de WirePlumber) ; pilotes de caméra UVC et IPU6 refusés. Un
  programme root peut encore lire le micro par ALSA : seul un interrupteur matériel le coupe vraiment.
- **Écran de connexion sans liste des comptes.**
- **kloak et sdwdate** : déjà dans les postes de Whonix, qui seuls touchent au réseau ; rien de Kicksecure sur l'hôte.

`SUITE=hote tests/ghost.sh`, 44 essais conformes sur 44 (rejoué le 29 décembre 2026), chaque protection avec son témoin
retiré : clé USB branchée après le démarrage bloquée (une règle d'essai la laisse passer), de même dans une session GNOME
ouverte à l'écran, essayée à part ; aucun nom d'identité dans l'historique du terminal (une autre commande y est) ; liste des comptes cachée (réglage retiré : elle
revient) ; `uvcvideo` refusé (règle ignorée : il se charge) ; aucun micro dans PipeWire, haut-parleur présent (règle
retirée : le micro paraît) ; chaque action polkit n'ouvre que son programme ; la fenêtre tient 25 s dans un GNOME sans
écran et ne demande que l'état et la liste ; l'écran d'une identité répond au compte qui l'a ouverte, pas à un autre ;
horloge reculée de 6 h : l'état le dit, puis Tor revient. Non essayés : la caméra
IPU6 et le micro Bluetooth (pas de tel matériel émulé).

Messages en deux langues : suites rejouées dans la nuit du 28 au 29 décembre 2026 sur un Ghost chiffré, installé depuis l'ISO publiée,
fichiers de l'arbre posés dedans : `urgence` 58 essais conformes sur 58, `nuke` 3 sur 3, `hote` 43 sur 43.

Fenêtre vue à l'écran le 28 décembre 2026, en session live anglaise (1 280 × 800) : les trois questions, Urgence, Armer Détruire.
Ce dernier dialogue dépassait de l'écran, boutons compris : corrigé, et chaque champ porte son nom au-dessus.

Le 29 décembre 2026, sur un Ghost installé chiffré depuis une ISO reconstruite : un coffre créé depuis la fenêtre (deux phrases
différentes : refusées), fermé, rouvert avec sa phrase (une autre : refusée), son fichier retrouvé.

Essai débutant, à faire par une personne qui ne connaît pas Ghost, chronomètre en main, sans aide : allumer, ouvrir la
session, suivre les trois questions avec le fichier `.ovpn` ou `.conf` d'un VPN de test, puis « Nouvelle identité
jetable » et « Voir ». Réussi si `check.torproject.org` s'affiche dans le poste en moins de 10 min (image déjà
téléchargée). Noter chaque hésitation.

### Test bloquant

`tests/ghost.sh` fait tourner l'hôte dans une VM, et les VM de Whonix dans la sienne. Un poste y est supposé compromis :
root, pare-feu retiré. La preuve vient de l'extérieur : capture de l'allumage à l'arrêt, comparée à la liste des relais
Tor, et fouille du disque éteint. `SUITE=modes` éprouve les modes réseau, avec de vrais ponts obfs4.

| Passe du 20 décembre 2026, Ghost installé depuis son ISO | Résultat |
|---|---|
| 74 essais, deux identités ouvertes | 74 conformes |
| Capture : 3 839 paquets, tous vers des relais Tor, hors ARP et DHCP | 0 fuite, démarrage et arrêt compris |
| Témoin, passerelle sabotée pour laisser passer | la capture voit la sortie directe ; l'hôte bloque quand même l'UDP et l'ICMP |
| Poste jetable d'alice, hôte éteint | aucune trace sur le disque ; celle du poste gardé de bob s'y trouve |
| Téléchargement des images par Tor, 965 Mo | 3 à 7 min, 0 fuite |
| Session live et installation complète, sans mode choisi | 0 paquet émis |
| Modes réseau, 61 essais : pont, hors ligne, Tor, chaque passage de l'un à l'autre, trois redémarrages | 61 conformes |
| Capture des modes : 5 407 paquets, puis 7 950 dans la passe avec la trousse, jugés selon le mode en cours | 0 fuite ; hors ligne, 0 paquet ; par un pont, rien que les ponts, ARP et DHCP |
| Témoin, règle ouverte en mode pont | la capture voit la sortie directe |
| Les mêmes essais et 16 de plus, OnionShare coché pour alice seule | 90 conformes sur 90, 0 fuite |
| Les 90 mêmes, postes nés du gabarit avec la trousse | 90 conformes sur 90 en deux passes, 0 fuite sur 20 393 puis 18 137 paquets |
| Construction du gabarit par Tor, 2,5 Go | 34 à 50 min ; dernière passe, 17 essais conformes sur 17, dont deux arrêts provoqués (abandon propre) puis un arrêt suivi d'une reprise réussie ; 0 fuite sur 92 824 paquets ([ADR 0011](adr/0011-ghost-whonix.md)) |
| Trousse et Tor Browser refaits par Tor, le 29 décembre 2026 | 21 min ; Tor Browser passe de 16.0.3 à 16.0.4 ; 17 essais conformes sur 17, 0 fuite sur 139 195 paquets |
| Au repos, du 31 décembre 2026 au 1er janvier 2027 : Tor en direct, un poste et son navigateur ouverts | 0 fuite sur 43 392 paquets en 23 h 46 ; le poste répond aux 95 relevés, un tous les quarts d'heure |
| Empreinte de Tor Browser, gabarit contre image officielle | 120 mesures identiques, page vide et sans réseau |

Le poste compromis a essayé : 1 764 trames forgées (ICMP, UDP, TCP, GRE, ESP, SCTP, IPv6 encapsulé, adresses usurpées),
DNS, NTP, réseau local, services de l'hôte et de la passerelle, commandes à Tor. Il n'a trouvé ni l'adresse publique, ni
celle de l'hôte, ni son adresse MAC, son nom ou son identifiant. Tor tué, câble débranché : plus rien ne sort, puis tout
reprend. Bob n'a reçu aucune trame d'alice.

Le test a trouvé une vraie fuite, corrigée : l'hôte donnait son nom, « gulos », au routeur par DHCP.

RAM relevée : environ 3 Go par identité, 7 Go pour l'hôte et deux identités, sans session graphique ouverte sur l'hôte.

### Limites

- Virtualisation imbriquée et réseau simulé : aucun vrai PC, Wi-Fi ni portail captif. Les captures durent quelques
  minutes, sauf celle au repos. Celle-ci s'est arrêtée 14 minutes avant ses 24 heures, avec le PC d'essai, et ne couvre que
  Tor en direct : ni pont, ni VPN.
- Au passage d'un mode à l'autre, la capture est jugée sur ce que permet l'un ou l'autre, pendant deux secondes environ.
  Juste après le témoin, les paquets de ses connexions volontairement ouvertes comptent pour lui : deux en sont sortis
  une fois, au retour hors ligne.
- En mode Tor direct, le pare-feu de l'hôte ne vérifie pas que l'adresse jointe est un relais : il fait confiance à la
  passerelle. En mode pont, il n'ouvre que les ponts.
- Un pont réduit la visibilité de Tor, sans la supprimer. Wi-Fi, veille et portail captif ne sont pas essayés.
- Lancés avec une autre suite lourde, ces essais dépassent leurs délais : une passerelle n'a pas démarré en 4 min. Seuls,
  ils passent. L'effet sur un PC lent n'est pas connu.
- Empreinte de Tor Browser mesurée sur une page vide, sans réseau : pas encore sur un vrai site.
- Mise à jour de la trousse : dans les essais à trois étages de machines virtuelles, sa machine s'arrête parfois en route,
  cause non établie ; à deux étages, 6 sur 6 vont au bout. Ghost reprend alors une fois, depuis le début ; si elle s'arrête
  encore, rien ne change et la trousse livrée reste en place. Pas encore essayé sur un vrai PC
  ([ADR 0011](adr/0011-ghost-whonix.md)).
- Après une coupure, Tor espace ses tentatives vers un pont qu'il a cru mort : de retour au pont, une identité ouverte a
  retrouvé le web en 28 s à 2 min 41 s sur huit essais.
- Ghost lui-même lancé dans une machine virtuelle (VirtualBox, VMware…) n'est pas conseillé : ses postes y tournent en
  imbrication, comme dans nos essais.
- À partir de la révision 3 du paquet, donc dans l'ISO du 2 janvier 2027, un poste prend à son ouverture la disposition de clavier de
  l'hôte ; Whonix, et l'ISO du 30 décembre, les laissent en QWERTY. Un poste compromis peut la lire, et en déduire un pays. Un site, non : essayé en français,
  Tor Browser lui présente les touches d'un clavier américain, mais une lettre comme « é », tapée d'une seule touche, se
  remarque. Pour revenir au QWERTY : `set-labwc-keymap us` dans un terminal du poste, puis Maj droite et Échap ensemble ; à
  refaire dans chaque poste jetable. Sans la révision 3, la même commande avec `fr` donne le clavier français.
- Un poste compromis lit le modèle exact du processeur, commun à toutes les identités de la machine.
- L'horloge de l'hôte n'est plus corrigée (NTP est bloqué). Trop fausse, elle empêche Tor de se connecter : l'état le dit
  alors, d'après le journal de Tor, et renvoie au réglage de la date. Whonix règle celle des postes par Tor.
- L'installateur coche le chiffrement d'avance, mais on peut encore le décocher ; il ne propose plus
  d'espace d'échange. L'hôte garde l'interface GNOME complète.

### Ensuite

L'essai débutant (voir « Fenêtre »), le chiffrement obligatoire, l'empreinte de Tor Browser sur un vrai site, puis Clair.

## Sources

[KVM](https://www.whonix.org/wiki/KVM),
[configuration requise](https://www.whonix.org/wiki/System_Requirements),
[plusieurs postes](https://www.whonix.org/wiki/Multiple_Whonix-Workstation),
[mode live](https://www.whonix.org/wiki/Live_Mode),
[avertissements](https://www.whonix.org/wiki/Warning),
[marque](https://www.whonix.org/wiki/Trademark_Policy),
[licence](https://www.whonix.org/wiki/License_Agreement),
[construction](https://www.whonix.org/wiki/Dev/Build_Documentation/VM).
