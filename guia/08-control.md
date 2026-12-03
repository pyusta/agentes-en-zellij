# 08 · CONTROL: el panel de vistas html

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

> **En la v1.1, CONTROL está descrito; su código llegará en próximas versiones:** el montaje de vistas, el menú, el barrido de temporales y `recargar-vista`. Este capítulo trae bocetos y dos comprobadores cortos para empezar.

---

## Paso 1 · Qué es

**Qué es y para qué**
- El panel de decisiones (capítulo 07) sirve para **decidir rápido**. CONTROL sirve para **leer con calma**: resúmenes, calendarios, cuadros de cifras, páginas de un caso.
- Es **una sola ventana** de un navegador de agentes (capítulo 01, paso 7), no el navegador del Director. Todas las páginas para el Director van ahí, como pestañas o como vistas de un menú.
- Las páginas son ficheros html locales y autónomos: no cargan nada de fuera.

**Cómo**
- Carpeta: `~/agentes/control/`
  - `vistas/` — las páginas publicadas;
  - `retiradas/` — las que salieron del menú (no se borran);
  - `marco/` — la plantilla común;
  - `menu.json` — qué vistas hay y en qué orden.
- El Director elige en qué pantalla vive esa ventana. Los agentes nunca la traen al frente.

**Ejemplo**
- Pantalla de arriba del monitor: la ventana CONTROL, con el menú «Hoy · Calendario · Cifras · Sistema · EMP5».

**Cómo se comprueba**
```bash
curl -s http://127.0.0.1:9300/json/list | jq -r '.[] | select(.type == "page") | .url' | grep -c '/control/vistas/'
```
Debe dar el número de vistas abiertas.

---

## Paso 2 · Vistas fijas y vistas temporales

**Qué es y para qué**
- Unas páginas se miran cada día. Otras solo mientras un caso está abierto. Si se mezclan, el menú crece sin fin.

**Cómo**

| Tipo | Qué | Cuándo sale del menú |
|---|---|---|
| **Fija** | Hoy (resumen del Jefe), Calendario, Cifras de la empresa, Sistema (memoria, disco, cuentas). | Nunca: se actualiza en su sitio. |
| **Temporal** | Una por caso a profundizar (capítulo 07, paso 7), o un informe puntual. | Cuando su tarjeta se contesta o se cierra: va a `retiradas/`. |

- Cada vista está en `menu.json`: `{"id", "titulo", "tipo": "fija"|"temporal", "fichero", "dueno", "codigo"}`.
- Un barrido (lo lanza el panel al juntar respuestas) retira las temporales cuya tarjeta ya tiene respuesta. Si no puede leer alguna tarjeta, no retira nada (falla cerrado).

**Ejemplo**
```json
[
  {"id": "hoy", "titulo": "Hoy", "tipo": "fija", "fichero": "vistas/hoy.html", "dueno": "gabinete/jefe"},
  {"id": "EMP5", "titulo": "EMP5 · Carta de la asesoría", "tipo": "temporal", "fichero": "vistas/EMP5.html", "dueno": "empresa/legal", "codigo": "EMP5"}
]
```

**Cómo se comprueba**
- Contesta EMP5 en el panel: tras el barrido, `vistas/EMP5.html` está en `retiradas/` y ya no sale en el menú.

---

## Paso 3 · El marco común

**Qué es y para qué**
- Todas las páginas iguales: misma cabecera, mismos colores, mismo menú. El Director no tiene que aprender cada una.

**Cómo**
- `marco/` guarda la plantilla: los colores como variables CSS (con modo claro y oscuro), la tipografía, la cabecera y las piezas (cifras, tarjetas, tablas, cronología, plegados).
- Cada página **lleva el marco dentro** (CSS incrustado) y una marca: `<meta name="plantilla" content="marco-v1">`.
- Y una **política de seguridad de contenido (CSP)**, que le dice al navegador que no cargue nada de fuera ni del disco, ni se conecte a nada, pase lo que pase en la página. Hay **dos, y solo dos**, enteras y exactas:
  - **sin script** (la de casi todas las vistas: no se ejecuta nada, ni siquiera un `onclick`):
    `<meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data:; font-src data:; style-src 'unsafe-inline'; script-src 'none'; base-uri 'none'; form-action 'none'">`
  - **con script** (solo si la vista lo necesita, por ejemplo para plegar y desplegar):
    `<meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data:; font-src data:; style-src 'unsafe-inline'; script-src 'unsafe-inline'; base-uri 'none'; form-action 'none'">`
- **La CSP va lo primero del `<head>`**, antes incluso de `<meta charset>`: lo que el navegador lea antes de ella no queda cubierto. El `charset` sigue cabiendo en los primeros 1024 bytes, que es lo que pide HTML. Y antes de `<head>` solo pueden ir `<!doctype html>` y `<html lang="…">`: un `<script>` suelto ahí se ejecutaría antes de la CSP.
- Es la defensa de verdad: el comprobador de abajo solo es la segunda red, y se le pueden escapar cosas (el segundo candidato de un `srcset`, una dirección que se arma en un script).
- Cada vista lleva su **favicon propio**, incrustado como `data:`, para distinguir las pestañas de un vistazo.
- Un comprobador no publica una página:
  - sin la marca del marco;
  - si lo primero del `<head>` no es **exactamente** una de las dos CSP (ni una letra de más: una CSP «casi igual» puede abrir una puerta), si hay más de una CSP o si hay algo antes de `<head>`;
  - con la CSP con script en una página que no lleva ningún script;
  - con un `meta refresh` (`http-equiv="refresh"`, que salta solo a otra dirección);
  - con entidades `&#` en cualquier sitio: en un atributo esconden direcciones (`&#104;ttps://…` es `https://…`), y la página es UTF-8, así que en el texto no hacen falta (escribe el carácter tal cual);
  - con recursos de fuera o del disco, o con huecos sin rellenar. Mira comillas dobles y simples, `srcset`, `url()` de CSS, `@import`, direcciones sin esquema (`//servidor/…`) y `file:`. Solo deja pasar los `data:`, las referencias internas `url(#…)` y el espacio de nombres de SVG que llevan los iconos.

```bash
# las dos únicas CSP que se aceptan, enteras y exactas
CSP_CON_SCRIPT="default-src 'none'; img-src data:; font-src data:; style-src 'unsafe-inline'; script-src 'unsafe-inline'; base-uri 'none'; form-action 'none'"
CSP_SIN_SCRIPT="default-src 'none'; img-src data:; font-src data:; style-src 'unsafe-inline'; script-src 'none'; base-uri 'none'; form-action 'none'"
comprobar_vista() {   # uso: comprobar_vista vistas/hoy.html
  local f=$1 primera csp
  grep -q '<meta name="plantilla" content="marco-v1">' "$f" || { echo "sin marco: $f"; return 1; }
  # la CSP, lo primero: antes solo pueden ir <!doctype html>, <html …> y <head>; nada que el navegador cargue sin ella
  primera=$(perl -0777 -ne 'print $1 if /\A\s*<!doctype html>\s*<html(?: lang="[a-z-]+")?>\s*<head>\s*(<[^>]*>)/i' "$f")
  [ -n "$primera" ] || { echo "antes de <head> hay algo más, o falta <head>: $f"; return 1; }
  case "$primera" in
    "<meta http-equiv=\"Content-Security-Policy\" content=\"$CSP_SIN_SCRIPT\">") csp=sin ;;
    "<meta http-equiv=\"Content-Security-Policy\" content=\"$CSP_CON_SCRIPT\">") csp=con ;;
    *) echo "la CSP no es lo primero del <head>, o no es exactamente una de las dos: $f"; return 1 ;;
  esac
  [ "$(grep -oi 'Content-Security-Policy' "$f" | wc -l | tr -d ' ')" = 1 ] || { echo "más de una CSP: $f"; return 1; }
  # sin script, la CSP que no deja ejecutar nada
  if [ "$csp" = con ] && ! grep -qiE '<script|[[:space:]]on[a-z]+[[:space:]]*=' "$f"; then
    echo "no lleva script: tiene que llevar la CSP con script-src 'none': $f"; return 1; fi
  # ni recargas ni saltos a otra dirección, ni entidades &# (esconden direcciones: &#104;ttps…)
  grep -qiE "http-equiv[[:space:]]*=[[:space:]]*[\"']?refresh" "$f" && { echo "lleva meta refresh: $f"; return 1; }
  grep -q '&#' "$f" && { echo "lleva entidades &# (la página es UTF-8: escribe el carácter tal cual): $f"; return 1; }
  # cualquier http(s), ws(s) o ftp, con o sin comillas, en atributos, srcset, CSS o scripts (salvo el espacio de nombres de SVG)
  if grep -oiE "(https?|wss?|ftp)://[^\"' )>,]+" "$f" | grep -viqx 'http://www\.w3\.org/2000/svg'; then echo "carga algo de fuera: $f"; return 1; fi
  # direcciones sin esquema, ficheros locales, @import y url() que no sean data: ni #
  if grep -qiE "(src|href|srcset|action|poster|data)[[:space:]]*=[[:space:]]*[\"']?//|file:|@import" "$f" \
     || grep -oiE "url\([[:space:]]*[\"']?[^\"')]*" "$f" | grep -viqE "url\([[:space:]]*[\"']?(data:|#)"; then
    echo "carga algo de fuera o del disco: $f"; return 1; fi
  grep -q 'class="hueco"' "$f" && { echo "quedan huecos: $f"; return 1; }
  echo "bien: $f"
}
```

**Ejemplo** (una vista sin script)
```html
<!doctype html>
<html lang="es">
<head>
  <meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data:; font-src data:; style-src 'unsafe-inline'; script-src 'none'; base-uri 'none'; form-action 'none'">
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="plantilla" content="marco-v1">
  <title>Hoy</title>
  <link rel="icon" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'><circle cx='8' cy='8' r='7' fill='%23e0a000'/></svg>">
  <style>/* aquí va el CSS del marco, entero */</style>
</head>
<body> … </body>
</html>
```

**Cómo se comprueba**
```bash
for v in ~/agentes/control/vistas/*.html; do comprobar_vista "$v"; done | grep -v '^bien'
```
- No debe salir nada.
- Y que el comprobador frena lo que debe: en una carpeta de prueba (`mktemp -d`), copia una vista buena y estropéala de una en una forma (cambia una letra de la CSP, pon `<meta charset>` delante de ella, quita el script de una vista con la CSP con script, añade un `meta refresh`, escribe un `&#104;` en un `href`, pon un `<script>` antes de `<head>`). Cada copia tiene que salir rechazada, con su motivo.

---

## Paso 4 · Recargar solo la vista, en segundo plano

**Qué es y para qué**
- Cuando una vista cambia, el Director debe ver la versión nueva **sin** que se le recargue toda la ventana, se le abran pestañas repetidas o se le robe el foco.

> **El puerto CDP da control total de ese navegador** a cualquier programa de tu equipo (capítulo 01, paso 7): solo en `127.0.0.1`, con un perfil propio y sin cuentas sensibles abiertas en él.

**Cómo**
- Por CDP, en el navegador de agentes:
  - si la vista ya está abierta, se recarga **esa pestaña** (`Page.reload`);
  - si no lo está, se abre una pestaña nueva **en segundo plano** (`Target.createTarget` con `background: true`);
  - nunca `activate`, nunca traer la ventana al frente.
- `recargar-vista` está descrita; el código llegará en próximas versiones. Mientras, un boceto con Python y la librería `websocket-client` (sin probar en tu equipo: compruébalo antes de usarlo):

```python
#!/usr/bin/env python3
# recargar-vista (boceto): recarga una vista de CONTROL sin traerla al frente.
import json, sys, urllib.request
import websocket                      # pip install websocket-client
PUERTO, VISTA = 9300, sys.argv[1]     # p. ej. «hoy.html»
pestanas = json.load(urllib.request.urlopen(f"http://127.0.0.1:{PUERTO}/json/list"))
for p in pestanas:
    if p.get("type") == "page" and p.get("url", "").endswith("/" + VISTA):
        ws = websocket.create_connection(p["webSocketDebuggerUrl"])
        ws.send(json.dumps({"id": 1, "method": "Page.reload", "params": {"ignoreCache": True}}))
        ws.recv(); ws.close()
        print("recargada:", VISTA)
        break
else:
    sys.exit("no está abierta: ábrela en segundo plano (Target.createTarget, background) sin traerla al frente")
```

- Si el navegador rechaza la conexión por su origen, arráncalo con `--remote-allow-origins=http://127.0.0.1:9300`.

**Ejemplo**
- El Jefe actualiza `hoy.html` a las 13:00 y lanza `recargar-vista hoy.html`. El Director, que estaba escribiendo en otra ventana, sigue escribiendo; cuando mira CONTROL, ya está al día.

**Cómo se comprueba**
- Mientras escribes en otra aplicación, lanza la recarga: no pierdes el foco y la ventana no sube.
- `curl -s http://127.0.0.1:9300/json/list | jq '[.[] | select(.url | endswith("/hoy.html"))] | length'` da 1 (no hay copias).

---

## Paso 5 · Modo «entregable»

**Qué es y para qué**
- A veces una vista sale fuera: un informe para un tercero, un PDF. Fuera no pueden ir el menú, las rutas locales, los códigos internos ni las notas de trabajo.

**Cómo**
- La misma página se monta en modo entregable: sin menú, sin rutas, sin códigos (`EMP5`), sin la columna de fuentes internas, sin favicon del sistema.
- Antes de entregar, un comprobador busca restos: rutas de tu equipo (de macOS y de Linux), `file:`, correos, direcciones IP, códigos internos, sesiones, bandejas y el menú.

```bash
comprobar_entregable() {   # uso: comprobar_entregable salida/informe.html
  if grep -nE '~/|/(User[s]|home)/|file:|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|\b([0-9]{1,3}\.){3}[0-9]{1,3}\b|\bO?(GAB|SIS|EMP|PROF|PERS)[0-9]+\b|\bT-[A-Z]+\b|bandeja/|class="menu"' "$1"; then
    echo "NO se entrega: quedan restos internos (rutas, correos, IP o códigos)"; return 1
  fi
  echo "limpio: $1"
}
```

- Si un correo tiene que ir (por ejemplo, el de contacto), el comprobador lo marca igual: revísalo a mano y apúntalo en el parte.

- Lo que sale fuera sigue la norma de envíos: OK del Director al documento final, apuntado (capítulo 03).

**Ejemplo**
- VENTAS prepara un resumen de propuesta para un cliente inventado. Lo monta en modo entregable, pasa el comprobador, sube la tarjeta con el PDF y espera el OK.

**Cómo se comprueba**
- `comprobar_entregable` dice «limpio». Abre el fichero y busca a ojo el menú y las rutas: no están.
