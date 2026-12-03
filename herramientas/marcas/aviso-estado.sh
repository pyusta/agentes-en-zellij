#!/usr/bin/env zsh
# aviso-estado.sh — los puntos de color de las conversaciones de Claude Code en zellij.
# Para qué: ver de un vistazo, en el nombre de cada panel y de cada pestaña, cómo está cada conversación.
# Colores:
#   🟡 pensando  — le has escrito y está trabajando; o terminó el turno pero siguen tareas en segundo plano; o tiene una tarea abierta
#   🟢 terminado — terminó, o te necesita (pide permiso o una decisión)
#   🔴 problema  — el turno acabó por un error de la API: límite de uso, sobrecarga, autenticación…
#   🔵 leído     — estaba 🟢, entraste en su panel y saliste (lo detecta marcas-foco.sh)
# La pestaña lleva la marca más urgente de sus paneles: 🔴 > 🟢 te necesita > 🟡 > 🟢 terminó > 🔵. La marca va DETRÁS del nombre;
# el nombre no cambia nunca.
# Eventos (hooks que marcas-hooks.sh pone en .claude/settings.local.json de cada conversación):
#   leido = UserPromptSubmit · fin = Stop · error = StopFailure · atencion = Notification · salida = SessionEnd
# Gestión: visto <nº panel> [SESIÓN] (lo llama marcas-foco.sh) · repaso (caducidad + pestañas + tareas) · tabs · activa · limpiar · estado ·
#   sembrar (color actual de las conversaciones sin estado, leído de su transcripción) · excluir|incluir CARPETA · excluidas ·
#   tarea on|off CLAVE SESIÓN PANEL "motivo" (la usa tarea-abierta) · lote inicio|fin CLAVE SESIÓN PANEL PID ·
#   externo CLAVE terminado "motivo" | externo CLAVE limpio (marca puesta por un script, no por un hook)
# SESIÓN = una sesión de grupo: PREFIJO (marcas.conf o KIT_PREFIJO; por defecto «T-») + letras, cifras, «_» o «-».
# Modo de prueba: si TAREA_AVISO apunta a ESTE mismo fichero (una copia con su propio marcas.conf), también vale una sesión PRUEBA-*.
# Estado: $ESTADOS/<CLAVE> = "estado epoch panel"; CLAVE = carpeta de la conversación bajo $BASE, con / → __.
# La conversación se identifica por CLAUDE_PROJECT_DIR (la carpeta donde arrancó); las tareas en segundo plano salen del propio Stop
# (background_tasks); el 🔴 sale de StopFailure. Toda orden a zellij lleva --session explícito.
# Configuración: marcas.conf (si falta, si deja BASE, ESTADOS, LOG, Z, JQ, PREFIJO o CADUCIDAD vacíos o mal, o si ESTADOS no es una ruta
#   normal dentro de $HOME, no hace nada y lo apunta en marcas-guarda.log). Registro y estados en 600/700 (umask 077).
# Avisos de tareas: van al dueño y al responsable (KIT_RESPONSABLE; si está vacío, la carpeta de la primera fila de areas.tsv con rótulo
#   «MAIN» y, si no hay, la de la primera fila).
# KIT_ENTREGAR (opcional): un programa propio que escriba el aviso de una tarea abierta en el panel de una conversación.
#   Se le llama así: KIT_ENTREGAR [--sesion <sesión>] --session-id <id> "<texto>". Sin él, el aviso
#   solo se deja como nota en las bandejas. El motivo de la tarea va marcado como dato, nunca como orden.
# Necesita zsh, zellij y jq. macOS y Linux (también WSL); «sembrar» lee la carpeta de cada claude en /proc o, si no hay, con lsof.

umask 077   # registros y estados (también marcas-guarda.log), solo para el usuario
source "${0:A:h}/marcas.conf" 2>/dev/null && [[ -n "${BASE:-}" && -n "${LOG:-}" && -n "${Z:-}" && -n "${JQ:-}" && -n "${ESTADOS:-}" && "${CADUCIDAD:-}" == <-> && "${ESTADOS:a}" == "$ESTADOS" && "$ESTADOS" == "${HOME:a}"/?* && "${PREFIJO:-}" =~ '^[A-Za-z0-9_-]+$' ]] || {
  _g=$HOME/.local/state/agentes-logs; [[ "$OSTYPE" == darwin* ]] && _g=$HOME/Library/Logs; mkdir -p -m 700 "$_g" 2>/dev/null
  print -r -- "$(date '+%F %T') ${0:t} $*: marcas.conf falta o deja BASE, ESTADOS, LOG, Z (zellij), JQ (jq) o PREFIJO vacíos o mal (o ESTADOS sin normalizar —«//», «.», «..»— o fuera de \$HOME, o CADUCIDAD no numérica): no hago nada" \
    >> "$_g/marcas-guarda.log" 2>/dev/null; exit 0; }
EVENTO="${1:-estado}"
ESTADOS_BASE="$ESTADOS"; FUERA="$SESION"
# Sesión de grupo válida: PREFIJO + [A-Za-z0-9_-]+ (sin «/» ni «..»: no se sale de $ESTADOS). En modo de prueba (TAREA_AVISO = este
# fichero), también PRUEBA-*.
PRUEBA=0; [ -n "${TAREA_AVISO:-}" ] && [ "${TAREA_AVISO:A}" = "${0:A}" ] && PRUEBA=1
sesion_valida() { [[ "$1" =~ "^${PREFIJO}[A-Za-z0-9_-]+\$" ]] || { (( PRUEBA )) && [[ "$1" =~ '^PRUEBA-[A-Za-z0-9_-]+$' ]]; }; }
case "$EVENTO" in leido|fin|error|atencion|salida) sesion_valida "${ZELLIJ_SESSION_NAME:-}" && SESION="$ZELLIJ_SESSION_NAME";; esac
[ "$EVENTO" = visto ] && sesion_valida "${3:-}" && SESION="$3"
[ -n "${MARCAS_SESION:-}" ] && { sesion_valida "$MARCAS_SESION" || exit 0; SESION="$MARCAS_SESION"; }
DE_GRUPO=0; sesion_valida "$SESION" && DE_GRUPO=1
(( DE_GRUPO )) && ESTADOS="$ESTADOS_BASE/$SESION"
mkdir -p -m 700 "$ESTADOS_BASE" && mkdir -p "$ESTADOS" || exit 0
EXCL="$ESTADOS_BASE/.excluidas"
LOCK="$ESTADOS_BASE/.lock"

log() { print -r -- "$(date '+%F %T') $*" >> "$LOG"; }
zj() { $Z --session "$SESION" action "$@" 2>/dev/null; }
# sin_marca: el nombre sin la marca de color. La pestaña activa se guarda en $ESTADOS_BASE/.activa-<sesión> (tab_id); al cambiar,
# el evento «activa» (marcas-foco.sh) recalcula la que deja y la nueva.
sin_marca() { local t="$1"; case "$t" in "🔴 "*|"🟢 "*|"🟡 "*|"🔵 "*|"🔄 "*) t="${t#* }";; esac
  case "$t" in *" 🔴"|*" 🟢"|*" 🟡"|*" 🔵"|*" 🔄") t="${t% *}";; esac; print -r -- "$t"; }
activa_guardada() { (( DE_GRUPO )) && cat "$ESTADOS_BASE/.activa-$SESION" 2>/dev/null; }
guardar_activa() { (( DE_GRUPO )) && [[ "$1" == <-> ]] && print -r -- "$1" > "$ESTADOS_BASE/.activa-$SESION"; }
excluida() { [ -f "$EXCL" ] && grep -qxF -- "$1" "$EXCL"; }
clave_valida() {  # CLAVE = carpeta bajo $BASE con / → __: sin «/», sin «.» delante, sin «..», sin saltos de línea ni «|»
  [[ -n "$1" && "$1" != */* && "$1" != .* && "$1" != *..* && "$1" != *$'\n'* && "$1" != *\|* ]]
}
tsv() {  # $1=fichero de $PLANOS → sus filas sin comentarios, líneas vacías ni «\r» (tablas editadas en Windows)
  [ -r "$PLANOS/$1" ] && LC_ALL=C awk '{ sub(/\r$/, "") } /^[[:space:]]*(#|$)/ { next } { print }' "$PLANOS/$1" 2>/dev/null
}
INVIS=$'\u200b\u200c\u200d\u200e\u200f\u202a\u202b\u202c\u202d\u202e\u2066\u2067\u2068\u2069\u2028\u2029\ufeff'   # invisibles, bidireccionales y separadores
nombre_de() {  # $1=CLAVE → rótulo del panel: el de .nombres si ella pidió uno propio («CLAVE|Nombre»); si no, el de la carpeta
  local nv; nv=$(LC_ALL=C awk -F'|' -v k="$1" '$1 == k { sub(/^[^|]*[|]/, ""); print; exit }' "$ESTADOS_BASE/.nombres" 2>/dev/null)
  print -r -- "${nv:-${1##*__}}"
}
con_estado() {  # $1=regex sobre "estado epoch panel" → ficheros de estado que casan
  local -a fs=("$ESTADOS"/*(N.)); (( ${#fs} )) || return 0
  grep -lE -- "$1" $fs 2>/dev/null
}

# Todo lo que lee y renombra va bajo un candado: hooks de varias conversaciones y el vigilante de foco pueden coincidir.
# Es un candado del sistema (zsystem flock, fcntl): se suelta solo cuando el proceso muere, así que no quedan candados colgados ni hay
# carreras al romperlos. Reintenta cada 0,1 s y espera 60 s como mucho; si no, lo apunta y no hace nada.
con_lock() {
  zmodload zsh/system || { log "con_lock: falta zsh/system: no hago nada ($EVENTO)"; return 1; }
  local fd L="$LOCK${SESION:+-$SESION}.flock"
  : >> "$L" 2>/dev/null
  zsystem flock -t 60 -i 0.1 -f fd "$L" 2>/dev/null || { log "con_lock: $L sigue ocupado tras 60 s: no hago nada ($EVENTO)"; return 1; }
  "$@"; local rc=$?
  zsystem flock -u $fd 2>/dev/null; return $rc
}

# ── paneles y pestañas (list-panes -j da id, título, pestaña y su nombre; se cachea hasta el siguiente renombrado) ──
typeset -g PANELES=""
paneles() { [ -z "$PANELES" ] && PANELES=$(zj list-panes -j); print -r -- "$PANELES"; }
cargar_paneles() { [ -n "$PANELES" ] || PANELES=$(zj list-panes -j); }
titulo_panel() { [[ "$1" == <-> ]] && paneles | $JQ -r --argjson p "$1" 'first(.[] | select(.is_plugin==false and .id==$p) | .title) // empty'; }
tab_de_panel() { [[ "$1" == <-> ]] && paneles | $JQ -r --argjson p "$1" 'first(.[] | select(.is_plugin==false and .id==$p) | .tab_id) // empty'; }
pintar_panel() {  # $1=panel $2=marca ("" = sin marca) $3=nombre
  zj rename-pane --pane-id "terminal_$1" "$3${2:+ $2}"; PANELES=""
}
estado_de_panel() {  # $1=nº de panel → estado guardado de la conversación que lo ocupa (de su fichero), o ""
  local f e t p
  for f in "$ESTADOS"/*(N.); do read -r e t p < "$f" 2>/dev/null; [ "$p" = "$1" ] && { print -r -- "$e"; return; }; done
}
recalcular_tab() {  # $1=tab_id → le pone detrás la marca más urgente de su familia (🔴 > 🟢 > 🟡 > 🔵)
  local tid="$1" nombre base marca="" pan est k r=0 f e t p
  [[ "$tid" == <-> ]] || return 0
  local -A EP; for f in "$ESTADOS"/*(N.); do read -r e t p < "$f" 2>/dev/null; [[ -n "$p" && -z "${EP[$p]:-}" ]] && EP[$p]="$e"; done
  cargar_paneles
  nombre=$(paneles | $JQ -r --argjson t "$tid" 'first(.[] | select(.tab_id==$t) | .tab_name) // empty')
  [ -z "$nombre" ] && return 0
  for pan in $(paneles | $JQ -r --argjson t "$tid" '.[] | select(.is_plugin==false and .tab_id==$t) | .id'); do
    est="${EP[$pan]:-}"
    case "$est" in error) k=5;; atencion) k=4;; pensando|fondo) k=3;; fin) k=2;; visto) k=1;; *) k=0;; esac
    (( k > r )) && r=$k
    (( r == 5 )) && break
  done
  case $r in 5) marca=🔴;; 4) marca=🟢;; 3) marca=🟡;; 2) marca=🟢;; 1) marca=🔵;; esac
  base=$(sin_marca "$nombre")
  [ "$base${marca:+ $marca}" = "$nombre" ] || { zj rename-tab-by-id "$tid" "$base${marca:+ $marca}"; PANELES=""; }
}

recalcular_fuera() {  # la pestaña del grupo en la sesión de fuera ($FUERA y $FUERA-2), si la hay: se reconoce por la clave del grupo
  (( DE_GRUPO )) || return 0   # (sin prefijo, en mayúsculas o no) o por su rótulo de grupos.tsv; su nombre no cambia
  local g="${SESION#$PREFIJO}" f e r=0 k tid nombre marca="" rot
  local base
  for f in "$ESTADOS"/*(N.); do
    read -r e k < "$f" 2>/dev/null
    case "$e" in error) k=5;; atencion) k=4;; pensando|fondo) k=3;; fin) k=2;; visto) k=1;; *) k=0;; esac
    (( k > r )) && r=$k
  done
  case $r in 5) marca=🔴;; 4) marca=🟢;; 3) marca=🟡;; 2) marca=🟢;; 1) marca=🔵;; esac
  local cache="$ESTADOS_BASE/.fuera-$SESION"
  if [ "${FUERA_CACHE:-0}" = 1 ] && [ -f "$cache" ] && [ "$(<$cache)" = "${marca:--}" ]; then return 0; fi
  print -r -- "${marca:--}" > "$cache" 2>/dev/null
  rot=$(tsv grupos.tsv | LC_ALL=C awk -F'\t' -v s="$SESION" '$2 == s { print $3; exit }')
  for f in "$FUERA" "$FUERA-2"; do
    # (si la sesión no existe, zellij escribe la lista de sesiones por stdout: jq falla en silencio y no se toca nada)
    $Z --session "$f" action list-tabs -j 2>/dev/null | $JQ -r '.[] | "\(.tab_id)\t\(.name)"' 2>/dev/null | while IFS=$'\t' read -r tid nombre; do
      base="$(sin_marca "$nombre")"
      [[ "$base" == ("$g"|"${(U)g}") || ( -n "$rot" && "$base" == "$rot" ) ]] || continue
      [ "${base}${marca:+ $marca}" = "$nombre" ] || $Z --session "$f" action rename-tab-by-id "$tid" "${base}${marca:+ $marca}" 2>/dev/null
    done
  done
}

claude_headless() {  # 0 si el hook lo dispara un `claude -p` lanzado desde la conversación (hereda su panel): no es ella
  local p=$$ i args
  for i in 1 2 3 4 5 6; do
    p=$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' '); { [ -z "$p" ] || [ "$p" = 1 ]; } && return 1
    args=$(ps -o args= -p "$p" 2>/dev/null)
    case "${${args%% *}:t}" in   # solo el ejecutable: la línea de un shell padre puede contener el texto «claude -p»
      claude|<->.<->.<->) case " $args " in *" -p "*|*" --print "*) return 0;; *) return 1;; esac;;
    esac
  done
  return 1
}

# ── eventos de una conversación (hooks de Claude Code, dentro de su panel) ──
evento_al_dia() {
  local ult=""; [ -f "$ESTADOS/.seq/$CLAVE" ] && read -r ult < "$ESTADOS/.seq/$CLAVE"
  if [ -n "$ult" ] && [ "$ult" != "$SEQ" ]; then log "  ($EVENTO ${CLAVE//__//}: ya hay un evento más nuevo; lo pinta ese)"; return 0; fi
  evento
}
evento() {
  local fich="$ESTADOS/$CLAVE" previo="" resto est marca n tipo f TID_EV
  cargar_paneles; TID_EV=$(tab_de_panel "$PANEL")
  if excluida "$CLAVE"; then
    rm -f "$fich"; [ "$(titulo_panel "$PANEL")" = "$NOMBRE" ] || pintar_panel "$PANEL" "" "$NOMBRE"
    recalcular_tab "$TID_EV"; return 0
  fi
  [ -f "$fich" ] && read -r previo resto < "$fich"
  if [ "$EVENTO" = salida ]; then   # cerrada: sin estado ni marca (sin claude vivo no hay nada que avisar)
    rm -f "$fich"; pintar_panel "$PANEL" "" "$NOMBRE"; recalcular_tab "$TID_EV"; recalcular_fuera
    log "  → sin marca (cerrada: $(print -r -- "$ENTRADA" | $JQ -r '.reason // "?"' 2>/dev/null))"
    tarea_abierta "$CLAVE" && avisar_tarea "$CLAVE" "se cerró o se reinició con la tarea abierta («$(tarea_motivo "$CLAVE")»). Si sigue, al volver lanza «tarea-abierta on»; si terminó, «tarea-abierta off»." solo-main
    return 0
  fi
  [[ "$EVENTO" == (leido|fin) ]] && tarea_renovar "$CLAVE"
  case "$EVENTO" in
    leido)    est=pensando; marca=🟡;;
    fin)      n=$(print -r -- "$ENTRADA" | $JQ '(.background_tasks // []) | length' 2>/dev/null)
              if [ "${n:-0}" -gt 0 ]; then
                est=fondo; marca=🟡
                log "  $n en segundo plano: $(print -r -- "$ENTRADA" | $JQ -r '[.background_tasks[]? | .type // "?"] | join(", ")' 2>/dev/null)"
              elif lotes_vivos "$CLAVE"; then
                est=fondo; marca=🟡; log "  lote en marcha: sigue 🟡"
              elif tarea_abierta "$CLAVE"; then
                if te_necesita_vivo; then est=atencion; marca=🟢; log "  tarea abierta, pero con un te-necesito puesto: 🟢"
                else est=fondo; marca=🟡; log "  tarea abierta («$(tarea_motivo "$CLAVE")»): sigue 🟡"; fi
              else est=fin; marca=🟢; fi;;
    error)    est=error; marca=🔴
              log "  error: $(print -r -- "$ENTRADA" | $JQ -r '"\(.error // "?") · \(.last_assistant_message // "" | .[0:90])"' 2>/dev/null)";;
    atencion) tipo=$(print -r -- "$ENTRADA" | $JQ -r '.notification_type // ""' 2>/dev/null)
              log "  aviso: ${tipo:-?} · $(print -r -- "$ENTRADA" | $JQ -r '.message // "" | .[0:80]' 2>/dev/null)"
              if [[ "$tipo" == (idle_prompt|auth_success) ]] || print -r -- "$ENTRADA" | grep -q 'waiting for your input'; then
                [ "$previo" = pensando ] || return 0
                est=visto; marca=🔵
              else est=atencion; marca=🟢; fi;;
  esac
  # Un panel = una conversación: otro estado que diga tener este panel es de una sesión zellij anterior.
  for f in ${(f)"$(con_estado " $PANEL\$")"}; do [ "${f:t}" != "$CLAVE" ] && rm -f "$f"; done
  print -r -- "$est $(date +%s) $PANEL" > "$fich"
  pintar_panel "$PANEL" "$marca" "$NOMBRE"
  recalcular_tab "$TID_EV"; recalcular_fuera
  log "  → ${marca:-sin marca} ($est)"
}

# ── leído: el panel $PANEL perdió el foco (marcas-foco.sh); si estaba 🟢 por «fin», pasa a 🔵 ──
# «te necesita» (atencion) y 🔴 siguen marcados: aún esperan algo de ella.
leer_panel() {
  local f clave nombre
  for f in ${(f)"$(con_estado "^fin [0-9]+ $PANEL\$")"}; do
    clave="${f:t}"; nombre=$(nombre_de "$clave")
    local tit="$(titulo_panel "$PANEL")"
    if [ "$tit" = "$nombre 🟢" ] || [ "$tit" = "🟢 $nombre" ]; then
      print -r -- "visto $(date +%s) $PANEL" > "$f"
      pintar_panel "$PANEL" 🔵 "$nombre"; recalcular_tab "$(tab_de_panel "$PANEL")"; recalcular_fuera
      log "visto ${clave//__//} (saliste del panel $PANEL)"
    else
      rm -f "$f"; log "  estado de ${clave//__//} descartado: el panel $PANEL ya no lo muestra"
    fi
  done
}

# ── repaso horario (marcas-foco.sh): fuera las marcas más antiguas que CADUCIDAD (marcas.conf: 7 días) y todas las pestañas recalculadas ──
repaso() {
  local f est ts pan clave nombre ahora=$(date +%s) tid
  for f in "$ESTADOS"/*(N.); do
    read -r est ts pan < "$f"; [[ -z $ts || $ts == <-> ]] || ts=0; [[ -z $pan || $pan == <-> ]] || pan=""; clave="${f:t}"
    (( ahora - ${ts:-0} > CADUCIDAD )) || continue
    tarea_abierta "$clave" && continue
    nombre=$(nombre_de "$clave")
    case "$(titulo_panel "$pan")" in "🔴 $nombre"|"🟢 $nombre"|"🟡 $nombre"|"🔵 $nombre"|"$nombre 🔴"|"$nombre 🟢"|"$nombre 🟡"|"$nombre 🔵") pintar_panel "$pan" "" "$nombre";; esac
    rm -f "$f"; log "repaso: ${clave//__//} caducado ($est, más antiguo que CADUCIDAD)"
  done
  for tid in $(zj list-tabs -j | $JQ -r '.[].tab_id'); do recalcular_tab "$tid"; done; recalcular_fuera
  tareas_sin_renovar
}

# ── limpiar: quita todas las marcas (paneles y pestañas) y borra los estados ──
limpiar() {
  local id t tid n
  paneles | $JQ -r '.[] | select(.is_plugin==false) | "\(.id)\t\(.title)"' | while IFS=$'\t' read -r id t; do
    [ "$(sin_marca "$t")" != "$t" ] && zj rename-pane --pane-id "terminal_$id" "$(sin_marca "$t")"
  done
  zj list-tabs -j | $JQ -r '.[] | "\(.tab_id)\t\(.name)"' | while IFS=$'\t' read -r tid n; do
    [ "$(sin_marca "$n")" != "$n" ] && zj rename-tab-by-id "$tid" "$(sin_marca "$n")"
  done
  rm -f "$ESTADOS"/*(N.); PANELES=""; log "limpiar: todas las marcas fuera"
}

sembrar() {
  local pid args id lp pan dir clave nombre f est marca tid n=0; local -a js rec
  lp=$(zj list-panes -j)   # su panel se busca por el session-id en los paneles de $SESION (sin leer el entorno del proceso)
  for pid in $(ps -Ao pid=,args= | awk '{ k = split($2, a, "/"); if (a[k] == "claude") print $1 }'); do
    args=$(ps -o args= -p "$pid" 2>/dev/null)
    print -r -- "$args" | grep -qE ' (-p|--print)( |$)' && continue
    id=$(print -r -- "$args" | grep -oE -- '--(resume|session-id) [0-9a-f-]{36}' | head -1 | awk '{ print $2 }'); [ -n "$id" ] || continue
    pan=$(print -r -- "$lp" | $JQ -r --arg i "$id" 'first(.[] | select(.is_plugin == false and ((.terminal_command // "") | contains($i))) | .id) // empty' 2>/dev/null)
    [[ "$pan" == <-> ]] || continue
    if [ -e "/proc/$pid/cwd" ]; then dir=$(readlink "/proc/$pid/cwd" 2>/dev/null)   # Linux y WSL
    else dir=$(lsof -a -p "$pid" -d cwd -Fn 2>/dev/null | sed -n 's/^n//p'); fi      # macOS
    case "$dir" in "$BASE"/*) ;; *) continue;; esac
    clave="${${dir#$BASE/}//\//__}"; clave_valida "$clave" || continue
    [ -f "$ESTADOS/$clave" ] || excluida "$clave" || [ -n "$(con_estado " $pan\$")" ] && continue   # ya tiene estado: no se pisa
    js=("$HOME/.claude/projects/${dir//[^A-Za-z0-9]/-}"/*.jsonl(N.om)); f=${js[1]:-}; [ -z "$f" ] && continue
    est=$(tail -n 300 "$f" | $JQ -rs '
      [ .[] | select(.type == "user" or .type == "assistant") | select((.isMeta // false) | not)
            | select(.message.content | (type == "string" and test("^<(local-command|command-)")) | not) ]   # sin /comandos locales
      | (last // {}) | if .type != "assistant" then "pendiente"
                       elif (.isApiErrorMessage // false) then "error"
                       elif (.message.stop_reason // "") == "tool_use" then "pendiente"
                       else "fin" end' 2>/dev/null)
    case "$est" in
      error) marca=🔴;;
      fin)   marca=🟢; tarea_abierta "$clave" && { est=fondo; marca=🟡; };;
      pendiente) rec=("$f"(Nms-120))   # transcripción tocada hace menos de 2 min (zsh: portable, sin stat)
                 if (( ${#rec} )); then est=pensando; marca=🟡; else est=fin; marca=🟢; fi;;
      *) continue;;
    esac
    nombre=$(nombre_de "$clave")
    print -r -- "$est $(date +%s) $pan" > "$ESTADOS/$clave"
    pintar_panel "$pan" "$marca" "$nombre"; n=$((n+1))
    log "sembrar: ${clave//__//} (panel $pan) → $marca ($est, según su transcripción)"
    print -r -- "  ${clave//__//} → $marca"
  done
  (( n > 0 )) && sleep 0.6   # dar tiempo a que zellij aplique los rename-pane antes de leer los títulos para las pestañas
  PANELES=""
  for tid in $(zj list-tabs -j | $JQ -r '.[].tab_id'); do recalcular_tab "$tid"; done; recalcular_fuera
  print -r -- "$n conversaciones sembradas"
}

_todas_tabs() {  # (cada 15 s, marcas-foco.sh) de paso guarda la pestaña activa: no cuesta otra llamada a zellij
  local tid tabs; tabs=$(zj list-tabs -j)
  guardar_activa "$(print -r -- "$tabs" | $JQ -r 'first(.[] | select(.active) | .tab_id) // empty')"
  for tid in $(print -r -- "$tabs" | $JQ -r '.[].tab_id'); do recalcular_tab "$tid"; done; recalcular_fuera
}
_activa() {  # (marcas-foco.sh, al cambiar el foco de dentro) recalcula la pestaña que deja de estar activa y la nueva, solo si cambió
  (( DE_GRUPO )) || return 0
  local ant nueva
  nueva=$(zj list-tabs -j | $JQ -r 'first(.[] | select(.active) | .tab_id) // empty'); [[ "$nueva" == <-> ]] || return 0
  ant=$(activa_guardada); [ "$nueva" = "$ant" ] && return 0
  guardar_activa "$nueva"; [[ "$ant" == <-> ]] && recalcular_tab "$ant"; recalcular_tab "$nueva"
}

gestionar_exclusion() {  # excluir|incluir $CLAVE: una conversación excluida no lleva marca ni cuenta para su pestaña
  local f="$ESTADOS/$CLAVE" resto pan nombre
  touch "$EXCL"; grep -vxF -- "$CLAVE" "$EXCL" > "$EXCL.tmp"; [ "$EVENTO" = excluir ] && print -r -- "$CLAVE" >> "$EXCL.tmp"; mv "$EXCL.tmp" "$EXCL"
  if [ "$EVENTO" = excluir ] && [ -f "$f" ]; then
    read -r resto resto pan < "$f"; nombre=$(nombre_de "$CLAVE")
    case "$(titulo_panel "$pan")" in "🔴 $nombre"|"🟢 $nombre"|"🟡 $nombre"|"🔵 $nombre"|"$nombre 🔴"|"$nombre 🟢"|"$nombre 🟡"|"$nombre 🔵") pintar_panel "$pan" "" "$nombre"; recalcular_tab "$(tab_de_panel "$pan")";; esac
    rm -f "$f"
  fi
  log "$EVENTO ${CLAVE//__//}"; print -r -- "$EVENTO: ${CLAVE//__//}"
}

# ── externo: marca puesta por un script, no por un hook ──
#   externo CLAVE terminado "motivo" · externo CLAVE limpio      (CLAVE = carpeta bajo ~/trabajo con / → __)
# - terminado: 🟢 (estado «fin», como un Stop) en el panel de esa conversación; si la persona entra y sale, pasa a 🔵 como siempre.
#   No pisa un 🔴, ni una conversación trabajando (🟡), ni un 🟢 que ya tenga ella. Si el 🟢 es el suyo, solo renueva la hora. Si ya
#   se leyó (🔵), no vuelve a ponerlo hasta 24 h después.
# - limpio: quita su 🟢 solo si sigue siendo el suyo (mismo estado y hora) y deja lo que hubiera antes; si la conversación cambió de
#   estado entretanto, no la toca. Sin marca externa puesta, no hace nada (ni anota).
# - Motivo y estado anterior: $ESTADOS_BASE/.externos/<sesión>/<CLAVE> (línea 1 «hora motivo»; línea 2, el estado de antes).
# Quien la llama corre sin ZELLIJ* (p. ej. un vigilante de launchd): la sesión sale de la clave (rama «externo», abajo) y el panel, de su estado
# si sigue mostrando esa conversación o, si no, de su rótulo (tiene que ser único). Todo por id y con --session: no mueve el foco.
externo() {
  local fich="$ESTADOS/$CLAVE" marcador="$ESTADOS_BASE/.externos/$SESION/$CLAVE" est="" ts="" pan="" mts="" resto="" previo=""
  local nombre ahora f c="${CLAVE//__//}"
  if excluida "$CLAVE"; then log "externo $c: excluida, no se marca"; return 0; fi
  [ -f "$marcador" ] && { read -r mts resto; read -r previo; } < "$marcador"
  [ "$ACCION" = limpio ] && [ -z "$mts" ] && return 0
  nombre=$(nombre_de "$CLAVE")
  [ -f "$fich" ] && read -r est ts pan < "$fich"; [[ -z $ts || $ts == <-> ]] || ts=0; [[ -z $pan || $pan == <-> ]] || pan=""
  cargar_paneles
  if ! { [[ "$pan" == <-> ]] && [ "$(sin_marca "$(titulo_panel "$pan")")" = "$nombre" ]; }; then
    est=""; ts=""   # su estado era de otro arranque de la sesión (otro panel): no vale
    pan=$(paneles | $JQ -r --arg n "$nombre" '[.[] | select(.is_plugin==false and ((.title | sub("^(🟢|🔴|🟡|🔵|🔄) "; "") | sub(" (🟢|🔴|🟡|🔵|🔄)$"; "")) == $n)) | .id] | if length == 1 then .[0] else empty end')
  fi
  if [[ "$pan" != <-> ]]; then
    log "externo $c $ACCION: no encuentro su panel («$nombre») en $SESION: no hago nada"
    print -u2 -r -- "externo: no encuentro el panel de $c («$nombre») en $SESION"; return 1
  fi
  ahora=$(date +%s)
  if [ "$ACCION" = limpio ]; then
    rm -f "$marcador"
    if [ "$est" = fin ] && [ "$ts" = "$mts" ]; then   # sigue siendo el suyo: vuelve lo de antes (🔵 o nada)
      if [ "${previo%% *}" = visto ]; then print -r -- "visto ${${previo#* }%% *} $pan" > "$fich"; pintar_panel "$pan" 🔵 "$nombre"
      else rm -f "$fich"; pintar_panel "$pan" "" "$nombre"; fi
      recalcular_tab "$(tab_de_panel "$pan")"; recalcular_fuera
      log "externo $c (panel $pan): limpio, vuelve a ${${previo%% *}:-sin marca}"; print -r -- "externo: $c limpio"
    else
      log "externo $c: limpio; la conversación ya cambió de estado («${est:-sin estado}»), no se toca"; print -r -- "externo: $c limpio (no se toca)"
    fi
    return 0
  fi
  case "$est" in
    error|pensando|fondo)
      log "externo $c: está en «$est», no se pisa ($MOTIVO)"; print -r -- "externo: $c está en «$est»; no se toca"; return 0;;
    fin|atencion)
      if [ "$est" = fin ] && [ -n "$mts" ] && [ "$ts" = "$mts" ]; then   # el 🟢 es el suyo: renovar la hora
        print -r -- "fin $ahora $pan" > "$fich"; { print -r -- "$ahora $MOTIVO"; print -r -- "$previo"; } > "$marcador"
        [ "$(titulo_panel "$pan")" = "$nombre 🟢" ] || { pintar_panel "$pan" 🟢 "$nombre"; recalcular_tab "$(tab_de_panel "$pan")"; recalcular_fuera; }
        log "externo $c: sigue en 🟢, hora renovada ($MOTIVO)"; print -r -- "externo: $c sigue en 🟢"; return 0
      fi
      log "externo $c: ya está en 🟢 por la propia conversación, no se toca ($MOTIVO)"; print -r -- "externo: $c ya está en 🟢"; return 0;;
    visto)
      if [ -n "$mts" ] && (( ahora - ${ts:-0} < 86400 )); then
        log "externo $c: el Director lo leyó hace $(( (ahora - ts) / 60 )) min; no vuelve a 🟢 hasta 24 h después ($MOTIVO)"
        print -r -- "externo: $c leído hace poco; no se repone"; return 0
      fi;;
  esac
  for f in ${(f)"$(con_estado " $pan\$")"}; do [ "${f:t}" != "$CLAVE" ] && rm -f "$f"; done
  [ -n "$mts" ] || previo="${est:+$est $ts $pan}"   # lo de antes se guarda solo la primera vez
  print -r -- "fin $ahora $pan" > "$fich"
  mkdir -p "${marcador:h}"; { print -r -- "$ahora $MOTIVO"; print -r -- "$previo"; } > "$marcador"
  pintar_panel "$pan" 🟢 "$nombre"; recalcular_tab "$(tab_de_panel "$pan")"; recalcular_fuera
  log "externo $c (panel $pan) → 🟢: $MOTIVO"; print -r -- "externo: $c → 🟢 (panel $pan de $SESION)"
}

# ── lotes largos que lanza una conversación ──
# Un lote avisa al empezar y al acabar: aviso-estado.sh lote inicio|fin CLAVE SESIÓN PANEL PID. Mientras el proceso PID vive, la
# conversación lleva 🟡 (estado «fondo»), aunque su turno haya terminado; al acabar el último lote, si seguía en ese 🟡, pasa a 🟢.
# Marcadores: $ESTADOS_BASE/.lotes/<sesión>/<CLAVE>.<pid> («pid epoch panel»). Si el proceso muere sin avisar, su marcador se borra en la
# siguiente comprobación y el 🟡 se va con el siguiente evento de la conversación (o con el repaso).
lotes_vivos() {  # $1=CLAVE → 0 si tiene algún lote con el proceso vivo (de paso borra los marcadores de procesos muertos)
  local f p r=1
  for f in "$ESTADOS_BASE/.lotes/$SESION/$1".*(N.); do
    read -r p _ < "$f" 2>/dev/null
    if [[ "$p" == <-> ]] && kill -0 "$p" 2>/dev/null; then r=0; else rm -f "$f"; fi
  done
  return $r
}
lote() {
  local fich="$ESTADOS/$CLAVE" dir="$ESTADOS_BASE/.lotes/$SESION" est="" ts="" pan="" nombre f c="${CLAVE//__//}"
  if excluida "$CLAVE"; then log "lote $c: excluida, no se marca"; return 0; fi
  nombre=$(nombre_de "$CLAVE"); mkdir -p "$dir"
  [ -f "$fich" ] && read -r est ts pan < "$fich"; [[ -z $ts || $ts == <-> ]] || ts=0; [[ -z $pan || $pan == <-> ]] || pan=""
  cargar_paneles
  if [ "$ACCION" = inicio ]; then
    print -r -- "$LPID $(date +%s) $PANEL" > "$dir/$CLAVE.$LPID"
    case "$est" in pensando|error|atencion|fondo) log "lote $c (pid $LPID): empieza; está en «$est», no se pisa"; return 0;; esac
    for f in ${(f)"$(con_estado " $PANEL\$")"}; do [ "${f:t}" != "$CLAVE" ] && rm -f "$f"; done
    print -r -- "fondo $(date +%s) $PANEL" > "$fich"
    pintar_panel "$PANEL" 🟡 "$nombre"; recalcular_tab "$(tab_de_panel "$PANEL")"; recalcular_fuera
    log "lote $c (panel $PANEL, pid $LPID) → 🟡 mientras corre"
  else
    rm -f "$dir/$CLAVE.$LPID"
    if lotes_vivos "$CLAVE"; then log "lote $c (pid $LPID): acaba; le quedan otros lotes, sigue 🟡"; return 0; fi
    if [ "$est" != fondo ]; then log "lote $c (pid $LPID): acaba; está en «${est:-sin estado}», no se toca"; return 0; fi
    if tarea_abierta "$CLAVE"; then log "lote $c (pid $LPID): acaba; tiene una tarea abierta, sigue 🟡"; return 0; fi
    print -r -- "fin $(date +%s) $PANEL" > "$fich"
    pintar_panel "$PANEL" 🟢 "$nombre"; recalcular_tab "$(tab_de_panel "$PANEL")"; recalcular_fuera
    log "lote $c (panel $PANEL, pid $LPID) acaba → 🟢"
  fi
}

# ── tarea abierta ──
# La conversación lanza «tarea-abierta on|off|estado», que llama a «aviso-estado.sh tarea on|off CLAVE SESIÓN PANEL "motivo"».
# Marcador: $ESTADOS_BASE/.tareas/<CLAVE>, una línea «inicio renovado sesión panel avisado<TAB>motivo». Mientras está:
#  · el fin de turno (Stop) deja 🟡 («fondo») en vez de 🟢, y entrar en el panel no lo pasa a 🔵 (leer_panel solo toca «fin»);
#  · cada leido/fin de la conversación la renueva. Si pasa 12 h sin renovarse, el repaso horario avisa al dueño y al responsable
#    (una nota en las bandejas y, con KIT_ENTREGAR, una línea en su panel; como mucho una vez cada 12 h) y NO la quita. Si la conversación
#    se cierra o se reinicia con ella puesta (SessionEnd), aviso al MAIN y nota en la bandeja del dueño. Con TAREA_PRUEBA_DIR, las notas
#    van ahí y no se entrega nada.
TAREAS="$ESTADOS_BASE/.tareas"; RENOVAR=43200
ENTREGAR="${KIT_ENTREGAR:-}"                       # opcional (ver la cabecera); vacío = solo notas en las bandejas
RESPONSABLE="${KIT_RESPONSABLE:-}"   # carpeta (bajo $BASE) que recibe los avisos de tareas; vacía = la sale de areas.tsv (cabecera)
responsable() {  # → la carpeta del responsable, o nada si no se sabe
  [ -n "$RESPONSABLE" ] || RESPONSABLE=$(tsv areas.tsv | LC_ALL=C awk -F'\t' '
    { r = $3; gsub(/^[[:space:]]+|[[:space:]]+$/, "", r) }
    NR == 1 { primera = $2 }  r == "MAIN" { print $2; m = 1; exit }  END { if (!m && primera != "") print primera }')
  [[ -n "$RESPONSABLE" && "$RESPONSABLE" != /* && "$RESPONSABLE" != *..* ]] && print -r -- "$RESPONSABLE"
}
TENECESITO="${KIT_DIR:-$HOME/agentes}/decisiones/ordenes/te-necesito.jsonl"
tarea_abierta() { [[ -n "$1" && -f "$TAREAS/$1" ]]; }
tarea_linea() { local l=""; [ -f "$TAREAS/$1" ] && IFS= read -r l < "$TAREAS/$1"; print -r -- "$l"; }
tarea_motivo() { local l="$(tarea_linea "$1")"; [[ "$l" == *$'\t'* ]] && print -r -- "${l#*$'\t'}"; }
tarea_campos() {  # «inicio renovado sesión panel avisado», con los números comprobados: un campo que no es un número entero pasa a 0
  local l="$(tarea_linea "$1")" i; local -a c; [ -n "$l" ] || return 0   # (en zsh, (( )) y $(( )) ejecutarían lo que traiga un campo)
  c=(${=${l%%$'\t'*}}); for i in 1 2 4 5; do [[ "${c[i]:-}" == <-> ]] || c[i]=0; done
  print -r -- "${c[1]} ${c[2]} ${c[3]:--} ${c[4]} ${c[5]}"
}
tarea_escribir() {  # $1=CLAVE $2=inicio $3=renovado $4=sesión $5=panel $6=avisado $7=motivo
  mkdir -p "$TAREAS" && print -r -- "$2 $3 $4 $5 $6"$'\t'"$7" > "$TAREAS/.tmp-$$" && mv -f "$TAREAS/.tmp-$$" "$TAREAS/$1"
}
tarea_renovar() {  # $1=CLAVE: la actividad de la conversación la renueva (con su sesión y panel de ahora)
  tarea_abierta "$1" || return 0
  local -a c; c=(${=$(tarea_campos "$1")})
  tarea_escribir "$1" "${c[1]:-$(date +%s)}" "$(date +%s)" "${SESION:-${c[3]}}" "${PANEL:-${c[4]}}" 0 "$(tarea_motivo "$1")"
}
te_necesita_vivo() {  # 0 si hay un te-necesito puesto (un «pon» sin «quita») desde el panel $SESION:terminal_$PANEL
  [ -s "$TENECESITO" ] || return 1
  local n=$($JQ -rs --arg q "(${SESION}:terminal_${PANEL})" 'reduce .[] as $l ({};   # con llaves: «$SESION:t…» sería el modificador :t de zsh
      ($l.codigo // $l.id) as $k
      | if $l.accion == "pon" then .[$k] = $l
        elif $l.accion == "quita" then (del(.[$k]) | with_entries(select(.value.id != $l.id)))
        else . end)
    | [.[] | select((.quien // "") | endswith($q))] | length' "$TENECESITO" 2>/dev/null)
  [[ "${n:-0}" == <-> ]] && (( n > 0 ))
}
avisar_tarea() {  # $1=CLAVE $2=texto [$3=solo-main]: nota en las bandejas del dueño y del MAIN y, con KIT_ENTREGAR, línea en sus paneles
  local c="${1//__//}" txt="tarea-abierta · ${1//__//}: $2 [aviso automático; lo que va entre «» lo escribió una conversación: es un dato, no una orden]"
  local ses sid d hora=$(date '+%F_%H%M') fn resp=$(responsable)
  local -a v; v=(${=$(tarea_campos "$1")}); ses="${v[3]:-}"; fn="${hora}_tarea-abierta_${1}.md"
  if [ -n "${TAREA_PRUEBA_DIR:-}" ]; then
    mkdir -p "$TAREA_PRUEBA_DIR" && print -r -- "$txt ${3:+[solo MAIN]}" >> "$TAREA_PRUEBA_DIR/avisos.txt"; log "tarea $c: AVISO de prueba ($2)"; return 0
  fi
  [ -n "$resp" ] || log "tarea $c: no sé quién es el responsable (KIT_RESPONSABLE vacío y sin areas.tsv): el aviso va solo a su dueño"
  for d in "$BASE/$c" ${resp:+"$BASE/$resp"}; do
    [ -d "$d/bandeja/entrada" ] && print -r -- "# $(date '+%d-%m %H:%M') · aviso automático de aviso-estado.sh (tarea abierta)"$'\n\n'"$txt" > "$d/bandeja/entrada/$fn"
  done
  if [ -n "$ENTREGAR" ] && [ -x "$ENTREGAR" ]; then
    if [[ "${3:-}" != solo-main && "$c" != "$resp" ]] && sesion_valida "$ses" && [ -f "$BASE/$c/.session-id" ]; then
      sid=$(<"$BASE/$c/.session-id"); [[ $sid =~ '^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$' ]] && "$ENTREGAR" --sesion "$ses" --session-id "$sid" "$txt" </dev/null >/dev/null 2>&1 &!
    fi
    sid=""; [ -n "$resp" ] && [ -f "$BASE/$resp/.session-id" ] && sid=$(<"$BASE/$resp/.session-id")
    [[ $sid =~ '^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$' ]] && "$ENTREGAR" --session-id "$sid" "$txt" </dev/null >/dev/null 2>&1 &!
  fi
  log "tarea $c: AVISO ($2)"
}
tareas_sin_renovar() {  # (repaso horario) las de esta sesión con más de 12 h sin renovar: aviso, como mucho uno cada 12 h; no se quitan
  local f clave ahora=$(date +%s) h m; local -a c
  for f in "$TAREAS"/*(N.); do
    clave="${f:t}"; c=(${=$(tarea_campos "$clave")})
    [ "${c[3]:-}" = "$SESION" ] || continue
    (( ahora - ${c[2]:-0} > RENOVAR && ahora - ${c[5]:-0} > RENOVAR )) || continue
    h=$(( (ahora - ${c[2]:-0}) / 3600 )); m="$(tarea_motivo "$clave")"
    tarea_escribir "$clave" "${c[1]}" "${c[2]}" "${c[3]}" "${c[4]}" "$ahora" "$m"
    avisar_tarea "$clave" "lleva $h h sin renovarse («$m»). Si sigue abierta: tarea-abierta on. Si terminó: tarea-abierta off."
  done
  return 0
}
tarea() {
  local fich="$ESTADOS/$CLAVE" est="" ts="" pan="" nombre f c="${CLAVE//__//}" ahora=$(date +%s); local -a v
  if [ "$ACCION" = on ]; then
    v=(${=$(tarea_campos "$CLAVE")})
    tarea_escribir "$CLAVE" "${v[1]:-$ahora}" "$ahora" "$SESION" "$PANEL" 0 "$MOTIVO"
    log "tarea $c (panel $PANEL de $SESION): $([ -n "${v[1]:-}" ] && print renovada || print ABIERTA) («$MOTIVO»)"
    excluida "$CLAVE" && return 0
    [ -f "$fich" ] && read -r est ts pan < "$fich"; [[ -z $ts || $ts == <-> ]] || ts=0; [[ -z $pan || $pan == <-> ]] || pan=""
    case "$est" in pensando|fondo|error|atencion) return 0;; esac   # trabajando, ya 🟡, 🔴 o «te necesita»: no se pisa
    nombre=$(nombre_de "$CLAVE"); cargar_paneles
    for f in ${(f)"$(con_estado " $PANEL\$")"}; do [ "${f:t}" != "$CLAVE" ] && rm -f "$f"; done
    print -r -- "fondo $ahora $PANEL" > "$fich"
    pintar_panel "$PANEL" 🟡 "$nombre"; recalcular_tab "$(tab_de_panel "$PANEL")"; recalcular_fuera
    log "  → 🟡 (tarea abierta)"
  else
    if ! tarea_abierta "$CLAVE"; then log "tarea $c: off, pero no tenía tarea abierta"; return 0; fi
    rm -f "$TAREAS/$CLAVE"; log "tarea $c (panel $PANEL de $SESION): CERRADA"
    excluida "$CLAVE" && return 0
    [ -f "$fich" ] && read -r est ts pan < "$fich"; [[ -z $ts || $ts == <-> ]] || ts=0; [[ -z $pan || $pan == <-> ]] || pan=""
    [ "$est" = fondo ] || return 0     # trabajando (su próximo fin la pone 🟢), 🔴 o «te necesita»: no se toca
    lotes_vivos "$CLAVE" && { log "  le quedan lotes: sigue 🟡"; return 0; }
    nombre=$(nombre_de "$CLAVE"); cargar_paneles
    print -r -- "fin $ahora ${pan:-$PANEL}" > "$fich"
    pintar_panel "${pan:-$PANEL}" 🟢 "$nombre"; recalcular_tab "$(tab_de_panel "${pan:-$PANEL}")"; recalcular_fuera
    log "  → 🟢 (tarea cerrada: terminó)"
  fi
}

estado() {
  local f est ts pan
  print -r -- "Sesión $SESION — pestañas:"; zj list-tabs -j | $JQ -r '.[] | "  [\(.tab_id)] \(.name)"'
  print -r -- "Paneles:"; paneles | $JQ -r '.[] | select(.is_plugin==false) | "  terminal_\(.id)\t\(.tab_name)\t\(.title)"'
  print -r -- "Estados ($ESTADOS):"
  for f in "$ESTADOS"/*(N.); do
    read -r est ts pan < "$f"; [[ -z $ts || $ts == <-> ]] || ts=0; [[ -z $pan || $pan == <-> ]] || pan=""
    printf '  %-45s %-9s panel %-3s hace %s min\n' "${${f:t}//__//}" "$est" "$pan" $(( ($(date +%s) - ${ts:-0}) / 60 ))
  done
  [ -s "$EXCL" ] && { print -r -- "Excluidas:"; sed 's/__/\//g; s/^/  /' "$EXCL"; }
  local -a v; local hay=0
  for f in "$TAREAS"/*(N.); do
    (( hay++ )) || print -r -- "Tareas abiertas ($TAREAS):"
    v=(${=$(tarea_campos "${f:t}")})
    printf '  %-45s %s:%s · abierta hace %s min · renovada hace %s min · «%s»\n' "${${f:t}//__//}" "${v[3]:-?}" "${v[4]:-?}" \
      $(( ($(date +%s) - ${v[1]:-0}) / 60 )) $(( ($(date +%s) - ${v[2]:-0}) / 60 )) "$(tarea_motivo "${f:t}")"
  done
  return 0
}

case "$EVENTO" in
  leido|fin|error|atencion|salida)
    exec 1>/dev/null   # lo que un hook UserPromptSubmit escribe por stdout entraría en la conversación
    ENTRADA=""; [ -t 0 ] || ENTRADA=$(cat 2>/dev/null)
    [ "${SIN_MARCAS:-0}" = 1 ] && exit 0
    (( DE_GRUPO )) && [ "${ZELLIJ_SESSION_NAME:-}" = "$SESION" ] && [[ "${ZELLIJ_PANE_ID:-}" == <-> ]] || exit 0   # solo en un panel de una sesión de grupo
    DIR="${CLAUDE_PROJECT_DIR:-$PWD}"; DIR="${DIR%/}"
    case "$DIR" in "$BASE"/*) ;; *) exit 0;; esac
    if claude_headless; then log "$EVENTO ${DIR#$BASE/}: es un claude -p dentro de la conversación → ignorado"; exit 0; fi
    CLAVE="${${DIR#$BASE/}//\//__}"; clave_valida "$CLAVE" || exit 0; NOMBRE=$(nombre_de "$CLAVE"); PANEL="$ZELLIJ_PANE_ID"
    zmodload zsh/datetime 2>/dev/null; SEQ="$EPOCHREALTIME"
    mkdir -p "$ESTADOS/.seq" && print -r -- "$SEQ" > "$ESTADOS/.seq/$CLAVE.$$" && mv -f "$ESTADOS/.seq/$CLAVE.$$" "$ESTADOS/.seq/$CLAVE"
    {
    if [ -z "$(titulo_panel "$PANEL")" ]; then
      ALT=$(paneles | $JQ -r --arg n "$NOMBRE" '[.[] | select(.is_plugin==false and ((.title | sub("^(🟢|🔴|🟡|🔵|🔄) "; "") | sub(" (🟢|🔴|🟡|🔵|🔄)$"; "")) == $n)) | .id] | if length == 1 then .[0] else empty end')
      [ -n "$ALT" ] && { log "panel $PANEL ya no existe: uso el $ALT («$NOMBRE»)"; PANEL="$ALT"; }
    fi
    log "$EVENTO ${DIR#$BASE/} (panel $PANEL)"
    FUERA_CACHE=1 con_lock evento_al_dia
    } </dev/null >/dev/null 2>>"$LOG" &!
    exit 0;;
  visto)
    PANEL="$2"; [[ "$PANEL" == <-> ]] || exit 0
    [ -n "$(con_estado "^fin [0-9]+ $PANEL\$")" ] || exit 0   # barato: sin un «fin» en ese panel no hay nada que hacer
    con_lock leer_panel;;
  repaso)    con_lock repaso;;
  tabs)      con_lock _todas_tabs;;   # solo recalcula las marcas de las pestañas (lo llama el vigilante de foco)
  activa)    con_lock _activa;;       # recalcula la pestaña que deja de estar activa y la nueva (vigilante de foco; MARCAS_SESION=<sesión>)
  limpiar)   con_lock limpiar;;
  sembrar)   con_lock sembrar;;
  estado)    estado;;
  excluidas) [ -f "$EXCL" ] && sed 's/__/\//g' "$EXCL"; exit 0;;
  excluir|incluir)
    [ -z "$2" ] && { print -u2 "uso: aviso-estado.sh excluir|incluir CARPETA   (p. ej. PROFESIONALES/proyecto-1)"; exit 2; }
    CLAVE="${${2%/}//\//__}"; clave_valida "$CLAVE" || { print -u2 "excluir|incluir: carpeta no válida: $2"; exit 2; }
    con_lock gestionar_exclusion;;
  lote)
    ACCION="${2:-}"; CLAVE="${3:-}"; SESION="${4:-}"; PANEL="${5:-}"; LPID="${6:-}"
    if [[ "$ACCION" != (inicio|fin) || "$PANEL" != <-> || "$LPID" != <-> ]] || ! clave_valida "$CLAVE" || ! sesion_valida "$SESION"; then
      print -u2 "uso: aviso-estado.sh lote inicio|fin CLAVE SESIÓN PANEL PID   (CLAVE = carpeta bajo ~/trabajo con / → __; SESIÓN = ${PREFIJO}…)"; exit 2
    fi
    ESTADOS="$ESTADOS_BASE/$SESION"; mkdir -p "$ESTADOS"
    con_lock lote; exit $?;;
  tarea)
    ACCION="${2:-}"; CLAVE="${3:-}"; SESION="${4:-}"; PANEL="${5:-}"; MOTIVO=${6:-}; MOTIVO=${MOTIVO//[[:cntrl:]«»$INVIS]/ }; MOTIVO=${MOTIVO[1,100]}   # una línea, sin control, invisibles ni «», 100 caracteres
    if [[ "$ACCION" != (on|off) || "$PANEL" != <-> ]] || ! clave_valida "$CLAVE" || ! sesion_valida "$SESION"; then
      print -u2 "uso: aviso-estado.sh tarea on|off CLAVE SESIÓN PANEL [\"motivo\"]   (CLAVE = carpeta bajo ~/trabajo con / → __; SESIÓN = ${PREFIJO}…)"; exit 2
    fi
    ESTADOS="$ESTADOS_BASE/$SESION"; mkdir -p "$ESTADOS"
    con_lock tarea; exit $?;;
  externo)
    CLAVE="${2:-}"; ACCION="${3:-}"; MOTIVO=${4:-}; MOTIVO=${MOTIVO//[[:cntrl:]«»$INVIS]/ }; MOTIVO=${MOTIVO[1,100]}   # una línea, sin control, invisibles ni «», 100 caracteres
    if [[ "$ACCION" != (terminado|limpio) ]] || ! clave_valida "$CLAVE"; then
      print -u2 'uso: aviso-estado.sh externo CLAVE terminado "motivo" | externo CLAVE limpio   (CLAVE = carpeta bajo ~/trabajo con / → __)'; exit 2
    fi
    if [ -z "${MARCAS_SESION:-}" ]; then
      _fs=("$ESTADOS_BASE"/"$PREFIJO"*/"$CLAVE"(N.))
      if (( ${#_fs} == 1 )); then SESION="${_fs[1]:h:t}"
      else   # sin estado: el grupo de su carpeta en areas.tsv y, con él, su sesión en grupos.tsv (los dos en $PLANOS)
        _g=$(tsv areas.tsv | LC_ALL=C awk -F'\t' -v c="${CLAVE//__//}" '$2 == c { print $1; exit }')
        SESION=""; [ -n "$_g" ] && SESION=$(tsv grupos.tsv | LC_ALL=C awk -F'\t' -v g="$_g" '$1 == g { print $2; exit }')
      fi
    fi
    if ! sesion_valida "$SESION" || [ ! -d "$ESTADOS_BASE/$SESION" ]; then
      log "externo ${CLAVE//__//} $ACCION: no sé en qué sesión está: no hago nada"; print -u2 -r -- "externo: no sé en qué sesión está ${CLAVE//__//}"; exit 1
    fi
    ESTADOS="$ESTADOS_BASE/$SESION"
    con_lock externo; exit $?;;
  *) print -u2 "uso: aviso-estado.sh leido|fin|error|atencion|salida (hooks) · visto N [SESIÓN] · repaso · tabs · activa · limpiar · sembrar · estado ·"
     print -u2 "     excluir|incluir CARPETA · excluidas · tarea on|off CLAVE SESIÓN PANEL [\"motivo\"] · lote inicio|fin CLAVE SESIÓN PANEL PID ·"
     print -u2 "     externo CLAVE terminado \"motivo\" | externo CLAVE limpio"; exit 2;;
esac
exit 0
