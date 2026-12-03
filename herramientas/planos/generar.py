#!/usr/bin/env python3
"""generar.py [--seco | --comprobar] [--panel CLAVE] — fabrica el plano in-<CLAVE>.kdl de cada grupo a partir de grupos.tsv y areas.tsv.
Para qué: nadie edita los planos a mano. Añadir, quitar o reordenar una conversación es cambiar una línea de areas.tsv y volver a generar.
Lee, en KIT_PLANOS (por defecto ~/trabajo/sistema/planos):
  grupos.tsv  CLAVE⇥SESIÓN⇥RÓTULO           (la SESIÓN tiene que ser KIT_PREFIJO + CLAVE: T-EMP)
  areas.tsv   CLAVE⇥carpeta bajo ~/trabajo⇥RÓTULO   (una fila por conversación, en el orden de las pestañas)
Escribe ahí mismo un in-<CLAVE>.kdl por grupo:
  · una pestaña por conversación; la primera fila de cada grupo (su cabeza) arranca abierta y las demás, pausadas (start_suspended);
  · cada una con el UUID del .session-id de su carpeta: claude --resume <uuid> <ajustes>; y solo si sale con 1 (no la encuentra:
    la primera vez), claude --session-id <uuid> <ajustes>; con <ajustes> = --settings <KIT_AJUSTES> --setting-sources project,local;
  · si a una carpeta le falta el .session-id, lo crea (uuid4), salvo que un plano ya tenga un UUID para esa carpeta: entonces usa ese
    (así no se pierde su conversación). Nunca cambia un .session-id que exista;
  · --panel CLAVE: añade la pestaña PANEL detrás de la cabeza de ese grupo, con herramientas/panel-minimo. No es una conversación.
Falla cerrado: si una fila está mal, falta una carpeta, un rótulo se repite o un UUID sale dos veces (en las tablas o en cualquier
in-*.kdl de la carpeta), no escribe nada: ni planos ni .session-id.
Al cambiar un plano, guarda el anterior en copias/in-<CLAVE>.kdl.antes-<fecha>. No toca lo que está abierto: un grupo coge su plano
nuevo al reabrir su sesión.
Opciones: --seco  enseña lo que haría y los planos, sin escribir nada.
          --comprobar  dice si los planos están al día, sin escribir nada.
Variables: KIT_PLANOS, KIT_PREFIJO (por defecto «T-»), KIT_AJUSTES (por defecto ~/trabajo/sistema/config/claude.json).
Códigos: 0 hecho (con --comprobar: todo al día) · 1 con --comprobar: algo cambiaría · 2 uso, tablas o planos mal: no se escribe nada.
"""
import sys
if not sys.flags.isolated:
    del sys.path[0]   # sin -I, Python buscaría módulos antes en la carpeta del script
import glob, os, re, shutil, time, uuid

H = os.path.expanduser("~")
BASE = os.path.join(H, "trabajo")
PLANOS = os.environ.get("KIT_PLANOS") or os.path.join(BASE, "sistema", "planos")
PREFIJO = os.environ.get("KIT_PREFIJO", "T-")
AJUSTES = os.environ.get("KIT_AJUSTES") or os.path.join(BASE, "sistema", "config", "claude.json")
PANEL = os.path.join(BASE, "sistema", "herramientas", "panel-minimo")

# Lo que acaba dentro del plano (y de «bash -c») se valida antes: nada de comillas, barras invertidas, espacios en rutas ni «..».
UUID = re.compile(r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}")
CLAVE = re.compile(r"[A-Z]{2,6}")
PRE = re.compile(r"[A-Za-z0-9_-]{0,30}")
AREA = re.compile(r"[a-z0-9_-]+(/[a-z0-9_-]+)*")
ROTULO = re.compile(r"(?:[├└] )?[A-ZÁÉÍÓÚÜÑ0-9][A-ZÁÉÍÓÚÜÑ0-9 _-]{0,29}")
ROTULO_GRUPO = re.compile(r"[^\x00-\x1f\x7f\"\\]{1,40}")
RUTA = re.compile(r"/[A-Za-z0-9/._-]+")


class Mal(Exception):
    pass


def filas(nombre):
    ruta = os.path.join(PLANOS, nombre)
    try:
        texto = open(ruta, encoding="utf-8").read()
    except OSError as e:
        raise Mal("no puedo leer %s (%s)" % (ruta, e.strerror))
    except UnicodeDecodeError:
        raise Mal("%s no está en UTF-8" % ruta)
    for n, linea in enumerate(texto.split("\n"), 1):
        if not linea.strip():
            continue
        if "\r" in linea:
            raise Mal("%s, línea %d: fin de línea de Windows (\\r); guárdalo con saltos de línea normales" % (nombre, n))
        if linea.lstrip().startswith("#"):
            raise Mal("%s, línea %d: sin comentarios ni cabecera (el arranque tomaría la línea por un grupo)" % (nombre, n))
        partes = linea.split("\t")
        if len(partes) != 3:
            raise Mal("%s, línea %d: hacen falta 3 columnas separadas por tabulador (hay %d)" % (nombre, n, len(partes)))
        yield n, partes


def usos_de(ruta):
    """(uuid, cwd) de cada «--resume <uuid>» de un plano, con el cwd de su panel."""
    usos, cwd = [], None
    try:
        lineas = open(ruta, encoding="utf-8", errors="replace").read().split("\n")
    except OSError as e:
        raise Mal("no puedo leer %s (%s)" % (ruta, e.strerror))
    for linea in lineas:
        m = re.search(r'cwd="([^"]*)"', linea)
        if m:
            cwd = m.group(1).rstrip("/")
        for u in re.findall(r"--resume ([0-9a-f-]{36})", linea):
            usos.append((u, cwd))
    return usos


def cuantas(n):
    if n == 1:
        return "1 conversación, en su pestaña, abierta"
    return "%d conversaciones, una por pestaña; la primera, abierta; %s, pausadas" % (n, "la otra" if n == 2 else "las demás")


def orden(u, aj):
    """La orden de la pestaña. --session-id solo si --resume sale con 1 («No conversation found»): si muere por una señal (128 o
    más) o falla por otra cosa, no se lanza otra conversación con el mismo UUID, y la pestaña acaba con el código de --resume."""
    return "claude --resume %s %s; r=$?; if [ $r -eq 1 ]; then claude --session-id %s %s; else exit $r; fi" % (u, aj, u, aj)


def plano(clave, sesion, rotulo_grupo, filas_g, con_panel):
    aj = "--settings %s --setting-sources project,local" % AJUSTES
    L = ["// in-%s.kdl — GENERADO por generar.py: no se edita a mano (se cambia areas.tsv y se vuelve a generar)." % clave,
         "// Grupo %s (%s), sesión %s: %s." % (clave, rotulo_grupo, sesion, cuantas(len(filas_g)))]
    if con_panel:
        L.append("// Con la pestaña PANEL detrás de la cabeza (generar.py --panel %s): no es una conversación." % clave)
    L += ["layout {",
          "    default_tab_template {",
          '        pane size=1 borderless=true { plugin location="zellij:compact-bar"; }',
          "        children",
          "    }"]
    for i, (area, rotulo, u) in enumerate(filas_g):
        L += ['    tab name="%s"%s {' % (rotulo, " focus=true" if i == 0 else ""),
              '        pane name="%s" cwd="%s/%s" command="bash" {' % (rotulo, BASE, area),
              '            args "-c" "%s"' % orden(u, aj)]
        if i > 0:
            L.append("            start_suspended true")
        L += ["        }", "    }"]
        if i == 0 and con_panel:
            L += ['    tab name="PANEL" {',
                  '        pane name="PANEL" cwd="%s" command="bash" {' % BASE,
                  '            args "%s"' % PANEL,
                  "        }", "    }"]
    L.append("}")
    return "\n".join(L) + "\n"


def preparar(panel):
    """Lee y valida todo. Devuelve (planos {fichero: (texto, resumen)}, nuevos [(carpeta, uuid, origen)], avisos)."""
    avisos = []
    if not RUTA.fullmatch(BASE):
        raise Mal("la carpeta de inicio (%s) tiene caracteres que el plano no admite (solo letras, cifras, / . _ -)" % BASE)
    if not RUTA.fullmatch(AJUSTES):
        raise Mal("KIT_AJUSTES (%s) tiene que ser una ruta absoluta sin espacios ni comillas" % AJUSTES)
    if not PRE.fullmatch(PREFIJO):
        raise Mal("KIT_PREFIJO (%r) solo admite letras, cifras, _ y -" % PREFIJO)
    if not os.path.isfile(AJUSTES):
        avisos.append("Aviso: falta %s (los ajustes de los agentes, guia/01, paso 3): sin él, claude no arrancará" % AJUSTES)
    if not os.path.isfile(PANEL) and panel:
        avisos.append("Aviso: falta %s: la pestaña PANEL no arrancará hasta que lo copies" % PANEL)

    grupos = []                                     # (clave, sesión, rótulo), en orden
    for n, (c, s, r) in filas("grupos.tsv"):
        if not CLAVE.fullmatch(c):
            raise Mal("grupos.tsv, línea %d: clave «%s» no válida (de 2 a 6 mayúsculas, sin tildes)" % (n, c))
        if s != PREFIJO + c:
            raise Mal("grupos.tsv, línea %d: la sesión de %s tiene que ser «%s» (KIT_PREFIJO + CLAVE), no «%s»" % (n, c, PREFIJO + c, s))
        if not ROTULO_GRUPO.fullmatch(r):
            raise Mal("grupos.tsv, línea %d: rótulo vacío o con comillas o caracteres de control" % n)
        if any(g[0] == c for g in grupos):
            raise Mal("grupos.tsv, línea %d: el grupo %s ya estaba" % (n, c))
        grupos.append((c, s, r))
    if not grupos:
        raise Mal("grupos.tsv no tiene ningún grupo")
    if panel and panel not in [g[0] for g in grupos]:
        raise Mal("--panel %s: ese grupo no está en grupos.tsv" % panel)

    areas = {g[0]: [] for g in grupos}               # clave → [(carpeta, rótulo, n)]
    carpetas = {}
    for n, (c, a, r) in filas("areas.tsv"):
        if c not in areas:
            raise Mal("areas.tsv, línea %d: el grupo %s no está en grupos.tsv" % (n, c))
        if not AREA.fullmatch(a):
            raise Mal("areas.tsv, línea %d: carpeta «%s» no válida (minúsculas sin tildes, cifras, _ - y /; sin «..»)" % (n, a))
        if not ROTULO.fullmatch(r):
            raise Mal("areas.tsv, línea %d: rótulo «%s» no válido (mayúsculas, cifras y espacios, hasta 30; «├ » o «└ » delante)" % (n, r))
        if a in carpetas:
            raise Mal("areas.tsv, línea %d: la carpeta %s ya sale en la línea %d (saldría una conversación doble)" % (n, a, carpetas[a]))
        if any(x[1] == r for x in areas[c]) or (c == panel and r == "PANEL"):
            raise Mal("areas.tsv, línea %d: el rótulo «%s» se repite en el grupo %s" % (n, r, c))
        if not os.path.isdir(os.path.join(BASE, a)):
            raise Mal("areas.tsv, línea %d: no existe la carpeta ~/trabajo/%s (créala con su CLAUDE.md, guia/02, o corrige la línea)" % (n, a))
        carpetas[a] = n
        areas[c].append((a, r, n))
    for c, _, _ in grupos:
        if not areas[c]:
            raise Mal("el grupo %s no tiene ninguna conversación en areas.tsv" % c)

    # lo que dicen hoy los planos de la carpeta: los de los grupos se van a rehacer; los demás (ajenos) se quedan como están
    destino = {"in-%s.kdl" % g[0] for g in grupos}
    usos = {}                                       # fichero → [(uuid, cwd)]
    for ruta in sorted(glob.glob(os.path.join(PLANOS, "in-*.kdl"))):
        usos[os.path.basename(ruta)] = usos_de(ruta)
    ajenos = {}
    for f, us in usos.items():
        if f not in destino:
            avisos.append("Aviso: %s no es de ningún grupo de grupos.tsv: el arranque no lo usa; si ya no vale, sácalo de %s" % (f, PLANOS))
            for u, _ in us:
                ajenos.setdefault(u, f)
    conocidos = {u for us in usos.values() for u, _ in us}

    ids, nuevos = {}, []                             # carpeta → uuid; [(carpeta, uuid, origen)]
    for a in carpetas:
        sid = os.path.join(BASE, a, ".session-id")
        if os.path.lexists(sid):
            try:
                u = open(sid, encoding="utf-8").read().strip()
            except (OSError, UnicodeDecodeError):
                raise Mal("no puedo leer %s" % sid)
            if not UUID.fullmatch(u):
                raise Mal("%s/.session-id no es un UUID en minúsculas: corrígelo a mano (no lo cambio yo)" % a)
            ids[a] = u
            continue
        cwd = os.path.join(BASE, a)
        del_plano = sorted({u for us in usos.values() for u, w in us if w == cwd})
        if len(del_plano) > 1:
            raise Mal("a %s le falta el .session-id y los planos le dan varios UUID (%s): escribe a mano el bueno"
                      % (a, ", ".join(x[:8] for x in del_plano)))
        if del_plano:
            u, origen = del_plano[0], "recuperado de un plano"
        else:
            u = str(uuid.uuid4())
            while u in conocidos or u in ids.values():
                u = str(uuid.uuid4())
            origen = "nuevo"
        ids[a] = u
        nuevos.append((a, u, origen))

    quien = {}
    for a, u in ids.items():
        if u in quien:
            raise Mal("%s y %s tienen el mismo .session-id (%s…): saldría una conversación doble" % (quien[u], a, u[:8]))
        quien[u] = a
        if u in ajenos:
            raise Mal("el UUID de %s (%s…) ya sale en %s, que no es de ningún grupo: saldría doble. Saca ese plano de %s"
                      % (a, u[:8], ajenos[u], PLANOS))

    planos = {}
    for c, s, r in grupos:
        filas_g = [(a, rot, ids[a]) for a, rot, _ in areas[c]]
        n = len(filas_g)
        resumen = ("1 pestaña (abierta)" if n == 1 else "%d pestañas (1 abierta, %d pausada%s)" % (n, n - 1, "" if n == 2 else "s")) \
            + (" + PANEL" if c == panel else "")
        planos["in-%s.kdl" % c] = (plano(c, s, r, filas_g, c == panel), resumen)
    for f in sorted(destino):
        ruta = os.path.join(PLANOS, f)
        if os.path.isfile(ruta) and not panel_en(planos[f][0]):
            try:
                if panel_en(open(ruta, encoding="utf-8", errors="replace").read()):
                    avisos.append("Aviso: %s lleva hoy la pestaña PANEL y no has pedido --panel %s: el plano nuevo va sin ella" % (f, f[3:-4]))
            except OSError:
                pass
    return planos, nuevos, avisos


def panel_en(texto):
    return re.search(r'^    tab name="PANEL"', texto, re.M) is not None


def escribir_atomico(ruta, texto):
    tmp = "%s.tmp-%d" % (ruta, os.getpid())
    with open(tmp, "w", encoding="utf-8") as fh:
        fh.write(texto)
    os.replace(tmp, ruta)


def main():
    args = sys.argv[1:]
    seco = comprobar = False
    panel = None
    while args:
        a = args.pop(0)
        if a == "--seco":
            seco = True
        elif a == "--comprobar":
            comprobar = True
        elif a == "--panel" and args:
            panel = args.pop(0)
        elif a in ("-h", "--help"):
            print(__doc__.strip())
            return 0
        else:
            print(__doc__.strip().splitlines()[0], file=sys.stderr)
            return 2
    if seco and comprobar:
        print("--seco y --comprobar no van juntas", file=sys.stderr)
        return 2
    try:
        planos, nuevos, avisos = preparar(panel)
    except Mal as e:
        print("generar.py: %s; no escribo nada" % e, file=sys.stderr)
        return 2
    for a in avisos:
        print(a, file=sys.stderr)

    cambios = 0
    estado = {}
    for f, (texto, _) in planos.items():
        ruta = os.path.join(PLANOS, f)
        try:
            viejo = open(ruta, encoding="utf-8").read()
        except FileNotFoundError:
            viejo = None
        except (OSError, UnicodeDecodeError):
            viejo = ""
        estado[f] = "nuevo" if viejo is None else ("igual" if viejo == texto else "cambia")
        cambios += estado[f] != "igual"
    for a, u, origen in nuevos:
        print(".session-id %s en %s: %s…" % ("recuperado" if origen != "nuevo" else "nuevo", a, u[:8]))

    if comprobar:
        for f, (_, resumen) in planos.items():
            print("%s: %s" % (f, {"igual": "al día", "nuevo": "falta", "cambia": "cambiaría"}[estado[f]] + " · " + resumen))
        if nuevos:
            print("faltan %d .session-id (los crearía generar.py)" % len(nuevos))
        return 1 if (cambios or nuevos) else 0
    if seco:
        for f, (texto, resumen) in planos.items():
            print("===== %s (%s) · %s =====" % (f, estado[f], resumen))
            sys.stdout.write(texto)
        print("(en seco: no he escrito nada)")
        return 0

    # 1) los .session-id que faltan: O_EXCL, así nunca se pisa uno que haya aparecido mientras tanto
    for a, u, _ in nuevos:
        sid = os.path.join(BASE, a, ".session-id")
        try:
            fd = os.open(sid, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o644)
        except FileExistsError:
            print("generar.py: %s apareció mientras generaba; no escribo ningún plano: vuelve a lanzarme" % sid, file=sys.stderr)
            return 2
        with os.fdopen(fd, "w", encoding="utf-8") as fh:
            fh.write(u + "\n")
    # 2) los planos, con copia del anterior si cambia
    sello = time.strftime("%Y%m%d-%H%M%S")
    for f, (texto, resumen) in planos.items():
        ruta = os.path.join(PLANOS, f)
        if estado[f] == "cambia":
            copias = os.path.join(PLANOS, "copias")
            os.makedirs(copias, exist_ok=True)
            shutil.copy2(ruta, os.path.join(copias, "%s.antes-%s" % (f, sello)))
        if estado[f] != "igual":
            escribir_atomico(ruta, texto)
        print("%s: %s · %s%s" % (f, {"igual": "igual que estaba", "nuevo": "nuevo", "cambia": "cambiado"}[estado[f]], resumen,
                                 " (copia en copias/%s.antes-%s)" % (f, sello) if estado[f] == "cambia" else ""))
    print("Un grupo coge su plano nuevo al reabrir su sesión (guia/05, paso 5).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
