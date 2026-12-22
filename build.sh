#!/usr/bin/env bash
# Construit l'ISO d'une édition : ./build.sh <edition> [debian|ubuntu]
# Le second argument choisit le noyau (kernels/) ; debian par défaut.
# GULOS_WORK : dossier de construction (défaut : /srv/gulos-work), sur ext4, btrfs ou xfs.
# GULOS_MIRROR : miroir Debian utilisé pendant la construction seulement.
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
"$root/tools/check-env.sh"
[[ $EUID -eq 0 ]] || exec sudo GULOS_WORK="$GULOS_WORK" GULOS_MIRROR="$mirror" GULOS_ESSAI="${GULOS_ESSAI:-}" GULOS_BUREAU="${GULOS_BUREAU:-}" "$root/build.sh" "$edition" "$kernel"

version=$(tr -d '[:space:]' < "$root/VERSION")
work=$GULOS_WORK/$edition-$kernel
mkdir -p "$work" "$root/out"
# Hors de $work : live-build y utilise déjà son propre fichier .lock.
exec 9> "$work.lock"
flock -n 9 || { echo "Une construction de $edition est déjà en cours." >&2; exit 1; }
cd "$work"

# Le cache de paquets est conservé d'une construction à l'autre.
[[ -d config ]] && lb clean
rm -rf config auto

lb config \
  --mode debian --distribution trixie --architectures amd64 \
  --archive-areas "main contrib non-free-firmware" \
  --security true --updates true --backports true \
  --mirror-bootstrap "$mirror" --mirror-chroot "$mirror" \
  --mirror-binary http://deb.debian.org/debian/ \
  --linux-packages linux-image --linux-flavours "$FLAVOUR" \
  --firmware-chroot false --firmware-binary false \
  --binary-images iso-hybrid --bootloaders "grub-pc,grub-efi" \
  --uefi-secure-boot enable --memtest memtest86+ \
  --debian-installer none --apt-recommends false \
  --apt-options "--yes -o Acquire::Retries=5 -o Acquire::http::Pipeline-Depth=0" \
  --chroot-squashfs-compression-type zstd --chroot-squashfs-compression-level "$zstd" \
  --iso-application "$NAME" --iso-publisher "GulOS" \
  --iso-volume "GULOS_${edition^^}" --image-name "gulos-$edition" \
  --bootappend-live "boot=live components quiet splash username=gulo hostname=gulos"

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
  if compgen -G "$gt/*.deb" > /dev/null; then mkdir -p config/packages.chroot && cp "$gt"/*.deb config/packages.chroot/
  else echo "Attention : $gt est vide, Hunter sera construit sans gulo-tools (tools/gulo-tools/construire)." >&2; fi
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

echo "Construction de $NAME $version ; journal : $work/build.log"
if ! lb build > build.log 2>&1; then
  tail -n 40 build.log >&2
  exit 1
fi

"$root/tools/check-image.sh" chroot "$kernel"

iso="gulos-$edition-$version-$kernel-amd64.iso"
mv "gulos-$edition-amd64.hybrid.iso" "$iso"
sha256sum "$iso" > "$iso.sha256"
# Inventaire complet, pour relire ce que contient l'ISO.
dpkg-query --admindir=chroot/var/lib/dpkg -W -f '${Package}\t${Version}\t${Installed-Size}\n' > "${iso%.iso}.paquets.tsv"
cp "$iso" "$iso.sha256" "${iso%.iso}.paquets.tsv" "$root/out/"
echo "ISO : $root/out/$iso ($(du -h "$iso" | cut -f1))"
