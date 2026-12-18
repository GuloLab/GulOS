# ADR 0001 : base Debian 13

**Statut :** accepté (2026-12-18)

**Décision.** Toutes les éditions reposent sur Debian 13 (13.8 à ce jour).

**Pourquoi.** Parrot 7, Tails 7 et Whonix 18 utilisent la même base ; les dépôts Parrot, Whonix et
Kicksecure pour cette version répondent. Une base Arch serait plus fraîche pour le jeu, mais
éloignerait les éditions forensic et anonyme de leurs références.

**Conséquences.** Les composants trop anciens ou absents passent par `gulo-hw` ou `gulo-tools`
(ADR 0003). Aucun dépôt Kali, Parrot ou sid n'est ajouté au système livré.
