# 05 · Montar zellij

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

> Todo lo de este capítulo se prueba primero en una **sesión aparte** (paso 8). Nunca en las sesiones donde trabajan tus agentes.

Nombres que usan las herramientas de `herramientas/` (si los cambias, cámbialos también en ellas). La **carpeta de planos** es `~/trabajo/sistema/planos/`: es la que esperan las herramientas.

| Pieza | Nombre | Dónde |
|---|---|---|
| Sesión de un grupo | `T-<G>`: `T-GAB`, `T-SIS`, `T-EMP`, `T-PROF`, `T-PERS` | — |
| Tabla de grupos | `grupos.tsv` (grupo ⇥ sesión ⇥ rótulo) | carpeta de planos |
| Tabla de áreas | `areas.tsv` (grupo ⇥ área ⇥ rótulo) | carpeta de planos |
| Plano de un grupo | `in-<G>.kdl` | carpeta de planos |
| Generador de planos | `generar.py` (descrito; el código llegará en próximas versiones) | carpeta de planos |
| Arranque | la orden `trabajo` (en el repositorio, `planos/arrancar.sh`) | carpeta de planos |
| Sesiones de pantalla | `PANT1` (la pantalla grande) y `PANT2` (la del portátil) | planos de `pantalla-kdl.py` |
| Sesión de fuera (otro montaje posible, opcional) | `PRINCIPAL` | — |
| Registro de qué mira el Director | `~/.local/state/agentes-pantallas/` | lo lee `quien-mira` |

---

## Paso 1 · Una sesión por grupo

**Qué es y para qué**
- Cada grupo vive en su propia sesión de zellij, `T-` y el código del grupo: `T-GAB` (el Jefe de gabinete y PANEL), `T-SIS`, `T-EMP`, `T-PROF`, `T-PERS`.
- Si una sesión se cae, las demás siguen. Y cada sesión numera sus paneles por su cuenta, sin mezclarse.
- Las herramientas buscan las conversaciones en las sesiones que empiezan por `T-`.

**Cómo**
- **Toda orden de zellij lleva `--session <sesión>`.** Sin ella, zellij usa la sesión donde estás, y una orden puede caer en el grupo equivocado.

**Ejemplo**
```bash
zellij --session T-EMP action query-tab-names
```

**Cómo se comprueba**
```bash
zellij list-sessions --short | grep '^T-'     # las cinco T-*
```

---

## Paso 2 · Una pestaña por conversación

**Qué es y para qué**
- Cada pestaña lleva una sola conversación de Claude Code, con su nombre (el **rótulo**).
- El nombre de la pestaña es lo que ve el Director, con su punto de color detrás: `CONTABILIDAD 🟡`.

**Cómo**
- Rótulos cortos, en mayúsculas.
- Las subáreas llevan delante `├` o `└` para dibujar el árbol: `└ COPIAS` (dentro de SEGURIDAD).
- La primera pestaña de cada grupo es su cabeza (MAIN o JEFE) y arranca abierta. Las demás arrancan **pausadas** (`start_suspended true`): no gastan memoria hasta que alguien las despierta.
- Sin pilas de paneles: el árbol y las herramientas cuentan con una conversación por pestaña, y el arranque no arranca un plano con paneles apilados.
- El rótulo fijo de cada conversación se guarda en `~/.local/state/agentes-marcas/.nombres` (`CLAVE|Rótulo`; la clave es la carpeta bajo `~/trabajo` con `/` cambiada por `__`). Lo pone `marcas/hooks-al-dia.sh --hacer` a partir del plano (capítulo 06).

**Ejemplo**
```text
T-SIS:  MAIN · CUENTAS · EQUIPOS · COMUNICACIONES · SEGURIDAD · └ COPIAS
```

**Cómo se comprueba**
- Engánchate a la sesión (`zellij attach T-SIS`) y recorre las pestañas: cada una enseña su conversación o el aviso de «pulsa Intro para arrancar».

---

## Paso 3 · Las tablas maestras y el generador de planos

**Qué es y para qué**
- Dos tablas dicen qué hay; nadie edita los planos a mano.
  - `grupos.tsv`: una fila por grupo (grupo ⇥ sesión ⇥ rótulo). La lee el arranque.
  - `areas.tsv`: una fila por conversación (grupo ⇥ área ⇥ rótulo).
- Un generador fabrica con ellas un `in-<G>.kdl` por grupo. Añadir o quitar una conversación es cambiar una línea.

**Cómo**
- Copia `plantillas/grupos.ejemplo.tsv` y `plantillas/areas.ejemplo.tsv` a la carpeta de planos como `grupos.tsv` y `areas.tsv`, y cámbialas.
- **Sin líneas de comentario ni cabecera:** el arranque toma la primera columna de cada línea de `grupos.tsv` como un grupo.
- Lo que tiene que cumplir el plano para que lo entiendan las herramientas:
  - cada pestaña lleva el **UUID literal** de su `.session-id`: `claude --resume <uuid> <ajustes> || claude --session-id <uuid> <ajustes>`, con `<ajustes>` = `--settings <ruta>/claude.json --setting-sources project,local` (capítulo 01, paso 3). El arranque y `hooks-al-dia.sh` buscan `--resume <uuid>` en el plano;
  - `pane name="<rótulo>" cwd="<ruta absoluta>" command=…` en **una** línea y `args …` en la siguiente (así lo lee `hooks-al-dia.sh`);
  - sin pilas de paneles (el arranque lo comprueba y, si las hay, no arranca nada).
- Reglas del generador:
  - si una fila no tiene 3 columnas, un grupo de `areas.tsv` no está en `grupos.tsv` o una carpeta no tiene `.session-id`, **no escribe nada** (falla cerrado);
  - no toca lo que está abierto: un grupo coge su plano nuevo al reabrirlo;
  - solo lo edita y lo lanza el MAIN de SISTEMA, y cambiar el generador o un plano es de **nivel 3**: con el OK del Director (capítulo 03, norma 2). Las demás conversaciones se lo piden;
  - un mismo `.session-id` en dos filas abriría la misma conversación dos veces: no escribe nada.
- El generador `generar.py` está descrito; su código llegará en próximas versiones. Mientras, este boceto hace lo esencial:

```python
#!/usr/bin/env python3
"""generar.py (boceto): un in-<G>.kdl por grupo, a partir de grupos.tsv, areas.tsv y el .session-id de cada carpeta.
Uso: python3 -I generar.py <carpeta de las tablas> <carpeta de salida>"""
import os, re, sys

TABLAS, SALIDA = sys.argv[1], sys.argv[2]
BASE = os.path.expanduser("~/trabajo")
# Lo que acaba dentro del plano (y de «bash -c») se valida antes: nada de comillas, barras invertidas, «..» ni caracteres raros.
UUID = re.compile(r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")
GRUPO = re.compile(r"[A-Z]{2,6}")
AREA = re.compile(r"[a-z0-9_-]+(/[a-z0-9_-]+)*")
ROTULO = re.compile(r"[├└ ]?[A-ZÁÉÍÓÚÑ0-9 _-]{1,30}")
# ajustes solo de los agentes, aislados de tu ~/.claude/settings.json (capítulo 01, paso 3): las dos opciones, en las dos órdenes
AJUSTES = f"--settings {BASE}/sistema/config/claude.json --setting-sources project,local"

def falla(texto):
    sys.exit(texto + "; no escribo nada")

def filas(nombre):
    with open(os.path.join(TABLAS, nombre), encoding="utf-8") as f:
        for n, linea in enumerate(f, 1):
            if not linea.strip():
                continue
            partes = linea.rstrip("\n").split("\t")
            if len(partes) != 3:
                falla(f"{nombre}, línea {n}: hacen falta 3 columnas separadas por tabulador")
            yield n, partes

if not re.fullmatch(r"/[A-Za-z0-9/._-]+", BASE):
    falla("la carpeta de inicio tiene caracteres que el plano no admite")
grupos = []
for n, (g, _sesion, _rotulo) in filas("grupos.tsv"):
    if not GRUPO.fullmatch(g):
        falla(f"grupos.tsv, línea {n}: código de grupo no válido")
    grupos.append(g)
areas = {g: [] for g in grupos}
vistos = {}                                                # .session-id → carpeta: ninguno dos veces
for n, (g, area, rotulo) in filas("areas.tsv"):
    if g not in areas:
        falla(f"areas.tsv, línea {n}: el grupo {g} no está en grupos.tsv")
    if not AREA.fullmatch(area):
        falla(f"areas.tsv, línea {n}: carpeta no válida (solo minúsculas, cifras, _ - y /)")
    if not ROTULO.fullmatch(rotulo):
        falla(f"areas.tsv, línea {n}: rótulo no válido (mayúsculas, cifras y espacios; ├ o └ delante)")
    sid = os.path.join(BASE, area, ".session-id")
    if not os.path.isfile(sid):
        falla(f"{area} no tiene .session-id")
    uuid = open(sid, encoding="utf-8").read().strip()
    if not UUID.fullmatch(uuid):
        falla(f"{area}/.session-id no es un UUID en minúsculas")
    if uuid in vistos:
        falla(f"{area}: su .session-id ya lo usa {vistos[uuid]} (saldría una conversación doble)")
    vistos[uuid] = area
    areas[g].append((area, rotulo, uuid))

PANEL = ['    tab name="PANEL" {',                      # no es una conversación; el programa, descrito en el capítulo 07
         f'        pane name="PANEL" cwd="{BASE}/gabinete" command="bash" {{',
         '            args "-c" "while :; do ~/trabajo/sistema/herramientas/panel; sleep 2; done"',
         '        }', '    }']
planos = {}
for g in grupos:
    pestanas = []
    for i, (area, rotulo, uuid) in enumerate(areas[g]):
        p = [f'    tab name="{rotulo}"{" focus=true" if i == 0 else ""} {{',
             f'        pane name="{rotulo}" cwd="{BASE}/{area}" command="bash" {{',
             f'            args "-c" "claude --resume {uuid} {AJUSTES} || claude --session-id {uuid} {AJUSTES}"']
        if i > 0:
            p.append('            start_suspended true')    # las áreas, pausadas; la cabeza, abierta
        pestanas.append(p + ['        }', '    }'])
    if g == "GAB":
        pestanas.insert(1, PANEL)                          # justo detrás del JEFE
    cabecera = ['layout {', '    default_tab_template {',
                '        pane size=1 borderless=true { plugin location="zellij:compact-bar"; }',
                '        children', '    }']
    planos[g] = "\n".join(cabecera + sum(pestanas, []) + ['}']) + "\n"

os.makedirs(SALIDA, exist_ok=True)
for g, texto in planos.items():                            # solo se escribe si TODO ha cuadrado
    with open(os.path.join(SALIDA, f"in-{g}.kdl"), "w", encoding="utf-8") as f:
        f.write(texto)
    print(f"in-{g}.kdl: {texto.count('tab name=')} pestañas")
```

**Ejemplo**
- Resultado para EMPRESA (con tres de sus pestañas): `plantillas/plano-grupo.ejemplo.kdl`.

**Cómo se comprueba**
```bash
S=$(mktemp -d)                                         # carpeta de salida de prueba, nueva y solo tuya
python3 -I generar.py ~/trabajo/sistema/planos "$S"     # tablas de la carpeta de planos
grep -c 'tab name=' "$S"/in-EMP.kdl      # tantas como filas de EMP en areas.tsv
grep -c 'stacked' "$S"/in-EMP.kdl        # 0
```

---

## Paso 4 · El arranque

**Qué es y para qué**
- Una orden que crea en segundo plano las sesiones que falten, cada una con su plano, y no toca las que ya existen.

**Cómo**
- En el repositorio: `planos/arrancar.sh`, que se instala como la orden `trabajo` (por ejemplo, `ln -s ~/trabajo/sistema/planos/arrancar.sh ~/.local/bin/trabajo`). Lo que hace:
  - crea cada `T-<G>` de `grupos.tsv` que no exista, con su `in-<G>.kdl`;
  - no arranca nada si algún plano tiene paneles apilados;
  - no crea una `T-<G>` si sigue viva alguna conversación de su plano (saldría doble);
  - crea las sesiones de pantalla `PANT2` y `PANT1` (paso 6) y engancha la terminal a `PANT2`. Con `--fondo`, solo crea.
- Al arranque le hacen falta piezas que la v0.1 aún no trae: `config-interior.kdl`, `config-pant1.kdl`, `pant1.kdl`, `pant2.kdl`, `pant-mitad.py`, `pant-ir.py`, `pant-ancho.py` y el complemento `~/.config/zellij/plugins/arbol.wasm`. Están descritas en el paso 6; su código llegará en próximas versiones. Si falta alguna, no arranca nada.
- Mientras, este arranque mínimo crea solo las sesiones de grupo, de la misma forma que el del repositorio:

```bash
#!/usr/bin/env bash
# arranque mínimo (boceto): crea en segundo plano las T-<G> que falten. Se lanza FUERA de zellij.
set -u
[ -z "${ZELLIJ:-}" ] || { echo "Estás dentro de zellij: sal sin cerrar nada y lánzalo desde una terminal normal."; exit 1; }
for v in $(env | grep -oE '^(CLAUDE|ANTHROPIC|ZELLIJ)[A-Z_]*' | grep -vx ZELLIJ_SOCKET_DIR); do unset "$v"; done
R=~/trabajo/sistema/planos
# un mismo UUID en dos pestañas abriría la misma conversación dos veces: no se arranca nada
dobles=$(grep -ho -- "--resume [0-9a-f-]\{36\}" "$R"/in-*.kdl | sort | uniq -d)
[ -z "$dobles" ] || { echo "UUID repetidos en los planos: $dobles. No arranco nada."; exit 1; }
for g in $(cut -f1 "$R/grupos.tsv"); do
  s="T-$g"
  if zellij list-sessions --short 2>/dev/null | grep -qx "$s"; then echo "$s: ya está"; continue; fi
  vivas=""                       # conversaciones de su plano que siguen vivas: saldrían dobles
  for id in $(grep -o -- "--resume [0-9a-f-]\{36\}" "$R/in-$g.kdl" | awk '{print $2}'); do
    pgrep -f -- "$id" >/dev/null && vivas="$vivas ${id:0:8}"
  done
  [ -z "$vivas" ] || { echo "$s: NO la creo: siguen vivas$vivas"; continue; }
  zellij attach --create-background "$s" options --default-layout "$R/in-$g.kdl" && echo "$s: creada"
  sleep 5      # escalonado: que no arranquen todas a la vez
done
zellij list-sessions --short
```

- **Se lanza siempre desde una terminal fuera de zellij.** Lanzar zellij con un plano desde dentro de una sesión **añade las pestañas a esa sesión**.
- El complemento del árbol necesita permisos de zellij (leer y cambiar el estado, lanzar órdenes, leer tuberías y escribir en paneles). No se dan solos: la primera vez que se carga, zellij los pide en su propio panel; léelos y acéptalos a mano. El arranque avisa si aún no los tiene.
- Quita las variables `CLAUDE*`, `ANTHROPIC*` y `ZELLIJ*` heredadas antes de lanzar zellij o claude desde un script. Si no, las conversaciones nuevas pueden creerse hijas de otra y no guardar bien su historial.

**Ejemplo**
```text
$ trabajo --fondo
T-GAB: creada
T-SIS: creada
T-EMP: ya está
...
```

**Cómo se comprueba**
- `zellij list-sessions --short` lista todas.
- En cada sesión, la primera pestaña tiene su conversación viva: `pgrep -af "claude --resume"` da un proceso por cabeza.

---

## Paso 5 · Reanudar con `--resume`

**Qué es y para qué**
- Si se reinicia el equipo o se reabre un grupo, cada conversación vuelve con su historial.

**Cómo**
- Cada pestaña arranca con `claude --resume <uuid> || claude --session-id <uuid>` (capítulo 02). La primera vez, `--resume` falla y `--session-id` la crea.
- Las dos órdenes llevan los ajustes solo de los agentes: `--settings ~/trabajo/sistema/config/claude.json --setting-sources project,local` (capítulo 01, paso 3); el boceto del generador ya los pone. Con `--settings` solo, se sumarían a tu `~/.claude/settings.json`. Los hooks de los puntos van en el `.claude/settings.local.json` de cada carpeta (capítulo 06): por eso `--setting-sources` lleva `local` (y `project`); no los quites.
- Para reabrir un grupo con su plano nuevo:
  1. comprueba que ninguna de sus conversaciones está a mitad de un turno y que todas tienen la caja de escribir vacía (`caja-vacia`, capítulo 06);
  2. pregunta antes a las que tengan una tarea abierta (`tarea-abierta estado`);
  3. cierra la sesión (`zellij kill-session T-EMP`) y comprueba que no queda ningún `claude --resume` de su plano;
  4. vuelve a crearla con el arranque y despierta las que estaban vivas (`despertar`).

**Ejemplo**
- Se añade VENTAS a EMPRESA: una línea en `areas.tsv`, generador con el OK del Director (nivel 3), y a la hora acordada, reabrir `T-EMP`. CONTABILIDAD y LEGAL vuelven con su historial.

**Cómo se comprueba**
- Tras reabrir, pregunta a cada conversación por su último encargo. Debe recordarlo (o ir a leerlo a su bandeja).

---

## Paso 6 · Pantallas: PANT1, PANT2 y el árbol (opcional)

**Qué es y para qué**
- El Director no quiere saltar entre cinco sesiones. Cada pantalla física tiene su propia sesión, partida en dos mitades, y cada mitad enseña un grupo con el árbol de todo el sistema y sus puntos.

**Cómo**
- `PANT1` (la pantalla grande) y `PANT2` (la del portátil). Su plano lo hace `planos/pantalla-kdl.py`:

```bash
python3 -I ~/trabajo/sistema/planos/pantalla-kdl.py PANT2 --foco izquierda            # lo saca por pantalla
python3 -I ~/trabajo/sistema/planos/pantalla-kdl.py PANT2 --escribir "$(mktemp -d)/pant2.kdl"   # lo deja en un fichero
```

- Cada mitad lleva:
  - arriba, una fila con los grupos;
  - a la izquierda, la columna del árbol, en tanto por ciento de la pantalla para poder arrastrarla con el ratón (el ancho se guarda en `~/.local/state/agentes-pantallas/<PANT>/ancho-<mitad>`, entre 3 y 45; si no hay, 9);
  - a la derecha, la conversación: `pant-mitad.py <mitad> barra --pantalla <PANT>`, que **solo se engancha** como cliente a una `T-<G>` (nunca crea sesiones ni arranca conversaciones) y apunta en el registro qué mitad mira qué.
- Piezas descritas que la v0.1 aún no trae (el código llegará en próximas versiones):
  - `pant-mitad.py`: engancha cada mitad a su `T-<G>` y escribe el registro para `quien-mira`;
  - `pant-ir.py`: mueve una mitad a otro grupo o pestaña cuando se pulsa en la fila o en el árbol;
  - `pant-ancho.py`: guarda el ancho de la columna;
  - `arbol.wasm`: el complemento de zellij que dibuja la fila de grupos y el árbol;
  - `config-pant1.kdl`, `pant1.kdl` y `pant2.kdl`: configuración y planos de partida de las pantallas.
- `quien-mira` necesita saber cómo es tu montaje:
  - sin sesión de fuera, la marca `~/.local/state/agentes-pantallas/.sin-fuera` (la crea el arranque);
  - `QM_PANTALLAS` (por defecto `PANT1 PANT2`);
  - `QM_CANARIO`: una `T-<G>` que exista siempre (por defecto, `T-SIS`; si tu SISTEMA se llama de otra forma, cámbialo);
  - una pantalla cuenta como «leído» (🔵) solo si existe `~/.local/state/agentes-pantallas/<PANT>/.cuenta-leido`.
- **Otro montaje posible, con sesión de fuera:** una sesión `PRINCIPAL` (y `PRINCIPAL-2` para la otra mitad) con una pestaña por grupo, y dentro de cada pestaña un zellij enganchado a su `T-<G>`. Funciona, pero gasta más y complica saber qué se ve. `quien-mira` y `marcas/marcas.conf` (`SESION=PRINCIPAL`) lo siguen entendiendo; sin la marca `.sin-fuera`, `quien-mira` da por hecho este montaje.
- **Visor mínimo, mientras llegan las piezas:** una sesión `PANT2` con dos paneles que se enganchan cada uno a un grupo. Sin `pant-mitad.py` no hay registro de qué mitad mira qué, así que `quien-mira` no puede saber qué ve el Director y no habrá 🔵 (sin comprobar en detalle):

```kdl
// plano de un visor mínimo para PANT2 (ejemplo)
layout {
    pane split_direction="vertical" {
        pane name="izquierda" command="bash" {
            args "-c" "env -u ZELLIJ -u ZELLIJ_SESSION_NAME -u ZELLIJ_PANE_ID zellij attach T-GAB"
        }
        pane name="derecha" command="bash" {
            args "-c" "env -u ZELLIJ -u ZELLIJ_SESSION_NAME -u ZELLIJ_PANE_ID zellij attach T-EMP"
        }
    }
}
```

- En la configuración del visor, pon `default_mode "locked"`: así las teclas pasan a la sesión de dentro.

**Ejemplo**
- PANT2 (portátil): a la izquierda `T-GAB` (JEFE y PANEL), a la derecha el grupo con más movimiento. PANT1: los otros grupos.

**Cómo se comprueba**
- Escribe algo en una conversación desde una mitad: le llega a esa conversación.
- `quien-mira; echo $?` da `0` y la línea `T-<G>:terminal_N` del panel que miras (con el montaje completo). Con `3`, no se sabe: nada teclea ni marca.

---

## Paso 7 · Reglas de zellij en vivo

**Qué es y para qué**
- zellij es estable si no se le piden cirugías en caliente. Mover paneles o pestañas en una sesión viva puede dejarla rota.

**Cómo**
- **Nunca mover paneles ni pestañas en vivo** (`move-pane`, `stack-panes` ni complementos que reordenen). En una sesión viva solo se **crea** (`new-tab --no-focus`, `new-pane --no-focus`) y se **renombra por id**.
- El orden se cambia en `areas.tsv`, se regenera y se aplica reabriendo el grupo en un momento acordado.
- **Nunca cambiar el foco del Director.** Todo por id: escribir en un panel concreto, leer su pantalla (`dump-screen`), renombrar su pestaña.
- Crear algo en la pestaña que el Director está mirando puede moverle el foco aunque pidas `--no-focus`: créalo cuando mire otra cosa y comprueba después con `quien-mira` que su foco sigue donde estaba.
- Opcional: un envoltorio de `zellij` en tu `PATH` (`~/.local/bin/zellij`) que bloquee las órdenes peligrosas (mover, `new-tab` sin `--no-focus`, órdenes sin `--session`). Las herramientas llaman al binario real por su ruta (capítulo 01, paso 2), así que el envoltorio no les estorba.

**Ejemplo**
- Se pide «pon LEGAL antes que CONTABILIDAD». No se mueve la pestaña: se cambia el orden en `areas.tsv` y se reabre `T-EMP` esa noche.

**Cómo se comprueba**
```bash
grep -rnE 'move-pane|stack-panes|move-tab' ~/trabajo/sistema/herramientas ~/trabajo/sistema/marcas ~/trabajo/sistema/planos   # nada
```

---

## Paso 8 · Pruebas en una sesión aparte

**Qué es y para qué**
- Probar un plano, un generador o una versión de zellij sin tocar las sesiones de verdad.

**Cómo**
- Sesiones de prueba con el prefijo `PRUEBA-` (las herramientas lo reconocen; por ejemplo, `tarea-abierta` acepta una sesión `PRUEBA-*` con `TAREA_AVISO`).
- En los planos de prueba, cambia `claude …` por un marcador (`echo listo; sleep 600`): así no se abren conversaciones de verdad.
- El arranque del repositorio acepta `ARRANQUE_PLANOS` (otra carpeta de planos) y `ARRANQUE_PREFIJO` (`PRUEBA-` en vez de `T-`), pero también crea `PANT1` y `PANT2` si no existen: para probar un plano suelto, mejor a mano.
- Lanza desde fuera de zellij y sin heredar variables:

```bash
env -u ZELLIJ -u ZELLIJ_SESSION_NAME -u ZELLIJ_PANE_ID \
  zellij attach --create-background PRUEBA-EMP options --default-layout "$S"/in-EMP.kdl      # $S: la carpeta de prueba del paso 3
zellij --session PRUEBA-EMP action query-tab-names
zellij delete-session --force PRUEBA-EMP
zellij list-sessions --short | grep -c '^PRUEBA-'      # al final debe dar 0
```

**Ejemplo**
- Antes de añadir 3 áreas a SISTEMA, el MAIN de SISTEMA genera los planos en una carpeta nueva (`mktemp -d`), arranca `in-SIS.kdl` como `PRUEBA-SIS`, comprueba las 9 pestañas y la borra.

**Cómo se comprueba**
- Ninguna sesión `PRUEBA-*` queda viva al terminar.
