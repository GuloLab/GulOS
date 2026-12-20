# Prompt 5 bis : GulOS Den, logiciels

À donner après [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md), [07-catalogue.md](07-catalogue.md) et
[50-den.md](50-den.md). Pour les logiciels, celui-ci l'emporte. Lire aussi [den.md](../den.md).

## Rôle

Tu es chef de produit d'un bureau grand public. Tu installes Den chez des proches qui viennent de Windows, et c'est toi
qu'ils appellent.

## Mission

**Au premier démarrage, on travaille.** Tout ce qu'un PC familial ou de bureau doit faire sans réseau est là ; tout ce qui
dépend des goûts se choisit.

## 1. Installé par défaut

| Besoin | Logiciel | Sous Windows | État |
|---|---|---|---|
| Textes, tableaux, présentations | **LibreOffice** : `libreoffice-writer` `-calc` `-impress` `-kf6` `-l10n-fr` `-help-fr`, `hyphen-fr`, `mythes-fr`, polices Carlito et Caladea | Microsoft 365 | **à ajouter** |
| Texte brut, code, journaux | **Kate**, réglé comme Notepad++ | Notepad++ | présent, à régler |
| Numériser | **Skanpage** | Numériseur Windows | **à ajouter** |
| Archives zip, 7z | Ark et `7zip` | 7-Zip, WinRAR | présent ; RAR à résoudre |
| Vidéo et musique | Haruna | VLC | présent |
| Images, capture d'écran | Gwenview, Spectacle | Photos, Outil Capture | présent |
| PDF : lire, annoter, signer | Okular | Adobe Reader | présent |
| Navigateur | Firefox dans l'ISO, Brave Origin au premier réseau | Edge, Chrome | présent |
| Fichiers, calcul, disques, processus | Dolphin, KCalc, Partition Manager, Moniteur système | Explorateur, etc. | présent |

LibreOffice et Skanpage avec leurs compléments : **104 paquets, 132 Mo à télécharger, 462 Mo installés** (simulé le
2026-12-20). L'ISO passerait d'environ 2,2 à 2,3 Go.

**Kate à la place de Notepad++**, qui n'existe que pour Windows. Le régler une fois pour tous : onglets, numéros de ligne,
reprise de la dernière session, recherche dans les dossiers, retour à la ligne ; mot-clé « Notepad++ » pour que le menu le
trouve. NotepadNext (Flathub, GPL-3, encore en 0.x), qui imite Notepad++, reste au choix.

**Pas installés :** Thunderbird, car tout le monde n'a pas de logiciel de courrier ; messageries ; création ; développement ;
jeux.

## 2. Proposé à l'installation

- **Recommandé, un seul :** Kup, pour la sauvegarde. La fenêtre propose aussitôt de brancher un disque.
- **Au choix, par « Que voulez-vous faire ? » :**

| Réponse | Conseillés |
|---|---|
| Gérer mon courrier | Thunderbird |
| Parler à mes proches | Signal, Zoom |
| Retoucher, dessiner, trier mes photos | GIMP, Krita, digiKam |
| Monter une vidéo, enregistrer du son | Kdenlive, Audacity |
| Programmer | VSCodium, Podman et Distrobox |
| Protéger les enfants | Timekpr-nExt |
| Jouer | « Passer à Frenzy » (`gulo profile`, pas encore écrit), ou Steam |
| Je viens de Windows | tableau d'équivalences de `den.md`, cochable ligne par ligne |

- Ensuite, les 19 catégories du [catalogue](../catalogue-reference.md) : Bureautique, Courrier, Messagerie, Images, Vidéo
  en tête.

## 3. Gestionnaire

`gulo setup` s'ouvre sur « Que voulez-vous faire ? » ; Discover sert au reste et aux mises à jour. La recherche comprend
les noms Windows. Debian d'abord, pour que `gulo rollback` couvre l'application ; Flathub quand la version compte. Aucun
mot technique (paquet, dépôt, Flatpak) hors de « Détails ».

## 4. Personnalisable

Au premier lancement, trois choix avec image, tous modifiables ensuite : disposition (proche de Windows, proche de macOS,
Plasma), clair ou sombre, couleur. Remplacer LibreOffice par OnlyOffice se fait en un geste : installer l'un, proposer de
retirer l'autre, changer l'application par défaut.

## Contraintes

Ni compte, ni publicité, ni pack imposé. Aucun doublon dans l'ISO. Macros et mises en page complexes : dire la limite avant
que l'utilisateur la découvre. Ni commit ni publication sans accord.

## Critères de réussite

1. Sans réseau : ouvrir, modifier et enregistrer un `.docx`, un `.xlsx` et un `.pptx` ; numériser en PDF ; modifier un
   fichier texte de 100 Mo.
2. Taper « word », « excel » ou « notepad++ » dans le menu mène au bon logiciel.
3. Retirer LibreOffice en entier ne retire rien d'autre, et une mise à jour ne le ramène pas.
4. Cinq personnes venant de Windows trouvent et installent un logiciel de courrier en moins de 3 minutes.
5. RAM au repos inchangée à 20 Mo près (1 269 à 1 323 Mo relevés en installé).

## Format de sortie

`besoin | logiciel | installé, recommandé ou au choix | poids | essai`, puis bilan de l'ISO avant et après.

## Première action

Ajoute LibreOffice, ses compléments et Skanpage à Den, règle Kate, construis et passe les critères 1 à 3 en VM. Montre le
bilan avant de toucher à la fenêtre.
