#!/usr/bin/env bash
# linea-estado.sh — línea de estado de Claude Code (statusLine de tipo command): lee por stdin el JSON que le pasa Claude Code
# y escribe UNA línea con seis datos:
#     modelo · esfuerzo | cuenta | ctx | 5h | 7D | memoria libre
#     Opus 5.5 · high | persona@example.com | ctx 17 % | 5h 42 % (14:00) | 7D 63 % (sáb 17:00) | RAM 38 % libre
# Avisa con ⚠ cuando la ventana de 5 h llega al 80 %, la semana (7D) al 90 % o la memoria libre baja del 25 %.
# Empieza siempre por el modelo y separa los datos con « | » (otras herramientas lo usan para saber que el panel está vivo).
#
# Cómo se pone (en el fichero de ajustes de los agentes, p. ej. ~/trabajo/sistema/config/claude.json):
#   "statusLine": {
#     "type": "command",
#     "command": "$HOME/trabajo/sistema/herramientas/linea-estado.sh",
#     "padding": 0,
#     "refreshInterval": 60
#   }
# refreshInterval (segundos) la repinta aunque la conversación esté quieta. Las variables de abajo se pueden poner delante
# de la orden, p. ej. "command": "KIT_AVISO_5H=70 $HOME/trabajo/sistema/herramientas/linea-estado.sh".
#
# De dónde sale cada dato (nunca llama a la red, no abre el llavero, no cambia de cuenta; tarda unos 20-30 ms):
#   - modelo, esfuerzo y ctx: del JSON de Claude Code (model, effort.level, context_window).
#   - cuenta: el correo de la sesión iniciada, de .claude.json (en CLAUDE_CONFIG_DIR si está puesta; si no, en la carpeta de
#     inicio). KIT_CUENTA pone otro rótulo en su lugar. Si no se sabe, «–».
#   - 5h y 7D: de rate_limits del JSON de Claude Code (solo con suscripción, y después del primer mensaje) y del fichero de
#     caché KIT_CUOTA_JSON (por defecto ~/.local/state/agentes-cuota/cuota.json), si existe y es de la misma cuenta. De los dos
#     se queda con el más reciente. Si no hay ninguno, «–». Una ventana ya renovada no se enseña.
#   - memoria libre: macOS con sysctl (kern.memorystatus_level; si no, vm_stat); Linux y WSL con /proc/meminfo (MemAvailable).
# Caché de cuota (KIT_CUOTA_JSON). Formato (todo opcional salvo una de las dos ventanas):
#   {
#     "actualizado": 1796280000,                        epoch (s) del dato; si falta, la fecha del fichero
#     "cuenta": "persona@example.com",                  de qué cuenta es; si no coincide con la de la conversación, no se usa
#     "five_hour": {"used_percentage": 42, "resets_at": 1796290000},
#     "seven_day": {"used_percentage": 63, "resets_at": "2026-12-05T17:00:00Z"}
#   }
#   Vale "utilization" en vez de "used_percentage", y resets_at en epoch (s o ms) o ISO 8601 (con Z o ±HH:MM).
#   "five_hour": {"sin_limite": true} (o KIT_5H_SIN_LIMITE=1) = el plan no tiene ventana de 5 h: sale «5h sin límite».
#   La propia línea guarda ahí lo que le da Claude Code (KIT_CUOTA_GUARDAR=1, por defecto), sin pisar un dato más nuevo: así
#   lo leen frenos/vigilante-cuota y las conversaciones paradas. Si lo llena otro programa tuyo, pon KIT_CUOTA_GUARDAR=0.
#   Con varias cuentas a la vez, un fichero por cuenta (KIT_CUOTA_JSON distinto en cada una).
# Variables: KIT_AVISO_5H (80) · KIT_AVISO_7D (90) · KIT_AVISO_RAM (25) · KIT_CUOTA_VIEJA (10 min: si el dato de la caché es
#   más viejo, sale «⚠ cuota sin actualizar») · KIT_CUOTA_JSON · KIT_CUOTA_GUARDAR · KIT_CUENTA · KIT_5H_SIN_LIMITE · KIT_JQ.
# Necesita jq (macOS 15 o posterior ya lo trae) o, si no, python3. Sin ninguno de los dos: «? | falta jq | RAM …».
# Código de salida: siempre 0 (una línea de estado no debe fallar). Con un JSON roto sale «?» en el modelo y lo demás si se sabe.
umask 077
set -f

input=""
[ -t 0 ] || IFS= read -r -d '' input

entero() { [[ $1 =~ ^[0-9]+$ ]] && printf '%s' "$1" || printf '%s' "$2"; }
AV5=$(entero "${KIT_AVISO_5H:-}" 80); AV7=$(entero "${KIT_AVISO_7D:-}" 90); AVR=$(entero "${KIT_AVISO_RAM:-}" 25)
VIEJA=$(entero "${KIT_CUOTA_VIEJA:-}" 10)
GUARDAR=${KIT_CUOTA_GUARDAR:-1}
CUOTA=${KIT_CUOTA_JSON:-$HOME/.local/state/agentes-cuota/cuota.json}
case $CUOTA in */*) ;; *) CUOTA=./$CUOTA ;; esac

# Memoria libre en % (entero) en ML, o vacío si no se sabe. La misma cuenta que frenos/cerrojo: si cambias una, cambia la otra.
memoria_libre() {
  ML=""
  local k v r t=0 a=-1 f=0 b=0 c=0 ps=0 tot=0 li=0 ina=0 esp=0
  if [ -r /proc/meminfo ]; then
    while read -r k v r; do
      case $k in MemTotal:) t=$v ;; MemAvailable:) a=$v ;; MemFree:) f=$v ;; Buffers:) b=$v ;; Cached:) c=$v ;; esac
    done < /proc/meminfo
    [ "$a" -lt 0 ] && a=$(( f + b + c ))
    [ "$t" -gt 0 ] && ML=$(( a * 100 / t ))
  elif [[ $OSTYPE == darwin* ]]; then
    case :$PATH: in *:/usr/sbin:*) ;; *) PATH="$PATH:/usr/sbin:/sbin" ;; esac   # sysctl vive en /usr/sbin
    ML=$(LC_ALL=C sysctl -n kern.memorystatus_level 2>/dev/null)
    [[ $ML =~ ^[0-9]+$ ]] && return
    ML=""
    tot=$(LC_ALL=C sysctl -n hw.memsize 2>/dev/null)
    while IFS=: read -r k v; do
      v=${v//[!0-9]/}
      case $k in
        "Mach Virtual Memory Statistics") ps=${v:-0} ;;
        "Pages free") li=${v:-0} ;; "Pages inactive") ina=${v:-0} ;; "Pages speculative") esp=${v:-0} ;;
      esac
    done < <(LC_ALL=C vm_stat 2>/dev/null)
    [[ $tot =~ ^[0-9]+$ ]] && [ "$tot" -gt 0 ] && [ "$ps" -gt 0 ] && ML=$(( (li + ina + esp) * ps * 100 / tot ))
  fi
}

# Lo que hay que sacar del JSON (un solo jq). Salida: línea 1 = campos separados por US (0x1f); línea 2 = caché que guardar, o vacía.
PROG='
def g(f): try f catch null;
def num: if type == "number" then . elif type == "string" then (tonumber? // null) else null end;
def limpio(n): if type == "string" then (gsub("[\\p{Cc}\\p{Cf}\\p{Co}\\p{Zl}\\p{Zp}]"; "") | gsub("[|]"; "/") | .[0:n] | if . == "" then null else . end) else null end;
def epoch:
  (if type == "number" then .
   elif type == "string" then
     (try (capture("^(?<d>[0-9]{4}-[0-9]{2}-[0-9]{2})[T ](?<h>[0-9]{2}:[0-9]{2}:[0-9]{2})([.][0-9]+)?(?<z>Z|[+-][0-9]{2}:?[0-9]{2})?$")
           | (.z // "Z") as $z
           | (if $z == "Z" then 0 else (($z[1:3] | tonumber) * 3600 + ($z[-2:] | tonumber) * 60) * (if $z[0:1] == "-" then -1 else 1 end) end) as $off
           | ((.d + "T" + .h + "Z") | fromdateiso8601) - $off)
      catch (tonumber? // null))
   else null end)
  | if . == null then null elif . > 100000000000 then . / 1000 else . end;
def ventana: if type != "object" then null
  elif .sin_limite == true then {sin: true}
  else {u: ((.used_percentage // .utilization) | num), r: (.resets_at | epoch)} | if .u == null then null else . end end;
def vigente($ahora): if . == null or .sin == true or .r == null or .r > $ahora then . else null end;
def unir($n; $o):
  if $n == null then [$o, false]
  elif $o == null then [$n, true]
  elif $o.sin == true then [$o, false]
  elif $n.r == null or $o.r == null then (if $n.u >= $o.u then [$n, true] else [$o, false] end)
  elif $n.r - $o.r > 900 then [$n, true]
  elif $o.r - $n.r > 900 then [$o, false]
  elif $n.u >= $o.u then [$n, true] else [$o, false] end;
def hora: ((. + 30) / 60 | floor) * 60 | strflocaltime("%H:%M");
def dia: ((. + 30) / 60 | floor) * 60 | ["dom","lun","mar","mié","jue","vie","sáb"][strflocaltime("%w") | tonumber] + " " + hora;
def guardar: if . == null then null elif .sin == true then {sin_limite: true} else {used_percentage: .u, resets_at: .r} end;
now as $ahora
| (try fromjson catch {}) | (if type == "object" then . else {} end) as $in
| (try ($auth | fromjson) catch null) as $a
| (if $cuentaenv != "" then $cuentaenv else g($a.oauthAccount.emailAddress) end | limpio(80)) as $cuenta
| (try ($cache | fromjson) catch null | if type == "object" then . else null end) as $c0
| (if $c0 != null and ((g($c0.cuenta) | type) != "string" or $cuenta == null or $c0.cuenta == $cuenta) then $c0 else null end) as $c
| ((g($c.actualizado) | num) // ($mtime | tonumber? // null)) as $act
| (g($in.rate_limits.five_hour) | ventana | vigente($ahora)) as $n5
| (g($in.rate_limits.seven_day) | ventana | vigente($ahora)) as $n7
| (g($c.five_hour) | ventana | vigente($ahora)) as $o5
| (g($c.seven_day) | ventana | vigente($ahora)) as $o7
| unir($n5; $o5) as $f5 | unir($n7; $o7) as $f7
| (($f5[0] != null and ($f5[1] | not)) or ($f7[0] != null and ($f7[1] | not))) as $decache
| (if $decache and $act != null and ($ahora - $act) > ($vieja | tonumber) * 60 then (($ahora - $act) / 60 | floor) else null end) as $vj
| ((g($in.context_window.used_percentage) | num)
   // (try ($in.context_window | (.current_usage // {}) as $u
          | (($u.input_tokens // 0) + ($u.cache_creation_input_tokens // 0) + ($u.cache_read_input_tokens // 0)) as $t
          | (.context_window_size | num) as $s
          | if $t > 0 and $s != null and $s > 0 then $t * 100 / $s else null end) catch null)) as $ctx
| [ ((g($in.model.display_name) // g($in.model.id) // g($in.model)) | limpio(40)),
    ((g($in.effort.level) // g($in.effort)) | limpio(12)),
    $cuenta,
    (if $ctx == null then null else $ctx | round end),
    (if $sin5 == "1" or ($f5[0].sin == true) then "sin" elif $f5[0] == null then null else $f5[0].u | round end),
    (if $f5[0] == null or $f5[0].sin == true or $f5[0].r == null then null else $f5[0].r | hora end),
    (if $f7[0] == null or $f7[0].sin == true then null else $f7[0].u | round end),
    (if $f7[0] == null or $f7[0].sin == true or $f7[0].r == null then null else $f7[0].r | dia end),
    $vj
  ] | map(if . == null then "" else tostring end) | join("\u001f"),
  (if $guardar == "1" and ($n5 != null or $n7 != null) and ($f5[1] or $f7[1])
   then {actualizado: ($ahora | floor), cuenta: $cuenta, origen: "linea-estado", five_hour: ($f5[0] | guardar), seven_day: ($f7[0] | guardar)}
        | with_entries(select(.value != null)) | tojson
   else "" end)
'

# Lo mismo en python3, por si no hay jq.
python_campos() {
  local PY
  IFS= read -r -d '' PY <<'EOF'
import calendar, json, math, os, re, sys, time, unicodedata
auth, cache, mtime, vieja, guardar, cuentaenv, sin5 = sys.argv[1:8]
ahora = time.time()
def leer(t):
    try:
        return json.loads(t)
    except Exception:
        return None
def fich(p):
    try:
        with open(p, encoding="utf-8") as f:
            return leer(f.read())
    except Exception:
        return None
def g(d, *ks):
    for k in ks:
        if not isinstance(d, dict):
            return None
        d = d.get(k)
    return d
def num(v):
    if isinstance(v, bool):
        return None
    if isinstance(v, (int, float)):
        return v if math.isfinite(v) else None
    if isinstance(v, str):
        try:
            x = float(v)
            return x if math.isfinite(x) else None
        except ValueError:
            return None
    return None
def limpio(s, n):
    if not isinstance(s, str):
        return None
    s = "".join(c for c in s if unicodedata.category(c) not in ("Cc", "Cf", "Co", "Zl", "Zp")).replace("|", "/")[:n]
    return s or None
RX = re.compile(r"^(\d{4}-\d{2}-\d{2})[T ](\d{2}:\d{2}:\d{2})(\.\d+)?(Z|[+-]\d{2}:?\d{2})?$")
def epoch(v):
    if isinstance(v, bool):
        return None
    if isinstance(v, (int, float)):
        x = v
    elif isinstance(v, str):
        m = RX.match(v)
        if m:
            x = calendar.timegm(time.strptime(m.group(1) + "T" + m.group(2), "%Y-%m-%dT%H:%M:%S"))
            z = m.group(4) or "Z"
            if z != "Z":
                x -= (int(z[1:3]) * 3600 + int(z[-2:]) * 60) * (-1 if z[0] == "-" else 1)
        else:
            x = num(v)
    else:
        return None
    if x is None:
        return None
    return x / 1000 if x > 100000000000 else x
def ventana(w):
    if not isinstance(w, dict):
        return None
    if w.get("sin_limite") is True:
        return {"sin": True}
    u = w.get("used_percentage")
    if u is None or u is False:
        u = w.get("utilization")
    u = num(u)
    return None if u is None else {"u": u, "r": epoch(w.get("resets_at"))}
def vigente(w):
    return w if (w is None or w.get("sin") or w.get("r") is None or w["r"] > ahora) else None
def unir(n, o):
    if n is None:
        return o, False
    if o is None:
        return n, True
    if o.get("sin"):
        return o, False
    if n["r"] is None or o["r"] is None:
        return (n, True) if n["u"] >= o["u"] else (o, False)
    if n["r"] - o["r"] > 900:
        return n, True
    if o["r"] - n["r"] > 900:
        return o, False
    return (n, True) if n["u"] >= o["u"] else (o, False)
def red(x):
    return int(math.floor(x + 0.5))
def minuto(r):
    return math.floor((r + 30) / 60) * 60
def hora(r):
    return time.strftime("%H:%M", time.localtime(minuto(r)))
def dia(r):
    t = time.localtime(minuto(r))
    return ["dom", "lun", "mar", "mié", "jue", "vie", "sáb"][int(time.strftime("%w", t))] + " " + time.strftime("%H:%M", t)
def guardar_v(w):
    if w is None:
        return None
    return {"sin_limite": True} if w.get("sin") else {"used_percentage": w["u"], "resets_at": w["r"]}
x = leer(sys.stdin.read())
x = x if isinstance(x, dict) else {}
cuenta = limpio(cuentaenv if cuentaenv else g(fich(auth), "oauthAccount", "emailAddress"), 80)
c = fich(cache)
c = c if isinstance(c, dict) else None
if c is not None and isinstance(c.get("cuenta"), str) and cuenta is not None and c["cuenta"] != cuenta:
    c = None
act = num(g(c, "actualizado"))
if act is None:
    act = num(mtime) if mtime else None
n5, n7 = vigente(ventana(g(x, "rate_limits", "five_hour"))), vigente(ventana(g(x, "rate_limits", "seven_day")))
o5, o7 = vigente(ventana(g(c, "five_hour"))), vigente(ventana(g(c, "seven_day")))
f5, d5 = unir(n5, o5)
f7, d7 = unir(n7, o7)
decache = (f5 is not None and not d5) or (f7 is not None and not d7)
vj = math.floor((ahora - act) / 60) if (decache and act is not None and ahora - act > float(vieja) * 60) else None
ctx = num(g(x, "context_window", "used_percentage"))
if ctx is None:
    cw = g(x, "context_window")
    if isinstance(cw, dict):
        u = cw.get("current_usage") if isinstance(cw.get("current_usage"), dict) else {}
        t = sum(num(u.get(k)) or 0 for k in ("input_tokens", "cache_creation_input_tokens", "cache_read_input_tokens"))
        s = num(cw.get("context_window_size"))
        ctx = t * 100 / s if t > 0 and s else None
modelo = g(x, "model", "display_name") or g(x, "model", "id") or (x.get("model") if isinstance(x.get("model"), str) else None)
esf = g(x, "effort", "level") or (x.get("effort") if isinstance(x.get("effort"), str) else None)
campos = [limpio(modelo, 40), limpio(esf, 12), cuenta,
          None if ctx is None else red(ctx),
          "sin" if (sin5 == "1" or (f5 or {}).get("sin")) else (None if f5 is None else red(f5["u"])),
          None if (f5 is None or f5.get("sin") or f5.get("r") is None) else hora(f5["r"]),
          None if (f7 is None or f7.get("sin")) else red(f7["u"]),
          None if (f7 is None or f7.get("sin") or f7.get("r") is None) else dia(f7["r"]),
          vj]
print("\x1f".join("" if v is None else str(v) for v in campos))
if guardar == "1" and (n5 is not None or n7 is not None) and (d5 or d7):
    sal = {"actualizado": int(ahora), "cuenta": cuenta, "origen": "linea-estado", "five_hour": guardar_v(f5), "seven_day": guardar_v(f7)}
    print(json.dumps({k: v for k, v in sal.items() if v is not None}, ensure_ascii=False, separators=(",", ":")))
else:
    print("")
EOF
  "$PY3" -I -c "$PY" "$AUTH" "$LEER" "$MT" "$VIEJA" "$GUARDAR" "${KIT_CUENTA:-}" "${KIT_5H_SIN_LIMITE:-}" <<< "$input" 2>/dev/null
}

AUTH=${CLAUDE_CONFIG_DIR:-$HOME}/.claude.json
[ -f "$AUTH" ] && [ -r "$AUTH" ] || AUTH=/dev/null
LEER=/dev/null; MT=""
if [ -f "$CUOTA" ] && [ -r "$CUOTA" ]; then
  LEER=$CUOTA
  case $OSTYPE in darwin* | *bsd*) MT=$(stat -f %m "$CUOTA" 2>/dev/null) ;; *) MT=$(stat -c %Y "$CUOTA" 2>/dev/null) ;; esac
fi

JQ=${KIT_JQ:-$(command -v jq 2>/dev/null)}
[ -n "$JQ" ] && [ -x "$JQ" ] || JQ=""
PY3=$(command -v python3 2>/dev/null)
# En macOS sin las herramientas de desarrollo, /usr/bin/python3 solo abre un aviso para instalarlas: no se usa.
if [[ $OSTYPE == darwin* && $PY3 == /usr/bin/python3 && ! -x /Library/Developer/CommandLineTools/usr/bin/python3 ]]; then
  xcode-select -p >/dev/null 2>&1 || PY3=""
fi
OUT=""
if [ -n "$JQ" ]; then
  OUT=$("$JQ" -R -s -r --rawfile auth "$AUTH" --rawfile cache "$LEER" --arg mtime "$MT" --arg vieja "$VIEJA" \
    --arg guardar "$GUARDAR" --arg cuentaenv "${KIT_CUENTA:-}" --arg sin5 "${KIT_5H_SIN_LIMITE:-}" "$PROG" <<< "$input" 2>/dev/null) || OUT=""
fi
if [ -z "$OUT" ] && [ -n "$PY3" ]; then
  OUT=$(python_campos) || OUT=""
fi

memoria_libre
if [ -z "$ML" ]; then S6="RAM –"; else S6="RAM $ML % libre"; [ "$ML" -lt "$AVR" ] && S6="⚠ $S6"; fi

if [ -z "$OUT" ]; then
  [ -z "$JQ$PY3" ] && printf '%s\n' "? | falta jq | $S6" || printf '%s\n' "? | $S6"
  exit 0
fi

L1=${OUT%%$'\n'*}; L2=""
[[ $OUT == *$'\n'* ]] && L2=${OUT#*$'\n'}
IFS=$'\x1f' read -r MODELO E CUENTA CTX H5 H5R SEM SEMR VJ <<< "$L1"

S1="${MODELO:-?}${E:+ · $E}"
if [[ $CTX =~ ^[0-9]+$ ]]; then S2="ctx $CTX %"; else S2="ctx –"; fi
if [ "$H5" = sin ]; then S3="5h sin límite"
elif [[ $H5 =~ ^[0-9]+$ ]]; then S3="5h $H5 %${H5R:+ ($H5R)}"; [ "$H5" -ge "$AV5" ] && S3="⚠ $S3"
else S3="5h –"; fi
if [[ $SEM =~ ^[0-9]+$ ]]; then S4="7D $SEM %${SEMR:+ ($SEMR)}"; [ "$SEM" -ge "$AV7" ] && S4="⚠ $S4"; else S4="7D –"; fi
if [[ $VJ =~ ^[0-9]+$ ]]; then S3="⚠ cuota sin actualizar ($VJ min)"; S4="7D –"; fi
printf '%s\n' "$S1 | ${CUENTA:-–} | $S2 | $S3 | $S4 | $S6"

# Guarda en la caché lo que ha traído Claude Code (solo si es tan nuevo o más que lo que había): escritura atómica.
if [ "$GUARDAR" = 1 ] && [ -n "$L2" ]; then
  D=${CUOTA%/*}
  [ -d "$D" ] || mkdir -p "$D" 2>/dev/null
  T="$CUOTA.$$"
  { printf '%s\n' "$L2" > "$T" && mv -f "$T" "$CUOTA"; } 2>/dev/null || rm -f "$T" 2>/dev/null
fi
exit 0
