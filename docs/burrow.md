# Burrow : système, page web, Immich

**Statut :** vague 1 du chantier. Écrit d'après [prompts/70-burrow.md](prompts/70-burrow.md) et
[71-burrow-logiciels.md](prompts/71-burrow-logiciels.md). Chaque ligne « essayé » renvoie à un essai rejouable dans
`editions/burrow/tests/`. Le reste est dit « construit, non essayé » ou « non fait ».

## Essayé

ISO d'essai (`GULOS_ESSAI=1`, zstd 3) du 2026-12-21, sous QEMU/KVM. Rejouer : `GULOS_TEST_MDP=… editions/burrow/tests/burrow.sh <iso>`.

| Promesse | Essai | Résultat |
|---|---|---|
| Live démarre, sans service en échec | `tests/boot.sh` (BIOS, UEFI, Secure Boot) | 3 sur 3 ; 475 à 487 Mo de RAM ; seul 9090 écoute |
| S'installe (Secure Boot, disque chiffré non essayé) | Calamares sous cage, piloté à la souris | « Installation terminée » ; démarre, aucun service en échec, tty1 donne un terminal |
| Page web : un port, un seul compte, 2FA | `tests/web.sh` | 11 vérifications sur 11 |
| 9090 fermé en adresse publique, ouvert en privée | deux espaces de noms réseau dans la VM | `pub=000 prv=200` |
| Immich installé, photo envoyée, sauvegarde, restauration neuve | `burrow.sh` | Photo retrouvée, empreinte sha256 identique |

Non essayé : installation en BIOS, installation chiffrée, balayage depuis une vraie adresse publique, redémarrage d'Immich
après coupure franche, `retirer`, mise à jour.

## Ce qui est construit

- **Pas de bureau** (`DESKTOP=none`). L'installateur (Calamares) tourne sous `cage` en live ; installé, `gulo-burrow ecran`
  ouvre la page d'administration en plein écran (cage et Firefox ESR), fermée ensuite. Aucun navigateur n'est installé par
  l'installateur (la séquence de Calamares est celle du socle, sans Brave ni gestionnaire d'affichage).
- **Page d'administration : Cockpit**, sur HTTPS, port 9090.
- **Services : `gulo-service`**, un compte système, un dossier de données, une sauvegarde et un port par service.
  Seul Immich a une fiche (`/usr/share/gulos/services/immich/`).
- **Sauvegarde : restic.** `borgbackup` est retiré de la liste (prompt 71 : n'en garder qu'un). Restic est le seul essayé.

## Ports

Le pare-feu (`/etc/nftables.conf` de Burrow) refuse tout en entrée sauf ce tableau, et seulement depuis des adresses privées
(10/8, 172.16/12, 192.168/16, 169.254/16, fc00::/7, fe80::/10).

| Port | Service | Quand | Pourquoi ce port |
|---|---|---|---|
| 9090/tcp | Cockpit (page d'administration) | Toujours | Prompt 71 § 1 : seule exception avant activation. Port par défaut de Cockpit |
| 2283/tcp | Immich | Après `gulo-service installer immich` | Port par défaut d'Immich ; le fichier `/etc/gulos/nft.d/immich.nft` n'existe qu'à ce moment |

Aucun port n'est ouvert vers Internet. Samba et NUT sont installés et arrêtés.

## Page web

- Cockpit écoute sur `*:9090` ; le pare-feu ne l'ouvre qu'aux adresses privées. HTTPS seulement (certificat auto-signé créé
  par Cockpit au premier démarrage : Firefox, sur l'écran du serveur, demande de l'accepter).
- **Aucun compte par défaut.** Le seul compte qui peut ouvrir la page est celui que l'installateur crée ; root est verrouillé.
  Aucun mot de passe ni secret n'est dans le dépôt ; les essais reçoivent le mot de passe de test par l'environnement.
- **Double authentification** : `/etc/pam.d/cockpit` exige le mot de passe puis un code à usage unique
  (`libpam-google-authenticator`). Sans secret enregistré, la connexion est refusée. Le secret s'enregistre à la console :
  `gulo-burrow 2fa` (annoncé par le message de connexion). Limiteur : 3 essais par 30 s, code utilisable une seule fois.
- Aucune clé de sécurité (`libpam-u2f`) n'est encore branchée : le paquet est installé, non essayé.

## Services (`gulo-service`)

`gulo-service liste | installer | sauvegarder | restaurer | retirer`. Un compte `svc-<service>` sans connexion, ses
conteneurs Podman sans droits d'administrateur (Quadlet), ses données dans `/srv/burrow/<service>`, son port ouvert au réseau
local seulement tant que le service est installé.

**Immich** (fiche `/usr/share/gulos/services/immich/`) : serveur v4.0.0, PostgreSQL 19 avec VectorChord 1.5.0, Valkey 9, images
figées par empreinte `sha256`. Sans apprentissage automatique : `immich-machine-learning` n'est pas installé (1,5 Go de plus,
et une image de plus), donc ni recherche par contenu ni reconnaissance des visages.

| Image | Origine | Signature | Licence |
|---|---|---|---|
| `ghcr.io/immich-app/immich-server` | Projet Immich, GitHub | **Non vérifiée** : seule l'empreinte figée garantit l'identité | AGPL-3.0 |
| `ghcr.io/immich-app/postgres` | Projet Immich | **Non vérifiée** (empreinte figée) | PostgreSQL ; VectorChord AGPL-3.0 |
| `docker.io/valkey/valkey` | Projet Valkey, Docker Hub | **Non vérifiée** (empreinte figée) | BSD-3 |

Licences relevées de mémoire des projets, non relues dans les images : à confirmer avant publication.

**Sauvegarde** : restic (dépôt chiffré). La phrase est créée au premier usage dans `/etc/gulos/sauvegarde.cle` (root, 0600) et
**doit être notée hors du serveur**. La sauvegarde contient les photos, un export complet de la base et le secret de la base.
**Restauration** : sur un système neuf, `gulo-service restaurer immich --depot <dépôt> --cle <fichier de la phrase>`.

## Non fait

Disques redondants, instantanés, contrôle d'intégrité, alerte SMART, WireGuard, sauvegarde hors site guidée, mise à jour avec
retour automatique, retrait avec export, ajout d'un conteneur Quadlet « hors catalogue », fiche de service dans la page web
(il n'y a que la ligne de commande), les autres services du tableau du prompt 71, `borgbackup` (retiré), clés `libpam-u2f`,
UPS (`nut-client` installé, arrêté), comparaison Btrfs / ZFS / mdadm du prompt 70, Burrow comme cible de sauvegarde de Kit, Den, Frenzy.
