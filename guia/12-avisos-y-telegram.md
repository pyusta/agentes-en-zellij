# 12 · Avisos fuera de la pantalla y Telegram

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

Piezas de este capítulo (instalación: capítulo 01, paso 8; van a `~/trabajo/sistema/herramientas/`):
- `avisos/aviso-telegram`: manda el aviso de `te-necesito` a tu chat privado con un bot de Telegram;
- `avisos/aviso-sms.ejemplo`: plantilla para hacer lo mismo por SMS con tu proveedor (no funciona tal cual);
- `telegram/puente-telegram` y su `telegram/LEEME.md`: une todas las conversaciones de todos los grupos con un grupo de Telegram.

> **Nada de esto hace falta para empezar** (capítulo 00b). Añádelo cuando quieras enterarte de lo urgente sin estar delante de la pantalla.

> **Telegram y el proveedor de SMS son terceros.** Lo que les mandas queda en sus servidores. Por eso los avisos llevan solo una línea corta, sin secretos ni enlaces, y el puente deja fuera los canales que tú digas.

---

## Paso 1 · El aviso de «te necesito» en el móvil

**Qué es y para qué**
- `te-necesito` (capítulo 06, paso 8) pone el aviso en el panel. Si no estás delante, no lo ves.
- Con un **avisador**, el mismo aviso te llega también al móvil, al momento.

**Cómo**
- `KIT_AVISO_FUERA` = la **ruta absoluta** del avisador. Ponla en el entorno de los agentes (por ejemplo, en `~/.zshenv`; capítulo 01, paso 8) y en el de los servicios que usen `te-necesito` (el vigilante de cuota, capítulo 11).
- Cómo lo llama `te-necesito`, al poner un aviso: con el código (o el id `TN-…`) como argumento y el texto por la entrada: grupo, código y qué hace falta.
  - El texto va sin secretos ni enlaces. Si parece llevar una clave, un número largo o una dirección, sale «el detalle, en el panel». `aviso-telegram` lo vuelve a mirar con la misma limpieza y la misma lista de claves que el puente.
  - Si el avisador falla o tarda más de 30 segundos, el aviso del panel queda puesto igual y el fallo va al registro de `te-necesito`.
- **Por Telegram** (`avisos/aviso-telegram`):
  1. crea un bot y tu fichero `~/.config/agentes-telegram/bot.env` (carpeta 700, fichero 600) con `TELEGRAM_BOT_TOKEN` y `TELEGRAM_CHAT_ID` (tu id de usuario): `telegram/LEEME.md`, pasos 1 y 3;
  2. escribe `/start` al bot en privado, para que pueda escribirte;
  3. `export KIT_AVISO_FUERA=~/trabajo/sistema/herramientas/avisos/aviso-telegram`.
  - Otro fichero de configuración: `KIT_TELEGRAM_ENV`. Si el fichero lo pueden leer otros, no manda nada (código 3).
- **Por SMS** (`avisos/aviso-sms.ejemplo`): es una plantilla. Cópiala como `aviso-sms`, adapta su función de envío a la API de tu proveedor, `chmod 700` y pruébala con `--seco`. Configuración en `KIT_SMS_ENV` (fichero 600). **Cada SMS cuesta dinero:** contratarlo es de nivel 3 (capítulo 03, norma 2) y no conviene para avisos que no te paren.
- Códigos de los avisadores: `0` enviado (o `--seco`) · `1` el servicio no lo aceptó o no respondió · `2` uso (sin código, sin texto o con un enlace) · `3` falta la configuración o no es segura.

**Ejemplo**
- CANAL 2 de GRUPO B llega al pago y pone `te-necesito --nuevo "huella para pagar el billete" --grupo GB --en-persona`. Estás fuera: te suena el móvil con `Te necesitan · GB · TN-… · huella para pagar el billete`.

**Cómo se comprueba**
```bash
A=~/trabajo/sistema/herramientas/avisos/aviso-telegram
printf 'prueba\n' | "$A" OPRUEBA1 --seco; echo $?       # «(seco) sendMessage · [OPRUEBA1] prueba»: sin red ni token; 0
printf 'prueba\n' | "$A" OPRUEBA1; echo $?              # de verdad: te llega «prueba» al móvil; 0
```
- Después, con `KIT_AVISO_FUERA` puesta, un `te-necesito --nuevo "prueba" --grupo <tu grupo>` te llega al móvil. Quítalo con `ya-no`.

---

## Paso 2 · El puente de Telegram, para todos los grupos

**Qué es y para qué**
- Trabajar con tus conversaciones desde el móvil. Un grupo de Telegram con temas, **un tema por conversación** («GRUPO A · CANAL 1»: el rótulo del grupo y el de la conversación, sea canal o hilo):
  - **espejo:** lo que escribes en el panel (👤) y lo que contesta la conversación (🤖) sale en su tema;
  - **entrada:** lo que escribes en un tema le llega a esa conversación.
- **Un solo puente para todos los grupos:** lee `grupos.tsv` y `areas.tsv`. Telegram admite un solo lector por bot, así que no se monta uno por sesión.

**Cómo**
- Los pasos, en `telegram/LEEME.md`: crear el bot, el grupo con temas, el fichero de configuración, preparar los temas (`puente-telegram --preparar`) y lanzarlo como servicio (capítulo 13).
- Necesita la **línea de estado** (capítulo 11): solo teclea en un panel que la enseña.
- Cómo entra lo que escribes, con las mismas precauciones que un agente (capítulo 06, paso 9):
  - solo si la conversación no está trabajando y su caja de escribir está vacía; antes del Intro comprueba que en la caja está solo lo suyo;
  - si no puede, lo guarda en una cola y te lo dice en el tema;
  - no despierta conversaciones pausadas;
  - los mensajes que empiezan por `/`, `!`, `#` o `&` no se pasan: esas órdenes y atajos, en el panel.
- **Seguridad:**
  - solo atiende a **una persona** (tu id) y solo en **su** grupo. Lo que escriba otra se ignora;
  - en el grupo, **solo tú y el bot**. El puente lo comprueba con Telegram (2 miembros, y tú uno de ellos) al aprender el grupo, al arrancar y cada 5 minutos. Si hay alguien más, deja de espejar y de atender el grupo, y te avisa (registro, salida de errores y tu chat privado con el bot). Mejor aún, fija el grupo en `TELEGRAM_GRUPO`;
  - el bot, administrador del grupo con un solo permiso: gestionar temas;
  - el token, solo en su fichero 600. Si se filtra, se revoca en BotFather. Los errores apuntan solo su tipo, nunca la URL que lo lleva;
  - los canales con datos delicados, fuera: en `telegram-fuera.tsv`, junto a `areas.tsv` (una carpeta bajo `~/trabajo` por línea; así vale también para el servicio). Al arrancar apunta cuáles quedan fuera y avisa si alguna ya tenía tema;
  - lo que sale va limpio (sin control, ANSI, bidi ni invisibles) y lo que parece una clave sale como «🔒» (la lista, en `telegram/LEEME.md`). Es una red, no una garantía.
- **Tu cuenta de Telegram manda en los agentes.** Quien la tenga escribe en los temas como si fueras tú. Por eso:
  - verificación en dos pasos activada, y mira de vez en cuando sus sesiones activas (Ajustes → Dispositivos);
  - si pierdes el móvil o ves una sesión que no es tuya, apaga el puente al momento (capítulo 13) y cierra esa sesión desde otro dispositivo.
- **Lo que escribes por Telegram cuenta como si lo teclearas en el panel** de esa conversación, pero **nunca vale como OK de nivel 3** (capítulo 03): ni un envío a terceros, ni dinero, ni un borrado de lo único. No pasa por el fichero de respuestas (capítulo 04). Para eso, el panel de decisiones: así queda escrito con su huella.

**Ejemplo**
- En el tren, escribes en el tema «GRUPO A · CANAL 1»: *¿cuántos movimientos quedan sin justificante?*. A los segundos, la respuesta sale en el mismo tema.

**Cómo se comprueba**
```bash
P=~/trabajo/sistema/herramientas/telegram/puente-telegram
"$P" --estado              # cada conversación con su sesión, su panel y su tema (sin red)
"$P" --preparar --seco     # qué temas crearía (sin red)
```
- Escribe «hola» en el tema de una conversación libre: aparece en su panel y su respuesta vuelve al tema.
- Lo que no hace todavía (fotos, ficheros, voz; un grupo de Telegram por grupo): `telegram/LEEME.md`, al final.
