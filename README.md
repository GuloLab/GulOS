# GulOS

Famille de systèmes Linux basés sur Debian 13, démarrables en live et installables.

**Préversion 0.1.0.** Les sept éditions démarrent, s'installent et passent leurs essais en machine virtuelle. **Aucune n'a
encore été essayée sur un vrai PC** : gardez une sauvegarde de vos données et ne l'installez pas sur votre machine principale.

> [!WARNING]
> **24 décembre 2026 : Burrow, Hunter, Master et la clé Master ont été remplacées**, sous le même nom. Si vous les avez téléchargées avant, reprenez-les : les précédentes avaient des défauts graves.
>
> - **Burrow :** une restauration ou un retour arrière du système pouvait effacer des données.
> - **Hunter,** seule ou depuis la clé Master : le live pouvait changer l'horloge de l'ordinateur examiné, et ouvrir un dossier d'enquête reçu d'un tiers était dangereux.
> - **Master :** son rapport d'enquête annonçait une protection en écriture que Master n'a pas. Master n'a toujours pas de bloqueur : n'y branchez aucune preuve sans bloqueur matériel. Le risque des dossiers reçus d'un tiers la touchait aussi.
>
> Les mises à jour automatiques ne corrigent pas un système déjà installé : il faut le réinstaller. Pour Burrow, sauvegardez d'abord vos données hors du serveur ([marche à suivre](docs/burrow.md)).
>
> Début des nouvelles sommes SHA-256 : Burrow `9f712dbbbefd`, Hunter `f663a8735e55`, Master `24353bde1b65`, clé Master `e09887d08c3f`. Ces ISO correspondent au commit [5908c4f](https://github.com/GuloLab/GulOS/tree/5908c4f), et non à l'étiquette v0.1.0.

## Télécharger

| Édition | Usage | Taille | Téléchargement |
|---|---|---|---|
| Kit | Minimaliste | 1,5 Go | [ISO](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-kit-0.1.0-debian-amd64.iso) |
| Den | Généraliste | 2,1 Go | [ISO](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-den-0.1.0-debian-amd64.iso) |
| Frenzy | Jeu | 2,0 Go | [ISO](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-frenzy-0.1.0-debian-amd64.iso) |
| Hunter | Forensic, pentest, OSINT | 3,5 Go | [ISO (SourceForge)](https://sourceforge.net/projects/gulos/files/0.1.0/gulos-hunter-0.1.0-debian-amd64.iso/download) ou l'outil ci-dessous |
| Ghost | Anonyme ([à lire avant](#ghost)) | 4,1 Go | [ISO (SourceForge)](https://sourceforge.net/projects/gulos/files/0.1.0/gulos-ghost-0.1.0-debian-amd64.iso/download) ou l'outil ci-dessous |
| Master | Den, Frenzy et Hunter réunies, à installer | 3,7 Go | [ISO (SourceForge)](https://sourceforge.net/projects/gulos/files/0.1.0/gulos-master-0.1.0-debian-amd64.iso/download) ou l'outil ci-dessous |
| Burrow | Serveur domestique, sans bureau | 1,3 Go | [ISO](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/gulos-burrow-0.1.0-debian-amd64.iso) |
| Clé Master | Kit, Den, Frenzy, Hunter et Ghost en live sur une seule clé | 7,7 Go | [ISO (SourceForge)](https://sourceforge.net/projects/gulos/files/0.1.0/gulos-master-cle-0.1.0-debian-amd64.iso/download) ou l'outil ci-dessous |

Toutes les éditions sont aussi sur [SourceForge](https://sourceforge.net/projects/gulos/files/0.1.0/), chacune en un seul fichier. GitHub est souvent plus
rapide, mais refuse les fichiers de plus de 2 Gio : les quatre grosses images y sont en morceaux. L'outil les télécharge, reprend
après une coupure, les réunit et vérifie le résultat. Il marche aussi pour les autres éditions.

- **Windows 10 ou 11 :** télécharger [telecharger.cmd](https://github.com/GuloLab/GulOS/releases/download/v0.1.0/telecharger.cmd), le placer dans le dossier voulu, double-cliquer et choisir
  l'édition. Windows peut demander une confirmation, car le fichier vient d'Internet.
- **Linux et macOS :**

  ```bash
  curl -fLO https://github.com/GuloLab/GulOS/releases/download/v0.1.0/telecharger.sh
  bash telecharger.sh hunter      # ou kit, den, frenzy, ghost, master, burrow, master-cle
  ```

- **Sans l'outil :** prendre tous les morceaux sur la [page de la version](https://github.com/GuloLab/GulOS/releases/tag/v0.1.0). Sous Windows, ouvrir
  celui en `.001` avec 7-Zip et extraire ; ailleurs, `cat gulos-hunter-*.iso.0* > gulos-hunter.iso`. Comparer ensuite à `SHA256SUMS`.

Les sommes de contrôle détectent un fichier abîmé. Elles ne sont **pas encore signées** ([publication.md](docs/publication.md)).

**Session live :** identifiant `GulOS`, mot de passe le nom de l'édition en minuscules (`kit`, `den`, `frenzy`,
`hunter`, `ghost`, `burrow`) ; `master` pour toutes les éditions lancées depuis la clé Master. La session s'ouvre seule ;
le mot de passe sert au verrouillage de l'écran et à une reconnexion.

## Ghost

Ghost fait passer le trafic par Tor, avec des machines virtuelles Whonix. Il n'a été audité par personne d'extérieur au
projet, et aucun mainteneur n'est encore désigné pour suivre les avis de Tor, Whonix et Debian. Si votre sécurité
physique dépend de l'anonymat, utilisez [Tails](https://tails.net). Ce qu'il protège et ne protège pas :
[docs/ghost.md](docs/ghost.md).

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

## Licence

Le code est sous [GPL version 3 ou ultérieure](LICENSE) ; la documentation et les images sont sous
[CC BY-SA 4.0](LICENSES/CC-BY-SA-4.0.txt). Le nom « GulOS » et le logo du carcajou sont réservés : une version modifiée et
distribuée doit en changer ([règles d'usage](docs/marque.md)). Détail et exceptions : [docs/licenses.md](docs/licenses.md).

GulOS est un projet de [GuloLab](https://github.com/GuloLab) ([gulolab@gulolab.fr](mailto:gulolab@gulolab.fr)).
