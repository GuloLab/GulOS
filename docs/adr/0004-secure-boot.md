# ADR 0004 : Secure Boot

**Statut :** accepté (2026-12-18)

**Décision.** Chaîne signée Debian pour toutes les éditions : shim, GRUB, noyau. Aucun shim propre à GulOS.
L'option Ubuntu de Frenzy (ADR 0003) utiliserait la chaîne complète d'Ubuntu, sans mélange avec celle de Debian.

**Chargeur de secours.** `EFI/BOOT` reçoit aussi shim et GRUB signés, posés par `grub-install` et renouvelés par les
mises à jour : le PC démarre même si le firmware a perdu son entrée.

**Pourquoi.** Trixie fournit shim 16.1-2, que le wiki Debian décrit comme signé avec les autorités
Microsoft 2011 et 2023. La première a expiré en juin 2026 ; les binaires déjà signés restent valides.

**Limites.**
- Option Ubuntu : shim 15.8 signé par la seule autorité de 2011. Un PC qui n'accepte que 2023 le refuserait ; à
  signaler avant de proposer l'option.
- Le module NVIDIA compilé sur place demande une clé MOK enrôlée par l'utilisateur. Le pilote
  propriétaire n'est donc pas utilisable en live avec Secure Boot actif, sauf clé déjà enrôlée.
- Certains firmwares défectueux refusent un shim à double signature : prévoir une note de dépannage.
