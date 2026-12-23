"""Retire du système installé les domaines de l'arsenal décochés dans la page « Outils » (netinstall@domaines).

La page rend des noms de domaines à la place de paquets : ils sont ôtés de packageOperations avant le module packages.
« page » est un élément caché, toujours coché : sans lui, la page n'a pas été vue et rien n'est retiré.
"""
import subprocess

import libcalamares

PAGE = "netinstall@domaines"


def decoches(operations, domaines):
    """Domaines à retirer, et opérations à laisser au module packages."""
    coches = {n for o in operations if o.get("source") == PAGE for c in ("install", "try_install") for n in o.get(c, [])}
    reste = [o for o in operations if o.get("source") != PAGE]
    return [d for d in domaines if d not in coches] if "page" in coches else [], reste


def pretty_name():
    return "Outils écartés"


def run():
    gs = libcalamares.globalstorage
    retirer, reste = decoches(gs.value("packageOperations") or [], libcalamares.job.configuration["domaines"])
    gs.insert("packageOperations", reste)
    for i, d in enumerate(retirer):
        libcalamares.job.setprogress(i / len(retirer))
        try:
            libcalamares.utils.check_target_env_call(["gulo-arsenal", "retirer", d, "-y"])
        except subprocess.CalledProcessError as e:  # le domaine reste : l'installation continue
            libcalamares.utils.warning(f"domaine {d} non retiré : {e}")
    return None
