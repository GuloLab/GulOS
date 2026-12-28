# ADR 0003 : noyau, graphismes et outils absents de Debian

**Statut :** accepté pour le noyau (2026-12-18) , `gulo-tools` et Mesa (2026-12-22) ; NVIDIA proposé

**Décision.**
- **Noyau : Debian (backports) pour toutes les éditions**, sans recompilation. Celui d'Ubuntu est réservé à
  Frenzy, en option. Le noyau 7.3.4 de Debian active NTSYNC (`=m`) et `sched_ext` (`=y`), vérifié dans l'ISO de Kit.
- **Mesa : backports Debian** pour Den et Frenzy ; Kit garde celui de trixie (ADR 0006).
- **NVIDIA : dépôt officiel NVIDIA pour Debian 13** (nvidia-open 620.70.10). Debian en est resté
  à 550.163, même dans sid. Les cartes trop anciennes pour les modules ouverts sont à traiter à part.
- **`gulo-tools` recompile sur Debian 13 les sources de Kali, sinon de Parrot** (`tools/gulo-tools/construire`).
  Aucun dépôt ni binaire de ces distributions dans le système : seules leurs sources, signature du dépôt et empreintes
  vérifiées, compilées sans réseau. Un paquet qui remplacerait un paquet de Debian n'est pas construit. Les
  rétroportages de Debian ne servent qu'à compiler (debhelper, Go, Rust). Ce qu'aucun des deux ne fournit
  (ordonnanceurs scx, Volatility 3 récent, Autopsy 4) reste à empaqueter. Leurs mises à jour : [ADR 0012](0012-depot-gulos.md).

**Pourquoi Debian.** Son shim est signé par les autorités Microsoft de 2011 et 2023, celui d'Ubuntu par la seule
autorité de 2011 : un PC qui n'accepte que 2023 refuserait l'ISO sous Secure Boot.

**Conséquence.** Pas de noyau maison, donc Secure Boot fonctionne sans clé MOK, sauf avec NVIDIA
(ADR 0004). `gulo-hw` se réduit à une sélection de backports et au pilote NVIDIA.

**Risque.** Compatibilité de chaque pilote NVIDIA avec chaque noyau backports : à tester avant
toute mise à jour publiée.

**À mesurer en phase 3 : l'option Ubuntu de Frenzy.** Objectif : le frame pacing. Comparer (1) Debian
d'origine, 250 Hz ; (2) Debian avec `preempt=full` et un ordonnanceur `sched_ext` ; (3) le noyau signé
d'Ubuntu 26.04 LTS. L'option n'est livrée que si elle apporte un gain mesuré et que les conditions ci-dessous
sont levées.

Relevé le 2026-12-18 dans les paquets publiés (7.0.0-48, base 7.0.14) : `HZ=1000`,
`PREEMPT_DYNAMIC=y`, `SCHED_CLASS_EXT=y`, `NTSYNC=m`. Ubuntu fournit aussi des modules NVIDIA ouverts
précompilés et signés (620.73.04), ce qui éviterait la clé MOK.

Conditions à lever avant de livrer l'option :
- shim et GRUB d'Ubuntu obligatoires (dossier `EFI/ubuntu`, voir ADR 0006) ;
- **shim 15.8 signé par la seule autorité Microsoft 2011** (signatures extraites des binaires le
  2026-12-18 ; celui de Debian porte 2011 et 2023). Un PC qui n'accepte que 2023 refuserait l'ISO sous
  Secure Boot. Aucun shim plus récent dans resolute-updates ni resolute-proposed ;
- bibliothèques NVIDIA de version identique aux modules : vérifier leur installation sur Debian 13 ;
- dans Master, le GRUB de Debian doit pouvoir lancer la chaîne d'Ubuntu sous Secure Boot ;
- conditions de redistribution des binaires de Canonical.

Épinglage APT strict : seuls noyau, modules NVIDIA, shim et GRUB viendraient d'Ubuntu.

**Essai sur Kit (2026-12-18).** Un noyau Ubuntu unique pour toutes les éditions a été envisagé puis essayé.
ISO live, installation et démarrage du système installé réussis sous Secure Boot (QEMU), avec le noyau
Debian comme avec celui d'Ubuntu. La signature du shim a fait écarter le noyau Ubuntu unique.
