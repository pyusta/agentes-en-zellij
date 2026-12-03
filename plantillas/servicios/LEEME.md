# Servicios de ejemplo

Los vigilantes que tienen que correr solos, listos para copiar. Cómo se ponen y se comprueban: guía, capítulo 13.

| Vigilante | Cuándo | macOS (`~/Library/LaunchAgents/`) | Linux y WSL (`~/.config/systemd/user/`) |
|---|---|---|---|
| `marcas/hooks-al-dia.sh --hacer` | cada 15 min | `local.agentes.hooks-al-dia.plist` | `agentes-hooks-al-dia.service` y `.timer` |
| `marcas/marcas-foco.sh` | siempre vivo | `local.agentes.marcas-foco.plist` | `agentes-marcas-foco.service` |
| `herramientas/frenos/vigilante-cuota --una-vez` | cada 5 min | `local.agentes.vigilante-cuota.plist` | `agentes-vigilante-cuota.service` y `.timer` |
| `herramientas/telegram/puente-telegram` | siempre vivo | `local.agentes.puente-telegram.plist` | `agentes-puente-telegram.service` |
| `herramientas/topes/vigilante-topes` | cada día, 06:40 | `local.agentes.vigilante-topes.plist` | `agentes-vigilante-topes.service` y `.timer` |

- Las rutas dan por hecho el kit en `~/trabajo/sistema/` (capítulo 01). Si lo tienes en otro sitio, cámbialas.
- **macOS:** cambia `/RUTA/DE/INICIO` por tu carpeta de inicio y `/RUTA/DE/ZELLIJ` por la carpeta de tu zellij (`dirname "$(command -v zellij)"`). launchd no entiende `~` ni lee tu `PATH`. Tus variables `KIT_*`, si las usas, van también en `EnvironmentVariables`; sobre todo `KIT_PLANOS` si tus tablas no están en `~/trabajo/sistema/planos` (de ahí leen las marcas y el puente, que saca de ahí `telegram-fuera.tsv`). Comprueba cada fichero con `plutil -lint`.
- **Linux y WSL:** `%h` ya es tu carpeta de inicio. Tus variables `KIT_*` (también `KIT_PLANOS`, como en macOS) van en más líneas `Environment=`. Después, `systemctl --user daemon-reload` y `systemctl --user enable --now` del `.timer` (los periódicos) o del `.service` (los que van siempre vivos).
- `vigilante-cuota` sale con 1 cuando avisa y con 3 cuando no tiene dato: por eso su unidad lleva `SuccessExitStatus=1 3`. `hooks-al-dia.sh` sale con 1 si no pudo poner algo: eso sí es un fallo, y se ve en el registro.
- Los que van siempre vivos tienen que ver las mismas sesiones de zellij que tú: el mismo usuario y, si usas `ZELLIJ_SOCKET_DIR`, la misma.
- **Poner un servicio es de nivel 3** (capítulo 03, norma 2): con copia y registro.
