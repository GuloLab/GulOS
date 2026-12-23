# Charte de Direction Artistique — GulOS OSINT

Déclinaison **Playbook OSINT** (filiation Hunter / OSINT, propre, froide, analytique) issue de la famille visuelle **GulOS** (*Gulo gulo*, le carcajou).

- **Emblème retenu** : Proposition 5 — *Optique Polaire* (pose campée 3/4 avant-gauche, pattes avant sur une petite crête sombre anguleuse, regard cyan-glacier, zéro point rouge ou orange).
- **Sous-titre officiel** : `OSINT`

---

## 1. Palette officielle — Cobalt-Pétrole & Cyan-Glacier

| Rôle | Couleur | Hex |
|---|---|---|
| Fond abyssal pétrole-nuit (calme, tiers gauche bureau) | Pétrole nuit | `#071118` |
| Pelage sombre (ombres) | Bleu pétrole profond | `#0D2536` |
| Pelage principal | Cobalt-acier froid | `#1B3F59` |
| Pelage arêtes douces | Ardoise-pétrole | `#37607A` |
| Accent principal (yeux, griffes, arête épaule, filet, aurore) | Cyan-glacier | `#18E8F5` |
| Accent secondaire | Turquoise-givre | `#6FF7FF` |
| Masque facial & reflets supérieurs | Blanc givre | `#E8FAFC` |
| Texte `Gul` | Blanc froid | `#F8FAFC` |
| Texte `OS` (`0,58 * rim + 0,42 * acc`) | Givre cyan lumineux | `#91F2F9` |
| Texte `OSINT` (`0,45 * rim + 0,55 * acc`) | Cyan glace | `#76F0F8` |
| Contour externe 2D (logo & icône) | Noir nocturne | `#0A0B0F` |

*Règle stricte : **zéro point rouge ou orange** sur le logo, l'icône et le wallpaper.*

---

## 2. Typographie & Grille (identiques à GulOS Linux & GulOS FOR WINDOWS)

- **Police** : `DejaVu Sans Bold` (open source).
- **Résolution wallpaper / lockscreen** : `1920×1080` (`16:9`).
- **Axe vertical central (bloc droit)** : `cx = 1320`.
- **Ancrage rocher 3D CGI** : émerge directement de la ligne lumineuse **`y = 492`** (base `x = [1109..1486]`, `71566 px`, même principe que GulOS Master, lookdev mat anodisé biseauté, zéro contour noir 2D).
- **Filet lumineux bicolore** (`#18E8F5 → #E8FAFC`, `largeur = 460 px`) : `y = 492`.
- **`GulOS`** (`104 pt`) : `y = 520`.
- **`OSINT`** (`30 pt`, tracking `11 px`) : `y = 642`.

---

## 3. Contenu du pack (`GulOS-OSINT-DA/`)

- `DA-OSINT.md` — présente fiche de référence.
- `logo.png` — Logo 2D transparent `1024×1024` (normalisé `237 277 px` visibles, `22,63 %`).
- `logo-512.png` — Logo 2D transparent `512×512`.
- `logo.svg` — Wrapper SVG (`512×512`, PNG embarqué en base64).
- `icon.png` — Icône de tête 3/4 transparente `512×512` (finition du cou en pointe, lisible dès `24×24`).
- `icon.ico` — Icône Windows multi-tailles (`16, 24, 32, 48, 64, 128, 256 px`).
- `wallpaper.png` — Wallpaper 3D CGI final `1920×1080` avec `GulOS` / `OSINT`.
- `wallpaper.svg` — Wrapper SVG (`1920×1080`, PNG embarqué en base64).
- `lockscreen.png` — Écran de verrouillage vierge `1920×1080` (sans carcajou ni texte).
- `preview-osint-suite.png` — Planche de synthèse (logo, icône + barre des tâches `48/32/24 px`, alignement et wallpaper).
- `raw/bg-osint.jpg` — Fond nu Cobalt-Pétrole & Cyan-Glacier `1920×1080`.
- `raw/wp-integrated-osint.jpg` — Wallpaper 3D CGI sans texte `1920×1080`.
- `raw/gulos-osint-logo-raw.jpg` — Source logo 2D sur chromakey vert `#00FF00`.
- `raw/gulos-osint-icon-raw.jpg` — Source icône 2D sur chromakey vert `#00FF00`.
- `proposals/gulos-osint-proposals.png` — Planche originale des 5 propositions OSINT (Prop 5 retenue).
