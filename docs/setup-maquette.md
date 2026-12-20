# Maquette de `gulo setup`, Frenzy

Vague 0 du chantier ([08](prompts/08-chantier-parallele.md), § 6). Contenu tiré de `packages/catalogue.yaml` et de
`editions/frenzy/accueil.yaml` ; tailles mesurées sur Den, à remesurer. Rien n'est encore codé : c'est ce que la vague 1
doit construire.

**1. Accueil**
```
┌ Compléter GulOS Frenzy ──────────────────────────────────────────┐
│  Steam, MangoHud et gamescope sont déjà là.                      │
│                                                                  │
│  ( ) Essentiel     rien de plus                                  │
│  (•) Recommandé    Heroic, ProtonPlus, GOverlay · 337 Mo         │
│  ( ) Je choisis                                                  │
│                                                                  │
│  [x] Ouvrir au démarrage              [Plus tard]   [Continuer]  │
└──────────────────────────────────────────────────────────────────┘
```

**2. La question** (« Je choisis » seulement ; coche sans installer)
```
┌ Où sont tes jeux ? ──────────────────────────────────────────────┐
│  [x] Steam                                                       │
│  [x] Epic, GOG ou Amazon               coche Heroic              │
│  [ ] Battle.net, EA, Ubisoft et autres coche Lutris              │
│  [ ] Anciennes consoles                coche RetroArch           │
│                                         [Retour]    [Continuer]  │
└──────────────────────────────────────────────────────────────────┘
```

**3. Une page par type** (seul le type choisi à gauche s'affiche ; le chiffre dit combien y sont cochés)
```
┌ Compléter GulOS Frenzy ─────────────────────── Rechercher : ____ ┐
│ > Jeu (2)        Jeu                                             │
│   Communication  Lanceurs                                        │
│   Création         [x] Heroic   conseillé · 323 Mo · libre · Flathub
│   Bureautique      [ ] Lutris              · 9 Mo · Debian       │
│   Sauvegarde     Proton                                          │
│   …                [x] ProtonPlus  conseillé · 2 Mo · Flathub    │
│                  Manettes, souris et volants                     │
│                    [ ] Piper    conseillé · 3 Mo · Debian        │
├──────────────────────────────────────────────────────────────────┤
│ 2 logiciels · 325 Mo     [Type précédent] [Type suivant] [Récapitulatif] │
└──────────────────────────────────────────────────────────────────┘
```
La recherche parcourt tous les types et dit dans lequel se trouve chaque résultat.

**4. Récapitulatif**
```
┌ Avant d'installer ───────────────────────────────────────────────┐
│  3 logiciels · 337 Mo à télécharger · place sur disque à mesurer │
│  Ce qui change :                                                 │
│   · Flathub ajouté comme source (1 Go de composants communs      │
│     la première fois)                                            │
│   · Heroic : compte de la boutique, envoyé chez elle             │
│   · aucun service, aucun port ouvert                             │
│  Un instantané est pris avant : « gulo rollback » annule.        │
│                                         [Retour]    [Installer]  │
└──────────────────────────────────────────────────────────────────┘
```

**5. Installation** (la fenêtre peut être fermée, le travail continue)
```
┌ Installation ────────────────────────────────────────────────────┐
│  ✓ Instantané pris                                               │
│  ✓ GOverlay         vérifié par dpkg                             │
│  ⟳ Heroic           218 / 323 Mo                                 │
│  · ProtonPlus       en attente                                   │
│                                                     [Masquer]    │
└──────────────────────────────────────────────────────────────────┘
```

**6. Bilan**
```
┌ Terminé ─────────────────────────────────────────────────────────┐
│  ✓ GOverlay    [Ouvrir]                                          │
│  ✓ Heroic      [Ouvrir]                                          │
│  ✗ ProtonPlus  Flathub injoignable : réseau coupé à 21 h 14      │
│                                                                  │
│           [Réessayer les échecs]      [Exporter ma liste]  [OK]  │
└──────────────────────────────────────────────────────────────────┘
```

Clavier : Tab parcourt, Espace coche, Entrée valide ; chaque case porte son nom et sa fiche pour le lecteur d'écran.
