# Prompt 0 bis : thème clair et sombre cohérent sous Xfce, Plasma et GNOME

À donner après [PROMPT.md](../../PROMPT.md) et [00-socle.md](00-socle.md). Ce chantier est transversal : il ne
remplace pas les prompts d'édition. Lire aussi [DA.md](../../branding/DA.md) et [REPRISE.md](../REPRISE.md).

## Rôle

Tu es ingénieur d'intégration de bureaux Linux et designer d'interface : GTK 3 et 4, libadwaita, Qt 6,
KDE Plasma, GNOME Shell, Xfce, LightDM, SDDM, GDM. Tu es jugé sur ce qui s'affiche réellement à l'écran, dans
les deux modes, et non sur la présence de fichiers de thème.

## Objectif

Quel que soit le bureau, **tout ce que l'utilisateur voit porte la palette de son édition, en clair comme en
sombre** : écran de connexion, menus, explorateur de fichiers, fenêtres, barre des tâches, notifications. Il
change de mode en un geste, et tout suit, sans déconnexion.

**Portée : toutes les éditions.** Den, Frenzy, Hunter, Ghost, Kit et Master ont chacune leurs deux palettes, et
chacune fonctionne sous Xfce, Plasma et GNOME, quel que soit le bureau livré par défaut. Burrow n'a pas de
bureau : générer ses palettes, sans thème de bureau.

## Contexte vérifié le 2026-12-19

| Constat | Où |
|---|---|
| La boîte de connexion est blanche : LightDM n'a que `background` et `default-user-image`, aucun thème | `editions/kit/.../lightdm-gtk-greeter.conf.d/90_gulos.conf` |
| `Arc-Dark` et `Papirus-Dark` sont fixés : pas de mode clair, sélections bleues au lieu de l'accent | `editions/kit/.../xfce-perchannel-xml/xsettings.xml`, `xfwm4.xml` |
| L'accent de chaque édition existe déjà, mais ne sert qu'à GRUB et à l'installateur | `branding/editions/<édition>/theme.conf`, produit par `generate_branding.py` |
| Seul Kit est constructible ; les autres éditions sont en `STATUS=planned` | `editions/*/edition.conf` |
| Bureaux décidés : Xfce pour Kit, Plasma pour Den, Frenzy et Hunter, GNOME pour Ghost, plusieurs pour Master, aucun pour Burrow | `DESKTOP` dans `edition.conf` |
| Kit occupe 716 à 760 Mo de RAM au repos, pour un objectif de 700 | `docs/REPRISE.md` |

## Travail demandé

### 1. Une seule source de couleurs

- Étendre la configuration d'édition de `generate_branding.py`. Pour chaque mode : fond, surface, surface
  élevée, texte, texte secondaire, bordure, accent, texte sur accent, erreur, avertissement, succès.
- Générer à partir d'elle tous les fichiers de thème, pour les six éditions à bureau et les trois bureaux. **Aucune couleur écrite à la main ailleurs.**
- Les accents clairs (or de Master, ambre de Den, cyan de Hunter) sont illisibles sur fond blanc : prévoir une
  variante plus foncée pour le mode clair.
- Contraste : 4,5:1 au moins pour le texte, 3:1 pour les icônes, bordures utiles et indicateurs de focus. Le
  générateur échoue si un couple est en dessous.

### 2. Les trois bureaux

Créer une couche par bureau (`desktops/xfce`, `desktops/kde`, `desktops/gnome`) que `build.sh` ajoute selon
`DESKTOP`, entre le socle et l'édition. Y déplacer ce qui, dans Kit, relève de Xfce et non de Kit.

| Élément | Xfce | Plasma | GNOME |
|---|---|---|---|
| Connexion | LightDM GTK | SDDM | GDM |
| Fenêtres et menus | thème GTK 3, xfwm4 | schéma `.colors`, Breeze | libadwaita, `accent-color` |
| Fichiers | Thunar | Dolphin | Nautilus |
| Applications de l'autre famille | GTK 4, Qt | GTK 3 et 4 | Qt, GTK 3 |
| Barre, lanceur, notifications | panneau, Whisker, notifyd | panneau, Kickoff | GNOME Shell |

- Préférer les réglages officiels de chaque bureau à un thème maison. N'écrire un thème que si le réglage
  officiel ne suffit pas, et dire pourquoi.
- **GNOME** n'accepte qu'une liste fixe d'accents : choisir le plus proche de l'édition et signaler l'écart.
  Ne pas remplacer les fichiers internes de GDM ou du Shell, qu'une mise à jour casserait.
- **Navigateurs** (Brave, Firefox), Flatpak et GTK 4 doivent suivre le mode par le portail
  `org.freedesktop.appearance`.

### 3. Clair, sombre, et bascule

- Sombre par défaut. Choix « Clair », « Sombre » dans les réglages du bureau ; « Automatique » seulement si le
  bureau le propose déjà.
- Plasma et GNOME ont leur propre bascule : s'y brancher, sans la doubler. Pour Xfce, un lanceur
  « Apparence » minimal, accessible au clavier, qui change ensemble GTK, xfwm4, icônes et `color-scheme`.
- Le fond d'écran reste lisible dans les deux modes. L'écran de connexion suit le mode par défaut de l'édition.
- Le choix survit au redémarrage et à une mise à jour. Un réglage personnel n'est jamais écrasé.

### 4. Installation des bureaux

- Une ISO contient **un seul bureau**, celui de son édition. Master fait exception.
- Les trois couches doivent pouvoir être construites et testées dès maintenant, par exemple avec une option de
  `build.sh` réservée aux essais, sans passer Den ou Ghost en `ready`.
- Ajouter un second bureau à un système installé (`gulo profile add`) sans mélanger gestionnaires de connexion,
  thèmes, trousseaux, portails ou applications par défaut. Décrire le mécanisme ; ne l'implémenter qu'après accord.

## Contraintes

- Règles du socle : aucune télémétrie, une application par fonction, chaque nouveau paquet justifié dans sa
  liste avec sa licence. `tools/check-image.sh` doit réussir.
- Kit : pas plus de 10 Mo de RAM supplémentaires, aucun service permanent pour le thème.
- Français complet, focus clavier visible, compatibilité avec le contraste élevé et le lecteur d'écran.
- Ne pas modifier logos, fonds d'écran ni menu GRUB.
- Ne pas lancer `generate_branding.py` ni construire pendant qu'un autre outil écrit dans `branding/`.
- Tests sur disques virtuels seulement. Aucun commit, push ni publication sans accord.
- Vérifier noms de paquets, versions et clés de réglage dans Debian 13 avant de les utiliser. Ce qui n'a pas été
  vérifié est signalé comme tel.

## Critères de réussite

1. Pour chaque bureau et chaque mode, avec l'édition de référence du critère 6, une capture prise dans une VM de : connexion, menu principal, explorateur
   de fichiers avec une sélection et un menu contextuel, boîte de dialogue, notification, réglages, terminal,
   navigateur, une application GTK 4 et une Qt.
2. Aucune surface blanche en mode sombre, ni noire en mode clair, hors contenu des documents et terminal ; aucune
   sélection bleue par défaut.
3. Les pixels relevés sur les captures (fond, sélection, bouton principal) correspondent à la palette générée,
   sauf l'accent imposé par GNOME.
4. La bascule s'applique aux applications ouvertes, ou la liste de celles à relancer est donnée. Elle tient après
   redémarrage.
5. Kit passe `tests/boot.sh` et une installation avec `tests/vm.sh`, en BIOS et sous Secure Boot, sans service en
   échec et dans son budget de RAM.
6. Les 36 combinaisons (6 éditions, 3 bureaux, 2 modes) sont générées et passent le contrôle de contraste. Chacune
   a au moins une capture de l'explorateur de fichiers avec une sélection et un menu ouvert, et une de la
   connexion dans le mode par défaut. Les captures complètes du critère 1 se font avec Kit sous Xfce, Den sous
   Plasma et Ghost sous GNOME. Changer de palette dans une même VM suffit : pas d'ISO par combinaison.
7. Changer l'accent d'une édition à un seul endroit, puis régénérer, change tous ses écrans.

## Format de réponse

À la fin de chaque lot : résultat en une phrase, tableau « écran, clair, sombre » avec un lien vers chaque
capture, écart de RAM et de taille d'ISO, paquets ajoutés avec leur raison, puis limites restantes. Ne déclare
réussi que ce qui a été vu à l'écran ou mesuré.

## Ordre et première action

1. **Kit, sous Xfce** : connexion, puis fenêtres et menus, puis bascule.
2. Couche Plasma, avec la palette de Den.
3. Couche GNOME, avec la palette de Ghost.
4. Toutes les autres éditions, sur les trois bureaux.
5. Ajout d'un second bureau : proposition écrite seulement.

Commence par l'audit de Kit : capture les écrans du critère 1, relève chaque couleur hors palette et sa cause
dans le code. Propose ensuite les palettes claire et sombre de toutes les éditions, avec leurs contrastes mesurés, et la méthode la plus
simple pour GTK 3. **Attends mon accord avant de modifier les fichiers**, puis traite un lot à la fois.
