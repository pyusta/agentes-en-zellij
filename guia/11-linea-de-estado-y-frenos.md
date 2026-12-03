# 11 · La línea de estado y los frenos

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

Piezas de este capítulo (instalación: capítulo 01, paso 8):
- `herramientas/linea-estado.sh` → `~/trabajo/sistema/herramientas/linea-estado.sh`;
- `herramientas/frenos/cerrojo` y `herramientas/frenos/vigilante-cuota` → `~/trabajo/sistema/herramientas/frenos/` (con su `LEEME.md`).

> **Nada de esto cierra la sesión, cambia de cuenta, compra créditos ni cierra procesos.** Solo enseña, frena lo que vas a lanzar o avisa. Tampoco llama a la red: lee lo que le pasa Claude Code.

---

## Paso 1 · La línea de estado

**Qué es y para qué**
- Una línea debajo de la caja de escribir de cada conversación, con seis datos. De un vistazo sabes con qué modelo trabaja, cuánto lleva gastado y si el equipo va justo.

```text
modelo · esfuerzo | cuenta | ctx N % | 5h N % (HH:MM) | 7D N % (día HH:MM) | RAM N % libre
```

| Dato | Qué es | De dónde sale |
|---|---|---|
| modelo · esfuerzo | El modelo de esa conversación y su nivel de esfuerzo. | Lo que le pasa Claude Code. |
| cuenta | El correo de la cuenta con la que trabaja (`–` si no se sabe). | El `.claude.json` de tu carpeta de inicio (o de `CLAUDE_CONFIG_DIR`). `KIT_CUENTA` pone otro rótulo. |
| ctx | Cuánto de su memoria de trabajo (el contexto) lleva usado. | Lo que le pasa Claude Code. |
| 5h | Lo gastado de la ventana de 5 horas y a qué hora se renueva. | Claude Code, solo con suscripción y después del primer mensaje; o la caché de cuota (paso 3). |
| 7D | Lo gastado de la semana y cuándo se renueva. | Igual que 5h. |
| RAM | La memoria libre del equipo. | macOS: el sistema (`sysctl`); Linux y WSL: `/proc/meminfo`. |

- Pone ⚠ delante del dato cuando:
  - la ventana de 5 horas llega al 80 % (`KIT_AVISO_5H`);
  - la semana llega al 90 % (`KIT_AVISO_7D`);
  - la memoria libre baja del 25 % (`KIT_AVISO_RAM`).
- Otros avisos: `5h sin límite` (si tu plan no tiene ventana de 5 horas; solo sale si lo marcas con `KIT_5H_SIN_LIMITE=1`) y `⚠ cuota sin actualizar (N min)` (el dato de la caché tiene más de 10 minutos; `KIT_CUOTA_VIEJA`).
- **Empieza siempre por el modelo y separa los datos con « | ».** Otras herramientas lo usan para saber que el panel está vivo (por ejemplo, el puente de Telegram del capítulo 12 solo teclea en un panel que enseña su línea). No cambies ese formato sin mirar quién lo lee.

**Cómo**
- Va en `statusLine` del fichero de ajustes de los agentes, `~/trabajo/sistema/config/claude.json`. La plantilla `plantillas/claude.ejemplo.json` ya la trae:

```json
"statusLine": {
  "type": "command",
  "command": "$HOME/trabajo/sistema/herramientas/linea-estado.sh",
  "padding": 0,
  "refreshInterval": 60
}
```

- `refreshInterval` (segundos) la vuelve a pintar aunque la conversación esté quieta. Si tu versión de Claude Code no lo conoce, quítalo.
- Para cambiar un umbral, pon la variable delante de la orden: `"command": "KIT_AVISO_5H=70 $HOME/trabajo/sistema/herramientas/linea-estado.sh"`.
- Necesita `jq` o, si no lo hay, `python3`.
- **Ojo con las capturas de pantalla:** la línea enseña el correo de tu cuenta. Si vas a compartir capturas, pon `KIT_CUENTA` con otro rótulo.
- Cambiar los ajustes de los agentes es de nivel 3 (capítulo 03, norma 2): con copia `.antes`. Entra en cada conversación al reiniciarla.

**Ejemplo** (inventado)
```text
Opus 5.5 · high | persona@example.com | ctx 17 % | ⚠ 5h 82 % (14:00) | 7D 63 % (sáb 17:00) | RAM 38 % libre
```

**Cómo se comprueba**
```bash
# a mano, con un JSON inventado (KIT_CUOTA_GUARDAR=0: no toca la caché de cuota)
echo '{"model":{"display_name":"Opus"},"effort":{"level":"high"},"context_window":{"used_percentage":17}}' \
  | KIT_CUOTA_GUARDAR=0 ~/trabajo/sistema/herramientas/linea-estado.sh; echo
```
- Sale una línea que empieza por `Opus · high | …`.
- En una conversación, la línea sale debajo de la caja. Los datos de 5h y 7D aparecen después del primer mensaje (con suscripción).

---

## Paso 2 · El cerrojo: no lanzar más cuando el equipo va justo

**Qué es y para qué**
- Cada conversación y cada ayudante gasta memoria. Si el equipo va justo, lanzar más lo ahoga y todo va lento, también para el Director.
- `cerrojo` dice si se puede lanzar algo pesado ahora. **Solo frena lo que va a empezar**: no cierra ni pausa nada.

**Cómo**
- Sale con:
  - `1` (frena, y dice por qué) si la memoria libre baja de `KIT_MEMORIA_MIN` (20 %) o la carga media de 1 minuto pasa de `KIT_CARGA_MAX` (1,5 veces los núcleos; con `0`, no mira la carga);
  - `0` si se puede;
  - `3` si no puede medir nada: deja pasar y lo dice.
- `KIT_CERROJO=0` lo apaga.

```bash
~/trabajo/sistema/herramientas/frenos/cerrojo --estado                  # cómo está: memoria libre y carga, con sus límites
~/trabajo/sistema/herramientas/frenos/cerrojo || exit 0                 # delante de lo pesado, en un script tuyo
```

- **Hook para los ayudantes.** Si lo pones, Claude Code pregunta al cerrojo antes de lanzar un ayudante (su herramienta `Agent`). Si frena, no lo lanza y la conversación lee el motivo. Va en `claude.json`, dentro de `"hooks"`:

```json
"hooks": {
  "PreToolUse": [
    { "matcher": "Agent|Task",
      "hooks": [ { "type": "command", "command": "$HOME/trabajo/sistema/herramientas/frenos/cerrojo --hook", "timeout": 10 } ] }
  ]
}
```

- Cada frenazo del hook queda en el registro `agentes-frenos.log` (macOS `~/Library/Logs`; Linux y WSL `~/.local/state/agentes-logs`), con la carpeta de la conversación.
- Añadir un hook es de nivel 3 (capítulo 03, norma 2): copia `.antes` de `claude.json`, y comprueba que sigue siendo JSON válido (`jq .`).

**Ejemplo**
- Con la memoria libre al 15 %, LEGAL pide un ayudante para leer cien correos. El hook frena: LEGAL lo dice en su parte y lo deja para luego.

**Cómo se comprueba**
```bash
KIT_MEMORIA_MIN=99 ~/trabajo/sistema/herramientas/frenos/cerrojo; echo $?     # 1: frena (casi nunca hay un 99 % libre)
~/trabajo/sistema/herramientas/frenos/cerrojo; echo $?                        # 0 en un equipo con holgura
```

---

## Paso 3 · El vigilante de cuota: avisar antes de quedarse sin cuota

**Qué es y para qué**
- Si la cuenta llega al límite, todas las conversaciones se paran a la vez. Mejor saberlo antes.
- `vigilante-cuota` avisa **una sola vez por ventana** cuando la de 5 horas llega al 80 % (`KIT_AVISO_5H`) o la semana al 90 % (`KIT_AVISO_7D`).

**Cómo**
- **De dónde lee.** De la caché de cuota, `KIT_CUOTA_JSON` (de serie, `~/.local/state/agentes-cuota/cuota.json`). La escribe la propia línea de estado con lo que le pasa Claude Code. **Sin la línea de estado puesta no tiene dato** (y hace falta que al menos una conversación con suscripción haya hablado).
- **Cómo avisa.** Con `te-necesito` (sale en el panel y, si lo tienes, fuera de la pantalla: capítulo 12), y siempre en el registro `agentes-cuota.log` y en su salida. El aviso de `te-necesito` se quita solo cuando esa ventana se renueva.
- El grupo del aviso: `KIT_AVISO_GRUPO`; si no lo pones, el del responsable (`KIT_RESPONSABLE` o la primera fila `MAIN` de `areas.tsv`).
- **Dos formas de lanzarlo:**
  - solo, cada 5 minutos: `vigilante-cuota --una-vez` con un LaunchAgent (macOS) o un temporizador de `systemd` (Linux). Ejemplos en `plantillas/servicios/` (capítulo 13). En `systemd`, si lo marca como fallido, añade `SuccessExitStatus=1 3` a su servicio;
  - desde una conversación: `vigilante-cuota --hasta-aviso` como tarea de fondo. Sale con el primer aviso nuevo, y la conversación te lo cuenta.
- `vigilante-cuota --estado` dice qué ve, sin avisar ni guardar nada.
- Códigos de `--una-vez`: `0` nada nuevo · `1` aviso nuevo · `3` sin dato · `4` no puede guardar su estado (entonces no avisa, para no repetir el aviso en cada pasada).

**Ejemplo**
- A las 11:40 la ventana de 5 horas llega al 81 %. En el panel sale «TE NECESITAN»: cuota de 5 h al 81 %, se renueva a las 14:00. El Director decide qué conversaciones esperan.

**Cómo se comprueba**
```bash
~/trabajo/sistema/herramientas/frenos/vigilante-cuota --estado     # lo que ve; «sin dato» si aún no hay caché
```

---

## Lo que no hacen bien (límites conocidos)

- Los datos de 5h y 7D son los de la **última respuesta** de cada conversación: una conversación parada enseña su último dato, no el de ahora.
- Con **varias cuentas** a la vez, hace falta un `KIT_CUOTA_JSON` distinto para cada una (por ejemplo, una variable delante de la orden de la línea de estado de cada cuenta).
- «5h sin límite» solo sale si lo marcas (`KIT_5H_SIN_LIMITE=1`).
- El cerrojo mide la memoria y la carga del equipo donde corre. Si mandas trabajos a un segundo ordenador (capítulo 01, paso 5), allí hace falta otro.
