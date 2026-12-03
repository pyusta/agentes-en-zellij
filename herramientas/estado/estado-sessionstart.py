#!/usr/bin/env python3
"""estado-sessionstart.py — hook SessionStart: da a cada conversación su STATE.md (la foto de hoy) al arrancar, al reanudar, con /clear
y después de compactar, sin depender de que se acuerde de leerlo (guía, capítulo 14, paso 3).
Qué hace: lee el STATE.md de la carpeta de la conversación (CLAUDE_PROJECT_DIR o, si no, el «cwd» que trae el hook) y lo devuelve como
additionalContext. Nunca escribe el STATE.md: lo escribe la propia conversación.
  · Sin STATE.md, con KIT_ESTADO=0 o con un fichero APAGADO-estado (o APAGADO) junto a este script: no hace nada.
  · Tope: KIT_ESTADO_TOPE caracteres (de serie 9000). Si el fichero pasa, va recortado y con un aviso para que se recorte. Si pasa de
    KIT_ESTADO_LINEAS líneas (de serie 60), va entero, con un aviso.
  · Falla abierto: ante cualquier error no añade nada y sale con 0 (nunca para una conversación).
Registro: agentes-estado.log en KIT_LOGS (macOS ~/Library/Logs; Linux ~/.local/state/agentes-logs): fecha, origen (startup, resume,
clear o compact), carpeta y caracteres; nunca el contenido.
Se pone en el .claude/settings.local.json de cada carpeta con estado-hook-instalar.
Uso: lo lanza Claude Code. A mano, para probar (sale el JSON que recibiría la conversación):
  echo '{"source":"startup","cwd":"/RUTA/DE/INICIO/trabajo/grupoa/area1"}' | python3 -I estado-sessionstart.py
Variables: KIT_ESTADO (0 = apagado), KIT_ESTADO_TOPE, KIT_ESTADO_LINEAS, KIT_LOGS.
Códigos: siempre 0.
"""
import sys
if not sys.flags.isolated:
    del sys.path[0]   # sin -I, Python buscaría módulos antes en la carpeta del script
import json, os, time

H = os.path.expanduser("~")
AQUI = os.path.dirname(os.path.realpath(__file__))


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
    p = os.path.join(carpeta, "STATE.md")
    if not os.path.isfile(p):
        return
    with open(p, encoding="utf-8", errors="replace") as f:
        st = f.read()
    tope, max_lineas = numero("KIT_ESTADO_TOPE", 9000), numero("KIT_ESTADO_LINEAS", 60)
    fuente = str(d.get("source") or "-")[:20]
    fecha = time.strftime("%d-%m %H:%M", time.localtime(os.path.getmtime(p)))
    avisos = []
    n_lineas = st.count("\n") + (0 if st.endswith("\n") or not st else 1)
    if n_lineas > max_lineas:
        avisos.append("[el STATE.md tiene %d líneas y el tope es %d: recórtalo]" % (n_lineas, max_lineas))
    if len(st) > tope:
        st = st[:tope]
        avisos.append("[recortado a %d caracteres: el STATE.md pasa del tope; recórtalo]" % tope)
    ctx = ("STATE.md de %s (la foto de hoy de esta conversación; modificado el %s; lo inyecta el hook al %s). "
           "Se reescribe encima y no crece; lo terminado va a JOURNAL.md o a memoria/.\n\n%s%s") % (
        corto(carpeta), fecha, fuente, st, ("\n" + "\n".join(avisos)) if avisos else "")
    try:
        lg = registros()
        os.makedirs(lg, mode=0o700, exist_ok=True)
        with open(os.path.join(lg, "agentes-estado.log"), "a", encoding="utf-8") as f:
            f.write("%s\t%s\t%s\t%d\n" % (time.strftime("%Y-%m-%d %H:%M:%S"), fuente, corto(carpeta), len(st)))
    except OSError:
        pass
    sal = json.dumps({"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": ctx}}, ensure_ascii=False)
    sys.stdout.buffer.write((sal + "\n").encode("utf-8"))


if __name__ == "__main__":
    try:
        main()
    except Exception:
        pass
    sys.exit(0)
