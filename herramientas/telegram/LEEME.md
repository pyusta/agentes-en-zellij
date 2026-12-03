# Puente de Telegram para varios grupos

`puente-telegram` une **todas** las conversaciones del sistema (las de `areas.tsv`, de todos los grupos de `grupos.tsv`) con **un** supergrupo de Telegram con temas:

- **un tema por conversación**, con el nombre «GRUPO · ÁREA» (por ejemplo, «EMPRESA · LEGAL»);
- **espejo**: lo que escribes en el panel (👤) y lo que contesta la conversación (🤖) sale en su tema;
- **entrada**: lo que escribes en un tema llega al panel de esa conversación, pero solo si el panel enseña su línea de estado, no está trabajando y su caja de escribir está vacía. Si no, espera en una cola (que sobrevive a los reinicios) y te lo dice una vez en el tema.

Es **un solo proceso para todos los grupos**: Telegram admite un solo lector de novedades por bot, así que no se monta un puente por sesión.

---

## Lo que hace falta

- Python 3 (3.9 o posterior), zellij 0.45 o posterior y perl (para `../caja-vacia`). Funciona en macOS y en Linux (también WSL).
- `grupos.tsv` y `areas.tsv` en `KIT_PLANOS` (por defecto `~/trabajo/sistema/planos`), y en cada carpeta de conversación su `.session-id`.
- Una **línea de estado** en Claude Code (la del kit o la tuya): el puente solo teclea si la ve debajo de la caja. Por defecto busca una línea con dos ` | `; si la tuya es distinta, pon su forma en `KIT_TELEGRAM_LINEA` (una expresión regular).
- Instalado junto a las demás herramientas: `~/trabajo/sistema/herramientas/telegram/puente-telegram`, con `caja-vacia` en la carpeta de arriba.

---

## 1 · Crear el bot (BotFather)

1. En Telegram, abre **@BotFather** y escribe `/newbot`. Dale un nombre y un usuario que acabe en `bot`.
2. BotFather te da un **token**. Es la llave del bot: va **solo** al fichero del paso 3. Ni en el código, ni en la línea de órdenes, ni en un chat, ni en una captura.
3. Escribe `/setprivacy`, elige el bot y pon **Disable**: así el bot lee lo que escribes en los temas (con «Enable» solo vería las órdenes con «/»). Si lo haces administrador del grupo (paso 2), también lo lee todo.
4. Cuando lo hayas añadido a tu grupo, `/setjoingroups` → **Disable**: nadie más podrá meterlo en otros grupos.

Si el token se filtra: `/revoke` en BotFather y pon el nuevo en el fichero.

## 2 · El supergrupo con temas

1. Crea un grupo solo contigo y activa **Temas** en sus ajustes (Telegram lo convierte en supergrupo).
2. Añade el bot y hazlo **administrador** con **un solo permiso: gestionar temas** (lo necesita para crearlos). Los demás, apagados: ni borrar mensajes, ni banear, ni añadir administradores, ni invitar.
3. No añadas a nadie más. El puente **solo atiende a una persona** (la de `TELEGRAM_CHAT_ID`); lo que escriba otra se ignora.

## 3 · El fichero de configuración

Fuera del repositorio, solo para ti (carpeta 700, fichero 600):

```bash
mkdir -p ~/.config/agentes-telegram && chmod 700 ~/.config/agentes-telegram
( umask 077; nano ~/.config/agentes-telegram/bot.env )
```

```text
TELEGRAM_BOT_TOKEN=<el token de BotFather>
TELEGRAM_CHAT_ID=<tu id de usuario de Telegram>
# TELEGRAM_GRUPO=<id del supergrupo; empieza por -100> (opcional: si no, lo aprende)
```

- Otra ruta: `KIT_TELEGRAM_ENV=/ruta/al/fichero`. El puente y `../avisos/aviso-telegram` leen el mismo fichero.
- Si el fichero lo pueden leer otros (no es 600) o no es tuyo, no arrancan (código 3).
- **Tus ids**: escribe `/start` al bot en privado y cualquier cosa en el grupo, y luego `puente-telegram --ids`. Enseña tu id de usuario y el del supergrupo, sin marcar nada como leído. Con el id de usuario basta: el del grupo lo aprende el puente del primer mensaje tuyo en él.

## 4 · Preparar los temas

```bash
P=~/trabajo/sistema/herramientas/telegram/puente-telegram
$P --estado               # cada conversación: sesión, panel, tema, transcripción y cola (sin red)
$P --preparar --seco      # qué temas crearía (sin red)
$P --preparar             # los crea; se puede repetir: solo crea los que falten
```

- Cada tema nuevo recibe un primer mensaje que dice de qué conversación es.
- Conversación nueva en `areas.tsv`: vuelve a pasar `--preparar` (el servicio relee las tablas cada 5 minutos, pero no crea temas solo).
- Lo que nunca debe salir a Telegram (por ejemplo, el área de seguridad): `KIT_TELEGRAM_FUERA="sistema/seguridad"` (carpetas bajo `~/trabajo`, separadas por espacios; vale para sus subcarpetas). Ponla igual en el servicio.

## 5 · Lanzarlo como servicio

Un solo puente a la vez: si ya hay uno, el segundo sale con código 4.

### macOS (launchd)

`~/Library/LaunchAgents/local.agentes.puente-telegram.plist` (cambia `/RUTA/DE/INICIO` por tu carpeta de inicio y la carpeta de zellij por la tuya: launchd no lee tu PATH):

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>local.agentes.puente-telegram</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/python3</string><string>-I</string>
    <string>/RUTA/DE/INICIO/trabajo/sistema/herramientas/telegram/puente-telegram</string>
  </array>
  <key>EnvironmentVariables</key>
  <dict>
    <key>PATH</key><string>/RUTA/DE/ZELLIJ:/usr/bin:/bin</string>
    <key>LANG</key><string>es_ES.UTF-8</string>
  </dict>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ThrottleInterval</key><integer>30</integer>
  <key>StandardErrorPath</key><string>/RUTA/DE/INICIO/Library/Logs/agentes-telegram.err</string>
</dict>
</plist>
```

```bash
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.agentes.puente-telegram.plist   # arrancar
launchctl bootout   gui/$(id -u)/local.agentes.puente-telegram                                 # parar
```

### Linux y WSL (systemd de usuario)

`~/.config/systemd/user/agentes-puente-telegram.service`:

```ini
[Unit]
Description=Puente de Telegram de los agentes

[Service]
ExecStart=/usr/bin/python3 -I %h/trabajo/sistema/herramientas/telegram/puente-telegram
Environment=PATH=%h/.local/bin:/usr/local/bin:/usr/bin:/bin
Restart=always
RestartSec=30

[Install]
WantedBy=default.target
```

```bash
systemctl --user daemon-reload
systemctl --user enable --now agentes-puente-telegram
loginctl enable-linger "$USER"     # si quieres que siga sin tener la sesión abierta
```

- En WSL, systemd tiene que estar activado (`[boot]` → `systemd=true` en `/etc/wsl.conf`). Si no, lánzalo a mano dentro de una sesión de zellij aparte.
- El servicio tiene que ver las mismas sesiones de zellij que tú: mismo usuario y, si usas `ZELLIJ_SOCKET_DIR`, la misma.

Registro: `~/Library/Logs/agentes-telegram.log` (macOS) o `~/.local/state/agentes-logs/telegram.log` (Linux). Estado (temas, cola, posiciones): `~/.local/state/agentes-telegram/`.

---

## Cómo se comporta

- **Solo atiende a la persona dueña** (`TELEGRAM_CHAT_ID`) y **solo en su supergrupo**. Lo demás se ignora y se apunta en el registro, sin contestar.
- **Entrada al panel**:
  - busca el panel por el `.session-id` de la carpeta en la sesión de su grupo (columna SESIÓN de `grupos.tsv`; si está vacía, `KIT_PREFIJO` + CLAVE);
  - teclea solo si ve la línea de estado, no ve «esc to interrupt» (está trabajando) y `caja-vacia` dice «vacia»;
  - antes del Intro comprueba con `caja-vacia --tras` que en la caja está solo lo suyo; si no cuadra, no pulsa Intro;
  - los saltos de línea llegan como espacios, y se quitan los caracteres de control;
  - los mensajes que empiezan por `/` o `!` no se pasan (son órdenes de Claude Code o de la terminal): esas, en el panel;
  - si la conversación está pausada, no la despierta: díselo a su responsable o usa `despertar`.
- **Espejo**: lee la transcripción de cada conversación donde la guarda Claude Code (`~/.claude/projects/…`, o `CLAUDE_CONFIG_DIR`). Publica lo que escribes en el panel y las respuestas con texto; no publica lo que le tecleó el propio puente (ya está en el tema), ni los mensajes entre conversaciones ni los automáticos. Empieza por el final: no vuelca lo anterior.
- **Lo que parece una clave no sale** (contraseña:, token=, claves de API conocidas, llaves privadas): en su lugar sale «🔒». Es una red de seguridad, no una garantía.
- Si Telegram no responde, el espejo se para en esa línea y la repite en la vuelta siguiente. Si el puente estuvo parado y una conversación tiene más de 256 KB por publicar, se salta al final y lo dice.

> **Telegram es un tercero.** Lo que sale en el grupo queda en sus servidores (los grupos no van cifrados de extremo a extremo). No refleje áreas con datos delicados: déjalas en `KIT_TELEGRAM_FUERA`.

## Aviso de te-necesito por el mismo bot

`../avisos/aviso-telegram` usa el mismo fichero y manda el aviso a tu chat privado con el bot (suena en el móvil):

```bash
export KIT_AVISO_FUERA=~/trabajo/sistema/herramientas/avisos/aviso-telegram   # en el entorno de los agentes (ruta absoluta)
printf 'prueba\n' | "$KIT_AVISO_FUERA" OPRUEBA1 --seco                     # qué mandaría, sin red
```

## Cómo se comprueba

1. `puente-telegram --estado`: cada conversación con su panel y su tema.
2. Escribe «hola» en el tema de una conversación libre: en segundos aparece en su panel y su respuesta vuelve al tema.
3. Escribe en el panel de esa conversación: sale en su tema con 👤.
4. Sin red ni bot: `--seco`, o `KIT_TELEGRAM_API=http://127.0.0.1:<puerto>` con un servidor falso local.

## Lo que no hace (todavía)

- Fotos, ficheros, notas de voz: solo pasa texto.
- Temas a demanda, índice fijado o tablero de estado: un tema fijo por conversación.
- Un supergrupo por grupo: es uno para todo el sistema.
- Las órdenes con `/` o `!` desde Telegram.
- Si Claude Code cambia el formato de sus transcripciones o de su caja, el espejo o la entrada pueden dejar de ver cosas: `--estado` y el registro lo dicen.
