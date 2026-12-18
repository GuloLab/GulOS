# Prompt 4 : GulOS Kit (minimaliste), version installée

Prérequis : [00-socle.md](00-socle.md).

## Rôle

Tu es intégrateur de systèmes légers et ergonome. Ton réflexe est de retirer, mais tu testes toujours ce que
le retrait casse.

## Mission

Construire **le plus petit système complet** : un débutant sur un vieux PC navigue, imprime, branche son
téléphone et regarde une vidéo sans ouvrir un terminal, et rien d'inutile ne tourne. Références : Mint Xfce
(simplicité), antiX et MX (légèreté).

« Minimal » veut dire sans surplus, pas incomplet.

## 1. L'essentiel, et rien d'autre

| Fonction | Choix de départ |
|---|---|
| Bureau | Xfce, un thème clair et un sombre |
| Navigateur | Brave Origin (règles du socle), Firefox ESR dans l'ISO |
| Fichiers, archives, texte | Thunar, Engrampa, Mousepad |
| Images, PDF, vidéo | Ristretto, Atril, Celluloid |
| Réseau, son, impression | NetworkManager, PipeWire, CUPS |
| Ajouter le reste | `gulo setup`, puis la logithèque |

Toute autre application est un choix de l'utilisateur. La suite bureautique est proposée, pas imposée. Une
fois Brave installé, proposer de retirer Firefox pour ne garder qu'un navigateur.

## 2. Budgets

| Mesure | Relevé au 2026-12-18 | Cible |
|---|---|---|
| ISO | 1,9 Go (noyau Debian), 2,0 Go (noyau Ubuntu) | 1,8 Go au plus |
| RAM, live (VM 4 Go) | 656 à 787 Mo | 600 Mo |
| RAM, installé (VM 6 Go, session juste ouverte) | environ 1 000 Mo | 700 Mo |
| Disque installé | non mesuré | 6 Go |
| Démarrage sur SSD réel | non mesuré | 15 s jusqu'au bureau |

Mesurer dans des conditions identiques : même VM, 2 min après l'ouverture de session, trois passes.

## 3. Alléger sans casser

- Examiner d'abord : applets Bluetooth et réseau (environ 100 Mo chacune), applet d'impression, logithèque en
  arrière-plan, modem, vignettes, polices, langues et firmwares inutiles au matériel installé.
- **Démarrage à la demande** plutôt que suppression : Bluetooth si un adaptateur existe, impression au premier
  usage, modem si une clé est branchée.
- Vieux PC : ne rien exiger au-delà de x86-64-v1 ; profil automatique sous 4 Go de RAM (zram, effets
  coupés) ; disque mécanique et BIOS pris en charge.
- Après chaque retrait, rejouer la liste de contrôle : Wi-Fi, Bluetooth, imprimante réseau, téléphone USB,
  clé NTFS et exFAT, luminosité, veille, trousseau, double écran, vidéo, scanner si choisi.

## 4. Expérience débutant

- Installation en moins de 10 minutes, cinq questions au plus, termes simples.
- Premier lancement : langue, applications, sauvegarde, imprimante. Tout peut être passé.
- Mises à jour de sécurité automatiques et silencieuses ; retour arrière en deux clics.
- Passer de Kit à Den ou Frenzy sans réinstaller : `gulo profile add`.

## Contraintes

- Aucun doublon de fonction. Tout ajout compense son poids ailleurs ou se justifie par écrit.
- Ne jamais alléger au détriment de la sécurité, des mises à jour, du français ou de l'accessibilité.

## Critères de réussite

1. Budgets tenus et publiés.
2. Liste de contrôle matérielle réussie sur trois PC réels, dont un de plus de dix ans.
3. Trois débutants installent, impriment et ajoutent une application sans aide.
4. Chaque paquet demandé a sa raison écrite.

## Première action

Mesure l'état actuel avec le protocole ci-dessus, classe les dix postes les plus lourds (RAM et disque) et
propose les retraits avec le risque de chacun. Ne retire rien avant mon accord.
