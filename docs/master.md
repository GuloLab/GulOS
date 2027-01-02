# Master : clé live à couches

Répond à [prompts/60-master.md](prompts/60-master.md) et [61](prompts/61-master-logiciels.md), dans le cadre de
l'[ADR 0005](adr/0005-master.md). Master n'ajoute aucune fonction : il assemble les ISO déjà validées des éditions.

## Décisions (2026-12-21)

- **Découpage par familles, tiré des ISO validées.** Quatre couches communes au plus par entrée, puis la couche propre de
  l'édition. Chaque entrée démarre un arbre égal, fichier par fichier, à la squashfs de son édition.
- **Un seul noyau, celui de Debian**, pour toutes les entrées. Pas de noyau Ubuntu.
- **Bloqueur d'écriture : dans l'entrée Hunter seulement.** Les autres entrées démarrent avec l'initrd de leur édition,
  qui ne le contient pas. Master installé : aucun bloqueur actif par défaut.
- **Sur la clé : Kit, Den, Frenzy, Hunter, Ghost.** Burrow n'y est pas.

## Couches

| Couche | Éditions | Contenu |
|---|---|---|
| `commun` | Kit, Den, Frenzy, Hunter, Ghost | socle, firmware, modules du noyau, commun des bureaux |
| `kde` | Den, Frenzy, Hunter | Plasma, Qt, Firefox ESR |
| `den-hunter` | Den, Hunter | LibreOffice et ce que Hunter partage avec Den seul |
| `<édition>` | une seule | le reste, avec **tous** les dossiers de l'édition, `/etc` et ses caches |
| `<édition>-installation` | une seule | `/etc/calamares/modules/unpackfs.conf` : l'installateur déroule les couches de l'entrée, de bas en haut |

Un fichier va dans la couche la plus large dont toutes les éditions l'ont à l'identique : type, droits, propriétaire,
date, attributs étendus et contenu SHA-256. Aucune couche ne masque donc un fichier d'une autre (pas de whiteout), et
les droits des dossiers viennent toujours de la couche de l'édition.

`filesystem.<édition>.module` liste les couches de bas en haut : live-boot (Debian 13, `9990-overlay.sh`) passe la
dernière ligne en tête du `lowerdir` d'overlay.

## Menu

`GulOS Kit` (k), `GulOS Den` (d), `GulOS Frenzy` (f), `GulOS Hunter, réseau coupé` (r), `GulOS Hunter` (h), `GulOS Ghost` (g), puis les sous-menus
`English` (n), `Affichage minimal` (s, sauf Ghost : GNOME n'y a que Wayland, qui ne s'ouvre pas sans pilote graphique) et `Outils` (o : mémoire, vérification du support, UEFI). Chaque entrée garde la
ligne de démarrage de son édition, avec `module=<édition>` et l'initrd de son édition. La clé n'a pas d'ISOLINUX :
live-build démarre déjà le BIOS par `grub-pc`, comme les éditions.

## Garde-fou

live-boot, sans `.module`, monte **toutes** les squashfs du support, et une couche listée mais absente ne lui donne qu'un
avertissement. `editions/master/garde-couches`, ajouté par une archive cpio à la fin de chaque initrd, tourne avant le
premier montage (`scripts/live-realpremount`) : édition absente ou inconnue, liste introuvable, couche absente, nom de
couche hors du dossier, ou couche hors de la liste arrêtent le démarrage, avec un message.

`toram=<fichier>` ne garderait qu'une couche (la liste ne serait plus dans le dossier copié) ; `toram` seul copie tout le
support en mémoire. Ni l'un ni l'autre n'est essayé.

live-boot de Debian 13 ne lance un dossier `scripts/live-realpremount` que par son fichier `ORDER`, qu'il **source** : un
dossier sans `ORDER` tue init. L'archive ajoutée porte donc les deux fichiers.

## Construire et essayer

```bash
# root, dans WSL ; les ISO des éditions existent déjà
flock /srv/gulos-work/construction.lock env GULOS_ESSAI=1 tools/master-assemble /srv/gulos-work/master/assemble \
  kit=<iso> den=<iso> frenzy=<iso> hunter=<iso> ghost=<iso>
# ISO écrite : <dossier>/gulos-master-cle-<version>-debian-amd64.iso (l'ISO d'installation de ./build.sh master garde gulos-master-…)
flock /srv/gulos-work/lourd.lock tests/master-boot.sh <iso master>     # tests/boot.sh sur chaque entrée
tests/master-bloqueur.sh <iso master>                                  # bloqueur actif dans Hunter seulement
tests/master-garde.sh <iso master>                                     # démarrages refusés
flock /srv/gulos-work/lourd.lock tests/master-installation.sh <iso master>  # Kit installé depuis les couches
```

`tools/master-assemble` vérifie chaque empilement avant d'écrire l'ISO : couches montées en overlay, comme live-boot,
puis comparées à la squashfs de l'édition, fichier par fichier, empreintes comprises. Une différence arrête tout.

L'empilement monté diffère de la squashfs de l'édition par un seul fichier, `unpackfs.conf`, posé par
`<édition>-installation` : sans lui, l'installateur chercherait `filesystem.squashfs`, absente de la clé. Comme aucune
couche n'a de whiteout, dérouler les couches l'une après l'autre redonne l'arbre de l'édition.

Le noyau de WSL ne lit pas les squashfs en zstd : l'outil les monte par `squashfuse` (ajouté à
`tools/setup-build-env.sh`), et overlay les empile. Seules les couches communes sont copiées (environ 5 Go), et il
s'arrête sous 60 Go libres.

## Tailles de la clé publiée (0.1.0, ISO du 2 janvier 2027)

| Couche | Mo |
|---|---|
| commun | 1 071 |
| kde | 538 |
| den-hunter | 139 |
| kit, den, frenzy, hunter, ghost | 194, 88, 193, 1 909, 188 |
| whonix | 2 586 |
| initrd des cinq éditions | 1 089 |
| **ISO de la clé** | **8 035** |
| Les cinq ISO séparées | 13 677 (**−41 %**) |

Une clé USB de 8 Go ne suffit plus depuis que Hunter contient Metasploit : il en faut une de 16 Go. Kit, Den et Frenzy y sont ceux du
30 décembre 2026.

## Résultats (2026-12-21, zstd 3, Ghost de `gi3` provisoire)

| Couche | Mio |
|---|---|
| commun | 1 258 |
| kde | 527 |
| den-hunter | 135 |
| kit, den, frenzy, hunter, ghost | 462, 282, 435, 1 608, 472 |
| **ISO Master** | **6 253**, initrd des 5 éditions compris (5 × 206) |
| ISO séparées, même compression | 12 430 (**−50 %**) |

| Essai | Résultat |
|---|---|
| Empilement égal à l'édition (overlay contre squashfs, SHA-256) | 5/5, aucune différence hors `unpackfs.conf` |
| `tests/master-boot.sh` (BIOS, UEFI, Secure Boot) | Kit, Den, Frenzy, Hunter : vert. Ghost : tout vert sauf « pare-feu actif », qui attend 2 chaînes fermées et en trouve 3 (la sortie de Ghost) ; l'ISO Ghost seule donne le même écart |
| `tests/master-bloqueur.sh` | Hunter : témoin en lecture seule, écriture refusée, intact ; autres : écriture acceptée |
| `tests/master-garde.sh` | 4/4 démarrages refusés, avec le message, avant tout montage |
| `tests/master-installation.sh` (UEFI, Secure Boot) | Kit installé depuis ses couches : `os=GulOS Kit`, `live=non`, aucun service en échec |

**Rejoué le 27 décembre 2026** sur la clé assemblée ce jour (7 332 Mio, zstd 19) : `master-boot.sh`, les cinq entrées vertes dans les trois
modes, Ghost compris ; `master-bloqueur.sh` et `master-garde.sh`, même résultat.

**Installation depuis la clé** (2 janvier 2027, clé publiée, UEFI et Secure Boot) : Kit, Den, Frenzy et Hunter, puis Ghost chiffré.
Chacun démarre ensuite sur son disque, à son nom, sans service en échec ; les images de Whonix sont identiques aux originales.

**Démarrage `toram`** (31 décembre 2026, ISO publiées une par une, clé retirée après le démarrage) : les sept éditions démarrent, la
copie est identique et le système entier se relit sans erreur, sans service en échec. Mémoire donnée à la VM : Kit 5 Go, Den et Frenzy
6, Burrow 4, Hunter et Master 8, Ghost 10. Pas essayé : une mémoire trop petite, et `toram` depuis la clé Master.

## Master installé

`./build.sh master` construit une ISO d'installation ordinaire : bureau Plasma, puis les configurations de Den, Frenzy et
Hunter (`EDITIONS` dans `editions/master/edition.conf`), puis celle de Master. Les listes de paquets sont donc l'union
de celles des trois éditions, sans liste propre.

- **Sans bloqueur automatique.** `editions/master/exclure-hunter` écarte du Hunter repris : la compilation et le service
  eBPF, les règles udev qui verrouillent, le crochet d'initramfs, la règle qui remplace celle de LVM, l'icône du bloqueur
  et son action polkit, et le lanceur d'installation du live de Hunter, qui demande le numéro de série. `gulo-blocker` reste,
  pour ses vues et copies en lecture seule, sans rien verrouiller seul ; `gulo-blocker etat` et le rapport de `gulo-case` le disent. Le bloqueur reste entier dans l'entrée Hunter de
  la clé.
- **Un compte par profil : `den`, `frenzy`, `hunter`.** Ils sont créés à l'installation par `/usr/lib/gulos/profils`, que
  Calamares lance avant `install-cleanup`, à la place du `shellprocess-cleanup.conf` du socle. Chaque dossier personnel
  est en 0700. Le mot de passe de départ est celui du compte créé à l'installation (`passwd` le change) ; aucun changement n'est imposé à la première connexion (décision du 2026-12-22). Aucun profil
  n'est dans `sudo` : le compte de l'installation reste le seul administrateur. `gulo-case` (dossiers d'enquête) se lance donc
  depuis ce compte, pas depuis le profil `hunter`, où il le dit.
- **« Compléter GulOS »** réunit les thèmes de Den, de Frenzy et de Hunter (`editions/master/accueil.yaml`) : les mêmes pour
  tous les profils. Depuis un profil, installer demande le mot de passe administrateur.
- **polkit (`/etc/polkit-1/rules.d/50-gulos-profils.rules`).** Pour un profil, udisks refuse tout volume monté, déverrouillé
  ou attaché par un autre compte. Les disques internes ne s'ouvrent qu'avec le mot de passe administrateur, redemandé à
  chaque fois. Les clés USB se montent comme ailleurs, dans `/media/<profil>`, que les autres comptes ne lisent pas.
- **Modification de `build.sh` sans effet sur les autres éditions.** Pour Kit, Den, Frenzy, Hunter, Ghost et Burrow, la
  configuration générée avant `lb build` est identique avant et après, octet pour octet : listes de paquets et
  `config/` entier, comparés par SHA-256.

| Essai (2026-12-21, ISO d'essai zstd 3, 3,9 Gio) | Résultat |
|---|---|
| Configuration de Kit, Den, Frenzy, Hunter, Ghost, Burrow, avant et après la modification de `build.sh` | identique à l'octet (listes et `config/` entier) |
| `tests/master-profils.sh` : installation, puis sonde au démarrage | vert, 44 vérifications : comptes et dossiers en 0700, 12 lectures croisées refusées, profils hors de `sudo`, 9 refus polkit et le compte de l'installation non visé, témoin inscriptible, aucun bloqueur, logiciels des trois éditions. Rejoué sur l'ISO du 2026-12-24 : 47 sur 47, dont le rapport d'enquête, qui dit l'absence de bloqueur. Le 27 décembre : 49 sur 49, avec le catalogue de « Compléter GulOS » et le message de `gulo-case` |

Pas encore fait : les applications de Hunter sont visibles et lançables dans Den et Frenzy (prompt 61, § 3), la vitrine par
profil, `gulo profile remove`, les données de Hunter chiffrées par affaire.

```sh
flock /srv/gulos-work/construction.lock env GULOS_ESSAI=1 ./build.sh master
flock /srv/gulos-work/lourd.lock tests/master-profils.sh out/gulos-master-<version>-debian-amd64.iso
```
