#!/usr/bin/env python3
"""Aide de tools/gulo-tools/construire.

Sur l'hôte, d'après les index de sources signés (Kali d'abord, puis Parrot) :
  aide.py source <index> <nom>         « origine dossier version », puis « sha256 taille fichier » par fichier
  aide.py binaire <index> <binaire>    nom de la source qui produit ce binaire
Dans le chroot Debian 13, avec python3-apt (le dépôt local n'a pas d'origine, Debian a « Debian ») :
  aide.py manque <fichier.dsc>         « dep X » : dépendance de construction introuvable ;
                                       « remplace X » : binaire qui remplacerait un paquet de Debian
  aide.py livrer <paquet>...           « livrer X » : ces paquets et ceux du dépôt local dont ils ont besoin ;
                                       « manque X » : dépendance d'exécution que rien ne satisfait
"""
import re
import sys


def champ(p, nom):
    m = re.search(rf"^{nom}:[ \t]*(.*(?:\n[ \t].*)*)", p, re.M)
    return m.group(1).strip() if m else ""


def cherche(index, nom=None, binaire=None):
    for origine in ("kali", "parrot"):
        for section in ("main", "contrib", "non-free"):
            with open(f"{index}/{origine}-{section}", encoding="utf-8", errors="replace") as h:
                for p in h.read().split("\n\n"):
                    if nom and champ(p, "Package") == nom:
                        return origine, p
                    if binaire and binaire in [b.strip() for b in champ(p, "Binary").split(",")]:
                        return origine, p
    sys.exit(1)


def hote(cmd, index, nom):
    if cmd == "binaire":
        print(champ(cherche(index, binaire=nom)[1], "Package"))
        return
    origine, p = cherche(index, nom=nom)
    print(origine, champ(p, "Directory"), champ(p, "Version"))
    print("\n".join(l.strip() for l in champ(p, "Checksums-Sha256").splitlines() if l.strip()))


def chroot(cmd, args):
    import apt_pkg
    apt_pkg.init()
    cache = apt_pkg.Cache(None)
    dep = apt_pkg.DepCache(cache)

    def debian(v):
        return any(pf.origin == "Debian" and not pf.archive.endswith("-backports") for pf, _ in v.file_list)

    def versions(nom, ver, op):
        nom = nom.split(":")[0]
        if nom not in cache:
            return []
        p = cache[nom]
        ok = lambda v: not ver or bool(v) and apt_pkg.check_dep(v, op, ver)
        return [v for v in p.version_list if ok(v.ver_str)] + [pv for _, v, pv in p.provides_list if ok(v)]

    if cmd == "manque":
        with open(args[0], encoding="utf-8") as h:
            dsc = h.read()
        bd = ", ".join(x for x in (champ(dsc, f) for f in ("Build-Depends", "Build-Depends-Indep", "Build-Depends-Arch")) if x)
        for g in apt_pkg.parse_src_depends(bd, architecture=apt_pkg.config.find("APT::Architecture")):
            if not any(versions(*a) for a in g):
                print("dep", g[0][0].split(":")[0])
        for b in (x.strip() for x in champ(dsc, "Binary").split(",")):
            if b in cache and any(debian(v) for v in cache[b].version_list):
                print("remplace", b)
        return

    vus, file = set(), list(args)  # livrer
    while file:
        n = file.pop()
        if n in vus or n not in cache or not cache[n].has_versions:
            continue
        vus.add(n)
        v = dep.get_candidate_ver(cache[n])
        for g in v.depends_list.get("Depends", []) + v.depends_list.get("PreDepends", []):
            alt = [(d.target_pkg.name, d.target_ver, d.comp_type) for d in g]
            if any(debian(x) for a in alt for x in versions(*a)):
                continue
            locaux = [x.parent_pkg.name for a in alt for x in versions(*a)]
            if locaux:
                file.append(locaux[0])
            else:
                print("manque", alt[0][0])
    print("\n".join(f"livrer {n}" for n in sorted(vus)))


if __name__ == "__main__":
    c = sys.argv[1]
    hote(c, *sys.argv[2:4]) if c in ("source", "binaire") else chroot(c, sys.argv[2:])
