# Dans l'ISO ou à télécharger

Niveau de chaque élément, par édition, validé le 22 décembre 2026 :
[Kit](kit.md), [Den](den.md), [Frenzy](frenzy.md), [Hunter](hunter.md), [Ghost](ghost.md), [Burrow](burrow.md).

Les lettres (A à E) et les règles (1 à 8) sont définies en tête de `packages/catalogue.yaml`. Le champ `niveau` du
catalogue fait foi pour les logiciels proposés par `gulo setup` ; ces tableaux couvrent aussi les paquets système.

## Master

Master contient ce que contiennent les autres éditions et n'a pas de tableau. Clé de 16 Go, plafond de 10 Go. À
l'installation, une page permet de décocher un domaine, comme dans Hunter.

## Ghost

Plafond de l'ISO : 5 Go, à cause des images de Whonix et de la trousse, livrées dans l'ISO.

## En attente

- **« A en attendant » :** le niveau B n'a pas encore de mécanisme, et la détection du matériel ne voit que la carte
  graphique et les périphériques d'entrée. Ces éléments restent dans l'ISO d'ici là.
- **Pilote NVIDIA :** absent de cette version. Le dépôt officiel de NVIDIA ([ADR 0003](../adr/0003-fraicheur-materielle.md))
  sera essayé sur une vraie carte avant d'être proposé.
- **Outils recompilés de Hunter :** 14 sur 15 se construisent. Le dernier, Metasploit, reste prévu dans l'ISO : Rapid7 ne garde
  ses paquets qu'une dizaine de jours, une version figée ne se téléchargerait donc plus. À recompiler sans Oracle ; non essayé.
- **Hunter :** SecLists, WPScan et nikto ne sont pas encore installables par `gulo setup` ; Autopsy, Zeek,
  SpiderFoot, GHunt, Carbon14 et BloodHound attendent un essai.
- **Zeek et SpiderFoot :** `gulo setup` ne sait pas encore ouvrir un `.deb`. Leurs fichiers iront dans `/opt/gulos/outils`,
  avec un lien depuis le chemin qu'ils attendent (`/opt/zeek`, `/opt/tracelabs/spiderfoot`), sans lancer leurs scripts
  d'installation. Trace Labs écrit n'avoir vérifié aucune recherche réelle de SpiderFoot : l'essai doit en faire une.
- **holehe :** refusé. `gulo setup` n'installe un outil Python que depuis des roues, sans lancer de programme, et la sienne
  manque. À revoir si une version installable paraît ; rien ne le remplace (comptes liés à une adresse e-mail).
- **evil-winrm et theHarvester :** refusés, faute d'une version que `gulo setup` sache installer. evil-winrm-py remplace le
  premier ; recon-ng, Sublist3r, Subfinder et Amass couvrent une partie du second.

Les tailles sont des relevés ou des estimations du 22 décembre, avant la reconstruction des ISO.
