#!/usr/bin/env zsh
# marcas-hooks.sh — pone (o quita) los hooks de los puntos de color en cada conversación de Claude Code.
# Para qué: cada conversación pinta su punto (🟡 trabajando, 🟢 terminó o te necesita, 🔵 leído) con hooks de Claude Code.
#   · Claude Code solo lee los hooks de proyecto de la carpeta donde arranca la conversación: un fichero por conversación.
#   · Los recarga en caliente: no hace falta reiniciar ninguna conversación.
#   · Van en .claude/settings.local.json; si la carpeta está en un repo git, se excluyen en su .git/info/exclude.
# Solo toca SUS entradas (las que llaman a marcas/aviso-estado.sh); el resto del fichero se respeta. Nunca borra ficheros.
# Uso: marcas-hooks.sh [estado|instalar|quitar] [CARPETA…]
#   Sin carpetas: las de los paneles con «claude --resume <id>» (o --session-id) de los planos (PLANOS/in-*.kdl) y de las sesiones de
#   grupo vivas (PREFIJO…). Un panel sin claude (p. ej. el bucle del panel de decisiones) no es una conversación: no sale.
# Códigos: 0 hecho · 1 no hay carpetas de conversaciones · 2 uso, o falta marcas.conf, zellij o jq.
umask 077
source "${0:A:h}/marcas.conf" 2>/dev/null && [[ -n "${BASE:-}" && -n "${LOG:-}" && -n "${Z:-}" && -n "${JQ:-}" && -n "${ESTADOS:-}" && "${CADUCIDAD:-}" == <-> && "${ESTADOS:a}" == "$ESTADOS" && "$ESTADOS" == "${HOME:a}"/?* && "${PREFIJO:-}" =~ '^[A-Za-z0-9_-]+$' ]] || {
  _g=$HOME/.local/state/agentes-logs; [[ "$OSTYPE" == darwin* ]] && _g=$HOME/Library/Logs; mkdir -p -m 700 "$_g" 2>/dev/null
  _m="marcas.conf falta o deja BASE, ESTADOS, LOG, Z (zellij), JQ (jq) o PREFIJO vacíos o mal (o ESTADOS fuera de \$HOME): no hago nada"
  print -u2 -r -- "${0:t}: $_m"; print -r -- "$(date '+%F %T') ${0:t} $*: $_m" >> "$_g/marcas-guarda.log" 2>/dev/null; exit 2; }
PLANTILLA="${0:A:h}/hooks.json"
MIO="sistema/marcas/aviso-estado\\.sh"
ACCION="${1:-estado}"; [ $# -gt 0 ] && shift

# carpeta<TAB>rótulo de cada panel con «--resume <id>» o «--session-id <id>» (la misma lectura que hooks-al-dia.sh). Vale para los planos
# y para el dump-layout de una sesión viva; un cwd relativo cuelga del «cwd» del layout.
PANES_CLAUDE='{ sub(/\r$/, "") }
  FNR == 1 || /^layout/ { raiz = ""; cwd = ""; viva = 0 }
  /^[[:space:]]*cwd "/ && raiz == "" { raiz = $0; sub(/^[[:space:]]*cwd "/, "", raiz); sub(/".*$/, "", raiz) }
  /^[[:space:]]*pane([[:space:]]|$)/ { cwd = raiz; n = ""; viva = 1
    if (match($0, /cwd="[^"]*"/)) { c = substr($0, RSTART + 5, RLENGTH - 6); cwd = (c ~ /^\//) ? c : (raiz == "" ? "" : raiz "/" c) }
    if (match($0, /name="[^"]*"/)) n = substr($0, RSTART + 6, RLENGTH - 7) }
  viva && cwd != "" && /(--resume|--session-id) [0-9a-f-][0-9a-f-]*/ { print cwd "\t" n; viva = 0 }'
carpetas() {  # carpetas de conversaciones (bajo $BASE y existentes)
  local c s
  if [ $# -gt 0 ]; then
    for c in "$@"; do [[ "$c" = /* ]] && print -r -- "${c%/}" || print -r -- "$BASE/${c%/}"; done
  else
    local -a pl=("$PLANOS"/in-*.kdl(N))   # los planos de los grupos (si no hay, nada)
    { (( ${#pl} )) && LC_ALL=C awk "$PANES_CLAUDE" $pl 2>/dev/null
      for s in ${(f)"$($Z list-sessions -n -s 2>/dev/null)"}; do
        [[ "$s" =~ "^${PREFIJO}[A-Za-z0-9_-]+\$" ]] && $Z --session "$s" action dump-layout 2>/dev/null | LC_ALL=C awk "$PANES_CLAUDE"
      done; } | cut -f1
  fi | while IFS= read -r c; do c="${${c%/}:a}"; [[ "$c" == "$BASE"/?* ]] && [ -d "$c" ] && print -r -- "$c"; done | sort -u
}

SIN_MIOS='def sin_mios: map(select(([.hooks[]?.command // ""] | map(test($mio)) | any) | not));'
poner() {  # $1=settings.local.json → JSON con las entradas de la plantilla (sustituye las suyas viejas, conserva lo demás)
  { [ -s "$1" ] && cat "$1" || print '{}'; } | $JQ --slurpfile t "$PLANTILLA" --arg mio "$MIO" "$SIN_MIOS"'
    .hooks = (.hooks // {})
    | reduce ($t[0].hooks | to_entries[]) as $e (.; .hooks[$e.key] = (((.hooks[$e.key] // []) | sin_mios) + $e.value))'
}
sacar() {  # $1=settings.local.json → JSON sin sus entradas
  $JQ --arg mio "$MIO" "$SIN_MIOS"'
    if .hooks then .hooks |= (with_entries(.value |= sin_mios) | with_entries(select(.value | length > 0))) else . end
    | if .hooks == {} then del(.hooks) else . end' "$1"
}
tiene() {  # $1=settings.local.json → 0 si lleva todos los hooks de la plantilla
  [ -f "$1" ] && $JQ -e --slurpfile t "$PLANTILLA" --arg mio "$MIO" '[.hooks[]?[]?.hooks[]?.command // "" | select(test($mio))] | length == ([$t[0].hooks[][].hooks[]] | length)' "$1" >/dev/null 2>&1
}
excluir_en_git() {  # $1=carpeta → si está en un repo git, settings.local.json fuera de git (solo .git/info/exclude, local)
  local ex patron='**/.claude/settings.local.json'
  git -C "$1" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0
  ex=$(git -C "$1" rev-parse --git-path info/exclude 2>/dev/null); [[ "$ex" = /* ]] || ex="$1/$ex"
  grep -qxF -- "$patron" "$ex" 2>/dev/null && return 0
  mkdir -p "${ex:h}"
  print -r -- "# puntos de color (marcas-hooks.sh): hooks locales de esta máquina, no se suben" >> "$ex"
  print -r -- "$patron" >> "$ex"
  print -r -- "    (excluido de git en ${ex:h:h:h})"
}

lista=("${(@f)$(carpetas "$@")}")
[ -z "${lista[1]}" ] && { print -u2 "No encuentro carpetas de conversaciones bajo $BASE."; exit 1; }
for d in $lista; do
  f="$d/.claude/settings.local.json"; r="${d#$BASE/}"
  case "$ACCION" in
    estado)   tiene "$f" && print -r -- "  ✔ $r" || print -r -- "  ✘ $r";;
    instalar) mkdir -p "$d/.claude"
              nuevo=$(poner "$f") || { print -r -- "  ERROR $r: $f no es JSON válido (no se toca)"; continue; }
              if [ -f "$f" ] && [ "$($JQ -S . "$f" 2>/dev/null)" = "$(print -r -- "$nuevo" | $JQ -S .)" ]; then print -r -- "  = $r (ya estaba)"
              else print -r -- "$nuevo" > "$f.tmp" && mv "$f.tmp" "$f" && print -r -- "  + $r"; fi
              excluir_en_git "$d";;
    quitar)   [ -f "$f" ] || continue
              nuevo=$(sacar "$f") || { print -r -- "  ERROR $r: $f no es JSON válido (no se toca)"; continue; }
              print -r -- "$nuevo" > "$f.tmp" && mv "$f.tmp" "$f" && print -r -- "  - $r";;
    *) print -u2 "uso: marcas-hooks.sh [estado|instalar|quitar] [CARPETA…]"; exit 2;;
  esac
done
