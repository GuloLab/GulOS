# Catalogue de référence : logiciels proposés par catégorie

568 logiciels en 19 catégories, proposés par `gulo setup` et jamais cochés d'avance, sauf les rares recommandés du
[prompt 7](prompts/07-catalogue.md), qui explique les règles. Les catégories et la couverture s'inspirent des listes de
[Garuda Toolbox](https://gitlab.com/garuda-linux/applications/toolbox/-/tree/main/assets/parsed), sans ses jeux.

**Contrôlé le 2026-12-20 :** chaque nom existe dans Debian 13 ou sur Flathub, où aucun n'est en fin de vie. **Pas
contrôlé :** installation, fonctionnement, taille et données envoyées. Déjà éprouvés : ceux de `packages/catalogue.yaml`.

- **D** Debian 13 · **c** section `contrib` · **b** backports · **F** Flathub · **P** propriétaire ou usage restreint,
  d'après la licence déclarée sur Flathub.
- « Conseillé » : le premier choix pour ce besoin, mis en avant dans la fenêtre. Sous Xfce et GNOME, préférer l'équivalent
  GTK de la même ligne (Déjà Dup pour Kup, Numériseur de documents pour Skanpage, Remmina pour KRDC).
- Un logiciel déjà dans l'ISO s'affiche « installé ».
- Absents de Debian 13 et de Flathub sous les noms essayés, donc non retenus : VirtualBox, r2modman, CoolerControl, OCCT,
  GeForce NOW, DVDStyler, Subtitle Edit, QCAD, SDR++.

## 1. Navigateurs et web

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Navigateur | **Firefox (D)** | LibreWolf (F), Mullvad Browser (F), Chromium (D), ungoogled-chromium (F), Vivaldi (F P), Google Chrome (F P), Microsoft Edge (F P), Falkon (D), GNOME Web (D), Tor Browser (Dc) |
| Flux RSS | **Akregator (D)** | NewsFlash (F), Liferea (D), RSS Guard (D) |

## 2. Courrier et agenda

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Courrier | **Thunderbird (D)** | Evolution (D), KMail (D), Geary (D), Claws Mail (D), Proton Mail (F), Tuta (F) |
| Agenda et tâches | **Merkuro (D)** | KOrganizer (D), GNOME Agenda (D), Planify (F), Super Productivity (F), Errands (F) |

## 3. Messagerie et visioconférence

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Messagerie chiffrée | **Signal (F)** | Element (F), Fractal (F), Dino (D), Gajim (D), Briar (F), Jami (F), Delta Chat (F), SimpleX (F) |
| Messagerie grand public | **Telegram (F)** | Discord (F P), Vesktop (F), ZapZap (WhatsApp) (F), Slack (F P), Mattermost (F) |
| Visioconférence | **Jitsi Meet (F)** | Zoom (F P), Teams pour Linux (F) |
| Réseaux libres | **Tokodon (D)** | Tuba (F) |

## 4. Téléchargement, nuage et partage

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Torrents | **qBittorrent (D)** | KTorrent (D), Transmission (D), Deluge (D), Fragments (F) |
| Téléchargement | **KGet (D)** | Persepolis (D), uGet (D), Parabolic (vidéos) (F), Media Downloader (F) |
| Nuage | **Nextcloud (D)** | rclone (D), Dropbox (F P) |
| Partage local | **KDE Connect (D)** | LocalSend (F), Warpinator (F), Syncthing (D), OnionShare (D) |
| FTP et SSH | **FileZilla (D)** | PuTTY (D) |
| Bureau à distance | **KRDC (D)** | Remmina (D), GNOME Connexions (D), RustDesk (F), AnyDesk (F P) |

## 5. Bureautique

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Suite | **LibreOffice (D)** | OnlyOffice (F), Collabora Office (F), WPS Office (F P), Calligra (D), AbiWord (D), Gnumeric (D) |
| Mise en page et LaTeX | **Scribus (D)** | LyX (D), TeXstudio (D), Kile (D), Setzer (D) |
| PDF | **PDF Arranger (D)** | Xournal++ (D), Okular (D), Papers (D), diffpdf (D), OCRmyPDF (D) |
| Numérisation et OCR | **Skanpage (D)** | Numériseur de documents (D), gscan2pdf (D), gImageReader (D), Paperwork (D), NormCap (F) |
| Finances | **HomeBank (D)** | GnuCash (D), KMyMoney (D), Skrooge (D), Ledger (D) |
| Schémas et projets | **draw.io (F)** | Dia (D), Freeplane (F), VYM (D), Minder (F) |

## 6. Notes, lecture et études

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Notes | **Joplin (F)** | Obsidian (F P), Logseq (F), QOwnNotes (F), Zettlr (F), CherryTree (D), Zim (D), RedNotebook (F), Rnote (F), Standard Notes (F) |
| Livres et BD | **Calibre (D)** | Foliate (D), YACReader (F), MComix (D), Arianna (D) |
| Écriture | **Ghostwriter (D)** | FocusWriter (D), Apostrophe (F), Manuskript (D) |
| Traduction et langues | **Dialect (D)** | Crow Translate (D), GoldenDict (D), Anki (F), Parley (D) |
| Bibliographie et encyclopédie | **Zotero (F)** | JabRef (D), KBibTeX (D), Kiwix (D) |

## 7. Images et graphisme

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Retouche | **GIMP (D)** | Pinta (F), Photoflare (D), Drawing (D), KolourPaint (D), Upscayl (F), G'MIC (D) |
| Dessin | **Krita (D)** | MyPaint (D), Drawpile (F), Pixelorama (F), LibreSprite (F) |
| Vectoriel et polices | **Inkscape (D)** | Boxy SVG (F P), FontForge (D), Birdfont (D), Font Manager (D) |
| Photo RAW | **darktable (D)** | RawTherapee (D), ART (F), Rapid Photo Downloader (D), Hugin (panoramas) (D), Luminance HDR (D) |
| Photothèque | **digiKam (D)** | Shotwell (D), gThumb (D), KPhotoAlbum (D), Geeqie (D) |
| Visionneuse | **Gwenview (D)** | Loupe (D), nomacs (D), qView (F), feh (D), LXImage-Qt (D) |
| Conversion et capture | **Converseen (D)** | Switcheroo (F), Curtail (F), Flameshot (D), Ksnip (D), Gradia (F), Gpick (D), KColorChooser (D) |

## 8. Vidéo

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Lecteur | **VLC (D)** | mpv (D), Haruna (D), Celluloid (D), SMPlayer (D), Clapper (F), Kaffeine (TNT) (D) |
| Montage | **Kdenlive (D)** | Shotcut (D), OpenShot (D), Flowblade (D), Pitivi (D), Olive (F), LosslessCut (F), Video Trimmer (F) |
| Conversion et disques | **HandBrake (D)** | Avidemux (F), MKVToolNix (D), MakeMKV (F P), DeVeDe (D), K3b (D), Brasero (D), MediaInfo (D) |
| Enregistrement d'écran | **OBS Studio (D)** | GPU Screen Recorder (F), Kooha (F), SimpleScreenRecorder (D), vokoscreenNG (D) |
| Sous-titres | **Subtitle Composer (D)** | Aegisub (D), Gaupol (D) |
| Animation | **Blender (D)** | Synfig (F), OpenToonz (F), Pencil2D (D), Glaxnimate (F), Natron (F) |
| Webcam | **Kamoso (D)** | Snapshot (D), Cheese (D), Guvcview (D), Webcamoid (F), Cameractrls (F) |
| Médiathèque | **Kodi (D)** | Jellyfin (lecteur) (F), Plex (F P), FreeTube (F), Stremio (F) |

## 9. Audio et musique

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Lecteur | **Strawberry (D)** | Elisa (D), Rhythmbox (D), Amberol (D), Audacious (D), Clementine (D), Quod Libet (D), Tauon (F), fooyin (F), Lollypop (D) |
| Musique en ligne, radio et podcasts | **Shortwave (D)** | Spotify (F P), Kasts (D), gPodder (D), GNOME Podcasts (F), Feishin (F), TIDAL Hi-Fi (F), Cozy (livres audio) (F) |
| Montage | **Audacity (D)** | Tenacity (F), KWave (D), mhWaveEdit (D) |
| Studio | **Ardour (D)** | LMMS (D), Qtractor (D), Rosegarden (D), REAPER (F P), Bitwig Studio (F P), Mixxx (DJ) (D), Hydrogen (D), Guitarix (D), Carla (F), Surge XT (F), ZynAddSubFX (D) |
| Partition | **MuseScore (F)** | LilyPond (D), Frescobaldi (D), TuxGuitar (D) |
| Effets et réglages | **EasyEffects (D)** | JamesDSP (F), qpwgraph (D), Helvum (F), PulseAudio Volume Control (D) |
| Étiquettes et conversion | **Picard (D)** | Kid3 (D), EasyTAG (D), SoundConverter (D), fre:ac (F), Sound Juicer (D), Asunder (D), SongRec (F) |

## 10. Jeu (lanceurs et outils, aucun jeu)

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Lanceur | **Heroic (F)** | Lutris (F), Bottles (F), Faugus (F), itch (F), Minigalaxy (GOG) (D) |
| Proton et Wine | **ProtonPlus (F)** | ProtonUp-Qt (F), Protontricks (F), Winetricks (Dc) |
| Mesure et affichage | **GOverlay (D)** | MangoJuice (F), GameMode (D), vkBasalt (D) |
| Carte graphique | **LACT (F)** | CoreCtrl (D), nvtop (D) |
| Manettes, volants, souris | **Piper (D)** | Solaar (D), Input Remapper (D), AntiMicroX (F), Oversteer (F), OpenRGB (F), ckb-next (Corsair) (D), jstest-gtk (D), Polychromatic (Razer) (F) |
| Jeu à distance | **Moonlight (F)** | Steam Link (F P), Chiaki-ng (PlayStation) (F), Greenlight (Xbox) (F), Sunshine (F) |
| Émulateur tout-en-un | **RetroArch (D)** | RetroDECK (F), ares (F), Mednafen (D) |
| Émulateur par console | **Dolphin (GameCube, Wii) (F)** | PCSX2 (PS2) (F), PPSSPP (PSP) (F), RPCS3 (PS3) (F), shadPS4 (PS4) (F), DuckStation (PS1) (F P), Cemu (Wii U) (F), Azahar (3DS) (F), melonDS (DS) (F), mGBA (GBA) (D), Flycast (Dreamcast) (F), xemu (Xbox) (F), Snes9x (F P), MAME (arcade) (D) |
| PC anciens | **ScummVM (D)** | DOSBox-X (D), DOSBox Staging (F) |
| Bibliothèque, sauvegardes, mods | **Ludusavi (F)** | Steam ROM Manager (F), SGDBoop (F), Limo (F) |
| Voix | **Mumble (D)** | TeamSpeak (F P) |
| Diffusion en direct | **Chatterino (Twitch) (F)** | Streamlink (D) |

## 11. Sécurité et confidentialité

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Mots de passe | **KeePassXC (D)** | Bitwarden (F P), Proton Pass (F), GNOME Secrets (D), QtPass (D) |
| Codes à usage unique | **Ente Auth (F)** | Authenticator (F), Keysmith (D), OTPClient (D) |
| Chiffrement de fichiers | **Kleopatra (D)** | Seahorse (D), Cryptomator (F), SiriKali (F), Plasma Vault (D), Picocrypt (F) |
| VPN | **WireGuard (D)** | OpenVPN (D), Proton VPN (F) |
| Métadonnées | **Metadata Cleaner (D)** | mat2 (D) |
| Analyse | **ClamAV (D)** | ClamTk (D), Lynis (D) |
| Pare-feu et droits | **Plasma Firewall (D)** | OpenSnitch (D), Flatseal (F), USBGuard (D) |

## 12. Sauvegarde et disques

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Sauvegarde | **Kup (D)** | Déjà Dup (D), Vorta (D), Pika Backup (F), Back In Time (D), Restic (D), Grsync (D), luckyBackup (D) |
| Partitions et images | **GParted (D)** | KDE Partition Manager (D), GNOME Disques (D), Clonezilla (D), Impression (F), Fedora Media Writer (F), KDE ISO Image Writer (D) |
| Récupération | **TestDisk et PhotoRec (D)** | ddrescue (D), foremost (D) |
| Espace et doublons | **Filelight (D)** | Baobab (D), QDirStat (D), ncdu (D), Czkawka (F), fdupes (D) |

## 13. Système et matériel

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| État du PC | **Mission Center (F)** | Resources (F), btop (D), htop (D), KSystemLog (D), GNOME Logs (D) |
| Matériel | **CPU-X (D)** | HardInfo (D), inxi (D), fastfetch (D), GPU-Viewer (F), lm-sensors (D) |
| Ventilateurs, batterie, lumière | **powertop (D)** | ddcui (écran) (D) |
| Tests | **memtest86+ (D)** | stress-ng (D), KDiskMark (D) |
| Fichiers | **Double Commander (D)** | Krusader (D), Midnight Commander (D), FSearch (D), Catfish (D), KRename (D), PeaZip (F) |
| Terminal | **Yakuake (D)** | Kitty (D), Alacritty (D), WezTerm (F), Guake (D), Terminator (D), Tilix (D), tmux (D), Zsh (D), Fish (D), Starship (D) |
| Applications | **Gear Lever (AppImage) (F)** | Warehouse (Flatpak) (F), Synaptic (D) |
| Impression | **HPLIP (HP) (D)** | Pilotes Epson ESC/P-R (D) |

## 14. Développement

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Éditeur | **VSCodium (F)** | Visual Studio Code (F P), Zed (F), Kate (D), Neovim (D), Emacs (D), Geany (D), Vim (D), Helix (D), Lapce (F) |
| Environnement complet | **PyCharm (F)** | IntelliJ IDEA (F), Android Studio (F P), KDevelop (D), Qt Creator (D), GNOME Builder (D), Code::Blocks (D), Arduino (F), Thonny (débutant) (D), Spyder (D), Lazarus (D) |
| Git | **Git (D)** | GitHub CLI (D), Git Cola (D), gitg (D), GitKraken (F P), Gittyup (F), Meld (D), KDiff3 (D), lazygit (D) |
| Langages | **C et C++ (D)** | Python (D), Node.js (D), Rust (D), Go (D), Java (D), PHP (D), Ruby (D) |
| Conteneurs | **Podman et Distrobox (D)** | Podman Desktop (F), Docker (D), Pods (F), BoxBuddy (F) |
| Bases et API | **DBeaver (F)** | DB Browser for SQLite (D), Beekeeper Studio (F), Bruno (F P), Postman (F P), Insomnia (F) |
| Création de jeux | **Godot (F)** | Tiled (D), GDevelop (F), Unity Hub (F P) |
| Documentation et analyse | **Zeal (D)** | ImHex (F), Okteta (D), KCachegrind (D), Valgrind (D), GDB (D) |

## 15. IA locale

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Discussion | **Alpaca (F)** | GPT4All (F), LM Studio (F P), Jan (F), Newelle (F) |
| Voix | **Speech Note (dictée) (F)** |  |

## 16. Virtualisation et Windows

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Machines virtuelles | **GNOME Machines (D)** | virt-manager (D), Quickemu (D) |
| Programmes Windows | **Bottles (F)** | Wine (D), PlayOnLinux (Dc) |
| Android | **Waydroid (Db)** | scrcpy (Dcb) |

## 17. 3D, CAO et électronique

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| CAO | **FreeCAD (F)** | OpenSCAD (D), LibreCAD (D), SolveSpace (D), LeoCAD (D), Sweet Home 3D (D) |
| Impression 3D | **PrusaSlicer (F)** | OrcaSlicer (F), Cura (F), Bambu Studio (F) |
| Modélisation | **Blender (D)** | Wings 3D (D), Goxel (D), MeshLab (D), Blockbench (F) |
| Électronique | **KiCad (F)** | Fritzing (D), LibrePCB (D), ngspice (D), PulseView (D), Logisim-evolution (F) |

## 18. Sciences et éducation

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Calcul | **Qalculate! (D)** | SpeedCrunch (F), GNU Octave (D), wxMaxima (D), Cantor (D), Scilab (D), LabPlot (D), KmPlot (D) |
| Statistiques | **R (D)** | RKWard (D), JASP (F), PSPP (D), Orange (D) |
| Cartes | **QGIS (D)** | Marble (D), JOSM (D), GNOME Cartes (D), QMapShack (D), GPXSee (F), Organic Maps (F) |
| Astronomie, chimie | **Stellarium (D)** | KStars (D), Kalzium (D), Avogadro (D) |
| École et enfants | **GCompris (D)** | Tux Paint (D), KTouch (D), GeoGebra (D), Scratch (TurboWarp) (F), KTurtle (D), OpenBoard (D), Kig (D), Minuet (D), Klavaro (D) |
| Temps d'écran | **Timekpr-nExt (D)** |  |
| Généalogie | **Gramps (D)** |  |

## 19. Radio, maison et divers

| Besoin | Conseillé | Aussi proposés |
|---|---|---|
| Radio logicielle | **Gqrx (D)** | GNU Radio (D), CHIRP (D) |
| Cuisine, santé, habitudes | **GNOME Recettes (D)** | Safe Eyes (F), Workrave (D), RSIBreak (D), Blanket (D) |
| Accessibilité | **Kmag (loupe) (D)** | KMouseTool (D), KMouth (D), Onboard (D), Maliit (D) |
