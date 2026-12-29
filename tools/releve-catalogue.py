#!/usr/bin/env python3
"""Relevé vérifié de packages/catalogue.yaml : existence, licence, taille, fin de vie, entretien.

Lancer par tools/releve-catalogue.sh (qui prépare APT et PyYAML). Lecture seule, sauf avec --ecrire.

Debian   apt-cache (suite trixie de contrib/non-free comprises, backports vus mais jamais installables sans réglage) ;
         taille = octets à télécharger d'après « apt-get --print-uris » sur l'état dpkg d'une édition construite ;
         licence = ligne « License: » du bloc « Files: * » de /usr/share/doc/<paquet>/copyright.
Flathub  API publique en lecture (flathub.org/api/v2), sans compte : existence, licence, fin de vie, taille de
         téléchargement (sans les composants communs), accès réseau du bac à sable, date de la dernière version.

Codes de sortie : 0 rien à signaler ; 1 au moins une faute (absent, non libre non prévu, fin de vie, non-free,
backports seul, APT ne résout pas, plus d'un an sans version ni reconstruction sur Flathub). Avertissements (écart de taille ou de licence, contrib) : sans effet.
--ecrire complète taille et licence des fiches dont la licence est « ? », et passe « non vérifié » à « rien » pour un
Flatpak sans accès réseau.
"""
import concurrent.futures as cf
import datetime
import json
import math
import os
import re
import subprocess
import sys
import urllib.error
import urllib.request
from pathlib import Path

import yaml

FLATHUB = "https://flathub.org/api/v2/"
WORK = Path(os.environ.get("RELEVE_DIR", "/srv/gulos-work/releve"))
STATUS = {"kde": os.environ.get("STATUS_KDE", "/var/lib/dpkg/status"),
          "gtk": os.environ.get("STATUS_GTK", "/var/lib/dpkg/status")}
AUJOURDHUI = datetime.date.today()
PROPRIETAIRE = ("propriétaire", "proprietary")


def run(*cmd, **kw):
    return subprocess.run(cmd, capture_output=True, text=True, **kw)


def paquets(app, bureau):
    return app.get("paquets", []) + app.get("paquets_" + bureau, [])


def texte(v):
    return v["fr"] if isinstance(v, dict) else str(v)


# --- Debian --------------------------------------------------------------------------------------------------

def apt_show(noms):
    """nom -> {version, composant, candidat}. Absent du dictionnaire : introuvable (ou virtuel)."""
    out = {}
    noms = sorted(noms)
    for i in range(0, len(noms), 200):
        lot = noms[i:i + 200]
        r = run("apt-cache", "show", "--no-all-versions", *lot)
        for bloc in r.stdout.split("\n\n"):
            champs = dict(re.findall(r"^([A-Za-z-]+): (.*)$", bloc, re.M))
            if "Package" in champs:
                m = re.match(r"pool/([^/]+)/", champs.get("Filename", ""))
                out[champs["Package"]] = {"version": champs.get("Version", ""), "composant": m.group(1) if m else "?"}
    for i in range(0, len(noms), 200):
        r = run("apt-cache", "policy", *noms[i:i + 200])
        nom = None
        for l in r.stdout.splitlines():
            if re.match(r"^\S.*:$", l):
                nom = l[:-1]
            elif l.strip().startswith("Candidate:") and nom in out:
                out[nom]["bpo"] = "~bpo" in l
    return out


def taille_apt(liste, bureau):
    r = run("apt-get", "--print-uris", "-qq", "-o", f"Dir::State::status={STATUS[bureau]}", "install", *liste)
    if r.returncode:
        return None, (r.stderr.strip().splitlines() or ["?"])[-1][:160]
    octets = sum(int(m.group(1)) for m in re.finditer(r"^'[^']+' \S+ (\d+) ", r.stdout, re.M))
    return octets, ""


SPDX = {"expat": "MIT", "bsd": "BSD", "isc": "ISC", "zlib": "Zlib", "public-domain": "domaine public"}


def un_nom(t):
    """Un identifiant de licence, à la façon de Debian ou de SPDX, ramené à « GPL-3.0+ », « BSD-3-Clause »…"""
    b = t.lower()
    if b in SPDX:
        return SPDX[b]
    b = re.sub(r"-or-later$", "+", b)
    b = re.sub(r"-only$", "", b)
    g = re.fullmatch(r"(a?l?gpl)-?(\d(?:\.\d)?)(\+?)", b)
    if g:
        nom, v, plus = g.groups()
        return nom.upper() + "-" + (v if "." in v else v + ".0") + plus
    m = re.fullmatch(r"bsd-(\d)(?:-clause)?", b)
    if m:
        return f"BSD-{m.group(1)}-Clause"
    return re.sub(r"(?i)-clause$", "-Clause", t)


def normaliser(lic):
    """Licence d'un fichier Debian copyright ou d'un SPDX : liste courte, sans exceptions ni LicenseRef."""
    lic = lic.replace("__and__", " and ").replace("~with~", " with ")
    lic = re.sub(r"\bwith\b[^,()]*?(?:exception|Exception|Exceptions)\b", "", lic)
    parts = re.split(r"\s+(?:and|or|AND|OR)\s+|\s*,\s*|\s+\+\s+|[()]", lic)
    out = []
    for p in parts:
        p = p.strip()
        if not p or p.startswith("LicenseRef"):
            continue
        if " " in p:
            p = "CeCILL" if p.startswith("CeCILL") else ""
            if not p:
                continue
        m = re.fullmatch(r"(L?GPL)-(\d(?:\.\d)?)\+(\d(?:\.\d)?)\+KDEeV", p)  # « GPL-2+3+KDEeV » : version 2 ou 3, accord de KDE e.V.
        if m:
            for v in m.groups()[1:]:
                if (n := f"{m.group(1)}-{v if '.' in v else v + '.0'}") not in out:
                    out.append(n)
            continue
        n = un_nom(p)
        if n not in out:
            out.append(n)
    if not out:
        return "à lire"
    return ", ".join(out[:3]) + (", …" if len(out) > 3 else "")


def heuristique(txt):
    v = re.search(r"GNU (Lesser |Library |Affero )?General Public License.{0,200}?[Vv]ersion (\d(?:\.\d)?)", txt, re.S)
    if not v:
        return "à lire"
    nom = "AGPL" if v.group(1) and "Affero" in v.group(1) else "LGPL" if v.group(1) else "GPL"
    plus = "+" if re.search(r"or \(?at your option\)? any later", txt) else ""
    return f"{nom}-{v.group(2) if '.' in v.group(2) else v.group(2) + '.0'}{plus}"


def licence_texte(txt):
    blocs = re.split(r"\n\s*\n", txt)
    for b in blocs:
        if re.search(r"^Files:\s*\*\s*$", b, re.M):
            m = re.search(r"^License:[ \t]*(\S.*)$", b, re.M)
            return normaliser(m.group(1)) if m else heuristique(b)
    m = re.search(r"^License:[ \t]*(\S.*)$", txt, re.M)
    if m and "Format:" in txt[:200]:
        return normaliser(m.group(1))
    return heuristique(txt)


def licence_debian(paquet):
    cache = WORK / "copyright" / paquet
    if cache.exists():
        return licence_texte(cache.read_text(errors="replace"))
    tmp = WORK / "debs" / paquet
    tmp.mkdir(parents=True, exist_ok=True)
    r = run("apt-get", "download", paquet, cwd=tmp)
    debs = list(tmp.glob("*.deb"))
    if r.returncode or not debs:
        return "à lire"
    t = subprocess.run(f"dpkg-deb --fsys-tarfile '{debs[0]}' | tar -xO --wildcards './usr/share/doc/*/copyright'",
                       shell=True, capture_output=True, text=True, errors="replace").stdout
    debs[0].unlink()
    if t:
        cache.parent.mkdir(parents=True, exist_ok=True)
        cache.write_text(t)
    return licence_texte(t) if t else "à lire"


# --- Flathub -------------------------------------------------------------------------------------------------

def api(chemin):
    try:
        with urllib.request.urlopen(urllib.request.Request(FLATHUB + chemin, headers={"User-Agent": "gulos-releve"}), timeout=30) as r:
            return json.load(r)
    except urllib.error.HTTPError as e:
        return None if e.code == 404 else {"erreur": f"HTTP {e.code}"}
    except Exception as e:
        return {"erreur": str(e)[:80]}


def spdx_court(s):
    return normaliser(s) if s else ""


def releve_flathub(ident):
    a = api("appstream/" + ident)
    if a is None:
        return {"existe": False}
    if "erreur" in a:
        return {"existe": None, "erreur": a["erreur"]}
    s = api("summary/" + ident) or {}
    reseau = "network" in (s.get("metadata", {}).get("permissions", {}) or {}).get("shared", [])
    date = None
    rel = [int(r["timestamp"]) for r in a.get("releases", []) if r.get("timestamp")] + [int(s.get("timestamp") or 0)]
    if rel:
        date = datetime.date.fromtimestamp(max(rel))
    return {"existe": True, "eol": bool(a.get("is_eol")), "libre": bool(a.get("is_free_license")),
            "licence": spdx_court(a.get("project_license", "")), "octets": s.get("download_size"), "reseau": reseau,
            "date": str(date) if date else None, "age": (AUJOURDHUI - date).days if date else None}


# --- Relevé --------------------------------------------------------------------------------------------------

def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    ecrire = "--ecrire" in sys.argv
    chemin = Path(args[0] if args else "packages/catalogue.yaml")
    sortie = next((a.split("=", 1)[1] for a in sys.argv if a.startswith("--json=")), None)
    packs = yaml.safe_load(chemin.read_text(encoding="utf-8"))["packs"]
    # source: editeur : version et somme figées dans la fiche, contrôlées par « gulo setup --verifier »
    apps = [(p["id"], a) for p in packs for a in p["applications"] if a["source"] != "editeur"]
    WORK.mkdir(parents=True, exist_ok=True)

    noms = {n for _, a in apps if a["source"] == "debian" for b in ("kde", "gtk") for n in paquets(a, b)}
    trouves = apt_show(noms)
    ids_flat = [a["paquets"][0] for _, a in apps if a["source"] == "flathub"]
    with cf.ThreadPoolExecutor(8) as ex:
        flat = dict(zip(ids_flat, ex.map(releve_flathub, ids_flat)))

    def un(item):
        pack, a = item
        res = {"id": a["id"], "pack": pack, "source": a["source"], "fautes": [], "avis": [], "licence": None, "taille": None,
               "reseau": None}
        if a["source"] == "debian":
            octets = []
            for b in ("kde", "gtk"):
                liste = paquets(a, b)
                if not liste or (b == "gtk" and liste == paquets(a, "kde")):
                    continue
                manque = [n for n in liste if n not in trouves]
                if manque:
                    res["fautes"].append(f"introuvable dans Debian 13 ({b}) : {' '.join(manque)}")
                    continue
                for n in liste:
                    t = trouves[n]
                    if t["composant"].startswith("non-free") and t["composant"] != "non-free-firmware":
                        res["fautes"].append(f"{n} est dans non-free")
                    elif t["composant"] == "non-free-firmware":
                        res["fautes"].append(f"{n} est dans non-free-firmware")
                    if t["composant"] == "contrib":
                        res["avis"].append(f"{n} : contrib")
                    if t.get("bpo"):
                        res["fautes"].append(f"{n} n'existe que dans les backports")
                o, err = taille_apt(liste, b)
                if o is None:
                    res["fautes"].append(f"APT ne résout pas ({b}) : {err}")
                else:
                    octets.append(o)
            if octets:
                res["taille"] = max(1, math.ceil(max(octets) / 1048576))
            main_pkg = next((n for n in (a.get("paquets", []) + a.get("paquets_kde", []) + a.get("paquets_gtk", [])) if n in trouves), None)
            if main_pkg and not res["fautes"]:
                # /usr/share/doc/<paquet> est parfois un lien vers un paquet commun (liferea-data, lyx-common…)
                dep = run("apt-cache", "depends", main_pkg).stdout
                voisins = [d for d in re.findall(r"Depends: (\S+)", dep) if d.split("-")[0] == main_pkg.split("-")[0] and d != main_pkg]
                res["licence"] = "à lire"
                for n in [main_pkg] + voisins:
                    res["licence"] = licence_debian(n)
                    if res["licence"] != "à lire":
                        break
                res["version"] = trouves[main_pkg]["version"]
        else:
            f = flat[a["paquets"][0]]
            if f["existe"] is False:
                res["fautes"].append("absent de Flathub")
            elif f["existe"] is None:
                res["fautes"].append("API Flathub : " + f["erreur"])
            else:
                if f["eol"]:
                    res["fautes"].append("fin de vie sur Flathub")
                prop = texte(a["licence"]) in PROPRIETAIRE
                if not f["libre"]:
                    res["licence"] = "propriétaire"
                    if not prop:
                        res["fautes"].append(f"licence non libre non prévue : {f['licence']}")
                else:
                    res["licence"] = f["licence"] or "à lire"
                    if prop:
                        res["avis"].append("déclarée propriétaire ici, libre sur Flathub : " + f["licence"])
                if f["octets"]:
                    res["taille"] = max(1, math.ceil(f["octets"] / 1048576))
                res["reseau"] = f["reseau"]
                res["date"] = f["date"]
                if f["age"] is not None and f["age"] > 365:
                    res["fautes"].append(f"plus d'un an sans version ni reconstruction (depuis le {f['date']})")
        # écarts avec la fiche
        lic_fiche = texte(a["licence"])
        if res["licence"] and lic_fiche not in ("?", res["licence"]) and not (lic_fiche in PROPRIETAIRE and res["licence"] == "propriétaire"):
            res["avis"].append(f"licence : fiche {lic_fiche}, relevé {res['licence']}")
        if res["taille"] and a["taille"] and abs(res["taille"] - a["taille"]) > max(2, 0.1 * a["taille"]):
            res["avis"].append(f"taille : fiche {a['taille']}, relevé {res['taille']}")
        return res

    with cf.ThreadPoolExecutor(6) as ex:
        res = list(ex.map(un, apps))

    fautes = 0
    for r in res:
        for f in r["fautes"]:
            fautes += 1
            print(f"FAUTE   {r['id']:28} {f}")
        for v in r["avis"]:
            print(f"AVIS    {r['id']:28} {v}")
    print(f"{len(res)} fiches : {sum(1 for r in res if not r['fautes'])} sans faute, {fautes} fautes, "
          f"{sum(len(r['avis']) for r in res)} avis ; relevé du {AUJOURDHUI}")
    if sortie:
        Path(sortie).write_text(json.dumps(res, ensure_ascii=False, indent=1), encoding="utf-8")
    if ecrire:
        ecrire_fiches(chemin, res)
    return 1 if fautes else 0


def ecrire_fiches(chemin, res):
    lignes = chemin.read_text(encoding="utf-8").split("\n")
    par_id = {r["id"]: r for r in res}
    cur = None
    for i, l in enumerate(lignes):
        m = re.match(r"^      - id: (\S+)\s*$", l)
        if m:
            cur = par_id.get(m.group(1))
            continue
        if not cur:
            continue
        if re.match(r"^        licence: [\"']?\?[\"']?\s*$", l):
            lic = cur["licence"]
            if lic and lic != "à lire":
                lignes[i] = ("        licence: {fr: propriétaire, en: proprietary}" if lic == "propriétaire"
                             else "        licence: " + (json.dumps(lic, ensure_ascii=False) if re.search(r"[:#,{}\[\]&*!|>'\"%@`]| $", lic) else lic))
        elif re.match(r"^        taille: ", l) and cur["taille"]:
            lignes[i] = f"        taille: {cur['taille']}"
        elif cur["reseau"] is False and "non vérifié" in l and l.startswith("        donnees:"):
            lignes[i] = "        donnees: {fr: rien, en: nothing}"
    chemin.write_text("\n".join(lignes), encoding="utf-8")


if __name__ == "__main__":
    sys.exit(main())
