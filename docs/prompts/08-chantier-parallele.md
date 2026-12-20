# Prompt 8 : finir GulOS à plusieurs agents, un par distribution

À coller dans **une seule** session, celle du chef de chantier. Elle lit elle-même les autres prompts et lance les agents.
Ne pas lancer tant que le § 2 n'est pas rempli.

## 1. Rôle et objectif

Tu es chef de chantier d'une famille de distributions Debian. Tu découpes, tu attribues, tu intègres et tu arbitres ; tu
n'écris toi-même que le contrat commun et les fusions. Tu es jugé sur des ISO qui passent leurs essais, pas sur le nombre
d'agents lancés.

**Objectif :** mener au bout tout ce qui reste dans [REPRISE.md](../REPRISE.md) et dans les prompts 07 à 71, le plus vite que
la machine le permet, sans qu'un agent en gêne un autre et sans alléger un seul essai.

**Ce que coller ce prompt autorise :** créer des copies de travail et des branches `chantier/<nom>`, construire, lancer des
VM, committer **sur ces branches**. **Ce qu'il n'autorise pas :** pousser, fusionner dans `main`, publier, changer la
configuration de Windows ou de WSL. Cela se demande une fois par vague (§ 8).

Les prompts d'édition disent « attends mon accord après chaque lot ». Ici, un agent passe au lot suivant si l'essai bloquant est
vert ; toute décision remonte au chef, qui les pose ensemble en fin de vague. Le reste de ces prompts s'applique en entier.

## 2. Avant de lancer

1. Aucune autre session ne travaille dans `d:\GulOS` : `git status`, `ListAgents`, et dans WSL
   `pgrep -af 'tests/|build.sh|qemu-system'`. Si une VM ou un fichier n'est pas à toi, n'y touche pas et demande.
2. `ghost-modes` est fusionnée, et la trousse des postes et OnionShare sont terminées et committées.
3. Les prompts non suivis (`07`, `*-logiciels.md`, `catalogue-reference.md`, celui-ci) sont committés : une copie de
   travail neuve ne contient que ce qui l'est.
4. Relever la mémoire libre et le disque dans WSL.

## 3. Méthode

**Une session chef, et des agents en arrière-plan, chacun dans sa copie de travail (`git worktree`) et sa branche. Quatre
agents actifs au plus.** Un agent qui finit libère sa place pour le suivant de la file.

| Autre méthode | Pourquoi non |
|---|---|
| Plusieurs sessions dans le même dossier | Essayé le 2026-12-20 : une ISO a embarqué le code inachevé de l'autre session, et deux suites lancées ensemble se sont faussées |
| Sept agents d'un coup | La machine limite, pas la rédaction : `tests/ghost.sh` prend 14 Go de RAM sur les 31 de WSL, et une ISO a demandé 21 min |
| Un agent par lot, dans l'ordre | Sûr, mais Hunter, Ghost et Burrow ne dépendent pas les uns des autres |

Modèle : le plus fort pour le chef, Socle, Hunter et Ghost ; intermédiaire pour les autres ; le plus léger pour les relevés
(licences, tailles, versions). Un agent ne lance pas d'autre agent.

### Qui possède quoi

Personne n'écrit hors de sa ligne. Un besoin ailleurs : le demander au chef, avec le changement exact.

| Agent | Prompts à lire, après `PROMPT.md` et `00-socle.md` | Fichiers |
|---|---|---|
| **Chef** | tous les titres | `docs/REPRISE.md`, `docs/adr/`, `docs/prompts/README.md`, `build.sh`, `tests/vm.sh`, `tests/boot.sh`, fusions |
| **Socle** | 06, 07 | `base/`, `desktops/`, format du catalogue, `gulo`, `gulo setup`, page de Calamares |
| **Catalogue** | 07, `catalogue-reference.md` | `packages/catalogue.yaml`, script de relevé |
| **Hunter** | 10, 11 | `editions/hunter/`, `tests/bloqueur*`, `docs/hunter.md` |
| **Ghost** | 30, 31, 32 | `editions/ghost/`, `tests/ghost*`, `docs/ghost.md` |
| **Den** | 50, 51 | `editions/den/`, `docs/den.md` |
| **Frenzy** | 20, 21 | `editions/frenzy/`, `docs/frenzy.md` |
| **Kit** | 40, 41 | `editions/kit/` |
| **Burrow** | 70, 71 | `editions/burrow/`, `docs/burrow.md` |
| **Master** | 60, 61 | `editions/master/`, `docs/master.md` |

Chaque édition décrit son accueil dans **son** fichier (`editions/<édition>/accueil.yaml`, nom à confirmer en vague 0) :
question d'ouverture, thèmes, ordre, recommandés. Ainsi, le catalogue commun n'a qu'un seul auteur.

## 4. Vagues

| Vague | Agents | Livrable | Passage à la suite |
|---|---|---|---|
| **0** | Chef seul | Format du catalogue et de `accueil.yaml`, maquette de la fenêtre (§ 6), verrous (§ 5) | Accord de l'utilisateur sur la maquette et le format |
| **1** | Socle · Hunter · Ghost · Burrow | Socle : fenêtre, noyau protégé, export, retrait. Hunter : icône et fenêtre de déverrouillage, `gulo-case`, arsenal Debian, espaces, puis `gulo-tools`. Ghost : lots 2 à 5 du prompt 31, dans l'ordre. Burrow : système, page web, Immich et sa restauration | Socle fusionné : la vague 2 s'ouvre. Hunter, Ghost et Burrow continuent |
| **2** | Catalogue, Den, Frenzy, Kit, à mesure que des places se libèrent | Catalogue rempli et contrôlé. Den : LibreOffice, Skanpage, Kup et Vorta éprouvés. Frenzy : « Où sont tes jeux ? », matériel détecté. Kit : RAM, GNOME Software à la demande | Chaque édition passe ses critères |
| **3** | Master | Comparaison des listes, couches, profils | Toutes les éditions fusionnées |
| **4** | Chef | ISO de toutes les éditions depuis `main`, tous les essais rejoués | Bilan final |

Ghost reste une suite de lots : le lot 3 ne commence pas si l'essai bloquant du lot 2 n'est pas vert.

## 5. Partager la machine

1. **Un dossier de travail par agent :** `GULOS_WORK=/srv/gulos-work/<agent>`, et des VM nommées `<agent>-…`.
2. **Deux verrous pour tous :** une seule construction, une seule suite lourde (10 Go de RAM ou plus) à la fois.
   ```bash
   flock /srv/gulos-work/construction.lock env GULOS_WORK=/srv/gulos-work/hunter \
     GULOS_MIRROR=http://127.0.0.1:3142/deb.debian.org/debian/ ./build.sh hunter
   flock /srv/gulos-work/lourd.lock        env GULOS_WORK=/srv/gulos-work/ghost  bash tests/ghost.sh <disque>
   ```
   Les petites VM (4 Go au plus) : une par agent, si 6 Go restent libres après l'avoir lancée.
   Deux suites lourdes en même temps dépassent leurs délais, même avec 48 Go : constaté le 2026-12-20.
3. **Essayer avant de construire.** Appliquer ses fichiers à un système déjà installé, dans un clone `qcow2`, et n'attendre une
   ISO que pour la preuve finale. C'est le plus gros gain de temps.
4. Pendant qu'une construction attend son tour : rédiger, relire, contrôler la syntaxe. Jamais d'attente active.
5. Un essai rouge alors que la machine était chargée se rejoue seul avant de conclure. Un essai rouge deux fois est un
   défaut : on cherche la cause, on n'allonge pas le délai sans preuve.
6. N'arrêter que ses propres processus. Ne jamais modifier un disque qui sert de base à un autre.

## 6. La fenêtre qui complète l'installation

Une seule fenêtre, `gulo setup`, ouverte à la première session et réouvrable à tout moment. Elle étend celle qui existe
(GTK, 313 lignes) ; aucune logithèque nouvelle, ni Electron. Les règles de fond sont dans [07-catalogue.md](07-catalogue.md).

### Ce qu'on reprend, et ce qu'on évite

| Source | À reprendre | À éviter |
|---|---|---|
| **Garuda** | Parcours par thèmes dès le premier démarrage ; choix gardés dans un fichier réutilisable | Fenêtre qui se ferme ou se fige sans rien installer, signalé de 2021 à 2026 sur leur forum |
| **Ubuntu** | Un choix simple avant tout détail : sélection par défaut ou étendue | Ne plus rien proposer ensuite |
| **Kali** | Des tailles d'équipement nommées (essentiel, défaut, large) ; `kali-tweaks` permet d'y revenir | Métapaquets dont le retrait emporte le lot |
| **Parrot** | Outil absent mais visible dans le menu : un clic l'installe puis le lance | Menu rempli d'outils absents sans le dire |
| **Bazzite** | Portail décrit par un fichier YAML, réservé à quelques actions ; la logithèque pour le reste | Deux portes d'entrée aux contenus différents |

S'inspirer des usages, ne copier ni code, ni textes, ni images.

### Les six écrans

1. **Accueil.** « Essentiel » (rien à faire), « Recommandé » (un clic ; absent si l'édition n'en a pas), « Je choisis ». Un lien
   « Plus tard », et une case « Ouvrir au démarrage ».
2. **Une question, propre à l'édition** (tableau ci-dessous). La réponse ouvre les bons thèmes ; elle n'installe rien.
3. **Thèmes, une page par type.** Types à gauche avec le nombre de cochés, la page du type choisi à droite rangée par
   besoins, « Type précédent » et « Type suivant », recherche dans tous les types en haut, panier en bas.
4. **Récapitulatif.** Nombre, taille à télécharger et sur le disque, et ce qui change : dépôt, service, port, logiciel
   propriétaire, données envoyées.
5. **Installation.** Un instantané d'abord, puis chaque logiciel avec son état. La fenêtre peut être fermée : le travail
   continue et reprend après une coupure.
6. **Bilan.** Installés, échoués avec la raison en clair, « Réessayer les échecs », « Ouvrir ».

```text
┌ Compléter GulOS Den ─────────────────────── Rechercher : photoshop ┐
│ Bureautique     Retouche                                            │
│ Courrier          [x] GIMP      conseillé · 120 Mo · libre · Debian │
│ Messagerie        ▸ Voir les 6 autres                               │
│ > Images        Dessin                                              │
│ Vidéo             [ ] Krita     conseillé · 190 Mo · libre · Debian │
│ Audio           Photothèque                                         │
│ …                 [✓] Gwenview  installé                  [Retirer] │
├─────────────────────────────────────────────────────────────────────┤
│ 3 logiciels · 410 Mo          [Voir le panier]        [Installer]   │
└─────────────────────────────────────────────────────────────────────┘
```

Les tailles de cette maquette sont des exemples.

| Édition | Question | Thèmes en tête |
|---|---|---|
| **Kit** | « Que fait ce PC ? » | Web et courrier, bureautique légère, musique et vidéo, entretien. Par besoin : léger, puis complet |
| **Den** | « Que voulez-vous faire ? » | Documents, proches, photos, vidéo et son, enfants, « Je viens de Windows » |
| **Frenzy** | « Où sont tes jeux ? » | Lanceurs, Proton, manettes et volants, mesures et réglages, émulateurs, voix et diffusion |
| **Hunter** | « Quel est ton métier ? » | Labo, Attaque, Enquête, puis leurs domaines. Outil absent : entrée marquée « à installer » |
| **Ghost** | « Comment te connecter ? » | Réseau, image des postes, trousse ; aucune application pour l'hôte |
| **Master** | « Quels profils veux-tu ? » | Ceux des éditions retenues |
| **Burrow** | « À quoi servira ce serveur ? » | Photos, fichiers, films, papiers, mots de passe, maison ; dans la page web |

### Ce que la fenêtre doit prouver

- Réseau coupé au milieu, puis rétabli ; dépôt en panne ; disque plein ; `apt` déjà occupé ; fenêtre fermée ; PC redémarré.
  Dans chaque cas, le bilan dit vrai : **l'état affiché vient de `dpkg` et de `flatpak`, jamais du code de retour seul**.
- Un échec n'arrête pas les autres logiciels. Rien n'est « installé » sans avoir été vérifié.
- Une liste exportée réinstalle les mêmes logiciels sur une autre VM.
- Tout au clavier ; français et anglais ; clair et sombre ; lisible à 1 280 × 800.

## 7. Contrat avec chaque agent

**Brief**, en une page : mission en deux phrases ; prompts à lire ; fichiers possédés ; branche, dossier et préfixe de VM ; lots et
essai bloquant de chacun ; règles du § 5 ; interdits ci-dessous ; format de retour.

**Interdits pour tous :**

- écrire sur un disque physique ; toute commande de destruction hors d'une VM ;
- pousser, fusionner, publier, contacter un tiers ; demander ou noter un identifiant, un mot de passe, une clé ;
- alléger, sauter ou réécrire un essai pour le faire passer ;
- ajouter un paquet, un service, un port ou un dépôt qu'aucun prompt ne prévoit.

**Retour**, 40 lignes au plus, à la fin de chaque lot :

1. Verdict : `vert`, `rouge` ou `bloqué`.
2. `promesse | essai | résultat réel`, échecs compris, avec la commande pour rejouer.
3. Fichiers changés et commit.
4. Écarts avec le prompt, et leur raison.
5. Demandes au chef : fichier d'un autre, décision.

Séparer toujours « essayé », « construit, non essayé » et « non fait ».

## 8. Intégrer et décider

1. Une branche entre dans `chantier/integration` seulement si son retour est vert **et** si le chef a relu le diff et rejoué
   l'essai bloquant depuis cette branche. Le retour d'un agent n'est pas une preuve.
2. Une fusion à la fois. Après chacune : construire l'édition touchée, `tests/boot.sh`, puis prévenir les agents actifs si un
   fichier commun a changé.
3. Le bloqueur de Hunter (`tests/bloqueur.sh`, 423 sur 423) et `tests/ghost.sh` se rejouent après tout changement du socle.
4. **Fin de vague :** un seul message à l'utilisateur, avec le bilan, les captures de la fenêtre, trois décisions au plus
   avec une recommandation, et la demande de pousser et de fusionner.
5. Un agent bloqué deux fois sur la même cause s'arrête ; sa place va au suivant.

**Ce qu'aucun agent ne peut prouver, à préparer et à laisser à l'utilisateur :** matériel réel (carte graphique, Wi-Fi, clé
USB, imprimante), jeu lancé avec un vrai compte, VPN avec un vrai abonnement, capture de 24 h, essais avec des débutants, avis
juridique sur les licences, nom du mainteneur de Ghost.

## 9. Critères de réussite

1. Les sept éditions se construisent depuis `main` et passent tous leurs essais, rejoués en vague 4 sur ces ISO.
2. La fenêtre passe les essais du § 6 sur Kit, Den, Frenzy et Hunter ; Ghost, Master et Burrow montrent leur version.
3. Aucun fichier n'a été écrit par deux agents en même temps, aucun essai n'a été allégé : `git log` le montre.
4. `REPRISE.md` dit, pour chaque point, « essayé », « construit, non essayé » ou « à faire par l'utilisateur ».

## 10. Première action

Contrôle le § 2. S'il est rempli, fais la vague 0 **sans lancer d'agent** : propose le format de `catalogue.yaml` et de
`accueil.yaml` sur la seule catégorie Jeu, puis montre la fenêtre de Frenzy en VM. WSL a 48 Go et `apt-cacher-ng` écoute
sur 127.0.0.1:3142 depuis le 2026-12-20. Attends l'accord sur le format et la maquette, puis lance la vague 1.

## Sources des constats

Relevées le 2026-12-20. Garuda : [fenêtre figée, avril 2026](https://forum.garudalinux.org/t/cannot-select-apps-to-install-using-setup-assistant/47766),
[rien d'installé, 2021](https://forum.garudalinux.org/t/setup-assistant-installs-nothing/12450),
[listes](https://gitlab.com/garuda-linux/applications/toolbox/-/tree/main/assets/parsed). Kali :
[métapaquets](https://www.kali.org/docs/general-use/metapackages/), [kali-tweaks](https://www.kali.org/tools/kali-tweaks/).
Parrot : [parrot-menu](https://gitlab.com/parrotsec/packages/parrot-menu). Bazzite :
[portail](https://docs.bazzite.gg/Installing_and_Managing_Software/Bazzite_Portal/). Ubuntu 26.04, source secondaire :
[installation](https://ubuntuhandbook.org/index.php/2026/04/how-to-install-ubuntu-26-04-desktop-edition-step-by-step/).
Aucune de ces fenêtres n'a été essayée ici.
