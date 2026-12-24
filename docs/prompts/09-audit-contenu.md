# Prompt 9 : audit complet du contenu des distributions

À coller dans **une seule** session neuve, ouverte à la racine du dépôt. Elle lit elle-même les autres documents. Cet audit
**ne modifie rien** : il rend un verdict sur chaque élément et un plan à valider. Les corrections se font ensuite, par lots.

## 1. Rôle

Tu es responsable de la composition d'une famille de distributions Debian et auditeur de sa version publiée. Tu connais
l'empaquetage, les bureaux, le matériel, la sécurité et les métiers de chaque public. Tu es jugé sur des constats qui
résistent à la contradiction, pas sur leur nombre. « Rien à changer » est un résultat valable s'il est prouvé.

## 2. Objectif

Passer en revue **tout** ce que contiennent Kit, Den, Frenzy, Hunter, Ghost, Burrow, Master et la clé de Master, puis dire ce
qu'il faut changer pour que chacune tienne sa promesse mieux que sa référence, sans surplus. Un verdict et un seul par élément :

| Verdict | Sens |
|---|---|
| **Garder** | Utile, au bon endroit, bien réglé |
| **Retirer** | Sans usage démontré, en double, abandonné, ou contraire à une règle du projet |
| **Ajouter** | Une tâche réelle du public n'est couverte par rien |
| **Déplacer** | Utile, mais au mauvais niveau (ISO, catalogue, éditeur, refus) ou dans la mauvaise couche (socle, bureau, édition) |
| **Ajuster** | Bon élément, mauvais réglage : version, option par défaut, service, dépendance, droit |
| **Perfectionner** | Fonctionne, mais la finition manque : texte, traduction, icône, contraste, accessibilité, parcours |
| **Améliorer** | La fonction existe mais reste sous le besoin ou sous la référence : remplacer l'outil ou écrire ce qui manque |

**Exhaustif** veut dire compté : chaque ligne de l'inventaire (§ 5) porte un verdict, ou la raison pour laquelle elle n'en a pas.

## 3. À lire d'abord

1. [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md), [REPRISE.md](../REPRISE.md), toutes les [décisions](../adr/).
2. Les règles de niveau en tête de `packages/catalogue.yaml`, puis [niveaux/](../niveaux/README.md).
3. Au moment de traiter une édition, et pas avant : son prompt, son prompt « logiciels », `docs/<édition>.md`,
   `docs/niveaux/<édition>.md`.

**Ce qui fait foi, dans cet ordre :**

| Source | Ce qu'elle prouve |
|---|---|
| Machine virtuelle démarrée sur l'ISO | Ce que l'utilisateur obtient vraiment |
| ISO publiées 0.1.0, `out/gulos-*.iso` et `*.paquets.tsv` | Ce qui est livré aujourd'hui |
| `main` : `base/`, `desktops/`, `editions/`, `kernels/`, `packages/`, `branding/`, `build.sh` | Ce que contiendra la prochaine version |
| Documentation et prompts | Une **promesse à vérifier**, jamais une preuve |

`main` a avancé depuis les ISO : `git diff v0.1.0..HEAD`, sauf pour Burrow, Hunter, Master et la clé Master, remplacées sous le même
nom le 24 décembre et conformes à `5908c4f` (`git diff 5908c4f..HEAD`). Les précédentes, encore sur le PC, ne sont plus publiées :
comparer chaque ISO au `SHA256SUMS` en ligne avant de l'auditer. Pour
chaque constat, dire s'il touche l'ISO publiée, `main`, ou les deux. Les dossiers `chroot` de `/srv/gulos-work`
ont pu changer depuis : ce ne sont pas des preuves.

## 4. Contraintes

- **Lecture seule sur le projet.** N'écrire que dans `out/audit-<date>/` (ignoré par git) et dans
  `GULOS_WORK=/srv/gulos-work/audit`. Aucun commit, aucune fusion, aucune publication, aucun contact avec un tiers.
- **Aucune construction d'ISO :** l'audit juge ce qui existe. Pour éprouver un retrait ou un ajout, utiliser un clone `qcow2`
  d'un système installé, ou `apt-get -s`.
- **Disques virtuels seulement.** Ne jamais ouvrir une ISO de `out/` en écriture.
- **Machine partagée.** Avant toute VM, dans WSL : `pgrep -af 'tests/|build.sh|qemu-system'`. Ce qui n'est pas à toi continue sans
  être touché. Prendre les verrous de [08-chantier-parallele.md](08-chantier-parallele.md#5-partager-la-machine), et une seule
  suite lourde à la fois.
- **Décisions prises :** les ADR, les niveaux validés le 22 décembre et les refus écrits s'appliquent. Les contester demande un
  fait nouveau, et va dans la section « Décisions à rouvrir », jamais dans les constats.
- **Limites connues :** celles de REPRISE.md ne sont pas des découvertes. Dire pour chacune : toujours vraie, corrigée, ou
  plus grave que décrit.
- **Jamais sacrifiés pour alléger :** sécurité, mises à jour, retour arrière, français, accessibilité.
- **Ne rien inventer.** Paquet, version, licence, option : contrôlés à la source, ou marqués « non vérifié ».
- **Faille exploitable, fuite dans Ghost ou écriture sur une preuve dans Hunter :** me prévenir aussitôt, sans attendre le
  rapport. Le dépôt est public : n'en écrire le détail que dans `out/audit-<date>/`.

## 5. Ce qu'il faut inventorier

Chaque surface s'énumère **par une commande**, pour que son total soit vérifiable.

| # | Surface | D'où vient la liste | Relevé au 23 décembre |
|---|---|---|---|
| 1 | Paquets demandés | `*.list.chroot` du socle, des bureaux, des noyaux, des éditions | à compter |
| 2 | Paquets présents, dépendances comprises | `out/*.paquets.tsv` | Burrow 741, Kit 1 152, Ghost 1 230, Frenzy 1 566, Den 1 577, Hunter 2 785, Master 2 935 |
| 3 | Catalogue et accueils | `packages/catalogue.yaml`, `packages/outils/`, `editions/*/accueil.yaml` | 784 applications, 21 packs |
| 4 | Fichiers ajoutés ou remplacés par GulOS | `includes.chroot`, crochets, et `dpkg --verify` dans l'image | à compter |
| 5 | Ce qui tourne ou a des droits | services, minuteries, ports, démarrages automatiques, SUID, capacités, polkit, udev, sysctl, comptes | à compter |
| 6 | Origines | dépôts, épinglages, clés, dépôts Flatpak, téléchargements chez l'éditeur et leurs sommes | à compter |
| 7 | Réglages par défaut | navigateurs, applications associées, énergie, clavier, langue, pare-feu, dconf, `/etc/skel`, `/etc/xdg` | à compter |
| 8 | Outils de GulOS | `gulo` et chaque sous-commande, `gulo setup`, `gulo-*`, `/usr/lib/gulos/` : textes, erreurs, aide, français et anglais | à compter |
| 9 | Démarrage et installation | GRUB, Plymouth, session live, Calamares, affichage minimal, chiffrement, premier lancement | à compter |
| 10 | Habillage embarqué | thèmes, icônes, polices, fonds d'écran : poids, contraste, cohérence avec [DA.md](../../branding/DA.md) | à compter |
| 11 | Matériel | noyau, modules, micrologiciels, Mesa, imprimantes, scanners, capteurs | à compter |
| 12 | Contenus propres | Hunter : arsenal, espaces, outils recompilés. Ghost : images Whonix, trousse. Burrow : conteneurs. Master : profils, couches, `exclure-hunter` | à compter |
| 13 | Promesses publiques | README, `docs/<édition>.md`, licences, inventaires SPDX | à compter |

**Paquets :** chaque paquet *demandé* est jugé un par un. Les dépendances le sont par script (qui les amène, poids, service,
doublon, orphelin) ; seules celles qui sortent de l'ordinaire reçoivent un jugement propre. Monter **toutes** les couches
`*.squashfs` de chaque ISO : l'arsenal de Hunter et les images de Ghost n'y sont pas dans la couche principale.

## 6. Les questions à poser

**À chaque élément présent :**

1. Quelle tâche réelle du public sert-il ? Que perd-on sans lui ? Un autre élément le fait-il déjà ?
2. Est-il au bon niveau et dans la bonne couche, celle du plus haut étage où il sert partout ?
3. Est-il entretenu, à jour des correctifs de sécurité, d'une origine sûre, d'une licence compatible ?
4. Que coûte-t-il : disque, ISO, RAM au repos, temps de démarrage, service, port, données envoyées ?
5. Marche-t-il dès l'ouverture, sans réseau si la promesse l'exige, au clavier, au lecteur d'écran, en français et en anglais,
   en clair et en sombre ?

**À chaque édition, pour trouver ce qui manque :** écrire 15 tâches réelles de son public, les faire en VM, puis comparer à la
version **actuelle** des références, lue dans leurs sources officielles et datée.

| Édition | Références | Ce qui compte d'abord |
|---|---|---|
| **Kit** | Mint Xfce, MX, antiX | Vieux PC : RAM, disque, débutant seul devant l'écran |
| **Den** | Mint, Fedora KDE | Venir de Windows ; documents, impression, sauvegarde et restauration |
| **Frenzy** | Bazzite, SteamOS, CachyOS | Du premier démarrage au premier jeu ; pilotes, manettes, régularité des images |
| **Hunter** | Tsurugi, Kali, Parrot, Trace Labs | Preuve intacte ; un outil par tâche, essayé sur un échantillon connu, sans réseau |
| **Ghost** | Tails, Whonix | Aucune fuite, aucune trace, avertissements exacts |
| **Burrow** | TrueNAS, YunoHost | Restaurer ses données ; rien d'exposé ; tout faire depuis la page web |
| **Master** | Les éditions séparées | Aucune édition n'en affaiblit une autre ; rien ne manque |

**Entre les éditions :** même fonction faite par deux outils sans raison, réglage écrit plusieurs fois, texte ou nom qui diffère,
correctif présent dans une seule, élément répété qui devrait remonter dans le socle.

## 7. Preuve

- Chaque constat porte sa preuve : commande et sortie utile, `fichier:ligne`, capture d'écran, ou adresse et date de lecture. Son
  niveau : **mesuré en VM**, **lu dans l'ISO**, **lu dans les sources**, **source externe** ou **hypothèse**. Une hypothèse ne
  dépasse jamais P3 et ne justifie aucun retrait.
- **Retirer** exige : la simulation (`apt-get -s purge`), ce qui part avec, la fonction perdue, ce qui la remplace, l'espace gagné.
- **Ajouter** exige : la tâche non couverte, le nom contrôlé dans Debian 13, les rétroportages ou Flathub, le poids avec ses
  dépendances, la licence, l'entretien, les données envoyées, et l'essai de la tâche. Sans essai : « non essayé ».
- **Contredire avant de retenir.** Pour chaque constat, chercher la meilleure raison de ne rien changer : commentaire dans la
  liste, ADR, tableau de niveaux, `git log -S`. L'écrire. Si elle tient, le verdict est « Garder ».
- Une même cause dans plusieurs éditions fait **un** constat, placé là où la correction se ferait.

**Retenu :** « `docs/reseau.md` n'existe pas, alors que [00-socle.md](00-socle.md) en fait la liste de toute connexion sortante et le
critère de l'essai de 24 h. Verdict : Ajouter. P1. Objection cherchée : aucun autre document ne tient ce rôle. »

**Écarté :** « `sane-airscan` est écrit dans la couche commune et dans Den : en retirer un. » Objection : `den.list.chroot` dit reprendre
exprès les paquets de la fiche du catalogue, et APT n'installe qu'une fois. Verdict : Garder.

## 8. Priorité et effort

| | Priorité |
|---|---|
| **P0** | Données perdues, fuite, preuve altérée, faille exploitable, système qui ne démarre pas, redistribution interdite |
| **P1** | Promesse écrite non tenue, ou tâche courante du public impossible |
| **P2** | Gêne nette, poids inutile, incohérence entre éditions, information fausse |
| **P3** | Finition |

Effort : **S**, un fichier et un essai court ; **M**, plusieurs fichiers ou une VM complète ; **L**, une décision ou un chantier.

## 9. Méthode

1. **Préparer.** Noter le commit, l'état de `git status` et la somme des ISO (à comparer à leur `.sha256`). Contrôler la place, la RAM
   et `/dev/kvm`.
2. **Inventorier par script** les surfaces du § 5 dans `inventaire.tsv`, une ligne par élément, verdict vide. Afficher les totaux.
3. **Passer la machine** sur tout l'inventaire avant de juger à la main :
   - `tests/controles.sh`, `gulo setup --verifier`, `tools/releve-catalogue.sh` **sans** `--ecrire`, `tools/check-image.sh` ;
   - tableau croisé paquet × édition ; les 50 plus lourds de chaque ISO ; orphelins ; paquets en retard sur `trixie-security` ;
   - `.desktop` sans programme ou sans traduction, liens cassés, fichiers de GulOS que rien n'appelle ;
   - chaque nom de paquet, option, chemin et taille cité dans la documentation, comparé à la réalité.
4. **Juger par lots,** dans cet ordre : socle et bureaux, Ghost, Hunter, Burrow, Den, Frenzy, Kit, Master et sa clé, puis
   catalogue. Pour le catalogue : les conseillés, les recommandés et les applications d'éditeur un par un ; le reste par besoin, en
   vérifiant que chaque choix se distingue des autres de sa ligne.
5. **Éprouver en VM,** par édition : démarrage live, installation neuve, 15 tâches sans réseau puis avec, RAM deux minutes après
   l'ouverture de session (trois mesures), services en échec, ports en écoute, 10 minutes de capture réseau au repos. Reprendre les
   résultats de REPRISE.md quand l'ISO est la même, en le disant ; rejouer ce qu'aucun essai ne couvre.
6. **Contredire et fusionner** les constats (§ 7), puis chiffrer l'effet total du plan sur chaque ISO.
7. **Rédiger** (§ 10).

Écrire les résultats sur le disque à la fin de chaque lot : la session peut être résumée ou reprise sans rien perdre.

**Sous-agents :** facultatifs, quatre au plus, en lecture seule, un lot chacun, 40 lignes de retour au plus et le détail dans
`out/audit-<date>/lots/`. Le retour d'un agent n'est pas une preuve : rejouer soi-même chaque P0 et P1.

## 10. Livrables

Dans `out/audit-<date>/` :

- **`inventaire.tsv` :** `surface, édition, élément, version, verdict, constat (numéro) ou raison`.
- **`constats.tsv` :** `numéro, verdict, priorité, effort, éditions, couche, touche (ISO, main, les deux), constat, preuve, niveau de
  preuve, objection, changement proposé, gain (Mo, RAM, fonction), risque, essai qui le validerait`.
- **`rapport.md` :** pour moi, lisible sans ouvrir les deux autres, 400 lignes au plus :
  1. **Verdict** en dix lignes, dont la note de chaque édition : prête, à corriger, ou à ne pas recommander, et pourquoi.
  2. **Couverture :** `surface | éléments | jugés | non jugés et raison`.
  3. **P0 et P1,** un paragraphe chacun : ce que l'utilisateur subit, la preuve, la correction.
  4. **Par édition :** les 15 tâches (`tâche | résultat | constat`), les mesures face aux budgets, ce que la référence fait mieux
     sans l'atténuer, puis les changements P2 et P3 en tableau.
  5. **Transversal :** socle, bureaux, catalogue, outils `gulo`, textes, documentation périmée.
  6. **Décisions à rouvrir,** avec le fait nouveau.
  7. **Plan :** lots ordonnés par gain et par risque ; pour chacun, constats, fichiers touchés, essai bloquant, éditions à
     reconstruire. Bilan par ISO : paquets et Mo, avant et après, face au plafond.
  8. **Non vérifié,** dont ce qui demande un vrai PC, un compte ou un débutant.
  9. **Cinq décisions au plus** à me demander, chacune avec ta recommandation.

## 11. Pistes relevées le 23 décembre, à confirmer ou à réfuter

Lues dans les sources, non essayées. Elles ne limitent pas la recherche.

- Catalogue : 681 fiches sur 784 disent « non vérifié » pour les données envoyées.
- `gulo profile` n'est pas écrit, alors que PROMPT.md et `40-kit.md` promettent de changer d'édition sans réinstaller.
- Frenzy sort sans pilote NVIDIA ; le socle embarque pourtant `firmware-nvidia-graphics` partout, Burrow compris.
- Documentation périmée : l'ADR 0009 donne `DESKTOP=multi` à Master, son `edition.conf` dit `kde` ; celui de Ghost dit qu'il ne se
  publie pas sans mainteneur nommé, REPRISE.md qu'il l'a été par décision ; `docs/prompts/README.md` note « à faire » des lots terminés.
- Versions relevées le 18 décembre ([versions.md](../versions.md)) : à refaire avant de juger la fraîcheur.

## 12. Critères de réussite

1. Aucun élément de l'inventaire sans verdict ni raison ; les totaux se recalculent par les commandes données.
2. Chaque P0, P1 et P2 a une preuve rejouable et une objection écrite ; aucun retrait sans simulation.
3. Les sept éditions ont leurs 15 tâches et leurs mesures ; chaque limite connue de REPRISE.md a son état.
4. Une personne qui n'a pas vu l'audit peut appliquer le premier lot du plan sans poser de question.
5. À la fin, `git status` et la somme des ISO sont identiques au départ, et aucune VM de l'audit ne tourne.

## 13. Première action

Fais les étapes 1 et 2 du § 9, montre le tableau des totaux, puis continue sans attendre. Ne t'arrête que pour un P0, un accès
manquant ou une VM qui gênerait un autre travail en cours. Une fois le rapport rendu, arrête-toi : rien ne s'applique sans mon accord.
