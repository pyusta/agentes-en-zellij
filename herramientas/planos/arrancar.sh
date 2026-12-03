#!/bin/bash
# arrancar.sh — la orden «trabajo»: crea en segundo plano las sesiones de zellij que falten y engancha esta terminal a la de la pantalla del portátil.
# Para qué: tras un reinicio, levantar todo el sistema de una vez, sin tocar lo que ya existe.
#   · cada sesión T-<GRUPO> de grupos.tsv que no exista, con su plano (in-<GRUPO>.kdl: una pestaña por conversación);
#   · las sesiones de pantalla PANT2 y PANT1, con su plano hecho por pantalla-kdl.py;
#   · no crea una T-* si sigue vivo algún claude --resume de su plano (saldrían conversaciones dobles).
# El plugin del árbol necesita permisos de zellij: no se dan solos; zellij los pide en pantalla la primera vez y se aceptan a mano.
# Se lanza desde una terminal FUERA de zellij. --fondo: solo crea, no engancha. Hecho para macOS.
# Variables: ARRANQUE_ZELLIJ (el binario de zellij). Para pruebas: ARRANQUE_PLANOS, ARRANQUE_PREFIJO (en vez de «T-»), ARRANQUE_REGISTRO, ZELLIJ_SOCKET_DIR.
set -u
R=$HOME/trabajo/sistema/planos
for v in $(compgen -e | grep -E "^(CLAUDE|CLAUDECODE|ANTHROPIC)"); do unset "$v"; done
if [ -n "${ZELLIJ:-}" ]; then
  echo "Estás dentro de zellij (sesión ${ZELLIJ_SESSION_NAME:-?}). Sal sin cerrar nada y escribe «trabajo» en una terminal."
  exit 1
fi
for v in $(compgen -e | grep -E "^ZELLIJ" | grep -v '^ZELLIJ_SOCKET_DIR$'); do unset "$v"; done
P="${ARRANQUE_PLANOS:-$R}"; PLUG="$HOME/.config/zellij/plugins"; PRE="${ARRANQUE_PREFIJO:-T-}"; REG="${ARRANQUE_REGISTRO:-$HOME/.local/state/agentes-pantallas}"
Z="${ARRANQUE_ZELLIJ:-$(command -v zellij)}"   # el binario de zellij (0.45 o posterior)
existe() { "$Z" list-sessions -n -s 2>/dev/null | grep -qx "$1"; }
for f in "$R/config-interior.kdl" "$R/config-pant1.kdl" "$R/pant1.kdl" "$R/pant2.kdl" "$R/pant-mitad.py" "$R/pant-ir.py" "$P/grupos.tsv" \
         "$R/pantalla-kdl.py" "$R/pant-ancho.py" "$PLUG/arbol.wasm"; do
  [ -r "$f" ] || { echo "Falta $f: no arranco nada."; exit 1; }
done
# los grupos, de grupos.tsv (grupo⇥sesión⇥rótulo); cada uno con su plano
GRUPOS=$(cut -f1 "$P/grupos.tsv")
for g in $GRUPOS; do [[ "$g" =~ ^[A-Za-z0-9_-]+$ ]] || { echo "grupo no válido en grupos.tsv: «$g» (solo letras, cifras, _ y -): no arranco nada."; exit 1; }; done
for g in $GRUPOS; do [ -r "$P/in-$g.kdl" ] || { echo "Falta $P/in-$g.kdl: no arranco nada."; exit 1; }; done
for g in $GRUPOS; do grep -q stacked "$P/in-$g.kdl" && { echo "$P/in-$g.kdl tiene paneles apilados (stacked): el kit usa una pestaña por conversación; no arranco nada."; exit 1; }; done
# El plugin del árbol necesita permisos de zellij (leer y cambiar el estado, lanzar órdenes, leer tuberías y escribir en paneles).
# No se dan solos: la primera vez que se carga, zellij los pide en su propio panel; se leen y se aceptan a mano.
ZC="org.Zellij-Contributors.Zellij"; PERM="$HOME/Library/Caches/$ZC/permissions.kdl"; W="$PLUG/arbol.wasm"
grep -qF -- "$W" "$PERM" 2>/dev/null || echo "Aviso: el plugin $W aún no tiene permisos: zellij los pedirá en pantalla al cargarlo; revísalos y acéptalos."
# las T-* que falten; no se crea una si sigue vivo algún --resume de su plano (evita copias dobles de una conversación)
PS=$(ps -axo command=)
for g in $GRUPOS; do
  s="$PRE$g"
  if existe "$s"; then echo "$s: ya está"; else
    v=""; for id in $(grep -o -- "--resume [0-9a-f-]\{36\}" "$P/in-$g.kdl" | awk '{print $2}' | sort -u); do
      grep -q -F -- "$id" <<<"$PS" && v="$v ${id:0:8}"
    done
    if [ -n "$v" ]; then echo "$s: NO la creo: siguen vivas conversaciones de su plano ($v ) y saldrían dobles"; continue; fi
    "$Z" --config "$R/config-interior.kdl" attach -b "$s" options --default-layout "$P/in-$g.kdl" </dev/null >/dev/null 2>&1 && echo "$s: creada" || echo "$s: NO se pudo crear"
  fi
done
# quien-mira: sin sesión de fuera, mira las sesiones de pantalla (marca .sin-fuera)
mkdir -p "$REG/PANT2"; [ -e "$REG/.sin-fuera" ] || touch "$REG/.sin-fuera"
# las sesiones de pantalla
for s in PANT2 PANT1; do
  if existe "$s"; then echo "$s: ya está"; else
    lay=$([ "$s" = PANT2 ] && echo pant2.kdl || echo pant1.kdl); pant=$([ "$s" = PANT2 ] && echo PANT2 || echo PANT1)
    plano="$REG/$pant/plano-$lay"; mkdir -p "$REG/$pant"
    PANT_REGISTRO="$REG" /usr/bin/python3 -I "$R/pantalla-kdl.py" "$pant" --escribir "$plano" || { echo "Aviso: pantalla-kdl.py falló; uso $R/$lay."; plano="$R/$lay"; }
    "$Z" --config "$R/config-pant1.kdl" attach -b "$s" options --default-layout "$plano" </dev/null >/dev/null 2>&1 && echo "$s: creada" || echo "$s: NO se pudo crear"
  fi
done
[ "${1:-}" = "--fondo" ] && exit 0
exec "$Z" --config "$R/config-pant1.kdl" attach PANT2
