# Frenzy : banc de mesure et référence

Répond à la première action de [prompts/20-frenzy.md](prompts/20-frenzy.md). Aucune optimisation n'est faite avant la
référence.

**État au 2026-12-19 :** `gulo-bench` écrit et essayé en VM. **Référence non mesurée** : il faut une vraie carte
graphique. En VM, l'image est calculée par le processeur ; ses chiffres ne disent rien du jeu.

## Ce qui est mesuré

| Mesure | Définition |
|---|---|
| Moyenne | Nombre d'images divisé par la durée |
| 1 % low | Cadence moyenne des 1 % d'images les plus lentes |
| p99, p99,9 | Temps sous lequel passent 99 % et 99,9 % des images |
| Écart entre images | Différence moyenne entre deux images qui se suivent |
| Saccades par minute | Images 1,5 fois plus longues que la médiane des 20 voisines, et plus longues d'au moins 4 ms |
| Puissance relevée | Ce que MangoHud lit : la carte graphique seulement, avec la version de Debian 13 (0.7.2) |

La latence d'entrée n'est pas mesurée : elle demande un capteur posé sur l'écran ou une caméra rapide.

**Verdict.** Une mesure n'est « mieux » que si les 5 passes d'après sont toutes meilleures que les 5 d'avant. Un réglage
est retenu si p99 ou les saccades sont mieux dans une scène au moins, pires dans aucune, sans perdre plus de 1 % de
moyenne.

**Charge de fond.** Simulée, pour être toujours la même : un quart des cœurs occupé, un réveil chaque milliseconde
(voix), 20 Mo/s écrits sur le disque (téléchargement). Le réseau n'est pas chargé.

## Faire la référence

Sur un PC avec une vraie carte graphique, branché sur secteur, session Plasma ouverte et autres applications fermées :

1. Démarrer l'ISO de Frenzy depuis une clé USB. Rien n'est écrit sur le disque du PC.
2. `gulo-bench reference debian` : environ 20 min, sans toucher au PC.
3. Copier le dossier `~/gulo-bench` sur une autre clé : il disparaît à l'arrêt du système live.

Pour un vrai jeu, sur un système installé, dans les options de lancement de Steam :
`gulo-bench run debian --passes 1 --attente 60 --duree 60 -- %command%`, puis jouer cinq fois la même scène.

Windows : relever la même scène avec PresentMon et poser les fichiers CSV dans `~/gulo-bench/windows/<scène>/`, avec le
même nom de scène. `gulo-bench compare debian windows` les lit.

## Limites

- La scène `vkmark` est légère : elle juge la régularité à cadence fixe, pas la puissance. Il faut de vrais jeux pour le
  critère de réussite du prompt.
- Steam est dans l'image avec ses pilotes 32 bits (390 Mio), que Valve exige encore.
- Steam ne s'installe pas dans le système live d'un PC de 6 Go de RAM : tout y est en mémoire, la place manque, et Steam
  accuse à tort le réseau. Son client envoie de lui-même des rapports de plantage à Valve.
- Sunshine (diffuser ses jeux) n'est pas au catalogue : le pare-feu de GulOS refuse les connexions entrantes, et ouvrir
  des ports demande une décision.
- Lutris vient de Flathub : ses auteurs ne prennent plus en charge la version de Debian (0.5.19), et le disent à l'ouverture.
- gamescope et MangoHud 32 bits sont installés mais non essayés : ils demandent une vraie carte graphique et un vrai jeu.
- NVIDIA : l'ISO n'a que le pilote libre (NVK). Le pilote de NVIDIA viendra avec `gulo-gpu`.
