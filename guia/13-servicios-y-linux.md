# 13 · Servicios, Linux y WSL

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

---

## Paso 1 · Lo que corre solo

**Qué es y para qué**
- Algunos vigilantes tienen que correr aunque no te acuerdes de lanzarlos. Los lanza el sistema: en macOS, **launchd** (con un LaunchAgent); en Linux, **systemd** (un servicio de usuario, con o sin temporizador).

| Vigilante | Cuándo | Para qué | Capítulo |
|---|---|---|---|
| `marcas/hooks-al-dia.sh --hacer` | cada 15 minutos | Que toda conversación tenga sus hooks y su rótulo. | 06, paso 6 |
| `marcas/marcas-foco.sh` | siempre vivo | Pasar a 🔵 lo que el Director ya vio. | 06, paso 6 |
| `herramientas/frenos/vigilante-cuota --una-vez` | cada 5 minutos | Avisar antes de quedarse sin cuota. | 11, paso 3 |
| `herramientas/telegram/puente-telegram` | siempre vivo | El puente de Telegram. | 12, paso 2 |

- Ejemplos listos para copiar, en `plantillas/servicios/` (su `LEEME.md` tiene la tabla): un LaunchAgent `local.agentes.<nombre>.plist` y una unidad de `systemd` `agentes-<nombre>.service` (con su `.timer` si es periódico) por vigilante. `<nombre>` es `hooks-al-dia`, `marcas-foco`, `vigilante-cuota` o `puente-telegram`. Lo del puente lo explica también `telegram/LEEME.md`, paso 5.
- **Poner un servicio es de nivel 3** (capítulo 03, norma 2): ejecuta un programa tuyo una y otra vez, sin que nadie lo mire. Con copia y registro, como todo.
- La orden `trabajo` (el arranque) no es un servicio: la lanzas tú desde una terminal.

---

## Paso 2 · macOS: LaunchAgents

**Cómo**
- Cada vigilante es un fichero `.plist` en `~/Library/LaunchAgents/`. Cambia `/RUTA/DE/INICIO` por tu carpeta de inicio (ruta absoluta: launchd no entiende `~`).
- `StartInterval` (segundos) para lo que va cada cierto tiempo; `KeepAlive` para lo que tiene que estar siempre vivo.
- **launchd no lee tu `PATH` ni tu `~/.zshrc`.** Lo que necesiten los vigilantes (zellij, jq, tus variables `KIT_*`) va en `EnvironmentVariables` del `.plist`, o se lanza con `/bin/zsh -c`, que sí lee `~/.zshenv`. `marcas.conf` ya añade los sitios habituales de los programas.
- **Lo que lanza launchd no hereda los permisos de tu terminal.** Si un vigilante no puede leer una carpeta (macOS protege Documentos, Escritorio, Descargas y las carpetas en la nube), dale acceso o deja esa carpeta fuera de su camino.

```bash
P=~/Library/LaunchAgents/local.agentes.hooks-al-dia.plist          # copiado de plantillas/servicios/
plutil -lint "$P"                                                  # que el fichero esté bien escrito
launchctl bootstrap gui/$(id -u) "$P"                              # cargarlo (arranca según su plist)
launchctl print gui/$(id -u)/local.agentes.hooks-al-dia | grep -E 'state|last exit'
launchctl bootout gui/$(id -u)/local.agentes.hooks-al-dia          # pararlo y descargarlo
```

**Ejemplo**
- `marcas-foco.sh` con `KeepAlive`; `hooks-al-dia.sh --hacer` con `StartInterval` 900; `vigilante-cuota --una-vez` con `StartInterval` 300.

**Cómo se comprueba**
- `launchctl print` da `last exit code = 0` (o el código que el vigilante explica en su cabecera).
- Su registro, en `~/Library/Logs/`, tiene una línea nueva tras la vuelta.

---

## Paso 3 · Linux: servicios de usuario de systemd

**Cómo**
- Cada vigilante, un `.service` (y, si va cada cierto tiempo, un `.timer`) en `~/.config/systemd/user/`.
- `%h` es tu carpeta de inicio dentro de la unidad. Las variables (`PATH`, `KIT_*`) van en líneas `Environment=`.
- Un servicio que acaba con un código que no es 0 sale como fallido. Si ese código es normal (el vigilante de cuota sale con 1 cuando avisa y con 3 sin dato), añade `SuccessExitStatus=1 3`.

```bash
systemctl --user daemon-reload
systemctl --user enable --now agentes-hooks-al-dia.timer          # copiado de plantillas/servicios/
systemctl --user list-timers | grep agentes
journalctl --user -u agentes-hooks-al-dia.service -n 20           # lo último que dijo
loginctl enable-linger "$USER"                                     # que sigan aunque cierres la sesión
```

- **Sin systemd:** lo periódico, con `cron` (`crontab -e`; por ejemplo, `*/15 * * * * $HOME/trabajo/sistema/marcas/hooks-al-dia.sh --hacer`); lo que va siempre vivo, en una pestaña de una sesión de zellij aparte.

**Cómo se comprueba**
- `systemctl --user status <servicio>` da `active` (o `inactive` con el último código bueno, si es de temporizador).
- Su registro, en `~/.local/state/agentes-logs/`, tiene una línea nueva tras la vuelta.

---

## Paso 4 · Linux y WSL: qué funciona y qué es solo de macOS

**Qué es y para qué**
- El montaje nació en macOS. En la v1.1, las herramientas buscan sus programas en el `PATH` y eligen solas las rutas de cada sistema. Lo que cambia es lo de alrededor.
- **Sin probar todavía en un Linux ni en un WSL de verdad.** Las pruebas de la v1.1 se hicieron en macOS. Las ramas de Linux (rutas de los registros, `/proc` en vez de `lsof`, `pgrep` sin `-a`, `stat` portable) están escritas y leídas, pero no se han pasado en una máquina con Linux. Las unidades de `systemd` de `plantillas/servicios/` no se han comprobado con `systemd-analyze verify`. Si lo pruebas, cuéntanos qué distribución y qué falló.

**Cómo**

| Pieza | macOS | Linux | WSL (Windows) |
|---|---|---|---|
| zellij, Claude Code y las herramientas (zsh, Perl, Python 3, jq) | Sí | Sí | Sí, dentro de WSL. |
| Registros | `~/Library/Logs` | `~/.local/state/agentes-logs` | Como Linux. |
| Servicios | LaunchAgents (paso 2) | `systemd --user` o `cron` (paso 3) | `systemd` solo si está activado (`[boot]` con `systemd=true` en `/etc/wsl.conf`); si no, `cron` o a mano. |
| Memoria libre (línea de estado, cerrojo) | El sistema (`sysctl`) | `/proc/meminfo` | `/proc/meminfo`: la de la máquina de WSL, no la de Windows. |
| Llavero (capítulo 01, paso 6) | `security` | `secret-tool` (libsecret) | Suele no haber servicio de llavero: ficheros `600` en una carpeta `700`. |
| Fichero de respuestas de solo añadir (capítulo 04) | `chflags uappnd` o `sappnd` | `sudo chattr +a` | `chattr +a`, solo en el disco de Linux de WSL. |
| Enchufes de Claude Code (capítulo 06, paso 3) | `cc-socks` dentro de `/tmp` | Mira cuál usa tu versión (`/tmp` o `/run/user/<uid>`) y pon `KIT_ENCHUFES` si hace falta. | Como Linux. |
| Permisos de los complementos de zellij | `~/Library/Caches/org.Zellij-Contributors.Zellij/` | `~/.cache/zellij/` | Como Linux. |
| Tecla Alt (capítulo 05, paso 9) | El terminal tiene que mandar Opción como Alt. | Suele llegar. | Windows Terminal se queda algunas combinaciones (Alt+Intro): cámbialas allí o en la configuración de zellij. |
| Navegador de los agentes (capítulo 08) | Chromium | Chromium | Uno sin ventana dentro de WSL. |
| Pantallas `PANT1` y `PANT2` (capítulo 05, paso 6) | Descritas | Descritas | Descritas. |

- **En WSL, todo en el disco de Linux** (`~`), nunca en `/mnt/c/…`: allí va más lento, y los permisos `600` y `700` no se aplican si no montas el disco con metadatos. Tus credenciales quedarían a la vista de cualquier programa de Windows.
- En WSL, Claude Code se instala y se lanza **dentro** de WSL, no en Windows.
- `uuidgen`: en Linux va en el paquete `uuid-runtime` o `util-linux`.
- `pgrep -a` no significa lo mismo en macOS que en Linux: si escribes tus propios scripts, mira cómo lo resuelven `direccion` y `despertar`.

**Ejemplo**
- Un portátil con Linux: se instala todo como en el capítulo 01, `systemd --user` para los vigilantes, `secret-tool` para las credenciales y `chattr +a` para el fichero de respuestas.

**Cómo se comprueba**
```bash
uname -s                                    # Darwin (macOS) o Linux (también en WSL)
grep -qi microsoft /proc/version 2>/dev/null && echo "WSL"
~/trabajo/sistema/marcas/hooks-al-dia.sh; echo $?        # 0: las herramientas encuentran sus programas
ls -d ~/.local/state/agentes-logs ~/Library/Logs 2>/dev/null   # dónde van tus registros
```
