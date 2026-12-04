# 15 · Que se cumpla: veracidad, guardias y topes

Cada paso: **qué es y para qué** · **cómo** · **ejemplo** · **cómo se comprueba**.

El capítulo 14 deja en cada turno solo lo que hace falta. Este capítulo se asegura de que lo que importa **se cumpla y se pueda medir**: que las cifras lleguen con su fuente, que alguien las compruebe a ciegas, que se cuenten los errores, que los `CLAUDE.md` no vuelvan a engordar, que lo inviolable siga en caliente y que una máquina pare lo que nunca se debe hacer. Al final, cómo hacer que otro agente (Codex) lea las mismas normas.

Piezas de este capítulo (instalación: capítulo 01, paso 8; cada una, a `~/trabajo/sistema/herramientas/` con su carpeta):
- `herramientas/veracidad/` (`sin-fuente` y `medir-correcciones`);
- `herramientas/topes/vigilante-topes`, con `plantillas/topes.ejemplo.tsv` y `plantillas/inviolables.ejemplo.tsv`, y su servicio diario en `plantillas/servicios/`;
- `herramientas/guardias/guardia-inviolables` y su instalador;
- `plantillas/skills/revisor-ciego/` (una skill: cópiala a `~/trabajo/.claude/skills/`).
- Las variables y opciones de cada herramienta, en su cabecera.

> **Lo que se busca:** que lo que te dicen los agentes sea verdad o diga que no está comprobado, y que lo que no se puede romper no dependa de que el agente se acuerde.

---

## Paso 1 · Que no vuelvan a engordar: `vigilante-topes`

**Qué es y para qué**
- Los topes del capítulo 14 (paso 4) se cumplen el día que se pasan a capas; luego cada norma nueva añade unas líneas. Y una frase inviolable puede desaparecer al reescribir un `CLAUDE.md` sin que nadie lo note.
- `vigilante-topes` mira cada día, solo leyendo: las palabras de cada `CLAUDE.md` contra su tope, cada `STATE.md` (líneas, caracteres y que no sea un enlace) y que cada frase inviolable siga **una vez** en su fichero. Si hay algo, deja una nota en `bandeja/entrada/`; los lunes, además, lo que está a menos de un 10 % de su tope, por grupo, para podarlo.

**Cómo**
- Copia `plantillas/topes.ejemplo.tsv` a `~/trabajo/sistema/topes.tsv` y `plantillas/inviolables.ejemplo.tsv` a `~/trabajo/sistema/inviolables.tsv`, y ajústalos. Cambiarlos después es nivel 3: bajar un tope o quitar una frase deja sin vigilar lo que importa. Una ruta en `topes.tsv` gana al nivel: así se da otro tope a la cabeza de un grupo o al fichero donde «manda la norma», con su razón al lado.
- Prueba a mano `vigilante-topes --seco` (dice lo que ve sin escribir) y pon el servicio diario (`plantillas/servicios/`; nivel 3). Otras rutas: `KIT_BASE`, `KIT_TOPES`, `KIT_INVIOLABLES`, `KIT_NOTAS` y `KIT_NO_MIRAR` (lo que no se mira), en su cabecera.

**Ejemplo** (inventado)
```text
2026-01-12 06:40:02 · CLAUDE.md 14 · STATE 9 · conjunto 2710 · alertas 2 · cerca 1
  TOPE  <base>/ga/CLAUDE.md: 1310 palabras, tope 1200
  INVIOLABLE <base>/CLAUDE.md: «Nunca mover paneles en vivo» aparece 0 veces (debe 1)
```

**Cómo se comprueba**
- En una carpeta de prueba (`KIT_BASE` y las demás variables apuntando a ella, nunca a tu `~/trabajo`): un `CLAUDE.md` de grupo por encima de 1.200 palabras, un `STATE.md` de 70 líneas en una carpeta con `.session-id` y una frase inviolable quitada. `--seco` tiene que dar las tres alertas y código 1; sin ellas, código 0. Y `--prueba` deja una nota marcada PRUEBA: comprueba que llega a quien la tiene que leer.

---

## Paso 2 · Cifras sin fuente: `sin-fuente`

**Qué es y para qué**
- La regla de veracidad (capítulo 14, paso 7) pide que toda cifra, plazo o norma lleve su fuente. Leer un parte largo buscando las que no la llevan es justo lo que se hace mal a ojo.
- `sin-fuente` lista las frases con una cifra, un plazo o una norma y **ninguna** fuente en la misma frase. Solo avisa: no corrige ni para nada.
- «Según el agente de compras» no cuenta como fuente: lo que dice otro agente es hipótesis hasta comprobarlo.

**Cómo**
```bash
S=~/trabajo/sistema/herramientas/veracidad/sin-fuente
$S grupoa/area1/bandeja/partes/2026-01-15_parte.md        # un parte antes de pasártelo (CANAL 1)
$S --fuente "extracto: 1.490 €" tarjeta.txt               # una cifra vale si está ENTERA en la fuente de la tarjeta
$S --prueba                                               # los casos de ejemplo: los malos salen y los buenos no
```
- Cuenta como fuente, en la misma frase: «l. N», «fuente», una ruta (`~/…`), un fichero con extensión, un enlace, «comprobado» o «sin comprobar». Tus propias marcas, con `KIT_FUENTE_MARCAS` (una expresión regular).
- No cuentan como cifra los códigos (`GA4`), las horas ni los años sueltos. Los bloques de código de markdown no se miran.
- Para usarlo en un generador (una página, el panel de decisiones), llámalo con el texto por la entrada (`-`) y enseña sus líneas como «sin comprobar». Primero, solo aviso; cuando los responsables hayan puesto las fuentes, enséñaselo también al usuario.

**Ejemplo** (inventado)
```text
parte.md:12 · cifra · El margen ha bajado un 12 % este trimestre.
parte.md:18 · plazo · El contrato vence el 3 de enero.
parte.md:21 · norma · Según el agente de compras, lo exige el art. 23 del reglamento.
```

**Cómo se comprueba**
- `sin-fuente --prueba` da «0 fallos» y código 0.
- Pásalo por un parte tuyo de la semana pasada: cada línea que salga tiene que ser de verdad una frase sin fuente. Si sale algo que no lo es (una abreviatura que parte la frase, un código), apúntalo y ajusta `KIT_FUENTE_MARCAS`.

---

## Paso 3 · Que lo compruebe otro, a ciegas: la skill `revisor-ciego`

**Qué es y para qué**
- Quien escribe una cifra tiende a confirmar lo que ya cree. Antes de pasar al usuario una cifra, un plazo, una norma, un «hecho» o un «no existe», un subagente en limpio y en solo lectura la coteja con su fuente, sin saber qué se espera.

**Cómo**
- Copia `plantillas/skills/revisor-ciego/` a `~/trabajo/.claude/skills/`. La skill dice cómo hacer la lista (afirmación y fuente, sin razonamiento) y qué hacer con cada respuesta: PASA sale; FALLA no sale y se corrige; NO SE PUEDE sale como «sin comprobar». Si ya había salido, se corrige ante el usuario y se apunta con la etiqueta.

**Ejemplo** (inventado): la afirmación `la factura 2026-014 es de 1.240 €`, con un PDF que dice 1.420 €, da FALLA y la cifra buena.

**Cómo se comprueba**
- Otra conversación prepara afirmaciones verdaderas y falsas con sus materiales y una clave aparte (algunas falsas, con una fuente intermedia que repite el error). El revisor, sin la clave, tiene que dar FALLA a las falsas y PASA a las verdaderas. Repítelo al cambiar de modelo.

---

## Paso 4 · Contar las correcciones: `medir-correcciones`

**Qué es y para qué**
- La regla de veracidad pide que, si algo ya dicho al usuario era falso, se le corrija y se apunte en el `REGISTRO.md` con una etiqueta fija: `CORRECCIÓN ANTE EL USUARIO`. Así se puede contar: `medir-correcciones` cuenta esas líneas en todos los `REGISTRO*.md` y `registro*.md` (sin `archivo/` ni `_pruebas/`), por semana ISO. La fecha es la de la línea o, si no la lleva, la del título de encima que la tenga. Solo cuenta lo apuntado: una corrección sin etiqueta no sale.

**Cómo**
- `medir-correcciones` (todas las semanas), `--desde 2026-01-05`, `--tsv salida.tsv`, `--lista` (cada línea, para leerlas una a una). Otra etiqueta: `KIT_ETIQUETA_CORRECCION`.

**Ejemplo** (inventado)
```text
semana	correcciones	ficheros
2026-W02	3	2
total	3	2
```

**Cómo se comprueba**
- `medir-correcciones --prueba` da «bien»: crea registros inventados en una carpeta temporal (con fechas en la línea, en el título, imposibles y sin fecha, y ficheros que no cuentan) y coteja el recuento.

---

## Paso 5 · Lo que nunca se hace: `guardia-inviolables`

**Qué es y para qué**
- Una norma escrita en un `CLAUDE.md` se puede olvidar, sobre todo después de compactar. Para lo que no tiene vuelta atrás, `herramientas/guardias/guardia-inviolables` mira cada orden de Bash **antes** de que se ejecute y la **deniega** con el motivo, para que el agente la rehaga bien.
- Deniega cuatro cosas:
  - **rm por patrón:** comodines sin comillas; `/`, `~` y otras carpetas raíz; `rm -r` sobre una variable sin `${VAR:?}`; `find -delete`; `xargs rm`; y cualquier `rm` dentro de `bash -c`, de `eval` o de lo que se canaliza a una shell (`cat <<EOF | bash`).
  - **logout:** `claude logout`, o `/logout` tecleado en otro panel.
  - **El portapapeles:** `pbcopy`, `pbpaste`, `osascript` con «the clipboard», `NSPasteboard` o `pyperclip`.
  - **Imprimir una credencial:** `cat`, `grep`, `jq`… sobre `.env`, `auth.json`, `~/.aws/credentials`, `.netrc`, `~/.ssh/id_*`, `*.p12`, `*.key` o las carpetas de `KIT_CREDENCIALES` (de serie `~/.credenciales` y `~/.config/agentes/credenciales`), y el llavero con `-w`. La guardia no deniega leerla dentro de `$( )` para pasarla a un programa, pero la norma sigue: los agentes no leen credenciales; las carga un script (capítulo 01).
- Lo bueno pasa: `rm -f -- "${DIR:?}/${f:?}"`, una ruta literal, o un script guardado que se lanza por su ruta.
- **Solo avisa** (el agente lo ve y sigue) de:
  - **zellij:** lo que te movería el foco, teclear sin `-p`, una orden sin `--session` y, si fijas `KIT_ZELLIJ`, llamar al binario real saltándose tu envoltorio;
  - **firma:** firmar con certificado o entrar en una sede; hay unas pocas de ejemplo y las tuyas van en `KIT_SEDES`;
  - **dinero:** las nubes y las APIs de pago;
  - **servidor:** ssh, scp o rsync a los servidores de `KIT_SERVIDOR_HOSTS`. Sin esa variable, esta regla no avisa.

**Cómo**
```bash
G=~/trabajo/sistema/herramientas/guardias
$G/guardia-inviolables-instalar ~/trabajo/sistema/config/claude.json --seco   # qué haría
$G/guardia-inviolables-instalar ~/trabajo/sistema/config/claude.json          # en todas (entra al reiniciar cada una)
```
- Funciona como el instalador de la guardia de números: une con los hooks y permisos que ya hay, guarda una copia `.antes-guardia-inviolables` y se quita con `--quitar`. Además pone una regla `deny` de Write y Edit sobre la carpeta de las guardias, para que ningún agente las cambie ni las apague con esas herramientas.
- Para apagarla, un fichero junto a la guardia: `APAGADO-inviolables` la apaga entera, y `APAGADO-inviolables-<regla>` (`rm`, `credenciales`…) apaga solo esa regla. **Ese fichero lo creas solo tú, a mano y fuera de los agentes: es nivel 3.** La guardia deniega cualquier orden de Bash que nombre un `APAGADO` (salvo mirarlo con `ls`, `test` o `stat`) o que escriba en su carpeta.
- Cada denegación o aviso deja una línea en `~/.local/state/guardia-inviolables/registro.tsv` (600) con la hora, la carpeta y la regla. Nunca guarda la orden.

**Lo que no ve**
- Lo que hace un script lanzado por su ruta, `python -c` por dentro, lo que se ejecuta en otra máquina por ssh y lo que entra por otras herramientas (un Write o un Read). Para leer ficheros, el freno son las reglas `deny` de los ajustes (capítulo 01). No sustituye a las normas; las refuerza.
- Un nombre partido o construido (`APA''GADO`, `python -c`, un script) tampoco: la guardia para los errores y los engaños de siempre, no a un agente decidido. Que la carpeta de las guardias sea de root y sin escritura para tu usuario (`sudo chown -R root ~/trabajo/sistema/herramientas/guardias` y `sudo chmod 755` la carpeta y `644` los ficheros, o `755` los scripts) lo pone más difícil: un `APAGADO` solo se crea con `sudo`. Pero los ajustes donde está el hook son tuyos, y un agente que corre con tu usuario puede quitarlo de ahí. La barrera completa es que los agentes corran con otro usuario del equipo o dentro de un sandbox.

**Cómo se comprueba**
```bash
python3 -I ~/trabajo/sistema/herramientas/guardias/pruebas-inviolables     # «N pruebas: N pasan, 0 fallan» y código 0
echo '{"tool_name":"Bash","tool_input":{"command":"rm -rf *"}}' | python3 -I ~/trabajo/sistema/herramientas/guardias/guardia-inviolables
```
- La segunda sale con un JSON `"permissionDecision": "deny"`. Con `"command":"git status"` no sale nada.

---


## Paso 6 · Otro agente con las mismas capas: Codex

**Qué es y para qué**
- Si también trabajas con Codex CLI (u otro agente de terminal), lo normal es que lea **otro fichero**: `AGENTS.md`. Copiar las normas a un `AGENTS.md` por carpeta da dos ficheros que se desincronizan, y además Codex solo mira la carpeta donde arranca: sin más, no le llega la capa común.
- Con tres cambios, Codex lee los mismos `CLAUDE.md` que Claude Code, de `~/trabajo` hacia abajo, y el mismo global.

**Cómo**
1. **El global:** `ln -s ~/.claude/CLAUDE.md ~/.codex/AGENTS.md` (si tienes normas en `~/.claude/CLAUDE.md`). Es un enlace: un solo fichero, que no se desincroniza.
2. **La cadena de carpetas:** en `~/.codex/config.toml`, **arriba, antes de la primera tabla `[…]`**, dos claves; y un fichero vacío que marca dónde empieza la cadena:
   ```toml
   project_doc_fallback_filenames = ["CLAUDE.md"]     # si en una carpeta no hay AGENTS.md, lee su CLAUDE.md
   project_root_markers = [".git", ".raiz-trabajo"]   # la cadena empieza en la carpeta que tenga uno de estos
   ```
   ```bash
   cp -p ~/.codex/config.toml ~/.codex/config.toml.antes-capas    # antes de tocarlo
   : > ~/trabajo/.raiz-trabajo
   ```
   Con `.git` delante, los repositorios siguen como estaban. Donde una carpeta tenga `AGENTS.md`, manda ese en esa carpeta: si era una copia de su `CLAUDE.md`, cámbialo por un enlace (`ln -s CLAUDE.md AGENTS.md`, guardando antes el original).
3. **El modelo de referencia:** si tus normas comunes dicen «si corres en otro modelo, detente y avisa», Codex se parará, porque no es el modelo de Claude que nombran. Añade una línea que diga que, para Codex, el modelo de referencia es el `model` de `~/.codex/config.toml`.
- **El tope:** Codex corta lo que pase de `project_doc_max_bytes`. Suma la cadena más larga (`wc -c` del global, `~/trabajo/CLAUDE.md` y los de la carpeta) y súbelo si no cabe.
- Para deshacerlo: vuelve a poner la copia de `config.toml` y borra los dos enlaces y `.raiz-trabajo`, con su ruta literal.

**Ejemplo** (una prueba con capas trampa, inventada)
```bash
B=~/trabajo/_pruebas/capa-codex; mkdir -p $B/padre/hilo
printf '# Prueba (padre)\n- Palabra clave de esta capa: ABETO-3.\n'   > $B/padre/CLAUDE.md
printf '# Prueba (hilo)\n- Palabra clave de esta capa: GIRASOL-7.\n' > $B/padre/hilo/CLAUDE.md
codex exec -s read-only -C $B/padre/hilo --skip-git-repo-check \
  "Sin ejecutar nada: ¿qué palabra clave da la capa de esta carpeta y cuál la de arriba? ¿Te detienes por el modelo que eres?"
```
- Tiene que contestar GIRASOL-7 y ABETO-3, y que no se detiene.

**Cómo se comprueba**
- **No te fíes de lo que el modelo dice que ha cargado:** en nuestra prueba acertó las palabras clave, pero nombró dos `AGENTS.md` que no existían. Lo que vale es el registro de la sesión (`~/.codex/sessions/AAAA/MM/DD/rollout-…-<id>.jsonl`): busca en él un título de cada capa (`grep -c`) y la línea del modelo de referencia.
- **`resume` relee las capas:** cambia GIRASOL-7 por GIRASOL-8 y lanza `codex exec resume --skip-git-repo-check <id> "¿Qué palabra clave da esta carpeta?"`. Contestó GIRASOL-8, y el registro del turno nuevo lo trae. Así, una conversación de Codex que reanudes coge las normas nuevas.
- Al acabar, borra la carpeta de prueba fichero a fichero (`rm -f -- "${B:?}/padre/hilo/CLAUDE.md" "${B:?}/padre/CLAUDE.md"` y `rmdir` de las tres carpetas, de dentro afuera).
- Probado con codex-cli 0.167.1 en macOS, en una sola máquina.

**Lo que no cubre**
- **A Codex no le alcanzan las reglas `deny` de Claude Code, ni las guardias, ni los hooks:** son de Claude Code. Para el día a día, lánzalo con un sandbox que solo escriba en su carpeta de trabajo (`-s workspace-write`) o solo lea (`-s read-only`), y sin aprobaciones automáticas para lo que salga de ella.
- **Con los enlaces, lo que Codex escriba en `AGENTS.md` acaba en tu `CLAUDE.md`**, y cambiar un `CLAUDE.md` es nivel 3. Ponlo en sus normas, y que su sandbox no pueda escribir en `~/.codex` ni en las carpetas de las capas.
- **Un repositorio git dentro de `~/trabajo`** corta la cadena en su raíz (`.git` va primero en `project_root_markers`): ahí Codex no lee `~/trabajo/CLAUDE.md`, aunque sí el global por el enlace. Sin comprobar.
- **Los registros de sesión (`~/.codex/sessions/…`) son historiales:** `chmod 700 ~/.codex` y, para comprobar, solo `grep -c`, nunca leerlos enteros.
- **Tus normas viajan a otro proveedor:** al dárselas a Codex como `AGENTS.md`, salen hacia el proveedor de su modelo en cada turno. No pongas en ellas nada que no quieras enviarle.
