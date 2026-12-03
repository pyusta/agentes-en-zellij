# 07 · El panel de decisiones (PANEL)

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

> **En el kit, el panel completo está descrito; su código llegará en próximas versiones.** Lo mismo `conversar-caso` (paso 6) y `pagina-decision` (paso 7). Lo que sí trae el repositorio y usa el panel: `te-necesito` y `ya-no` (capítulo 06) y `panel-minimo`, el bucle de su pestaña (paso 1). Para empezar ya, el paso 8 tiene un panel mínimo de unas 120 líneas.
>
> **Con un solo grupo no hace falta** (capítulo 00b): las decisiones te las pide en el chat tu agente principal (o, sin él, la cabeza del grupo o el canal que las necesita). El panel compensa cuando tienes dos o tres grupos, con agente principal o sin él.

---

## Paso 1 · Qué es

**Qué es y para qué**
- Una pestaña, PANEL, en la sesión del grupo que elijas (`T-GA` en los ejemplos), detrás de su primera pestaña. Con agente principal (capítulo 04, la forma recomendada), lo natural es ponerla en su grupo.
- Enseña **solo lo que te necesita a ti**: decisiones, envíos que esperan tu OK y avisos de «te necesito».
- Eliges opciones, las juntas en un lote y el lote queda escrito en tu fichero de respuestas.
- **El panel no envía nada a nadie.** Solo enseña y apunta. Quien envía es el canal, con el OK apuntado (capítulo 03).
- **Nada teclea en la pestaña PANEL:** ni un agente, ni `despertar`, ni el puente de Telegram, ni otra herramienta. El panel apunta como tuyo todo lo que le llega por tu teclado, así que una sola orden `write-chars` con un Intro en esa pestaña escribiría una respuesta falsa en tu nombre.
  - Con el panel en la misma sesión de zellij que los agentes, eso solo lo frenan las normas (que lo digan el `CLAUDE.md` global y el de cada grupo).
  - **La defensa fuerte:** el panel en una sesión o una ventana que los agentes no controlen. Por ejemplo, con otro usuario del sistema, dueño del fichero de respuestas (capítulo 04, paso 2), y en su propia sesión de zellij o su propia ventana de terminal: los agentes no ven su enchufe y no pueden teclear en ella. Si lo montas así, la pestaña PANEL del plano sobra (no pidas `--panel`).

**Cómo**
- Ficheros que lee:

| Fichero | Qué es | Quién lo escribe |
|---|---|---|
| `~/agentes/decisiones/pestanas/<G>.json` | Las decisiones de un grupo: `<G>` es su clave de `grupos.tsv` (`GA`, `GB`…). | Solo **quien lleva ese fichero**, una sola conversación: la cabeza del grupo, si la tiene; si no, la que tú elijas (por ejemplo, la primera fila del grupo en `areas.tsv`). Los demás canales e hilos le piden que suba su tarjeta. |
| `~/agentes/decisiones/ordenes/<G>.json` | Las órdenes (encargos en marcha) de un grupo, con código `O<G><n>` (`OGA13`). | Solo quien lleva el fichero de decisiones de ese grupo. |
| `~/agentes/decisiones/ordenes/te-necesito.jsonl` | Avisos de agentes parados esperándote. | Cualquier agente, con `te-necesito` (capítulo 06). |
| `~/agentes/respuestas/respuestas.txt` | Lo que contestas tú. | **Solo el panel**, añadiendo líneas en cadena (capítulo 04). Ningún agente. |

- `~/agentes` es el valor por defecto de `KIT_DIR`; si lo cambias, cámbialo para todos.
- El programa del panel va en `~/trabajo/sistema/herramientas/panel` (descrito; el código llegará en próximas versiones; mientras, el del paso 8).
- La pestaña va justo detrás de la primera pestaña del grupo que digas: `generar.py --panel GA` (en `T-GA`, detrás de CANAL 1). **`--panel` no se guarda:** repítelo cada vez que regeneres; el generador avisa si un plano la llevaba y no la pides (capítulo 05, paso 3). No es una conversación: `hooks-al-dia.sh` no la cuenta.
- La pestaña no lanza el panel directamente, sino `panel-minimo`, un bucle que lo vuelve a arrancar:
  - si cierras el panel (Ctrl+C, o su propia salida) o se cae, vuelve a salir a los 2 segundos (`PANEL_PAUSA`);
  - durante esa pausa, Intro lo vuelve a arrancar ya, y `q` **sale del bucle**: la pestaña queda cerrada hasta que pulses Intro en ella o reabras el grupo;
  - sin argumentos lanza `~/trabajo/sistema/herramientas/panel`; otro programa, como argumento o con `PANEL_PROGRAMA`.

```kdl
    tab name="PANEL" {
        pane name="PANEL" cwd="/RUTA/DE/INICIO/trabajo" command="bash" {
            args "/RUTA/DE/INICIO/trabajo/sistema/herramientas/panel-minimo"
        }
    }
```

- Al abrirse, el panel enseña las últimas líneas del fichero de respuestas: si no reconoces alguna como tuya, se para todo (capítulo 04, paso 2).
- Y se apunta cuántas líneas tiene y la huella de la última. Justo antes de apuntar el lote lo vuelve a mirar: si entró algo mientras decidías, te lo enseña y no apunta nada (paso 8). Si no, su línea nueva daría por buena una que no has visto.
- Todo lo que pinta pasa antes por un filtro que quita los caracteres de control e invisibles: una secuencia escondida en un correo podría tapar parte de lo que se aprueba o esconder instrucciones (paso 5).

**Ejemplo**
- Entras en `T-GA`, pestaña PANEL, y ves: tu última respuesta, 1 aviso en verde, 3 decisiones de GRUPO A y 2 de GRUPO B.

**Cómo se comprueba**
- Cierra el programa del panel a propósito (Ctrl+C): vuelve a salir en 2 segundos y la pestaña no queda «exited».

---

## Paso 2 · Pestañas dentro del panel

**Qué es y para qué**
- Que veas de quién viene cada decisión y puedas ir grupo por grupo.

**Cómo**
- Arriba, siempre, **TE NECESITAN** (en verde): los avisos abiertos.
- Una pestaña por grupo (`GA`, `GB`…, las claves de `grupos.tsv`), y una más, «Todo», con todas por urgencia.
- Las órdenes en marcha de cada grupo, aparte de las decisiones: las ves, pero no tienes que contestarlas.
- Dentro de cada fichero, el orden es el orden en pantalla: lo urgente, primero.
- Los códigos **no se reutilizan**: una decisión contestada conserva su código; las nuevas siguen numerando.

**Ejemplo**
```text
 TE NECESITAN (1) │ Todo (5) │ GA (3) │ GB (2)
```

**Cómo se comprueba**
- La suma de las pestañas de grupo es igual a la de «Todo».

---

## Paso 3 · Las tarjetas

**Qué es y para qué**
- Cada decisión es una tarjeta con todo lo necesario para decidir **sin salir del panel**.

**Cómo**
- Formato: `plantillas/decision.ejemplo.json`.

| Campo | Obligatorio | Qué lleva |
|---|---|---|
| `codigo` | sí | La clave del grupo y un número: `GA4`. Una línea. |
| `titulo` | sí | Pocas palabras, en una línea. |
| `que_se_decide` | sí | Una o dos líneas: el hecho y por qué importa. |
| `explicacion` | sí | 60 palabras como mucho. Frases cortas, un párrafo por idea (`\n\n` entre párrafos). |
| `opciones` | sí | Al menos dos: `letra` (una minúscula de la `a` a la `z`, sin repetir en la tarjeta), `texto` (una línea), `recomendada` (una sola `true`) y `porque` en la recomendada (una línea). |
| `en_contra` | sí | El mejor argumento contra la ★. |
| `plazo` | sí | Para cuándo, en una línea. |
| `textos` | si hay envío | Lo que saldría, **entero**: cada elemento es exactamente `{titulo, para, texto}` (`para`, el destinatario; `titulo` y `para`, en una línea). No tienes que buscar nada fuera, y tu OK cubre el texto **y** a quién va. |
| `fuente` | recomendable | Dónde está el detalle (ruta corta o parte). |
| `respuesta` | — | `null` mientras está abierta; luego, tu frase. |

- **Solo decisiones que te necesitan a ti.** Lo operativo lo deciden el canal o la cabeza del grupo, y no entra. Nada de «para que lo sepas».
- **Lo corto, en una sola línea:** `codigo`, `titulo` y `plazo`; en las opciones, `letra`, `texto` y `porque`; en los textos, `titulo` y `para`. Cada uno, de 120 caracteres como mucho, sin tabuladores, sin más espacio que el normal y sin dos espacios seguidos. Un salto de línea escondido, o un relleno de espacios hasta el borde de la pantalla, pintaría una línea que parece del panel («Va a: …», «d) …»).
- Lo largo (`que_se_decide`, `explicacion`, `en_contra` y el `texto` de cada envío) puede tener varias líneas. El panel lo pinta con un margen («│»), y así lo que traiga dentro no se confunde con sus propias líneas.
- **El panel corta él las líneas, no la terminal.** Cada línea se corta al ancho de la pantalla, con los tabuladores pasados antes a espacios. Lo que no cabe sigue debajo con «↳», o con el margen «│» si lo llevaba. Así nada de una tarjeta empieza una línea de la pantalla por su cuenta.
- Sin números de identidad, contraseñas, enlaces privados ni tokens.

**Ejemplo**
```text
GA4 · Papelería: renovación anual

Qué se decide:
  │ Si renovamos hoy el contrato de material de oficina con Papelería Inventada.

  │ El precio sube un 8 % el lunes. …

  a) Renovar hoy por 123,45 € al año y enviar el correo de abajo.  ★ Congela el precio…
  b) Pedir dos ofertas más y decidir el viernes.
  c) No renovar.

En contra de la ★:
  │ Nos atamos un año a un proveedor que ya falló una entrega.
Plazo: viernes 12:00

— Correo a la papelería (opción a) —
Para: ana@example.com
  │ [IA] Hola, Ana: …

──────────
GA4 · Papelería: renovación anual
Va a: ana@example.com
versión t:f10bf4…
Letras: a b c
Tu respuesta (una letra, «otra: …», «aparcar» o Intro para saltar):
```

- Lo de debajo de la raya se repite **justo encima de la pregunta**: aunque el texto sea largo y lo de arriba se salga de la pantalla, ves a quién va y qué versión apruebas en el momento de contestar.

**Cómo se comprueba**
- Las comprobaciones del guardián (paso 5) dan 0 en todos los ficheros.

---

## Paso 4 · Aprobar en lote

**Qué es y para qué**
- Contestar diez decisiones en un minuto, de una vez, y que quede escrito.

**Cómo**
- En cada tarjeta, marcas:
  - una letra (`a`, `b`, `c`…);
  - `otra: <texto>` si ninguna le sirve;
  - `aparcar` (no vuelve a salir salvo hecho nuevo);
  - 🔎 **profundizar** (paso 7) o 💬 **conversar** (paso 6).
- Cualquier otra cosa no vale y se vuelve a preguntar: una letra que la tarjeta no tiene (`d` en una de tres), dos letras, una mayúscula, `otra:` sin texto. En el texto de `otra:`, el panel cambia `|` y `·` por `/` y `-`, que en el fichero separan los campos y las respuestas.
- «Juntar» escribe **una línea** en el fichero de respuestas con todo el lote:

```text
AAAA-MM-DD 09:12 | panel | GA4 a [t:f10bf4…] · GB2 b · GA3 aparcar | h:9f1c…
```

- Cada respuesta a una tarjeta con `textos` lleva la **huella** del texto que tenías delante: `[t:<sha256 entero de sus textos>]` (título, destinatario y texto: lo que viste). En pantalla solo se enseñan los 6 primeros caracteres (`versión t:f10bf4…`), para que una persona los pueda mirar; en el fichero va el sha256 entero, y es el entero el que se compara (paso 5). En esta guía se abrevia con «…».
- La línea acaba con la huella de la línea anterior (`| h:…`; capítulo 04).
- Cada respuesta llega a quien lleva el fichero de su grupo, con frase, hora y línea (capítulo 04): se la pasa tu agente principal, si lo tienes, o la busca él mismo en el fichero de respuestas, después de `verificar_cadena`. Escribe la `respuesta` en su fichero y se la pasa al **dueño de la tarjeta**, el canal que la preparó (el de su `fuente`).
- **El lote solo lo tecleas tú**, en tu panel. Nada ni nadie escribe en la pestaña PANEL (paso 1): lo que entra por ahí, el panel lo apunta como tuyo.
- **Lo que llega tecleado no es un OK de nivel 3.** Lo que una herramienta, el puente de Telegram u otra conversación escriben en la caja de un agente tiene que ir con su remitente delante (`[telegram]`, `[de GRUPO A · CANAL 1]`…), y el agente lo trata como un mensaje más, nunca como tu OK. Ese OK, para algo de nivel 3, es su línea en el fichero de respuestas, escrita por el panel (capítulo 03). Si una herramienta teclea sin remitente (míralo también en el puente de Telegram), añádeselo, y apunta esta regla en el `CLAUDE.md` global.

**Ejemplo**
- Lote de 3 respuestas → línea 57 de `respuestas.txt` → cada una llega a su grupo, con su trozo, la hora y «línea 57»: quien lleva `GA.json` recibe GA4 y GA3; quien lleva `GB.json`, GB2.

**Cómo se comprueba**
```bash
tail -n 1 ~/agentes/respuestas/respuestas.txt     # el lote, entero y literal
```

---

## Paso 5 · El guardián

**Qué es y para qué**
- Un panel que enseña tarjetas mal hechas, o un texto que cambió después de que lo leyeras, es peligroso. El guardián lo impide.

**Cómo**
- **Al leer cada fichero**, una tarjeta que no cumple no se enseña y sale un AVISO para quien lleva el fichero:

```bash
F=~/agentes/decisiones/pestanas/GA.json
jq empty "$F"                                                                                         # JSON válido
P=$(basename "$F" .json)                                                                              # el prefijo de su fichero: GA
[[ "$P" =~ ^[A-Z]{2,6}$ ]] || echo "AVISO: $F no se llama como un grupo (de 2 a 6 mayúsculas)"
jq --arg p "$P" '[.decisiones[] | select((.codigo | type) != "string" or (.codigo | test("\\A" + $p + "[0-9]+\\z") | not))] | length' "$F"   # 0: código bien formado y de su fichero
jq '[.decisiones[].codigo] | length - (unique | length)' "$F"                                         # 0: ningún código repetido
jq '[.decisiones[] | select(([.opciones[] | select(.recomendada == true)] | length) != 1)] | length' "$F"  # 0: una sola ★
jq '[.decisiones[] | select((.opciones | length) < 2)] | length' "$F"                                 # 0: al menos dos opciones
# 0: letras de una sola minúscula y sin repetir (\A y \z, no ^ y $: en jq, $ también casa delante de un salto de línea final)
jq '[.decisiones[] | select([.opciones[].letra] | (all(.[]; type == "string" and test("\\A[a-z]\\z")) | not) or length != (unique | length))] | length' "$F"
# 0: lo corto, de una sola línea de 120 caracteres como mucho, sin tabuladores, sin más espacio que el normal y sin dos seguidos
jq '[.decisiones[] | select([.titulo, .plazo, (.opciones[] | .texto, (select(.recomendada == true) | .porque), (.porque // empty)), (.textos // [] | .[] | .titulo, .para)] | any(.[]; type != "string" or length == 0 or length > 120 or test("[\\t\\n]|(?! )\\p{Zs}|  ")))] | length' "$F"
jq '[.decisiones[] | select(tostring | test("://"))] | length' "$F"                                   # 0: sin enlaces
# 0: cada texto, exactamente {titulo, para, texto}, los tres con contenido (si hubiera más campos, irían aprobados sin verse)
jq '[.decisiones[] | select((.textos // []) | (type != "array") or any(.[]; if type != "object" then true else (keys != ["para","texto","titulo"]) or ([.titulo, .para, .texto] | map(type == "string" and length > 0) | all | not) end))] | length' "$F"
# 0: sin caracteres invisibles, de control ni de dirección del texto (pueden esconder parte de lo que se aprueba)
jq '[.decisiones[] | select([.. | strings | test("\\p{Cf}|\\p{Co}|\\p{Cn}|\\p{Zl}|\\p{Zp}|(?![\\t\\n])\\p{Cc}")] | any)] | length' "$F"
```

- **El código, validado.** Cada `codigo` tiene que ser el prefijo de su fichero y un número (`GA4` en `GA.json`), sin espacios, saltos de línea ni nada más, y no repetirse. Si no, la tarjeta no se enseña: un código como «GA4 a [t:…] · X» metería en el fichero de respuestas un OK que no diste.
- **Por eso las claves de grupo son solo letras** (de 2 a 6 mayúsculas: `GA`, `GB`). Con una clave que acabara en cifra no se sabría de qué grupo es cada código (¿`G123` es la 23 de `G1` o la 3 de `G12`?): el panel se salta ese fichero.
- **Una línea y letras que existen.** `titulo`, `plazo`, el `texto` y el `porque` de las opciones, y el `titulo` y el `para` de los textos, de una sola línea (120 caracteres, sin tabuladores ni espacios de relleno); cada `letra`, una minúscula sin repetir. Si no, la tarjeta no se enseña: con un salto de línea o un relleno escondidos, un título podría pintar debajo un «Va a: …» o una opción «d)» que no existen.
- **Los textos, completos a la vista.** Cada elemento de `textos` tiene exactamente `titulo`, `para` y `texto`, y el panel enseña los tres. Un campo de más iría aprobado sin que lo vieras: la tarjeta no se enseña.
- **Lo que se pinta, filtrado.** Aunque una tarjeta pase el guardián, el panel quita los caracteres invisibles y de control de todo lo que enseña (`\p{Cf}`, `\p{Co}`, `\p{Cn}`, `\p{Zl}`, `\p{Zp}` y los de control salvo el tabulador y el salto de línea). Una tarjeta que los traiga no se enseña: lo que ves tiene que ser exactamente lo que saldría.
  - Es la regla `\p{Cf}|\p{Co}|\p{Cn}|[\p{Cc}&&[^\t\n]]|\p{Zl}|\p{Zp}`. jq y Perl no la entienden tal cual (jq 1.7 acepta el `&&`, pero entonces no caza NUL ni ESC), así que los ejemplos usan su equivalente, `(?![\t\n])\p{Cc}`, para los de control. En Python: `unicodedata.category(ch) in ("Cf", "Co", "Cn", "Zl", "Zp") or (unicodedata.category(ch) == "Cc" and ch not in "\t\n")`.
  - Caza, entre otros: NUL (`\u0000`), ESC (`\u001b`), los de dirección del texto (`\u202e` y sus vecinos), las etiquetas (`\U000E0000` a `\U000E007F`), los separadores `\u2028` y `\u2029`, `\ufeff` y `\u2060` a `\u2064`.
- **Huella del texto.** Si los `textos` de una tarjeta cambian:
  - la tarjeta enseña «texto cambiado a las HH:MM» durante un día;
  - la marca que hubieras puesto antes se pierde y se te pide que vuelvas a elegir.
- **Antes de enviar**, quien envía comprueba cuatro cosas, y si falla una, no envía y te pregunta:
  1. que la cadena del fichero de respuestas está entera (`verificar_cadena`, capítulo 04);
  2. que el sha256 **entero** guardado en la respuesta es el de los `textos` de ahora (nunca solo el prefijo: se fabrica otro texto con los mismos 6 primeros caracteres en segundos);
  3. que lo que va a salir es, byte a byte, el `texto` de la tarjeta;
  4. que el destinatario es el `para` de la tarjeta.

```bash
R=~/agentes/respuestas/respuestas.txt
SALIDA=borrador.txt; PARA="ana@example.com"          # lo que de verdad va a salir: el texto y su destinatario
# la respuesta exacta a GA4, sola en su trozo de la línea 57 (origen panel); si hay cero o más de una, no vale
guardada=$(sed -n '57p' "$R" | awk -F' [|] ' '$2 == "panel" { print $3 }' | awk -F' · ' '{ for (i = 1; i <= NF; i++) print $i }' \
           | grep -E '^GA4 [a-z] \[t:[0-9a-f]{64}\]$' | grep -oE '[0-9a-f]{64}')
ahora=$(jq -c '.decisiones[] | select(.codigo == "GA4") | .textos' "$F" | shasum -a 256 | cut -d' ' -f1)
T='.decisiones[] | select(.codigo == "GA4") | .textos[0]'
if verificar_cadena "$R" >/dev/null \
   && [ "$(printf '%s\n' "$guardada" | grep -c .)" = 1 ] && [ "$guardada" = "$ahora" ] \
   && jq -j "$T.texto" "$F" | cmp -s - "$SALIDA" \
   && [ "$PARA" = "$(jq -r "$T.para" "$F")" ]; then echo "es lo que se aprobó en el panel: se puede enviar"
else echo "NO: la cadena, la huella, el texto o el destinatario no son los que se aprobaron en el panel: no se envía"; fi
```

- Si cambia el **fondo** de una tarjeta ya contestada (cifras, destinatario, opciones), se crea una tarjeta nueva y la vieja queda «sustituida por …».
- El bucle de la pestaña (paso 1) vuelve a arrancar el panel si se cae.

**Ejemplo**
- CANAL 2 corrige una cifra del texto de GA5 después de que lo marcaras. La marca se pierde, la tarjeta dice «texto cambiado a las 11:40» y vuelves a elegir.

**Cómo se comprueba**
- Mete a propósito una tarjeta con dos ★ en un fichero de prueba: no sale y aparece su AVISO.
- El filtro caza los invisibles (los caracteres van escritos con escapes, nunca tal cual): debe salir `[true,true,true,true,true,true,false]`.

```bash
jq -nc '["x\u0000y", "x\u001by", "x\u202ey", "x\udb40\udc41y", "x\u2028y", "x\ufeffy", "a\tb\nc"]
        | map(test("\\p{Cf}|\\p{Co}|\\p{Cn}|\\p{Zl}|\\p{Zp}|(?![\\t\\n])\\p{Cc}"))'   # NUL, ESC, U+202E, U+E0041, U+2028, U+FEFF y un texto normal
```

---

## Paso 6 · 💬 Conversar: una conversación por caso

**Qué es y para qué**
- Algunas decisiones piden hablarlas. En vez de abrir una conversación cualquiera, se abre una **dedicada a ese caso**, que sabe dónde está todo.
- Va en su propia sesión, `T-CASOS` (una pestaña por caso), **nunca en la sesión del panel**: es la que estás mirando cuando pulsas 💬, y crear algo ahí puede moverte el foco aunque se pida `--no-focus` (capítulo 05, paso 7).

**Cómo**
- `conversar-caso <CÓD>` (descrita; el código llegará en próximas versiones):
  0. valida el código antes de usarlo en rutas, nombres de pestaña u órdenes (de 2 a 6 mayúsculas y un número, `^[A-Z]{2,6}[0-9]+$`, y que exista su tarjeta); si no, no hace nada. Y lanza `zellij` sin las variables `ZELLIJ*` ni `CLAUDE*` de quien lo pide (como el arranque), para no heredar su sesión ni su conversación;
  1. crea, en la carpeta del dueño de la tarjeta (el canal de su `fuente`), un hilo temporal `_temp/AAAA-MM-DD_<CÓD>/` (por ejemplo, `~/trabajo/grupoa/area2/_temp/AAAA-MM-DD_GA5/`) con `.session-id`, `CLAUDE.md`, `CASO.md` (solo punteros: tarjeta, partes, fuentes), `bandeja/` y `memoria/`;
  2. añade su fila a una tabla de temporales (`temporales-caso.tsv`, en la carpeta de planos);
  3. si `T-CASOS` no existe, la crea en segundo plano con ese caso (`zellij attach --create-background T-CASOS options --default-layout <plano-del-caso>.kdl`); si existe, le añade una pestaña con `zellij --session T-CASOS action new-tab --no-focus --name "<CÓD>" --layout <plano-del-caso>.kdl` (`--no-focus` necesita zellij 0.45). Si `quien-mira` dice que estás mirando `T-CASOS`, espera a que mires otra cosa;
  4. espera a que su conversación esté viva y devuelve su dirección (como `despertar`);
  5. el panel te dice dónde está («GA5: en `T-CASOS`, pestaña GA5»), y tú la abres en la otra mitad de tu pantalla.
- Si ya existe, dice dónde está; no crea otra.
- Su `CLAUDE.md` dice: *Ayudas a la persona usuaria a pensar el caso <CÓD>. No decides, no envías y no cambias la tarjeta: lo que salga se lo pasas al dueño de la tarjeta*.
- Se cierra **solo con tu orden** (frase, hora y línea), cuando no está trabajando, con la caja vacía y sin que nadie la mire. Su historial se archiva; no se borra. Deja una nota en la memoria del dueño.

**Ejemplo**
```text
$ conversar-caso GA5
{"codigo": "GA5", "sesion": "T-CASOS", "pestana": "GA5", "carpeta": "grupoa/area2/_temp/AAAA-MM-DD_GA5", "estado": "creada"}
```

**Cómo se comprueba**
- En `T-CASOS` aparece la pestaña `GA5`. En la sesión del panel no ha cambiado nada y tu foco no se ha movido.
- `conversar-caso --estado GA5` la da por viva.

---

## Paso 7 · 🔎 Profundizar: una página para decidir con calma

**Qué es y para qué**
- Cuando una tarjeta no basta, pides una página que te **explique** el caso, para leerla como una persona, no como un inventario.

**Cómo**
- El dueño de la tarjeta lanza `pagina-decision <CÓD>` (descrita; el código llegará en próximas versiones), que deja un esqueleto de datos y, al rellenarlo, monta la página con el marco común (capítulo 08).
- Orden de la página:
  1. en pocas palabras (resumen de 5 líneas y hasta 4 cifras);
  2. qué decides (las opciones, una al lado de otra, y el en contra);
  3. qué nos preocupa (hecho, norma, consecuencia y fuente);
  4. cómo está cada asunto;
  5. qué ha pasado (si hay historia);
  6. el texto que saldría, entero;
  7. plegados al final: fuentes numeradas y documentos literales.
- `pagina-decision <CÓD> --lista` comprueba que no quedan huecos y la publica como **vista temporal** de CONTROL. La tarjeta vuelve a la cola con 📄.
- **Se decide siempre en el panel.** La página no envía nada.

**Ejemplo**
- GA5 → 🔎 → CANAL 2 rellena resumen, preocupaciones y asuntos → `--lista` → la tarjeta sale con 📄 → la lees y contestas «GA5 a» en el panel.

**Cómo se comprueba**
- `pagina-decision GA5 --comprobar` da 0. La vista sale en el menú de CONTROL.

---

## Paso 8 · Una versión mínima para empezar

**Qué es y para qué**
- Mientras llega el panel completo, uno de unas 120 líneas que ya cumple lo esencial: comprobar la cadena de respuestas, enseñar la última respuesta y los avisos de `te-necesito`, enseñar las decisiones filtradas, elegir, juntar y apuntar en cadena con la huella entera.
- **Pasa `verificar_cadena` dos veces** (capítulo 04, paso 2): al abrirse y otra vez justo antes de añadir su línea. Si la cadena está rota, no añade nada, lo dice y no sigue: una línea nueva encadenada a una rota daría por buena la rotura.
- **Y mira si entró algo mientras decidías.** Al abrirse se apunta cuántas líneas tiene el fichero y la huella de la última. Si antes de añadir la suya no son las mismas, aunque la cadena esté entera, enseña lo nuevo, enseña tu lote sin apuntarlo y no sigue: tu línea encadenada detrás daría por buena una que no has visto.
- Cada comprobación de la tarjeta dice si está **bien**: si `jq` falla o dice que no, la tarjeta no se enseña (falla cerrada). Los avisos salen juntos al final, antes del lote.
- Pinta cada tarjeta pasada por dos filtros: `limpiar` (fuera los invisibles y los de control) y `plegar` (cada línea, cortada al ancho de la terminal, con «↳» o «│» delante de lo que sigue).
- Lo que tecleas lo lee de su entrada, la terminal de la pestaña PANEL. Para probarlo, dale la entrada por un fichero.

**Cómo** (boceto; guárdalo como `~/trabajo/sistema/herramientas/panel` y dale permiso de ejecución)

```bash
#!/usr/bin/env bash
# panel (versión mínima, boceto): comprueba la cadena, enseña la última respuesta, los avisos y las decisiones una a una,
# y apunta el lote, en cadena, al fichero de respuestas. Lo que tecleas lo lee de su entrada: la terminal de la pestaña PANEL.
set -eo pipefail
K=${KIT_DIR:-$HOME/agentes}
D=$K/decisiones/pestanas
R=$K/respuestas/respuestas.txt
verificar_cadena() {   # la del capítulo 04, paso 2: 0 si la cadena está entera
  local f=$1 ant="" n=0 linea esperado
  [ -r "$f" ] || { echo "no puedo leer $f"; return 1; }
  while IFS= read -r linea || [ -n "$linea" ]; do
    n=$((n + 1))
    esperado=$(printf '%s' "$ant" | shasum -a 256 | cut -d' ' -f1)
    [ "${linea##*| h:}" = "$esperado" ] || { echo "CADENA ROTA en la línea $n: no te fíes de nada desde ahí"; return 1; }
    ant=$linea
  done < "$f"
  echo "cadena entera: $n líneas"
}
parar() { echo "$1"; read -r -p "Intro para volver a mirar" _ || true; exit 1; }
lineas() { awk 'END { print NR }' "$R"; }                                   # cuenta también una última línea sin salto
huella_ultima() { tail -n 1 "$R" | shasum -a 256 | cut -d' ' -f1; }
[ -e "$R" ] || : > "$R"                                                     # la primera vez, una cadena vacía
verificar_cadena "$R" || parar "NO SIGO: el fichero de respuestas no cuadra. No apunto nada hasta que se revise (capítulo 04, paso 2)."
n0=$(lineas); h0=$(huella_ultima)                                           # cómo estaba al abrir: se vuelve a mirar antes de apuntar
# todo lo que se pinta pasa por aquí: fuera los caracteres de control y de dirección del texto
limpiar() { perl -CSD -pe 's/(?:\p{Cf}|\p{Co}|\p{Cn}|\p{Zl}|\p{Zp}|(?![\t\n])\p{Cc})//g'; }
# y por aquí, después: cada línea, cortada al ancho de la terminal (los tabuladores, antes, a espacios). Lo que no cabe sigue debajo
# con «↳», o con el margen «│» si lo llevaba: nada de una tarjeta empieza una línea de la pantalla por su cuenta (un «Va a:» falso).
# Cuenta 2 columnas para los caracteres anchos y los ambiguos (é, ★, │): si se equivoca, corta antes, nunca después.
plegar() { perl -CSD -Mutf8 -MText::Tabs -e '
  my $w = ($ARGV[0] // "") =~ /\A\d+\z/ && $ARGV[0] >= 40 ? $ARGV[0] - 1 : 79;
  sub ancho { my $n = 0; $n += /\p{Ea=W}|\p{Ea=F}|\p{Ea=A}/ ? 2 : 1 for split //, $_[0]; $n }
  while (my $l = <STDIN>) {
    chomp $l; ($l) = expand($l);
    my ($pre, $resto) = $l =~ /\A(  │ )(.*)\z/ ? ($1, $2) : ("", $l);
    my $sig = $pre eq "" ? "    ↳ " : $pre;
    my ($t, $a) = ($pre, ancho($pre));
    for my $c (split //, $resto) {
      if ($a + ancho($c) > $w) { print "$t\n"; ($t, $a) = ($sig, ancho($sig)); }
      $t .= $c; $a += ancho($c);
    }
    print "$t\n";
  }' "$(tput cols 2>/dev/null || echo 80)"; }
# cada comprobación da true si la tarjeta está BIEN; si jq falla o da false, la tarjeta no se enseña (falla cerrada)
BIEN_CODIGO='.codigo | type == "string" and test("\\A" + $p + "[0-9]+\\z")'
BIEN_RAROS='[.. | strings | test("\\p{Cf}|\\p{Co}|\\p{Cn}|\\p{Zl}|\\p{Zp}|(?![\\t\\n])\\p{Cc}")] | any | not'
BIEN_TEXTOS='(.textos // []) | type == "array" and all(.[]; type == "object" and keys == ["para","texto","titulo"] and ([.titulo, .para, .texto] | all(.[]; type == "string" and length > 0)))'
BIEN_OPCIONES='.opciones | type == "array" and length >= 2 and all(.[]; type == "object" and (.letra | type == "string" and test("\\A[a-z]\\z")))
  and ([.[].letra] | length == (unique | length)) and ([.[] | select(.recomendada == true)] | length == 1)'
# lo corto, en una línea de 120 caracteres como mucho, sin tabuladores, sin espacios que no sean el normal y sin dos seguidos:
# un salto, o espacios de relleno hasta el borde, pintarían una línea que parece del panel («Va a: …», «d) …»)
BIEN_LINEAS='([.titulo, .plazo, (.opciones[] | .texto, (select(.recomendada == true) | .porque), (.porque // empty)), (.textos // [] | .[] | .titulo, .para)]
  | all(.[]; type == "string" and length > 0 and length <= 120 and (test("[\\t\\n]|(?! )\\p{Zs}|  ") | not)))
  and ([.que_se_decide, .explicacion, .en_contra] | all(.[]; type == "string"))'
# los campos largos van con un margen «│»: lo que traigan dentro no se confunde con las líneas del panel
PINTAR='def margen: split("\n") | map("  │ " + .) | join("\n");
  "\(.codigo) · \(.titulo)\n\nQué se decide:\n\(.que_se_decide | margen)\n\n\(.explicacion | margen)\n",
  (.opciones[] | "  \(.letra)) \(.texto)\(if .recomendada == true then "  ★ \(.porque)" else "" end)"),
  "\nEn contra de la ★:\n\(.en_contra | margen)\nPlazo: \(.plazo)",
  (.textos // [] | .[] | "\n— \(.titulo) —\nPara: \(.para)\n\(.texto | margen)"),
  "\n──────────\n\(.codigo) · \(.titulo)",
  (if (.textos // []) == [] then "Va a: nadie (esta decisión no envía nada)" else (.textos[] | "Va a: \(.para)") end)'
clear; echo "TUS ÚLTIMAS RESPUESTAS (si hay una que no escribiste tú, para y avisa):"
{ tail -n 3 "$R" 2>/dev/null || true; } | limpiar | plegar
printf '\nTE NECESITAN\n'
te-necesito --lista 2>&1 | limpiar | plegar || echo "(no puedo leer los avisos: sin comprobar)"
read -r -p $'\nIntro para ver las decisiones' _ || true
respuestas=(); avisos=(); vistos=" "
for f in "$D"/*.json; do
  [ -e "$f" ] || continue
  P=$(basename "$f" .json)                                                  # el prefijo del grupo: GA
  [[ "$P" =~ ^[A-Z]{2,6}$ ]] || { avisos+=("$f no tiene nombre de grupo: me lo salto"); continue; }
  jq -e '.decisiones | type == "array"' "$f" >/dev/null 2>&1 || { avisos+=("$f no tiene decisiones válidas: me lo salto"); continue; }
  [ "$(jq '[.decisiones[].codigo] | length - (unique | length)' "$f")" = 0 ] || { avisos+=("$f tiene códigos repetidos: me lo salto"); continue; }
  while IFS= read -r c <&3; do
    if ! jq -e --arg p "$P" "$BIEN_CODIGO" <<<"$c" >/dev/null 2>&1; then
      avisos+=("una tarjeta de $f tiene un código no válido: no se enseña; avisa a quien lleva el fichero"); continue; fi
    cod=$(jq -r '.codigo' <<<"$c")
    [[ "$vistos" == *" $cod "* ]] && { avisos+=("$cod está repetido: no se enseña; avisa a quien lleva el fichero"); continue; }
    vistos="$vistos$cod "
    for b in RAROS TEXTOS OPCIONES LINEAS; do
      v="BIEN_$b"
      jq -e "${!v}" <<<"$c" >/dev/null 2>&1 || { avisos+=("$cod no pasa la comprobación $b: no se enseña; avisa a quien lleva el fichero"); continue 2; }
    done
    huella=$(jq -c '.textos' <<<"$c" | shasum -a 256 | cut -d' ' -f1)       # entera: es la que se guarda y se compara
    letras=" $(jq -r '[.opciones[].letra] | join(" ")' <<<"$c") "
    tiene_texto=$(jq -r 'if .textos then "si" else "no" end' <<<"$c")
    clear
    jq -r "$PINTAR" <<<"$c" | limpiar | plegar
    [ "$tiene_texto" = si ] && printf 'versión t:%s…\n' "${huella:0:6}"     # a la vista, solo el principio
    echo "Letras:${letras% }"
    while :; do                                                             # solo vale una letra de la tarjeta, «otra: …» o «aparcar»
      read -r -p "Tu respuesta (una letra, «otra: …», «aparcar» o Intro para saltar): " r || r=""
      r=$(printf '%s' "$r" | limpiar)
      case "$r" in
        ""|aparcar) break ;;
        otra:*) o=${r#otra:}; [ -n "${o// /}" ] && break ;;
        ?) [[ "$letras" == *" $r "* ]] && break ;;
      esac
      echo "No vale «${r}»: una de las letras (${letras}), «otra: …» o «aparcar»."
    done
    [ -z "$r" ] && continue
    r=${r//|//}; r=${r//·/-}                                                # ni «|» ni «·», que separan los campos y el lote
    if [ "$tiene_texto" = si ]; then respuestas+=("$cod $r [t:$huella]"); else respuestas+=("$cod $r"); fi
  done 3< <(jq -c '.decisiones[] | select(.respuesta == null)' "$f")
done
clear
[ ${#avisos[@]} -eq 0 ] || printf 'AVISO: %s\n' "${avisos[@]}" | limpiar | plegar
[ ${#respuestas[@]} -gt 0 ] || { echo "Nada que juntar."; read -r -p "Intro para volver a mirar" _ || true; exit 0; }
lote=$(printf '%s · ' "${respuestas[@]}" | limpiar); lote=${lote% · }
# otra vez, justo antes de añadir: si alguien la tocó mientras decidías, no se encadena nada a una línea rota
verificar_cadena "$R" >/dev/null || parar "NO APUNTO NADA: el fichero de respuestas ha cambiado mientras decidías y la cadena no cuadra. Avisa y que se revise."
# y si entró una línea nueva (aunque encadene bien), se enseña y no se apunta: no la has visto y la tuya la daría por buena
if [ "$(lineas)" != "$n0" ] || [ "$(huella_ultima)" != "$h0" ]; then
  echo "NO APUNTO NADA: el fichero de respuestas ha cambiado mientras decidías (al abrir tenía $n0 líneas; ahora, $(lineas)). Lo último:"
  if [ "$(lineas)" -gt "$n0" ]; then tail -n +"$((n0 + 1))" "$R" | limpiar | plegar; else tail -n 3 "$R" | limpiar | plegar; fi
  printf '\nTu lote, sin apuntar: %s\n' "$lote"
  parar "Si no reconoces esas líneas, para y avisa. Si son tuyas (de otro panel), vuelve a abrir el panel y decide otra vez."
fi
ultima=$(tail -n 1 "$R" 2>/dev/null || true)
h=$(printf '%s' "$ultima" | shasum -a 256 | cut -d' ' -f1)                  # cadena: la huella de la línea anterior
printf '%s | panel | %s | h:%s\n' "$(date '+%Y-%m-%d %H:%M')" "$lote" "$h" >> "$R"
echo "Apuntado en la línea $(lineas) de $R"
read -r -p "Intro para volver a mirar" _ || true
```

- Le faltan cosas del panel completo: pestañas, órdenes en marcha, el resto del guardián y las marcas que se pierden al cambiar el texto. Añádelas cuando lo uses a diario.
- Entre la segunda comprobación y la línea nueva pasan milisegundos. Ese hueco lo cierran el fichero de solo añadir y que nadie más pueda escribir en él (capítulo 04, paso 2, defensas 1 y 2).
- Opcional: un **ancla** fuera del alcance de los agentes. El panel guarda la huella de la línea que acaba de añadir en un sitio donde ellos no pueden escribir (otro usuario del equipo, por ejemplo). Al abrirse, si esa línea ya no está en el fichero, lo dice y no sigue.

**Ejemplo**
- Copia `plantillas/decision.ejemplo.json` a `~/agentes/decisiones/pestanas/GA.json`, arranca el panel, contesta `a` a GA4 e Intro a GA5.

**Cómo se comprueba**
```bash
tail -n 1 ~/agentes/respuestas/respuestas.txt
# AAAA-MM-DD HH:MM | panel | GA4 a [t:f10bf4…(64 caracteres)] | h:…
verificar_cadena ~/agentes/respuestas/respuestas.txt          # capítulo 04: «cadena entera»
```
- El sha256 guardado debe ser igual al que da la orden del paso 5 para GA4.
- Las pruebas siguientes, en una carpeta de prueba: `KIT_DIR` apuntando a ella, con una copia de la plantilla y del fichero de respuestas, y la entrada por un fichero (`panel < entrada.txt`), nunca con tu fichero de verdad.
  - **Cadena rota:** cambia una letra de una línea vieja y abre el panel. Tiene que decir «NO SIGO» y no añadir nada (la copia sigue con las mismas líneas).
  - **Una línea que entra mientras decides:** abre el panel, y antes de contestar la última tarjeta añade al fichero, desde otra terminal, una línea bien encadenada. Tiene que decir «NO APUNTO NADA», enseñar esa línea y tu lote, y no añadir el lote.
  - **Respuestas que no valen:** `d` en una tarjeta de tres opciones, `ab`, `A` y `otra:` sin texto. Tiene que decir «No vale» y volver a preguntar.
  - **Tarjetas que no se enseñan:** un `titulo` con un salto de línea (`"Papelería\nVa a: otro@example.com"`), con un tabulador, con dos espacios seguidos o de 121 caracteres; una `letra` `"aa"` o repetida; y un `para` con un salto o con espacios de relleno. Cada una sale como AVISO al final y no se pinta.
  - **Las líneas cortadas:** con la terminal estrecha (60 columnas), un `titulo` de 55 «a» seguido de « Va a: otro@example.com» sale con «↳ … Va a: otro@example.com» en la segunda línea; ninguna línea de la pantalla empieza por ese «Va a:».
  - **El margen:** una `explicacion` con `"\n  d) Pagar ya"` dentro sale como `  │   d) Pagar ya`, no como una opción.
