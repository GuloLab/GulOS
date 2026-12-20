# ADR 0011 : Ghost installé repose sur Whonix

**Statut :** accepté (2026-12-20), pour Ghost installé ; Ghost live n'est pas concerné

**Décision.** Ghost s'installe sur le disque et fait tourner dans KVM les deux machines virtuelles officielles de
Whonix, **non modifiées** : une passerelle, seule reliée à Internet et uniquement par Tor, et un poste qui ne connaît
qu'elle. Nous écrivons le reste : hôte, identités séparées, postes jetables, modes réseau, urgence, interface.

**Pourquoi.** Une erreur dans la passerelle révèle une adresse IP sans que personne ne le voie. Celle de Whonix est
publique, utilisée depuis des années et corrigée par son équipe ; la nôtre n'aurait aucun autre relecteur. Comparaison
complète et modèle de menace : [ghost.md](../ghost.md).

**Règles qui en découlent.**
- Les images ne sont pas dans l'ISO : aucun droit de les redistribuer n'a été trouvé. Ghost les télécharge par Tor et
  les refuse sans signature valide.
- Nos réglages restent dans l'hôte, jamais dans les images.
- Le nom « Whonix » et son logo n'entrent pas dans la marque ; l'interface dit que GulOS n'est pas affilié à Whonix.
- L'utilisateur lit et accepte lui-même leur licence.

**Preuve à ce jour.** `tests/ghost.sh` : 74 essais conformes sur 74 et aucune fuite, en machine virtuelle seulement.

**Coût accepté.** Virtualisation obligatoire, environ 3 Go de RAM par identité, 1 à 2 Go à télécharger au premier
lancement, et dépendance à un projet dont la version KVM repose sur un seul contributeur.

**Encore ouvert.** Personne n'est nommé pour suivre les avis de Tor, Whonix et Debian : sans cela, Ghost ne se publie pas.

**Écarté.** Construire notre passerelle ; recompiler Whonix (signatures perdues, nom à changer) ; Whonix-Host, leur
système installable, que le projet déclare encore indisponible aux utilisateurs.

**À revoir si** l'essai bloquant échoue, si l'isolation entre postes ne tient pas sous KVM, ou si Whonix abandonne KVM.
