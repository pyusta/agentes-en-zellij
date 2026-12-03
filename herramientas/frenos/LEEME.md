# Frenos: cerrojo por memoria y vigilante de cuota

Dos herramientas que **solo frenan o avisan**. Ninguna cierra la sesión, cambia de cuenta, compra créditos ni cierra procesos. Funcionan en macOS, Linux y WSL.

Se instalan en `~/trabajo/sistema/herramientas/frenos/`, junto a `linea-estado.sh`, que va en `~/trabajo/sistema/herramientas/`.

## `cerrojo`: no lanzar más cuando el equipo va justo

Sale con **1**, y dice por qué, si se cumple una de estas dos cosas:

- La memoria libre baja de `KIT_MEMORIA_MIN` (por defecto, 20 %).
- La carga media de 1 minuto pasa de `KIT_CARGA_MAX` (por defecto, 1,5 × núcleos; con `0` no se mira la carga).

Si no, sale con **0**. Si no puede medir nada, sale con **3** y deja pasar.

```sh
cerrojo --estado                                 # cómo está: memoria libre y carga, con sus límites
cerrojo || { echo "lo dejo para luego"; exit 0; }   # delante de una tarea pesada
```

**Hook para los ayudantes.** Si el cerrojo frena, Claude no lanza el ayudante y lee el motivo. Se pone en el fichero de ajustes de los agentes, dentro de `"hooks"`:

```json
"PreToolUse": [
  { "matcher": "Agent|Task",
    "hooks": [ { "type": "command", "command": "$HOME/trabajo/sistema/herramientas/frenos/cerrojo --hook", "timeout": 10 } ] }
]
```

- Cada frenazo queda en `agentes-frenos.log`, con la carpeta de la conversación. Está en `~/Library/Logs` en macOS y en `~/.local/state/agentes-logs` en Linux y WSL.
- `KIT_CERROJO=0` lo apaga.

## `vigilante-cuota`: avisar antes de quedarse sin cuota

Avisa **una sola vez por ventana** en dos casos:

- La ventana de 5 h llega a `KIT_AVISO_5H` (por defecto, 80 %).
- La semana llega a `KIT_AVISO_7D` (por defecto, 90 %).

El aviso sale con `te-necesito`, si lo encuentra, y se quita solo cuando esa ventana se renueva. Además queda siempre en `agentes-cuota.log` y en la salida.

- **De dónde lee.** Del fichero de caché `KIT_CUOTA_JSON` (por defecto, `~/.local/state/agentes-cuota/cuota.json`). Lo llena `linea-estado.sh` con lo que le pasa Claude Code: no hay ninguna llamada a la red. El formato está en la cabecera de `linea-estado.sh`.
- **Hace falta** que la línea de estado esté puesta y que al menos una conversación con suscripción haya hablado. Sin caché, el vigilante dice «sin dato» y no avisa.
- **Para que corra solo.** `vigilante-cuota --una-vez` cada 5 min: en macOS con launchd (`StartInterval` 300) y en Linux con un temporizador de systemd. Si un servicio de systemd lo marca como fallido, añádele `SuccessExitStatus=1 3`.
- **Desde una conversación.** `vigilante-cuota --hasta-aviso` como tarea de fondo. Sale con el primer aviso nuevo y la conversación te lo cuenta.
- `vigilante-cuota --estado` dice qué ve, sin avisar ni guardar nada.
- **Grupo del aviso.** Es `KIT_AVISO_GRUPO`. Si no está puesta, el del responsable: la fila de `KIT_RESPONSABLE` en `areas.tsv` o, si no está, la primera fila. Ningún rótulo es especial.

**Códigos de salida de `--una-vez`:**

| Código | Qué significa |
| --- | --- |
| 0 | Nada nuevo |
| 1 | Aviso nuevo |
| 3 | Sin dato |
| 4 | No puede guardar su estado, y entonces no avisa |
