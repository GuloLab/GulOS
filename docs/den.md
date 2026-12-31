# Den : tâches de référence, équivalences Windows et packs

**Statut :** accepté le 2026-12-19. Répond à la première action de [prompts/50-den.md](prompts/50-den.md).
Den est publié en préversion depuis le 23 décembre 2026. Les dix tâches n'ont encore été faites par personne venant de Windows.

## Dix tâches de référence

Cinq personnes venant de Windows les font sans aide ni terminal. Une tâche est réussie si le résultat est atteint
dans le temps indiqué.

| N° | Tâche | Réussie si | Temps |
|---|---|---|---|
| 1 | Se connecter au Wi-Fi et ouvrir un site | La page s'affiche | 2 min |
| 2 | Reprendre documents, photos et favoris d'un disque Windows | Les fichiers s'ouvrent, les favoris sont dans Brave | 10 min |
| 3 | Modifier un `.docx` et un `.xlsx` reçus, puis les renvoyer | Word et Excel les rouvrent sans perte visible | 5 min |
| 4 | Imprimer puis numériser une page | Page imprimée, PDF enregistré | 5 min |
| 5 | Installer une application, puis la retirer | Elle apparaît puis disparaît du menu | 3 min |
| 6 | Régler un compte de messagerie et répondre à un message | La réponse est reçue | 5 min |
| 7 | Transférer les photos d'un téléphone | Elles sont dans « Images » | 5 min |
| 8 | Participer à une visioconférence en partageant l'écran | Son, image et écran reçus en face | 5 min |
| 9 | Mettre en place la sauvegarde, effacer un fichier, le retrouver | Fichier identique | 10 min |
| 10 | Annuler une mise à jour qui pose problème | Le système revient à l'état d'avant | 5 min |

## Venir de Windows

Den n'a pas d'assistant de reprise : documents, photos, favoris et polices se reprennent à la main, en suivant cette page. Aucun
choix de disposition du bureau n'est proposé au premier lancement ; elle se change ensuite à la main.

**Avant d'installer, sous Windows.** Installer Den sur tout le disque **efface Windows et tous ses fichiers**.

1. Copier ses documents, photos, musiques et vidéos sur un disque externe, puis ouvrir quelques fichiers depuis ce disque pour vérifier.
   Avec OneDrive, un fichier marqué d'un nuage n'est pas sur le PC : choisir d'abord « Toujours conserver sur cet appareil ».
2. Exporter ses favoris dans un fichier HTML, sur le même disque. Dans Edge, Chrome ou Firefox, Ctrl+Maj+O ouvre les favoris ; l'export est dans
   le menu de cette page.
3. Copier au besoin ses polices, depuis `C:\Windows\Fonts`. Celles de Microsoft ne sont en général sous licence que pour Windows. Den a
   déjà Carlito et Caladea, de mêmes largeurs que Calibri et Cambria, ce qui aide les documents à garder leur mise en page.
4. Relever ses licences, ses comptes et ses mots de passe : aucun logiciel Windows ne se transfère (voir les équivalences plus bas).

**Dans Den.**

| Reprendre | Comment |
|---|---|
| Documents, photos | Brancher le disque, ouvrir Dolphin et cliquer sur son nom dans la colonne de gauche. Copier les dossiers dans Documents et Images |
| Favoris, dans Brave | Menu ▸ Paramètres ▸ Premiers pas ▸ « Importer les favoris et les paramètres » ▸ « Ajouter le fichier HTML aux favoris » ▸ « Choisir un fichier » |
| Favoris, dans Firefox | Ctrl+Maj+O ▸ « Importation et sauvegarde » ▸ importer des marque-pages au format HTML |
| Polices | Double-clic sur le fichier ▸ « Installer… » ▸ « Personnel » |

**Windows gardé à côté, ou ancien disque Windows branché.** Il apparaît aussi dans Dolphin ; les fichiers sont dans `Users`, puis le nom du
compte. Éteindre d'abord Windows complètement, en tenant Maj pendant le clic sur « Arrêter » : sinon, son démarrage rapide laisse le disque dans un
état que Linux peut refuser d'ouvrir. Un disque chiffré par BitLocker demande sa clé de récupération.

**Essayé** le 27 décembre 2026, sur un système Plasma installé (Master, même bureau que Den), avec un disque USB NTFS imitant un disque
Windows : disque ouvert dans Dolphin, documents copiés (au terminal), import des favoris dans Brave, installation d'une police. **Non essayé :** l'import dans Firefox, un vrai disque
Windows, BitLocker, le démarrage rapide et les libellés sous Windows.

## Équivalences

| Sous Windows | Dans Den | Source | À savoir |
|---|---|---|---|
| Microsoft 365, Word, Excel, PowerPoint | LibreOffice, ou OnlyOffice au choix | Debian, Flathub | Macros VBA et mises en page complexes à vérifier. Microsoft 365 reste utilisable dans le navigateur |
| Outlook | Thunderbird | Debian | Serveurs Exchange : dépend des réglages de l'entreprise |
| Edge, Chrome | Brave Origin, Firefox | Dépôt Brave, Debian | Les favoris s'importent ([marche à suivre](#venir-de-windows)) |
| Explorateur, OneDrive | Dolphin ; client Nextcloud | Présent ; Debian | OneDrive : dans le navigateur seulement |
| Photos, Paint | Gwenview, Krita | Présent ; Debian | |
| Photoshop, Illustrator, Lightroom, Premiere | Krita ou GIMP, Inkscape, darktable, Kdenlive | Debian | Autres logiciels, autres habitudes ; les projets Adobe ne s'y ouvrent pas fidèlement |
| Lecteur multimédia, VLC | Haruna, VLC | Présent ; Debian | |
| Adobe Reader | Okular | Présent | Formulaires XFA non garantis |
| Teams, Zoom | Navigateur, ou Zoom | Flathub | Logiciels propriétaires : ils envoient des données à leur éditeur |
| Discord, Spotify, Signal | Les mêmes | Flathub | Discord et Spotify sont propriétaires |
| Historique des fichiers | Sauvegarde (Kup), que la première fenêtre dit où régler | Debian (voir plus bas) | |
| Point de restauration | « Entretien de GulOS » ou `gulo rollback` | GulOS | Le système seulement, pas les documents |
| Gestionnaire des tâches | Moniteur système | Présent | |
| Bureau à distance | KRDC | Debian | |

**Ne marchera pas, à dire avant l'installation :** Adobe Creative Cloud, Microsoft 365 installé sur le poste,
une partie des logiciels professionnels (CAO, comptabilité, pilotage de machines), et les jeux dont l'anti-triche
refuse Linux. Pour ces usages : garder Windows à côté (double démarrage) ou dans une machine virtuelle.

## Packs

Rien n'est coché, sauf l'Essentiel. Une seule application par fonction ; les variantes sont proposées, pas ajoutées.

| Pack | Contenu | Variante |
|---|---|---|
| **Essentiel** (déjà dans l'ISO) | Navigateur, Dolphin, Okular, Gwenview, Haruna, Ark, Spectacle | |
| **Bureautique** | LibreOffice (Writer, Calc, Impress) en français et intégré à Plasma, Thunderbird, Skanpage, polices Carlito et Caladea (mêmes largeurs que Calibri et Cambria) | OnlyOffice |
| **Création** | Krita, Inkscape, darktable, Kdenlive, Audacity, colord-kde | GIMP, Blender, Ardour, digiKam |
| **Développement et IA locale** | Podman, Distrobox, VSCodium | Visual Studio Code, Alpaca (modèles locaux) |
| **Famille** | Timekpr-nExt (temps d'écran)  | |
| **Communication** | Signal, KDE Connect | Zoom, Discord |

## Décisions (2026-12-19)

1. **LibreOffice par défaut**, OnlyOffice proposé pour les documents Word complexes. LibreOffice vient de Debian,
   donc avec ses correctifs de sécurité, et `gulo rollback` le couvre.
2. **Packs à la demande**, pas dans l'ISO (sauf LibreOffice et Skanpage, installés d'office depuis le 2026-12-20 ;
   Thunderbird reste au choix) : catalogue commun `packages/catalogue.yaml` et `gulo setup`.
3. **Sauvegarde : Kup** (`kup-backup`) sur un disque externe, intégré aux réglages de Plasma, et **Vorta** (Borg) pour
   une copie chiffrée. Essayés le 2026-12-21 (section suivante).
4. **Mesa des rétroportages** (2026-12-22), comme Frenzy : `config/archives/gulo-mesa.pref`, pour les cartes graphiques
   récentes. Kit garde celui de Debian 13 (ADR 0006).

## Essais en VM (2026-12-21, ISO Den `GULOS_ESSAI=1`, installée sur disque virtuel)

Système installé depuis l'ISO, sans service en échec (`systemctl --failed` vide). Disque de sauvegarde : un disque USB
virtuel (Kup), un second disque virtio (Vorta). Fichiers de test dans `/home/test/Documents`.

| Promesse | Résultat |
|---|---|
| LibreOffice ouvre et enregistre un `.docx` | Ouvert en français, mise en forme conservée ; texte ajouté, enregistré en « format Word 2007 » : texte d'origine, gras et ajout présents dans le fichier |
| Idem `.xlsx` | A1 passé de 10 à 100 ; la formule `SUM(A1:A3)` vaut 132 dans le fichier enregistré |
| Skanpage se lance, scanner absent dit clairement | « Aucun périphérique trouvé » avec « Recharger la liste des périphériques ». Numérisation réelle : **non essayée**, il faut un scanner |
| Kup : sauvegarde sur disque externe, puis restauration | Plan « versionnée », disque « DISQUE-EXT » ; `fichier2.txt` effacé puis restauré par « Ouvrir et restaurer », empreinte identique |
| Vorta : sauvegarde Borg chiffrée, puis restauration | Dépôt `repokey-blake2` sur le second disque ; archive de 3 Mo ; `fichier3.txt` effacé puis extrait, empreinte identique ; aucun contenu lisible dans le dépôt |

**Constaté pendant ces essais :**

- Kup se règle dans Configuration du système ▸ Sauvegardes. Une sauvegarde « manuelle » se lance par le composant « État de
  sauvegarde » de Plasma, absent du tableau de bord par défaut (l'essai l'a lancée par D-Bus). Par défaut, le plan attend
  25 heures d'utilisation et demande une confirmation. *Corrigé depuis : chaque jour, sans question (`/etc/xdg/kuprc`).*
- Sur un disque ext4 formaté en root, la racine n'appartient qu'à root : Kup n'a pas pu y créer son dossier
  « Sauvegardes » et n'a rien dit. Passé après `chown` du dossier. exFAT et NTFS : essayés le 31 décembre (plus bas).
- Un disque externe n'apparaît dans Kup que s'il est branché avant l'ouverture de la fenêtre.
- Vorta affiche « For simple and secure backup hosting, try BorgBase » (lien commercial) et des titres en anglais
  (« Add New Repository »). *Lien retiré depuis (`vorta-sans-pub`).* Le dossier du dépôt doit exister avant d'être choisi.
- LibreOffice affiche à la première ouverture un assistant de bienvenue, puis « Astuce du jour » ; enregistrer en `.docx`
  ou `.xlsx` demande de confirmer le format. *Corrigé depuis (`gulos.xcd`).*

**Sauvegarde sur un disque du commerce (2026-12-31, Den 0.1.0 installé, disques USB virtuels exFAT et NTFS) :**

| Essai | Résultat |
|---|---|
| Kup, réglages d'office, disque exFAT | **Échec annoncé** : les fichiers étaient copiés, mais pas les données de réparation que Den demandait (`bup` y passe par des liens symboliques, refusés par exFAT). Réglage retiré de `/etc/xdg/kuprc` : « Sauvegarde réussie » |
| Déclenchement | Première sauvegarde dès « Appliquer ». Disque débranché, dernière sauvegarde vieille de deux jours, disque rebranché : Kup le monte et sauvegarde seul, sans question |
| Restauration par la fenêtre de Kup, depuis exFAT | Dossier effacé puis rendu à son emplacement ; 4 empreintes sur 4 identiques, noms accentués, « : » et « ? » dans un nom, lien et droit d'exécution gardés |
| `bup` sur NTFS | Sauvegarde, données de réparation et contrôle réussis |
| Borg, moteur de Vorta, chiffré, sur exFAT et NTFS | Deux archives, contrôle, tri, compactage et extraction réussis ; empreintes identiques, rien de lisible dans le dépôt. Sur exFAT, Borg prévient qu'il ne peut pas effacer sûrement son ancien fichier de réglages |

Les données de réparation se cochent dans l'onglet « Avancé » du plan, pour un disque ext4 ou NTFS.
