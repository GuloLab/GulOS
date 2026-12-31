#!/usr/bin/env bash
# Construit l'ISO d'une édition : ./build.sh <edition> [debian|ubuntu]
# Le second argument choisit le noyau (kernels/) ; debian par défaut.
# GULOS_WORK : dossier de construction (défaut : /srv/gulos-work), sur ext4, btrfs ou xfs.
# GULOS_MIRROR : miroir Debian utilisé pendant la construction seulement.
# GULOS_PAQUET=1 : ne construit que out/gulos-<edition>_<version>_all.deb, le paquet des mises à jour (docs/publication.md).
set -euo pipefail
root=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

usage() {
  echo "Usage : ./build.sh <edition> [debian|ubuntu]" >&2
  echo "Éditions :" >&2
  for c in "$root"/editions/*/edition.conf; do
    ( . "$c"; printf '  %-8s phase %s, %s\n' "$(basename "$(dirname "$c")")" "$PHASE" "$STATUS" >&2 )
  done
  exit 64
}

[[ $# -ge 1 && $# -le 2 && $1 =~ ^[a-z]+$ && ${2:-debian} =~ ^[a-z]+$ ]] || usage
edition=$1 kernel=${2:-debian}
[[ -f $root/editions/$edition/edition.conf ]] || usage
[[ -f $root/kernels/$kernel/kernel.conf ]] || usage
. "$root/editions/$edition/edition.conf"
. "$root/kernels/$kernel/kernel.conf"

# Essai seulement : GULOS_ESSAI=1 construit une édition prévue, GULOS_BUREAU remplace son bureau.
zstd=19 # ISO publiée : la plus petite
if [[ ${GULOS_ESSAI:-} == 1 ]]; then STATUS=ready DESKTOP=${GULOS_BUREAU:-$DESKTOP} zstd=3; fi # essai : compression rapide
if [[ $STATUS != ready ]]; then
  echo "$NAME n'est pas encore implémentée (prévue en phase $PHASE)." >&2
  exit 2
fi

mirror=${GULOS_MIRROR:-http://deb.debian.org/debian/}
export GULOS_WORK=${GULOS_WORK:-/srv/gulos-work}
paquet=${GULOS_PAQUET:-}
[[ $paquet ]] || "$root/tools/check-env.sh"
[[ $EUID -eq 0 ]] || exec sudo GULOS_WORK="$GULOS_WORK" GULOS_MIRROR="$mirror" GULOS_ESSAI="${GULOS_ESSAI:-}" GULOS_BUREAU="${GULOS_BUREAU:-}" GULOS_PAQUET="$paquet" "$root/build.sh" "$edition" "$kernel"

version=$(tr -d '[:space:]' < "$root/VERSION")
work=$GULOS_WORK/$edition-${paquet:+paquet-}$kernel
mkdir -p "$work" "$root/out"
# Hors de $work : live-build y utilise déjà son propre fichier .lock.
exec 9> "$work.lock"
flock -n 9 || { echo "Une construction de $edition est déjà en cours." >&2; exit 1; }
cd "$work"

# Le cache de paquets est conservé d'une construction à l'autre.
[[ -d config && ! $paquet ]] && lb clean
rm -rf config auto arsenal

[[ ! $paquet ]] || { mkdir -p config/{includes.chroot{,_before_packages},hooks/normal}; rm -f gulos-*.deb; }
# github.com par un proxy qui n'existe pas : APT saute le dépôt de GulOS, déjà déclaré dans l'image. Une ISO ne dépend ainsi pas de
# ce qui y est publié ; et tant qu'il n'existe pas, sa réponse « introuvable » arrêterait la construction.
[[ $paquet ]] || lb config \
  --mode debian --distribution trixie --architectures amd64 \
  --archive-areas "main contrib non-free-firmware" \
  --security true --updates true --backports true \
  --mirror-bootstrap "$mirror" --mirror-chroot "$mirror" \
  --mirror-binary http://deb.debian.org/debian/ \
  --linux-packages linux-image --linux-flavours "$FLAVOUR" \
  --firmware-chroot false --firmware-binary false --apt-source-archives false \
  --binary-images iso-hybrid --bootloaders "grub-pc,grub-efi" \
  --uefi-secure-boot enable --memtest memtest86+ \
  --debian-installer none --apt-recommends false \
  --apt-options "--yes -o Acquire::Retries=5 -o Acquire::http::Pipeline-Depth=0 -o Acquire::https::Proxy::github.com=http://127.0.0.1:9" \
  --chroot-squashfs-compression-type zstd --chroot-squashfs-compression-level "$zstd" \
  --iso-application "$NAME" --iso-publisher "GulOS" \
  --iso-volume "GULOS_${edition^^}" --image-name "gulos-$edition" \
  --bootappend-live "boot=live components quiet splash username=GulOS user-fullname=GulOS hostname=gulos$([[ $edition != ghost ]] || echo " init_on_free=1")"

# Dans l'ISO, l'initrd n'est que dans /live : l'installateur l'y reprend (crochet 9910-initrd-unique). Caches d'APT : refaits seuls.
mkdir -p config/rootfs
printf '%s\n' 'boot/initrd.img*' 'var/cache/apt/*.bin' > config/rootfs/excludes
export MKSQUASHFS_OPTIONS="-b 1M"

layers=("$root/base/config" "$root/kernels/$kernel/config")
if [[ $DESKTOP != none ]]; then
  [[ -d $root/desktops/$DESKTOP ]] || { echo "Bureau inconnu : $DESKTOP" >&2; exit 2; }
  layers+=("$root/desktops/commun/config" "$root/desktops/$DESKTOP/config")
fi
# Socle, noyau, bureau puis édition. Sous Windows les droits Unix sont faux : on les rétablit d'après le contenu.
for src in "${layers[@]}"; do
  [[ -d $src ]] && cp -r "$src/." config/
done
# EDITIONS (Master installé) : configurations d'autres éditions, avant la sienne ; editions/<édition>/exclure-<autre>
# liste ce qu'elle n'en reprend pas, une ligne par chemin, sous la forme ./hooks/normal/x.hook.chroot.
for e in ${EDITIONS:-}; do
  [[ $e =~ ^[a-z]+$ && -d $root/editions/$e/config ]] || { echo "Édition inconnue dans EDITIONS : $e" >&2; exit 2; }
  excl=$root/editions/$edition/exclure-$e; [[ -f $excl ]] || excl=/dev/null
  tar -C "$root/editions/$e/config" --exclude-from="$excl" -cf - . | tar -C config --no-same-owner -xf -
done
[[ -d $root/editions/$edition/config ]] && cp -r "$root/editions/$edition/config/." config/
# Hunter : outils absents de Debian, recompilés par tools/gulo-tools/construire (live-build installe chaque paquet donné).
if [[ " $edition ${EDITIONS:-} " == *" hunter "* ]]; then
  gt=${GULO_TOOLS:-/srv/gulos-work/gulo-tools/hunter}
  if [[ $paquet ]]; then :
  elif compgen -G "$gt/*.deb" > /dev/null; then mkdir -p config/packages.chroot && cp "$gt"/*.deb config/packages.chroot/
  else echo "Attention : $gt est vide, Hunter sera construit sans gulo-tools (tools/gulo-tools/construire)." >&2; fi
  # Domaines et espaces de l'arsenal, pour gulo arsenal et le menu : une seule source, les listes de paquets.
  mkdir -p config/includes.chroot/usr/share/gulos
  cat "$root/editions/hunter/config/package-lists/hunter.list.chroot" "$root/tools/gulo-tools/paquets" \
    > config/includes.chroot/usr/share/gulos/arsenal
  # Paquets demandés aussi par le bureau, ou par Den et Frenzy dans Master : retirer un domaine ne les emporte pas.
  autres=("${layers[@]}"); for e in ${EDITIONS:-}; do [[ $e == hunter ]] || autres+=("$root/editions/$e/config"); done
  for src in "${autres[@]}"; do [[ ! -d $src/package-lists ]] || cat "$src"/package-lists/*.list.chroot; done |
    sed 's/#.*//' | tr -s ' \t' '\n' | sort -u > config/includes.chroot/usr/share/gulos/arsenal-garde
  printf '  - source: "/run/live/medium/live/arsenal.squashfs"\n    sourcefs: "squashfs"\n    destination: ""\n' \
    >> config/includes.chroot/etc/calamares/modules/unpackfs.conf
  # Installateur : page « Outils », un élément par domaine, tous cochés ; gulosdomaines retire ceux qui sont décochés.
  python3 - config/includes.chroot << 'EOF'
import json, sys
c = sys.argv[1]
espaces, vus = {"labo": "Labo", "attaque": "Attaque", "enquete": "Enquête"}, {}
for l in open(c + "/usr/share/gulos/arsenal", encoding="utf-8"):
    p = [x.strip() for x in l[3:].split("|")] if l.startswith("#@ ") else []
    if len(p) == 3 and p[0].split()[1] in espaces:
        ident, esp = p[0].split()
        nom, _, detail = p[1].partition(" : ")
        vus.setdefault(esp, []).append({"name": nom, "description": detail, "selected": True, "packages": [ident]})
groupes = [{"name": "page", "hidden": True, "selected": True, "packages": ["page"]}] + [
    {"name": espaces[e], "description": "", "selected": True, "expanded": True, "subgroups": vus[e]} for e in espaces]
# JSON : du YAML valable
json.dump({"groupsUrl": "local", "required": False, "groups": groupes, "label": {
    "sidebar": "Tools", "sidebar[fr]": "Outils", "title": "Tools to keep: untick a field to leave it out",
    "title[fr]": "Outils à garder : décocher un domaine pour ne pas l'installer"}},
    open(c + "/etc/calamares/modules/netinstall-domaines.conf", "w", encoding="utf-8"), ensure_ascii=False, indent=1)
json.dump({"domaines": [d["packages"][0] for e in espaces for d in vus[e]]},
    open(c + "/etc/calamares/modules/gulosdomaines.conf", "w", encoding="utf-8"))
s = open(c + "/etc/calamares/settings.conf", encoding="utf-8").read()
for o, n in (("instances:\n", "instances:\n  - id: domaines\n    module: netinstall\n    config: netinstall-domaines.conf\n"),
             ("partition, users, summary", "partition, users, netinstall@domaines, summary"),
             ("      - packages\n", "      - gulosdomaines\n      - packages\n")):
    assert s.count(o) == 1, o
    s = s.replace(o, n)
open(c + "/etc/calamares/settings.conf", "w", encoding="utf-8").write(s)
EOF
fi

# Ghost : images de Whonix préparées par tools/ghost-images, dans leur propre SquashFS, que l'installateur copie.
if [[ $edition == ghost && ! $paquet ]]; then
  gi=${GHOST_IMAGES:-/srv/gulos-work/ghost-images}
  if [[ -d $gi ]]; then
    [[ $gi.$zstd.squashfs -nt $gi ]] || { rm -f "$gi.neuf" # interrompu, il ne doit pas servir à la construction suivante
      mksquashfs "$gi" "$gi.neuf" -comp zstd -Xcompression-level "$zstd" -b 256K -no-progress > /dev/null; mv "$gi.neuf" "$gi.$zstd.squashfs"; }
    mkdir -p config/includes.binary/live && cp "$gi.$zstd.squashfs" config/includes.binary/live/whonix.squashfs
    echo filesystem.squashfs > config/includes.binary/live/filesystem.module
    c=config/includes.chroot/etc/calamares/settings.conf
    sed -i -e 's/^instances:$/&\n  - id: whonix\n    module: shellprocess\n    config: shellprocess-whonix.conf/' -e 's/^      - unpackfs$/&\n      - shellprocess@whonix/' "$c"
    [[ $(grep -c whonix "$c") == 3 ]]
  else echo "Attention : $gi absent, Ghost sera construit sans les images de Whonix (tools/ghost-images)." >&2; fi
fi

ed_brand="$root/branding"
[[ -d $root/branding/editions/$edition ]] && ed_brand="$root/branding/editions/$edition"
theme_conf="$ed_brand/theme.conf"
[[ -f $theme_conf ]] || theme_conf="$root/branding/theme.conf"
# shellcheck source=/dev/null
. "$theme_conf"

# Thème GRUB2 unifié (live ISO + système installé), avec surcharge d'accent par édition.
for grub_dest in config/bootloaders/grub-pc/live-theme config/includes.chroot/boot/grub/themes/gulos; do
  mkdir -p "$grub_dest"
  cp -r "$root/branding/grub/theme/." "$grub_dest/"
  if [[ -d $ed_brand/grub ]]; then
    cp -r "$ed_brand/grub/." "$grub_dest/"
  fi
  # Le système installé utilise la classe « gulos » : même icône que l'édition.
  cp "$grub_dest/icons/gulos-$edition.png" "$grub_dest/icons/gulos.png"
  cp "$root/branding/grub/theme/theme.txt.in" "$grub_dest/theme.txt"
  rm -f "$grub_dest/theme.txt.in"
done

# GNOME n'a ici que Wayland, qui ne s'ouvre pas sans pilote graphique : Ghost n'a pas d'« Affichage minimal ».
[[ $edition != ghost ]] || sed -i '/Affichage minimal/,/^}/d' config/bootloaders/grub-pc/grub.cfg

# Burrow, sans bureau : installateur parlé. Un son annonce le menu ; « p » (parlé) ou « r » (anglais) le lance ; « s » est
# l'affichage minimal, « v » et « e » sont pris par GRUB.
if [[ $edition == burrow ]]; then
  { echo 'play 600 440 1 660 1'
    while IFS='|' read -r titre touche langue; do
      printf 'menuentry "@GULOS_NAME@ - %s" --class gulos-@GULOS_EDITION@ --class gulos --hotkey=%s {\n\tlinux\t@KERNEL_LIVE@ @APPEND_LIVE@ %s gulos.voix\n\tinitrd\t@INITRD_LIVE@\n}\n' \
        "$titre" "$touche" "$langue"
    done << 'EOF'
Français, avec la voix|p|locales=fr_FR.UTF-8 keyboard-layouts=fr timezone=Europe/Paris
English, screen reader|r|locales=en_US.UTF-8 keyboard-layouts=us
EOF
  } >> config/bootloaders/grub-pc/grub.cfg
fi

inc=(config/includes.chroot config/includes.chroot_before_packages config/hooks/normal)
find "${inc[@]}" -type d -exec chmod 755 {} +
find "${inc[@]}" -type f | while IFS= read -r f; do
  if [[ $(head -c 2 "$f" | tr -d '\0') == '#!' ]]; then chmod 755 "$f"; else chmod 644 "$f"; fi
done
grep -rlIZ '@GULOS_' config/includes.chroot config/bootloaders |
  xargs -0 sed -i -e "s|@GULOS_NAME@|$NAME|g" -e "s|@GULOS_VERSION@|$version|g" -e "s|@GULOS_EDITION@|$edition|g" \
    -e "s|@GULOS_EFI_ID@|$EFI_ID|g" -e "s|@GULOS_GRUB_NAME@|$GRUB_NAME|g" \
    -e "s|@GULOS_ACCENT@|$ACCENT|g" -e "s|@GULOS_TAGLINE@|$TAGLINE|g"

share=config/includes.chroot/usr/share/gulos
logo_svg="$ed_brand/logo.svg"; [[ -f $logo_svg ]] || logo_svg="$root/branding/logo.svg"
wp_svg="$ed_brand/wallpaper.svg"; [[ -f $wp_svg ]] || wp_svg="$root/branding/wallpaper.svg"
rsvg-convert -w 512 -h 512 "$logo_svg" -o "$share/logo.png"
rsvg-convert -w 96 -h 96 "$logo_svg" -o "$share/watermark.png"
rsvg-convert -w 1920 -h 1080 "$wp_svg" -o "$share/wallpaper.png"
cp "$wp_svg" "$share/wallpaper.svg"
cp "$theme_conf" "$share/theme.conf"
cp "$ed_brand/wallpaper-sans-logo.jpg" "$share/wallpaper-sans-logo.jpg"
wp_dir="$ed_brand/wallpapers"; [[ -d $wp_dir ]] || wp_dir="$root/branding/editions/base/wallpapers"
if [[ -d $wp_dir ]]; then
  mkdir -p "$share/wallpapers"
  cp "$wp_dir/"*.jpg "$share/wallpapers/"
fi
if [[ -f $ed_brand/grub-bg-800x600.png ]]; then
  cp "$ed_brand/grub-bg-800x600.png" config/bootloaders/grub-pc/splash.png
else
  rsvg-convert -w 800 -h 600 "$wp_svg" -o config/bootloaders/grub-pc/splash.png
fi
cp config/bootloaders/grub-pc/splash.png "$share/grub.png"
cp "$ed_brand/icon.png" "$share/icone.png"
cp "$root/packages/catalogue.yaml" "$share/"
cp -r "$root/packages/outils" "$share/" # versions et sommes des outils Python téléchargés chez l'éditeur
[[ ! -f $root/editions/$edition/accueil.yaml ]] || cp "$root/editions/$edition/accueil.yaml" "$share/"
cp "$share/logo.png" "$share/icone.png" config/includes.chroot/etc/calamares/branding/gulos/

# Les fichiers de GulOS dans un paquet, que le dépôt de GulOS met à jour ; le crochet 9890-paquet l'installe dans l'image.
"$root/tools/paquet-gulos" config/includes.chroot "$edition" .
if [[ $paquet ]]; then cp gulos-"$edition"_*.deb "$root/out/"; echo "Paquet : $root/out/$(ls gulos-"$edition"_*.deb)"; exit 0; fi
mkdir -p config/includes.chroot/var/cache/gulos && mv gulos-"$edition"_*.deb config/includes.chroot/var/cache/gulos/

# Hunter et Master : l'arsenal dans un second SquashFS, pour qu'aucun fichier de l'ISO n'atteigne 4 Gio (clés en FAT32). Les
# deux ne partagent aucun fichier : live-boot les empile et l'installateur les déroule l'un après l'autre.
separer_arsenal() {
  [[ -f chroot/usr/share/gulos/arsenal ]] || return 0
  local p f lot=()
  mapfile -t lot < <(comm -12 <(grep -v '^#' chroot/usr/share/gulos/arsenal | tr -s ' \t' '\n' | sort -u) \
    <(dpkg-query --admindir=chroot/var/lib/dpkg -W -f '${Package}\n' | sort -u))
  # Leurs dépendances aussi : tout ce qui partirait avec eux.
  mapfile -t lot < <({ printf '%s\n' "${lot[@]}"; chroot chroot apt-get -s --auto-remove remove "${lot[@]}" |
    awk '/^Remv/ { print $2 }'; } | sort -u)
  for p in "${lot[@]}"; do for f in chroot/var/lib/dpkg/info/"$p"{,:amd64}.list; do [[ ! -f $f ]] || cat "$f"; done; done |
    sed -n 's|^/\(usr/.*\)|\1|p; s|^/\(opt/.*\)|\1|p' | sort -u | while IFS= read -r f; do
      if [[ -L chroot/$f || -f chroot/$f ]]; then printf '%s\n' "$f"; fi; done > arsenal.fichiers
  mkdir arsenal config/includes.binary/live -p
  # Les dossiers traversés gardent leurs droits : l'installateur les repose après ceux du système.
  { awk -F/ '{ d = $1; for (i = 2; i <= NF; i++) { print d; d = d "/" $i } }' arsenal.fichiers | sort -u; cat arsenal.fichiers; } |
    tar -C chroot --xattrs --xattrs-include='*' --no-recursion --verbatim-files-from -T - -cf - | tar -C arsenal --xattrs --xattrs-include='*' -xpf -
  (cd chroot && xargs -d '\n' rm -f --) < arsenal.fichiers
  chown --reference=chroot arsenal; chmod --reference=chroot arsenal
  mksquashfs arsenal config/includes.binary/live/arsenal.squashfs -comp zstd -Xcompression-level "$zstd" -b 1M -xattrs -no-progress
  printf 'filesystem.squashfs\narsenal.squashfs\n' > config/includes.binary/live/filesystem.module
}

export -f separer_arsenal; export zstd # bash à part : « set -e » n'agit pas dans une condition

echo "Construction de $NAME $version ; journal : $work/build.log"
if ! { lb bootstrap && lb chroot && bash -euo pipefail -c separer_arsenal && lb installer && lb binary && lb source; } > build.log 2>&1; then
  tail -n 40 build.log >&2
  exit 1
fi

"$root/tools/check-image.sh" chroot "$kernel"

# Clés en FAT32 (Rufus…) : aucun fichier de 4 Gio ou plus.
gros=$(find binary/live -size +4194303k)
[[ -z $gros ]] || { echo "ECHEC fichier de 4 Gio ou plus dans l'ISO : $gros" >&2; exit 1; }

iso="gulos-$edition-$version-$kernel-amd64.iso"
mv "gulos-$edition-amd64.hybrid.iso" "$iso"
sha256sum "$iso" > "$iso.sha256"
# Inventaire complet, pour relire ce que contient l'ISO.
dpkg-query --admindir=chroot/var/lib/dpkg -W -f '${Package}\t${Version}\t${Installed-Size}\n' > "${iso%.iso}.paquets.tsv"
cp "$iso" "$iso.sha256" "${iso%.iso}.paquets.tsv" "$root/out/"
echo "ISO : $root/out/$iso ($(du -h "$iso" | cut -f1))"
