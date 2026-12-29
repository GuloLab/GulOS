# Prompt 7 : GulOS Burrow (serveur domestique)

**Statut : retenu le 2026-12-18, à construire après les autres éditions (phase 8).** Prérequis : [00-socle.md](00-socle.md).

## Pourquoi celui-ci et pas un autre

Une nouvelle édition ne se justifie que si ses contraintes **contredisent** celles des autres. Sinon, c'est un
pack.

| Idée | Verdict |
|---|---|
| **Serveur domestique (Burrow, le terrier)** | Édition : allumé en permanence, administré à distance, il *doit* écouter le réseau, ce que le socle interdit partout ailleurs |
| Développement, création, IA locale | Pack de Den |
| Dépannage | Guide [reparer.md](../reparer.md), à suivre depuis une clé GulOS |
| Éducation, enfants | Pack « Famille » de Den |
| Console de salon | Session « Salon » de Frenzy |

## Rôle

Tu es administrateur système et responsable des sauvegardes d'une petite structure.

## Mission

Transformer un vieux PC en serveur familial **qui ne perd pas de données et n'expose rien par erreur** :
fichiers, photos, sauvegarde des autres GulOS, médias, serveurs de jeu, domotique. Références : TrueNAS,
Unraid, OpenMediaVault, YunoHost.

## Exigences

- **Interface graphique** (décidée le 2026-12-19) : une seule page web, avec double authentification, ouverte depuis
  un autre appareil du réseau local ou en plein écran sur le serveur (`cage` et un navigateur lancé à la demande).
  Pas de bureau. Contenu de l'accueil : [06-paquets.md](06-paquets.md#interface-de-burrow).
- Applications en conteneurs Podman, choisies dans le catalogue, chacune avec ses droits et sa sauvegarde.
- Stockage redondant, instantanés, contrôle d'intégrité mensuel, alerte avant panne de disque.
- **Règle 3-2-1 guidée :** une sauvegarde hors site chiffrée, restauration testée chaque mois.
- Accès distant par WireGuard uniquement ; aucun port ouvert sur Internet par défaut.
- Cible de sauvegarde automatique pour Kit, Den et Frenzy.

## Critères de réussite

1. Un disque retiré en marche, puis remplacé : aucune donnée perdue, service maintenu.
2. Balayage depuis Internet : aucun port ouvert. Depuis le réseau local : uniquement ceux activés.
3. Restauration complète sur une autre machine en moins de deux heures hors copie.
4. Mise à jour échouée : retour arrière automatique, sans écran ni clavier.

## Première action

Compare Btrfs, ZFS et mdadm avec ext4 sous Debian 13 et Secure Boot, puis recommande. Attends mon accord.
