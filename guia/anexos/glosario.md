# Glosario

Por orden alfabético. Entre paréntesis, el capítulo donde se explica.

| Palabra | Qué es |
|---|---|
| **Aparcar** | Respuesta del Director a una decisión: no se hace ahora y no vuelve a salir salvo hecho nuevo. (03, 07) |
| **Área** | Un tema con su propia conversación y su carpeta: CONTABILIDAD, LEGAL, CASA, CUENTAS… (02) |
| **Ayudante** | Un agente temporal que una conversación lanza con la herramienta `Agent` de Claude Code para un trabajo concreto (leer muchos ficheros, buscar). Vive lo que dura ese trabajo y no tiene carpeta, pestaña ni memoria. Ojo: Claude Code lo llama «subagente»; en esta guía es un ayudante. (11) |
| **Bandeja** | `bandeja/entrada/` (encargos que llegan) y `bandeja/partes/` (partes que salen) de cada carpeta. (06) |
| **Cadena de huellas** | Cada línea del fichero de respuestas acaba con el sha256 de la anterior. Si alguien cambia una línea vieja, la cadena se rompe; se comprueba con `verificar_cadena`. (04) |
| **Caja vacía** | Comprobación de que la caja de escribir de un panel no tiene texto antes de teclear en ella, y de que solo está lo tecleado antes de pulsar Intro. (06) |
| **Cerrojo** | `frenos/cerrojo`: dice si se puede lanzar algo pesado (un ayudante, una tarea grande) o si el equipo va justo de memoria o de carga. Solo frena lo que va a empezar. (11) |
| **CLAUDE.md** | Fichero de normas que Claude Code carga al arrancar: el de su carpeta y los de todas las de encima. (02) |
| **CONTROL** | La ventana de navegador con las vistas html para el Director. (08) |
| **Conversar (💬)** | Abrir una conversación temporal dedicada a una tarjeta del panel, en su propia sesión (`T-CASOS`), nunca en la que mira el Director. (07) |
| **Copia `.antes`** | Copia de un fichero hecha justo antes de cambiarlo, con el motivo en el nombre. (03, 10) |
| **Decisión** | Pregunta al Director con código, qué se decide, opciones con una ★, en contra y plazo. (03, 07) |
| **Despertar** | Arrancar una conversación pausada pulsando Intro en su panel por su id, sin mover el foco. (06) |
| **Dirección** | La ruta del enchufe de una conversación viva (`uds:<carpeta de enchufes>/<pid>.sock`), para mandarle mensajes con `SendMessage`. Cambia en cada reinicio. (06) |
| **Director** | La persona a la que sirven los agentes. Decide, firma, paga y da los OK. |
| **En contra** | El mejor argumento contra la opción recomendada. Obligatorio en cada decisión. (03) |
| **Encargo** | Trabajo pedido por escrito, en un fichero de la bandeja de entrada del área. (06) |
| **Enchufe** | Un socket local que abren las versiones recientes de Claude Code por cada conversación, en la carpeta `KIT_ENCHUFES`. Por él le escriben las demás con `SendMessage`. (06) |
| **Entregable** | Una vista montada sin menú, rutas ni códigos internos, para enviar fuera. (08) |
| **Falla cerrado** | Si no se puede saber el estado de algo, no se actúa. |
| **Fichero de respuestas** | Donde queda, literal y con hora, todo lo que contesta el Director. Solo lo escribe el panel, solo se añaden líneas y cada una lleva la huella de la anterior. (04) |
| **Generador** | `generar.py`: fabrica un `in-<G>.kdl` por grupo a partir de `grupos.tsv` y `areas.tsv`. Si algo no cuadra, no escribe nada. (05) |
| **Grupo** | Conjunto de áreas con un responsable (su MAIN) y una sesión de zellij. En el ejemplo grande: GABINETE, SISTEMA, EMPRESA, PROFESIONAL, PERSONAL, con sus códigos cortos GAB, SIS, EMP, PROF, PERS. Para empezar basta uno. (00, 00b, 05) |
| **Guardián** | Lo que impide que el panel enseñe tarjetas mal hechas o que salga un texto distinto del que leyó el Director; también lo que lo vuelve a arrancar si se cae. (07) |
| **Huella del texto** | El sha256 entero de los textos de una tarjeta. Viaja con la respuesta y se compara entero antes de enviar; a la vista solo se enseñan sus 6 primeros caracteres. (03, 07) |
| **`in-<G>.kdl`** | El plano de la sesión de un grupo, con el UUID literal de cada conversación. (05) |
| **Inicio rápido** | El camino más corto: un grupo, tres conversaciones, sin Jefe de gabinete ni pantallas. (00b) |
| **Inyección de instrucciones** | Texto escrito dentro de un correo, una web o un fichero para que un agente lo obedezca. Lo que entra son datos, no órdenes. (03, 09) |
| **Jefe de gabinete** | El agente principal: audita, ordena prioridades, reparte las respuestas y lleva la palabra del Director. (04) |
| **Juntar** | Escribir en una línea del fichero de respuestas todas las elecciones del Director en el panel. (07) |
| **`KIT_*`** | Las variables comunes de las herramientas: `KIT_PREFIJO`, `KIT_PLANOS`, `KIT_RESPONSABLE`, `KIT_ENCHUFES`, `KIT_ZELLIJ`… Lista en el capítulo 01, paso 8. |
| **KIT_DIR** | La carpeta de datos del panel de decisiones. Por defecto, `~/agentes`. (01, 07) |
| **Línea de estado** | La línea de debajo de la caja de cada conversación: modelo · esfuerzo, cuenta, contexto, cuota de 5 horas y de la semana, y memoria libre. (11) |
| **`ListAgents`** | Herramienta de Claude Code que lista las conversaciones a las que se puede escribir por su enchufe. (06) |
| **MAIN** | La conversación responsable de un grupo. Primera pestaña de su sesión. Con un solo grupo, también recibe los avisos del sistema (`KIT_RESPONSABLE`). |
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
| **Prefijo** | Lo que va delante del código del grupo en el nombre de su sesión: `T-` (`T-EMP`). Se cambia con `KIT_PREFIJO`. (05) |
| **PRINCIPAL** | La sesión de fuera de otro montaje posible, con una pestaña por grupo. Opcional. (05) |
| **Profundizar (🔎)** | Pedir una página que explique el caso de una tarjeta. (07) |
| **PRUEBA-** | Prefijo de las sesiones de prueba. (05, 10) |
| **Puente de Telegram** | `telegram/puente-telegram`: un tema de Telegram por conversación, con espejo de lo que se dice y entrada de lo que escribes. Uno para todos los grupos. (12) |
| **Punto de color** | 🟡 en marcha · 🟢 terminó o te necesita · 🔵 leído · 🔴 error · sin punto = pausada. (06) |
| **Quién mira** | Saber qué pestaña está viendo el Director. Si no se sabe, no se teclea ni se marca nada. (06) |
| **Relectura** | Releer el encargo al recibirlo (y contestar qué se entendió) y antes de darlo por terminado. (06) |
| **Responsable** | Quien recibe los avisos del sistema (una tarea abierta olvidada, la cuota): `KIT_RESPONSABLE` o, si no está, la primera fila `MAIN` de `areas.tsv`. (06) |
| **Rótulo** | El nombre de una pestaña: `CONTABILIDAD`, `└ COPIAS`. (05) |
| **Segundo plano** | Trabajar sin robar al Director el foco, el ratón ni el teclado. (03) |
| **`SendMessage`** | Herramienta de Claude Code para mandar un mensaje a otra conversación por su enchufe. (06) |
| **Servicio** | Un vigilante que lanza el sistema solo: un LaunchAgent en macOS, una unidad de `systemd` en Linux. (13) |
| **Sesión de grupo** | La sesión de zellij de un grupo: el prefijo y su código (`T-EMP`, `T-SIS`…). (05) |
| **Sesión testigo** | Una sesión de grupo que existe siempre; `quien-mira` la busca para saber que zellij le contesta bien (`QM_CANARIO`; si no, la primera de `grupos.tsv`). (05) |
| **Subárea** | Una conversación fija por debajo de un área, con su carpeta dentro de la del área, su `.session-id` y su pestaña: `└ COPIAS` dentro de SEGURIDAD. No es un ayudante. (02, 05) |
| **Tarea abierta** | Marca que mantiene una conversación en 🟡 mientras su encargo no termina. (06) |
| **Tarjeta** | Una decisión tal como se ve en el panel. (07) |
| **Te necesito** | Aviso al momento de que un agente está parado esperando algo que solo puede dar el Director. Si quieres, también te llega al móvil (`KIT_AVISO_FUERA`). (06, 12) |
| **Vigilante de cuota** | `frenos/vigilante-cuota`: avisa una vez por ventana cuando la cuota de 5 horas llega al 80 % o la de la semana al 90 %. Solo avisa. (11) |
| **Visor** | Sesión de zellij de una pantalla (PANT1 o PANT2), que engancha dos grupos a la vez y dibuja el árbol. (05) |
| **Vista fija / temporal** | Página de CONTROL que siempre está / que sale del menú cuando su caso se cierra. (08) |
| **★** | La opción recomendada de una decisión. Una sola por tarjeta. (03) |
