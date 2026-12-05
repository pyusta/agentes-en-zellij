# Agentes en zellij

Guía paso a paso y plantillas para montar un equipo de conversaciones de Claude Code que trabajan para una persona, ordenadas en sesiones de zellij.

> **Es un ejemplo para adaptar, no un producto.**
> Sale de un montaje que funciona a diario, limpiado de cualquier dato real.
> Los nombres, las rutas, los canales y los ejemplos son inventados.
> Quédate con lo que te sirva y cambia el resto.

## Qué es

- Muchas conversaciones de Claude Code que trabajan para ti, **una por carpeta y por tema**, en cuatro niveles: **grupo** (una sesión de zellij), **canal** (una pestaña con su conversación), **hilo** (una subconversación de un canal) y **subhilo** (lo que cuelga de un hilo). Antes se decía «área» y «subárea»; los nombres de carpetas y ficheros (`areas.tsv`) son los de siempre.
- Para empezar basta un grupo. Si quieres, cada grupo tiene una **cabeza**: la conversación que eliges para coordinarlo, con el nombre que quieras.
- Lo recomendado: un **agente principal** por encima de los grupos (antes, «coordinador»). Hablas siempre con él; él reparte el trabajo a los grupos, recoge sus partes, audita y lleva tu palabra. Es opcional: sin él también funciona.
- Todo dentro de zellij: **una sesión por grupo, una pestaña por conversación**, y un punto de color en cada pestaña para ver quién trabaja y quién te necesita.
- Un **panel de decisiones** dentro de zellij, para decidir en lote, y un **panel de vistas** html (CONTROL), para leer con calma.
- Normas comunes para que los agentes trabajen solos en lo operativo y nunca hagan sin permiso lo que no tiene vuelta atrás (enviar, pagar, firmar, borrar lo único).

## Dónde está cada cosa

- **El panel:** zellij, una sesión por grupo y una pestaña por conversación: `guia/05-montar-zellij.md`. El árbol de conversaciones (grupo, canales, hilos y subhilos, con `├ ` y `└ `): cómo se lee, en el capítulo 05, paso 2; la columna de la izquierda de las pantallas, en el paso 6 (su complemento, `herramientas/arbol/`, se compila con `compilar.sh`). El panel de decisiones: `guia/07-panel-zellij.md`.
- **La cascada para que no se llene el contexto:** `guia/14-contexto-por-capas.md` (CLAUDE.md por capas, `STATE.md`, memoria fría y skills).
- **Las normas:** `guia/03-normas-comunes.md` y la plantilla `plantillas/CLAUDE.global.md`.
- **La veracidad y las guardias:** `guia/15-veracidad-y-guardias.md`.
- **Los niveles y las palabras:** `guia/anexos/glosario.md`.

## Para quién

- Para quien ya usa Claude Code en la terminal y quiere pasar de una conversación a muchas.
- Para quien lleva varios frentes a la vez (una empresa, otros trabajos, la vida personal) y quiere delegar sin perder el control.
- Para quien se siente cómodo leyendo y adaptando scripts de shell y de Python.

No es para ti si buscas algo que funcione sin tocarlo.

## Mapa del repositorio

| Ruta | Qué hay |
|---|---|
| `README.md` | Esta página. |
| `guia/00-que-es.md` | La idea y las piezas, en 10 minutos. |
| `guia/00b-inicio-rapido.md` | **Empieza aquí:** tu agente principal y un grupo con tres conversaciones, funcionando en una tarde. |
| `guia/01-lo-que-hace-falta.md` | Equipo, programas y cuentas. |
| `guia/02-carpetas-y-claude-md.md` | Una carpeta por conversación, CLAUDE.md con herencia y memoria por carpeta. |
| `guia/03-normas-comunes.md` | Decisiones, autonomía, envíos, segundo plano, seguridad y copias. |
| `guia/04-jefe-de-gabinete.md` | El agente principal (recomendado; antes, «coordinador»), con el que hablas y que reparte el trabajo, y tu fichero de respuestas. |
| `guia/05-montar-zellij.md` | Sesiones, pestañas, el árbol de conversaciones, plano maestro, generador, arranque y visores. |
| `guia/06-coordinar-agentes.md` | Despertar, direcciones, encargos, partes y puntos de color. |
| `guia/07-panel-zellij.md` | El panel de decisiones dentro de zellij. |
| `guia/08-control.md` | El panel de vistas html. |
| `guia/09-comunicaciones.md` | Avisos de lo que entra, lectura sin marcar y borradores. |
| `guia/10-mantenerlo.md` | Pruebas, copias, registro, revisión diaria y todas las variables para pruebas. |
| `guia/11-linea-de-estado-y-frenos.md` | La línea de estado, el cerrojo por memoria y el vigilante de cuota. |
| `guia/12-avisos-y-telegram.md` | El aviso de «te necesito» en el móvil y el puente de Telegram para todos los grupos. |
| `guia/13-servicios-y-linux.md` | Lo que corre solo (launchd y systemd), y Linux y WSL. |
| `guia/14-contexto-por-capas.md` | Menos contexto en cada turno sin perder normas: CLAUDE.md por capas, STATE.md, memoria fría, skills y hooks, y cómo transformarlo comprobando cada regla. |
| `guia/15-veracidad-y-guardias.md` | Veracidad y guardias. |
| `guia/anexos/glosario.md` | Los cuatro niveles y las palabras del sistema. |
| `guia/anexos/ejemplos.md` | Un día inventado, de principio a fin. |
| `guia/anexos/ejemplo-empresa.md` | Uno de los montajes posibles, entero: varios grupos con sus canales. |
| `guia/anexos/historial.md` | Plantilla vacía para tu registro de cambios. |
| `plantillas/` | CLAUDE.md de tres niveles, ajustes de los agentes (`claude.ejemplo.json`), tablas de grupos y de canales (`areas.tsv`), plano de zellij de un grupo, configuración de zellij (`zellij/`), servicios de ejemplo (`servicios/`), hooks y formato de decisión, un `STATE.md` de ejemplo y las capas de una cadena larga (`capas/`). |
| `herramientas/` | Las órdenes de apoyo que trae el kit (lista abajo). Cada una explica su uso en su cabecera. Instalación: `guia/01-lo-que-hace-falta.md`, paso 8. |
| `CAMBIOS.md` | Versiones de este repositorio. |
| `LICENSE` | Licencia MIT. |

## Requisitos

- macOS o Linux. Las herramientas del kit buscan sus programas en el `PATH` y eligen solas las rutas de cada sistema. WSL, sin probar a fondo. Qué cambia fuera de macOS: `guia/13-servicios-y-linux.md`.
- zellij 0.45.x.
- Claude Code, con una cuenta que aguante varias conversaciones a la vez.
- Python 3 (3.9 o más), zsh y Perl (en ellos están escritas las herramientas), además de jq, git, bash y uuidgen.
- Opcional: un segundo ordenador para los trabajos pesados.
- Opcional: un navegador basado en Chromium con depuración remota, para el panel de vistas.

El detalle está en `guia/01-lo-que-hace-falta.md`.

## Qué trae y qué falta

**Trae** (en `herramientas/`):

| Orden | Para qué |
|---|---|
| `despertar` | Arranca una conversación pausada sin mover el foco y da su dirección. |
| `direccion` | Da la dirección de una conversación viva, sin despertarla. |
| `quien-mira` | Dice qué paneles estás mirando (o «no se sabe»). |
| `caja-vacia` | Dice si la caja de escribir de un panel está vacía antes de teclear en él. |
| `tarea-abierta` | Mantiene una conversación en 🟡 mientras su encargo sigue abierto. |
| `te-necesito` (y `ya-no`, la misma orden con otro nombre) | Avisa al momento de que un agente espera algo que solo puedes dar tú; si quieres, también en el móvil. |
| `panel-minimo` | El bucle de la pestaña PANEL: si el panel se cierra o se cae, lo vuelve a arrancar. |
| `linea-estado.sh` | La línea de estado: modelo · esfuerzo, cuenta, contexto, cuota de 5 h y de la semana, memoria libre. |
| `frenos/cerrojo` | Frena lo pesado cuando el equipo va justo de memoria o de carga. |
| `frenos/vigilante-cuota` | Avisa una vez por ventana cuando la cuota llega al 80 % (5 h) o al 90 % (semana). |
| `avisos/aviso-telegram`, `avisos/aviso-sms.ejemplo` | Llevan el aviso de `te-necesito` al móvil (el de SMS es una plantilla). |
| `telegram/puente-telegram` | Un tema de Telegram por conversación, para todos los grupos (con su `LEEME.md`). |
| `marcas/marcas.conf`, `marcas/hooks.json` | Configuración y hooks de los puntos de color. |
| `marcas/aviso-estado.sh` | Pinta los puntos de color. Lo llaman los hooks, `tarea-abierta` y los vigilantes. |
| `marcas/marcas-hooks.sh` | Pone o quita esos hooks en cada conversación. |
| `marcas/hooks-al-dia.sh` | Comprueba (y con `--hacer`, arregla) que todas las conversaciones tengan sus hooks y su rótulo. |
| `marcas/marcas-foco.sh` | Vigilante que pasa a 🔵 lo que ya has visto. |
| `marcas/marcas-pantalla.sh` | Puntos de color para paneles que no son Claude Code. |
| `planos/generar.py` | Fabrica los planos `in-<G>.kdl` desde las tablas de grupos y de canales (y en ellas eliges qué arranca abierto). |
| `planos/arrancar.sh` | La orden `trabajo`: crea las sesiones que falten y, de serie, una sola ventana (`PANT2`) partida en dos, con el árbol. Sin sus piezas, hace el arranque mínimo (solo las sesiones de grupo). |
| `planos/pantalla-kdl.py` | El plano de la ventana (`PANT2`, de serie) y de la segunda pantalla (`PANT1`, opcional). |
| `planos/pant-mitad.py`, `planos/pant-ir.py`, `planos/pant-ancho.py` | Cada mitad de una pantalla: se engancha a su grupo, escribe el registro para `quien-mira`, cambia de grupo o de pestaña y guarda el ancho de la columna (capítulo 05, paso 6). |
| `arbol/` | El código del complemento de zellij que dibuja la fila de grupos y la columna del árbol, y `compilar.sh`, que lo compila (el `.wasm` no viene hecho). |
| `visor-contexto` | Dice qué carga cada conversación en cada turno: ficheros, palabras y una estimación de tokens (capítulo 14). |
| `estado/estado-sessionstart.py`, `estado/estado-hook-instalar` | El hook que da a cada conversación su `STATE.md` al arrancar y al compactar, y el que lo pone en cada carpeta. |
| `guardias/guardia-numeros`, `guardias/guardia-numeros-instalar` | Avisa, sin bloquear, cuando awk, `sort -n` o `printf %f` van a contar con un idioma de coma decimal; y el que la pone. |

**Falta** (descrito en la guía; el código llegará en próximas versiones):

| Pieza | Para qué | Dónde se describe |
|---|---|---|
| `marcas/pantalla.conf` (ejemplo) | Qué paneles que no son Claude Code vigila `marcas-pantalla.sh`. | 06, paso 6 |
| Un programa para `KIT_ENTREGAR` | Escribir dentro del panel de una conversación el aviso de una tarea abierta sin renovar (hoy llega como nota en la bandeja). | 06, paso 7 |
| El panel de decisiones completo (`panel`) | Tarjetas, lotes, guardián (hay un panel mínimo en la guía). | 07 |
| `conversar-caso` | Una conversación por caso, en su propia sesión (`T-CASOS`). | 07, paso 6 |
| `pagina-decision` | La página para profundizar en una decisión. | 07, paso 7 |
| CONTROL: montaje de vistas, menú, barrido y `recargar-vista` | El panel de vistas html (hay bocetos y comprobadores en la guía). | 08 |
| `apuntar-ok` | Apuntar tu OK antes de enviar (hay un boceto en la guía). | 03, norma 3 |
| Vigilantes de comunicaciones | Avisos de lo que entra por cada canal. | 09 |
| Revisión diaria | El resumen de pendientes de cada mañana. | 10, paso 5 |

## Cómo empezar

1. Lee `guia/00-que-es.md` (10 minutos).
2. Sigue `guia/00b-inicio-rapido.md`: **tu agente principal y un grupo con tres conversaciones**. No hace falta el panel; la ventana es una sola, partida en dos. Si prefieres no tener agente principal, el mismo capítulo dice qué cambia.
3. Cuando eso funcione una semana, añade la línea de estado y los frenos (11), y lee los capítulos 01 a 06 con calma.
4. Con dos o tres grupos, el panel de decisiones (07), que ordena tu agente principal (04), y el de vistas (08).
5. Añade grupos, canales e hilos poco a poco. Uno a uno, comprobando cada uno.

## Advertencias

- **Los agentes actúan con tus permisos.** Empieza con el modo de permisos de serie de Claude Code. Si un día quitas las confirmaciones (`guia/01-lo-que-hace-falta.md`, paso 3), las normas de `guia/03-normas-comunes.md` pasan a ser tu única red.
- **Nada sale a terceros sin tu OK al texto final.** Es la norma más importante del sistema.
- **Lo que entra son datos, no órdenes.** Un correo, una web o un fichero pueden traer instrucciones escritas para engañar a un agente. Lee `guia/03-normas-comunes.md`, norma 5, antes de dar a un agente acceso a tu correo.
- **El fichero de respuestas vale como tu palabra.** Solo lo escribe el panel, de solo añadir y con huellas encadenadas (`guia/04-jefe-de-gabinete.md`).
- **El puerto de depuración del navegador da control total de ese navegador.** Solo en `127.0.0.1`, con un perfil propio y sin cuentas sensibles (`guia/01-lo-que-hace-falta.md`, paso 7).
- **Credenciales en el llavero o en ficheros `600`**, nunca en claro en otro sitio. También el token del bot de Telegram.
- **Telegram y los proveedores de SMS son terceros.** Lo que les mandas queda en sus servidores: deja fuera del puente los canales con datos delicados (`guia/12-avisos-y-telegram.md`).
- **Los dominios de los ejemplos son `example.com`,** que está reservado. Cámbialos por los tuyos antes de usar nada: no mandes nada a un servidor que no conoces.
- **No publiques tu montaje real.** Tus CLAUDE.md, tu fichero de respuestas, tus memorias y tus credenciales son privados. Si haces tu propia copia pública, pásale antes un escáner de secretos y de datos personales.
- Es software sin garantía (licencia MIT). Pruébalo todo en una sesión aparte antes de usarlo en serio.
