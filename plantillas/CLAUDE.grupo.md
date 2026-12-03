# Grupo <NOMBRE DEL GRUPO>

<!-- PLANTILLA (nivel grupo). Cópiala a ~/trabajo/<grupo>/CLAUDE.md y cambia lo que va entre <>.
     La heredan todas las conversaciones del grupo. No repitas las normas comunes: solo lo propio del grupo.
     La cabeza del grupo es opcional: si el grupo no la tiene, quita lo que va marcado «con cabeza». -->

## Qué lleva este grupo
- <Una o dos líneas: de qué se ocupa el grupo y qué áreas tiene.>
- Qué **no** lleva: <lo que es de otro grupo, y de cuál>.

## Quién es quién
| Rótulo | Carpeta | Qué lleva |
|---|---|---|
| <ÁREA 1> | `<grupo>/<área-1>` | <qué lleva> |
| <└ SUBÁREA 1> | `<grupo>/<área-1>/<subárea-1>` | <qué lleva> |
| <ÁREA 2> | `<grupo>/<área-2>` | <qué lleva> |

- Cabeza del grupo: <con cabeza: el rótulo y la carpeta de la conversación que coordina el grupo (reparte encargos y resume partes), con el nombre que quieras | sin cabeza: «ninguna»>.
- Sesión de zellij: `T-<CLAVE>` (su plano: `~/trabajo/sistema/planos/in-<CLAVE>.kdl`, que fabrica `generar.py`). Qué arranca abierto lo dice la 4.ª columna de `areas.tsv` (`ARRANQUE`); sin ella, la primera fila del grupo.
- El grupo informa a: <el coordinador, si lo hay | el usuario>.

## Cómo se encarga aquí
- <Con cabeza:> la cabeza encarga a las áreas; las áreas no se encargan entre ellas sin pasar por ella, salvo <excepción>.
- <Sin cabeza:> el usuario (o el coordinador, si lo hay) encarga a cada área, y cada área le pasa su parte.
- Entre grupos: de cabeza a cabeza; si a un grupo le falta, por el coordinador o por el usuario.

## Decisiones del grupo
- Código del grupo en el panel (`<G>`): su CLAVE de `grupos.tsv` (<GA>).
- Decisiones: `~/agentes/decisiones/pestanas/<G>.json`. Lo escribe **una sola conversación** del grupo: <la cabeza, si la hay | el área que elija el usuario>; junta las de las demás áreas. Códigos `<G>1`, `<G>2`… (`GA1`, `GA2`…).
- Órdenes (encargos en marcha que enseña el panel): `~/agentes/decisiones/ordenes/<G>.json`. Códigos `O<G>1`, `O<G>2`… (`OGA1`, `OGA2`…).
- Los códigos no se reutilizan.

## Documentación
- Lo que genera el grupo va a: <carpeta de destino>.
- Nombres de carpeta: <convención>. Lo que aún no tiene sitio: `<carpeta>/_por_clasificar/`.

## Normas propias del grupo
- <Norma propia, con quién la decidió y cuándo.>
- <Si cambia una norma común, dilo expresamente: «Aquí no vale X de las normas comunes, porque…».>

## Memoria del grupo
- `<la carpeta de la cabeza, si la hay, o la que elija el usuario>/memoria/` (índice en `INDICE.md`).
