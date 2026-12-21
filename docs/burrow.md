# Burrow : système, page web, Immich

**Statut :** vague 1 du chantier. Écrit d'après [prompts/70-burrow.md](prompts/70-burrow.md) et
[71-burrow-logiciels.md](prompts/71-burrow-logiciels.md). Chaque ligne « essayé » renvoie à un essai rejouable dans
`editions/burrow/tests/`. Le reste est dit « construit, non essayé » ou « non fait ».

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
