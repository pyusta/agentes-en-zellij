#!/usr/bin/env bash
# arrancar.sh — la orden «trabajo»: crea en segundo plano las sesiones de zellij que falten y engancha esta terminal a una de ellas.
# Para qué: tras un reinicio, levantar todo el sistema de una vez, sin tocar lo que ya existe.
#   · cada sesión de grupo de grupos.tsv (CLAVE⇥SESIÓN⇥RÓTULO; SESIÓN = KIT_PREFIJO + CLAVE) que no exista, con su plano in-<CLAVE>.kdl;
#   · no crea una sesión si sigue vivo algún «claude --resume» de su plano (saldrían conversaciones dobles);
#   · no arranca nada si falta un plano, si un plano tiene paneles apilados o si un mismo UUID sale dos veces en los planos;
#   · de serie, UNA sola ventana: la sesión de pantalla PANT2, partida en dos, cada mitad con la fila de grupos y el árbol
#     (guia/05, paso 6), y engancha a ella. Con KIT_PANTALLAS="PANT2 PANT1" crea también PANT1, para una segunda pantalla.
#     Si falta alguna pieza, avisa y se queda en el arranque mínimo: solo las sesiones de grupo, y engancha a la primera de grupos.tsv.
#   · crea la marca .sin-fuera (quien-mira: no hay sesión de fuera) y, con la ventana, la de PANT2/.cuenta-leido (lo que se ve en ella
#     cuenta como leído); avisa si zellij es más viejo que el que pide la guía.
# Configuración de zellij de las sesiones de grupo, la primera que exista: ARRANQUE_CONFIG · config-interior.kdl de la carpeta de
#   planos · plantillas/zellij/config-interior.kdl del repositorio (si se lanza desde él) · la de serie de zellij. Se copia como
#   ~/.local/state/agentes-zellij/grupos/config.kdl y se usa con --config-dir (con --config, zellij 0.45 crea la sesión vacía en un
#   equipo donde nunca ha corrido).
# Se lanza desde una terminal FUERA de zellij. macOS y Linux.
# Uso: arrancar.sh [--fondo]      --fondo: solo crea, no engancha.
# Variables: KIT_PLANOS (carpeta de planos; ~/trabajo/sistema/planos), KIT_PREFIJO («T-»), ARRANQUE_ZELLIJ o KIT_ZELLIJ (el binario;
#   si no, el del PATH), ARRANQUE_CONFIG, ARRANQUE_ESPERA (segundos entre una sesión creada y la siguiente; 3),
#   KIT_PANTALLAS (las sesiones de pantalla, en orden; la primera es a la que engancha: «PANT2», de serie, o «PANT2 PANT1»).
#   Para pruebas: ARRANQUE_PLANOS (otra carpeta de tablas y planos), ARRANQUE_REGISTRO, ZELLIJ_SOCKET_DIR.
#   ARRANQUE_PREFIJO es el nombre antiguo de KIT_PREFIJO.
# Códigos: 0 hecho · 1 no arranca nada (lo dice) · 2 uso · 3 alguna sesión no se pudo crear (lo dice su línea).
set -u
umask 077
case "${1:-}" in "" | --fondo) ;; -h | --help) sed -n '2,23p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;; *) echo "uso: arrancar.sh [--fondo]" >&2; exit 2 ;; esac
FONDO=0; [ "${1:-}" = "--fondo" ] && FONDO=1
for v in $(compgen -e | grep -E '^(CLAUDE|ANTHROPIC)'); do unset "$v"; done
if [ -n "${ZELLIJ:-}" ]; then
  echo "Estás dentro de zellij (sesión ${ZELLIJ_SESSION_NAME:-?}). Sal sin cerrar nada y escribe «trabajo» en una terminal normal."
  exit 1
fi
for v in $(compgen -e | grep -E '^ZELLIJ' | grep -vx 'ZELLIJ_SOCKET_DIR'); do unset "$v"; done

R="${KIT_PLANOS:-$HOME/trabajo/sistema/planos}"          # las piezas instaladas (config-interior.kdl, pant*)
P="${ARRANQUE_PLANOS:-$R}"                               # las tablas y los planos
PRE="${KIT_PREFIJO:-${ARRANQUE_PREFIJO:-T-}}"
REG="${ARRANQUE_REGISTRO:-$HOME/.local/state/agentes-pantallas}"
ESPERA="${ARRANQUE_ESPERA:-3}"
PLUG="${XDG_CONFIG_HOME:-$HOME/.config}/zellij/plugins"
ZMIN="0.45.0"                                            # la versión que pide la guía (guia/01, paso 2): la serie 0.45
[[ "$PRE" =~ ^[A-Za-z0-9_-]*$ ]] || { echo "KIT_PREFIJO «${PRE}» no vale (solo letras, cifras, _ y -): no arranco nada."; exit 1; }
[[ "$ESPERA" =~ ^[0-9]+$ ]] || { echo "ARRANQUE_ESPERA tiene que ser un número de segundos: no arranco nada."; exit 1; }
# --- las sesiones de pantalla: de serie, una sola ventana (PANT2); PANT1 solo si se pide
PANTS=()
for s in ${KIT_PANTALLAS:-PANT2}; do
  case "$s" in PANT1 | PANT2) ;; *) echo "KIT_PANTALLAS «${KIT_PANTALLAS}» no vale (PANT2, o «PANT2 PANT1»): no arranco nada."; exit 1 ;; esac
  [[ " ${PANTS[*]-} " == *" $s "* ]] || PANTS+=("$s")
done
[ ${#PANTS[@]} -gt 0 ] || { echo "KIT_PANTALLAS está vacía (PANT2, o «PANT2 PANT1»): no arranco nada."; exit 1; }

# --- zellij: cuál y qué versión
Z="${ARRANQUE_ZELLIJ:-${KIT_ZELLIJ:-$(command -v zellij 2>/dev/null)}}"
[ -n "$Z" ] && [ -x "$Z" ] || { echo "No encuentro zellij (ni ARRANQUE_ZELLIJ, ni KIT_ZELLIJ, ni en el PATH): no arranco nada."; exit 1; }
ZV=$("$Z" --version 2>/dev/null | awk '{ print $2; exit }')
menor() {   # menor A B → 0 si la versión A es anterior a B (solo cifras y puntos)
  local IFS=. i; local -a a=($1) b=($2)
  for i in 0 1 2; do
    [ "${a[i]:-0}" -lt "${b[i]:-0}" ] 2>/dev/null && return 0
    [ "${a[i]:-0}" -gt "${b[i]:-0}" ] 2>/dev/null && return 1
  done
  return 1
}
if [[ ! "$ZV" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?$ ]]; then
  echo "Aviso: no sé qué versión es $Z («${ZV}»); la guía pide la serie 0.45 (guia/01, paso 2)."
elif menor "$ZV" "$ZMIN"; then
  echo "Aviso: $Z es la $ZV y la guía pide la $ZMIN o posterior (guia/01, paso 2): puede fallar."
elif [ "${ZV%.*}" != "${ZMIN%.*}" ]; then
  echo "Aviso: $Z es la $ZV; la guía está probada con la serie ${ZMIN%.*} (guia/10: pruébala antes en una sesión aparte)."
fi

# --- grupos.tsv: CLAVE⇥SESIÓN⇥RÓTULO; la sesión, KIT_PREFIJO + CLAVE (así la buscan todas las herramientas)
[ -r "$P/grupos.tsv" ] || { echo "Falta $P/grupos.tsv (guia/05, paso 3): no arranco nada."; exit 1; }
CLAVES=(); SESIONES=()
while IFS=$'\t' read -r c s _ || [ -n "$c" ]; do
  [ -z "${c//[[:space:]]/}" ] && continue
  [[ "$c$s" == *$'\r'* ]] && { echo "grupos.tsv tiene fines de línea de Windows (\\r): no arranco nada."; exit 1; }
  [[ "$c" =~ ^[A-Za-z0-9_-]+$ ]] || { echo "grupo no válido en grupos.tsv: «${c}» (solo letras, cifras, _ y -; sin comentarios): no arranco nada."; exit 1; }
  [ -z "$s" ] && s="$PRE$c"
  [ "$s" = "$PRE$c" ] || { echo "grupos.tsv: la sesión de $c es «${s}» y con KIT_PREFIJO=«${PRE}» tendría que ser «$PRE${c}»: no arranco nada."; exit 1; }
  CLAVES+=("$c"); SESIONES+=("$s")
done < "$P/grupos.tsv"
[ ${#CLAVES[@]} -gt 0 ] || { echo "$P/grupos.tsv no tiene ningún grupo: no arranco nada."; exit 1; }

# --- los planos: que estén, sin pilas y sin UUID repetidos (una conversación abierta dos veces se estropea)
for c in "${CLAVES[@]}"; do
  f="$P/in-$c.kdl"
  [ -r "$f" ] || { echo "Falta $f (generar.py lo crea): no arranco nada."; exit 1; }
  grep -q stacked "$f" && { echo "$f tiene paneles apilados (stacked): el kit usa una pestaña por conversación; no arranco nada."; exit 1; }
done
dobles=$(for c in "${CLAVES[@]}"; do grep -o -- "--resume [0-9a-f-]\{36\}" "$P/in-$c.kdl" | sort -u; done | sort | uniq -d | awk '{ print substr($2, 1, 8) }')
[ -z "$dobles" ] || { echo "Un mismo UUID sale en dos planos (" $dobles "): saldría una conversación doble; no arranco nada."; exit 1; }

# --- configuración de zellij de las sesiones de grupo
yo="$0"; while [ -L "$yo" ]; do l=$(readlink "$yo"); case "$l" in /*) yo="$l" ;; *) yo="$(dirname "$yo")/$l" ;; esac; done
REPO_CFG="$(cd "$(dirname "$yo")" 2>/dev/null && pwd -P)/../../plantillas/zellij/config-interior.kdl"
# zellij 0.45 no aplica «options --default-layout» si se le da --config y aún no existe su config.kdl de serie (un equipo donde zellij
# no ha corrido nunca): crea la sesión vacía. Con --config-dir sí lo aplica. Por eso la config elegida se copia como config.kdl en una
# carpeta propia (~/.local/state/agentes-zellij/<nombre>) y se usa con --config-dir. Tu ~/.config/zellij no se toca.
EST="${XDG_STATE_HOME:-$HOME/.local/state}/agentes-zellij"
dir_config() {   # dir_config FICHERO NOMBRE → escribe la carpeta para --config-dir (vacío si no se pudo)
  local d="$EST/$2"
  mkdir -p "$d" && cp "$1" "$d/config.kdl.tmp" && mv -f "$d/config.kdl.tmp" "$d/config.kdl" && echo "$d"
}
ORIGEN=""
if [ -n "${ARRANQUE_CONFIG:-}" ]; then
  [ -r "$ARRANQUE_CONFIG" ] || { echo "ARRANQUE_CONFIG=$ARRANQUE_CONFIG no se puede leer: no arranco nada."; exit 1; }
  ORIGEN="$ARRANQUE_CONFIG"
elif [ -r "$R/config-interior.kdl" ]; then ORIGEN="$R/config-interior.kdl"
elif [ -r "$REPO_CFG" ]; then ORIGEN="$REPO_CFG"
fi
CFG=()
if [ -n "$ORIGEN" ]; then
  d=$(dir_config "$ORIGEN" grupos) || d=""
  [ -n "$d" ] || { echo "No pude copiar $ORIGEN en $EST/grupos: no arranco nada."; exit 1; }
  CFG=(--config-dir "$d"); echo "Config de zellij: $ORIGEN"
else
  echo "Config de zellij: la de serie (para la del kit, copia plantillas/zellij/config-interior.kdl a $R/)."
fi

# --- pantallas: solo si están todas sus piezas (el plano de partida, solo el de las que se piden); si no, arranque mínimo
FALTAN=()
PIEZAS=("$R/config-pant1.kdl" "$R/pantalla-kdl.py" "$R/pant-mitad.py" "$R/pant-ir.py" "$R/pant-ancho.py" "$PLUG/arbol.wasm")
for s in "${PANTS[@]}"; do [ "$s" = PANT1 ] && PIEZAS+=("$R/pant1.kdl") || PIEZAS+=("$R/pant2.kdl"); done
for f in "${PIEZAS[@]}"; do
  [ -r "$f" ] || FALTAN+=("$(basename "$f")")
done
PANTALLAS=1
if [ ${#FALTAN[@]} -gt 0 ]; then
  PANTALLAS=0
  echo "Aviso: faltan piezas de la ventana (${FALTAN[*]}): arranco solo las sesiones de grupo (arranque mínimo). Cómo ponerlas: guia/00b, pasos 2 y 5 (PANT1: guia/05, paso 6)."
fi

# --- sesiones vivas (las «EXITED» de list-sessions son restos de una sesión muerta, no sesiones)
vivas() { "$Z" list-sessions -n 2>/dev/null | awk '!/EXITED/ && NF { print $1 }'; }
muertas() { "$Z" list-sessions -n 2>/dev/null | awk '/EXITED/ { print $1 }'; }
existe() { vivas | grep -qxF -- "$1"; }

# --- las sesiones de grupo que falten
PS=$(ps -A -o args= 2>/dev/null)
[ -n "$PS" ] || { echo "No puedo leer la lista de procesos (ps): no sé si hay conversaciones vivas; no arranco nada."; exit 1; }
MAL=0; creadas=0
for i in "${!CLAVES[@]}"; do
  c="${CLAVES[i]}"; s="${SESIONES[i]}"
  if existe "$s"; then echo "$s: ya está"; continue; fi
  v=""
  for id in $(grep -o -- "--resume [0-9a-f-]\{36\}" "$P/in-$c.kdl" | awk '{ print $2 }' | sort -u); do
    grep -qF -- "$id" <<<"$PS" && v="$v ${id:0:8}"
  done
  if [ -n "$v" ]; then echo "$s: NO la creo: siguen vivas conversaciones de su plano ($v ) y saldrían dobles"; MAL=1; continue; fi
  if muertas | grep -qxF -- "$s"; then
    "$Z" delete-session "$s" >/dev/null 2>&1 && echo "$s: quito su resto de sesión muerta (EXITED) para crearla con el plano nuevo"
  fi
  [ "$creadas" -gt 0 ] && [ "$ESPERA" -gt 0 ] && sleep "$ESPERA"      # escalonado: que no arranquen todas a la vez
  "$Z" ${CFG[@]+"${CFG[@]}"} attach -b "$s" options --default-layout "$P/in-$c.kdl" </dev/null >/dev/null 2>&1
  ok=0; for _ in 1 2 3 4 5 6 7 8 9 10; do existe "$s" && { ok=1; break; }; sleep 0.3; done
  if [ "$ok" = 1 ]; then echo "$s: creada"; creadas=$((creadas + 1)); else echo "$s: NO se pudo crear"; MAL=1; continue; fi
  # que haya salido con su plano: tantas pestañas como el plano (si no, zellij la creó vacía)
  quiero=$(grep -c '^    tab name=' "$P/in-$c.kdl"); hay=0
  for _ in 1 2 3 4 5; do hay=$("$Z" --session "$s" action query-tab-names 2>/dev/null | grep -c .); [ "$hay" = "$quiero" ] && break; sleep 0.3; done
  [ "$hay" = "$quiero" ] || { echo "Aviso: $s tiene $hay pestañas y su plano $quiero: puede que zellij no haya cargado el plano (mira la config)."; MAL=1; }
done

# --- quien-mira: sin sesión de fuera (el kit no la usa)
mkdir -p "$REG" && { [ -e "$REG/.sin-fuera" ] || : > "$REG/.sin-fuera"; } || echo "Aviso: no pude crear $REG/.sin-fuera (quien-mira)."

# --- las sesiones de pantalla
if [ "$PANTALLAS" = 1 ]; then
  case "$(uname -s)" in
    Darwin) PERM="$HOME/Library/Caches/org.Zellij-Contributors.Zellij/permissions.kdl" ;;
    *) PERM="${XDG_CACHE_HOME:-$HOME/.cache}/zellij/permissions.kdl" ;;
  esac
  grep -qF -- "$PLUG/arbol.wasm" "$PERM" 2>/dev/null || \
    echo "Aviso: el complemento $PLUG/arbol.wasm aún no tiene permisos: la primera vez salen 4 preguntas «Allow? (y/n)» (fila y columna de cada mitad): lee qué pide, haz clic en cada una y pulsa y."
  DP=$(dir_config "$R/config-pant1.kdl" pantallas) || DP=""
  [ -n "$DP" ] || { echo "No pude copiar $R/config-pant1.kdl en $EST/pantallas."; exit 3; }
  # PANT2 es la ventana que miras: lo que se ve en sus mitades cuenta como leído (🔵) en quien-mira. PANT1, solo si creas tú su marca.
  if [[ " ${PANTS[*]} " == *" PANT2 "* ]]; then
    mkdir -p "$REG/PANT2" && { [ -e "$REG/PANT2/.cuenta-leido" ] || : > "$REG/PANT2/.cuenta-leido"; } || echo "Aviso: no pude crear $REG/PANT2/.cuenta-leido (quien-mira)."
  fi
  for s in "${PANTS[@]}"; do
    if existe "$s"; then echo "$s: ya está"; continue; fi
    lay=$([ "$s" = PANT2 ] && echo pant2.kdl || echo pant1.kdl)
    plano="$REG/$s/plano-$lay"; mkdir -p "$REG/$s"
    PANT_REGISTRO="$REG" python3 -I "$R/pantalla-kdl.py" "$s" --escribir "$plano" || { echo "Aviso: pantalla-kdl.py falló; uso $R/$lay."; plano="$R/$lay"; }
    "$Z" --config-dir "$DP" attach -b "$s" options --default-layout "$plano" </dev/null >/dev/null 2>&1
    ok=0; for _ in 1 2 3 4 5 6 7 8 9 10; do existe "$s" && { ok=1; break; }; sleep 0.3; done
    [ "$ok" = 1 ] && echo "$s: creada" || { echo "$s: NO se pudo crear"; MAL=1; }
  done
fi

[ "$FONDO" = 1 ] && { [ "$MAL" = 0 ] && exit 0 || exit 3; }
if [ "$PANTALLAS" = 1 ] && existe "${PANTS[0]}"; then
  echo "Engancho a ${PANTS[0]}. Para salir sin cerrar nada, despega (Ctrl Alt d) o cierra la ventana."
  exec "$Z" --config-dir "$DP" attach "${PANTS[0]}"
fi
for s in "${SESIONES[@]}"; do
  if existe "$s"; then
    echo "Engancho a $s. Para salir sin cerrar nada, despega (con la config del kit: Alt g y luego d)."
    exec "$Z" ${CFG[@]+"${CFG[@]}"} attach "$s"
  fi
done
echo "No hay ninguna sesión de grupo viva a la que engancharme."
exit 3
