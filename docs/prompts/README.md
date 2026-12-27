# Prompts par édition

Donner à l'agent, dans cet ordre : [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md), puis **un seul**
prompt d'édition. Une session par édition. Pour les logiciels installés, proposés et leur gestionnaire : ajouter
[07-catalogue.md](07-catalogue.md), puis le prompt « logiciels » de l'édition.

« Livré » veut dire présent dans les ISO, pas terminé : ce qui manque est dans [REPRISE.md](../REPRISE.md) et dans la page de chaque
édition.

| Prompt | Édition | Phase |
|---|---|---|
| [05-themes-bureaux.md](05-themes-bureaux.md) | Toutes : couleurs, clair et sombre, bureaux | 1, livré dans la 0.1.0 |
| [06-paquets.md](06-paquets.md) | Toutes : paquets de base, interface de Burrow | 1, Kit et Den faits |
| [07-catalogue.md](07-catalogue.md) | Toutes : logiciels, noyau protégé, gestionnaire, catalogue ([liste](../catalogue-reference.md)) | 1, livré dans la 0.1.0 |
| [08-chantier-parallele.md](08-chantier-parallele.md) | Toutes : finir le reste à plusieurs agents, un par édition ; fenêtre de fin d'installation | après Ghost |
| [09-audit-contenu.md](09-audit-contenu.md) | Toutes : audit de tout le contenu, sans rien modifier ; verdict par élément et plan | après la 0.1.0 |
| [40-kit.md](40-kit.md) | Kit, minimaliste | 1, livré dans la 0.1.0 |
| [41-kit-logiciels.md](41-kit-logiciels.md) | Kit : logiciels | 1, livré dans la 0.1.0 |
| [50-den.md](50-den.md) | Den, généraliste | 2 |
| [51-den-logiciels.md](51-den-logiciels.md) | Den : logiciels | 2, livré dans la 0.1.0 |
| [20-frenzy.md](20-frenzy.md) | Frenzy, jeu | 3 |
| [21-frenzy-logiciels.md](21-frenzy-logiciels.md) | Frenzy : logiciels | 3, livré dans la 0.1.0 |
| [10-hunter.md](10-hunter.md) | Hunter, forensic, pentest, OSINT | 4 |
| [11-hunter-logiciels.md](11-hunter-logiciels.md) | Hunter : arsenal complet d'office | 4, livré dans la 0.1.0 |
| [30-ghost.md](30-ghost.md) | Ghost, anonymat | 5 |
| [31-ghost-vpn-destruction.md](31-ghost-vpn-destruction.md) | Ghost, après 30-ghost : VPN, cloisonnement, urgence | 5, livré dans la 0.1.0 |
| [32-ghost-logiciels.md](32-ghost-logiciels.md) | Ghost : trousse complète des postes | 5, livré dans la 0.1.0 |
| [60-master.md](60-master.md) | Master, intégrale | 6 |
| [61-master-logiciels.md](61-master-logiciels.md) | Master : logiciels | 6, livré dans la 0.1.0 |
| [70-burrow.md](70-burrow.md) | Burrow, serveur domestique | 8 |
| [71-burrow-logiciels.md](71-burrow-logiciels.md) | Burrow : services | 8, livré dans la 0.1.0 |
| [72-burrow-accueil.md](72-burrow-accueil.md) | Burrow, après 71 : page d'accueil dans Cockpit, aux couleurs de l'édition | 8, faite le 23 décembre, dans l’ISO 0.1.0 depuis son remplacement le soir même |

## Faits vérifiés le 2026-12-18

- Brave Origin, gratuit sous Linux, paquet `brave-origin` : [brave.com/origin/linux](https://brave.com/origin/linux/)
  et index du dépôt APT. Emplacement des règles :
  [aide de Brave](https://support.brave.app/hc/en-us/articles/360039248271). Conditions :
  [brave.com/terms-of-use](https://brave.com/terms-of-use/).
- Trace Labs sur Debian 13 depuis la version 2026.05, dépôt APT annoncé avec la 2026.10 :
  [versions](https://github.com/tracelabs/tlosint-vm/releases), [apt.tracelabs.org](https://apt.tracelabs.org/).
- Limites de `blockdev --setro` et correctif de 2020 :
  [Linux-write-blocker](https://github.com/msuhanov/Linux-write-blocker).
- Tor avec un autre navigateur, déconseillé : [support.torproject.org](https://support.torproject.org/tbb/tbb-9).
- Whonix 18 sur Debian 13 :
  [annonce](https://forums.whonix.org/t/whonix-18-0-8-7-released-major-release-upgrade/22469).
- Présence des paquets : API madison de Debian. Options des noyaux : fichiers `/boot/config-*` des images
  construites.

Les contenus de packs sont des points de départ : seuls les noms donnés comme relevés dans les prompts ou dans
[versions.md](../versions.md) ont été contrôlés.
