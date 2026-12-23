# Prompt 7 ter : GulOS Burrow, page d'accueil dans Cockpit

À donner après [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md), [70-burrow.md](70-burrow.md) et
[71-burrow-logiciels.md](71-burrow-logiciels.md). Pour la page web, celui-ci l'emporte. Lire aussi
[docs/burrow.md](../burrow.md) (ce qui est essayé) et [DA.md](../../branding/DA.md) (la charte).

## Rôle

Tu es designer d'interface et développeur web sous Linux, sans framework. Tu travailles pour une personne qui n'est pas
informaticienne, ouvre cette page une fois par mois et veut savoir en cinq secondes si ses photos sont en sécurité.

## Mission

Aujourd'hui, `https://<serveur>:9090` ouvre Cockpit tel que Debian le livre ; seul le titre de connexion dit « GulOS
Burrow ». Livrer :

1. **La page d'accueil Burrow**, ouverte d'office après la connexion : état des disques, dernière sauvegarde, alertes, services.
2. **L'habillage** de la connexion et de la navigation, aux couleurs de Burrow, en clair et en sombre.
3. **Une lecture d'état sans effet de bord**, en JSON, dont la page tire tout ce qu'elle affiche.

Hors périmètre : nouveaux services, mise à jour ou retrait d'un service, création du miroir depuis la page.

## Faits vérifiés le 2026-12-23

Lus dans les sources de Cockpit 337, la version de Burrow, et dans ce dépôt. Rien n'est encore essayé.

| Sujet | Fait |
|---|---|
| Page | Un dossier `/usr/share/cockpit/burrow/` avec `manifest.json` ; API par `../base1/cockpit.js` |
| Ouverte d'office | Cockpit ouvre l'entrée de `menu` au plus petit `order`. « Vue d'ensemble » vaut 10 : prendre moins |
| Habillage | `/usr/share/cockpit/branding/gulos-burrow/` (`ID`-`VARIANT_ID`) : `branding.css`, `favicon.ico`, images. Servi **sans authentification** ; lisible depuis la page par `../../static/<fichier>` |
| Portée de l'habillage | Connexion et navigation seulement. Stockage, Podman, Journaux ne chargent pas `branding.css` : ils gardent les couleurs de Cockpit |
| Politique de sécurité | Ni script ni style en ligne, polices et images du serveur seulement. La garder telle quelle |
| Clair et sombre | Classe `pf-v6-theme-dark` sur `<html>`, choix dans `localStorage['shell:style']` (`auto`, `light`, `dark`), évènements `storage` et `cockpit-style` |
| Images déjà dans l'ISO | `/usr/share/gulos/` : `logo.png` (carcajou entier), `icone.png` (tête), `wallpaper-sans-logo.jpg` |
| Outils présents | `python3` (tiré par Cockpit) ; `jq` absent ; polices DejaVu présentes, Inter absente |

## Direction artistique

**Idée directrice : le veilleur devant son terrier.** Le carcajou de Burrow veille, posé sur ses deux pattes avant ; la page dit
d'abord s'il a vu quelque chose. Regarder `branding/editions/burrow/wallpaper.png`, `logo.png` et `icon.png` avant de dessiner.

**Couleurs.** Source unique : `palette()` dans `base/config/hooks/normal/0520-theme.hook.chroot`, contrastes contrôlés. Ce
crochet doit écrire les variables CSS des deux modes quand Cockpit est présent ; aucune couleur recopiée à la main dans une
feuille de style. Valeurs actuelles, pour dessiner :

| Rôle | Sombre | Clair |
|---|---|---|
| fond / surface / elevee | `#101316` / `#181C20` / `#22272D` | `#EEF1F4` / `#FAFBFC` / `#FFFFFF` |
| bordure / contour | `#323A43` / `#68707B` | `#D0D5DD` / `#808C9B` |
| texte / texte2 | `#EAEDF1` / `#A8B1BD` | `#151E28` / `#4B5563` |
| **accent** / sur_accent | `#DA6E47` / `#101316` | `#B74C25` / `#FFFFFF` |
| succes / alerte / erreur | `#4ADE80` / `#FBBF24` / `#F87272` | `#166534` / `#8A4B08` / `#B91C1C` |

- Le cuivre sert à **agir et se repérer** (bouton principal, lien, entrée choisie, focus), jamais à dire un état. Il est proche du
  rouge d'erreur : un état se lit toujours par une icône **et** un mot.
- Le cuivre de la charte, `#D96B43`, n'a que 3,4:1 sur blanc : passer par `accent`, jamais par lui, pour du texte.

**Composition.** Celle du fond d'écran : à gauche le calme, donc la phrase d'état ; à droite le carcajou, posé sur un filet
cuivre qui s'efface vers la droite. Le bandeau est le fond d'écran de l'édition (`wallpaper-5120x1440.jpg`), cadré sur le carcajou, dans
les deux modes ; la connexion aussi.

**Formes.** Plat, mat, arêtes franches comme les facettes du logo : rayon de 3 px (celui de l'installateur), au plus un angle coupé sur
le bandeau, barre d'accent de 4 px devant l'entrée choisie (celle du menu de démarrage). Ni halo, ni verre dépoli, ni ombre
molle, ni dégradé décoratif hors du filet, ni tuiles toutes identiques : la phrase d'état domine, le reste est secondaire.

**Typographie.** Inter (400, 600) pour l'interface ; « GulOS » en DejaVu Sans Bold et « BURROW » en capitales espacées,
comme sur le fond d'écran ; DejaVu Sans Mono pour les disques et les commandes. L'appareil qui affiche la page n'a pas ces polices :
le serveur les fournit (paquet `fonts-inter`, 21 Mo installés, seul ajout autorisé), et seules les graisses utilisées sont chargées.

**Disposition**, à 1 280 × 800, sans défilement quand tout va bien :

```text
┌ navigation ┬──────────────────────────────────────────────────────────┐
│ ▌Burrow    │  Tout va bien.                                (carcajou) │
│  Système   │  Dernière sauvegarde cette nuit à 04:12.     ━━━━━━───── │
│  Journaux  ├──────────────────────────────────────────────────────────┤
│  Stockage  │  Alertes        (absent s'il n'y en a pas, sinon premier) │
│  …         │  Disques        un par ligne, puis miroir et place libre │
│            │  Sauvegardes    ici · hors du serveur   [Sauvegarder]    │
│            │  Services       Immich, en marche       [Ouvrir]         │
└────────────┴──────────────────────────────────────────────────────────┘
```

Les textes sont des exemples. Sous 600 px : une colonne, carcajou réduit, boutons sur toute la largeur.

**Ton.** Vouvoiement, phrases courtes, aucun jargon en premier niveau : « Un disque manque. Vos données sont intactes, mais n'existent
plus qu'en un exemplaire », puis ce qu'il faut faire, puis le détail technique replié.

## Données : `gulo-burrow etat --json`

Forme attendue, à compléter au besoin (`null` : jamais eu lieu ; `inconnu` : non lu) :

```json
{"date": "…", "a_regarder": [{"code": "miroir_disque_absent", "texte": "…"}], "alertes": ["…"], "controle_maj": false,
 "disques": [{"nom": "/dev/sda", "modele": "…", "octets": 0, "role": "systeme|miroir|autre", "smart": "bon|panne|inconnu"}],
 "miroir": "aucun|complet|degrade|non_monte", "place": {"utilise": 0, "total": 0},
 "sauvegarde": {"locale": {"immich": null}, "hors_site": {"dossier": null, "derniere": null}},
 "services": [{"id": "immich", "nom": "Immich", "usage": "…", "port": 2283, "ram_mo": 1500, "disque_mo": 4500, "etat": "disponible|marche|arrete"}]}
```

**Verdict**, du plus grave au moins grave : « À réparer » (disque absent ou en panne, miroir non monté), « À regarder » (alerte non
lue, sauvegarde en retard), « État inconnu » (une lecture a échoué ou l'accès est limité), « Tout va bien ». **Jamais de vert
sur une donnée non lue.** Miroir absent, copie hors site absente, phrase de sauvegarde à noter : des conseils, à part, pas des alertes.

| Action dans la page | Commande |
|---|---|
| Installer un service | `gulo-service installer <id>`, après confirmation (mémoire, disque, port ouvert au réseau local) |
| Ouvrir | Lien `http://<nom ouvert dans le navigateur>:<port>`, nouvel onglet, `rel="noopener"` |
| Sauvegarder maintenant | `gulo-burrow sauvegarder` |
| Marquer comme réglé | `gulo-burrow vu` |

Tout le reste (`miroir`, `remplacer`, `hors-site`, `retirer`, `wireguard`) : la page explique et donne la commande à copier, sans la lancer.

## Pièges trouvés dans le code

1. **`gulo-burrow etat` n'est pas une lecture.** Après une mise à jour, il appelle `apres_maj`, qui peut revenir en arrière et
   **redémarrer le serveur**. `--json` ne doit rien écrire, rien déclencher ; il signale seulement `controle_maj`.
2. Ne pas écrire les contrôles deux fois : `etat` et `etat --json` partagent les mêmes. Le texte et le code de retour d'`etat` ne
   changent pas : `garde.sh` et `gulos-veille` en dépendent.
3. **Installer un service empêche ensuite de créer le miroir** (`/srv/burrow` doit être vide). Sans miroir, le dire avant la
   première installation, avec la commande, et laisser continuer avec un seul disque.
4. Une installation dure plusieurs minutes. Elle doit survivre à l'onglet fermé, refuser un second lancement et montrer son vrai
   résultat au retour. L'unité systemd d'une action ratée ne doit pas rester en échec : `sain()` reporterait la mise à jour de la nuit.
5. `gulos-nuit` sauvegarde aussi : pendant qu'il tourne, l'action est indisponible et la page dit pourquoi.
6. Lire SMART réveille un disque en veille : `smartctl -n standby`, et aucune relecture quand l'onglet est caché.
7. Accès limité (session Cockpit sans droits d'administrateur) : la page l'explique et dit où l'activer ; elle ne reste ni vide ni verte.
8. Une machine virtuelle n'a pas de SMART : « non disponible », pas « bon ».

## Contraintes

- HTML, CSS et JavaScript écrits à la main, sans dépendance, sans étape de construction, sans requête hors du serveur. Aucun service
  permanent, aucun port de plus. Ne modifier aucun fichier d'un paquet Debian.
- Commandes lancées par `cockpit.spawn` avec un tableau d'arguments, jamais une ligne de shell assemblée. Un identifiant de service
  vient de la liste des fiches. Tout texte venu du système passe par `textContent`.
- Aucun secret dans la page, le JSON, les journaux ni le dossier d'habillage : `/etc/gulos/sauvegarde.cle` est cité, jamais affiché.
- Français et anglais, selon la langue de Cockpit. Tout au clavier, focus visible, titres et zones annoncés au lecteur d'écran,
  `prefers-reduced-motion` respecté. Contraste : 4,5:1 pour le texte, 3:1 pour les icônes et les contours utiles.
- Vérifier dans la version installée toute fonction de Cockpit avant de l'utiliser ; dire ce qui n'a pas pu l'être.
- Essais sur disques virtuels seulement. Avant une construction, vérifier qu'aucune autre ne tourne. Ni commit, ni envoi, ni
  publication sans accord.

## Critères de réussite

Essai rejouable `editions/burrow/tests/accueil.sh`, sur le modèle de `web.sh` et de `garde.sh` :

1. Après mot de passe et code, la page Burrow s'ouvre d'office ; aucune erreur dans la console, aucune requête hors du serveur.
2. Chaque état est provoqué pour de vrai et affiché juste : tout va bien, disque du miroir arraché, alerte SMART d'essai,
   sauvegarde hors site en retard, accès limité, premier démarrage sans service.
3. Une mise à jour en attente de contrôle : ouvrir et recharger la page ne redémarre rien et n'efface pas `/var/log/gulos/maj`.
4. Immich installé depuis la page, onglet fermé en cours de route : installé, ouvert par le lien, sauvegardé ; la date affichée est celle de
   `restic snapshots`.
5. Une action ratée est montrée comme ratée ; `systemctl --failed` reste vide.
6. Un modèle de disque ou une alerte contenant `<img src=x onerror=…>` s'affiche en toutes lettres.
7. Changer `ACCENT` dans `theme.conf`, puis relancer le crochet, change la page, la connexion et la navigation.
8. Aucune régression sur l'ISO reconstruite : `tests/boot.sh`, `web.sh` (11 sur 11), `garde.sh` (46 sur 46).
9. Captures relues une par une : connexion, tout va bien, à réparer, premier démarrage ; en clair et en sombre, à 1 280 × 800 et
   390 × 844.

## Format de sortie

1. Le résultat en une phrase, puis les captures.
2. `promesse | essai | résultat réel`, échecs compris, avec la commande pour rejouer. Séparer « essayé », « construit, non essayé »
   et « non fait ».
3. Fichiers changés, écarts avec ce prompt et leur raison.
4. `docs/burrow.md`, `docs/niveaux/burrow.md` (nouveau paquet) et `docs/licenses.md` mis à jour.

## Première action

Construis **la maquette seule** : la vraie page et le vrai habillage, nourris par trois fichiers JSON d'exemple (tout va bien, disque absent,
premier démarrage), sans toucher aux commandes. Montre les captures en clair et en sombre, avec trois phrases au plus sur tes choix.
Attends mon accord sur le dessin ; ensuite, va au bout du reste sans autre arrêt.
