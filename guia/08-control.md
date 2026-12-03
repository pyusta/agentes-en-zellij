# 08 · CONTROL: el panel de vistas html

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

> **En el kit, CONTROL está descrito; su código llegará en próximas versiones:** el montaje de vistas, el menú, el barrido de temporales y `recargar-vista`. Este capítulo trae bocetos y dos comprobadores para empezar: el de las vistas (paso 3) y el de los entregables (paso 5).

---

## Paso 1 · Qué es

**Qué es y para qué**
- El panel de decisiones (capítulo 07) sirve para **decidir rápido**. CONTROL sirve para **leer con calma**: resúmenes, calendarios, cuadros de cifras, páginas de un caso.
- Es **una sola ventana** de un navegador de agentes (capítulo 01, paso 7), no tu navegador. Todas las páginas para ti van ahí, como pestañas o como vistas de un menú.
- Las páginas son ficheros html locales y autónomos: no cargan nada de fuera.

**Cómo**
- Carpeta: `~/agentes/control/`
  - `vistas/` — las páginas publicadas;
  - `retiradas/` — las que salieron del menú (no se borran);
  - `marco/` — la plantilla común;
  - `menu.json` — qué vistas hay y en qué orden.
- Tú eliges en qué pantalla vive esa ventana. Los agentes nunca la traen al frente.

**Ejemplo**
- Pantalla de arriba del monitor: la ventana CONTROL, con el menú «Hoy · Calendario · Cifras · Equipo · GA5».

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
| **Fija** | Hoy (el resumen del día), Calendario, Cifras, Equipo (memoria, disco, cuentas). | Nunca: se actualiza en su sitio. |
| **Temporal** | Una por caso a profundizar (capítulo 07, paso 7), o un informe puntual. | Cuando su tarjeta se contesta o se cierra: va a `retiradas/`. |

- Cada vista está en `menu.json`: `{"id", "titulo", "tipo": "fija"|"temporal", "fichero", "dueno", "codigo"}`.
- Un barrido (lo lanza el panel al juntar respuestas) retira las temporales cuya tarjeta ya tiene respuesta. Si no puede leer alguna tarjeta, no retira nada (falla cerrado).

**Ejemplo**
```json
[
  {"id": "hoy", "titulo": "Hoy", "tipo": "fija", "fichero": "vistas/hoy.html", "dueno": "grupoa/area1"},
  {"id": "GA5", "titulo": "GA5 · Carta de la asesoría", "tipo": "temporal", "fichero": "vistas/GA5.html", "dueno": "grupoa/area2", "codigo": "GA5"}
]
```

**Cómo se comprueba**
- Contesta GA5 en el panel: tras el barrido, `vistas/GA5.html` está en `retiradas/` y ya no sale en el menú.

---

## Paso 3 · El marco común

**Qué es y para qué**
- Todas las páginas iguales: misma cabecera, mismos colores, mismo menú. No tienes que aprender cada una.

**Cómo**
- `marco/` guarda la plantilla: los colores como variables CSS (con modo claro y oscuro), la tipografía, la cabecera y las piezas (cifras, tarjetas, tablas, cronología y plegados). Los plegados van con `<details>` y `<summary>`: el navegador los abre y los cierra solo, sin script.
- Cada página **lleva el marco dentro** (CSS incrustado) y una marca: `<meta name="plantilla" content="marco-v1">`.
- Y una **política de seguridad de contenido (CSP)**, que le dice al navegador que no ejecute nada, no cargue nada de fuera ni del disco y no se conecte a nada, pase lo que pase en la página. Hay **una sola**, entera y exacta:
  `<meta http-equiv="Content-Security-Policy" content="default-src 'none'; img-src data:; font-src data:; style-src 'unsafe-inline'; script-src 'none'; base-uri 'none'; form-action 'none'">`
- **Ninguna vista lleva script**, ni siquiera un `onclick`. Lo que antes pedía uno (plegar y desplegar) lo hace `<details>`.
  - Si un día de verdad hiciera falta un script, nunca con `'unsafe-inline'`: dejaría correr cualquier script que se colara en la página.
  - Se haría con la huella del script del marco (`script-src 'sha256-…'`), y el comprobador tendría que aceptar esa CSP y solo esa.
- **La CSP va lo primero del `<head>`**, antes incluso de `<meta charset>`: lo que el navegador lea antes de ella no queda cubierto.
  - **Justo después, `<meta charset="utf-8">`**: así cabe en los primeros 1024 bytes, que es lo que pide HTML.
  - Antes de `<head>` solo pueden ir `<!doctype html>` y `<html lang="…">`: un `<script>` suelto ahí se ejecutaría antes de la CSP.
- La CSP es la defensa de verdad. El comprobador de abajo es la segunda red: lee la página con el analizador de html de Python, que no es el del navegador y cambia de una versión a otra, y alguna rareza la pueden entender distinto. Por eso es estricto: lo que no conoce, lo rechaza. Pruébalo con tu versión de Python (lo de «Cómo se comprueba»).
- Cada vista lleva su **favicon propio**, incrustado como `data:`, para distinguir las pestañas de un vistazo.
- El comprobador lee la página **entera** (no línea a línea) y no la deja publicar:
  - si no es UTF-8, o si lleva caracteres invisibles o de control (los mismos que filtra el panel, capítulo 07, paso 5);
  - si no empieza exactamente por `<!doctype html>`, `<html lang="…">`, `<head>`, la CSP (ni una letra de más: una CSP «casi igual» puede abrir una puerta) y `<meta charset="utf-8">`;
  - con un `<meta>` que no sea uno de los cuatro de la plantilla (la CSP, el charset, el viewport y la marca), o con uno repetido: fuera el `meta refresh`, una segunda CSP o un `referrer`;
  - sin la marca del marco, o con huecos sin rellenar (`class="hueco"`);
  - con una etiqueta que no está en su lista (fuera `script`, `iframe`, `object`, `embed`, `form`, `base`, `noscript`, `textarea`, `math`…), con un `<link>` que no sea el favicon o con un `<style>` dentro de un `<svg>`;
  - con atributos `on…=` (`onclick`, `onerror`…), con `srcset` o `ping`, o con `javascript:` en cualquier sitio, aunque lleve espacios o saltos de línea en medio;
  - si `href`, `src`, `action`, `poster`, `data` o sus parientes (`xlink:href`, `cite`, `formaction`…) llevan algo que no empieza por `data:` o por `#`;
  - con entidades que no sean `&amp;`, `&lt;`, `&gt;` y `&quot;`: `&#104;ttps://…` es `https://…`, y `java&Tab;script:` es `javascript:`. La página es UTF-8: escribe el carácter tal cual;
  - con comentarios `<!-- -->`, `<![CDATA[…]]>` o `<?…>`, o con un `</style` o un `</title` que no van seguidos de `>` (`</style x>`): el navegador y cada versión de Python no los cierran igual, y por ahí se cuela una etiqueta;
  - con recursos de fuera o del disco: cualquier `algo://` (salvo el espacio de nombres de SVG que llevan los iconos), `file:`, `@import`, un `url()` que no sea `data:` ni `#…`, o una barra invertida en el CSS (con escapes, `u\72l(` es `url(`).
- Guárdalo como `~/trabajo/sistema/herramientas/comprobar-vista` y lánzalo siempre con `python3 -I`, que no carga módulos de la carpeta de la página.

```python
#!/usr/bin/env python3
# comprobar-vista: la segunda red de CONTROL (la primera es la CSP). Lee cada vista ENTERA, con el analizador de html
# de Python y con búsquedas sobre el texto, y dice «bien» o por qué no se publica. Lo que no conoce, lo rechaza.
# Uso: python3 -I comprobar-vista VISTA.html [VISTA.html…]      Códigos: 0 todas bien · 1 alguna no se publica · 2 uso
import re, sys, unicodedata
from html.parser import HTMLParser

CSP = ("default-src 'none'; img-src data:; font-src data:; style-src 'unsafe-inline'; "
       "script-src 'none'; base-uri 'none'; form-action 'none'")
METAS = {   # los cuatro <meta> de la plantilla, exactos y una vez cada uno
    "csp": [("http-equiv", "Content-Security-Policy"), ("content", CSP)],
    "charset": [("charset", "utf-8")],
    "viewport": [("name", "viewport"), ("content", "width=device-width, initial-scale=1")],
    "marca": [("name", "plantilla"), ("content", "marco-v1")],
}
CABEZA = re.compile(r'(?i:<!doctype html>)\s*<html(?: lang="[a-z]{2,3}(?:-[A-Za-z0-9]{2,8})?")?>\s*<head>\s*'
                    r'<meta http-equiv="Content-Security-Policy" content="' + re.escape(CSP) + r'">\s*<meta charset="utf-8">')
ETIQUETAS = set("""html head title meta link style body main header footer nav section article aside div span p br hr
    h1 h2 h3 h4 h5 h6 strong em b i u s small mark sub sup code pre kbd blockquote q abbr time ul ol li dl dt dd
    table caption colgroup col thead tbody tfoot tr th td details summary figure figcaption img a
    svg g path circle ellipse rect line polyline polygon text tspan defs desc lineargradient radialgradient stop
    clippath mask pattern symbol use""".split())
CON_URL = {"href", "xlink:href", "src", "action", "formaction", "poster", "data", "cite", "background", "longdesc",
           "manifest", "icon", "codebase", "archive", "usemap", "lowsrc", "dynsrc"}
SVG_NS = {"http://www.w3.org/2000/svg", "http://www.w3.org/1999/xlink"}


class Vista(HTMLParser):
    # <title> y <textarea> NO como texto literal (las versiones recientes de Python 3.11 a 3.14 lo hacen): dentro de un <svg>
    # el navegador sí ve etiquetas en <title>, y así este analizador también las ve y las comprueba
    RCDATA_CONTENT_ELEMENTS = ()

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.mal, self.metas, self.svg, self.css = [], [], 0, False

    def no(self, motivo):
        self.mal.append("línea %d: %s" % (self.getpos()[0], motivo))

    def handle_starttag(self, tag, attrs):
        self.css = tag == "style"
        if tag not in ETIQUETAS:
            return self.no("etiqueta no permitida: %r" % tag)
        self.svg += tag == "svg"
        if tag == "style" and self.svg:
            self.no("<style> dentro de un <svg>")
        for nombre, valor in attrs:
            v = (valor or "").lower()
            if nombre.startswith("on"):
                self.no("atributo %r (los on…= ejecutan código)" % nombre)
            elif nombre in ("srcset", "imagesrcset", "ping"):
                self.no("atributo %r (usa src con data:)" % nombre)
            elif nombre in CON_URL and not v.startswith(("data:", "#")):
                self.no("%r que no empieza por data: ni por #" % nombre)
            elif nombre == "class" and "hueco" in v.split():
                self.no('quedan huecos (class="hueco")')
            elif nombre == "style" and "\\" in v:
                self.no("barra invertida en un style= (escapes de CSS)")
        if tag == "meta":
            tipo = next((k for k, m in METAS.items() if attrs == m), None)
            if tipo is None or tipo in self.metas:
                self.no("<meta> que no es de la plantilla, o repetido")
            else:
                self.metas.append(tipo)
        if tag == "link" and not (dict(attrs).get("rel") == "icon" and set(dict(attrs)) <= {"rel", "href", "type", "sizes"}):
            self.no("<link> que no es el favicon")

    def handle_startendtag(self, tag, attrs):
        self.handle_starttag(tag, attrs)
        self.css = False
        self.svg -= tag == "svg" and self.svg > 0

    def handle_endtag(self, tag):
        self.css = False
        self.svg -= tag == "svg" and self.svg > 0

    def handle_data(self, data):
        if self.css and "\\" in data:
            self.no("barra invertida en el CSS (con escapes, u\\72l( es url()")

    def handle_comment(self, data):
        self.no("comentario <!-- -->")

    def handle_decl(self, decl):
        if decl.lower() != "doctype html":
            self.no("declaración <!%r>" % decl)

    def unknown_decl(self, data):
        self.no("sección <![…]>")

    def handle_pi(self, data):
        self.no("instrucción <?…>")


def comprobar(ruta):
    try:
        with open(ruta, "rb") as f:
            texto = f.read().decode("utf-8")
    except (OSError, UnicodeDecodeError) as e:
        return ["no se puede leer, o no es UTF-8 (%s)" % type(e).__name__]
    mal = []
    if not CABEZA.match(texto):
        mal.append('no empieza por <!doctype html>, <html>, <head>, la CSP exacta y <meta charset="utf-8"> justo después')
    raros = sorted({"U+%04X" % ord(c) for c in texto if unicodedata.category(c) in ("Cf", "Co", "Cn", "Cs", "Zl", "Zp")
                    or (unicodedata.category(c) == "Cc" and c not in "\t\n")})
    if raros:
        mal.append("caracteres invisibles o de control: " + " ".join(raros[:6]))
    if re.search(r"&(?!(?:amp|lt|gt|quot);)", texto):
        mal.append("una entidad que no es &amp; &lt; &gt; ni &quot; (escribe el carácter tal cual)")
    if re.search(r"(?i)</(?:style|title)(?!>)", texto):
        mal.append("</style o </title con algo antes del «>»: cada versión de Python y el navegador lo cierran distinto")
    if len(re.findall(r"<[!?]", texto)) != 1:
        mal.append("comentarios, <!…> o <?…>: solo vale el <!doctype html> del principio")
    if len(re.findall(r"(?i)http-equiv", texto)) != 1:
        mal.append("más de un http-equiv (refresh, una segunda CSP…)")
    pegado = re.sub(r"\s", "", texto).lower()
    if "javascript:" in pegado or "vbscript:" in pegado:
        mal.append("javascript: (aunque lleve espacios o saltos en medio)")
    if any(u.lower() not in SVG_NS for u in re.findall(r"(?i)[a-z][a-z0-9+.-]*://[^\s\"'<>)]*", texto)):
        mal.append("una dirección algo://, que cargaría algo de fuera")
    if re.search(r"(?i)file:|@import", texto):
        mal.append("file: o @import")
    if any(not u.strip().strip("\"'").strip().lower().startswith(("data:", "#")) for u in re.findall(r"(?i)url\(([^)]*)", texto)):
        mal.append("url() que no es data: ni #…")
    if re.search(r"(?i)<[^<>]*[\s/\"']on[a-z]+\s*=[^<>]*>", texto):
        mal.append("algo como on…= dentro de una etiqueta")
    v = Vista()
    try:
        v.feed(texto)
        v.close()
    except Exception as e:   # si el analizador no la entiende, no se publica
        mal.append("el analizador de html no la entiende (%s)" % type(e).__name__)
    mal += v.mal
    if "marca" not in v.metas:
        mal.append('sin la marca <meta name="plantilla" content="marco-v1">')
    if v.metas[:2] != ["csp", "charset"]:
        mal.append("los dos primeros <meta> no son la CSP y el charset")
    return mal


def main():
    if len(sys.argv) < 2 or sys.argv[1].startswith("-"):
        print("uso: comprobar-vista VISTA.html [VISTA.html…]", file=sys.stderr)
        return 2
    peor = 0
    for ruta in sys.argv[1:]:
        mal = comprobar(ruta)
        print(("NO se publica: %s" if mal else "bien: %s") % ruta)
        for m in mal[:8]:
            print("  - " + m)
        peor = peor or (1 if mal else 0)
    return peor


sys.exit(main())
```

**Ejemplo** (una vista: todas van sin script)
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
<body> … <details><summary>Fuentes</summary> … </details> </body>
</html>
```

**Cómo se comprueba**
```bash
python3 -I ~/trabajo/sistema/herramientas/comprobar-vista ~/agentes/control/vistas/*.html | grep -v '^bien'
```
- No debe salir nada.
- Y que el comprobador frena lo que debe: en una carpeta de prueba (`mktemp -d`), copia el ejemplo de arriba y estropéalo de una en una forma. Cada copia tiene que salir «NO se publica», con su motivo:
  - la CSP con una letra cambiada, o con `script-src 'unsafe-inline'`;
  - `<meta charset>` delante de la CSP, o más abajo;
  - un `<script>` antes de `<head>` o dentro de `<body>`;
  - un `meta refresh`, o un `<meta>` que no sea de la plantilla;
  - `onclick=` (también `<a/onclick=…>`, pegado al atributo anterior y en mayúsculas);
  - `href="javascript:…"`, también con un espacio delante, con un salto de línea en medio y como `java&Tab;script:`;
  - `&#104;` o `&colon;` en un `href`;
  - `src="//servidor.example/x.png"`, `src="x.png"`, un `srcset` y `style="background:url(x.png)"`;
  - `<!-- --!><img …> -->`, un `<noscript>`, un `<style>` dentro de un `<svg>`, `</style x><script>…` y `<svg><title><script>…`;
  - un carácter invisible (U+202E), escrito con un programa, nunca a mano.

---

## Paso 4 · Recargar solo la vista, en segundo plano

**Qué es y para qué**
- Cuando una vista cambia, tienes que ver la versión nueva **sin** que se te recargue toda la ventana, se te abran pestañas repetidas o se te robe el foco.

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
- CANAL 1 actualiza `hoy.html` a las 13:00 y lanza `recargar-vista hoy.html`. Tú, que estabas escribiendo en otra ventana, sigues escribiendo; cuando miras CONTROL, ya está al día.

**Cómo se comprueba**
- Mientras escribes en otra aplicación, lanza la recarga: no pierdes el foco y la ventana no sube.
- `curl -s http://127.0.0.1:9300/json/list | jq '[.[] | select(.url | endswith("/hoy.html"))] | length'` da 1 (no hay copias).

---

## Paso 5 · Modo «entregable»

**Qué es y para qué**
- A veces una vista sale fuera: un informe para un tercero, un PDF. Fuera no pueden ir el menú, las rutas locales, los códigos internos ni las notas de trabajo.

**Cómo**
- La misma página se monta en modo entregable: sin menú, sin rutas, sin códigos (`GA5`), sin la columna de fuentes internas, sin favicon del sistema.
- Antes de entregar, un comprobador busca restos: rutas de tu equipo (de macOS y de Linux), `file:`, correos, direcciones IP, códigos internos, sesiones, bandejas y el menú.

```bash
comprobar_entregable() {   # uso: comprobar_entregable salida/informe.html
  # códigos: de 2 a 6 mayúsculas (la clave del grupo, con una O delante si es una orden) y un número: GA5, OGA13, los tuyos
  if grep -nE '~/|/(User[s]|home)/|file:|[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}|\b([0-9]{1,3}\.){3}[0-9]{1,3}\b|\b[A-Z]{2,7}[0-9]+\b|\bT-[A-Z]+\b|bandeja/|class="menu"' "$1"; then
    echo "NO se entrega: quedan restos internos (rutas, correos, IP o códigos)"; return 1
  fi
  echo "limpio: $1"
}
```

- Busca los códigos por su forma, no por tus claves: así vale para cualquier montaje. Por eso marca también cosas que no son códigos (`MP3`, `SHA256`): mira la línea y, si es eso, apúntalo en el parte.
- Si un correo tiene que ir (por ejemplo, el de contacto), el comprobador lo marca igual: revísalo a mano y apúntalo en el parte.

- Lo que sale fuera sigue la norma de envíos: tu OK al documento final, apuntado (capítulo 03).

**Ejemplo**
- CANAL 2 prepara un resumen de propuesta para un cliente inventado. Lo monta en modo entregable, pasa el comprobador, sube la tarjeta con el PDF y espera tu OK.

**Cómo se comprueba**
- `comprobar_entregable` dice «limpio». Abre el fichero y busca a ojo el menú y las rutas: no están.
