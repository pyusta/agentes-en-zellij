# Capas: ejemplos para una cadena larga (guía, capítulo 14, paso 5)

Para un área con muchas subáreas: lo que necesitan el área y sus subáreas cercanas, pero no una rama profunda, sale de su `CLAUDE.md`.

| Fichero | Va en | Para qué |
|---|---|---|
| `CLAUDE.area-propio.md` | `~/trabajo/<grupo>/<área>/.claude/CLAUDE.md` | Lo propio del área. Lo carga ella y todo lo de debajo que no lo excluya. |
| `settings.local.ejemplo.json` | `<subárea de la rama>/.claude/settings.local.json` | `claudeMdExcludes`: esa subárea no carga el fichero de arriba. Ruta absoluta: cambia `/RUTA/DE/INICIO`. |

- No copies el JSON encima del que hay (ahí están sus hooks): une la clave con `jq` (capítulo 14, paso 5). Los nombres no los carga Claude Code: así no entran en el contexto de quien trabaje en este repositorio.
