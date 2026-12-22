#!/usr/bin/env bash
# Essai de tools/publier sur une ISO miniature, avec des clés jetables : ./tests/publier.sh (quelques secondes, sans root).
set -euo pipefail
publier=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/tools/publier
t=$(mktemp -d); export GNUPGHOME=$t/gpg; mkdir -m 700 "$GNUPGHOME"
trap 'gpgconf --kill all; rm -rf "$t"' EXIT
ko=0
verdict() { if [[ $2 == "$3" ]]; then echo "OK    $1"; else echo "ECHEC $1 (attendu $3, obtenu $2)"; ko=1; fi; }
rend() { if "$@" > "$t/sortie" 2>&1; then echo accepté; else echo refusé; fi; }
dit() { if grep -q -- "$1" "$t/sortie"; then echo oui; else sed 's/^/      /' "$t/sortie" >&2; echo non; fi; }

# ISO : un système (un paquet de Debian, deux recompilés, un retiré) et une image de machine virtuelle.
mkdir -p "$t"/{sys/var/lib/dpkg,vm,iso/live,pub}
cat > "$t/sys/var/lib/dpkg/status" << 'EOF'
Package: libtruc1
Status: install ok installed
Maintainer: Équipe Truc <truc@example.org>
Architecture: amd64
Source: truc (1:2.0~rc1-3)
Version: 1:2.0~rc1-3+b1
Static-Built-Using: rust-machin (= 1.2-1),
 rust-chose (= 0.4-2)
Description: essai
 Package: piège dans une description

Package: outil
Status: install ok installed
Maintainer: Kali <devel@example.org>
Architecture: all
Version: 1.0-0kali1

Package: libradare2-common
Status: install ok installed
Maintainer: X <x@example.org>
Architecture: all
Source: radare2
Version: 6.0.0+dfsg-1

Package: parti
Status: deinstall ok config-files
Maintainer: X <x@example.org>
Architecture: all
Version: 9
EOF
head -c 300000 /dev/urandom > "$t/vm/Poste-1.qcow2"
mksquashfs "$t/sys" "$t/iso/live/filesystem.squashfs" -quiet -no-progress > /dev/null
mksquashfs "$t/vm" "$t/iso/live/whonix.squashfs" -quiet -no-progress > /dev/null
printf 'xx Memtest86+ v7.20 xx' > "$t/iso/live/memtest.bin"
p=$t/pub i=gulos-kit-0.1.0-debian-amd64
xorriso -as mkisofs -quiet -R -o "$p/$i.iso" "$t/iso" 2> /dev/null

cle() { gpg --batch --quiet --passphrase '' --quick-generate-key "$1" ed25519 sign "$2" 2> /dev/null; gpg --armor --export "$1" > "$t/$1.asc"; }
cle bonne@example.org 1y; cle autre@example.org 1y

verdict "sans la somme de la construction" "$(rend "$publier" preparer "$p")" refusé
echo "$(printf '0%.0s' {1..64})  $i.iso" > "$p/$i.iso.sha256"
verdict "ISO changée depuis la construction" "$(rend "$publier" preparer "$p")" refusé
(cd "$p" && sha256sum "$i.iso" > "$i.iso.sha256")
verdict "préparation" "$(rend "$publier" preparer "$p")" accepté
verdict "inventaire" "$(python3 - "$p/$i.spdx.json" << 'EOF'
import json, sys
d = json.load(open(sys.argv[1], encoding="utf-8")); e = {p["name"]: p for p in d["packages"]}
assert set(e) == {"gulos-kit", "libtruc1", "outil", "libradare2-common", "memtest86+", "Poste-1.qcow2"}, sorted(e)
assert e["libtruc1"]["sourceInfo"] == "source truc 1:2.0~rc1-3"
assert e["libtruc1"]["externalRefs"][0]["referenceLocator"] == "pkg:deb/debian/libtruc1@1%3A2.0~rc1-3%2Bb1?arch=amd64&distro=debian-13"
assert "rust-chose (= 0.4-2)" in e["libtruc1"]["comment"]
assert "Kali" in e["outil"]["sourceInfo"] and "/gulos/" in e["outil"]["externalRefs"][0]["referenceLocator"]
assert "recompilée" in e["libradare2-common"]["sourceInfo"] and "recompilée" not in e["libtruc1"]["sourceInfo"]
assert e["memtest86+"]["versionInfo"] == "7.20"
assert "whonix.squashfs" in e["Poste-1.qcow2"]["comment"]
assert len({p["SPDXID"] for p in d["packages"]}) == 6 == len(d["relationships"])
print("juste")
EOF
)" juste
cp "$p/$i.spdx.json" "$t/avant.json"; "$publier" preparer "$p" > /dev/null
verdict "inventaire refait à l'identique" "$(cmp -s "$t/avant.json" "$p/$i.spdx.json" && echo oui)" oui

verdict "vérification sans signature" "$(rend "$publier" verifier "$p" "$t/bonne@example.org.asc")" refusé
verdict "signature" "$(rend "$publier" signer "$p" bonne@example.org)" accepté
verdict "vérification" "$(rend "$publier" verifier "$p" "$t/bonne@example.org.asc")" accepté
verdict "commandes de l'utilisateur" "$(cd "$p" && gpg --verify SHA256SUMS.asc SHA256SUMS 2> /dev/null && sha256sum -c --quiet SHA256SUMS && echo oui)" oui
verdict "autre clé" "$(rend "$publier" verifier "$p" "$t/autre@example.org.asc") $(dit 'signature refusée')" "refusé oui"

cp "$p/SHA256SUMS" "$t/s"; sed -i '1s/^./x/' "$p/SHA256SUMS"
verdict "sommes modifiées" "$(rend "$publier" verifier "$p" "$t/bonne@example.org.asc") $(dit 'signature refusée')" "refusé oui"
cp "$t/s" "$p/SHA256SUMS"
cp "$p/$i.iso" "$p/gulos-den-0.1.0-debian-amd64.iso"
verdict "ISO ajoutée après coup" "$(rend "$publier" verifier "$p" "$t/bonne@example.org.asc") $(dit 'absent de SHA256SUMS')" "refusé oui"
rm "$p/gulos-den-0.1.0-debian-amd64.iso"
cp "$p/$i.iso" "$t/iso.bon"; printf 'X' | dd of="$p/$i.iso" bs=1 seek=70000 conv=notrunc status=none
verdict "un octet changé dans l'ISO" "$(rend "$publier" verifier "$p" "$t/bonne@example.org.asc") $(dit 'somme différente')" "refusé oui"
verdict "refus de signer une ISO abîmée" "$(rend "$publier" signer "$p" bonne@example.org) $(dit 'somme différente')" "refusé oui"
rm "$p/$i.iso"
verdict "ISO manquante" "$(rend "$publier" verifier "$p" "$t/bonne@example.org.asc") $(dit 'manque')" "refusé oui"
cp "$t/iso.bon" "$p/$i.iso"; verdict "ISO remise" "$(rend "$publier" verifier "$p" "$t/bonne@example.org.asc")" accepté

# Clé expirée depuis : signée hier avec une clé d'un jour.
gpg --batch --quiet --faked-system-time "$(date -u -d '3 days ago' +%Y%m%dT%H%M%S)" --passphrase '' --quick-generate-key vieille@example.org ed25519 sign 1d 2> /dev/null
gpg --armor --export vieille@example.org > "$t/vieille.asc"
gpg --batch --yes --quiet --faked-system-time "$(date -u -d '3 days ago' +%Y%m%dT%H%M%S)" --armor -u vieille@example.org --detach-sign -o "$p/SHA256SUMS.asc" "$p/SHA256SUMS" 2> /dev/null
verdict "clé expirée" "$(rend "$publier" verifier "$p" "$t/vieille.asc") $(dit 'signature refusée')" "refusé oui"
"$publier" preparer "$p" > /dev/null
verdict "nouvelle préparation : ancienne signature retirée" "$([[ -e $p/SHA256SUMS.asc ]] && echo reste || echo retirée)" retirée
exit $ko
