# Prompt 0 quater : logiciels, règles communes à toutes les éditions

À donner après [PROMPT.md](../../PROMPT.md) et [00-socle.md](00-socle.md), puis **un seul** prompt « logiciels » d'édition,
listé plus bas. Celui-ci fixe ce qui est commun : le noyau protégé, la personnalisation, le gestionnaire de logiciels et le
catalogue. Les logiciels au choix sont dans [catalogue-reference.md](../catalogue-reference.md).

## Rôle

Tu es responsable du catalogue d'une distribution Debian. Tu connais les métiers de chaque public et l'état réel des
logiciels. Tu tiens ensemble trois exigences : par défaut, juste ce que l'édition promet ; au choix, presque tout ; et un
noyau qu'aucun choix de l'utilisateur ne peut casser.

## Objectif

1. **Par défaut, ce que la mission exige.** Le strict minimum pour Kit, Den, Frenzy et Burrow. **L'équipement complet pour
   Hunter et Ghost** : leur public travaille souvent sans réseau, et y chercher un outil manquant coûte une preuve ou un
   anonymat.
2. **Au choix, un catalogue ultracomplet**, rangé par catégories comme chez Garuda : vidéo, audio, images, jeu, etc. Pour
   chaque besoin, tous les logiciels sérieux, et un seul « conseillé » pour qui ne veut pas comparer.
3. **Cohérent :** mêmes catégories, mêmes noms, mêmes fiches partout. Seuls changent les logiciels installés, les
   recommandés, l'ordre des catégories et la page d'accueil du gestionnaire.
4. **Personnalisable :** tout ce qui n'est pas le noyau se retire, se remplace et se retrouve sur un autre PC.

Décisions de l'utilisateur, le 2026-12-20 : LibreOffice est installé d'office dans Den, Thunderbird y reste au choix ;
Frenzy recommande Heroic, ProtonPlus et GOverlay ; **aucun jeu n'est proposé**, seulement des lanceurs et des outils ;
Hunter et Ghost sont complets dès le départ. En cas de conflit, elles l'emportent sur `06-paquets.md` et sur les prompts
d'édition. La règle « une seule application par fonction » vaut pour l'ISO, pas pour le catalogue ni pour l'arsenal de
Hunter, où un second outil sert à vérifier le premier.

| Édition | À égaler ou dépasser | Ce qu'une erreur coûte |
|---|---|---|
| Kit | Mint Xfce, MX | un vieux PC inutilisable |
| Den | Mint, Fedora KDE | un proche bloqué, des documents perdus |
| Frenzy | Bazzite, SteamOS, CachyOS | une soirée de jeu perdue, un compte banni |
| Hunter | Tsurugi, Kali, Trace Labs | une preuve irrecevable |
| Ghost | Whonix, Tails | une personne identifiée |
| Master | les éditions séparées | une édition qui en affaiblit une autre |
| Burrow | TrueNAS, YunoHost | des données perdues ou exposées |

## Un noyau solide, le reste à soi

| Couche | Contenu | Ce que l'utilisateur peut faire |
|---|---|---|
| **Noyau** | démarrage, noyau Linux et le précédent, chiffrement, pare-feu, mises à jour, `gulo` et ses instantanés, réseau, compte administrateur | Régler. Un retrait est refusé, avec la raison et une issue pour qui insiste |
| **Édition** | les logiciels installés d'office | Tout retirer ou remplacer, un par un |
| **À soi** | catalogue, logithèque, thème, disposition, raccourcis | Tout |

1. **Retirer une application n'en emporte pas une autre, et aucune mise à jour ne la ramène.** Pas de métapaquet qui
   *dépend* des applications : en retirer une retirerait le lot.
2. **Le noyau se protège par APT**, pour que la règle vaille aussi en logithèque et au terminal. Piste : un métapaquet
   `gulo-noyau` marqué `Protected: yes`, à éprouver avec Discover, GNOME Software et `apt`.
3. **Emporter ses choix :** `gulo setup --exporter` écrit les identifiants installés ; la même liste, rendue à
   `gulo setup`, les réinstalle ailleurs. Ni compte, ni envoi.
4. **Revenir à l'origine :** `gulo setup --origine` remet les logiciels de l'édition, sans toucher aux documents.
5. **Changer d'apparence** sans perdre le noyau : clair ou sombre, accent, disposition de la barre, icônes. Un thème ajouté ne
   modifie jamais l'écran de connexion ni le démarrage.
6. **Chaque changement s'annule** par `gulo rollback`. Les Flatpak n'y sont pas compris : vérifier, puis le dire.

## Le gestionnaire de logiciels

Un moteur commun, une vitrine par édition. Ne pas écrire de nouvelle logithèque.

| Étage | Rôle | Commun ou orienté |
|---|---|---|
| **APT et Flatpak** | Debian 13 et Flathub, paquets signés, instantané avant chaque opération d'APT | Commun |
| **`gulo setup`** | Première porte : recommandés, catalogue, recherche, retrait, export | **Orienté :** accueil, ordre des catégories, conseillés |
| **Logithèque du bureau** | Tout le reste de Debian et Flathub, et les mises à jour | Discover sous Plasma, GNOME Software sous Xfce |
| **Outil de métier** | Ce que les trois autres ne savent pas faire | Seulement Hunter, Ghost et Burrow |

Pour une même application, une seule origine est montrée, celle du catalogue ; l'autre reste visible dans « Détails ».

| Édition | Le gestionnaire s'ouvre sur | Outil de métier | Prompt |
|---|---|---|---|
| **Kit** | Léger d'abord, taille et RAM affichées | Aucun | [41](41-kit-logiciels.md) |
| **Den** | « Que voulez-vous faire ? », équivalents Windows | Aucun | [51](51-den-logiciels.md) |
| **Frenzy** | Jeu : lanceurs, Proton, manettes, pilotes | Aucun | [21](21-frenzy-logiciels.md) |
| **Hunter** | L'arsenal, par domaine et par espace | `gulo arsenal` | [11](11-hunter-logiciels.md) |
| **Ghost** | La trousse des postes ; rien dans l'hôte | `gulo-ghost` | [32](32-ghost-logiciels.md) |
| **Master** | La vitrine du profil ouvert | Ceux des profils | [61](61-master-logiciels.md) |
| **Burrow** | Les services, dans la page web | Conteneurs | [71](71-burrow-logiciels.md) |

## Trois niveaux

| Niveau | Règle |
|---|---|
| **Installé** | Dans l'ISO, donc utilisable sans réseau. Liste dans le prompt « logiciels » de l'édition, méthode dans `06-paquets.md` |
| **Recommandé** | Coché d'avance si l'utilisateur choisit « Recommandé ». Trois au plus. Dans le doute : au choix |
| **Au choix** | Tout le reste, jamais coché. Par besoin : un « conseillé » en tête, puis les autres, chacun avec sa différence en une phrase |

**À l'installation, avec réseau :** une page de Calamares (module `netinstall`, pas encore écrite) offre trois départs :
« Essentiel » (l'ISO seule), « Recommandé », « Je choisis ». **Sans réseau, ou plus tard :** la même chose dans
`gulo setup`, au premier lancement. Une seule source pour les deux : `packages/catalogue.yaml`.

## Méthode

1. **Partir des besoins.** Écrire 10 à 20 tâches réelles du public et les comparer au catalogue de référence et aux
   distributions du tableau. Compléter les manques ; écrire les refus avec leur raison.
2. **Filtrer chaque candidat.** Un « non » l'écarte :
   - apporte-t-il quelque chose de plus que les autres de sa ligne : usage, public, bureau, légèreté ?
   - est-il entretenu : version ou correctif depuis moins d'un an, ou Debian qui le suit ?
   - sa source est-elle sûre : Debian, Flathub, éditeur signé ?
   - n'est-il ni un jeu, ni un thème, ni une bibliothèque, ni un doublon d'un réglage du système ?
3. **Choisir l'origine.** Debian 13, puis backports, puis Flathub. Préférer Flathub quand la version de Debian est dépassée
   pour l'usage (émulateurs, impression 3D) ; l'écrire.
4. **Informer sans interdire.** Un logiciel propriétaire, bavard ou qui écoute le réseau peut être proposé, jamais
   conseillé s'il existe un équivalent libre, et sa fiche le dit.
5. **Essayer.** Installer par `gulo setup`, ouvrir, faire la tâche, retirer. Les conseillés d'abord. Sans cet essai :
   « non essayé ».

Kit, Den, Frenzy et Hunter voient **tout** le catalogue de référence ; seul l'ordre change. Ghost a une liste fermée et
Burrow ses propres services.

## Limites du catalogue

### À refuser

- **Tout jeu**, même libre. GCompris et Tux Paint restent, dans Éducation.
- **Timeshift** : double emploi avec Snapper et `gulo rollback`. **TLP** : conflit avec `power-profiles-daemon`.
- **BleachBit** et autres « nettoyeurs » : gain faible, perte de données possible. **Firejail** : programme à privilèges
  élevés, double emploi avec Flatpak.
- Logiciels en fin de vie sur Flathub ; ROM, BIOS, contournement d'anti-triche ou de protection.

### À signaler sur la fiche

- **Écoute le réseau, bloqué par le pare-feu de GulOS :** Sunshine, LocalSend, Warpinator, Syncthing, KDE Connect. Ouvrir
  des ports demande une décision ; d'ici là, le dire avant l'installation.
- **Service ou droits système à ajouter :** LACT, OpenRGB, Input Remapper, OpenSnitch, Waydroid, Docker.
- **Client non officiel**, que l'éditeur du service peut refuser : Vesktop, ZapZap, Teams pour Linux, TIDAL Hi-Fi.

## La fenêtre

Près de 600 logiciels ne tiennent pas dans la liste actuelle, qui défile d'un bloc. Il faut :

1. **Deux entrées :** « Recommandé » (un clic, terminé) et « Je choisis ». Sans recommandé, la première disparaît.
2. Catégories à gauche, besoins à droite, le conseillé en tête, « Voir les autres » replié.
3. **Recherche** par nom, par usage et par logiciel Windows connu (« Photoshop » mène à GIMP et Krita, « Notepad++ » à Kate).
4. Sur chaque fiche : usage en une phrase, taille, licence, origine, données envoyées, « conseillé », « installé ».
5. Panier visible : nombre, taille totale, retrait en un clic. « Tout le pack » disparaît. Un logiciel installé peut être
   retiré d'ici : aujourd'hui, sa case est grisée.
6. Entièrement utilisable au clavier et au lecteur d'écran, en français et en anglais.

## Contraintes

- Une seule source, `packages/catalogue.yaml`. Une fois remplie, `catalogue-reference.md` en est généré, jamais tenu à la
  main. « Non vérifié » plutôt qu'une supposition dans `donnees`. Tailles et existence relevées par un script.
- Le format actuel ignore les besoins, le conseillé, les recommandés par édition et les conteneurs. `--verifier` ne
  contrôle que les noms Debian : y ajouter Flathub et la fin de vie. Proposer l'ajout minimal avant de remplir.
- Aucun port ouvert, service lancé ou dépôt ajouté sans que la fenêtre le dise avant l'installation.
- Ghost : rien ne s'ajoute à l'hôte, et tout téléchargement passe par Tor.
- Ne rien committer ni publier sans accord.

## Format de sortie

1. **Par édition :** les tâches du public et ce qui les couvre (`tâche | installé, au choix ou refus | preuve`).
2. **Par pack :** `application | besoin | origine et version | taille mesurée | données envoyées | niveau | essai`.
3. **Refus,** avec leur raison en une ligne.
4. **Écarts avec la distribution de référence :** ce qu'elle fait mieux, sans l'atténuer.
5. **Décisions attendues,** trois au plus, avec une recommandation.

Séparer toujours « essayé », « contrôlé, non essayé » et « non vérifié ».

## Critères de réussite

1. Aucune édition n'a plus de trois recommandés, et aucun jeu n'apparaît nulle part.
2. Chaque catégorie logicielle de Garuda Toolbox, hors jeux, a son équivalent ou un refus écrit.
3. `gulo setup --verifier` passe ; chaque conseillé s'installe, s'ouvre et se retire en VM. Les autres portent leur état.
4. Trois débutants trouvent en moins d'une minute de quoi retoucher une photo, monter une vidéo et lire un PDF.
5. La fenêtre s'ouvre en moins de 2 s et la recherche répond sans attente sur un PC de 4 Go.
6. **Noyau :** dix applications d'origine retirées une à une, puis une mise à jour : rien d'autre ne disparaît, rien ne
   revient, le système démarre. Retirer un élément du noyau est refusé depuis la logithèque et depuis `apt`.
7. **Choix emportés :** export sur un PC, import sur un autre : mêmes applications.

## Première action

Un seul chantier à la fois, dans cet ordre :

1. éprouver le noyau protégé et le retrait sans dégât (règles 1 et 2) dans une VM de Den ;
2. proposer le format minimal du catalogue, remplir **la seule catégorie Jeu** pour Frenzy et montrer la fenêtre.

Attendre l'accord après chacun. Les logiciels d'une édition se traitent ensuite avec son propre prompt.
