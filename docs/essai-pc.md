# Essayer GulOS sur un vrai PC

Les sept éditions passent leurs essais en machine virtuelle, mais aucune n'a encore tourné sur un vrai PC. Cette fiche sert à le
faire, puis à rapporter ce qui marche et ce qui ne marche pas. Un échec noté précisément est aussi utile qu'une réussite.

- **Partie A, sans rien installer :** 45 minutes environ. Le disque du PC n'est pas modifié.
- **Partie B, installation :** une heure environ. **Elle efface tout le disque.** À faire seulement sur un PC dont le contenu ne compte pas.

## Ce qu'il faut

- Un PC 64 bits, Intel ou AMD, qui n'est pas votre machine principale, et son chargeur.
- Une clé USB de 8 Go au moins (16 Go pour la clé Master), **qui sera effacée**, et une seconde clé pour garder les résultats.
- **Quelle édition ?** Den, si vous hésitez. Frenzy pour une carte graphique de jeu, Kit pour un PC de 2 ou 3 Go de mémoire.
- Selon ce que vous avez : casque ou souris Bluetooth, second écran, imprimante, scanner, station d'accueil.

**Si le PC contient Windows :** ayez sa clé de récupération BitLocker avant de toucher aux réglages du BIOS, Windows peut la demander ensuite.
Notez chaque réglage changé, pour le remettre.

## Préparer la clé

1. Téléchargez l'ISO et vérifiez-la ([README](../README.md#télécharger)).
2. Sous Windows, écrivez-la avec Rufus, en choisissant « image DD » s'il pose la question. Sous Linux : `sudo dd if=<iso> of=/dev/sdX bs=4M status=progress conv=fsync`,
   où `/dev/sdX` est la clé : vérifiez-le deux fois avec `lsblk`, une erreur efface un autre disque.
3. Si Windows propose ensuite de formater la clé, refusez.

## A. Sans rien installer

Démarrez sur la clé (touche F12, F9, F8 ou Échap selon la marque) sans changer Secure Boot, et choisissez la ligne « Français ».
Identifiant `GulOS`, mot de passe : le nom de l'édition en minuscules.

Notez **oui**, **non** ou **sans objet**, et ce que vous avez vu si c'est non.

| N° | À faire | Réussi si | Résultat |
|---|---|---|---|
| A1 | Démarrer sur la clé | Le menu GulOS s'affiche, Secure Boot actif | |
| A2 | Attendre le bureau | Il s'affiche. Temps depuis le menu : ____ | |
| A3 | Regarder l'écran | Image nette, à la bonne taille ; les touches de luminosité marchent | |
| A4 | Taper « azerty é à ç @ € » | Les bons caractères sortent | |
| A5 | Pavé tactile | Clic, clic droit et défilement à deux doigts marchent | |
| A6 | Wi-Fi | Votre réseau est proposé, un site s'ouvre | |
| A7 | Câble réseau | Un site s'ouvre, Wi-Fi coupé | |
| A8 | Son | Haut-parleurs, casque et touches de volume marchent | |
| A9 | Caméra et micro, sur un site de visioconférence | Image et son passent | |
| A10 | Bluetooth | L'appareil s'associe et fonctionne | |
| A11 | Second écran | Il s'allume, à la bonne taille | |
| A12 | Fermer le capot une minute, puis rouvrir | Écran, Wi-Fi et son reviennent | |
| A13 | Batterie | Son niveau s'affiche et change quand on débranche | |
| A14 | Imprimer, puis numériser (Den) | La page sort ; le PDF est enregistré | |

**Écran noir ou figé ?** Redémarrez et choisissez « Affichage minimal » (touche `s`). Notez si cela suffit, et photographiez l'écran.
**Démarrage qui échoue ?** Dans le menu, « Outils » puis « Vérifier le support » dit si la clé est mal écrite.

**Avant d'éteindre**, dans un terminal :

```bash
gulo report
```

Copiez le fichier `gulo-rapport-….txt` du dossier personnel sur la seconde clé : il disparaît à l'arrêt. Sans installation, deux de ses lignes
« ATTENTION » sont normales : « retour arrière indisponible » et « outils de COMPTE sans mise à jour » (« GulOS » y est remplacé, comme nom du compte).

## B. Installation

**Arrêtez-vous ici si le disque contient quoi que ce soit à garder.**

| N° | À faire | Réussi si | Résultat |
|---|---|---|---|
| B1 | Lancer « Installer GulOS », tout le disque, chiffrement coché | Le bon disque est proposé, l'installation se termine. Durée : ____ | |
| B2 | Retirer la clé, redémarrer | La phrase secrète est demandée et acceptée | |
| B3 | Ouvrir la session, relié à Internet | Brave s'installe seul, en 15 minutes au plus | |
| B4 | Refaire A3, A6, A8, A10 et A12 | Même résultat qu'en partie A | |
| B5 | `sudo gulo update` | Se termine sans erreur | |
| B6 | Redémarrer, attendre 10 minutes, puis `gulo doctor` | Aucune ligne « ATTENTION » | |
| B7 | `sudo gulo rollback`, puis redémarrer | Le PC redémarre, vos documents sont toujours là | |
| B8 | Lecteur d'empreinte, dans les réglages du compte | Le doigt est enregistré et déverrouille l'écran | |
| B9 | Station d'accueil ou appareil Thunderbolt | Reconnu | |
| B10 | Utiliser le PC une heure sur batterie | Pas de blocage. Batterie perdue : ____ % | |

**Aucun disque proposé en B1 ?** Le BIOS est souvent réglé sur « RAID » ou « Intel RST ». Notez-le sans rien changer si Windows doit encore
démarrer : ce réglage l'en empêcherait.

Finissez par un nouveau `gulo report`. En cas de panne : [Réparer GulOS](reparer.md).

## C. En plus, selon l'édition

- **Frenzy :** un jeu Steam pendant 20 minutes, puis `gulo-bench reference debian` ([marche à suivre](frenzy.md#faire-la-référence)). Notez le modèle exact de la carte graphique.
- **Hunter :** jamais avec une vraie preuve. Prenez une clé USB sans valeur et relevez `sudo sha256sum /dev/sdX` depuis une autre édition, sans ouvrir la clé.
  Branchez-la dans Hunter, essayez d'y écrire, puis refaites le relevé dans l'autre édition : les deux sommes doivent être identiques.
- **Ghost :** 8 Go de mémoire, et la virtualisation (VT-x ou AMD-V) active dans le BIOS. Ouvrez une identité par Wi-Fi, chronométrez jusqu'à la première
  page, puis mettez le PC en veille et vérifiez que Tor revient. **Aucune activité sensible pendant l'essai.**
- **Burrow :** depuis un autre appareil du réseau, ouvrez `https://<adresse du serveur>:9090`
  (la commande `ip -br a`, tapée sur le serveur, donne l'adresse), puis laissez-le allumé une nuit. Le lendemain, `sudo gulo-burrow etat` ne doit signaler aucune alerte.
- **Clé Master :** démarrez chacune des cinq éditions du menu et notez celles qui n'arrivent pas au bureau.

## Envoyer le résultat

1. **PC :** marque, modèle, année, processeur, carte graphique, mémoire. Carte Wi-Fi si elle ne marche pas.
2. **GulOS :** édition, et les premiers caractères de la somme SHA-256 de l'ISO.
3. Les tableaux remplis, et une photo de l'écran pour chaque blocage.
4. Le fichier de `gulo report`. **Relisez-le avant :** le nom du compte et celui du PC en sont retirés, mais ses messages d'erreur peuvent contenir
   le nom de votre Wi-Fi ou d'un appareil.

À déposer dans les [tickets du projet](https://github.com/GuloLab/GulOS/issues), qui sont publics, ou à envoyer à [gulolab@gulolab.fr](mailto:gulolab@gulolab.fr).
