# ADR 0012 : un paquet par édition et un dépôt GulOS signé

**Statut :** accepté (2026-12-28)

**Décision.** Ce que GulOS écrit (commandes `gulo`, catalogue, services, réglages) est dans un paquet `gulos-<édition>`, servi
avec les outils recompilés de l'arsenal par un dépôt APT signé. Les mises à jour automatiques le suivent comme Debian.

**Pourquoi.** Sans lui, une faille corrigée dans GulOS restait ouverte sur chaque PC déjà installé, jusqu'à sa réinstallation.

- **Un paquet par édition**, fait de la même composition que l'ISO (`build.sh`, puis `tools/paquet-gulos`). L'ISO l'installe
  en dernier : un système neuf et un système mis à jour ont les mêmes fichiers. Il est protégé (`Protected: yes`), et deux
  éditions s'excluent.
- **Réglages.** Ce qui va dans `/etc` et `/usr/local` est posé par le paquet lui-même. Un fichier que l'utilisateur a changé ou
  retiré reste tel quel ; les autres suivent GulOS. Les « conffiles » de Debian ne conviennent pas : la mise à jour automatique
  saute un paquet dont un conffile a été modifié, donc les correctifs s'arrêteraient sans le dire.
- **Le dépôt est une version de GitHub**, nommée `depot`, sans sous-dossier : rien à héberger ni à payer, et GitHub est déjà
  l'endroit d'où vient l'ISO. APT refuse tout ce que la clé de GulOS n'a pas signé : GitHub ne peut rien y ajouter.
- **Priorité 100.** Le dépôt ne remplace jamais un paquet de Debian ; il ne met à jour que ce que Debian ne fournit pas.
- **Une seule clé** signe les ISO et le dépôt. Elle reste chez le responsable du projet, hors de GitHub
  ([publication.md](../publication.md)).
- **Retour arrière** : chaque mise à jour passe par APT, donc par un instantané ([ADR 0010](0010-retour-arriere.md)).

**Ce qui suit la même voie.** Le paquet porte les versions contrôlées de ce qui se télécharge ailleurs :

| Quoi | Quand il change |
|---|---|
| Outils pris chez leur éditeur (`outil-editeur maj`) | Au `gulo update` suivant ; en cas d'échec, l'ancien reste. Rien ne bouge si l'arsenal est gelé pour une affaire |
| Immich sur Burrow (`gulo-service mettre-a-jour`) | La nuit suivante : sauvegarde, nouvelle version, contrôle ; si elle ne répond pas, l'ancienne revient avec ses données |
| Images de Whonix sur Ghost | Quand l'utilisateur le demande (1 à 2 Go par Tor). D'ici là, les anciennes servent. Jamais en arrière |

**Limites.**
- Hors du paquet : l'installateur, les images de la marque et ce que produisent les crochets de construction (thème, menu de
  démarrage). Un correctif de cette sorte demande une étape dans `packages/gulos/postinst`, ou une nouvelle ISO.
- Un nouveau service, ou un paquet Debian de plus, s'ajoute de même (`postinst`, champ `Depends` de `packages/gulos/control`).
- Dépôt absent, ou lu pendant la seconde où son index est remplacé : `apt update` rend une erreur, même si Debian a répondu.
  Brave, `gulo update` (donc la nuit de Burrow) et la logithèque de Kit passent par `/usr/lib/gulos/apt-lire`, qui relit alors les
  autres dépôts et prévient ; la panne d'un autre dépôt les arrête toujours.
- Pas de date d'expiration (`Valid-Until`) : elle obligerait à signer de nouveau chaque semaine. Quelqu'un qui contrôle le
  réseau et HTTPS pourrait donc cacher une mise à jour, sans pouvoir en fabriquer une.
- Clé volée : tous les systèmes installés sont exposés. Clé perdue : plus aucune mise à jour. D'où la copie hors ligne.

**Écarté.** GitHub Pages (1 Go au plus, et l'historique du dépôt grossirait) ; SourceForge (ses miroirs ne changent pas ensemble,
l'index et les paquets ne concorderaient pas) ; un paquet par outil (plus de travail, sans gain pour l'utilisateur).
