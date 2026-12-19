# ADR 0009 : couches de bureau et couleurs

**Statut :** accepté pour les couches et les couleurs (2026-12-19) ; proposé pour l'ajout d'un second bureau

## Couches

`build.sh` assemble le socle, le noyau, `desktops/commun`, `desktops/<DESKTOP>` (`xfce`, `kde` ou `gnome`), puis
l'édition. Une édition ne contient que ce qui lui est propre. Essai d'une édition non prête, ou d'un autre bureau :

```bash
GULOS_ESSAI=1 ./build.sh den
GULOS_ESSAI=1 GULOS_BUREAU=gnome ./build.sh den
```

Master (`DESKTOP=multi`) n'a pas encore de couche : sans `GULOS_BUREAU`, sa construction s'arrête.

## Couleurs

Une seule source : `ACCENT`, `NEUTRE` et `DOSSIERS` dans `branding/editions/<édition>/theme.conf`.
`0520-theme.hook.chroot` en déduit les deux palettes et tous les fichiers de thème pendant la construction. Il
échoue si un contraste est insuffisant. Vérifier toutes les éditions sans construire :

```bash
python3 base/config/hooks/normal/0520-theme.hook.chroot branding/editions/*/theme.conf
```

| Bureau | Méthode | Bascule clair/sombre |
|---|---|---|
| Xfce | Arc recoloré (GTK 3, xfwm4) | bouton de la barre, `gulos-apparence` |
| Plasma | schémas `.colors` et thèmes globaux, style Breeze d'origine | réglages de Plasma |
| GNOME | extension `gulos@gulos`, qui charge les feuilles du Shell recolorées | réglages rapides de GNOME |
| GTK 4, partout | `/usr/share/gulos/gtk4.css`, importée par `~/.config/gtk-4.0/gtk.css` | suit le bureau, fenêtre ouverte comprise |

- **GNOME** n'accepte que neuf accents : le plus proche est réglé pour les applications qui ne lisent pas notre
  feuille (Flatpak). Aucun fichier du Shell ou de GDM n'est remplacé.
- **Plasma** retire les tirets du nom d'un schéma avant de le chercher : `GulOSClair`, jamais `GulOS-Clair`.

## Second bureau sur un système installé (proposition, rien n'est écrit)

`gulo profile add <bureau>` installerait la liste de la couche, sans ses réglages de connexion :

1. **Connexion :** garder le gestionnaire en place (`/etc/X11/default-display-manager`) ; la session se choisit à l'écran.
2. **Thème :** livrer le générateur dans l'image et le relancer, puisqu'il produit déjà les fichiers des bureaux présents.
3. **Applications par défaut et portails :** un fichier par bureau (`<bureau>-mimeapps.list`,
   `<bureau>-portals.conf`), que le système choisit selon `XDG_CURRENT_DESKTOP`.
4. **Trousseau :** garder celui du premier bureau, pour ne pas éparpiller les mots de passe.
5. **Retrait :** noter les paquets ajoutés, et ne retirer que ceux-là.

À trancher avant d'écrire : le poids, car un second bureau ajoute ses propres applications en double.
