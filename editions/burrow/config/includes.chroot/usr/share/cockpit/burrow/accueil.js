/* Accueil de Burrow. Tout ce qui s'affiche vient d'un seul état JSON ; tout texte du système passe par textContent. */
'use strict';

const FR = cockpit.language.startsWith('fr');
const T = FR ? {
  bien: 'Tout va bien.', inconnu: 'État inconnu.', regarder: 'À regarder', reparer: 'À réparer',
  inconnuPhrase: 'La page n’a pas pu lire l’état du serveur. Cela ne veut pas dire qu’il y a une panne.',
  limite: 'Cliquez sur « Accès limité » en haut de la page et donnez votre mot de passe : l’état du serveur s’affichera ici.',
  reessayer: 'Réessayer',
  deuxDisques: 'Vos données sont sur deux disques.', derniere: q => `Dernière sauvegarde ${q}.`, jamaisSauve: 'Rien n’a encore été sauvegardé.',
  rien: 'Ce serveur ne garde encore rien. Suivez les étapes ci-dessous pour lui confier vos photos.',
  controle: 'Une mise à jour est en cours de contrôle.',
  codes: {
    miroir_disque_absent: ['un disque manque', 'Vos données sont intactes, mais n’existent plus qu’en un exemplaire. Remplacez le disque avant que l’autre ne tombe en panne.'],
    miroir_non_monte: ['le miroir est arrêté', 'Vos services ne trouvent plus leurs données. Rien n’est effacé.'],
    miroir_erreurs: ['le miroir a rencontré des erreurs', 'Un disque lit ou écrit mal. Vos données restent lisibles depuis l’autre.'],
    miroir_un_exemplaire: ['des données n’ont qu’un exemplaire', 'Une partie du miroir n’est écrite que sur un disque.'],
    smart_panne: ['un disque annonce une panne', 'Il fonctionne encore. Remplacez-le sans attendre.'],
    hors_site_retard: ['la copie hors du serveur est en retard', 'Aucune copie réussie depuis 8 jours. Rebranchez le disque de sauvegarde.'],
  },
  alertesNonLues: n => n > 1 ? `${n} alertes à lire` : 'une alerte à lire', alertesPhrase: 'Le détail est juste en dessous.',
  remplacer: 'Remplacer le disque',
  remplacer1: o => `Branchez un disque neuf d’au moins ${o}. Inutile d’éteindre le serveur s’il accepte le branchement à chaud.`,
  remplacer2: 'Dans le terminal, lancez cette commande avec le nom du nouveau disque. Il sera effacé, puis recopié depuis l’autre.',
  copier: 'Copier', copie: 'Commande copiée', terminal: 'Ouvrir le terminal',
  alertes: 'Alertes', regle: 'Marquer comme réglé',
  disques: 'Disques', systeme: 'Système', miroir: 'Miroir : chaque fichier est écrit sur les deux', autres: 'Autres disques',
  smart: { bon: 'En bonne santé', panne: 'Panne annoncée', inconnu: 'Santé non disponible', veille: 'En veille' },
  absent: 'Disque absent', emplacement: 'Emplacement vide', libre: 'Non utilisé',
  place: (u, t) => `${u} utilisés sur ${t}`,
  sauvegardes: 'Sauvegardes', ici: 'Sur ce serveur', ailleurs: 'Hors du serveur', jamais: 'jamais', sauver: 'Sauvegarder maintenant',
  services: 'Services', marche: 'En marche', arrete: 'Arrêté', ouvrir: n => `Ouvrir ${n}`, installer: n => `Installer ${n}`,
  usages: {},
  commencer: 'Pour commencer',
  etapeMiroir: 'Doublez vos disques', etapeMiroirTexte: 'Tout sera écrit sur deux disques : si l’un tombe en panne, rien n’est perdu. À faire en premier, car c’est impossible une fois un service installé. Les deux disques seront effacés.',
  etapeMiroirManque: 'Il faut deux disques vides en plus de celui du système. Branchez-les, ou continuez avec un seul disque.',
  etapeService: 'À quoi servira ce serveur ?',
  etapeCopie: 'Gardez une copie ailleurs', etapeCopieTexte: 'Un disque USB reçoit une copie chiffrée chaque nuit et peut être rangé hors de chez vous. À faire une fois un service installé.',
  dialogueTitre: n => `Installer ${n} ?`, dialogueTexte: (r, d) => `Il occupera environ ${r} de mémoire et ${d} de disque. Il sera joignable depuis votre réseau local seulement, jamais depuis Internet.`,
  dialogueAvis: 'Sans miroir, une panne de disque peut vous faire perdre vos données. Il ne pourra plus être créé après cette installation.',
  annuler: 'Annuler', quandMeme: 'Installer sans miroir',
  lecture: 'Lecture de l’état…', limiteTitre: 'Accès limité.',
  retard: ['la sauvegarde est en retard', q => `La dernière a été faite ${q}.`],
  muet: n => [`${n} ne répond pas`, 'Il démarre peut-être encore. Si cela dure plus de dix minutes, redémarrez le serveur.'],
  illisible: 'Les sauvegardes n’ont pas pu être lues.',
  enCours: 'En cours', occupe: 'Une action est déjà en cours.', nuit: 'La sauvegarde de la nuit est en cours. Réessayez dans quelques minutes.',
  action: { installer: n => `Installation d’${n}`, sauvegarder: () => 'Sauvegarde' },
  depuis: m => m < 1 ? 'commencée à l’instant' : `commencée il y a ${m} min`, fermer: 'Vous pouvez fermer cette page, elle continue sans vous.',
  fini: { installer: n => `${n} est installé.`, sauvegarder: () => 'Sauvegarde terminée.' },
  rate: 'Échec', ratePhrase: { installer: (n, la) => la ? `${n} est installé, mais ne répond pas encore. Attendez quelques minutes.` : `${n} n’a pas pu être installé. Rien n’est resté en place, vous pouvez recommencer.`, sauvegarder: () => 'La sauvegarde n’a pas abouti. Les précédentes sont intactes.' },
  actionRatee: 'une action a échoué', detail: 'Voir le détail', oublier: 'Fermer ce message',
  copieHors: 'Ajouter une copie hors du serveur', copieHorsTexte: 'Branchez un disque USB, montez-le depuis Stockage, puis lancez cette commande avec son dossier. Une copie chiffrée y partira chaque nuit.',
  phraseCle: 'Noter la phrase de sauvegarde', phraseCleTexte: 'Sans elle, les sauvegardes sont illisibles. Affichez-la dans le terminal et gardez-la hors du serveur.',
  restaurer: n => `Restaurer ${n} depuis une sauvegarde`, restaurerDisque: 'Branchez le disque de sauvegarde, montez-le depuis Stockage, puis lancez cette commande avec le dossier de la copie. Elle demande la phrase que vous avez notée, et votre accord avant de remplacer des photos déjà présentes.',
  restaurerDate: 'Pour revenir à une date, sans disque : la première commande liste les sauvegardes de ce serveur, la seconde restaure celle dont vous donnez l’identifiant. Les photos ajoutées depuis cette date seront retirées.',
  sansMiroir: 'Un seul exemplaire : sans miroir, une panne de disque peut vous faire perdre vos données.', copieDisque: 'Copie hors du serveur',
  unites: ['o', 'ko', 'Mo', 'Go', 'To', 'Po'],
  quand: (d, h) => ({ nuit: `cette nuit à ${h}`, jour: `aujourd’hui à ${h}`, hier: `hier à ${h}` })[d] ?? `il y a ${d} jours`,
} : {
  bien: 'All is well.', inconnu: 'State unknown.', regarder: 'Needs a look', reparer: 'Needs repair',
  inconnuPhrase: 'This page could not read the server’s state. That does not mean something is broken.',
  limite: 'Click “Limited access” at the top of the page and enter your password: the server’s state will show here.',
  reessayer: 'Try again',
  deuxDisques: 'Your data is on two disks.', derniere: q => `Last backup ${q}.`, jamaisSauve: 'Nothing has been backed up yet.',
  rien: 'This server holds nothing yet. Follow the steps below to trust it with your photos.',
  controle: 'An update is being checked.',
  codes: {
    miroir_disque_absent: ['a disk is missing', 'Your data is intact, but only one copy is left. Replace the disk before the other one fails.'],
    miroir_non_monte: ['the mirror is stopped', 'Your services can no longer find their data. Nothing has been erased.'],
    miroir_erreurs: ['the mirror reported errors', 'One disk reads or writes badly. Your data is still readable from the other.'],
    miroir_un_exemplaire: ['some data has a single copy', 'Part of the mirror is written on one disk only.'],
    smart_panne: ['a disk is about to fail', 'It still works. Replace it without waiting.'],
    hors_site_retard: ['the off-site copy is late', 'No successful copy for 8 days. Plug the backup disk back in.'],
  },
  alertesNonLues: n => n > 1 ? `${n} alerts to read` : 'one alert to read', alertesPhrase: 'Details are just below.',
  remplacer: 'Replace the disk',
  remplacer1: o => `Plug in a new disk of at least ${o}. No need to shut down if the server supports hot-plugging.`,
  remplacer2: 'In the terminal, run this command with the name of the new disk. It will be erased, then copied from the other one.',
  copier: 'Copy', copie: 'Command copied', terminal: 'Open the terminal',
  alertes: 'Alerts', regle: 'Mark as solved',
  disques: 'Disks', systeme: 'System', miroir: 'Mirror: every file is written on both', autres: 'Other disks',
  smart: { bon: 'Healthy', panne: 'Failure expected', inconnu: 'Health not available', veille: 'Asleep' },
  absent: 'Disk missing', emplacement: 'Empty slot', libre: 'Not used',
  place: (u, t) => `${u} used of ${t}`,
  sauvegardes: 'Backups', ici: 'On this server', ailleurs: 'Off-site', jamais: 'never', sauver: 'Back up now',
  services: 'Services', marche: 'Running', arrete: 'Stopped', ouvrir: n => `Open ${n}`, installer: n => `Install ${n}`,
  usages: { immich: 'Family photos and videos' },
  commencer: 'Getting started',
  etapeMiroir: 'Double your disks', etapeMiroirTexte: 'Everything will be written on two disks: if one fails, nothing is lost. Do this first, it is impossible once a service is installed. Both disks will be erased.',
  etapeMiroirManque: 'This needs two empty disks besides the system one. Plug them in, or go on with a single disk.',
  etapeService: 'What will this server be for?',
  etapeCopie: 'Keep a copy elsewhere', etapeCopieTexte: 'A USB disk receives an encrypted copy every night and can be stored away from home. Do this once a service is installed.',
  dialogueTitre: n => `Install ${n}?`, dialogueTexte: (r, d) => `It will use about ${r} of memory and ${d} of disk. It can be reached from your local network only, never from the Internet.`,
  dialogueAvis: 'Without a mirror, a disk failure can cost you your data. It can no longer be created after this installation.',
  annuler: 'Cancel', quandMeme: 'Install without a mirror',
  lecture: 'Reading the state…', limiteTitre: 'Limited access.',
  retard: ['the backup is late', q => `The last one was made ${q}.`],
  muet: n => [`${n} does not answer`, 'It may still be starting. If this lasts more than ten minutes, restart the server.'],
  illisible: 'The backups could not be read.',
  enCours: 'In progress', occupe: 'An action is already in progress.', nuit: 'The nightly backup is running. Try again in a few minutes.',
  action: { installer: n => `Installing ${n}`, sauvegarder: () => 'Backup' },
  depuis: m => m < 1 ? 'just started' : `started ${m} min ago`, fermer: 'You can close this page, it goes on without you.',
  fini: { installer: n => `${n} is installed.`, sauvegarder: () => 'Backup finished.' },
  rate: 'Failed', ratePhrase: { installer: (n, la) => la ? `${n} is installed, but does not answer yet. Give it a few minutes.` : `${n} could not be installed. Nothing was left behind, you can try again.`, sauvegarder: () => 'The backup did not complete. Earlier ones are intact.' },
  actionRatee: 'an action failed', detail: 'Show details', oublier: 'Close this message',
  copieHors: 'Add an off-site copy', copieHorsTexte: 'Plug in a USB disk, mount it from Storage, then run this command with its folder. An encrypted copy will go there every night.',
  phraseCle: 'Write down the backup passphrase', phraseCleTexte: 'Without it, the backups cannot be read. Show it in the terminal and keep it away from the server.',
  restaurer: n => `Restore ${n} from a backup`, restaurerDisque: 'Plug in the backup disk, mount it from Storage, then run this command with the folder of the copy. It asks for the passphrase you wrote down, and for your consent before replacing photos already here.',
  restaurerDate: 'To go back to a date, without a disk: the first command lists the backups of this server, the second restores the one whose ID you give. Photos added since that date will be removed.',
  sansMiroir: 'Single copy: without a mirror, a disk failure can cost you your data.', copieDisque: 'Off-site copy',
  unites: ['B', 'kB', 'MB', 'GB', 'TB', 'PB'],
  quand: (d, h) => ({ nuit: `last night at ${h}`, jour: `today at ${h}`, hier: `yesterday at ${h}` })[d] ?? `${d} days ago`,
};

// --- Outils ------------------------------------------------------------------------------------------------------------
function el(balise, attributs = {}, ...enfants) {
  const e = document.createElement(balise);
  for (const [k, v] of Object.entries(attributs)) k.startsWith('on') ? e.addEventListener(k.slice(2), v) : e.setAttribute(k, v);
  e.append(...enfants.flat(Infinity).filter(x => x != null && x !== false));
  return e;
}

const TRACES = {
  bon: 'M4 12.5l5.5 5.5L20 6.5',
  regarder: 'M12 3.5L22 20.5H2zM12 10v5M12 17v1.2',
  grave: 'M8 2.5h8L21.5 8v8L16 21.5H8L2.5 16V8zM12 7v6.5M12 15.8V17',
  neutre: 'M5 12h14',
  inconnu: 'M8 2.5h8L21.5 8v8L16 21.5H8L2.5 16V8zM9.5 9.5L12 7.5l2.5 2-2.5 3v1.2M12 15.8V17',
};
function icone(etat) {
  const ns = 'http://www.w3.org/2000/svg', s = document.createElementNS(ns, 'svg'), p = document.createElementNS(ns, 'path');
  s.setAttribute('viewBox', '0 0 24 24'); s.setAttribute('class', `icone ${etat}`); s.setAttribute('aria-hidden', 'true');
  p.setAttribute('d', TRACES[etat]); s.append(p);
  return s;
}
const etatMot = (etat, mot) => el('span', { class: 'etat' }, icone(etat), mot);
const bouton = (mot, onclick, principal, empeche) =>
  el('button', { type: 'button', class: principal ? 'bouton principal' : 'bouton', onclick, ...(empeche && { disabled: '', title: empeche }) }, mot);
const ouverts = new Set(); // volets dépliés, gardés d'un rafraîchissement à l'autre
const volet = (titre, ...contenu) => el('details', { ...(ouverts.has(titre) && { open: '' }), ontoggle: e => ouverts[e.target.open ? 'add' : 'delete'](titre) },
  el('summary', {}, titre), contenu);
const section = (titre, ...contenu) => el('section', {}, el('h2', {}, titre), el('div', {}, contenu));

function taille(octets) {
  let i = 0;
  while (octets >= 1000 && i < T.unites.length - 1) { octets /= 1000; i++; }
  return `${octets.toLocaleString(cockpit.language, { maximumFractionDigits: octets < 10 ? 1 : 0 })}\u00a0${T.unites[i]}`;
}

function quand(iso, maintenant) {
  const d = new Date(iso), n = new Date(maintenant);
  const jours = Math.round((new Date(n).setHours(0, 0, 0, 0) - new Date(d).setHours(0, 0, 0, 0)) / 864e5);
  const heure = d.toLocaleTimeString(cockpit.language, { hour: '2-digit', minute: '2-digit' });
  return T.quand(jours === 0 ? (d.getHours() < 7 ? 'nuit' : 'jour') : jours === 1 ? 'hier' : jours, heure).replaceAll(' ', '\u00a0');
}
const plusRecente = dates => dates.filter(d => d && d !== 'inconnu').sort((a, b) => new Date(b) - new Date(a))[0];

let minuterie;
function annoncer(texte) {
  const a = document.getElementById('annonce');
  a.textContent = texte;
  clearTimeout(minuterie); minuterie = setTimeout(() => { a.textContent = ''; }, 6000);
}
function commande(texte) {
  return el('div', { class: 'commande' }, el('code', {}, texte),
    bouton(T.copier, () => navigator.clipboard.writeText(texte).then(() => annoncer(T.copie))));
}
const terminal = principal => bouton(T.terminal, () => cockpit.jump('/system/terminal'), principal);
// Toute commande passe par ici : un tableau d'arguments, jamais une ligne de shell.
const burrow = (...args) => cockpit.spawn(['gulo-burrow', ...args], { superuser: 'require', err: 'message' });
const faire = (...args) => burrow(...args).then(charger, x => { annoncer((x.message || x.problem || '').replace(/^gulo-burrow : /, '')); charger(); });
const empechement = e => e.action?.etat === 'en_cours' ? T.occupe : e.nuit ? T.nuit : '';
const enPose = (e, s) => e.action?.etat === 'en_cours' && e.action.service === s.id;
const nomDe = (e, id) => e.services.find(s => s.id === id)?.nom ?? id;

// --- Verdict : du plus grave au moins grave ; jamais de vert sur une donnée non lue --------------------------------------
const GRAVES = ['miroir_non_monte', 'miroir_disque_absent', 'smart_panne', 'miroir_erreurs'];
function verdict(e) {
  const connu = e?.disques && e.miroir && e.sauvegarde && e.services && e.alertes && e.a_regarder;
  if (e?.acces === 'limite') return { etat: 'inconnu', titre: T.limiteTitre, phrase: T.limite };
  if (!connu) return { etat: 'inconnu', titre: T.inconnu, phrase: T.inconnuPhrase };
  const codes = e.a_regarder.map(a => a.code);
  const pire = GRAVES.find(c => codes.includes(c));
  if (pire) return { etat: 'grave', titre: `${T.reparer}${FR ? '\u00a0' : ''}: ${T.codes[pire][0]}.`, phrase: T.codes[pire][1] };
  if (codes.length) {
    const [titre, phrase] = T.codes[codes[0]] ?? [e.a_regarder[0].texte, ''];
    return { etat: 'regarder', titre: `${T.regarder}${FR ? '\u00a0' : ''}: ${titre}.`, phrase };
  }
  if (e.alertes.length) return { etat: 'regarder', titre: `${T.regarder}${FR ? '\u00a0' : ''}: ${T.alertesNonLues(e.alertes.length)}.`, phrase: T.alertesPhrase };
  if (e.controle_maj) return { etat: 'inconnu', titre: T.inconnu, phrase: T.controle };
  const dates = Object.values(e.sauvegarde.locale), derniere = plusRecente(dates), muet = e.services.find(s => s.etat === 'arrete' && !enPose(e, s));
  if (dates.includes('inconnu')) return { etat: 'inconnu', titre: T.inconnu, phrase: T.illisible };
  if (muet) return { etat: 'regarder', titre: `${T.regarder}${FR ? '\u00a0' : ''}: ${T.muet(muet.nom)[0]}.`, phrase: T.muet(muet.nom)[1] };
  if (derniere && new Date(e.date) - new Date(derniere) > 3 * 864e5)
    return { etat: 'regarder', titre: `${T.regarder}${FR ? '\u00a0' : ''}: ${T.retard[0]}.`, phrase: T.retard[1](quand(derniere, e.date)) };
  if (e.action?.etat === 'ratee') return { etat: 'regarder', titre: `${T.regarder}${FR ? '\u00a0' : ''}: ${T.actionRatee}.`, phrase: T.alertesPhrase };
  if (!installes(e).length) return { etat: 'bon', titre: T.bien, phrase: T.rien };
  return { etat: 'bon', titre: T.bien,
    phrase: [e.miroir === 'complet' && T.deuxDisques, derniere ? T.derniere(quand(derniere, e.date)) : T.jamaisSauve].filter(Boolean).join(' ') };
}
const installes = e => e.services.filter(s => s.etat !== 'disponible');

// --- Sections ------------------------------------------------------------------------------------------------------------
function baie(d) {
  const smart = { bon: 'bon', panne: 'grave' }[d.smart] ?? 'neutre';
  return el('li', { class: 'baie' },
    el('div', {}, el('b', {}, taille(d.octets)), el('code', { class: 'discret' }, d.modele || d.nom)),
    etatMot(smart, T.smart[d.smart] ?? T.smart.inconnu));
}
const baieVide = () => el('li', { class: 'baie vide' }, el('div', { class: 'discret' }, T.emplacement), etatMot('grave', T.absent));

function disques(e) {
  const role = r => e.disques.filter(d => r.includes(d.role));
  const miroir = role(['miroir']).map(baie), autres = role(['libre', 'autre']);
  if (e.miroir === 'degrade') while (miroir.length < 2) miroir.push(baieVide());
  const groupe = (titre, baies, ...suite) => el('div', {}, el('h3', {}, titre), el('ul', {}, baies), suite);
  const systeme = role(['systeme']), copie = role(['sauvegarde']), seul = e.miroir === 'aucun' && installes(e).length > 0;
  const place = (e.miroir !== 'aucun' || seul) && e.place && el('div', { class: 'place' },
    el('progress', { max: e.place.total, value: e.place.utilise, 'aria-label': T.place(taille(e.place.utilise), taille(e.place.total)) }),
    el('span', { class: 'discret' }, T.place(taille(e.place.utilise), taille(e.place.total))));
  return section(T.disques, el('div', { class: 'baies' },
    systeme.length > 0 && groupe(T.systeme, systeme.map(baie), seul && place),
    miroir.length > 0 && groupe(T.miroir, miroir, place),
    copie.length > 0 && groupe(T.copieDisque, copie.map(baie)),
    autres.length > 0 && groupe(autres.every(d => d.role === 'libre') ? T.libre : T.autres, autres.map(baie))), seul && el('p', { class: 'discret remarque' }, T.sansMiroir));
}

function reparation(e) {
  if (!e.a_regarder.some(a => a.code === 'miroir_disque_absent')) return null;
  const reste = e.disques.find(d => d.role === 'miroir');
  return section(T.remplacer, el('ol', { class: 'etapes' },
    el('li', {}, T.remplacer1(reste ? taille(reste.octets) : '?')),
    el('li', {}, T.remplacer2, el('div', { class: 'ligne' }, commande('sudo gulo-burrow remplacer /dev/…'), terminal(true)))));
}

const alertes = e => e.alertes.length > 0 && section(T.alertes,
  el('div', { class: 'ligne' }, el('ul', {}, e.alertes.map(a => el('li', {}, a))), bouton(T.regle, () => faire('vu'))));

function sauvegardes(e) {
  const { locale, hors_site: hors } = e.sauvegarde, derniere = plusRecente(Object.values(locale));
  const l = (lieu, date) => el('p', {}, el('b', {}, lieu), ', ', date ? quand(date, e.date) : T.jamais);
  return section(T.sauvegardes, el('div', { class: 'ligne' },
    el('div', {}, l(T.ici, derniere), l(T.ailleurs, hors.derniere)), bouton(T.sauver, () => faire('action', 'sauvegarder'), false, empechement(e))),
    el('div', { class: 'volets' }, !hors.dossier && volet(T.copieHors, el('p', { class: 'discret' }, T.copieHorsTexte), el('div', { class: 'ligne' }, commande('sudo gulo-burrow hors-site /media/…'), terminal())),
    e.sauvegarde.cle && volet(T.phraseCle, el('p', { class: 'discret' }, T.phraseCleTexte), el('div', { class: 'ligne' }, commande('sudo cat /etc/gulos/sauvegarde.cle'), terminal())), restaurer(e)));
}

function restaurer(e) {
  const { dossier } = e.sauvegarde?.hors_site ?? {}, depot = dossier ? `'${dossier.replaceAll("'", "'\\''")}'` : '/media/…';
  const ligne = (args, ...suite) => el('div', { class: 'ligne' }, commande(`sudo gulo-service ${args}`), suite);
  return e.services.map(s => volet(T.restaurer(s.nom), el('p', { class: 'discret' }, T.restaurerDisque), ligne(`restaurer ${s.id} --depot ${depot}`, terminal()),
    s.etat !== 'disponible' && [el('p', { class: 'discret' }, T.restaurerDate), ligne(`sauvegardes ${s.id}`), ligne(`restaurer ${s.id} --instantane …`)]));
}

function service(e, s, principal) {
  const marche = s.etat === 'marche', action = s.etat === 'disponible'
    ? bouton(T.installer(s.nom), () => confirmer(e, s), principal, empechement(e))
    : marche && el('a', { class: `bouton${principal ? ' principal' : ''}`, target: '_blank', rel: 'noopener', href: `http://${location.hostname}:${s.port}` }, T.ouvrir(s.nom));
  return el('div', { class: 'ligne' },
    el('div', {}, el('b', {}, s.nom), el('p', { class: 'discret' }, T.usages[s.id] ?? s.usage)),
    enPose(e, s) ? etatMot('neutre', T.enCours) : s.etat !== 'disponible' && etatMot(marche ? 'bon' : 'regarder', marche ? T.marche : T.arrete), action);
}

function commencer(e) {
  // Les deux plus grands disques vides, jamais une clé USB ; la commande les remontre et demande confirmation.
  const libres = e.disques.filter(d => d.role === 'libre' && !d.usb).sort((a, b) => b.octets - a.octets).slice(0, 2), possible = libres.length >= 2;
  return section(T.commencer, el('ol', { class: 'etapes' },
    e.miroir === 'aucun' && el('li', {}, el('h3', {}, T.etapeMiroir), el('p', { class: 'discret' }, possible ? T.etapeMiroirTexte : T.etapeMiroirManque),
      possible && el('div', { class: 'ligne' }, commande(`sudo gulo-burrow miroir ${libres.map(d => d.nom).sort().join(' ')}`), terminal())),
    el('li', {}, el('h3', {}, T.etapeService), e.services.map(s => service(e, s, verdict(e).etat !== 'grave'))),
    el('li', {}, el('h3', {}, T.etapeCopie), el('p', { class: 'discret' }, T.etapeCopieTexte))),
    el('div', { class: 'volets' }, restaurer(e)));
}

function confirmer(e, s) {
  const d = document.getElementById('dialogue'), sansMiroir = e.miroir === 'aucun';
  d.replaceChildren(el('h2', { id: 'dialogue-titre' }, T.dialogueTitre(s.nom)),
    el('p', {}, T.dialogueTexte(taille(s.ram_mo * 1e6), taille(s.disque_mo * 1e6))),
    sansMiroir && el('p', { class: 'avis' }, icone('regarder'), el('span', {}, T.dialogueAvis)),
    el('div', { class: 'ligne' }, bouton(T.annuler, () => d.close()),
      bouton(sansMiroir ? T.quandMeme : T.installer(s.nom), () => { d.close(); faire('action', 'installer', s.id); }, true)));
  d.showModal();
}

function enCours(e) {
  const a = e.action;
  if (a?.etat === 'en_cours') {
    const minutes = Math.floor((Date.now() - new Date(a.debut)) / 6e4);
    return section(T.enCours, el('p', {}, el('b', {}, T.action[a.action](nomDe(e, a.service))), ', ', T.depuis(Math.max(0, minutes)), '. ', T.fermer),
      a.sortie.length > 0 && el('p', { class: 'discret' }, a.sortie.at(-1)));
  }
  if (a?.etat === 'ratee') return section(T.rate, el('div', { class: 'ligne' }, el('p', {}, T.ratePhrase[a.action](nomDe(e, a.service), installes(e).some(s => s.id === a.service))),
    bouton(T.oublier, () => faire('action', 'oublier'))), volet(T.detail, el('pre', {}, el('code', {}, a.sortie.join('\n')))));
  return null;
}

// --- Affichage -------------------------------------------------------------------------------------------------------------
// Ne remplace que ce qui a changé, et rend le focus au même bouton : un rafraîchissement ne dérange ni la lecture ni le clavier.
function poser(id, ...noeuds) {
  const cible = document.getElementById(id), neuf = el('div', {}, noeuds);
  if (cible.innerHTML === neuf.innerHTML) return;
  const actif = cible.contains(document.activeElement) && document.activeElement.textContent;
  cible.replaceChildren(...neuf.childNodes);
  if (actif) [...cible.querySelectorAll('button, a, summary')].find(b => b.textContent === actif)?.focus();
}

function afficher(e) {
  const v = verdict(e), vide = !e?.disques;
  poser('verdict', el('h1', {}, icone(v.etat), el('span', {}, v.titre)), el('p', {}, v.phrase),
    vide && e?.acces !== 'limite' && el('p', {}, bouton(T.reessayer, charger, true)));
  poser('terrier', vide ? [] : !installes(e).length ? [enCours(e), alertes(e), reparation(e), commencer(e), disques(e)]
    : [enCours(e), ...(reparation(e) ? [reparation(e), disques(e), alertes(e)] : [alertes(e), disques(e)]), sauvegardes(e),
      section(T.services, e.services.map(s => service(e, s, v.etat !== 'grave')))]);
}

// --- Lecture ---------------------------------------------------------------------------------------------------------------
const PERIODE = 5 * 6e4, SUIVI = 3000;
let etat = null, lu = 0, tour = 0, attente;

async function charger() {
  const moi = ++tour;
  clearTimeout(attente);
  let e = null;
  try { e = JSON.parse(await burrow('etat', '--json')); } catch (x) {
    if (x.problem === 'access-denied') e = { acces: 'limite' }; else console.warn('gulo-burrow etat :', x.message || x.problem);
  }
  if (moi !== tour) return; // une lecture plus récente est partie
  etat = e; lu = Date.now();
  afficher(e);
  programmer();
}

function programmer() {
  clearTimeout(attente);
  if (document.hidden) return; // onglet caché : aucune lecture
  attente = etat?.action?.etat === 'en_cours' ? setTimeout(suivre, SUIVI) : setTimeout(charger, PERIODE);
}

async function suivre() { // pendant une action : seulement son avancement, sans relire les disques
  try {
    const a = JSON.parse(await burrow('action'));
    if (a?.etat === 'en_cours') { etat.action = a; afficher(etat); programmer(); return; }
    if (a?.etat === 'reussie') annoncer(T.fini[a.action](nomDe(etat, a.service)));
  } catch { /* la lecture complète dira ce qu'il en est */ }
  charger();
}

document.addEventListener('visibilitychange', () => {
  if (!document.hidden && (Date.now() - lu > 6e4 || etat?.action?.etat === 'en_cours')) charger(); else programmer();
});
// « Accès limité » levé ou remis dans Cockpit : relire avec les nouveaux droits.
const droits = cockpit.dbus(null, { bus: 'internal' }).proxy('cockpit.Superuser', '/superuser');
let niveau;
droits.addEventListener('changed', () => { if (niveau !== undefined && niveau !== droits.Current) charger(); niveau = droits.Current; });

poser('verdict', el('h1', { class: 'lecture' }, T.lecture));
charger();
