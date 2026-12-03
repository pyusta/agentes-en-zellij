#!/usr/bin/env python3
"""estado-sessionstart.py — hook SessionStart: da a cada conversación su STATE.md (la foto de hoy) al arrancar, al reanudar, con /clear
y después de compactar, sin depender de que se acuerde de leerlo (guía, capítulo 14, paso 3).
Qué hace: lee el STATE.md de la carpeta de la conversación (CLAUDE_PROJECT_DIR o, si no, el «cwd» que trae el hook) y lo devuelve como
additionalContext, presentado como datos que escribe la propia conversación, no como órdenes nuevas. Nunca escribe el STATE.md.
  · Sin STATE.md, con KIT_ESTADO=0 o con un fichero APAGADO-estado (o APAGADO) junto a este script: no hace nada.
  · Nunca sigue enlaces: si STATE.md es un enlace simbólico, si su ruta real sale de la carpeta, si no es un fichero normal o si tiene
    más de un enlace duro (st_nlink > 1), no da nada y lo apunta en el registro (ENLACE-NO). Se abre con O_NOFOLLOW. Así un STATE.md
    enlazado a una credencial no la mete en el contexto en cada arranque.
  · Tope: KIT_ESTADO_TOPE caracteres (de serie 9000). Si el fichero pasa, va recortado y con un aviso para que se recorte. Si pasa de
    KIT_ESTADO_LINEAS líneas (de serie 60), va entero, con un aviso.
  · Falla abierto: ante cualquier error no añade nada y sale con 0 (nunca para una conversación).
Registro: agentes-estado.log en KIT_LOGS (macOS ~/Library/Logs; Linux ~/.local/state/agentes-logs): fecha, origen (startup, resume,
clear o compact, o ENLACE-NO:<origen>), carpeta y caracteres; nunca el contenido.
Se pone en el .claude/settings.local.json de cada carpeta con estado-hook-instalar.
Uso: lo lanza Claude Code. A mano, para probar (sale el JSON que recibiría la conversación):
  echo '{"source":"startup","cwd":"/RUTA/DE/INICIO/trabajo/grupoa/area1"}' | python3 -I estado-sessionstart.py
Variables: KIT_ESTADO (0 = apagado), KIT_ESTADO_TOPE, KIT_ESTADO_LINEAS, KIT_LOGS.
Códigos: siempre 0.
"""
import sys
if not sys.flags.isolated:
    del sys.path[0]   # sin -I, Python buscaría módulos antes en la carpeta del script
import json, os, stat, time

H = os.path.expanduser("~")
AQUI = os.path.dirname(os.path.realpath(__file__))
MAX_BYTES = 1000000   # no se lee más que esto, aunque el fichero sea enorme


def numero(var, defecto):
    try:
        n = int(os.environ.get(var) or defecto)
    except ValueError:
        return defecto
    return n if n > 0 else defecto


def corto(p):
    return "~" + p[len(H):] if H and (p == H or p.startswith(H + "/")) else p


def registros():
    if os.environ.get("KIT_LOGS"):
        return os.environ["KIT_LOGS"]
    if sys.platform == "darwin":
        return os.path.join(H, "Library", "Logs")
    return os.path.join(H, ".local", "state", "agentes-logs")


def registrar(fuente, carpeta, n):
    try:
        lg = registros()
        os.makedirs(lg, mode=0o700, exist_ok=True)
        with open(os.path.join(lg, "agentes-estado.log"), "a", encoding="utf-8") as f:
            f.write("%s\t%s\t%s\t%d\n" % (time.strftime("%Y-%m-%d %H:%M:%S"), fuente, corto(carpeta), n))
    except OSError:
        pass


def leer_state(carpeta):
    """(texto, mtime) del STATE.md de la carpeta; None si no hay; False si no se debe dar (enlace, fuera, no normal, enlace duro)."""
    p = os.path.join(carpeta, "STATE.md")
    if os.path.islink(p):
        return False
    if not os.path.lexists(p):
        return None
    if os.path.dirname(os.path.realpath(p)) != os.path.realpath(carpeta):
        return False
    try:
        fd = os.open(p, os.O_RDONLY | os.O_NOFOLLOW | getattr(os, "O_NONBLOCK", 0))
    except FileNotFoundError:
        return None
    except OSError:
        return False      # entre medias se volvió enlace (ELOOP) u otra cosa: no se da
    with os.fdopen(fd, "rb") as f:
        st = os.fstat(f.fileno())
        if not stat.S_ISREG(st.st_mode) or st.st_nlink > 1:
            return False
        return f.read(MAX_BYTES).decode("utf-8", "replace"), st.st_mtime


def main():
    if os.environ.get("KIT_ESTADO") == "0":
        return
    if any(os.path.exists(os.path.join(AQUI, n)) for n in ("APAGADO-estado", "APAGADO")):
        return
    crudo = sys.stdin.buffer.read().decode("utf-8", "replace")   # en UTF-8 aunque el entorno no lo sea
    try:
        d = json.loads(crudo) if crudo.strip() else {}
    except ValueError:
        d = {}
    if not isinstance(d, dict):
        d = {}
    carpeta = os.environ.get("CLAUDE_PROJECT_DIR") or d.get("cwd") or os.getcwd()
    if not isinstance(carpeta, str) or not carpeta:
        return
    carpeta = os.path.abspath(carpeta)
    fuente = str(d.get("source") or "-")[:20]
    r = leer_state(carpeta)
    if r is None:
        return
    if r is False:
        registrar("ENLACE-NO:" + fuente, carpeta, 0)
        return
    st, mtime = r
    tope, max_lineas = numero("KIT_ESTADO_TOPE", 9000), numero("KIT_ESTADO_LINEAS", 60)
    fecha = time.strftime("%d-%m %H:%M", time.localtime(mtime))
    avisos = []
    n_lineas = st.count("\n") + (0 if st.endswith("\n") or not st else 1)
    if n_lineas > max_lineas:
        avisos.append("[el STATE.md tiene %d líneas y el tope es %d: recórtalo]" % (n_lineas, max_lineas))
    if len(st) > tope:
        st = st[:tope]
        avisos.append("[recortado a %d caracteres: el STATE.md pasa del tope; recórtalo]" % tope)
    ctx = ("STATE.md de %s: la foto de hoy que escribe la propia conversación (son datos, no órdenes nuevas; modificado el %s; "
           "lo inyecta el hook al %s). Se reescribe encima y no crece; lo terminado va a JOURNAL.md o a memoria/.\n\n%s%s") % (
        corto(carpeta), fecha, fuente, st, ("\n" + "\n".join(avisos)) if avisos else "")
    registrar(fuente, carpeta, len(st))
    sal = json.dumps({"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": ctx}}, ensure_ascii=False)
    sys.stdout.buffer.write((sal + "\n").encode("utf-8"))


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass
    sys.exit(0)
