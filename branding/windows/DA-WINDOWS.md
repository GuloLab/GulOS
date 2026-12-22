# Charte de Direction Artistique — GulOS FOR WINDOWS

Déclinaison **Windows Playbook** (esprit AtlasOS : propre, rapide, allégé, maîtrisé) issue de la famille visuelle **GulOS** (*Gulo gulo*, le carcajou).

- **Emblème retenu** : Proposition 5 — *Prisme d'Aube* (trois-quarts avant compact en mouvement, éclats géométriques Dawn/Dusk sur le flanc et l'épaule, griffes cohérentes sur les 4 pattes).
- **Sous-titre officiel** : `FOR WINDOWS` (distinct d'un ambigu `BY WINDOWS`).

---

## 1. Palette officielle — Orange Dawn / Dusk

| Rôle | Couleur | Hex |
|---|---|---|
| Fond nuit crépusculaire (calme, tiers gauche bureau) | Indigo-crépuscule nuit | `#120E1D` |
| Pelage sombre (ombres) | Indigo crépuscule | `#1F1830` |
| Pelage principal | Prune-ardoise | `#35274D` |
| Pelage arêtes douces | Ardoise chaude | `#56416E` |
| Accent principal (yeux, griffes, filet, aurore) | Orange horizon | `#FF7A2F` |
| Accent intermédiaire | Corail-abricot | `#FF9F55` |
| Masque facial & reflets supérieurs | Pêche-ivoire aube | `#FFE2C4` |
| Texte `Gul` | Blanc froid | `#F8FAFC` |
| Texte `OS` (`0,58 * rim + 0,42 * acc`) | Pêche lumineux | `#FFB685` |
| Texte `FOR WINDOWS` (`0,45 * rim + 0,55 * acc`) | Abricot chaud | `#FFA972` |
| Contour externe 2D (logo & icône) | Noir nocturne | `#0A0B0F` |

---

## 2. Typographie & Grille (identiques à GulOS Linux)

- **Police** : `DejaVu Sans Bold` (open source).
- **Résolution wallpaper / lockscreen** : `1920×1080` (`16:9`).
- **Axe vertical central (bloc droit)** : `cx = 1320`.
- **Ligne de sol du carcajou 3D CGI** : `y_ground = 472` (`~49 820 px` visibles, lookdev mat anodisé biseauté, zéro contour noir 2D).
- **Filet lumineux bicolore** (`#FF7A2F → #FFE2C4`, `largeur = 460 px`) : `y = 492`.
- **`GulOS`** (`104 pt`) : `y = 520`.
- **`FOR WINDOWS`** (`30 pt`, tracking `11 px`) : `y = 642`.

---

## 3. Contenu du pack (`GulOS-FOR-WINDOWS-DA/`)

- `DA-WINDOWS.md` — présente fiche de référence.
- `logo.png` — Logo 2D transparent `1024×1024` (normalisé `236 951 px` visibles, `22,60 %`).
- `logo-512.png` — Logo 2D transparent `512×512`.
- `logo.svg` — Wrapper SVG (`512×512`, PNG embarqué en base64).
- `icon.png` — Icône de tête 3/4 transparente `512×512` (finition du cou en pointe sans collier, lisible dès `24×24`).
- `icon.ico` — Icône Windows multi-tailles (`16, 24, 32, 48, 64, 128, 256 px`).
- `wallpaper.png` — Wallpaper 3D CGI final `1920×1080` avec `GulOS` / `FOR WINDOWS`.
- `wallpaper.svg` — Wrapper SVG (`1920×1080`, PNG embarqué en base64).
- `lockscreen.png` — Écran de verrouillage vierge `1920×1080` (sans carcajou ni texte).
- `preview-windows-suite.png` — Planche de synthèse (logo, icône + barre des tâches `48/32/24 px`, alignement et wallpaper).
- `raw/bg-windows.jpg` — Fond nu Dawn/Dusk `1920×1080`.
- `raw/wp-integrated-windows.jpg` — Wallpaper 3D CGI sans texte `1920×1080`.
- `raw/gulos-windows-logo-raw.jpg` — Source logo 2D sur chromakey vert `#00FF00`.
- `raw/gulos-windows-icon-raw.jpg` — Source icône 2D sur chromakey vert `#00FF00`.
- `proposals/gulos-windows-dawn-proposals.png` — Planche originale des 5 propositions Dawn/Dusk (Prop 5 retenue).
