# Grupo <NOMBRE DEL GRUPO>

<!-- PLANTILLA (nivel grupo). Cópiala a ~/trabajo/<grupo>/CLAUDE.md y cambia lo que va entre <>.
     La heredan todas las conversaciones del grupo. No repitas las normas comunes: solo lo propio del grupo.
     La cabeza del grupo es opcional: si el grupo no la tiene, quita lo que va marcado «con cabeza».
     Canal = un área o pestaña del grupo; hilo = una conversación que cuelga de un canal; subhilo = lo que cuelga de un hilo. -->

## Qué lleva este grupo
- <Una o dos líneas: de qué se ocupa el grupo y qué canales tiene.>
- Qué **no** lleva: <lo que es de otro grupo, y de cuál>.

## Quién es quién
| Rótulo | Carpeta | Qué lleva |
|---|---|---|
| <CANAL 1> | `<grupo>/<canal-1>` | <qué lleva> |
| <└ HILO 1> | `<grupo>/<canal-1>/<hilo-1>` | <qué lleva> |
| <CANAL 2> | `<grupo>/<canal-2>` | <qué lleva> |

- Cabeza del grupo: <con cabeza: el rótulo y la carpeta de la conversación que coordina el grupo (reparte encargos y resume partes), con el nombre que quieras | sin cabeza: «ninguna»>.
- Sesión de zellij: `T-<CLAVE>` (su plano: `~/trabajo/sistema/planos/in-<CLAVE>.kdl`, que fabrica `generar.py`). Qué arranca abierto lo dice la 4.ª columna de `areas.tsv` (`ARRANQUE`); sin ella, la primera fila del grupo.
- El grupo informa a: <el agente principal, si lo hay (lo recomendado) | la persona usuaria>.

## Cómo se encarga aquí
- <Con cabeza:> la cabeza encarga a los canales; los canales no se encargan entre ellos sin pasar por ella, salvo <excepción>.
- <Sin cabeza:> el agente principal (o la persona usuaria, si no lo hay) encarga a cada canal, y cada canal le pasa su parte.
- Entre grupos: de cabeza a cabeza; si a un grupo le falta, por el agente principal o por la persona usuaria.

## Decisiones del grupo
- Código del grupo en el panel (`<G>`): su CLAVE de `grupos.tsv` (<GA>).
- Decisiones: `~/agentes/decisiones/pestanas/<G>.json`. Lo escribe **una sola conversación** del grupo: <la cabeza, si la hay | el canal que elija la persona usuaria>; junta las de los demás canales. Códigos `<G>1`, `<G>2`… (`GA1`, `GA2`…).
- Órdenes (encargos en marcha que enseña el panel): `~/agentes/decisiones/ordenes/<G>.json`. Códigos `O<G>1`, `O<G>2`… (`OGA1`, `OGA2`…).
- Los códigos no se reutilizan.

## Documentación
- Lo que genera el grupo va a: <carpeta de destino>.
- Nombres de carpeta: <convención>. Lo que aún no tiene sitio: `<carpeta>/_por_clasificar/`.

## Normas propias del grupo
- <Norma propia, con quién la decidió y cuándo.>
- <Si cambia una norma común, dilo expresamente: «Aquí no vale X de las normas comunes, porque…».>

## Memoria del grupo
- `<la carpeta de la cabeza, si la hay, o la que elija la persona usuaria>/memoria/` (índice en `INDICE.md`).
