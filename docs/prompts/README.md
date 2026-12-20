# Prompts par édition

Donner à l'agent, dans cet ordre : [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md), puis **un seul**
prompt d'édition. Une session par édition.

| Prompt | Édition | Phase |
|---|---|---|
| [05-themes-bureaux.md](05-themes-bureaux.md) | Toutes : couleurs, clair et sombre, bureaux | 1, en cours |
| [06-paquets.md](06-paquets.md) | Toutes : paquets de base, interface de Burrow | 1, Kit et Den faits |
| [40-kit.md](40-kit.md) | Kit, minimaliste | 1, en cours |
| [50-den.md](50-den.md) | Den, généraliste | 2 |
| [20-frenzy.md](20-frenzy.md) | Frenzy, jeu | 3 |
| [10-hunter.md](10-hunter.md) | Hunter, forensic, pentest, OSINT | 4 |
| [30-ghost.md](30-ghost.md) | Ghost, anonymat | 5 |
| [31-ghost-vpn-destruction.md](31-ghost-vpn-destruction.md) | Ghost, après 30-ghost : VPN, cloisonnement, urgence | 5, à faire |
| [60-master.md](60-master.md) | Master, intégrale | 6 |
| [70-burrow.md](70-burrow.md) | Burrow, serveur domestique | 8 |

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
