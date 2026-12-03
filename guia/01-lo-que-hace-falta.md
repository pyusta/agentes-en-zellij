# 01 · Lo que hace falta

Cada paso tiene cuatro partes: **qué es y para qué**, **cómo**, **ejemplo** y **cómo se comprueba**.

---

## Paso 1 · El ordenador principal

**Qué es y para qué**
- El equipo donde corren las conversaciones y donde trabaja el Director.
- macOS o Linux. Windows solo a través de un Linux (WSL), sin probar.
- **Las herramientas de la v0.1 están hechas para macOS** (rutas como `~/Library/Logs` y `/opt/homebrew`, `stat -f`, `chflags`, LaunchAgents). En Linux, la guía vale igual, pero las herramientas hay que adaptarlas.

**Cómo**
- Cuenta la memoria: cada conversación abierta de Claude Code ocupa memoria mientras vive.
- Mide cuánto ocupa una en tu equipo antes de abrir veinte:

```bash
# memoria (RSS, en MB) de cada proceso de Claude Code abierto
ps -axo rss=,command= | awk '/[c]laude/ {printf "%6.0f MB  %s\n", $1/1024, substr($0, index($0,$2), 60)}'
```

- Deja abiertas solo las cabezas de cada grupo (los MAIN). Las áreas arrancan **pausadas** y se despiertan cuando hace falta (capítulo 06).

**Ejemplo**
- Un portátil con 16 GB, 5 grupos, 5 MAIN abiertos y unas 20 áreas pausadas que se despiertan de 2 en 2.

**Cómo se comprueba**
- Con todo arrancado y el Director trabajando, la memoria libre no baja del 20 % durante una hora.

---

## Paso 2 · zellij 0.45.x

**Qué es y para qué**
- El multiplexor de terminal donde viven las sesiones, las pestañas y los paneles.
- La guía está probada con la serie 0.45. Otras versiones pueden cambiar órdenes y opciones.

**Cómo**
- macOS: `brew install zellij`. Si te instala otra serie, usa el binario de la 0.45.x de la página de versiones del proyecto.
- Linux: el binario de la página de versiones o `cargo install --locked zellij --version <0.45.x>`.
- Cuando funcione, **fija la versión** (por ejemplo, `brew pin zellij`). Actualizar es un cambio más: se prueba antes en una sesión aparte (capítulo 10).
- Guarda el binario en `~/.local/opt/zellij-<versión>/` para poder volver atrás.
- Dónde lo buscan las herramientas de `herramientas/`:
  - casi todas, en `/opt/homebrew/bin/zellij` (variable `Z=` al principio de cada script, `QM_ZELLIJ` en `quien-mira` y `marcas/marcas.conf`);
  - el arranque (`planos/arrancar.sh`), en `~/.local/opt/zellij-0.45.1/zellij`.
  - Si el tuyo está en otro sitio (Linux, otra 0.45.x), cambia esas rutas al instalar (paso 8).

**Ejemplo**
```bash
mkdir -p ~/.local/opt/zellij-0.45.1
cp "$(command -v zellij)" ~/.local/opt/zellij-0.45.1/zellij
```

**Cómo se comprueba**
```bash
zellij --version                              # debe decir 0.45.x
~/.local/opt/zellij-0.45.1/zellij --version   # la copia que usa el arranque
```

---

## Paso 3 · Claude Code

**Qué es y para qué**
- La herramienta de línea de órdenes que corre cada conversación.
- Cada conversación tiene un identificador (UUID) y se puede reanudar con `--resume`.

**Cómo**
- Instálalo y entra con tu cuenta siguiendo la documentación oficial de Claude Code.
- Crea un fichero de ajustes **solo para los agentes**, aparte del tuyo personal: `~/trabajo/sistema/config/claude.json`. Y lanza cada conversación con **las dos opciones**: `--settings ~/trabajo/sistema/config/claude.json --setting-sources project,local`.
  - `--settings` solo **no aísla**: se **suma** a tu `~/.claude/settings.json`, así que tus hooks, permisos y ajustes personales seguirían valiendo para los agentes.
  - `--setting-sources project,local` deja fuera tu `~/.claude/settings.json`: cada agente carga ese fichero y los `.claude/settings.json` y `.claude/settings.local.json` de su carpeta (ahí van los hooks de los puntos, capítulo 06). Los ajustes que imponga la administración del equipo, si los hay, se cargan siempre.
  - Así un cambio para los agentes no toca tu uso diario, y al revés.
- Cambia de cuenta solo desde un sitio (el área CUENTAS). Si varias conversaciones cierran o abren sesión a la vez, se pisan.

**Ejemplo**
```bash
mkdir -p ~/trabajo/sistema/config
printf '{\n  "hooks": {}\n}\n' > ~/trabajo/sistema/config/claude.json
```

**Cómo se comprueba**
```bash
claude --version
cd /tmp && claude -p "Di solo: hola" --settings ~/trabajo/sistema/config/claude.json --setting-sources project,local
```
Debe contestar. Si falla, mira la autenticación antes de seguir.

---

## Paso 4 · Utilidades

**Qué es y para qué**
- Piezas pequeñas que usan las herramientas y las plantillas.

**Cómo**
- `python3` (3.9 o más) en `/usr/bin/python3`, `jq`, `git`, `uuidgen`, `zsh`, `perl` y `bash`.
- Las herramientas de `herramientas/` están escritas en zsh, Perl y Python: los tres hacen falta aunque tu shell sea otro.
- macOS: `brew install jq`. Linux: el gestor de paquetes de tu distribución (y `zsh`, que no siempre viene).
- Las herramientas buscan `jq` en `/opt/homebrew/bin/jq`. En Linux, cambia esa ruta al instalar (paso 8).

**Cómo se comprueba**
```bash
for p in /usr/bin/python3 jq git uuidgen zsh perl bash; do printf '%-18s ' "$p"; command -v "$p" || echo "FALTA"; done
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
libre=$(vm_stat 2>/dev/null | awk '/free/ {gsub("\\.","",$3); print $3}')   # macOS; en Linux, lee /proc/meminfo
echo "páginas libres: ${libre:-sin dato}"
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
- Un navegador basado en Chromium, **aparte del del Director**, con depuración remota (CDP). Ahí viven las vistas html y lo que los agentes consultan en la web.

> **Cuidado: el puerto de depuración da control total de ese navegador.** Cualquier programa de tu equipo que llegue a él puede leer sus páginas, sus cookies y sus sesiones abiertas, y hacer clic por ti.
> - Solo en `127.0.0.1`, que es lo que hace por defecto. Nunca `--remote-debugging-address` ni abrir ese puerto en el cortafuegos.
> - Siempre con un perfil propio (`--user-data-dir`), nunca el del Director.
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
- Las órdenes de `herramientas/` dan por hecho unas carpetas concretas. Si las copias ahí, funcionan sin tocarlas (salvo las rutas de zellij y jq de los pasos 2 y 4).
- Qué trae la v0.1 y qué falta: lista en el `README.md`. Las piezas que faltan están descritas en la guía; su código llegará en próximas versiones.

**Cómo**

| Del repositorio | A tu equipo |
|---|---|
| `herramientas/despertar`, `direccion`, `quien-mira`, `caja-vacia`, `tarea-abierta`, `te-necesito` | `~/trabajo/sistema/herramientas/` |
| `herramientas/marcas/*` | `~/trabajo/sistema/marcas/` |
| `herramientas/planos/*` | `~/trabajo/sistema/planos/` |

```bash
K=/ruta/a/tu/copia/del/repositorio
mkdir -p ~/trabajo/sistema/herramientas ~/trabajo/sistema/marcas ~/trabajo/sistema/planos ~/.local/bin
cp -p "$K"/herramientas/{despertar,direccion,quien-mira,caja-vacia,tarea-abierta,te-necesito} ~/trabajo/sistema/herramientas/
cp -p "$K"/herramientas/marcas/* ~/trabajo/sistema/marcas/
cp -p "$K"/herramientas/planos/* ~/trabajo/sistema/planos/
# ya-no es la misma orden que te-necesito, llamada con otro nombre
ln -sf ~/trabajo/sistema/herramientas/te-necesito ~/trabajo/sistema/herramientas/ya-no
for f in despertar direccion quien-mira caja-vacia tarea-abierta te-necesito ya-no; do
  ln -sf ~/trabajo/sistema/herramientas/$f ~/.local/bin/$f
done
# datos del panel de decisiones (KIT_DIR, por defecto ~/agentes)
mkdir -p ~/agentes/decisiones/pestanas ~/agentes/decisiones/ordenes ~/agentes/respuestas ~/agentes/envios
chmod 700 ~/agentes          # solo tú: ahí están tus respuestas y tus OK
```

- Revisa `~/trabajo/sistema/marcas/marcas.conf`:
  - `BASE` (la raíz de las conversaciones, `~/trabajo`) y `ESTADOS` (`~/.local/state/agentes-marcas`);
  - `SESION=PRINCIPAL`: solo cuenta en el montaje con sesión de fuera (capítulo 05, paso 6);
  - `LOG`, `Z`, `JQ` y `PATH`: en Linux, cámbialos (no hay `~/Library/Logs` ni `/opt/homebrew`);
  - `PLANOS`: la carpeta de planos (`~/trabajo/sistema/planos`);
  - `KIT_RESPONSABLE` (por defecto `sistema/main`): la carpeta, bajo `~/trabajo`, del MAIN de SISTEMA, que recibe los avisos de tareas abiertas;
  - `KIT_ENTREGAR` (opcional): un programa tuyo que escriba esos avisos dentro del panel de una conversación (capítulo 06, paso 7);
  - `umask 077` ya viene puesto: los registros y estados son solo para ti.
- Si usas otra carpeta para los datos del panel, exporta `KIT_DIR=<carpeta>` en el entorno de las conversaciones.

**Ejemplo**
- Portátil con macOS y zellij instalado con `brew`: se copia todo tal cual y solo se crea `~/.local/opt/zellij-0.45.1/zellij` (paso 2).

**Cómo se comprueba**
```bash
for f in despertar direccion quien-mira caja-vacia tarea-abierta te-necesito ya-no; do printf '%-14s ' $f; command -v $f || echo FALTA; done
te-necesito --lista        # «ningún aviso puesto»
direccion --todas          # una línea por carpeta con .session-id
```
