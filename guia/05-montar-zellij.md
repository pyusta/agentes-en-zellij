# 05 · Montar zellij

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

> Todo lo de este capítulo se prueba primero en una **sesión aparte** (paso 8). Nunca en las sesiones donde trabajan tus agentes.

Nombres que usan las herramientas de `herramientas/`. La **carpeta de planos** es `~/trabajo/sistema/planos/` (otra, con `KIT_PLANOS`). El prefijo de las sesiones de grupo es `T-` (otro, con `KIT_PREFIJO`; capítulo 01, paso 8).

| Pieza | Nombre | Dónde |
|---|---|---|
| Sesión de un grupo | `T-<CLAVE>`: en el ejemplo, `T-GA` y `T-GB`; con un solo grupo, solo `T-GA` | — |
| Tabla de grupos | `grupos.tsv` (grupo ⇥ sesión ⇥ rótulo) | carpeta de planos |
| Tabla de canales | `areas.tsv`, los canales e hilos; el nombre del fichero es el de siempre (grupo ⇥ carpeta bajo `~/trabajo` ⇥ rótulo, y una 4.ª columna opcional, arranque) | carpeta de planos |
| Plano de un grupo | `in-<G>.kdl` | carpeta de planos |
| Generador de planos | `generar.py` | carpeta de planos |
| Arranque | la orden `trabajo` (en el repositorio, `planos/arrancar.sh`) | carpeta de planos |
| Configuración de zellij de las sesiones de grupo | `config-interior.kdl` (paso 9) | carpeta de planos |
| La ventana (de serie) y una segunda pantalla (opcional) | `PANT2`: una sola ventana partida en dos, con el árbol; `PANT1`, solo si la pides (`KIT_PANTALLAS`) | planos de `pantalla-kdl.py` |
| Sesión de fuera (otro montaje posible, opcional) | `PRINCIPAL` | — |
| Registro de qué miras | `~/.local/state/agentes-pantallas/` | lo lee `quien-mira` |

---

## Paso 1 · Una sesión por grupo

**Qué es y para qué**
- Cada grupo vive en su propia sesión de zellij: el prefijo (`T-`) y la clave del grupo. En el ejemplo, `T-GA` y `T-GB`. Con un solo grupo, una sola sesión.
- Si una sesión se cae, las demás siguen. Y cada sesión numera sus paneles por su cuenta, sin mezclarse.
- Las herramientas buscan las conversaciones en las sesiones que empiezan por el prefijo (`KIT_PREFIJO`, de serie `T-`). Ninguna da por hecho un grupo concreto.

**Cómo**
- **Toda orden de zellij lleva `--session <sesión>`.** Sin ella, zellij usa la sesión donde estás, y una orden puede caer en el grupo equivocado.

**Ejemplo**
```bash
zellij --session T-GA action query-tab-names
```

**Cómo se comprueba**
```bash
zellij list-sessions --short | grep '^T-'     # una por fila de grupos.tsv
```

---

## Paso 2 · Una pestaña por conversación

**Qué es y para qué**
- Cada pestaña lleva una sola conversación de Claude Code, con su nombre (el **rótulo**).
- El nombre de la pestaña es lo que ves tú, con su punto de color detrás: `CANAL 1 🟡`.

**Cómo**
- Rótulos cortos, en mayúsculas.
- Cada canal es una pestaña. Sus hilos van en pestañas justo detrás, con `├` o `└` delante para dibujar el árbol: `└ HILO 1` (dentro de CANAL 1).
- Qué pestañas arrancan abiertas lo dice la tabla de canales (paso 3). De serie, la primera de cada grupo; las demás, **pausadas** (`start_suspended true`): no gastan memoria hasta que alguien las despierta.
- Ningún rótulo es especial: si un grupo tiene cabeza, se llama como tú quieras.
- Sin pilas de paneles: el árbol y las herramientas cuentan con una conversación por pestaña, y el arranque no arranca un plano con paneles apilados.
- El rótulo fijo de cada conversación se guarda en `~/.local/state/agentes-marcas/.nombres` (`CLAVE|Rótulo`; la clave es la carpeta bajo `~/trabajo` con `/` cambiada por `__`). Lo pone `marcas/hooks-al-dia.sh --hacer` a partir del plano (capítulo 06).

**Ejemplo**
```text
T-GA:  CANAL 1 · └ HILO 1 · CANAL 2
```

**Cómo se lee el árbol de conversaciones**
- **Dónde sale:** en cada sesión de grupo, en la barra de pestañas de arriba (la `compact-bar` de zellij que pone el plano), una pestaña tras otra: `CANAL 1 🟢`, `└ HILO 1`, `CANAL 2 🟡`. El grupo es la sesión (`T-GA`).
- **Cómo se genera:** del orden y los rótulos de `areas.tsv`. `generar.py` pone cada fila como una pestaña, en el mismo orden (paso 3); `hooks-al-dia.sh` guarda el rótulo fijo, y los puntos van detrás (capítulo 06). Nadie lo dibuja a mano.
- **Cómo se lee:** un rótulo sin signo delante es un canal; los que llevan `├ ` o `└ ` y van justo detrás son sus hilos (lo normal: `├ ` si detrás viene otro hilo del mismo canal; `└ `, el último; las herramientas no lo comprueban). Un subhilo va justo detrás de su hilo, también con `├ ` o `└ `: el rótulo solo admite un signo delante, así que su nivel se ve por su nombre y su carpeta (`grupoa/area1/subarea1/<subhilo>`), no por la sangría.
- **La columna a la izquierda** con el árbol del grupo y sus puntos (y, encima, la fila con todos los grupos) es de las sesiones de pantalla (paso 6), con el complemento `arbol.wasm`, que se compila aparte. Sin pantallas, el árbol se lee en la barra de pestañas de cada grupo.

**Cómo se comprueba**
- Engánchate a la sesión (`zellij attach T-GA`) y recorre las pestañas: cada una enseña su conversación o el aviso de «pulsa Intro para arrancar».

---

## Paso 3 · Las tablas maestras y el generador de planos

**Qué es y para qué**
- Dos tablas dicen qué hay; nadie edita los planos a mano.
  - `grupos.tsv`: una fila por grupo (clave ⇥ sesión ⇥ rótulo). La sesión **tiene que ser** el prefijo (`KIT_PREFIJO`) y la clave: `GA⇥T-GA⇥GRUPO A`. Si no, el generador y el arranque no hacen nada.
  - `areas.tsv`: una fila por conversación (clave del grupo ⇥ carpeta bajo `~/trabajo` ⇥ rótulo, y una 4.ª columna opcional, ARRANQUE), en el orden de las pestañas.
- `generar.py` fabrica con ellas un `in-<G>.kdl` por grupo. Añadir, quitar o reordenar una conversación es cambiar una línea y volver a generar.

**Cómo**
- Copia `plantillas/grupos.ejemplo.tsv` y `plantillas/areas.ejemplo.tsv` a la carpeta de planos como `grupos.tsv` y `areas.tsv`, y **recórtalas** a lo que vas a usar. Para empezar, el grupo de tu agente principal y otro con dos canales y un hilo (capítulo 00b, paso 4).
- `areas.tsv` lista los canales e hilos (una fila por conversación); el nombre del fichero es el de siempre.
- Columnas separadas por tabuladores. **Sin líneas de comentario ni cabecera.**
- Claves de grupo: de 2 a 6 mayúsculas, sin tildes ni cifras (`GA`). Son el principio de los códigos de decisión (`GA4`) y de órdenes (`OGA13`): sin cifras en la clave, el número de detrás no se confunde con ella.
- Rótulos: mayúsculas, cifras y espacios, 30 como mucho; un hilo o un subhilo, con `├ ` o `└ ` delante. Un rótulo no se repite dentro de un grupo. Ninguno es especial para las herramientas: la cabeza del grupo, si la tiene, se llama como quieras.

**La 4.ª columna, ARRANQUE: qué arranca abierto**
- Dos valores: `abierta` (la conversación arranca con su grupo) o `pausada` (su pestaña espera, sin gastar memoria, a que alguien la despierte: Intro en la pestaña o `despertar`, capítulo 06).
- Si **ninguna** fila del grupo la trae, se hace lo de siempre: la primera fila del grupo, abierta; las demás, pausadas.
- Si **alguna** la trae, cada fila hace lo que diga la suya, y las que no la traen arrancan pausadas.
- Así un grupo puede no tener cabeza (todas sus filas, `pausada`) o tener varias conversaciones abiertas.
- `KIT_ARRANQUE=pausada` (o `abierta`) vale para todas las filas sin 4.ª columna, de todos los grupos. Vacía, la regla de siempre.
- La pestaña que queda delante al engancharte es la primera abierta del grupo (si no hay ninguna, la primera).
- Otro valor en la 4.ª columna, o en `KIT_ARRANQUE`, y el generador no escribe nada.

```text
GA⇥grupoa/area1⇥CANAL 1
GA⇥grupoa/area1/subarea1⇥└ HILO 1
GA⇥grupoa/area2⇥CANAL 2
GB⇥grupob/area1⇥CANAL 1⇥abierta
GB⇥grupob/area2⇥CANAL 2⇥abierta
GB⇥grupob/area3⇥CANAL 3⇥pausada
```
- Es `plantillas/areas.ejemplo.tsv` (⇥ es un tabulador). GRUPO A no usa la columna: arranca abierta su primera fila, CANAL 1, y las demás esperan. GRUPO B sí la usa: dos abiertas y una pausada.
- Un grupo sin nada abierto (sin cabeza): todas sus filas con `pausada`. Si en GRUPO B quitaras la columna de CANAL 3, seguiría pausada, porque su grupo usa la columna.

```bash
python3 -I ~/trabajo/sistema/planos/generar.py --seco          # enseña lo que haría, sin escribir nada
python3 -I ~/trabajo/sistema/planos/generar.py                 # escribe los in-<G>.kdl en la carpeta de planos
python3 -I ~/trabajo/sistema/planos/generar.py --comprobar     # 0 si los planos están al día; 1 si algo cambiaría
python3 -I ~/trabajo/sistema/planos/generar.py --panel GA      # además, la pestaña PANEL detrás de la primera pestaña del grupo GA (capítulo 07)
```

- `--panel <CLAVE>` pone la pestaña PANEL en el grupo que digas, detrás de su primera pestaña (el grupo del agente principal, si lo tienes, o el que más mires). **No se guarda:** si regeneras sin él, el plano nuevo sale sin PANEL. El generador te avisa cuando un plano la llevaba y no la has pedido.

- Lo que hace:
  - una pestaña por conversación, abierta o pausada según la columna ARRANQUE (arriba), con el UUID **literal** de su `.session-id` y esta orden (capítulo 02, paso 4):
    `claude --resume <uuid> <ajustes>; r=$?; if [ $r -eq 1 ]; then claude --session-id <uuid> <ajustes>; else exit $r; fi`,
    con `<ajustes>` = `--settings <KIT_AJUSTES> --setting-sources project,local` (capítulo 01, paso 3). Solo crea la conversación si `--resume` no la encuentra (código 1); si `--resume` muere por otra causa, no crea nada;
  - si a una carpeta le falta el `.session-id`, lo crea; si un plano ya tenía un UUID para esa carpeta, usa ese, para no perder su conversación. **Nunca cambia un `.session-id` que exista**;
  - antes de cambiar un plano, guarda el anterior en `copias/in-<G>.kdl.antes-<fecha>` (dentro de la carpeta de planos);
  - no toca lo que está abierto: un grupo coge su plano nuevo al reabrirlo (paso 5).
- **Falla cerrado.** No escribe nada (ni planos ni `.session-id`) si una fila no tiene sus columnas (3 en `grupos.tsv`; 3 o 4 en `areas.tsv`), una clave o un ARRANQUE no son válidos, un grupo de `areas.tsv` no está en `grupos.tsv`, falta una carpeta, un rótulo se repite o un mismo UUID sale dos veces (en las tablas o en cualquier `in-*.kdl`). Dice por qué y sale con 2.
- Quién lo lanza: tú, o la conversación que lleve lo técnico. Cambiar el generador o aplicar un plano nuevo es de **nivel 3**: con tu OK (capítulo 03, norma 2). Las demás conversaciones se lo piden.
- Si algún día escribes un plano a mano, tiene que cumplir lo mismo para que lo entiendan las herramientas: el UUID literal; `pane name="<rótulo>" cwd="<ruta absoluta>" command=…` en **una** línea y `args …` en la siguiente (así lo leen `hooks-al-dia.sh` y `marcas-hooks.sh`); y sin pilas de paneles (el arranque lo comprueba y, si las hay, no arranca nada).

**Ejemplo**
- Un plano generado, de ejemplo: `plantillas/plano-grupo.ejemplo.kdl`.

**Cómo se comprueba**
```bash
python3 -I ~/trabajo/sistema/planos/generar.py --comprobar; echo $?     # 0
grep -c 'tab name=' ~/trabajo/sistema/planos/in-GA.kdl                   # tantas como filas de GA en areas.tsv
grep -c 'start_suspended' ~/trabajo/sistema/planos/in-GA.kdl             # las que arrancan pausadas
grep -c 'stacked' ~/trabajo/sistema/planos/in-GA.kdl                     # 0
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
  - crea la marca `.sin-fuera` (paso 6; ya no hace falta, pero no estorba) y, con la ventana, `PANT2/.cuenta-leido`: lo que se ve en ella cuenta como leído (🔵);
  - usa `ARRANQUE_ZELLIJ`; si no está, `KIT_ZELLIJ`; si no, el `zellij` del `PATH`. Avisa si es anterior a la 0.45.0 (y si es de otra serie);
  - **de serie, una sola ventana:** con todas las piezas de la ventana (paso 6), crea `PANT2` (partida en dos, con la fila de grupos y el árbol) y te engancha a ella. Con `KIT_PANTALLAS="PANT2 PANT1"` crea también `PANT1`, para una segunda pantalla. Si falta alguna pieza, lo avisa y hace el **arranque mínimo**: solo las sesiones de grupo, y te engancha a la primera de `grupos.tsv`;
  - con `--fondo`, solo crea; no te engancha.
- Códigos: `0` hecho · `1` no arranca nada (dice por qué) · `2` uso · `3` alguna sesión no se pudo crear (lo dice su línea).
- **Se lanza siempre desde una terminal fuera de zellij.** Lanzar zellij con un plano desde dentro de una sesión **añade las pestañas a esa sesión**. El arranque se niega si lo lanzas dentro.
- Quita las variables `CLAUDE*`, `ANTHROPIC*` y `ZELLIJ*` heredadas antes de lanzar zellij. Si lanzas zellij o claude desde un script tuyo, haz lo mismo: si no, las conversaciones nuevas pueden creerse hijas de otra y no guardar bien su historial.
- El complemento del árbol (paso 6) necesita permisos de zellij (leer y cambiar el estado, lanzar órdenes, leer tuberías y escribir en paneles). No se dan solos: la primera vez que se carga, zellij los pide en su propio panel; léelos y acéptalos a mano. El arranque avisa si aún no los tiene.

**Ejemplo**
```text
$ trabajo --fondo
Config de zellij: …/trabajo/sistema/planos/config-interior.kdl
T-GA: creada
PANT2: creada
```

Sin el árbol compilado (paso 6), en lugar de `PANT2: creada` sale `Aviso: faltan piezas de la ventana (arbol.wasm): arranco solo las sesiones de grupo (arranque mínimo)…`.

**Cómo se comprueba**
- `zellij list-sessions --short` lista una sesión por fila de `grupos.tsv`.
- En cada sesión, las pestañas que arrancan abiertas (paso 3) tienen su conversación viva. Cuenta solo los procesos `claude`, no los `bash -c "claude …"` que los lanzan:

```bash
pgrep -f '^claude --resume' | wc -l      # una por cada pestaña abierta al arrancar (más las que hayas despertado)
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
  3. cierra la sesión (`zellij kill-session T-GA`) y comprueba que no queda ningún `claude --resume` de su plano (`pgrep -af '^claude --resume'`);
  4. vuelve a crearla con el arranque (`trabajo --fondo`; si quedó un resto «EXITED» de la sesión, el arranque lo quita y la crea con el plano nuevo) y despierta las que estaban vivas (`despertar`).

**Ejemplo**
- Añades CANAL 3 a GRUPO A: una línea en `areas.tsv`, generas con tu OK (nivel 3) y, cuando te venga bien, reabres `T-GA`. Las demás conversaciones vuelven con su historial.

**Cómo se comprueba**
- Tras reabrir, pregunta a cada conversación por su último encargo. Debe recordarlo (o ir a leerlo a su bandeja).

---

## Paso 6 · La ventana (PANT2) y el árbol; una segunda pantalla (PANT1), opcional

**Qué es y para qué**
- **De serie, una sola ventana** (capítulo 00b): la sesión `PANT2`, partida en dos mitades. Cada mitad enseña un grupo, con la fila de todos los grupos y sus puntos arriba y la columna del árbol de sus conversaciones a la izquierda. A la izquierda, el primero de `grupos.tsv` (el agente principal); a la derecha, el segundo. Un clic en el árbol o en la fila cambia el grupo o la conversación de esa mitad. No hace falta saltar entre sesiones ni tener una ventana por grupo.
- **Una segunda pantalla, solo si la tienes:** `PANT1`, igual que `PANT2`, para otros dos grupos. No se crea de serie: se pide con `KIT_PANTALLAS="PANT2 PANT1"` (abajo).

**Cómo**
- `PANT2` (la ventana de serie) y, si la pides, `PANT1` (la segunda pantalla). Su plano lo hace `planos/pantalla-kdl.py`:

```bash
python3 -I ~/trabajo/sistema/planos/pantalla-kdl.py PANT2 --foco izquierda            # lo saca por pantalla
python3 -I ~/trabajo/sistema/planos/pantalla-kdl.py PANT2 --escribir "$(mktemp -d)/pant2.kdl"   # lo deja en un fichero
```

- Cada mitad lleva:
  - arriba, una fila con los grupos;
  - a la izquierda, la columna del árbol, en tanto por ciento de la pantalla para poder arrastrarla con el ratón (el ancho se guarda en `~/.local/state/agentes-pantallas/<PANT>/ancho-<mitad>`, entre 3 y 45; si no hay, 9);
  - a la derecha, la conversación: `pant-mitad.py <mitad> barra --pantalla <PANT>`, que **solo se engancha** como cliente a una `T-<G>` (nunca crea sesiones ni arranca conversaciones) y apunta en el registro qué mitad mira qué.
- Las piezas (sin **todas** ellas, el arranque hace el arranque mínimo del paso 4):
  - `arbol.wasm`: el complemento de zellij que dibuja la fila de grupos y el árbol (`herramientas/arbol/`, con su `LEEME.md`);
  - `pant-mitad.py`: engancha cada mitad a su `T-<G>`, escribe el registro para `quien-mira` y le pasa al complemento los grupos, sus puntos y las pestañas del grupo de su mitad;
  - `pant-ir.py`: lleva una mitad a otro grupo (lo lanza el complemento con un clic en la fila; vale también a mano);
  - `pant-ancho.py`: guarda el ancho de la columna (lo lanza el complemento al arrastrar la raya);
  - `config-pant1.kdl`: la configuración de zellij de las sesiones de pantalla, `PANT2` y `PANT1` (las teclas, abajo);
  - `pant2.kdl` (y `pant1.kdl`, solo si pides `PANT1`): planos de partida, hechos con `pantalla-kdl.py`. El arranque hace el plano al momento, con el ancho guardado, y solo usa estos si eso falla.
- **Cómo se ponen**, desde la carpeta del repositorio (el capítulo 00b, pasos 2 y 5, ya lo hace):
  1. Compila e instala el complemento (instala Rust dentro de su carpeta de compilación, sin tocar tu PATH; tarda unos minutos):

```bash
bash herramientas/arbol/compilar.sh --instalar      # deja ~/.config/zellij/plugins/arbol.wasm
```

  - **Es nivel 3, y lo haces tú.** zellij concede los permisos de un complemento por su **ruta**, sin huella: otro `arbol.wasm` en la misma ruta heredaría «lanzar órdenes» y «escribir en paneles» sin volver a preguntar. Lo mismo vale para los `pant-*.py` que lanza el complemento. Por eso el `.wasm`, `~/.config/zellij/`, la caché de permisos de zellij (macOS `~/Library/Caches/org.Zellij-Contributors.Zellij/`, Linux `~/.cache/zellij/`) y los `pant-*.py` los cambia solo el usuario. `plantillas/claude.ejemplo.json` se lo niega a los agentes con reglas `deny`, y `compilar.sh --instalar` borra la entrada de permisos del `.wasm` que cambia (con copia), para que zellij vuelva a preguntar.
  - **Lo que `compilar.sh` no garantiza:** la suma de `rustup-init` viene del mismo servidor que el programa, así que te protege de una descarga rota, no de un servidor comprometido. Y las dependencias de Cargo pueden ejecutar código al compilar: compila con tu usuario normal (nunca con `sudo`) y solo con las versiones fijadas en `Cargo.lock` (`--locked`).

  2. Copia los scripts y la configuración a la carpeta de planos, y haz el plano de partida:

```bash
cp -p herramientas/planos/pant-mitad.py herramientas/planos/pant-ir.py herramientas/planos/pant-ancho.py \
      herramientas/planos/pantalla-kdl.py plantillas/zellij/config-pant1.kdl ~/trabajo/sistema/planos/
python3 -I ~/trabajo/sistema/planos/pantalla-kdl.py PANT2 --escribir ~/trabajo/sistema/planos/pant2.kdl
python3 -I herramientas/planos/pruebas-pantallas          # sin zellij: «N de N bien» y código 0
```

  3. Arranca desde una terminal **fuera de zellij**: `trabajo` (paso 4). Ya no avisa de que faltan piezas: crea `PANT2` y te engancha a ella.
  4. La primera vez que se carga el complemento, zellij pide sus permisos en su propio panel (paso 4). La primera vez salen **4 preguntas** «Allow? (y/n)», una en la fila y otra en la columna de cada mitad (la de la fila sale cortada, en una línea). Lee qué pide (leer y cambiar el estado, lanzar órdenes, leer tuberías y escribir en paneles) y, si estás de acuerdo, haz **clic en cada una y pulsa `y`**. Cada parte aparece en cuanto contestas la suya. Solo pasa la primera vez: zellij lo recuerda. Sin ellos, el complemento no hace nada.
- **Una segunda pantalla (`PANT1`), si la tienes:**

```bash
python3 -I ~/trabajo/sistema/planos/pantalla-kdl.py PANT1 --escribir ~/trabajo/sistema/planos/pant1.kdl
KIT_PANTALLAS="PANT2 PANT1" trabajo        # crea también PANT1; te engancha a PANT2 (la primera de la lista)
```

  En otra ventana de tu terminal, en la otra pantalla: `zellij --config-dir ~/.local/state/agentes-zellij/pantallas attach PANT1`. Para que sea siempre así, pon `export KIT_PANTALLAS="PANT2 PANT1"` en tu `~/.zshrc` o `~/.bashrc`. Lo que se ve en `PANT1` cuenta como leído solo si creas su marca: `touch ~/.local/state/agentes-pantallas/PANT1/.cuenta-leido`.
- **Qué grupo enseña cada mitad.** De serie, la izquierda, el primero de `grupos.tsv`, y la derecha, el segundo. Un clic en otro grupo de la fila (o Alt 1…9) lleva **esa** mitad allí, y se recuerda en `~/.local/state/agentes-pantallas/<PANT>/.destinos`, una línea por mitad: `izquierda T-GC -` (la 3.ª columna, opcional, es la pestaña donde quieres que caiga: su rótulo, sin el punto; `-`, la que toque). A mano: `python3 -I ~/trabajo/sistema/planos/pant-ir.py izquierda T-GC --pantalla PANT1`. Solo acepta sesiones de `grupos.tsv`, con el prefijo y vivas (una muerta, «EXITED», no: `attach` la resucitaría); nunca crea ninguna.
- **Cuándo se engancha una mitad.** Solo si alguien mira su sesión de pantalla (tiene algún cliente): si cierras la ventana, las mitades se sueltan solas, para no dejar a la sesión de grupo con un tamaño que no es el tuyo, y vuelven a engancharse cuando vuelves (escribe otra vez `trabajo`). Si su grupo no está abierto, espera y lo dice en su panel.
- **Las teclas** de una sesión de pantalla (`config-pant1.kdl`). Mueven solo a la mitad que tiene el foco; todo lo demás pasa a la conversación:

| Tecla | Qué hace |
|---|---|
| Alt 1 … Alt 9 | Ir al grupo 1…9 de la fila. |
| Ctrl Alt → / Ctrl Alt ← | Grupo siguiente / anterior. |
| Alt → / Alt ← | Canal siguiente / anterior del árbol. |
| Alt ↓ / Alt ↑ | Conversación siguiente / anterior dentro del canal. |
| Alt + / Alt - | Columna del árbol más ancha / más estrecha (lo fino es arrastrar su raya con el ratón). |
| Ctrl Alt ↓ / Ctrl Alt ↑ | Pasar a la otra mitad. |
| Ctrl Alt d | Despegarte de la sesión de pantalla (sigue viva). Cerrar la ventana hace lo mismo. |

- **Cómo se lee el árbol:**
  - **Arriba, la fila:** los grupos de `grupos.tsv` que tienen su sesión abierta, en su orden, cada uno con su punto (el más urgente de sus conversaciones). En verde, el de esta mitad. A la derecha, `● GRUPO` cuando esta mitad tiene el foco.
  - **A la izquierda, la columna:** las conversaciones del grupo de esta mitad, por canales, en el orden de `areas.tsv`. El canal donde estás, desplegado (`▾ CANAL 1` y debajo sus hilos con su `├ ` o `└ `); los demás, plegados (p. ej. `▸ CANAL 3 🟡 (2)`: su punto más urgente y cuántas conversaciones más tiene). La conversación abierta, resaltada en verde.
  - Clic en una conversación: vas a ella (el foco pasa a esa mitad, también si estabas en la otra); clic en un canal plegado: a la conversación donde estabas en ese canal. Si no cabe de alto, la columna se desplaza para que se vea la abierta y la rueda la mueve.
  - Una pestaña creada en vivo que aún no está en `areas.tsv` sale al final, aparte. Un hilo cuyo signo cambió (`├ ` en la pestaña, `└ ` en `areas.tsv`) se reconoce por su nombre, si es único en el grupo.
  - Moverse por el árbol cambia de pestaña **solo esa mitad**: el complemento pulsa Alt → o Alt ← en el cliente de esa mitad (las teclas de `config-interior.kdl`, paso 9), nunca en una conversación.
- **Qué está probado y qué no.** `pruebas-pantallas` prueba, sin zellij y con un zellij de mentira, el plano que sale, el ancho, el cambio de grupo, el registro y que `quien-mira` lo lee, y que ninguna pieza pide crear, cerrar ni mover nada. En vivo (v1.6; macOS, zellij 0.45.1, en una sesión aislada): `trabajo` crea la ventana de serie con sus dos mitades, la fila y el árbol; un clic en la fila cambia el grupo de esa mitad, y un clic en el árbol, su conversación, sin tocar la otra mitad; `quien-mira` da el panel de cada mitad y nada al despegarte. También en vivo, en una instalación nueva desde un clon: las 4 preguntas de permisos se contestan con un clic y `y`, y la segunda vez ya no salen; arrastrar la raya cambia el ancho y se recuerda; Ctrl Alt d te despega y las mitades se sueltan. Sin probar en vivo: Linux. Pruébalo antes en una sesión aparte (paso 8) con una sesión de pantalla de nombre propio.
- `quien-mira` necesita saber cómo es tu montaje:
  - la marca `~/.local/state/agentes-pantallas/.sin-fuera` **ya no hace falta**: si la sesión de fuera (`PRINCIPAL`) no existe, `quien-mira` usa el montaje directo (abajo). El arranque la sigue creando y no estorba;
  - `QM_PANTALLAS` (por defecto `PANT1 PANT2`);
  - `QM_CANARIO`: la sesión «testigo», una sesión de grupo que exista siempre. Si no la pones, la primera de `grupos.tsv` (en `KIT_PLANOS`). Si el testigo no existe, `quien-mira` dice «no se sabe» (código 3);
  - el prefijo de las sesiones de grupo, el mismo `KIT_PREFIJO` de las demás herramientas (o `QM_PREFIJO`);
  - una pantalla cuenta como «leído» (🔵) solo si existe `~/.local/state/agentes-pantallas/<PANT>/.cuenta-leido`. El arranque la crea para `PANT2`, la ventana que miras; para `PANT1`, la creas tú si la miras (bórrala si no quieres que cuente).
- **Otro montaje posible, con sesión de fuera:** una sesión `PRINCIPAL` (y `PRINCIPAL-2` para la otra mitad) con una pestaña por grupo, y dentro de cada pestaña un zellij enganchado a su `T-<G>`. Funciona, pero gasta más y complica saber qué se ve. `quien-mira` y `marcas/marcas.conf` (`SESION=PRINCIPAL`) lo siguen entendiendo: lo usa si esa sesión existe y no está la marca `.sin-fuera`.
- **Sin la ventana** (el montaje «directo», el del arranque mínimo): **cualquier** cliente enganchado a una sesión de grupo (`zellij attach T-GA`, desde cualquier terminal) cuenta como «se ve», y `quien-mira` da el panel que tiene enfocado. Sin nadie enganchado, sale vacío con código 0. Así el 🔵 funciona también sin pantallas. Ojo: una terminal enganchada pero tapada por otra ventana también cuenta como vista. Con `QM_DIRECTO=0`, solo cuentan las pantallas registradas.
- **Visor mínimo, sin el complemento:** una sesión `PANT2` con dos paneles que se enganchan cada uno a un grupo. Cada mitad es un cliente de su grupo y cuenta como vista. Ojo (sin comprobar): si despegas el visor, sus mitades siguen enganchadas por dentro y seguirían contando como vistas, así que un 🔵 podría salir sin que lo hayas visto.

```kdl
// plano de un visor mínimo para PANT2 (ejemplo)
layout {
    pane split_direction="vertical" {
        pane name="izquierda" command="bash" {
            args "-c" "env -u ZELLIJ -u ZELLIJ_SESSION_NAME -u ZELLIJ_PANE_ID zellij attach T-GA"
        }
        pane name="derecha" command="bash" {
            args "-c" "env -u ZELLIJ -u ZELLIJ_SESSION_NAME -u ZELLIJ_PANE_ID zellij attach T-GB"
        }
    }
}
```

- En la configuración del visor, pon `default_mode "locked"`: así las teclas pasan a la sesión de dentro.

**Ejemplo**
- `PANT2`, la ventana de serie: a la izquierda el agente principal (el primero de `grupos.tsv`, o el grupo donde tienes el PANEL), a la derecha el grupo con más movimiento; los demás, a un clic en la fila. `PANT1`, si tienes otra pantalla: otros dos grupos.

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
- **Nunca cambiar tu foco.** Todo por id: escribir en un panel concreto, leer su pantalla (`dump-screen`), renombrar su pestaña.
- Crear algo en la pestaña que estás mirando puede moverte el foco aunque se pida `--no-focus`: que se cree cuando mires otra cosa, y que se compruebe después con `quien-mira` que tu foco sigue donde estaba.
- Opcional: un envoltorio de `zellij` en tu `PATH` (`~/.local/bin/zellij`) que bloquee las órdenes peligrosas (mover, `new-tab` sin `--no-focus`, órdenes sin `--session`). Las herramientas usan el `zellij` del `PATH`: si pones un envoltorio, fija el binario real con `KIT_ZELLIJ` (capítulo 01, paso 2) para que no les estorbe.

**Ejemplo**
- Pides «pon CANAL 2 antes que CANAL 1». No se mueve la pestaña: se cambia el orden en `areas.tsv` y se reabre `T-GA` esa noche.
- Ojo al cambiar la primera fila: si el grupo no usa la columna ARRANQUE, cambia la que arranca abierta; y si es la primera de toda la tabla, también quién recibe los avisos del sistema (salvo que lo fijes con `KIT_RESPONSABLE`).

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
sed -E 's/("-c" ")claude [^"]*"/\1echo listo; sleep 600"/' "$S/in-GA.kdl" > "$S/prueba-GA.kdl"   # sin conversaciones de verdad
grep -c -- '--resume' "$S/prueba-GA.kdl"                          # 0
export ZELLIJ_SOCKET_DIR="$S/zj"; mkdir -p "$ZELLIJ_SOCKET_DIR"
env -u ZELLIJ -u ZELLIJ_SESSION_NAME -u ZELLIJ_PANE_ID \
  zellij attach --create-background PRUEBA-GA options --default-layout "$S/prueba-GA.kdl"
zellij --session PRUEBA-GA action query-tab-names
zellij delete-session --force PRUEBA-GA
zellij list-sessions --short | grep -c '^PRUEBA-'      # al final debe dar 0
unset ZELLIJ_SOCKET_DIR
```

- El arranque también vale para pruebas: con `KIT_PLANOS` (o `ARRANQUE_PLANOS`) apuntando a la carpeta de prueba y `KIT_PREFIJO=PRUEBA-` (entonces, en el `grupos.tsv` de prueba, la sesión es `PRUEBA-GA`). Antes, los marcadores en todos sus planos.

**Ejemplo**
- Antes de añadir 3 canales a GRUPO B, generas los planos en una carpeta nueva (`mktemp -d`), cambias `claude` por el marcador, arrancas el plano de GB como `PRUEBA-GB`, compruebas sus pestañas y la borras.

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
- En `T-GA`, Alt → pasa de CANAL 1 a └ HILO 1; Ctrl+O sigue llegando a Claude Code.

**Cómo se comprueba**
- Al arrancar, sale la línea `Config de zellij: …/config-interior.kdl`.
- Dentro de una sesión de grupo, Alt g y luego d: vuelves a la terminal y la sesión sigue viva (`zellij list-sessions --short`).
