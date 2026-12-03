# Un día inventado, de principio a fin

Todo es inventado: las personas, las cifras y los mensajes. Solo hay horas, sin fechas.
Sirve para ver cómo encajan las piezas de la guía.

> El día usa también piezas que el kit aún no trae: el panel completo, `conversar-caso`, `pagina-decision`, el árbol de PANT1 y PANT2, los vigilantes de correo y la revisión diaria. Están descritas en la guía; su código llegará en próximas versiones. La lista completa está en el `README.md`.

**El montaje de este día** es el de `plantillas/` (GRUPO A y GRUPO B) más un agente principal (capítulo 04; antes, «coordinador»), que es la forma recomendada: le hablas a él y él reparte. Lo que hace cada conversación lo dice su `CLAUDE.md`; los rótulos son solo ejemplos.

| Grupo | Conversación | Qué hace este día |
|---|---|---|
| AGENTE PRINCIPAL (`CO`, el primero en las tablas) | AGENTE PRINCIPAL · PANEL | El agente principal: recibe lo que le dices, reparte el trabajo y tus respuestas a los grupos, recoge sus partes y resume el día. Como su grupo va el primero, recibe los avisos del sistema. La pestaña PANEL va detrás de él (`generar.py --panel CO`). |
| GRUPO A (`GA`) | CANAL 1 (abierta) | Hace de cabeza: lleva el fichero de decisiones `GA.json`. Preparó lo de la papelería. |
| | └ HILO 1 | Los proveedores: envía lo de la papelería. |
| | CANAL 2 | Las cartas: lleva la de la asesoría. |
| GRUPO B (`GB`) | CANAL 1 (abierta) | Lleva `GB.json` y lo técnico (la memoria del equipo, los planos). |
| | CANAL 2 (abierta) | La casa y los viajes. |
| | CANAL 3 (pausada) | Las vías de comunicación: puso los vigilantes de correo (capítulo 09). |

- **Sin agente principal** también funciona (es la alternativa): lo de las 07:30, 08:09, 21:30 y 22:00 lo haces tú (o la cabeza de cada grupo, si la tiene). La revisión diaria va al responsable (`KIT_RESPONSABLE` o la primera fila de `areas.tsv`) y quien lleva cada fichero de decisiones busca sus respuestas en el fichero de respuestas (capítulo 07, paso 4).
- El mismo día con un montaje de empresa, con un nombre de verdad para cada canal: `anexos/ejemplo-empresa.md`.
- Niveles: GRUPO A es un grupo; CANAL 1, un canal; └ HILO 1, un hilo de CANAL 1. Las carpetas (`grupoa/area1`, `subarea1`) y `areas.tsv`, que lista los canales e hilos, conservan sus nombres de siempre.

---

## 07:30 · La revisión diaria

- El script de revisión (capítulo 10, paso 5) deja en la bandeja del AGENTE PRINCIPAL:

```text
Revisión diaria
- 1 decisión sin plazo: GB3 (fichero de GRUPO B, que lleva grupob/area1).
- 1 encargo sin parte: grupob/area2, «presupuesto de fontanería», plazo ayer.
- Envíos de ayer: 2, los 2 con OK apuntado.
- Equipo: memoria libre 34 %, disco libre 61 GB.
- Sesiones de prueba vivas: 0.
```

- El AGENTE PRINCIPAL pide a CANAL 1 de GRUPO B que ponga plazo a GB3 y que pregunte a CANAL 2 por su encargo.

## 08:00 · Abres la terminal

- En PANT2, la pantalla del portátil, ves el árbol de todos los grupos:

```text
AGENTE PRINCIPAL  AGENTE PRINCIPAL 🟢 · PANEL
GRUPO A 🟢      CANAL 1 🟢 · └ HILO 1 · CANAL 2
GRUPO B 🟡      CANAL 1 🔵 · CANAL 2 🟡 · CANAL 3
```

- GRUPO A está en 🟢 porque CANAL 1 terminó anoche la propuesta de la papelería.

## 08:05 · El panel

- PANEL enseña tres tarjetas:
  - **GA4** · Papelería: renovación anual (con el correo entero para Ana, `ana@example.com`).
  - **GB2** · Viaje: elegir entre dos fechas.
  - **GA3** · Cambiar el disco de las copias de seguridad.
- Lees, marcas y juntas. El panel escribe la línea 57 del fichero de respuestas:

```text
AAAA-MM-DD 08:07 | panel | GA4 a [t:f10bf4…] · GB2 b · GA3 aparcar | h:9f1c…
```

## 08:09 · El AGENTE PRINCIPAL reparte

```text
AGENTE PRINCIPAL → GRUPO A (CANAL 1, que lleva GA.json)
Orden del usuario: «GA4 a [t:f10bf4…]»
Hora: 08:07 · Línea 57 de respuestas.txt (cadena comprobada)
Qué: renovar con la papelería y enviar el texto de la opción a.
```

- Lo mismo a GRUPO B (GB2 b, a su CANAL 1). GA3 queda aparcada: no vuelve a salir.

## 08:12 · GRUPO A ejecuta

1. CANAL 1 comprueba la cadena y la línea 57: está la frase, del origen panel. Escribe `"respuesta": "GA4 a"` en `GA.json`.
2. Encarga a └ HILO 1 el envío (`bandeja/entrada/AAAA-MM-DD_renovacion-papeleria.md`), con la frase, la hora y la línea.
3. └ HILO 1 relee y contesta: *Entendido: enviar el texto de GA4 tal cual a Ana y guardar la renovación en la carpeta de los proveedores. No me falta nada*.
4. Compara el sha256 entero de los textos de GA4 con el que guarda la línea 57: son iguales. Apunta el OK (frase «GA4 a [t:f10bf4…]», hora 08:07, destino `correo:example.com`, huella).
5. Envía. Mira Enviados: está, con el mismo texto.
6. Deja su parte y avisa a CANAL 1:

```text
1. Hecho: correo de renovación enviado a la papelería; comprobado en Enviados.
2. Queda: guardar la factura cuando llegue.
3. Necesito: nada.
4. Método: huella comprobada antes de enviar; texto de Enviados igual al de la tarjeta.
5. Parte: grupoa/area1/subarea1/bandeja/partes/AAAA-MM-DD_0815_renovacion-papeleria.md
```

## 10:18 · Entra una carta

- El vigilante de correo, que corre sin IA (lo montó CANAL 3 de GRUPO B), apunta una línea (sin el cuerpo) y despierta a CANAL 2 de GRUPO A: «Requerimiento de documentación», de `asesoria@example.com`.
- CANAL 2 lee el correo sin marcarlo como leído, prepara la tarjeta **GA5** (contestar ya o esperar un recibo del banco), le pide a CANAL 1 que la suba a `GA.json` y pone `tarea-abierta on --motivo "carta de la asesoría"`.

## 11:30 · Quieres hablarlo

- En PANEL eliges 🔎 en GA5. CANAL 2 rellena la página: resumen, qué decides, qué nos preocupa (el plazo de diez días), cómo está cada asunto. `--lista` la publica en CONTROL.
- La lees en la ventana CONTROL. Aún dudas y eliges 💬.
- `conversar-caso GA5` abre la conversación del caso en `T-CASOS`, pestaña GA5; la abres en la otra mitad de PANT2. Preguntas: «¿Qué pasa si el banco tarda más de tres días?». La conversación del caso lo mira en los partes y contesta: «Quedarían seis días de margen».
- Vuelves al panel y contestas `GA5 a`. Línea 58.

## 13:02 · Te necesito

- CANAL 2 de GRUPO B tiene el billete elegido (GB2 b) y llega al pago, que pide tu huella.

```bash
te-necesito --nuevo "huella para pagar el billete" --grupo GB --limite "DD-MM 13:30" --en-persona
```

- En PANEL sale arriba, en verde: «TE NECESITAN (1)». Pones la huella a las 13:10.
- CANAL 2 de GRUPO B: `ya-no TN-<id>` (el id que le dio `te-necesito`). Comprueba la reserva y deja su parte.

## 16:00 · Memoria justa

- CANAL 1 de GRUPO B, que lleva lo técnico, ve la memoria libre al 18 %. Pausa dos conversaciones paradas y sin tarea abierta (└ HILO 1 de GRUPO A y CANAL 2 de GRUPO B). CANAL 2 de GRUPO A tiene tarea abierta: no lo toca.
- A las 16:20 la memoria libre vuelve al 31 %.

## 17:45 · La asesoría contesta

- El vigilante ve la respuesta. CANAL 2 de GRUPO A la lee, pone `tarea-abierta off`, deja su parte y avisa a CANAL 1. Su pestaña pasa a 🟢.

## 19:00 · Un cambio en el montaje

- Por la mañana pediste un canal nuevo en GRUPO A, CANAL 3, para sacar los pedidos de └ HILO 1.
- Lo hace CANAL 1 de GRUPO B, desde otro grupo: una conversación de GRUPO A que reabriera `T-GA` se cerraría a sí misma.
  1. crea la carpeta con `nueva_conversacion grupoa/area3` y le pone su `CLAUDE.md` de canal;
  2. hace `areas.tsv.antes-area3-<fecha>` (en la carpeta de planos) y añade la línea `GA⇥grupoa/area3⇥CANAL 3`;
  3. genera con `generar.py` en una carpeta de prueba (`KIT_PLANOS`, capítulo 05, paso 8), arranca el plano de GA como `PRUEBA-GA` con marcadores en vez de `claude` y cuenta 4 pestañas;
  4. borra la sesión de prueba;
  5. reabre `T-GA` cuando todas sus conversaciones están en reposo y sin tarea abierta (CANAL 2 la cerró a las 17:45);
  6. comprueba en real: 4 pestañas: la de CANAL 1, abierta; las demás, pausadas (GRUPO A no usa la 4.ª columna, ARRANQUE) y cada una con su historial;
  7. apunta la línea en el registro.

## 21:30 · El resumen del día

```text
Resumen del día (AGENTE PRINCIPAL)
- Hecho: GA4 enviada (comprobado en Enviados). GB2 pagada (huella a las 13:10). GA5 decidida (a).
- Pendiente: GA5, contestar a la asesoría cuando llegue el recibo (CANAL 2 de GRUPO A, plazo en 4 días).
- Mañana te necesito: nada por ahora.
- Método: partes leídos enteros; envíos y pago comprobados en su origen.
```

## 22:00 · Auditoría ligera

- El AGENTE PRINCIPAL elige al azar el parte de └ HILO 1 y pregunta por el método: «¿Qué comparaste para dar por igual el texto enviado?». └ HILO 1 enseña las dos huellas. Bien.
- El AGENTE PRINCIPAL anota en su memoria que hoy todos los envíos tenían OK apuntado.
