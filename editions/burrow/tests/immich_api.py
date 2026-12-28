#!/usr/bin/env python3
"""Appels à l'API d'Immich, pour les essais. Le mot de passe vient de l'appelant (jamais écrit dans le dépôt).
  immich_api.py <url> inscrire <courriel> <mot de passe>                  premier compte (administrateur)
  immich_api.py <url> envoyer  <courriel> <mot de passe> <fichier>        affiche l'identifiant de la photo envoyée
  immich_api.py <url> empreinte <courriel> <mot de passe> <identifiant>   affiche le sha256 de l'original servi par Immich
  immich_api.py <url> effacer  <courriel> <mot de passe> <identifiant>   efface la photo, sans corbeille
  immich_api.py <url> compter  <courriel> <mot de passe>                  affiche le nombre de photos du compte"""
import hashlib, json, sys, urllib.request, uuid

url, cmd, courriel, mdp = sys.argv[1:5]

def appel(chemin, donnees=None, jeton=None, type_='application/json', brut=False, methode=None):
    h = {'Accept': 'application/json'}
    if donnees is not None: h['Content-Type'] = type_
    if jeton: h['Authorization'] = 'Bearer ' + jeton
    r = urllib.request.Request(url + '/api' + chemin, data=donnees, headers=h, method=methode)
    with urllib.request.urlopen(r, timeout=120) as x:
        c = x.read()
    return c if brut else json.loads(c or b'null')

def connecte():
    d = json.dumps({'email': courriel, 'password': mdp}).encode()
    return appel('/auth/login', d)['accessToken']

if cmd == 'inscrire':
    appel('/auth/admin-sign-up', json.dumps({'email': courriel, 'name': 'Essai', 'password': mdp}).encode())
    print('compte créé')
elif cmd == 'envoyer':
    jeton, chemin = connecte(), sys.argv[5]
    corps, lim = b'', uuid.uuid4().hex
    champs = {'deviceAssetId': 'essai-' + lim[:8], 'deviceId': 'essai', 'fileCreatedAt': '2026-12-20T10:00:00.000Z',
              'fileModifiedAt': '2026-12-20T10:00:00.000Z'}
    for k, v in champs.items():
        corps += f'--{lim}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'.encode()
    corps += (f'--{lim}\r\nContent-Disposition: form-data; name="assetData"; filename="photo.jpg"\r\n'
              'Content-Type: image/jpeg\r\n\r\n').encode() + open(chemin, 'rb').read() + f'\r\n--{lim}--\r\n'.encode()
    print(appel('/assets', corps, jeton, f'multipart/form-data; boundary={lim}')['id'])
elif cmd == 'empreinte':
    print(hashlib.sha256(appel(f'/assets/{sys.argv[5]}/original', jeton=connecte(), brut=True)).hexdigest())
elif cmd == 'effacer':
    appel('/assets', json.dumps({'ids': [sys.argv[5]], 'force': True}).encode(), connecte(), methode='DELETE')
elif cmd == 'compter':
    print(appel('/server/statistics', jeton=connecte())['photos'])
