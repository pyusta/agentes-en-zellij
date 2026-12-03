# 00b · Inicio rápido: un solo grupo

Con este capítulo montas en una tarde **un grupo con tres conversaciones**. Es el camino más corto para ver el sistema funcionando. El resto de la guía explica cada pieza con calma y cómo crecer.

Al final tendrás:
- una sesión de zellij, `T-GA`, con tres pestañas: ÁREA 1 (abierta), └ SUBÁREA 1 y ÁREA 2 (pausadas);
- un punto de color en cada pestaña;
- `tarea-abierta`, `te-necesito` y `despertar` funcionando.

El grupo del ejemplo es GRUPO A (clave `GA`), con las carpetas `~/trabajo/grupoa/…`. Pon tus nombres desde el principio: una clave de 2 a 6 mayúsculas, sin tildes ni cifras, y los rótulos que quieras. Si cambias algo, cámbialo en todos los pasos.

**Lo que NO hace falta para empezar:**

| Pieza | ¿Hace falta ya? | Cuándo añadirla |
|---|---|---|
| Una cabeza del grupo | **No.** Hablas con cada conversación directamente. Si quieres que una coordine el grupo, ponle el nombre que quieras y déjala en la primera fila (paso 4). | Cuando tengas más áreas de las que quieras seguir tú. |
| Un coordinador y la pestaña PANEL | **No.** | Cuando tengas dos o tres grupos (capítulo 07 y, si lo quieres, 04). |
| Un grupo para lo técnico | No. Las herramientas no lo dan por hecho. | Cuando lo técnico pida conversaciones propias. |
| Sesiones de pantalla (`PANT1`, `PANT2`) y el árbol | No. Te enganchas a `T-GA` a mano. | Capítulo 05, paso 6. |
| CONTROL, Telegram, avisos fuera de la pantalla, frenos | No. | Capítulos 08, 11 y 12. |
| Un segundo ordenador | No. | Capítulo 01, paso 5. |

---

## Paso 1 · Requisitos

- macOS o Linux. En WSL (Windows), sin probar: mira el capítulo 13.
- Claude Code instalado y con tu cuenta abierta (lanza `claude` una vez en una terminal y entra).

```bash
for p in zellij claude python3 jq git uuidgen zsh perl bash; do printf '%-8s ' "$p"; command -v "$p" || echo FALTA; done
zellij --version      # 0.45.x
claude --version
```

Ninguna línea debe decir FALTA. Detalle de cada programa: capítulo 01.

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
ln -sf "$S/herramientas/te-necesito" "$S/herramientas/ya-no"       # ya-no es te-necesito con otro nombre
for f in despertar direccion quien-mira caja-vacia tarea-abierta te-necesito ya-no; do ln -sf "$S/herramientas/$f" ~/.local/bin/$f; done
ln -sf "$S/planos/arrancar.sh" ~/.local/bin/trabajo
```

- Si `command -v despertar` no da nada, añade `~/.local/bin` a tu `PATH` (en `~/.zshrc` o `~/.bashrc`) y abre otra terminal.
- Más detalle y las variables de `marcas.conf`: capítulo 01, paso 8.

---

## Paso 3 · Carpetas

```bash
nueva_conversacion() {   # uso: nueva_conversacion grupoa/area1
  local d="$HOME/trabajo/${1:?falta grupo/área}"
  mkdir -p "$d/memoria" "$d/bandeja/entrada" "$d/bandeja/partes"
  [ -f "$d/.session-id" ] || uuidgen | tr 'A-Z' 'a-z' > "$d/.session-id"
  [ -f "$d/memoria/INDICE.md" ] || printf '# Memoria de %s\n\n' "$1" > "$d/memoria/INDICE.md"
  [ -f "$d/CLAUDE.md" ] || printf '# %s\n\n(rellena con plantillas/CLAUDE.area.md)\n' "$1" > "$d/CLAUDE.md"
  echo "lista: $d"
}
for a in area1 area1/subarea1 area2; do nueva_conversacion "grupoa/$a"; done
[ -f ~/trabajo/CLAUDE.md ] || cp -p "$K"/plantillas/CLAUDE.global.md ~/trabajo/CLAUDE.md
[ -f ~/trabajo/grupoa/CLAUDE.md ] || cp -p "$K"/plantillas/CLAUDE.grupo.md ~/trabajo/grupoa/CLAUDE.md
# datos de te-necesito y del panel (solo tuyos) y estado de los puntos
mkdir -p -m 700 ~/agentes
mkdir -p ~/agentes/decisiones/pestanas ~/agentes/decisiones/ordenes ~/agentes/respuestas ~/agentes/envios
mkdir -p ~/.local/state && mkdir -p -m 700 ~/.local/state/agentes-marcas ~/.local/state/agentes-pantallas
```

- Rellena lo que va entre `<>` en los tres niveles de `CLAUDE.md` (capítulo 02). Si no usas coordinador ni cabeza del grupo, quita lo que hable de ellos.
- La subárea vive dentro de la carpeta de su área (`grupoa/area1/subarea1`): hereda también su `CLAUDE.md`.
- El `.session-id` de cada carpeta **no se toca nunca**.

---

## Paso 4 · Las tablas: un grupo, tres áreas

```bash
P=~/trabajo/sistema/planos
printf 'GA\tT-GA\tGRUPO A\n' > "$P/grupos.tsv"
printf 'GA\tgrupoa/area1\tÁREA 1\nGA\tgrupoa/area1/subarea1\t└ SUBÁREA 1\nGA\tgrupoa/area2\tÁREA 2\n' > "$P/areas.tsv"
cat -t "$P/grupos.tsv" "$P/areas.tsv"     # los tabuladores salen como ^I; la Á y el └, como «M-…»: es normal
```

- Columnas separadas por **tabuladores**, sin cabecera ni comentarios.
- Una subárea lleva `└ ` (o `├ `) delante de su rótulo y va justo después de su área: así se dibuja el árbol.
- Qué arranca abierto: la primera fila de cada grupo; las demás, pausadas. Para otra cosa (ninguna abierta, o varias), una 4.ª columna opcional, `abierta` o `pausada` (capítulo 05, paso 3).
- Ningún rótulo es especial. Dos cosas salen solas del orden de las filas:
  - quién recibe los avisos del sistema (por ejemplo, una tarea abierta olvidada): la carpeta de la primera fila de `areas.tsv`, aquí `grupoa/area1` (o la que digas en `KIT_RESPONSABLE`);
  - la sesión «testigo» de `quien-mira`: la primera de `grupos.tsv`, aquí `T-GA` (o la que digas en `QM_CANARIO`).

---

## Paso 5 · Generar el plano

```bash
python3 -I ~/trabajo/sistema/planos/generar.py --seco     # enseña lo que haría, sin escribir nada
python3 -I ~/trabajo/sistema/planos/generar.py            # escribe in-GA.kdl en la carpeta de planos
grep -c 'tab name=' ~/trabajo/sistema/planos/in-GA.kdl    # 3
```

- Sale `in-GA.kdl`: una pestaña por conversación, cada una con el UUID de su `.session-id`.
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
trabajo          # «T-GA: creada», y te engancha a ella
```

- Sin las piezas de pantalla (capítulo 05, paso 6), el arranque avisa de que faltan y hace el arranque mínimo: crea solo las sesiones de grupo y te engancha a la primera de `grupos.tsv`. Es lo que quieres ahora.
- `trabajo --fondo` solo crea, sin engancharte. Para volver luego: `zellij attach T-GA`.
- Teclas (capítulo 05, paso 9): Alt ← / Alt → cambian de pestaña; Alt g y después d te sacan sin cerrar nada. En macOS, el terminal tiene que mandar la tecla Opción como Alt («Option como Meta» o «Esc+»).
- La primera vez, en la pestaña ÁREA 1:
  1. Claude Code pregunta si confías en la carpeta y avisa de que tiene **hooks** (los de los puntos). Léelo y elige el **sí**. En alguna versión la opción marcada es la del no («No, exit»): muévete con las flechas. Si dices que no, los hooks no corren y no habrá puntos.
  2. Puede salir un momento `No conversation found with session ID`. **Es normal:** `--resume` no la encuentra porque aún no existe, y la crea `--session-id`.
  3. Mira en qué modo de permisos está: lo dice la línea de abajo, y Shift+Tab los recorre. El modo con que arranca depende de tu versión de Claude Code y de tus ajustes.
- En las versiones recientes, si aceptas la confianza una vez en una carpeta de arriba (por ejemplo, lanzando `claude` en `~/trabajo`), las de debajo ya no preguntan. Compruébalo con la tuya.

---

## Paso 9 · Comprobar

1. **Puntos.** Escribe algo en ÁREA 1. Su pestaña pasa a 🟡 mientras trabaja y a 🟢 al acabar.
2. **Tarea abierta.** Pide a ÁREA 1: *Ejecuta `tarea-abierta on --motivo "prueba"` y después `tarea-abierta estado`*. Al acabar el turno, sigue en 🟡. Luego: *Ejecuta `tarea-abierta off`*. Pasa a 🟢.
3. **Te necesito.** Pide a ÁREA 1: *Ejecuta `te-necesito --nuevo "prueba" --grupo GA --limite "31-12 12:00"` y después `te-necesito --lista`*. Sale el aviso con su id (`TN-…`). Luego, `ya-no` con ese id.
4. **Despertar.** Desde ÁREA 1 (o desde una terminal): `despertar grupoa/area2`. La pestaña ÁREA 2 arranca sin que se mueva tu foco. Si sale con el código 4 (viva, pero sin enchufe), tu versión de Claude Code no abre enchufes: se le escribe por su bandeja o en su panel (capítulo 06, pasos 3 y 9).
5. **Quién mira.** Con tu terminal enganchada a `T-GA`, desde otra terminal: `quien-mira; echo $?`. Da `T-GA:terminal_N` (el panel que miras) y `0`. Cualquier terminal enganchada a una sesión de grupo cuenta como que la miras. Sin nadie enganchado, sale vacío con `0`. Con `3` («no se sabe») no se teclea ni se marca nada: es lo seguro.
6. **Leído.** Deja una conversación en 🟢, entra en su pestaña y sal: pasa a 🔵. Hace falta que corra `marcas-foco.sh` (capítulo 06, paso 6; como servicio, capítulo 13).

Si algo falla:

| Lo que ves | Qué pasa | Qué hacer |
|---|---|---|
| `Falta …: no arranco nada` | Falta una tabla, un plano o una pieza. | Mira el nombre que dice y vuelve a su paso. |
| No sale ningún punto | Los hooks no están o no corren. | Paso 7; y que aceptaste la confianza en la carpeta (paso 8). |
| `tarea-abierta` sale con 3 | No se lanzó desde el panel de una conversación de una sesión de grupo. | Pídeselo a la conversación, no a una terminal suelta. |
| `te-necesito` sale con 4 | No existe `~/agentes/decisiones/ordenes/`. | Paso 3. |
| `quien-mira` da siempre 3 | La sesión testigo no existe. | Arranca `T-GA` (paso 8) o fija `QM_CANARIO`. |

---

## Y después

1. Úsalo una semana así. Ajusta los `CLAUDE.md` con lo que veas.
2. Añade áreas de una en una: una fila en `areas.tsv`, generar y reabrir el grupo (capítulo 05, paso 5).
3. La línea de estado y los frenos (capítulo 11).
4. Con dos o tres grupos: el panel (capítulo 07) y, si te cuesta seguirlos, un coordinador (capítulo 04).
5. Lo demás, cuando lo necesites: CONTROL (08), avisos y Telegram (12), servicios (13).
