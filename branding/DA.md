# Charte de Direction Artistique — GulOS

## 1. Manifeste visuel
**GulOS** (*Gulo gulo*, le carcajou : petit, tenace, plus fort que sa taille) porte une identité visuelle **racée, unifiée et riche en couleurs**, entièrement propre à son univers nordique.

- **Forme unique, 6 personnalités chromatiques** : les 6 éditions partagent exactement la même silhouette trois-quarts pure du Carcajou géométrique (zéro accessoire externe), tout en affirmant chacune une **palette franche** et un **traitement interne** propre à sa discipline.
- **Fonds d'écran signature GulOS (sans hexagones)** : composition originale associant **strates & crêtes facettées 3D mates** (en écho direct aux facettes du Carcajou), **courbes de niveau topographiques boréales** et **3 faisceaux diagonaux de lumière rasante**, déclinée dans les couleurs de chaque édition. Chaque wallpaper affiche simplement **GulOS** et le nom de l'édition (`Den`, `Frenzy`, `Hunter`, `Ghost`, `Kit`, `Master`).
- **Expérience de démarrage GRUB2 (style Garuda)** : panneau sombre teinté semi-transparent 9-slice, grand emblème centré en tête, barre de sélection accentuée à liseré latéral `4 px`, icônes vectorielles `28×28` par classe (`--class`), barre de progression intégrée et bandeau raccourcis discret, compatible `800×600` à `4K`.

---

## 2. Design System & Palettes des 6 éditions

| Édition | Usage | Palette franche | Barre progression | Traitement du Carcajou (forme 3/4 unifiée) |
|---|---|---|---|---|
| **Frenzy** | Jeu / Performance (KDE) | **Orange incandescent `#FF5A00`** · Pourpre nuit `#10060B` · Crème `#FFF4E8` | `#C94100` | Pelage pourpre nuit, lame dynamique orange incandescent le long du masque facial |
| **Hunter** | Forensic / Pentest / OSINT (KDE) | **Cyan électrique `#00E5FF`** · Cobalt `#0E3B75` · Abyssal `#040C18` | `#008FA3` | Pelage bleu cobalt profond, micro-coupes de réticule/scan cyan sur la joue |
| **Ghost** | Anonyme / Vie privée (GNOME) | **Violet améthyste `#8B5CF6`** · Indigo `#2E1065` · Nuit `#090514` | `#6333CC` | Pelage indigo/améthyste sombre, masque voilé aux fins liserés lavande, regard violet |
| **Kit** | Minimaliste / Léger (Xfce) | **Vert émeraude `#10B981`** · Forêt `#064E3B` · Sarcelle `#2DD4BF` | `#0B825B` | Pelage forêt boréale/émeraude épuré, facettes minimales et accent sarcelle |
| **Den** *(et Socle)* | Généraliste / Workstation (KDE) | **Or ambré `#F59E0B`** · Bleu royal `#1E3A5F` · Nuit `#070E1A` | `#B87206` | Pelage bleu royal noble, expression calme et fin liseré or ambré au col |
| **Master** | Intégrale / Multi-profils | **Or impérial `#FACC15`** · Indigo cosmique `#1E1B4B` · Argent `#F8FAFC` | `#B58E09` | Pelage indigo cosmique, masque argenté, crête d'oreille et regard or impérial |

---

## 3. Typographie open source
- **Interface & Titres bureau** : `Inter` (`fonts-inter` sous Debian 13).
- **Wordmark & Boot GRUB2** : `DejaVu Sans` (`Regular` & `Bold`, licence libre Bitstream Vera / DejaVu).
- **Monospace / Terminal** : `DejaVu Sans Mono`.

### Polices compilées GRUB2 (`.pf2` PFF2)
Stockées directement à la racine du thème `branding/grub/theme/` (requis par `00_header` / `update-grub`) :
- `dejavu_sans_regular_14.pf2`, `dejavu_sans_regular_16.pf2`, `dejavu_sans_bold_16.pf2`, `dejavu_sans_bold_24.pf2` (+ fallback `unicode.pf2`).

---

## 4. Prompts & Régénération
- Prompt maître : [MASTER_PROMPT.md](prompts/MASTER_PROMPT.md)
- Fiches par édition :
  [Frenzy](prompts/frenzy.md) · [Hunter](prompts/hunter.md) · [Ghost](prompts/ghost.md) · [Kit](prompts/kit.md) · [Den](prompts/den.md) · [Master](prompts/master.md)

```bash
python branding/scripts/generate_branding.py
```
Les aperçus sont générés dans `branding/previews/`.
