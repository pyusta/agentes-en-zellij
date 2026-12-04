#!/usr/bin/env bash
# compilar.sh [CARPETA] [--instalar] — compila el complemento «arbol» de zellij (arbol.wasm) a partir de esta carpeta.
#
# Qué hace:
#   1. Rust en una carpeta propia: RUSTUP_HOME y CARGO_HOME dentro de CARPETA (de serie, ~/.cache/agentes-arbol). No toca el PATH
#      ni los ficheros de arranque del shell (rustup-init va con --no-modify-path); para quitarlo todo, basta con borrar CARPETA.
#   2. Descarga rustup-init por https de static.rust-lang.org y comprueba su sha256 con el .sha256 publicado al lado. Si no cuadra,
#      para sin ejecutar nada.
#   3. Toolchain fija (TOOLCHAIN, abajo) con el target wasm32-wasip1.
#   4. cargo build --release --target wasm32-wasip1 --locked (las versiones exactas de Cargo.lock), con lo compilado en
#      CARPETA/target: esta carpeta del código no se ensucia.
#   5. Deja el resultado en CARPETA/arbol.wasm y dice su tamaño y su sha256.
#   6. Con --instalar, además lo copia a ~/.config/zellij/plugins/arbol.wasm; si ya había uno distinto, lo guarda antes como
#      arbol.wasm.antes-<fecha>. Zellij lo carga al crear de nuevo las sesiones de pantalla (y pide sus permisos la primera vez).
#
# Sistemas: macOS (arm64 y x86_64) y Linux (x86_64 y arm64, glibc). Hace falta curl y un enlazador de C para el propio equipo
# («cc»: en macOS, las Command Line Tools; en Linux, gcc o clang), porque algunas dependencias compilan programas auxiliares.
# Variables: CARGO_BUILD_JOBS (trabajos de compilación a la vez; de serie 2, para no agotar la memoria). Un RUSTFLAGS propio no se usa.
# Códigos: 0 hecho · 1 falló algo (descarga, sha256, compilación, copia) · 2 uso.
set -eu

TOOLCHAIN=1.95.0
TARGET=wasm32-wasip1
NOMBRE=arbol

uso() { echo "Uso: $0 [CARPETA] [--instalar]   (CARPETA de serie: ~/.cache/agentes-arbol)" >&2; exit 2; }

CARPETA=""
INSTALAR=0
for a in "$@"; do
  case "$a" in
    --instalar) INSTALAR=1 ;;
    -h|--help) uso ;;
    -*) echo "Opción desconocida: $a" >&2; uso ;;
    *) [ -z "$CARPETA" ] || uso; CARPETA="$a" ;;
  esac
done
[ -n "$CARPETA" ] || CARPETA="$HOME/.cache/agentes-arbol"

# --- dónde está el código (esta carpeta) y la de compilación, en absoluto
AQUI=$(cd "$(dirname "$0")" && pwd -P)
[ -r "$AQUI/Cargo.toml" ] && [ -r "$AQUI/Cargo.lock" ] && [ -r "$AQUI/src/main.rs" ] || {
  echo "No encuentro Cargo.toml, Cargo.lock y src/main.rs junto a $0: no compilo." >&2; exit 1; }
mkdir -p "$CARPETA"
B=$(cd "$CARPETA" && pwd -P)
case "$B" in
  "$AQUI"|"$AQUI"/*) echo "La carpeta de compilación no puede estar dentro de la del código ($AQUI)." >&2; exit 2 ;;
esac

# --- el sistema
case "$(uname -s)" in
  Darwin) SO=apple-darwin ;;
  Linux) SO=unknown-linux-gnu ;;
  *) echo "Sistema no previsto: $(uname -s) (solo macOS y Linux)." >&2; exit 1 ;;
esac
case "$(uname -m)" in
  arm64|aarch64) CPU=aarch64 ;;
  x86_64|amd64) CPU=x86_64 ;;
  *) echo "Procesador no previsto: $(uname -m) (solo arm64 y x86_64)." >&2; exit 1 ;;
esac
TRIPLE="$CPU-$SO"

command -v curl >/dev/null 2>&1 || { echo "Falta curl." >&2; exit 1; }
command -v cc >/dev/null 2>&1 || echo "Aviso: no encuentro «cc»; si la compilación falla al enlazar, instala un compilador de C (macOS: xcode-select --install)." >&2

suma() {  # sha256 de un fichero, en hexadecimal
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | awk '{ print $1 }'
  else shasum -a 256 "$1" | awk '{ print $1 }'; fi
}

# --- 1 y 2: rustup-init, comprobado
export RUSTUP_HOME="$B/rustup" CARGO_HOME="$B/cargo" RUSTUP_TOOLCHAIN="$TOOLCHAIN" CARGO_TARGET_DIR="$B/target"
export CARGO_BUILD_JOBS="${CARGO_BUILD_JOBS:-2}"
# Que el .wasm no lleve las rutas de esta máquina (salen en los mensajes de pánico): las de las dependencias pasan a /cargo y las del
# código a /arbol. Va en CARGO_ENCODED_RUSTFLAGS (separador 0x1f) para que valgan rutas con espacios; deja sin efecto un RUSTFLAGS propio.
US=$(printf '\037')
export CARGO_ENCODED_RUSTFLAGS="--remap-path-prefix=$CARGO_HOME=/cargo$US--remap-path-prefix=$AQUI=/arbol"
INIT="$B/rustup-init"
URL="https://static.rust-lang.org/rustup/dist/$TRIPLE/rustup-init"
if [ ! -x "$CARGO_HOME/bin/rustup" ]; then
  NUEVO="$B/rustup-init.descarga"
  echo "Descargo rustup-init ($TRIPLE) y su sha256…"
  curl --proto '=https' --tlsv1.2 -fsSL -o "$NUEVO" "$URL"
  curl --proto '=https' --tlsv1.2 -fsSL -o "$B/rustup-init.sha256" "$URL.sha256"
  ESPERADO=$(awk 'NR == 1 { print $1 }' "$B/rustup-init.sha256")
  case "$ESPERADO" in
    *[!0-9a-f]*|"") echo "El .sha256 publicado no tiene la forma esperada: no ejecuto rustup-init." >&2
                    rm -f -- "${NUEVO:?}"; exit 1 ;;
  esac
  [ "${#ESPERADO}" -eq 64 ] || { echo "El .sha256 publicado no tiene 64 cifras: no ejecuto rustup-init." >&2; rm -f -- "${NUEVO:?}"; exit 1; }
  HAY=$(suma "$NUEVO")
  if [ "$HAY" != "$ESPERADO" ]; then
    echo "SHA256 NO CUADRA: rustup-init da $HAY y se esperaba $ESPERADO. Paro sin ejecutarlo." >&2
    rm -f -- "${NUEVO:?}"
    exit 1
  fi
  echo "sha256 de rustup-init comprobado: $HAY"
  mv -f -- "$NUEVO" "$INIT"
  chmod 700 "$INIT"
  "$INIT" -y --no-modify-path --profile minimal --default-toolchain none
fi

# --- 3: toolchain fija y el target
"$CARGO_HOME/bin/rustup" toolchain install "$TOOLCHAIN" --profile minimal
"$CARGO_HOME/bin/rustup" target add --toolchain "$TOOLCHAIN" "$TARGET"

# --- 4: compilar
echo "Compilo con Rust $TOOLCHAIN ($CARGO_BUILD_JOBS trabajos a la vez)…"
"$CARGO_HOME/bin/cargo" build --release --target "$TARGET" --locked --manifest-path "$AQUI/Cargo.toml"

# --- 5: el resultado
W="$CARGO_TARGET_DIR/$TARGET/release/$NOMBRE.wasm"
[ -s "$W" ] || { echo "La compilación no dejó $W." >&2; exit 1; }
cp -f -- "$W" "$B/$NOMBRE.wasm"
TAM=$(wc -c < "$B/$NOMBRE.wasm" | tr -d ' ')
SUMA=$(suma "$B/$NOMBRE.wasm")
echo "Hecho: $B/$NOMBRE.wasm · $TAM bytes · sha256 $SUMA"

# --- 6: instalar (solo con --instalar)
[ "$INSTALAR" = 1 ] || exit 0
DIR="$HOME/.config/zellij/plugins"
DEST="$DIR/$NOMBRE.wasm"
mkdir -p "$DIR"
if [ -e "$DEST" ]; then
  if [ "$(suma "$DEST")" = "$SUMA" ]; then
    echo "Ya estaba instalado igual en $DEST."
    exit 0
  fi
  ANTES="$DEST.antes-$(date +%Y%m%d-%H%M%S)"
  cp -p -- "$DEST" "$ANTES"
  echo "El que había, guardado en $ANTES"
fi
TMP="$DEST.nuevo-$$"
cp -f -- "$B/$NOMBRE.wasm" "$TMP"
mv -f -- "$TMP" "$DEST"
[ "$(suma "$DEST")" = "$SUMA" ] || { echo "La copia instalada no coincide con la compilada." >&2; exit 1; }
echo "Instalado en $DEST. Zellij lo usa al crear de nuevo las sesiones de pantalla."
