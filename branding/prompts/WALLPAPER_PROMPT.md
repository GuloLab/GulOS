# Prompt Sublime — Fonds d'écran « Lames d'Obsidienne & Aurore Boréale » pour GulOS

## Rôle
Tu es un directeur artistique et designer 3D/CGI haut de gamme spécialisé dans les fonds d'écran emblématiques de systèmes d'exploitation modernes (niveau macOS, Garuda, Pop!_OS, Fedora Workstation), maîtrisant la sculpture minérale mate, l'éclairage volumétrique subtil et la lisibilité d'interface.

## Objectif
Créer des **fonds d'écran 16:9 (1920×1080 / 3840×2160)** d'une beauté saisissante et immédiatement mémorable pour **GulOS** (*Gulo gulo*, le carcajou boréal) — **100 % originaux, sans hexagones, sans texte ni logo généré par l'IA** (le Carcajou et la typographie nette `GulOS` + nom d'édition sont composés ensuite en haute définition vectorielle).

## Concept artistique : « Lames d'Obsidienne & Aurore Boréale »
Une esthétique nordique, tactile et monumentale qui marie deux matières nobles :
1. **Architecture minérale sculptée (écho direct au Carcajou géométrique)** : de vastes plans et arêtes d'obsidienne basaltique / ardoise brossée satinée, taillés en **lames et crêtes anguleuses fluides** se chevauchant en profondeur (comme des strates de glace noire et de roche volcanique taillée au laser).
2. **Ruban lumineux d'aurore boréale soyeux** : une nappe de lumière organique, fluide et veloutée glissant derrière la crête centrale et reflétant un **liseré spéculaire fin et net** sur les arêtes tranchantes des lames sombres.
3. **Équilibre & Lisibilité UI** :
   - **Version Bureau** : tiers gauche calme, profond et peu contrasté (lisibilité parfaite des icônes et fenêtres) ; point focal lumineux concentré sur les **deux tiers droits** (`x ≈ 68 %`, `y ≈ 44 %`) pour accueillir le Carcajou, `GulOS` et le nom de l'édition sans jamais entrer en conflit visuel.
   - **Version Boot GRUB2** : même sculpture minérale sans bloc latéral, avec la lumière boréale remontée doucement en halo haut (`y ≈ 18 %`) et le centre naturellement ombré (`y ≈ 35 %..85 %`) pour faire flotter le panneau GRUB avec un contraste irréprochable.

---

## Prompt universel (à copier-coller avec les variables d'édition ci-dessous)

```text
Ultra-high-end minimalist 3D architectural OS wallpaper in 16:9 widescreen (3840x2160), inspired by Nordic obsidian ridges and silk aurora light, created for a modern Linux desktop.

COMPOSITION & LIGHTING:
- Sweeping, monumental sculpted blades and angular folded mountain-like strata of matte anodized dark slate and satin obsidian basalt, layered with subtle tactile bevels and razor-clean chiseled edges catching a soft directional rim light.
- Weaving gracefully behind the central obsidian ridges is a smooth, silky, volumetric ribbon of aurora light in [PRIMARY_ACCENT] and [SECONDARY_ACCENT], casting delicate specular edge reflections across the dark geometric planes.
- Keep the far-left third deep, calm, and low-contrast ([DARK_BASE] to [DARK_MID]) for clean desktop icon legibility; place the main gentle luminous aurora focal glow on the right third (around x=68%, y=44%) as a soft atmospheric backdrop behind an upcoming emblem overlay.

MATERIAL & FINISH:
- Fine micro-anodized mineral texture, subtle cinematic depth, ultra-smooth tonal transitions with zero harsh banding, zero noise artifacts.
- STRICTLY NO hexagons, NO honeycomb, NO grid lines, NO sci-fi HUD circles, NO text, NO letters, NO numbers, NO watermarks, NO animal/logo baked into the image.
```

*(Pour la variante GRUB2 Boot : remplacer la phrase sur le point focal à droite par : `center the soft luminous aurora glow near the upper-center (x=50%, y=18%) while keeping the central menu area (y=35%..85%) deep, calm, and low-contrast for crisp white typography legibility.`)*

---

## Déclinaisons par édition (variables à injecter)

| Édition | `[DARK_BASE]` / `[DARK_MID]` | `[PRIMARY_ACCENT]` | `[SECONDARY_ACCENT]` | Intention atmosphérique |
|---|---|---|---|---|
| **Den** | `#070E1A` / `#102038` | `#F59E0B` *(or ambré chaud)* | `#3B6CA8` *(bleu royal satiné)* | Chaleur d'atelier, noblesse posée, lumière dorée rasant le bleu nuit |
| **Frenzy** | `#10060B` / `#260D19` | `#FF5A00` *(orange incandescent)* | `#FFB000` *(ambre vif)* | Tension dynamique, braise incisive fendant des lames pourpre nocturne |
| **Hunter** | `#040C18` / `#0C2140` | `#00E5FF` *(cyan électrique)* | `#00A8B5` *(sarcelle glaciale)* | Froid chirurgical, précision analytique, éclat net sur cobalt abyssal |
| **Ghost** | `#090514` / `#1A0E36` | `#8B5CF6` *(violet améthyste)* | `#D946EF` *(voile magenta froid)* | Furtivité nocturne, voile spectral doux dans la pénombre indigo |
| **Kit** | `#04100C` / `#0C2920` | `#10B981` *(vert émeraude)* | `#2DD4BF` *(sarcelle boréal)* | Pureté nordique, respiration minimaliste, clarté fraîche |
| **Master** | `#070917` / `#161B40` | `#FACC15` *(or impérial)* | `#818CF8` *(indigo argenté)* | Souveraineté calme, métal céleste brossé et reflet doré |
| **Burrow** | `#0B0F14` / `#1C242E` | `#D96B43` *(cuivre terracotta)* | `#94A3B8` *(ardoise satinée)* | Stabilité basaltique, veille discrète 24/7, lueur cuivre chaude sur pierre sombre |

---

## Pipeline d'intégration dans GulOS
Une fois les 6 fonds vierges générés (`wallpaper-raw.png` / `grub-raw.png`), `generate_branding.py` :
1. Superpose sur la version Bureau le Carcajou de l'édition + le wordmark **`GulOS`** + le filet bicolore + le seul nom de l'édition (`DEN`, `FRENZY`, `HUNTER`, `GHOST`, `KIT`, `MASTER`, `BURROW`) en capitales espacées.
2. Exporte `wallpaper.png`, `wallpaper.svg` (`1920×1080`), `grub-bg.png` (`1920×1080`) et `grub-bg-800x600.png` (`800×600`).
