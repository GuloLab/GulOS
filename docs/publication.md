# Publier et vérifier une ISO, publier une mise à jour

Phase 7 de [PROMPT.md](../PROMPT.md). La préversion 0.1.0, du 23 décembre 2026, est publiée sur GitHub avec ses
inventaires. Depuis les ISO du 30 décembre 2026, ses sommes de contrôle sont signées, et GulOS se met à jour depuis un dépôt signé. Ghost, Hunter et la clé Master
ont été refaites le 2 janvier 2027.

Empreinte de la clé de GulOS, la même pour les ISO et pour les mises à jour :

```
EA80 F0D5 E4B2 DFF0 3598  AAFE E3B7 A67D 1AD3 50CB
```

| Élément | État |
|---|---|
| Sommes de contrôle, signature, inventaire des logiciels (SBOM) | En service : `tools/publier` |
| Paquets des mises à jour et dépôt signé ([ADR 0012](adr/0012-depot-gulos.md)) | En service : version [depot](https://github.com/GuloLab/GulOS/releases/tag/depot) de GitHub |
| Clé de signature du projet | Créée le 29 décembre 2026, valable jusqu'au 29 décembre 2029 : [cle-gulos.asc](../packages/gulos/cle-gulos.asc) |
| Contrôles automatiques à chaque demande de fusion, sans ISO | `tests/controles.sh`, lancé par `.github/workflows/controles.yml` |
| Construction automatique des ISO | Non faite |
| Reconstruction comparée | Non faite |

## Ce qui accompagne une ISO

| Fichier | Rôle |
|---|---|
| `gulos-<édition>-….iso` | L'image |
| `gulos-<édition>-….spdx.json` | Inventaire SPDX 2.3 : chaque paquet, sa version, sa source et les bibliothèques incluses à la compilation |
| `SHA256SUMS` | Somme de chaque fichier ci-dessus |
| `SHA256SUMS.asc` | Signature de `SHA256SUMS` par la clé de GulOS |

L'inventaire est lu dans l'ISO elle-même, pas dans le dossier de construction. Il ne détaille pas :

- les images de Whonix, seulement nommées ;
- les fichiers ajoutés par GulOS, qui sont dans ce dépôt ;
- les licences : le texte de chacune est dans l'ISO, sous `/usr/share/doc/<paquet>/copyright`.

## Vérifier une ISO téléchargée

Prendre à côté de l'ISO `SHA256SUMS`, `SHA256SUMS.asc` et `cle-gulos.asc`. Sous Linux, dans le dossier du téléchargement :

```sh
gpg --import cle-gulos.asc
gpg --verify SHA256SUMS.asc SHA256SUMS
sha256sum -c --ignore-missing SHA256SUMS
```

La deuxième commande doit afficher « Bonne signature » (« Good signature »), et l'empreinte de la clé doit être celle donnée en haut
de cette page. L'avertissement « cette clé n'est pas certifiée » est normal. La dernière doit répondre « Réussi » (« OK »)
pour l'ISO.

Sous Windows, vérifier la signature avec [Gpg4win](https://www.gpg4win.org), puis comparer à la ligne de `SHA256SUMS` ce
que donne PowerShell :

```powershell
Get-FileHash .\gulos-kit-0.1.0-debian-amd64.iso -Algorithm SHA256
```

En cas d'échec, ne pas utiliser l'ISO : la télécharger à nouveau.

## Publier

Une fois (fait le 29 décembre 2026) : créer la clé, sur une machine de confiance. gpg demande une phrase secrète. Elle signe les ISO et le dépôt des mises à
jour : `build.sh` la met dans chaque ISO, à faire donc avant de construire.

```sh
gpg --quick-generate-key "GulOS (signature) <gulolab@gulolab.fr>" ed25519 sign 3y
gpg --armor --export gulolab@gulolab.fr > packages/gulos/cle-gulos.asc
gpg --fingerprint gulolab@gulolab.fr
```

- La clé privée et sa phrase restent chez le responsable, hors du dépôt et hors de GitHub.
- En garder une copie hors ligne (`gpg --armor --export-secret-keys`), avec le certificat de révocation que gpg range dans
  `~/.gnupg/openpgp-revocs.d/`. Sans eux, une clé perdue ou volée ne peut être ni remplacée ni annulée proprement.
- `packages/gulos/cle-gulos.asc`, la partie publique, va dans le dépôt ; son empreinte aussi sur le site, pour que l'un confirme l'autre.

À chaque publication, dans un dossier qui ne contient que les ISO et le `.iso.sha256` écrit par leur construction :

```sh
tools/publier preparer <dossier>
tools/publier signer   <dossier> gulolab@gulolab.fr
tools/publier verifier <dossier> packages/gulos/cle-gulos.asc
```

- `preparer` relit chaque ISO sur le disque, sans passer par le cache, et s'arrête si elle a changé depuis la construction.
- `signer` contrôle de nouveau tous les fichiers avant de signer.
- `verifier` refuse une signature d'une autre clé ou d'une clé expirée, un fichier modifié, manquant ou ajouté après coup.

GitHub refuse les fichiers de 2 Gio et plus. Après `verifier`, découper les ISO concernées, puis joindre à la version les
morceaux, les inventaires, `SHA256SUMS`, `SHA256SUMS.asc`, `cle-gulos.asc` et les deux fichiers de `tools/telecharger/`, où le numéro de version est écrit :

```sh
split -b 2040M -a 3 --numeric-suffixes=1 gulos-hunter-….iso gulos-hunter-….iso.
```

Aucune de ces commandes n'envoie quoi que ce soit. `tests/publier.sh` les éprouve en une seconde sur une ISO miniature et
des clés jetables.

## Publier une mise à jour

Pour un correctif, sans refaire d'ISO :

1. Augmenter le nombre de `packages/gulos/revision`, puis faire les sept paquets : `GULOS_PAQUET=1 ./build.sh <édition>`, une
   seconde chacun, dans `out/`.
2. Les réunir dans un dossier avec les paquets de `tools/gulo-tools/construire`, puis `tools/publier depot <dossier> gulolab@gulolab.fr`.
   Il refuse deux versions d'un même paquet.
3. Essayer : un système installé, qui lit ce dossier au lieu de GitHub, reçoit la mise à jour et en revient (`gulo rollback`).
4. Envoyer dans la version `depot` de GitHub les paquets d'abord, puis `Packages.xz`, et `InRelease` en dernier :
   `gh release upload depot <fichiers> --clobber`. Retirer ensuite les paquets remplacés.

La première fois, ce dépôt s'envoie avant les ISO : un système qui le déclare et ne le trouve pas voit `apt update` rendre une erreur.

La clé expire au bout de 3 ans : la prolonger (`gpg --quick-set-expire`) et publier un paquet qui la porte bien avant, sinon les
systèmes installés refusent le dépôt. `tests/depot.sh` éprouve le paquet et le dépôt avec le vrai APT et des clés jetables.

La page de téléchargement doit aussi rappeler les lois d'exportation ([licenses.md](licenses.md#micrologiciels)) et dire où
trouver les sources des logiciels libres.

**Sources des outils recompilés de Hunter** (GPL, AGPL) : `tools/gulo-tools/construire` les réunit dans `hunter-sources.tar`, à la version
exacte des paquets livrés. À joindre à la version de GitHub avec chaque ISO de Hunter et de Master, sous le nom
`gulos-hunter-<version>-sources.tar` : Kali ne garde pas ses anciennes versions, elles ne se retrouvent plus ensuite.
