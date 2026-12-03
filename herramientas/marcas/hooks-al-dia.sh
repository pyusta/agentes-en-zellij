#!/usr/bin/env zsh
# hooks-al-dia.sh [--hacer] — que toda conversación de Claude Code del sistema lleve sus puntos de color, sin depender de que alguien se acuerde.
# Para cada carpeta con un panel «claude --resume <id>» en los planos (in-*.kdl de PLANOS) o en una sesión de grupo viva (PREFIJO…), mira:
#   1) los hooks de los puntos en su .claude/settings.local.json (marcas-hooks.sh estado);
#   2) su rótulo fijo en ESTADOS/.nombres («CLAVE|Rótulo»; por defecto ~/.local/state/agentes-marcas/.nombres).
# Los paneles sin «claude --resume» (p. ej. el bucle del panel de decisiones) no cuentan.
# Sin --hacer solo lo dice (código 1 si falta algo). Con --hacer, pone lo que falta: los hooks (marcas-hooks.sh instalar) y el rótulo
# (con el nombre del panel en el plano), con copia previa de .nombres; si no existe la carpeta de estados, la crea (700).
# Pensado para lanzarlo cada 15 min con --hacer (ejemplos de LaunchAgent y de systemd en plantillas/servicios/).
# Códigos: 0 al día (o hecho) · 1 falta algo (sin --hacer), o no pudo ponerlo · 2 no puede leer los planos ni las sesiones, o falta
# marcas.conf, zellij o jq: no toca nada. Registro: LOGS/agentes-marcas-hooks.log (macOS ~/Library/Logs; Linux ~/.local/state/agentes-logs).
umask 077
source "${0:A:h}/marcas.conf" 2>/dev/null && [[ -n "${BASE:-}" && -n "${LOG:-}" && -n "${LOGS:-}" && -n "${Z:-}" && -n "${JQ:-}" && -n "${ESTADOS:-}" && "${CADUCIDAD:-}" == <-> && "${ESTADOS:a}" == "$ESTADOS" && "$ESTADOS" == "${HOME:a}"/?* && "${PREFIJO:-}" =~ '^[A-Za-z0-9_-]+$' ]] || {
  _g=$HOME/.local/state/agentes-logs; [[ "$OSTYPE" == darwin* ]] && _g=$HOME/Library/Logs; mkdir -p -m 700 "$_g" 2>/dev/null
  _m="marcas.conf falta o deja BASE, ESTADOS, LOG, Z (zellij), JQ (jq) o PREFIJO vacíos o mal (o ESTADOS fuera de \$HOME): no hago nada"
  print -u2 -r -- "${0:t}: $_m"; print -r -- "$(date '+%F %T') ${0:t} $*: $_m" >> "$_g/marcas-guarda.log" 2>/dev/null; exit 2; }
HACER=0; [ "${1:-}" = --hacer ] && HACER=1
MH="${0:A:h}/marcas-hooks.sh"; N=$ESTADOS/.nombres; L=$LOGS/agentes-marcas-hooks.log
# Solo para pruebas: HAD_PLANOS (otros in-*.kdl), HAD_NOMBRES (otro .nombres) y HAD_SIN_VIVAS=1 (no mirar las sesiones vivas).
if [ -n "${HAD_PLANOS:-}" ]; then KDLS=($HAD_PLANOS); else KDLS=("$PLANOS"/in-*.kdl(N)); fi; N=${HAD_NOMBRES:-$N}
log() { print -r -- "$(date '+%F %T') $*" >> $L; }
# carpeta<TAB>rótulo de cada panel con «--resume <id>» o «--session-id <id>» (planos y dump-layout de las sesiones vivas; la misma
# lectura que marcas-hooks.sh). Un cwd relativo cuelga del «cwd» del layout. El rótulo de las sesiones vivas no vale: puede llevar la marca.
PANES_CLAUDE='{ sub(/\r$/, "") }
  FNR == 1 || /^layout/ { raiz = ""; cwd = ""; viva = 0 }
  /^[[:space:]]*cwd "/ && raiz == "" { raiz = $0; sub(/^[[:space:]]*cwd "/, "", raiz); sub(/".*$/, "", raiz) }
  /^[[:space:]]*pane([[:space:]]|$)/ { cwd = raiz; n = ""; viva = 1
    if (match($0, /cwd="[^"]*"/)) { c = substr($0, RSTART + 5, RLENGTH - 6); cwd = (c ~ /^\//) ? c : (raiz == "" ? "" : raiz "/" c) }
    if (match($0, /name="[^"]*"/)) n = substr($0, RSTART + 6, RLENGTH - 7) }
  viva && cwd != "" && /(--resume|--session-id) [0-9a-f-][0-9a-f-]*/ { print cwd "\t" n; viva = 0 }'
lista=$(
  (( ${#KDLS} )) && LC_ALL=C awk "$PANES_CLAUDE" $KDLS 2>/dev/null
  [ "${HAD_SIN_VIVAS:-0}" = 1 ] || for s in ${(f)"$($Z list-sessions -n -s 2>/dev/null)"}; do
    [[ "$s" =~ "^${PREFIJO}[A-Za-z0-9_-]+\$" ]] || continue
    $Z --session "$s" action dump-layout 2>/dev/null | LC_ALL=C awk "$PANES_CLAUDE" | while IFS=$'\t' read -r c _; do print -r -- "$c"$'\t'; done
  done)
[ -n "$lista" ] || { print -u2 "no puedo leer los planos ni las sesiones: no toco nada"; log "FALLA: no puedo leer los planos ni las sesiones"; exit 2; }
typeset -A rot; carpetas=()
for l in ${(f)lista}; do c=${l%%$'\t'*}; r=${l#*$'\t'}; c=${${c%/}:a}; [[ "$c" == $BASE/?* && -d "$c" ]] || continue
  (( ${+rot[$c]} )) || carpetas+=("$c"); [ -n "$r" ] && rot[$c]=$r; [ -z "${rot[$c]}" ] && rot[$c]=""; done
# (con un LANG UTF-8, el awk de macOS compara cadenas con strcoll y «✘» == «✔»: por eso grep, que compara bytes)
sin_hooks=($($MH estado "${carpetas[@]}" 2>/dev/null | grep '✘' | awk '{ print $2 }'))
sin_rotulo=(); for c in $carpetas; do k=${c#$BASE/}; k=${k//\//__}; LC_ALL=C awk -F"|" -v k="$k" '$1 == k { f = 1; exit } END { exit !f }' $N 2>/dev/null || sin_rotulo+=("$c"); done
print "carpetas de Claude: ${#carpetas} · sin hooks: ${#sin_hooks} · sin rótulo: ${#sin_rotulo}"
for c in $sin_hooks; do print "  sin hooks: $c"; done; for c in $sin_rotulo; do print "  sin rótulo: ${c#$BASE/}"; done
(( HACER )) || { (( ${#sin_hooks} + ${#sin_rotulo} )) && exit 1; exit 0; }
mal=0
for r in $sin_hooks; do
  out=$($MH instalar "$BASE/$r" 2>&1); print -r -- "  $out"; log "hooks instalados en $r: $out"
  $MH estado "$BASE/$r" 2>/dev/null | grep -q '✔' || { log "FALLA: $r sigue sin hooks"; mal=1; }
done
if (( ${#sin_rotulo} )); then
  # la carpeta de estados puede no existir aún (instalación nueva): se crea, solo para el usuario
  if ! { [ -d "${N:h}" ] || mkdir -p -m 700 "${N:h}" 2>/dev/null; }; then
    print -u2 -r -- "  no puedo crear ${N:h}: no pongo ningún rótulo"; log "FALLA: no puedo crear ${N:h}"; exit 1
  fi
  [ -f "$N" ] && { [ -f "$N.antes-hooks-al-dia-$(date +%Y%m%d)" ] || cp -p "$N" "$N.antes-hooks-al-dia-$(date +%Y%m%d)" 2>/dev/null; }
  for c in $sin_rotulo; do k=${c#$BASE/}; k=${k//\//__}
    if [ -z "${rot[$c]}" ]; then print "  sin rótulo y fuera del plano (no lo invento): $k"; log "FALLA: $k sin rótulo y fuera del plano"; mal=1
    elif { print -r -- "$k|${rot[$c]}" >> $N; } 2>/dev/null; then print "  rótulo puesto: $k|${rot[$c]}"; log "rótulo puesto: $k|${rot[$c]}"
    else print -u2 -r -- "  no puedo escribir en $N: rótulo NO puesto: $k"; log "FALLA: no puedo escribir $k en $N"; mal=1; fi
  done
fi
exit $mal
