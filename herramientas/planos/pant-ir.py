#!/usr/bin/env python3
"""pant-ir.py <izquierda|derecha> <sesión> --pantalla <PANT> — lleva una mitad de una sesión de pantalla a otro grupo.
Para qué: lo lanza el complemento del árbol (arbol.wasm, clave «pant_ir» de su plano) con un clic en la fila de grupos o con Alt 1-8 /
Ctrl+Alt ←/→. También vale a mano, para elegir qué grupo enseña cada mitad: se recuerda.
Qué hace: cambia la línea de esa mitad en <REGISTRO>/<PANT>/.destinos («mitad sesión -»; «-»: la pestaña que toque) y despierta con
SIGUSR1 a su pant-mitad.py (el pid de <REGISTRO>/<PANT>/.yo-<mitad>@*, solo si su orden es de verdad «python… <ruta>/pant-mitad.py
<mitad> … --pantalla <PANT>»), que se suelta y se engancha a la sesión nueva. Si no la despierta, la mitad lo ve igual en su vuelta
siguiente.
No hace nada (falla cerrado) si la mitad o la pantalla no valen, si la sesión no empieza por KIT_PREFIJO, no está en grupos.tsv o es la
propia sesión de pantalla, o si zellij no dice que esté viva (una sesión muerta, «EXITED», no vale: attach la resucitaría). Nunca crea
sesiones.
Variables: KIT_PLANOS (grupos.tsv; ~/trabajo/sistema/planos), KIT_PREFIJO («T-»), KIT_ZELLIJ (si no, el del PATH), PANT_REGISTRO
(~/.local/state/agentes-pantallas), KIT_LOGS (fichero agentes-pantallas.log). Se queda con ZELLIJ_SOCKET_DIR (sesiones de prueba). macOS y Linux, Python 3.9.
Códigos: 0 hecho · 1 no se mueve (la sesión no existe, no es de grupo o no se sabe) · 2 uso.
"""
import sys
if not sys.flags.isolated:
    del sys.path[0]   # sin -I, Python buscaría módulos antes en la carpeta del script
import os, re, shutil, signal, subprocess, time

H = os.path.expanduser("~")
PRE = os.environ.get("KIT_PREFIJO", "T-")
PLANOS = os.environ.get("KIT_PLANOS") or os.path.join(H, "trabajo", "sistema", "planos")
Z = os.environ.get("KIT_ZELLIJ") or shutil.which("zellij") or "zellij"
BASE_REG = os.environ.get("PANT_REGISTRO") or os.path.join(H, ".local", "state", "agentes-pantallas")
LOGS = os.environ.get("KIT_LOGS") or (os.path.join(H, "Library", "Logs") if sys.platform == "darwin"
                                      else os.path.join(H, ".local", "state", "agentes-logs"))
NOMBRE_OK = re.compile(r"^[A-Za-z0-9_-]{1,60}$")
USO = "uso: pant-ir.py izquierda|derecha <sesión> --pantalla <PANT>"


def log(m):
    try:
        os.makedirs(LOGS, exist_ok=True)
        with open(os.path.join(LOGS, "agentes-pantallas.log"), "a", encoding="utf-8") as f:
            f.write("%s pant-ir %s\n" % (time.strftime("%Y-%m-%d %H:%M:%S"), m))
    except OSError:
        pass


def sesiones():
    """Las sesiones vivas, o None si no se sabe. Sin «-s»: con él, zellij no escribe la marca «EXITED» de las sesiones muertas."""
    env = {k: v for k, v in os.environ.items() if not k.startswith(("ZELLIJ", "CLAUDE", "ANTHROPIC")) or k == "ZELLIJ_SOCKET_DIR"}
    try:
        r = subprocess.run([Z, "list-sessions", "-n"], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                           universal_newlines=True, env=env, timeout=10)
    except (OSError, subprocess.TimeoutExpired):
        return None
    if r.returncode != 0:
        return None
    return {l.split()[0] for l in r.stdout.splitlines() if l.split() and "EXITED" not in l}


def de_grupos_tsv():
    """Las sesiones de grupos.tsv (sin sesión: KIT_PREFIJO + clave); vacío si no se puede leer."""
    out = set()
    try:
        with open(os.path.join(PLANOS, "grupos.tsv"), encoding="utf-8") as f:
            for l in f:
                t = l.rstrip("\n").split("\t")
                if t[0].strip():
                    out.add(t[1].strip() if len(t) > 1 and t[1].strip() else PRE + t[0].strip())
    except (OSError, UnicodeDecodeError):
        pass
    return out


def orden_de(pid):
    try:
        return subprocess.run(["ps", "-ww", "-o", "command=", "-p", str(pid)], stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
                              universal_newlines=True, timeout=5).stdout.strip()
    except (OSError, subprocess.TimeoutExpired):
        return ""


def es_su_mitad(pid, mitad, pantalla):
    """¿El proceso pid es el pant-mitad.py de esa mitad y esa pantalla? (Un pid viejo puede ser ya de otro programa: SIGUSR1 lo mataría.)"""
    o = orden_de(pid).split()
    if not o or not os.path.basename(o[0]).lower().startswith("python"):
        return False                                   # argv[0], un python (con espacios en su ruta: no se despierta)
    j = next((j for j, x in enumerate(o) if x.endswith("/pant-mitad.py")), None)
    if j is None or not all(x.startswith("-") for x in o[1:j]):
        return False                                   # entre el python y el guion, solo opciones (-I)
    resto = o[j + 1:]
    return resto[:1] == [mitad] and "--pantalla" in resto and resto[resto.index("--pantalla") + 1:][:1] == [pantalla]


def main():
    a = sys.argv[1:]
    pantalla = ""
    if "--pantalla" in a:
        i = a.index("--pantalla")
        pantalla = a[i + 1] if i + 1 < len(a) else ""
        a = a[:i] + a[i + 2:]
    if len(a) != 2 or a[0] not in ("izquierda", "derecha") or not NOMBRE_OK.match(a[1]) or not NOMBRE_OK.match(pantalla):
        log("orden rara %r: no hago nada" % (sys.argv[1:],))
        print(USO, file=sys.stderr)
        return 2
    mitad, ses = a
    if not ses.startswith(PRE) or ses in (pantalla, os.environ.get("ZELLIJ_SESSION_NAME", "")) or ses not in de_grupos_tsv():
        log("%s %s → %s: no es una sesión de grupo (KIT_PREFIJO «%s» y grupos.tsv): no hago nada" % (pantalla, mitad, ses, PRE))
        print("pant-ir: %s no es una sesión de grupo (KIT_PREFIJO «%s» y grupos.tsv): no hago nada" % (ses, PRE), file=sys.stderr)
        return 1
    vivas = sesiones()
    if vivas is None or ses not in vivas:
        why = "no sé qué sesiones hay (zellij no responde)" if vivas is None else "esa sesión no está viva"
        log("%s %s → %s: %s; no hago nada" % (pantalla, mitad, ses, why))
        print("pant-ir: %s: %s; no hago nada" % (ses, why), file=sys.stderr)
        return 1
    d = os.path.join(BASE_REG, pantalla)
    os.makedirs(d, exist_ok=True)
    destinos = os.path.join(d, ".destinos")
    try:
        with open(destinos, encoding="utf-8") as f:
            lineas = f.read().split("\n")
    except FileNotFoundError:
        lineas = ["# .destinos — qué enseña cada mitad de %s (lo escribe pant-ir.py; lo lee pant-mitad.py en cada vuelta)" % pantalla,
                  "# mitad  sesión  pestaña («-»: la que toque)", ""]
    except (OSError, UnicodeDecodeError) as e:
        log("%s: no puedo leer %s (%s): no hago nada" % (pantalla, destinos, e))
        return 1
    nueva, hecho = "%s %s -" % (mitad, ses), False
    for i, l in enumerate(lineas):
        if l.split("#")[0].split()[:1] == [mitad]:
            lineas[i], hecho = nueva, True
    if not hecho:
        lineas.insert(len(lineas) - 1 if lineas and lineas[-1] == "" else len(lineas), nueva)
    tmp = "%s.tmp-%d" % (destinos, os.getpid())
    with open(tmp, "w", encoding="utf-8") as f:
        f.write("\n".join(lineas))
    os.replace(tmp, destinos)
    despiertos = []
    for n in sorted(os.listdir(d)):
        if not n.startswith(".yo-%s@" % mitad) or ".tmp" in n:
            continue
        try:
            with open(os.path.join(d, n), encoding="utf-8") as f:
                pid = int(f.read().split()[0])
        except (OSError, ValueError, IndexError, UnicodeDecodeError):
            continue
        if pid > 1 and es_su_mitad(pid, mitad, pantalla):
            try:
                os.kill(pid, signal.SIGUSR1)
                despiertos.append(str(pid))
            except OSError:
                pass
    log("%s %s → %s (despiertos: %s)" % (pantalla, mitad, ses, " ".join(despiertos) or "ninguno"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
