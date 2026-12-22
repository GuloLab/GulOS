#!/usr/bin/env python3
"""Écrit docs/catalogue-reference.md depuis packages/catalogue.yaml (07-catalogue.md : « généré, jamais tenu à la main »).

Usage : tools/catalogue-reference.py [catalogue.yaml] [sortie.md]     (défauts : ceux du dépôt)
        tools/catalogue-reference.py --controler                      échoue si le fichier du dépôt n'est plus à jour
"""
import sys
from pathlib import Path

import yaml

RACINE = Path(__file__).resolve().parent.parent
BUREAUX = {"kde": "Plasma", "gtk": "Xfce, GNOME"}


def fr(v):
    return v["fr"] if isinstance(v, dict) else str(v)


def paquets(a, bureau):
    return a.get("paquets", []) + a.get("paquets_" + bureau, [])


def code(a):
    m = {"debian": "D", "flathub": "F", "editeur": "É"}[a["source"]]
    return m + " P" if fr(a["licence"]) in ("propriétaire", "proprietary") else m


def marque(a):
    """« Kup (D) », « Kup (D, Plasma seulement) »."""
    seul = [BUREAUX[b] for b in BUREAUX if paquets(a, b)]
    return f"{fr(a['nom'])} ({code(a)}" + (f", {seul[0]} seulement)" if len(seul) == 1 else ")")


def conseilles(apps):
    """« **Kup (D)** sous Plasma · **Déjà Dup (D)** sous Xfce, GNOME », ou un seul nom s'il vaut partout."""
    c = [a for a in apps if a.get("conseille")]
    if len(c) == 1 and c[0]["conseille"] is True:
        return f"**{marque(c[0])}**"
    return " · ".join(f"**{fr(a['nom'])} ({code(a)})** sous "
                      + (BUREAUX[a["conseille"]] if a["conseille"] in BUREAUX else "les deux bureaux") for a in c)


def rendre(catalogue):
    packs = yaml.safe_load(Path(catalogue).read_text(encoding="utf-8"))["packs"]
    n = sum(len(p["applications"]) for p in packs)
    l = [f"# Catalogue de référence : logiciels proposés par catégorie", "",
         f"**Généré** depuis `packages/catalogue.yaml` par `tools/catalogue-reference.py` : ne pas modifier à la main.", "",
         f"{n} logiciels en {len(packs)} catégories, proposés par `gulo setup` et jamais cochés d'avance, sauf les rares "
         "recommandés de chaque édition (`editions/<édition>/accueil.yaml`). Règles : [prompt 7](prompts/07-catalogue.md). "
         "Existence, licence, taille et fin de vie sont relevées par `tools/releve-catalogue.sh` ; les paquets Debian, "
         "par `gulo setup --verifier` à chaque construction.", "",
         "- **D** Debian 13 · **F** Flathub · **É** chez son éditeur, version et somme figées · **P** propriétaire, jamais conseillé.",
         "- « Conseillé » : le premier choix pour ce besoin, en tête dans la fenêtre ; un par bureau au plus "
         "(Plasma pour Den, Frenzy et Hunter ; Xfce et GNOME pour Kit et Ghost).",
         "- « Plasma seulement », « Xfce, GNOME seulement » : proposé sous ce bureau uniquement.",
         "- Un logiciel déjà dans l'ISO s'affiche « installé ».", ""]
    for k, p in enumerate(packs, 1):
        l += [f"## {k}. {fr(p['nom'])}", "", f"Éditions : {', '.join(p['editions'])}.", "",
              "| Besoin | Conseillé | Aussi proposés |", "|---|---|---|"]
        groupes = [(b["id"], fr(b["nom"])) for b in p.get("besoins", [])] + [(None, "Autres")]
        for bid, nom in groupes:
            apps = [a for a in p["applications"] if a.get("besoin") == bid]
            if apps:
                autres = [marque(a) for a in apps if not a.get("conseille")]
                l.append(f"| {nom} | {conseilles(apps) or '–'} | {', '.join(autres) or '–'} |")
        l.append("")
    windows = {}
    for p in packs:
        for a in p["applications"]:
            for w in a.get("windows", []):
                windows.setdefault(w, []).append(fr(a["nom"]))
    l += ["## Équivalents Windows", "",
          "Tirés du champ `windows` : la recherche de `gulo setup` les comprend, et le thème « Je viens de Windows » les "
          "montre ligne par ligne.", "", "| Sous Windows | Dans GulOS |", "|---|---|"]
    l += [f"| {w} | {', '.join(windows[w])} |" for w in sorted(windows, key=str.casefold)]
    return "\n".join(l) + "\n"


def main(args):
    cible = RACINE / "docs/catalogue-reference.md"
    if args == ["--controler"]:
        a_jour = rendre(RACINE / "packages/catalogue.yaml") == cible.read_text(encoding="utf-8")
        print("à jour" if a_jour else "docs/catalogue-reference.md n'est plus à jour : relancer tools/catalogue-reference.py")
        return 0 if a_jour else 1
    catalogue = args[0] if args else RACINE / "packages/catalogue.yaml"
    sortie = Path(args[1]) if len(args) > 1 else cible
    sortie.write_text(rendre(catalogue), encoding="utf-8", newline="\n")
    print(f"{sortie} écrit")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
