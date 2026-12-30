# Réparer GulOS

Pour un PC où GulOS est installé et ne démarre plus, ou dont on a perdu le mot de passe. Il faut une clé USB de Kit, Den ou Frenzy, et de
quoi noter. **Pas une clé Hunter :** elle interdit d'écrire sur les disques, exprès.

Commencez par le plus simple :

- **Le menu de démarrage s'affiche :** choisir « Revenir à un état précédent », puis un état d'avant la panne. Vos documents ne changent
  pas. (Disque en ext4 : ce menu n'existe pas.)
- **Un disque fait du bruit, disparaît ou donne des erreurs :** ne réparez rien, passez à [copier ses documents](#5-copier-ses-documents).

## 1. Ouvrir le système depuis la clé

Démarrer sur la clé, ouvrir un terminal et regarder les disques :

```bash
lsblk -o NAME,SIZE,FSTYPE,LABEL,MODEL
```

Repérer celui de GulOS à sa taille et à son modèle. Il porte une partition `vfat` (sauf sur un vieux PC sans UEFI), une partition `ext4`
d'environ 1 Go, `boot`, et une grande partition `btrfs`, ou `crypto_LUKS` si le disque est chiffré. Dans la suite, remplacer `sdX1`, `sdX2` et `sdX3` par ces trois
noms, dans cet ordre.

```bash
# Disque chiffré seulement : la phrase secrète est demandée
sudo cryptsetup open /dev/sdX3 gulos

# Le système : /dev/mapper/gulos si le disque est chiffré, /dev/sdX3 sinon (en ext4, enlever « -o subvol=@ »)
sudo mount -o subvol=@ /dev/mapper/gulos /mnt
sudo mount /dev/sdX2 /mnt/boot
sudo mount /dev/sdX1 /mnt/boot/efi        # seulement si la partition vfat existe
for d in dev proc sys run; do sudo mount --rbind /$d /mnt/$d; done

# Entrer dans le système installé
sudo chroot /mnt
```

Les commandes tapées ensuite agissent sur le système installé, jusqu'à `exit`. Pour finir : `exit`, puis redémarrer sans la clé.

## 2. Le PC ne trouve plus GulOS (GRUB effacé)

Après une installation de Windows, par exemple. Dans le système ouvert à l'étape 1 :

```bash
grub-install            # PC récent (UEFI) : la partition vfat est montée
grub-install /dev/sdX   # vieux PC (BIOS) : le disque entier, sans numéro
update-grub
```

Une seule des deux premières lignes, selon le PC. La clé doit avoir démarré dans le même mode que lui : si `ls /sys/firmware/efi` répond, c'est UEFI.

## 3. Mot de passe oublié

Dans le système ouvert à l'étape 1, avec le nom du compte (`ls /home` les montre) :

```bash
passwd nom-du-compte
```

Le trousseau du bureau (mots de passe du Wi-Fi, du navigateur) garde l'ancien : il le demandera, et se recrée vide si on ne l'a plus.

## 4. Disque chiffré

- **Phrase secrète perdue :** personne ne peut ouvrir le disque, ni GuloLab, ni ce guide. Il ne reste que la sauvegarde.
- **Changer la phrase**, avant d'entrer dans le système : `sudo cryptsetup luksChangeKey /dev/sdX3`. L'ancienne est demandée.
- **Garder une copie de l'en-tête**, tant que tout va bien : `sudo cryptsetup luksHeaderBackup /dev/sdX3 --header-backup-file entete.img`, à ranger
  hors du PC. Si le début du disque s'abîme, `luksHeaderRestore` le remet. Qui tient cette copie et la phrase ouvre le disque, même
  après un changement de phrase.

## 5. Copier ses documents

Brancher un disque externe ; il s'ouvre dans le gestionnaire de fichiers, sous `/media/GulOS/<nom>`. Les documents sont dans un volume à part, à ouvrir en
lecture seule :

```bash
sudo cryptsetup open --readonly /dev/sdX3 gulos      # disque chiffré seulement, s'il n'est pas déjà ouvert
sudo mkdir -p /mnt/home
sudo mount -o ro,subvol=@home /dev/mapper/gulos /mnt/home      # disque non chiffré : /dev/sdX3
sudo cp -rv /mnt/home/. /media/GulOS/<nom>/
```

En ext4 : `sudo mount -o ro /dev/mapper/gulos /mnt`, et les documents sont dans `/mnt/home`. Une fois la copie relue sur un autre PC, réinstaller sans crainte.
Burrow : les données des services sont dans le volume `@srv`, et ses sauvegardes se rendent avec `gulo-service restaurer`
([burrow.md](burrow.md)).

Marche essayée le 29 décembre 2026 en machine virtuelle, sur Kit installé chiffré, non chiffré (UEFI, Secure Boot) et sur un PC sans UEFI :
démarrage effacé puis rendu, mot de passe remplacé, documents copiés à l'identique.

## 6. GulOS installé avant le 30 décembre 2026

Ces systèmes ne connaissent pas le dépôt des mises à jour de GulOS : une faille corrigée dans GulOS y reste ouverte. Le plus sûr est de les
réinstaller avec une nouvelle ISO, documents sauvegardés d'abord. **Hunter et Ghost : réinstaller**, car leurs protections viennent en partie de l'ISO.

Pour les autres, on peut ajouter le dépôt. Dans un terminal du système installé :

```bash
cd "$(mktemp -d)"
curl -fL --remote-name-all https://github.com/GuloLab/GulOS/releases/download/depot/gulos.{gpg,sources}
gpg --show-keys --with-fingerprint gulos.gpg
```

La dernière commande doit afficher `EA80 F0D5 E4B2 DFF0 3598  AAFE E3B7 A67D 1AD3 50CB`. Sinon, s'arrêter là. Ensuite :

```bash
sudo install -m 644 gulos.gpg /usr/share/keyrings/
sudo install -m 644 gulos.sources /etc/apt/sources.list.d/
sudo apt update
sudo apt install gulos-$(. /etc/os-release; echo $VARIANT_ID)
```

Puis redémarrer. Les réglages que GulOS remplace sont gardés dans `/var/lib/gulos/reglages-avant`. Les mises à jour suivantes arrivent seules.
L'installateur, l'habillage et ce que la construction de l'ISO règle elle-même ne changent pas.
