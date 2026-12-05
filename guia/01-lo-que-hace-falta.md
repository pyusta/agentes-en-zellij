# 01 · Lo que hace falta

Cada paso tiene cuatro partes: **qué es y para qué**, **cómo**, **ejemplo** y **cómo se comprueba**.

---

## Paso 1 · El ordenador principal

**Qué es y para qué**
- El equipo donde corren las conversaciones y donde trabajas tú.
- macOS o Linux. Windows, a través de un Linux (WSL), sin probar.
- Las herramientas del kit buscan sus programas en el `PATH` y eligen solas las rutas de macOS o de Linux (registros, `stat`). Lo que solo existe en macOS (LaunchAgents, `chflags`, el llavero) tiene su equivalente en Linux: capítulo 13.

**Cómo**
- Cuenta la memoria: cada conversación abierta de Claude Code ocupa memoria mientras vive.
- Mide cuánto ocupa una en tu equipo antes de abrir veinte:

```bash
# memoria (RSS, en MB) de cada proceso de Claude Code abierto: solo los que son el programa «claude»,
# no los que llevan «claude» en una ruta o en sus argumentos (un «bash -c "claude …"», un editor con ~/.claude abierto)
ps -axo rss=,args= | awk '$2 == "claude" || $2 ~ /\/claude$/ {n++; t += $1; printf "%6.0f MB  %s\n", $1/1024, substr($0, index($0, $2), 60)}
  END {if (n) printf "%d procesos, %.0f MB de media\n", n, t/n/1024}'
```

- Deja abiertas solo las conversaciones que más uses (la cabeza de cada grupo, si la tiene). Las demás arrancan **pausadas** y se despiertan cuando hace falta (capítulo 06). Qué arranca abierto se elige en la tabla de canales, `areas.tsv` (capítulo 05, paso 3; el nombre del fichero es el de siempre).

**Ejemplo**
- Un portátil con 16 GB, 5 grupos, una conversación abierta en cada uno y unas 20 pausadas que se despiertan de 2 en 2.

**Cómo se comprueba**
- Con todo arrancado y tú trabajando, la memoria libre no baja del 20 % durante una hora.

---

## Paso 2 · zellij 0.45.x

**Qué es y para qué**
- El multiplexor de terminal donde viven las sesiones, las pestañas y los paneles.
- La guía está probada con la serie 0.45. Otras versiones pueden cambiar órdenes y opciones.

**Cómo**
- macOS: `brew install zellij`. Si te instala otra serie, usa el binario de la 0.45.x de la página de versiones del proyecto.
- Linux: el binario de la página de versiones o `cargo install --locked zellij --version <0.45.x>`.
- Cuando funcione, **fija la versión** (por ejemplo, `brew pin zellij`). Actualizar es un cambio más: se prueba antes en una sesión aparte (capítulo 10).
- Dónde lo buscan las herramientas de `herramientas/`:
  - todas, en tu `PATH` (`command -v zellij`);
  - para fijar otro binario, `KIT_ZELLIJ=<ruta>`: en el entorno o en `marcas/marcas.conf`;
  - el arranque usa `ARRANQUE_ZELLIJ`; si no está, `KIT_ZELLIJ`; si no, el del `PATH`. Avisa si es anterior a la 0.45.0;
  - `quien-mira` acepta también `QM_ZELLIJ`, que manda sobre `KIT_ZELLIJ`.
- Lo mismo con `jq`: el del `PATH`, o `KIT_JQ=<ruta>`.
- Antes de actualizar, guarda una copia del binario que funciona, donde quieras, para poder volver atrás (capítulo 10, paso 6).

**Ejemplo**
```bash
file "$(command -v zellij)"        # que sea el programa, no un envoltorio tuyo (capítulo 05, paso 7)
export KIT_ZELLIJ=/ruta/a/otro/zellij      # solo si quieres que las herramientas usen otro binario que el del PATH
```

**Cómo se comprueba**
```bash
zellij --version                   # debe decir 0.45.x
```

---

## Paso 3 · Claude Code

**Qué es y para qué**
- La herramienta de línea de órdenes que corre cada conversación.
- Cada conversación tiene un identificador (UUID) y se puede reanudar con `--resume`.

**Cómo**
- Instálalo y entra con tu cuenta siguiendo la documentación oficial de Claude Code.
- Crea un fichero de ajustes **solo para los agentes**, aparte del tuyo personal: `~/trabajo/sistema/config/claude.json`, a partir de `plantillas/claude.ejemplo.json`. Y lanza cada conversación con **las dos opciones**: `--settings ~/trabajo/sistema/config/claude.json --setting-sources project,local` (el generador de planos ya las pone; otra ruta, con `KIT_AJUSTES`).
  - `--settings` solo **no aísla**: se **suma** a tu `~/.claude/settings.json`, así que tus hooks, permisos y ajustes personales seguirían valiendo para los agentes.
  - `--setting-sources project,local` deja fuera tu `~/.claude/settings.json`: cada agente carga ese fichero y los `.claude/settings.json` y `.claude/settings.local.json` de su carpeta (ahí van los hooks de los puntos, capítulo 06). Los ajustes que imponga la administración del equipo, si los hay, se cargan siempre.
  - Así un cambio para los agentes no toca tu uso diario, y al revés.
- Qué trae la plantilla:
  - `permissions.deny`, en dos partes:
    - que los agentes no lean ni toquen `~/.credenciales/`, `~/.config/agentes-telegram/` ni `~/.config/agentes-sms/`;
    - que no toquen el fichero de respuestas (capítulo 04), sus ajustes (`~/trabajo/sistema/config/`, los `.claude/` de cada carpeta y `~/.claude/`), `marcas/`, `herramientas/` y `planos/` de `~/trabajo/sistema/`, ni los ficheros de arranque de la shell (`~/.zshenv`, `~/.zshrc`, `~/.zprofile`, `~/.bashrc`, `~/.bash_profile` y `~/.profile`).
  - Por qué: cambiar todo eso es de nivel 3 (capítulo 03). Lo haces tú, o una conversación a la que tú le quitas la regla para ese cambio y se la vuelves a poner después.
  - Estas reglas frenan las herramientas de leer y editar de Claude Code, no un `cat` ni otra orden lanzada con `Bash`: son un freno más, no el único (capítulo 03, norma 6).
  - **Ojo con las reglas de leer (`Read(…)`):** si una cubre un `CLAUDE.md`, Claude Code no lo carga (avisa con `Instruction file not loaded (a Read deny rule covers it)`) y la conversación arranca sin esas normas. Lo hemos visto en una versión reciente de Claude Code. Por eso las de la plantilla solo cubren credenciales. Si añades las tuyas, deja fuera los `CLAUDE.md` y las skills.
  - `statusLine`: la línea de estado del kit (capítulo 11). `refreshInterval` la vuelve a pintar cada 60 segundos aunque la conversación esté quieta; si tu versión no lo conoce, quítalo.
- Cambia de cuenta solo desde un sitio: tú, o una sola conversación que se encargue. Si varias conversaciones cierran o abren sesión a la vez, se pisan.

**El modo de permisos: lo eliges tú**
- Decide cuánto preguntan los agentes antes de actuar. Va en `permissions.defaultMode` de ese mismo `claude.json`.

| Modo | Qué hace | Cuándo |
|---|---|---|
| Sin poner nada | El de serie de tu versión: pregunta antes de lo que puede tener efecto. | Para empezar. Recomendado. |
| `acceptEdits` | Edita ficheros sin preguntar; lo demás, pregunta. | Cuando ya te fías de sus cambios. |
| `bypassPermissions` | No pregunta nada. | Solo si lo decides tú, sabiendo que las normas (capítulo 03) pasan a ser tu única red. |

- Los nombres de los modos cambian entre versiones: `claude --help` los lista (opción `--permission-mode`). Dentro de una conversación, la línea de abajo dice en qué modo está, y Shift+Tab los recorre. No des por hecho con qué modo arranca: depende de la versión y de tus ajustes.
- **Si eliges `bypassPermissions`**, pon en el mismo `claude.json` también `"skipDangerousModePermissionPrompt": true`:
  - Claude Code enseña un aviso («Bypass Permissions mode») hasta que lo aceptas, y guarda que lo aceptaste en `~/.claude/settings.json`.
  - Con `--setting-sources project,local` ese fichero no se lee, así que el aviso saldría **en cada arranque, en cada pestaña**.
  - `skipDangerousModePermissionPrompt` lo da por aceptado. Lo hemos visto en una versión 2.1 de Claude Code: allí se lee del fichero de `--settings`, de los ajustes de usuario, de los locales y de los de la administración, pero **no** del `.claude/settings.json` de un proyecto. En otra versión, búscalo antes en su documentación.
  - Pon el modo en este fichero, no en el `.claude/settings.json` de una carpeta: algunas versiones no aceptan desde ahí los modos que quitan confirmaciones.
  - Si ves `Bypass permissions was requested at launch and ignored`, tu versión quiere el consentimiento en `~/.claude/settings.json` (pasa, por ejemplo, con trabajos en segundo plano). Ponerlo allí vale para todo tu uso de Claude Code, no solo para los agentes: decídelo sabiéndolo.

```bash
# solo si lo has decidido: quitar las confirmaciones a los agentes, con copia antes (capítulo 03, norma 7)
F=~/trabajo/sistema/config/claude.json; A="$F.antes-bypass-$(date +%Y%m%d)"
cp -p "$F" "$A" && jq '.permissions.defaultMode = "bypassPermissions" | .skipDangerousModePermissionPrompt = true' "$A" > "$F"
```

**La confianza en la carpeta**
- La primera vez que una conversación arranca en una carpeta, Claude Code pregunta si confías en ella y avisa de que tiene **hooks** (los de los puntos de color). Léelo y elige el sí.
- En alguna versión la opción marcada de entrada es la del no («No, exit»): muévete con las flechas antes de pulsar Intro.
- Si dices que no, la conversación sigue sin confianza: sus hooks no corren y no habrá puntos.
- En las versiones recientes, aceptar la confianza en una carpeta de arriba (por ejemplo, lanzando `claude` una vez en `~/trabajo`) vale para las de debajo. Compruébalo con la tuya.

**Ejemplo**
```bash
mkdir -p ~/trabajo/sistema/config
cp -p /ruta/a/tu/copia/del/repositorio/plantillas/claude.ejemplo.json ~/trabajo/sistema/config/claude.json
jq . ~/trabajo/sistema/config/claude.json >/dev/null && echo "JSON válido"
```

**Cómo se comprueba**
```bash
claude --version
cd "$(mktemp -d)" && claude -p "Di solo: hola" --settings ~/trabajo/sistema/config/claude.json --setting-sources project,local
```
- Debe contestar. Si falla, mira la autenticación antes de seguir.
- Una carpeta nueva y vacía, no `/tmp`: `/tmp` la comparten todos los usuarios del equipo, y un `CLAUDE.md` o un `.claude/` que otro dejara ahí entraría en la prueba.
- Ojo: con `-p`, Claude Code se salta el diálogo de confianza y, si el fichero de ajustes no es válido, lo ignora sin avisar. Por eso, el `jq .` de antes.
- Las reglas `deny`, con un fichero **sin nada secreto**: `printf 'PRUEBA=1\n' > ~/.credenciales/prueba-deny.env`. En una conversación de los agentes, pide que lo lea con su herramienta de leer: tiene que negarse. Después, `rm -f -- ~/.credenciales/prueba-deny.env`.

---

## Paso 4 · Utilidades

**Qué es y para qué**
- Piezas pequeñas que usan las herramientas y las plantillas.

**Cómo**
- `python3` (3.9 o más), `jq`, `git`, `uuidgen`, `zsh`, `perl` y `bash`, todos en el `PATH`.
- Las herramientas de `herramientas/` están escritas en zsh, Perl y Python: los tres hacen falta aunque tu shell sea otro.
- macOS: `brew install jq`. Linux: el gestor de paquetes de tu distribución (`zsh` y `uuidgen` no siempre vienen; `uuidgen` va en el paquete `uuid-runtime` o `util-linux`).
- Las herramientas buscan `jq` y `zellij` en el `PATH` (paso 2), y `python3`, `perl` y `bash` también (su primera línea es `#!/usr/bin/env …`).
- Para compilar el árbol de la ventana (capítulo 05, paso 6): `curl` y un compilador de C (`cc`). macOS: `xcode-select --install`. Linux: `gcc` o `clang`. Rust no hace falta: `compilar.sh` lo instala dentro de su carpeta.
- Las de zsh llevan `#!/bin/zsh` en su primera línea. En macOS ya está ahí; en Linux, compruébalo con `ls -l /bin/zsh` y, si no existe, enlázalo a tu zsh (`sudo ln -s "$(command -v zsh)" /bin/zsh`).

**Cómo se comprueba**
```bash
for p in python3 jq git uuidgen zsh perl bash curl cc; do printf '%-10s ' "$p"; command -v "$p" || echo "FALTA"; done
python3 -c 'import sys; print(sys.version_info >= (3, 9))'      # True
```
Ninguna línea debe decir FALTA.

---

## Paso 5 · Un segundo ordenador (opcional)

**Qué es y para qué**
- Un equipo de apoyo en la misma red para lo pesado: transcribir audio, compilar, procesar ficheros grandes.
- No es imprescindible. Empieza sin él.

**Cómo**
- Acceso por SSH con una clave **protegida con frase de paso** (cargada en un agente SSH), sin entrar con la contraseña de la cuenta. Una clave sin frase de paso es una puerta abierta si alguien copia el fichero.
- Una orden que decide dónde corre cada trabajo: si el principal va justo (memoria libre por debajo del 20 % o carga alta), lo manda al secundario; si no, lo corre en local.
- Reglas: lo que va allí se cifra si lleva datos personales, se borra al acabar y el resultado vuelve al principal. Decide por escrito qué datos pueden ir y cuáles no.

**Ejemplo**
```bash
# boceto: si hay poca memoria libre, el trabajo va al secundario
if [ -r /proc/meminfo ]; then      # Linux y WSL: la memoria disponible, en % del total
  libre=$(awk '/^MemTotal:/ {t = $2} /^MemAvailable:/ {a = $2} END {if (t) printf "%d", a * 100 / t}' /proc/meminfo)
else                               # macOS: lo que el sistema considera libre (no «Pages free» de vm_stat, que casi siempre es poco)
  libre=$(memory_pressure -Q 2>/dev/null | awk -F': ' '/free percentage/ {print $2 + 0}')
fi
echo "memoria libre: ${libre:-sin dato} %"
# t=$(ssh apoyo.local 'mktemp -d') && scp -r entrada apoyo.local:"$t"/ && ssh apoyo.local "cd '$t' && ./procesar.sh" && scp -r apoyo.local:"$t"/salida ./
```

**Cómo se comprueba**
- Lanza un trabajo de prueba con datos inventados. Comprueba que el resultado vuelve y que en el secundario no queda nada.

---

## Paso 6 · Cuentas y credenciales

**Qué es y para qué**
- Las cuentas que usarán los agentes: la de Claude y las de los servicios que toquen (correo, calendario, banca en solo lectura…).

**Cómo**
- Dos sitios posibles, nunca en claro en otro lado:
  - **el llavero del sistema** (lo mejor cuando se puede): `security` en macOS, `secret-tool` en Linux;
  - **una carpeta solo tuya**, `~/.credenciales/`, con permisos `700`, y cada fichero `600`: un fichero por servicio, `~/.credenciales/<servicio>.env`.
- Los agentes las citan **por su ruta o su nombre en el llavero**, nunca por su valor. No las leen ni las imprimen: un script las carga y las usa.
- El script las lee con un **lector que no interpreta nada** (abajo). Nunca con `.` ni `source`: ejecutarían lo que hubiera en el fichero (`$`, comillas, `;`). Y nunca con `set -a`: exportaría la clave a todos los programas que lance el script. La clave va en una variable del script y se le pasa al programa por su entrada o su configuración, no por la línea de órdenes.
- Nunca en un `CLAUDE.md`, una memoria, un parte, un encargo ni en la línea de órdenes (queda en el historial del shell y en la lista de procesos).
- Cuando se pueda, cuentas o claves propias para los agentes, con el mínimo permiso (solo lectura si basta).
- Ni la carpeta ni el llavero van a la nube, a un repositorio ni a otro equipo sin decidirlo.
- **Ni el llavero ni los permisos `600` frenan a un agente que corre con tu mismo usuario:** puede leer lo mismo que tú. Lo protegen de otros usuarios y de errores; frente a los agentes, el freno son las normas (capítulo 03) y las reglas `deny` de los ajustes de los agentes (paso 3).

**Ejemplo**
```bash
# fichero: nace con permisos 600 y la clave se teclea sin verse ni quedar en el historial (vale en bash y en zsh)
mkdir -p ~/.credenciales && chmod 700 ~/.credenciales
( umask 077; : > ~/.credenciales/correo-ejemplo.env )
printf 'Usuario: '; IFS= read -r u
printf 'Clave (no se ve): '; IFS= read -rs c; echo      # IFS= : conserva los espacios del principio y del final
printf 'CORREO_USUARIO=%s\nCORREO_CLAVE=%s\n' "$u" "$c" >> ~/.credenciales/correo-ejemplo.env; unset u c

# lector seguro: saca el valor de un nombre sin interpretar nada y sin exportarlo
credencial() {   # uso: credencial <fichero> <NOMBRE>
  awk -v k="$2" 'index($0, k "=") == 1 { print substr($0, length(k) + 2); exit }' "$1"
}
clave=$(credencial ~/.credenciales/correo-ejemplo.env CORREO_CLAVE)     # dentro de un script, nunca a mano

# o llavero de macOS: «-w» al final y sin valor pide la clave sin enseñarla
security add-generic-password -a agentes -s correo-ejemplo -w
security find-generic-password -a agentes -s correo-ejemplo >/dev/null && echo "guardada"   # sin imprimirla
clave=$(security find-generic-password -a agentes -s correo-ejemplo -w)   # en un script; a mano, «-w» la imprime
```

- En Python, el mismo lector: `next(l.rstrip("\n").partition("=")[2] for l in open(f, encoding="utf-8") if l.startswith(nombre + "="))`.

**Cómo se comprueba**
```bash
stat -f '%Sp %N' ~/.credenciales ~/.credenciales/* 2>/dev/null || stat -c '%A %n' ~/.credenciales ~/.credenciales/*
```
La carpeta debe salir `drwx------` y cada fichero `-rw-------`.

---

## Paso 7 · Un navegador para los agentes (para el capítulo 08)

**Qué es y para qué**
- Un navegador basado en Chromium, **aparte del tuyo**, con depuración remota (CDP). Ahí viven las vistas html y lo que los agentes consultan en la web.

> **Cuidado: el puerto de depuración da control total de ese navegador.** Cualquier programa de tu equipo que llegue a él puede leer sus páginas, sus cookies y sus sesiones abiertas, y hacer clic por ti.
> - Solo en `127.0.0.1`, que es lo que hace por defecto. Nunca `--remote-debugging-address` ni abrir ese puerto en el cortafuegos.
> - Siempre con un perfil propio (`--user-data-dir`), nunca el tuyo.
> - En ese perfil no se entra en cuentas sensibles (banco, correo principal). Lo que necesite sesión, en otro perfil aparte para ese servicio, que se cierra al acabar.

**Cómo**
```bash
# ejemplo en macOS; en Linux, el binario de chromium
"/Applications/Chromium.app/Contents/MacOS/Chromium" \
  --remote-debugging-port=9300 \
  --user-data-dir="$HOME/.local/share/agentes/navegador-control" \
  --no-first-run &
```

**Cómo se comprueba**
```bash
curl -s http://127.0.0.1:9300/json/version | jq -r .Browser
lsof -nP -iTCP:9300 -sTCP:LISTEN      # debe escuchar solo en 127.0.0.1 (o ::1), nunca en *
```
Debe salir el nombre y la versión del navegador.

---

## Paso 8 · Instalar las herramientas del repositorio

**Qué es y para qué**
- Las órdenes de `herramientas/` dan por hecho unas carpetas concretas. Si las copias ahí, funcionan sin tocarlas.
- Qué trae el kit y qué falta: lista en el `README.md`.

**Cómo**

| Del repositorio | A tu equipo |
|---|---|
| `herramientas/marcas/*` | `~/trabajo/sistema/marcas/` |
| `herramientas/planos/*` | `~/trabajo/sistema/planos/` (la carpeta de planos) |
| Todo lo demás de `herramientas/`, con sus carpetas: `despertar`, `direccion`, `quien-mira`, `caja-vacia`, `tarea-abierta`, `te-necesito`, `panel-minimo`, `linea-estado.sh`, `frenos/`, `avisos/` y `telegram/` | `~/trabajo/sistema/herramientas/` (el puente de Telegram busca `caja-vacia` en la carpeta de encima de la suya) |
| `plantillas/zellij/config-interior.kdl` | `~/trabajo/sistema/planos/` (capítulo 05, paso 9) |
| `plantillas/zellij/config-pant1.kdl` | `~/trabajo/sistema/planos/` (la ventana; capítulo 05, paso 6) |

```bash
K=/ruta/a/tu/copia/del/repositorio
S=~/trabajo/sistema
mkdir -p "$S/herramientas" "$S/planos" ~/.local/bin
for f in "$K"/herramientas/*; do
  case "${f##*/}" in
    marcas|planos) mkdir -p "$S/${f##*/}" && cp -pR "$f"/. "$S/${f##*/}/" ;;   # estas dos, a su carpeta propia
    *) cp -pR "$f" "$S/herramientas/" ;;                                       # lo demás (con frenos/, avisos/, telegram/), a herramientas/
  esac
done
cp -p "$K"/plantillas/zellij/config-interior.kdl "$K"/plantillas/zellij/config-pant1.kdl "$S/planos/"
# ya-no es la misma orden que te-necesito, llamada con otro nombre
ln -sf "$S/herramientas/te-necesito" "$S/herramientas/ya-no"
for f in despertar direccion quien-mira caja-vacia tarea-abierta te-necesito ya-no; do ln -sf "$S/herramientas/$f" ~/.local/bin/$f; done
ln -sf "$S/planos/arrancar.sh" ~/.local/bin/trabajo          # la orden «trabajo» (capítulo 05, paso 4)
# datos del panel de decisiones (KIT_DIR, por defecto ~/agentes): solo tuyos, ahí están tus respuestas y tus OK
mkdir -p -m 700 ~/agentes
mkdir -p ~/agentes/decisiones/pestanas ~/agentes/decisiones/ordenes ~/agentes/respuestas ~/agentes/envios
```

- Si `command -v despertar` no da nada, añade `~/.local/bin` a tu `PATH` (en `~/.zshrc` o `~/.bashrc`).
- **Las variables comunes.** Con los valores de serie no hace falta tocar nada. Si cambias alguno:
  - en `~/trabajo/sistema/marcas/marcas.conf` (lo leen las herramientas de `marcas/` y `tarea-abierta`);
  - y, para las demás, en el entorno: por ejemplo, en `~/.zshenv`, que zsh lee siempre (también desde los servicios que lanzan zsh). Así lo heredan el arranque, zellij, las conversaciones y los vigilantes.

| Variable | De serie | Qué es |
|---|---|---|
| `KIT_PREFIJO` | `T-` | Prefijo de las sesiones de grupo: `T-GA`. Ninguna herramienta da por hecho un grupo concreto. |
| `KIT_PLANOS` | `~/trabajo/sistema/planos` | La carpeta de planos: `grupos.tsv`, `areas.tsv` (los canales e hilos) y los `in-<G>.kdl`. |
| `KIT_AJUSTES` | `~/trabajo/sistema/config/claude.json` | Los ajustes de los agentes (paso 3); lo usa el generador de planos. |
| `KIT_RESPONSABLE` | vacío | Quién recibe los avisos del sistema (una tarea abierta olvidada): una carpeta bajo `~/trabajo`. Vacío: la carpeta de la primera fila de `areas.tsv`. Ningún rótulo es especial. |
| `KIT_PANTALLAS` | `PANT2` | Las sesiones de pantalla que crea `trabajo`. De serie, una sola ventana (`PANT2`); `PANT2 PANT1` para una segunda pantalla (capítulo 05, paso 6). |
| `KIT_ARRANQUE` | vacío | Opcional: `abierta` o `pausada`, para todas las filas de `areas.tsv` que no traen la 4.ª columna. Vacío: la regla de siempre (capítulo 05, paso 3). |
| `KIT_ENCHUFES` | la carpeta `cc-socks` dentro de `/tmp` | Dónde abre Claude Code los enchufes de las conversaciones (capítulo 06, paso 3). |
| `KIT_DIR` | `~/agentes` | Datos del panel de decisiones y de `te-necesito`. |
| `KIT_ZELLIJ`, `KIT_JQ` | los del `PATH` | Para fijar otro binario (paso 2). |
| `KIT_LOGS` | macOS `~/Library/Logs`; Linux `~/.local/state/agentes-logs` | Dónde van los registros. |
| `KIT_ENTREGAR` | vacío | Opcional: un programa tuyo que escriba el aviso de una tarea abierta dentro del panel de la conversación (capítulo 06, paso 7). |
| `KIT_AVISO_FUERA` | vacío | Opcional: el avisador de `te-necesito` fuera de la pantalla (capítulo 12). |

- `marcas.conf` trae además `BASE` (`~/trabajo`), `ESTADOS` (`~/.local/state/agentes-marcas`), `SESION=PRINCIPAL` (solo cuenta en el montaje con sesión de fuera, capítulo 05, paso 6) y `umask 077`: los registros y estados son solo para ti.

**Ejemplo**
- Portátil con macOS y zellij instalado con `brew`: se copia todo tal cual y no se cambia ninguna variable.

**Cómo se comprueba**
```bash
for f in despertar direccion quien-mira caja-vacia tarea-abierta te-necesito ya-no trabajo; do printf '%-14s ' $f; command -v $f || echo FALTA; done
te-necesito --lista        # «ningún aviso puesto»
direccion --todas          # una línea por carpeta con .session-id
```
