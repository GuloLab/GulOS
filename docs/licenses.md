# Licences

## Le travail de GulOS

Copyright (C) 2026 GuloLab.

| Partie | Licence | Texte |
|---|---|---|
| Code, scripts, réglages, listes de paquets et catalogue | GPL-3.0-or-later | [LICENSE](../LICENSE) |
| Documentation (`docs/`, `README.md`, `PROMPT.md`, `branding/DA.md`, `branding/prompts/`) et images de `branding/` | CC BY-SA 4.0 | [CC-BY-SA-4.0.txt](../LICENSES/CC-BY-SA-4.0.txt) |
| `bloqueur.bpf.c`, le bloqueur d'écriture de Hunter, chargé dans le noyau | GPL-2.0-only, comme l'indique son en-tête | [GPL-2.0.txt](../LICENSES/GPL-2.0.txt) |
| Nom « GulOS » et logo du carcajou, y compris dans les images qui le contiennent | Réservés | [marque.md](marque.md) |

Le code est distribué sans aucune garantie. Une ISO rassemble des milliers de logiciels qui gardent chacun leur licence,
lisible dans `/usr/share/doc/<paquet>/copyright` : les licences ci-dessus ne couvrent que le travail de GulOS.

Les carcajous et les fonds d'écran ont été créés avec Gemini, l'IA de Google, d'après les consignes de
`branding/prompts/`, puis détourés, redimensionnés et assemblés par `branding/scripts/generate_branding.py`. Google n'en
revendique pas la propriété ([conditions](https://policies.google.com/terms), lues le 22 décembre 2026). Une image
entièrement produite par une IA peut ne pas être protégée par le droit d'auteur : la licence CC BY-SA vaut pour ce qui
peut l'être.

## Fichiers repris d'autres projets

| Fichiers | Origine | Licence |
|---|---|---|
| `base/config/bootloaders/grub-pc/` | live-build, modifiés | GPL-3.0-or-later |
| `branding/fonts/*.ttf`, `branding/grub/theme/*.pf2` | DejaVu | Bitstream Vera et Arev, [texte](../branding/fonts/LICENSE) |
| `kali.gpg`, `parrot.gpg`, `ubuntu.key`, `brave/cle.gpg` | Clés publiques de Kali, Parrot, Ubuntu et Brave | Non trouvée ; elles servent à vérifier leurs paquets |

Les thèmes GTK et de fenêtres des ISO sont fabriqués pendant la construction à partir d'Arc (GPL-3.0-or-later pour une
partie, GPL-2.0-or-later pour l'autre).

## Composants non libres

À compléter à chaque ajout. Relevé le 22 décembre 2026 sur les sept ISO, d'après les sections de Debian 13.

| Composant | Édition | Dans l'ISO ? | Redistribuable dans l'ISO ? | Traitement |
|---|---|---|---|---|
| 16 paquets de `non-free-firmware`, et deux de plus dans Burrow (cartes réseau de serveur) : `firmware-*`, `amd64-microcode`, `intel-microcode` | Toutes | Oui | Oui, sous conditions, voir [Micrologiciels](#micrologiciels) | Dépôt Debian, fichiers non modifiés |
| Steam | Frenzy, Master | Non, seulement `steam-installer` (contrib) | À vérifier | Le client est téléchargé chez Valve au premier lancement |
| Images de Whonix : passerelle en texte et poste LXQt, non modifiées (AGPL-3+ avec clauses de garantie et de marque) | Ghost, clé Master | Oui, `live/whonix.squashfs` | Copies non modifiées : oui d'après leur licence, avec accès aux sources et sans droit sur le nom | Licence, avis de Whonix et mention « non affilié » joints aux images ; voir ADR 0011 |
| Trousse de Ghost : image du poste modifiée par GulOS | Ghost, clé Master | Oui, `live/whonix.squashfs` | Oui d'après la licence et la [politique de marque](https://www.whonix.org/wiki/Trademark_Policy) lues le 23 décembre 2026 : version signalée comme modifiée, sans le nom ni le logo de Whonix pour le produit, avec la mention de non-affiliation. Whonix n'a pas été consulté | Signalée comme modifiée, adresses des sources et façon de la refaire dans `LISEZMOI-gabarit.txt` |
| Pilote NVIDIA | Frenzy, Den | Non | À vérifier | Voir ADR 0003 |
| Brave Origin (code MPL-2.0, binaire et marque soumis aux conditions de Brave) | Toutes sauf Ghost | Non | Non établi | Installé depuis le dépôt officiel, voir ADR 0008 |

## Micrologiciels

Licences lues le 22 décembre 2026 dans les fichiers `copyright` de 14 paquets, identiques dans les sept ISO, et le 29 décembre pour
`firmware-cirrus`, `firmware-libertas`, `firmware-bnx2` et `firmware-bnx2x`, absents des ISO d'avant le 30 décembre. Toutes
autorisent la redistribution et aucune n'interdit l'usage commercial. Ce relevé n'est pas un avis juridique.

| Paquets | Conditions particulières |
|---|---|
| `intel-microcode`, `firmware-iwlwifi`, `firmware-intel-graphics`, `firmware-realtek` | Aucune |
| `firmware-sof-signed` | Aucune, licences libres de type BSD |
| `firmware-mediatek` | Réservé au matériel MediaTek pour une partie des fichiers |
| `amd64-microcode`, `firmware-amd-graphics` | Lois américaines d'exportation |
| `firmware-nvidia-graphics` | Seulement pour un système distribué sous une licence approuvée par l'OSI ; matériel NVIDIA ; lois d'exportation |
| `firmware-brcm80211` | Matériel Broadcom ou Cypress ; lois d'exportation, avec interdiction d'envoi vers Cuba, l'Iran, la Corée du Nord, le Soudan et la Syrie pour les fichiers de Broadcom ; 70 fichiers de réglages sous GPL-2.0, livrés en texte |
| `firmware-atheros` | Matériel Qualcomm pour une partie des fichiers. Pour 27 fichiers, Qualcomm peut retirer l'autorisation sans motif, demande à être indemnisé en cas de non-respect, interdit d'utiliser son nom et renvoie aux lois d'exportation |
| `firmware-misc-nonfree` | 50 licences, dont plusieurs réservées au matériel du fabricant. Arm peut retirer la sienne (7 fichiers) avec 30 jours de préavis. Lois d'exportation pour une partie des fichiers |
| `firmware-cirrus` | Matériel Cirrus Logic seulement, fichiers non modifiés ; Cirrus peut demander l'arrêt de la distribution d'une version |
| `firmware-libertas` | Matériel Marvell ou NXP, sans désassemblage |
| `firmware-bnx2`, `firmware-bnx2x` (Burrow) | Avis de copyright de Broadcom ou QLogic à garder |
| `firmware-linux`, `firmware-linux-nonfree` | Aucune, ces paquets ne contiennent pas de micrologiciel |

À respecter dans chaque ISO :

- livrer les fichiers tels que Debian les fournit, sans les modifier ni les désassembler ;
- garder `/usr/share/doc/<paquet>/copyright`, car le texte de la licence doit accompagner les fichiers ;
- ne pas laisser croire qu'un fabricant soutient GulOS ;
- rappeler sur la page de téléchargement que certains micrologiciels sont soumis aux lois d'exportation.

Les notices de tiers jointes aux trois textes les plus longs de Qualcomm n'ont été parcourues que pour y chercher des
obligations GPL ; aucune n'a été trouvée. À relire si Debian met ces paquets à jour avant la publication.
