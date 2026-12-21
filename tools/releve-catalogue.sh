#!/usr/bin/env bash
# Relevé vérifié de packages/catalogue.yaml (voir tools/releve-catalogue.py). À lancer en root dans Debian 13, sans rien
# installer : APT travaille dans un dossier à part, par le cache de paquets.
#   GULOS_MIRROR   miroir Debian (défaut : le cache local http://127.0.0.1:3142/deb.debian.org/debian/)
#   GULOS_SECURITY miroir de la sécurité (défaut : déduit de GULOS_MIRROR, sinon security.debian.org)
#   RELEVE_DIR     dossier de travail (défaut : /srv/gulos-work/releve)
#   STATUS_KDE, STATUS_GTK   fichiers dpkg « status » d'un Den et d'un Kit construits : les tailles sont celles à
#                  télécharger en plus de ce qui s'y trouve (défaut : la machine elle-même)
# Usage : tools/releve-catalogue.sh [packages/catalogue.yaml] [--ecrire] [--json=fichier]
set -euo pipefail
cd "$(dirname "$0")/.."
export RELEVE_DIR=${RELEVE_DIR:-/srv/gulos-work/releve}
mirror=${GULOS_MIRROR:-http://127.0.0.1:3142/deb.debian.org/debian/}
security=${GULOS_SECURITY:-$([[ $mirror == *deb.debian.org/debian/ ]] && echo "${mirror%deb.debian.org/debian/}security.debian.org/debian-security" || echo http://security.debian.org/debian-security)}
mkdir -p "$RELEVE_DIR"/{state/lists/partial,cache/archives/partial,pylib}
cat > "$RELEVE_DIR/sources.list" <<S
deb ${mirror} trixie main contrib non-free non-free-firmware
deb ${mirror} trixie-updates main contrib non-free non-free-firmware
deb ${mirror} trixie-backports main contrib non-free non-free-firmware
deb ${security} trixie-security main contrib non-free non-free-firmware
S
cat > "$RELEVE_DIR/apt.conf" <<S
Dir::State "$RELEVE_DIR/state";
Dir::Cache "$RELEVE_DIR/cache";
Dir::Etc::sourcelist "$RELEVE_DIR/sources.list";
Dir::Etc::sourceparts "/nonexistent";
APT::Install-Recommends "false";
Acquire::Languages "none";
S
export APT_CONFIG="$RELEVE_DIR/apt.conf"
apt-get update -qq
if ! python3 -c 'import yaml' 2>/dev/null; then
  (cd "$RELEVE_DIR" && apt-get download -qq python3-yaml && dpkg-deb -x python3-yaml_*.deb pylib)
  export PYTHONPATH="$RELEVE_DIR/pylib/usr/lib/python3/dist-packages"
fi
exec python3 tools/releve-catalogue.py "$@"
