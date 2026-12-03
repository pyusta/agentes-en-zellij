# Capas: ejemplos para una cadena larga (guía, capítulo 14, paso 5)

Para un canal con muchos hilos y subhilos: lo que necesitan el canal y sus hilos cercanos, pero no una rama profunda, sale de su `CLAUDE.md`. Los nombres de los ficheros (`CLAUDE.area-propio.md`) son los de siempre.

| Fichero | Va en | Para qué |
|---|---|---|
| `CLAUDE.area-propio.md` | `~/trabajo/<grupo>/<canal>/.claude/CLAUDE.md` | Lo propio del canal. Lo carga él y todo lo de debajo que no lo excluya. |
| `settings.local.ejemplo.json` | `<hilo de la rama>/.claude/settings.local.json` | `claudeMdExcludes`: ese hilo (y sus subhilos, si lo ponen también) no carga el fichero de arriba. Ruta absoluta: cambia `/RUTA/DE/INICIO`. |

- No copies el JSON encima del que hay (ahí están sus hooks): une la clave con `jq` (capítulo 14, paso 5). Los nombres no los carga Claude Code: así no entran en el contexto de quien trabaje en este repositorio.
