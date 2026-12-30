#!/usr/bin/env bash
# Contrôles rapides du dépôt, sans ISO ni root : ./tests/controles.sh
# GitHub les lance à chaque demande de fusion (.github/workflows/controles.yml), avec celui du catalogue en plus.
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 1
ko=0
controle() { # nom, commande : sa sortie n'est montrée qu'en cas d'échec
  local nom=$1 s; shift
  if s=$("$@" 2>&1); then echo "OK    $nom"; else echo "ECHEC $nom"; sed 's/^/      /' <<< "$s"; ko=1; fi
}
# Fichiers suivis par git dont la première ligne nomme cet interpréteur.
lances_par() { git grep -nIE "^#!.*\b($1)\b" | sed -n 's/:1:.*//p'; }

scripts() { lances_par '(ba|da)?sh' | xargs -d '\n' -n 8 -P 4 shellcheck -S error -f gcc; }

fichiers() {
  { git ls-files '*.py'; lances_par python3; } | sort -u | python3 -c '
import ast, json, pathlib, re, subprocess, sys
import yaml
fautes = []
def lire(f, analyse):
    try:
        analyse(pathlib.Path(f).read_text("utf-8"))
    except Exception as e:
        fautes.append(f"{f} : {e}")
suivis = subprocess.run(["git", "ls-files", "-z"], capture_output=True, text=True, check=True, encoding="utf-8").stdout.split("\0")[:-1]
for f in sys.stdin.read().split("\n")[:-1]:
    lire(f, ast.parse)
for f in suivis:
    if f.endswith(".json"):
        lire(f, json.loads)
    elif f.endswith((".yaml", ".yml")) or "/calamares/" in f and f.endswith((".conf", ".desc")):
        lire(f, lambda t: list(yaml.safe_load_all(t)))
    elif f.endswith(".md"):  # liens vers un fichier du dépôt
        for lien in re.findall(r"\]\((?!\w+:|#)([^)\s#]+)[^)]*\)", re.sub(r"```.*?```|`[^`\n]*`", "", pathlib.Path(f).read_text("utf-8"), flags=re.S)):
            if not (pathlib.Path(f).parent / lien).exists():
                fautes.append(f"{f} : lien mort, {lien}")
sys.exit("\n".join(fautes) or 0)'
}

cles_privees() { git grep -nIE -e '-----BEGIN [A-Z ]*PRIVATE KEY'; [[ $? == 1 ]]; } # 1 : cherché, rien trouvé

controle "scripts shell (shellcheck)" scripts
controle "Python, YAML, JSON et liens de la documentation" fichiers
controle "aucune clé privée" cles_privees
controle "docs/catalogue-reference.md à jour" tools/catalogue-reference.py --controler
controle "calculs de gulo-bench" python3 editions/frenzy/config/includes.chroot/usr/bin/gulo-bench --verifier
controle "tools/publier" tests/publier.sh
controle "paquet des mises à jour et dépôt signé" tests/depot.sh
controle "textes de démarrage traduits" tests/traductions.sh
exit $ko
