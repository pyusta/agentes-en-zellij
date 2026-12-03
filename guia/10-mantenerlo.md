# 10 · Mantenerlo

Lo lleva el MAIN de SISTEMA. Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

---

## Paso 1 · Las pruebas, siempre aparte

**Qué es y para qué**
- Un sistema con veinte conversaciones vivas no se arregla en caliente. Cada cambio se prueba antes donde no puede romper nada.

**Cómo**
- **Sesiones de prueba** con el prefijo `PRUEBA-`, creadas desde fuera de zellij y borradas al acabar (capítulo 05, paso 8).
- **Carpetas de prueba**: las herramientas aceptan variables para apuntar a otra carpeta u otra sesión. Así se prueba con datos inventados:

| Herramienta | Variables para pruebas |
|---|---|
| `te-necesito`, `ya-no` | `TE_NECESITO_BASE` (o `KIT_DIR`) |
| `quien-mira` | `QM_FUERA`, `QM_PREFIJO`, `QM_ZELLIJ`, `QM_REGISTRO`, `QM_PANTALLAS`, `QM_CANARIO` |
| `despertar` | `DESPERTAR_ESTABLE`, `DESPERTAR_ESPERA`, `DESPERTAR_PREFIJO`, `DESPERTAR_SOCKS` |
| `marcas/aviso-estado.sh` | `MARCAS_SESION`, `TAREA_PRUEBA_DIR` |
| `tarea-abierta` | `TAREA_AVISO` (con una sesión `PRUEBA-*`) |
| `marcas/hooks-al-dia.sh` | `HAD_PLANOS`, `HAD_NOMBRES`, `HAD_SIN_VIVAS=1` |
| `marcas/marcas-pantalla.sh` | `MARCAS_PANTALLA_SESION` |
| `planos/arrancar.sh` | `ARRANQUE_PLANOS`, `ARRANQUE_PREFIJO`, `ARRANQUE_REGISTRO`, `ZELLIJ_SOCKET_DIR` |
| `planos/pantalla-kdl.py` | `PK_WASM`, `PK_REAL`, `PANT_REGISTRO` |

- En los planos de prueba, `claude` se cambia por un marcador (`echo listo; sleep 600`).
- Nunca se prueba sobre la sesión, la carpeta o la cuenta reales.

**Ejemplo**
```bash
PRB=$(mktemp -d)                                        # carpeta de prueba nueva, solo tuya
mkdir -p "$PRB"/decisiones/ordenes                       # te-necesito no crea la carpeta: falla cerrado
TE_NECESITO_BASE="$PRB"/decisiones te-necesito --nuevo "prueba" --grupo SIS --limite "DD-MM 10:00"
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
Comprobado: reabierto T-EMP; 4 pestañas (MAIN, CONTABILIDAD, LEGAL, VENTAS); CONTABILIDAD recuerda su último encargo.
```

**Cómo se comprueba**
- El Jefe de gabinete revisa que cada parte de un cambio lleve su «Comprobado:» (capítulo 04).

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
| AAAA-MM-DD 19:20 | MAIN SISTEMA | Pestaña PANEL en el plano de GABINETE | in-GAB.kdl (carpeta de planos) | generar.py.antes-pestana-panel-<fecha> | copiar la .antes, regenerar y reabrir T-GAB | PANEL se ve y vuelve a salir tras cerrarlo |
```

**Cómo se comprueba**
- Elige un cambio cualquiera de la semana pasada y deshazlo en una sesión de prueba siguiendo solo su línea del registro.

---

## Paso 5 · Revisión diaria de lo pendiente

**Qué es y para qué**
- Que nada se quede olvidado: ni una decisión sin fecha, ni un encargo sin parte, ni un envío sin OK.

**Cómo**
- Un script (sin IA) cada mañana, antes de que empiece el Director, que escribe un resumen para el Jefe de gabinete. Está descrito; el código llegará en próximas versiones. Una parte ya se puede mirar con lo que trae el repositorio: `te-necesito --lista`, `tarea-abierta estado --carpeta <carpeta>` y `marcas/hooks-al-dia.sh`.

| Qué revisa | Alarma si… |
|---|---|
| Decisiones del panel | No tienen plazo, o el plazo ya pasó. |
| Tareas abiertas | Llevan más de 12 horas sin renovarse. |
| Avisos «te necesito» | Siguen puestos después de su límite. |
| Encargos en `bandeja/entrada/` | No tienen parte después de su plazo. |
| Envíos | Alguno no tiene su OK apuntado. |
| Equipo | Memoria libre por debajo del 20 % o disco por debajo de un umbral. |
| Sesiones | Queda alguna `PRUEBA-*` viva. |

- El resumen va a `~/trabajo/gabinete/jefe/bandeja/entrada/AAAA-MM-DD_revision.md`. El Jefe lo lee el primero (capítulo 04, paso 5).

**Ejemplo**
```text
Revisión diaria
- 1 decisión sin plazo: PROF2 (dueño: MAIN PROFESIONAL).
- 1 encargo sin parte: personal/casa, «presupuesto de fontanería», plazo ayer.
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
1. Guarda el binario actual (`~/.local/opt/<programa>-<versión>/`). Ojo: las herramientas llevan escrita la ruta del binario de zellij (capítulo 01, paso 2); si cambias de versión, cámbiala en ellas (por ejemplo, `zellij-0.45.1` en `arrancar.sh`).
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
- Conversación temporal: al cerrarse, deja una nota en la `memoria/` de su dueño, su historial se **archiva** (no se borra) y su pestaña sale del plano.
- Vista temporal: el barrido la mueve a `retiradas/` (capítulo 08).
- Lo que crearon los agentes y ya no sirve (temporales, cachés) se borra con lista exacta (capítulo 03, norma 7).

**Ejemplo**
- EMP5 contestada → su vista va a `retiradas/` → el Director pide cerrar su conversación → nota en `empresa/legal/memoria/` → pestaña fuera del plano.

**Cómo se comprueba**
```bash
ls ~/trabajo/*/_temp/ 2>/dev/null     # solo los casos que siguen abiertos
```
