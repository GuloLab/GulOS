# ADR 0007 : contenu des ISO

**Statut :** accepté (2026-12-18)

- **Rien n'entre par défaut.** Les « Recommends » d'APT sont désactivés : tout paquet voulu est écrit dans
  une liste `*.list.chroot`, le reste n'est que dépendance obligatoire.
- **Ubuntu ne fournit que le noyau, GRUB, shim et le pilote NVIDIA.** Double barrière : l'épinglage APT
  (`config/archives/*.pref`, car live-build met à niveau le système avant de copier les autres fichiers) refuse les autres paquets, puis `kernels/ubuntu/autorises.txt` est contrôlé sur l'image finie.
- **Interdits partout :** télémétrie, rapports d'erreurs, Snap, Ubuntu Pro, habillage Ubuntu
  (`packages/interdits.txt`).
- **Télémétrie des logiciels retenus :** coupée dans Firefox (télémétrie, études, contenus sponsorisés) et
  dans la logithèque (avis en ligne).
- **`tools/check-image.sh` fait échouer la construction** en cas d'écart. Chaque ISO est livrée avec son
  inventaire `*.paquets.tsv`.

Exception subie : le noyau Ubuntu exige les modules ZFS et v4l2loopback. Ce sont des pilotes inactifs tant
qu'on ne s'en sert pas.
