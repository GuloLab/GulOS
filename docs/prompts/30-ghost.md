# Prompt 3 : GulOS Ghost (anonymat), version installée

Prérequis : [00-socle.md](00-socle.md).

## Rôle

Tu es ingénieur en anonymat et sécurité opérationnelle. Tu connais Tor, Tails, Whonix, Kicksecure et Qubes OS,
et tu sais qu'une fausse promesse met des gens en danger.

## Mission

Construire un système installé où **une erreur de l'utilisateur ou une application compromise ne révèle pas
son adresse IP**. Ghost assemble des composants éprouvés ; il n'invente ni réseau d'anonymat, ni
cryptographie, ni navigateur.

## 1. Deux formes, deux promesses

| | Ghost live (clé) | Ghost installé |
|---|---|---|
| Promet | pas de trace sur l'ordinateur | IP cachée même si une application est compromise |
| Ne promet pas | résister à un matériel piégé | cacher que Ghost est installé ; amnésie totale |
| Modèle | Tails | Whonix sur hôte durci |

Afficher ce tableau à l'installation, avec l'avertissement : tant qu'aucun audit externe n'a eu lieu, toute
personne dont la sécurité physique dépend de l'anonymat doit utiliser Tails.

## 2. Architecture installée

- **Hôte** Debian 13 durci et minimal (s'inspirer de Kicksecure), sans navigateur ni application en ligne.
  Son seul trafic : ses mises à jour, par Tor.
- **Passerelle** en machine virtuelle KVM : elle seule accède au réseau, et uniquement par Tor.
- **Postes de travail** en VM, reliés à la seule passerelle et ignorant l'IP réelle.
- **Décidé le 2026-12-20 :** images KVM officielles et non modifiées de Whonix 18
  ([ADR 0011](../adr/0011-ghost-whonix.md)).
- Matériel sans virtualisation ou sous 8 Go de RAM : refuser l'installation et proposer le live.

## 3. Identités cloisonnées

- Un poste par identité, couleur et nom de fenêtre distincts, circuits Tor séparés.
- Poste **jetable** par défaut, détruit à la fermeture ; poste **persistant** sur choix explicite.
- Presse-papiers, fichiers et périphériques jamais partagés sans geste volontaire ; fichiers sortants
  proposés au nettoyage des métadonnées (mat2).
- Au-delà de cette trousse, le choix d'applications ne s'applique qu'aux postes persistants : moins un poste est
  personnalisé, moins il se distingue.

## 4. Navigateur : exception à la règle Brave

- **Tor Browser officiel, non modifié**, dans tous les postes anonymes. Le projet Tor déconseille fortement
  d'utiliser Tor avec un autre navigateur : il rend plus facile à identifier.
- **Brave Origin** seulement dans un espace « Clair » facultatif, en VM séparée et sans Tor, signalé comme
  **non anonyme**. Avertir avant de l'ouvrir en même temps qu'une identité anonyme.

## 5. Réseau

- Pare-feu en refus par défaut, à chaque niveau. Si Tor s'arrête, plus rien ne sort.
- DNS, IPv6, WebRTC et heure : aucun chemin hors Tor. Synchronisation de l'heure de type sdwdate.
- Adresse MAC aléatoire, nom d'hôte banal, Bluetooth coupé.
- Premier lancement : connexion directe, pont (obfs4, Snowflake, WebTunnel) ou hors ligne, avec une phrase
  sur ce que voit le fournisseur d'accès. Portail captif : navigateur isolé et temporaire.
- VPN facultatif, avec ses compromis ; jamais présenté comme un gain d'anonymat automatique.

## 6. Protection locale

- LUKS2 argon2id obligatoire ; phrase de passe forte générée sur demande. Pas de déverrouillage automatique.
- Verrouillage rapide, extinction d'urgence par raccourci ou retrait d'une clé USB, effacement de la RAM à
  l'arrêt, pas d'hibernation, swap chiffré à clé jetable.
- USBGuard, micro et caméra coupés par défaut, protection contre l'analyse de frappe de type kloak.
- Écran de connexion sans liste des comptes.
- Ne jamais annoncer de « déni plausible » : la présence de Ghost sur le disque est visible.

## 7. Applications

Essentiel : Tor Browser, KeePassXC, OnionShare, mat2, messagerie compatible Tor, éditeur de texte,
visionneuse isolée pour documents suspects. Décidé le 2026-12-20 : trousse complète dans les postes, identique pour tous,
et hôte presque vide ; voir [32-ghost-logiciels.md](32-ghost-logiciels.md), qui l'emporte.

## Contraintes

- Aucun identifiant unique, aucun compte GulOS, aucune télémétrie, même volontaire.
- Mises à jour de sécurité rapides ; suivre les avis de Tor, Whonix et Debian. Écrire qui les suit et sous
  quel délai : **sans mainteneur disponible, Ghost installé ne doit pas être publié.**
- Chaque promesse affichée renvoie à un test.

## Critères de réussite

1. Capture en sortie de machine pendant 24 h d'usage, espace « Clair » fermé : uniquement des relais ou
   ponts Tor, y compris au démarrage, à l'arrêt, au changement de réseau et quand Tor est tué.
2. Poste de travail supposé compromis (root) : il ne peut pas découvrir l'IP, l'adresse MAC ni le nom de
   l'hôte.
3. Empreinte de Tor Browser identique à celle de Tor Browser sur Whonix.
4. Après fermeture d'un poste jetable et redémarrage : aucune de ses données récupérable sur le disque
   déverrouillé.
5. Modèle de menace publié : contre qui Ghost protège, contre qui il ne protège pas.

## Première action

Faite : voir [ghost.md](../ghost.md). Continuer avec [31-ghost-vpn-destruction.md](31-ghost-vpn-destruction.md).
