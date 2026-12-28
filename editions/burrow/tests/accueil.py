#!/usr/bin/env python3
"""Page d'accueil de Burrow, essayée dans une VM jetable (root), dans le Firefox de l'édition piloté par Marionette.
Lancé par accueil.sh : accueil.py page|immich <url du canal>. Chaque état est provoqué pour de vrai, puis lu dans la page."""
import base64, datetime, json, os, re, secrets, shutil, socket, subprocess, sys, tempfile, time, urllib.request
from pathlib import Path

URL, CANAL, rate = 'https://localhost:9090', sys.argv[2], 0
ENTREE, TAB, ECHAP = '\ue007', '\ue004', '\ue00c'


def ok(quoi, vrai, detail=''):
    global rate
    print(('OK    ' if vrai else 'ECHEC ') + quoi + ('' if vrai else f'\n      {str(detail)[:900]}'), flush=True)
    rate |= not vrai


def sh(commande, **k):
    return subprocess.run(['bash', '-c', commande], capture_output=True, text=True, **k).stdout.strip()


class Firefox:
    def __init__(self):
        self.profil, self.n = tempfile.mkdtemp(), 0
        Path(self.profil, 'user.js').write_text('user_pref("intl.accept_languages", "fr-FR, fr");\nuser_pref("app.update.enabled", false);\n'
                                                'user_pref("layout.css.prefers-color-scheme.content-override", 0);\n')
        self.p = subprocess.Popen(['firefox-esr', '--headless', '--marionette', '--remote-allow-system-access', '--profile', self.profil],
                                  stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, env={**os.environ, 'HOME': '/root'})
        for _ in range(90):
            try:
                self.s = socket.create_connection(('127.0.0.1', 2828), 120)
                break
            except OSError:
                time.sleep(1)
        self.f = self.s.makefile('rb')
        self.lire()
        self('WebDriver:NewSession', acceptInsecureCerts=True)

    def lire(self):
        n = b''
        while (c := self.f.read(1)) != b':':
            n += c
        return json.loads(self.f.read(int(n)))

    def __call__(self, commande, **p):
        self.n += 1
        m = json.dumps([0, self.n, commande, p]).encode()
        self.s.sendall(b'%d:%s' % (len(m), m))
        _, _, erreur, r = self.lire()
        if erreur:
            raise RuntimeError(f"{commande} : {erreur['error']} {erreur['message']}")
        return r.get('value', r) if isinstance(r, dict) else r

    def js(self, expression):
        return self('WebDriver:ExecuteScript', script=f'return ({expression})', args=[])

    def chrome(self, script):
        self('Marionette:SetContext', value='chrome')
        try:
            return self('WebDriver:ExecuteScript', script=script, args=[])
        finally:
            self('Marionette:SetContext', value='content')

    def attendre(self, expression, delai=60):
        fin = time.time() + delai
        while time.time() < fin:
            try:
                if r := self.js(expression):
                    return r
            except RuntimeError:  # page en cours de chargement
                pass
            time.sleep(.3)
        return None

    def element(self, css):
        return next(iter(self('WebDriver:FindElement', using='css selector', value=css).values()))

    def ecrire(self, css, texte):
        self('WebDriver:ElementSendKeys', id=self.element(css), text=texte)

    def cliquer(self, css):
        self('WebDriver:ElementClick', id=self.element(css))

    def touche(self, t):
        self('WebDriver:PerformActions', actions=[{'type': 'key', 'id': 'k', 'actions': [{'type': 'keyDown', 'value': t}, {'type': 'keyUp', 'value': t}]}])

    def dehors(self):
        self('WebDriver:SwitchToFrame', id=None)

    def dans_page(self):
        self.dehors()
        cadre = 'iframe[name$="/burrow"]'
        if not self.attendre(f"document.querySelector('{cadre}')?.contentDocument?.querySelector('#verdict h1:not(.lecture)')"):
            return False
        self('WebDriver:SwitchToFrame', element=self.element(cadre))
        return True

    def relire(self):  # comme le rafraîchissement automatique de la page
        self.js('charger().then(() => 1)')
        return self.texte()

    def texte(self):
        return self.js("document.body.innerText").replace('\xa0', ' ')

    def verdict(self):
        return self.js("document.querySelector('#verdict').innerText").replace('\xa0', ' ')

    def bouton(self, mot):  # vrai clic sur le bouton qui porte ce texte
        self.js(f"document.querySelectorAll('.vise').forEach(b => b.classList.remove('vise')), [...document.querySelectorAll('button')].find(b => b.textContent === {json.dumps(mot)} && b.getClientRects().length).classList.add('vise')")
        self.cliquer('button.vise')

    def captures(self, nom):
        """1280×800 et 390×844, en sombre et en clair ; la page ne doit jamais déborder en largeur."""
        larges = []
        for t, l, h in (('bureau', 1280, 800), ('mobile', 390, 844)):
            self.dehors()
            # Firefox refuse une fenêtre de moins de 450 px : c'est la zone de page qui est réduite.
            self.chrome(f"const b = gBrowser.selectedBrowser; window.resizeTo(1400, 1000); b.style.cssText = 'width:{l}px;height:{h}px;max-width:{l}px;max-height:{h}px'")
            for mode, m in (('sombre', 0), ('clair', 1)):
                self.chrome(f"Services.prefs.setIntPref('layout.css.prefers-color-scheme.content-override', {m})")
                time.sleep(.7)
                self.dans_page()
                larges += self.js('''(l => document.documentElement.scrollWidth <= l ? [] : [...document.body.querySelectorAll('*')]
                    .filter(x => x.getBoundingClientRect().right > l + .5).map(x => `${innerWidth} px : ${x.tagName}.${x.className} ${x.textContent.slice(0, 40)}`))(document.documentElement.clientWidth)''')
                self.dehors()
                image = base64.b64decode(self('WebDriver:TakeScreenshot', full=False, hash=False))
                urllib.request.urlopen(urllib.request.Request(f'{CANAL}/{nom}-{t}-{mode}.png', data=image, method='PUT'))
        self.chrome("gBrowser.selectedBrowser.style.cssText = ''; Services.prefs.setIntPref('layout.css.prefers-color-scheme.content-override', 0)")
        self.dans_page()
        ok(f'{nom} : quatre captures, aucun débordement en largeur', not larges, larges)

    def erreurs(self):
        """Erreurs de la console venues du serveur, règles de sécurité (CSP) comprises."""
        return self.chrome("""return Services.console.getMessageArray().filter(m => m instanceof Ci.nsIScriptError && !(m.flags & 1)
          && /\\/burrow\\/|branding|static|Content-Security-Policy/.test(m.sourceName + m.errorMessage)).map(m => m.errorMessage + ' @ ' + m.sourceName)""")

    def fermer(self):
        self.p.kill(); self.p.wait(); shutil.rmtree(self.profil, ignore_errors=True)


class Compte:
    def __init__(self):
        self.nom, self.mdp = sh('id -un 1000'), secrets.token_hex(10)
        subprocess.run(['chpasswd'], input=f'{self.nom}:{self.mdp}', text=True, check=True)
        self.cle = re.search(r'secret key is: (\S+)', sh(f"rm -f /home/{self.nom}/.google_authenticator; runuser -l {self.nom} -c 'gulo-burrow 2fa < /dev/null'"))[1]
        self.dernier = 0

    def connexion(self, f):
        time.sleep(max(0, self.dernier + 31 - time.time()))  # un code ne sert qu'une fois
        f('WebDriver:Navigate', url=URL)
        visible = lambda css: f.attendre(f"document.querySelector('{css}')?.getClientRects().length")
        visible('#login-user-input'); f.ecrire('#login-user-input', self.nom); f.ecrire('#login-password-input', self.mdp); f.cliquer('#login-button')
        visible('#conversation-input'); f.ecrire('#conversation-input', sh(f'python3 connexion.py --code {self.cle}')); f.cliquer('#login-button')
        self.dernier = time.time()
        return f.dans_page()

    def admin(self, f):  # « Accès limité » de Cockpit, avec le mot de passe
        f.dehors()
        f.cliquer('#super-user-indicator button')
        champ = '[role=dialog] input[type=password]'
        f.attendre(f"document.querySelector('{champ}')"); f.ecrire(champ, self.mdp + ENTREE)
        # Une version de Cockpit confirme par une fenêtre : la fermer.
        f.attendre("!document.querySelector('[role=dialog] input[type=password]')")
        f.dans_page()
        return f.attendre("!document.querySelector('#verdict').innerText.includes('Accès limité')", 60)


def luminance(c):
    v = [int(c[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    r, g, b = [x / 12.92 if x <= .03928 else ((x + .055) / 1.055) ** 2.4 for x in v]
    return .2126 * r + .7152 * g + .0722 * b


def contraste(a, b):
    a, b = sorted((luminance(a), luminance(b)))
    return (b + .05) / (a + .05)


def page():
    disque = {l.split()[1]: l.split()[0] for l in sh("lsblk -dnpo NAME,SERIAL").splitlines() if len(l.split()) == 2}
    sh('systemctl stop gulos-veille.timer')  # elle rejouerait le contrôle de la mise à jour d'essai
    f, c = Firefox(), Compte()
    ok('après mot de passe et code, la page Burrow est ouverte d’office', c.connexion(f), f.js('location.href'))
    ok('accès limité : dit, sans bonne nouvelle', 'Accès limité.' in f.verdict() and 'Tout va bien' not in f.texte(), f.texte())
    c.admin(f)
    ok('droits accordés dans Cockpit : la page se relit seule', bool(f.attendre("document.querySelector('#verdict').innerText.includes('Tout va bien')")), f.texte())

    t = f.texte()
    ok('premier démarrage : trois étapes, Immich proposé', all(x in t for x in ('Pour commencer', 'Doublez vos disques', 'Installer Immich')), t)
    commande = f"sudo gulo-burrow miroir {' '.join(sorted((disque['D1'], disque['D2'])))}"
    ok('commande du miroir : les deux grands disques vides, ni la clé USB ni le petit disque', commande in t, t)
    ok('modèle de disque piégé affiché en toutes lettres', '<img' in t and 'onerror' in t and f.js("document.images.length") == 0, t)
    f.captures('premier-demarrage')
    volet = lambda: f.js("[...document.querySelectorAll('details')].find(d => d.textContent.startsWith('Restaurer Immich')).querySelector('summary').click()")
    volet(); t = f.texte()
    ok('serveur neuf : restaurer est expliqué, avec sa commande', 'phrase que vous avez notée' in t and 'sudo gulo-service restaurer immich --depot /media/…' in t and '--instantane' not in t, t)
    f.captures('restaurer'); volet()

    f.cliquer('#verdict h1')  # le clavier va au cadre de la page
    actif, vus = "document.activeElement.textContent", []
    for _ in range(15):
        f.touche(TAB); vus.append(f.js(actif)[:60])
        if vus[-1] == 'Installer Immich':
            break
    contour = f.js("getComputedStyle(document.activeElement).outlineStyle + ' ' + getComputedStyle(document.activeElement).outlineWidth")
    f.touche(ENTREE)
    ouvert = f.js("document.querySelector('dialog').open && document.querySelector('dialog').contains(document.activeElement)")
    avis = 'Sans miroir' in f.texte()
    f.touche(ECHAP)
    ok('clavier seul : bouton atteint et entouré, fenêtre ouverte, avertie de l’absence de miroir, fermée par Échap, retour au bouton',
       ouvert and avis and contour not in ('none 0px',) and not f.js("document.querySelector('dialog').open") and f.js(actif) == 'Installer Immich', (vus, contour, ouvert, avis, f.js(actif)))

    sh(f"gulo-burrow miroir {disque['D1']} {disque['D2']} --oui")
    t = f.relire()
    ok('miroir créé : montré, et l’étape disparaît', 'Miroir : chaque fichier est écrit sur les deux' in t and 'Doublez vos disques' not in t and 'utilisés sur' in t, t)

    piege = '<img src=x onerror="document.title=1"><b>gras</b>'
    subprocess.run(['gulo-burrow', '_alerte', piege], capture_output=True)
    t = f.relire()
    ok('alerte piégée affichée en toutes lettres', piege in t and 'une alerte à lire' in t and f.js("document.images.length === 0 && ![...document.querySelectorAll('b')].some(b => b.textContent === 'gras')"), t)
    f.bouton('Marquer comme réglé')
    ok('« Marquer comme réglé » : fichier d’alertes effacé, tout va bien', bool(f.attendre("document.querySelector('#verdict').innerText.includes('Tout va bien')", 20)) and not Path('/var/log/gulos/alertes').exists(), f.texte())

    sh(f"echo '{disque['SMART1']} -m root -M test -M exec /usr/share/smartmontools/smartd-runner' > /root/s.conf; smartd -c /root/s.conf -q onecheck; sleep 2")
    t = f.relire()
    ok('alerte SMART d’essai montrée', 'SMART : ' in t and 'À regarder' in f.verdict(), t)
    sh('gulo-burrow vu')

    sh("mkdir -p /var/lib/gulos; echo /mnt/hors/burrow > /etc/gulos/hors-site; touch -d '10 days ago' /var/lib/gulos/hors-site.ok")
    f.relire()
    ok('copie hors du serveur en retard : dite', 'la copie hors du serveur est en retard' in f.verdict(), f.texte())
    sh('rm /etc/gulos/hors-site /var/lib/gulos/hors-site.ok')

    # La lecture de la page ne doit pas déclencher le contrôle (qui annulerait cette fausse mise à jour et redémarrerait).
    sh("while [ $(systemctl show -P ActiveState gulos-veille.service) = activating ]; do sleep 1; done; echo '1 essai' > /var/log/gulos/maj")
    boot = Path('/proc/sys/kernel/random/boot_id').read_text()
    for _ in range(3):
        f.relire()
    f('WebDriver:Refresh'); f.dans_page()
    ok('mise à jour à contrôler : la page le dit, ne contrôle rien, ne redémarre rien', 'en cours de contrôle' in f.verdict() and Path('/var/log/gulos/maj').read_text() == '1 essai\n'
       and Path('/proc/sys/kernel/random/boot_id').read_text() == boot and not sh('systemctl list-jobs --no-legend | grep reboot'), f.texte())
    Path('/var/log/gulos/maj').unlink()

    adresse = sh(f"basename $(realpath /sys/block/{Path(disque['D2']).name}/device/..)")
    sh(f'echo 1 > /sys/bus/pci/devices/{adresse}/remove; sleep 2; touch /srv/burrow/x; sync')
    t = f.relire()
    ok('disque du miroir arraché : à réparer, emplacement vide, marche à suivre', 'un disque manque' in f.verdict() and all(x in t for x in ('Disque absent', 'gulo-burrow remplacer', 'Ouvrir le terminal')), t)
    f.captures('a-reparer')

    dehors = lambda: f.js(f"performance.getEntriesByType('resource').map(r => r.name).filter(n => !n.startsWith('{URL}'))")
    hors = dehors(); f.dehors(); hors += dehors()
    ok('aucune requête hors du serveur', not hors, hors)
    ok('aucune erreur dans la console', not f.erreurs(), f.erreurs())

    # Une seule source de couleurs : theme.conf, puis le crochet du socle.
    css = Path('/usr/share/cockpit/branding/gulos-burrow/couleurs.css')
    modes = [dict(re.findall(r'--([\w-]+): *(#[0-9A-Fa-f]{6})', b)) for b in css.read_text().split('.pf-v6-theme-dark')]
    faibles = [(i, a, b, round(contraste(m[a], m[b]), 2)) for i, m in enumerate(modes) for a, b, seuil in
               (('texte', 'fond', 4.5), ('texte2', 'fond', 4.5), ('texte2', 'surface', 4.5), ('accent', 'fond', 4.5), ('sur-accent', 'accent', 4.5), ('erreur', 'fond', 3), ('succes', 'fond', 3), ('alerte', 'fond', 3))
               if contraste(m[a], m[b]) < seuil]
    ok('contrastes lisibles, en clair et en sombre', len(modes) == 2 and not faibles, faibles)
    sh(f"curl -fs -o 0520 {CANAL}/0520; sed -i 's/^ACCENT=.*/ACCENT=\"#3FA7D6\"/' /usr/share/gulos/theme.conf; python3 0520")
    neuf = dict(re.findall(r'--([\w-]+): *(#[0-9A-Fa-f]{6})', css.read_text().split('.pf-v6-theme-dark')[1]))['accent']
    accent = lambda: f.js("getComputedStyle(document.documentElement).getPropertyValue('--accent').trim()")
    f('WebDriver:Refresh'); f.dans_page(); dans = accent(); f.dehors(); nav = accent()
    f('WebDriver:DeleteAllCookies'); f('WebDriver:Navigate', url=URL); f.attendre("document.querySelector('#login-button')?.getClientRects().length")
    ok('ACCENT changé dans theme.conf : page, navigation et connexion suivent', neuf != modes[1]['accent'] and {dans, nav, accent()} == {neuf}, (modes[1]['accent'], neuf, dans, nav, accent()))
    f.fermer()


def immich():
    f, c = Firefox(), Compte()
    ok('connexion', c.connexion(f)); c.admin(f)
    f.attendre("document.querySelector('#verdict').innerText.includes('Tout va bien')")

    def installer():
        f.bouton('Installer Immich'); f.bouton('Installer sans miroir')
        return f.attendre("document.querySelector('main').innerText.includes('Installation d’Immich')", 20)
    fini = "document.querySelector('main').innerText.includes('Échec')"
    shutil.copy('/etc/hosts', '/root/hosts')
    sh("printf '127.0.0.1 ghcr.io docker.io registry-1.docker.io\\n' >> /etc/hosts")
    ok('installation lancée depuis la page : suivie', bool(installer()), f.texte())
    second = subprocess.run(['gulo-burrow', 'action', 'sauvegarder'], capture_output=True, text=True)
    ok('une seule action à la fois', second.returncode == 1 and 'déjà en cours' in second.stderr, second)
    f.attendre(fini, 120); t = f.texte()
    ok('registre injoignable : échec montré, rien ne reste, aucun service en échec', 'une action a échoué' in t and 'Rien n’est resté en place' in t and not os.listdir('/srv/burrow') and not sh('id svc-immich 2> /dev/null; systemctl --failed --no-legend'),
       (t, os.listdir('/srv/burrow'), sh('systemctl --failed --no-legend')))
    f.captures('echec')
    f.bouton('Fermer ce message')
    ok('message d’échec fermé', bool(f.attendre('!' + fini, 20)) and 'Tout va bien' in f.verdict(), f.texte())

    shutil.copy('/root/hosts', '/etc/hosts')
    ok('seconde installation lancée', bool(installer()), f.texte())
    f.fermer()  # onglet et navigateur fermés en cours de route
    ok('navigateur fermé : l’installation continue', sh('systemctl is-active burrow-action') == 'active')
    sh('systemctl start --no-block gulos-nuit.service; sleep 2')
    refus = subprocess.run(['gulo-burrow', 'action', 'sauvegarder'], capture_output=True, text=True).stderr
    ok('la nuit attend la fin de l’installation, et la page le sait', sh('systemctl show -P ActiveState gulos-nuit.service') == 'activating' and 'sleep 10' in sh('systemctl status gulos-nuit.service')
       and json.loads(sh('gulo-burrow etat --json'))['nuit'] and 'la sauvegarde de la nuit est en cours' in refus, refus + sh('systemctl status gulos-nuit.service'))
    sh('systemctl stop gulos-nuit.service; systemctl reset-failed gulos-nuit.service')
    for _ in range(300):
        if sh('systemctl is-active burrow-action') != 'active':
            break
        time.sleep(3)
    f = Firefox(); c.connexion(f)
    if 'Accès limité' in f.verdict():
        c.admin(f)
    t = f.texte()
    ok('au retour : Immich en marche, exemplaire unique signalé, rien de sauvegardé', all(x in t for x in ('En marche', 'Ouvrir Immich', 'Un seul exemplaire', 'Rien n’a encore été sauvegardé')), t + sh('gulo-burrow action'))
    lien = f.js("[...document.querySelectorAll('a')].find(a => a.textContent === 'Ouvrir Immich')?.href")
    ok(f'le lien ouvre Immich ({lien})', lien and b'Immich' in urllib.request.urlopen(lien, timeout=30).read(), lien)

    f.bouton('Sauvegarder maintenant')
    ok('sauvegarde lancée puis annoncée terminée', bool(f.attendre("document.querySelector('#annonce').textContent === 'Sauvegarde terminée.'", 180)), f.texte())
    f.attendre("document.querySelector('#verdict').innerText.includes('Dernière sauvegarde')", 20)
    r = json.loads(sh('restic -r /srv/burrow/sauvegardes --password-file /etc/gulos/sauvegarde.cle snapshots --json --latest 1 --tag immich'))[0]['time']
    heure = datetime.datetime.fromisoformat(re.sub(r'\.\d+', '', r)).astimezone().strftime('%H:%M')
    ok(f'date affichée = celle de restic ({heure})', f'à {heure}' in f.verdict() and f'Sur ce serveur, ' in f.texte() and 'Hors du serveur, jamais' in f.texte(), f.texte())
    cle = Path('/etc/gulos/sauvegarde.cle').read_text().strip()
    tout = f.js('document.documentElement.outerHTML') + sh('gulo-burrow etat --json; cat /run/gulos/action*; journalctl -u burrow-action --no-pager')
    ok('phrase de sauvegarde absente de la page, de l’état et des journaux', len(cle) > 20 and cle not in tout)
    f.attendre("!document.querySelector('#annonce').textContent", 10)
    f.captures('tout-va-bien')
    Path('/etc/gulos/hors-site').write_text("/media/l'ailleurs/burrow\n"); f.relire()
    f.js("[...document.querySelectorAll('details')].find(d => d.textContent.startsWith('Restaurer Immich')).querySelector('summary').click()")
    code = f.js("[...document.querySelectorAll('details[open] code')].map(c => c.textContent)")
    lu = sh(f"set -- {code[0]}; echo $6") if code else ''
    ok('restaurer : le dossier de la copie, à recopier tel quel, et la restauration à une date', lu == "/media/l'ailleurs/burrow" and code[1:] == ['sudo gulo-service sauvegardes immich', 'sudo gulo-service restaurer immich --instantane …'], code)
    f.captures('restaurer-date'); Path('/etc/gulos/hors-site').unlink()

    sh('cd / && runuser -u svc-immich -- env XDG_RUNTIME_DIR=/run/user/$(id -u svc-immich) systemctl --user stop immich-server.service')
    f.relire()
    ok('Immich arrêté : à regarder', 'Immich ne répond pas' in f.verdict(), f.texte())
    ok('aucune erreur dans la console', not f.erreurs(), f.erreurs())
    f.fermer()


{'page': page, 'immich': immich}[sys.argv[1]]()
sys.exit(rate)
