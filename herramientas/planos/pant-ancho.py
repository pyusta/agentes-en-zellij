#!/usr/bin/env python3
"""pant-ancho.py <PANT> <izquierda|derecha> <tanto por ciento> — guarda el ancho de la columna del árbol de una mitad de pantalla.
Para qué: lo lanza el complemento del árbol (arbol.wasm, clave «pant_ancho» de su plano) cuando arrastras la raya de la columna y el
ancho lleva un momento quieto. pantalla-kdl.py lo usa al hacer el plano, para que la columna salga con el ancho que dejaste.
Guarda el ancho de la columna de ESA mitad en tanto por ciento de la PANTALLA entera (en zellij, el «size» en % de un panel anidado es
sobre la pantalla entera, no sobre la mitad), en <REGISTRO>/<PANT>/ancho-<mitad>, de forma atómica.
  · Lanzado por el complemento (hay ZELLIJ_SESSION_NAME): no se fía del número que le dan.
      - si esa sesión no tiene ningún cliente, no guarda nada (código 3): sin ventana, el tamaño de la pantalla no es el tuyo;
      - si lo tiene, mide la columna con zellij (list-tabs y list-panes) y guarda eso; si no puede medir, no guarda (código 3).
  · A mano (sin ZELLIJ_SESSION_NAME): guarda el número que le das.
Solo valores de 3 a 90; si no, no toca nada (código 2).
Variables: KIT_ZELLIJ (si no, el del PATH), PANT_REGISTRO (~/.local/state/agentes-pantallas), KIT_LOGS (agentes-pantallas.log).
macOS y Linux, Python 3.9.
Códigos: 0 guardado · 2 uso o valor fuera de lo sensato · 3 no guardado (sin cliente o sin medida).
"""
import sys
if not sys.flags.isolated:
    del sys.path[0]   # sin -I, Python buscaría módulos antes en la carpeta del script
import json, os, re, shutil, subprocess, time

H = os.path.expanduser("~")
Z = os.environ.get("KIT_ZELLIJ") or shutil.which("zellij") or "zellij"
BASE_REG = os.environ.get("PANT_REGISTRO") or os.path.join(H, ".local", "state", "agentes-pantallas")
LOGS = os.environ.get("KIT_LOGS") or (os.path.join(H, "Library", "Logs") if sys.platform == "darwin"
                                      else os.path.join(H, ".local", "state", "agentes-logs"))
NOMBRE_OK = re.compile(r"^[A-Za-z0-9_-]{1,60}$")
USO = "uso: pant-ancho.py <PANT> izquierda|derecha <tanto por ciento>"


def log(m):
    try:
        os.makedirs(LOGS, exist_ok=True)
        with open(os.path.join(LOGS, "agentes-pantallas.log"), "a", encoding="utf-8") as f:
            f.write("%s pant-ancho %s\n" % (time.strftime("%Y-%m-%d %H:%M:%S"), m))
    except OSError:
        pass


def z(ses, *args):
    env = {k: v for k, v in os.environ.items() if not k.startswith(("ZELLIJ", "CLAUDE", "ANTHROPIC")) or k == "ZELLIJ_SOCKET_DIR"}
    try:
        r = subprocess.run([Z, "--session", ses, "action", *args], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                           universal_newlines=True, env=env, timeout=10)
        return r.returncode, r.stdout
    except (OSError, subprocess.TimeoutExpired):
        return 1, ""


def es_arbol(p):
    url = p.get("plugin_url") or ""
    return bool(p.get("is_plugin")) and "arbol" in os.path.basename(url.rstrip("/"))


def medido(ses, mitad):
    """(hay_cliente, % de la pantalla de la columna de esa mitad o None) según zellij. hay_cliente None: no se sabe."""
    rc, out = z(ses, "list-clients")
    filas = out.splitlines()
    if rc != 0 or not filas or not filas[0].startswith("CLIENT_ID"):
        return None, None
    if not [l for l in filas[1:] if l.split()]:
        return False, None
    rc1, t = z(ses, "list-tabs", "-j")
    rc2, p = z(ses, "list-panes", "-a", "-j")
    if rc1 or rc2:
        return True, None
    try:
        vista = int(json.loads(t)[0]["viewport_columns"])
        cols = sorted((int(x["pane_x"]), int(x["pane_columns"])) for x in json.loads(p) if es_arbol(x) and int(x.get("pane_rows", 0)) > 3)
    except (ValueError, KeyError, IndexError, TypeError):
        return True, None
    if len(cols) != 2 or vista <= 0:
        return True, None
    _, w = cols[0] if mitad == "izquierda" else cols[1]
    return True, w * 100.0 / vista


def main():
    a = sys.argv[1:]
    if len(a) != 3 or not NOMBRE_OK.match(a[0]) or a[1] not in ("izquierda", "derecha"):
        log("orden rara %r: no hago nada" % (a,))
        print(USO, file=sys.stderr)
        return 2
    try:
        r = float(a[2])
    except ValueError:
        log("valor raro %r: no hago nada" % a[2])
        print(USO, file=sys.stderr)
        return 2
    if r != r:   # NaN
        return 2
    pant, mitad = a[0], a[1]
    ses = os.environ.get("ZELLIJ_SESSION_NAME", "")
    if ses:
        cliente, real = medido(ses, mitad)
        if cliente is False:
            log("%s %s: la sesión %s no tiene cliente: no guardo el %.1f %% que ve la columna" % (pant, mitad, ses, r))
            return 3
        if real is None:
            log("%s %s: no puedo medir la sesión %s: no guardo nada" % (pant, mitad, ses))
            return 3
        if abs(real - r) > 0.6:
            log("%s %s: la columna decía %.1f %% y zellij mide %.1f %%: guardo lo que mide zellij" % (pant, mitad, r, real))
        r = real
    if not 3.0 <= r <= 90.0:
        log("%s %s: %.1f %% fuera de lo sensato: no lo guardo" % (pant, mitad, r))
        return 2
    d = os.path.join(BASE_REG, pant)
    os.makedirs(d, exist_ok=True)
    f = os.path.join(d, "ancho-" + mitad)
    tmp = os.path.join(d, ".ancho-%s.tmp-%d" % (mitad, os.getpid()))
    with open(tmp, "w", encoding="utf-8") as fh:
        fh.write("%.1f\n" % r)
    os.replace(tmp, f)
    log("%s %s: columna al %.1f %% de la pantalla" % (pant, mitad, r))
    return 0


if __name__ == "__main__":
    sys.exit(main())
