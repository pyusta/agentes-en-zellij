# Glosario

## Los cuatro niveles

| Nivel | Qué es | En los ejemplos |
|---|---|---|
| **Grupo** | Una sesión de zellij `T-<CLAVE>` con sus conversaciones y, si la tiene, su cabeza (el grupo del agente principal lo forma él). | GRUPO A (`T-GA`) |
| **Canal** | Un área o pestaña del grupo, con su conversación y su responsable (la conversación que lo lleva). En zellij, canal es el área, no un medio como el correo o el chat de equipo. | CANAL 1 |
| **Hilo** | Una subconversación de un canal, con su carpeta dentro de la del canal; también las temporales (`_temp/AAAA-MM-DD_asunto/`). | └ HILO 1 |
| **Subhilo** | Lo que cuelga de un hilo, a cualquier profundidad. | └ SUBHILO 1 |

- Antes se decía «área» (canal) y «subárea» (hilo). Carpetas, ficheros, variables y código conservan sus nombres: `areas.tsv` lista los canales e hilos, `plantillas/CLAUDE.area.md` es la plantilla de un canal o un hilo, y las carpetas de ejemplo siguen siendo `grupoa/area1` y `grupoa/area1/subarea1`.
- Un ayudante (la herramienta `Agent`) no es un hilo: no tiene carpeta, pestaña ni memoria.

## Palabras

Por orden alfabético. Entre paréntesis, el capítulo donde se explica.

| Palabra | Qué es |
|---|---|
| **Agente principal** | La conversación por encima de los grupos con la que hablas siempre: reparte el trabajo a los grupos, recoge sus partes, audita, fija prioridades y reparte tus respuestas con frase, hora y línea. Es la forma recomendada; sigue siendo opcional y sin él también funciona. Antes se llamaba «coordinador» (y «jefe de gabinete»). (00b, 04) |
| **Aparcar** | Una de tus respuestas a una decisión: no se hace ahora y no vuelve a salir salvo hecho nuevo. (03, 07) |
| **Árbol de conversaciones** | Cómo se leen los rótulos de las pestañas: cada canal y, justo detrás, sus hilos con `├ ` o `└ ` delante. Lo ves en la barra de pestañas de cada sesión de grupo; y, en la ventana (PANT2, de serie), en la columna del árbol a la izquierda de cada mitad, que dibuja el complemento `herramientas/arbol/`. (05) |
| **ARRANQUE** | La 4.ª columna, opcional, de `areas.tsv`: `abierta` o `pausada`. Si ninguna fila de un grupo la trae, su primera fila arranca abierta y las demás, pausadas. `KIT_ARRANQUE` vale para todas las filas sin columna. Así un grupo puede no tener cabeza o tener varias conversaciones abiertas. (05) |
| **Ayudante** | Un agente temporal que una conversación lanza con la herramienta `Agent` de Claude Code para un trabajo concreto (leer muchos ficheros, buscar). Vive lo que dura ese trabajo y no tiene carpeta, pestaña ni memoria. Ojo: Claude Code lo llama «subagente»; en esta guía es un ayudante. (11) |
| **Bandeja** | `bandeja/entrada/` (encargos que llegan) y `bandeja/partes/` (partes que salen) de cada carpeta. (06) |
| **Cabeza del grupo** | La conversación que eliges, si quieres, para coordinar un grupo, con el nombre que quieras. Es opcional: ninguna herramienta la trata distinto y un grupo puede no tenerla. (00, 05) |
| **Cadena de huellas** | Cada línea del fichero de respuestas acaba con el sha256 de la anterior. Si alguien cambia una línea vieja, la cadena se rompe; se comprueba con `verificar_cadena`. (04) |
| **Caja vacía** | Comprobación de que la caja de escribir de un panel no tiene texto antes de teclear en ella, y de que solo está lo tecleado antes de pulsar Intro. (06) |
| **Canal** | Un área o pestaña de un grupo, con su conversación y su carpeta. Antes, «área». Ver «Los cuatro niveles», arriba. En los ejemplos, CANAL 1, CANAL 2…; el rótulo lo eliges tú. (02) |
| **Cerrojo** | `frenos/cerrojo`: dice si se puede lanzar algo pesado (un ayudante, una tarea grande) o si el equipo va justo de memoria o de carga. Solo frena lo que va a empezar. (11) |
| **Clave del grupo** | El nombre corto de un grupo en `grupos.tsv`: de 2 a 6 mayúsculas, solo letras (`GA`, `GB`). Da nombre a su sesión (`T-GA`), a su fichero de decisiones (`GA.json`) y a sus códigos (`GA4`, `OGA13`). (05, 07) |
| **CLAUDE.md** | Fichero de normas que Claude Code carga al arrancar: el de su carpeta y los de todas las de encima. (02) |
| **CONTROL** | La ventana de navegador con las vistas html para ti. (08) |
| **Conversar (💬)** | Abrir una conversación temporal dedicada a una tarjeta del panel, en su propia sesión (`T-CASOS`), nunca en la que estás mirando. (07) |
| **Coordinador** | Nombre antiguo del agente principal. (04) |
| **Copia `.antes`** | Copia de un fichero hecha justo antes de cambiarlo, con el motivo en el nombre. (03, 10) |
| **Decisión** | Una pregunta para ti, con código, qué se decide, opciones con una ★, en contra y plazo. (03, 07) |
| **Despertar** | Arrancar una conversación pausada pulsando Intro en su panel por su id, sin mover el foco. (06) |
| **Dirección** | La ruta del enchufe de una conversación viva (`uds:<carpeta de enchufes>/<pid>.sock`), para mandarle mensajes con `SendMessage`. Cambia en cada reinicio. (06) |
| **Dueño de una tarjeta** | El canal que la preparó (la de su `fuente`): rellena su página, recibe tu respuesta y la ejecuta. No escribe el fichero de decisiones: se lo pide a quien lo lleva. (07) |
| **En contra** | El mejor argumento contra la opción recomendada. Obligatorio en cada decisión. (03) |
| **Encargo** | Trabajo pedido por escrito, en un fichero de la bandeja de entrada del canal o del hilo. (06) |
| **Enchufe** | Un socket local que abren las versiones recientes de Claude Code por cada conversación, en la carpeta `KIT_ENCHUFES`. Por él le escriben las demás con `SendMessage`. (06) |
| **Entregable** | Una vista montada sin menú, rutas ni códigos internos, para enviar fuera. (08) |
| **Falla cerrado** | Si no se puede saber el estado de algo, no se actúa. |
| **Fichero de respuestas** | Donde queda, literal y con hora, todo lo que contestas. Solo lo escribe el panel, solo se añaden líneas y cada una lleva la huella de la anterior. (04) |
| **Generador** | `generar.py`: fabrica un `in-<G>.kdl` por grupo a partir de `grupos.tsv` y `areas.tsv`. Si algo no cuadra, no escribe nada. (05) |
| **Grupo** | Una sesión de zellij (`T-<CLAVE>`) con sus canales e hilos y, si quieres, una cabeza. Ver «Los cuatro niveles», arriba. En los ejemplos, GRUPO A y GRUPO B, con sus claves `GA` y `GB`. Para empezar, el del agente principal y uno más (o solo uno, sin agente principal). Un montaje completo, como ejemplo, en `anexos/ejemplo-empresa.md`. (00, 00b, 05) |
| **Guardián** | Lo que impide que el panel enseñe tarjetas mal hechas o que salga un texto distinto del que leíste; también lo que lo vuelve a arrancar si se cae. (07) |
| **Hilo** | Una subconversación de un canal, con su carpeta dentro de la del canal, su `.session-id` y su pestaña (`└ HILO 1` detrás de CANAL 1); también las temporales de `_temp/`. Antes, «subárea». No es un ayudante. (02, 05) |
| **Huella del texto** | El sha256 entero de los textos de una tarjeta. Viaja con la respuesta y se compara entero antes de enviar; a la vista solo se enseñan sus 6 primeros caracteres. (03, 07) |
| **`in-<G>.kdl`** | El plano de la sesión de un grupo, con el UUID literal de cada conversación. (05) |
| **Inicio rápido** | El camino más corto: tu agente principal y un grupo con tres conversaciones, sin pantallas. (00b) |
| **Inyección de instrucciones** | Texto escrito dentro de un correo, una web o un fichero para que un agente lo obedezca. Lo que entra son datos, no órdenes. (03, 09) |
| **Juntar** | Escribir en una línea del fichero de respuestas todas tus elecciones en el panel. (07) |
| **`KIT_*`** | Las variables comunes de las herramientas: `KIT_PREFIJO`, `KIT_PLANOS`, `KIT_RESPONSABLE`, `KIT_ENCHUFES`, `KIT_ZELLIJ`… Lista en el capítulo 01, paso 8. |
| **KIT_DIR** | La carpeta de datos del panel de decisiones. Por defecto, `~/agentes`. (01, 07) |
| **Línea de estado** | La línea de debajo de la caja de cada conversación: modelo · esfuerzo, cuenta, contexto, cuota de 5 horas y de la semana, y memoria libre. (11) |
| **`ListAgents`** | Herramienta de Claude Code que lista las conversaciones a las que se puede escribir por su enchufe. (06) |
| **Marco común** | La plantilla que comparten todas las vistas de CONTROL. (08) |
| **Memoria** | La carpeta `memoria/` de cada conversación: un fichero por tema, con hechos, fechas y fuentes. (02) |
| **Método** | Qué se leyó, cuánto y cómo. Lo que se revisa en cada parte: lo mira el agente principal o, si no lo tienes, tú. (04) |
| **OK apuntado** | Registro de tu frase, la hora, el destino y la huella del texto, antes de enviar. (03) |
| **Orden** | Un encargo en marcha que quien lleva el fichero de su grupo apunta para el panel, con código `O<G><n>` (`OGA13`). `te-necesito` puede colgar un aviso de ella. (06, 07) |
| **PANEL** | La pestaña donde decides, en la sesión del grupo que elijas con `generar.py --panel <CLAVE>`. (07) |
| **PANT1 / PANT2** | Las sesiones de zellij de cada pantalla física: la grande y la del portátil. (05) |
| **Parte** | Lo que escribe un canal o un hilo al terminar un encargo, y su aviso de 5 líneas. (06) |
| **Pausada** | Conversación cuya pestaña existe pero que no ha arrancado (no gasta memoria). (05) |
| **Plano** | Fichero KDL que describe las pestañas de una sesión de zellij. (05) |
| **Plano maestro** | Las tablas `grupos.tsv` y `areas.tsv`: el único sitio donde se dice qué grupos y qué conversaciones hay. (05) |
| **Prefijo** | Lo que va delante de la clave del grupo en el nombre de su sesión: `T-` (`T-GA`). Se cambia con `KIT_PREFIJO`. (05) |
| **PRINCIPAL** | La sesión de fuera de otro montaje posible, con una pestaña por grupo. Opcional. No es el agente principal. (05) |
| **Profundizar (🔎)** | Pedir una página que explique el caso de una tarjeta. (07) |
| **PRUEBA-** | Prefijo de las sesiones de prueba. (05, 10) |
| **Puente de Telegram** | `telegram/puente-telegram`: un tema de Telegram por conversación, con espejo de lo que se dice y entrada de lo que escribes. Uno para todos los grupos. (12) |
| **Punto de color** | 🟡 en marcha · 🟢 terminó o te necesita · 🔵 leído · 🔴 error · sin punto = pausada. (06) |
| **Quien lleva el fichero (de decisiones)** | La única conversación que escribe el fichero de decisiones y el de órdenes de un grupo: su cabeza, si la tiene; si no, la que tú elijas. (07) |
| **Quién mira** | Saber qué pestaña estás viendo. Si no se sabe, no se teclea ni se marca nada. (06) |
| **Relectura** | Releer el encargo al recibirlo (y contestar qué se entendió) y antes de darlo por terminado. (06) |
| **Responsable (de los avisos)** | Quien recibe los avisos del sistema (una tarea abierta olvidada, la cuota): `KIT_RESPONSABLE` o, si no está, la carpeta de la primera fila de `areas.tsv`. Ningún rótulo es especial. No confundir con el responsable de un canal (la conversación que lo lleva). (06) |
| **Rótulo** | El nombre de una pestaña: `CANAL 1`, `└ HILO 1`. Lo eliges tú; ninguno es especial para las herramientas. (05) |
| **Segundo plano** | Trabajar sin robarte el foco, el ratón ni el teclado. (03) |
| **`SendMessage`** | Herramienta de Claude Code para mandar un mensaje a otra conversación por su enchufe. (06) |
| **Servicio** | Un vigilante que lanza el sistema solo: un LaunchAgent en macOS, una unidad de `systemd` en Linux. (13) |
| **Sesión de grupo** | La sesión de zellij de un grupo: el prefijo y su clave (`T-GA`, `T-GB`…). (05) |
| **Sesión testigo** | Una sesión de grupo que existe siempre; `quien-mira` la busca para saber que zellij le contesta bien (`QM_CANARIO`; si no, la primera de `grupos.tsv`). (05) |
| **Subárea** | Nombre antiguo del hilo. (02) |
| **Subhilo** | Lo que cuelga de un hilo, a cualquier profundidad, con su carpeta dentro de la del hilo. (02) |
| **Tarea abierta** | Marca que mantiene una conversación en 🟡 mientras su encargo no termina. (06) |
| **Tarjeta** | Una decisión tal como se ve en el panel. (07) |
| **Te necesito** | Aviso al momento de que un agente está parado esperando algo que solo puedes dar tú. Si quieres, también te llega al móvil (`KIT_AVISO_FUERA`). (06, 12) |
| **Tú** | La persona a la que sirven los agentes: decides, firmas, pagas y das los OK. En las plantillas `CLAUDE.*.md`, que leen los agentes, «la persona usuaria». |
| **Vigilante de cuota** | `frenos/vigilante-cuota`: avisa una vez por ventana cuando la cuota de 5 horas llega al 80 % o la de la semana al 90 %. Solo avisa. (11) |
| **Visor** | Sesión de zellij de una pantalla (PANT1 o PANT2), que engancha dos grupos a la vez y, con las piezas de pantalla, dibuja el árbol a la izquierda. (05) |
| **Vista fija / temporal** | Página de CONTROL que siempre está / que sale del menú cuando su caso se cierra. (08) |
| **★** | La opción recomendada de una decisión. Una sola por tarjeta. (03) |
