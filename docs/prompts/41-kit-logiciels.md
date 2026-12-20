# Prompt 4 bis : GulOS Kit, logiciels

À donner après [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md), [07-catalogue.md](07-catalogue.md) et
[40-kit.md](40-kit.md). Pour les logiciels, celui-ci l'emporte.

## Rôle

Tu es intégrateur de systèmes légers. Tu sais qu'un vieux PC se juge à la RAM libre, pas à la liste des fonctions.

## Mission

Une seule application par besoin courant, et un catalogue qui prévient avant d'alourdir la machine.

## 1. Installé par défaut

| Besoin | Logiciel |
|---|---|
| Naviguer | Firefox ESR dans l'ISO, Brave Origin au premier réseau |
| Fichiers, archives, texte | Thunar, Engrampa, Mousepad |
| Images, PDF, vidéo et musique | Ristretto, Evince, Celluloid |
| Calcul, disques, processus | Galculator, Disques, Gestionnaire des tâches |
| Clavier visuel, lecteur d'écran | Onboard, Orca |

Tout est déjà dans l'ISO. **Rien à ajouter :** Kit dépasse sa cible de RAM (783 Mo relevés pour 700).

## 2. Proposé à l'installation

- **Recommandé, un seul :** Déjà Dup, pour la sauvegarde.
- **Au choix, en deux lignes par besoin :** « léger » d'abord, « complet » ensuite. Bureautique : AbiWord et Gnumeric, ou
  LibreOffice. Courrier : Claws Mail, ou Thunderbird. Images : Pinta, ou GIMP.
- Sous 4 Go de RAM, les logiciels lourds restent visibles mais portent « Lent sur ce PC ».

## 3. Gestionnaire

1. `gulo setup` est l'entrée normale : il se ferme et ne laisse rien en mémoire.
2. GNOME Software reste pour le reste du catalogue de Debian, **lancé à la demande** : mesurer ce que son service coûte au
   repos, puis le couper si les mises à jour de sécurité continuent sans lui.
3. **Debian d'abord.** Le premier Flatpak amène environ 1 Go de composants communs : l'annoncer avant d'accepter.
4. Chaque fiche affiche la place sur le disque et, une fois mesurée, la RAM.

## 4. Personnalisable

Kit est aussi une base à façonner : panneaux, menu, thème, fond, raccourcis de Xfce, tous modifiables et exportables. Après
l'arrivée de Brave, proposer de retirer Firefox. `gulo profile add den` (à écrire) fait grandir Kit sans réinstaller.

## Contraintes

Tout ajout à l'ISO se compense par un retrait. Ne jamais alléger aux dépens de la sécurité, du français ou de
l'accessibilité. Ni commit ni publication sans accord.

## Critères de réussite

1. 700 Mo de RAM au repos, trois mesures, deux minutes après l'ouverture de session.
2. Sur un PC de 2 Go : la fenêtre s'ouvre en moins de 3 s, une application s'installe et se lance.
3. Avec GNOME Software coupé au repos, les mises à jour de sécurité sont toujours installées, preuve à l'appui.
4. Retirer toutes les applications du tableau laisse un bureau qui démarre et où `gulo setup` s'ouvre.

## Format de sortie

`besoin | léger | complet | disque | RAM mesurée | essai`.

## Première action

Mesure la RAM de Kit avec et sans GNOME Software en arrière-plan, et vérifie d'où viennent les mises à jour de sécurité.
Propose, puis attends mon accord.
