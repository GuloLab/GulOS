#!/usr/bin/env python3
"""Canal d'essai : la VM vient chercher ses commandes (GET /N.sh) et y rend ses sorties (PUT /out.N). Dossier : argv[1], port : argv[2]."""
import http.server, os, sys
os.chdir(sys.argv[1])
class H(http.server.SimpleHTTPRequestHandler):
    def do_PUT(self):
        n = int(self.headers['Content-Length'])
        p = os.path.normpath(self.path.lstrip('/'))  # sous-dossier permis (un canal par VM), jamais au-dessus
        if p.startswith('..'): self.send_response(403); self.end_headers(); return
        open(p, 'wb').write(self.rfile.read(n))
        self.send_response(204); self.end_headers()
    def log_message(self, *a): pass
http.server.ThreadingHTTPServer(('0.0.0.0', int(sys.argv[2])), H).serve_forever()
