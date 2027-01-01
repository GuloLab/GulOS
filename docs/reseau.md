# Ce que GulOS contacte sur Internet

Règle du projet ([PROMPT.md](../PROMPT.md)) : aucune télémétrie, et aucune connexion que l'utilisateur n'a pas demandée, sauf celles
listées ici. Pour chacune : la destination, la raison, et comment la couper.

**D'où viennent ces listes.** De captures faites en machine virtuelle les 23 et 27 décembre 2026, sur la 0.1.0, réseau branché, et
de la lecture du code. Celle de Firefox a été refaite sur une ISO Kit reconstruite le 27 décembre. Les captures au repos ont duré 4 à 12 minutes, celles des navigateurs 10 minutes. La capture de 24 heures que le projet
exige avant une version stable **n'est faite que sur Ghost** (23 h 46 au repos jusqu'au 1er janvier 2027, aucune fuite) : sur les
autres éditions, une connexion rare a pu nous échapper.

## Sans rien demander

| Destination | Raison | Éditions | Couper |
|---|---|---|---|
| `2.debian.pool.ntp.org` (UDP 123) | Mettre l'horloge à l'heure | Toutes, sauf Ghost et le live de Hunter | `sudo timedatectl set-ntp false` |
| `deb.debian.org`, `security.debian.org` | Chercher et installer les correctifs de Debian, environ une fois par jour | Toutes, une fois installées ; Ghost par Tor | `sudo systemctl disable --now apt-daily.timer apt-daily-upgrade.timer`. Il faut alors lancer `gulo update` soi-même |
| `github.com`, `release-assets.githubusercontent.com` | Chercher et installer les mises à jour de GulOS lui-même, avec celles de Debian ([ADR 0012](adr/0012-depot-gulos.md)) | Toutes, une fois installées ; Ghost par Tor | Écrire `Enabled: no` dans `/etc/apt/sources.list.d/gulos.sources`. Les outils de GulOS ne reçoivent alors plus aucun correctif |
| `brave-browser-apt-release.s3.brave.com` | Installer Brave pendant l'installation de GulOS (ou au démarrage suivant, s'il n'y avait pas de réseau), puis chercher ses mises à jour avec celles de Debian | Kit, Den, Frenzy, Hunter, Master | Désinstaller Brave, puis `sudo rm /etc/apt/sources.list.d/brave-browser-release.sources`. Pour qu'il ne s'installe jamais : installer GulOS sans réseau, puis `sudo systemctl disable --now gulos-navigateur.service` avant de le brancher |
| `dl.flathub.org` | Tenir à jour la liste des applications Flatpak, si vous en avez installé une | Celles qui ont `gulo setup` | Retirer ces applications et le dépôt : `flatpak remote-delete flathub` |

Sur Burrow, la mise à jour a lieu à 4 h, après la sauvegarde de la nuit (`gulos-nuit.timer`) : couper l'une coupe l'autre.

**Sur le réseau local seulement :** la demande d'adresse à la box (DHCP), et la recherche d'imprimantes (mDNS, `224.0.0.251`), absente de Burrow
et de Ghost. Couper la seconde : `sudo systemctl disable --now avahi-daemon.socket avahi-daemon.service`.

**Ghost n'envoie rien** avant que vous choisissiez un mode réseau. Ensuite, il ne joint que des relais Tor, vos ponts ou votre VPN
([ghost.md](ghost.md)).

**Relevé, au repos et navigateur fermé :** Kit, Hunter et Burrow n'ont contacté que l'heure ; Den, Frenzy et Master, l'heure, Debian et Brave,
plus Flathub pour Frenzy ; Ghost, rien.

## Quand un navigateur s'ouvre

GulOS coupe leurs statistiques, études, contenus sponsorisés et rapports d'usage par des règles
(`/etc/brave/policies/`, `/etc/firefox/policies/`). Chacun garde pourtant des connexions à lui, avant toute page visitée.

**Brave Origin**, premier lancement et 10 minutes ouvert : sept adresses, toutes chez Brave.

| Destination | Raison |
|---|---|
| `variations.brave.com` | Expériences et arrêts d'urgence de Brave, à chaque lancement. Gardé exprès ([ADR 0008](adr/0008-navigateur.md)) |
| `go-updater.brave.com`, `componentupdater.brave.com`, `redirector.brave.com`, `brave-core-ext.s3.brave.com` | Listes de blocage et composants |
| `dict.brave.com` | Dictionnaire du correcteur d'orthographe |
| `safebrowsing.brave.com` | Liste des sites dangereux. Se coupe dans Paramètres ▸ Confidentialité et sécurité |

**Firefox ESR**, premier lancement et 10 minutes ouvert : il est plus bavard, et sert surtout en live ou tant que Brave n'est pas là.

| Destination | Raison |
|---|---|
| `firefox.settings.services.mozilla.com`, `firefox-settings-attachments.cdn.mozilla.net`, `content-signature-2.cdn.mozilla.net`, `services.addons.mozilla.org`, `aus5.mozilla.org` | Réglages, listes de blocage, extensions et composants |
| `safebrowsing.googleapis.com` | Liste des sites dangereux, chez Google. Se coupe dans Paramètres ▸ Vie privée et sécurité |
| `accounts.firefox.com`, `push.services.mozilla.com`, `support.mozilla.org`, `addons.mozilla.org` | Compte Firefox, notifications, aide, extensions |
| `www.wikipedia.org`, `www.youtube.com`, `lemonde.fr`, `www.reddit.com` | Raccourcis de la page d'accueil. Se retirent depuis cette page |
| `update.googleapis.com`, `edgedl.me.gvt1.com` | Widevine, chez Google : le module propriétaire qui lit les vidéos protégées (Netflix et autres). Firefox le télécharge dès le premier lancement. Se coupe dans Paramètres ▸ Général, « Contenu protégé par DRM » |
| `www.google.com` | Raison non établie |

Le test de portail captif, les essais de Mozilla et la recherche du pays sont coupés (`/etc/firefox-esr/gulos.js`), comme le demande le
[cahier des charges du socle](prompts/00-socle.md). Sur un Wi-Fi d'hôtel ou de gare, Firefox n'ouvre donc pas de lui-même la page de
connexion : visiter une adresse en `http://`, par exemple `http://neverssl.com`.

## À votre demande

| Vous lancez | Destination |
|---|---|
| `gulo update`, la fenêtre « Entretien », la logithèque | Debian, GulOS, Brave et Flathub ; `gulo update` joint aussi l'éditeur des outils pris chez lui (GitHub, PyPI) |
| `gulo setup` | Debian et Flathub ; pour certains outils de Hunter et Master, `github.com`, `pypi.org` ou `downloads.mitmproxy.org` |
| `fwupdmgr refresh`, ou la recherche de micrologiciels de la logithèque | Le service LVFS, par `fwupd`. GulOS a coupé sa recherche automatique |
| Installer Immich sur Burrow | `ghcr.io` et `docker.io`, images figées par empreinte |
| `gulo-bloodhound` (Hunter, Master) | `docker.io` |
| `gulo-ghost telecharger` et `gulo-ghost trousse` | `download.whonix.org` et les dépôts du poste Whonix, par Tor |

## Les applications ajoutées

GulOS ne contrôle pas ce qu'envoient les applications que vous ajoutez. Steam, Discord et les autres logiciels propriétaires parlent à leur
éditeur ; `gulo setup` affiche pour chacun ce que nous en savons, ou « non vérifié ».

- **ZAP** (Hunter, Master) : ses statistiques sont coupées ; il cherche encore ses mises à jour et ses nouvelles (`cfu.zaproxy.org`,
  `news.zaproxy.org`).
- **Immich** (Burrow) : si l'option est active, le serveur demande régulièrement à GitHub s'il existe une version plus récente
  ([documentation d'Immich](https://docs.immich.app/administration/system-settings/)). Elle se coupe dans ses réglages d'administration. Ce qu'il
  contacte en fonctionnement, carte des photos comprise, n'a pas été mesuré.

## Vérifier soi-même

`sudo ss -tunp` montre les connexions en cours et le programme qui les a ouvertes. Pour une mesure complète, capturer le trafic depuis un autre
appareil (la box, ou l'hôte d'une machine virtuelle : `tests/vm.sh` garde un fichier `net-*.pcap` par démarrage). Une adresse absente de cette
page est un défaut : signalez-la à [gulolab@gulolab.fr](mailto:gulolab@gulolab.fr).
