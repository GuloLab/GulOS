# Catalogue de référence : logiciels proposés par catégorie

**Généré** depuis `packages/catalogue.yaml` par `tools/catalogue-reference.py` : ne pas modifier à la main.

784 logiciels en 21 catégories, proposés par `gulo setup` et jamais cochés d'avance, sauf les rares recommandés de chaque édition (`editions/<édition>/accueil.yaml`). Règles : [prompt 7](prompts/07-catalogue.md). Existence, licence, taille et fin de vie sont relevées par `tools/releve-catalogue.sh` ; les paquets Debian, par `gulo setup --verifier` à chaque construction.

- **D** Debian 13 · **F** Flathub · **É** chez son éditeur, version et somme figées · **P** propriétaire, jamais conseillé.
- « Conseillé » : le premier choix pour ce besoin, en tête dans la fenêtre ; un par bureau au plus (Plasma pour Den, Frenzy et Hunter ; Xfce et GNOME pour Kit et Ghost).
- « Plasma seulement », « Xfce, GNOME seulement » : proposé sous ce bureau uniquement.
- Un logiciel déjà dans l'ISO s'affiche « installé ».

## 1. Navigateurs et web

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Navigateur | **Firefox (D)** | LibreWolf (F), Mullvad Browser (F), Chromium (D), ungoogled-chromium (F), Vivaldi (F P), Google Chrome (F P), Microsoft Edge (F P), Falkon (D, Plasma seulement), Navigateur Web (GNOME Web) (D, Xfce, GNOME seulement) |
| Flux RSS | **Akregator (D)** sous Plasma · **Liferea (D)** sous Xfce, GNOME | NewsFlash (F), RSS Guard (D) |

## 2. Courrier et agenda

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Courrier | **Thunderbird (D)** | Evolution (D, Xfce, GNOME seulement), KMail (D, Plasma seulement), Geary (D, Xfce, GNOME seulement), Claws Mail (D), Proton Mail (F), Tuta (F) |
| Agenda et tâches | **Merkuro (D)** sous Plasma · **Agenda (GNOME) (D)** sous Xfce, GNOME | KOrganizer (D, Plasma seulement), Planify (F), Super Productivity (F), Errands (F) |

## 3. Communication

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Messagerie chiffrée | **Signal (F)** | Element (F), Fractal (F), Dino (D), Gajim (D), Briar (F), Jami (F), Delta Chat (F), SimpleX Chat (F) |
| Messagerie grand public | **Telegram (F)** | Discord (F P), Vesktop (F), ZapZap (F), Slack (F P), Mattermost (F) |
| Visioconférence | **Jitsi Meet (F)** | Zoom (F P), Teams pour Linux (F) |
| Réseaux libres | **Tokodon (D)** sous Plasma · **Tuba (F)** sous Xfce, GNOME | – |

## 4. Téléchargement, nuage et partage

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Torrents | **qBittorrent (D)** | KTorrent (D, Plasma seulement), Transmission (D), Deluge (D), Fragments (F) |
| Téléchargement | **KGet (D)** sous Plasma · **uGet (D)** sous Xfce, GNOME | Persepolis (D), Parabolic (F), Media Downloader (F) |
| Nuage | **Nextcloud (D)** | rclone (D), Dropbox (F P) |
| Partage local | **KDE Connect (D)** sous Plasma · **LocalSend (F)** sous Xfce, GNOME | Warpinator (F), Syncthing (D), OnionShare (D) |
| FTP et SSH | **FileZilla (D)** | PuTTY (D) |
| Bureau à distance | **KRDC (D)** sous Plasma · **Remmina (D)** sous Xfce, GNOME | Connexions (D, Xfce, GNOME seulement), RustDesk (F), AnyDesk (F P) |

## 5. Bureautique

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Suite bureautique | **LibreOffice (D)** | OnlyOffice (F), Collabora Office (F), WPS Office (F P), Calligra (D, Plasma seulement), AbiWord (D), Gnumeric (D) |
| Mise en page et LaTeX | **Scribus (D)** | LyX (D), TeXstudio (D), Kile (D, Plasma seulement), Setzer (D, Xfce, GNOME seulement) |
| PDF | **PDF Arranger (D)** | Xournal++ (D), Okular (D, Plasma seulement), Papers (D, Xfce, GNOME seulement), diffPDF (D), OCRmyPDF (D) |
| Numérisation et OCR | **Skanpage (D)** sous Plasma · **Numériseur de documents (D)** sous Xfce, GNOME | gscan2pdf (D), gImageReader (D), Paperwork (D, Xfce, GNOME seulement), NormCap (F) |
| Finances | **HomeBank (D)** | GnuCash (D), KMyMoney (D, Plasma seulement), Skrooge (D), Ledger (D) |
| Schémas et projets | **draw.io (F)** | Dia (D), Freeplane (F), VYM (D) |

## 6. Notes, lecture et études

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Notes | **Joplin (F)** | Obsidian (F P), Logseq (F), QOwnNotes (F), Zettlr (F), CherryTree (D), Zim (D), RedNotebook (F), Rnote (F), Standard Notes (F) |
| Livres et BD | **Calibre (D)** | Foliate (D), YACReader (F), MComix (D), Arianna (D, Plasma seulement) |
| Écriture | **Ghostwriter (D)** sous Plasma · **FocusWriter (D)** sous Xfce, GNOME | Apostrophe (F), Manuskript (D) |
| Traduction et langues | **Dialect (D)** sous Xfce, GNOME · **Crow Translate (D)** sous Plasma | GoldenDict (D), Anki (F), Parley (D, Plasma seulement) |
| Bibliographie et encyclopédie | **Zotero (F)** | JabRef (D), KBibTeX (D, Plasma seulement), Kiwix (D) |

## 7. Photo, vidéo et son

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Retouche d'images | **GIMP (D)** | Pinta (F), Photoflare (D), Dessin (Drawing) (D, Xfce, GNOME seulement), KolourPaint (D, Plasma seulement), G'MIC (D) |
| Dessin et peinture | **Krita (D)** | MyPaint (D), Drawpile (F), Pixelorama (F), LibreSprite (F) |
| Vectoriel et polices | **Inkscape (D)** | Boxy SVG (F P), FontForge (D), BirdFont (D), Font Manager (D) |
| Photo RAW | **darktable (D)** | RawTherapee (D), ART (F), Rapid Photo Downloader (D), Hugin (D), Luminance HDR (D) |
| Photothèque | **digiKam (D)** | Shotwell (D, Xfce, GNOME seulement), gThumb (D, Xfce, GNOME seulement), KPhotoAlbum (D, Plasma seulement), Geeqie (D) |
| Visionneuse d'images | **Gwenview (D)** sous Plasma · **Loupe (D)** sous Xfce, GNOME | nomacs (D), qView (F), feh (D), LXImage-Qt (D) |
| Conversion, capture et couleurs | **Converseen (D)** | Switcheroo (F), Curtail (F), Flameshot (D), Ksnip (D), Gradia (F), Gpick (D), KColorChooser (D, Plasma seulement), Profils de couleurs (D, Plasma seulement) |
| Lecteur vidéo | **VLC (D)** | mpv (D), Haruna (D, Plasma seulement), Celluloid (D, Xfce, GNOME seulement), SMPlayer (D), Clapper (F), Kaffeine (D, Plasma seulement) |
| Montage vidéo | **Kdenlive (D)** | Shotcut (D), OpenShot (D), Flowblade (D), Pitivi (D), Olive (F), LosslessCut (F), Video Trimmer (F) |
| Conversion vidéo et disques | **HandBrake (D)** | Avidemux (F), MKVToolNix (D), MakeMKV (F P), DeVeDe (D), K3b (D, Plasma seulement), Brasero (D, Xfce, GNOME seulement), MediaInfo (D) |
| Enregistrement d'écran et diffusion | **OBS Studio (D)** | GPU Screen Recorder (F), Kooha (F), SimpleScreenRecorder (D), vokoscreenNG (D) |
| Sous-titres | **Subtitle Composer (D)** sous Plasma · **Gaupol (D)** sous Xfce, GNOME | Aegisub (D) |
| Animation 2D | **Pencil2D (D)** | Synfig Studio (F), OpenToonz (F), Glaxnimate (F), Natron (F) |
| Webcam | **Kamoso (D)** sous Plasma · **Snapshot (D)** sous Xfce, GNOME | Cheese (D, Xfce, GNOME seulement), Guvcview (D), Webcamoid (F), Cameractrls (F) |
| Médiathèque | **Kodi (D)** | Jellyfin Desktop (F), Plex (F P), FreeTube (F), Stremio (F) |
| Lecteur de musique | **Strawberry (D)** | Elisa (D, Plasma seulement), Rhythmbox (D, Xfce, GNOME seulement), Amberol (D, Xfce, GNOME seulement), Audacious (D), Clementine (D), Quod Libet (D), Tauon Music Box (F), fooyin (F), Lollypop (D, Xfce, GNOME seulement) |
| Musique en ligne, radio et podcasts | **Shortwave (D)** sous Xfce, GNOME · **Kasts (D)** sous Plasma | Spotify (F P), gPodder (D), Podcasts (GNOME) (F), Feishin (F), TIDAL Hi-Fi (F), Cozy (F) |
| Montage audio | **Audacity (D)** | Tenacity (F), KWave (D, Plasma seulement), mhWaveEdit (D) |
| Studio de musique | **Ardour (D)** | LMMS (D), Qtractor (D), Rosegarden (D), REAPER (F P), Bitwig Studio (F P), Mixxx (D), Hydrogen (D), Guitarix (D), Carla (F), Surge XT (F), ZynAddSubFX (D) |
| Partitions | **MuseScore (F)** | LilyPond (D), Frescobaldi (D), TuxGuitar (D) |
| Effets et réglages audio | **EasyEffects (D)** | qpwgraph (D), Helvum (F), Contrôle du volume (PulseAudio) (D) |
| Étiquettes et conversion audio | **MusicBrainz Picard (D)** | Kid3 (D), EasyTAG (D, Xfce, GNOME seulement), SoundConverter (D, Xfce, GNOME seulement), fre:ac (F), Sound Juicer (D, Xfce, GNOME seulement), Asunder (D, Xfce, GNOME seulement), SongRec (F) |

## 8. Jeu : lanceurs et outils

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Lanceurs | **Heroic (F)** | Lutris (F), Faugus Launcher (F), itch (F), Minigalaxy (D) |
| Proton et Wine | **ProtonPlus (F)** | ProtonUp-Qt (F), Protontricks (F), Winetricks (D) |
| Mesure et affichage | **GOverlay (D)** | MangoJuice (F), GameMode (D), vkBasalt (D) |
| Carte graphique | **LACT (F)** | CoreCtrl (D), nvtop (D), Pilotes Vulkan (Mesa) (D) |
| Manettes, souris et volants | **Piper (D)** | Solaar (D), Input Remapper (D), AntiMicroX (F), Oversteer (F), OpenRGB (F), ckb-next (D), jstest-gtk (D), Polychromatic (F) |
| Jeu à distance | **Moonlight (F)** | Steam Link (F P), Chiaki-ng (F), Greenlight (F), Sunshine (F) |
| Émulateur tout-en-un | **RetroArch (D)** | RetroDECK (F), ares (F), Mednafen (D) |
| Émulateur par console | **Dolphin (F)** | PCSX2 (F), PPSSPP (F), RPCS3 (F), shadPS4 (F), DuckStation (F P), Cemu (F), Azahar (F), melonDS (F), mGBA (D), Flycast (F), xemu (F), Snes9x (F P), MAME (D) |
| Jeux de PC anciens | **ScummVM (D)** | DOSBox-X (D), DOSBox Staging (F) |
| Bibliothèque, sauvegardes et mods | **Ludusavi (F)** | Steam ROM Manager (F), SGDBoop (F), Limo (F) |
| Voix | **Mumble (D)** | TeamSpeak (F P) |
| Diffusion en direct | **Chatterino (F)** | Streamlink (D) |

## 9. Sécurité et confidentialité

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Mots de passe | **KeePassXC (D)** | Bitwarden (F P), Proton Pass (F), Secrets (D, Xfce, GNOME seulement), QtPass (D) |
| Codes à usage unique | **Ente Auth (F)** | Authenticator (F), Keysmith (D, Plasma seulement), OTPClient (D, Xfce, GNOME seulement) |
| Chiffrement de fichiers | **Kleopatra (D)** sous Plasma · **Mots de passe et clés (Seahorse) (D)** sous Xfce, GNOME | Cryptomator (F), SiriKali (F), Coffres Plasma (D, Plasma seulement) |
| VPN | **WireGuard (D)** | OpenVPN (D), Proton VPN (F) |
| Métadonnées | **Nettoyeur de métadonnées (D)** | mat2 (D) |
| Analyse | **ClamAV (D)** | ClamTk (D), Lynis (D) |
| Pare-feu et droits | **Flatseal (F)** | OpenSnitch (D), USBGuard (D) |

## 10. Sauvegarde et disques

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Sauvegarde | **Kup (D)** sous Plasma · **Sauvegardes (Déjà Dup) (D)** sous Xfce, GNOME | Vorta (D), Pika Backup (F), Back In Time (D), restic (D), Grsync (D), luckyBackup (D) |
| Partitions et images | **GParted (D)** | Gestionnaire de partitions KDE (D, Plasma seulement), Disques (GNOME) (D), Clonezilla (D), Impression (F), Fedora Media Writer (F), Écriture d'images ISO (KDE) (D, Plasma seulement) |
| Récupération de données | **TestDisk et PhotoRec (D)** | GNU ddrescue (D), foremost (D) |
| Espace disque et doublons | **Filelight (D)** sous Plasma · **Analyseur d'utilisation des disques (Baobab) (D)** sous Xfce, GNOME | QDirStat (D), ncdu (D), Czkawka (F), fdupes (D) |

## 11. Système et matériel

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| État du PC | **Mission Center (F)** | Ressources (F), btop (D), htop (D), KSystemLog (D, Plasma seulement), Journaux (GNOME) (D, Xfce, GNOME seulement), smartmontools (D) |
| Matériel | **CPU-X (D)** | HardInfo (D), inxi (D), fastfetch (D), GPU-Viewer (F), lm-sensors (D), Micrologiciels (fwupd) (D) |
| Ventilateurs, batterie, lumière | **PowerTOP (D)** | ddcui (D) |
| Tests du matériel | **Memtest86+ (D)** | stress-ng (D), KDiskMark (D) |
| Fichiers et archives | **Double Commander (D)** | Krusader (D, Plasma seulement), Midnight Commander (D), FSearch (D), Catfish (D, Xfce, GNOME seulement), KRename (D, Plasma seulement), Archives RAR (unar) (D), PeaZip (F) |
| Terminal | **Yakuake (D)** sous Plasma · **Guake (D)** sous Xfce, GNOME | kitty (D), Alacritty (D), Terminator (D, Xfce, GNOME seulement), Tilix (D, Xfce, GNOME seulement), tmux (D), Zsh (D), Fish (D), Starship (D) |
| Applications | **Gear Lever (F)** | Warehouse (F), Synaptic (D, Xfce, GNOME seulement) |
| Impression | **HPLIP (D)** | Pilotes Epson (D) |

## 12. Développement et IA locale

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Éditeur de code | **VSCodium (F)** | Visual Studio Code (F P), Zed (F), Kate (D, Plasma seulement), Neovim (D), Emacs (D), Geany (D, Xfce, GNOME seulement), Vim (D), Helix (D), Lapce (F) |
| Environnement de développement complet | **PyCharm Community (F)** | IntelliJ IDEA Community (F), Android Studio (F P), KDevelop (D, Plasma seulement), Qt Creator (D), GNOME Builder (D, Xfce, GNOME seulement), Code::Blocks (D), Arduino IDE (F), Thonny (D), Spyder (D), Lazarus (D) |
| Git et comparaison | **Git (D)** | GitHub CLI (D), Git Cola (D), gitg (D, Xfce, GNOME seulement), GitKraken (F P), Gittyup (F), Meld (D), KDiff3 (D), lazygit (D) |
| Langages de programmation | **C et C++ (D)** | Python (D), Node.js (D), Rust (D), Go (D), Java (D), PHP (D), Ruby (D) |
| Conteneurs | **Podman et Distrobox (D)** | Podman Desktop (F), Docker (D), Pods (F), BoxBuddy (F) |
| Bases de données et API | **DBeaver (F)** | DB Browser for SQLite (D), Beekeeper Studio (F), Bruno (F P), Postman (F P), Insomnia (F) |
| Création de jeux | **Godot (F)** | Tiled (D), GDevelop (F), Unity Hub (F P) |
| Documentation et analyse | **Zeal (D)** | ImHex (F), Okteta (D, Plasma seulement), KCachegrind (D, Plasma seulement), Valgrind (D), GDB (D) |
| Discussion avec une IA locale | **Alpaca (F)** | GPT4All (F), Jan (F), Newelle (F) |
| Voix et dictée | **Speech Note (F)** | – |

## 13. Virtualisation et Windows

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Machines virtuelles | **Machines (GNOME Boxes) (D)** sous Xfce, GNOME · **Gestionnaire de machines virtuelles (D)** sous Plasma | Quickemu (D) |
| Programmes Windows | **Bottles (F)** | Wine (D), PlayOnLinux (D) |

## 14. 3D, CAO et électronique

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| CAO | **FreeCAD (F)** | OpenSCAD (D), LibreCAD (D), SolveSpace (D), LeoCAD (D), Sweet Home 3D (D) |
| Impression 3D | **PrusaSlicer (F)** | OrcaSlicer (F), Cura (F), Bambu Studio (F) |
| Modélisation 3D | **Blender (D)** | Wings 3D (D), Goxel (D), MeshLab (D), Blockbench (F) |
| Électronique | **KiCad (F)** | Fritzing (D), LibrePCB (D), ngspice (D), PulseView (D), Logisim-evolution (F) |

## 15. Sciences

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Calcul | **Qalculate! (D)** | SpeedCrunch (F), GNU Octave (D), wxMaxima (D), Cantor (D, Plasma seulement), Scilab (D), LabPlot (D, Plasma seulement), KmPlot (D, Plasma seulement) |
| Statistiques | **R (D)** | RKWard (D, Plasma seulement), JASP (F), PSPP (D), Orange (D) |
| Cartes | **QGIS (D)** | Marble (D, Plasma seulement), JOSM (D), Cartes (GNOME) (D, Xfce, GNOME seulement), QMapShack (D), GPXSee (F), Organic Maps (F) |
| Astronomie et chimie | **Stellarium (D)** | KStars (D, Plasma seulement), Kalzium (D, Plasma seulement), Avogadro (D) |
| Généalogie | **Gramps (D)** | – |

## 16. Famille et école

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Temps d'écran | **Timekpr-nExt (D)** | – |
| École et enfants | **GCompris (D)** | Tux Paint (D), KTouch (D, Plasma seulement), Scratch (TurboWarp) (F), KTurtle (D, Plasma seulement), OpenBoard (D), Kig (D, Plasma seulement), Minuet (D, Plasma seulement), Klavaro (D) |

## 17. Radio, maison et divers

Éditions : kit, den, frenzy, hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Radio logicielle | **Gqrx (D)** | GNU Radio (D), CHIRP (D) |
| Cuisine, santé, habitudes | **Recettes (GNOME) (D)** sous Xfce, GNOME · **RSIBreak (D)** sous Plasma | Safe Eyes (F), Workrave (D), Blanket (D, Xfce, GNOME seulement) |
| Accessibilité | **KMagnifier (D)** sous Plasma · **Onboard (D)** sous Xfce, GNOME | KMouseTool (D, Plasma seulement), KMouth (D, Plasma seulement), Clavier Maliit (D, Plasma seulement) |

## 18. Hunter : à ajouter

Éditions : hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Données volumineuses | – | Échantillons de forensique (D) |
| Calcul sur carte graphique | – | Calcul AMD (ROCm) (D) |

## 19. Labo : preuves, disques et analyse

Éditions : hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Acquisition | – | guymager (D), ewf-tools (D), dc3dd (D), dcfldd (D), ddrescueview (D), hashdeep (D), xmount (D), afflib-tools (D), blktrace (D), hdparm (D), nvme-cli (D), sg3-utils (D), lshw (D), dmidecode (D), ssdeep (D), AVML (É) |
| Disques et fichiers | – | sleuthkit (D), plaso (D), yara (D), regripper (D), reglookup (D), chntpw (D), scalpel (D), magicrescue (D), recoverjpeg (D), rifiuti2 (D), ext4magic (D), dislocker (D), pst-utils (D), undbx (D), apfsprogs (D), libvshadow-utils (D), libbde-utils (D), libfsntfs-utils (D), libfsapfs-utils (D), libfvde-utils (D), libluksde-utils (D), libesedb-utils (D), libevtx-utils (D), libevt-utils (D), libregf-utils (D), liblnk-utils (D), libmsiecf-utils (D), libvhdi-utils (D), libvmdk-utils (D), libqcow-utils (D), libfsxfs-utils (D), libfsext-utils (D), libfshfs-utils (D), libscca-utils (D) |
| Mémoire et incidents | – | aeskeyfind (D), rsakeyfind (D), unhide (D), rkhunter (D), chkrootkit (D), Volatility 3 (É), Symboles Windows pour Volatility 3 (É), Velociraptor (É), Hayabusa (É), Chainsaw (É) |
| Mobile | – | adb (D), fastboot (D), libimobiledevice-utils (D), libplist-utils (D), ifuse (D), ideviceinstaller (D), apktool (D), androguard (D), heimdall-flash (D), ALEAPP (É), iLEAPP (É), MVT (logiciels espions) (É) |
| Logiciels malveillants | – | edb-debugger (D), binwalk (D), upx-ucl (D), strace (D), ltrace (D), readpe (D), wabt (D), checksec (D), nasm (D), patchelf (D), capa (É), FLOSS (É), oletools (É), Ghidra (É) |
| Dossier et rapport | – | gtkhash (D), asciinema (D), pandoc (D), weasyprint (D) |

## 20. Attaque : réseau, web et accès

Éditions : hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Pentest réseau | – | wireshark (D), tshark (D), tcpdump (D), tcpflow (D), ngrep (D), suricata (D), ettercap-graphical (D), dsniff (D), netsniff-ng (D), mtr-tiny (D), traceroute (D), whois (D), bind9-dnsutils (D), ncat (D), socat (D), p0f (D), ssldump (D), tcpreplay (D), proxychains4 (D), torsocks (D), hping3 (D), fping (D), sslsplit (D), nmap (D), ncrack (D), masscan (D), arp-scan (D), netdiscover (D), dnsrecon (D), dnsenum (D), fierce (D), onesixtyone (D), snmp (D), ike-scan (D), sshuttle (D), rlwrap (D), weevely (D), swaks (D) |
| Active Directory | – | python3-impacket (D), smbclient (D), smbmap (D), ldap-utils (D), nbtscan (D), krb5-user (D), freerdp3-x11 (D), samdump2 (D), NetExec (É), Ligolo-ng (É), evil-winrm-py (É) |
| Pentest web | – | sqlmap (D), ffuf (D), gobuster (D), dirb (D), dirsearch (D), whatweb (D), wfuzz (D), wafw00f (D), sslscan (D), testssl.sh (D), cadaver (D), jq (D), httpie (D), postgresql-client (D), default-mysql-client (D), redis-tools (D), Nuclei (É), httpx (É), Subfinder (É), feroxbuster (É), Amass (É), mitmproxy (É) |
| Mots de passe | – | hashcat (D), john (D), hydra (D), medusa (D), crunch (D), cewl (D), hashid (D), ophcrack (D), fcrackzip (D), pdfcrack (D), rarcrack (D), bruteforce-luks (D), bruteforce-salted-openssl (D) |
| Sans-fil et radio | – | aircrack-ng (D), hcxtools (D), hcxdumptool (D), bettercap (D), reaver (D), pixiewps (D), wifite (D), cowpatty (D), bully (D), hostapd (D), iw (D), btscanner (D), ubertooth (D), rtl-sdr (D), rtl-433 (D), hackrf (D), inspectrum (D), multimon-ng (D), mfoc (D), mfcuk (D), libnfc-bin (D) |

## 21. Enquête : sources ouvertes

Éditions : hunter.

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| OSINT | – | sherlock (D), recon-ng (D), instaloader (D), gpsbabel (D), httrack (D), urlwatch (D), graphviz (D), geoip-bin (D), mmdb-bin (D), Maigret (É), PhoneInfoga (É), SingleFile (É) |
| Médias et images | – | libimage-exiftool-perl (D), exiv2 (D), yt-dlp (D), gallery-dl (D), ffmpeg (D), imagemagick (D), zbar-tools (D), tesseract-ocr (D), steghide (D), stegseek (D), stegsnow (D), outguess (D), tesseract-ocr-fra (D) |

## Équivalents Windows

Tirés du champ `windows` : la recherche de `gulo setup` les comprend, et le thème « Je viens de Windows » les montre ligne par ligne.

| Sous Windows | Dans GulOS |
|---|---|
| 7-Zip | PeaZip |
| Ableton Live | Bitwig Studio |
| Acrobat | PDF Arranger, Xournal++, Okular |
| Adobe Reader | Okular |
| After Effects | Natron |
| AnyDesk | AnyDesk |
| ArcGIS | QGIS |
| Aseprite | LibreSprite |
| AutoCAD | FreeCAD, LibreCAD |
| Bloc-notes | Kate |
| Bureau à distance Windows | KRDC, Remmina |
| Calculatrice | Qalculate! |
| Capture d'écran | Flameshot, Ksnip |
| Ciel | GnuCash |
| Clip Studio Paint | Krita |
| CorelDRAW | Inkscape |
| CPU-Z | CPU-X |
| CrystalDiskMark | KDiskMark |
| DaVinci Resolve | Kdenlive |
| Delphi | Lazarus |
| Discord | Discord |
| Dropbox | Dropbox |
| Epson Print | Pilotes Epson |
| Equalizer APO | EasyEffects |
| Evernote | Joplin |
| Everything | FSearch |
| Excel | LibreOffice, OnlyOffice, WPS Office, Gnumeric |
| Finale | MuseScore |
| FL Studio | LMMS |
| Gestion des disques | GParted |
| Gestionnaire des tâches | Mission Center, Ressources |
| Google Chrome | Firefox, Chromium |
| Google Drive | Nextcloud |
| GPU-Z | GPU-Viewer |
| Greenshot | Flameshot, Ksnip |
| Groove Musique | Elisa |
| Guitar Pro | TuxGuitar |
| HandBrake | HandBrake |
| Historique des fichiers | Kup, Sauvegardes (Déjà Dup) |
| HP Smart | HPLIP |
| HWMonitor | lm-sensors |
| Illustrator | Inkscape |
| InDesign | Scribus |
| Internet Download Manager | KGet, Persepolis, uGet |
| IrfanView | nomacs |
| iTunes | Strawberry |
| KeePass | KeePassXC |
| Kindle | Calibre |
| LastPass | KeePassXC |
| Lightroom | darktable, RawTherapee, digiKam |
| MakeMKV | MakeMKV |
| MATLAB | GNU Octave, Scilab |
| MemTest86 | Memtest86+ |
| Microsoft Edge | Firefox |
| Microsoft Teams | Teams pour Linux |
| Money | HomeBank |
| Movie Maker | Kdenlive, OpenShot |
| Nero | K3b, Brasero |
| Notepad++ | Kate, Geany |
| Notion | Obsidian |
| Numériseur Windows | Skanpage, Numériseur de documents |
| OBS Studio | OBS Studio |
| Observateur d'événements | KSystemLog, Journaux (GNOME) |
| Office | LibreOffice |
| OneDrive | Nextcloud |
| OneNote | Joplin, Obsidian, CherryTree |
| Outil Capture | Flameshot |
| Outlook | Thunderbird, Evolution |
| Paint | Dessin (Drawing), KolourPaint |
| Paint.NET | GIMP, Pinta |
| PDFsam | PDF Arranger |
| Photos | Gwenview, Loupe |
| Photoshop | GIMP, Krita |
| PowerPoint | LibreOffice, OnlyOffice, WPS Office |
| Premiere | Kdenlive, Shotcut |
| Prime95 | stress-ng |
| Publisher | Scribus |
| PuTTY | PuTTY |
| Recuva | TestDisk et PhotoRec |
| Rufus | Fedora Media Writer, Écriture d'images ISO (KDE) |
| Sage | GnuCash |
| Scrivener | Manuskript |
| Sibelius | MuseScore |
| SolidWorks | FreeCAD |
| Speccy | HardInfo |
| Spotify | Spotify |
| SPSS | JASP, PSPP |
| SumatraPDF | Okular |
| TeamViewer | RustDesk, AnyDesk |
| Total Commander | Double Commander, Krusader |
| uTorrent | qBittorrent |
| Visio | draw.io, Dia |
| Visual Studio Code | VSCodium, Visual Studio Code |
| VLC | VLC |
| WhatsApp | Signal, ZapZap |
| Winamp | Audacious |
| WinDirStat | Filelight, Analyseur d'utilisation des disques (Baobab), QDirStat |
| Windows Mail | Thunderbird |
| Windows Media Player | VLC |
| WinMerge | Meld, KDiff3 |
| WinRAR | Archives RAR (unar), PeaZip |
| WinSCP | FileZilla |
| Word | LibreOffice, OnlyOffice, WPS Office, AbiWord |
| XMind | Freeplane |
| XnConvert | Converseen |
| Zoom | Zoom |
