# Ghost installé : modèle de menace et choix de la base

Répond à la première action de [prompts/30-ghost.md](prompts/30-ghost.md). **Choix du 20 décembre 2026 : intégrer les
images officielles de Whonix** ([ADR 0011](adr/0011-ghost-whonix.md)). Un prototype en ligne de commande existe, voir
plus bas. « Non trouvé » veut dire cherché sans résultat.

## Promesse

> Ghost installé cache l'adresse IP, même si une application est compromise. Il ne cache pas que Ghost est installé, et
> l'ordinateur garde des traces. Tant qu'aucun audit externe n'a eu lieu, toute personne dont la sécurité physique
> dépend de l'anonymat doit utiliser Tails.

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
| Correctifs | leur dépôt APT, sur place | à nous, sans délai, pour toujours |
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
- **Hors de l'ISO malgré tout :** 1 à 2 Go de plus, vite périmés. Ghost les télécharge depuis whonix.org.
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
- Le premier lancement télécharge 1 à 2 Go, par Tor : fait en clair, il apprendrait au fournisseur d'accès que la machine
  installe Whonix.

## Recommandation : A, intégrer

La passerelle est l'endroit où une erreur révèle une adresse IP sans que personne ne le voie. Celle de Whonix est
relue et corrigée par d'autres ; la nôtre ne le serait pas. Notre travail porterait sur ce qui manque : hôte, postes jetables,
séparation des identités, interface.

Ce choix tient à trois conditions :

1. images officielles **non modifiées**, vérifiées par signature ; nos réglages restent dans l'hôte ;
2. un essai bloquant avant toute interface : poste compromis (root), Tor tué, changement de réseau, et capture en sortie
   de machine qui ne montre que des relais Tor ;
3. une personne nommée suit les avis de Tor, Whonix et Debian, avec un délai écrit. Sans elle, Ghost installé ne se
   publie pas, quel que soit le choix.

**Ce qui ferait changer d'avis :** l'essai bloquant échoue, l'isolation entre postes est impossible sous KVM, ou Whonix
abandonne KVM.

## Prototype

`gulo-ghost`, en ligne de commande et sans interface : `telecharger`, `importer`, `ouvrir`, `fermer`, `liste`.

- **Images intactes.** Signature OpenPGP exigée, avec la clé de Whonix livrée dans l'ISO et le nom du fichier signé : une
  archive modifiée, ou une ancienne version renommée, est refusée. De leurs définitions de VM ne changent que le disque,
  les ports du câble, le processeur attribué, le compte, et la RAM de la passerelle : 1 Go au lieu de 2.
- **Tor activé depuis l'hôte.** Les images attendent un choix au premier démarrage. L'hôte le transmet par un mécanisme
  prévu par systemd ; aujourd'hui, toujours une connexion directe, sans pont.
- **Une passerelle par identité, gardée.** Tor choisit ses relais d'entrée pour des mois : en changer à chaque session
  affaiblirait l'anonymat. Plusieurs identités utilisent donc plusieurs relais d'entrée.
- **Poste jetable par défaut.** Ses écritures restent en mémoire vive et disparaissent à la fermeture.
- **Deux comptes système.** Seul celui des passerelles peut sortir. Un programme échappé d'un poste reste bloqué par le
  pare-feu de l'hôte.
- **Pare-feu de l'hôte.** Rien n'entre ; ne sortent que DHCP et le TCP de Tor. Ni UDP ni IPv6 : pas de pont Snowflake.
- **Rien dans les instantanés.** Images et identités ont leur sous-volume, que snapper ne photographie pas : sinon, une
  identité supprimée y survivrait.
- **Hôte sans application en ligne** : ni Firefox, ni Brave, ni logithèque.
- **Hôte discret.** Adresse MAC aléatoire à chaque connexion, nom d'hôte tu, mises à jour par Tor.

### Test bloquant

`tests/ghost.sh` fait tourner l'hôte dans une VM, et les VM de Whonix dans la sienne. Un poste y est supposé compromis :
root, pare-feu retiré. La preuve vient de l'extérieur : capture de l'allumage à l'arrêt, comparée à la liste des relais
Tor, et fouille du disque éteint.

| Passe du 20 décembre 2026, Ghost installé depuis son ISO | Résultat |
|---|---|
| 74 essais, deux identités ouvertes | 74 conformes |
| Capture : 3 783 paquets vers 10 relais Tor | 0 fuite, démarrage et arrêt compris |
| Témoin, passerelle sabotée pour laisser passer | la capture voit la sortie directe ; l'hôte bloque quand même l'UDP et l'ICMP |
| Poste jetable d'alice, hôte éteint | aucune trace sur le disque ; celle du poste gardé de bob s'y trouve |
| Téléchargement des images par Tor, 965 Mo | 3 à 4 min, 0 fuite |

Le poste compromis a essayé : 1 764 trames forgées (ICMP, UDP, TCP, GRE, ESP, SCTP, IPv6 encapsulé, adresses usurpées),
DNS, NTP, réseau local, services de l'hôte et de la passerelle, commandes à Tor. Il n'a trouvé ni l'adresse publique, ni
celle de l'hôte, ni son adresse MAC, son nom ou son identifiant. Tor tué, câble débranché : plus rien ne sort, puis tout
reprend. Bob n'a reçu aucune trame d'alice.

Le test a trouvé une vraie fuite, corrigée : l'hôte donnait son nom, « gulos », au routeur par DHCP.

RAM relevée : environ 3 Go par identité, 7 Go pour l'hôte et deux identités.

### Limites

- Virtualisation imbriquée et réseau simulé : aucun vrai PC, Wi-Fi ni portail captif. Capture de quelques minutes, pas les
  24 heures demandées.
- Images en ligne de commande : Tor Browser et son empreinte ne sont pas encore essayés.
- Un poste compromis lit le modèle exact du processeur, commun à toutes les identités de la machine.
- Les journaux de l'hôte gardent le nom des identités et leurs horaires d'ouverture.
- L'horloge de l'hôte n'est plus corrigée (NTP est bloqué). Trop fausse, elle empêcherait Tor de démarrer ; Whonix règle la
  sienne par Tor.
- L'installateur propose encore une installation sans chiffrement, et l'hôte garde l'interface GNOME complète.

### Ensuite

Les lots 1 à 5 de [prompts/31-ghost-vpn-destruction.md](prompts/31-ghost-vpn-destruction.md). À ne pas oublier : l'heure de
l'hôte, le chiffrement obligatoire, et Tor Browser dans un poste graphique avec comparaison de son empreinte.

## Sources

[KVM](https://www.whonix.org/wiki/KVM),
[configuration requise](https://www.whonix.org/wiki/System_Requirements),
[plusieurs postes](https://www.whonix.org/wiki/Multiple_Whonix-Workstation),
[mode live](https://www.whonix.org/wiki/Live_Mode),
[avertissements](https://www.whonix.org/wiki/Warning),
[marque](https://www.whonix.org/wiki/Trademark_Policy),
[licence](https://www.whonix.org/wiki/License_Agreement),
[construction](https://www.whonix.org/wiki/Dev/Build_Documentation/VM).
