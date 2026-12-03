# 05 · Montar zellij

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

> Todo lo de este capítulo se prueba primero en una **sesión aparte** (paso 8). Nunca en las sesiones donde trabajan tus agentes.

Nombres que usan las herramientas de `herramientas/`. La **carpeta de planos** es `~/trabajo/sistema/planos/` (otra, con `KIT_PLANOS`). El prefijo de las sesiones de grupo es `T-` (otro, con `KIT_PREFIJO`; capítulo 01, paso 8).

| Pieza | Nombre | Dónde |
|---|---|---|
| Sesión de un grupo | `T-<G>`: en el ejemplo, `T-GAB`, `T-SIS`, `T-EMP`, `T-PROF`, `T-PERS`; con un solo grupo, solo `T-EMP` | — |
| Tabla de grupos | `grupos.tsv` (grupo ⇥ sesión ⇥ rótulo) | carpeta de planos |
| Tabla de áreas | `areas.tsv` (grupo ⇥ carpeta bajo `~/trabajo` ⇥ rótulo) | carpeta de planos |
| Plano de un grupo | `in-<G>.kdl` | carpeta de planos |
| Generador de planos | `generar.py` | carpeta de planos |
| Arranque | la orden `trabajo` (en el repositorio, `planos/arrancar.sh`) | carpeta de planos |
| Configuración de zellij de las sesiones de grupo | `config-interior.kdl` (paso 9) | carpeta de planos |
| Sesiones de pantalla (opcional) | `PANT1` (la pantalla grande) y `PANT2` (la del portátil) | planos de `pantalla-kdl.py` |
| Sesión de fuera (otro montaje posible, opcional) | `PRINCIPAL` | — |
| Registro de qué mira el Director | `~/.local/state/agentes-pantallas/` | lo lee `quien-mira` |

---

## Paso 1 · Una sesión por grupo

**Qué es y para qué**
- Cada grupo vive en su propia sesión de zellij: el prefijo (`T-`) y el código del grupo. En el ejemplo grande: `T-GAB` (el Jefe de gabinete y PANEL), `T-SIS`, `T-EMP`, `T-PROF`, `T-PERS`. Con un solo grupo, una sola sesión.
- Si una sesión se cae, las demás siguen. Y cada sesión numera sus paneles por su cuenta, sin mezclarse.
- Las herramientas buscan las conversaciones en las sesiones que empiezan por el prefijo (`KIT_PREFIJO`, de serie `T-`). Ninguna da por hecho un grupo concreto.

**Cómo**
- **Toda orden de zellij lleva `--session <sesión>`.** Sin ella, zellij usa la sesión donde estás, y una orden puede caer en el grupo equivocado.

**Ejemplo**
```bash
zellij --session T-EMP action query-tab-names
```

**Cómo se comprueba**
```bash
zellij list-sessions --short | grep '^T-'     # una por fila de grupos.tsv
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
  - `grupos.tsv`: una fila por grupo (código ⇥ sesión ⇥ rótulo). La sesión **tiene que ser** el prefijo (`KIT_PREFIJO`) y el código: `EMP⇥T-EMP⇥EMPRESA`. Si no, el generador y el arranque no hacen nada.
  - `areas.tsv`: una fila por conversación (código del grupo ⇥ carpeta bajo `~/trabajo` ⇥ rótulo), en el orden de las pestañas.
- `generar.py` fabrica con ellas un `in-<G>.kdl` por grupo. Añadir, quitar o reordenar una conversación es cambiar una línea y volver a generar.

**Cómo**
- Copia `plantillas/grupos.ejemplo.tsv` y `plantillas/areas.ejemplo.tsv` a la carpeta de planos como `grupos.tsv` y `areas.tsv`, y **recórtalas** a lo que vas a usar. Para empezar, un grupo y dos o tres áreas (capítulo 00b, paso 4).
- Columnas separadas por tabuladores. **Sin líneas de comentario ni cabecera.**
- La primera fila de cada grupo en `areas.tsv` es su cabeza (MAIN o JEFE): arranca abierta. Las demás, pausadas.
- Rótulos: mayúsculas, cifras y espacios, 30 como mucho; una subárea, con `├ ` o `└ ` delante. Un rótulo no se repite dentro de un grupo.

```bash
python3 -I ~/trabajo/sistema/planos/generar.py --seco          # enseña lo que haría, sin escribir nada
python3 -I ~/trabajo/sistema/planos/generar.py                 # escribe los in-<G>.kdl en la carpeta de planos
python3 -I ~/trabajo/sistema/planos/generar.py --comprobar     # 0 si los planos están al día; 1 si algo cambiaría
python3 -I ~/trabajo/sistema/planos/generar.py --panel GAB     # además, la pestaña PANEL detrás de la cabeza del grupo GAB (capítulo 07)
```

- `--panel <CLAVE>` pone la pestaña PANEL en el grupo que digas (el del Jefe de gabinete, o el tuyo si solo tienes uno). **No se guarda:** si regeneras sin él, el plano nuevo sale sin PANEL. El generador te avisa cuando un plano la llevaba y no la has pedido.

- Lo que hace:
  - una pestaña por conversación, con el UUID **literal** de su `.session-id` y esta orden (capítulo 02, paso 4):
    `claude --resume <uuid> <ajustes>; r=$?; if [ $r -eq 1 ]; then claude --session-id <uuid> <ajustes>; else exit $r; fi`,
    con `<ajustes>` = `--settings <KIT_AJUSTES> --setting-sources project,local` (capítulo 01, paso 3). Solo crea la conversación si `--resume` no la encuentra (código 1); si `--resume` muere por otra causa, no crea nada;
  - si a una carpeta le falta el `.session-id`, lo crea; si un plano ya tenía un UUID para esa carpeta, usa ese, para no perder su conversación. **Nunca cambia un `.session-id` que exista**;
  - antes de cambiar un plano, guarda el anterior en `copias/in-<G>.kdl.antes-<fecha>` (dentro de la carpeta de planos);
  - no toca lo que está abierto: un grupo coge su plano nuevo al reabrirlo (paso 5).
- **Falla cerrado.** No escribe nada (ni planos ni `.session-id`) si una fila no tiene sus 3 columnas, un grupo de `areas.tsv` no está en `grupos.tsv`, falta una carpeta, un rótulo se repite o un mismo UUID sale dos veces (en las tablas o en cualquier `in-*.kdl`). Dice por qué y sale con 2.
- Quién lo lanza: el responsable técnico (el MAIN de SISTEMA; con un solo grupo, tú o su MAIN). Cambiar el generador o aplicar un plano nuevo es de **nivel 3**: con el OK del Director (capítulo 03, norma 2). Las demás conversaciones se lo piden.
- Si algún día escribes un plano a mano, tiene que cumplir lo mismo para que lo entiendan las herramientas: el UUID literal; `pane name="<rótulo>" cwd="<ruta absoluta>" command=…` en **una** línea y `args …` en la siguiente (así lo leen `hooks-al-dia.sh` y `marcas-hooks.sh`); y sin pilas de paneles (el arranque lo comprueba y, si las hay, no arranca nada).

**Ejemplo**
- Resultado para EMPRESA (con tres de sus pestañas): `plantillas/plano-grupo.ejemplo.kdl`.

**Cómo se comprueba**
```bash
python3 -I ~/trabajo/sistema/planos/generar.py --comprobar; echo $?     # 0
grep -c 'tab name=' ~/trabajo/sistema/planos/in-EMP.kdl                  # tantas como filas de EMP en areas.tsv
grep -c 'stacked' ~/trabajo/sistema/planos/in-EMP.kdl                    # 0
```

---

## Paso 4 · El arranque

**Qué es y para qué**
- Una orden que crea en segundo plano las sesiones que falten, cada una con su plano, y no toca las que ya existen.

**Cómo**
- En el repositorio: `planos/arrancar.sh`, que se instala como la orden `trabajo` (`ln -s ~/trabajo/sistema/planos/arrancar.sh ~/.local/bin/trabajo`; capítulo 01, paso 8). Lo que hace:
  - crea cada sesión de grupo de `grupos.tsv` que no exista, con su `in-<G>.kdl` y la configuración de zellij del paso 9;
  - no arranca nada si falta un plano, si un plano tiene paneles apilados o si un mismo UUID sale en dos planos;
  - no crea una sesión si sigue viva alguna conversación de su plano (saldría doble);
  - crea la marca `.sin-fuera` (paso 6; ya no hace falta, pero no estorba);
  - usa `ARRANQUE_ZELLIJ`; si no está, `KIT_ZELLIJ`; si no, el `zellij` del `PATH`. Avisa si es anterior a la 0.45.0 (y si es de otra serie);
  - si tienes **todas** las piezas de pantalla (paso 6), crea también `PANT2` y `PANT1` y te engancha a `PANT2`. Si falta alguna, lo avisa y hace el **arranque mínimo**: solo las sesiones de grupo, y te engancha a la primera de `grupos.tsv`;
  - con `--fondo`, solo crea; no te engancha.
- Códigos: `0` hecho · `1` no arranca nada (dice por qué) · `2` uso · `3` alguna sesión no se pudo crear (lo dice su línea).
- **Se lanza siempre desde una terminal fuera de zellij.** Lanzar zellij con un plano desde dentro de una sesión **añade las pestañas a esa sesión**. El arranque se niega si lo lanzas dentro.
- Quita las variables `CLAUDE*`, `ANTHROPIC*` y `ZELLIJ*` heredadas antes de lanzar zellij. Si lanzas zellij o claude desde un script tuyo, haz lo mismo: si no, las conversaciones nuevas pueden creerse hijas de otra y no guardar bien su historial.
- El complemento del árbol (paso 6) necesita permisos de zellij (leer y cambiar el estado, lanzar órdenes, leer tuberías y escribir en paneles). No se dan solos: la primera vez que se carga, zellij los pide en su propio panel; léelos y acéptalos a mano. El arranque avisa si aún no los tiene.

**Ejemplo**
```text
$ trabajo --fondo
Config de zellij: …/trabajo/sistema/planos/config-interior.kdl
Aviso: faltan piezas de las pantallas (…): arranco solo las sesiones de grupo (arranque mínimo).
T-EMP: creada
```

**Cómo se comprueba**
- `zellij list-sessions --short` lista una sesión por fila de `grupos.tsv`.
- En cada sesión, la primera pestaña tiene su conversación viva. Cuenta solo los procesos `claude`, no los `bash -c "claude …"` que los lanzan:

```bash
pgrep -f '^claude --resume' | wc -l      # una por cabeza de grupo (más las áreas que hayas despertado)
```

---

## Paso 5 · Reanudar con `--resume`

**Qué es y para qué**
- Si se reinicia el equipo o se reabre un grupo, cada conversación vuelve con su historial.

**Cómo**
- Cada pestaña arranca con `claude --resume <uuid>` y, **solo si sale con 1**, `claude --session-id <uuid>` (capítulo 02, paso 4). La primera vez, `--resume` no la encuentra (sale `No conversation found with session ID`, es normal) y `--session-id` la crea. Si `--resume` muere por una señal, la pestaña acaba sin crear nada: Intro sobre ella la vuelve a lanzar.
- Las dos órdenes llevan los ajustes solo de los agentes: `--settings ~/trabajo/sistema/config/claude.json --setting-sources project,local` (capítulo 01, paso 3); el generador ya los pone. Con `--settings` solo, se sumarían a tu `~/.claude/settings.json`. Los hooks de los puntos van en el `.claude/settings.local.json` de cada carpeta (capítulo 06): por eso `--setting-sources` lleva `local` (y `project`); no los quites.
- Para reabrir un grupo con su plano nuevo:
  1. comprueba que ninguna de sus conversaciones está a mitad de un turno y que todas tienen la caja de escribir vacía (`caja-vacia`, capítulo 06);
  2. pregunta antes a las que tengan una tarea abierta (`tarea-abierta estado`);
  3. cierra la sesión (`zellij kill-session T-EMP`) y comprueba que no queda ningún `claude --resume` de su plano (`pgrep -af '^claude --resume'`);
  4. vuelve a crearla con el arranque (`trabajo --fondo`; si quedó un resto «EXITED» de la sesión, el arranque lo quita y la crea con el plano nuevo) y despierta las que estaban vivas (`despertar`).

**Ejemplo**
- Se añade VENTAS a EMPRESA: una línea en `areas.tsv`, generador con el OK del Director (nivel 3), y a la hora acordada, reabrir `T-EMP`. CONTABILIDAD y LEGAL vuelven con su historial.

**Cómo se comprueba**
- Tras reabrir, pregunta a cada conversación por su último encargo. Debe recordarlo (o ir a leerlo a su bandeja).

---

## Paso 6 · Pantallas: PANT1, PANT2 y el árbol (opcional)

**Qué es y para qué**
- **No hace falta para empezar** (capítulo 00b): con uno o dos grupos, te enganchas a su sesión con `zellij attach T-EMP`.
- Con muchos grupos, el Director no quiere saltar entre cinco sesiones. Cada pantalla física tiene su propia sesión, partida en dos mitades, y cada mitad enseña un grupo con el árbol de todo el sistema y sus puntos.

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
- Piezas descritas que la v1.1 aún no trae (el código llegará en próximas versiones; sin ellas, el arranque hace el arranque mínimo del paso 4):
  - `pant-mitad.py`: engancha cada mitad a su `T-<G>` y escribe el registro para `quien-mira`;
  - `pant-ir.py`: mueve una mitad a otro grupo o pestaña cuando se pulsa en la fila o en el árbol;
  - `pant-ancho.py`: guarda el ancho de la columna;
  - `arbol.wasm`: el complemento de zellij que dibuja la fila de grupos y el árbol;
  - `config-pant1.kdl`, `pant1.kdl` y `pant2.kdl`: configuración y planos de partida de las pantallas.
- `quien-mira` necesita saber cómo es tu montaje:
  - la marca `~/.local/state/agentes-pantallas/.sin-fuera` **ya no hace falta**: si la sesión de fuera (`PRINCIPAL`) no existe, `quien-mira` usa el montaje directo (abajo). El arranque la sigue creando y no estorba;
  - `QM_PANTALLAS` (por defecto `PANT1 PANT2`);
  - `QM_CANARIO`: la sesión «testigo», una sesión de grupo que exista siempre. Si no la pones, la primera de `grupos.tsv` (en `KIT_PLANOS`). Si el testigo no existe, `quien-mira` dice «no se sabe» (código 3);
  - el prefijo de las sesiones de grupo, el mismo `KIT_PREFIJO` de las demás herramientas (o `QM_PREFIJO`);
  - una pantalla cuenta como «leído» (🔵) solo si existe `~/.local/state/agentes-pantallas/<PANT>/.cuenta-leido`.
- **Otro montaje posible, con sesión de fuera:** una sesión `PRINCIPAL` (y `PRINCIPAL-2` para la otra mitad) con una pestaña por grupo, y dentro de cada pestaña un zellij enganchado a su `T-<G>`. Funciona, pero gasta más y complica saber qué se ve. `quien-mira` y `marcas/marcas.conf` (`SESION=PRINCIPAL`) lo siguen entendiendo: lo usa si esa sesión existe y no está la marca `.sin-fuera`.
- **Sin pantallas** (el montaje «directo», el del capítulo 00b): **cualquier** cliente enganchado a una sesión de grupo (`zellij attach T-EMP`, desde cualquier terminal) cuenta como «se ve», y `quien-mira` da el panel que tiene enfocado. Sin nadie enganchado, sale vacío con código 0. Así el 🔵 funciona también sin pantallas. Ojo: una terminal enganchada pero tapada por otra ventana también cuenta como vista. Con `QM_DIRECTO=0`, solo cuentan las pantallas registradas.
- **Visor mínimo, mientras llegan las piezas:** una sesión `PANT2` con dos paneles que se enganchan cada uno a un grupo. Cada mitad es un cliente de su grupo y cuenta como vista. Ojo (sin comprobar): si despegas el visor, sus mitades siguen enganchadas por dentro y seguirían contando como vistas, así que un 🔵 podría salir sin que lo hayas visto.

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
- `quien-mira; echo $?` da `0` y la línea `T-<G>:terminal_N` del panel que miras. Con `3`, no se sabe: nada teclea ni marca.

---

## Paso 7 · Reglas de zellij en vivo

**Qué es y para qué**
- zellij es estable si no se le piden cirugías en caliente. Mover paneles o pestañas en una sesión viva puede dejarla rota.

**Cómo**
- **Nunca mover paneles ni pestañas en vivo** (`move-pane`, `stack-panes` ni complementos que reordenen). En una sesión viva solo se **crea** (`new-tab --no-focus`, `new-pane --no-focus`) y se **renombra por id**.
- El orden se cambia en `areas.tsv`, se regenera y se aplica reabriendo el grupo en un momento acordado.
- **Nunca cambiar el foco del Director.** Todo por id: escribir en un panel concreto, leer su pantalla (`dump-screen`), renombrar su pestaña.
- Crear algo en la pestaña que el Director está mirando puede moverle el foco aunque pidas `--no-focus`: créalo cuando mire otra cosa y comprueba después con `quien-mira` que su foco sigue donde estaba.
- Opcional: un envoltorio de `zellij` en tu `PATH` (`~/.local/bin/zellij`) que bloquee las órdenes peligrosas (mover, `new-tab` sin `--no-focus`, órdenes sin `--session`). Las herramientas usan el `zellij` del `PATH`: si pones un envoltorio, fija el binario real con `KIT_ZELLIJ` (capítulo 01, paso 2) para que no les estorbe.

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
- Sesiones de prueba con el prefijo `PRUEBA-`. `tarea-abierta` y `aviso-estado.sh` aceptan una sesión `PRUEBA-*` cuando les das `TAREA_AVISO` (capítulo 10, paso 1).
- Genera en una carpeta de prueba con `KIT_PLANOS`, con una copia de tus tablas (abajo).
- En los planos de prueba, cambia `claude …` por un marcador (`echo listo; sleep 600`). **Siempre:** si no, la sesión de prueba abriría tus conversaciones de verdad, y podrían quedar dobles.
- Usa una carpeta de enchufes de zellij propia (`ZELLIJ_SOCKET_DIR`): así tus sesiones de verdad ni se ven. Que sea una ruta **corta**: la ruta del enchufe de zellij no puede pasar de unos 103 bytes (es un límite del sistema), y con una más larga zellij no arranca.
- Lanza desde fuera de zellij y sin heredar variables:

```bash
S=$(mktemp -d /tmp/prueba.XXXX)                                   # carpeta de prueba nueva, solo tuya, con ruta corta
cp -p ~/trabajo/sistema/planos/grupos.tsv ~/trabajo/sistema/planos/areas.tsv "$S"/
KIT_PLANOS="$S" python3 -I ~/trabajo/sistema/planos/generar.py    # los planos de prueba, en $S
sed -E 's/("-c" ")claude [^"]*"/\1echo listo; sleep 600"/' "$S/in-EMP.kdl" > "$S/prueba-EMP.kdl"   # sin conversaciones de verdad
grep -c -- '--resume' "$S/prueba-EMP.kdl"                         # 0
export ZELLIJ_SOCKET_DIR="$S/zj"; mkdir -p "$ZELLIJ_SOCKET_DIR"
env -u ZELLIJ -u ZELLIJ_SESSION_NAME -u ZELLIJ_PANE_ID \
  zellij attach --create-background PRUEBA-EMP options --default-layout "$S/prueba-EMP.kdl"
zellij --session PRUEBA-EMP action query-tab-names
zellij delete-session --force PRUEBA-EMP
zellij list-sessions --short | grep -c '^PRUEBA-'      # al final debe dar 0
unset ZELLIJ_SOCKET_DIR
```

- El arranque también vale para pruebas: con `KIT_PLANOS` (o `ARRANQUE_PLANOS`) apuntando a la carpeta de prueba y `KIT_PREFIJO=PRUEBA-` (entonces, en el `grupos.tsv` de prueba, la sesión es `PRUEBA-EMP`). Antes, los marcadores en todos sus planos.

**Ejemplo**
- Antes de añadir 3 áreas a SISTEMA, el MAIN de SISTEMA genera los planos en una carpeta nueva (`mktemp -d`), cambia `claude` por el marcador, arranca el plano de SIS como `PRUEBA-SIS`, comprueba las 9 pestañas y la borra.

**Cómo se comprueba**
- Ninguna sesión `PRUEBA-*` queda viva al terminar.

---

## Paso 9 · La configuración de zellij del kit

**Qué es y para qué**
- Las teclas de serie de zellij chocan con las de Claude Code (Ctrl+T, Ctrl+O, Ctrl+B, Ctrl+G, Ctrl+S, Ctrl+P…). Con ellas, una tecla para Claude Code acaba en zellij.
- `plantillas/zellij/config-interior.kdl` deja pasar casi todo a Claude Code y se queda solo con unas pocas teclas. Trae además un tema propio, para que los puntos de color se vean bien en la pestaña activa.

**Cómo**
- Cópiala a la carpeta de planos: `cp -p plantillas/zellij/config-interior.kdl ~/trabajo/sistema/planos/` (capítulo 01, paso 8). El arranque la usa para las sesiones de grupo. Tu `~/.config/zellij/config.kdl` no se toca.
- Cuál usa el arranque, la primera que exista: `ARRANQUE_CONFIG` · `config-interior.kdl` de la carpeta de planos · la de `plantillas/zellij/` (si lanzas el arranque desde el repositorio) · la de serie de zellij. Al arrancar, dice cuál.
- Sus teclas (zellij arranca **bloqueado**, «locked»):

| Tecla | Qué hace |
|---|---|
| Alt ← / Alt → | Pestaña anterior / siguiente (una conversación por pestaña). |
| Alt 1 … Alt 9 | Ir a la pestaña 1 a 9. |
| Alt g | Entrar en el modo de zellij. Ahí: d despegar (sales sin cerrar nada) · s desplazarte por lo anterior (↑ ↓ RePág AvPág; e lo abre en tu editor) · w ver las sesiones (otro grupo) · f pantalla completa · Esc vuelve. |

- En macOS, la tecla Opción tiene que mandar Alt: en el terminal, «Option como Meta» o «Esc+».
- Ctrl+Q (cerrar todo) no está, a propósito.
- Lleva `session_serialization false`: una sesión cerrada no «resucita» con su plano viejo; el arranque la crea siempre con el plano nuevo.
- Cambiarla es como cambiar un plano: copia `.antes`, prueba en una sesión aparte (paso 8) y reabre los grupos.

**Ejemplo**
- En `T-EMP`, Alt → pasa de MAIN a CONTABILIDAD; Ctrl+O sigue llegando a Claude Code.

**Cómo se comprueba**
- Al arrancar, sale la línea `Config de zellij: …/config-interior.kdl`.
- Dentro de una sesión de grupo, Alt g y luego d: vuelves a la terminal y la sesión sigue viva (`zellij list-sessions --short`).
