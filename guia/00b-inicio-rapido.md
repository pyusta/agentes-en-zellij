# 00b · Inicio rápido: tu agente principal y un grupo

Con este capítulo montas en una tarde **tu agente principal y un grupo con tres conversaciones**. Es el camino más corto para ver el sistema funcionando. El resto de la guía explica cada pieza con calma y cómo crecer.

**El camino normal: hablas siempre con tu agente principal.** Le dices lo que quieres; él reparte el trabajo a los grupos y recoge sus partes (capítulo 04). Antes se llamaba «coordinador». Sigue siendo opcional: si prefieres hablar tú con cada conversación, mira «Sin agente principal» al final.

Niveles (glosario): un **grupo** es una sesión de zellij (`T-GA`); un **canal**, una pestaña del grupo con su conversación; un **hilo**, una subconversación de un canal; un **subhilo**, lo que cuelga de un hilo.

Al final tendrás:
- una sesión `T-CO` con una pestaña, AGENTE PRINCIPAL (abierta): con ella hablas tú;
- una sesión `T-GA` con tres pestañas: CANAL 1 (abierta), └ HILO 1 y CANAL 2 (pausadas);
- **una sola ventana**, `PANT2`, partida en dos: a la izquierda el AGENTE PRINCIPAL y a la derecha GRUPO A, cada mitad con la fila de grupos arriba y la columna del árbol de sus conversaciones;
- un punto de color en cada pestaña;
- `tarea-abierta`, `te-necesito` y `despertar` funcionando.

El grupo del ejemplo es GRUPO A (clave `GA`), con las carpetas `~/trabajo/grupoa/…`; el del agente principal, `CO`, con su carpeta en `~/trabajo/coordinacion/coordinador`. Las carpetas conservan sus nombres de siempre (`area1`, `subarea1`, `coordinador`). Pon tus nombres desde el principio: una clave de 2 a 6 mayúsculas, sin tildes ni cifras, y los rótulos que quieras. Si cambias algo, cámbialo en todos los pasos.

**Lo que NO hace falta para empezar:**

| Pieza | ¿Hace falta ya? | Cuándo añadirla |
|---|---|---|
| Una cabeza del grupo | **No.** El agente principal encarga a cada canal. Si quieres que una conversación coordine el grupo, ponle el nombre que quieras y déjala en la primera fila del grupo (paso 4). | Cuando un grupo tenga más canales de los que quiera seguir el agente principal. |
| La pestaña PANEL | **No.** | Cuando tengas dos o tres grupos (capítulo 07). |
| Un grupo para lo técnico | No. Las herramientas no lo dan por hecho. | Cuando lo técnico pida conversaciones propias. |
| Una segunda pantalla (`PANT1`) | **No.** De serie, `trabajo` abre una sola ventana, `PANT2`, partida en dos y con el árbol (paso 8). | Si tienes otra pantalla: capítulo 05, paso 6. |
| CONTROL, Telegram, avisos fuera de la pantalla, frenos | No. | Capítulos 08, 11 y 12. |
| Un segundo ordenador | No. | Capítulo 01, paso 5. |

---

## Paso 1 · Requisitos

- macOS o Linux. En WSL (Windows), sin probar: mira el capítulo 13.
- Claude Code instalado y con tu cuenta abierta (lanza `claude` una vez en una terminal y entra).

```bash
for p in zellij claude python3 jq git uuidgen zsh perl bash curl cc; do printf '%-8s ' "$p"; command -v "$p" || echo FALTA; done
zellij --version      # 0.45.x
claude --version
```

Ninguna línea debe decir FALTA. `curl` y `cc` (un compilador de C) son para compilar el árbol de la ventana (paso 2); si falta `cc`: en macOS, `xcode-select --install`; en Linux, `gcc` o `clang`. Detalle de cada programa: capítulo 01.

---

## Paso 2 · Copiar las herramientas

```bash
K=/ruta/a/tu/copia/del/repositorio
S=~/trabajo/sistema
mkdir -p "$S/herramientas" ~/.local/bin
for f in "$K"/herramientas/*; do
  case "${f##*/}" in
    marcas|planos) mkdir -p "$S/${f##*/}" && cp -pR "$f"/. "$S/${f##*/}/" ;;   # estas dos, a su carpeta propia
    *) cp -pR "$f" "$S/herramientas/" ;;                                       # lo demás (con frenos/, avisos/, telegram/), a herramientas/
  esac
done
cp -p "$K"/plantillas/zellij/config-interior.kdl "$S/planos/"     # teclas de zellij que no chocan con Claude Code
cp -p "$K"/plantillas/zellij/config-pant1.kdl "$S/planos/"        # teclas de la ventana (PANT2)
ln -sf "$S/herramientas/te-necesito" "$S/herramientas/ya-no"       # ya-no es te-necesito con otro nombre
for f in despertar direccion quien-mira caja-vacia tarea-abierta te-necesito ya-no; do ln -sf "$S/herramientas/$f" ~/.local/bin/$f; done
ln -sf "$S/planos/arrancar.sh" ~/.local/bin/trabajo
```

- Si `command -v despertar` no da nada, añade `~/.local/bin` a tu `PATH` (en `~/.zshrc` o `~/.bashrc`) y abre otra terminal.
- Más detalle y las variables de `marcas.conf`: capítulo 01, paso 8.

**El árbol de la ventana.** Es un complemento de zellij (`arbol.wasm`) que dibuja, en cada mitad de la ventana, la fila de grupos y la columna del árbol. Se compila una vez, desde la carpeta del repositorio:

```bash
bash "$K"/herramientas/arbol/compilar.sh --instalar      # deja ~/.config/zellij/plugins/arbol.wasm; la primera vez, unos minutos
```

- Instala Rust **dentro de su carpeta de compilación** (`~/.cache/agentes-arbol`), sin tocar tu `PATH` ni tus ficheros de arranque. Para quitarlo todo, borra esa carpeta.
- **Descarga de internet** `rustup` (de static.rust-lang.org) y las dependencias de Cargo, y estas pueden **ejecutar código al compilar**. Lánzalo con tu usuario, nunca con `sudo`. La suma de `rustup` te protege de una descarga rota, no de un servidor comprometido (capítulo 05, paso 6).
- **Es nivel 3, y lo haces tú** (capítulo 03, norma 2): lo que `compilar.sh` garantiza y lo que no, en el capítulo 05, paso 6, y en `herramientas/arbol/LEEME.md`. Léelo antes.
- Si no lo compilas, todo funciona igual, pero sin la ventana: `trabajo` avisa de que falta y te engancha a `T-CO` (paso 8).

---

## Paso 3 · Carpetas

```bash
nueva_conversacion() {   # uso: nueva_conversacion grupoa/area1
  local d="$HOME/trabajo/${1:?falta grupo/canal}"
  mkdir -p "$d/memoria" "$d/bandeja/entrada" "$d/bandeja/partes"
  [ -f "$d/.session-id" ] || uuidgen | tr 'A-Z' 'a-z' > "$d/.session-id"
  [ -f "$d/memoria/INDICE.md" ] || printf '# Memoria de %s\n\n' "$1" > "$d/memoria/INDICE.md"
  [ -f "$d/CLAUDE.md" ] || printf '# %s\n\n(rellena con plantillas/CLAUDE.area.md)\n' "$1" > "$d/CLAUDE.md"
  echo "lista: $d"
}
nueva_conversacion coordinacion/coordinador                                    # el agente principal
for a in area1 area1/subarea1 area2; do nueva_conversacion "grupoa/$a"; done   # CANAL 1, └ HILO 1, CANAL 2
[ -f ~/trabajo/CLAUDE.md ] || cp -p "$K"/plantillas/CLAUDE.global.md ~/trabajo/CLAUDE.md
[ -f ~/trabajo/grupoa/CLAUDE.md ] || cp -p "$K"/plantillas/CLAUDE.grupo.md ~/trabajo/grupoa/CLAUDE.md
# datos de te-necesito y del panel (solo tuyos) y estado de los puntos
mkdir -p -m 700 ~/agentes
mkdir -p ~/agentes/decisiones/pestanas ~/agentes/decisiones/ordenes ~/agentes/respuestas ~/agentes/envios
mkdir -p ~/.local/state && mkdir -p -m 700 ~/.local/state/agentes-marcas ~/.local/state/agentes-pantallas
```

- Rellena lo que va entre `<>` en los tres niveles de `CLAUDE.md` (capítulo 02). En el global, pon la carpeta del agente principal en su línea. Si no usas cabeza del grupo, quita lo que hable de ella.
- En `~/trabajo/coordinacion/coordinador/CLAUDE.md`, pon el bloque «Agente principal» del capítulo 04, paso 1: hablas con él, reparte, recoge partes, audita y no opera.
- El hilo vive dentro de la carpeta de su canal (`grupoa/area1/subarea1`): hereda también su `CLAUDE.md`.
- El `.session-id` de cada carpeta **no se toca nunca**.

---

## Paso 4 · Las tablas: el agente principal y un grupo con dos canales y un hilo

```bash
P=~/trabajo/sistema/planos
printf 'CO\tT-CO\tAGENTE PRINCIPAL\nGA\tT-GA\tGRUPO A\n' > "$P/grupos.tsv"
printf 'CO\tcoordinacion/coordinador\tAGENTE PRINCIPAL\n' > "$P/areas.tsv"
printf 'GA\tgrupoa/area1\tCANAL 1\nGA\tgrupoa/area1/subarea1\t└ HILO 1\nGA\tgrupoa/area2\tCANAL 2\n' >> "$P/areas.tsv"
cat -t "$P/grupos.tsv" "$P/areas.tsv"     # los tabuladores salen como ^I; el └, como «M-…»: es normal
```

- `areas.tsv` lista los canales e hilos; el nombre del fichero es el de siempre.
- Columnas separadas por **tabuladores**, sin cabecera ni comentarios.
- El grupo del agente principal va **el primero**: así el arranque te engancha a él, su sesión es la testigo de `quien-mira` y él recibe los avisos del sistema (abajo).
- Un hilo lleva `└ ` (o `├ `) delante de su rótulo y va justo después de su canal: así se lee el árbol en la barra de pestañas (capítulo 05, paso 3).
- Qué arranca abierto: la primera fila de cada grupo; las demás, pausadas. Para otra cosa (ninguna abierta, o varias), una 4.ª columna opcional, `abierta` o `pausada` (capítulo 05, paso 3).
- Ningún rótulo es especial. Dos cosas salen solas del orden de las filas:
  - quién recibe los avisos del sistema (por ejemplo, una tarea abierta olvidada): la carpeta de la primera fila de `areas.tsv`, aquí `coordinacion/coordinador` (o la que digas en `KIT_RESPONSABLE`);
  - la sesión «testigo» de `quien-mira`: la primera de `grupos.tsv`, aquí `T-CO` (o la que digas en `QM_CANARIO`).

---

## Paso 5 · Generar el plano

```bash
python3 -I ~/trabajo/sistema/planos/generar.py --seco     # enseña lo que haría, sin escribir nada
python3 -I ~/trabajo/sistema/planos/generar.py            # escribe in-CO.kdl e in-GA.kdl en la carpeta de planos
grep -c 'tab name=' ~/trabajo/sistema/planos/in-CO.kdl    # 1
grep -c 'tab name=' ~/trabajo/sistema/planos/in-GA.kdl    # 3
python3 -I ~/trabajo/sistema/planos/pantalla-kdl.py PANT2 --escribir ~/trabajo/sistema/planos/pant2.kdl   # el plano de partida de la ventana
```

- Sale un plano por grupo: una pestaña por conversación, cada una con el UUID de su `.session-id`.
- `pant2.kdl` es el plano de la ventana: dos mitades, cada una con su fila de grupos, su columna del árbol y su conversación. El arranque lo rehace cada vez con el ancho que hayas dejado a la columna; este fichero es solo por si eso falla.
- Si una fila está mal, no escribe nada y dice por qué (capítulo 05, paso 3).
- Si aún no has hecho el paso 6, avisa de que falta `claude.json`. Es solo un aviso: lo pones ahora.

---

## Paso 6 · Los ajustes de los agentes

```bash
mkdir -p ~/trabajo/sistema/config
cp -p "$K"/plantillas/claude.ejemplo.json ~/trabajo/sistema/config/claude.json
```

- Es un fichero de ajustes **solo para los agentes**. Tu `~/.claude/settings.json` no se toca y no les afecta (capítulo 01, paso 3).
- Trae la línea de estado (capítulo 11) y unas reglas `deny` de ejemplo.
- **No trae el modo sin confirmaciones.** Al principio, mejor que los agentes te pregunten antes de ejecutar. Si decides quitarlas, el capítulo 01, paso 3, explica cómo y qué riesgo tiene.

---

## Paso 7 · Los puntos de color

```bash
~/trabajo/sistema/marcas/hooks-al-dia.sh --hacer      # pone los hooks y el rótulo de cada conversación del plano
~/trabajo/sistema/marcas/hooks-al-dia.sh; echo $?     # 0: todo al día
```

- Escribe los hooks en el `.claude/settings.local.json` de cada carpeta. No los copies a mano.
- Si no existe la carpeta de estados (`~/.local/state/agentes-marcas`), la crea, solo para ti.

---

## Paso 8 · Arrancar

Desde una terminal **fuera de zellij**:

```bash
trabajo          # «T-CO: creada», «T-GA: creada», «PANT2: creada», y te engancha a PANT2
```

- **Una sola ventana, partida en dos.** A la izquierda, el AGENTE PRINCIPAL (`T-CO`, el primero de `grupos.tsv`); a la derecha, GRUPO A (`T-GA`). En cada mitad, arriba la fila de grupos con su punto y, a la izquierda, la columna del árbol con sus conversaciones. Ya no hace falta engancharse a cada grupo en su ventana.
- **Moverse:** un clic en un grupo de la fila (o Alt 1…9) cambia el grupo de **esa** mitad; un clic en una conversación del árbol te lleva a ella. Ctrl Alt ↓ / Ctrl Alt ↑ pasan a la otra mitad. Todas las teclas, en el capítulo 05, paso 6.
- **La primera vez, zellij pide los permisos del árbol.** La primera vez salen **4 preguntas** «Allow? (y/n)», una en la fila y otra en la columna de cada mitad (la de la fila sale cortada, en una línea). Lee qué pide (leer y cambiar el estado, lanzar órdenes, leer tuberías y escribir en paneles) y, si estás de acuerdo, haz **clic en cada una y pulsa `y`**. Cada parte aparece en cuanto contestas la suya. Solo pasa la primera vez: zellij lo recuerda. Sin ellos, la fila y la columna se quedan con la pregunta (capítulo 05, paso 6).
- **Salir sin cerrar nada:** Ctrl Alt d, o cierra la ventana. Para volver, escribe otra vez `trabajo`: lo que ya existe no lo toca y te engancha a la ventana.
- Si falta alguna pieza de la ventana (por ejemplo, no compilaste el árbol en el paso 2), lo avisa y hace el arranque mínimo: crea solo las sesiones de grupo y te engancha a `T-CO`. Para ver el grupo, entonces, `zellij attach T-GA` desde otra terminal.
- `trabajo --fondo` solo crea, sin engancharte.
- En la ventana, Alt → / Alt ← van al canal siguiente / anterior del árbol de la mitad con el foco. En macOS, el terminal tiene que mandar la tecla Opción como Alt («Option como Meta» o «Esc+»).
- La primera vez, en la pestaña AGENTE PRINCIPAL (y en CANAL 1, cuando llegues a ella en la mitad de GRUPO A):
  1. Claude Code pregunta si confías en la carpeta y avisa de que tiene **hooks** (los de los puntos). Léelo y elige el **sí**. En alguna versión la opción marcada es la del no («No, exit»): muévete con las flechas. Si dices que no, los hooks no corren y no habrá puntos.
  2. Puede salir un momento `No conversation found with session ID`. **Es normal:** `--resume` no la encuentra porque aún no existe, y la crea `--session-id`.
  3. Mira en qué modo de permisos está: lo dice la línea de abajo, y Shift+Tab los recorre. El modo con que arranca depende de tu versión de Claude Code y de tus ajustes.
- En las versiones recientes, si aceptas la confianza una vez en una carpeta de arriba (por ejemplo, lanzando `claude` en `~/trabajo`), las de debajo ya no preguntan. Compruébalo con la tuya.

---

## Paso 9 · Comprobar

1. **Puntos.** Escribe algo al AGENTE PRINCIPAL. Su pestaña pasa a 🟡 mientras trabaja y a 🟢 al acabar.
2. **Tarea abierta.** Pide al AGENTE PRINCIPAL: *Ejecuta `tarea-abierta on --motivo "prueba"` y después `tarea-abierta estado`*. Al acabar el turno, sigue en 🟡. Luego: *Ejecuta `tarea-abierta off`*. Pasa a 🟢.
3. **Te necesito.** Pídele: *Ejecuta `te-necesito --nuevo "prueba" --grupo GA --limite "31-12 12:00"` y después `te-necesito --lista`*. Sale el aviso con su id (`TN-…`). Luego, `ya-no` con ese id.
4. **Despertar.** Pide al AGENTE PRINCIPAL: *Ejecuta `despertar grupoa/area2`* (o lánzalo desde una terminal). La pestaña CANAL 2 de `T-GA` arranca sin que se mueva tu foco. Si sale con el código 4 (viva, pero sin enchufe), tu versión de Claude Code no abre enchufes: se le escribe por su bandeja o en su panel (capítulo 06, pasos 3 y 9).
5. **Quién mira.** Con la ventana abierta, desde otra terminal: `quien-mira; echo $?`. Da los paneles que se ven en sus dos mitades (por ejemplo `T-CO:terminal_N`) y `0`. Cualquier terminal enganchada a una sesión de grupo, también cada mitad de la ventana, cuenta como que la miras. Sin nadie enganchado, sale vacío con `0`. Con `3` («no se sabe») no se teclea ni se marca nada: es lo seguro.
6. **Leído.** Deja una conversación en 🟢, entra en su pestaña y sal: pasa a 🔵. Hace falta que corra `marcas-foco.sh` (capítulo 06, paso 6; como servicio, capítulo 13).
7. **Repartir.** Pide al AGENTE PRINCIPAL: *Encarga a CANAL 2 que escriba en su memoria una nota de prueba y tráeme su parte*. Él deja el encargo en la bandeja de CANAL 2, lo despierta y, al acabar, te resume el parte (capítulo 06). Así trabajarás a diario.

Si algo falla:

| Lo que ves | Qué pasa | Qué hacer |
|---|---|---|
| `Falta …: no arranco nada` | Falta una tabla, un plano o una pieza. | Mira el nombre que dice y vuelve a su paso. |
| `faltan piezas de la ventana` y te engancha a `T-CO` | Falta el árbol (`arbol.wasm`), `config-pant1.kdl` o `pant2.kdl`. | Paso 2 y paso 5. |
| La fila de grupos o la columna del árbol enseñan «Allow? (y/n)» o salen vacías | Falta contestar a sus permisos. | Clic en cada pregunta y `y` (paso 8). |
| No sale ningún punto | Los hooks no están o no corren. | Paso 7; y que aceptaste la confianza en la carpeta (paso 8). |
| `tarea-abierta` sale con 3 | No se lanzó desde el panel de una conversación de una sesión de grupo. | Pídeselo a la conversación, no a una terminal suelta. |
| `te-necesito` sale con 4 | No existe `~/agentes/decisiones/ordenes/`. | Paso 3. |
| `quien-mira` da siempre 3 | La sesión testigo no existe. | Arranca `T-CO` (paso 8) o fija `QM_CANARIO`. |

---

## Sin agente principal (alternativa)

- Funciona igual, pero hablas tú con cada conversación (o con la cabeza de cada grupo, si la tiene).
- Paso 3: no crees `coordinacion/coordinador`, y en el `CLAUDE.md` global quita su línea y la sección «La palabra del usuario por el agente principal».
- Paso 4: sin las filas `CO`. `grupos.tsv` solo con `GA`, y `areas.tsv` empieza en CANAL 1: él recibe los avisos y `T-GA` es la testigo.
- Pasos 8 y 9: la ventana enseña GRUPO A en sus dos mitades (cada una puede estar en su pestaña), y las pruebas se piden a CANAL 1.
- Puedes añadir el agente principal cuando quieras: su grupo, el primero en las tablas, generar y reabrir (capítulo 05, paso 5).

---

## Y después

1. Úsalo una semana así. Ajusta los `CLAUDE.md` con lo que veas.
2. Añade canales e hilos de uno en uno: una fila en `areas.tsv`, generar y reabrir el grupo (capítulo 05, paso 5).
3. La línea de estado y los frenos (capítulo 11).
4. Con dos o tres grupos: el panel de decisiones (capítulo 07), que el agente principal ordena (capítulo 04).
5. Lo demás, cuando lo necesites: CONTROL (08), avisos y Telegram (12), servicios (13).
