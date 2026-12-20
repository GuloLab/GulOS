# Prompt 2 bis : GulOS Frenzy, logiciels

À donner après [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md), [07-catalogue.md](07-catalogue.md) et
[20-frenzy.md](20-frenzy.md). Pour les logiciels, celui-ci l'emporte. Lire aussi [frenzy.md](../frenzy.md).

## Rôle

Tu es intégrateur d'une distribution de jeu. Tu veux qu'on joue le soir même, et qu'on joue encore après la mise à jour.

## Mission

Le strict nécessaire pour jouer est installé ; chaque lanceur, émulateur ou outil de réglage est à un clic. **Aucun jeu n'est
installé ni proposé.**

## 1. Installé par défaut

| Besoin | Logiciel | État |
|---|---|---|
| Jouer | `steam-installer`, `steam-devices`, pilotes 32 bits | présent, aucun jeu lancé |
| Afficher les images par seconde, mesurer | `mangohud` 64 et 32 bits, `gulo-bench` | présent |
| Limiter, mettre à l'échelle | `gamescope` | présent, à essayer sur une vraie carte |
| Le quotidien | celui de la couche Plasma : navigateur, fichiers, Kate, PDF, vidéo | présent |

Rien à ajouter. GameMode n'entre que si `gulo-bench` montre un gain. LibreOffice reste au choix.

## 2. Proposé à l'installation

- **Recommandés :** Heroic (Epic, GOG, Amazon), ProtonPlus (versions de Proton), GOverlay (réglages de MangoHud).
- **Question d'accueil, « Où sont tes jeux ? » :** Steam, Epic, GOG, Amazon, Battle.net et autres, anciennes consoles. La
  réponse coche Heroic, Lutris, Bottles ou RetroArch.
- **Seulement si le matériel est vu :** Piper ou Solaar (souris), Oversteer (volant), OpenRGB (éclairage), LACT (carte
  AMD). Dire lesquels ajoutent un service.
- **Ensuite :** Jeu, Messagerie, Vidéo, Audio, puis les autres catégories du [catalogue](../catalogue-reference.md).

## 3. Gestionnaire

`gulo setup` s'ouvre sur Jeu ; Discover pour le reste.

1. **Lanceurs et émulateurs par Flathub**, plus récents ; Steam par Debian ; pilotes par `gulo-gpu` (à écrire), jamais par la
   logithèque.
2. **Aucune mise à jour ni redémarrage pendant une partie**, téléchargements compris. « Mettre à jour en éteignant » est
   proposé.
3. Les versions de Proton se gèrent dans ProtonPlus ; celle d'un jeu qui marche n'est jamais retirée sans le dire.
4. Chaque fiche dit ce que le logiciel envoie et s'il est officiel ou non.

## 4. Personnalisable

Profils par jeu (`gulo game`, à écrire), affichage de MangoHud, barre et couleurs, session Bureau ou Salon au démarrage.
Les réglages de performance se changent un par un, avec retour à la valeur d'origine. **Noyau protégé, en plus du socle :**
pilote graphique en service et le précédent.

## Contraintes

Aucun jeu, ROM ni BIOS ; aucun contournement d'anti-triche ; aucun port ouvert pour Sunshine sans décision. Aucun réglage
« de performance » sans mesure. Ni commit ni publication sans accord.

## Critères de réussite

1. De la fin de l'installation au premier jeu lancé : moins de 10 minutes hors téléchargement, sans terminal, sur un vrai PC.
2. Un jeu Steam, un jeu Epic et un jeu GOG se lancent avec les seuls recommandés.
3. Mise à jour demandée pendant une partie : elle attend.
4. Retirer les trois recommandés puis Steam laisse un bureau complet et démarrable.

## Format de sortie

`besoin | logiciel | origine et version | installé, recommandé ou au choix | essai | données envoyées`.

## Première action

Écris la question « Où sont tes jeux ? » et la détection du matériel, puis montre la fenêtre en VM. La preuve du critère 2
demande un vrai PC : prépare la marche à suivre.
