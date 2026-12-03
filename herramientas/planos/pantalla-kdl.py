#!/usr/bin/env python3
"""pantalla-kdl.py <PANT1|PANT2> [--foco izquierda|derecha] [--escribir RUTA] — el plano (layout .kdl) de una sesión de pantalla con el árbol de
conversaciones en una columna.
Para qué: cada pantalla física (la grande, PANT1, y la del portátil, PANT2) tiene su propia sesión de zellij partida en dos mitades.
Cada mitad: arriba, una fila con los grupos; debajo, a la izquierda, la columna del árbol (en % de la pantalla, para poder arrastrarla con el
ratón) y, a la derecha, la conversación (pant-mitad.py <mitad> barra --pantalla <P>).
--foco: esa mitad lleva el foco. Sin --escribir, saca el plano por la salida; con --escribir, lo deja en RUTA de forma atómica.
Variables: KIT_PLANOS (dónde están pant-mitad.py, pant-ir.py y pant-ancho.py). Para pruebas: PK_WASM (el complemento), PK_REAL (en vez
de KIT_PLANOS) y PANT_REGISTRO. Lo lanza arrancar.sh solo si están todas las piezas de las pantallas. macOS y Linux.
Códigos: 0 hecho · 2 uso.
"""
import sys
if not sys.flags.isolated:
    del sys.path[0]   # sin -I, Python buscaría módulos antes en la carpeta del script
import os, shlex

H = os.path.expanduser("~")
REAL = os.environ.get("PK_REAL") or os.environ.get("KIT_PLANOS") or H + "/trabajo/sistema/planos"
WASM = os.environ.get("PK_WASM", os.path.join(H, ".config", "zellij", "plugins", "arbol.wasm"))
REG = os.environ.get("PANT_REGISTRO", H + "/.local/state/agentes-pantallas")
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
    comun = 'mitad "%s"; pantalla "%s"; pant_ir "%s/pant-ir.py";' % (kdl(mitad), kdl(pantalla), kdl(REAL))
    return """            pane split_direction="horizontal" {
                pane size=2 borderless=true { plugin location="file:%(w)s" { %(c)s parte "fila"; etiqueta "GRUPO"; }; };
                pane split_direction="vertical" {
                    pane size="%(p)d%%" borderless=true { plugin location="file:%(w)s" { %(c)s parte "columna"; pant_ancho "%(r)s/pant-ancho.py"; }; };
                    pane name="%(m)s"%(f)s command="/bin/sh" { args "-c" "exec python3 -I %(rq)s %(m)s barra --pantalla %(pa)s"; };
                }
            }
""" % {"w": kdl(WASM), "c": comun, "p": p, "r": kdl(REAL), "rq": kdl(shlex.quote(os.path.join(REAL, "pant-mitad.py"))), "m": mitad, "pa": pantalla, "f": " focus=true" if foco == mitad else ""}

def plano(pantalla, foco):
    return """// %(s)s — GENERADO por pantalla-kdl.py: no editar a mano. Sesión de PANTALLA %(pa)s: en cada mitad, la fila de grupos
// encima y el árbol en una columna a la izquierda (arbol), con el ancho que dejó el Director (en %% de la pantalla: izquierda %(i)d, derecha %(d)d).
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
