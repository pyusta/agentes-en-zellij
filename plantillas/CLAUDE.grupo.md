# Grupo <NOMBRE DEL GRUPO>

<!-- PLANTILLA (nivel grupo). Cópiala a ~/trabajo/<grupo>/CLAUDE.md y cambia lo que va entre <>.
     La heredan el MAIN y todas las áreas del grupo. No repitas las normas comunes: solo lo propio del grupo. -->

## Qué lleva este grupo
- <Una o dos líneas. Ejemplo: *Todo lo de la empresa: contabilidad, asuntos legales y ventas*.>
- Qué **no** lleva: <lo que es de otro grupo, y de cuál>.

## Quién es quién
| Rótulo | Carpeta | Qué lleva |
|---|---|---|
| MAIN | `<grupo>/main` | Responsable del grupo. Reparte encargos y resume partes. |
| <ÁREA 1> | `<grupo>/<área-1>` | <qué lleva> |
| <ÁREA 2> | `<grupo>/<área-2>` | <qué lleva> |

- Sesión de zellij: `T-<GRUPO>` (su plano: `~/trabajo/sistema/planos/in-<GRUPO>.kdl`, que fabrica `generar.py`).
- El MAIN informa a: <el Jefe de gabinete | el Director, si aún no hay Jefe de gabinete | (solo SISTEMA) atiende lo técnico de todos>.

## Cómo se encarga aquí
- El MAIN encarga a las áreas; las áreas no se encargan entre ellas sin pasar por el MAIN, salvo <excepción>.
- Entre grupos: de MAIN a MAIN.

## Decisiones del grupo
- Código del grupo en el panel (`<G>`): <GAB (el Jefe de gabinete) · EMP · PROF · PERS · SIS>.
- Decisiones: `~/agentes/decisiones/pestanas/<G>.json`. Lo escribe **solo el MAIN** (junta las de sus áreas). Códigos `<G>1`, `<G>2`…
- Órdenes (encargos en marcha que enseña el panel): `~/agentes/decisiones/ordenes/<G>.json`. Códigos `O<G>1`, `O<G>2`…
- Los códigos no se reutilizan.

## Documentación
- Lo que genera el grupo va a: <carpeta de destino>.
- Nombres de carpeta: <convención>. Lo que aún no tiene sitio: `<carpeta>/_por_clasificar/`.

## Normas propias del grupo
- <Norma propia, con quién la decidió y cuándo.>
- <Si cambia una norma común, dilo expresamente: «Aquí no vale X de las normas comunes, porque…».>

## Memoria del grupo
- `~/trabajo/<grupo>/main/memoria/` (índice en `INDICE.md`).
