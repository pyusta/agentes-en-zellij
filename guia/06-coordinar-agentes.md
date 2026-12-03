# 06 · Coordinar a los agentes

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

Órdenes de este capítulo:
- En `herramientas/` (instalación: capítulo 01, paso 8): `despertar`, `direccion`, `quien-mira`, `caja-vacia`, `tarea-abierta`, `te-necesito` y `ya-no`.
- En `herramientas/marcas/`: `aviso-estado.sh` (pinta los puntos), `marcas-hooks.sh`, `hooks-al-dia.sh`, `marcas-foco.sh` y `marcas-pantalla.sh`.
- Descritos; el código llegará en próximas versiones: los LaunchAgents que los lanzan (aquí va un ejemplo, paso 6) y un programa para `KIT_ENTREGAR` (paso 7).

---

## Paso 1 · El árbol de encargos

**Qué es y para qué**
- Que cada encargo tenga un dueño y que cada resultado llegue a quien lo pidió.

**Cómo**
- Los encargos **bajan**: Director → Jefe de gabinete → MAIN del grupo → área → subárea.
- Los partes **suben** por el mismo camino.
- Entre grupos, de MAIN a MAIN. Entre áreas, de responsable a responsable. Nunca con el personal de otra área.
- Si el Director habla directamente con un área, el área le atiende y avisa a su MAIN.

**Ejemplo**
- El Director pide al Jefe un resumen de gastos del trimestre. El Jefe se lo encarga al MAIN de EMPRESA. El MAIN, a CONTABILIDAD. CONTABILIDAD deja su parte y avisa al MAIN; el MAIN resume al Jefe; el Jefe, al Director.

**Cómo se comprueba**
- Cada parte nombra a quién se lo encargó. Ningún parte salta un nivel.

---

## Paso 2 · Despertar una conversación pausada

**Qué es y para qué**
- Las áreas arrancan pausadas (capítulo 05). Hay que poder arrancarlas desde otra conversación sin tocar el foco del Director.

**Cómo**
- `despertar <carpeta bajo ~/trabajo>`:
  1. si la conversación ya está viva, solo da su dirección;
  2. si no, busca su panel en las sesiones `T-*` por el `.session-id`, pulsa Intro **en ese panel por su id** (sin mover el foco) y espera a que arranque;
  3. devuelve su dirección (paso 3) cuando lleva unos segundos estable.
- Solo pulsa Intro si el panel está pausado o si su caja de escribir está vacía (`caja-vacia`). Así nunca envía lo que alguien tenga a medio escribir.
- Códigos: `0` despierta o ya estaba · `1` no encuentra su panel, o su conversación no sigue viva tras pulsar Intro · `2` la carpeta no tiene `.session-id` o no es un UUID · `3` el panel no está pausado y su caja no está vacía: no pulsa Intro.
- Si el Director mira ese panel, lo despierta igual y lo dice: pulsar Intro en una pestaña pausada no le quita el foco.
- Lo que hace por debajo:

```bash
# pulsar Intro en un panel concreto, sin enfocarlo (N = su número de panel)
zellij --session T-EMP action write -p terminal_N 13
```

**Ejemplo**
```text
$ despertar empresa/contabilidad
despierta: …/trabajo/empresa/contabilidad (T-EMP, terminal_N) → SendMessage a uds:<carpeta-de-enchufes>/<pid>.sock
```

**Cómo se comprueba**
- La pestaña CONTABILIDAD enseña la conversación arrancada.
- El foco del Director sigue en la misma pestaña que antes.

---

## Paso 3 · La dirección por enchufe

**Qué es y para qué**
- Para escribir a una conversación viva sin teclear en su panel.
- Algunas versiones de Claude Code abren un **enchufe local** (socket) por conversación y traen una herramienta para mandar mensajes entre conversaciones. Si la tuya no lo trae, usa la bandeja (paso 4) y escribe en su panel con cuidado (paso 9).

**Cómo**
- La dirección tiene la forma `uds:<carpeta-de-enchufes>/<pid>.sock` y **cambia en cada reinicio**.
- `direccion <carpeta> [<carpeta>…]` la busca **sin despertar a nadie** (solo lee). Si la conversación está pausada, dice «usa despertar». `direccion --todas` da la de todas las carpetas con `.session-id`.
- Códigos: `0` todas encontradas · `1` alguna pausada o cerrada · `2` alguna sin `.session-id`.
- Si un envío falla, vuelve a pedir la dirección y reintenta **una sola vez**.
- Lo importante va siempre, además, a su `bandeja/entrada/`.

**Ejemplo**
```text
$ direccion empresa/legal
empresa/legal	PAUSADA: usa despertar empresa/legal
```

**Cómo se comprueba**
- Manda «responde solo: recibido» a la dirección. Debe llegar la respuesta.

---

## Paso 4 · El encargo escrito, con relectura

**Qué es y para qué**
- Un encargo hablado se olvida o se entiende a medias. Escrito, se puede releer, auditar y retomar tras un reinicio.

**Cómo**
- Cada encargo es un fichero: `<carpeta del área>/bandeja/entrada/AAAA-MM-DD_asunto.md`.
- Plantilla:

```markdown
# Encargo: <asunto>
- De: <quién encarga> · Para: <área> · Hora: AAAA-MM-DD HH:MM
- Origen: (si viene del Director) frase literal, hora y línea del fichero de respuestas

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
  1. al recibirlo, el área lo relee y contesta en dos líneas qué ha entendido y qué le falta; quien encarga corrige si hace falta;
  2. antes de dar el encargo por terminado, el área relee el fichero y comprueba punto por punto que está todo.

**Ejemplo**
```text
CONTABILIDAD → MAIN EMPRESA: Entendido: conciliar los movimientos del mes contra facturas y recibos, para el viernes, sin tocar nada de la carpeta del Director. Me falta: el acceso de solo lectura al banco del mes pasado.
```

**Cómo se comprueba**
- Cada encargo de `bandeja/entrada/` tiene, más tarde, un parte en `bandeja/partes/` con el mismo asunto.

---

## Paso 5 · El parte, y el aviso de 5 líneas

**Qué es y para qué**
- Que quien encargó sepa en segundos qué se hizo, y pueda ir al detalle si quiere.

**Cómo**
- El parte completo va a `<carpeta del área>/bandeja/partes/AAAA-MM-DD_HHMM_asunto.md`.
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
5. Parte: empresa/contabilidad/bandeja/partes/AAAA-MM-DD_1730_conciliacion.md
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
| 🔵 | Leído: estaba 🟢, el Director entró y salió | El vigilante de foco (con `quien-mira`) |
| 🔴 | Error: límite de uso, fallo de la API, autenticación | Al fallar el turno |
| (sin punto) | Pausada o cerrada | Al cerrarse la conversación |

- El punto va **detrás** del rótulo (`LEGAL 🟢`), para no romper el árbol de `├` y `└`.
- En el árbol y en los visores, cada grupo lleva el punto más urgente de los suyos: 🔴 > 🟢 te necesita > 🟡 > 🟢 terminó > 🔵.
- Las piezas (configuración común en `~/trabajo/sistema/marcas/marcas.conf`):

| Pieza | Qué hace | En la v0.1 |
|---|---|---|
| Hooks de Claude Code (`marcas/hooks.json`) | Llaman a `aviso-estado.sh <evento>`: `leido` al recibir un mensaje, `fin` al acabar el turno, `error` si falla, `atencion` si pide algo, `salida` al cerrarse. | Sí |
| `marcas-hooks.sh [estado\|instalar\|quitar] [carpeta…]` | Pone esos hooks en el `.claude/settings.local.json` de cada conversación, sin tocar lo demás del fichero. Claude Code los recarga sin reiniciar. Sin carpetas, las saca de los planos (`in-*.kdl` de la carpeta de planos) y de las sesiones `T-*` vivas. | Sí |
| `hooks-al-dia.sh [--hacer]` | Mira que toda conversación de los planos (`in-*.kdl`) y de las `T-*` vivas tenga sus hooks y su rótulo fijo en `.nombres`; con `--hacer`, pone lo que falte. Para lanzarlo cada 15 minutos. Códigos: `0` todo bien · `1` falta algo (o no pudo ponerlo) · `2` no puede leer los planos ni las sesiones (no toca nada). | Sí |
| `marcas-foco.sh` | Vigilante siempre vivo: cuando el Director sale de una pestaña 🟢, la pasa a 🔵, y repasa las marcas cada hora. Usa `quien-mira`. | Sí |
| `marcas-pantalla.sh` | Puntos para paneles que no son Claude Code: lee su pantalla de vez en cuando según `marcas/pantalla.conf` (una línea `rótulo\|carpeta\|patrón de «trabajando»`). | Sí (sin `pantalla.conf` de ejemplo) |
| `aviso-estado.sh` | Pinta el punto: sabe qué conversación es por la carpeta donde arrancó; guarda su estado en `~/.local/state/agentes-marcas/<sesión>/<clave>` (clave = carpeta bajo `~/trabajo` con `/` cambiada por `__`); renombra **su** pestaña por su id (`ZELLIJ_SESSION_NAME` y `ZELLIJ_PANE_ID`), nunca la que tenga el foco; respeta la tarea abierta. Otras órdenes suyas: `estado`, `repaso`, `limpiar`, `excluir`/`incluir <carpeta>` y `externo <clave> terminado "<motivo>"` (un punto puesto por un script). | Sí |

- El 🔵 necesita saber qué mira el Director: `quien-mira` lo dice. Si no se sabe (código 3), no se marca nada.
- `aviso-estado.sh externo` busca la sesión de la carpeta en `areas.tsv` y `grupos.tsv` (carpeta de planos); si no la encuentra, no hace nada. También se la puedes dar: `MARCAS_SESION=T-EMP aviso-estado.sh externo empresa__ventas terminado "…"`.
- El registro (`LOG` en `marcas.conf`) puede llevar trozos de los mensajes: `marcas.conf` trae `umask 077`, así que se crea solo para ti. Si lo mueves, que siga en una carpeta tuya.

```bash
~/trabajo/sistema/marcas/marcas-hooks.sh instalar empresa/contabilidad empresa/legal
~/trabajo/sistema/marcas/hooks-al-dia.sh            # sin --hacer, solo dice lo que falta
```

- Para que los vigilantes corran solos (en macOS, un LaunchAgent; en Linux, un servicio o un temporizador de `systemd`). Ejemplo para `hooks-al-dia.sh`, en `~/Library/LaunchAgents/ejemplo.agentes.hooks-al-dia.plist` (cambia `/RUTA/DE/INICIO` por tu carpeta de inicio):

```xml
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0">
<dict>
  <key>Label</key><string>ejemplo.agentes.hooks-al-dia</string>
  <key>ProgramArguments</key>
  <array><string>/bin/zsh</string><string>-c</string><string>umask 077; exec $HOME/trabajo/sistema/marcas/hooks-al-dia.sh --hacer</string></array>
  <key>StartInterval</key><integer>900</integer>
  <key>StandardErrorPath</key><string>/RUTA/DE/INICIO/Library/Logs/agentes-hooks-al-dia.err</string>
</dict>
</plist>
```

```bash
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/ejemplo.agentes.hooks-al-dia.plist
launchctl print gui/$(id -u)/ejemplo.agentes.hooks-al-dia | grep -E 'state|last exit'
```

- `marcas-foco.sh` va igual, pero siempre vivo: en vez de `StartInterval`, `<key>KeepAlive</key><true/>`.
- Lo que lanza el sistema no hereda los permisos de tu terminal: si un vigilante falla al leer una carpeta, dale acceso o mueve esa carpeta.

**Ejemplo**
```text
T-EMP:  MAIN 🔵 · CONTABILIDAD 🟢 · LEGAL 🟡 · VENTAS
```

**Cómo se comprueba**
- `~/trabajo/sistema/marcas/marcas-hooks.sh estado` da `✔` en cada conversación de los planos (o pásale carpetas concretas). `hooks-al-dia.sh` da 0.
- Con `aviso-estado.sh` instalado: escribe en una conversación y pasa a 🟡; al terminar, 🟢; entra y sal de su pestaña, 🔵. `cat ~/.local/state/agentes-marcas/T-EMP/empresa__contabilidad` enseña el último estado.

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
- Pasa a 🟢 solo con `off`, o si de verdad necesita al Director (paso 8).
- Cada turno la renueva. Si pasan 12 horas sin renovarse, el repaso horario de `aviso-estado.sh` deja una nota en la `bandeja/entrada/` de su dueño y en la del MAIN de SISTEMA (`KIT_RESPONSABLE` en `marcas.conf`; por defecto, `sistema/main`). No se quita sola. Si quieres que el aviso salga también dentro de sus paneles, `KIT_ENTREGAR` apunta a un programa tuyo que lo escriba (`<programa> [--sesion T-…] --session-id <id> "<texto>"`, con caja vacía y sin mover el foco); la v0.1 no trae ninguno. El motivo de la tarea va marcado como dato, no como orden.
- Si montas un vigilante de memoria que pause conversaciones paradas, que no pause las que tengan tarea abierta.
- Se lanza desde el panel de la propia conversación, dentro de una sesión `T-*` (si no, sale con código 3). Si no sabe qué conversación es, `--carpeta <carpeta bajo ~/trabajo>`.
- El marcador vive en `~/.local/state/agentes-marcas/.tareas/`. Lo pinta `aviso-estado.sh` (paso 6).

**Ejemplo**
- LEGAL espera la respuesta de la asesoría para seguir. `tarea-abierta on --motivo "espera respuesta de la asesoría"`. Su pestaña sigue en 🟡 toda la tarde.

**Cómo se comprueba**
- `tarea-abierta estado` dice desde cuándo está abierta y el motivo.

---

## Paso 8 · Te necesito

**Qué es y para qué**
- Cuando un agente se para por algo que **solo puede dar el Director** (un captcha, su huella, un pago, su firma, su OK a un texto), el Director tiene que saberlo **al momento**, no al leer el parte.

**Cómo**
- Dos formas:
  - **con una orden** (un encargo en marcha que el MAIN apunta en `~/agentes/decisiones/ordenes/<G>.json`, con código `O` + grupo + número, por ejemplo `OEMP31`): el grupo sale del código. El aviso se va solo cuando el MAIN pone al día esa orden;
  - **sin orden**: `--nuevo`, con `--grupo` (GAB, EMP, PROF, PERS o SIS) y, recomendado, `--limite`: la herramienta no lo exige, pero sin él el aviso no tiene fecha y se pierde entre los demás.

```bash
te-necesito OEMP31 "tu OK al texto para la asesoría" --limite "DD-MM 12:00"
te-necesito --nuevo "huella para pagar el billete" --grupo PERS --limite "DD-MM 13:30" --en-persona
ya-no OEMP31                    # en cuanto lo tienes (o ya-no TN-<id>; es lo mismo que te-necesito --quita)
te-necesito --lista
```

- Una orden, en su fichero (lo mínimo que mira `te-necesito`):

```json
{"ordenes": [{"codigo": "OEMP31", "titulo": "Contestar a la asesoría", "actualizado": "AAAA-MM-DD HH:MM"}]}
```

- Cada aviso es una línea en `~/agentes/decisiones/ordenes/te-necesito.jsonl` (otra carpeta con `KIT_DIR` o `TE_NECESITO_BASE`): `{"id", "codigo", "que", "grupo", "quien", "hora", "accion": "pon"|"quita"}`, y `"limite"` y `"en_persona"` si se dan. Solo se añaden líneas, con cerrojo.
- `--en-persona`: hace falta el Director presente (huella, firma, pago, contraseña).
- El panel de decisiones (capítulo 07) los enseña arriba, en verde («TE NECESITAN»).
- El texto, una línea corta para el Director. **Nunca** secretos, códigos, contraseñas ni enlaces.
- Códigos de salida: `0` bien · `2` uso, o la orden no existe en su fichero · `4` no puede leer ni escribir el fichero (falla cerrado; por ejemplo, si no existe la carpeta `ordenes/`).

**Ejemplo**
```text
$ te-necesito --nuevo "huella para pagar el billete" --grupo PERS --limite "DD-MM 13:30" --en-persona
TN-<13 cifras>
$ te-necesito --lista
AAAA-MM-DD 13:02:00 · PERS · TN-<13 cifras> · huella para pagar el billete (en persona) · límite DD-MM 13:30 · personal/viajes (T-PERS:terminal_N)
```

**Cómo se comprueba**
- `te-necesito --lista` lo enseña; tras `ya-no`, ya no sale.
- Con el panel completo, el aviso sale en él en segundos.

---

## Paso 9 · Escribir en el panel de otro

**Qué es y para qué**
- A veces no hay enchufe y hay que teclear en el panel de otra conversación (por ejemplo, una orden `/…`). Sin cuidado, lo tecleado se mezcla con lo que esté escribiendo el Director.

**Cómo**
1. Lee la pantalla del panel por su id y pásala por `caja-vacia`: solo si dice `vacia`, se teclea. El texto tenue de sugerencia no cuenta como escrito.
   ```bash
   zellij --session T-EMP action dump-screen -p terminal_N --ansi | tail -n 14 | caja-vacia
   ```
2. Teclea **sin** Intro: `zellij --session T-EMP action write-chars -p terminal_N "<texto>"`.
3. Vuelve a leer la pantalla y pásala por `caja-vacia --tras "<texto>"`: solo si dice `bien` (está tu texto y nada más), pulsa Intro (`zellij --session T-EMP action write -p terminal_N 13`).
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
