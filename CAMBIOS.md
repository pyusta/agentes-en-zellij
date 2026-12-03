# Cambios

## v0.1 · primera versión

- Guía paso a paso, capítulos 00 a 10.
- Anexos: glosario, un día inventado de ejemplo y plantilla de historial.
- Plantillas: CLAUDE.md de tres niveles (global, grupo y área), tablas de grupos y de áreas, plano de zellij de un grupo, hooks de los puntos de color y formato de decisión.
- Herramientas de apoyo en `herramientas/`. Lo que aún falta está descrito en la guía y listado en el `README.md` («Qué trae la v0.1 y qué falta»).
- Seguridad: lo que entra son datos, no órdenes; fichero de respuestas escrito solo por el panel, de solo añadir y con huellas encadenadas; huella entera (sha256) para comparar textos; credenciales en el llavero o en ficheros 600; puerto CDP solo en 127.0.0.1; CSP en las vistas y comprobadores de vistas y de entregables; panel que filtra los caracteres de control y valida los códigos de las tarjetas; IMAP con el certificado verificado; marca «[IA]» en lo que escribe la IA.
- Última revisión de seguridad: cambiar planos, el generador, el arranque o los scripts que llaman los hooks es de nivel 3; los agentes arrancan con `--settings` y `--setting-sources project,local` (solo `--settings` se suma a `~/.claude/settings.json`); el OK del Director cubre el texto y el destinatario (`textos` = `{titulo, para, texto}`, y antes de enviar se comprueban la huella entera, el texto y el destinatario); el filtro de invisibles cubre Cf, Co, Cn, Zl, Zp y los de control salvo tabulador y salto de línea; el generador de la guía no admite un `.session-id` repetido. `te-necesito` filtra por categoría (Cc salvo tabulador y salto de línea, Cf, Co, Cn, Cs, Zl y Zp), sin invisibles escritos tal cual en el código.

## Conocido (para la v1.1)

- CSP: el comprobador de vistas (capítulo 08) solo mira el principio; tiene que exigir la CSP entera y exacta, que sea lo primero del `<head>`, `script-src 'none'` donde no haga falta script, y rechazar el `meta refresh` y las entidades `&#`.
- Cadena de respuestas: el panel mínimo (capítulo 07, paso 8) no pasa `verificar_cadena` al abrirse ni antes de añadir su línea; todo el que dé por buena una línea tiene que pasarla antes.
- Conversaciones dobles: `planos/arrancar.sh` no busca un mismo UUID en dos planos distintos (el generador y el arranque mínimo de la guía sí).
- `T-CASOS`: falta su fila en la tabla de temporales y su sitio en el arranque; `conversar-caso` tendrá que validar el código y lanzar zellij sin variables `ZELLIJ*` ni `CLAUDE*` (la guía ya lo pide).
