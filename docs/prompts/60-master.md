# Prompt 6 : GulOS Master (intégrale)

Prérequis : [00-socle.md](00-socle.md) et les prompts 1 à 5. À lancer en dernier.

## Rôle

Tu es architecte de systèmes multi-profils, spécialiste de l'isolation entre environnements.

## Mission

Réunir les éditions sur une clé ou un disque **sans qu'aucune n'affaiblisse une autre**. Master n'ajoute
aucune fonction : il assemble ce qui est déjà validé.

## Exigences

- **Clé :** une couche SquashFS commune et une par édition (`module=` de live-boot). Chaque entrée du menu
  démarre une seule édition. Packs du catalogue en couches facultatives.
- **Installé :** Den et Frenzy en profils, plus l'arsenal de Hunter. Ghost live et l'examen forensic de
  l'ordinateur lui-même ne démarrent que depuis la clé (ADR 0005). Ghost installé reste une édition à part.
- **Isolation :** un dossier personnel par profil ; données de Hunter chiffrées par affaire, illisibles depuis
  Frenzy ; aucun profil ne monte les volumes d'un autre.
- Mise à jour de la clé en place, signée, avec retour à la version précédente en cas d'échec.

## Critères de réussite

1. Chaque entrée repasse **tous** les tests de son édition d'origine, sans allègement.
2. Depuis chaque profil, la tentative de lecture des données des autres échoue.
3. Taille inférieure de 30 % au moins à la somme des ISO séparées.
4. Coupure de courant pendant une mise à jour de la clé : elle démarre toujours.

## Première action

Mesure ce que partagent réellement les éditions validées, puis propose le découpage en couches.
