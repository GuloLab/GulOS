#!/usr/bin/env python3
"""Connexion à la page web de Burrow (Cockpit) : connexion.py <url> <compte> <mot de passe> [code]. Le mot de passe vient de l'appelant.
Affiche OK, ou REFUSE avec l'étape où la connexion s'arrête. Sans code : s'arrête quand le second facteur est demandé.
Code `totp:SECRET` : calcule le code à 6 chiffres (RFC 6238) depuis la clé en base32 ; `--code SECRET` l'affiche seulement."""
import base64, hashlib, hmac, json, ssl, struct, sys, time, urllib.request, urllib.error

def totp(secret):
    cle = base64.b32decode(secret.upper() + '=' * (-len(secret) % 8))
    h = hmac.new(cle, struct.pack('>Q', int(time.time()) // 30), hashlib.sha1).digest()
    o = h[-1] & 15
    return '%06d' % ((struct.unpack('>I', h[o:o + 4])[0] & 0x7fffffff) % 10**6)

if sys.argv[1] == '--code':   # connexion.py --code <clé base32> : affiche le code du moment
    print(totp(sys.argv[2])); sys.exit()
url, user, mdp = sys.argv[1:4]
code = sys.argv[4] if len(sys.argv) > 4 else None
if code and code.startswith('totp:'): code = totp(code[5:])

ctx = ssl.create_default_context(); ctx.check_hostname = False; ctx.verify_mode = ssl.CERT_NONE
class NoRedir(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *a, **k): return None
ouvre = urllib.request.build_opener(urllib.request.HTTPSHandler(context=ctx), NoRedir).open

def appel(auth):
    r = urllib.request.Request(url + '/cockpit/login', headers={'Authorization': auth})
    try:
        x = ouvre(r, timeout=30); return x.status, x.headers, x.read().decode()
    except urllib.error.HTTPError as e:
        return e.code, e.headers, e.read().decode()

b64 = lambda s: base64.b64encode(s.encode()).decode()
st, h, corps = appel('Basic ' + b64(f'{user}:{mdp}'))
etape = 'mot de passe'
# Cockpit pose chaque question PAM dans WWW-Authenticate : « X-Conversation <id> <question en base64> ».
while st == 401 and h.get('WWW-Authenticate', '').startswith('X-Conversation'):
    _, cid, q = h['WWW-Authenticate'].split()
    print('invite :', base64.b64decode(q).decode().strip())
    if code is None: print('ARRET : second facteur demandé'); sys.exit(3)
    etape = 'code'
    st, h, corps = appel(f'X-Conversation {cid} ' + b64(code))
print('OK' if st == 200 else f'REFUSE ({etape}, HTTP {st})')
sys.exit(0 if st == 200 else 1)
