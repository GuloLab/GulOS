#!/usr/bin/env bash
# Test bloquant de gulo-case, sur un Hunter installé :
#   editions/hunter/tests/case.sh <disque.qcow2>        PHRASE=<phrase LUKS du système> s'il est chiffré
# Le disque n'est jamais modifié : une couche qcow2 est posée dessus. Trois disques témoins SATA, créés ici :
#   T-SAIN    64 Mo de données connues ;  T-ABIME  le même, dont un secteur renvoie une erreur de lecture (blkdebug)
# La preuve vient de l'extérieur de la VM : l'empreinte inscrite par gulo-case doit être celle du fichier témoin,
# calculée par l'hôte. Réussi si les acquisitions brute et E01 donnent cette empreinte, si le secteur illisible est
# noté sans arrêter l'acquisition, si HPA et DCO sont relevés, si le journal est chaîné, en ajout seul, et qu'une
# retouche est détectée, si un dossier tient sur un disque branché (« --sur ») et s'y retrouve, si un dossier reçu d'un tiers ne fait rien exécuter, si les preuves sont immuables, si le rapport HTML et PDF porte les empreintes, et si les
# témoins n'ont reçu aucune écriture.
set -uo pipefail
cd "$(dirname "$0")/../../.." || exit
src=$(readlink -f "${1:?disque.qcow2}")
W=${GULOS_WORK:-/srv/gulos-work}; n=hunter-case; d=$W/vm-$n; export GULOS_WORK=$W
mkdir -p "$d"; rm -f "$d/disk.qcow2" "$d/vars"
[[ -z ${COUCHE:-} ]] || tar -C "$COUCHE" -czf "$d/couche.tgz" . # COUCHE=<includes.chroot> : ces fichiers remplacent ceux de l'ISO
# Destination de « --sur » : un disque ext4 de 4 Go, creux, et un disque FAT32
rm -f "$d"/{dest,fat}.img; truncate -s 4G "$d/dest.img"; mkfs.ext4 -q -E root_owner=1000:1000 "$d/dest.img"; truncate -s 64M "$d/fat.img"; mkfs.vfat "$d/fat.img" > /dev/null
qemu-img create -q -f qcow2 -F qcow2 -b "$src" "$d/disk.qcow2"
# Données aléatoires sans système de fichiers : mkfs efface (discard) presque tout, et un secteur nul ne prouverait rien.
head -c 64M /dev/urandom > "$d/sain.img"; cp "$d/sain.img" "$d/abime.img"
# Secteur 4096 (2 Mo) illisible, à chaque lecture
printf '[inject-error]\nevent = "read_aio"\nerrno = "5"\nsector = "4096"\nonce = "off"\n' > "$d/blkdebug.conf"
sain=$(sha256sum < "$d/sain.img" | cut -c1-64) abime=$(sha256sum < "$d/abime.img" | cut -c1-64)

canal='[Unit]
Description=Canal du test
DefaultDependencies=no
Requires=dev-virtio\x2dports-gulos.cmd.device
After=dev-virtio\x2dports-gulos.cmd.device
[Service]
ExecStart=/bin/bash -c "exec 3<>/dev/virtio-ports/gulos.cmd; while :; do while read -r l <&3; do bash -c \"$$l\" >&3 2>&1 </dev/null; echo @@FIN $$? >&3; done; sleep 1; done"
'
cred() { echo "value=io.systemd.credential.binary:$1=$(printf %s "$2" | base64 -w0)"; }
cmd() { # commande root dans la VM ; sa sortie, jusqu'à @@FIN <code> compris, ou rien après le délai
  local l vu='' k=$BASHPID-$RANDOM # marque de cette commande : ce qui la précède répond, trop tard, à une autre
  coproc C { timeout "${2:-60}" socat - "unix-connect:$d/cmd" 2>/dev/null; }
  printf 'echo @@DEBUT %s; %s\n' "$k" "$1" >&"${C[1]}"
  while IFS= read -r l <&"${C[0]}"; do
    [[ $l == "@@DEBUT $k" ]] && { vu=1; continue; }
    [[ $vu ]] || continue
    printf '%s\n' "$l"; [[ $l == @@FIN* ]] && break
  done
  kill "${C_PID:-}" 2>/dev/null; wait "${C_PID:-}" 2>/dev/null; true
}
ok=0
verdict() { if [[ $2 == "$3" ]]; then echo "  OK     $1"; else echo "  ECHEC  $1 (attendu $3, obtenu ${2:-rien})"; ok=1; fi; }
cas() { cmd "cd /root; export SUDO_USER=test LANG=fr_FR.UTF-8; $1" "${2:-60}"; } # gulo-case comme si le compte test l'avait lancé par sudo

VM_PLUS="-m 4096 -device ich9-ahci,id=a0
  -drive if=none,id=ts,format=raw,file=$d/sain.img -device ide-hd,bus=a0.0,drive=ts,serial=T-SAIN
  -drive if=none,id=ta,format=raw,file=blkdebug:$d/blkdebug.conf:$d/abime.img -device ide-hd,bus=a0.1,drive=ta,serial=T-ABIME
  -drive if=none,id=td,format=raw,file=$d/dest.img -device ide-hd,bus=a0.2,drive=td,serial=T-DEST
  -drive if=none,id=tf,format=raw,file=$d/fat.img -device ide-hd,bus=a0.3,drive=tf,serial=T-FAT
  $([[ -z ${COUCHE:-} ]] || echo "-drive if=none,id=co,format=raw,readonly=on,file=$d/couche.tgz -device virtio-blk-pci,drive=co,serial=COUCHE")
  -device virtio-serial -chardev socket,id=c0,path=$d/cmd,server=on,wait=off -device virtserialport,chardev=c0,name=gulos.cmd
  -smbios type=11,$(cred systemd.extra-unit.gulos-canal.service "$canal"),$(cred systemd.unit-dropin.sysinit.target $'[Unit]\nWants=gulos-canal.service\n')" \
  bash tests/vm.sh start "$n"
[[ -z ${PHRASE:-} ]] || { sleep 35; bash tests/vm.sh act "$n" "t:$PHRASE" k:ret > /dev/null; }
for ((i = 0; i < 60; i++)); do sleep 5; cmd 'systemctl is-active multi-user.target' 3 | grep -qx active && break; done

[[ -z ${COUCHE:-} ]] || cmd 'tar -C / --no-same-owner --keep-directory-symlink -xzf /dev/disk/by-id/virtio-COUCHE' > /dev/null

dev() { cmd "readlink -f /dev/disk/by-id/ata-QEMU_HARDDISK_$1" | head -n 1; }
s=$(dev T-SAIN) a=$(dev T-ABIME)
echo "== gulo-case (témoins : $s, $a)"
verdict "témoins protégés par le bloqueur" "$(cmd "cat /sys/class/block/${s##*/}/ro /sys/class/block/${a##*/}/ro" | head -n 2 | tr -d '\n')" 11
cas "echo phrase-du-test | gulo-case nouvelle T1 --taille 1" > /dev/null
verdict "dossier chiffré créé et ouvert" "$(cmd 'cryptsetup status gulo-affaire-test-T1 | grep -c "type: *LUKS2"; findmnt -no TARGET /home/test/Affaires/T1' | head -n 2 | tr '\n' ' ')" "1 /home/test/Affaires/T1 "
verdict "horloge relevée à l'ouverture" "$(cmd "grep -c \"contrôle de l'horloge.*fuseau=.*ecart_rtc=\" /home/test/Affaires/T1/journal/journal.tsv" | head -n 1)" 1

cas "gulo-case acquerir T1 $s brut" 300 > /dev/null
verdict "image brute : empreinte de l'hôte" "$(cmd 'sed -n "s/^sha256_image=//p" /home/test/Affaires/T1/preuves/P001.empreintes' | head -n 1)" "$sain"
verdict "source relue par sha256sum : identique" "$(cmd 'grep -c "source relue=.* ; identiques" /home/test/Affaires/T1/journal/journal.tsv' | head -n 1)" 1
verdict "HPA relevée (SATA)" "$(cmd 'grep -c "HPA is \(enabled\|disabled\)" /home/test/Affaires/T1/preuves/P001.identite' | head -n 1)" 1
verdict "DCO interrogée" "$(cmd 'grep -c "== hdparm --dco-identify" /home/test/Affaires/T1/preuves/P001.identite' | head -n 1)" 1

cas "gulo-case acquerir T1 $s e01" 300 > /dev/null
verdict "image E01 : empreinte de l'hôte" "$(cmd 'sed -n "s/^sha256_image=//p" /home/test/Affaires/T1/preuves/P002.empreintes' | head -n 1)" "$sain"

verdict "image E01 : SHA-1 aussi" "$(cmd 'sed -n "s/^sha1_image=//p" /home/test/Affaires/T1/preuves/P002.empreintes' | head -n 1)" "$(sha1sum < "$d/sain.img" | cut -c1-40)"

cas "gulo-case acquerir T1 $a brut" 600 > /dev/null
verdict "secteur illisible : acquisition menée au bout" "$(cmd 'stat -c %s /home/test/Affaires/T1/preuves/P003.dd' | head -n 1)" $((64 * 1024 * 1024))
verdict "secteur illisible : noté" "$(cmd 'sed -n "s/^secteurs_illisibles=//p" /home/test/Affaires/T1/preuves/P003.empreintes' | head -n 1 | sed 's/^[1-9][0-9]*$/oui/')" oui
verdict "secteur illisible : remplacé par des zéros, le reste identique" \
  "$(cmd 'cmp -l /home/test/Affaires/T1/preuves/P003.dd /home/test/Affaires/T1/preuves/P001.dd | awk "\$2 == 0 && \$3 != 0 {z++} \$2 != 0 {a++} END {print (a + 0) \" \" (z > 0)}"' 120 | head -n 1)" "0 1"
cas "gulo-case acquerir T1 $a e01" 600 > /dev/null
verdict "secteur illisible, en E01 : acquisition menée au bout et notée" \
  "$(cmd 'sed -n "s/^secteurs_illisibles=//p" /home/test/Affaires/T1/preuves/P004.empreintes' | head -n 1 | sed 's/^[1-9][0-9]*$/oui/')" oui

cas "gulo-case lancer T1 md5sum ../preuves/P001.dd" > /dev/null
verdict "outil lancé : version et commande au journal" "$(cmd 'grep -c "lancement	coreutils [0-9].*	md5sum ../preuves/P001.dd" /home/test/Affaires/T1/journal/journal.tsv' | head -n 1)" 1
verdict "journal vérifié : chaîne intacte, preuves identiques" "$(cas 'gulo-case verifier T1' 600 | grep -c 'chaîne intacte\|empreinte identique')" 5
verdict "preuve immuable, même pour root" "$(cmd 'echo x >> /home/test/Affaires/T1/preuves/P001.dd || echo refusé' | grep -c refusé)" 1
verdict "journal en ajout seul, même pour root" "$(cmd ': > /home/test/Affaires/T1/journal/journal.tsv || echo refusé' | grep -c refusé)" 1

cas 'gulo-case rapport T1' 180 > /dev/null
verdict "rapport HTML : empreintes et chaîne de possession" "$(cmd "grep -c '$sain\|Chaîne de possession' /home/test/Affaires/T1/exports/rapport-T1-*.html" | head -n 1 | sed 's/^[2-9]$/oui/')" oui
verdict "rapport PDF" "$(cmd 'head -c 4 /home/test/Affaires/T1/exports/rapport-T1-*.pdf; echo' | head -n 1)" "%PDF"

verdict "rapport : protection réelle du système, et de chaque disque lu" "$(cmd "grep -c 'Bloqueur de GulOS Hunter actif\|<td>oui</td>' /home/test/Affaires/T1/exports/rapport-T1-*.html" | head -n 1)" 5

# Dossier sur un disque branché
q=$(dev T-DEST) f=$(dev T-FAT)
cmd "mkdir -p /mnt/dest /mnt/ailleurs /mnt/fat; mount -o ro $q /mnt/dest; gulo-blocker deverrouiller T-FAT; mount $f /mnt/fat" > /dev/null
verdict "--sur un disque encore protégé : refusé, avec la marche à suivre" "$(cas 'echo p | gulo-case nouvelle S1 --sur /mnt/dest' | grep -c 'gulo-blocker deverrouiller')" 1
verdict "--sur un disque FAT32 : refusé" "$(cas 'echo p | gulo-case nouvelle S1 --sur /mnt/fat' | grep -c 'FAT32')" 1
verdict "--sur la mémoire vive : refusé" "$(cas 'echo p | gulo-case nouvelle S1 --sur /run' | grep -c 'mémoire vive')" 1
cmd "umount /mnt/dest; gulo-blocker deverrouiller T-DEST; mount $q /mnt/dest" > /dev/null
cmd 'runuser -u test -- ln -s /etc/piege /mnt/dest/S2.luks' > /dev/null
cas 'echo phrase-du-test | gulo-case nouvelle S2 --sur /mnt/dest' > /dev/null
verdict "--sur : un lien à la place du dossier n'est pas suivi par root" "$(cmd 'ls /etc/piege 2> /dev/null | wc -l' | head -n 1)" 0
cmd 'rm -f /mnt/dest/S2.luks /etc/piege /home/test/Affaires/S2.luks' > /dev/null
cas 'echo phrase-du-test | gulo-case nouvelle S1 --sur /mnt/dest' > /dev/null
verdict "--sur un disque déverrouillé : le dossier y est, à sa taille" "$(cmd 'stat -c "%s %U" /mnt/dest/S1.luks; readlink /home/test/Affaires/S1.luks' | head -n 2 | tr '\n' ' ')" "$((2 << 30)) test /mnt/dest/S1.luks "
cas "gulo-case acquerir S1 $s brut" 300 > /dev/null
verdict "image écrite sur ce disque : empreinte de l'hôte" "$(cmd 'sed -n "s/^sha256_image=//p" /home/test/Affaires/S1/preuves/P001.empreintes' | head -n 1)" "$sain"
cas 'gulo-case fermer S1' > /dev/null; cmd 'umount /mnt/dest' > /dev/null
verdict "disque débranché : dit, par la liste et à l'ouverture" "$(cas 'gulo-case liste; echo phrase-du-test | gulo-case ouvrir S1' | grep -c "S1  disque absent\|n'est pas là")" 2
cmd "mount $q /mnt/ailleurs" > /dev/null
verdict "disque monté ailleurs : rouvert, preuves identiques" "$(cas 'echo phrase-du-test | gulo-case ouvrir S1 --sur /mnt/ailleurs; gulo-case verifier S1' 120 | grep -c 'chaîne intacte\|empreinte identique')" 2
cas 'gulo-case fermer S1' > /dev/null; cmd 'umount /mnt/ailleurs /mnt/fat' > /dev/null

# Acquisition coupée en route : gardée, dite partielle, et la suivante prend un autre numéro.
cas 'echo phrase-du-test | gulo-case nouvelle T3 --taille 1' > /dev/null
cmd 'gulo-blocker verrouiller T-DEST' > /dev/null
verdict "acquisition coupée : dite" "$(cas "(sleep 2; pkill -KILL ewfacquire) & gulo-case acquerir T3 $q e01 2>&1" 300 | grep -c 'P001, partielle')" 1
cas "gulo-case acquerir T3 $s brut" 300 > /dev/null
verdict "suivante : autre numéro, la partielle intacte et immuable" "$(cmd 'cd /home/test/Affaires/T3/preuves; ls P001.partielle P002.empreintes; lsattr P001.partielle | cut -c5; ls P001.empreintes 2> /dev/null' | grep -v @@ | tr '\n' ' ')" "P001.partielle P002.empreintes i "
cas 'gulo-case rapport T3' 180 > /dev/null
verdict "rapport : la partielle y est, sans empreinte" "$(cmd 'grep -c "P001</td>.*PARTIELLE" /home/test/Affaires/T3/exports/rapport-T3-*.html' | head -n 1)" 1
cas 'gulo-case fermer T3' > /dev/null

# Dossier reçu d'un tiers : ses fichiers sont du texte, ses liens ne se suivent pas.
cas 'echo phrase-du-test | gulo-case nouvelle T2 --taille 1' > /dev/null
cmd 'cd /home/test/Affaires/T2/preuves; for c in preuve format octets date; do printf "%s=\$(touch /root/EXECUTE)\n" $c; done > P001.empreintes; cp P001.empreintes "<b>.empreintes"; printf "<i>1\t<i>2\t<i>3\t<i>4\t<i>5\t<i>6\t0\n" >> ../journal/journal.tsv' > /dev/null
verdict "dossier reçu : champs invalides signalés" "$(cas 'gulo-case verifier T2' | grep -c INVALIDE)" 2
cas 'gulo-case rapport T2' 180 > /dev/null
verdict "dossier reçu : aucune balise du journal dans le rapport" "$(cmd 'grep -c "<i>" /home/test/Affaires/T2/exports/rapport-T2-*.html' | head -n 1)" 0
verdict "dossier reçu : rapport écrit, rien d'exécuté" "$(cmd 'grep -c "empreintes invalide" /home/test/Affaires/T2/exports/rapport-T2-*.html; ls /root/EXECUTE 2>/dev/null' | grep -v @@ | tr '\n' ' ')" "2 "
# Le numéro qui suit P9223372036854775807 déborde : P-9223372036854775808
cmd 'cd /home/test/Affaires/T2/preuves; touch P9223372036854775807.x; ln -s /etc/piege2 P-9223372036854775808.identite' > /dev/null
verdict "dossier reçu : numéro de preuve qui déborde refusé, le lien n'est pas suivi" "$(cas "gulo-case acquerir T2 $s brut 2>&1" | grep -c 'numéro de preuve anormal') $(cmd 'ls /etc/piege2 2> /dev/null | wc -l' | head -n 1)" "1 0"
cmd 'cd /home/test/Affaires/T2; mv journal vrai; mkdir /root/cible; cp vrai/journal.tsv /root/cible; ln -s /root/cible journal; cd /; umount /home/test/Affaires/T2; cryptsetup close gulo-affaire-test-T2; sha256sum /root/cible/journal.tsv > /root/cible.sha' > /dev/null
verdict "dossier reçu : lien à la place du journal refusé" "$(cas 'echo phrase-du-test | gulo-case ouvrir T2' | grep -c "n'est pas ouvert")" 1
verdict "dossier reçu : refermé, cible du lien intacte" "$(cmd 'mountpoint -q /home/test/Affaires/T2 && echo monté; ls /dev/mapper | grep T2; sha256sum --quiet -c /root/cible.sha && echo intacte' | head -n 1)" intacte

cas 'gulo-case fermer T1' > /dev/null
verdict "dossier refermé" "$(cmd 'ls /dev/mapper/ | grep -c gulo-affaire; mountpoint -q /home/test/Affaires/T1 && echo monté' | head -n 1)" 0
verdict "phrase fausse refusée" "$(cas 'echo mauvaise | gulo-case ouvrir T1' | grep -c 'phrase refusée')" 1
cas 'echo phrase-du-test | gulo-case ouvrir T1' > /dev/null
cmd 'chattr -a /home/test/Affaires/T1/journal/journal.tsv; sed -i "2s/\ttest\t/\tTEST\t/" /home/test/Affaires/T1/journal/journal.tsv' > /dev/null
verdict "retouche du journal détectée" "$(cas 'gulo-case verifier T1' 600 | grep -c 'ROMPUE')" 1
cmd 'sync' > /dev/null

{ echo '{"execute":"qmp_capabilities"}{"execute":"query-blockstats"}'; sleep 1; } | socat - "unix-connect:$d/qmp" |
  jq -r 'select(.return | type == "array") | .return[] | select(.device == "ts" or .device == "ta") | .stats.wr_operations + .stats.unmap_operations' > "$d/ecritures"
bash tests/vm.sh stop "$n"; sleep 3
verdict "témoins : aucune écriture reçue" "$(awk '{s += $1} END {print NR == 2 ? s : "?"}' "$d/ecritures")" 0
verdict "témoins : empreintes inchangées" "$(sha256sum < "$d/sain.img" | cut -c1-64) $(sha256sum < "$d/abime.img" | cut -c1-64)" "$sain $abime"
echo "  $([[ $ok == 0 ]] && echo RÉUSSI || echo ÉCHEC)"
exit $ok
