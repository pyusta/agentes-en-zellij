# plantillas/zellij

Configuración de zellij para las sesiones de grupo (`T-GA`, `T-GB`…). Tu `~/.config/zellij/config.kdl` no se toca.

## Instalar

```bash
cp plantillas/zellij/config-interior.kdl ~/trabajo/sistema/planos/
```

`planos/arrancar.sh` la usa sola si está ahí. Si no está, usa esta del repositorio (cuando se lanza desde él) o la de serie de zellij.
- El arranque la copia como `~/.local/state/agentes-zellij/grupos/config.kdl` y crea las sesiones con `--config-dir` esa carpeta: con `--config`, zellij 0.45 crea la sesión vacía, sin su plano, en un equipo donde nunca ha corrido.
- La sesión se queda con estas teclas: para engancharte a mano basta `zellij attach T-GA` (comprobado con 0.45.1).

## Qué trae

- **Teclas que no chocan con Claude Code.** zellij arranca bloqueado (`locked`): todas las teclas pasan a la conversación salvo estas.

| Tecla | Hace |
|---|---|
| Alt ← / Alt → | Pestaña anterior / siguiente (una conversación por pestaña) |
| Alt 1 … Alt 9 | Ir a la pestaña 1…9 |
| Alt g | Modo de zellij. Ahí: `d` despegar (sale sin cerrar nada), `s` desplazarse por lo anterior (`e` lo abre en tu editor), `w` sesiones (otro grupo), `f` pantalla completa, `Esc` volver |

- Fuera las de serie que chocan con Claude Code (Ctrl+T, Ctrl+O, Ctrl+B, Ctrl+G, Ctrl+S, Ctrl+P…) y Ctrl+Q, que cierra todo.
- **Tema `agentes`:** la pestaña activa en verde oscuro con texto blanco; los puntos 🟡 🟢 🔵 🔴 se ven encima.
- Sin complementos de fondo (gastan CPU en cada sesión) y sin «resucitar» sesiones cerradas con su plano viejo (`session_serialization false`).

## Cómo se comprueba

```bash
zellij --config ~/trabajo/sistema/planos/config-interior.kdl setup --check     # «Well defined»
```

- En macOS, la tecla Opción tiene que mandar Alt: en el terminal, «Opción como Meta» (Terminal) o «Esc+» (iTerm2). Si no, Alt ← no hace nada.
- Si una tecla choca con tu terminal o con otra herramienta, cámbiala en el fichero: es de nivel 3 (guia/03, norma 2), con copia `.antes-<fecha>`.

## config-pant1.kdl: la ventana (PANT2) y la segunda pantalla (PANT1)

- La configuración de las sesiones de pantalla (guia/05, paso 6): `PANT2`, la ventana de serie, y `PANT1`, si la pides. Se copia a la carpeta de planos con los `pant-*.py`; el arranque la copia como `~/.local/state/agentes-zellij/pantallas/config.kdl` y crea con ella la ventana (y `PANT1`, con `KIT_PANTALLAS`).
- Bloqueada siempre: todo pasa a la conversación de la mitad con el foco, salvo las teclas del árbol (Alt 1…9, Alt ←/→/↑/↓, Alt +/-, Ctrl Alt ←/→/↑/↓) y Ctrl Alt d (despegarse). La tabla, en guia/05, paso 6.
- Sin probar aún con zellij vivo en su forma genérica (sí la configuración de la que sale): pruébala antes en una sesión aparte (guia/05, paso 8).
