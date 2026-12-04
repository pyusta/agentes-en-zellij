#!/usr/bin/env python3
"""pant-mitad.py <izquierda|derecha> [barra] --pantalla <PANT> — una mitad de una sesión de pantalla (PANT1, PANT2): engancha un cliente
de zellij a una sesión de grupo (KIT_PREFIJO + CLAVE: T-GA…) y apunta en el registro qué mira, para quien-mira.
Para qué: con muchos grupos, cada pantalla física tiene su sesión partida en dos mitades; cada mitad enseña un grupo. Lo lanza el plano de
pantalla-kdl.py en el panel de la derecha de cada mitad (guia/05, paso 6).
Lo que hace, en cada vuelta (cada PANT_SONDEO s, 2; al momento si pant-ir.py la despierta con SIGUSR1):
  · Adónde va: <REGISTRO>/<PANT>/.destinos, una línea por mitad, «mitad sesión [pestaña]» (pestaña «-» o nada: la que toque). Lo cambia
    pant-ir.py (un clic en la fila de grupos) y se lee en cada vuelta: cambiarlo mueve la mitad sin reiniciar nada. Sin línea para esta
    mitad: la izquierda, el 1.er grupo de grupos.tsv; la derecha, el 2.º (o el 1.º si solo hay uno).
  · SOLO se engancha («zellij attach <sesión>», sin crear): si la sesión de grupo no existe o está muerta («EXITED»: attach la
    resucitaría), espera. Nunca crea sesiones ni arranca conversaciones. Solo sesiones de grupos.tsv que empiezan por KIT_PREFIJO, y
    nunca la propia sesión de pantalla.
  · Solo con alguien mirando la sesión de pantalla (algún cliente): sin nadie, se suelta. Una sesión sin cliente se queda con un tamaño
    cualquiera y estrecharía la sesión de grupo en las demás pantallas.
  · Registro (lo lee quien-mira): <REGISTRO>/<PANT>/<mitad>@<sesión de pantalla> = «SESIÓN cliente hora pid» (pid: el del cliente de
    zellij; quien-mira no lo cuenta si ya no vive). Antes de saber su número, «SESIÓN ? …» (quien-mira dice «no se sabe»: falla cerrado);
    si el cliente cambia de sesión y aún no se sabe adónde, «? ? …»; suelta, «suelto hora». Latido: si otro pisa el registro, se
    reescribe en la vuelta siguiente; y cada PANT_LATIDO s (60), con la hora nueva. Su pid, en <REGISTRO>/<PANT>/.yo-<mitad>@<sesión>
    (para que pant-ir.py la despierte).
  · Los enganches, de uno en uno en todo el equipo (candado <REGISTRO>/.enganche.lock): si dos mitades se enganchan a la vez a la misma
    sesión, cada una podría tomar por suyo el cliente de la otra.
  · Con «barra», manda al complemento del árbol (arbol.wasm) de su sesión de pantalla, por tuberías de zellij («zellij pipe»):
      grupos  «RÓTULO|SESIÓN|PUNTO;…»: los grupos de grupos.tsv con la sesión viva, en su orden; el punto, de <MARCAS>/.fuera-<sesión>
              (lo escribe aviso-estado.sh). Solo la izquierda.
      mitades «<mitad>=<sesión>» (o «<mitad>=» suelta): a qué grupo está enganchada cada mitad.
      vista   «<mitad>\\n<sesión>\\n<posición de la pestaña actual>\\n» y una línea por pestaña: «pos⇥canal⇥rótulo⇥punto⇥urgencia⇥rótulo
              de areas.tsv», en el orden de areas.tsv (una pestaña que no está, al final, con canal «·»). Canal: la carpeta del canal
              (la fila sin ├ └ de delante); urgencia 0-5, de los estados de aviso-estado.sh (<MARCAS>/<sesión>/<CLAVE>). Los textos
              van sin caracteres de control ni invisibles (Unicode Cc y Cf: ESC, saltos de línea, marcas bidi, anchura cero).
  · Para ir a la pestaña de .destinos, pulsa Alt → en su propio panel (GoToNextTab en config-interior.kdl): es una tecla de zellij y
    nunca llega a una conversación.
  · Si este fichero cambia, se suelta y se relanza solo (sin reiniciar el panel).
Variables: KIT_PLANOS (grupos.tsv y areas.tsv; ~/trabajo/sistema/planos), KIT_PREFIJO («T-»), KIT_ZELLIJ (si no, el del PATH),
  KIT_LOGS (macOS ~/Library/Logs; Linux ~/.local/state/agentes-logs; fichero agentes-pantallas.log), PANT_REGISTRO
  (~/.local/state/agentes-pantallas), PANT_MARCAS (~/.local/state/agentes-marcas), PANT_CONFIG_DIR (la carpeta de configuración de
  zellij para el cliente; si no, la que deja arrancar.sh en ~/.local/state/agentes-zellij/grupos, si está), PANT_SONDEO, PANT_LATIDO.
  Se queda con ZELLIJ_SOCKET_DIR (las sesiones de prueba); quita las demás ZELLIJ*, CLAUDE* y ANTHROPIC* al lanzar zellij.
macOS y Linux, Python 3.9. Códigos: 0 terminó (SIGTERM, SIGHUP) · 2 uso (o ZELLIJ_SESSION_NAME no vale).
"""
import sys
if not sys.flags.isolated:
    del sys.path[0]   # sin -I, Python buscaría módulos antes en la carpeta del script
import fcntl, json, os, re, select, shutil, signal, subprocess, time, unicodedata

H = os.path.expanduser("~")
PLANOS = os.environ.get("KIT_PLANOS") or os.path.join(H, "trabajo", "sistema", "planos")
PRE = os.environ.get("KIT_PREFIJO", "T-")
Z = os.environ.get("KIT_ZELLIJ") or shutil.which("zellij") or "zellij"
BASE_REG = os.environ.get("PANT_REGISTRO") or os.path.join(H, ".local", "state", "agentes-pantallas")
MARCAS = os.environ.get("PANT_MARCAS") or os.path.join(H, ".local", "state", "agentes-marcas")
_EST = os.environ.get("XDG_STATE_HOME") or os.path.join(H, ".local", "state")
CONFIG_DIR = os.environ.get("PANT_CONFIG_DIR") or os.path.join(_EST, "agentes-zellij", "grupos")
LOGS = os.environ.get("KIT_LOGS") or (os.path.join(H, "Library", "Logs") if sys.platform == "darwin"
                                      else os.path.join(H, ".local", "state", "agentes-logs"))
LOG = os.path.join(LOGS, "agentes-pantallas.log")
SONDEO = float(os.environ.get("PANT_SONDEO", "2"))
LATIDO = float(os.environ.get("PANT_LATIDO", "60"))
YO_SES = os.environ.get("ZELLIJ_SESSION_NAME", "")
YO_PANEL = os.environ.get("ZELLIJ_PANE_ID", "")
YO_PANEL = YO_PANEL if YO_PANEL.isdigit() else ""
LIMPIO = {k: v for k, v in os.environ.items()
          if not k.startswith(("ZELLIJ", "CLAUDE", "ANTHROPIC")) or k == "ZELLIJ_SOCKET_DIR"}
ALT_DERECHA = ["27", "91", "49", "59", "51", "67"]          # ESC [ 1 ; 3 C = Alt → (GoToNextTab en config-interior.kdl)
NOMBRE_OK = re.compile(r"^[A-Za-z0-9_-]{1,60}$")
_PUNTOS = ("🔴", "🟢", "🟡", "🔵", "🔄")
_K = {"error": 5, "atencion": 4, "pensando": 3, "fondo": 3, "fin": 2, "visto": 1}
_K_PUNTO = {"🔴": 5, "🟢": 2, "🟡": 3, "🔵": 1}
USO = "uso: pant-mitad.py izquierda|derecha [barra] --pantalla <PANT>"

# Lo que fija main() (o las pruebas, con configura()).
MITAD, BARRA, PANTALLA, REG, REGNOMBRE = "", False, "", "", ""
ARRANQUE = time.time()
DEST, PESTANA = None, ""


def configura(mitad, barra, pantalla, ses=None):
    global MITAD, BARRA, PANTALLA, REG, REGNOMBRE, YO_SES
    if ses is not None:
        YO_SES = ses
    MITAD, BARRA, PANTALLA = mitad, barra, pantalla
    REG = os.path.join(BASE_REG, pantalla)
    REGNOMBRE = "%s@%s" % (mitad, YO_SES or pantalla)   # una mitad por fichero y por sesión de pantalla: no se pisan


def log(m):
    try:
        os.makedirs(LOGS, exist_ok=True)
        with open(LOG, "a", encoding="utf-8") as f:
            f.write("%s pant-mitad %s %s %s\n" % (time.strftime("%Y-%m-%d %H:%M:%S"), PANTALLA, MITAD, m))
    except OSError:
        pass


def q(*args, timeout=10):
    """(código, salida) de una orden de zellij; (1, "") si no se pudo lanzar o tardó demasiado."""
    try:
        r = subprocess.run([Z, *args], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                           universal_newlines=True, env=LIMPIO, timeout=timeout)
        return r.returncode, r.stdout
    except (OSError, subprocess.TimeoutExpired):
        return 1, ""


def sesiones():
    """Las sesiones vivas, o None si no se sabe. Sin «-s»: con él, zellij no escribe la marca «EXITED» de las sesiones muertas."""
    rc, out = q("list-sessions", "-n")
    if rc != 0:
        return None
    return {l.split()[0] for l in out.splitlines() if l.split() and "EXITED" not in l}


def clientes(ses):
    """[(id, panel enfocado)] de una sesión, o None si no se puede saber."""
    rc, out = q("--session", ses, "action", "list-clients")
    filas = out.splitlines()
    if rc or not filas or not filas[0].startswith("CLIENT_ID"):
        return None
    return [(l.split()[0], l.split()[1]) for l in filas[1:] if len(l.split()) >= 2 and l.split()[0].isdigit()]


def _tsv(ruta):
    """Las filas de un .tsv (listas de campos), o [] si no se puede leer."""
    try:
        with open(ruta, encoding="utf-8") as f:
            return [l.rstrip("\n").split("\t") for l in f if l.strip()]
    except (OSError, UnicodeDecodeError):
        return []


def grupos():
    """[(clave, sesión, rótulo)] de grupos.tsv, en su orden (sin sesión: KIT_PREFIJO + clave)."""
    out = []
    for t in _tsv(os.path.join(PLANOS, "grupos.tsv")):
        c = t[0].strip()
        if c:
            s = t[1].strip() if len(t) > 1 and t[1].strip() else PRE + c
            out.append((c, s, t[2].strip() if len(t) > 2 else c))
    return out


def sesion_valida(s):
    """Una sesión de grupo: nombre sencillo, con KIT_PREFIJO, en grupos.tsv y que no es la propia sesión de pantalla."""
    return (bool(s) and bool(NOMBRE_OK.match(s)) and s.startswith(PRE) and s != YO_SES and s != PANTALLA
            and s in {x for _, x, _ in grupos()})


def limpio(s):
    """Sin caracteres de control ni invisibles (Unicode Cc y Cf), que falsearían lo que pinta el árbol."""
    return "".join(c for c in str(s) if unicodedata.category(c) not in ("Cc", "Cf"))


def destino():
    """(sesión, pestaña) de esta mitad: su línea de .destinos o, si no la hay (o no vale), la de serie. (None, "") sin grupos."""
    try:
        with open(os.path.join(REG, ".destinos"), encoding="utf-8") as f:
            for l in f:
                t = l.split("#")[0].strip().split(None, 2)
                if len(t) >= 2 and t[0] == MITAD:
                    if sesion_valida(t[1]):
                        p = t[2].strip() if len(t) > 2 else ""
                        return t[1], ("" if p == "-" else p)
                    log("destino «%s» no vale (no es una sesión de grupo): uso el de serie" % t[1])
                    break
    except (OSError, UnicodeDecodeError):
        pass
    g = [s for _, s, _ in grupos() if sesion_valida(s)]
    if not g:
        return None, ""
    return (g[1] if MITAD == "derecha" and len(g) > 1 else g[0]), ""


def escribe_reg(nombre, texto):
    os.makedirs(REG, exist_ok=True)
    p = os.path.join(REG, nombre)
    tmp = os.path.join(REG, ".%s.tmp-%d" % (nombre.lstrip("."), os.getpid()))   # oculto: quien-mira no lo lee a medias
    with open(tmp, "w", encoding="utf-8") as f:
        f.write(texto + "\n")
    os.replace(tmp, p)


_REG_MIO = {"k": None, "t": 0.0}        # («reg», sesión, cliente, pid) o («suelto»,), y cuándo se escribió


def _escribe_mio(k):
    if k[0] == "reg":
        escribe_reg(REGNOMBRE, "%s %s %d %d" % (k[1], k[2], int(time.time()), k[3]))
    else:
        escribe_reg(REGNOMBRE, "suelto %d" % int(time.time()))
    _REG_MIO.update(k=k, t=time.time())


def registra(ses, cliente, pid):
    _escribe_mio(("reg", ses, cliente, pid))
    if cliente != "?":
        barra("mitades", "%s=%s" % (MITAD, ses))


def suelto():
    _escribe_mio(("suelto",))
    barra("mitades", "%s=" % MITAD)


def latido():
    """El registro dice lo que esta mitad sabe: si lo pisó otro, se reescribe ya; si no, cada LATIDO segundos, con la hora nueva."""
    k = _REG_MIO["k"]
    if k is None:
        return
    try:
        with open(os.path.join(REG, REGNOMBRE), encoding="utf-8") as f:
            t = f.read().split()
    except (OSError, UnicodeDecodeError):
        t = []
    if k[0] == "reg":
        bien = len(t) >= 4 and t[0] == str(k[1]) and t[1] == str(k[2]) and t[3] == str(k[3])
    else:
        bien = len(t) >= 1 and t[0] == "suelto"
    if not bien:
        log("latido: el registro decía «%s», que no es lo mío: lo reescribo" % " ".join(t)[:80])
        _escribe_mio(k)
    elif time.time() - _REG_MIO["t"] >= LATIDO:
        _escribe_mio(k)


def barra(nombre, carga):
    """Una tubería al complemento del árbol de la sesión de pantalla. Solo con «barra»: sin complemento, nadie la recogería."""
    if BARRA and YO_SES:
        q("--session", YO_SES, "pipe", "--name", nombre, "--", carga, timeout=5)


def punto_de_grupo(ses):
    """El punto del grupo que deja aviso-estado.sh en <MARCAS>/.fuera-<sesión> («🔴 🟢 🟡 🔵»; «-» o nada: sin punto)."""
    try:
        with open(os.path.join(MARCAS, ".fuera-" + ses), encoding="utf-8") as f:
            p = f.read().strip()
    except (OSError, UnicodeDecodeError):
        return ""
    return "" if p in ("", "-") else p


_ult_grupos = {"carga": None, "t": 0.0}


def carga_grupos(vivas):
    return ";".join("%s|%s|%s" % (limpio(r).replace("|", " ").replace(";", " "), s, limpio(punto_de_grupo(s)).replace("|", " ").replace(";", " "))
                    for _, s, r in grupos() if s in vivas and NOMBRE_OK.match(s))


def grupos_y_puntos():
    """(Solo la izquierda.) Los grupos con su sesión viva y su punto. Se manda si cambia y, por si el complemento se acaba de cargar,
    cada 5 s el primer minuto y luego cada 30 s."""
    if not BARRA or MITAD != "izquierda":
        return
    s = sesiones()
    if s is None:
        return
    carga = carga_grupos(s)
    cada = 5 if time.time() - ARRANQUE < 60 else 30
    if carga and (carga != _ult_grupos["carga"] or time.time() - _ult_grupos["t"] > cada):
        barra("grupos", carga)
        _ult_grupos.update(carga=carga, t=time.time())


def estados_de(ses):
    """{nº de panel: urgencia 0-5} de los estados de aviso-estado.sh (<MARCAS>/<sesión>/<CLAVE> = «estado hora panel»)."""
    out = {}
    d = os.path.join(MARCAS, ses)
    try:
        nombres = os.listdir(d)
    except OSError:
        return out
    for n in nombres:
        if n.startswith("."):
            continue
        try:
            with open(os.path.join(d, n), encoding="utf-8") as f:
                t = f.read().split()
        except (OSError, UnicodeDecodeError):
            continue
        if len(t) >= 3 and t[2].isdigit():
            out[int(t[2])] = max(out.get(int(t[2]), 0), _K.get(t[0], 0))
    return out


def sin_signo(r):
    """«├ HILO 1», «└ HILO 1» y «  │ └ HILO 1» → «HILO 1»."""
    return re.sub(r"^[\s├└│┌┬─]+", "", r).strip()


def sin_punto(nombre):
    """(rótulo, punto) del nombre de una pestaña («CANAL 1 🟡» → «CANAL 1», «🟡»)."""
    nombre = (nombre or "").strip()
    if " " in nombre and nombre.rsplit(" ", 1)[1] in _PUNTOS:
        r, p = nombre.rsplit(" ", 1)
        return r.strip(), p
    return nombre, ""


def carga_vista(ses, tabs, panes, foco, areas_filas, estados):
    """La carga «vista» (sin efectos: la usan vista() y las pruebas). foco: «terminal_N» o «plugin_N» del cliente de esta mitad."""
    num = int(foco.split("_")[1]) if foco and "_" in foco and foco.split("_")[1].isdigit() else -1
    tab_id = next((p.get("tab_id") for p in panes if p.get("id") == num and bool(p.get("is_plugin")) == foco.startswith("plugin_")), None)
    grupo = next((c for c, s, _ in grupos() if s == ses), ses[len(PRE):])
    orden, canal_de, crudo_de, sin_s = {}, {}, {}, {}
    canal = None
    for t in areas_filas:
        if len(t) < 3 or t[0].strip() != grupo:
            continue
        r_ = t[2].strip()
        if not re.match(r"^[\s├└│]", t[2]):          # una fila sin signo es un canal; las de detrás con ├ └, sus hilos
            canal = t[1].strip()
        if r_ in orden:
            continue
        orden[r_] = len(orden)
        canal_de[r_] = limpio(canal or t[1].strip())
        crudo_de[r_] = limpio(t[2].rstrip())
        s_ = sin_signo(r_)                            # el nombre sin ├ └ │: solo si es único en el grupo (None si se repite)
        sin_s[s_] = r_ if s_ not in sin_s else None
    paneles_de = {}
    for p in panes:
        if not p.get("is_plugin"):
            paneles_de.setdefault(p.get("tab_id"), []).append(p.get("id"))
    filas, actual = [], ""
    for t in tabs:
        rot, punto = sin_punto(limpio(t.get("name") or ""))
        k = max([estados.get(i, 0) for i in paneles_de.get(t.get("tab_id"), [])] or [0]) or _K_PUNTO.get(punto, 0)
        try:
            pos = int(t.get("position", 0))
        except (TypeError, ValueError):
            continue
        # la pestaña se cruza con areas.tsv por su nombre exacto y, si no está, por el nombre sin el signo cuando es único en el grupo
        cl = rot if rot in orden else (sin_s.get(sin_signo(rot)) or rot)
        filas.append((orden.get(cl, 10 ** 6 + pos), "%d\t%s\t%s\t%s\t%d\t%s" % (
            pos, canal_de.get(cl, "·"), rot, punto, k, crudo_de.get(cl, rot))))
        if tab_id is not None and t.get("tab_id") == tab_id:
            actual = str(pos)
    filas.sort()
    return "%s\n%s\n%s\n%s" % (MITAD, ses, actual, "\n".join(f for _, f in filas))


_ult_vista = {"carga": None, "t": 0.0}


def vista(m):
    """Manda al árbol de ESTA mitad las pestañas de su grupo (una por conversación) y en cuál está ella."""
    if not BARRA or not m.ses or m.ses == "?" or not m.id or m.id == "?":
        return
    rc, out = q("--session", m.ses, "action", "list-tabs", "-j")
    rc2, out2 = q("--session", m.ses, "action", "list-panes", "-j")
    c = dict(clientes(m.ses) or [])
    if rc or rc2 or m.id not in c:
        return
    try:
        tabs, panes = json.loads(out), json.loads(out2)
    except ValueError:
        return
    if not isinstance(tabs, list) or not isinstance(panes, list):
        return
    carga = carga_vista(m.ses, tabs, panes, c[m.id], _tsv(os.path.join(PLANOS, "areas.tsv")), estados_de(m.ses))
    if carga != _ult_vista["carga"] or time.time() - _ult_vista["t"] > (5 if time.time() - ARRANQUE < 60 else 30):
        barra("vista", carga)
        _ult_vista.update(carga=carga, t=time.time())


_R, _W = os.pipe()
os.set_blocking(_R, False)
os.set_blocking(_W, False)


def dormir(seg):
    """Como time.sleep, pero un SIGUSR1 (pant-ir.py, tras un clic en la fila) despierta al momento."""
    try:
        select.select([_R], [], [], seg)
    except (InterruptedError, OSError):
        pass
    try:
        while os.read(_R, 512):
            pass
    except (BlockingIOError, OSError):
        pass


def _pid_vivo(pid):
    try:
        os.kill(int(pid), 0)
        return True
    except ProcessLookupError:
        return False
    except PermissionError:
        return True
    except (ValueError, OverflowError):
        return False


def registrados_por_otros():
    """Los clientes que ya tienen dueño: los de las demás mitades de todas las pantallas, con su pid vivo. {sesión: {ids}}."""
    out = {}
    try:
        pantallas = [d for d in os.listdir(BASE_REG) if not d.startswith(".") and os.path.isdir(os.path.join(BASE_REG, d))]
    except OSError:
        pantallas = []
    for pant in pantallas:
        d = os.path.join(BASE_REG, pant)
        for n in os.listdir(d):
            if n.startswith(".") or ".tmp" in n or (pant == PANTALLA and n == REGNOMBRE):
                continue
            try:
                with open(os.path.join(d, n), encoding="utf-8") as f:
                    t = f.read().split()
            except (OSError, UnicodeDecodeError):
                continue
            if len(t) >= 4 and t[3].isdigit() and _pid_vivo(t[3]):
                out.setdefault(t[0], set()).add(t[1])
    return out


def otra_enganchando():
    """¿La izquierda de esta sesión de pantalla se está enganchando ahora («SESIÓN ? …», pid vivo, de hace menos de 15 s)? La derecha
    espera: si las dos se enganchan a la vez a la misma sesión, cada una ve dos clientes nuevos y no sabe cuál es el suyo."""
    if MITAD != "derecha":
        return False
    p = os.path.join(REG, "izquierda@" + (YO_SES or PANTALLA))
    try:
        with open(p, encoding="utf-8") as f:
            t = f.read().split()
        edad = time.time() - os.stat(p).st_mtime
    except (OSError, UnicodeDecodeError):
        return False
    return len(t) >= 4 and t[1] == "?" and t[3].isdigit() and edad < 15 and _pid_vivo(t[3])


def pantalla_tiene_cliente():
    """¿Mira alguien la sesión de pantalla? None si no se sabe."""
    if not YO_SES:
        return None
    c = clientes(YO_SES)
    return None if c is None else len(c) > 0


def orden_enganche(ses):
    """La orden con la que se engancha: un cliente, nunca crea la sesión (sin --create ni plano)."""
    cfg = ["--config-dir", CONFIG_DIR] if os.path.isfile(os.path.join(CONFIG_DIR, "config.kdl")) else []
    return [Z] + cfg + ["attach", ses]


class Mitad:
    def __init__(self):
        self.hijo = None
        self.ses = None             # sesión registrada
        self.id = None              # número de cliente registrado (o «?»)
        self.foto = {}              # {sesión: {ids}} al registrar: para reconocer el número nuevo si cambia de sesión
        self.ultima_salida = 0.0
        self.fallos = 0             # lecturas seguidas sin ver mi cliente (list-clients a veces no lo lista mientras otro se engancha)
        self.id_previo = None       # el número de antes de quedarme en «?»: si vuelve y nadie lo reclama, es el mío

    def foto_de(self, extra=()):
        s = sesiones() or set()
        return {x: {c for c, _ in (clientes(x) or [])} for x in s if x.startswith(PRE) or x == DEST or x in extra}

    def enganchar(self):
        """Los enganches, de uno en uno en todo el equipo: un candado común desde la foto de clientes hasta que el número propio queda
        registrado."""
        ruta = os.path.join(BASE_REG, ".enganche.lock")
        os.makedirs(BASE_REG, exist_ok=True)
        fd = open(ruta, "a")
        t0 = time.time()
        while True:
            try:
                fcntl.flock(fd, fcntl.LOCK_EX | fcntl.LOCK_NB)
                break
            except OSError:
                if time.time() - t0 > 30:
                    fd.close()
                    log("el candado de enganche lleva 30 s cogido: lo intento en la vuelta siguiente")
                    return False
                time.sleep(0.2)
        try:
            return self._enganchar()
        finally:
            try:
                fcntl.flock(fd, fcntl.LOCK_UN)
            finally:
                fd.close()

    def _enganchar(self):
        antes = clientes(DEST)
        if antes is None:
            return False
        antes = {c for c, _ in antes}
        try:
            self.hijo = subprocess.Popen(orden_enganche(DEST), env=LIMPIO)
        except OSError as e:
            log("no pude lanzar zellij (%s)" % e)
            return False
        registra(DEST, "?", self.hijo.pid)                    # antes de saber el número: «no se sabe»
        nuevo, t0 = None, time.time()
        while time.time() - t0 < 10 and self.hijo.poll() is None:
            c = clientes(DEST)
            if c is not None:
                n = {x for x, _ in c} - antes
                if len(n) == 1:
                    nuevo = n.pop()
                    break
                if len(n) > 1:
                    break
            time.sleep(0.2)
        if nuevo is None:
            log("no sé cuál es mi cliente en %s (dos nuevos a la vez o no apareció): me suelto y lo repito" % DEST)
            self.soltar()
            return False
        self.ses, self.id = DEST, nuevo
        registra(DEST, nuevo, self.hijo.pid)
        self.foto = self.foto_de()
        log("enganchada a %s como cliente %s (pid %d)" % (DEST, nuevo, self.hijo.pid))
        if PESTANA:
            self.ir_a_pestana(PESTANA)
        return True

    def ir_a_pestana(self, nombre):
        """Lleva SOLO a este cliente a la pestaña «nombre» (sin su punto) con Alt → en su propio panel."""
        for _ in range(40):
            rc, out = q("--session", self.ses, "action", "list-tabs", "-j")
            rc2, out2 = q("--session", self.ses, "action", "list-panes", "-j")
            c = dict(clientes(self.ses) or [])
            try:
                tabs, panes = json.loads(out), json.loads(out2)
            except ValueError:
                return
            foco = c.get(self.id)
            if rc or rc2 or not foco or "_" not in foco:
                return
            num = int(foco.split("_")[1])
            tab = next((p.get("tab_id") for p in panes if p.get("id") == num and bool(p.get("is_plugin")) == foco.startswith("plugin_")), None)
            actual = next((sin_punto(t.get("name"))[0] for t in tabs if t.get("tab_id") == tab), "")
            if actual.upper() == nombre.upper():
                log("en la pestaña %s" % nombre)
                return
            if not any(sin_punto(t.get("name"))[0].upper() == nombre.upper() for t in tabs):
                log("la pestaña %s no existe en %s: me quedo en %s" % (nombre, self.ses, actual))
                return
            if not YO_PANEL or not YO_SES:
                return
            q("--session", YO_SES, "action", "write", "-p", "terminal_" + YO_PANEL.split("_")[-1], *ALT_DERECHA)
            time.sleep(0.4)
        log("no llegué a la pestaña %s" % nombre)

    def soltar(self):
        if self.hijo and self.hijo.poll() is None:
            self.hijo.send_signal(signal.SIGTERM)
            try:
                self.hijo.wait(5)
            except subprocess.TimeoutExpired:
                self.hijo.kill()
                self.hijo.wait()
        self.hijo, self.ses, self.id = None, None, None
        suelto()

    def vigilar(self):
        """¿Sigue mi cliente donde lo registré? Si no (cambió de sesión), busco su número nuevo."""
        if self.ses is None or self.id is None:
            return
        c = clientes(self.ses)
        if c is None:
            return                               # no se puede saber ahora: se mira en la vuelta siguiente
        if self.id in {x for x, _ in c}:
            self.fallos = 0
            return
        self.fallos += 1
        if self.fallos < 3:                       # una lectura sin mi cliente no basta
            return
        self.fallos = 0
        otros = registrados_por_otros()
        ahora = self.foto_de(extra=(self.ses,))
        cand = [(s, i) for s, ids in ahora.items() for i in ids - self.foto.get(s, set()) - otros.get(s, set())]
        if len(cand) == 1:
            self.ses, self.id = cand[0]
            registra(self.ses, self.id, self.hijo.pid)
            self.foto = ahora
            log("mi cliente cambió de sesión: ahora %s, cliente %s" % (self.ses, self.id))
        else:
            registra("?", "?", self.hijo.pid)
            log("mi cliente se fue de %s y no sé adónde (%d candidatos): «?» hasta saberlo" % (self.ses, len(cand)))
            self.foto = ahora
            self.id_previo = (self.ses, self.id)
            self.ses, self.id = "?", "?"

    def buscar_otra_vez(self):
        """Con «?»: en cada vuelta, si en alguna sesión hay justo un cliente nuevo sin dueño, es el mío."""
        otros = registrados_por_otros()
        ahora = self.foto_de()
        if self.id_previo:
            s0, i0 = self.id_previo
            if i0 in ahora.get(s0, set()) and i0 not in otros.get(s0, set()):
                self.ses, self.id, self.id_previo = s0, i0, None
                registra(self.ses, self.id, self.hijo.pid)
                log("recuperado: %s, cliente %s" % (self.ses, self.id))
                self.foto = ahora
                return
        cand = [(s, i) for s, ids in ahora.items() for i in ids - self.foto.get(s, set()) - otros.get(s, set())]
        if len(cand) == 1:
            self.ses, self.id = cand[0]
            registra(self.ses, self.id, self.hijo.pid)
            log("encontrado: %s, cliente %s" % (self.ses, self.id))
        self.foto = ahora


def pinta(t):
    sys.stdout.write("\x1b[2J\x1b[H\n  %s\n" % t)
    sys.stdout.flush()


def main():
    global DEST, PESTANA
    a = sys.argv[1:]
    pantalla = ""
    if "--pantalla" in a:
        i = a.index("--pantalla")
        pantalla = a[i + 1] if i + 1 < len(a) else ""
        a = a[:i] + a[i + 2:]
    if len(a) not in (1, 2) or a[0] not in ("izquierda", "derecha") or a[1:] not in ([], ["barra"]) or not NOMBRE_OK.match(pantalla):
        print(USO, file=sys.stderr)
        return 2
    if YO_SES and not NOMBRE_OK.match(YO_SES):
        print("pant-mitad: ZELLIJ_SESSION_NAME «%s» no es un nombre de sesión sencillo: no hago nada" % limpio(YO_SES)[:60], file=sys.stderr)
        return 2
    configura(a[0], a[1:] == ["barra"], pantalla)
    yo_fichero = os.path.abspath(__file__)
    yo_mtime = os.stat(yo_fichero).st_mtime
    DEST, PESTANA = destino()

    def salir(*_):
        raise SystemExit(0)
    signal.signal(signal.SIGTERM, salir)
    signal.signal(signal.SIGHUP, salir)
    signal.set_wakeup_fd(_W)
    signal.signal(signal.SIGUSR1, lambda *_: None)       # pant-ir.py: «mira ya .destinos»
    escribe_reg(".yo-" + REGNOMBRE, str(os.getpid()))
    m = Mitad()
    suelto()
    log("arranca (destino %s, pestaña %s, sesión %s, panel %s)" % (DEST or "-", PESTANA or "-", YO_SES or "-", YO_PANEL or "-"))
    ultimo_aviso = ""
    try:
        while True:
            cliente = pantalla_tiene_cliente()
            vivo = m.hijo is not None and m.hijo.poll() is None
            if m.hijo is not None and not vivo:              # el cliente salió solo (despegado, la sesión de grupo se cerró…)
                log("mi cliente salió (código %s)" % m.hijo.returncode)
                m.hijo, m.ses, m.id = None, None, None
                suelto()
                m.ultima_salida = time.time()
            aviso = ""
            if cliente is False:
                if vivo:
                    m.soltar()
                    log("suelta: nadie mira la sesión de pantalla")
                aviso = "Nadie mira esta pantalla: la mitad está suelta y no gasta nada."
            elif cliente is None:
                aviso = ""                                  # no se sabe: no se toca nada
            elif not vivo:
                DEST, PESTANA = destino()
                if DEST is None:
                    aviso = "No hay ningún grupo en %s: espero." % os.path.join(PLANOS, "grupos.tsv")
                elif time.time() - m.ultima_salida < 10:
                    aviso = "El cliente salió; vuelvo a engancharme en unos segundos."
                elif DEST not in (sesiones() or set()):
                    aviso = "%s no está abierta: espero (esta mitad nunca la crea)." % DEST
                elif otra_enganchando() or (MITAD == "derecha" and time.time() - ARRANQUE < 2):
                    aviso = "Espero a que la izquierda acabe de engancharse."
                else:
                    pinta("Enganchando a %s…" % DEST)
                    if m.enganchar():
                        ultimo_aviso = ""
                        dormir(SONDEO)
                        continue
            else:
                if m.id == "?":
                    m.buscar_otra_vez()
                else:
                    m.vigilar()
                nd = destino()
                if nd[0] is not None and nd != (DEST, PESTANA):  # .destinos cambió: a la sesión o pestaña nueva
                    log("destino nuevo %s %s (antes %s %s): me suelto y me engancho allí" % (nd[0], nd[1] or "-", DEST, PESTANA or "-"))
                    m.soltar()
                    DEST, PESTANA = nd
                    continue
            try:
                if os.stat(yo_fichero).st_mtime != yo_mtime:   # código nuevo: me suelto y me relanzo (sin reiniciar el panel)
                    log("pant-mitad.py ha cambiado: me relanzo")
                    m.soltar()
                    os.execv(sys.executable, [sys.executable, "-I", yo_fichero] + sys.argv[1:])
            except OSError:
                pass
            if aviso and aviso != ultimo_aviso and (m.hijo is None or m.hijo.poll() is not None):
                pinta(aviso)
                ultimo_aviso = aviso
            latido()
            grupos_y_puntos()
            vista(m)
            dormir(SONDEO)
    except (SystemExit, KeyboardInterrupt):
        pass
    finally:
        m.soltar()
        log("termina")
    return 0


if __name__ == "__main__":
    sys.exit(main())
