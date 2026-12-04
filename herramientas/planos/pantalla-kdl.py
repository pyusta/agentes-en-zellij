#!/usr/bin/env python3
"""pantalla-kdl.py <PANT1|PANT2> [--foco izquierda|derecha] [--escribir RUTA] — el plano (layout .kdl) de una sesión de pantalla con el árbol de
conversaciones en una columna.
Para qué: cada pantalla física (la grande, PANT1, y la del portátil, PANT2) tiene su propia sesión de zellij partida en dos mitades.
Cada mitad: arriba, una fila con los grupos; debajo, a la izquierda, la columna del árbol (en % de la pantalla, para poder arrastrarla con el
ratón) y, a la derecha, la conversación (pant-mitad.py <mitad> barra --pantalla <P>).
--foco: esa mitad lleva el foco. Sin --escribir, saca el plano por la salida; con --escribir, lo deja en RUTA de forma atómica.
Lo que se pasa al complemento del árbol (arbol.wasm), en el bloque de configuración de cada uno de sus paneles: mitad, pantalla, parte
(«fila» o «columna»), etiqueta (la fila), pant_ir (ruta de pant-ir.py, al que llama con «<mitad> <sesión> --pantalla <PANT>»),
pant_ancho (ruta de pant-ancho.py, al que llama con «<PANT> <mitad> <tanto por ciento>») y python (el intérprete con el que los lanza:
el mismo que corre pantalla-kdl.py, o PK_PYTHON). La conversación la lleva el panel de la derecha, con ese mismo intérprete:
«<python> -I pant-mitad.py <mitad> barra --pantalla <PANT>».
El ancho guardado: <PANT_REGISTRO>/<PANT>/ancho-<mitad> (lo escribe pant-ancho.py), redondeado y entre 3 y 45; si no hay, 9.
Variables: KIT_PLANOS (dónde están pant-mitad.py, pant-ir.py y pant-ancho.py; ~/trabajo/sistema/planos), PANT_REGISTRO
(~/.local/state/agentes-pantallas). El complemento: ~/.config/zellij/plugins/arbol.wasm (o bajo XDG_CONFIG_HOME). Para pruebas:
PK_WASM (otro complemento), PK_REAL (en vez de KIT_PLANOS) y PK_PYTHON. Lo lanza arrancar.sh solo si están todas las piezas de las pantallas.
macOS y Linux.
Códigos: 0 hecho · 2 uso.
"""
import sys
if not sys.flags.isolated:
    del sys.path[0]   # sin -I, Python buscaría módulos antes en la carpeta del script
import os, shlex

H = os.path.expanduser("~")
REAL = os.environ.get("PK_REAL") or os.environ.get("KIT_PLANOS") or H + "/trabajo/sistema/planos"
WASM = os.environ.get("PK_WASM") or os.path.join(os.environ.get("XDG_CONFIG_HOME") or os.path.join(H, ".config"), "zellij", "plugins", "arbol.wasm")
REG = os.environ.get("PANT_REGISTRO") or H + "/.local/state/agentes-pantallas"
PY = os.environ.get("PK_PYTHON") or (sys.executable if os.path.isabs(sys.executable or "") else "/usr/bin/python3")
DE_PARTIDA = 9

def ancho(pantalla, mitad):
    try:
        r = float(open(os.path.join(REG, pantalla, "ancho-" + mitad), encoding="utf-8").read().split()[0])
    except (OSError, ValueError, IndexError):
        return DE_PARTIDA
    return max(3, min(45, int(round(r))))

def kdl(s):  # texto que va entre comillas en el plano
    return s.replace("\\", "\\\\").replace('"', '\\"')

def mitad_kdl(pantalla, mitad, foco):
    p = ancho(pantalla, mitad)
    comun = 'mitad "%s"; pantalla "%s"; pant_ir "%s"; pant_ancho "%s"; python "%s";' % (
        kdl(mitad), kdl(pantalla), kdl(os.path.join(REAL, "pant-ir.py")), kdl(os.path.join(REAL, "pant-ancho.py")), kdl(PY))
    return """            pane split_direction="horizontal" {
                pane size=2 borderless=true { plugin location="file:%(w)s" { %(c)s parte "fila"; etiqueta "GRUPO"; }; };
                pane split_direction="vertical" {
                    pane size="%(p)d%%" borderless=true { plugin location="file:%(w)s" { %(c)s parte "columna"; }; };
                    pane name="%(m)s"%(f)s command="/bin/sh" { args "-c" "exec %(py)s -I %(rq)s %(m)s barra --pantalla %(pa)s"; };
                }
            }
""" % {"w": kdl(WASM), "c": comun, "p": p, "py": kdl(shlex.quote(PY)), "rq": kdl(shlex.quote(os.path.join(REAL, "pant-mitad.py"))), "m": mitad, "pa": pantalla, "f": " focus=true" if foco == mitad else ""}

def plano(pantalla, foco):
    return """// %(s)s — GENERADO por pantalla-kdl.py: no editar a mano. Sesión de PANTALLA %(pa)s: en cada mitad, la fila de grupos
// encima y el árbol en una columna a la izquierda (arbol), con el ancho guardado (en %% de la pantalla: izquierda %(i)d, derecha %(d)d).
layout {
    tab name="PANTALLA" {
        pane split_direction="vertical" {
%(izq)s%(der)s        }
    }
}
""" % {"s": "pant1.kdl" if pantalla == "PANT1" else "pant2.kdl", "pa": pantalla, "i": ancho(pantalla, "izquierda"), "d": ancho(pantalla, "derecha"),
       "izq": mitad_kdl(pantalla, "izquierda", foco), "der": mitad_kdl(pantalla, "derecha", foco)}

def main():
    a = sys.argv[1:]
    if not a or a[0] not in ("PANT1", "PANT2"):
        print(__doc__.strip().splitlines()[0], file=sys.stderr)
        return 2
    pant, a = a[0], a[1:]
    foco = ruta = None
    while a:
        if a[0] == "--foco" and len(a) > 1 and a[1] in ("izquierda", "derecha"):
            foco, a = a[1], a[2:]
        elif a[0] == "--escribir" and len(a) > 1:
            ruta, a = a[1], a[2:]
        else:
            print(__doc__.strip().splitlines()[0], file=sys.stderr)
            return 2
    txt = plano(pant, foco)
    if not ruta:
        sys.stdout.write(txt)
        return 0
    tmp = "%s.tmp-%d" % (ruta, os.getpid())
    with open(tmp, "w", encoding="utf-8") as fh:
        fh.write(txt)
    os.replace(tmp, ruta)
    return 0

if __name__ == "__main__":
    sys.exit(main())
