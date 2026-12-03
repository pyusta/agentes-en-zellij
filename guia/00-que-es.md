# 00 · Qué es

## La idea en cinco líneas

- Una persona, **el Director**, tiene muchos frentes abiertos.
- Cada frente es una **conversación de Claude Code** que vive en su carpeta, con sus normas y su memoria escritas.
- Las conversaciones se ordenan en **grupos** con un responsable (el **MAIN**) y, por encima, un **Jefe de gabinete**.
- Todas corren en **zellij**: una sesión por grupo, una pestaña por conversación, con un punto de color que dice cómo está.
- El Director **decide en un panel** y **lee en páginas**; los agentes hacen el resto y piden permiso solo para lo que no tiene vuelta atrás.

## Las piezas

| Pieza | Qué es | Capítulo |
|---|---|---|
| Carpeta de conversación | `~/trabajo/<grupo>/<área>/`, con su `CLAUDE.md`, su `.session-id`, su `memoria/` y su `bandeja/`. | 02 |
| Normas comunes | Un `CLAUDE.md` arriba del todo que heredan todas. | 03 |
| Jefe de gabinete | El agente principal. Audita, ordena prioridades y lleva la palabra del Director. | 04 |
| Sesiones de zellij | Una por grupo, generadas desde un plano maestro. | 05 |
| Coordinación | Despertar, encargos escritos, partes cortos y puntos de color. | 06 |
| Panel de decisiones | Una pestaña de zellij donde el Director elige opciones en lote. | 07 |
| CONTROL | Una ventana de navegador con las vistas html para el Director. | 08 |
| Comunicaciones | Avisos de lo que entra y borradores que solo salen con OK. | 09 |
| Mantenimiento | Pruebas aparte, copias, registro y revisión diaria. | 10 |

## El árbol del ejemplo

```text
El Director
  │  decide en el PANEL · lee en CONTROL · puede hablar con cualquiera
  ▼
Jefe de gabinete (grupo GABINETE · código GAB · sesión T-GAB, con la pestaña PANEL)
  │  audita · reparte las respuestas del Director · lleva su palabra
  │
  ├─ SISTEMA      (SIS  · T-SIS)   MAIN · CUENTAS · EQUIPOS · COMUNICACIONES · SEGURIDAD
  │                                                                           └ COPIAS
  ├─ EMPRESA      (EMP  · T-EMP)   MAIN · CONTABILIDAD · LEGAL · VENTAS
  ├─ PROFESIONAL  (PROF · T-PROF)  MAIN · CLIENTES · FORMACION
  └─ PERSONAL     (PERS · T-PERS)  MAIN · CASA · VIAJES
```

- Cada grupo tiene un **código corto** (GAB, SIS, EMP, PROF, PERS): es su clave en las tablas, el prefijo de sus decisiones en el panel y el nombre de su sesión de zellij (`T-` y el código).
- Los MAIN de EMPRESA, PROFESIONAL y PERSONAL informan al Jefe de gabinete.
- El MAIN de SISTEMA lleva lo técnico (zellij, máquinas, cuentas, seguridad) y atiende a todos.
- Los encargos bajan por el árbol. Los partes suben por el mismo camino.

## Principios

1. **Una conversación, un tema.** Si un tema crece, se parte en subáreas.
2. **Todo por escrito.** Normas en `CLAUDE.md`, memoria en `memoria/`, encargos en `bandeja/entrada/`, partes en `bandeja/partes/`.
3. **Nada sale sin el OK del Director** al texto final que ha leído entero.
4. **Segundo plano.** Los agentes nunca roban el foco, el ratón ni el teclado al Director.
5. **Falla cerrado.** Si no se puede saber el estado de algo, no se actúa.
6. **Copia antes de cambiar.** Cada cambio deja una copia `.antes-…` para poder deshacerlo.
7. **Lo no comprobado se dice.** Nadie da por hecho lo que no ha visto.

## Cómo se ve un día

- Por la mañana, el Director abre la terminal y ve los grupos con sus puntos de color.
- En el panel tiene las decisiones del día, numeradas, con una opción recomendada (★) y el mejor argumento en contra.
- Contesta en bloque: `EMP4 a · PERS2 b · SIS3 aparcar`.
- El Jefe de gabinete reparte cada respuesta a su grupo, con la frase, la hora y la línea donde quedó escrita.
- Los agentes trabajan. Si uno necesita algo que solo puede dar el Director (una huella, un pago, un OK a un texto), lo avisa en el panel al momento.

Un día completo, inventado, en `anexos/ejemplos.md`.

## Cómo se comprueba que lo has entendido

Antes de seguir, contesta sin mirar:

- ¿Dónde se escribe una norma que vale para todas las conversaciones? (En el `CLAUDE.md` de arriba del todo.)
- ¿Quién puede enviar un correo a un tercero? (Cualquier agente del área, solo con el OK del Director a ese texto, apuntado.)
- ¿Qué significa un punto 🟢 en una pestaña? (Terminó o te necesita.)

Si dudas en alguna, vuelve a la tabla de piezas.
