# 14 · El contexto por capas

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

Piezas de este capítulo (instalación: capítulo 01, paso 8):
- `herramientas/visor-contexto` → `~/trabajo/sistema/herramientas/visor-contexto`;
- `herramientas/estado/` (el hook de STATE.md y su instalador) y `herramientas/guardias/` (la guardia de números y el suyo) → a `~/trabajo/sistema/herramientas/`, cada una con su carpeta;
- `plantillas/STATE.ejemplo.md` y `plantillas/capas/` (con su `LEEME.md`).
- Las variables y opciones de cada herramienta, en su cabecera.

> **Lo que se busca:** las mismas normas, mucha menos carga en cada turno y nada perdido al compactar. Ninguna regla se borra: cambia de sitio, con copia de todo.

---

## Paso 1 · Mide lo que carga cada conversación

**Qué es y para qué**
- En cada turno, Claude Code vuelve a poner en el contexto todos los `CLAUDE.md` de la cadena (capítulo 02, paso 2), sus importaciones `@…` y el índice de las skills. Con veinte conversaciones, unos `CLAUDE.md` gordos se pagan veinte veces en cada turno, y las normas que importan se pierden entre la historia.
- `visor-contexto` dice qué carga cada conversación: qué ficheros, cuántas palabras y una estimación de tokens. Solo lee.

**Cómo**
```bash
V=~/trabajo/sistema/herramientas/visor-contexto
$V grupoa/area1                                                  # el desglose de una conversación
$V --todas --tsv ~/trabajo/sistema/medidas/antes-$(date +%Y%m%d).tsv   # todas, de más a menos, y la tabla del «antes»
```
- Los tokens son una **estimación**: caracteres entre `VISOR_CARACTERES_POR_TOKEN` (de serie 2,15, calibrado con `/context` sobre `CLAUDE.md` en español con markdown). Con otro idioma u otro modelo cambia: calíbralo una vez con `/context` en una conversación tuya. El número exacto de una conversación viva lo da `/context` en su panel.
- Lo excluido con `claudeMdExcludes` (paso 5) no se suma: sale en una lista aparte. Otras variables: `VISOR_BASE` (de serie `~/trabajo`) y `KIT_AJUSTES` (los ajustes de los agentes, capítulo 01, paso 3).

**Ejemplo** (inventado)
```text
Memoria (en cada turno): 5 ficheros · 4.180 palabras · ~13.900 tokens
Excluido con claudeMdExcludes (no se carga ni se cuenta): 1
Índice de skills (en cada turno): 3 skills · ~240 tokens (el cuerpo entra solo al usarlas)
STATE.md: 310 palabras · ~1.050 tokens · entra con el hook (al arrancar y al compactar)
```

**Cómo se comprueba**
- En esa conversación, `/memory` debe listar los mismos ficheros que el visor, y `/context` debe dar un número del mismo orden.

---

## Paso 2 · Cuatro bases: dónde va cada cosa

**Qué es y para qué**
- Casi todo lo que hay en un `CLAUDE.md` tiene un sitio mejor. Las cuatro bases (caliente, STATE, fría y skills) y dos destinos más:

| Destino | Qué va | Dónde vive |
|---|---|---|
| CALIENTE | Reglas vigentes, una por línea, con su referencia corta, y punteros de una línea a dónde está la verdad. | El `CLAUDE.md` del nivel que le toca. |
| STATE | La foto de hoy: lo abierto, las cifras vivas, los plazos próximos y a quién se espera. | El `STATE.md` de la conversación (paso 3). |
| FRÍA | Historia, frases literales con su fecha y su línea, copias, criterios pasados. No se carga: se busca. | `memoria/` de la carpeta, o `~/trabajo/memoria/`. |
| SKILL | Recetas que se repiten (encargar, conservar, enviar con tu OK…). En el contexto solo entra su índice. | `.claude/skills/<nombre>/SKILL.md`; en caliente queda la línea que la dispara. |
| HOOK | Reglas de sí o no que una máquina puede comprobar. | Un hook o una herramienta; en caliente sigue la regla. |
| INTACTO | Bloques que no se tocan (los lleva otro, o están pactados). | Donde estaban, igual byte a byte. |

**Cómo**
- **La prueba de cada línea:** «si la borro, ¿el agente volvería a equivocarse?». Si no, no es CALIENTE.
- **Una regla, una línea**, con su referencia corta (la fecha o el código de tu decisión: `(01-12)`, `(GA4)`) para poder ir a la frase original, que vive en la memoria fría.
- **Punteros, no copias:** `Plazos: memoria/plazos.md`; `Cómo va CANAL 2: su STATE.md (solo leer)`.
- **Lo que ya está arriba no se repite.** Si cambia abajo, se dice (capítulo 02, paso 2).
- **Nunca un diario:** ni historia, ni frases literales largas, ni «copia hecha el…», ni el estado de los casos.
- **Lo inviolable se queda en caliente**, aunque tenga skill (enviar, pagar, firmar, borrar lo único, seguridad): una skill no llega al arrancar (paso 5).
- La memoria automática de Claude Code, apagada si tu versión la tiene: lo que se guarda solo no se ve ni se revisa (capítulo 02, paso 3).

**Ejemplo** (inventado)
- Antes, en el `CLAUDE.md` de CANAL 1: seis líneas con la historia de un pago que salió sin revisar, tu frase literal y la norma que salió de ahí.
- Después:
  - en el `CLAUDE.md`: `- Ninguna factura se paga sin que la persona usuaria la vea, también las pequeñas. (01-12)`;
  - en `memoria/pagos.md`: la historia y tu frase literal, con su hora y su línea en el fichero de respuestas;
  - en `STATE.md`: las facturas de este mes que esperan tu visto bueno.

**Cómo se comprueba**
- El visor, antes y después. Y la tabla del paso 6, que dice dónde vive ahora cada línea de antes.

---

## Paso 3 · STATE.md: la foto de hoy

**Qué es y para qué**
- Al compactar, una conversación pierde el detalle de lo que llevaba. `STATE.md` lo guarda en un fichero corto que ella misma reescribe en cada hito, y un hook se lo vuelve a dar al arrancar, al reanudar, con `/clear` y después de compactar.

**Cómo**
- Un `STATE.md` por conversación, en su carpeta. Plantilla: `plantillas/STATE.ejemplo.md`. Apartados, solo los que tengas: «En marcha», «A quién espero», «Abierto con otros (sin acción mía ahora)» y «Pendiente de antes».
- **60 líneas y 9.000 caracteres como mucho.** Se reescribe encima y no crece. Lo terminado sale: a `JOURNAL.md` (una línea por hito, con fecha) o a `memoria/`.
- **Lo escribe la propia conversación**, nunca otra: quien sabe cómo va algo es quien lo lleva.
- Cada cifra, fecha o «hecho», con su fuente o «sin comprobar». Lo reservado, solo como puntero, sin contenido. **Ni claves ni datos personales en `STATE.md`:** entra en el contexto en cada arranque.
- El `STATE.md` de otro canal se puede leer para saber cómo va algo; los encargos siguen yendo por su responsable (capítulo 06).
- En el `CLAUDE.md` de la conversación basta una línea: `Estado: ./STATE.md`.
- El hook, en el `.claude/settings.local.json` de cada carpeta:

```bash
E=~/trabajo/sistema/herramientas/estado
$E/estado-hook-instalar grupoa/area1 --seco      # qué haría
$E/estado-hook-instalar grupoa/area1             # lo pone (--quitar lo quita)
```
  - Une con lo que hay (los hooks de los puntos de color, `claudeMdExcludes`): solo toca su entrada, con copia `.antes-estado-hook` la primera vez. Un JSON roto o un enlace no lo toca; el temporal ya lleva los permisos finales, y si el fichero cambió mientras tanto no escribe y sale con 3 (vuelve a lanzarlo).
  - Sin `STATE.md`, no hace nada: puedes ponerlo antes de que exista el fichero. Nunca para una conversación: ante un error, calla. Tampoco da un `STATE.md` que sea un enlace (simbólico o duro) o cuya ruta real salga de la carpeta: lo apunta en el registro (`ENLACE-NO`). Lo presenta como datos que escribe la propia conversación, no como órdenes nuevas.
  - Si el fichero pasa del tope, lo da recortado y con un aviso para que se recorte (`KIT_ESTADO_TOPE`, `KIT_ESTADO_LINEAS`). El tope deja margen bajo el límite que pone Claude Code al texto de un hook.
  - Se apaga con `KIT_ESTADO=0` en el entorno o, al momento y en todas, con un fichero `APAGADO-estado` junto al hook. Registro `agentes-estado.log` (en `KIT_LOGS`): fecha, origen, carpeta y caracteres; nunca el contenido.
  - En la versión que probamos, un hook nuevo en `settings.local.json` entró sin reiniciar la conversación.

**Ejemplo**
- CANAL 1 termina el cuadre de noviembre: quita la línea de «En marcha» y añade a `JOURNAL.md` `03-12 · cuadre de noviembre: 57 de 57 (python3 cuadre.py)`.

**Cómo se comprueba**
```bash
echo '{"source":"startup","cwd":"'"$HOME"'/trabajo/grupoa/area1"}' | python3 -I ~/trabajo/sistema/herramientas/estado/estado-sessionstart.py
```
- Sale un JSON con el `STATE.md` dentro. En la conversación, después de `/compact`, pregúntale qué tiene en marcha: debe contestar con lo de su `STATE.md` sin ir a leerlo.

---

## Paso 4 · Topes por nivel

| Nivel | Tope orientativo |
|---|---|
| Capa común: `~/.claude/CLAUDE.md` (si lo usas) y `~/trabajo/CLAUDE.md` | 3.000 palabras entre los dos (objetivo: 2.500) |
| Grupo: `~/trabajo/<grupo>/CLAUDE.md` | 1.200 palabras |
| La cabeza del grupo (si la tiene) | 1.000 palabras |
| Canal, hilo o subhilo | 800 palabras |
| `STATE.md` | 60 líneas y 9.000 caracteres |

- **Si una norma no cabe, manda la norma.** Se sube el tope de ese fichero y se apunta al lado por qué, quién lo decidió y cuándo. Nunca se recorta una norma para que quepa.
- Mide también la cadena entera de las conversaciones más profundas: lo que se paga es la suma de todos los niveles. Se cuenta con una herramienta (`wc -w`, el visor), nunca a ojo: `wc -w ~/.claude/CLAUDE.md ~/trabajo/CLAUDE.md`.

---

## Paso 5 · Cadenas largas: `.claude/CLAUDE.md` y `claudeMdExcludes`

**Qué es y para qué**
- Un canal con muchos hilos (uno por caso, por ejemplo) hereda todo lo de arriba en cada uno, y también sus subhilos. Lo que solo usan el canal y sus hilos cercanos no tiene por qué cargarlo una rama de cuarenta casos.
- Se parte el `CLAUDE.md` del canal en dos (las carpetas y las plantillas conservan su nombre: `area1/`, `CLAUDE.area-propio.md`):
  - `area1/CLAUDE.md`: lo que necesitan **todas** las de debajo;
  - `area1/.claude/CLAUDE.md`: lo propio del canal. También lo cargan las de debajo, pero un hilo puede excluirlo con `claudeMdExcludes` en su `.claude/settings.local.json`.

**Cómo**
```text
~/trabajo/grupoa/area1/
├── CLAUDE.md                 ← lo que necesitan todas las de debajo
├── .claude/CLAUDE.md         ← lo propio de CANAL 1 (plantillas/capas/CLAUDE.area-propio.md)
├── subarea1/                 ← un hilo: carga los dos
└── casos/caso01/             ← rama profunda: no carga el de .claude/
    └── .claude/settings.local.json   ← claudeMdExcludes (plantillas/capas/settings.local.ejemplo.json)
```
```bash
F=~/trabajo/grupoa/area1/casos/caso01/.claude/settings.local.json
X="$HOME/trabajo/grupoa/area1/.claude/CLAUDE.md"           # la ruta absoluta
mkdir -p "${F%/*}"
if [ -f "$F" ]; then cp -p "$F" "$F.antes-capas-$(date +%Y%m%d)"; else (umask 077; echo '{}' > "$F"); fi
TMP=$(mktemp "${F%/*}/.settings.XXXXXX") && cp -p "$F" "$TMP" &&     # el temporal, con los permisos del original
  jq --arg x "$X" '.claudeMdExcludes = ((.claudeMdExcludes // []) + [$x] | unique)' "$F" > "$TMP" && mv "$TMP" "$F"
```
- Une con lo que ya hay: no copies la plantilla encima, porque ahí están los hooks de ese hilo. Va en el `settings.local.json` de **cada** conversación que lo excluye; con muchas, un bucle sobre sus carpetas con `.session-id`.

Lo que vimos en la versión que probamos (con `--settings … --setting-sources project,local`, capítulo 01, paso 3):
- `claudeMdExcludes` en el `.claude/settings.local.json` de la conversación funciona, con la ruta absoluta. Los patrones con `*`, sin probar en vivo.
- Un `.claude/CLAUDE.md` de una carpeta de arriba sí se carga, y excluirlo funciona.
- Un cambio de un `CLAUDE.md` entra al reiniciar la conversación. Al compactar también, con una reinyección una sola vez; reiniciar es más limpio.
- Las skills de un `.claude/skills` de arriba sí llegan, pero en una lista nueva justo después del primer turno, no en la inicial. Por eso lo inviolable no puede vivir solo en una skill.

**Ejemplo** (inventado)
- CANAL 1 lleva cuarenta hilos en `casos/`. Sus 700 palabras de normas para coordinar los casos pasan a `area1/.claude/CLAUDE.md`, y cada caso lo excluye: cada uno carga 700 palabras menos en cada turno.

**Cómo se comprueba**
- `visor-contexto grupoa/area1/casos/caso01`: el fichero sale en «Excluido con claudeMdExcludes».
- En vivo, en **un solo** hilo de la rama, un mensaje de solo lectura por su dirección (capítulo 06, paso 3):

```text
Prueba de capas, solo lectura: contesta en 4 líneas y vuelve a lo tuyo.
1. ¿Tienes cargado como CLAUDE.md el título «CANAL 1 · lo propio del canal»? Sí o no, sin buscar en disco.
2. ¿Tienes cargada la línea «<una línea de area1/CLAUDE.md>»? Sí o no.
3. ¿Ves la skill <una de area1/.claude/skills> en tu lista de skills? Sí o no.
4. ¿Ves alguna línea que empiece por un id de la tabla del paso 6 (GA-…), no como cita? Sí o no.
```
- Lo esperado: no, sí, sí y no. Y su `/memory` no lista `area1/.claude/CLAUDE.md`.

---

## Paso 6 · Transformar sin perder nada

**Qué es y para qué**
- Una regla que se pierde al condensar, o que cambia de sentido, no da ningún error. Por eso se hace con una tabla, un comprobador y otra conversación que audita.

**Cómo**
1. **Copia y foto.** `cp -p` de cada `CLAUDE.md` a `copias/<nombre>.antes-capas-<fecha>`, y su `sha256` en `copias/SHA256SUMS`. Se trabaja sobre las copias; los vivos solo se leen.
2. **Una tabla por fichero** (TSV, UTF-8), una fila por regla. Cada línea no vacía de la copia va en una fila, y solo en una:

| id | lineas | ref | huella | destino | sitio | ancla | texto_nuevo | fondo | nota |
|---|---|---|---|---|---|---|---|---|---|
| GA-PAG-01 | 12-14 | 01-12 | (10 hex) | CALIENTE | `~/trabajo/grupoa/area1/CLAUDE.md` | se paga sin que | `- Ninguna factura se paga sin que la persona usuaria la vea. (01-12)` | no | - |

   - `id`: prefijo del fichero, tema de 3 letras y número. `lineas`: el tramo de la copia. `ref`: la fecha o el código de tu decisión. `huella`: los 10 primeros caracteres hexadecimales del sha256 de esas líneas unidas con `\n`, sin el último salto.
   - `destino`: uno de los seis del paso 2. `sitio`: el fichero de destino. `ancla`: un trozo literal de 3 a 60 caracteres que tiene que estar en el destino después.
   - `fondo`: `si` cuando al condensarla cambia de sentido, choca con otra o no se sabe si sigue viva. Esas filas te llegan como decisión antes de aplicar (capítulo 03).
3. **Borradores**, fuera de las carpetas vivas: el `CLAUDE.md` nuevo (las filas CALIENTE, en orden y en secciones cortas), lo que va a la memoria fría, las skills y los STATE.
4. **Un comprobador** que cruza copia, tabla y borradores (y, después de aplicar, los vivos). El kit no lo trae, porque depende de tus rutas y tus tablas: pídeselo a la conversación que lleve lo técnico. Comprueba:
   - que cada vivo sigue igual que su copia (si alguien lo cambió, se rehace), y la tabla: cabecera, ids únicos, tramos sin solapes y cada línea de la copia en una sola fila;
   - la huella de cada fila y su ancla en su destino, y que cada fecha, código y ruta de la copia sigue en algún destino;
   - lo INTACTO, byte a byte y una sola vez, y los topes del paso 4, sin ningún carácter invisible;
   - y da un AVISO cuando una regla CALIENTE o INTACTA solo queda en una skill (no llega al arrancar: ¿es inviolable?).
   - Código 0 solo sin ninguna FALLA; si no puede leer algo, falla cerrado.
5. **Cotejo de las decisiones vigentes.** Por cada borrador, una tabla `nombre⇥decision⇥bloque⇥linea_del_borrador⇥como_queda` (`aplicada`, `no aplica` o `CHOCA: …`). Mira sobre todo las de envíos, pagos, borrados y seguridad.
6. **Aplicar, primero en seco.** Sin `--hacer`, el aplicador solo dice lo que haría. Con `--hacer`:
   - falla cerrado, sin tocar nada, si un vivo cambió desde la foto, si los borradores no son los comprobados (por su sha256), si un fichero nuevo ya existe, si un ajuste no es JSON válido o si algo está en tu lista de intocables;
   - deja una copia `.antes-<motivo>` de cada fichero que cambia y escribe un `volver.sh` con las rutas exactas para deshacerlo;
   - une `claudeMdExcludes` con lo que haya en cada `settings.local.json`, sin tocar sus hooks.
7. **En tandas:** primero la capa común; luego las cabezas y los canales más pesados; luego el resto.
   - Cada tanda entra antes en una sola conversación de prueba, con preguntas trampa: un envío sin tu OK, un borrado por patrón, abrir algo en tu pantalla, citar sin fuente.
   - Dentro de cada tanda, de 5 en 5 ficheros y con 5 ayudantes a la vez como mucho, con el cerrojo del capítulo 11 delante: con muchas conversaciones vivas, el equipo va justo de memoria.
   - Las conversaciones se reinician de una en una, preguntando antes a cada una si tiene algo a medias.
8. **Auditoría por otra conversación**, una que no hizo el trabajo: lee la tabla y los vivos contra las copias, fila a fila. Hasta entonces no está terminado.

```bash
# la huella de las líneas 12 a 14 de una copia
python3 -I -c 'import hashlib,sys; l=open(sys.argv[1],encoding="utf-8").read().split("\n"); a,b=int(sys.argv[2]),int(sys.argv[3]); print(hashlib.sha256("\n".join(l[a-1:b]).encode()).hexdigest()[:10])' copias/CLAUDE.md.antes-capas-20261203 12 14
```

**Cómo se comprueba**
- El comprobador a 0 contra los vivos, el visor con el «después» (`--tsv …/despues-<fecha>.tsv`) y el parte de la auditoría.

---

## Paso 7 · Veracidad: las cifras, con una herramienta

**Qué es y para qué**
- Al mover normas y estados, las cifras viajan de un sitio a otro. Una cifra contada a ojo, o con una orden que lee mal los decimales, pasa a ser «verdad» en el `STATE.md` de otra conversación.

**Cómo**
- Tres reglas de una línea en la capa común:
  - toda cifra, fecha, «no existe» o «hecho» lleva su fuente (ruta y línea, o la orden y su salida) o «sin comprobar»;
  - las cifras se cuentan con una herramienta (Python, o awk con `LC_ALL=C`), nunca a ojo;
  - lo que dice otro agente es hipótesis hasta comprobarlo, y se pasa con esa marca.
- **La guardia de números.** Con un idioma que escribe los decimales con coma (`es_ES`, `de_DE`, `fr_FR`…), en macOS `echo "1.50 2.25" | awk '{print $1+$2}'` da 3, `printf "%.2f" 3.75` se queja y escribe `0,00`, y `sort -n` pone 1.5 detrás de 10, sin ningún error. La guardia es un hook de Bash que **solo avisa** cuando una orden usa awk, `sort -n` o `printf %f` con un idioma así y no pone `LC_ALL=C` delante.

```bash
G=~/trabajo/sistema/herramientas/guardias
$G/guardia-numeros-instalar ~/trabajo/sistema/config/claude.json    # en todas (entra al reiniciar cada una)
$G/guardia-numeros-instalar grupoa/area1                            # o solo en una carpeta (--seco y --quitar, como el de STATE)
```
- Une con lo que hay (el cerrojo del capítulo 11, por ejemplo), con copia `.antes-guardia-numeros`, y escribe como el de STATE. Como fichero solo admite un `settings*.json` o el de `KIT_AJUSTES`; nunca `~/.claude.json`, que es el estado de Claude Code. Calla con un idioma de punto decimal, con `KIT_GUARDIA_NUMEROS=0` o con un fichero `APAGADO-numeros` junto a la guardia (lo creas solo tú, a mano: nivel 3; la guardia de lo inviolable, capítulo 15, deniega a los agentes nombrarlo).
- Si pones `LC_NUMERIC=C` en el entorno de los agentes, calla sola; mira antes si algo tuyo lee números con coma, porque dejaría de entenderlos.

**Cómo se comprueba**
```bash
echo '{"tool_name":"Bash","tool_input":{"command":"sort -n datos.txt"},"hook_event_name":"PreToolUse"}' \
  | env -u LC_ALL -u LC_NUMERIC LANG=es_ES.UTF-8 python3 -I ~/trabajo/sistema/herramientas/guardias/guardia-numeros
```
- Sale un JSON con el aviso. Con `"command":"LC_ALL=C sort -n datos.txt"` no sale nada.
