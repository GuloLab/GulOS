# ADR 0004 : Secure Boot

**Statut :** proposé

**Décision.** Chaîne signée Debian : shim, GRUB, noyau. Aucun shim propre à GulOS.

**Pourquoi.** Trixie fournit shim 16.1-2, que le wiki Debian décrit comme signé avec les autorités
Microsoft 2011 et 2023. La première a expiré en juin 2026 ; les binaires déjà signés restent valides.

**Limites.**
- Le module NVIDIA compilé sur place demande une clé MOK enrôlée par l'utilisateur. Le pilote
  propriétaire n'est donc pas utilisable en live avec Secure Boot actif, sauf clé déjà enrôlée.
- Certains firmwares défectueux refusent un shim à double signature : prévoir une note de dépannage.
