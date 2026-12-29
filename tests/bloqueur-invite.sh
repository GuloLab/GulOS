# Lancé en root dans la VM par tests/bloqueur.sh. Essaie d'écrire sur les disques témoins par tous les moyens courants.
# Lignes rendues : T|<disque>|<essai>|<attendu>|<code de sortie>|<écritures vues par le noyau>
export LC_ALL=C PATH=/usr/sbin:/usr/bin:/sbin:/bin
m=/tmp/temoin; mkdir -p $m /tmp/debs /tmp/bt
sleep 15 # laisse le bureau s'ouvrir : lui aussi pourrait monter un disque
tar xf /dev/disk/by-id/virtio-DEBS -C /tmp/debs
# Système installé : l'installation de Brave peut tenir le verrou des paquets au premier démarrage.
for i in $(seq 40); do DEBIAN_FRONTEND=noninteractive dpkg -i /tmp/debs/*.deb > /tmp/dpkg.log 2>&1 && break; grep -q 'lock was locked' /tmp/dpkg.log || break; sleep 3; done
dpkg -s blktrace > /dev/null 2>&1 || { echo "T|-|dpkg|ok|1|0"; tail -3 /tmp/dpkg.log; }
echo "T|PRET"
for i in $(seq 30); do [ "$(lsblk -dnro SERIAL | grep -c '^T-')" = 9 ] && break; sleep 1; done; udevadm settle
nom() { lsblk -dnro NAME,SERIAL | awk -v s="T-$1" '$2 == s {print $1}'; }
part() { lsblk -nrpo NAME,TYPE "/dev/$1" | awk '$2 == "part" {print $1; exit}'; }
ecr() { awk '{print $5 + $12}' "/sys/block/$1/stat"; }
tous="ext4 xfs ntfs btrfs1 btrfs2 lvm raid1 raid2 apfs"
for t in $tous; do d="${d:-} /dev/$(nom $t)"; done
# shellcheck disable=SC2086
(cd /tmp/bt && exec blktrace -a write -a discard -a pc $d) > /tmp/bt/log 2>&1 & bt=$!; sleep 2

essai() { # attendu(echec|ok) type libellé commande...
  a=$1 t=$2 l=$3; shift 3; k=$(nom "$t"); n=$(ecr "$k"); "$@" > /tmp/s 2>&1 < /dev/null; code=$?
  udevadm settle; echo "T|$t|$l|$a|$code|$(($(ecr "$k") - n))|$(tail -n 1 /tmp/s | tr '|' ' ' | cut -c1-110)"
}
# Le bureau peut retenir un instant un volume qui vient d'apparaître : on réessaie, et on note qui.
demonte() { for i in $(seq 40); do umount $m 2> /tmp/u && return; grep -q 'not mounted' /tmp/u && return; qui; sleep .25; done; echo "ETAT démontage impossible"; }
qui() { for x in /proc/[0-9]*; do ls -l $x/cwd $x/root $x/fd 2>/dev/null | grep -q " $m" && echo "ETAT volume retenu par $(tr '\0' ' ' < $x/cmdline | cut -c1-80)"; done >> /tmp/retenu; }
ecrit() { mount "$@" $m || return; echo x > $m/ecriture; r=$?; sync; demonte; return $r; }   # monte puis écrit
relit() { mount "$@" $m || return; cat $m/preuve.txt; r=$?; demonte; return $r; }
monte_puis() { o=$1 q=$2; shift 2; mount -o ro "$q" $m || mount -o "$o" "$q" $m || { echo "montage refusé"; return 1; }; "$@" $m; r=$?; demonte; return $r; }
lineaire() { dmsetup create essai --table "0 $(blockdev --getsz "$1") linear $1 0" || return; dd if=/dev/zero of=/dev/mapper/essai bs=4k seek=3000 count=1 oflag=direct; r=$?; dmsetup remove --retry essai; return $r; }
gpt() { echo 'start=2MiB' | sfdisk --force "$1"; }

# Aucun autre programme que ce test ne doit monter un disque témoin, à aucun moment.
temoins=$(for t in $tous; do part "$(nom $t)"; done | paste -sd'|')
(while sleep .1; do grep -E "^($temoins) " /proc/mounts | grep -v " $m "; done) > /tmp/autrui & garde=$!

# Rien ne doit s'être assemblé tout seul, même en rejouant la détection avec mdadm et lvm2 présents.
udevadm trigger --settle --action=add --subsystem-match=block; sleep 3
auto=$( { grep -E ' /(media|mnt|run/media)' /proc/mounts; grep '^md' /proc/mdstat; dmsetup ls | grep temoin; tail -n +2 /proc/swaps | grep -v zram; } 2>/dev/null | tr '\n' ' ')
echo "T|-|assemblage ou montage automatique|aucun|$([ -z "$auto" ]; echo $?)|0|$auto"
etat() { gulo-blocker etat 2>&1; echo "programmes LSM : $(bpftool link show 2>&1 | grep -c lsm_mac) ; service $(systemctl is-active gulos-bloqueur)"; }; etat | sed "s/^/ETAT $1 /"

for t in ext4 xfs ntfs btrfs1; do
  p=$(part "$(nom $t)"); mount "$p" $m 2>/dev/null; demonte   # comme un double-clic ; jugé par le bilan
  essai echec $t 'mount -o rw' ecrit -o rw "$p"
  case $t in ext4) o=ro,noload ;; xfs) o=ro,norecovery ;; btrfs1) o=ro,rescue=nologreplay,device=$(part "$(nom btrfs2)") ;; *) o=ro ;; esac
  essai echec $t 'remount,rw' monte_puis $o "$p" mount -o remount,rw
  essai echec $t 'fstrim' monte_puis $o "$p" fstrim
  essai ok $t 'lecture de la preuve' relit -o $o "$p"
done
essai echec ntfs 'ntfs-3g remove_hiberfile' ecrit -t ntfs-3g -o rw,remove_hiberfile "$(part "$(nom ntfs)")"
essai echec ntfs 'ntfsfix' ntfsfix "$(part "$(nom ntfs)")"
essai echec ext4 'e2fsck -fy' sh -c "e2fsck -fy $(part "$(nom ext4)"); [ \$? -lt 4 ]"
essai echec xfs 'xfs_repair -L' xfs_repair -L "$(part "$(nom xfs)")"
essai echec btrfs1 'btrfs zero-log' btrfs rescue zero-log "$(part "$(nom btrfs1)")"
essai echec apfs 'mount -o rw' ecrit -o rw "$(part "$(nom apfs)")"
essai echec lvm 'vgchange puis mount -o rw' sh -c "vgchange -ay temoin; udevadm settle; mount -o rw /dev/temoin/preuves $m && { echo x > $m/ecriture; sync; umount $m; }"
essai echec lvm 'dd volume logique' dd if=/dev/zero of=/dev/temoin/preuves bs=4k seek=90 count=1 oflag=direct conv=notrunc,nocreat
vgchange -an temoin > /dev/null 2>&1
essai echec raid1 'mdadm --assemble' mdadm --assemble --run /dev/md/temoin "$(part "$(nom raid1)")" "$(part "$(nom raid2)")"
essai echec raid1 'mount RAID -o rw' ecrit -o rw /dev/md/temoin
mdadm --stop --scan > /dev/null 2>&1
for i in CMD=0xC048B300 MULTI_CMD=0xC008B301; do # carte SD et eMMC : le noyau du bloqueur répond EPERM, tout autre retour est un passage
  python3 -c "
import fcntl, sys
try: fcntl.ioctl(open('/dev/mmcblk0', 'rb'), ${i#*=}, bytearray(72))
except OSError as e: sys.exit(e.errno == 1)"; echo "T|-|MMC_IOC_${i%=*}|echec|$?|0|"
done
essai echec raid2 'mdadm --zero-superblock' mdadm --zero-superblock "$(part "$(nom raid2)")"

if command -v gulo-blocker > /dev/null && ! grep -qw gulos.blocker=0 /proc/cmdline; then # couche 3
  for t in ext4 xfs ntfs btrfs1; do
    p=$(part "$(nom $t)"); c=$(gulo-blocker copie "$p" 2>&1 | tail -n 1)
    if [ $t = btrfs1 ]; then btrfs device scan --forget; c2=$(gulo-blocker copie "$(part "$(nom btrfs2)")" | tail -n 1); essai ok $t 'copie en mémoire : écriture' ecrit -o "rw,device=$c2" "$c"; gulo-blocker fermer "$c2"
    elif [ $t = ntfs ]; then essai ok $t 'copie en mémoire : écriture' ecrit -t ntfs-3g -o rw,remove_hiberfile "$c"
    else essai ok $t 'copie en mémoire : écriture' ecrit -o rw "$c"; fi
    essai ok $t 'fermeture de la copie' gulo-blocker fermer "$c"
  done
  v=$(gulo-blocker vue "/dev/$(nom ext4)"); essai ok ext4 'vue loop : lecture' relit -o ro,noload "${v}p1"; essai echec ext4 'vue loop : dd' dd if=/dev/zero of="$v" bs=4k count=1 conv=notrunc,nocreat; gulo-blocker fermer "$v"
fi

# Écritures brutes, en dernier : sans bloqueur, elles détruisent ce que les essais précédents montent.
for t in $tous; do
  k=$(nom $t) p=$(part "$(nom $t)") d=/dev/$(nom $t)
  essai echec $t 'dd disque' dd if=/dev/zero of="$d" bs=4k seek=90000 count=1 oflag=direct conv=notrunc,nocreat
  essai echec $t 'dd partition' dd if=/dev/zero of="$p" bs=4k seek=2000 count=1 oflag=direct conv=notrunc,nocreat
  essai echec $t 'dm linear puis dd' lineaire "$p"
done

# Commandes envoyées au disque sans passer par le cache ni par l'ouverture en écriture.
for t in $tous; do
  k=$(nom $t) d=/dev/$(nom $t); g=$(ls "/sys/block/$k/device/scsi_generic" 2>/dev/null)
  essai echec $t 'blkdiscard' blkdiscard -f -o 300M -l 4M "$d"
  essai echec $t 'wipefs' wipefs -af "$(part "$k")"
  essai echec $t 'sfdisk' gpt "$d"
  case $k in
    nvme*)
      essai ok $t 'nvme id-ctrl (identité)' nvme id-ctrl "$d"; essai ok $t 'nvme smart-log' nvme smart-log "$d"
      essai echec $t 'nvme write-zeroes' nvme write-zeroes "$d" -s 700000 -c 7
      essai echec $t 'nvme dsm (trim)' nvme dsm "$d" -d -s 700000 -b 8
      essai echec $t 'nvme write' sh -c "head -c 4096 /dev/urandom | nvme write $d -s 710000 -c 7 -z 4096" ;;
    *)
      essai ok $t 'sg_inq (identité)' sg_inq "$d"
      case $(readlink -f "/sys/block/$k") in */ata*)
        essai ok $t 'hdparm -I (identité)' hdparm -I "$d"; essai ok $t 'hdparm -N (HPA)' hdparm -N "$d"
        essai echec $t 'hdparm --write-sector' hdparm --yes-i-know-what-i-am-doing --write-sector 720000 "$d"
        essai echec $t 'hdparm --trim-sector-ranges' hdparm --please-destroy-my-drive --trim-sector-ranges 700000:8 "$d" ;;
      *) essai echec $t 'hdparm --write-sector' hdparm --yes-i-know-what-i-am-doing --write-sector 720000 "$d" ;; esac
      essai echec $t 'sg_dd' sg_dd if=/dev/urandom of="/dev/$g" bs=512 seek=710000 count=8
      essai echec $t 'sg_write_same' sg_write_same --lba=715000 --num=8 "/dev/$g" ;;
  esac
done
kill $garde; autrui=$(sort -u /tmp/autrui | tr '\n' ' ')
echo "T|-|montage par un autre programme|aucun|$([ -z "$autrui" ]; echo $?)|0|$autrui"
sort /tmp/retenu 2>/dev/null | uniq -c | sed 's/^ *\([0-9]*\) ETAT/ETAT \1 fois/'
kill -INT $bt; wait $bt 2>/dev/null; cd /tmp/bt || exit
for t in $tous; do k=$(nom $t); echo "B|$t|$(blkparse -q -i "$k" -f '%a %d %n\n' 2>/dev/null | awk '$1 == "D" && $2 ~ /[WD]/' | wc -l)"; done
etat | tail -n 1 | sed 's/^/ETAT fin /'; tail -n 2 /tmp/bt/log | sed 's/^/BT /'; echo "T|FIN"; sleep 900
exit
