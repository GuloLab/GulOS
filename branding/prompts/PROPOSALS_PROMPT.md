# Prompt de Reprise — 7 Planches Complètes de Carcajoux GulOS (Mode Économe en Quota)

## Rôle
Tu es directeur artistique et illustrateur d'emblèmes vectoriels animaliers (niveau esport / distributions Linux iconiques comme Parrot OS ou Garuda), chargé de produire les **7 planches complètes de propositions** pour les carcajoux (*Gulo gulo*) de **GulOS** : **Frenzy, Hunter, Ghost, Kit, Den, Master et Burrow**.

---

## Stratégie anti-quota (impératif technique)
Pour limiter drastiquement les appels de génération d'images :
- **1 appel `generate_image` = 1 planche complète horizontale (`16:9` ou `3:2`) regroupant les 5 propositions numérotées `1` à `5` d'une même édition.**
- Total strict : **7 appels d'image au total** (1 par distro) au lieu de 35 appels unitaires.
- **Ne modifier aucun asset de production** (`branding/editions/`, `branding/logos/`, `branding/raw/`, `branding/DA.md`, `branding/scripts/generate_branding.py`) tant que l'utilisateur n'a pas choisi un gagnant par édition.
- Copier/sauvegarder les 7 planches finales dans `branding/previews/proposals/<edition>-proposals.png`.

---

## Références visuelles à charger obligatoirement avant de générer
1. **Style de référence officiel** : `branding/previews/carcajou-variants.png` et `branding/logos/<edition>.png` (ou `den.png` pour Burrow).
2. **Preuves de rupture de pose validées au Lot 1** :
   - `branding/previews/proposals/raw/frenzy/prop-1-rage-frontale.jpg` (gueule ouverte + crocs facettés)
   - `branding/previews/proposals/raw/frenzy/prop-4-bete-dechainee.jpg` (frontal symétrique + gueule ouverte + 2 pattes griffues)
   - `branding/previews/proposals/raw/master/prop-1-souverain-frontal.jpg` (portrait frontal symétrique + crête or)

---

## Leçon du Lot 1 — Règle anti-duplication
Lors du Lot 1, les propositions trop timides (`Hunter 1`, `Ghost 1`, `Burrow 1`) ont reproduit quasiment à l'identique l'ancien buste 3/4 figé.
- **INTERDICTION FORMELLE** de répéter la pose 3/4 actuelle dans aucune des 5 cases.
- Chaque planche doit présenter **5 silhouettes, angles de caméra ou détails anatomiques franchement distincts** (ex. gueule ouverte + crocs, patte avant griffue au premier plan, profil pur sculptural, frontal symétrique, bond/posture complète, silhouette fragmentée, voûte/arche intégrée).

---

## Invariants de style stricts (à préserver à 100 %)
- **Grammaire graphique identique à `carcajou-variants.png`** : illustration vectorielle géométrique plate à **facettes anguleuses nettes**, aplats mats sans dégradé mou, contour externe sombre épais et net (`#0A0B0F`).
- **Reconnaissance immédiate du *Gulo gulo*** : oreilles basses arrondies, museau trapu et puissant, bande faciale claire caractéristique (front → joue/épaule), regard incisif.
- **Interdits absolus** : aucun photoréalisme, aucune texture de poils bruitée, aucun halo néon flou, aucun rendu 3D mou, aucun accessoire kitsch « collé » (casque RGB générique, lunettes sci-fi encombrantes), **aucun texte parasite dans les illustrations**.
- **Format de planche** : fond sombre plat propre à l'édition, 5 cases bien espacées (rangée 3 en haut + 2 en bas ou frise 5 colonnes lisibles), avec uniquement un petit repère discret `1`, `2`, `3`, `4`, `5` sous chaque case et aucune coupe d'oreille, de patte ou de griffe sur les bords.

---

## Spécifications des 7 planches (5 propositions par planche)

### 1. GulOS Frenzy (`branding/previews/proposals/frenzy-proposals.png`)
- **Palette** : fond `#1A1017` · pelage pourpre/charbon (`#180710`, `#421426`, `#75243A`) · masque/crocs crème (`#FFF4E8`) · orange incandescent (`#FF5A00`) · ambre (`#FFB000`).
- **Les 5 cases** :
  1. **Rage frontale** : trois-quarts penché en avant, oreilles plaquées, **gueule grande ouverte avec crocs facettés**, balafre `#FF5A00`.
  2. **Coup de griffe** : carcajou rugissant **gueule ouverte** + **une patte avant massive tendue au premier plan avec 4 longues griffes recourbées `#FF5A00` / `#FFB000`**.
  3. **Charge diagonale** : profil trois-quarts en élan agressif, mâchoire ouverte, **patte griffue fendant l'avant-plan** avec 3 entailles géométriques orange/ambre.
  4. **Bête déchaînée** : blason frontal symétrique, **gueule ouverte rugissante + deux pattes avant aux griffes déployées**.
  5. **Bond prédateur** : silhouette complète compacte en saut d'attaque (tête gueule ouverte + dos facetté + patte avant griffue tendue).

### 2. GulOS Hunter (`branding/previews/proposals/hunter-proposals.png`)
- **Palette** : fond `#0E1624` · pelage cobalt (`#071733`, `#133C75`, `#276AB0`) · masque blanc glacé (`#F0FAFF`) · cyan électrique (`#00E5FF`) · sarcelle (`#00A8B5`) · micro-point radar `#FF4520`.
- **Les 5 cases** :
  1. **Affût bas** : corps et tête très abaissés vers l'avant en posture de traque (pas l'ancien buste redressé), regard verrouillé, fines coupes cyan `#00E5FF` + point `#FF4520`.
  2. **Empreinte & griffes** : carcajou bas de trois-quarts avec **patte avant posée en appui au premier plan**, griffes affûtées `#00E5FF` / acier.
  3. **Viseur intégré** : profil tendu vers la droite, **facettes autour de l'œil formant un réticule angulaire cyan `#00E5FF` + micro-point `#FF4520`** fondu dans le pelage.
  4. **Prédateur radar** : vue frontale basse symétrique, museau tendu vers le spectateur, fines arêtes de verrouillage cyan sur les épaules et le front.
  5. **Pisteur furtif** : cadrage tête + échine + **patte avant en approche rasante**, lignes dorsales cyan incisives.

### 3. GulOS Ghost (`branding/previews/proposals/ghost-proposals.png`)
- **Palette** : fond `#130F20` · pelage indigo/améthyste sombre (`#110726`, `#34166E`, `#6331B5`) · violet améthyste (`#8B5CF6`) · magenta spectral (`#D946EF`) · liserés lavande (`#C4B5FD`).
- **Les 5 cases** :
  1. **Demi-visage d'ombre** : cadrage frontal très sombre coupé en diagonale par l'ombre, **un œil violet `#8B5CF6` perçant** et liserés `#C4B5FD`.
  2. **Dissolution spectrale** : buste en mouvement vers la droite dont **la base et l'arrière se fragmentent en éclats triangulaires géométriques** `#8B5CF6` et `#D946EF`.
  3. **Capuche d'ombre** : trois-quarts frontal abaissé avec **crête géométrique anguleuse formant une capuche**, museau sombre et regard lavande.
  4. **Patte silencieuse** : demi-profil rasant avec **une patte avant furtive aux griffes sombres liserées `#C4B5FD`**.
  5. **Masque spectral** : portrait frontal symétrique sombre **fendu par de nettes failles géométriques violettes/magenta**.

### 4. GulOS Kit (`branding/previews/proposals/kit-proposals.png`)
- **Palette** : fond `#0E1A18` · pelage forêt boréale (`#06362A`, `#0D6E55`, `#1CB88E`) · masque blanc menthe (`#F0FDF4`) · émeraude (`#10B981`) · sarcelle (`#2DD4BF`).
- **Les 5 cases** *(grandes facettes épurées, zéro micro-détail, lisibilité parfaite en `28×28`)* :
  1. **Origami nordique** : **profil latéral pur et sculptural** vers la droite, réduit à quelques grandes facettes nettes.
  2. **Carcajou alerte** : buste vif avec **une patte avant compacte aux griffes simplifiées `#2DD4BF`**.
  3. **Prisme boréal** : tête minimaliste trois-quarts posée sur un **prisme/losange géométrique net `#10B981` / `#2DD4BF`**.
  4. **Bond léger** : silhouette compacte entière en **élan agile ultra-simplifié** (grandes formes fluides).
  5. **Monogramme frontal** : visage frontal symétrique ultra-synthétique où le masque `#F0FDF4` forme un signe graphique fort.

### 5. GulOS Den (`branding/previews/proposals/den-proposals.png`)
- **Palette** : fond `#111826` · pelage bleu royal (`#0B1C36`, `#1E4273`, `#3B6CA8`) · masque ivoire (`#FFFBEB`) · or ambré (`#F59E0B`) · cuivre (`#D97706`).
- **Les 5 cases** :
  1. **Gardien noble** : vue frontale trois-quarts redressée, port altier, **col structuré or ambré `#F59E0B`**.
  2. **Ancrage & patte** : carcajou posé et robuste avec **une patte avant solidement ancrée au premier plan** (force tranquille).
  3. **Arche de la tanière** : buste frontal ou léger trois-quarts intégré à une **arche / chevron géométrique bleu royal et `#F59E0B`**.
  4. **Profil statuaire** : profil presque pur, port de tête calme, crinière de cou sculptée en larges facettes bleu nuit et cuivre `#D97706`.
  5. **Emblème socle** : portrait frontal symétrique large et rassurant, pensé comme visage de référence de GulOS.

### 6. GulOS Master (`branding/previews/proposals/master-proposals.png`)
- **Palette** : fond `#111323` · pelage indigo cosmique (`#111538`, `#262D66`, `#4B56A8`) · masque platine (`#F8FAFC`) · or impérial (`#FACC15`).
- **Les 5 cases** :
  1. **Souverain frontal** *(évolution de la Prop 1 Lot 1)* : portrait frontal strictement symétrique, **crête frontale `#FACC15`**, épaules élargies façon blason royal.
  2. **Garde royale** : frontal majestueux avec **les deux pattes avant symétriques posées en avant**, griffes or impérial `#FACC15` et platine.
  3. **Sceau unifié** : buste souverain reposant sur un **socle géométrique anguleux intégrant de fins segments discrets aux 6 couleurs de la famille** (or, orange, cyan, violet, émeraude, ambre), dominé par `#FACC15`.
  4. **Couronne boréale** : profil ou trois-quarts altier tête relevée, **arêtes dorées géométriques sur les oreilles et l'arcade**, posture conquérante.
  5. **Alpha complet** : buste puissant + **patte avant posée sur une arête anguleuse d'obsidienne liserée d'or `#FACC15`**.

### 7. GulOS Burrow (`branding/previews/proposals/burrow-proposals.png`) — *Nouvelle édition Serveur / NAS*
- **Palette validée** : fond `#151B22` · pelage ardoise/basalte titane (`#151C24`, `#2B3644`, `#4D5E70`) · masque pierre claire (`#F2ECE4`) · cuivre terracotta (`#D96B43`) · bronze (`#E8956B`).
- **Les 5 cases** :
  1. **Sentinelle frontale** : buste frontal massif et trapu, épaules larges façon coffre-fort, regard vigilant cuivre `#D96B43`.
  2. **Griffes de bâtisseur** : carcajou solide avec **une patte avant puissante et lourdes griffes de fouisseur `#D96B43` / acier** au premier plan.
  3. **Voûte du terrier** : carcajou frontal aux aguets encadré par une **voûte anguleuse minérale d'ardoise et cuivre `#D96B43`**.
  4. **Gardien blindé** : tête + cou en silhouette de bouclier à **strates géométriques horizontales évoquant des plaques blindées / baies de disques**, fins liserés cuivre.
  5. **Veilleur nocturne** : carcajou compact entier ramassé sur **ses deux pattes avant ancrées**, regard cuivre brillant veillant 24/7.

---

## Validation après génération
1. Inspecter visuellement les 7 planches générées (`read_file`) pour vérifier la netteté, le respect du style facetté, l'absence de texte parasite et l'absence de pose clonée.
2. Présenter les 7 planches et une recommandation motivée par édition à l'utilisateur avant toute intégration finale dans `branding/raw/` et `branding/scripts/generate_branding.py`.
