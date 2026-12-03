#!/bin/zsh
# marcas-pantalla.sh — puntos de color para paneles que NO son Claude Code (Codex y otros), que no tienen sus hooks.
# Para qué: que también se vea cuándo esos programas están trabajando.
# Cada 20 s lee la pantalla de los paneles de pantalla.conf: si el programa trabaja → «leido» (🟡); cuando deja de trabajar → «fin» (🟢).
# Pinta aviso-estado.sh, así que el 🔵 de leído y las pestañas funcionan igual.
# Solo lee pantallas (dump-screen): nunca escribe en un panel ni mueve el foco.
# Se deja corriendo en segundo plano (p. ej. con un LaunchAgent de macOS, que no viene en el kit).
umask 077
source "${0:A:h}/marcas.conf" 2>/dev/null && [[ -n "${BASE:-}" && -n "${LOG:-}" && -n "${ESTADOS:-}" && "${CADUCIDAD:-}" == <-> && "${ESTADOS:a}" == "$ESTADOS" && "$ESTADOS" == "${HOME:a}"/?* ]] || {
  print -r -- "$(date '+%F %T') ${0:t} $*: marcas.conf falta o deja BASE, ESTADOS o LOG vacíos (o ESTADOS fuera de \$HOME): no hago nada" \
    >> "$HOME/Library/Logs/marcas-guarda.log" 2>/dev/null; exit 0; }
SESION="${MARCAS_PANTALLA_SESION:-T-SIS}"
AVISO="${0:A:h}/aviso-estado.sh"; CONF="${0:A:h}/pantalla.conf"; ST="$ESTADOS/.pantalla"; mkdir -p "$ST"
print -r -- "$(date '+%F %T') marcas-pantalla arranca" >> "$LOG"
sin_marca() { local t="$1"; case "$t" in "🔴 "*|"🟢 "*|"🟡 "*|"🔵 "*|"🔄 "*) t="${t#* }";; esac
  case "$t" in *" 🔴"|*" 🟢"|*" 🟡"|*" 🔵"|*" 🔄") t="${t% *}";; esac; print -r -- "$t"; }
while :; do
  panes=$($Z --session "$SESION" action list-panes -j 2>/dev/null)
  if [ -n "$panes" ] && [ -f "$CONF" ]; then
    grep -v '^\s*#' "$CONF" | while IFS='|' read -r rotulo dir patron; do
      [ -z "$rotulo" ] && continue
      for id in $(print -r -- "$panes" | $JQ -r --arg r "$rotulo" '.[] | select(.is_plugin==false) | select((.title | sub("^(🟢|🔴|🟡|🔵|🔄) "; "") | sub(" (🟢|🔴|🟡|🔵|🔄)$"; "")) == $r) | .id'); do
        pant=$($Z --session "$SESION" action dump-screen --pane-id "terminal_$id" 2>/dev/null | grep -v '^[[:space:]]*$' | tail -8)
        [ -z "$pant" ] && continue
        if print -r -- "$pant" | grep -qE "$patron"; then ahora=trabaja; else ahora=quieto; fi
        antes=$(cat "$ST/$id" 2>/dev/null)
        if [ "$ahora" != "$antes" ]; then
          print -r -- "$ahora" > "$ST/$id"
          ev=""; [ "$ahora" = trabaja ] && ev=leido; [ "$ahora" = quieto ] && [ "$antes" = trabaja ] && ev=fin
          [ -n "$ev" ] && print '{}' | ZELLIJ_SESSION_NAME="$SESION" ZELLIJ_PANE_ID="$id" CLAUDE_PROJECT_DIR="$dir" "$AVISO" "$ev"
        fi
      done
    done
  fi
  sleep 20
done
