# arbol: el complemento de zellij de las sesiones de pantalla

**Qué es**
- El código de `arbol.wasm`, el complemento que dibuja, en cada mitad de una sesión de pantalla (`PANT1`, `PANT2`; capítulo 05, paso 6):
  - arriba, una fila con los grupos y su punto (clic en uno: esa mitad pasa a ese grupo);
  - a la izquierda, una columna con el árbol del grupo de esa mitad: canales, hilos y subhilos con `├ ` y `└ `, el canal abierto desplegado y los demás plegados. Clic, teclas y rueda para moverse; la raya de la derecha se arrastra con el ratón y el ancho se guarda.
- Moverse solo cambia **esa** mitad. Los datos le llegan por tuberías de zellij (`zellij pipe`) que manda `pant-mitad.py`; la lista está en la cabecera de `src/main.rs`.
- Versión fija de `zellij-tile` (`=0.45.1`): es para zellij 0.45.1.

**Compilar**

```bash
bash herramientas/arbol/compilar.sh                       # compila en ~/.cache/agentes-arbol
bash herramientas/arbol/compilar.sh /otra/carpeta         # o en otra carpeta de compilación
bash herramientas/arbol/compilar.sh --instalar            # y además lo instala
```

- Instala Rust (versión fija) **dentro de la carpeta de compilación**, sin tocar el PATH ni los ficheros de arranque del shell. Descarga `rustup-init` de static.rust-lang.org y comprueba su sha256 antes de ejecutarlo; si no cuadra, para.
- Compila con `--locked` (las versiones exactas de `Cargo.lock`) y deja `arbol.wasm` en la carpeta de compilación, con su tamaño y su sha256.
- Hace falta `curl` y un compilador de C del propio equipo (macOS: `xcode-select --install`; Linux: `gcc` o `clang`). macOS (arm64 y x86_64) y Linux (x86_64 y arm64).
- `CARGO_BUILD_JOBS` (de serie, 2) limita los trabajos a la vez, para no agotar la memoria.
- Para quitarlo todo: borra la carpeta de compilación. El `.wasm` no se sube al repositorio.

**Instalar**
- Con `--instalar`, se copia a `~/.config/zellij/plugins/arbol.wasm`, que es donde lo busca `planos/pantalla-kdl.py` (otro sitio, con `PK_WASM`). Si ya había uno distinto, se guarda antes como `arbol.wasm.antes-<fecha>`.
- Zellij lo carga al crear de nuevo las sesiones de pantalla. La primera vez pide permisos (leer y cambiar el estado, lanzar órdenes, leer tuberías y escribir en paneles): revísalos y acéptalos.

**Configuración (en el plano)**

`pantalla-kdl.py` la escribe sola. A mano, dentro de `plugin location="file:…/arbol.wasm" { … }`:

| Clave | Para qué | De serie |
|---|---|---|
| `mitad` | `izquierda` o `derecha` | (ninguno) |
| `pantalla` | `PANT1` o `PANT2` | `PANT1` |
| `parte` | `fila` (los grupos) o `columna` (el árbol) | `columna` |
| `pant_ir` | ruta de `pant-ir.py`: la fila lo lanza para cambiar de grupo | ninguno: sin ella, no lanza nada y lo avisa |
| `pant_ancho` | ruta de `pant-ancho.py`: la columna lo lanza para guardar el ancho en `~/.local/state/agentes-pantallas/<PANT>/ancho-<mitad>` | ninguno: sin ella, el ancho no se guarda y lo avisa |
| `python` | intérprete con el que se lanzan `pant_ir` y `pant_ancho` | `/usr/bin/python3` |
| `etiqueta` | texto a la derecha de la fila | vacío |
| `fondo`, `activa`, `texto_activa`, `gris_a`, `gris_b`, `texto`, `texto_etiqueta`, `texto_plegada`, `texto_aviso` | colores (paleta de 256) | 16, 22, 255, 238, 240, 250, 250, 245, 242 |

- Los avisos («⚠ falta pant_ir», «⚠ falta pant_ancho») salen en la fila o en la última línea de la columna si cabe, y siempre en el registro de zellij.
- El complemento no lee ficheros ni nombres de sesión por su cuenta: los grupos y sus sesiones (con el prefijo de `KIT_PREFIJO`) le llegan por las tuberías, y las rutas, por esta configuración.

**Cómo se comprueba**
- `compilar.sh` termina con «Hecho: … arbol.wasm · N bytes · sha256 …» y código 0.
- Con las sesiones de pantalla creadas, la fila enseña los grupos y la columna el árbol; si falta una ruta, sale su aviso.
