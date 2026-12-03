#!/usr/bin/env zsh
# marcas-pantalla.sh — puntos de color para paneles que NO son Claude Code (Codex y otros), que no tienen sus hooks.
# Para qué: que también se vea cuándo esos programas están trabajando.
# Cada 20 s lee la pantalla de los paneles de pantalla.conf: si el programa trabaja → «leido» (🟡); cuando deja de trabajar → «fin» (🟢).
# Pinta aviso-estado.sh, así que el 🔵 de leído y las pestañas funcionan igual.
# Solo lee pantallas (dump-screen): nunca escribe en un panel ni mueve el foco.
# Sesión que mira: MARCAS_PANTALLA_SESION si está puesta; si no, la SESIÓN de la primera fila de grupos.tsv (en PLANOS).
# Se deja corriendo en segundo plano (como marcas-foco.sh: ejemplos de LaunchAgent y de systemd en plantillas/servicios/).
# Código: no acaba; 2 si no sabe qué sesión mirar; 0 si falta marcas.conf, zellij o jq (lo apunta en marcas-guarda.log).
umask 077
source "${0:A:h}/marcas.conf" 2>/dev/null && [[ -n "${BASE:-}" && -n "${LOG:-}" && -n "${Z:-}" && -n "${JQ:-}" && -n "${ESTADOS:-}" && "${CADUCIDAD:-}" == <-> && "${ESTADOS:a}" == "$ESTADOS" && "$ESTADOS" == "${HOME:a}"/?* && "${PREFIJO:-}" =~ '^[A-Za-z0-9_-]+$' ]] || {
  _g=$HOME/.local/state/agentes-logs; [[ "$OSTYPE" == darwin* ]] && _g=$HOME/Library/Logs; mkdir -p -m 700 "$_g" 2>/dev/null
  _m="marcas.conf falta o deja BASE, ESTADOS, LOG, Z (zellij), JQ (jq) o PREFIJO vacíos o mal (o ESTADOS fuera de \$HOME): no hago nada"
  print -u2 -r -- "${0:t}: $_m"; print -r -- "$(date '+%F %T') ${0:t} $*: $_m" >> "$_g/marcas-guarda.log" 2>/dev/null; exit 0; }
SESION="${MARCAS_PANTALLA_SESION:-}"
[ -n "$SESION" ] || SESION=$(LC_ALL=C awk -F'\t' '{ sub(/\r$/, "") } /^[[:space:]]*(#|$)/ { next } { print $2; exit }' "$PLANOS/grupos.tsv" 2>/dev/null)
[[ "$SESION" =~ '^[A-Za-z0-9_-]+$' ]] || {
  print -u2 -r -- "marcas-pantalla: no sé qué sesión mirar (ni MARCAS_PANTALLA_SESION ni $PLANOS/grupos.tsv): no hago nada"
  print -r -- "$(date '+%F %T') marcas-pantalla: no sé qué sesión mirar: no hago nada" >> "$LOG"; exit 2; }
AVISO="${0:A:h}/aviso-estado.sh"; CONF="${0:A:h}/pantalla.conf"; ST="$ESTADOS/.pantalla/$SESION"; mkdir -p "$ST"
print -r -- "$(date '+%F %T') marcas-pantalla arranca (sesión $SESION)" >> "$LOG"
sin_marca() { local t="$1"; case "$t" in "🔴 "*|"🟢 "*|"🟡 "*|"🔵 "*|"🔄 "*) t="${t#* }";; esac
  case "$t" in *" 🔴"|*" 🟢"|*" 🟡"|*" 🔵"|*" 🔄") t="${t% *}";; esac; print -r -- "$t"; }
while :; do
  panes=$($Z --session "$SESION" action list-panes -j 2>/dev/null)
  if [ -n "$panes" ] && [ -f "$CONF" ]; then
    grep -v '^[[:space:]]*#' "$CONF" | while IFS='|' read -r rotulo dir patron; do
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
