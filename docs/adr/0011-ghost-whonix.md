# ADR 0011 : Ghost installé repose sur Whonix

**Statut :** accepté (2026-12-20), pour Ghost installé ; étendu à Ghost live le 2026-12-22, avec les images dans l'ISO

**Décision.** Ghost s'installe sur le disque et fait tourner dans KVM les deux machines virtuelles officielles de
Whonix, **non modifiées** : une passerelle, seule reliée à Internet et uniquement par Tor, et un poste qui ne connaît
qu'elle. Nous écrivons le reste : hôte, identités séparées, postes jetables, modes réseau, urgence, interface.

**Pourquoi.** Une erreur dans la passerelle révèle une adresse IP sans que personne ne le voie. Celle de Whonix est
publique, utilisée depuis des années et corrigée par son équipe ; la nôtre n'aurait aucun autre relecteur. Comparaison
complète et modèle de menace : [ghost.md](../ghost.md).

**Règles qui en découlent.**
- Les images sont dans l'ISO depuis le 2026-12-22, signatures vérifiées à la construction (`tools/ghost-images`). Leur
  licence (AGPL-3+ et clauses de marque) permet de redistribuer des copies non modifiées en donnant accès aux sources ;
  jusque-là, ce droit n'avait pas été trouvé et Ghost les téléchargeait au premier lancement. Les mises à jour passent
  toujours par Tor et sont refusées sans signature valide.
- Nos réglages restent dans l'hôte, jamais dans les images. Deux exceptions, la trousse et OnionShare,
  ci-dessous.
- Le nom « Whonix » et son logo n'entrent pas dans la marque ; l'interface dit que GulOS n'est pas affilié à Whonix.
- L'utilisateur lit et accepte lui-même leur licence.

**Trousse des postes (ajout accepté et construit le 2026-12-20).** Les logiciels de Ghost s'installent dans une
couche `qcow2` posée sur l'image du poste, le « gabarit », d'où naissent les postes jetables et persistants.
- L'image officielle reste intacte et vérifiable ; la passerelle ne reçoit aucun logiciel.
- La trousse est la même pour tous les Ghost, installée et mise à jour par Tor, hors de toute identité ouverte.
- Une mise à jour crée un nouveau gabarit, sans modifier l'ancien : un disque `qcow2` s'abîme si sa base change.
- Deux conditions, remplies en machine virtuelle le 2026-12-20, à garder vraies à chaque version :
  empreinte de Tor Browser identique à celle de Whonix, et `tests/ghost.sh` entièrement conforme avec le gabarit.
  Si l'une échoue, la trousse est retirée.
- Preuve du 2026-12-20, gabarit construit par `gulo-ghost trousse` dans un Ghost installé, en machine virtuelle :
  - Construction en 34 minutes par Tor, 2,5 Go. 15 essais conformes sur 15 : image officielle intacte, aucune VM ni identité
    laissée, poste d'alice né du gabarit avec toute la trousse, sans clé ni identifiant propre à ce gabarit.
  - `ONIONSHARE=1 tests/ghost.sh` avec ce gabarit : 90 essais conformes sur 90, 0 fuite sur 20 393 paquets.
  - Tor Browser : 120 mesures d'empreinte identiques à celles de l'image officielle, page vide et sans réseau. Les polices
    du système n'y sont pas visibles, et WebGL est absent des deux côtés.
- Deux passes ont d'abord échoué, par erreur de l'essai et non de Ghost. L'essai est corrigé, et il voit toujours une fuite.
  - Construction, 4 paquets vers un relais de secours inscrit dans le Tor 0.4.9.15 de l'hôte, retiré depuis des listes
    consultées. `tests/ghost.sh` lit maintenant celles des deux versions embarquées, **à suivre à chaque mise à jour de
    Tor**. Même capture rejugée : 0 fuite sur 90 036 paquets. La construction n'a pas été rejouée depuis.
  - Essais habituels, 5 paquets DHCP et ARP au démarrage : le disque était resté en mode « tor » après la construction. La
    suite a été rejouée en entier depuis un démarrage hors ligne ; c'est le résultat ci-dessus.
- Limite connue : **le poste de construction s'arrête parfois en route**. Vu cinq fois, toujours à trois étages de machines
  virtuelles (WSL, Ghost, le poste), jamais à deux. La cause exacte n'est pas établie.
  - Audit du 2026-12-23, à deux étages (Whonix lancé directement dans la Debian des essais), mêmes 39 paquets mis à jour et
    334 installés, par un miroir et non par Tor : 6 machines sur 6 vont au bout, dont une au processeur freiné et trois avec
    l'horloge que Whonix impose. Aucune alerte du noyau dans les cinq où ses messages étaient relevés. Sur un vrai PC, un
    poste n'est qu'à un étage.
  - À trois étages, le noyau du poste ne parvient pas à mesurer la fréquence du processeur et prend une horloge de secours :
    environ 100 µs par lecture de l'heure, mises à jour trois à quatre fois plus lentes. Un processeur du poste y a été vu
    bloqué 21 s. Deux machines y ont tenu 700 s sans s'arrêter, installation non terminée.
  - Trois mécanismes de Whonix peuvent arrêter la machine sans rien dire : redémarrage à la première alerte du noyau
    (`warn_limit=1`), redémarrage ordinaire, et `emerg-shutdown`, qui éteint dès qu'il perd un message du matériel (essayé
    en le gelant : 2 122 messages perdus, machine éteinte). libvirt note la même chose dans les trois cas,
    « reason=shutdown » : les arrêts passés ne disent donc pas lequel a joué. La mémoire abîmée du PC d'essai
    (`docs/REPRISE.md`) peut aussi provoquer une alerte du noyau.
  - `emerg-shutdown` est éteint dans cette seule machine, qui n'a ni disque amovible ni session. C'est une précaution, pas
    la correction d'une cause prouvée. Le redémarrage sur alerte reste : un noyau douteux ne doit pas produire de gabarit.
  - Un redémarrage arrête la construction : `on_reboot destroy`, c'est éprouvé. `gulo-ghost trousse` la reprend alors de
    zéro, une fois, puis abandonne sans rien changer. Chaque reprise repart de l'image officielle, rien d'une construction
    interrompue n'est gardé. L'ISO livre déjà un gabarit : un échec laisse donc la trousse en place.
  - `SUITE=trousse` essaie ces reprises en quelques minutes, avec une construction factice, puis ouvre une identité avec le
    gabarit livré. La vraie construction par Tor est à part, `SUITE=trousse-reelle`, **à lancer avant une publication** ;
    il reste à la faire sur un vrai PC.
- Autres limites : réseau simulé ; logiciels pas encore capturés 24 heures ; interface en anglais ; enchaînement
  automatique après le téléchargement des images essayé une fois, interrompu par l'arrêt décrit ci-dessus. Un poste déjà gardé ne reçoit pas le nouveau gabarit. Les dates du gabarit
  sont communes aux postes d'un même Ghost : qui en compromet deux peut les relier.

Contenu : [32-ghost-logiciels.md](../prompts/32-ghost-logiciels.md).

**OnionShare, au choix de chaque identité (accepté le 2026-12-20).** La passerelle filtre les commandes envoyées à Tor, donc
OnionShare y est bloqué d'origine. Whonix livre un profil qui le permet, éteint.
- Une case à la création de l'identité, **décochée par défaut**. Elle se change ensuite, identité fermée.
- Cochée, l'hôte active ce profil sur la passerelle de cette identité et ouvre les ports 17600 à 17659 de son poste. Les
  autres identités ne changent pas. Aucun fichier de Whonix n'est modifié, aucun logiciel n'est ajouté à la passerelle.
- Coût accepté : un poste compromis de cette identité peut créer des services `.onion` et y être joint par Tor. Il ne peut
  toujours pas sortir autrement que par Tor.
- Preuve du 2026-12-20 : `ONIONSHARE=1 tests/ghost.sh`, sur un Ghost installé, 90 essais conformes sur 90 et 0 fuite sur
  9 277 paquets. Bob a reçu par Tor un fichier partagé par alice ; le poste compromis d'alice n'a pu pointer un service
  `.onion` ni vers la passerelle, ni vers l'hôte, ni vers le réseau local. `tests/ghost-onionshare.sh` (17 sur 17) couvre
  le retour à « non ». En ligne de commande seulement : la fenêtre d'OnionShare n'est pas essayée.

**Preuve de départ, sans la trousse.** `tests/ghost.sh` : 74 essais conformes sur 74 et aucune fuite, en machine virtuelle seulement.

**Coût accepté.** Virtualisation obligatoire, environ 3 Go de RAM par identité, une ISO de près de 4 Go, et dépendance à un projet dont la version KVM repose sur un seul contributeur.

**Encore ouvert.** Personne n'est nommé pour suivre les avis de Tor, Whonix et Debian. Le responsable du projet a décidé le 23 décembre 2026 de publier Ghost en préversion malgré cela ; le README et la page de téléchargement le disent.

**Écarté.** Construire notre passerelle ; recompiler Whonix (signatures perdues, nom à changer) ; Whonix-Host, leur
système installable, que le projet déclare encore indisponible aux utilisateurs.

**À revoir si** l'essai bloquant échoue, si l'isolation entre postes ne tient pas sous KVM, ou si Whonix abandonne KVM.
