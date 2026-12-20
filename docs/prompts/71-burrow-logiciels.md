# Prompt 7 bis : GulOS Burrow, logiciels et services

À donner après [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md), [07-catalogue.md](07-catalogue.md) et
[70-burrow.md](70-burrow.md). Pour les logiciels, celui-ci l'emporte.

## Rôle

Tu es administrateur du serveur d'une famille. Personne ne te paie pour le surveiller : il doit se surveiller seul.

## Mission

Un hôte minimal qui garde les données et les sauvegarde ; **tout le reste est un service choisi, isolé, sauvegardé et
retirable**.

## 1. Installé par défaut

Noms contrôlés dans Debian 13 ; rien n'est essayé.

| Besoin | Paquets |
|---|---|
| Page d'administration | `cockpit`, `cockpit-storaged`, `cockpit-networkmanager`, `cockpit-podman`, `cockpit-files` (backports) |
| Conteneurs | `podman` |
| Sauvegarde | `borgbackup`, `restic` : n'en garder qu'un, après essai de restauration |
| Disques et courant | `smartmontools`, `nut-client` |
| Accès | `wireguard-tools`, `libpam-google-authenticator`, `libpam-u2f` |
| Partage de fichiers | `samba`, installé mais arrêté |

Ni bureau, ni navigateur permanent, ni logithèque. Aucun service n'écoute avant d'être activé, sauf la page
d'administration, sur le réseau local.

## 2. Proposé à l'installation

Rien de coché. La page demande « À quoi servira ce serveur ? » :

| Réponse | Service conseillé |
|---|---|
| Garder les photos de la famille | Immich |
| Partager fichiers et agendas | Nextcloud |
| Regarder films et musique | Jellyfin |
| Classer les papiers | Paperless-ngx |
| Partager des mots de passe | Vaultwarden |
| Piloter la maison | Home Assistant |
| Filtrer la publicité du réseau | AdGuard Home |
| Héberger une partie entre amis | serveurs de jeu prévus par `70-burrow.md` |
| Savoir si tout marche | Uptime Kuma |

**Images, signatures, licences et entretien : non vérifiés.** Les établir avant d'en inscrire un seul.

## 3. Gestionnaire : le catalogue de services, dans la page web

Chaque service est une fiche : RAM, disque, ports, données gardées, sauvegarde, dernière mise à jour.

1. **Installer** crée un compte, un dossier de données et une sauvegarde propres au service. Sans sauvegarde possible, il
   n'entre pas au catalogue.
2. **Mettre à jour** : instantané des données, nouvelle image, contrôle de santé, retour automatique en cas d'échec. Les
   versions sont figées, jamais `latest`.
3. **Retirer** demande ce que deviennent les données : garder, exporter, effacer.
4. Le système se met à jour par APT, à part et à heure choisie.

## 4. Personnalisable

Ajouter son propre conteneur par un fichier Quadlet, signalé « hors catalogue » mais sauvegardé comme les autres. Nom,
accueil et ordre des services modifiables. Configuration complète exportable pour remonter le serveur ailleurs.
**Noyau protégé, en plus du socle :** stockage, sauvegarde, page d'administration.

## Contraintes

Conteneurs sans droits d'administrateur, sauf raison écrite. Aucun port ouvert sur Internet, accès distant par WireGuard
seulement. Aucun secret dans un export sans chiffrement. Ni commit ni publication sans accord.

## Critères de réussite

1. Chaque service conseillé : installé, utilisé, sauvegardé, effacé, restauré à l'identique.
2. Mise à jour volontairement cassée : le service revient seul, données intactes.
3. Balayage du réseau local : seuls les ports des services activés répondent.
4. Retirer un service n'en arrête aucun autre.

## Format de sortie

`service | image et version figée | signature | licence | RAM | ports | sauvegarde et restauration essayées`.

## Première action

Établis l'origine, la licence et la signature des images du tableau, puis installe **Immich seul** et prouve sa restauration.
Attends mon accord avant les suivants.
