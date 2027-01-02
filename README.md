# GulOS

Famille de systèmes Linux basés sur Debian 13, démarrables en live et installables.

**Préversion 0.1.0.** Les sept éditions démarrent, s'installent et passent leurs essais en machine virtuelle. **Aucune n'a
encore été essayée sur un vrai PC** : gardez une sauvegarde de vos données et ne l'installez pas sur votre machine principale.

> [!WARNING]
> **2 janvier 2027 : les ISO de Ghost, de Hunter et de la clé Master ont été remplacées**, sous le même nom. Les autres n'ont pas changé depuis le 30 décembre.
>
> - **Ghost :** l'installation est plus courte (environ 2 minutes au lieu de 6 dans nos essais), et les machines virtuelles où vous naviguez prennent le clavier de l'ordinateur, au lieu d'un clavier américain.
> - **Hunter :** Metasploit est dans l'ISO, sans les bibliothèques propriétaires d'Oracle.
> - **Ghost et Hunter :** au démarrage, la phrase secrète est demandée en français.
> - **Clé Master :** elle contient ces deux versions. Kit, Den et Frenzy n'y changent pas.
>
> **Faut-il les reprendre ?** Oui pour une nouvelle installation ou une clé live, qui ne se met pas à jour. Non si GulOS est installé depuis une ISO du 30 décembre : il se met à jour seul. Pour ajouter Metasploit à un Hunter installé : `gulo update`, puis `gulo arsenal remettre pentest`.
>
> **ISO d'avant le 30 décembre : ne les utilisez plus.** Un système installé avec elles ne reçoit aucune correction de GulOS. Selon l'édition et la date, l'espace Attaque de Hunter et Master laissait joindre une machine exclue du périmètre ; Ghost ne bloquait pas une clé USB branchée pendant la session ; Burrow pouvait effacer des données ; Hunter pouvait changer l'horloge de l'ordinateur examiné ; Master annonçait à tort une protection en écriture ; ouvrir un dossier d'enquête reçu d'un tiers était dangereux. Le plus sûr est de réinstaller, vos données sauvegardées d'abord ; pour Burrow, hors du serveur ([marche à suivre](docs/burrow.md)). Sinon, [ajoutez-lui le dépôt de GulOS](docs/reparer.md#6-gulos-installé-avant-le-30-décembre-2026) : ses outils sont corrigés, mais pas tout le reste.
>
> Master n'a toujours pas de bloqueur d'écriture : n'y branchez aucune preuve sans bloqueur matériel.
>
> Début des sommes SHA-256 : Kit `be07d11c50a5`, Den `7a6784b53926`, Frenzy `a37df9cc5d24`, Hunter `68f4ee7a7014`, Ghost `803e47621ea4`, Master `349d14e608b9`, Burrow `300a44d7cc5d`, clé Master `bb482b345d7b`. Les trois nouvelles ISO correspondent au commit [0c142bc](https://github.com/GuloLab/GulOS/tree/0c142bc), les autres au commit [3324737](https://github.com/GuloLab/GulOS/tree/3324737), et aucune à l'étiquette v0.1.0.

## Télécharger

| Édition | Usage | Taille | Téléchargement |
|---|---|---|---|
| Kit | Minimaliste | 1,5 Go | [ISO](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-kit-0.1.0-debian-amd64.iso) |
| Den | Généraliste | 2,1 Go | [ISO](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-den-0.1.0-debian-amd64.iso) |
| Frenzy | Jeu ; carte NVIDIA : [pilote libre seulement](docs/frenzy.md#limites) | 2,1 Go | [ISO](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-frenzy-0.1.0-debian-amd64.iso) |
| Hunter | Forensic, pentest, OSINT | 3,9 Go | l'outil ci-dessous, ou morceaux [1](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-hunter-0.1.0-debian-amd64.iso.001) [2](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-hunter-0.1.0-debian-amd64.iso.002) |
| Ghost | Anonyme ([à lire avant](#ghost)) | 4,1 Go | l'outil ci-dessous, ou morceaux [1](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-ghost-0.1.0-debian-amd64.iso.001) [2](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-ghost-0.1.0-debian-amd64.iso.002) |
| Master | Den, Frenzy et Hunter réunies, à installer | 3,7 Go | l'outil ci-dessous, ou morceaux [1](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-master-0.1.0-debian-amd64.iso.001) [2](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-master-0.1.0-debian-amd64.iso.002) |
| Burrow | Serveur domestique, sans bureau | 1,3 Go | [ISO](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-burrow-0.1.0-debian-amd64.iso) |
| Clé Master | Kit, Den, Frenzy, Hunter et Ghost en live sur une seule clé (USB de 16 Go conseillée) | 8,0 Go | l'outil ci-dessous, ou morceaux [1](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-master-cle-0.1.0-debian-amd64.iso.001) [2](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-master-cle-0.1.0-debian-amd64.iso.002) [3](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-master-cle-0.1.0-debian-amd64.iso.003) [4](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-master-cle-0.1.0-debian-amd64.iso.004) |

GitHub refuse les fichiers de 2 Gio et plus : les quatre grosses images y sont en morceaux. L'outil les télécharge, reprend après
une coupure, les réunit et vérifie le résultat. Il marche aussi pour les autres éditions.

- **Windows 10 ou 11 :** télécharger [telecharger.cmd](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/telecharger.cmd), le placer dans le dossier voulu, double-cliquer et choisir
  l'édition. Windows peut demander une confirmation, car le fichier vient d'Internet.
- **Linux et macOS :**

  ```bash
  curl -fLO https://github.com/GuloLab/GulOS/releases/download/v0.1.0/telecharger.sh
  bash telecharger.sh hunter      # ou kit, den, frenzy, ghost, master, burrow, master-cle
  ```

- **Sans l'outil :** prendre tous les morceaux de l'image, dans le tableau ou sur la [page de la version](https://github.com/GuloLab/GulOS/releases/tag/v0.1.0). Sous Windows, ouvrir
  celui en `.001` avec 7-Zip et extraire ; ailleurs, `cat gulos-hunter-*.iso.0* > gulos-hunter.iso`. Comparer ensuite à `SHA256SUMS`.

Les sommes de contrôle sont signées par la clé de GulOS ([comment vérifier](docs/publication.md#vérifier-une-iso-téléchargée)). Son empreinte :
`EA80 F0D5 E4B2 DFF0 3598 AAFE E3B7 A67D 1AD3 50CB`.

**Session live :** identifiant `GulOS`, mot de passe le nom de l'édition en minuscules (`kit`, `den`, `frenzy`,
`hunter`, `ghost`, `burrow`) ; `master` pour toutes les éditions lancées depuis la clé Master. La session s'ouvre seule ;
le mot de passe sert au verrouillage de l'écran et à une reconnexion.
Hunter seule démarre réseau coupé, pour ne rien envoyer depuis le PC examiné ; pour l'avoir, choisir « GulOS Hunter - Français » dans le menu (touche `f`).

## Avant d'installer

**Configuration requise**

- Un PC 64 bits, Intel ou AMD, en UEFI (Secure Boot accepté) ou en BIOS. Ni 32 bits, ni ARM.
- 15 Go de disque au moins, 30 Go pour Ghost, sinon l'installateur refuse. Le système seul occupe de 1,6 Go (Burrow) à 7 Go (Ghost).
- Mémoire : 2 Go pour Kit (avec 1 Go, il ne démarre pas), 4 Go pour Den, Frenzy, Hunter, Master et Burrow, 8 Go pour Ghost. Les jeux en
  demandent plus. 4 Go est la valeur de nos essais, pas un minimum mesuré.
- **Installer sur tout le disque efface ce qu'il contient.** Vous venez de Windows ? [Marche à suivre](docs/den.md#venir-de-windows).
- **Le chiffrement est coché d'avance** sur un PC portable (sauf Burrow) et dans Ghost : sans la phrase secrète, personne ne peut rendre vos données. Notez-la.

**Carte NVIDIA.** GulOS n'a que le pilote libre, sans celui de NVIDIA, et aucune carte n'a été essayée. Démarrez d'abord en live et
vérifiez que vos jeux tournent assez vite.

**Mises à jour.** Sur un système installé, les correctifs de Debian et de GulOS, le noyau, les pilotes graphiques récents, les outils recompilés de
Hunter et Master et Brave s'installent seuls ; Immich, sur Burrow, la nuit après sa sauvegarde. Les applications Flathub, et les outils que Hunter et
Master prennent chez leur éditeur, demandent `gulo update`. L'installateur, l'habillage et une partie des réglages restent ceux de l'ISO.

**Connexions.** Aucune télémétrie. Tout ce que GulOS contacte, pourquoi, et comment le couper : [docs/reseau.md](docs/reseau.md).

**Une panne ?** PC qui ne démarre plus, mot de passe perdu, documents à récupérer : [Réparer GulOS](docs/reparer.md).

## Ghost

Ghost fait passer le trafic par Tor, avec des machines virtuelles Whonix. Il n'a été audité par personne d'extérieur au
projet, et aucun mainteneur n'est encore désigné pour suivre les avis de Tor, Whonix et Debian. Si votre sécurité
physique dépend de l'anonymat, utilisez [Tails](https://tails.net). Ce qu'il protège et ne protège pas :
[docs/ghost.md](docs/ghost.md).

**Sur un Ghost installé, la passerelle Tor ne se met pas à jour seule.** Quand GulOS a contrôlé une nouvelle version de Whonix, la fenêtre « Ghost »
la propose ; une identité déjà gardée conserve l'ancienne, créez-en une nouvelle. Tor publie des correctifs plus souvent : pour les avoir sans
attendre, préférez Tails.

*GulOS is not affiliated with Whonix. Whonix is a trademark owned by ENCRYPTED SUPPORT LTD.* GulOS n'est ni affilié à
Whonix, ni soutenu par lui.

## Le projet

- État et suite du développement : [docs/REPRISE.md](docs/REPRISE.md)
- Cahier des charges : [PROMPT.md](PROMPT.md)
- Décisions : [docs/adr/](docs/adr/)
- Versions vérifiées : [docs/versions.md](docs/versions.md)

Sous Debian 13 (WSL2 ou VM) :

```bash
tools/setup-build-env.sh                        # une seule fois
./build.sh kit                                  # ISO dans out/
tests/boot.sh out/gulos-kit-0.1.0-debian-amd64.iso     # live en BIOS, UEFI et Secure Boot
```

## Avant de redistribuer ou d'exporter

- Les ISO contiennent des micrologiciels non libres de fabricants. Certains sont soumis aux lois d'exportation, dont
  celles des États-Unis : [conditions](docs/licenses.md#micrologiciels).
- Sources des logiciels : chaque paquet, sa version et sa source sont dans le fichier `.spdx.json` de l'ISO. Celles de
  Debian sont sur [snapshot.debian.org](https://snapshot.debian.org), celles de Whonix sur
  [github.com/Whonix](https://github.com/Whonix) ; les outils recompilés se refont avec `tools/gulo-tools`, la trousse de Ghost avec
  `tools/ghost-images`. S'il vous en manque une, écrivez à l'adresse ci-dessous.
- Hunter contient des outils d'intrusion : à n'utiliser que sur des systèmes dont vous avez l'autorisation.

## Assistance

Une question, un problème ? Écrivez à [gulos@gulolab.fr](mailto:gulos@gulolab.fr) ou [ouvrez un ticket](https://github.com/GuloLab/GulOS/issues).

## Licence

Le code est sous [GPL version 3 ou ultérieure](LICENSE) ; la documentation et les images sont sous
[CC BY-SA 4.0](LICENSES/CC-BY-SA-4.0.txt). Le nom « GulOS » et le logo du carcajou sont réservés : une version modifiée et
distribuée doit en changer ([règles d'usage](docs/marque.md)). Détail et exceptions : [docs/licenses.md](docs/licenses.md).

GulOS est un projet de [GuloLab](https://github.com/GuloLab) ([gulolab@gulolab.fr](mailto:gulolab@gulolab.fr)).
