# 00 · Qué es

## La idea en pocas líneas

- Tienes muchos frentes abiertos.
- Cada frente es una **conversación de Claude Code** que vive en su carpeta, con sus normas y su memoria escritas.
- Las conversaciones se ordenan en cuatro niveles: **grupo** (una sesión de zellij), **canal** (una pestaña con su conversación), **hilo** (una subconversación de un canal) y **subhilo** (lo que cuelga de un hilo). Definiciones: `anexos/glosario.md`.
- Por encima de todos, lo recomendado es un **agente principal**: hablas siempre con él, y él reparte el trabajo a los grupos y recoge sus partes. Cada grupo puede tener además una **cabeza**. Los dos son opcionales y se llaman como tú quieras.
- Todas corren en **zellij**: una sesión por grupo, una pestaña por conversación, con un punto de color que dice cómo está.
- Tú **decides en un panel** y **lees en páginas**; los agentes hacen el resto y te piden permiso solo para lo que no tiene vuelta atrás.

> **¿Prisa por verlo funcionar?** El capítulo `00b-inicio-rapido.md` monta en una tarde **tu agente principal y un grupo con tres conversaciones**, sin pantallas. Es el camino recomendado para empezar. El árbol de abajo es para cuando crezcas.

## Las piezas

| Pieza | Qué es | Capítulo |
|---|---|---|
| Carpeta de conversación | `~/trabajo/<grupo>/<canal>/` (un hilo, dentro de la de su canal), con su `CLAUDE.md`, su `.session-id`, su `memoria/` y su `bandeja/`. | 02 |
| Normas comunes | Un `CLAUDE.md` arriba del todo que heredan todas. | 03 |
| Agente principal (recomendado) | La conversación con la que hablas: reparte el trabajo a los grupos y recoge sus partes; audita, ordena prioridades y lleva tu palabra. Antes, «coordinador». | 04 |
| Sesiones de zellij | Una por grupo, generadas desde un plano maestro. | 05 |
| Coordinación | Despertar, encargos escritos, partes cortos y puntos de color. | 06 |
| Panel de decisiones | Una pestaña de zellij donde eliges opciones en lote. No hace falta al principio. | 07 |
| CONTROL | Una ventana de navegador con las vistas html para ti. | 08 |
| Comunicaciones | Avisos de lo que entra y borradores que solo salen con tu OK. | 09 |
| Mantenimiento | Pruebas aparte, copias, registro y revisión diaria. | 10 |
| Línea de estado y frenos | Modelo, cuota y memoria debajo de cada conversación; frenar cuando el equipo va justo; avisar de la cuota. | 11 |
| Avisos y Telegram | El aviso de «te necesito» en el móvil y un puente para hablar con las conversaciones desde Telegram. | 12 |
| Servicios, Linux y WSL | Lo que corre solo, y qué cambia fuera de macOS. | 13 |

## Un árbol de ejemplo

Es un ejemplo para cuando el sistema crezca. **Nada de él es obligatorio**: ninguna herramienta da por hecho un grupo, un nombre ni un rótulo concretos. Para empezar, tu agente principal y un grupo (capítulo 00b).

```text
Tú
  │  decides en el PANEL · lees en CONTROL · puedes hablar con cualquiera
  ▼
Agente principal (recomendado; el nombre, el que quieras)
  │  reparte el trabajo · recoge los partes · lleva tu palabra
  │
  ├─ GRUPO A  (GA · T-GA)   CANAL 1 · └ HILO 1 · CANAL 2
  └─ GRUPO B  (GB · T-GB)   CANAL 1 · CANAL 2
```

- Cada grupo tiene una **clave** corta, solo de letras (GA, GB): es su nombre en las tablas, el prefijo de sus decisiones en el panel (`GA4`) y el de su sesión de zellij (`T-` y la clave).
- **La cabeza de un grupo, si la quieres**, es una de sus conversaciones: la que eliges para recibir los encargos, repartirlos entre los canales y resumir los partes. Le pones el nombre que quieras. Sin cabeza, se encarga a cada canal directamente.
- **El agente principal (recomendado)** está por encima de los grupos: tú le hablas siempre a él, él reparte el trabajo y te trae los partes. Sin él también funciona: hablas tú con cada grupo.
- Lo técnico (zellij, el equipo, las cuentas) lo llevas tú o la conversación que elijas. Si crece, puede tener su propio grupo.
- Los encargos bajan por el árbol. Los partes suben por el mismo camino.
- Un montaje grande, entero (una empresa con varios canales), en `anexos/ejemplo-empresa.md`. Es solo uno de los posibles.

## Principios

1. **Una conversación, un tema.** Si un tema crece, se parte en hilos (y un hilo, en subhilos).
2. **Todo por escrito.** Normas en `CLAUDE.md`, memoria en `memoria/`, encargos en `bandeja/entrada/`, partes en `bandeja/partes/`.
3. **Nada sale sin tu OK** al texto final, leído entero.
4. **Segundo plano.** Los agentes nunca te roban el foco, el ratón ni el teclado.
5. **Falla cerrado.** Si no se puede saber el estado de algo, no se actúa.
6. **Copia antes de cambiar.** Cada cambio deja una copia `.antes-…` para poder deshacerlo.
7. **Lo no comprobado se dice.** Nadie da por hecho lo que no ha visto.

## Cómo se ve un día

- Por la mañana abres la terminal y ves los grupos con sus puntos de color.
- En el panel tienes las decisiones del día, numeradas, con una opción recomendada (★) y el mejor argumento en contra.
- Contestas en bloque: `GA4 a · GB2 b · GA3 aparcar`.
- Cada respuesta llega a su grupo con tu frase, la hora y la línea donde quedó escrita. Si tienes agente principal, la reparte él.
- Los agentes trabajan. Si uno necesita algo que solo puedes dar tú (tu huella, un pago, tu OK a un texto), te avisa en el panel al momento.

Un día completo, inventado, en `anexos/ejemplos.md`.

## Cómo se comprueba que lo has entendido

Antes de seguir, contesta sin mirar:

- ¿Dónde se escribe una norma que vale para todas las conversaciones? (En el `CLAUDE.md` de arriba del todo.)
- ¿Quién puede enviar un correo a un tercero? (Cualquier agente del canal, solo con tu OK a ese texto, apuntado.)
- ¿Qué significa un punto 🟢 en una pestaña? (Terminó o te necesita.)
- ¿Hace falta una cabeza en cada grupo, o un agente principal? (No. Los dos son opcionales; el agente principal es lo recomendado.)

Si dudas en alguna, vuelve a la tabla de piezas.
