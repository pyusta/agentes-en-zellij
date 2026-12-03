#!/usr/bin/env zsh
# marcas-foco.sh — vigilante de los puntos de color (siempre vivo; ejemplos de LaunchAgent y de systemd en plantillas/servicios/).
# Para qué: al salir del panel de una conversación 🟢 (terminada), pasa a 🔵 (leído); y repasa las marcas al arrancar y cada hora.
# Qué se ve sale del ayudante común quien-mira (le pasa QM_PREFIJO, KIT_PLANOS y KIT_ZELLIJ). Si quien-mira no sabe (código ≠ 0) o no hay nadie,
# no se marca nada. Sesiones de grupo: las que empiezan por PREFIJO (marcas.conf o KIT_PREFIJO; por defecto «T-»).
# Coste: cada llamada a zellij son unos 30-70 ms de CPU de su servidor; por eso las consultas van espaciadas.
# Nunca mueve el foco. Código: no acaba (0 si falta marcas.conf, zellij o jq: lo apunta en marcas-guarda.log y sale).
umask 077
source "${0:A:h}/marcas.conf" 2>/dev/null && [[ -n "${BASE:-}" && -n "${LOG:-}" && -n "${Z:-}" && -n "${JQ:-}" && -n "${ESTADOS:-}" && "${CADUCIDAD:-}" == <-> && "${ESTADOS:a}" == "$ESTADOS" && "$ESTADOS" == "${HOME:a}"/?* && "${PREFIJO:-}" =~ '^[A-Za-z0-9_-]+$' ]] || {
  _g=$HOME/.local/state/agentes-logs; [[ "$OSTYPE" == darwin* ]] && _g=$HOME/Library/Logs; mkdir -p -m 700 "$_g" 2>/dev/null
  _m="marcas.conf falta o deja BASE, ESTADOS, LOG, Z (zellij), JQ (jq) o PREFIJO vacíos o mal (o ESTADOS fuera de \$HOME): no hago nada"
  print -u2 -r -- "${0:t}: $_m"; print -r -- "$(date '+%F %T') ${0:t} $*: $_m" >> "$_g/marcas-guarda.log" 2>/dev/null; exit 0; }
FUERA="$SESION"; AVISO="${0:A:h}/aviso-estado.sh"
# quien-mira: el de la carpeta de herramientas hermana (~/trabajo/sistema/herramientas, capítulo 01, paso 8) o, si no está, el del PATH
QM="${0:A:h:h}/herramientas/quien-mira"; [ -x "$QM" ] || QM=$(command -v quien-mira 2>/dev/null)
[ -n "$QM" ] || print -r -- "$(date '+%F %T') vigilante de foco: no encuentro quien-mira: no habrá 🔵 (leído)" >> "$LOG"
RE_GRUPO="^${PREFIJO}[A-Za-z0-9_-]+\$"
print -r -- "$(date '+%F %T') vigilante de foco arranca (fuera: $FUERA · prefijo: $PREFIJO)" >> "$LOG"
typeset -a grupos
mapa() {
  local -a nuevo; local s
  for s in ${(f)"$($Z list-sessions -n -s 2>/dev/null)"}; do [[ "$s" =~ $RE_GRUPO ]] && nuevo+=("$s"); done
  (( ${#nuevo} )) && grupos=($nuevo)
}
sesiones() { print -l $grupos; }
typeset -a prev act; ultimo_repaso=0; ultimo_mapa=0; vuelta=0
while :; do
  (( $(date +%s) - ultimo_mapa >= 60 )) && { mapa; ultimo_mapa=$(date +%s); }
  act=()
  # mismo prefijo, planos (su testigo es la 1.ª sesión de grupos.tsv, si no hay QM_CANARIO) y zellij que las marcas
  if [ -n "$QM" ] && vis=$(QM_PREFIJO="$PREFIJO" KIT_PLANOS="$PLANOS" KIT_ZELLIJ="$Z" "$QM" 2>/dev/null); then   # «<sesión>:terminal_N» → «<sesión>:N»
    for l in ${(f)vis}; do
      [[ "$l" =~ '^([A-Za-z0-9_-]+):terminal_([0-9]+)$' ]] || continue
      s=$match[1]; n=$match[2]; [[ "$s" =~ $RE_GRUPO ]] && act+=("$s:$n")   # ($match cambia con cada =~)
    done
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
