#!/bin/zsh
# hooks-al-dia.sh [--hacer] — que toda conversación de Claude Code del sistema lleve sus puntos de color, sin depender de que alguien se acuerde.
# Para cada carpeta con un panel «claude --resume <id>» en los planos (in-*.kdl) o en una sesión T-* viva, mira:
#   1) los hooks de los puntos en su .claude/settings.local.json (marcas-hooks.sh estado);
#   2) su rótulo fijo en ~/.local/state/agentes-marcas/.nombres («CLAVE|Rótulo»).
# Sin --hacer solo lo dice (código 1 si falta algo). Con --hacer, pone lo que falta: los hooks (marcas-hooks.sh instalar) y el rótulo
# (con el nombre del panel en el plano), con copia previa de .nombres.
# Pensado para lanzarlo cada 15 min con --hacer (p. ej. con un LaunchAgent de macOS, que no viene en el kit).
# Códigos: 0 al día (o hecho) · 1 falta algo (sin --hacer) · 2 no puede leer los planos ni las sesiones: no toca nada. Registro: ~/Library/Logs/agentes-marcas-hooks.log.
umask 077
source "${0:A:h}/marcas.conf" 2>/dev/null && [[ -n "${BASE:-}" && -n "${LOG:-}" && -n "${ESTADOS:-}" && "${CADUCIDAD:-}" == <-> && "${ESTADOS:a}" == "$ESTADOS" && "$ESTADOS" == "${HOME:a}"/?* ]] || {
  print -r -- "$(date '+%F %T') ${0:t} $*: marcas.conf falta o deja BASE, ESTADOS o LOG vacíos (o ESTADOS fuera de \$HOME): no hago nada" \
    >> "$HOME/Library/Logs/marcas-guarda.log" 2>/dev/null; exit 2; }
HACER=0; [ "${1:-}" = --hacer ] && HACER=1
R=$HOME/trabajo/sistema/planos; MH="${0:A:h}/marcas-hooks.sh"; N=$ESTADOS/.nombres; L=$HOME/Library/Logs/agentes-marcas-hooks.log
# Solo para pruebas: HAD_PLANOS (otros in-*.kdl), HAD_NOMBRES (otro .nombres) y HAD_SIN_VIVAS=1 (no mirar las sesiones vivas).
if [ -n "${HAD_PLANOS:-}" ]; then PLANOS=($HAD_PLANOS); else PLANOS=($R/in-*.kdl(N)); fi; N=${HAD_NOMBRES:-$N}
log() { print -r -- "$(date '+%F %T') $*" >> $L; }
# carpeta<TAB>rótulo del plano (vacío si sale solo de una sesión viva)
lista=$(
  (( ${#PLANOS} )) && LC_ALL=C awk '/^ *pane name="/ { cwd = ""; n = $0; sub(/^ *pane name="/, "", n); sub(/".*/, "", n); if (match($0, /cwd="[^"]*"/)) cwd = substr($0, RSTART + 5, RLENGTH - 6) }
       /^ *args / && cwd != "" && /--resume [0-9a-f-][0-9a-f-]*/ { print cwd "\t" n; cwd = "" }' $PLANOS 2>/dev/null
  [ "${HAD_SIN_VIVAS:-0}" = 1 ] || for s in $($Z list-sessions -n -s 2>/dev/null | grep '^T-'); do
    $Z --session $s action list-panes -j 2>/dev/null | $JQ -r '.[] | select((.is_plugin | not) and ((.terminal_command // "") | test("--resume [0-9a-f-]{36}"))) | "\(.pane_cwd // "")\t"' 2>/dev/null
  done)
[ -n "$lista" ] || { print -u2 "no puedo leer los planos ni las sesiones: no toco nada"; log "FALLA: no puedo leer los planos ni las sesiones"; exit 2; }
typeset -A rot; carpetas=()
for l in ${(f)lista}; do c=${l%%$'\t'*}; r=${l#*$'\t'}; [[ "$c" == $BASE/* && -d "$c" ]] || continue
  (( ${+rot[$c]} )) || carpetas+=("$c"); [ -n "$r" ] && rot[$c]=$r; [ -z "${rot[$c]}" ] && rot[$c]=""; done
# (con LANG=en_US.UTF-8, el awk de macOS compara cadenas con strcoll y «✘» == «✔»: por eso grep, que compara bytes)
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
  [ -f "$N.antes-hooks-al-dia-$(date +%Y%m%d)" ] || cp -p "$N" "$N.antes-hooks-al-dia-$(date +%Y%m%d)" 2>/dev/null
  for c in $sin_rotulo; do k=${c#$BASE/}; k=${k//\//__}
    if [ -n "${rot[$c]}" ]; then print -r -- "$k|${rot[$c]}" >> $N; print "  rótulo puesto: $k|${rot[$c]}"; log "rótulo puesto: $k|${rot[$c]}"
    else print "  sin rótulo y fuera del plano (no lo invento): $k"; log "FALLA: $k sin rótulo y fuera del plano"; mal=1; fi
  done
fi
exit $mal
