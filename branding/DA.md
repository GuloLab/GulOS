# Charte de Direction Artistique — GulOS

## 1. Manifeste visuel
**GulOS** (*Gulo gulo*, le carcajou : petit, tenace, plus fort que sa taille) porte une identité visuelle **racée, unifiée et riche en couleurs**, entièrement propre à son univers nordique.

- **Grammaire géométrique commune, 7 postures et attitudes distinctes** : les 7 éditions partagent exactement le même style vectoriel plat facetté mat (arêtes franches, contour sombre `#0A0B0F`, bande faciale claire du *Gulo gulo*, zéro effet 3D mou ni halo néon), mais chacune adopte une **pose et une silhouette dédiées** incarnant son rôle.
- **Fonds d'écran signature « Lames d'Obsidienne & Aurore Boréale »** : sculpture minérale mate anodisée en lames anguleuses et ruban lumineux d'aurore boréale soyeux (tiers gauche calme pour les icônes, point focal droit sous le Carcajou, 100 % original sans hexagones), déclinée sur les 7 éditions. Chaque wallpaper affiche simplement **GulOS** et le nom de l'édition (`Den`, `Frenzy`, `Hunter`, `Ghost`, `Kit`, `Master`, `Burrow`).
- **Petites icônes** (menu GRUB, barre des tâches, installateur, connexion) : première tête de trois quarts de chaque édition (`raw/icones/`), car l'animal entier est illisible à 28 px.
- **Expérience de démarrage GRUB2 (style Garuda)** : panneau sombre teinté semi-transparent 9-slice, grand emblème centré en tête, barre de sélection accentuée à liseré latéral `4 px`, icônes vectorielles `28×28` par classe (`--class`), barre de progression intégrée et bandeau raccourcis discret, compatible `800×600` à `4K`.

---

## 2. Design System & Palettes des 7 éditions

| Édition | Usage | Palette franche | Barre progression | Posture & Carcajou retenu |
|---|---|---|---|---|
| **Frenzy** | Jeu / Performance (KDE) | **Orange incandescent `#FF5A00`** · Pourpre nuit `#10060B` · Crème `#FFF4E8` | `#C94100` | *Bond prédateur* (Prop 5) : silhouette complète en saut d'attaque, gueule ouverte, crocs et pattes griffues orange/ambre |
| **Hunter** | Forensic / Pentest / OSINT (KDE) | **Cyan électrique `#00E5FF`** · Cobalt `#0E3B75` · Abyssal `#040C18` | `#008FA3` | *Empreinte & griffes* (Prop 2) : posture basse de traque, patte avant griffue cyan au premier plan, micro-point radar `#FF4520` |
| **Ghost** | Anonyme / Vie privée (GNOME) | **Violet améthyste `#8B5CF6`** · Indigo `#2E1065` · Nuit `#090514` | `#6333CC` | *Dissolution spectrale* (Prop 2) : silhouette furtive en mouvement dont l'arrière se fragmente en éclats triangulaires améthyste et magenta |
| **Kit** | Minimaliste / Léger (Xfce) | **Vert émeraude `#10B981`** · Forêt `#064E3B` · Sarcelle `#2DD4BF` | `#0B825B` | *Bond léger* (Prop 4) : silhouette complète vive et épurée vers la droite, grandes facettes nettes forêt/sarcelle |
| **Den** *(et Socle)* | Généraliste / Workstation (KDE) | **Or ambré `#F59E0B`** · Bleu royal `#1E3A5F` · Nuit `#070E1A` | `#B87206` | *Ancrage & patte* (Prop 2) : carcajou solide et calme, patte avant fermement posée, force tranquille bleu royal et or |
| **Master** | Intégrale / Multi-profils | **Or impérial `#FACC15`** · Indigo cosmique `#1E1B4B` · Argent `#F8FAFC` | `#B58E09` | *Alpha complet* (Prop 5) : buste frontal souverain, patte griffue posée sur une crête d'obsidienne liserée d'or impérial |
| **Burrow** | Serveur domestique / NAS (sans bureau) | **Cuivre terracotta `#D96B43`** · Ardoise `#1C242E` · Basalte `#0B0F14` | `#A84E2C` | *Veilleur nocturne* (Prop 5) : carcajou compact entier ancré sur ses deux pattes avant, regard et griffes cuivre |

---

## 3. Typographie open source
- **Interface & Titres bureau** : `Inter` (`fonts-inter` sous Debian 13).
- **Wordmark & Boot GRUB2** : `DejaVu Sans` (`Regular` & `Bold`, licence libre Bitstream Vera / DejaVu).
- **Monospace / Terminal** : `DejaVu Sans Mono`.

### Polices compilées GRUB2 (`.pf2` PFF2)
Stockées directement à la racine du thème `branding/grub/theme/` (requis par `00_header` / `update-grub`) :
- `dejavu_sans_regular_14.pf2`, `dejavu_sans_regular_16.pf2`, `dejavu_sans_bold_16.pf2`, `dejavu_sans_bold_24.pf2` (+ fallback `unicode.pf2`).

---

## 4. Fonds d'écran multi-résolutions
Chaque édition (plus `base`, alignée sur `den`) dispose dans `branding/editions/<édition>/wallpapers/` de **5 résolutions** pour le fond bureau (`wallpaper-<WxH>.jpg`) et la variante sans logo (`wallpaper-sans-logo-<WxH>.jpg`), générées en JPEG `quality=90, subsampling=0` avec typographie vectorielle native `GulOS` + nom d'édition :

| Format | Résolution | Ratio | Source / cadrage |
|---|---|---|---|
| FHD | `1920x1080` | 16:9 | `wp-integrated-<ed>.jpg` / `bg-<ed>.jpg` |
| 2K / QHD | `2560x1440` | 16:9 | Lanczos + `UnsharpMask`, typographie native 1440p |
| 4K / UHD | `3840x2160` | 16:9 | Lanczos + `UnsharpMask`, typographie native 2160p |
| Wide | `3440x1440` | 21:9 | Recadrage `x=1155..4595` du panorama `bg-ultrawide-<ed>.jpg` (Carcajou à 68,75 %) |
| Ultra-Wide | `5120x1440` | 32:9 | Panorama `branding/raw/bg-ultrawide-<ed>.jpg` (Carcajou à 68,75 %) |

Les fichiers historiques `wallpaper.png`, `wallpaper.svg` et `wallpaper-sans-logo.jpg` (`1920×1080`) sont conservés intacts pour compatibilité (notamment les contrôles SHA-256 de Burrow).

Sélection automatique au sein de l'image (aucun démon permanent, aucun réglage utilisateur écrasé) :
- **KDE Plasma 6** : KPackages multi-résolutions `/usr/share/wallpapers/GulOS` et `/usr/share/wallpapers/GulOS-SansLogo` (`contents/images/`), verrouillage via `kscreenlockerrc` et fond SDDM 4K.
- **GNOME 48** : descripteurs XML multi-tailles `/usr/share/gulos/wallpaper.xml` et `wallpaper-sans-logo.xml` + `/usr/share/gnome-background-properties/gulos.xml`, écran de connexion 4K.
- **Xfce** : script one-shot `/usr/lib/gulos/gulos-wallpaper-auto` lancé via `etc/xdg/autostart/gulos-wallpaper-auto.desktop` (détection `xrandr`, écriture `xfconf-query` uniquement si le fond est vide ou géré par GulOS/Xfce).

---

## 5. Prompts, Planches & Régénération
- Prompt maître : [MASTER_PROMPT.md](prompts/MASTER_PROMPT.md)
- Prompt fonds d'écran : [WALLPAPER_PROMPT.md](prompts/WALLPAPER_PROMPT.md)
- Fiches par édition :
  [Frenzy](prompts/frenzy.md) · [Hunter](prompts/hunter.md) · [Ghost](prompts/ghost.md) · [Kit](prompts/kit.md) · [Den](prompts/den.md) · [Master](prompts/master.md)
- Planches de propositions et essais d'intégration : gardés hors du dépôt.

```bash
python branding/scripts/generate_branding.py                    # complet (logos, GRUB, multi-résolutions)
python branding/scripts/generate_branding.py --wallpapers-only  # uniquement les fonds multi-résolutions
```
Les aperçus finaux sont générés dans `branding/previews/` (`carcajou-variants.png`, `wallpapers-grid.png`, `wallpapers-resolutions.png`, `grub-variants-grid.png`).
