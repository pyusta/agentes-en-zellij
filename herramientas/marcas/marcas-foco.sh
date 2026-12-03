#!/bin/zsh
# marcas-foco.sh — vigilante de los puntos de color (siempre vivo; se deja corriendo, p. ej. con un LaunchAgent de macOS, que no viene en el kit).
# Para qué: al salir del panel de una conversación 🟢 (terminada), pasa a 🔵 (leído); y repasa las marcas al arrancar y cada hora.
# Qué se ve sale del ayudante común quien-mira. Si quien-mira no sabe (código ≠ 0) o no hay nadie, no se marca nada.
# Coste: cada llamada a zellij son unos 30-70 ms de CPU de su servidor; por eso las consultas van espaciadas.
# Nunca mueve el foco.
umask 077
source "${0:A:h}/marcas.conf" 2>/dev/null && [[ -n "${BASE:-}" && -n "${LOG:-}" && -n "${ESTADOS:-}" && "${CADUCIDAD:-}" == <-> && "${ESTADOS:a}" == "$ESTADOS" && "$ESTADOS" == "${HOME:a}"/?* ]] || {
  print -r -- "$(date '+%F %T') ${0:t} $*: marcas.conf falta o deja BASE, ESTADOS o LOG vacíos (o ESTADOS fuera de \$HOME): no hago nada" \
    >> "$HOME/Library/Logs/marcas-guarda.log" 2>/dev/null; exit 0; }
FUERA="$SESION"; AVISO="${0:A:h}/aviso-estado.sh"; QM=$HOME/trabajo/sistema/herramientas/quien-mira
print -r -- "$(date '+%F %T') vigilante de foco arranca (fuera: $FUERA)" >> "$LOG"
typeset -a grupos
mapa() {
  local -a nuevo
  nuevo=(${(f)"$($Z list-sessions -n -s 2>/dev/null | grep -E '^T-[A-Za-z0-9_]+$')"})
  (( ${#nuevo} )) && grupos=($nuevo)
}
sesiones() { print -l $grupos; }
typeset -a prev act; ultimo_repaso=0; ultimo_mapa=0; vuelta=0
while :; do
  (( $(date +%s) - ultimo_mapa >= 60 )) && { mapa; ultimo_mapa=$(date +%s); }
  act=()
  if vis=$("$QM" 2>/dev/null); then   # «T-X:terminal_N», uno por línea → «T-X:N»
    for l in ${(f)vis}; do [[ "$l" =~ '^(T-[A-Za-z0-9_]+):terminal_([0-9]+)$' ]] && act+=("$match[1]:$match[2]"); done
  fi
  if (( ${#act} )); then   # no se sabe, o nadie enganchado: no se decide nada
    for p in $prev; do (( ${act[(Ie)$p]} )) || "$AVISO" visto "${p#*:}" "${p%%:*}" </dev/null; done
    prev=($act)
  fi
  if (( ++vuelta % 5 == 0 )); then
    for g in $(sesiones); do MARCAS_SESION="$g" "$AVISO" tabs </dev/null >/dev/null 2>&1; done
  fi
  if (( $(date +%s) - ultimo_repaso >= 3600 )); then
    for g in $(sesiones); do MARCAS_SESION="$g" "$AVISO" repaso </dev/null; done; ultimo_repaso=$(date +%s)
  fi
  sleep 3
done
