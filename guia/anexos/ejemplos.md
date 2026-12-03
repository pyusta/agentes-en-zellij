# Un día inventado, de principio a fin

Todo es inventado: las personas, la empresa, las cifras y los mensajes. Solo hay horas, sin fechas.
Sirve para ver cómo encajan las piezas de la guía.

> El día usa también piezas que la v1.1 aún no trae: el panel completo, `conversar-caso`, `pagina-decision`, el árbol de PANT1 y PANT2, los vigilantes de correo y la revisión diaria. Están descritas en la guía; su código llegará en próximas versiones. La lista completa está en el `README.md`.

---

## 07:30 · La revisión diaria

- El script de revisión (capítulo 10, paso 5) deja en la bandeja del Jefe de gabinete:

```text
Revisión diaria
- 1 decisión sin plazo: PROF2 (dueño: MAIN PROFESIONAL).
- 1 encargo sin parte: personal/casa, «presupuesto de fontanería», plazo ayer.
- Envíos de ayer: 2, los 2 con OK apuntado.
- Equipo: memoria libre 34 %, disco libre 61 GB.
- Sesiones de prueba vivas: 0.
```

- El Jefe pide al MAIN de PROFESIONAL que ponga plazo a PROF2 y al MAIN de PERSONAL que pregunte a CASA por su encargo.

## 08:00 · El Director abre la terminal

- En PANT2, la pantalla del portátil, ve el árbol de todos los grupos:

```text
GABINETE        JEFE 🟢 · PANEL
SISTEMA 🔵      MAIN 🔵 · CUENTAS · EQUIPOS · COMUNICACIONES · SEGURIDAD · └ COPIAS
EMPRESA 🟢      MAIN 🔵 · CONTABILIDAD 🟢 · LEGAL · VENTAS
PROFESIONAL 🟡  MAIN 🟡 · CLIENTES · FORMACION
PERSONAL 🟡     MAIN 🔵 · CASA 🟡 · VIAJES
```

- EMPRESA está en 🟢 porque CONTABILIDAD terminó anoche la propuesta de la papelería.

## 08:05 · El panel

- PANEL enseña tres tarjetas:
  - **EMP4** · Papelería: renovación anual (con el correo entero para Ana, `ana@example.com`).
  - **PERS2** · Viaje: elegir entre dos fechas.
  - **SIS3** · Cambiar el disco de las copias de seguridad.
- El Director lee, marca y junta. El panel escribe la línea 57 del fichero de respuestas:

```text
AAAA-MM-DD 08:07 | panel | EMP4 a [t:f10bf4…] · PERS2 b · SIS3 aparcar | h:9f1c…
```

## 08:09 · El Jefe reparte

```text
Jefe de gabinete → MAIN EMPRESA
Orden del Director: «EMP4 a [t:f10bf4…]»
Hora: 08:07 · Línea 57 de respuestas.txt (cadena comprobada)
Qué: renovar con la papelería y enviar el texto de la opción a.
```

- Lo mismo a PERSONAL (PERS2 b). SIS3 queda aparcada: no vuelve a salir.

## 08:12 · EMPRESA ejecuta

1. El MAIN de EMPRESA comprueba la cadena y la línea 57: está la frase, del canal panel. Escribe `"respuesta": "EMP4 a"` en su fichero de decisiones.
2. Encarga a CONTABILIDAD el envío (`bandeja/entrada/AAAA-MM-DD_renovacion-papeleria.md`), con la frase, la hora y la línea.
3. CONTABILIDAD relee y contesta: *Entendido: enviar el texto de EMP4 tal cual a Ana y guardar la renovación en la carpeta de la empresa. No me falta nada*.
4. Compara el sha256 entero de los textos de EMP4 con el que guarda la línea 57: son iguales. Apunta el OK (frase «EMP4 a [t:f10bf4…]», hora 08:07, destino `correo:example.com`, huella).
5. Envía. Mira Enviados: está, con el mismo texto.
6. Deja su parte y avisa al MAIN:

```text
1. Hecho: correo de renovación enviado a la papelería; comprobado en Enviados.
2. Queda: guardar la factura cuando llegue.
3. Necesito: nada.
4. Método: huella comprobada antes de enviar; texto de Enviados igual al de la tarjeta.
5. Parte: empresa/contabilidad/bandeja/partes/AAAA-MM-DD_0815_renovacion-papeleria.md
```

## 10:18 · Entra una carta

- El vigilante de correo apunta una línea (sin el cuerpo) y despierta a LEGAL: «Requerimiento de documentación», de `asesoria@example.com`.
- LEGAL lee el correo sin marcarlo como leído, prepara la tarjeta **EMP5** (contestar ya o esperar un recibo del banco) y pone `tarea-abierta on --motivo "carta de la asesoría"`.

## 11:30 · El Director quiere hablarlo

- En PANEL elige 🔎 en EMP5. LEGAL rellena la página: resumen, qué decides, qué nos preocupa (el plazo de diez días), cómo está cada asunto. `--lista` la publica en CONTROL.
- El Director la lee en la ventana CONTROL. Aún duda y elige 💬.
- `conversar-caso EMP5` abre la conversación del caso en `T-CASOS`, pestaña EMP5; el Director la abre en la otra mitad de PANT2. El Director pregunta: «¿Qué pasa si el banco tarda más de tres días?». La conversación del caso lo mira en los partes y contesta: «Quedarían seis días de margen».
- Vuelve al panel y contesta `EMP5 a`. Línea 58.

## 13:02 · Te necesito

- VIAJES tiene el billete elegido (PERS2 b) y llega al pago, que pide la huella del Director.

```bash
te-necesito --nuevo "huella para pagar el billete" --grupo PERS --limite "DD-MM 13:30" --en-persona
```

- En PANEL sale arriba, en verde: «TE NECESITAN (1)». El Director pone la huella a las 13:10.
- VIAJES: `ya-no TN-<id>` (el id que le dio `te-necesito`). Comprueba la reserva y deja su parte.

## 16:00 · Memoria justa

- EQUIPOS ve la memoria libre al 18 %. Pausa dos conversaciones paradas sin tarea abierta (FORMACION y VENTAS). LEGAL tiene tarea abierta: no la toca.
- A las 16:20 la memoria libre vuelve al 31 %.

## 17:45 · La asesoría contesta

- El vigilante ve la respuesta. LEGAL la lee, pone `tarea-abierta off`, deja su parte y avisa al MAIN de EMPRESA. Su pestaña pasa a 🟢.

## 19:00 · Un cambio en el sistema

- El MAIN de EMPRESA pidió por la mañana un área nueva, COMPRAS, para sacar los pedidos de CONTABILIDAD.
- El MAIN de SISTEMA:
  1. crea la carpeta con `nueva_conversacion empresa/compras` y le pone su `CLAUDE.md` de área;
  2. hace `areas.tsv.antes-compras-<fecha>` (en la carpeta de planos) y añade la línea `EMP⇥empresa/compras⇥COMPRAS`;
  3. genera con `generar.py` en una carpeta de prueba (`KIT_PLANOS`, capítulo 05, paso 8), arranca el plano de EMP como `PRUEBA-EMP` con marcadores en vez de `claude` y cuenta 5 pestañas;
  4. borra la sesión de prueba;
  5. reabre `T-EMP` cuando todas sus conversaciones están en reposo y sin tarea abierta (LEGAL la cerró a las 17:45);
  6. comprueba en real: 5 pestañas, COMPRAS pausada y las demás con su historial;
  7. apunta la línea en el registro.

## 21:30 · El resumen del día

```text
Resumen del día (Jefe de gabinete)
- Hecho: EMP4 enviada (comprobado en Enviados). PERS2 pagada (huella a las 13:10). EMP5 decidida (a).
- Pendiente: EMP5, contestar a la asesoría cuando llegue el recibo (LEGAL, plazo en 4 días).
- Mañana te necesito: nada por ahora.
- Método: partes leídos enteros; envíos y pago comprobados en su origen.
```

## 22:00 · Auditoría ligera

- El Jefe elige al azar el parte de CONTABILIDAD y pregunta por el método: «¿Qué comparaste para dar por igual el texto enviado?». CONTABILIDAD enseña las dos huellas. Bien.
- El Jefe anota en su memoria que hoy todos los envíos tenían OK apuntado.
