# GulOS

Famille de systèmes Linux basés sur Debian 13, démarrables en live et installables.

**État : phase 1 en cours.** Kit se construit, démarre en live (BIOS, UEFI, Secure Boot) et s'installe avec Brave sous QEMU. Reste à faire et mode d'emploi pour reprendre : [docs/REPRISE.md](docs/REPRISE.md).

| Édition | Usage | Phase |
|---|---|---|
| Kit | Minimaliste | 1 |
| Den | Généraliste | 2 |
| Frenzy | Jeu | 3 |
| Hunter | Forensic, pentest, OSINT | 4 |
| Ghost | Anonyme | 5 |
| Master | Toutes les éditions | 6 |
| Burrow | Serveur domestique, sans bureau | 8 |

**Session live :** identifiant `GulOS`, mot de passe le nom de l'édition en minuscules (`kit`, `den`, `frenzy`,
`hunter`, `ghost`, `burrow`) ; `master` pour toutes les éditions lancées depuis la clé Master. La session s'ouvre seule ;
le mot de passe sert au verrouillage de l'écran et à une reconnexion.

- Cahier des charges : [PROMPT.md](PROMPT.md)
- Décisions : [docs/adr/](docs/adr/)
- Versions vérifiées : [docs/versions.md](docs/versions.md)

Sous Debian 13 (WSL2 ou VM) :

```bash
tools/setup-build-env.sh                        # une seule fois
./build.sh kit                                  # ISO dans out/
tests/boot.sh out/gulos-kit-0.1.0-debian-amd64.iso     # live en BIOS, UEFI et Secure Boot
```

## Licence

Le code est sous [GPL version 3 ou ultérieure](LICENSE) ; la documentation et les images sont sous
[CC BY-SA 4.0](LICENSES/CC-BY-SA-4.0.txt). Le nom « GulOS » et le logo du carcajou sont réservés : une version modifiée et
distribuée doit en changer ([règles d'usage](docs/marque.md)). Détail et exceptions : [docs/licenses.md](docs/licenses.md).

GulOS est un projet de [GuloLab](https://github.com/GuloLab) ([gulolab@gulolab.fr](mailto:gulolab@gulolab.fr)).
