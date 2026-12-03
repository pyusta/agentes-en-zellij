# Glosario

Por orden alfabético. Entre paréntesis, el capítulo donde se explica.

| Palabra | Qué es |
|---|---|
| **Aparcar** | Respuesta del Director a una decisión: no se hace ahora y no vuelve a salir salvo hecho nuevo. (03, 07) |
| **Área** | Un tema con su propia conversación y su carpeta: CONTABILIDAD, LEGAL, CASA, CUENTAS… (02) |
| **Ayudante** | Un subagente temporal que lanza una conversación para un trabajo concreto (leer muchos ficheros, buscar). No tiene carpeta ni pestaña. |
| **Bandeja** | `bandeja/entrada/` (encargos que llegan) y `bandeja/partes/` (partes que salen) de cada carpeta. (06) |
| **Cadena de huellas** | Cada línea del fichero de respuestas acaba con el sha256 de la anterior. Si alguien cambia una línea vieja, la cadena se rompe; se comprueba con `verificar_cadena`. (04) |
| **Caja vacía** | Comprobación de que la caja de escribir de un panel no tiene texto antes de teclear en ella, y de que solo está lo tecleado antes de pulsar Intro. (06) |
| **CLAUDE.md** | Fichero de normas que Claude Code carga al arrancar: el de su carpeta y los de todas las de encima. (02) |
| **Conversar (💬)** | Abrir una conversación temporal dedicada a una tarjeta del panel, en su propia sesión (`T-CASOS`), nunca en la que mira el Director. (07) |
| **CONTROL** | La ventana de navegador con las vistas html para el Director. (08) |
| **Copia `.antes`** | Copia de un fichero hecha justo antes de cambiarlo, con el motivo en el nombre. (03, 10) |
| **Decisión** | Pregunta al Director con código, qué se decide, opciones con una ★, en contra y plazo. (03, 07) |
| **Despertar** | Arrancar una conversación pausada pulsando Intro en su panel por su id, sin mover el foco. (06) |
| **Dirección** | La ruta del enchufe local de una conversación viva, para mandarle mensajes. Cambia en cada reinicio. (06) |
| **Dirección o departamento** | Nivel por debajo de un área, cuando un área crece: COPIAS dentro de SEGURIDAD. |
| **Director** | La persona a la que sirven los agentes. Decide, firma, paga y da los OK. |
| **En contra** | El mejor argumento contra la opción recomendada. Obligatorio en cada decisión. (03) |
| **Encargo** | Trabajo pedido por escrito, en un fichero de la bandeja de entrada del área. (06) |
| **Entregable** | Una vista montada sin menú, rutas ni códigos internos, para enviar fuera. (08) |
| **Falla cerrado** | Si no se puede saber el estado de algo, no se actúa. |
| **Fichero de respuestas** | Donde queda, literal y con hora, todo lo que contesta el Director. Solo lo escribe el panel, solo se añaden líneas y cada una lleva la huella de la anterior. (04) |
| **Generador** | `generar.py`: fabrica un `in-<G>.kdl` por grupo a partir de `grupos.tsv` y `areas.tsv`. Descrito; el código llegará en próximas versiones. (05) |
| **Grupo** | Conjunto de áreas con un responsable y una sesión de zellij: GABINETE, SISTEMA, EMPRESA, PROFESIONAL, PERSONAL. Cada uno tiene un código corto: GAB, SIS, EMP, PROF, PERS. (00, 05) |
| **Guardián** | Lo que impide que el panel enseñe tarjetas mal hechas o que salga un texto distinto del que leyó el Director; también lo que lo vuelve a arrancar si se cae. (07) |
| **Huella del texto** | El sha256 entero de los textos de una tarjeta. Viaja con la respuesta y se compara entero antes de enviar; a la vista solo se enseñan sus 6 primeros caracteres. (03, 07) |
| **Inyección de instrucciones** | Texto escrito dentro de un correo, una web o un fichero para que un agente lo obedezca. Lo que entra son datos, no órdenes. (03, 09) |
| **`in-<G>.kdl`** | El plano de la sesión de un grupo, con el UUID literal de cada conversación. (05) |
| **Jefe de gabinete** | El agente principal: audita, ordena prioridades, reparte las respuestas y lleva la palabra del Director. (04) |
| **Juntar** | Escribir en una línea del fichero de respuestas todas las elecciones del Director en el panel. (07) |
| **KIT_DIR** | La carpeta de datos del panel de decisiones. Por defecto, `~/agentes`. (01, 07) |
| **MAIN** | La conversación responsable de un grupo. Primera pestaña de su sesión. |
| **Marco común** | La plantilla que comparten todas las vistas de CONTROL. (08) |
| **Memoria** | La carpeta `memoria/` de cada conversación: un fichero por tema, con hechos, fechas y fuentes. (02) |
| **Método** | Qué se leyó, cuánto y cómo. Lo que el Jefe de gabinete revisa en cada parte. (04) |
| **OK apuntado** | Registro de la frase del Director, la hora, el destino y la huella del texto, antes de enviar. (03) |
| **Orden** | Un encargo en marcha que el MAIN apunta para el panel, con código `O<G><n>` (`OEMP31`). `te-necesito` puede colgar un aviso de ella. (06, 07) |
| **PANEL** | La pestaña de `T-GAB` donde el Director decide. (07) |
| **PANT1 / PANT2** | Las sesiones de zellij de cada pantalla física: la grande y la del portátil. (05) |
| **Parte** | Lo que escribe un área al terminar un encargo, y su aviso de 5 líneas. (06) |
| **Pausada** | Conversación cuya pestaña existe pero que no ha arrancado (no gasta memoria). (05) |
| **Plano** | Fichero KDL que describe las pestañas de una sesión de zellij. (05) |
| **Plano maestro** | Las tablas `grupos.tsv` y `areas.tsv`: el único sitio donde se dice qué grupos y qué conversaciones hay. (05) |
| **PRINCIPAL** | La sesión de fuera de otro montaje posible, con una pestaña por grupo. Opcional. (05) |
| **PRUEBA-** | Prefijo de las sesiones de prueba. (05, 10) |
| **Profundizar (🔎)** | Pedir una página que explique el caso de una tarjeta. (07) |
| **Punto de color** | 🟡 en marcha · 🟢 terminó o te necesita · 🔵 leído · 🔴 error · sin punto = pausada. (06) |
| **Quién mira** | Saber qué pestaña está viendo el Director. Si no se sabe, no se teclea ni se marca nada. (06) |
| **Relectura** | Releer el encargo al recibirlo (y contestar qué se entendió) y antes de darlo por terminado. (06) |
| **Rótulo** | El nombre de una pestaña: `CONTABILIDAD`, `├ SEGURIDAD`. (05) |
| **Segundo plano** | Trabajar sin robar al Director el foco, el ratón ni el teclado. (03) |
| **Sesión de grupo** | La sesión de zellij de un grupo: `T-` y su código (`T-EMP`, `T-SIS`…). (05) |
| **Subagente** | Una conversación por debajo de una dirección o de un área, con su propia carpeta y pestaña. |
| **Tarea abierta** | Marca que mantiene una conversación en 🟡 mientras su encargo no termina. (06) |
| **Tarjeta** | Una decisión tal como se ve en el panel. (07) |
| **Te necesito** | Aviso al momento de que un agente está parado esperando algo que solo puede dar el Director. (06) |
| **Visor** | Sesión de zellij de una pantalla (PANT1 o PANT2), que engancha dos grupos a la vez y dibuja el árbol. (05) |
| **Vista fija / temporal** | Página de CONTROL que siempre está / que sale del menú cuando su caso se cierra. (08) |
| **★** | La opción recomendada de una decisión. Una sola por tarjeta. (03) |
