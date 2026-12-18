# ADR 0005 : édition Master

**Statut :** proposé, modifie le prompt initial

**Décision.**
- **Master live :** une couche SquashFS commune et une par édition. live-boot le permet nativement :
  `module=hunter` lit la liste des couches dans `filesystem.hunter.module`.
- **Master installé :** Den et Frenzy, plus les outils de Hunter.
- **Ghost et le boot forensic restent réservés à la clé USB.**

**Pourquoi cet écart.** Le prompt demande un boot forensic qui ne monte aucun disque, y compris
celui de GulOS. C'est impossible depuis un système installé, puisque sa racine est sur ce disque.
Même problème pour Ghost : démarrer depuis le disque interne contredit l'absence de trace.

**Alternative écartée pour la v1.** Une image live sur une partition dédiée, copiée en RAM
(`toram`) puis démontée. Le disque est tout de même lu au démarrage, donc la garantie est plus faible.
