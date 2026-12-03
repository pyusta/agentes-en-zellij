# Cambios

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
