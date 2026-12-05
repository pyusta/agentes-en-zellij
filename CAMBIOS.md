# Cambios

## v1.6.1 · el clic del árbol te lleva

Dos arreglos de uso diario que salieron en la auditoría de la v1.6 (instalación nueva desde un clon):

- **Con los permisos ya dados** (la segunda vez que se crea `PANT2`, por ejemplo tras reiniciar), zellij no manda la respuesta a los permisos y los paneles del árbol se quedaban seleccionables: el primer clic solo les daba el foco y lo que escribías se perdía. Ahora dejan de ser seleccionables en cuanto les llega el primer dato de zellij, que solo llega con los permisos dados. La primera vez siguen siendo seleccionables hasta que contestas.
- **Un clic en la fila o en el árbol de la otra mitad** cambiaba esa mitad, pero el foco se quedaba en la tuya y escribías a otra conversación. Ahora el foco pasa a la conversación de la mitad en la que haces clic. Desplazar la columna con la rueda no lo mueve.
- **Probado en vivo** (macOS, zellij 0.45.1, `HOME` y zellij aislados): con los permisos ya dados, los 4 paneles quedan no seleccionables; con el foco a la izquierda, un clic en «└ HILO 1» del árbol derecho cambia la mitad derecha y le pasa el foco; la primera vez, sin permisos, los 4 son seleccionables hasta contestar y después no.

## v1.6 · una sola ventana, de serie

Lo normal es trabajar con zellij en una sola ventana. Por eso, de serie, `trabajo` abre **una sola ventana partida en dos**: a la izquierda el agente principal (el primero de `grupos.tsv`) y a la derecha otro grupo. Cada mitad lleva la fila de grupos y la columna del árbol, y un clic en el árbol o en la fila cambia esa mitad. Ya no hay que engancharse a cada grupo en su ventana.

- **`planos/arrancar.sh`:** crea de serie solo `PANT2`, la ventana, y te engancha a ella. La segunda pantalla (`PANT1`) queda opcional: `KIT_PANTALLAS="PANT2 PANT1"`. Solo pide el plano de partida de las pantallas que crea. Crea la marca `PANT2/.cuenta-leido`: lo que se ve en la ventana cuenta como leído (🔵). Sin las piezas de la ventana, avisa y hace el arranque mínimo, como antes.
- **Capítulo 00b:** la ventana entra en el inicio rápido. El paso 2 compila el árbol (`compilar.sh --instalar`, nivel 3) y copia `config-pant1.kdl`, el paso 5 hace `pant2.kdl`, y los pasos 8 y 9 cuentan la ventana, sus teclas y qué hacer si falla. Los requisitos suman `curl` y un compilador de C.
- **Capítulo 05, paso 6:** ahora trata de la ventana (`PANT2`) y el árbol, con la segunda pantalla (`PANT1`) como opción.
- **Capítulo 01:** `KIT_PANTALLAS` en la tabla de variables; `curl` y `cc` en las utilidades; `config-pant1.kdl` en la instalación.
- **README, glosario, ejemplos y `plantillas/zellij/`:** dicen lo mismo.
- **Arreglo del árbol (auditoría de la v1.6):** el complemento se hacía no seleccionable antes de pedir sus permisos, y en una instalación nueva su pregunta «Allow? (y/n)» no podía recibir el foco ni la `y`. Ahora pide los permisos y deja de ser seleccionable solo al llegar la respuesta. Las guías dicen cómo se contestan las 4 preguntas.
- **Probado en vivo** (macOS, zellij 0.45.1), siguiendo el capítulo 00b en un `HOME` y un zellij aislados, con un `claude` de mentira: `trabajo` crea `T-CO`, `T-GA` y solo `PANT2`, y te engancha a ella; las dos mitades salen con la fila y el árbol (izquierda AGENTE PRINCIPAL, derecha GRUPO A); un clic de ratón en la fila lleva esa mitad a otro grupo y un clic en el árbol cambia su conversación, sin tocar la otra; `quien-mira` da el panel de cada mitad y, al despegarte, nada; una segunda vez, `trabajo` no toca lo que ya existe; con `KIT_PANTALLAS="PANT2 PANT1"` crea también `PANT1`. El árbol era el ya compilado de la v1.5 (mismo código) con sus permisos ya dados.

### Conocido (para la v1.7)

- Probado después en vivo, en instalaciones nuevas: las 4 preguntas de permisos (clic y `y`; la segunda vez ya no salen), arrastrar la raya (el ancho se recuerda) y Ctrl Alt d. Sin probar: Linux y macOS x86_64.
- Son 4 preguntas de permisos, una por copia del complemento, y la de la fila sale cortada en una línea. Pedirlos una sola vez queda para la v1.7.
- El complemento sigue pidiendo `ChangeApplicationState` para los atajos Alt +/- del ancho.
- `compilar.sh` no se niega todavía a correr como root: hoy solo lo dice la guía (capítulo 00b, paso 2, y capítulo 05, paso 6).
- Con `KIT_PANTALLAS="PANT2 PANT1"` y sin `pant1.kdl`, el arranque hace el arranque mínimo (tampoco crea `PANT2`) y dice qué falta.

## v1.5 · la columna del árbol

Lo que faltaba de las pantallas: la columna con el árbol de conversaciones a la izquierda de cada mitad, y la fila de grupos encima.

- **`herramientas/arbol/`:** el código del complemento de zellij (Rust, para zellij 0.45.1) y `compilar.sh`, que instala Rust en una carpeta propia (versión fija, comprobando la suma de `rustup-init`), compila con `--locked` y, con `--instalar`, lo deja en `~/.config/zellij/plugins/arbol.wasm`. El `.wasm` no viene hecho: lo compilas tú. Las rutas de `pant-ir.py` y `pant-ancho.py` le llegan por la configuración del plano (`pant_ir`, `pant_ancho`).
- **`herramientas/planos/pant-mitad.py`, `pant-ir.py` y `pant-ancho.py`:** cada mitad se engancha como cliente a su grupo (nunca crea sesiones ni arranca conversaciones), escribe el registro que lee `quien-mira`, cambia de grupo o de pestaña con un clic y guarda el ancho de la columna. Con `pruebas-pantallas` (95 casos, con un zellij de mentira).
- **`planos/pantalla-kdl.py`** pasa al complemento su configuración; **`plantillas/zellij/config-pant1.kdl`**, la configuración de las sesiones de pantalla.
- **Capítulo 05, paso 6:** cómo se compila, se instala y se arranca, y cómo se lee el árbol.
- **Probado en vivo** (macOS, zellij 0.45.1), en sesiones de prueba aisladas: la fila sale con los grupos, la columna con los canales y sus hilos (├/└, ▾/▸), cada mitad se engancha a su grupo y se suelta cuando nadie mira la pantalla, y `quien-mira` lo lee.
- **Revisor del kit:** acepta en `Cargo.lock` solo las líneas `checksum = "<64 hex>"` (las sumas públicas de crates.io), y nada más de ese fichero.
- **Guardia de lo inviolable:** la carpeta de las guardias de root lo pone más difícil, pero la barrera completa contra un agente decidido es que los agentes corran con otro usuario o dentro de un sandbox (capítulo 15, paso 5). La batería son 289 casos.

### Conocido (para la v1.6)

- En vivo no se han probado el clic en la fila o en el árbol (`pant-ir.py`), arrastrar la raya de la columna (`pant-ancho.py`) ni volver a engancharse al mirar otra vez la pantalla; sí, con sus pruebas sin zellij.
- `compilar.sh`, probado en macOS arm64; Linux y macOS x86_64, sin probar.
- La primera vez, zellij pide los permisos del complemento: hay que aceptarlos en la pantalla.
- El complemento pide también `ChangeApplicationState`, que solo usan los atajos Alt +/- del ancho de la columna (arrastrar la raya no lo necesita). Quitarlo, con esos atajos, queda para la v1.6.
- Sin comprobar en vivo: que `list-sessions -n` marque «EXITED» (las pruebas lo imitan; con `session_serialization false` no quedan sesiones muertas). Que zellij acepta `--` antes de la carga de `zellij pipe`, sí: la prueba en vivo dibuja el árbol con ello.
- Si la ruta de python lleva espacios, `pant-ir.py` no despierta a la mitad al momento: la mitad ve el cambio en su vuelta siguiente (2 s).
- Un subhilo no se ve con más sangría que un hilo: el generador admite un solo `├ ` o `└ ` delante.

## v1.4 · que se cumpla: cuatro niveles, el agente principal, veracidad y guardias

Lo que aprendimos al cerrar el paso a capas: las normas tienen que poder comprobarse, y los nombres tienen que ser los mismos para todos.

- **Cuatro niveles con nombre:** grupo, canal, hilo y subhilo (antes «grupo, área y subárea»). Están en el glosario (`guia/anexos/glosario.md`) y en toda la guía. Los ejemplos son CANAL 1, └ HILO 1, CANAL 2 y CANAL 3. Carpetas, ficheros, variables y código conservan sus nombres (`areas.tsv`, `area1/`, `KIT_*`). Como «canal» ya es un nivel, el correo y el chat son «vías», y en el fichero de respuestas la 2.ª columna se llama «origen» en el texto.
- **El agente principal, recomendado** (antes «coordinador» o «jefe de gabinete»): hablas siempre con él y él reparte a los grupos y recoge sus partes. Sigue siendo opcional, pero el inicio rápido (`guia/00b`) lo monta (`T-CO`, AGENTE PRINCIPAL) y lo prueba con «Repartir». Sin él queda como alternativa.
- **El árbol de conversaciones**, explicado en el capítulo 05, paso 2: dónde sale, cómo se genera desde `areas.tsv` y cómo se lee.
- **README:** «Dónde está cada cosa» (el panel y el árbol, la cascada de contexto del capítulo 14, las normas, la veracidad y las guardias del 15, y el glosario).
- **Capítulo nuevo, `guia/15-veracidad-y-guardias.md`:**
  - `herramientas/topes/vigilante-topes`: cada día, los topes de los `CLAUDE.md` y los `STATE.md`, y que lo inviolable siga en caliente una vez; nota si hay algo y poda los lunes (`plantillas/topes.ejemplo.tsv`, `plantillas/inviolables.ejemplo.tsv` y su servicio en `plantillas/servicios/`);
  - `herramientas/veracidad/sin-fuente`: las frases con una cifra, un plazo o una norma y ninguna fuente; solo avisa;
  - `plantillas/skills/revisor-ciego/`: un subagente en limpio comprueba cada afirmación contra su fuente antes de pasártela;
  - `herramientas/veracidad/medir-correcciones`: cuenta por semana las correcciones apuntadas con la etiqueta «CORRECCIÓN ANTE EL USUARIO»;
  - `herramientas/guardias/guardia-inviolables`: un hook de Bash que DENIEGA lo claro (rm peligroso, logout, portapapeles, leer credenciales) y avisa del resto, con su instalador y su batería de pruebas. Los interruptores `APAGADO-*` los crea solo el usuario (nivel 3): la guardia deniega las órdenes que los nombran o que escriben en su carpeta, y el instalador pone una regla `deny` de Write y Edit sobre ella;
  - Codex con las mismas capas: el global como enlace, `CLAUDE.md` como respaldo de `AGENTS.md`, dónde empieza la cadena y el modelo de referencia de cada agente; y lo que no cubre (a Codex no le alcanzan los `deny`, las guardias ni los hooks; un sandbox para el día a día; sus registros son historiales).
- **Plantilla global:** en «Honestidad», la fuente en la misma frase y la etiqueta de las correcciones; en «Seguridad», nunca `logout` ni el portapapeles; en el nivel 3, los `APAGADO-*` de las guardias y cambiar `topes.tsv` o `inviolables.tsv`.
- **Sin el panel**, el OK de nivel 3 lo escribes tú en la conversación que lo necesita, y ella lo apunta con tu frase y la hora (capítulo 04).
- **Arreglado:** el capítulo 03 decía que una tabla de canales cambiada no hacía nada hasta regenerar el plano; el puente de Telegram la relee cada 300 s.

### Conocido (para la v1.5)

- La columna del árbol a la izquierda (el complemento `arbol.wasm` y `pant-mitad.py`, `pant-ir.py` y `pant-ancho.py`) no viene en el kit: el árbol se lee en la barra de pestañas de cada grupo. Un subhilo no se ve con más sangría que un hilo, porque el generador admite un solo `├ ` o `└ ` delante.
- `hooks-al-dia.sh` y el puente de Telegram no se han probado con los rótulos nuevos (consultan zellij en vivo); usan los mismos signos que antes.
- `sin-fuente` busca patrones en español; una norma sin número («su ley») no salta.
- `medir-correcciones` cuenta solo lo apuntado con la etiqueta; no hay resumen semanal automático.
- Los servicios systemd del vigilante, sin probar en Linux; el LaunchAgent, solo validado con `plutil`.
- Codex: probado con codex-cli 0.167.1 en macOS. El modelo no sabe nombrar los ficheros que ha cargado; lo que vale es el registro de la sesión.
- La guardia de lo inviolable no ve un nombre partido o construido (`APA''GADO`, `python -c`, un script): la carpeta de las guardias de root lo pone más difícil, pero la barrera completa contra un agente decidido es que los agentes corran con otro usuario o dentro de un sandbox (capítulo 15, paso 5). Tampoco ve lo que hace un script lanzado por su ruta, `python -c` por dentro ni lo que se ejecuta en otra máquina por ssh; la regla del servidor solo avisa de los hosts de `KIT_SERVIDOR_HOSTS`. Probada con su batería (289 casos) dándole el JSON a mano: no en vivo dentro de Claude Code, ni en Linux, ni en todos los modos de permisos.

## v1.3 · el contexto por capas

Lo que aprendimos al pasar todos nuestros `CLAUDE.md` a capas: las mismas normas, mucha menos carga en cada turno y nada perdido al compactar.

- **Capítulo nuevo, `guia/14-contexto-por-capas.md`.** Siete pasos:
  - medir lo que carga cada conversación;
  - las cuatro bases (reglas de una línea en caliente, STATE.md, memoria fría y skills) y a dónde va cada cosa;
  - STATE.md con su hook;
  - topes por nivel;
  - cadenas largas con `.claude/CLAUDE.md` y `claudeMdExcludes`, con su prueba en vivo;
  - cómo transformar sin perder nada: una tabla por fichero, borradores, comprobación, aplicar en seco y en tandas, y una auditoría por otra conversación;
  - veracidad con las cifras.
- **STATE.md por conversación:** `herramientas/estado/estado-sessionstart.py` lo da a cada conversación al arrancar y al compactar. `estado-hook-instalar` lo pone o lo quita sin borrar los hooks que ya hay.
- **`herramientas/visor-contexto`:** qué carga cada conversación (memoria, skills, STATE y hooks), sin contar lo excluido con `claudeMdExcludes`. Los tokens son una estimación que se calibra.
- **Guardia de números, `herramientas/guardias/`:** avisa cuando awk, `sort -n` o `printf` van a usarse con un idioma de coma decimal. Esos errores no dan ningún fallo y cambian las cifras.
- **Plantillas:** `plantillas/STATE.ejemplo.md` y `plantillas/capas/` (un `.claude/CLAUDE.md` de ejemplo y su `settings.local.json` con `claudeMdExcludes`).

### Conocido (para la v1.4)

- `claudeMdExcludes` se probó en vivo solo con rutas absolutas. Los patrones, no; el visor los compara con `fnmatch`, que se parece pero no es igual.
- El visor estima. No cuenta el prompt de Claude Code ni `~/.claude/skills`, y no aplica exclusiones a `~/.claude/CLAUDE.md` ni a las importaciones.
- La guardia de números mira el entorno con el que arrancó Claude Code, no lo que cambie después `~/.zshrc`. En Linux, sin probar.
- Lo que entra en caliente, lo que pasa al compactar y que las skills de una carpeta de arriba lleguen después del primer turno: visto en una sola versión de Claude Code y solo en macOS.
- El comprobador y el aplicador de la transformación no van en el kit, porque están atados a las rutas y tablas de un montaje. La guía cuenta qué comprueban.
- Los instaladores releen el fichero antes de reemplazarlo, pero entre la relectura y el reemplazo queda una ventana muy corta: no hay un cerrojo compartido con Claude Code.
- Un STATE.md con enlaces duros, por ejemplo hechos por una herramienta de copias de seguridad, no se inyecta: falla cerrado.

## v1.2 · una estructura general, para cualquier montaje

La pidió quien da la clase con el kit: que sirva tal cual para cualquiera, sin dar por hecho ningún grupo, área ni jefe. Gracias.

- **Nombres neutros.** Los ejemplos son GRUPO A y GRUPO B (claves `GA` y `GB`), ÁREA 1 y └ SUBÁREA 1. Las claves van sin cifras, para que un código de decisión como `GA4` no se pueda leer de dos maneras. La guía habla de ti, y no de un «Director».
- **La cabeza de cada grupo es opcional** y lleva el nombre que quieras. En `areas.tsv`, una 4.ª columna `ARRANQUE` (`abierta` o `pausada`) dice qué conversaciones arrancan abiertas: un grupo puede no tener ninguna, o tener varias. Sin la columna, todo va como antes (la primera fila, abierta), y los planos salen iguales byte a byte. `KIT_ARRANQUE` vale para las filas sin columna.
- **El coordinador de los grupos** (antes «Jefe de gabinete») también es opcional, con nombre libre (en los ejemplos, `CO`). Sin él, todo funciona: quien lleva el fichero de decisiones de cada grupo recoge las respuestas.
- **Ningún rótulo es especial** en las herramientas: el responsable que recibe los avisos es `KIT_RESPONSABLE` o, si no lo pones, la primera fila de `areas.tsv`.
- **Un aviso nuevo en el capítulo 01:** una regla `deny` de lectura que cubra un `CLAUDE.md` hace que Claude Code no lo cargue.
- **El montaje de una empresa**, el de las versiones anteriores, queda como un ejemplo entre otros: `guia/anexos/ejemplo-empresa.md`.

### Conocido (para la v1.3)

- Quien tenga su conversación principal fuera de la primera fila de `areas.tsv` tiene que poner `KIT_RESPONSABLE` o reordenar la tabla. Con las claves antiguas (`EMP`, `SIS`) y sin `grupos.tsv`, `te-necesito` da 2.
- Las rutas por defecto siguen bajo `~/trabajo/sistema/` (planos, configuración, herramientas y `comunicaciones/`): es la carpeta del kit, no un grupo.
- El fichero `guia/04-jefe-de-gabinete.md` conserva su nombre, aunque ahora trata del coordinador opcional.
- El comprobador de entregables (capítulo 08) busca los códigos por su forma y marca también cosas como `MP3` o `SHA256`: hay que mirar la línea.
- El panel mínimo, con `TERM=dumb`, sale a la primera porque falla `clear` (ya pasaba en la v1.1).
- El plano de ejemplo no se ha probado con un zellij de verdad.
- Con `--panel`, una línea de comentario del plano cambia («detrás de la cabeza» pasa a «detrás de la primera pestaña»): quien ya use PANEL verá `--comprobar` = 1 una vez.
- `conversar-caso` (capítulo 07, paso 6) saca la carpeta del caso del campo «fuente» de la tarjeta, que lo escribe un agente. Cuando se programe, tiene que validar que sea una carpeta de `areas.tsv`, sin «..» ni ruta absoluta.

## v1.1 · lo que encontraron las dos primeras pruebas de punta a punta

Dos pruebas independientes montaron la v0.1 desde cero (una con un «alumno» para una clase). Gracias a quienes las hicieron. Lo que vieron, arreglado:

- **Inicio rápido de un solo grupo** (`guia/00b-inicio-rapido.md`): un grupo y dos o tres áreas, sin gabinete, PANEL, SISTEMA ni pantallas.
- **Nada fijo de un grupo:** el prefijo de las sesiones (`KIT_PREFIJO`, «T-» por defecto), el responsable que recibe los avisos (`KIT_RESPONSABLE`, o el primer MAIN de `areas.tsv`) y la sesión testigo (la primera de `grupos.tsv`) salen de las tablas. `te-necesito` acepta cualquier clave de `grupos.tsv`.
- **Arranque:** `planos/arrancar.sh` ya no se niega si faltan las piezas de las pantallas: crea solo las sesiones de grupo. No arranca si un mismo UUID sale en dos planos. Avisa si zellij es anterior a la 0.45.0.
- **`planos/generar.py`**, de verdad: escribe un plano por grupo desde las tablas, crea los `.session-id` que faltan, nunca cambia uno que exista y se niega ante un UUID repetido. Cada pestaña usa la forma prudente: `--session-id` solo si `--resume` sale con 1.
- **🔵 leído sin visor:** `quien-mira` tiene un montaje directo (los clientes de cada sesión de grupo).
- **`hooks-al-dia.sh --hacer`** crea su carpeta de estados y ya no dice «puesto» si no ha escrito nada.
- **Modo de prueba** (`TAREA_AVISO` con sesiones `PRUEBA-*`) también en `aviso-estado.sh`.
- **`despertar`, `direccion` y `caja-vacia`:** `caja-vacia` quita las líneas en blanco del final del volcado (con la pantalla medio vacía decía «no-vista»). `despertar` avisa con el código 4 si la conversación vive sin enchufe. Ninguna herramienta lleva rutas fijas: `#!/usr/bin/env` y `command -v`.
- **Panel:** `herramientas/panel-minimo`, el bucle con trampa para Ctrl+C. Pasa `verificar_cadena` al abrirse y antes de añadir su línea.
- **Permisos:** la guía explica `skipDangerousModePermissionPrompt` (con `--setting-sources project,local` no se lee el ajuste personal) y el diálogo de confiar en la carpeta. Plantilla `plantillas/claude.ejemplo.json`.
- **Línea de estado** (`herramientas/linea-estado.sh`): modelo · esfuerzo | cuenta | ctx | 5h | 7D | memoria libre, con ⚠. Autónoma: sin red y en menos de 100 ms.
- **Frenos** (`herramientas/frenos/`): un cerrojo por memoria y carga (también como hook de los ayudantes) y un vigilante de cuota. Solo frenan o avisan: nunca cierran sesión, cambian de cuenta ni compran.
- **Avisos fuera de la pantalla** (`herramientas/avisos/`, con `KIT_AVISO_FUERA`): Telegram, y una plantilla de SMS. El aviso nunca lleva secretos ni enlaces.
- **Puente de Telegram para varios grupos** (`herramientas/telegram/`): un tema por conversación.
- **Configuración de zellij** (`plantillas/zellij/`) y **servicios** de ejemplo para launchd y systemd (`plantillas/servicios/`).
- **Linux y WSL:** sin rutas fijas de Homebrew, `stat` y registros según el sistema. Capítulo 13.
- **CSP:** una sola, sin scripts (`script-src 'none'`); lo plegable va con `<details>`. El comprobador de vistas (`comprobar-vista`, en el capítulo 08) lee la página entera con el analizador de HTML de Python. Exige la CSP exacta y `<meta charset="utf-8">` al principio, y rechaza atributos `on…`, `javascript:`, entidades raras, enlaces que no sean `data:` o `#` y caracteres invisibles.
- **Revisión de seguridad antes de publicar** (gracias a quien la hizo):
  - `aviso-estado.sh` y `tarea-abierta` comprueban que los números leídos de los ficheros de estado lo son. En zsh, una cuenta con un campo manipulado podía ejecutar órdenes. **Esto también estaba en la v0.1: actualiza.**
  - El puente y el avisador de Telegram limpian el texto antes de mandarlo y tapan muchas más formas de clave. El puente comprueba que en el grupo solo estáis tú y el bot, lee de `telegram-fuera.tsv` las áreas que nunca salen y no deja ver el token en un error.
  - `plantillas/claude.ejemplo.json` impide a los agentes tocar sus ajustes, las herramientas, los planos y los ficheros de arranque de la shell, y leer las claves de Telegram y de SMS.
  - El panel de decisiones (capítulo 07): cada campo va en una sola línea, la letra se valida, «Va a:» se repite junto a la pregunta, y no se apunta nada si el fichero de respuestas cambió mientras decidías. Lo que teclean las herramientas no vale como OK de nivel 3.
- **Guía:** referencias corregidas (ruta de zellij, enchufes, `TAREA_AVISO`, `.sin-fuera`, `--limite`, el glob de zsh, el glosario). Explica que la primera vez «No conversation found» es normal.

## v0.1 · primera versión

- Guía paso a paso, capítulos 00 a 10.
- Anexos: glosario, un día inventado de ejemplo y plantilla de historial.
- Plantillas: CLAUDE.md de tres niveles (global, grupo y área), tablas de grupos y de áreas, plano de zellij de un grupo, hooks de los puntos de color y formato de decisión.
- Herramientas de apoyo en `herramientas/`. Lo que aún falta está descrito en la guía y listado en el `README.md` («Qué trae la v0.1 y qué falta»).
- Seguridad: lo que entra son datos, no órdenes; fichero de respuestas escrito solo por el panel, de solo añadir y con huellas encadenadas; huella entera (sha256) para comparar textos; credenciales en el llavero o en ficheros 600; puerto CDP solo en 127.0.0.1; CSP en las vistas y comprobadores de vistas y de entregables; panel que filtra los caracteres de control y valida los códigos de las tarjetas; IMAP con el certificado verificado; marca «[IA]» en lo que escribe la IA.
- Última revisión de seguridad: cambiar planos, el generador, el arranque o los scripts que llaman los hooks es de nivel 3; los agentes arrancan con `--settings` y `--setting-sources project,local` (solo `--settings` se suma a `~/.claude/settings.json`); el OK del Director cubre el texto y el destinatario (`textos` = `{titulo, para, texto}`, y antes de enviar se comprueban la huella entera, el texto y el destinatario); el filtro de invisibles cubre Cf, Co, Cn, Zl, Zp y los de control salvo tabulador y salto de línea; el generador de la guía no admite un `.session-id` repetido. `te-necesito` filtra por categoría (Cc salvo tabulador y salto de línea, Cf, Co, Cn, Cs, Zl y Zp), sin invisibles escritos tal cual en el código.

## Conocido (para la v1.2)

- `T-CASOS`: falta su fila en la tabla de temporales y su sitio en el arranque. `conversar-caso` tendrá que validar el código y lanzar zellij sin variables `ZELLIJ*` ni `CLAUDE*`; la guía ya lo pide.
- Sin probar con Claude Code real: hooks, enchufes, `--resume`, la línea de estado y la confianza en la carpeta. Probado con un claude falso y leyendo el binario.
- Sin probar en un Linux ni un WSL de verdad: solo revisado y con `/proc` simulado. Las unidades de `plantillas/servicios/`, sin pasar por `systemd-analyze verify`.
- `hooks-al-dia.sh` y `marcas-hooks.sh` reconocen una conversación por «--resume <uuid>» escrito seguido, como lo escribe `generar.py`. Un plano hecho a mano con `args "--resume" "<uuid>"` en dos trozos no cuenta.
- zellij 0.45.1: sin `~/.config/zellij/config.kdl`, `--config … attach -b … --default-layout` puede crear la sesión vacía. `arrancar.sh` lo esquiva con `--config-dir` y, si aun así pasa, avisa y sale con 3.
- Montaje directo de `quien-mira`: cualquier cliente enganchado cuenta como «se ve», también una ventana tapada o minimizada.
- Cupos de la línea de estado: son los de la última respuesta de cada conversación. Con varias cuentas hace falta un `KIT_CUOTA_JSON` por cuenta.
- El puente de Telegram solo pasa texto y no despierta las conversaciones pausadas. Los avisos que salen fuera de la pantalla no tienen «ya-no».
- Descritos en la guía, aún sin código en el kit: el panel de decisiones completo, CONTROL, los vigilantes de correo y la revisión diaria.
- De la revisión de seguridad de la v1.1, para la v1.2:
  - el aviso del modo sin permisos tiene que ampliarse (lo que entra por correo o por una web; los `deny` de lectura no frenan a `Bash`), con un `allow` estrecho de ejemplo;
  - lo que teclean las herramientas en un panel tiene que llevar delante de quién viene;
  - `vigilante-cuota` tiene que salir con un código propio ante una fecha imposible;
  - el motivo de `tarea-abierta` hay que limpiarlo por categorías Unicode, también al leerlo;
  - el puente no debe pulsar Intro sobre un texto que no tecleó él, y tiene que exigir que el panel sea de `claude`;
  - el filtro de claves de Telegram busca formas conocidas: una clave sin etiqueta, partida en líneas o con las letras espaciadas pasa, y en español tapa de más («la contraseña es segura»). Borrar lo que no es texto puede romper los emoji más nuevos o los compuestos. La limpieza está copiada en tres ficheros, sin un módulo común;
  - lo que se escribe en el grupo mientras el puente no lo ha comprobado se pierde, y alguien que entre y salga en menos de 5 minutos no se ve;
  - `comprobar-vista` no es el analizador del navegador y, para compensar, es estricto: una vista con emojis compuestos o muy nuevos, o con una dirección escrita como texto, no pasa. Va en la guía, todavía no en `herramientas/`. El boceto del panel solo se ha probado con bash 3.2;
  - el puente aún no pone `[telegram]` delante de lo que teclea, aunque la norma ya está en el capítulo 07; falta también en `plantillas/CLAUDE.global.md` y en el capítulo 06;
  - el filtro de Telegram no tapa frases como «la contraseña del wifi es…» y no quita todos los caracteres que no se ven (marcas combinadas y otros «ignorables»). Quien se cuele en el grupo puede ver hasta 5 minutos de espejo antes de que el puente lo note;
  - `comprobar-vista` aún deja pasar `image-set`, un `fill` con escape, `data:text/html` y `xml:base` (la CSP los para);
  - que ningún agente pueda teclear en la pestaña PANEL: hoy es una norma; la defensa de verdad (el panel en una sesión o ventana que los agentes no controlen) llega en la v1.2;
  - y una lista de cosas menores: correo enmascarado en la línea de estado, `mktemp` y `flock` en más sitios, caché de cuota por cuenta, la ruta de `python3` en los plist, `UMask` en los servicios, y las referencias viejas de la guía.
