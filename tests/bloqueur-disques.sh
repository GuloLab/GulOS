#!/usr/bin/env bash
# Crée les disques témoins du test bloquant, en fichiers : tests/bloqueur-disques.sh <dossier vide>. À lancer en root.
# Paquets : mdadm lvm2 xfsprogs btrfs-progs ntfs-3g apfsprogs fdisk. Aucun vrai disque n'est touché.
set -euo pipefail
D=${1:?dossier}; mkdir -p "$D"; [[ -z $(ls -A "$D") ]] || { echo "$D n'est pas vide" >&2; exit 1; }
m=$(mktemp -d); boucles=()
trap 'umount -q "$m" || true; for l in "${boucles[@]}"; do losetup -d "$l" 2>/dev/null || true; done; rmdir "$m"' EXIT

disque() { # nom ; $p reçoit sa partition
  truncate -s 400M "$D/$1.img"; echo 'start=1MiB' | sfdisk -q --label gpt "$D/$1.img"
  local l; l=$(losetup -Pf --show "$D/$1.img"); boucles+=("$l"); p=${l}p1
  udevadm settle; until [[ -b $p ]]; do sleep .1; done
}
remplir() { echo "pièce à conviction" > "$m/preuve.txt"; head -c 20M /dev/urandom > "$m/donnees.bin"; sync -f "$m"; }
salir() { # arrêt brutal du système de fichiers : le journal reste à rejouer
  for i in {1..50}; do echo "$i" > "$m/en-cours-$i"; done; xfs_io -x -c 'shutdown -f' "$m"; umount "$m"
}

disque ext4; mkfs.ext4 -q "$p"; mount "$p" "$m"; remplir; umount "$m"; mount "$p" "$m"; salir
dumpe2fs -h "$p" 2>/dev/null | grep -q needs_recovery || { echo "ext4 : journal propre" >&2; exit 1; }

disque xfs; mkfs.xfs -q "$p"; mount "$p" "$m"; remplir; umount "$m"; mount "$p" "$m"; salir
xfs_logprint -t "$p" 2>/dev/null | grep -q DIRTY || { echo "xfs : journal propre" >&2; exit 1; }

disque ntfs; mkntfs -qQ "$p"; echo "pièce à conviction" > "$D/t"; ntfscp -q "$p" "$D/t" preuve.txt
{ printf hibr; head -c 1M /dev/urandom; } > "$D/t"; ntfscp -q "$p" "$D/t" hiberfil.sys; rm "$D/t"

# Btrfs en miroir sur deux disques, copié pendant qu'il est monté : journal de fsync à rejouer.
disque btrfs1; a=$p; disque btrfs2; mkfs.btrfs -q -d raid1 -m raid1 "$a" "$p"; btrfs device scan "$a" "$p" > /dev/null
mount "$a" "$m"; remplir; sync; echo suite > "$m/apres"; xfs_io -c fsync "$m/apres"
for i in 1 2; do cp --sparse=always "$D/btrfs$i.img" "$D/btrfs$i.sale"; done
umount "$m"; btrfs device scan --forget "$a" "$p" || true
[[ $(btrfs inspect-internal dump-super "$a" | awk '/^log_root\t/ {print $2}') == 0 ]]

disque lvm; c="devices { filter=[\"a|^$p\$|\",\"r|.*|\"] use_devicesfile=0 } activation { udev_sync=0 udev_rules=0 } backup { backup=0 archive=0 }"
pvcreate -qq --config "$c" "$p"; vgcreate -qq --config "$c" temoin "$p"; lvcreate -qq -y --config "$c" -l 100%FREE -n preuves temoin
mkfs.ext4 -q /dev/temoin/preuves; mount /dev/temoin/preuves "$m"; remplir; umount "$m"; mount /dev/temoin/preuves "$m"; salir; vgchange -qq --config "$c" -an temoin

# RAID 1 dont un membre a manqué les dernières écritures.
disque raid1; a=$p; disque raid2; b=$p
mdadm -q --create /dev/md/temoin --run --homehost=any --level=1 --raid-devices=2 --metadata=1.2 --assume-clean "$a" "$b"
mkfs.ext4 -q /dev/md/temoin; mount /dev/md/temoin "$m"; remplir
mdadm -q /dev/md/temoin --fail "$b"; mdadm -q /dev/md/temoin --remove "$b"; head -c 5M /dev/urandom > "$m/desynchronise"; umount "$m"
mdadm -q --stop /dev/md/temoin
[[ $(mdadm -E "$a" | awk '/Events/ {print $3}') != $(mdadm -E "$b" | awk '/Events/ {print $3}') ]]

disque apfs; mkapfs "$p" > /dev/null

sync; for l in "${boucles[@]}"; do losetup -d "$l"; done; boucles=()
for i in 1 2; do mv "$D/btrfs$i.sale" "$D/btrfs$i.img"; done
l=$(losetup -rPf --show "$D/btrfs1.img"); until [[ -b ${l}p1 ]]; do sleep .1; done; r=$(btrfs inspect-internal dump-super "${l}p1" | awk '/^log_root\t/ {print $2}'); losetup -d "$l"
[[ $r != 0 ]] || { echo "btrfs : journal propre" >&2; exit 1; }
ls -s --block-size=M "$D"
