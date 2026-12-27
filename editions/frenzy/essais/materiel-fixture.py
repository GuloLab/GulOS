#!/usr/bin/python3
"""Essai de la détection du matériel sur de faux /sys : python3 materiel-fixture.py <gulo setup> <accueil.yaml>
Ce que cela prouve : les règles de l'accueil (constructeurs, paires, cartes graphiques). Ce que cela ne prouve pas : que le
noyau expose ces valeurs pour de vrais périphériques ; c'est le rôle de materiel-vm.sh."""
import importlib.machinery, importlib.util, sys, tempfile
from pathlib import Path

chargeur = importlib.machinery.SourceFileLoader("setup", sys.argv[1])
setup = importlib.util.module_from_spec(importlib.util.spec_from_loader("setup", chargeur))
chargeur.exec_module(setup)
regles = setup.lire_accueil(sys.argv[2])["materiel"]


def faux_sys(entrees=(), cartes=()):
    racine = Path(tempfile.mkdtemp())
    for n, (v, p) in enumerate(entrees):
        d = racine / f"class/input/input{n}/id"
        d.mkdir(parents=True)
        (d / "vendor").write_text(v + "\n"); (d / "product").write_text(p + "\n")
    for n, (v, classe) in enumerate(cartes):
        d = racine / f"bus/pci/devices/0000:00:0{n}.0"
        d.mkdir(parents=True)
        (d / "vendor").write_text("0x" + v + "\n"); (d / "class").write_text(classe + "\n")
    return str(racine)


def vus(**kw):
    s = faux_sys(**kw)
    return {i for i, r in regles.items() if setup.materiel_vu(r, s)}


cas = [
    ("rien", {}, set()),
    ("souris et clavier QEMU (0627:0001)", dict(entrees=[("0627", "0001")]), set()),
    ("souris Razer 1532:0067", dict(entrees=[("1532", "0067")]), {"piper"}),
    ("Logitech G502 046d:c08b", dict(entrees=[("046d", "c08b")]), {"piper"}),
    ("Logitech simple 046d:c077 (pas de réglage)", dict(entrees=[("046d", "c077")]), set()),
    ("récepteur Unifying 046d:c52b", dict(entrees=[("046d", "c52b")]), {"solaar"}),
    ("les deux", dict(entrees=[("1038", "1234"), ("046d", "c548")]), {"piper", "solaar"}),
]
faute = 0
for nom, kw, attendu in cas:
    r = vus(**kw)
    faute += r != attendu
    print(("ok  " if r == attendu else "FAUX"), nom, "->", sorted(r), "attendu", sorted(attendu))
# carte graphique : règle gpu, essayée sur une règle de test car l'accueil n'en a pas encore (LACT absent du catalogue)
g = {"gpu": ["1002"]}
for nom, kw, attendu in [("AMD 1002 classe 0300", dict(cartes=[("1002", "0x030000")]), True),
                         ("Intel 8086 classe 0300", dict(cartes=[("8086", "0x030000")]), False),
                         ("AMD 1002 mais audio 0403", dict(cartes=[("1002", "0x040300")]), False)]:
    r = setup.materiel_vu(g, faux_sys(**kw)); faute += r != attendu
    print(("ok  " if r == attendu else "FAUX"), nom, "->", r)
# avertissement de l'accueil : montré pour une carte graphique NVIDIA, pas pour sa seule sortie audio
for a in setup.lire_accueil(sys.argv[2]).get("avertir") or []:
    for nom, kw, attendu in [("NVIDIA 10de classe 0300", dict(cartes=[("10de", "0x030000")]), True),
                             ("AMD 1002 classe 0300", dict(cartes=[("1002", "0x030000")]), False),
                             ("NVIDIA 10de, audio 0403 seul", dict(cartes=[("10de", "0x040300")]), False)]:
        r = setup.materiel_vu(a, faux_sys(**kw)); faute += r != attendu
        print(("ok  " if r == attendu else "FAUX"), "avertissement,", nom, "->", r)
sys.exit(1 if faute else 0)
