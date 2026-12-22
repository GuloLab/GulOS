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
| 14 paquets de `non-free-firmware` : `firmware-*`, `amd64-microcode`, `intel-microcode` | Toutes | Oui | À vérifier paquet par paquet | Dépôt Debian |
| Steam | Frenzy, Master | Non, seulement `steam-installer` (contrib) | À vérifier | Le client est téléchargé chez Valve au premier lancement |
| Pilote NVIDIA | Frenzy, Den | Non | À vérifier | Voir ADR 0003 |
| Brave Origin (code MPL-2.0, binaire et marque soumis aux conditions de Brave) | Toutes sauf Ghost | Non | Non établi | Installé depuis le dépôt officiel, voir ADR 0008 |
