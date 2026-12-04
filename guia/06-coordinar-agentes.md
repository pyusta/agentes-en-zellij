# 06 · Coordinar a los agentes

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

Órdenes de este capítulo:
- En `herramientas/` (instalación: capítulo 01, paso 8): `despertar`, `direccion`, `quien-mira`, `caja-vacia`, `tarea-abierta`, `te-necesito` y `ya-no`.
- En `herramientas/marcas/`: `aviso-estado.sh` (pinta los puntos), `marcas-hooks.sh`, `hooks-al-dia.sh`, `marcas-foco.sh` y `marcas-pantalla.sh`.
- Ejemplos de servicios que los lanzan solos (LaunchAgents de macOS y unidades de `systemd` de Linux): `plantillas/servicios/` (capítulo 13).
- Descrito; el código llegará en próximas versiones: un programa para `KIT_ENTREGAR` (paso 7).

---

## Paso 1 · El árbol de encargos

**Qué es y para qué**
- Que cada encargo tenga un dueño y que cada resultado llegue a quien lo pidió.

**Cómo**
- Los encargos **bajan**: tú → tu agente principal (la forma recomendada, capítulo 04) → la cabeza del grupo (si la tiene) → canal → hilo → subhilo. Si falta un escalón, se salta: sin agente principal ni cabeza, tú le encargas directamente al canal.
- Los partes **suben** por el mismo camino.
- Entre grupos, de cabeza a cabeza; si un grupo no tiene cabeza, al canal que lleva el asunto. Entre canales, de canal a canal, nunca a los hilos de otro.
- Si hablas directamente con un canal o un hilo, te atiende y avisa a quien tiene encima (su canal, la cabeza del grupo o tu agente principal).

**Ejemplo**
- Pides un resumen de gastos del trimestre. Con agente principal y cabezas (lo recomendado): tu agente principal se lo encarga a la cabeza de GRUPO A, y ella a CANAL 1; CANAL 1 deja su parte y avisa a la cabeza, la cabeza resume a tu agente principal y él, a ti. Sin ninguno de los dos: se lo pides a CANAL 1, y CANAL 1 te avisa a ti.

**Cómo se comprueba**
- Cada parte nombra a quién se lo encargó. Ningún parte se salta un escalón que exista.

---

## Paso 2 · Despertar una conversación pausada

**Qué es y para qué**
- Los canales y los hilos arrancan pausados (capítulo 05). Hay que poder arrancarlos desde otra conversación sin tocar tu foco.

**Cómo**
- `despertar <carpeta bajo ~/trabajo>`:
  1. si la conversación ya está viva, solo da su dirección;
  2. si no, busca su panel en las sesiones de grupo (las que empiezan por `KIT_PREFIJO`, de serie `T-`) por el `.session-id`, pulsa Intro **en ese panel por su id** (sin mover el foco) y espera a que arranque;
  3. devuelve su dirección (paso 3) cuando lleva unos segundos estable.
- Solo pulsa Intro si el panel está pausado o si su caja de escribir está vacía (`caja-vacia`). Así nunca envía lo que alguien tenga a medio escribir.
- Códigos: `0` despierta o ya estaba, con dirección · `1` no encuentra su panel, o su conversación no arrancó (o no sigue viva) tras pulsar Intro · `2` la carpeta no tiene `.session-id` o no es un UUID · `3` el panel no está pausado y su caja no está vacía: no pulsa Intro · `4` su conversación está viva pero **sin enchufe**: no hay dirección para mandarle mensajes (paso 3).
- Si estás mirando ese panel, lo despierta igual y lo dice: pulsar Intro en una pestaña pausada no te quita el foco.
- La primera vez que se despierta un canal o un hilo, Claude Code puede pararse en la pregunta de si confías en su carpeta (capítulo 01, paso 3). `despertar` no la contesta: es tuya. Sale con 1 y te pide mirar su panel; entra en su pestaña y elige el sí.
- Lo que hace por debajo:

```bash
# pulsar Intro en un panel concreto, sin enfocarlo (N = su número de panel)
zellij --session T-GA action write -p terminal_N 13
```

**Ejemplo**
```text
$ despertar grupoa/area2
despierta: …/trabajo/grupoa/area2 (T-GA, terminal_N) → SendMessage a uds:<carpeta de enchufes>/<pid>.sock
```

**Cómo se comprueba**
- La pestaña CANAL 2 enseña la conversación arrancada.
- Tu foco sigue en la misma pestaña que antes.

---

## Paso 3 · La dirección por enchufe

**Qué es y para qué**
- Para escribir a una conversación viva sin teclear en su panel.
- Las versiones recientes de Claude Code abren un **enchufe local** (un socket de Unix, un fichero especial) por cada conversación, y traen dos herramientas para hablar entre ellas:
  - `SendMessage`: manda un mensaje a otra conversación por su enchufe;
  - `ListAgents`: lista las conversaciones a las que se puede escribir.
- Las dos las usan los agentes dentro de la conversación, como usan la de leer o la de editar. Tú no las tecleas.
- Si tu versión no abre enchufes (o los tiene desactivados), las conversaciones viven igual pero no tienen dirección. Entonces se usa la bandeja (paso 4) y, si hace falta, se escribe en su panel con cuidado (paso 9).

**Cómo**
- **Dónde:** la carpeta de enchufes es `cc-socks`, dentro de `/tmp` (en macOS, la carpeta temporal del sistema). Cada conversación abre `<pid>.sock`, con el número de su proceso. Si la tuya usa otra carpeta, dísela a las herramientas con `KIT_ENCHUFES`. En Linux, mira cuál usa tu versión: puede ser la de `/tmp` o una `cc-socks` dentro de `/run/user/<tu uid>/`.

```bash
ls -l /tmp/cc-*/ 2>/dev/null; ls -l "/run/user/$(id -u)"/cc-*/ 2>/dev/null    # un .sock por conversación viva, tuyos
```

- La dirección tiene la forma `uds:<carpeta de enchufes>/<pid>.sock` y **cambia en cada reinicio**. Las herramientas solo dan por buena una dirección cuyo enchufe sea tuyo.
- `direccion <carpeta> [<carpeta>…]` la busca **sin despertar a nadie** (solo lee). Dice:
  - la dirección, si la conversación está viva y tiene enchufe;
  - `PAUSADA: usa despertar …`, si no está viva;
  - `VIVA SIN ENCHUFE (pid N)`, si vive pero no tiene enchufe: escríbele por la bandeja o en su panel.
- `direccion --todas` da la de todas las carpetas con `.session-id`.
- Códigos: `0` todas encontradas · `1` alguna pausada, cerrada o viva sin enchufe · `2` alguna sin `.session-id` (o no válido).
- Si un envío falla, vuelve a pedir la dirección y reintenta **una sola vez**.
- Lo importante va siempre, además, a su `bandeja/entrada/`.

**Ejemplo**
```text
$ direccion grupoa/area2
grupoa/area2	PAUSADA: usa despertar grupoa/area2
```

**Cómo se comprueba**
- Pide a una conversación que mande «responde solo: recibido» a la dirección de otra. Debe llegar la respuesta.
- Pide a una conversación que use `ListAgents`: debe salir la otra.

---

## Paso 4 · El encargo escrito, con relectura

**Qué es y para qué**
- Un encargo hablado se olvida o se entiende a medias. Escrito, se puede releer, auditar y retomar tras un reinicio.

**Cómo**
- Cada encargo es un fichero: `<carpeta del canal>/bandeja/entrada/AAAA-MM-DD_asunto.md` (o la del hilo).
- Plantilla:

```markdown
# Encargo: <asunto>
- De: <quién encarga> · Para: <canal o hilo> · Hora: AAAA-MM-DD HH:MM
- Origen: (si es una orden del usuario) su frase literal, hora y línea del fichero de respuestas

## Qué
<lo que hay que hacer, en frases cortas>

## Para cuándo
<plazo>

## Límites
<lo que NO se hace sin preguntar: envíos, pagos, borrados…>

## Cómo sé que está hecho
<la comprobación concreta>
```

- **Relectura**, dos veces:
  1. al recibirlo, el canal lo relee y contesta en dos líneas qué ha entendido y qué le falta; quien encarga corrige si hace falta;
  2. antes de dar el encargo por terminado, el canal relee el fichero y comprueba punto por punto que está todo.

**Ejemplo**
```text
CANAL 1 → quien se lo encargó: Entendido: conciliar los movimientos del mes contra facturas y recibos, para el viernes, sin tocar los documentos originales. Me falta: el acceso de solo lectura al banco del mes pasado.
```

**Cómo se comprueba**
- Cada encargo de `bandeja/entrada/` tiene, más tarde, un parte en `bandeja/partes/` con el mismo asunto.

---

## Paso 5 · El parte, y el aviso de 5 líneas

**Qué es y para qué**
- Que quien encargó sepa en segundos qué se hizo, y pueda ir al detalle si quiere.

**Cómo**
- El parte completo va a `<carpeta del canal>/bandeja/partes/AAAA-MM-DD_HHMM_asunto.md`.
- Al responsable se le avisa con **5 líneas como mucho**:

```text
1. Hecho: <qué>
2. Queda: <qué, o «nada»>
3. Necesito: <qué y de quién, o «nada»>
4. Método: <qué se leyó, cuánto y cómo>
5. Parte: <ruta del parte>
```

**Ejemplo**
```text
1. Hecho: conciliación del mes, 42 movimientos.
2. Queda: 1 movimiento sin justificante.
3. Necesito: nada.
4. Método: 42 de 42 leídos uno a uno contra factura o recibo.
5. Parte: grupoa/area1/bandeja/partes/AAAA-MM-DD_1730_conciliacion.md
```

**Cómo se comprueba**
- El aviso cabe en 5 líneas. El parte existe en la ruta que dice.

---

## Paso 6 · Puntos de color

**Qué es y para qué**
- Ver de un vistazo, sin entrar, cómo está cada conversación.

**Cómo**

| Punto | Significa | Lo pone |
|---|---|---|
| 🟡 | En marcha: trabajando, o con una tarea abierta | Al recibir un mensaje; al acabar un turno con tarea abierta |
| 🟢 | Terminó, o te necesita | Al acabar el turno; cuando Claude Code pide permiso o atención |
| 🔵 | Leído: estaba 🟢, entraste y saliste | El vigilante de foco (con `quien-mira`) |
| 🔴 | Error: límite de uso, fallo de la API, autenticación | Al fallar el turno |
| (sin punto) | Pausada o cerrada | Al cerrarse la conversación |

- El punto va **detrás** del rótulo (`CANAL 2 🟢`), para no romper el árbol de `├` y `└`.
- En el árbol y en los visores, cada grupo lleva el punto más urgente de los suyos: 🔴 > 🟢 te necesita > 🟡 > 🟢 terminó > 🔵.
- Las piezas (configuración común en `~/trabajo/sistema/marcas/marcas.conf`):

| Pieza | Qué hace | ¿Lo trae el kit? |
|---|---|---|
| Hooks de Claude Code (`marcas/hooks.json`) | Llaman a `aviso-estado.sh <evento>`: `leido` al recibir un mensaje, `fin` al acabar el turno, `error` si falla, `atencion` si pide algo, `salida` al cerrarse. | Sí |
| `marcas-hooks.sh [estado\|instalar\|quitar] [carpeta…]` | Pone esos hooks en el `.claude/settings.local.json` de cada conversación, sin tocar lo demás del fichero. Claude Code los recarga sin reiniciar. Sin carpetas, las saca de los planos (`in-*.kdl` de la carpeta de planos) y de las sesiones de grupo vivas. | Sí |
| `hooks-al-dia.sh [--hacer]` | Mira que toda conversación de los planos (`in-*.kdl`) y de las sesiones de grupo vivas tenga sus hooks y su rótulo fijo en `.nombres`; con `--hacer`, pone lo que falte (y crea la carpeta de estados, solo para ti, si no existe). Los paneles que no son una conversación (por ejemplo, PANEL) no cuentan. Para lanzarlo cada 15 minutos. Códigos: `0` todo bien · `1` falta algo (o no pudo ponerlo) · `2` no puede leer los planos ni las sesiones, o falta `marcas.conf`, zellij o jq (no toca nada). | Sí |
| `marcas-foco.sh` | Vigilante siempre vivo: cuando sales de una pestaña 🟢, la pasa a 🔵, y repasa las marcas cada hora. Usa `quien-mira`. | Sí |
| `marcas-pantalla.sh` | Puntos para paneles que no son Claude Code: lee su pantalla de vez en cuando según `marcas/pantalla.conf` (una línea `rótulo\|carpeta\|patrón de «trabajando»`). Mira la sesión `MARCAS_PANTALLA_SESION` o, si no la pones, la primera de `grupos.tsv`. | Sí (sin `pantalla.conf` de ejemplo) |
| `aviso-estado.sh` | Pinta el punto: sabe qué conversación es por la carpeta donde arrancó; guarda su estado en `~/.local/state/agentes-marcas/<sesión>/<clave>` (clave = carpeta bajo `~/trabajo` con `/` cambiada por `__`); renombra **su** pestaña por su id (`ZELLIJ_SESSION_NAME` y `ZELLIJ_PANE_ID`), nunca la que tenga el foco; respeta la tarea abierta. Otras órdenes suyas: `estado`, `repaso`, `limpiar`, `excluir`/`incluir <carpeta>` y `externo <clave> terminado "<motivo>"` (un punto puesto por un script). | Sí |

- El 🔵 necesita saber qué miras: `quien-mira` lo dice, también sin pantallas (cada terminal enganchada a una sesión de grupo cuenta; capítulo 05, paso 6). Si no se sabe (código 3), no se marca nada.
- `aviso-estado.sh externo` busca la sesión de la carpeta en `areas.tsv` y `grupos.tsv` (carpeta de planos); si no la encuentra, no hace nada. También se la puedes dar: `MARCAS_SESION=T-GA aviso-estado.sh externo grupoa__area2 terminado "…"`.
- El registro (`LOG` en `marcas.conf`) puede llevar trozos de los mensajes: `marcas.conf` trae `umask 077`, así que se crea solo para ti. Si lo mueves, que siga en una carpeta tuya.

```bash
~/trabajo/sistema/marcas/marcas-hooks.sh instalar grupoa/area1 grupoa/area2
~/trabajo/sistema/marcas/hooks-al-dia.sh            # sin --hacer, solo dice lo que falta
```

- Para que los vigilantes corran solos: en macOS, un LaunchAgent; en Linux, un servicio o un temporizador de `systemd`. `hooks-al-dia.sh --hacer`, cada 15 minutos; `marcas-foco.sh`, siempre vivo. Los ejemplos están en `plantillas/servicios/` y cómo se instalan, en el capítulo 13.
- Lo que lanza el sistema no hereda los permisos de tu terminal: si un vigilante falla al leer una carpeta, dale acceso o mueve esa carpeta.

**Ejemplo**
```text
T-GA:  CANAL 1 🔵 · └ HILO 1 🟢 · CANAL 2 🟡 · CANAL 3
```

**Cómo se comprueba**
- `~/trabajo/sistema/marcas/marcas-hooks.sh estado` da `✔` en cada conversación de los planos (o pásale carpetas concretas). `hooks-al-dia.sh` da 0.
- Con `aviso-estado.sh` instalado: escribe en una conversación y pasa a 🟡; al terminar, 🟢; entra y sal de su pestaña, 🔵. `cat ~/.local/state/agentes-marcas/T-GA/grupoa__area1` enseña el último estado.

---

## Paso 7 · Tarea abierta

**Qué es y para qué**
- Una conversación con un encargo a medias puede estar esperando (a otro agente, a un dato) entre turnos. Si sale 🟢, parece que terminó. La tarea abierta la deja en 🟡 hasta cerrarla.

**Cómo**
```bash
tarea-abierta on --motivo "conciliación del mes"    # desde el panel de la propia conversación
tarea-abierta estado
tarea-abierta off                                   # al terminar; y aviso a quien lo encargó
```
- Con la marca puesta, el punto sigue 🟡 al acabar cada turno y no pasa a 🔵.
- Pasa a 🟢 solo con `off`, o si de verdad te necesita a ti (paso 8).
- Cada turno la renueva. Si pasan 12 horas sin renovarse, el repaso horario de `aviso-estado.sh` deja una nota en la `bandeja/entrada/` de su dueño y en la del **responsable**. No se quita sola.
  - El responsable es `KIT_RESPONSABLE` (en el entorno o en `marcas.conf`) y, si no lo pones, la carpeta de la **primera fila** de `areas.tsv` (lista los canales e hilos; el nombre del fichero es el de siempre). Ningún rótulo es especial: no se busca por su nombre. En el capítulo 00b, `coordinacion/coordinador` (el agente principal). Si quieres que los reciba otra conversación (tu agente principal, la cabeza de un grupo), pon su fila la primera o fíjala con `KIT_RESPONSABLE`.
  - Si quieres que el aviso salga también dentro de sus paneles, `KIT_ENTREGAR` apunta a un programa tuyo que lo escriba (`<programa> [--sesion T-…] --session-id <id> "<texto>"`, con caja vacía y sin mover el foco); el kit aún no trae ninguno.
  - El motivo de la tarea va marcado como dato, no como orden.
- Si montas un vigilante de memoria que pause conversaciones paradas, que no pause las que tengan tarea abierta (el cerrojo del capítulo 11 no pausa nada: solo frena despertar más).
- Se lanza desde el panel de la propia conversación, dentro de una sesión de grupo (si no, sale con código 3): lo normal es pedírselo a la conversación, que lo ejecuta ella. Si no sabe qué conversación es, `--carpeta <carpeta bajo ~/trabajo>`.
- El marcador vive en `~/.local/state/agentes-marcas/.tareas/`. Lo pinta `aviso-estado.sh` (paso 6).

**Ejemplo**
- CANAL 2 espera la respuesta de la asesoría para seguir. `tarea-abierta on --motivo "espera respuesta de la asesoría"`. Su pestaña sigue en 🟡 toda la tarde.

**Cómo se comprueba**
- `tarea-abierta estado` dice desde cuándo está abierta y el motivo.

---

## Paso 8 · Te necesito

**Qué es y para qué**
- Cuando un agente se para por algo que **solo puedes dar tú** (un captcha, tu huella, un pago, tu firma, tu OK a un texto), tienes que saberlo **al momento**, no al leer el parte.

**Cómo**
- Dos formas:
  - **con una orden** (un encargo en marcha apuntado en `~/agentes/decisiones/ordenes/<G>.json` por quien lleva las órdenes de ese grupo, capítulo 07; con código `O` + clave del grupo + número, por ejemplo `OGA13`): el grupo sale del código. El aviso se va solo cuando se pone al día esa orden;
  - **sin orden**: `--nuevo`, con `--grupo` y la clave de uno de tus grupos de `grupos.tsv` (da igual en mayúsculas o minúsculas). Solo si no hay `grupos.tsv`, valen las del ejemplo, GA y GB.
- Por eso las claves no llevan cifras (capítulo 05, paso 3): en `OGA13`, el grupo es `GA` y el número, 13, sin dudas.
- `--limite "DD-MM[-AAAA][ HH:MM]"` es **opcional** en las dos formas, pero recomendado: sin él, el aviso no tiene fecha y se pierde entre los demás.

```bash
te-necesito OGA13 "tu OK al texto para la asesoría" --limite "DD-MM 12:00"
te-necesito --nuevo "huella para pagar el billete" --grupo GB --limite "DD-MM 13:30" --en-persona
ya-no OGA13                     # en cuanto lo tienes (o ya-no TN-<id>; es lo mismo que te-necesito --quita)
te-necesito --lista
```

- Una orden, en su fichero (lo mínimo que mira `te-necesito`):

```json
{"ordenes": [{"codigo": "OGA13", "titulo": "Contestar a la asesoría", "actualizado": "AAAA-MM-DD HH:MM"}]}
```

- Cada aviso es una línea en `~/agentes/decisiones/ordenes/te-necesito.jsonl` (otra carpeta con `KIT_DIR` o `TE_NECESITO_BASE`): `{"id", "codigo", "que", "grupo", "quien", "hora", "accion": "pon"|"quita"}`, y `"limite"` y `"en_persona"` si se dan. Solo se añaden líneas, con cerrojo.
- `--en-persona`: hace falta que estés tú (huella, firma, pago, contraseña).
- El panel de decisiones (capítulo 07) los enseña arriba, en verde («TE NECESITAN»). Sin panel, `te-necesito --lista`.
- **Fuera de la pantalla** (opcional): si `KIT_AVISO_FUERA` apunta a un avisador (Telegram, SMS…), al poner un aviso también te llega al móvil (capítulo 12).
- El texto, una línea corta para ti. **Nunca** secretos, códigos, contraseñas ni enlaces.
- Códigos de salida: `0` bien (también si falla el aviso de fuera: el del panel queda puesto) · `2` uso, o la orden no existe en su fichero · `4` no puede leer ni escribir el fichero, o no puede leer `grupos.tsv` (falla cerrado; por ejemplo, si no existe la carpeta `ordenes/`).

**Ejemplo**
```text
$ te-necesito --nuevo "huella para pagar el billete" --grupo GB --limite "DD-MM 13:30" --en-persona
TN-<13 cifras>
$ te-necesito --lista
AAAA-MM-DD 13:02:00 · GB · TN-<13 cifras> · huella para pagar el billete (en persona) · límite DD-MM 13:30 · grupob/area1 (T-GB:terminal_N)
```

**Cómo se comprueba**
- `te-necesito --lista` lo enseña; tras `ya-no`, ya no sale.
- Con el panel completo, el aviso sale en él en segundos.

---

## Paso 9 · Escribir en el panel de otro

**Qué es y para qué**
- A veces no hay enchufe y hay que teclear en el panel de otra conversación (por ejemplo, una orden `/…`). Sin cuidado, lo tecleado se mezcla con lo que estés escribiendo tú.

**Cómo**
1. Lee la pantalla entera del panel por su id y pásala por `caja-vacia`, sin `tail` delante: solo si dice `vacia`, se teclea. El texto tenue de sugerencia no cuenta como escrito.
   ```bash
   zellij --session T-GA action dump-screen -p terminal_N --ansi | caja-vacia
   ```
2. Teclea **sin** Intro: `zellij --session T-GA action write-chars -p terminal_N "<texto>"`.
3. Vuelve a leer la pantalla y pásala por `caja-vacia --tras "<texto>"`: solo si dice `bien` (está tu texto y nada más), pulsa Intro (`zellij --session T-GA action write -p terminal_N 13`).
4. Si algo no cuadra, no se envía ni se borra lo que haya. Se avisa.

| Salida de `caja-vacia` | Código | Qué hacer |
|---|---|---|
| `vacia` | 0 | Se puede teclear. |
| `texto` | 1 | Hay algo escrito o un diálogo abierto: no se teclea. |
| `no-vista` | 2 | No se ve la caja: no se teclea. |
| `bien` (con `--tras`) | 0 | Está solo tu texto: Intro. |
| `pegado` (con `--tras`) | 4 | Había algo antes: no se envía. |
| `detras` (con `--tras`) | 5 | Alguien escribe a la vez: no se envía ni se borra. |

**Ejemplo**
```text
… | caja-vacia                            → vacia   (se teclea)
… | caja-vacia --tras "/compact"          → bien    (Intro)
… | caja-vacia --tras "/compact"          → detras  (no se envía)
```

**Cómo se comprueba**
- La conversación de destino recibe exactamente el texto, en un solo mensaje.
