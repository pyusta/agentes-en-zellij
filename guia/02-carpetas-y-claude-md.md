# 02 · Carpetas y CLAUDE.md

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

---

## Paso 1 · Una carpeta por conversación

**Qué es y para qué**
- Cada conversación vive en su carpeta: `~/trabajo/<grupo>/<canal>/`; un hilo, dentro de la de su canal (`~/trabajo/<grupo>/<canal>/<hilo>/`, o `<canal>/_temp/AAAA-MM-DD_asunto/` si es temporal); un subhilo, dentro de la de su hilo.
- La carpeta es su identidad: allí están sus normas, su memoria, su buzón y el identificador que permite reanudarla.
- Si dos temas comparten carpeta, sus memorias se mezclan. Por eso: una carpeta, una conversación.

**Cómo**
Cada carpeta lleva:

| Fichero o carpeta | Para qué |
|---|---|
| `.session-id` | El UUID de la conversación. Se crea una vez y **no se toca nunca**. |
| `CLAUDE.md` | Las normas propias de esa conversación. |
| `memoria/INDICE.md` | Índice de su memoria, un fichero por tema. |
| `bandeja/entrada/` | Encargos que recibe, uno por fichero. |
| `bandeja/partes/` | Partes que escribe al terminar cada encargo. |
| `paginas/` (opcional) | Páginas html que prepara para ti. |
| `.claude/settings.local.json` | Los hooks de sus puntos de color. No se escribe a mano: lo pone `marcas-hooks.sh instalar` (capítulo 06). |

Una función para crear una carpeta nueva sin pisar nada:

```bash
nueva_conversacion() {   # uso: nueva_conversacion grupoa/area1
  local d="$HOME/trabajo/${1:?falta grupo/canal}"
  mkdir -p "$d/memoria" "$d/bandeja/entrada" "$d/bandeja/partes"
  [ -f "$d/.session-id" ] || uuidgen | tr 'A-Z' 'a-z' > "$d/.session-id"
  [ -f "$d/memoria/INDICE.md" ] || printf '# Memoria de %s\n\n' "$1" > "$d/memoria/INDICE.md"
  [ -f "$d/CLAUDE.md" ] || printf '# %s\n\n(rellena con plantillas/CLAUDE.area.md)\n' "$1" > "$d/CLAUDE.md"
  echo "lista: $d ($(cat "$d/.session-id"))"
}
```

**Ejemplo**
```text
~/trabajo/
├── CLAUDE.md                 ← normas comunes (nivel global)
├── coordinacion/             ← el grupo del agente principal (recomendado, capítulo 04)
│   ├── CLAUDE.md             ← nivel grupo
│   └── coordinador/          ← el agente principal (nivel canal), con el nombre que quieras
├── grupoa/
│   ├── CLAUDE.md             ← nivel grupo
│   ├── area1/
│   │   ├── .session-id
│   │   ├── CLAUDE.md         ← nivel canal
│   │   ├── memoria/INDICE.md
│   │   ├── bandeja/{entrada,partes}/
│   │   └── subarea1/         ← un hilo (hereda también de area1/); un subhilo iría dentro
│   └── area2/
├── grupob/
│   ├── CLAUDE.md
│   └── area1/
└── sistema/                  ← no es un grupo: las piezas comunes del kit
    ├── config/               ← claude.json: los ajustes de los agentes (capítulo 01, paso 3)
    ├── herramientas/         ← órdenes comunes (no es una conversación: sin .session-id)
    ├── marcas/               ← puntos de color
    └── planos/               ← carpeta de planos: tablas, planos y arranque de zellij

~/agentes/                    ← datos del panel de decisiones (KIT_DIR), en 700
├── decisiones/pestanas/      ← decisiones por grupo
├── decisiones/ordenes/       ← órdenes en marcha y avisos «te necesito»
├── respuestas/               ← lo que contestas tú
└── envios/                   ← los OK apuntados
```

- `~/trabajo/sistema/` hace falta siempre, aunque no es un grupo: ahí viven las herramientas, los planos y los ajustes de los agentes. Sus carpetas `config/`, `herramientas/`, `marcas/` y `planos/` no son conversaciones.
- Si un grupo tiene cabeza, es uno de sus canales, con el nombre que quieras: no lleva carpeta ni fichero especial.
- Las carpetas conservan sus nombres de siempre (`area1/`, `subarea1/`, `coordinador/`): en la guía, un canal, un hilo y el agente principal.

**Cómo se comprueba**
```bash
find ~/trabajo -name .session-id | while read -r f; do d=$(dirname "$f"); \
  [ -f "$d/CLAUDE.md" ] && [ -d "$d/bandeja/entrada" ] && [ -d "$d/memoria" ] || echo "INCOMPLETA: $d"; done
```
No debe salir nada.

---

## Paso 2 · CLAUDE.md con herencia de arriba abajo

**Qué es y para qué**
- Claude Code carga el `CLAUDE.md` de la carpeta donde arranca **y los de todas las carpetas de encima**.
- Así cada norma se escribe **una sola vez**, en el nivel que le toca, y la heredan todas las de abajo.

**Cómo**
- Tres niveles:
  1. **Global** (`~/trabajo/CLAUDE.md`): normas comunes a todas (capítulo 03). Plantilla: `plantillas/CLAUDE.global.md`.
  2. **Grupo** (`~/trabajo/<grupo>/CLAUDE.md`): qué lleva el grupo, qué canales tiene y, si tiene cabeza, cuál es. Plantilla: `plantillas/CLAUDE.grupo.md`.
  3. **Canal** (`~/trabajo/<grupo>/<canal>/CLAUDE.md`): qué lleva esa conversación y qué no. Plantilla: `plantillas/CLAUDE.area.md` (vale también para un hilo; un hilo hereda además el de su canal).
- Usa `~/trabajo/CLAUDE.md` y no `~/.claude/CLAUDE.md` para lo común: el segundo vale para **todo** lo que hagas con Claude Code en ese equipo, también fuera del sistema.
- Reglas para escribirlos:
  - Una norma, un sitio. Abajo no se repite lo de arriba.
  - Si un nivel de abajo cambia una norma de arriba, lo dice expresamente: «Aquí no vale X de las normas comunes, porque…».
  - Frases cortas y listas. Lo largo (historia, detalle, ejemplos) va a `memoria/` y el `CLAUDE.md` solo lo señala.
  - Cada norma lleva quién la decidió y cuándo, para saber si sigue viva.

**Ejemplo**
- Global: «Nada sale a terceros sin el OK del usuario al texto final».
- Grupo (GRUPO A): *Los documentos de este grupo van a su carpeta en la nube, nunca a la personal*.
- Canal (CANAL 1): *Las facturas de proveedores se cuadran contra su pedido antes de darlas por buenas. Cada informe dice de qué fecha son los datos que usa*.

**Cómo se comprueba**
- Abre la conversación del canal y usa `/memory`: deben salir los tres `CLAUDE.md` (global, grupo y canal).
- Pregúntale: «¿Qué normas tienes de tu grupo?». Debe citar las del `CLAUDE.md` del grupo, no inventarlas.

---

## Paso 3 · Memoria por carpeta

**Qué es y para qué**
- Lo que una conversación tiene que recordar se escribe **en su carpeta**, a la vista, en `memoria/`.
- Así cualquiera (tú u otro agente) puede leerlo y corregirlo.
- Si tu versión de Claude Code tiene memoria automática, no la uses para esto: lo que se guarda solo no se ve ni se revisa.

**Cómo**
- Un fichero por tema: `memoria/<tema>.md`.
- Cada entrada lleva: el hecho, la fecha, la fuente (quién lo dijo y dónde) y, si es una orden tuya, tu frase literal.
- `memoria/INDICE.md` lista los ficheros con una línea cada uno.
- El `CLAUDE.md` del canal lleva solo la norma corta y la ruta de su memoria.
- La memoria común (la que vale para todos) va a `~/trabajo/memoria/`.

**Ejemplo** (`~/trabajo/grupoa/area1/memoria/proveedores.md`, inventado)
```markdown
# Proveedores

## Papelería Inventada
- Pedido mínimo 50 €. Factura mensual, el día 1.
- Fuente: contrato en la carpeta del grupo (ruta en el parte del encargo).
- El usuario decidió renovar por un año (decisión GA4, opción a).
```

**Cómo se comprueba**
- Cierra la conversación, reábrela con `--resume` y pregúntale por ese tema. Debe ir a leer el fichero, no contestar de memoria.

---

## Paso 4 · El identificador de cada conversación

**Qué es y para qué**
- `.session-id` guarda el UUID con el que se reanuda la conversación. Si cambia, la conversación «olvida» su historial.

**Cómo**
- Se arranca siempre primero con `claude --resume "$id"`, y **solo si sale con el código 1** (no la encuentra), con `claude --session-id "$id"`. Las dos, con las opciones de los ajustes de los agentes (`--settings ~/trabajo/sistema/config/claude.json --setting-sources project,local`; capítulo 01, paso 3). Es la forma que escribe el generador en cada pestaña (capítulo 05, paso 3).
  - La primera vez, `--resume` no la encuentra: sale un momento `No conversation found with session ID`, que **es normal**, y `--session-id` la crea con ese UUID.
  - Las siguientes, `--resume` la reanuda.
  - Si `--resume` sale con otro código (lo mata una señal, un `kill`, un cierre brusco del panel), **no** se lanza `--session-id`: la orden acaba con ese mismo código. La conversación no se pierde; se reanuda volviendo a lanzar la orden de su pestaña (en zellij, Intro sobre el panel cerrado).
- **No uses `claude --resume … || claude --session-id …`.** El `||` salta con cualquier error, también con una señal, y lanzaría `--session-id` con un UUID que ya existe. En la versión 2.1 de Claude Code que miramos, eso se rechaza con `Session ID … is already in use` (visto en su código, sin probarlo en vivo); en otras, no lo sabemos.
- Nunca se abren dos procesos con el mismo UUID a la vez.

**Ejemplo**
```bash
cd ~/trabajo/grupoa/area1
id=$(cat .session-id)
A=(--settings ~/trabajo/sistema/config/claude.json --setting-sources project,local)   # ajustes solo de los agentes (capítulo 01, paso 3)
# 1 = no la encontró (la primera vez): se crea; cualquier otro código, se respeta y no se crea nada
claude --resume "$id" "${A[@]}"; r=$?
if [ $r -eq 1 ]; then claude --session-id "$id" "${A[@]}"; else echo "salió con $r: no creo nada"; fi
```
- En el plano, en vez del `echo`, va `exit $r`: así la pestaña acaba con el código de `--resume`. No pongas ese `exit` a mano en tu terminal: te la cerraría.

**Cómo se comprueba**
```bash
id=$(cat ~/trabajo/grupoa/area1/.session-id)
pgrep -f "^claude .*(--resume|--session-id) $id" | wc -l   # debe dar 0 o 1, nunca 2 (con «^claude» no cuenta el «bash -c» del plano)
```

---

## Paso 5 · Copia antes de cambiar un CLAUDE.md

**Qué es y para qué**
- Un `CLAUDE.md` cambia el comportamiento de todas las conversaciones que lo heredan. Un error ahí se nota en todas.

**Cómo**
```bash
cp -p ~/trabajo/CLAUDE.md ~/trabajo/CLAUDE.md.antes-<motivo>-$(date +%Y%m%d)
```
- Edita, y anota en el registro (capítulo 10) qué cambió y cómo deshacerlo.
- El cambio entra al reiniciar cada conversación. Las que estaban abiertas siguen con la versión anterior hasta entonces.

**Cómo se comprueba**
```bash
diff ~/trabajo/CLAUDE.md.antes-<motivo>-* ~/trabajo/CLAUDE.md
```
El `diff` debe enseñar solo lo que querías cambiar.
