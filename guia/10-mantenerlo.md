# 10 · Mantenerlo

Lo llevas tú o la conversación que elijas para lo técnico (un canal propio, la cabeza de un grupo si la tiene, o el responsable de los avisos, `KIT_RESPONSABLE`). Para reabrir un grupo, nunca desde una conversación de ese mismo grupo, que se cerraría con él: desde otro grupo o desde tu terminal. Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

---

## Paso 1 · Las pruebas, siempre aparte

**Qué es y para qué**
- Un sistema con veinte conversaciones vivas no se arregla en caliente. Cada cambio se prueba antes donde no puede romper nada.

**Cómo**
- **Sesiones de prueba** con el prefijo `PRUEBA-`, creadas desde fuera de zellij y borradas al acabar (capítulo 05, paso 8).
- **Carpetas de prueba**: las herramientas aceptan variables para apuntar a otra carpeta u otra sesión. Así se prueba con datos inventados:

| Herramienta | Variables (las comunes `KIT_*`, en el capítulo 01, paso 8) y opciones para pruebas |
|---|---|
| Todas | `KIT_PREFIJO` (prefijo de las sesiones de grupo, de serie `T-`), `KIT_PLANOS` (otra carpeta de tablas y planos), `KIT_ZELLIJ` y `KIT_JQ` (otro binario), `KIT_ENCHUFES` (otra carpeta de enchufes), `KIT_RESPONSABLE` (otro responsable de los avisos), `ZELLIJ_SOCKET_DIR` (otra carpeta de enchufes de zellij: tus sesiones de verdad ni se ven) |
| `te-necesito`, `ya-no` | `TE_NECESITO_BASE` (o `KIT_DIR`); `KIT_PLANOS` con un `grupos.tsv` de prueba; `KIT_AVISO_FUERA` vacío, o un avisador con `--seco` |
| `quien-mira` | `QM_CANARIO` (la sesión testigo; si no, la primera de `grupos.tsv`), `QM_PREFIJO` (manda sobre `KIT_PREFIJO`), `QM_ZELLIJ` (manda sobre `KIT_ZELLIJ`), `QM_FUERA`, `QM_REGISTRO`, `QM_PANTALLAS`, `QM_DIRECTO` (de serie `1`: cualquier cliente enganchado a una sesión de grupo cuenta como «se ve»; con `0`, solo las pantallas registradas); `--depura` |
| `despertar` | `DESPERTAR_ESTABLE`, `DESPERTAR_ESPERA`, `DESPERTAR_PREFIJO` |
| `marcas/aviso-estado.sh` | `MARCAS_SESION`, `TAREA_PRUEBA_DIR` (las notas de tareas olvidadas van ahí, no a las bandejas); acepta una sesión `PRUEBA-*` cuando `TAREA_AVISO` apunta a ese mismo fichero |
| `tarea-abierta` | `TAREA_AVISO` = una copia de `aviso-estado.sh` con su propio `marcas.conf`; entonces vale también una sesión `PRUEBA-*` |
| `marcas/hooks-al-dia.sh` | `HAD_PLANOS`, `HAD_NOMBRES`, `HAD_SIN_VIVAS=1` |
| `marcas/marcas-pantalla.sh` | `MARCAS_PANTALLA_SESION` |
| `planos/generar.py` | `KIT_AJUSTES` (los ajustes de los agentes que van en cada pestaña; de serie `~/trabajo/sistema/config/claude.json`), `KIT_ARRANQUE` (`abierta` o `pausada`: lo que hacen las filas de `areas.tsv` sin 4.ª columna, `ARRANQUE`; vacía, lo de serie, capítulo 05); `--seco` (no escribe), `--comprobar` y `--panel <CLAVE>` |
| `planos/arrancar.sh` | `ARRANQUE_PLANOS` (otra carpeta de tablas y planos), `ARRANQUE_ZELLIJ` (manda sobre `KIT_ZELLIJ`), `ARRANQUE_CONFIG` (la configuración de zellij; de serie, `config-interior.kdl` de la carpeta de planos y, si no, la del repositorio), `ARRANQUE_ESPERA` (segundos entre una sesión creada y la siguiente; de serie 3), `ARRANQUE_REGISTRO`; `ARRANQUE_PREFIJO` es el nombre antiguo de `KIT_PREFIJO` |
| `planos/pantalla-kdl.py` | `PK_WASM`, `PK_REAL`, `PANT_REGISTRO` |
| `panel-minimo` | `PANEL_PROGRAMA` (el programa del panel; de serie `~/trabajo/sistema/herramientas/panel`), `PANEL_PAUSA` (segundos entre vueltas; de serie 2) |
| `te-necesito` (aviso de fuera) | `KIT_AVISO_FUERA` (la ruta absoluta del avisador; vacío, ninguno) |
| `avisos/aviso-telegram` | `KIT_TELEGRAM_ENV` (otro fichero de configuración; de serie `~/.config/agentes-telegram/bot.env`, 600), `KIT_TELEGRAM_API` (un servidor falso en `127.0.0.1`); `--seco` |
| `avisos/aviso-sms` (tu copia de la plantilla) | `KIT_SMS_ENV` (su fichero de configuración, 600); `--seco` |
| `telegram/puente-telegram` | `KIT_TELEGRAM_ENV`, `KIT_TELEGRAM_API`, `KIT_TELEGRAM_FUERA` (carpetas que nunca pasan por el puente; se suman a las de `telegram-fuera.tsv`, en `KIT_PLANOS`), `KIT_TELEGRAM_LINEA` (la forma de tu línea de estado); `--seco`, `--una-vuelta`, `--estado` |
| `linea-estado.sh` | `KIT_CUOTA_GUARDAR=0` (no toca la caché de cuota), `KIT_CUOTA_JSON` (otra caché), `KIT_AVISO_5H`, `KIT_AVISO_7D`, `KIT_AVISO_RAM`, `KIT_CUOTA_VIEJA`, `KIT_CUENTA`, `KIT_5H_SIN_LIMITE`; un JSON inventado por la entrada (capítulo 11, paso 1) |
| `frenos/cerrojo` | `KIT_MEMORIA_MIN`, `KIT_CARGA_MAX`, `KIT_CERROJO=0` (apagado); `--estado` |
| `frenos/vigilante-cuota` | `KIT_CUOTA_JSON`, `KIT_ESTADO_CUOTA` (otra carpeta de estado), `KIT_TE_NECESITO` (otro `te-necesito`), `KIT_AVISO_GRUPO`, `KIT_AVISO_5H`, `KIT_AVISO_7D`; `--estado` (no avisa ni guarda) |

- En los planos de prueba, `claude` se cambia por un marcador (`echo listo; sleep 600`).
- Nunca se prueba sobre la sesión, la carpeta o la cuenta reales.

**Ejemplo**
```bash
PRB=$(mktemp -d)                                        # carpeta de prueba nueva, solo tuya
mkdir -p "$PRB"/decisiones/ordenes                       # te-necesito no crea la carpeta: falla cerrado
printf 'GA\tT-GA\tGRUPO A\n' > "$PRB"/grupos.tsv         # sus grupos, de prueba
env -u KIT_AVISO_FUERA KIT_PLANOS="$PRB" TE_NECESITO_BASE="$PRB"/decisiones \
  te-necesito --nuevo "prueba" --grupo GA --limite "31-12 10:00"      # sin aviso de fuera: no te llega nada al móvil
cat "$PRB"/decisiones/ordenes/te-necesito.jsonl          # la línea está aquí, no en el panel real
```

**Cómo se comprueba**
```bash
zellij list-sessions --short | grep -c '^PRUEBA-'    # 0 al terminar
```

---

## Paso 2 · Copias `.antes` de todo lo que cambias

**Qué es y para qué**
- Poder volver atrás en segundos, sin recordar cómo estaba.

**Cómo**
```bash
cd ~/trabajo/sistema/planos                     # la carpeta de planos
cp -p areas.tsv areas.tsv.antes-<motivo>-$(date +%Y%m%d)
```
- Vale para `CLAUDE.md`, ajustes, hooks, planos, scripts y tablas.
- La copia va junto al original. El nombre dice por qué se hizo.
- Para volver: `cp -p <fichero>.antes-<motivo>-<fecha> <fichero>` y lo que haga falta para que entre (regenerar, reabrir, reiniciar la conversación).

**Ejemplo**
- `generar.py.antes-pestana-panel-<fecha>`: la copia de antes de enseñar al generador (descrito en el capítulo 05; el código llegará en próximas versiones) la pestaña PANEL.

**Cómo se comprueba**
- Cada línea del registro (paso 4) nombra su copia, y la copia existe.

---

## Paso 3 · Comprobar en real

**Qué es y para qué**
- «Debería funcionar» no es «funciona». Cada cambio se da por bueno cuando se ve su efecto de verdad.

**Cómo**
- Después de aplicar, mira el resultado donde vive:
  - una pestaña: su pantalla (`zellij --session <s> action dump-screen --pane-id terminal_N`);
  - un envío: la carpeta de enviados;
  - un fichero: su contenido, no solo que exista;
  - una vista: la ventana CONTROL.
- En el parte, una línea «Comprobado:» con qué se miró y qué salió.
- Si no se pudo comprobar, se dice: «sin comprobar».

**Ejemplo**
```text
Comprobado: reabierto T-GA; 3 pestañas (CANAL 1, └ HILO 1, CANAL 2); CANAL 1 recuerda su último encargo.
```

**Cómo se comprueba**
- Que cada parte de un cambio lleve su «Comprobado:» lo revisa tu agente principal, si lo tienes (lo recomendado, capítulo 04), o tú.

---

## Paso 4 · Un registro de cambios

**Qué es y para qué**
- Saber qué cambió, quién, cuándo y cómo deshacerlo, sin depender de la memoria de nadie.

**Cómo**
- Un fichero: `~/trabajo/sistema/REGISTRO.md`, con el formato de `anexos/historial.md`.
- Una línea por cambio: fecha y hora, quién, qué, dónde, copia `.antes`, cómo deshacer y cómo se comprobó.
- Solo se añaden líneas.

**Ejemplo**
```text
| AAAA-MM-DD 19:20 | CANAL 1 de GRUPO B | Pestaña PANEL en el plano de GRUPO A | in-GA.kdl (carpeta de planos) | generar.py.antes-pestana-panel-<fecha> | copiar la .antes, regenerar y reabrir T-GA | PANEL se ve y vuelve a salir tras cerrarlo |
```

**Cómo se comprueba**
- Elige un cambio cualquiera de la semana pasada y deshazlo en una sesión de prueba siguiendo solo su línea del registro.

---

## Paso 5 · Revisión diaria de lo pendiente

**Qué es y para qué**
- Que nada se quede olvidado: ni una decisión sin fecha, ni un encargo sin parte, ni un envío sin OK.

**Cómo**
- Un script (sin IA) cada mañana, antes de que empieces tú, que escribe un resumen para el responsable de los avisos (`KIT_RESPONSABLE` o, si no, la primera fila de `areas.tsv`) o para el agente principal, si lo tienes. Está descrito; el código llegará en próximas versiones. Una parte ya se puede mirar con lo que trae el repositorio: `te-necesito --lista`, `tarea-abierta estado --carpeta <carpeta>` y `marcas/hooks-al-dia.sh`.

| Qué revisa | Alarma si… |
|---|---|
| Decisiones del panel | No tienen plazo, o el plazo ya pasó. |
| Tareas abiertas | Llevan más de 12 horas sin renovarse. |
| Avisos «te necesito» | Siguen puestos después de su límite. |
| Encargos en `bandeja/entrada/` | No tienen parte después de su plazo. |
| Envíos | Alguno no tiene su OK apuntado. |
| Equipo | Memoria libre por debajo del 20 % o disco por debajo de un umbral. |
| Sesiones | Queda alguna `PRUEBA-*` viva. |

- El resumen va a la `bandeja/entrada/` de quien lo recibe (por ejemplo, `~/trabajo/grupoa/area1/bandeja/entrada/AAAA-MM-DD_revision.md`), que lo lee lo primero y te pasa lo que te toca.

**Ejemplo**
```text
Revisión diaria
- 1 decisión sin plazo: GB3 (fichero de GRUPO B, que lleva `grupob/area1`).
- 1 encargo sin parte: grupob/area2, «presupuesto de fontanería», plazo ayer.
- Envíos: 3, los 3 con OK apuntado.
- Equipo: memoria libre 34 %, disco libre 61 GB.
- Sesiones de prueba vivas: 0.
```

**Cómo se comprueba**
- Mete a propósito una decisión sin plazo en una carpeta de prueba: la revisión la saca.

---

## Paso 6 · Actualizar zellij y Claude Code

**Qué es y para qué**
- Las versiones nuevas traen mejoras y también cambios que rompen órdenes y opciones.

**Cómo**
1. Guarda una copia del binario actual, donde quieras. Las herramientas usan `ARRANQUE_ZELLIJ` (solo el arranque), si no `KIT_ZELLIJ`, si no el `zellij` del `PATH` (capítulo 01, paso 2): si fijaste una ruta, cámbiala. El arranque avisa si la versión es anterior a la 0.45.0.
2. Prueba la versión nueva en una sesión de prueba con tus planos y tus herramientas.
3. Si todo pasa, actualiza en un momento tranquilo y reabre los grupos de uno en uno.
4. Anota en el registro cómo volver atrás.

**Ejemplo**
- Al probar una versión nueva de zellij, una orden de lectura de paneles cambia su salida. Se ajusta la herramienta en la prueba antes de actualizar de verdad.

**Cómo se comprueba**
- Tras actualizar, los puntos de color, `despertar` y el panel funcionan como antes.

---

## Paso 7 · Cerrar lo temporal

**Qué es y para qué**
- Las conversaciones de un caso y las vistas temporales se acumulan si nadie las cierra.

**Cómo**
- Conversación temporal: al cerrarse, deja una nota en la `memoria/` del dueño de su tarjeta, su historial se **archiva** (no se borra) y su pestaña sale del plano.
- Vista temporal: el barrido la mueve a `retiradas/` (capítulo 08).
- Lo que crearon los agentes y ya no sirve (temporales, cachés) se borra con lista exacta (capítulo 03, norma 7).

**Ejemplo**
- GA5 contestada → su vista va a `retiradas/` → pides cerrar su conversación → nota en `grupoa/area2/memoria/` → pestaña fuera del plano.

**Cómo se comprueba**
```bash
print -l ~/trabajo/**/_temp/*(N/)          # zsh: solo los casos que siguen abiertos, a cualquier profundidad; «(N/)»: si no hay ninguno, nada (sin él, «no matches found»)
find ~/trabajo -maxdepth 6 -type d -path '*/_temp/*' -prune -print     # lo mismo, en cualquier shell
```
