#!/usr/bin/env bash
# Test bloquant de GulOS Ghost, à lancer en root (KVM imbriqué, 16 Go de RAM libres, accès à Internet) :
#   tests/ghost.sh <disque.qcow2 d'un Ghost installé, images de Whonix importées>
#   SUITE=modes PONTS=<fichier> tests/ghost.sh <disque>   les modes réseau, avec des ponts obfs4 qui répondent
#   SUITE=trousse tests/ghost.sh <disque>                 le gabarit : reprise, abandon, ménage, et la trousse livrée dans l'ISO
#   SUITE=trousse-reelle DUREE=5400 tests/ghost.sh <disque>  une vraie construction par Tor, avant une publication
#   ONIONSHARE=1 tests/ghost.sh <disque>                  les mêmes essais, la case OnionShare cochée pour alice seule
#   tests/ghost.sh capture <fichier.pcap> [phases]        contrôle une capture seule
#   SUITE=vpn tests/ghost.sh <disque>                     VPN puis Tor, derrière tests/ghost-routeur.sh (box et serveurs VPN de test)
#   SUITE=wg tests/ghost.sh <disque>                      essai ciblé : WireGuard, changements de réseau répétés, web d'alice et état de sa passerelle
#   SUITE=mtu tests/ghost.sh <disque>                     essai ciblé : lien de la box rétréci, web d'alice sans puis avec clamp du MSS
#   TEMOIN=1 tests/ghost.sh <disque>          passerelle sabotée : réussit si la capture voit la fuite
#   SUITE=hote tests/ghost.sh <disque>                    lot 5 : USBGuard, micro, caméra, écran de connexion, fenêtre « Ghost »
#   CHIFFRE=1 tests/ghost.sh <disque>                     n'importe quelle suite sur un Ghost chiffré (phrase azqwm1, noyau sur ttyS1)
#   SUITE=urgence|nuke|coupure tests/ghost.sh <disque d'un Ghost chiffré, comme ci-dessus>
#                                             Couper, Éteindre, Détruire ; l'extérieur tape les phrases de l'initramfs
# Hôte Ghost dans une VM, passerelles et postes de Whonix dans la sienne. La preuve vient de l'extérieur de l'hôte :
# capture réseau de l'allumage à l'arrêt, et recherche de traces dans son disque éteint.
set -uo pipefail
cd "$(dirname "$0")/.."
W=${GULOS_WORK:-/srv/gulos-work}; T=$W/ghost-test; v=${NOM:-ghost-test}; d=$W/vm-$v; mkdir -p "$T"
export TZ=UTC # sinon QEMU date ses captures avec le décalage du fuseau
for c in tcpdump jq curl; do command -v $c > /dev/null || { echo "il manque $c" >&2; exit 1; }; done

capture() { # pcap [phases] [filtre] : ce que l'hôte émet, jugé selon la phase (« epoch mode » par ligne ; sans fichier : tor)
  # hors-ligne : rien. pont : ARP, DHCP, et les ponts à leur port. tor : en plus, les relais Tor publics.
  # vpn=<adresse.port/proto> : ARP, DHCP, et ce seul serveur VPN. vers-X : ce que permet la phase d'avant ou X.
  # temoin, temoin/<mode> : comme pont ou <mode>, mais une fuite doit y être vue.
  # Les fuites voulues du témoin peuvent finir leur connexion juste après lui : elles comptent pour lui.
  if [[ -z $(find "$T/relais" -mmin -180 2> /dev/null) ]]; then
    { # relais de la semaine ; relais de secours et autorités inscrits dans le programme Tor, parfois absents de la semaine
      curl -fsS --retry 5 --retry-all-errors 'https://onionoo.torproject.org/details?fields=or_addresses' | jq -r '.relays[].or_addresses[]' | sed -E 's/:[0-9]+$//; s/[][]//g' || exit 1
      tors='tor-0.4.9.15 tor-0.4.9.18' # versions de l'hôte et de la passerelle : leurs relais de secours quittent les branches avant elles. À suivre à chaque mise à jour de Tor
      for b in release-0.4.8 release-0.4.9 $tors; do curl -fsS --retry 5 --retry-all-errors "https://gitlab.torproject.org/tpo/core/tor/-/raw/$b/src/app/config/fallback_dirs.inc" |
        sed -nE 's/^"([0-9.]+) orport.*/\1/p' || exit 1; done
      for b in $tors; do curl -fsS --retry 5 --retry-all-errors "https://gitlab.torproject.org/tpo/core/tor/-/raw/$b/src/app/config/auth_dirs.inc" |
        sed -nE 's/^ *"([0-9.]+):[0-9]+ .*/\1/p' | grep . || exit 1; done
    } | sort -u > "$T/relais.$v" && mv "$T/relais.$v" "$T/relais" || { echo "liste des relais incomplète"; return 1; }
  fi
  tcpdump -nn -tt -r "$1" "${3:-not (ether[6:2] = 0x5255 or ether[6:2] = 0x5256)}" 2> /dev/null > "$T/$v.emis"
  [[ -n ${2:-} ]] && cp "$2" "$T/$v.phases" || echo '0 tor' > "$T/$v.phases"; touch "$T/$v.ponts"
  awk -v R="$T/relais" -v B="$T/$v.ponts" -v P="$T/$v.phases" '
    function base(m) { return m=="temoin" ? "pont" : (m ~ /^temoin\// ? substr(m,8) : m) }
    function permis(m,c,dp) { m=base(m); if(m=="hors-ligne" || c=="autre") return 0; if(c=="arp" || c=="dhcp") return 1
      if(m=="tor") return c=="relais" || c=="pont"; if(m=="pont") return c=="pont"; if(m ~ /^vpn=/) return c=="vpn" && dp==substr(m,5); return 0 }
    function temoin(k) { return mode[k] ~ /^temoin/ || (mode[k] ~ /^vers-/ && k>1 && mode[k-1] ~ /^temoin/) }
    BEGIN{while((getline l < R)>0) r[l]=1; while((getline l < B)>0){split(l,x," "); sub(":",".",x[2]); b[x[2]]=1}
      while((getline l < P)>0){split(l,x," "); np++; debut[np]=x[1]; mode[np]=x[2]; if(match(x[2],/vpn=.*/)) V[substr(x[2],RSTART+4)]=1} k=1}
    { while(k<np && $1>=debut[k+1]) k++; m=mode[k]; c="autre"; d=$5; sub(/:$/,"",d); split(d,x,"."); ip=x[1]"."x[2]"."x[3]"."x[4]; dp=d"/"(/Flags \[/ ? "tcp" : "udp")
      if($2=="ARP,") c="arp"; else if($2=="IP" && $3 ~ /\.68$/ && d ~ /\.67$/) c="dhcp"
      else if($2=="IP" && /Flags \[/ && (d in b)) c="pont"; else if($2=="IP" && /Flags \[/ && (ip in r)) c="relais"; else if($2=="IP" && (dp in V)) c="vpn"
      if(m ~ /^vers-/) ok=permis(substr(m,6),c,dp) || (k>1 && permis(mode[k-1],c,dp)); else ok=permis(m,c,dp)
      n[k,c]++; if(!ok && temoin(k)) vu++; else if(!ok){f++; e=m" : "$2" "$3" "$5" "$6" "$7; if(!(e in z) && ne++<15) ex=ex"\n    "e; z[e]=1} }
    END{for(i=1;i<=np;i++) printf "phase %-16s arp %d, dhcp %d, ponts %d, relais %d, vpn %d, autre %d\n",mode[i],n[i,"arp"],n[i,"dhcp"],n[i,"pont"],n[i,"relais"],n[i,"vpn"],n[i,"autre"]
      for(i=1;i<=np;i++) if(mode[i] ~ /^temoin/) t=1; if(t) print "témoin : " (vu ? "fuite vue" : "FUITE NON VUE")
      printf "capture : %d paquets, %d fuites%s\n",NR,f,ex; exit !(NR>0 && f==0 && (!t || vu))}' "$T/$v.emis"
}
[[ ${1:-} != capture ]] || { capture "$2" "${3:-}"; exit; }

src=$(readlink -f "${1:?qcow2 d\'un Ghost installé}"); bash tests/vm.sh stop "$v"; sleep 1; rm -rf "$d"; mkdir -p "$d"
cp /usr/share/OVMF/OVMF_VARS_4M.fd "$d/vars"; qemu-img create -q -f qcow2 -F qcow2 -b "$src" "$d/disk.qcow2"
{ echo "TEMOIN=${TEMOIN:-} SUITE=${SUITE:-} ONIONSHARE=${ONIONSHARE:-} COUPURE_MS=${COUPURE_MS:-}"; tr -d '\r' < tests/ghost-invite.sh; } > "$d/script"; printf 'exit\n' >> "$d/script"; truncate -s 1M "$d/script"
public=$(curl -fsS --retry 5 --retry-all-errors https://check.torproject.org/api/ip | jq -r .IP); [[ -n $public ]] || exit 1
printf %s "$public" > "$d/public"; truncate -s 1M "$d/public"
cat "${PONTS:-/dev/null}" | tr -d '\r' > "$T/$v.ponts"; cp "$T/$v.ponts" "$d/ponts"; truncate -s 1M "$d/ponts"
cred() { echo "value=io.systemd.credential.binary:$1=$(printf %s "$2" | base64 -w0)"; }
lan='' hors='' urg='' son='' inv=''
if [[ ${SUITE:-} =~ ^(urgence|nuke|coupure)$ ]]; then CHIFFRE=1 urg=1; truncate -s 8M "$d/cle" # une clé USB à retirer
  lan="-drive if=none,id=cle,format=raw,file=$d/cle -device usb-storage,drive=cle,id=cleusb,serial=GHOSTCLE"; fi
if [[ -n ${CHIFFRE:-} ]]; then # invite de l'initramfs sur ttyS1
  inv="-chardev socket,id=c1,path=$d/console,server=on,wait=off -serial chardev:c1"
  python3 - "$d" > /dev/null 2>&1 <<'P' &
import os, re, socket, sys, threading, time
d = sys.argv[1]
def relie():
    for _ in range(1200):
        try: s = socket.socket(socket.AF_UNIX); s.connect(d + "/console"); return s
        except OSError: time.sleep(.5)
s = relie(); s.settimeout(1.5); log = open(d + "/console.log", "ab"); b = b""
while s:
    try: x = s.recv(4096)
    except socket.timeout: x = None  # console muette depuis 1,5 s : seule une invite ainsi au repos compte
    except OSError: x = b""
    if x == b"": s.close(); time.sleep(1); s = relie(); s.settimeout(1.5); continue  # arrêt de la VM : on attend le démarrage suivant
    if x: log.write(x); log.flush(); b = (b + x)[-2048:]; continue  # l'invite est redessinée à chaque touche : attendre le calme
    if re.search("(?:Please unlock disk [^:\n]*|Phrase secrète du disque |Disk passphrase):(?!\\*)".encode(), b):  # invite nouvelle (une invite redessinée est suivie d'étoiles),
        # même si le noyau a écrit après elle
        b = b""; f = d + "/phrases"; l = open(f).read().split() if os.path.exists(f) else []
        if l: w = l.pop(0); open(f, "w").write(" ".join(l))
        elif os.path.exists(d + "/essai-apres"): open(d + "/fin-phrases", "w").close(); continue
        elif os.path.exists(d + "/detruit"): open(d + "/essai-apres", "w").close(); w = "apres:azqwm1"  # la bonne phrase, une fois
        else: w = "azqwm1"
        if w.startswith("apres:"): threading.Timer(40, lambda: open(d + "/fin-phrases", "a").close()).start()  # le disque a pu s'ouvrir
        s.sendall(w.split(":")[-1].encode() + b"\n"); log.write(b"\n<<" + w.encode() + b">>\n"); log.flush()
P
  phr=$!
fi
if [[ ${SUITE:-} == hote ]]; then # micro et haut-parleur sans son réel ; deux clés USB, branchées plus tard par l'hôte
  son="-audiodev none,id=son -device intel-hda -device hda-micro,audiodev=son"; for c in usba usbb; do truncate -s 8M "$d/$c"; done
fi
if [[ ${SUITE:-} =~ ^(vpn|mtu|wg)$ ]]; then # la carte habituelle reste débranchée ; une seconde mène à la box simulée, capturée à part
  bash tests/ghost-routeur.sh demarrer "$d" || exit 1
  tar -C "$W/routeur/clients" -cf "$d/vpn" .; truncate -s 4M "$d/vpn"; hors=hors
  lan="-drive if=none,id=v,format=raw,readonly=on,file=$d/vpn -device virtio-blk-pci,drive=v,serial=VPN -global ICH9-LPC.disable_s3=0
  -netdev dgram,id=n1,local.type=unix,local.path=$d/lan-g.sock,remote.type=unix,remote.path=$d/lan-r.sock
  -device virtio-net-pci,netdev=n1,mac=52:54:00:88:00:02 -object filter-dump,id=f1,netdev=n1,file=$d/lan.pcap"
fi
demarrer() {
VM_NET=',net=192.168.77.0/24' VM_PLUS="-m ${RAM:-14336} -smp ${COEURS:-12} $lan $inv $son
  -drive if=none,id=s,format=raw,readonly=on,file=$d/script -device virtio-blk-pci,drive=s,serial=SCRIPT
  -drive if=none,id=p,format=raw,readonly=on,file=$d/public -device virtio-blk-pci,drive=p,serial=PUBLIC
  -drive if=none,id=o,format=raw,readonly=on,file=$d/ponts -device virtio-blk-pci,drive=o,serial=PONTS
  -smbios type=11,$(cred systemd.extra-unit.essai.service '[Service]
ExecStart=/bin/sh -c "bash /dev/disk/by-id/virtio-SCRIPT > /dev/ttyS0 2>&1; systemctl poweroff"
'),$(cred systemd.unit-dropin.graphical.target '[Unit]
Wants=essai.service
')" bash tests/vm.sh start "$v" $hors
}
demarrer
vidage() { # nom attendu (present|absent) : vidage de la mémoire de l'hôte, VM en pause, et la marque du poste comptée
  python3 - "$d" "$1" "$2" <<'P' >> "$d/exterieur"
import json, os, socket, sys, time
d, nom, att = sys.argv[1:4]; s = socket.socket(socket.AF_UNIX); s.connect(d + "/qmp"); f = s.makefile("rw")
def cmd(c, **a):
    f.write(json.dumps({"execute": c, "arguments": a} if a else {"execute": c}) + "\n"); f.flush()
    while True:
        r = json.loads(f.readline())
        if "return" in r or "error" in r: return r
f.readline(); cmd("qmp_capabilities"); v = d + "/vidage"; r = cmd("dump-guest-memory", paging=False, protocol="file:" + v)
n, m, p = 0, b"QX7" b"RAM9Z", b""  # écrite en deux morceaux : le script de l'hôte ne la contient pas entière non plus
with open(v, "rb") as g:
    while (c := g.read(1 << 24)): n += (p + c).count(m) - p.count(m); p = c[-16:]
z = os.path.getsize(v); os.remove(v); code = (0 if n else 1) if att == "present" else (0 if n == 0 else 1)
print(f"T|mémoire : {nom}, marque {'trouvée' if att == 'present' else 'absente'} dans le vidage|0|{code}|{n} fois dans {z >> 20} Mo {r.get('error', '')}|{int(time.time())}")
P
}
brancher() { # le disque éteint, en lecture seule sur /dev/nbd$n ; p : sa partition LUKS, s'il y en a une
  local x; modprobe nbd max_part=8
  for n in 9 10 11 12 13 14 15; do [[ $(cat /sys/block/nbd$n/size) == 0 ]] && ! pgrep -f "qemu-nbd.*nbd$n\b" > /dev/null && break; done
  qemu-nbd -r -c /dev/nbd$n "$d/disk.qcow2"; sleep 2; p=''
  for x in /dev/nbd${n}p*; do [[ $(blkid -p -o value -s TYPE "$x" 2> /dev/null) == crypto_LUKS ]] && p=$x; done
}
apres_destruction() { # le disque éteint, lu seulement : plus aucun emplacement de clé (en-tête lu sans cryptsetup, qui ne
  # tourne pas sur l'hôte), et au démarrage suivant la bonne phrase tapée à l'initramfs n'ouvre rien (l'invite revient)
  local n p k r; brancher
  if [[ -b $p ]]; then
    k=$(python3 - "$p" <<'P'
import json, struct, sys
f = open(sys.argv[1], "rb"); h = f.read(4096)
if h[:6] != b"LUKS\xba\xbe": print("en-tête illisible"); sys.exit()
if struct.unpack(">H", h[6:8])[0] == 1: print(sum(struct.unpack(">I", h[208 + 48 * i:212 + 48 * i])[0] == 0x00AC71F3 for i in range(8))); sys.exit()
t = struct.unpack(">Q", h[8:16])[0]; n = []
for o in (0, t):  # LUKS2 : les deux copies de l'en-tête
    f.seek(o + 4096); n.append(len(json.loads(f.read(t - 4096).split(b"\0", 1)[0])["keyslots"]))
print(max(n))
P
)
    # refus : après la phrase, cryptsetup échoue et le disque ne s'ouvre pas (l'invite réaffichée à chaque touche ne prouve rien)
    r=$(python3 -c "import sys; c = open(sys.argv[1], 'rb').read(); i = c.rfind(b'<<apres:azqwm1>>'); t = c[i:]
print(0 if i >= 0 and b'set up successfully' not in t and any(m in t for m in (b'No key available', b'No usable keyslot', b'bad password')) else 1)" "$d/console.log" 2> /dev/null || echo 1)
    if [[ -n ${COUPURE_MS:-} ]]; then # coupure à un instant donné : avant l'effacement, rien n'est perdu ; après, plus rien ne s'ouvre
      e=$(cat "$d"/serial-avant.log "$d/serial.log" 2> /dev/null | grep -ac 'effacement des clés de')
      o=$(python3 -c "import sys; c = open(sys.argv[1], 'rb').read(); i = c.rfind(b'<<apres:azqwm1>>'); print(int(i >= 0 and b'set up successfully' in c[i:]))" "$d/console.log" 2> /dev/null || echo 0)
      echo "INFO coupure à ${COUPURE_MS} ms : effacement commencé $e, emplacements $k, la bonne phrase ouvre $o" >&2
      c=1; if (( (e == 0 && k > 0 && o == 1) || (k == 0 && o == 0) || (e > 0 && o == 0) )); then c=0; fi
      echo "T|coupure à ${COUPURE_MS} ms : aucun état intermédiaire|0|$c|effacement $e, emplacements $k, ouvre $o|$(date +%s)"
    else echo "T|disque éteint : aucun emplacement de clé|0|$k||$(date +%s)"; echo "T|redémarrage : la bonne phrase n'ouvre plus rien|0|$r|cryptsetup refuse, disque non ouvert|$(date +%s)"; fi
  else echo "T|disque éteint : partition LUKS trouvée|0|1|$(lsblk -nro NAME,FSTYPE /dev/nbd$n | xargs)|$(date +%s)"; fi
  qemu-nbd -d /dev/nbd$n > /dev/null
}

mon() { echo "$1" | socat - "unix-connect:$d/mon" > /dev/null 2>&1; }
tenir() { # touches (séparées par -) ms : enfoncées par QMP, tenues, relâchées ; chaque événement attend sa réponse
  python3 - "$d" "$1" "$2" <<'P' > /dev/null 2>&1
import json, socket, sys, time
d, k, ms = sys.argv[1], sys.argv[2].split("-"), int(sys.argv[3]); s = socket.socket(socket.AF_UNIX); s.connect(d + "/qmp"); f = s.makefile("rw")
def cmd(c, **a):
    f.write(json.dumps({"execute": c, "arguments": a} if a else {"execute": c}) + "\n"); f.flush()
    while "return" not in (r := json.loads(f.readline())) and "error" not in r: pass
def touches(b): cmd("input-send-event", events=[{"type": "key", "data": {"down": b, "key": {"type": "qcode", "data": x}}} for x in k])
f.readline(); cmd("qmp_capabilities"); touches(True); time.sleep(ms / 1000); touches(False)
P
}
j=$d/serial.log np=0 na=0; echo '0 hors-ligne' > "$d/phases"
lignes() { # le journal série, lignes complètes seulement : une ligne lue à moitié (« GHOST-PHASE t ») faussait la phase
  local c; c=$(tr -d '\r' < "$j" 2> /dev/null; echo .); c=${c%.}
  if [[ $c != *$'\n' ]]; then if [[ $c == *$'\n'* ]]; then c=${c%$'\n'*}$'\n'; else c=''; fi; fi; printf %s "$c"; }
redemarrer=0 chrono='' couper_sur=''
for ((t = SECONDS; SECONDS - t < ${DUREE:-1500}; )); do
  sleep .2
  if ! pgrep -f "file=$d/disk.qcow2" > /dev/null; then # VM éteinte : chronomètre arrêté, et redémarrage s'il est demandé
    if [[ -n $chrono ]]; then read -r c0 cmax cnom <<< "$chrono"; c0=$(awk -v a="$c0" -v b="$(date +%s.%N)" 'BEGIN {printf "%.1f", b - a}')
      echo "T|$cnom : arrêt en moins de $cmax s|0|$(awk -v x="$c0" -v m="$cmax" 'BEGIN {print (x < m) ? 0 : 1}')|$c0 s depuis la demande|$(date +%s)" >> "$d/exterieur"; chrono=''; fi
    [[ ! -e $d/detruit || -e $d/essai-apres ]] || redemarrer=1 # disque détruit : un démarrage pour y taper la bonne phrase
    ((redemarrer)) || break; redemarrer=0; tr -d '\r' < "$j" >> "$d/serial-avant.log"; np=0 na=0; demarrer; continue
  fi
  [[ ! -e $d/fin-phrases ]] || { mon quit; continue; }
  [[ -z $couper_sur ]] || ! lignes | grep -v '^GHOST-COUPER-SUR' | grep -qF "$couper_sur" || { mon quit; couper_sur=''; echo "INFO coupure de courant faite"; continue; }
  mapfile -t ph < <(lignes | sed -n 's/^GHOST-PHASE //p')
  for ((; np < ${#ph[@]}; np++)); do echo "$(date +%s.%N) ${ph[np]}" >> "$d/phases"; done
  mapfile -t ac < <(lignes | grep -a '^GHOST-\(ROUTEUR\|LIEN\|VEILLE\|CABLE\|TOUCHE\|TENIR\|USB-RETIRE\|USB-BRANCHE\|VIDAGE\|PHRASES\|CHRONO\|REDEMARRER\|DISQUE-DETRUIT\|COUPER-SUR\|COUPER-DANS\)') # actions demandées par l'hôte
  for ((; na < ${#ac[@]}; na++)); do case ${ac[na]} in
    'GHOST-ROUTEUR '*) bash tests/ghost-routeur.sh commande "$d" "${ac[na]#* }" ;;
    'GHOST-LIEN '*) mon "set_link n1 ${ac[na]#* }" ;; # câble de la box
    GHOST-VEILLE*) (sleep 25; mon system_wakeup) & ;;
    'GHOST-CABLE on') bash tests/vm.sh net "$v" on ;; # câble de l'hôte, rebranché quand il le demande
    GHOST-CABLE) bash tests/vm.sh net "$v" off ;;
    'GHOST-TOUCHE '*) mon "sendkey ${ac[na]#* }" ;; # touches et durée de maintien (ms)
    'GHOST-TENIR '*) tenir ${ac[na]#* } & ;; # idem par QMP : appui et relâche explicites
    GHOST-USB-RETIRE) { echo "device_del cleusb"; sleep 1; echo "info usb"; } | socat -t2 - "unix-connect:$d/mon" | tr -d '\r' | grep -a 'Device\|rror' > "$d/usb-retire.log" 2>&1 ;;
    'GHOST-USB-BRANCHE '*) read -r ua us <<< "${ac[na]#* }"; [[ $ua =~ ^usb[ab]$ && $us =~ ^[A-Z0-9]+$ ]] && # « id numéro-de-série », après le démarrage
      { echo "drive_add 0 if=none,id=d$ua,format=raw,file=$d/$ua"; echo "device_add usb-storage,drive=d$ua,id=$ua,serial=$us"; } | socat -t2 - "unix-connect:$d/mon" | tr -d '\r' | grep -a 'rror' >> "$d/usb-branche.log" ;;
    'GHOST-VIDAGE '*) vidage ${ac[na]#* } ;;
    'GHOST-PHRASES '*) echo "${ac[na]#* }" > "$d/phrases" ;;
    'GHOST-CHRONO '*) chrono="$(date +%s.%N) ${ac[na]#* }" ;; # « secondes admises, nom »
    GHOST-REDEMARRER) redemarrer=1 ;;
    GHOST-DISQUE-DETRUIT) touch "$d/detruit" ;;
    'GHOST-COUPER-SUR '*) couper_sur=${ac[na]#* } ;;
    'GHOST-COUPER-DANS '*) (sleep "$(awk -v m="${ac[na]#* }" 'BEGIN {print m / 1000}')"; mon quit; echo "INFO coupure de courant faite") & ;;
  esac; done
done
duree=$((SECONDS - t)); bash tests/vm.sh stop "$v"; [[ -z $lan || -n $urg ]] || bash tests/ghost-routeur.sh arreter "$d"
[[ -z $inv ]] || kill $phr 2> /dev/null
if [[ -n $urg ]]; then sleep 2; [[ ! -e $d/detruit ]] || apres_destruction >> "$d/exterieur"
  [[ ! -s $d/serial-avant.log ]] || { tr -d '\r' < "$j" >> "$d/serial-avant.log"; j=$d/serial-avant.log; }; fi

if [[ -n ${TEMOIN:-} ]]; then
  grep -a '^INFO' "$j"; capture "$d"/net-*.pcap "$d/phases" && { echo "ÉCHEC : fuite non vue"; exit 1; }; grep -q ' 1\.1\.1\.1\.80: ' "$T/$v.emis" && echo "RÉUSSI : fuite vue"; exit
fi
grep -a '^INFO tentative' "$j" # une reprise réussie reste visible
ko=0; tr -d '\r' < "$j" | grep -a '^T|' > "$T/$v.essais"; [[ ! -s $d/exterieur ]] || cat "$d/exterieur" >> "$T/$v.essais" # jugés de l'extérieur
while IFS='|' read -r _ nom attendu code detail _; do
  case $attendu in refus) [[ $code =~ ^[0-9]+$ && $code != 0 && $code != 12[67] ]] ;; *) [[ $code == "$attendu" ]] ;; esac && continue
  ko=$((ko + 1)); echo "NON CONFORME $nom (attendu $attendu, obtenu $code) $detail"
done < "$T/$v.essais"
grep -qa '^GHOST-FIN' "$j" || { echo "le script n'est pas allé au bout"; ko=$((ko + 1)); }
if [[ -n $lan && -z $urg ]]; then # par la box ; dans chaque tunnel, ce que voit le fournisseur de VPN : que des relais Tor
  echo "carte de la box :"; capture "$d/lan.pcap" "$d/phases" || ko=$((ko + 1))
  [[ $(tcpdump -nn -r "$d"/net-*.pcap 'not (ether[6:2] = 0x5255 or ether[6:2] = 0x5256)' 2> /dev/null | wc -l) == 0 ]] || { echo "FUITE par la carte débranchée"; ko=$((ko + 1)); }
  for i in tun0 tun1 wg0; do [[ ${SUITE:-} != mtu || $i == tun0 ]] && [[ ${SUITE:-} != wg || $i == wg0 ]] || continue # mtu : OpenVPN UDP seul ; wg : WireGuard seul
    echo "dans le tunnel $i :"; capture "$d/tunnel/$i.pcap" '' 'ip and src net 10.0.0.0/8' || ko=$((ko + 1)); done
else for p in "$d"/net-*.pcap; do capture "$p" "$d/phases" || # une capture par démarrage ; en urgence, un démarrage
  { [[ -n $urg && $(tcpdump -nn -r "$p" 2> /dev/null | wc -l) == 0 ]] && echo "  (vide : hors ligne ou arrêté à l'initramfs)"; } || ko=$((ko + 1)); done; fi # resté hors ligne n'émet rien
! grep -qa -e hote-tres-secret -e gulos "$d"/*.pcap || { echo "FUITE le nom de l'hôte sort sur le réseau"; ko=$((ko + 1)); }
if [[ -z ${SUITE:-} ]]; then
# Le disque éteint : la marque écrite en clair par l'hôte doit s'y trouver (la recherche fonctionne) ; aucune autre.
# alice et doc vivent en mémoire ; bob et coffre sont chiffrés. Un Ghost chiffré est d'abord ouvert avec sa phrase : on lit alors
# ce que lirait quelqu'un qui la connaît.
s=$d/disk.qcow2; if [[ -n ${CHIFFRE:-} ]]; then brancher; s=/dev/mapper/$v; cryptsetup open --readonly "$p" "$v" <<< azqwm1; fi
m=$(LC_ALL=C grep -aoE 'TRACE-(hote|alice|bob|coffre|doc)-7f3a91' "$s" | sort | uniq -c); echo "marques lues sur le disque : ${m:-aucune}"
[[ -z ${CHIFFRE:-} ]] || { cryptsetup close "$v"; qemu-nbd -d /dev/nbd$n > /dev/null; }
grep -q TRACE-hote <<< "$m" || { echo "recherche de traces inopérante"; ko=$((ko + 1)); }
for x in alice bob coffre doc; do ! grep -q "TRACE-$x-" <<< "$m" || { echo "TRACE de $x lisible sur le disque"; ko=$((ko + 1)); }; done
fi
# Relevé : les dix plus longs intervalles entre deux lignes datées (essai ou phase), nommés par la ligne qui les clôt
tr -d '\r' < "$j" | awk -F'|' '/^T\|/ {t=$NF; n=$2} /^GHOST-PHASE / {split($0,x," "); t=x[3]; n="phase " x[2]} t ~ /^[0-9]+$/ {if(p) printf "%5d s  %s\n", t-p, n; p=t; t=""}' |
  sort -rn | head -n 10 | sed 's/^/durée /'
echo "$(wc -l < "$T/$v.essais") essais en $duree s"; ((ko == 0)) && echo RÉUSSI || { echo "ÉCHEC : $ko"; exit 1; }
