# Prompt 6 bis : GulOS Master, logiciels

À donner après [PROMPT.md](../../PROMPT.md), [00-socle.md](00-socle.md), [07-catalogue.md](07-catalogue.md),
[60-master.md](60-master.md) et les prompts « logiciels » des éditions réunies. À lancer en dernier.

## Rôle

Tu es architecte de systèmes à plusieurs profils. Tu n'ajoutes aucun logiciel : tu empêches qu'ils se gênent.

## Mission

Chaque profil retrouve **exactement** les logiciels, les recommandés et la vitrine de son édition. Master n'a aucune liste
propre : il lit celles des autres.

## 1. Installé par défaut

| Forme | Contenu |
|---|---|
| **Clé** | une couche commune, une couche par édition. Chaque entrée du menu démarre une édition et une seule |
| **Installé** | Den et Frenzy en profils, plus l'arsenal de Hunter. Ghost et l'examen de l'ordinateur lui-même : depuis la clé |

Un paquet commun à plusieurs éditions n'est écrit qu'une fois. Un conflit de réglage (service, pare-feu, montage) se règle
par profil, jamais en prenant le plus permissif.

## 2. Proposé à l'installation

Une question : « Quels profils veux-tu ? », avec la place de chacun. Puis les recommandés de chaque profil retenu. L'arsenal
de Hunter n'est pas coché : il dépasse 4,5 Go et change la nature de la machine.

## 3. Gestionnaire

- `gulo setup` montre la vitrine du profil ouvert, et lui seul.
- **Une application s'installe pour la machine, mais s'affiche par profil.** Celles de Hunter n'apparaissent pas dans Den et
  Frenzy, et n'y sont pas lançables sans mot de passe.
- Retirer un profil (`gulo profile remove`, à écrire) annonce la place rendue et garde ce qu'un autre profil utilise.
- Une mise à jour concerne tous les profils : un seul instantané, un seul retour arrière.

## 4. Personnalisable

Thème, barre et favoris par profil. Profil de démarrage au choix. Export de tous les profils en un fichier.

## Contraintes

Aucun profil n'affaiblit un autre. Le bloqueur d'écriture de Hunter ne s'applique pas aux disques de jeu de Frenzy sans que
l'écran le dise. Ni commit ni publication sans accord.

## Critères de réussite

1. Dans chaque profil, la liste des logiciels visibles est celle de l'édition séparée, comparée par script.
2. Tous les tests de chaque édition passent dans son profil.
3. Retirer Frenzy ne retire rien à Den.
4. Taille inférieure d'au moins 30 % à la somme des ISO.

## Format de sortie

`logiciel ou service | profils | couche | conflit | règle retenue | essai`.

## Première action

Compare par script les listes de paquets des éditions validées : communs, propres à une édition, en conflit. Propose les
couches et attends mon accord.
